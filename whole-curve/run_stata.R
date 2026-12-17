# Whole-curve comparison for Study 1. Follows whole-curve/PLAN.md (commit 0a8f653), written before this was run.
#   Rscript run.R sim <seed> <sigma> <datasets per truth> <out.csv>     simulate and save the eleven features of each dataset
#   Rscript run.R score <main1.csv> <main2.csv> <sens.csv> <outdir>      score against the published Figure 1
suppressMessages(library(KRLS)); source("../simulation/stata_lowess.R")   # Stata-lowess copy of run.R, 17 December 2026 (simulation/STATA-LOWESS-PLAN.md, stage 6): features from Stata's line, ties averaged; R end kept as r_end, r_neg_top
a <- commandArgs(trailingOnly = TRUE)
trapz <- function(x, y) if (length(x) < 2) 0 else sum(diff(x) * (head(y, -1) + tail(y, -1)) / 2)
feat <- function(lx, ly, dx, dy) {                       # lx, ly: the smoothed line; dx, dy: the dots (pointwise slopes)
  o <- order(lx); lx <- lx[o]; ly <- ly[o]; k <- !duplicated(lx); lx <- lx[k]; ly <- ly[k]; n <- length(lx)
  start <- ly[1]; end <- ly[n]; nn <- which(ly >= 0); first_up <- NA; last_down <- NA; fall_top <- 0; fall_bottom <- 0
  if (start < 0 && length(nn)) { i <- min(nn); first_up <- lx[i - 1] + (0 - ly[i - 1]) * (lx[i] - lx[i - 1]) / (ly[i] - ly[i - 1])
    fall_bottom <- -trapz(c(lx[1:(i - 1)], first_up), c(ly[1:(i - 1)], 0)) }
  if (end < 0 && length(nn)) { i <- max(nn); last_down <- lx[i] + (0 - ly[i]) * (lx[i + 1] - lx[i]) / (ly[i + 1] - ly[i])
    fall_top <- -trapz(c(last_down, lx[(i + 1):n]), c(0, ly[(i + 1):n])) }
  if (!length(nn)) { fall_top <- -trapz(lx, ly); fall_bottom <- fall_top }
  c(start = start, neg_bottom = as.numeric(start < 0), first_up = first_up, peak = max(ly), peak_x = lx[which.max(ly)],
    neg_top = as.numeric(end < 0), last_down = last_down, end = end, fall_top = fall_top, fall_bottom = fall_bottom,
    spread = sd(dy - approx(lx, ly, dx, rule = 2)$y))
}
if (a[1] == "sim") {
  seed <- as.integer(a[2]); sigma <- as.numeric(a[3]); reps <- as.integer(a[4]); set.seed(seed)
  z01 <- function(v) (v - mean(v)) / sd(v)
  p <- list(N = 474, mu = 3.335, sd = .751, lo = 1, hi = 5, step = 1/7, r = .26, rho = -.17, peak = 4.75,          # as in simulation/study1_official_perrun.R
            yfun = function(l) pmin(pmax(round((3.695 + .752 * l) * 4) / 4, 1), 5))
  truths <- list("straight line" = function(x) x, "rises then flat above the mean" = function(x) pmin(x, p$mu),
                 "real fall (peak at 4.75)" = function(x) -(x - p$peak)^2)
  out <- NULL
  for (nm in names(truths)) for (i in seq_len(reps)) {
    z <- rnorm(p$N); x <- pmin(pmax(round((p$mu + p$sd * z) / p$step) * p$step, p$lo), p$hi)
    t <- p$rho * z + sqrt(1 - p$rho^2) * rnorm(p$N)
    lat <- p$r * z01(truths[[nm]](x)) + sqrt(1 - p$r^2) * rnorm(p$N); y <- p$yfun(z01(lat))
    f <- krls(X = cbind(x, t), y = y, sigma = sigma, approx = "none", print.level = 0)
    pw <- f$derivatives[, 1]; l8 <- lowess(x, pw, f = .8, iter = 0); sl <- stata_lowess(x, pw); sm <- tapply(sl$y, sl$x, mean); fr <- feat(l8$x, l8$y, x, pw)
    out <- rbind(out, data.frame(truth = nm, seed = seed, sigma = sigma, run = i, cor = cor(x, y), xmin = min(x), xmax = max(x), t(feat(as.numeric(names(sm)), as.vector(sm), x, pw)), r_end = fr[["end"]], r_neg_top = fr[["neg_top"]], s_end_lastrank = tail(sl$y, 1)))
  }
  write.csv(out, a[5], row.names = FALSE); cat("saved", nrow(out), "rows to", a[5], "\n")
} else {
  odir <- a[5]; dir.create(odir, showWarnings = FALSE, recursive = TRUE)
  tg <- read.csv("target_fig1.csv"); L <- tg[tg$kind == "line", ]; Dt <- tg[tg$kind == "dot", ]
  target <- feat(L$x, L$v, Dt$x, Dt$v)
  num <- c("start", "peak", "peak_x", "end", "fall_top", "fall_bottom", "spread"); bin <- c("neg_bottom", "neg_top"); cross <- c("first_up", "last_down")
  score <- function(S) { d <- matrix(0, nrow(S), 11, dimnames = list(NULL, c(num, bin, cross)))
    for (v in num) d[, v] <- abs(S[[v]] - target[v]) / sd(S[[v]])
    for (v in bin) d[, v] <- as.numeric(S[[v]] != target[v])
    for (v in cross) { both <- !is.na(S[[v]]) & !is.na(target[v]); d[, v] <- ifelse(is.na(S[[v]]) != is.na(target[v]), 1, 0)
      if (any(both)) d[both, v] <- abs(S[[v]][both] - target[v]) / sd(S[[v]], na.rm = TRUE) }
    cbind(S, dist = rowMeans(d), setNames(as.data.frame(d), paste0("d_", colnames(d)))) }
  wil <- function(k, n) { p <- k / n; z <- 1.96; c((p + z^2 / (2 * n) - z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2))) / (1 + z^2 / n), (p + z^2 / (2 * n) + z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2))) / (1 + z^2 / n)) }
  report <- function(S, label, fracs) { S <- score(S); tr <- unique(S$truth); cat("\n", label, ": ", nrow(S), " datasets, ", paste(table(S$truth)[tr], collapse = " / "), " per truth\n", sep = "")
    for (fr in fracs) { k <- round(fr * nrow(S)); top <- S[order(S$dist)[seq_len(k)], ]; cnt <- sapply(tr, function(t) sum(top$truth == t)); sh <- cnt / k
      cat(sprintf("  closest %g%% (%d datasets):\n", 100 * fr, k))
      for (t in tr) { ci <- wil(cnt[t], k); cat(sprintf("    %-32s %3d  %5.1f%%  (95%% interval %.0f%% to %.0f%%)\n", t, cnt[t], 100 * sh[t], 100 * ci[1], 100 * ci[2])) }
      if (fr == fracs[1]) { b <- names(which.max(sh)); oth <- setdiff(tr, b); se <- sapply(oth, function(o) sqrt((sh[b] + sh[o] - (sh[b] - sh[o])^2) / k)); gap <- sh[b] - sh[oth]
        cat(sprintf("    VERDICT RULE: largest share is '%s'. Gaps to the others: %s points; two standard errors: %s points.\n", b, paste(round(100 * gap, 1), collapse = ", "), paste(round(200 * se, 1), collapse = ", ")))
        cat("    ", if (all(gap > 2 * se)) paste0("FAVOURS '", b, "'") else "DOES NOT SEPARATE THEM", "\n", sep = "") } }
    cat("  median distance by truth: ", paste(sprintf("%s %.3f", tr, sapply(tr, function(t) median(S$dist[S$truth == t]))), collapse = "; "), "\n")
    invisible(S) }
  sink(file.path(odir, "summary.txt"), split = TRUE)
  cat("WHOLE-CURVE COMPARISON, STUDY 1, FIGURE 1\n\nPublished figure, the eleven features:\n"); print(round(target, 4))
  M <- rbind(read.csv(a[2]), read.csv(a[3])); S <- report(M, "MAIN RESULT (default kernel width, sigma = 2; seeds 401 and 402)", c(.05, .01, .10))
  cat("\nEach feature on its own: the published value, and the share of simulated datasets below it, by truth\n")
  for (v in c(num, cross)) cat(sprintf("  %-12s published %8.4f | %s\n", v, target[v], paste(sapply(unique(M$truth), function(t) { s <- M[[v]][M$truth == t]; sprintf("%s: %3.0f%% below (median %.3f%s)", substr(t, 1, 13), 100 * mean(s < target[v], na.rm = TRUE), median(s, na.rm = TRUE), if (anyNA(s)) sprintf(", present in %.0f%%", 100 * mean(!is.na(s))) else "") }), collapse = " | ")))
  for (v in bin) cat(sprintf("  %-12s published %8.0f | %s\n", v, target[v], paste(sapply(unique(M$truth), function(t) sprintf("%s: yes in %3.0f%%", substr(t, 1, 13), 100 * mean(M[[v]][M$truth == t]))), collapse = " | ")))
  cat("\nMean distance contributed by each feature, by truth (smaller = closer to the published figure)\n"); ag <- aggregate(S[, grep("^d_", names(S))], list(truth = S$truth), mean); ag[, -1] <- round(ag[, -1], 2); print(ag, row.names = FALSE)
  S2 <- report(read.csv(a[4]), "SENSITIVITY (four times the default kernel width, sigma = 8; seed 403)", c(.05))
  sink(); write.csv(S, file.path(odir, "scored_main.csv"), row.names = FALSE); write.csv(S2, file.path(odir, "scored_sensitivity.csv"), row.names = FALSE)
}
