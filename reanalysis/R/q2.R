# Question 2 (registered plan, section 5): the low-accountability, high-safety corner. Studies 3, 4 and 5.
#
# Readings the registered text leaves open, fixed here on 1 December 2026 before any data were received:
#   - 5.4's "the corner in 5.1": 5.1 defines two corners, by SDs and by thirds. The 20-observation threshold uses the
#     thirds corner (top third of safety, bottom third of accountability), matching the thirds the test itself uses
#     (decided by Tom, 1 Dec 2026, 12:22, before any data; to be added to the OSF update). From the published
#     correlations the SD corner would hold roughly 2 to 14 observations per study, so it would have made Hypothesis 2
#     untestable almost everywhere. The SD count is always reported beside the thirds count.
#   - 5.4's "above the median of safety" uses the whole sample's median.
#   - Thirds are cut at the 1/3 and 2/3 quantiles; with lumpy scales they can be unequal, and the counts are reported.
#   - P-values that decide anything use the wild cluster bootstrap below 50 clusters (decision 7), CR1 with t(G - 1)
#     otherwise. The curves in 5.2 and 5.5 use CR1 intervals with t(G - 1) throughout, and say so.
#   - 5.2's "combinations that occur in the data": the slope is shown at the 10th to 90th percentiles of accountability,
#     and at each point we report how many observations lie within 0.25 SD of it and the range of safety among them.

thirds <- function(v) cut(v, unique(quantile(v, c(0, 1/3, 2/3, 1))), include.lowest = TRUE, labels = FALSE)

# 5.1 Count first.
corner_counts <- function(data, x = "safety", z = "accountability") {
  xv <- data[[x]]; zv <- data[[z]]
  sd_corner <- xv >= mean(xv) + sd(xv) & zv <= mean(zv) - sd(zv)
  tx <- thirds(xv); tz <- thirds(zv)
  list(sd_corner = sum(sd_corner), thirds_corner = sum(tx == max(tx) & tz == 1), n = length(xv),
       thirds_table = table(safety_third = tx, accountability_third = tz),
       cor_safety_accountability = cor(xv, zv))
}

# CR1 variance with sandwich, for any lm; G - 1 degrees of freedom.
cr1_vcov <- function(fit, cl) sandwich::vcovCL(fit, cluster = cl, type = "HC1")

# 5.2 The model: linear interaction, then the slope of safety across accountability.
interaction_model <- function(data, y, x = "safety", z = "accountability", covars = character(0), cluster = "cluster",
                              probs = seq(0.1, 0.9, by = 0.1)) {
  fml <- as.formula(paste(y, "~", paste(c(x, z, paste0(x, ":", z), covars), collapse = " + ")))
  fit <- lm(fml, data = data); cl <- data[[cluster]]; G <- length(unique(cl)); V <- cr1_vcov(fit, cl)
  b <- coef(fit); ix <- paste0(x, ":", z); tq <- qt(0.975, G - 1); sdz <- sd(data[[z]])
  zg <- quantile(data[[z]], probs)
  curve <- do.call(rbind, lapply(seq_along(zg), function(i) {
    w <- zg[i]; est <- b[[x]] + b[[ix]] * w
    se <- sqrt(V[x, x] + w^2 * V[ix, ix] + 2 * w * V[x, ix])
    near <- abs(data[[z]] - w) <= 0.25 * sdz
    data.frame(accountability_pct = names(zg)[i], accountability = unname(w), slope = est, se = se,
               lo95 = est - tq * se, hi95 = est + tq * se, n_near = sum(near),
               safety_min_near = if (any(near)) min(data[[x]][near]) else NA,
               safety_max_near = if (any(near)) max(data[[x]][near]) else NA)
  }))
  list(fit = fit, vcov = V, clusters = G, coef = data.frame(term = names(b), estimate = b, se = sqrt(diag(V))[names(b)]),
       curve = curve, interval = "CR1, t(G-1)")
}

# 5.3 Binning estimator (Hainmueller, Mummolo & Xu 2019): one model with a separate intercept, safety slope and
# accountability slope in each third of accountability, each centred at that third's median. alpha_j is the slope of
# safety at the median of third j. Beside it, the linear model's slope at the same point (their diagnostic).
binning_estimator <- function(data, y, x = "safety", z = "accountability", covars = character(0), cluster = "cluster",
                              B = 9999, seed = 1, min_clusters = 50) {
  d <- data; g <- thirds(d[[z]]); k <- max(g); med <- tapply(d[[z]], g, median)
  terms <- character(0)
  for (j in seq_len(k)) {
    G_j <- as.numeric(g == j)
    d[[paste0("bin", j)]] <- G_j
    d[[paste0("sx", j)]] <- G_j * d[[x]]
    d[[paste0("zc", j)]] <- G_j * (d[[z]] - med[j])
    d[[paste0("sxzc", j)]] <- G_j * d[[x]] * (d[[z]] - med[j])
    terms <- c(terms, if (j == 1) paste0(c("sx", "zc", "sxzc"), j) else paste0(c("bin", "sx", "zc", "sxzc"), j))
  }
  # intercept kept and the first third's own intercept dropped, so fixed effects among the covariates stay identified
  fml <- as.formula(paste(y, "~", paste(c(terms, covars), collapse = " + ")))
  fit <- lm(fml, data = d); cl <- d[[cluster]]; Gc <- length(unique(cl)); V <- cr1_vcov(fit, cl)
  lin <- interaction_model(data, y, x, z, covars, cluster)
  bl <- coef(lin$fit); ix <- paste0(x, ":", z)
  do.call(rbind, lapply(seq_len(k), function(j) {
    nm <- paste0("sx", j); est <- coef(fit)[[nm]]; se <- sqrt(V[nm, nm]); t <- est / se
    p_cr1 <- 2 * pt(-abs(t), Gc - 1)
    p_boot <- if (Gc < min_clusters) wcr_boot_p(fml, d, nm, cl, B = B, seed = seed + j)$p_boot else NA
    data.frame(third = j, accountability_median = unname(med[j]), n = sum(g == j), slope = est, se = se,
               p_cr1 = p_cr1, p_wild_bootstrap = p_boot, linear_model_slope = bl[[x]] + bl[[ix]] * med[j])
  }))
}

