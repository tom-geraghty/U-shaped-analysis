# Data for the lay report of 4 Dec 2026: one made-up Study 1-shaped dataset with a straight-line truth,
# the KRLS plot of it (2023 default settings), and the fitted curve against the straight line.
# The dataset shown is chosen by a rule fixed before looking: of seeds 1 to 25, the one whose smoothed line ends
# at the median value. Run from the repository root: Rscript report-2026-12-04/make_data.R
source("reanalysis/R/common.R"); load_reanalysis()
ends <- sapply(1:25, function(s) { d <- simulate_study("S1", "straight", seed = s)
  f <- fit_krls(cbind(safety = d$safety, tenure = d$tenure), d$performance, sigma = 2); krls_uncertainty(f)$line_end })
seed <- order(ends)[13]
cat("line ends, 25 seeds: negative in", sum(ends < 0), "of 25; median", round(median(ends), 4), "; chosen seed", seed, "\n")
d <- simulate_study("S1", "straight", seed = seed)
X <- cbind(safety = d$safety, tenure = d$tenure); y <- d$performance
cat("n", nrow(d), "r(safety, performance)", round(cor(d$safety, y), 3), "\n")
f <- fit_krls(X, y, sigma = 2); u <- krls_uncertainty(f)
ols <- lm(performance ~ safety + tenure, data = d)
cat("OLS slope", round(coef(ols)[["safety"]], 3), " share of dots below zero", round(mean(u$points$effect < 0), 3), "\n")
# binned means of the raw data (bins of 0.5)
b <- cut(d$safety, seq(1, 5, 0.5), include.lowest = TRUE)
bins <- data.frame(mid = tapply(d$safety, b, mean), mean_perf = tapply(y, b, mean), n = as.integer(table(b)))
print(round(bins, 3))
# fitted curve at tenure mean, against the straight line
g <- seq(min(d$safety), max(d$safety), length.out = 15)
kf <- predict(f, newdata = cbind(safety = g, tenure = mean(d$tenure)))$fit
curve <- data.frame(safety = g, straight_line = predict(ols, data.frame(safety = g, tenure = mean(d$tenure))), krls = as.numeric(kf))
print(round(curve, 3)); cat("overall mean", round(mean(y), 3), "\n")
write.csv(d[c("safety", "performance")], "report-2026-12-04/raw_points.csv", row.names = FALSE)
write.csv(u$points[c("x", "effect")], "report-2026-12-04/krls_dots.csv", row.names = FALSE)
write.csv(u$line, "report-2026-12-04/krls_line.csv", row.names = FALSE)
write.csv(curve, "report-2026-12-04/fitted_curve.csv", row.names = FALSE)
write.csv(bins, "report-2026-12-04/binned_means.csv", row.names = FALSE)
ln <- u$line[!duplicated(u$line$x), ]; print(round(ln[round(seq(1, nrow(ln), length.out = 14)), ], 3))
cat("line crosses zero at", round(approx(rev(ln$y[ln$x > 3.5]), rev(ln$x[ln$x > 3.5]), 0)$y, 2), "\n")
