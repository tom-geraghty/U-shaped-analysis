# KRLS: the settings search of step zero (registered plan, section 3) and the paper's method with its uncertainty (4.5).
#
# Settings. KRLS 1.7 (2026) changed the default kernel width and now warns about dummy columns, so every fit here pins
# the behaviour of the releases current in 2023 (KRLS 1.0-0 and Stata's krls): kernel width as given, exact solution
# (approx = "none"), penalty by leave-one-out unless given, dummies treated as ordinary numeric columns
# (cat_columns = integer(0)). Under these settings KRLS 1.7-1 reproduces 1.0-0 (simulation/checks/, 17 Nov).
#
# Search (plan, section 3, "Settings before conclusions"): the 2023 default (kernel width = number of columns, penalty by
# leave-one-out) and the settings in our existing grid (archive-2026-11-14/code/krls_official_grid.R): widths 1, 2, 4
# and 8 with the penalty by leave-one-out, and width 2 with penalties 0.1, 1, 5, 15 and 50. Nothing else is searched.
# The best setting is the one matching the largest share of published dots within two pixels; ties are broken by the
# smaller median distance from each published dot to its nearest recomputed point. Both rules are fixed here, before
# any data are opened. The controls are those the figure captions state; they are an input, not searched.
#
# Pointwise standard errors (4.5). KRLS reports a standard error for the average effect and for each fitted value, but
# not for each pointwise effect. krls_pointwise_se() applies the package's own variance formula (the one it uses for the
# average effect, krls.R lines 455-460 in 1.7-1) to each observation. The tests check that it reproduces the package's
# pointwise effects and its standard error for the average exactly.

load_krls <- function() {
  if (!requireNamespace("KRLS", quietly = TRUE)) stop("Install KRLS 1.7-1 (see the repository README).")
  invisible(TRUE)
}

krls_settings <- function(k) {
  s <- rbind(
    data.frame(setting = "2023 default", sigma = k, lambda = NA_real_),
    data.frame(setting = paste0("grid: width ", c(1, 2, 4, 8), ", penalty by leave-one-out"), sigma = c(1, 2, 4, 8), lambda = NA_real_),
    data.frame(setting = paste0("grid: width 2, penalty ", c(0.1, 1, 5, 15, 50)), sigma = 2, lambda = c(0.1, 1, 5, 15, 50)))
  s$key <- paste(s$sigma, s$lambda)
  s
}

fit_krls <- function(X, y, sigma, lambda = NA) {
  load_krls()
  X <- as.matrix(X); storage.mode(X) <- "double"
  args <- list(X = X, y = as.numeric(y), sigma = sigma, approx = "none", print.level = 0, derivative = TRUE, vcov = TRUE)
  if (!is.na(lambda)) args$lambda <- lambda
  if ("cat_columns" %in% names(formals(KRLS::krls))) args$cat_columns <- integer(0)
  if ("lambda_method" %in% names(formals(KRLS::krls)) && is.na(lambda)) args$lambda_method <- "loo"
  suppressMessages(do.call(KRLS::krls, args))
}

# Standard error of each pointwise effect of column k, by the package's own formula.
krls_pointwise_se <- function(fit, k = 1) {
  Xs <- if (!is.null(fit$X_proc)) fit$X_proc else scale(fit$X)
  n <- nrow(Xs); distk <- outer(Xs[, k], Xs[, k], "-")
  L <- distk * fit$K
  x_sd <- sd(fit$X[, k]); y_sd <- sd(fit$y)
  vc <- fit$vcov.c / y_sd^2                                         # back to the standardised scale the package works in
  LV <- L %*% vc
  v <- (2 / fit$sigma)^2 * rowSums(LV * L)
  list(effect = as.numeric((-2 / fit$sigma) * L %*% fit$coeffs) * y_sd / x_sd,
       se = sqrt(pmax(v, 0)) * y_sd / x_sd,
       var_average = (2 / fit$sigma)^2 * as.numeric(crossprod(rowSums(L), vc %*% rowSums(L))) / n^2 * (y_sd / x_sd)^2)
}

# Distance in pixels from each published dot to its nearest recomputed point (the larger of the two axes, so that
# "within two pixels" here means the same as in match_dots()).
dot_distances <- function(x, y, dots) {
  dx <- abs(outer(dots$x, x, "-")) / dots$x_per_px[1]
  dy <- abs(outer(dots$y, y, "-")) / dots$y_per_px[1]
  apply(pmax(dx, dy), 1, min)
}

# Search the registered settings. `variants` is a named list of data sets, each list(X = matrix, y = vector), with the
# safety score in column 1 of X: usually one ("as published"), two for Study 4 (all 82 units; the two lowest omitted),
# since the caption leaves open which sample the dots were fitted on. Returns every fit tried, the best and its fit.
krls_search <- function(variants, dots, tol_px = 2) {
  if (!is.list(variants[[1]])) variants <- list("as published" = variants)
  rows <- list(); fits <- list()
  for (vn in names(variants)) {
    v <- variants[[vn]]; X <- as.matrix(v$X)
    s <- krls_settings(ncol(X)); done <- list()
    for (i in seq_len(nrow(s))) {
      if (is.null(done[[s$key[i]]])) done[[s$key[i]]] <- fit_krls(X, v$y, s$sigma[i], s$lambda[i])
      f <- done[[s$key[i]]]; pw <- f$derivatives[, 1]
      m <- match_dots(X[, 1], pw, dots, tol_px)
      dd <- dot_distances(X[, 1], pw, dots)
      rows[[length(rows) + 1]] <- data.frame(sample = vn, setting = s$setting[i], sigma = s$sigma[i],
        lambda_set = s$lambda[i], lambda_used = f$lambda, share_matched = m$share_matched, n_published = m$n_published,
        n_recomputed = m$n_recomputed, median_px = median(dd), average_effect = f$avgderivatives[1, 1],
        se_average = sqrt(f$var.avgderivatives[1, 1]))
      fits[[length(rows)]] <- f
    }
  }
  tab <- do.call(rbind, rows)
  o <- order(-tab$share_matched, tab$median_px)
  tab$rank <- match(seq_len(nrow(tab)), o)
  best <- o[1]
  list(table = tab[o, ], best = tab[best, ], fit = fits[[best]],
       data = variants[[tab$sample[best]]])
}

