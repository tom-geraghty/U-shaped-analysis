# Code for the update to the registration, submitted 17 December 2026 at 10:16 UTC and approved by 10:17 UTC (OSF registration hx9wj, schema response 6b193ab8b2a692124b19c2cf). Sections A, C and D of that update.
# Sections B, E and F were already built on 1 December (R/krls.R, R/sensitivity.R, R/q2.R).
#
# Written and tested on made-up data before any data file deposited by the authors on 16 December 2026 was opened.
# Nothing here reads those files except read_deposit(), which is not called by any test.

# ---- A. Which files -------------------------------------------------------------------------------------------------
# For each study the "_paper" file is primary and every analysis runs on it first. For Study 1 the whole analysis is
# then repeated on the "_updated" file, the two sets of results are reported side by side, and every difference between
# the two files is described. If the read-me or the authors say a "_paper" file is not the one the published results
# came from, the file they name becomes primary for that study and the other is still reported.

deposit_files <- function(dir) {
  f <- list.files(dir, pattern = "\\.dta$", full.names = TRUE)
  f <- f[!startsWith(basename(f), "._")]                              # the 2023 macOS placeholder files are not data
  m <- regmatches(basename(f), regexec("^DatafileStudy([0-9])_(paper|updated)\\.dta$", basename(f)))
  ok <- lengths(m) == 3
  if (any(!ok)) warning("files not recognised, left out: ", paste(basename(f[!ok]), collapse = ", "))
  data.frame(study = paste0("S", vapply(m[ok], `[`, "", 2)), version = vapply(m[ok], `[`, "", 3),
             path = f[ok], stringsAsFactors = FALSE)
}

