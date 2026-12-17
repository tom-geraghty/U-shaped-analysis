# Hypothesis 2 without the 20-observation minimum, 17 December 2026. EXPLORATORY: committed before it was run, at Tom's
# request, so that nobody can say the minimum decided the result. The registered verdict (not testable) stands.
# Same decision rule as plan 5.4 (q2_decision): in the low third of accountability and above the whole-sample median of
# safety, is the slope of performance on safety negative at p < .05? Covariates, clusters, bootstrap and seed as the
# registered run (run/q2_2026-12-17.R); min_corner set to 0. Also reported: the slope's CR1 standard error and 95%
# interval in the test sample, and roughly the smallest slope the test could pick up most of the time (2.8 x SE, the
# usual 80%-power rule of thumb for a two-sided test at 5%). For Study 5 the same is run with year effects added.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
B <- 9999; seed <- 20261217
jobs <- list(list("S3", "performance", c("tenure", "cluster"), "registered covariates"),
             list("S4", "performance", c("tenure", "cluster"), "registered covariates"),
             list("S5", "service", c("seniority", "cluster"), "registered covariates"),
             list("S5", "productivity", c("seniority", "cluster"), "registered covariates"),
             list("S5", "service", c("cluster", "yearf"), "store and year effects (exploratory)"),
             list("S5", "productivity", c("cluster", "yearf"), "store and year effects (exploratory)"))
out <- list()
for (j in jobs) {
  st <- j[[1]]; y <- j[[2]]; cv <- j[[3]]
  d <- load_study(st, dep); if (st == "S5") d$yearf <- factor(d$year)
  d <- d[complete.cases(d[, c("safety", "accountability", y, setdiff(cv, "yearf"))]), ]
  r <- q2_decision(d, y, covars = cv, cluster = "cluster", B = B, seed = seed, min_corner = 0, corner = "thirds")
  sub <- d[thirds(d$accountability) == 1 & d$safety > median(d$safety), , drop = FALSE]
  keep <- cv[vapply(cv, function(v) length(unique(sub[[v]])) > 1, logical(1))]
  fit <- lm(as.formula(paste(y, "~", paste(c("safety", keep), collapse = " + "))), data = sub)
  G <- length(unique(sub$cluster)); se <- sqrt(cr1_vcov(fit, sub$cluster)["safety", "safety"]); b <- coef(fit)[["safety"]]
  out[[length(out) + 1]] <- cbind(study = st, outcome = y, model = j[[4]], r,
    se_cr1 = se, lo95 = b - qt(.975, G - 1) * se, hi95 = b + qt(.975, G - 1) * se, detectable_80 = 2.8 * se,
    outcome_sd = sd(d[[y]]), slope_in_outcome_sd = b / sd(d[[y]]))
}
A <- do.call(rbind, out); write.csv(A, file.path(outdir, "q2_without_minimum.csv"), row.names = FALSE)
print(format(A[, c("study", "outcome", "model", "corner_thirds", "n_test", "clusters_test", "slope", "p", "p_method", "verdict", "lo95", "hi95", "detectable_80")], digits = 3), row.names = FALSE)
cat("done\n")
