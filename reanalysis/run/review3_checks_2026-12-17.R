# Two checks raised by the editorial review of 17 December 2026 (EXPLORATORY). Committed before it was run.
# A. Study 5: the paper's service and productivity models (store FE + seniority, CR1 by store) on all years, and with
#    each year left out in turn; plus yearly means of safety, accountability, service and productivity.
# B. Study 3: the paper's moderation model (followups section A: safety, safety squared, accountability and both
#    interactions, unit FE + tenure, CR1 by unit, wild cluster bootstrap) with accountability as deposited and with
#    accountability replaced by its unit mean, as the paper says it was aggregated. Also how many units have
#    accountability varying within them.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
cr1p <- function(fit, term, cl) { V <- sandwich::vcovCL(fit, cluster = cl, type = "HC1"); b <- coef(fit)[[term]]; se <- sqrt(V[term, term]); G <- length(unique(cl))
  c(est = b, se = se, p = 2 * pt(-abs(b / se), G - 1), G = G) }
# A
d <- load_study("S5", dep)
ym <- aggregate(cbind(safety, accountability, service, productivity) ~ year, data = d, mean); ym$n <- as.vector(table(d$year))
write.csv(ym, file.path(outdir, "s5_yearly_means.csv"), row.names = FALSE); print(ym)
A <- list()
for (y in c("service", "productivity")) for (drop in c(NA, sort(unique(d$year)))) {
  e <- if (is.na(drop)) d else d[d$year != drop, ]
  f <- lm(as.formula(paste(y, "~ safety + seniority + factor(cluster)")), data = e); r <- cr1p(f, "safety", e$cluster)
  A[[length(A) + 1]] <- data.frame(outcome = y, left_out = ifelse(is.na(drop), "none", drop), n = nrow(e), stores = r[["G"]], slope = r[["est"]], se = r[["se"]], p_cr1 = r[["p"]]) }
A <- do.call(rbind, A); write.csv(A, file.path(outdir, "s5_leave_one_year_out.csv"), row.names = FALSE); print(format(A, digits = 3), row.names = FALSE)
# B
s <- load_study("S3", dep); s <- s[complete.cases(s[, c("performance", "safety", "accountability", "tenure")]), ]
ns <- table(s$cluster); wv <- tapply(s$accountability, s$cluster, function(v) length(unique(round(v, 6))) > 1)
cat(sprintf("\nStudy 3: %d people, %d units; units with 2+ people: %d; of those, accountability varies within %d\n", nrow(s), length(ns), sum(ns > 1), sum(wv[names(ns)[ns > 1]])))
s$acc_unit <- ave(s$accountability, s$cluster); s$s2 <- s$safety^2
B <- list()
for (v in c("accountability", "acc_unit")) {
  s$z <- s[[v]]
  f <- performance ~ safety + s2 + z + safety:z + s2:z + tenure + factor(cluster)
  fit <- lm(f, data = s); r <- cr1p(fit, "s2:z", s$cluster)
  pb <- wcr_boot_p(f, s, "s2:z", s$cluster, B = 9999, seed = 20261217)$p_boot
  B[[length(B) + 1]] <- data.frame(accountability = ifelse(v == "accountability", "as deposited", "unit mean"), n = nrow(s), units = r[["G"]],
    interaction_s2_acc = r[["est"]], se_cr1 = r[["se"]], p_cr1 = r[["p"]], p_wild = pb) }
B <- do.call(rbind, B); write.csv(B, file.path(outdir, "s3_unit_mean_accountability.csv"), row.names = FALSE); print(format(B, digits = 3), row.names = FALSE)
cat("done\n")
