# Tests for R/measures.R (plan section 6) on made-up data. Run from the repository root: Rscript reanalysis/tests/test_measures.R
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(what, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", what, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }
set.seed(1)

# Items on a 1-5 scale, three reverse-coded, with a true group effect (ICC1 = 0.2) and 50 groups of 20
J <- 50; m <- 20; g <- rep(seq_len(J), each = m); n <- J * m
latent <- rnorm(J, 0, sqrt(0.2))[g] + rnorm(n, 0, sqrt(0.8))
items <- as.data.frame(sapply(1:7, function(i) pmin(5, pmax(1, round(3 + latent + rnorm(n, 0, 0.6))))))
names(items) <- paste0("ps", 1:7); rev_items <- c("ps1", "ps4", "ps5")
raw <- items; for (r in rev_items) raw[[r]] <- 6 - raw[[r]]          # as administered
d <- cbind(raw, cluster = factor(g)); d$safety <- rowMeans(items)
chk <- scale_score_check(d, paste0("ps", 1:7), "safety", reverse = rev_items)
check("scale score: the mean of the items, reverse-coded as stated, is recognised", chk$share_exact == 1)
check("scale score: forgetting the reverse-coding is caught", scale_score_check(d, paste0("ps", 1:7), "safety")$share_exact < 0.5)

check("alpha: a known formula case (two identical items give 1)", abs(cronbach_alpha(data.frame(a = 1:10, b = 1:10)) - 1) < 1e-12)

ic <- icc_anova(d$safety, d$cluster)
r <- replicate(200, { y <- rnorm(J, 0, sqrt(0.2))[g] + rnorm(n, 0, sqrt(0.8)); icc_anova(y, g)$icc1 })
check("ICC1 is unbiased for a known group effect (true 0.2; average over 200 data sets)", abs(mean(r) - 0.2) < 0.02)
check("ICC2 equals k ICC1 / (1 + (k - 1) ICC1) with equal groups", abs(ic$icc2 - m * ic$icc1 / (1 + (m - 1) * ic$icc1)) < 1e-10)

perfect <- data.frame(a = rep(4, 20), b = rep(4, 20)); gg <- rep(1:4, each = 5)
check("rwg(J): perfect agreement gives 1", all(rwg_j(perfect, gg, A = 5)$per_group == 1))
unif <- as.data.frame(matrix(sample(1:5, 7 * 4000, TRUE), ncol = 7))
check("rwg(J): uniform random answers give values near 0", rwg_j(unif, rep(1:40, each = 100), A = 5)$summary$median < 0.25)
check("rwg(J): groups of one are left out", rwg_j(perfect[1:6, ], c(1, 1, 1, 2, 2, 3), A = 5)$summary$groups == 2)

gs <- group_sizes(c(rep(1, 10), rep(2, 2), 3))
check("group sizes: mean, harmonic mean and groups of one", gs$groups == 3 && abs(gs$mean - 13 / 3) < 1e-12 && abs(gs$harmonic_mean - 3 / (1 / 10 + 1 / 2 + 1)) < 1e-12 && gs$groups_of_one == 1)

ccon <- icc_consistency(0.2, 20 * 0.2 / (1 + 19 * 0.2), k = 20)
check("ICC consistency: an exact pair implies its own group size", abs(ccon$implied_k - 20) < 1e-9 && abs(ccon$expected_icc2_at_printed_k - ccon$icc2) < 1e-12)
pc <- published_icc_consistency()
check("ICC consistency: printed pairs are all checked (S1, S4 x2, S5 x2)", nrow(pc) == 5)

sh <- category_shares(c(1, 2, 2, 3, 3, 3))
check("category shares sum to 1", abs(sum(sh$share) - 1) < 1e-12 && sh$n[sh$category == "3"] == 3)

p5 <- study5_panel(store = c(1, 1, 1, 1, 2, 2, 3), year = c(1, 2, 3, 4, 1, 2, 4), respondents_store = c(1, 1, 2), respondents_year = c(1, 2, 1))
check("Study 5 panel: stores by years contributed", identical(as.integer(p5$stores_by_years), c(1L, 1L, 1L)) && p5$store_years == 7)

check("tenure: months flagged", grepl("months", tenure_summary(c(1, 24, 120))$units_hint))
check("tenure: years not flagged", tenure_summary(c(0.5, 3, 12, 30))$units_hint == "consistent with years")

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
