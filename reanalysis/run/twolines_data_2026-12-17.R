# Data for the "what the data look like" figures, 17 December 2026. Committed before it was run.
# For each outcome: every observation (safety, outcome), and the two lines of the registered two-lines test as fitted
# WITHOUT covariates (the "no covariates" run of plan 4.6, whose breakpoint and slopes are in
# results/q1/q1_two_lines_fall_sensitivity.csv), so that the lines can be drawn over the raw points they describe.
# Lines are the interrupted regressions of Simonsohn's reg2(): line 1 from the model whose first segment includes
# the breakpoint, drawn for x <= xc; line 2 from the model whose second segment starts at it, drawn for x >= xc.
# The observations themselves are the authors' data, so they are written to a third path outside the repository
# (argument 3), not committed here; anyone can rebuild them from the OSF deposit with this script.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; obsfile <- args[3]
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
q <- read.csv(file.path(here, "results", "q1", "q1_two_lines_fall_sensitivity.csv"))
jobs <- data.frame(study = c("S1", "S1u", "S2", "S2", "S3", "S4", "S5", "S5"),
                   outcome = c("performance", "performance", "inrole", "service", "performance", "performance", "service", "productivity"),
                   control = c("tenure", "tenure", "tenure", "tenure", "tenure", "tenure", "seniority", "seniority"), stringsAsFactors = FALSE)
lines_out <- list(); pts_out <- list()
for (i in seq_len(nrow(jobs))) {
  j <- jobs[i, ]; st <- sub("u$", "", j$study); file <- if (j$study == "S1u") "updated" else "paper"
  d <- if (j$study == "S1u") load_study("S1", dep, "secondary") else load_study(st, dep)
  d <- d[complete.cases(d[, c("safety", j$outcome, j$control)]), ]
  r <- q[q$study == st & q$outcome == j$outcome & q$run == "no covariates" & q$file == file, ]
  x <- d$safety; y <- d[[j$outcome]]
  # breakpoint recomputed exactly (the CSV value is printed to 15 digits, which can move an observation that sits
  # on the breakpoint to the other side); it must agree with the registered result
  xc <- rh_breakpoint(d, j$outcome, "safety")$xc; stopifnot(abs(xc - r$test_xc) < 1e-9)
  v <- cbind(data.frame(y = y), two_lines_vars(x, xc))
  m1 <- lm(y ~ xlow1 + xhigh1 + high1, data = v); m2 <- lm(y ~ xlow2 + xhigh2 + high2, data = v)
  g1 <- seq(min(x), xc, length.out = 50); g2 <- seq(xc, max(x), length.out = 50)
  f1 <- predict(m1, cbind(two_lines_vars(g1, xc))); f2 <- predict(m2, cbind(two_lines_vars(g2, xc)))
  lines_out[[i]] <- rbind(data.frame(study = j$study, outcome = j$outcome, line = 1, x = g1, fit = f1),
                          data.frame(study = j$study, outcome = j$outcome, line = 2, x = g2, fit = f2))
  pts_out[[i]] <- data.frame(study = j$study, outcome = j$outcome, safety = x, y = y)
  stopifnot(abs(coef(m1)[["xlow1"]] - r$test_slope1) < 1e-6, abs(coef(m2)[["xhigh2"]] - r$test_slope2) < 1e-6)
}
write.csv(do.call(rbind, lines_out), file.path(outdir, "twolines_nocov_lines.csv"), row.names = FALSE)
write.csv(do.call(rbind, pts_out), obsfile, row.names = FALSE)
cat("slopes match the registered results; done\n")
