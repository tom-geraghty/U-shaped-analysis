# COPY made 17 December 2026 of hybrid-test/run.R, changed only to add Stata's lowess endpoint beside R's from the same
# fits (columns end_slope_stata, plot_fall_stata; see simulation/STATA-LOWESS-PLAN.md, stage 5). Usage as run.R, with
# data/safety_scores.csv (built by data/extract_safety.R) as the safety file.
# Hybrid test: real safety scores, synthetic outcome. Follows hybrid-test/PLAN.md (commit 204fe8c), written before the data were opened.
# Usage: Rscript run.R <safety.csv, one column "safety"> <output dir> [outcomes per truth, default 200]
# The safety scores are not in this repository (licence CC BY-NC-SA 4.0). Build the file from Zenodo 10.5281/zenodo.10092333:
# safety = mean of ContinuousImprovementPS1, PS2, PS3 in "Data/8. Aggregated (Interaction Terms).sav".
suppressMessages(library(KRLS))
a <- commandArgs(trailingOnly = TRUE); xfile <- a[1]; odir <- a[2]; REPS <- if (length(a) > 2) as.integer(a[3]) else 200L
dir.create(odir, showWarnings = FALSE, recursive = TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1])))
v <- file.path(here, "..", "reanalysis", "vendor", "statuser")
for (f in c("message2.R", "validate.R", "twolines.R")) source(file.path(v, f))   # Simonsohn's own two-lines code, vendored unchanged
source(file.path(here, "..", "simulation", "stata_lowess.R"))

X <- read.csv(xfile)$safety
stopifnot(length(X) == 161, abs(mean(X) - 5.54) <= .03, abs(sd(X) - .66) <= .03)   # the plan's advance check

TRUTHS <- c(straight = "straight line", flat = "rises then flat above the mean", fall = "real fall above the 97.5th percentile")
shape <- function(x, truth, xm, k) switch(truth, straight = x, flat = pmin(x, xm), fall = ifelse(x <= k, x, k - (x - k)))
XM <- mean(X); K <- unname(quantile(X, .975)); SDX <- sd(X)
noise_sd <- function(r2) SDX * sqrt((1 - r2) / r2)       # slope 1; the straight-line truth then explains r2 of the variance

one <- function(x, y, keep_curve = FALSE) {               # the reading, as in known-answer/run.R
  f <- krls(X = matrix(x, ncol = 1), y = y, sigma = 1, approx = "none", print.level = 0)
  pw <- f$derivatives[, 1]; l8 <- lowess(x, pw, f = .8, iter = 0); e8 <- tail(l8$y, 1)
  q <- summary(lm(y ~ x + I(x^2)))$coefficients; pk <- -q[2, 1] / (2 * q[3, 1])
  quad <- q[3, 1] < 0 && q[3, 4] < .05 && pk > min(x) && pk < max(x)
  tl <- tryCatch(twolines(y ~ x, graph = 0, data = data.frame(x = x, y = y), quiet = TRUE), error = function(e) NULL)
  s8 <- stata_lowess_end(x, pw)
  r <- c(n = length(x), cor = cor(x, y), end_slope = e8, plot_fall = as.numeric(e8 < 0), end_slope_stata = s8, plot_fall_stata = as.numeric(s8 < 0), quad_inverted_u = as.numeric(quad),
         twolines_fall = if (is.null(tl)) NA else as.numeric(tl$b1 > 0 && tl$p1 < .05 && tl$b2 < 0 && tl$p2 < .05),
         twolines_second_neg = if (is.null(tl)) NA else as.numeric(tl$b2 < 0 && tl$p2 < .05))
  if (keep_curve) list(r = r, x = x, pw = pw, l8 = l8) else r
}

rows <- list(); noise <- list()
for (cfg in list(c(501, .10), c(502, .05), c(503, .25))) { set.seed(cfg[1]); s <- noise_sd(cfg[2])
  for (tr in names(TRUTHS)) for (i in seq_len(REPS)) { e <- rnorm(length(X), 0, s); y <- shape(X, tr, XM, K) + e
    if (cfg[1] == 501 && tr == "straight") noise[[i]] <- e
    rows[[length(rows) + 1]] <- data.frame(set = "all 161 teams", seed = cfg[1], r2 = cfg[2], truth = tr, run = i, t(one(X, y))) } }
