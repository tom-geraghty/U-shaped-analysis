# Tests for R/update_2026_12_17.R (sections A, C and D of the update to the registration, 17 December 2026), on made-up
# data only. Run from the repository root: Rscript reanalysis/tests/test_update_2026_12_17.R (about a minute).
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(what, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", what, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }

# ---- A. Which files ------------------------------------------------------------------------------------------------
td <- tempfile("deposit"); dir.create(td)
d1 <- simulate_study("S1", "straight", seed = 31)
d1$cluster <- as.integer(d1$cluster)
haven::write_dta(d1, file.path(td, "DatafileStudy1_paper.dta"))
d1u <- d1; d1u$performance[1:5] <- d1u$performance[1:5] + 0.5; d1u$extra <- 1
haven::write_dta(d1u, file.path(td, "DatafileStudy1_updated.dta"))
d2 <- simulate_study("S2", "straight", seed = 32); d2$cluster <- as.integer(d2$cluster)
haven::write_dta(d2, file.path(td, "DatafileStudy2_paper.dta"))
writeBin(as.raw(c(0, 5, 22, 7)), file.path(td, "._DatafileStudy1.dta"))      # a macOS placeholder, as in the deposit
writeLines("x", file.path(td, "notes.dta"))                                    # a name the rule does not cover

f <- suppressWarnings(deposit_files(td))
check("A: placeholder files are not taken as data", !any(startsWith(basename(f$path), "._")))
check("A: an unrecognised file name is left out with a warning",
      !is.null(tryCatch({ deposit_files(td); NULL }, warning = function(w) conditionMessage(w))) && !any(basename(f$path) == "notes.dta"))
pf <- primary_files(f)
check("A: the '_paper' file is primary for each study",
      all(pf$version[pf$role == "primary"] == "paper") && sum(pf$study == "S1") == 2 && sum(pf$study == "S2") == 1)
check("A: primary comes first within each study", pf$role[pf$study == "S1"][1] == "primary")
pf_o <- primary_files(f, override = c(S1 = "updated"))
check("A: if the read-me or authors name another file, it becomes primary and the other is still kept",
      pf_o$version[pf_o$study == "S1" & pf_o$role == "primary"] == "updated" &&
      pf_o$primary_by[pf_o$study == "S1"][1] == "override" && sum(pf_o$study == "S1") == 2)
check("A: an override naming a file that is not there is an error",
      !is.null(tryCatch({ primary_files(f, override = c(S2 = "updated")); NULL }, error = function(e) e)))

a <- read_deposit(file.path(td, "DatafileStudy1_paper.dta")); b <- read_deposit(file.path(td, "DatafileStudy1_updated.dta"))
cmp <- compare_files(a, b)
check("A: an identical copy is reported identical", compare_files(a, a)$identical)
check("A: a variable only in the second file is named", identical(cmp$only_b, "extra") && length(cmp$only_a) == 0)
check("A: changed values are counted, by variable",
      cmp$per_variable$n_differ_by_position[cmp$per_variable$variable == "performance"] == 5 &&
      all(cmp$per_variable$n_differ_by_position[cmp$per_variable$variable != "performance"] == 0))
check("A: the files are not reported identical", !cmp$identical)
r <- a[sample(nrow(a)), ]
cr <- compare_files(a, r)
check("A: a re-ordering is told apart from a change (differs by position, same rows as a set)",
      any(cr$per_variable$n_differ_by_position > 0) && cr$rows$identical_as_sets)
cd <- compare_files(a, a[-(1:3), ])
check("A: dropped rows are counted", cd$summary$paper[1] - cd$summary$updated[1] == 3 && cd$rows$rows_only_in_paper == 3)

an <- function(d) list(n = nrow(d), mean_safety = mean(d$safety))
run <- run_primary_then_secondary(pf, an)
check("A: Study 1 is run twice (paper, then updated), Study 2 once",
      identical(names(run$S1$results), c("paper", "updated")) && identical(names(run$S2$results), "paper"))
check("A: the file differences come with Study 1's results, and none for Study 2",
      !is.null(run$S1$file_differences) && is.null(run$S2$file_differences))
ag <- h1_agreement(list(results = list(paper = list(v = "supported"), updated = list(v = "not supported"))), function(x) x$v)
check("A: a disagreement on Hypothesis 1 between the two files is flagged, and both verdicts kept",
      !any(ag$agree) && nrow(ag) == 2)

# ---- C. Spline beside the two-lines test -----------------------------------------------------------------------------
ds <- simulate_study("S1", "straight", seed = 41, r = 0.5)
sp <- spline_fit(ds, "performance", "safety", covars = "tenure")
check("C: thin-plate spline, smoothing by REML, covariates in the model",
      sp$gam$method == "REML" && inherits(sp$gam$smooth[[1]], "tprs.smooth") && "tenure" %in% all.vars(formula(sp$gam)))
check("C: a 95% band is returned around the curve", all(sp$curve$lo95 <= sp$curve$fit & sp$curve$fit <= sp$curve$hi95))
check("C: on a straight line the curve does not fall at the top (drop under 0.1 SD of the outcome)",
      sp$summary$drop_peak_to_top < 0.1 * sd(ds$performance))
du <- simulate_study("S1", "inverted_u", seed = 42, r = 0.6, peak_z = 0)
su <- spline_fit(du, "performance", "safety")
check("C: on a strong inverted U the curve peaks inside the range and falls after it",
      su$summary$peak_inside && su$summary$drop_peak_to_top > 0.2 * sd(du$performance))
check("C: a factor covariate is held at its reference level", {
  dsf <- ds; dsf$grp <- factor(rep(c("a", "b"), length.out = nrow(ds)))
  s2 <- spline_fit(dsf, "performance", "safety", covars = c("tenure", "grp")); nrow(s2$curve) == 200 })

# ---- D. Every setting, the top read two ways, the one-way rule, the histogram ------------------------------------------
dk <- simulate_study("S4", "straight", seed = 51)
X <- cbind(safety = dk$safety, tenure = dk$tenure)
es <- krls_every_setting(X, dk$performance)
# The update's text says "ten settings around them" but lists nine (widths 1, 2, 4, 8; width 2 with five penalties).
# The code runs the settings the text lists, plus the 2023 default: ten rows. See the README note of 17 December.
check("D: one row for each setting in search (a): the 2023 default and the nine listed grid settings",
      nrow(es$table) == 10 && identical(es$table$setting, krls_settings(2)$setting))
check("D: the top is read from the raw effects as well as from the lowess line",
      all(c("line_end", "raw_mean_top", "n_top") %in% names(es$table)) && all(es$table$n_top == ceiling(0.025 * nrow(X))))
check("D: the raw mean is the mean of the top 2.5% of scores' pointwise effects", {
  u <- es$uncertainty[[1]]; p <- u$points; top <- p[order(-p$x), ][seq_len(ceiling(0.025 * nrow(p))), ]
  abs(es$table$raw_mean_top[1] - mean(top$effect)) < 1e-12 })
check("D: the top 2.5% of 474 is 12 observations",
      top_reading(list(points = data.frame(x = seq_len(474), effect = 0), line_end = 0))$n_top == 12)

mk <- function(lo, hi) list(points = data.frame(x = c(1, 2, 3, 3), effect = (lo + hi) / 2, lo = lo, hi = hi), line_end = 0)
w1 <- one_way_reading(mk(c(0, 0, -0.2, -0.1), c(1, 1, 0.1, 0.2)))
w2 <- one_way_reading(mk(c(0, 0, -0.5, -0.1), c(1, 1, -0.1, 0.2)))
w3 <- one_way_reading(mk(c(0, 0, 0.1, 0.2), c(1, 1, 0.5, 0.6)))
check("D rule: intervals at the top that include zero give no evidence of a negative effect",
      w1$verdict == "no evidence of a negative effect at the top" && w1$n_at_top == 2)
check("D rule: an interval wholly below zero is not counted as evidence of a fall",
      grepl("not counted as evidence of a fall", w2$verdict) && w2$any_wholly_below_zero)
check("D rule: intervals wholly above zero are reported as a positive effect", w3$verdict == "positive effect at the top")
check("D rule: the reading never counts as evidence of a fall",
      !any(c(w1$counts_as_evidence_of_fall, w2$counts_as_evidence_of_fall, w3$counts_as_evidence_of_fall)))
check("D rule: only the observations at the highest score are read", one_way_reading(mk(c(-9, -9, -0.2, -0.1), c(-8, -8, 0.1, 0.2)))$verdict ==
      "no evidence of a negative effect at the top")

png_file <- tempfile(fileext = ".png")
effect_plot(es$uncertainty[[1]], png_file)
check("D: the effect plot with a histogram beneath is written", file.exists(png_file) && file.size(png_file) > 10000)

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