# 5.4 Decision rule. Supported only if, in the low third of accountability and above the whole-sample median of safety,
# the slope of performance on safety is negative at p < .05, and the SD corner of 5.1 holds at least 20 observations.
q2_decision <- function(data, y, x = "safety", z = "accountability", covars = character(0), cluster = "cluster",
                        B = 9999, seed = 1, min_clusters = 50, min_corner = 20, corner = c("thirds", "sd")) {
  corner <- match.arg(corner)
  cc <- corner_counts(data, x, z); n_corner <- if (corner == "sd") cc$sd_corner else cc$thirds_corner
  sub <- data[thirds(data[[z]]) == 1 & data[[x]] > median(data[[x]]), , drop = FALSE]
  base <- data.frame(corner_rule = corner, corner_sd = cc$sd_corner, corner_thirds = cc$thirds_corner, n_test = nrow(sub),
                     clusters_test = length(unique(sub[[cluster]])))
  if (n_corner < min_corner) return(cbind(base, slope = NA, p = NA, p_method = NA,
                                          verdict = sprintf("not testable: %s corner holds %d (needs %d)", corner, n_corner, min_corner)))
  keep <- covars[vapply(covars, function(v) length(unique(sub[[v]])) > 1, logical(1))]
  fml <- as.formula(paste(y, "~", paste(c(x, keep), collapse = " + ")))
  fit <- lm(fml, data = sub); cl <- sub[[cluster]]; Gs <- length(unique(cl))
  est <- coef(fit)[[x]]
  if (is.na(est) || Gs < 2) return(cbind(base, slope = est, p = NA, p_method = NA, verdict = "not estimable in the test sample"))
  if (Gs < min_clusters) { p <- wcr_boot_p(fml, sub, x, cl, B = B, seed = seed)$p_boot; pm <- "wild cluster bootstrap" }
  else { p <- 2 * pt(-abs(cr1_t(fit, x, cl)), Gs - 1); pm <- "CR1, t(G-1)" }
  cbind(base, slope = est, p = p, p_method = pm,
        verdict = if (est < 0 && p < 0.05) "supported" else "not supported")
}

# 5.5 Accountability itself: its association with the outcome (alone, and with safety and covariates), and the range of
# safety over which lower accountability goes with higher performance (the slope of accountability below zero), from
# the 5.2 model, as a point estimate and where its 95% interval lies wholly below zero.
accountability_itself <- function(data, y, x = "safety", z = "accountability", covars = character(0), cluster = "cluster") {
  cl <- data[[cluster]]; G <- length(unique(cl)); tq <- qt(0.975, G - 1)
  one <- function(rhs, label) { f <- lm(as.formula(paste(y, "~", paste(rhs, collapse = " + "))), data = data); V <- cr1_vcov(f, cl)
    data.frame(model = label, slope = coef(f)[[z]], se = sqrt(V[z, z]), p_cr1 = 2 * pt(-abs(coef(f)[[z]] / sqrt(V[z, z])), G - 1)) }
  assoc <- rbind(one(z, "accountability alone"), one(c(z, x, covars), "with safety and covariates"))
  im <- interaction_model(data, y, x, z, covars, cluster)
  b <- coef(im$fit); V <- im$vcov; ix <- paste0(x, ":", z)
  xs <- sort(unique(data[[x]]))
  dz <- b[[z]] + b[[ix]] * xs; se <- sqrt(V[z, z] + xs^2 * V[ix, ix] + 2 * xs * V[z, ix])
  rng <- function(ok) if (any(ok)) c(min(xs[ok]), max(xs[ok])) else c(NA, NA)
  list(association = assoc,
       safety_range_lower_accountability_better = rng(dz < 0),
       safety_range_lower_accountability_better_ci = rng(dz + tq * se < 0),
       interval = "CR1, t(G-1)")
}

# Everything in section 5 for one outcome of one study.
run_q2 <- function(data, study, y, x = "safety", z = "accountability", covars = character(0), cluster = "cluster",
                   B = 9999, seed = 1, corner = c("thirds", "sd")) {
  corner <- match.arg(corner)
  list(study = study, outcome = y,
       counts = corner_counts(data, x, z),
       model = interaction_model(data, y, x, z, covars, cluster),
       binning = binning_estimator(data, y, x, z, covars, cluster, B = B, seed = seed),
       decision = q2_decision(data, y, x, z, covars, cluster, B = B, seed = seed, corner = corner),
       accountability = accountability_itself(data, y, x, z, covars, cluster))
}
