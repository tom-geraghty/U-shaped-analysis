# How often does the paper's chart draw a dip, as the size of a real fall at the top grows? 18 December 2026.
# Exploratory, prompted by a red-team reading of the narrative article. Not part of any registered plan.
#
# Data shaped like the paper's Study 1, as in study1_official_perrun_stata.R (474 people; safety on a 1-to-5 grid of
# sevenths, mean 3.335, SD 0.751; tenure correlated -0.17 with safety; performance rounded to quarters, 1 to 5, SD
# about 0.752). The difference is the truth, which here is set directly in performance points so that the size of the
# fall is known exactly:
#   below 4.75: a straight-line rise of B points per point of safety (B = 0.26, the straight-line slope implied by the
#               paper's correlation of .26 between safety and performance);
#   above 4.75: a straight-line fall, steep enough that performance drops by F points between 4.75 and 5.0.
# F = 0 is a straight line that levels off at 4.75 (no fall). The other sizes run from the fall our main simulation
# built in (about 0.006) and the fall the paper's own chart implies (0.0184) up to half a point.
# Noise is added so the outcome's SD matches the paper's, then performance is rounded to quarters and kept in 1 to 5.
#
# Each dataset is fitted with KRLS 1.7.1 at the 2023 defaults (sigma = number of columns, exact, LOO), and the paper's
# chart is drawn as Stata's lowess (span 0.8) through the pointwise slopes. "Chart draws a dip" = that line ends below
# zero at the highest safety score, as in the main simulation. Also recorded: the line's end value, and the true and
# observed mean performance of the people above 4.75.
#
# Run: Rscript simulation/fall-size-chart/run_stata.R <reps per size> <seed> [cores]
suppressMessages(library(KRLS)); library(parallel)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1])))
source(file.path(here, "..", "stata_lowess.R"))
a <- commandArgs(trailingOnly = TRUE); reps <- as.integer(a[1]); seed <- as.integer(a[2]); cores <- if (length(a) > 2) as.integer(a[3]) else 1
N <- 474; mu <- 3.335; sdx <- .751; step <- 1 / 7; rho <- -.17; ymean <- 3.695; ysd <- .752; B <- .26; peak <- 4.75
sizes <- c(0, 0.006, 0.0184, 0.05, 0.1, 0.25, 0.5)
truth <- function(x, F) ifelse(x <= peak, B * (x - mu), B * (peak - mu) - F * (x - peak) / (5 - peak))
one <- function(F, i) {
  set.seed(seed * 1000 + round(F * 1e4) * 7 + i)
  z <- rnorm(N); x <- pmin(pmax(round((mu + sdx * z) / step) * step, 1), 5)
  t <- rho * z + sqrt(1 - rho^2) * rnorm(N)
  m <- truth(x, F); e <- sqrt(max(ysd^2 - var(m), .01)) * rnorm(N)
  y <- pmin(pmax(round((ymean + m - mean(m) + e) * 4) / 4, 1), 5)
  f <- krls(X = cbind(x, t), y = y, sigma = 2, approx = "none", print.level = 0)
  end <- stata_lowess_end(x, f$derivatives[, 1])
  top <- x > peak
  c(F = F, run = i, end = end, dip = as.numeric(end < 0), n_top = sum(top), cor = cor(x, y),
    true_fall_top = mean(truth(x[top], F)) - truth(peak, F), obs_top_minus_band = mean(y[top]) - mean(y[x > 4.25 & x <= peak]))
}
jobs <- expand.grid(i = seq_len(reps), F = sizes)
res <- do.call(rbind, mclapply(seq_len(nrow(jobs)), function(k) one(jobs$F[k], jobs$i[k]), mc.cores = cores))
res <- as.data.frame(res)
write.csv(res, sprintf("perrun_seed%d.csv", seed), row.names = FALSE)
s <- do.call(rbind, lapply(split(res, res$F), function(d) data.frame(fall_points = d$F[1], runs = nrow(d), dip_pct = 100 * mean(d$dip),
        dip_lo95 = 100 * binom.test(sum(d$dip), nrow(d))$conf.int[1], dip_hi95 = 100 * binom.test(sum(d$dip), nrow(d))$conf.int[2],
        median_end = median(d$end), mean_cor = mean(d$cor), mean_n_top = mean(d$n_top))))
write.csv(s, sprintf("summary_seed%d.csv", seed), row.names = FALSE)
print(s, digits = 3, row.names = FALSE)
