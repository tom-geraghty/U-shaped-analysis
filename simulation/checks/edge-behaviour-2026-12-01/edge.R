# What KRLS does at the top of a straight line (60 runs, Study 1 shape, 2023 default settings). Written 1 Dec 2026 to answer
# the point that kernel smoothing pulls extreme values towards the local average rather than the overall mean.
# Run from the repository root: Rscript simulation/checks/edge-behaviour-2026-12-01/edge.R
source("reanalysis/R/common.R"); load_reanalysis()
out <- NULL
for (s in 1:60) {
  d <- simulate_study("S1", "straight", seed = 1000 + s)
  X <- cbind(safety = d$safety, tenure = d$tenure); y <- d$performance
  f <- fit_krls(X, y, sigma = 2)                         # 2023 default for two columns
  ols <- lm(y ~ safety + tenure, data = data.frame(y, X))
  top <- X[, 1] >= quantile(X[, 1], .975)
  nd <- data.frame(safety = max(X[, 1]), tenure = mean(X[, 2]))
  # KRLS fitted value at the top, holding tenure at its mean
  kfit <- predict(f, newdata = cbind(safety = max(X[, 1]), tenure = mean(X[, 2])))$fit
  out <- rbind(out, c(ols_top = unname(predict(ols, nd)), krls_top = as.numeric(kfit), local_mean_top = mean(y[top]), overall_mean = mean(y),
                      ols_slope = coef(ols)[["safety"]], krls_slope_top = mean(f$derivatives[top, 1]),
                      share_top_negative = mean(f$derivatives[top, 1] < 0)))
}
m <- colMeans(out); print(round(m, 3))
cat("runs where the average slope at the top is negative:", mean(out[, "krls_slope_top"] < 0), "\n")
cat("KRLS top value below the straight line in", mean(out[, "krls_top"] < out[, "ols_top"]), "of runs\n")
