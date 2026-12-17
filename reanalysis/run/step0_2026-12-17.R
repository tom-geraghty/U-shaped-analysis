# Step zero (17 December 2026): counts, descriptives and correlations against the printed tables, and the KRLS
# settings search that matches the published figures. This file was put together after the event from the two cells
# that produced results/step0/ (Claude Science run record, cells 10 and 11, 10:31 UTC); those cells ran from a
# notebook, not from a committed script. The code is theirs, with paths made arguments. Recorded as a finding in
# results/REPORT-2026-12-17.md.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

D <- lapply(setNames(names(study_mapping), names(study_mapping)), function(s) load_study(s, dep))
D$S1u <- load_study("S1", dep, "secondary")
out <- list()
for (s in c("S1","S2","S3","S4","S5")) {
  cc <- check_counts(D[[s]], published[[s]]); cc$study <- s
  dd <- if (length(published[[s]]$vars)) check_descriptives(D[[s]], published[[s]]) else NULL
  if (!is.null(dd)) dd$study <- s
  out[[s]] <- rbind(cc[, c("study","check","published","found","match")], if (!is.null(dd)) dd[, c("study","check","published","found","match")])
}
tab <- do.call(rbind, out); rownames(tab) <- NULL
write.csv(tab, file.path(outdir, "counts_descriptives.csv"), row.names = FALSE)
cat("matched:", sum(tab$match, na.rm = TRUE), "of", sum(!is.na(tab$match)), "\n")
alt <- data.frame(study = c("S1","S1","S2","S2","S2","S4","S4"),
  variable = c("TotalYTOrg","TotalYWork","NurTenureDep","HospTenure","TenrOcc","NumofYearsTotal","NumYofCurrent"))
raw <- lapply(c(S1 = "DatafileStudy1_paper.dta", S2 = "DatafileStudy2_paper.dta", S4 = "DatafileStudy4_paper.dta"), function(f) read_deposit(file.path(dep, f)))
alt$mean <- mapply(function(s, v) mean(raw[[s]][[v]], na.rm = TRUE), alt$study, alt$variable)
alt$sd <- mapply(function(s, v) sd(raw[[s]][[v]], na.rm = TRUE), alt$study, alt$variable)
alt$published_mean <- c(5.504, 5.504, 31.94, 31.94, 31.94, 14.04, 14.04); alt$published_sd <- c(7.306, 7.306, 18.67, 18.67, 18.67, 4.727, 4.727)
write.csv(alt, file.path(outdir, "tenure_candidates.csv"), row.names = FALSE)

dots_all <- load_published_dots()
dfig <- function(prefix) dots_all[startsWith(dots_all$figure, prefix), ]
dummies <- function(f) { m <- model.matrix(~ factor(f))[, -1, drop = FALSE]; colnames(m) <- paste0("org", seq_len(ncol(m))); m }
mk <- function(d, y, ctrl) { keep <- complete.cases(d[, c("safety", y, ctrl[ctrl %in% names(d)])])
  d <- d[keep, ]; X <- cbind(safety = d$safety)
  if ("tenure" %in% ctrl) X <- cbind(X, tenure = d$tenure)
  if ("seniority" %in% ctrl) X <- cbind(X, seniority = d$seniority)
  if ("org" %in% ctrl) X <- cbind(X, dummies(d$organisation_for_fe))
  list(X = X, y = d[[y]]) }
D$S3$organisation_for_fe <- D$S3$organisation
D$S4$organisation_for_fe <- D$S4$cluster
jobs <- list(
  list(fig = "Fig 1 (Study 1", study = "S1", y = "performance", ctrl = "tenure"),
  list(fig = "Fig 2a (Study 2", study = "S2", y = "service", ctrl = "tenure"),
  list(fig = "Fig 2b (Study 2", study = "S2", y = "inrole", ctrl = "tenure"),
  list(fig = "Fig 3 (Study 3", study = "S3", y = "performance", ctrl = c("tenure", "org")),
  list(fig = "Fig 5 (Study 4", study = "S4", y = "performance", ctrl = c("tenure", "org")),
  list(fig = "Fig 7a (Study 5", study = "S5", y = "service", ctrl = "seniority"),
  list(fig = "Fig 7b (Study 5", study = "S5", y = "productivity", ctrl = "seniority"))
res <- list()
for (j in jobs) {
  dots <- dfig(j$fig); v <- mk(D[[j$study]], j$y, j$ctrl)
  variants <- if (j$study == "S4") { lo <- order(v$X[, 1])[1:2]
    list("all units" = v, "two lowest omitted" = list(X = v$X[-lo, , drop = FALSE], y = v$y[-lo])) } else list("as published" = v)
  g <- krls_search(variants, dots); cs <- krls_search_continuous(variants, dots)
  res[[j$fig]] <- list(grid = g$table, cont = cs$top)
  cat(sprintf("%-18s grid best %s %.1f%% | fine best width %.2f penalty %.3g %.1f%%\n", j$fig, g$best$setting,
              100 * g$best$share_matched, cs$best$sigma, cs$best$lambda, 100 * cs$best$share))
}
write.csv(do.call(rbind, lapply(names(res), function(f) cbind(figure = f, res[[f]]$grid))), file.path(outdir, "krls_grid_search.csv"), row.names = FALSE)
write.csv(do.call(rbind, lapply(names(res), function(f) cbind(figure = f, res[[f]]$cont))), file.path(outdir, "krls_fine_search_top10.csv"), row.names = FALSE)
cat("done\n")
