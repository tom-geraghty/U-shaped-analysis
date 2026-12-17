# Check: the R version gives the Python version's values on the Question 1 pointwise slopes
# (reanalysis/results/lowess_check/lowess_vs_published_lines.csv, column Stata_end). Run from the repository root.
source("simulation/stata_lowess.R")
ref <- read.csv("reanalysis/results/lowess_check/lowess_vs_published_lines.csv")
files <- c("Fig 1" = "S1_performance", "Fig 2a" = "S2_service", "Fig 2b" = "S2_inrole", "Fig 3" = "S3_performance",
           "Fig 7a" = "S5_service", "Fig 7b" = "S5_productivity")
fail <- 0
for (f in names(files)) {
  p <- read.csv(file.path("reanalysis/results/q1", paste0("krls_points_", files[[f]], ".csv")))
  a <- tail(stata_lowess(p$x, p$effect)$y, 1); b <- stata_lowess_end(p$x, p$effect); r <- ref$Stata_end[ref$figure == f]
  ok <- abs(a - r) < 1e-9 && abs(b - r) < 1e-9; fail <- fail + !ok
  cat(sprintf("%-7s full %.10f  end-only %.10f  python %.10f  %s\n", f, a, b, r, if (ok) "ok" else "MISMATCH"))
}
cat(fail, "failure(s)\n")
