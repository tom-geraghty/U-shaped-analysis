# Study 5 with year effects, 17 December 2026. EXPLORATORY: not part of the registered reanalysis (hx9wj). Prompted by
# an outside check (external/chatgpt-exploratory-2026-12-17) that found the within-store safety slope on service
# disappears once year fixed effects are added. Committed before it was run.
#
# Specifications, each for service and productivity:
#   A  store fixed effects + store seniority       (the paper's Table 9 model; our registered run)
#   B  store fixed effects + year fixed effects    (seniority dropped: within a store it rises one a year, so with
#                                                   both sets of fixed effects it is collinear, or nearly so)
#   C  year fixed effects + store seniority        (no store fixed effects)
# For each: the linear safety slope (CR1, t(G-1)); the two-lines test, test at the paper's turn and fall size
# (run_q1, as registered in every other respect); the spline (update C). For B, also section 5 (interaction model and
# binning). Plus the annual means and the panel's balance by year. Clusters are stores throughout.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

B <- 9999; B_fall <- 999; seed <- 20261217
d <- load_study("S5", dep); d$yearf <- factor(d$year)
specs <- list(A = c("seniority", "cluster"), B = c("cluster", "yearf"), C = c("seniority", "yearf"))
turns <- c(service = 4.09, productivity = NA)

# collinearity of seniority with store + year (reported, so the choice in B can be checked)
r2 <- summary(lm(seniority ~ cluster + yearf, data = d))$r.squared
cat("R-squared of seniority on store and year fixed effects:", r2, "\n")

annual <- do.call(rbind, lapply(split(d, d$year), function(z) data.frame(year = z$year[1], store_years = nrow(z),
  safety = mean(z$safety), accountability = mean(z$accountability), service = mean(z$service),
  productivity = mean(z$productivity), seniority = mean(z$seniority))))
write.csv(annual, file.path(outdir, "s5_annual_means.csv"), row.names = FALSE)

lin <- list(); q1 <- list(); spl <- list()
for (y in names(turns)) for (s in names(specs)) {
  cv <- specs[[s]]
  f <- lm(as.formula(paste(y, "~ safety +", paste(cv, collapse = " + "))), data = d)
  V <- sandwich::vcovCL(f, cluster = d$cluster, type = "HC1"); G <- length(unique(d$cluster))
  b <- coef(f)[["safety"]]; se <- sqrt(V["safety", "safety"]); tq <- qt(.975, G - 1)
  lin[[length(lin) + 1]] <- data.frame(outcome = y, spec = s, covariates = paste(cv, collapse = " + "), slope = b, se = se,
                                       lo95 = b - tq * se, hi95 = b + tq * se, p = 2 * pt(-abs(b / se), G - 1))
  cat(format(Sys.time()), y, s, "\n")
  q1[[length(q1) + 1]] <- cbind(outcome = y, spec = s, run_q1(d, y, "safety", cv, "cluster", turns[[y]], B, B_fall, seed))
  sp <- spline_fit(d, y, "safety", cv)
  spl[[length(spl) + 1]] <- cbind(outcome = y, spec = s, sp$summary)
}
write.csv(do.call(rbind, lin), file.path(outdir, "s5_linear_slopes.csv"), row.names = FALSE)
write.csv(do.call(rbind, q1), file.path(outdir, "s5_two_lines_by_spec.csv"), row.names = FALSE)
write.csv(do.call(rbind, spl), file.path(outdir, "s5_spline_by_spec.csv"), row.names = FALSE)

q2 <- list(); curve <- list()
for (y in names(turns)) {
  r <- interaction_model(d, y, covars = specs$B, cluster = "cluster")
  cf <- r$coef[r$coef$term %in% c("safety", "accountability", "safety:accountability"), ]
  q2[[length(q2) + 1]] <- cbind(outcome = y, spec = "B", cf)
  curve[[length(curve) + 1]] <- cbind(outcome = y, spec = "B", r$curve)
}
write.csv(do.call(rbind, q2), file.path(outdir, "s5_interaction_specB.csv"), row.names = FALSE)
write.csv(do.call(rbind, curve), file.path(outdir, "s5_slope_across_accountability_specB.csv"), row.names = FALSE)
writeLines(c(format(Sys.time()), capture.output(sessionInfo())), file.path(outdir, "session.txt"))
print(annual); print(do.call(rbind, lin))
print(do.call(rbind, q1)[, c("outcome", "spec", "test_xc", "test_slope1", "test_p1", "test_slope2", "test_p2", "test_inverted_u",
                             "turn_slope2", "turn_p2", "fall_fall_sd", "fall_lo95_sd", "fall_hi95_sd", "fall_verdict")])
print(do.call(rbind, spl)[, c("outcome", "spec", "edf", "x_at_peak", "drop_peak_to_top", "peak_inside")])
print(do.call(rbind, q2)); print(do.call(rbind, curve)[, c("outcome", "accountability_pct", "slope", "lo95", "hi95")])
cat("done\n")
