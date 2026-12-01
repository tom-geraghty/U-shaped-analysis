# 4.6 Sensitivity (registered plan): each of 4.2 to 4.4 repeated
#   - without covariates;
#   - with and without the two lowest units in Study 4;
#   - for the individual-level studies (1, 2 and 3), with unit means in place of individual scores where group sizes allow.
#
# Choices the plan leaves open, fixed here on 1 December 2026 before any data were received:
#   - "The two lowest units" are the two units with the lowest safety scores. Figure 5's note describes them as below 3;
#     the published dots show one below 3 (2.50) and the next at 3.11 (plan notes, section 11), so the rule is by rank,
#     and the note reports how many of the two are below 3.
#   - "Where group sizes allow": a unit is kept if at least 3 people answered in it; the unit-means run goes ahead if at
#     least 10 units are kept. Below 30 units the result is labelled low-information. Both thresholds are reported.
#   - In the unit-means run, numeric covariates are averaged within each unit. A fixed effect is kept only if it is
#     constant within units (a higher level than the unit); one at the unit level itself cannot be estimated and is
#     dropped, with a note. Each unit is then its own cluster.
#   - Every run reports the p-values the decision rule uses (wild cluster bootstrap below 50 clusters, CR1 otherwise).

summarise_two_lines <- function(res) {
  if (is.null(res)) return(data.frame(xc = NA, slope1 = NA, p1 = NA, slope2 = NA, p2 = NA, inverted_u = NA, n_above = NA, p_method = NA))
  p <- ifelse(is.na(res$p_wild_bootstrap), res$p_cr1, res$p_wild_bootstrap)
  data.frame(xc = attr(res, "xc"), slope1 = res$slope[1], p1 = p[1], slope2 = res$slope[2], p2 = p[2],
             inverted_u = isTRUE(attr(res, "inverted_u")), n_above = res$n_side[2],
             p_method = if (all(is.na(res$p_wild_bootstrap))) "CR1, t(G-1)" else "wild cluster bootstrap")
}

# 4.2 to 4.4 for one data set. `turn` is the paper's stated turning point for this outcome (4.3), or NA.
run_q1 <- function(data, y, x = "safety", covars = character(0), cluster = "cluster", turn = NA,
                   B = 9999, B_fall = 999, seed = 1) {
  bp <- rh_breakpoint(data, y, x, covars)
  t42 <- summarise_two_lines(two_lines_cl(data, y, x, bp$xc, covars, cluster, B = B, seed = seed))
  names(t42) <- paste0("test_", names(t42))
  can_turn <- !is.na(turn) && sum(data[[x]] >= turn) >= 2 && sum(data[[x]] <= turn) >= 2
  t43 <- summarise_two_lines(if (can_turn) two_lines_cl(data, y, x, turn, covars, cluster, B = B, seed = seed) else NULL)
  names(t43) <- paste0("turn_", names(t43))
  t43$turn_status <- if (is.na(turn)) "no turning point stated" else if (can_turn) "tested" else "not testable: fewer than 2 observations on one side"
  fs <- tryCatch(fall_size(data, y, x, covars, cluster, B = B_fall, seed = seed), error = function(e) NULL)
  if (is.null(fs)) fs <- data.frame(fall = NA, lo95 = NA, hi95 = NA, fall_sd = NA, lo95_sd = NA, hi95_sd = NA, verdict = "not estimable", boot_failed = NA)
  names(fs) <- paste0("fall_", names(fs))
  cbind(n = nrow(data), clusters = length(unique(data[[cluster]])), turn = turn, t42, t43, fs)
}

# Unit means: average numeric variables within units, keep factor covariates only if constant within units.
unit_means_data <- function(data, y, x, covars, cluster = "cluster", min_size = 3) {
  sizes <- table(data[[cluster]]); keep_units <- names(sizes)[sizes >= min_size]
  d <- data[as.character(data[[cluster]]) %in% keep_units, , drop = FALSE]
  num <- c(y, x, covars[vapply(covars, function(v) is.numeric(d[[v]]), logical(1))])
  fac <- setdiff(covars, num)
  # higher level: constant within every unit and with fewer levels than there are units (the unit's own id fails this)
  higher <- fac[vapply(fac, function(v) all(tapply(as.character(d[[v]]), as.character(d[[cluster]]), function(z) length(unique(z)) == 1)) &&
                                         length(unique(d[[v]])) < length(unique(d[[cluster]])), logical(1))]
  m <- aggregate(d[num], by = list(unit = as.character(d[[cluster]])), FUN = mean)
  for (v in higher) m[[v]] <- factor(tapply(as.character(d[[v]]), as.character(d[[cluster]]), `[`, 1)[m$unit])
  m$cluster_unit <- factor(m$unit)
  list(data = m, covars = c(setdiff(num, c(y, x)), higher), dropped = setdiff(fac, higher),
       units_kept = length(keep_units), units_total = length(sizes))
}

# All of 4.6 for one outcome of one study. Returns one row per run, the first being the run as planned.
sensitivity_q1 <- function(data, study, y, x = "safety", covars = character(0), cluster = "cluster", turn = NA,
                           B = 9999, B_fall = 999, seed = 1, min_unit_size = 3, min_units = 10) {
  runs <- list(); notes <- character(0)
  add <- function(name, r, note = "") { runs[[length(runs) + 1]] <<- cbind(study = study, outcome = y, run = name, r, note = note) }
  add("as planned", run_q1(data, y, x, covars, cluster, turn, B, B_fall, seed))
  add("no covariates", run_q1(data, y, x, character(0), cluster, turn, B, B_fall, seed))
  if (study == "S4") {
    low <- order(data[[x]])[1:2]
    add("two lowest units omitted", run_q1(data[-low, ], y, x, covars, cluster, turn, B, B_fall, seed),
        sprintf("omitted safety scores %s; %d of the two below 3", paste(round(sort(data[[x]][low]), 2), collapse = " and "), sum(data[[x]][low] < 3)))
  }
  if (study %in% c("S1", "S2", "S3")) {
    um <- unit_means_data(data, y, x, covars, cluster, min_unit_size)
    base <- sprintf("%d of %d units have at least %d respondents", um$units_kept, um$units_total, min_unit_size)
    if (length(um$dropped)) base <- paste0(base, "; dropped at unit level: ", paste(um$dropped, collapse = ", "))
    if (um$units_kept < min_units) {
      add("unit means", run_q1_empty(), paste0("not run: ", base, " (needs ", min_units, ")"))
    } else {
      add("unit means", run_q1(um$data, y, x, um$covars, "cluster_unit", turn, B, B_fall, seed),
          paste0(base, if (um$units_kept < 30) "; low-information (fewer than 30 units)" else ""))
    }
  }
  out <- do.call(rbind, runs); rownames(out) <- NULL; out
}

run_q1_empty <- function() {
  t42 <- summarise_two_lines(NULL); names(t42) <- paste0("test_", names(t42))
  t43 <- summarise_two_lines(NULL); names(t43) <- paste0("turn_", names(t43)); t43$turn_status <- "not run"
  fs <- data.frame(fall = NA, lo95 = NA, hi95 = NA, fall_sd = NA, lo95_sd = NA, hi95_sd = NA, verdict = "not run", boot_failed = NA)
  names(fs) <- paste0("fall_", names(fs))
  cbind(n = NA, clusters = NA, turn = NA, t42, t43, fs)
}
