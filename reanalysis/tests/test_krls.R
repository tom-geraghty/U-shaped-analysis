# Tests for R/krls.R on made-up data. Run from the repository root: Rscript reanalysis/tests/test_krls.R (about 3 minutes).
source("reanalysis/R/common.R"); load_reanalysis()
fails <- 0
check <- function(what, ok) { cat(if (isTRUE(ok)) "PASS" else "FAIL", what, "\n"); if (!isTRUE(ok)) fails <<- fails + 1 }
# A fake published figure: snap each point to the pixel grid and drop dots hidden under others.
make_dots <- function(x, y, xpp, ypp) { px <- round(x / xpp); py <- round(y / ypp); keep <- !duplicated(cbind(px %/% 2, py %/% 2))
  data.frame(x = px[keep] * xpp, y = py[keep] * ypp, x_per_px = xpp, y_per_px = ypp) }

# Pointwise standard errors use the package's own formula: they reproduce its effects and its standard error for the average
d <- simulate_study("S1", "inverted_u", seed = 3, r = 0.4)
X <- cbind(safety = d$safety, tenure = d$tenure, model.matrix(~ cluster, d)[, -1])
f <- fit_krls(X, d$performance, sigma = ncol(X))
p <- krls_pointwise_se(f)
check("pointwise effects reproduce the package's", max(abs(p$effect - f$derivatives[, 1])) < 1e-10)
check("pointwise formula reproduces the package's standard error for the average", abs(p$var_average / f$var.avgderivatives[1, 1] - 1) < 1e-8)
check("dummy columns raise no KRLS 1.7 warning (2023 behaviour pinned)",
      is.null(tryCatch({ fit_krls(X, d$performance, sigma = ncol(X)); NULL }, warning = function(w) conditionMessage(w))))
u <- krls_uncertainty(f)
check("4.5: intervals, fitted band and line returned", all(u$points$lo <= u$points$hi) && nrow(u$line) == nrow(X) && is.finite(u$line_end))
check("fast route equals the package", max(abs(krls_effects_fast(X, d$performance, 3.3, 0.7)[, 1] - fit_krls(X, d$performance, 3.3, 0.7)$derivatives[, 1])) < 1e-10)

# Study 4 sized data, Fig 5's pixel scale
d4 <- simulate_study("S4", "straight", seed = 21)
X4 <- cbind(safety = d4$safety, tenure = d4$tenure); y4 <- d4$performance
xpp <- 0.01; ypp <- 0.004
tr <- fit_krls(X4, y4, sigma = 4)
dots <- make_dots(X4[, 1], tr$derivatives[, 1], xpp, ypp)
s <- krls_search(list(X = X4, y = y4), dots)
check("registered grid: a setting on the grid is found and matches every dot",
      s$best$setting == "grid: width 4, penalty by leave-one-out" && s$best$share_matched == 1)

tr <- fit_krls(X4, y4, sigma = 2.7, lambda = 0.3)
dots <- make_dots(X4[, 1], tr$derivatives[, 1], xpp, ypp)
s_grid <- krls_search(list(X = X4, y = y4), dots)
s_cont <- krls_search_continuous(list(X = X4, y = y4), dots)
check("off-grid setting: the registered grid falls short", s_grid$best$share_matched < 0.9)
check("off-grid setting: the continuous search matches every dot", s_cont$best$share_confirmed == 1)

set.seed(9); y_alt <- y4; i <- sample(length(y4), 3); y_alt[i] <- y4[rev(i)]
s_alt <- krls_search_continuous(list(X = X4, y = y_alt), dots)
check("altered data (three outcomes swapped): the continuous search cannot match the dots", s_alt$best$share_confirmed < 0.9)

# Two samples (Study 4: all units, or the two lowest omitted): the one the dots came from is chosen
lowest <- order(X4[, 1])[1:2]
tr <- fit_krls(X4[-lowest, ], y4[-lowest], sigma = 2)
dots <- make_dots(X4[-lowest, 1], tr$derivatives[, 1], xpp, ypp)
s2 <- krls_search(list("all units" = list(X = X4, y = y4), "two lowest omitted" = list(X = X4[-lowest, ], y = y4[-lowest])), dots)
check("sample variants: the sample the dots came from is chosen", s2$best$sample == "two lowest omitted" && s2$best$share_matched == 1)

cat("\n", fails, "failure(s)\n"); quit(status = as.integer(fails > 0))
