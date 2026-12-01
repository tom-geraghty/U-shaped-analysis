# Tests for R/sensitivity.R (plan 4.6) on made-up data. Run from the repository root: Rscript reanalysis/tests/test_sensitivity.R
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(what, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", what, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }
B <- 199; Bf <- 49

d1 <- simulate_study("S1", "straight", seed = 2)
s1 <- sensitivity_q1(d1, "S1", "performance", covars = c("tenure", "cluster"), turn = 4.75, B = B, B_fall = Bf)
check("Study 1: runs as planned, without covariates, and on unit means", identical(s1$run, c("as planned", "no covariates", "unit means")))
check("Study 1: 11 clusters, so the wild cluster bootstrap decides", s1$test_p_method[1] == "wild cluster bootstrap")
check("Study 1 unit means: one row per unit, the unit's own fixed effect dropped and noted",
      s1$n[3] == 11 && grepl("dropped at unit level: cluster", s1$note[3]) && grepl("low-information", s1$note[3]))

um <- unit_means_data(d1, "performance", "safety", c("tenure", "cluster"))
u1 <- as.character(d1$cluster[1])
check("unit means: covariates are averaged within the unit", abs(um$data$tenure[um$data$unit == u1] - mean(d1$tenure[d1$cluster == u1])) < 1e-12)

d1s <- d1; d1s$cluster <- factor(ifelse(seq_len(nrow(d1)) <= 2, "tiny", as.character(d1$cluster)))
um_s <- unit_means_data(d1s, "performance", "safety", "tenure", min_size = 3)
check("unit means: a unit with fewer than 3 respondents is left out", !("tiny" %in% um_s$data$unit) && um_s$units_kept == um_s$units_total - 1)

s1b <- sensitivity_q1(d1, "S1", "performance", covars = "tenure", B = B, B_fall = Bf, min_units = 20)
check("unit means: not run, with the reason, when too few units", s1b$fall_verdict[3] == "not run" && grepl("^not run", s1b$note[3]))

d4 <- simulate_study("S4", "inverted_u", seed = 3, r = 0.5)
s4 <- sensitivity_q1(d4, "S4", "performance", covars = c("tenure", "cluster"), B = B, B_fall = Bf)
low <- sort(d4$safety)[1:2]
check("Study 4: the two lowest units are omitted in the third run", s4$run[3] == "two lowest units omitted" && s4$n[3] == 80 &&
      grepl(paste(round(low, 2), collapse = " and "), s4$note[3], fixed = TRUE))
check("Study 4: no unit-means run (already unit level)", !("unit means" %in% s4$run))

d2 <- simulate_study("S2", "straight", seed = 4)
s2 <- sensitivity_q1(d2, "S2", "inrole", covars = c("tenure", "cluster"), turn = 6.3, B = B, B_fall = Bf)
check("Study 2: 58 clusters, so CR1 with t(G-1) decides", s2$test_p_method[1] == "CR1, t(G-1)")
check("4.3: the paper's turning point is tested where both sides have data", s2$turn_status[1] == "tested" && s2$turn_n_above[1] >= 2)
check("4.3: a turning point beyond the data is reported as not testable, not dropped", all(s2$turn_status %in% c("tested", "not testable: fewer than 2 observations on one side")))
check("no-covariates run differs from the planned run", s2$test_slope1[1] != s2$test_slope1[2])

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
