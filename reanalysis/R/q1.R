# Question 1 (registered plan, section 4): is there a fall at high psychological safety?

# 4.1 Binned means: bins of 0.25 scale points, merged outward from the centre until each holds at least min_n.
binned_means <- function(x, y, width = 0.25, min_n = 10) {
  edges <- seq(floor(min(x) / width) * width, ceiling(max(x) / width) * width + width, by = width)
  b <- cut(x, edges, include.lowest = TRUE, right = FALSE)
  counts <- table(b); lev <- names(counts)
  groups <- as.list(lev)
  # merge sparse end bins inward, then any sparse interior bin into its smaller neighbour
  repeat {
    n <- vapply(groups, function(g) sum(counts[g]), numeric(1))
    if (all(n >= min_n) || length(groups) == 1) break
    i <- which(n < min_n)[1]
    j <- if (i == 1) 2 else if (i == length(groups)) i - 1 else if (n[i - 1] <= n[i + 1]) i - 1 else i + 1
    groups[[min(i, j)]] <- c(groups[[min(i, j)]], groups[[max(i, j)]]); groups[[max(i, j)]] <- NULL
  }
  do.call(rbind, lapply(groups, function(g) {
    yy <- y[b %in% g]; xx <- x[b %in% g]; n <- length(yy); se <- sd(yy) / sqrt(n)
    data.frame(x_lo = min(xx), x_hi = max(xx), x_mean = mean(xx), n = n, mean = mean(yy),
               lo95 = mean(yy) - qt(.975, n - 1) * se, hi95 = mean(yy) + qt(.975, n - 1) * se)
  }))
}

# 4.1 A smooth of the outcome itself, with covariates held at their means (numeric) or reference level (factors).
outcome_smooth <- function(data, y, x, covars = character(0), grid = 200) {
  k <- min(10, length(unique(data[[x]])))
  f <- as.formula(paste0(y, " ~ s(", x, ", bs = 'cr', k = ", k, ")", if (length(covars)) paste(" +", paste(covars, collapse = " + ")) else ""))
  g <- mgcv::gam(f, data = data)
  nd <- data.frame(seq(min(data[[x]]), max(data[[x]]), length.out = grid)); names(nd) <- x
  for (v in covars) nd[[v]] <- if (is.numeric(data[[v]])) mean(data[[v]]) else factor(levels(factor(data[[v]]))[1], levels = levels(factor(data[[v]])))
  p <- predict(g, nd, se.fit = TRUE)
  list(gam = g, curve = data.frame(x = nd[[x]], fit = p$fit, lo95 = p$fit - 1.96 * p$se.fit, hi95 = p$fit + 1.96 * p$se.fit))
}

# 4.4 Size of any fall: fitted peak to the highest observed score, from the smooth, with a cluster bootstrap interval.
fall_size <- function(data, y, x, covars = character(0), cluster = "cluster", B = 999, seed = 1) {
  one <- function(d) { cv <- outcome_smooth(d, y, x, covars)$curve; max(cv$fit) - cv$fit[nrow(cv)] }
  est <- one(data); set.seed(seed)
  cls <- unique(data[[cluster]])
  boot <- replicate(B, {
    pick <- sample(cls, length(cls), TRUE)
    d <- do.call(rbind, lapply(seq_along(pick), function(i) { z <- data[data[[cluster]] == pick[i], ]; z[[cluster]] <- paste0(pick[i], "_", i); z }))
    tryCatch(one(d), error = function(e) NA)
  })
  ci <- quantile(boot, c(.025, .975), na.rm = TRUE); s <- sd(data[[y]])
  data.frame(fall = est, lo95 = ci[[1]], hi95 = ci[[2]], fall_sd = est / s, lo95_sd = ci[[1]] / s, hi95_sd = ci[[2]] / s,
             verdict = if (ci[[1]] > 0.2 * s) "meaningful" else if (ci[[2]] < 0.2 * s) "too small to matter" else "undetermined",
             boot_failed = sum(is.na(boot)))
}
