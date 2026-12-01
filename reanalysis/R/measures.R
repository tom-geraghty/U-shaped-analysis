# Question 4 (registered plan, section 6): the measures.
#   - Items and response scale; whether the safety score is the mean of the seven items (reverse-coded where stated).
#   - Distribution of each outcome; for Study 2, the share of nurses in each rating category.
#   - Group sizes; ICC1, ICC2 and within-group agreement (rwg(J)) recomputed, beside the printed values.
#   - Study 5: how many stores contribute how many years; survey response by store and year.
#   - Tenure: units and distribution.
# Also, before any data: whether each printed ICC1 and ICC2 pair fits the printed group size. With one-way ANOVA
# estimates, ICC2 = k ICC1 / (1 + (k - 1) ICC1), so each pair implies a group size k (Bliese 2000 [citation from
# memory; check before use]). A mismatch is a question for the authors, since other estimators or very unequal group
# sizes can move ICC2.

# Safety score check: recompute the mean of the items, reverse-coding the given items on a 1..scale_max scale.
scale_score_check <- function(data, items, score, reverse = character(0), scale_max = 5) {
  m <- as.matrix(data[items]); for (r in reverse) m[, r] <- scale_max + 1 - m[, r]
  rec <- rowMeans(m); d <- abs(rec - data[[score]])
  data.frame(n = length(d), n_missing_items = sum(!complete.cases(m)), max_abs_diff = max(d, na.rm = TRUE),
             share_exact = mean(d < 1e-8, na.rm = TRUE), share_within_0.005 = mean(d <= 0.005 + 1e-12, na.rm = TRUE))
}

cronbach_alpha <- function(items) {
  m <- as.matrix(items[complete.cases(items), , drop = FALSE]); k <- ncol(m)
  k / (k - 1) * (1 - sum(apply(m, 2, var)) / var(rowSums(m)))
}

# Distribution of an outcome (or any score).
distribution_summary <- function(v, scale_min = NA, scale_max = NA) {
  v <- v[!is.na(v)]; z <- (v - mean(v)) / sd(v)
  out <- data.frame(n = length(v), mean = mean(v), sd = sd(v), min = min(v), median = median(v), max = max(v),
                    skew = mean(z^3), distinct_values = length(unique(v)),
                    share_at_scale_max = if (is.na(scale_max)) NA else mean(v == scale_max),
                    share_at_scale_min = if (is.na(scale_min)) NA else mean(v == scale_min))
  out
}
category_shares <- function(v) { t <- table(v, useNA = "ifany"); data.frame(category = names(t), n = as.integer(t), share = as.numeric(t) / sum(t)) }

# Group sizes, with the mean, the ANOVA-adjusted size k0 and the harmonic mean (each used by some ICC2 estimators).
group_sizes <- function(g) {
  n <- as.numeric(table(g)); N <- sum(n); J <- length(n)
  data.frame(groups = J, respondents = N, mean = mean(n), sd = sd(n), min = min(n), median = median(n), max = max(n),
             k0 = (N - sum(n^2) / N) / (J - 1), harmonic_mean = J / sum(1 / n), groups_of_one = sum(n == 1))
}

# ICC1 and ICC2 from one-way ANOVA (unequal groups: k0).
icc_anova <- function(y, g) {
  ok <- !is.na(y) & !is.na(g); y <- y[ok]; g <- factor(g[ok])
  a <- anova(lm(y ~ g)); msb <- a[["Mean Sq"]][1]; msw <- a[["Mean Sq"]][2]
  k0 <- group_sizes(g)$k0
  data.frame(icc1 = (msb - msw) / (msb + (k0 - 1) * msw), icc2 = (msb - msw) / msb, k0 = k0)
}

# rwg(J) per group against a uniform null on an A-point scale (James, Demaree & Wolf 1984 [from memory; check]):
# rwg(J) = J(1 - s2/e) / (J(1 - s2/e) + s2/e), s2 the mean item variance within the group, e = (A^2 - 1) / 12.
# Values are set to 0 when s2 > e, the usual convention. Groups of one have no agreement and are left out.
rwg_j <- function(items, g, A) {
  e <- (A^2 - 1) / 12; J <- ncol(items)
  per <- sapply(split(seq_len(nrow(items)), g), function(i) {
    if (length(i) < 2) return(NA)
    s2 <- mean(apply(as.matrix(items[i, , drop = FALSE]), 2, var, na.rm = TRUE))
    if (s2 >= e) return(0)
    r <- s2 / e; J * (1 - r) / (J * (1 - r) + r)
  })
  per <- per[!is.na(per)]
  list(per_group = per, summary = data.frame(groups = length(per), mean = mean(per), median = median(per), min = min(per),
                                             max = max(per), share_at_least_0.70 = mean(per >= 0.70)))
}

# Printed ICC1/ICC2 pairs against the printed group size. Rounding to two decimals gives the range shown.
icc_consistency <- function(icc1, icc2, k = NA) {
  implied <- function(a, b) b * (1 - a) / (a * (1 - b))
  ks <- c(implied(icc1 - .005, icc2 - .005), implied(icc1 - .005, icc2 + .005), implied(icc1 + .005, icc2 - .005), implied(icc1 + .005, icc2 + .005))
  data.frame(icc1 = icc1, icc2 = icc2, implied_k = implied(icc1, icc2), implied_k_min = min(ks), implied_k_max = max(ks),
             printed_k = k, expected_icc2_at_printed_k = if (is.na(k)) NA else k * icc1 / (1 + (k - 1) * icc1))
}

published_icc_consistency <- function() {
  pm <- published_measures[!is.na(published_measures$icc2), ]
  k <- c(S1 = published_groups$S1[["respondents"]] / published_groups$S1[["groups"]], S4 = published_groups$S4[["mean"]], S5 = NA)
  out <- do.call(rbind, lapply(seq_len(nrow(pm)), function(i) cbind(study = pm$study[i], measure = pm$measure[i],
                                                                     icc_consistency(pm$icc1[i], pm$icc2[i], k[[pm$study[i]]]))))
  rownames(out) <- NULL; out
}

# Study 5: stores by number of years contributed; respondents by store and year (if an individual file is supplied).
study5_panel <- function(store, year, respondents_store = NULL, respondents_year = NULL) {
  yrs <- tapply(year, store, function(v) length(unique(v)))
  out <- list(stores = length(yrs), store_years = length(store), stores_by_years = table(years_contributed = yrs))
  if (!is.null(respondents_store)) {
    r <- table(store = respondents_store, year = respondents_year)
    out$respondents_by_store_year <- data.frame(min = min(r), median = median(r), mean = mean(r), max = max(r), zero_cells = sum(r == 0))
  }
  out
}

# Tenure: distribution and a guess at units, reported for a person to judge (values above 50 suggest months).
tenure_summary <- function(t) {
  d <- distribution_summary(t)
  cbind(d[c("n", "mean", "sd", "min", "median", "max", "skew")], share_zero = mean(t[!is.na(t)] == 0),
        share_whole_numbers = mean(abs(t[!is.na(t)] - round(t[!is.na(t)])) < 1e-8),
        units_hint = if (max(t, na.rm = TRUE) > 50) "values above 50: months, or an error, to ask" else "consistent with years")
}
