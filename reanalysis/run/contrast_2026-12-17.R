# Moderation contrast, 17 December 2026. Committed before it was run. EXPLORATORY: the registered test of Hypothesis 2
# is section 5 (update F), which found the corner too thin to test. This re-runs, in our own code, the contrast the
# independent follow-up audit reported (external/independent-followup-2026-12-17/README.md): in the paper's model,
# the slope of the outcome on safety at +1 SD safety, at +1 SD accountability minus at -1 SD accountability.
# Models as run/followups_2026-12-17.R (section A). Safety is centred at its +1 SD point (xc = safety - x0), so that the
# coefficient of xc:accountability is the change in that slope per unit of accountability; the contrast is that
# coefficient times 2 SD of accountability, and its CR1 and wild-cluster-bootstrap p-values are that coefficient's.
# Also reported: the slope at each of the two accountability points, with CR1 errors.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
specs <- list(
  list(study = "S3", y = "performance", ctrl = "tenure", fe = "cluster", label = "unit FE + tenure"),
  list(study = "S4", y = "performance", ctrl = "tenure", fe = "cluster", label = "organisation FE + tenure"),
  list(study = "S5", y = "service", ctrl = "seniority", fe = "cluster", label = "store FE + seniority"),
  list(study = "S5", y = "productivity", ctrl = "seniority", fe = "cluster", label = "store FE + seniority"),
  list(study = "S5", y = "service", ctrl = NULL, fe = c("cluster", "yearf"), label = "store + year FE"),
  list(study = "S5", y = "productivity", ctrl = NULL, fe = c("cluster", "yearf"), label = "store + year FE"))
rows <- list()
for (s in specs) {
  d <- load_study(s$study, dep); if (s$study == "S5") d$yearf <- factor(d$year)
  d <- d[complete.cases(d[, c("safety", "accountability", s$y, s$ctrl)]), ]
  x0 <- mean(d$safety) + sd(d$safety); sa <- sd(d$accountability); ma <- mean(d$accountability)
  d$xc <- d$safety - x0; d$xc2 <- d$xc^2
  f <- as.formula(paste(s$y, "~ xc + xc2 + accountability + xc:accountability + xc2:accountability +",
                        paste(c(s$ctrl, paste0("factor(", s$fe, ")")), collapse = " + ")))
  fit <- lm(f, data = d); cl <- d$cluster; G <- length(unique(cl)); Vc <- sandwich::vcovCL(fit, cluster = cl, type = "HC1")
  term <- "xc:accountability"; b <- coef(fit)[[term]]; se <- sqrt(Vc[term, term])
  slope_at <- function(a) { L <- setNames(rep(0, length(coef(fit))), names(coef(fit))); L["xc"] <- 1; L[term] <- a
    ok <- !is.na(coef(fit)); est <- sum(L[ok] * coef(fit)[ok]); sev <- sqrt(drop(t(L[ok]) %*% Vc[ok, ok] %*% L[ok]))
    c(est = est, p = 2 * pt(-abs(est / sev), G - 1)) }
  hi <- slope_at(ma + sa); lo <- slope_at(ma - sa)
  boot <- if (G < 50) wcr_boot_p(f, d, term, cl, B = 9999, seed = 20261217)$p_boot else NA
  rows[[length(rows) + 1]] <- data.frame(study = s$study, outcome = s$y, model = s$label, n = nrow(d), clusters = G,
    contrast = 2 * sa * b, contrast_se_cr1 = 2 * sa * se, contrast_p_cr1 = 2 * pt(-abs(b / se), G - 1),
    contrast_lo95 = 2 * sa * (b - qt(.975, G - 1) * se), contrast_hi95 = 2 * sa * (b + qt(.975, G - 1) * se),
    contrast_p_wild = boot, slope_hi_acc = hi[["est"]], slope_hi_acc_p = hi[["p"]], slope_lo_acc = lo[["est"]], slope_lo_acc_p = lo[["p"]])
}
A <- do.call(rbind, rows); write.csv(A, file.path(outdir, "moderation_contrast.csv"), row.names = FALSE)
print(format(A, digits = 3), row.names = FALSE); cat("done\n")
