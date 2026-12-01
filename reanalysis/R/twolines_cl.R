# The two-lines test (registered plan, section 4.2) with errors clustered on the unit (decision 7).
#
# The breakpoint is chosen by Simonsohn's own Robin Hood procedure: we call twolines() from his statuser package
# (version 0.4.1, vendored unchanged in reanalysis/vendor/statuser, GPL-3) and take its breakpoint xc. His function
# uses heteroskedasticity-robust (HC3) errors, which assume independent observations. We therefore re-estimate the
# two interrupted regressions at that xc, exactly as his reg2() builds them, with cluster-robust (CR1) errors and
# t(G - 1) critical values, and with the restricted wild cluster bootstrap when there are fewer than 50 clusters
# (Cameron and Miller, 2015; six-point weights below ten clusters). Both sets of results are reported.

load_twolines <- function() {
  v <- file.path(reanalysis_dir(), "vendor", "statuser")
  for (f in c("message2.R", "validate.R", "twolines.R")) source(file.path(v, f), local = globalenv())
  invisible(TRUE)
}

# Simonsohn's breakpoint and his own (HC3) result. covars: character vector of column names (factors allowed).
# twolines() holds covariates at their means, which a factor does not have, so factor covariates (the fixed effects)
# are passed to it as numeric 0/1 columns, one per level after the first. The model is the same.
expand_factors <- function(data, covars) {
  keep <- character(0)
  for (v in covars) {
    if (is.factor(data[[v]]) || is.character(data[[v]])) {
      lv <- levels(factor(data[[v]]))[-1]
      for (l in lv) { nm <- make.names(paste0(v, "_", l)); data[[nm]] <- as.numeric(data[[v]] == l); keep <- c(keep, nm) }
    } else keep <- c(keep, v)
  }
  list(data = data, covars = keep)
}

rh_breakpoint <- function(data, y, x, covars = character(0)) {
  ex <- expand_factors(data, covars); data <- ex$data; covars <- ex$covars
  f <- as.formula(paste(y, "~", paste(c(x, covars), collapse = " + ")))
  r <- suppressMessages(twolines(f, data = data, graph = 0, quiet = TRUE))
  list(xc = unname(r$xc), b1 = r$b1, b2 = r$b2, p1 = r$p1, p2 = r$p2, u_sig_hc3 = r$u.sig)
}

# Interrupted-regression variables, as in statuser's reg2(): line 1 includes xc, line 2 starts at xc.
two_lines_vars <- function(xu, xc) {
  data.frame(xlow1 = ifelse(xu <= xc, xu - xc, 0), xhigh1 = ifelse(xu > xc, xu - xc, 0), high1 = as.numeric(xu > xc),
             xlow2 = ifelse(xu < xc, xu - xc, 0), xhigh2 = ifelse(xu >= xc, xu - xc, 0), high2 = as.numeric(xu >= xc))
}

# Cluster-robust t for one coefficient (CR1, as sandwich::vcovCL type "HC1"), with G - 1 degrees of freedom.
cr1_t <- function(fit, coef, cl) {
  V <- sandwich::vcovCL(fit, cluster = cl, type = "HC1")
  unname(coef(fit)[coef] / sqrt(V[coef, coef]))
}

# Restricted wild cluster bootstrap p-value (two-sided) for H0: coef = 0.
wcr_boot_p <- function(fml, data, coef, cl, B = 9999, seed = 1) {
  set.seed(seed)
  fit <- lm(fml, data = data); t0 <- cr1_t(fit, coef, cl)
  fr <- lm(update(fml, as.formula(paste(". ~ . -", coef))), data = data)
  yhat <- fitted(fr); e <- resid(fr); g <- as.integer(factor(cl)); G <- max(g)
  six <- c(-sqrt(1.5), -1, -sqrt(.5), sqrt(.5), 1, sqrt(1.5))
  X <- model.matrix(fit); qrX <- qr(X); k <- match(coef, colnames(X))
  tb <- numeric(B)
  for (b in seq_len(B)) {
    w <- if (G < 10) sample(six, G, TRUE) else sample(c(-1, 1), G, TRUE)
    ys <- yhat + w[g] * e
    bs <- qr.coef(qrX, ys); rs <- ys - X %*% bs
    # CR1 variance for coefficient k, computed directly to keep the loop fast
    XtXi <- chol2inv(qr.R(qrX))[, k, drop = FALSE]
    sc <- rowsum(X * as.vector(rs), g)                 # G x p cluster scores
    n <- nrow(X); p <- qrX$rank
    adj <- G / (G - 1) * (n - 1) / (n - p)
    vk <- adj * sum((sc %*% XtXi)^2)
    tb[b] <- bs[k] / sqrt(vk)
  }
  list(t = t0, p_boot = mean(abs(tb) >= abs(t0)), B = B)
}

# The two lines at a given breakpoint, with clustered errors. Returns one row per line.
two_lines_cl <- function(data, y, x, xc, covars = character(0), cluster = "cluster", B = 9999, seed = 1, min_clusters = 50) {
  d <- cbind(data, two_lines_vars(data[[x]], xc)); cl <- d[[cluster]]; G <- length(unique(cl))
  rhs <- function(line) paste(c(paste0(c("xlow", "xhigh", "high"), line), covars), collapse = " + ")
  out <- list()
  for (line in 1:2) {
    fml <- as.formula(paste(y, "~", rhs(line)))
    coef <- if (line == 1) "xlow1" else "xhigh2"
    fit <- lm(fml, data = d)
    tt <- cr1_t(fit, coef, cl); p_t <- 2 * pt(-abs(tt), df = G - 1)
    pb <- if (G < min_clusters) wcr_boot_p(fml, d, coef, cl, B = B, seed = seed + line)$p_boot else NA
    out[[line]] <- data.frame(line = line, slope = unname(coef(fit)[coef]), t_cr1 = tt, df = G - 1, p_cr1 = p_t,
                              p_wild_bootstrap = pb, clusters = G,
                              n_side = if (line == 1) sum(d[[x]] <= xc) else sum(d[[x]] >= xc))
  }
  res <- do.call(rbind, out)
  p_use <- ifelse(is.na(res$p_wild_bootstrap), res$p_cr1, res$p_wild_bootstrap)
  attr(res, "inverted_u") <- res$slope[1] > 0 && res$slope[2] < 0 && all(p_use < .05)   # decision rule, plan 4.2
  attr(res, "xc") <- xc
  res
}

# The same test on unit means (plan 4.2, few clusters): one observation per cluster, HC3 errors via twolines().
two_lines_unit_means <- function(data, y, x, cluster = "cluster", covars = character(0)) {
  num <- c(y, x, covars[vapply(covars, function(v) is.numeric(data[[v]]), logical(1))])
  m <- aggregate(data[num], by = list(cluster = data[[cluster]]), FUN = mean)
  rh_breakpoint(m, y, x, setdiff(num, c(y, x)))
}
