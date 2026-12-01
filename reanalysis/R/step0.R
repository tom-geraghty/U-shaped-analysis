# Step zero (registered plan, section 3): check that the data supplied are the data published, before any analysis.
# Every function returns a data frame of checks with a pass/fail column; nothing here stops the analysis by itself.
# A failed check is a question for the authors, not a finding (plan, section 3, decision rule).

# Counts: observations and clusters against the article.
check_counts <- function(data, pub, cluster = "cluster") {
  n_clusters <- if (cluster %in% names(data)) length(unique(data[[cluster]])) else NA
  data.frame(check = c("observations", "clusters"),
             published = c(pub$n, pub$clusters),
             found = c(nrow(data), n_clusters),
             match = c(nrow(data) == pub$n, if (is.na(pub$clusters)) NA else n_clusters == pub$clusters))
}

# Means, SDs and correlations against the printed tables, at the precision printed.
check_descriptives <- function(data, pub) {
  rows <- list()
  for (v in names(pub$vars)) {
    if (!v %in% names(data)) { rows[[length(rows) + 1]] <- data.frame(check = paste(v, "present"), published = NA, found = NA, match = FALSE); next }
    for (s in c("mean", "sd")) {
      val <- if (s == "mean") mean(data[[v]], na.rm = TRUE) else sd(data[[v]], na.rm = TRUE)
      rows[[length(rows) + 1]] <- data.frame(check = paste(v, s), published = pub$vars[[v]][[s]], found = val,
                                             match = printed_match(val, pub$vars[[v]][[s]]))
    }
  }
  for (cc in pub$cor) {
    a <- cc[1]; b <- cc[2]; r_pub <- as.numeric(cc[3])
    r <- if (all(c(a, b) %in% names(data))) cor(data[[a]], data[[b]], use = "pairwise.complete.obs") else NA
    rows[[length(rows) + 1]] <- data.frame(check = paste0("r(", a, ", ", b, ")"), published = r_pub, found = r,
                                           match = !is.na(r) && printed_match(r, r_pub))
  }
  do.call(rbind, rows)
}

# Rating grid: can each score be a mean of k items on the scale? Reports the share of scores on the grid.
check_grid <- function(x, items, scale = NULL, tol = 1e-6) {
  x <- x[!is.na(x)]
  on_grid <- abs(x * items - round(x * items)) < tol * items
  in_range <- if (is.null(scale)) rep(TRUE, length(x)) else x >= scale[1] - tol & x <= scale[2] + tol
  data.frame(check = paste0("scores on a grid of 1/", items, " within the scale"),
             published = 1, found = mean(on_grid & in_range), match = all(on_grid & in_range))
}

# Dots: match recomputed pointwise effects to the published dots.
# A published dot is matched if some recomputed point lies within tol pixels on both axes. Hidden dots cannot be
# recovered, so the share of published dots matched is the measure; unmatched recomputed points are listed, not counted.
match_dots <- function(x, y, dots, tol_px = 2) {
  if (nrow(dots) == 0) return(list(share_matched = NA, n_published = 0, unmatched_published = dots[0, ], unmatched_recomputed = data.frame()))
  tx <- tol_px * dots$x_per_px[1]; ty <- tol_px * dots$y_per_px[1]
  hit <- vapply(seq_len(nrow(dots)), function(i) any(abs(x - dots$x[i]) <= tx & abs(y - dots$y[i]) <= ty), logical(1))
  rec_hit <- vapply(seq_along(x), function(j) any(abs(x[j] - dots$x) <= tx & abs(y[j] - dots$y) <= ty), logical(1))
  list(share_matched = mean(hit), n_published = nrow(dots), n_recomputed = length(x),
       unmatched_published = dots[!hit, c("x", "y")], unmatched_recomputed = data.frame(x = x[!rec_hit], y = y[!rec_hit]))
}

load_published_dots <- function(path = file.path(reanalysis_dir(), "data", "published_dots.csv")) read.csv(path)
