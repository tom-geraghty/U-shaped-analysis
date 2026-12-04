# Appendix chart for the lay report: how many similar people each estimate leans on, by safety score.
# Same synthetic dataset as make_data.R (seed 19). Similarity is the KRLS kernel at the 2023 default width (2) on
# standardised safety and tenure; "similar people" is the sum of each person's similarities to everyone else.
# Run from the repository root: Rscript report-2026-12-04/similar_people.R
source("reanalysis/R/common.R"); load_reanalysis()
d <- simulate_study("S1", "straight", seed = 19)
X <- scale(cbind(d$safety, d$tenure)); K <- exp(-as.matrix(dist(X))^2 / 2)
f <- fit_krls(cbind(safety = d$safety, tenure = d$tenure), d$performance, sigma = 2)
cat("kernel matches the package's:", max(abs(K - f$K)) < 1e-10, "\n")
eff <- rowSums(K) - 1
b <- cut(d$safety, c(1, 1.75, 2.25, 2.75, 3.25, 3.75, 4.25, 4.75, 5), include.lowest = TRUE)
out <- data.frame(band = levels(b), people = as.integer(table(b)), similar = round(tapply(eff, b, mean)))
print(out, row.names = FALSE); write.csv(out, "report-2026-12-04/similar_people.csv", row.names = FALSE)
