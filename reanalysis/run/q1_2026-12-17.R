# Question 1 (registered plan, section 4, with the update of 17 December 2026) on the authors' data.
# Committed before it was run. Run from anywhere with: Rscript q1_2026-12-17.R <deposit folder> <output folder>
#
# Order (update, section A): every study's "_paper" file first, then Study 1's "_updated" file.
# Covariates: the paper's controls and fixed effects (published$Sx$fe): tenure (Study 5: store seniority) and the unit of
# the fixed effects, which in every study is also the cluster for the standard errors.
# Outcomes: all seven; the four primary ones are Study 1 in-role, Study 2 in-role, Study 3 in-role and Study 5 service.
# KRLS (4.5 and update D): at the best setting of step zero's fine search (b) for each figure, and at every setting of
# search (a). The spline (update C) and the binned means (4.1) for each outcome.

args <- commandArgs(TRUE)
dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here)
source(file.path(here, "R", "common.R")); load_reanalysis()

B <- 9999; B_fall <- 999; seed <- 20261217
jobs <- data.frame(
  study   = c("S1",          "S2",     "S2",      "S3",          "S4",          "S5",      "S5",           "S1u"),
  outcome = c("performance", "inrole", "service", "performance", "performance", "service", "productivity", "performance"),
  primary = c(TRUE,           TRUE,     FALSE,     TRUE,          FALSE,         TRUE,      FALSE,          TRUE),
  turn    = c(4.75,           6.3,      NA,        3.7,           NA,            4.09,      NA,             4.75),
  control = c("tenure",       "tenure", "tenure",  "tenure",      "tenure",      "seniority", "seniority",  "tenure"),
  figure  = c("Fig 1 (Study 1", "Fig 2b (Study 2", "Fig 2a (Study 2", "Fig 3 (Study 3", "Fig 5 (Study 4",
              "Fig 7a (Study 5", "Fig 7b (Study 5", "Fig 1 (Study 1"),
  stringsAsFactors = FALSE)

load_job <- function(study) if (study == "S1u") load_study("S1", dep, "secondary") else load_study(study, dep)

# KRLS design as in step zero: safety, the caption's control, and organisation dummies where the caption names them.
krls_X <- function(d, study, control) {
  X <- cbind(safety = d$safety); X <- cbind(X, d[[control]]); colnames(X)[2] <- control
  org <- if (study == "S3") d$organisation else if (study == "S4") d$cluster else NULL
  if (!is.null(org)) { m <- model.matrix(~ factor(org))[, -1, drop = FALSE]; colnames(m) <- paste0("org", seq_len(ncol(m))); X <- cbind(X, m) }
  X
}
fine <- read.csv(file.path(here, "results", "step0", "krls_fine_search_top10.csv"))
best_setting <- function(fig) { f <- fine[fine$figure == fig, ]; f <- f[order(-f$share, f$median_px), ][1, ]; c(sigma = f$sigma, lambda = f$lambda) }

q1 <- list(); krls_tab <- list(); every <- list(); spl <- list(); bins <- list()
for (i in seq_len(nrow(jobs))) {
  j <- jobs[i, ]; st <- sub("u$", "", j$study)
  d <- load_job(j$study)
  d <- d[complete.cases(d[, c("safety", j$outcome, j$control)]), ]
  covars <- c(j$control, "cluster")
  cat(format(Sys.time()), j$study, j$outcome, "n =", nrow(d), "\n")
  q1[[i]] <- cbind(file = if (j$study == "S1u") "updated" else "paper", primary = j$primary,
                   sensitivity_q1(d, st, j$outcome, "safety", covars, "cluster", j$turn, B, B_fall, seed))
  bins[[i]] <- cbind(study = j$study, outcome = j$outcome, binned_means(d$safety, d[[j$outcome]]))
  sp <- spline_fit(d, j$outcome, "safety", covars)
  spl[[i]] <- cbind(study = j$study, outcome = j$outcome, sp$summary)
  write.csv(sp$curve, file.path(outdir, sprintf("spline_curve_%s_%s.csv", j$study, j$outcome)), row.names = FALSE)
  X <- krls_X(d, st, j$control); bs <- best_setting(j$figure)
  fit <- fit_krls(X, d[[j$outcome]], bs[["sigma"]], bs[["lambda"]])
  u <- krls_uncertainty(fit)
  write.csv(u$points, file.path(outdir, sprintf("krls_points_%s_%s.csv", j$study, j$outcome)), row.names = FALSE)
  write.csv(u$line, file.path(outdir, sprintf("krls_line_%s_%s.csv", j$study, j$outcome)), row.names = FALSE)
  krls_tab[[i]] <- cbind(study = j$study, outcome = j$outcome, setting = "step zero best (search b)", sigma = bs[["sigma"]],
                         lambda = bs[["lambda"]], average_effect = u$average[["effect"]], average_se = u$average[["se"]],
                         top_reading(u), one_way_reading(u))
  ev <- krls_every_setting(X, d[[j$outcome]])
  every[[i]] <- cbind(study = j$study, outcome = j$outcome, ev$table)
}
write.csv(do.call(rbind, q1), file.path(outdir, "q1_two_lines_fall_sensitivity.csv"), row.names = FALSE)
write.csv(do.call(rbind, bins), file.path(outdir, "q1_binned_means.csv"), row.names = FALSE)
write.csv(do.call(rbind, spl), file.path(outdir, "q1_spline_summary.csv"), row.names = FALSE)
write.csv(do.call(rbind, krls_tab), file.path(outdir, "q1_krls_best_setting.csv"), row.names = FALSE)
write.csv(do.call(rbind, every), file.path(outdir, "q1_krls_every_setting.csv"), row.names = FALSE)
writeLines(c(format(Sys.time()), capture.output(sessionInfo())), file.path(outdir, "session.txt"))
cat("done\n")
