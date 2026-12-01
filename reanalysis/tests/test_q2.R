# Tests for R/q2.R (plan section 5) on made-up data. Run from the repository root: Rscript reanalysis/tests/test_q2.R
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(what, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", what, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }
B <- 199

# Made-up data with a chosen safety-accountability correlation and a chosen truth. G clusters.
make_q2 <- function(n = 600, G = 60, rho = -0.2, truth = c("additive", "corner_fall"), seed = 1) {
  truth <- match.arg(truth); set.seed(seed)
  g <- sample(rep(seq_len(G), length.out = n)); u <- rnorm(G, 0, 0.3)[g]
  x <- rnorm(n); z <- rho * x + sqrt(1 - rho^2) * rnorm(n)
  mu <- if (truth == "additive") 0.4 * x + 0.2 * z else 0.4 * x - 1.2 * pmax(x - median(x), 0) * (z < quantile(z, 1/3))
  data.frame(cluster = factor(g), safety = 4 + 0.8 * x, accountability = 3.8 + 0.9 * z, tenure = rnorm(n),
             performance = 4 + 0.5 * mu + u + rnorm(n, 0, 0.5))
}

# 5.1
d <- make_q2(rho = 0)
cc <- corner_counts(d)
check("5.1: SD corner counted by its definition", cc$sd_corner == sum(d$safety >= mean(d$safety) + sd(d$safety) & d$accountability <= mean(d$accountability) - sd(d$accountability)))
check("5.1: thirds table covers every observation", sum(cc$thirds_table) == nrow(d))

# 5.2: the slope at a given accountability equals b_x + b_xz * z, with the CR1 interval
im <- interaction_model(d, "performance", covars = "tenure")
b <- coef(im$fit); w <- im$curve$accountability[5]
check("5.2: slope across accountability is b_safety + b_interaction x accountability", abs(im$curve$slope[5] - (b[["safety"]] + b[["safety:accountability"]] * w)) < 1e-12)
check("5.2: support reported at each point (observations near it, and their safety range)", all(c("n_near", "safety_min_near", "safety_max_near") %in% names(im$curve)))

# 5.3: binning recovers the slopes of a piecewise truth (safety slope +0.4 in the top two thirds, -0.4 in the bottom)
set.seed(3); n <- 1500; db <- data.frame(cluster = factor(sample(100, n, TRUE)), safety = rnorm(n), accountability = rnorm(n), tenure = rnorm(n))
tb <- thirds(db$accountability); db$performance <- ifelse(tb == 1, -0.4, 0.4) * db$safety + rnorm(n, 0, 0.3)
be <- binning_estimator(db, "performance", covars = "tenure", B = B)
check("5.3: binning recovers a slope of -0.4 in the bottom third and +0.4 above", abs(be$slope[1] + 0.4) < 0.08 && all(abs(be$slope[2:3] - 0.4) < 0.08))
check("5.3: the linear model cannot show the switch (its slope stays positive in the bottom third)", be$linear_model_slope[1] > be$slope[1] + 0.2)

# 5.4: a real fall in the corner is found; an additive truth is not; a thin corner is not testable
dc <- make_q2(n = 2000, G = 80, rho = -0.3, truth = "corner_fall", seed = 4)
dec <- q2_decision(dc, "performance", covars = "tenure", B = B)
check("5.4: a real fall in the corner, with a large corner, is supported", dec$verdict == "supported")
da <- make_q2(n = 2000, G = 80, rho = -0.3, truth = "additive", seed = 5)
check("5.4: an additive truth is not supported", q2_decision(da, "performance", covars = "tenure", B = B)$verdict == "not supported")
ds <- make_q2(n = 150, G = 15, rho = 0.5, truth = "corner_fall", seed = 6)
dsd <- q2_decision(ds, "performance", covars = "tenure", B = B, corner = "sd")
check("5.4: the thirds corner decides by default (Tom, 1 Dec)", q2_decision(ds, "performance", covars = "tenure", B = B)$corner_rule == "thirds")
check("5.4: a corner under 20 is reported as not testable, with its count", grepl("^not testable: sd corner holds", dsd$verdict) && dsd$corner_sd < 20)
dth <- q2_decision(ds, "performance", covars = "tenure", B = B, corner = "thirds")
check("5.4: the corner rule is a choice, and both counts are always reported", dth$corner_rule == "thirds" && !is.na(dth$corner_sd) && !is.na(dth$corner_thirds))
d15 <- make_q2(n = 3000, G = 15, rho = -0.3, truth = "corner_fall", seed = 7)
check("5.4: with fewer than 50 clusters the wild cluster bootstrap decides", q2_decision(d15, "performance", covars = "tenure", B = B)$p_method == "wild cluster bootstrap")

# 5.5
ai <- accountability_itself(d, "performance", covars = "tenure")
check("5.5: accountability's association reported alone and with safety", nrow(ai$association) == 2)
check("5.5: on an additive truth with accountability helping, no safety range where less accountability is better (interval)", all(is.na(ai$safety_range_lower_accountability_better_ci)))

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
