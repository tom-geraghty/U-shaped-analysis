# Stata's lowess, as its manual documents it (lowess, default bwidth .8; graph twoway lowess): for each point, a
# centred subset of N x bwidth observations by rank, truncated at the ends of the data; tricube weights on distance in
# x within the subset; a weighted local linear fit; no robustness iterations. Written 17 December 2026 after an
# independent audit showed the published KRLS lines follow this rule, not R's lowess (reanalysis/results/lowess_check).
# Ties in x are ordered stably, as in the audit's Python version; Stata's own tie order may differ.
# Returns list(x, y) sorted by x, like R's lowess().
stata_lowess <- function(x, y, bw = 0.8) {
  o <- order(x, method = "radix"); x <- x[o]; y <- y[o]; n <- length(x); k <- floor((n * bw - 0.5) / 2); out <- numeric(n)
  for (i in seq_len(n)) {
    lo <- max(1, i - k); hi <- min(n, i + k); dx <- x[lo:hi] - x[i]; yy <- y[lo:hi]; dl <- 1.0001 * max(abs(dx))
    w <- if (dl > 0) (1 - (abs(dx) / dl)^3)^3 else rep(1, length(dx))
    s0 <- sum(w); s1 <- sum(w * dx); s2 <- sum(w * dx * dx); t0 <- sum(w * yy); t1 <- sum(w * dx * yy); det <- s0 * s2 - s1 * s1
    out[i] <- if (det > 1e-15) (s2 * t0 - s1 * t1) / det else t0 / s0
  }
  list(x = x, y = out)
}
# The value at the highest x only (what the simulations need), without smoothing every point.
stata_lowess_end <- function(x, y, bw = 0.8) {
  o <- order(x, method = "radix"); x <- x[o]; y <- y[o]; n <- length(x); k <- floor((n * bw - 0.5) / 2)
  lo <- max(1, n - k); dx <- x[lo:n] - x[n]; yy <- y[lo:n]; dl <- 1.0001 * max(abs(dx))
  w <- if (dl > 0) (1 - (abs(dx) / dl)^3)^3 else rep(1, length(dx))
  s0 <- sum(w); s1 <- sum(w * dx); s2 <- sum(w * dx * dx); t0 <- sum(w * yy); t1 <- sum(w * dx * yy); det <- s0 * s2 - s1 * s1
  if (det > 1e-15) (s2 * t0 - s1 * t1) / det else t0 / s0
}