# Primary and secondary file for each study. `override` is a named character vector, study = version, used only if the
# read-me or the authors name a different primary file (update, section A, last sentence).
primary_files <- function(files, override = character(0)) {
  out <- lapply(split(files, files$study), function(d) {
    want <- if (d$study[1] %in% names(override)) override[[d$study[1]]] else "paper"
    if (!want %in% d$version) stop(d$study[1], ": no '", want, "' file")
    data.frame(study = d$study[1], role = ifelse(d$version == want, "primary", "secondary"),
               version = d$version, path = d$path, primary_by = if (want == "paper") "registered rule" else "override",
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, out); out[order(out$study, out$role != "primary"), ]
}

read_deposit <- function(path) {
  if (!requireNamespace("haven", quietly = TRUE)) stop("Install haven to read Stata files.")
  d <- haven::read_dta(path)
  labs <- vapply(d, function(v) { l <- attr(v, "label"); if (is.null(l)) "" else as.character(l) }, "")
  d <- as.data.frame(haven::zap_labels(d))
  attr(d, "var_labels") <- labs
  d
}

# Every difference between two versions of a study's file: rows, variables, types, and values. Values are compared by
# row position where the row counts agree, and also as sets of whole rows (so a re-ordering is told apart from a change).
compare_files <- function(a, b, names_ab = c("paper", "updated")) {
  va <- names(a); vb <- names(b); common <- intersect(va, vb)
  summary <- data.frame(item = c("rows", "variables", "variables only in", "variables only in", "variables in both"),
                        which = c("", "", names_ab[1], names_ab[2], ""),
                        a = c(nrow(a), ncol(a), length(setdiff(va, vb)), NA, length(common)),
                        b = c(nrow(b), ncol(b), NA, length(setdiff(vb, va)), length(common)), stringsAsFactors = FALSE)
  names(summary)[3:4] <- names_ab
  types <- data.frame(variable = common, type_a = vapply(a[common], function(v) class(v)[1], ""),
                      type_b = vapply(b[common], function(v) class(v)[1], ""), stringsAsFactors = FALSE)
  same_n <- nrow(a) == nrow(b)
  per_var <- do.call(rbind, lapply(common, function(v) {
    x <- a[[v]]; y <- b[[v]]
    data.frame(variable = v,
               n_differ_by_position = if (same_n) sum(!(x == y | (is.na(x) & is.na(y))), na.rm = TRUE) + sum(xor(is.na(x), is.na(y))) else NA,
               mean_a = if (is.numeric(x)) mean(x, na.rm = TRUE) else NA, mean_b = if (is.numeric(y)) mean(y, na.rm = TRUE) else NA,
               sd_a = if (is.numeric(x)) sd(x, na.rm = TRUE) else NA, sd_b = if (is.numeric(y)) sd(y, na.rm = TRUE) else NA,
               missing_a = sum(is.na(x)), missing_b = sum(is.na(y)), stringsAsFactors = FALSE)
  }))
  key <- function(d) do.call(paste, c(lapply(d[common], function(v) format(v, digits = 15)), sep = "\r"))
  ka <- key(a); kb <- key(b)
  rows <- data.frame(rows_only_in_a = sum(!ka %in% kb), rows_only_in_b = sum(!kb %in% ka),
                     identical_as_sets = setequal(ka, kb) && length(ka) == length(kb))
  names(rows)[1:2] <- paste0("rows_only_in_", names_ab)
  list(summary = summary, only_a = setdiff(va, vb), only_b = setdiff(vb, va), types = types,
       per_variable = per_var, rows = rows,
       identical = identical(va, vb) && same_n && all(per_var$n_differ_by_position == 0, na.rm = TRUE))
}

# Run the same analysis on the primary file, then on the secondary where there is one, and set the results side by side.
# `analyse` takes a data frame and returns a named list of results (each a data frame, or a scalar or vector).
run_primary_then_secondary <- function(pf, analyse, read = read_deposit) {
  out <- list()
  for (s in unique(pf$study)) {
    d <- pf[pf$study == s, ]
    res <- lapply(seq_len(nrow(d)), function(i) analyse(read(d$path[i])))
    names(res) <- d$version
    cmp <- if (nrow(d) > 1) compare_files(read(d$path[1]), read(d$path[2]), d$version[1:2]) else NULL
    out[[s]] <- list(files = d, results = res, file_differences = cmp)
  }
  out
}

# Did the primary and secondary results give different answers on Hypothesis 1? `verdict` pulls a one-word verdict out
# of one result (for example the two-lines decision); the function reports both and flags any disagreement.
h1_agreement <- function(study_run, verdict) {
  v <- vapply(study_run$results, verdict, "")
  data.frame(version = names(v), verdict = unname(v), agree = length(unique(v)) == 1, stringsAsFactors = FALSE)
}

# ---- C. A penalised spline beside the two-lines test (plan 4.2) -------------------------------------------------------
# Thin-plate regression spline of the outcome on safety, the paper's covariates entered linearly, smoothing chosen by
# REML (mgcv). The curve is drawn with the covariates at their means (numeric) or reference level (factors), with a
# 95% band. It describes the shape; the two-lines test remains the primary test.
spline_fit <- function(data, y, x = "safety", covars = character(0), grid = 200, k = 10) {
  k <- min(k, length(unique(data[[x]])) - 1)
  f <- as.formula(paste0(y, " ~ s(", x, ", bs = 'tp', k = ", k, ")",
                         if (length(covars)) paste(" +", paste(covars, collapse = " + ")) else ""))
  g <- mgcv::gam(f, data = data, method = "REML")
  nd <- data.frame(seq(min(data[[x]]), max(data[[x]]), length.out = grid)); names(nd) <- x
  for (v in covars) nd[[v]] <- if (is.numeric(data[[v]])) mean(data[[v]]) else
    factor(levels(factor(data[[v]]))[1], levels = levels(factor(data[[v]])))
  p <- predict(g, nd, se.fit = TRUE)
  cv <- data.frame(x = nd[[x]], fit = as.numeric(p$fit), lo95 = as.numeric(p$fit - qnorm(.975) * p$se.fit),
                   hi95 = as.numeric(p$fit + qnorm(.975) * p$se.fit))
  st <- summary(g)$s.table
  peak <- which.max(cv$fit)
  list(gam = g, curve = cv,
       summary = data.frame(edf = st[1, "edf"], p_smooth = st[1, "p-value"], k = k,
                            x_at_peak = cv$x[peak], fit_at_peak = cv$fit[peak], fit_at_top = cv$fit[nrow(cv)],
                            drop_peak_to_top = cv$fit[peak] - cv$fit[nrow(cv)],
                            peak_inside = peak < nrow(cv), band_top_lo = cv$lo95[nrow(cv)], band_top_hi = cv$hi95[nrow(cv)]))
}

# ---- D. The paper's method (plan 4.5): every setting, raw effects at the top, the one-way reading rule --------------

# The top of the plot read two ways: the lowess line's end, and the mean of the raw pointwise effects among the top
# share (2.5%) of safety scores. At least one observation is always taken.
top_reading <- function(u, share = 0.025) {
  p <- u$points; n_top <- max(1, ceiling(share * nrow(p)))
  top <- p[order(-p$x), ][seq_len(n_top), ]
  data.frame(line_end = u$line_end, line_end_negative = u$line_end < 0,
             n_top = n_top, top_from = min(top$x), raw_mean_top = mean(top$effect), raw_mean_top_negative = mean(top$effect) < 0,
             share_top_negative = mean(top$effect < 0))
}

# The one-way reading rule, fixed in advance. The interval read is the pointwise 95% interval at the highest safety
# score (where several observations share it, each one's interval, and the rule is applied to all of them).
#   - every interval there includes zero: "no evidence of a negative effect at the top"
#   - any interval there lies wholly below zero: "interval excludes zero: not counted as evidence of a fall (update, D)"
#   - otherwise (intervals wholly above zero): "positive effect at the top"
# Evidence for a fall rests on 4.2 to 4.4, never on this.
one_way_reading <- function(u) {
  p <- u$points; top <- p[p$x >= max(p$x) - 1e-9, ]
  below <- top$hi < 0; above <- top$lo > 0
  verdict <- if (any(below)) "interval excludes zero: not counted as evidence of a fall (update, D)" else
             if (all(above)) "positive effect at the top" else "no evidence of a negative effect at the top"
  data.frame(n_at_top = nrow(top), x_top = max(p$x), effect = mean(top$effect),
             lo = min(top$lo), hi = max(top$hi), any_wholly_below_zero = any(below), verdict = verdict,
             counts_as_evidence_of_fall = FALSE, stringsAsFactors = FALSE)
}

# 4.5 at every setting of search (a): the 2023 default and the ten grid settings. One row per setting, with the top
# read both ways and the one-way rule applied. `X` has safety in column 1.
krls_every_setting <- function(X, y, share = 0.025) {
  X <- as.matrix(X); s <- krls_settings(ncol(X)); done <- list(); rows <- list(); us <- list()
  for (i in seq_len(nrow(s))) {
    if (is.null(done[[s$key[i]]])) done[[s$key[i]]] <- fit_krls(X, y, s$sigma[i], s$lambda[i])
    u <- krls_uncertainty(done[[s$key[i]]])
    us[[s$setting[i]]] <- u
    rows[[i]] <- cbind(data.frame(setting = s$setting[i], sigma = s$sigma[i], lambda_set = s$lambda[i],
                                  lambda_used = u$settings[["lambda"]], average_effect = u$average[["effect"]],
                                  average_se = u$average[["se"]], stringsAsFactors = FALSE),
                       top_reading(u, share), one_way_reading(u)[, c("lo", "hi", "verdict")])
  }
  list(table = do.call(rbind, rows), uncertainty = us)
}

# The effect plot with a histogram of safety scores beneath it (Hainmueller, Mummolo and Xu 2019). Base graphics, one
# PNG. Pointwise effects as dots with their 95% intervals, the lowess line, zero marked; the histogram shares the x axis.
effect_plot <- function(u, file, xlab = "Psychological safety", ylab = "Pointwise effect on performance",
                        title = NULL, breaks = 30) {
  p <- u$points
  grDevices::png(file, width = 1600, height = 1400, res = 220)
  on.exit(grDevices::dev.off())
  graphics::layout(matrix(1:2), heights = c(3, 1.2))
  op <- graphics::par(mar = c(0.5, 4.5, if (is.null(title)) 1 else 2.5, 1), las = 1); on.exit(graphics::par(op), add = TRUE)
  xl <- range(p$x)
  graphics::plot(p$x, p$effect, xlim = xl, ylim = range(c(p$lo, p$hi)), pch = 16, cex = 0.5, col = "grey40",
                 xaxt = "n", xlab = "", ylab = ylab, main = title)
  graphics::segments(p$x, p$lo, p$x, p$hi, col = grDevices::adjustcolor("grey40", 0.25))
  graphics::abline(h = 0, lty = 2)
  graphics::lines(u$line$x, u$line$y, lwd = 2)
  graphics::par(mar = c(4.5, 4.5, 0.3, 1))
  graphics::hist(p$x, breaks = breaks, xlim = xl, main = "", xlab = xlab, ylab = "Count", col = "grey80", border = "white")
  invisible(file)
}
