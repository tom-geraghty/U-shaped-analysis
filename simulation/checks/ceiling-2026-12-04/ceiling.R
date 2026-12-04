# Does bunching at the top of the scales change how often KRLS draws a fall that is not there? (4 Dec 2026)
# Study 1 stand-in as in simulation/study1_official_perrun.R (N 474, published means, SDs and correlations; KRLS at the
# 2023 defaults; lowess span 0.8 read at the top score). Seven conditions, PAIRED: every condition in a run uses the
# same random draws, so differences between conditions are not sampling noise.
#   base        normal safety scores; performance rounded and clipped at 5, mean and SD as the paper's Table 1 (about 7% at the maximum)
#   perf10/13   performance ratings bunched at the top so that about 10% / 13% sit at the maximum of 5,
#               still with the published mean and SD (3.695, 0.752), which cap the share at about 16%
#   safeHigh    safety scores skewed so people bunch towards the top (same mean and SD as Table 1)
#   safeLow     safety scores skewed the other way: a long, sparse top end (same mean and SD)
#   safeDots    safety scores drawn from the positions of the dots in the paper's Figure 1 (hidden dots are missed)
#   dots+perf13 safeDots with perf13
# Run from the repository root: Rscript simulation/checks/ceiling-2026-12-04/ceiling.R <runs> <seed>
suppressMessages({library(KRLS); library(parallel)})
a <- commandArgs(trailingOnly = TRUE); reps <- as.integer(a[1]); seed <- as.integer(a[2]); set.seed(seed)
out_dir <- "simulation/checks/ceiling-2026-12-04"
z01 <- function(v) (v - mean(v)) / sd(v)
N <- 474; mu <- 3.335; sdx <- .751; rho <- -.17; peak <- 4.75; ymu <- 3.695; ysd <- .752
clip <- function(v, lo = 1, hi = 5) pmin(pmax(v, lo), hi)
big <- qnorm(ppoints(200001))
skew <- function(z, k) { s <- sign(k) * exp(k * z); m <- mean(sign(k) * exp(k * big)); s0 <- sd(sign(k) * exp(k * big)); (s - m) / s0 }   # k < 0: bunched high
# performance: the upper half of the underlying scores is stretched by a factor c, then ratings are rounded and clipped at 5,
# so more people hit the maximum. a and b are solved so the rating keeps the published mean and SD. With those two
# figures fixed, this family cannot put more than about 16% of people at the maximum (c = 30 gives 16.4%).
gfun <- function(l, c) ifelse(l > 0, c * l, l)
yraw <- function(l, c, ab) clip(round((ab[1] + ab[2] * gfun(l, c)) * 4) / 4)
calib <- function(c) optim(c(3.7, .6), function(ab) { y <- yraw(big, c, ab); (mean(y) - ymu)^2 + (sd(y) - ysd)^2 }, control = list(reltol = 1e-14))$par
ycal <- list(base = list(k = 1, ab = calib(1)), perf10 = list(k = 1.5, ab = calib(1.5)), perf13 = list(k = 3, ab = calib(3)))
for (n in names(ycal)) { y <- yraw(big, ycal[[n]]$k, ycal[[n]]$ab); cat(sprintf("calibration %s: stretch %.1f, mean %.3f, sd %.3f, at maximum %.1f%%\n", n, ycal[[n]]$k, mean(y), sd(y), 100 * mean(y == 5))) }
dots <- read.csv("reanalysis/data/published_dots.csv"); dx <- round(dots$x[dots$study == "S1"] / 0.05) * 0.05
cat(sprintf("Figure 1 dots: %d, mean %.3f, sd %.3f, share at 4.5 or above %.1f%% (Table 1: mean %.3f, sd %.3f)\n", length(dx), mean(dx), sd(dx), 100 * mean(dx >= 4.5), mu, sdx))
xgen <- list(
  normal = function(z) clip(round((mu + sdx * z) * 7) / 7),
  high   = function(z) clip(round((mu + sdx * skew(z, -0.5)) * 7) / 7),
  low    = function(z) clip(round((mu + sdx * skew(z, 0.5)) * 7) / 7),
  dots   = function(z) as.numeric(quantile(dx, pnorm(z), type = 1)))
conds <- list(base = c("normal", "base"), perf10 = c("normal", "perf10"), perf13 = c("normal", "perf13"), safeHigh = c("high", "base"),
              safeLow = c("low", "base"), safeDots = c("dots", "base"), "dots+perf13" = c("dots", "perf13"))
truths <- list("straight line" = list(f = function(x) x, r = .26), "paper's reading (peak, then fall)" = list(f = function(x) -(x - peak)^2, r = .273))
draws <- lapply(seq_len(reps), function(i) list(z = rnorm(N), et = rnorm(N), ey = rnorm(N)))
one <- function(i) { d <- draws[[i]]; res <- NULL
  for (cn in names(conds)) { x <- xgen[[conds[[cn]][1]]](d$z); t <- rho * z01(x) + sqrt(1 - rho^2) * d$et; yc <- ycal[[conds[[cn]][2]]]
    for (tn in names(truths)) { tr <- truths[[tn]]
      lat <- tr$r * z01(tr$f(x)) + sqrt(1 - tr$r^2) * d$ey; y <- yraw(z01(lat), yc$k, yc$ab)
      f <- krls(X = cbind(x, t), y = y, sigma = 2, approx = "none", print.level = 0)
      l8 <- lowess(x, f$derivatives[, 1], f = .8, iter = 0)
      res <- rbind(res, data.frame(run = i, condition = cn, truth = tn, e8 = tail(l8$y, 1), cor = cor(x, y), y_at_max = mean(y == 5),
                                   x_top = mean(x >= 4.5), x_max = max(x), x_mean = mean(x), x_sd = sd(x), y_mean = mean(y), y_sd = sd(y))) } }
  res }
all <- do.call(rbind, mclapply(seq_len(reps), one, mc.cores = 2))
write.csv(all, sprintf("%s/perrun_seed%d.csv", out_dir, seed), row.names = FALSE)
all$condition <- factor(all$condition, names(conds))
s <- aggregate(cbind(neg = e8 < 0, cor, y_at_max, x_top, x_max, x_mean, x_sd, y_mean, y_sd) ~ condition + truth, all, mean)
s$runs <- reps; print(format(s, digits = 3), row.names = FALSE)
