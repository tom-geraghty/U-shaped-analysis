# Data for the newsletter visuals. Same simulation and settings as report-2026-12-04/make_data.R.
# Run from the repository root: Rscript newsletter-figures/make_data.R
source("reanalysis/R/common.R"); load_reanalysis()
out <- "newsletter-figures"
ends <- numeric(25); lines <- list()
for (s in 1:25) { d <- simulate_study("S1", "straight", seed = s)
  f <- fit_krls(cbind(safety = d$safety, tenure = d$tenure), d$performance, sigma = 2); u <- krls_uncertainty(f)
  ends[s] <- u$line_end
  if (s <= 12) { ln <- u$line[!duplicated(u$line$x), ]; lines[[s]] <- data.frame(seed = s, x = ln$x, y = ln$y) }
}
seed <- order(ends)[13]
cat("ends negative in", sum(ends < 0), "of 25; first 12:", sum(ends[1:12] < 0), "of 12; chosen seed", seed, "\n")
print(round(ends[1:12], 4))
write.csv(do.call(rbind, lines), file.path(out, "twelve_lines.csv"), row.names = FALSE)
d <- simulate_study("S1", "straight", seed = seed)
f <- fit_krls(cbind(safety = d$safety, tenure = d$tenure), d$performance, sigma = 2)
ols <- lm(performance ~ safety + tenure, data = d)
g <- seq(1, 5, length.out = 81)
kf <- predict(f, newdata = cbind(safety = g, tenure = mean(d$tenure)))$fit
write.csv(data.frame(safety = g, straight = predict(ols, data.frame(safety = g, tenure = mean(d$tenure))), krls = as.numeric(kf)),
          file.path(out, "curve81.csv"), row.names = FALSE)
cat("overall mean perf", round(mean(d$performance), 3), " lambda", round(f$lambda, 3), " sigma", f$sigma, " n", nrow(d), "\n")
cat("check vs committed curve: krls at 1 and 5:", round(kf[1], 4), round(kf[81], 4), "\n")
