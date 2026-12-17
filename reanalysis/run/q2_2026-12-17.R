# Question 2 (registered plan, section 5, and update section F) on the authors' data. Committed before it was run.
# Studies 3, 4 and 5, which measured accountability. Covariates and clusters as in Question 1 (the paper's controls and
# fixed effects). The 20-observation corner rule uses the thirds corner (Tom, 1 Dec 2026); the SD corner is run too and
# reported beside it, as the plan says.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

B <- 9999; seed <- 20261217
jobs <- data.frame(study = c("S3", "S4", "S5", "S5"), outcome = c("performance", "performance", "service", "productivity"),
                   control = c("tenure", "tenure", "seniority", "seniority"), stringsAsFactors = FALSE)
counts <- list(); coefs <- list(); curves <- list(); bins <- list(); dec <- list(); acc <- list(); tabs <- list()
for (i in seq_len(nrow(jobs))) {
  j <- jobs[i, ]; d <- load_study(j$study, dep)
  d <- d[complete.cases(d[, c("safety", "accountability", j$outcome, j$control)]), ]
  covars <- c(j$control, "cluster")
  cat(format(Sys.time()), j$study, j$outcome, "n =", nrow(d), "\n")
  r <- run_q2(d, j$study, j$outcome, covars = covars, cluster = "cluster", B = B, seed = seed, corner = "thirds")
  rsd <- q2_decision(d, j$outcome, covars = covars, cluster = "cluster", B = B, seed = seed, corner = "sd")
  id <- data.frame(study = j$study, outcome = j$outcome)
  counts[[i]] <- cbind(id, n = r$counts$n, corner_sd = r$counts$sd_corner, corner_thirds = r$counts$thirds_corner,
                       cor_safety_accountability = r$counts$cor_safety_accountability)
  tabs[[i]] <- cbind(id, as.data.frame(r$counts$thirds_table))
  coefs[[i]] <- cbind(id, r$model$coef[!grepl("^cluster", r$model$coef$term), ], clusters = r$model$clusters)
  curves[[i]] <- cbind(id, r$model$curve)
  bins[[i]] <- cbind(id, r$binning)
  dec[[i]] <- cbind(id, rbind(r$decision, rsd))
  a <- r$accountability
  acc[[i]] <- cbind(id, a$association,
                    lower_acc_better_from = a$safety_range_lower_accountability_better[1],
                    lower_acc_better_to = a$safety_range_lower_accountability_better[2],
                    lower_acc_better_ci_from = a$safety_range_lower_accountability_better_ci[1],
                    lower_acc_better_ci_to = a$safety_range_lower_accountability_better_ci[2])
}
w <- function(x, f) write.csv(do.call(rbind, x), file.path(outdir, f), row.names = FALSE)
w(counts, "q2_corner_counts.csv"); w(tabs, "q2_thirds_tables.csv"); w(coefs, "q2_interaction_coefficients.csv")
w(curves, "q2_slope_across_accountability.csv"); w(bins, "q2_binning_estimator.csv"); w(dec, "q2_decision.csv")
w(acc, "q2_accountability_itself.csv")
writeLines(c(format(Sys.time()), capture.output(sessionInfo())), file.path(outdir, "session.txt"))
cat("done\n")
