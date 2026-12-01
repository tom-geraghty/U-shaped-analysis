# Made-up datasets with each study's structure, for testing the analysis code before any real data are opened
# (registered plan, decision 5). They are not reconstructions of the studies. Variable names follow the analysis
# code's conventions: cluster, safety, tenure, accountability (where used) and one column per outcome.

simulate_study <- function(study = c("S1", "S2", "S4", "S5"), truth = c("straight", "inverted_u", "flat_top"),
                           seed = 1, icc = 0.10, r = NULL, outcome = NULL, peak_z = NULL) {
  study <- match.arg(study); truth <- match.arg(truth); set.seed(seed)
  p <- published[[study]]
  G <- if (study == "S5") p$stores else p$clusters
  N <- p$n
  g <- sample(rep(seq_len(G), length.out = N))                       # roughly equal cluster sizes
  u <- rnorm(G, 0, sqrt(icc))[g]                                     # shared cluster component of safety
  z <- (u + rnorm(N, 0, sqrt(1 - icc)))
  sv <- p$vars$safety; sc <- p$safety_scale
  safety <- pmin(pmax(round((sv[["mean"]] + sv[["sd"]] * z) * p$safety_items) / p$safety_items, sc[1]), sc[2])
  tenure <- rnorm(N)
  oname <- if (is.null(outcome)) names(p$outcomes)[vapply(p$outcomes, function(o) isTRUE(o$primary), logical(1))][1] else outcome
  if (is.na(oname)) oname <- names(p$outcomes)[1]
  ov <- p$vars[[oname]]
  if (is.null(r)) r <- as.numeric(p$cor[[which(vapply(p$cor, function(cc) setequal(cc[1:2], c("safety", oname)), logical(1)))]][3])
  s <- (safety - mean(safety)) / sd(safety)
  turn <- p$outcomes[[oname]]$turn; tz <- if (!is.null(peak_z)) peak_z else if (is.na(turn)) 1.5 else (turn - mean(safety)) / sd(safety)
  shape <- switch(truth, straight = s, inverted_u = -(s - tz)^2, flat_top = pmin(s, 0))
  shape <- (shape - mean(shape)) / sd(shape)
  lat <- abs(r) * sign(cor(shape, s) + 1e-9) * shape + sqrt(1 - r^2) * rnorm(N)
  y <- ov[["mean"]] + ov[["sd"]] * (lat - mean(lat)) / sd(lat)
  osc <- p$outcomes[[oname]]$scale
  if (!any(is.na(osc))) y <- pmin(pmax(y, osc[1]), osc[2])
  d <- data.frame(cluster = factor(g), safety = safety, tenure = tenure)
  d[[oname]] <- y
  if ("accountability" %in% names(p$vars)) d$accountability <- p$vars$accountability[["mean"]] + p$vars$accountability[["sd"]] * rnorm(N)
  d
}