# 4.5: the paper's method with its uncertainty. Pointwise effects with standard errors and 95% intervals, the fitted
# values with their band, the average effect, and the smoothed line through the pointwise effects (lowess, span 0.8,
# Stata's default; the paper does not state its span).
krls_uncertainty <- function(fit, k = 1, span = 0.8) {
  pse <- krls_pointwise_se(fit, k)
  x <- fit$X[, k]; z <- qnorm(0.975)
  fse <- sqrt(pmax(diag(fit$vcov.fitted), 0))
  pts <- data.frame(x = x, effect = fit$derivatives[, k], se = pse$se,
                    lo = fit$derivatives[, k] - z * pse$se, hi = fit$derivatives[, k] + z * pse$se,
                    fitted = as.numeric(fit$fitted), fitted_lo = as.numeric(fit$fitted) - z * fse,
                    fitted_hi = as.numeric(fit$fitted) + z * fse)
  pts <- pts[order(pts$x), ]
  l <- lowess(pts$x, pts$effect, f = span, iter = 0)
  top <- pts$x >= max(pts$x) - 1e-9
  list(points = pts,
       average = c(effect = unname(fit$avgderivatives[1, k]), se = unname(sqrt(fit$var.avgderivatives[1, k]))),
       line = data.frame(x = l$x, y = l$y),
       line_end = tail(l$y, 1),
       top_scores = data.frame(n = sum(top), share_negative = mean(pts$effect[top] < 0),
                               share_interval_below_zero = mean(pts$hi[top] < 0)),
       settings = c(sigma = fit$sigma, lambda = fit$lambda))
}

# ---- Proposed extension (not yet registered; see README): a continuous search over width and penalty ----------------
# The registered grid is coarse. On made-up data, a figure drawn at width 2.2 (or width 2 with penalty 3) is matched at
# under half its dots by every grid setting, with the data unchanged. And the penalty chosen by leave-one-out is
# numerically fragile (KRLS 1.7-1 NEWS: the objective is nearly flat, so different maths libraries pick different
# values), so Stata in 2023 and R today may pick different penalties from the same data. A continuous search over
# width and penalty removes both problems. Two free settings cannot make hundreds of dots fall within two pixels if
# the data differ; tests/test_krls.R checks that on altered data.

# Pointwise effects of column k for one width and many penalties, by the package's own algebra (standardise X and y,
# Gaussian kernel, (K + lambda I) c = y). One eigen-decomposition per width makes each penalty nearly free.
krls_effects_fast <- function(X, y, sigma, lambdas, k = 1) {
  X <- as.matrix(X); Xs <- scale(X); ys <- (y - mean(y)) / sd(y)
  D2 <- as.matrix(dist(Xs))^2
  K <- exp(-D2 / sigma)
  e <- eigen(K, symmetric = TRUE); Vty <- crossprod(e$vectors, ys)
  L <- outer(Xs[, k], Xs[, k], "-") * K
  LV <- L %*% e$vectors
  sapply(lambdas, function(l) as.numeric(LV %*% (Vty / (e$values + l)))) * (-2 / sigma) * sd(y) / sd(X[, k])
}

krls_search_continuous <- function(variants, dots, tol_px = 2,
                                   sigmas = exp(seq(log(0.25), log(32), length.out = 36)),
                                   lambdas = exp(seq(log(1e-3), log(1e3), length.out = 61)), refine = TRUE) {
  if (!is.list(variants[[1]])) variants <- list("as published" = variants)
  score <- function(x, pw) { dd <- dot_distances(x, pw, dots); c(share = mean(dd <= tol_px), median_px = median(dd)) }
  run <- function(X, y, sg, lm) {
    out <- NULL
    for (s in sg) { E <- krls_effects_fast(X, y, s, lm)
      out <- rbind(out, cbind(sigma = s, lambda = lm, t(apply(E, 2, function(pw) score(X[, 1], pw))))) }
    as.data.frame(out)
  }
  res <- NULL
  for (vn in names(variants)) {
    X <- as.matrix(variants[[vn]]$X); y <- variants[[vn]]$y
    r <- run(X, y, sigmas, lambdas)
    if (refine) for (w in c(1, 0.25)) {                               # two passes, each finer than the last
      b <- r[order(-r$share, r$median_px)[1], ]
      r <- rbind(r, run(X, y, b$sigma * exp(w * seq(-0.15, 0.15, length.out = 11)), b$lambda * exp(w * seq(-0.4, 0.4, length.out = 17))))
    }
    res <- rbind(res, data.frame(sample = vn, r))
  }
  res <- res[order(-res$share, res$median_px), ]
  best <- res[1, ]
  v <- variants[[best$sample]]
  fit <- fit_krls(v$X, v$y, best$sigma, best$lambda)                 # confirm with the package itself
  m <- match_dots(as.matrix(v$X)[, 1], fit$derivatives[, 1], dots, tol_px)
  list(best = cbind(best, share_confirmed = m$share_matched), top = head(res, 10), fit = fit, data = v)
}