set.seed(504); s <- noise_sd(.10)
for (i in seq_len(REPS)) { x <- X[sample(length(X), 82)]; y <- x + rnorm(82, 0, s)
  rows[[length(rows) + 1]] <- data.frame(set = "82 of the 161 teams", seed = 504, r2 = .10, truth = "straight", run = i, t(one(x, y))) }
R <- do.call(rbind, rows); write.csv(R, file.path(odir, "per_run.csv"), row.names = FALSE)

wil <- function(k, n) { p <- k / n; z <- 1.96; c((p + z^2 / (2 * n) - z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2))) / (1 + z^2 / n),
                                                  (p + z^2 / (2 * n) + z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2))) / (1 + z^2 / n)) }
fmt <- function(v) { v <- v[!is.na(v)]; k <- sum(v); n <- length(v); w <- 100 * wil(k, n); sprintf("%3d of %3d = %5.1f%% (%2.0f to %2.0f)", k, n, 100 * k / n, w[1], w[2]) }
sink(file.path(odir, "summary.txt"), split = TRUE)
cat("HYBRID TEST: real team safety scores (Verwijs and Russo, Zenodo 10.5281/zenodo.10092333), synthetic outcome\n\n")
cat(sprintf("Safety scores: %d teams, mean %.3f, SD %.3f, min %.2f, max %.2f, skewness %.2f\n", length(X), mean(X), sd(X), min(X), max(X), mean((X - mean(X))^3) / sd(X)^3))
cat("  quantiles 2.5 / 25 / 50 / 75 / 97.5 %:", sprintf("%.2f", quantile(X, c(.025, .25, .5, .75, .975))), "\n")
cat(sprintf("  teams at or above 6.5: %d; above the 97.5th percentile (%.2f): %d; distinct values: %d\n", sum(X >= 6.5), K, sum(X > K), length(unique(round(X, 4)))))
h <- hist(X, breaks = seq(floor(min(X) * 2) / 2, ceiling(max(X) * 2) / 2, .5), plot = FALSE)
for (j in seq_along(h$counts)) cat(sprintf("  %.1f to %.1f  %3d %s\n", h$breaks[j], h$breaks[j + 1], h$counts[j], strrep("#", h$counts[j])))
cat("\nShare of datasets where each method showed a fall (95% Wilson interval)\n")
cat("plot = the lowess line through the KRLS slopes is below zero at the highest safety score\n")
cat("two-lines = first line positive and second line negative, both p < .05; squared term = negative, p < .05, turning point inside the data\n\n")
for (st in unique(R$set)) for (r2 in unique(R$r2[R$set == st])) { cat(sprintf("%s; straight line explains %.0f%% of variance\n", st, 100 * r2))
  for (tr in unique(R$truth[R$set == st & R$r2 == r2])) { d <- R[R$set == st & R$r2 == r2 & R$truth == tr, ]
    cat(sprintf("  %-38s plot %s | Stata plot %s | two-lines %s | squared term %s\n", TRUTHS[tr], fmt(d$plot_fall), fmt(d$plot_fall_stata), fmt(d$twolines_fall), fmt(d$quad_inverted_u))) }
  cat("\n") }
sink()

# typical and worst plot for the straight-line truth at 10%, all teams: typical = median end value of the line, worst = lowest
d <- R[R$set == "all 161 teams" & R$seed == 501 & R$truth == "straight", ]
pick <- c(typical = which.min(abs(d$end_slope - median(d$end_slope))), worst = which.min(d$end_slope))
cv <- do.call(rbind, lapply(names(pick), function(w) { o <- one(X, X + noise[[pick[w]]], TRUE)
  stopifnot(abs(o$r["end_slope"] - d$end_slope[pick[w]]) < 1e-9)
  data.frame(which = w, run = pick[w], x = o$x, slope = o$pw, line_x = o$l8$x[order(order(o$x))], line_y = o$l8$y[order(order(o$x))]) }))
write.csv(cv, file.path(odir, "typical_and_worst_curves.csv"), row.names = FALSE)
