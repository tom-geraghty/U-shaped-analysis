# Tests for the reanalysis code on made-up data. Run from the repository root:
#   Rscript reanalysis/tests/test_core.R
# Each test prints PASS or FAIL; the script exits non-zero if any fails.
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(name, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", name, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }

# printed_match: precision follows the printed value
check("printed_match within rounding", printed_match(0.25954, 0.2595) && !printed_match(0.25956, 0.2595))
check("printed_match integer-like", printed_match(474, 474) && !printed_match(475, 474))

# Step zero on a made-up Study 1
d1 <- simulate_study("S1", "straight", seed = 11)
cc <- check_counts(d1, published$S1)
check("counts: 474 observations and 11 clusters found", all(cc$match))
check("grid: Study 1 safety on sevenths", check_grid(d1$safety, 7, c(1, 5))$match)
check("grid: a value off the grid is caught", !check_grid(c(d1$safety, 3.33), 7, c(1, 5))$match)
dd <- check_descriptives(d1, published$S1)
check("descriptives: runs and returns one row per statistic", nrow(dd) == 2 * 3 + 3)
d_exact <- d1; d_exact$safety <- (d1$safety - mean(d1$safety)) / sd(d1$safety) * 0.751 + 3.335
check("descriptives: an exact mean and SD are matched", all(subset(dd <- check_descriptives(d_exact, published$S1), check %in% c("safety mean", "safety sd"))$match))

# Dot matching against the published Figure 1 dots
dots <- load_published_dots(); f1 <- subset(dots, figure == "Fig 1 (Study 1, in-role)")
set.seed(3)
m_close <- match_dots(f1$x + runif(nrow(f1), -1, 1) * f1$x_per_px, f1$y + runif(nrow(f1), -1, 1) * f1$y_per_px, f1)
m_far <- match_dots(f1$x + 5 * f1$x_per_px, f1$y + 5 * f1$y_per_px, f1)
check("dots: points within one pixel all match", m_close$share_matched == 1)
check("dots: points shifted five pixels mostly fail", m_far$share_matched < 0.2)

# Cluster-robust t inside the bootstrap equals sandwich::vcovCL's
d1$y <- d1$performance; vv <- two_lines_vars(d1$safety, 4)
dd1 <- cbind(d1, vv); fit <- lm(y ~ xlow1 + xhigh1 + high1 + tenure + cluster, data = dd1)
t_sandwich <- cr1_t(fit, "xlow1", dd1$cluster)
X <- model.matrix(fit); qrX <- qr(X); k <- match("xlow1", colnames(X)); g <- as.integer(dd1$cluster); G <- max(g)
sc <- rowsum(X * as.vector(resid(fit)), g); a <- sc %*% chol2inv(qr.R(qrX))[, k]
t_manual <- coef(fit)[["xlow1"]] / sqrt(G / (G - 1) * (nrow(X) - 1) / (nrow(X) - qrX$rank) * sum(a^2))
check("bootstrap's CR1 formula equals sandwich::vcovCL", abs(t_sandwich - t_manual) < 1e-8)

# Two lines on made-up data: a strong inverted U is found; a straight line is not
du <- simulate_study("S2", "inverted_u", seed = 5, r = 0.6, peak_z = 0.3); du$y <- du$inrole
bp <- rh_breakpoint(du, "y", "safety", c("tenure"))
res_u <- two_lines_cl(du, "y", "safety", bp$xc, c("tenure"), B = 499)
check("two lines: strong inverted U detected", isTRUE(attr(res_u, "inverted_u")))
ds <- simulate_study("S2", "straight", seed = 6, r = 0.4); ds$y <- ds$inrole
bp_s <- rh_breakpoint(ds, "y", "safety", c("tenure"))
res_s <- two_lines_cl(ds, "y", "safety", bp_s$xc, c("tenure"), B = 499)
check("two lines: straight line not called an inverted U", !isTRUE(attr(res_s, "inverted_u")))

# Few clusters: the wild bootstrap is used (Study 1 has 11)
bp1 <- rh_breakpoint(d1, "y", "safety", c("tenure", "cluster"))
res1 <- two_lines_cl(d1, "y", "safety", bp1$xc, c("tenure", "cluster"), B = 499)
old <- options(warn = 2)
check("breakpoint: long covariate lists do not trigger the dropped-formula warning (patched twolines)",
      is.numeric(tryCatch(rh_breakpoint(d1, "y", "safety", c("tenure", "cluster"))$xc, error = function(e) NA_character_)))
options(old)
check("few clusters: wild bootstrap p reported", all(!is.na(res1$p_wild_bootstrap)))
check("unit means: runs", is.numeric(two_lines_unit_means(d1, "y", "safety")$xc))

# 4.1 and 4.4
bm <- binned_means(d1$safety, d1$y)
check("binned means: every bin has at least 10", all(bm$n >= 10) && sum(bm$n) == nrow(d1))
fs <- fall_size(d1, "y", "safety", c("tenure"), B = 99)
check("fall size: returns an estimate, interval and verdict", is.finite(fs$fall) && fs$verdict %in% c("meaningful", "too small to matter", "undetermined"))

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
