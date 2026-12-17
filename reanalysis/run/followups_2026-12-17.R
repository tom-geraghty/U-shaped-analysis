# Follow-ups, 17 December 2026. Committed before it was run.
#  A. The paper's moderation models (Hypothesis 2), refitted with clustered errors. EXPLORATORY: the registered plan
#     tests Hypothesis 2 by section 5, not by these models. Prompted by the outside check
#     (external/chatgpt-exploratory-2026-12-17), which refitted Study 5's in Python; here all three studies, in our code.
#     Model as the paper describes it: outcome ~ (safety + safety^2) * accountability + control + fixed effects.
#     Study 3: tenure + unit FE, clustered by unit. Study 4: tenure + organisation FE, clustered by organisation (four
#     clusters: CR1 p-values are unreliable there and the wild cluster bootstrap with six-point weights is given too).
#     Study 5: seniority + store FE, clustered by store; and store + year FE (seniority dropped, collinear).
#     Reported: the safety^2 x accountability coefficient with classical (iid), HC1 and CR1 standard errors, and the
#     simple slope of the outcome on safety at +1 SD safety and -1 SD accountability (the paper's evaluation point).
#  B. Plan 4.6 for section 5: Question 2 on Study 4 without its two lowest-safety units (registered sensitivity run).
#  C. The 32 warnings of the Study 5 year-effects run: which calls raised them (B = 99; warnings come from the fits).
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

# ---- A ----
specs <- list(
  list(study = "S3", y = "performance", ctrl = "tenure", fe = "cluster", cl = "cluster", label = "unit FE + tenure"),
  list(study = "S4", y = "performance", ctrl = "tenure", fe = "cluster", cl = "cluster", label = "organisation FE + tenure"),
  list(study = "S5", y = "service", ctrl = "seniority", fe = "cluster", cl = "cluster", label = "store FE + seniority"),
  list(study = "S5", y = "productivity", ctrl = "seniority", fe = "cluster", cl = "cluster", label = "store FE + seniority"),
  list(study = "S5", y = "service", ctrl = NULL, fe = c("cluster", "yearf"), cl = "cluster", label = "store + year FE"),
  list(study = "S5", y = "productivity", ctrl = NULL, fe = c("cluster", "yearf"), cl = "cluster", label = "store + year FE"))
rows <- list()
for (s in specs) {
  d <- load_study(s$study, dep); if (s$study == "S5") d$yearf <- factor(d$year)
  d <- d[complete.cases(d[, c("safety", "accountability", s$y, s$ctrl)]), ]
  d$s2 <- d$safety^2
  f <- as.formula(paste(s$y, "~ safety + s2 + accountability + safety:accountability + s2:accountability +",
                        paste(c(s$ctrl, paste0("factor(", s$fe, ")")), collapse = " + ")))
  fit <- lm(f, data = d); cl <- d[[s$cl]]; G <- length(unique(cl))
  Vi <- vcov(fit); Vh <- sandwich::vcovHC(fit, type = "HC1"); Vc <- sandwich::vcovCL(fit, cluster = cl, type = "HC1")
  term <- "s2:accountability"; b <- coef(fit)[[term]]
  x0 <- mean(d$safety) + sd(d$safety); a0 <- mean(d$accountability) - sd(d$accountability)
  L <- setNames(rep(0, length(coef(fit))), names(coef(fit)))
  L["safety"] <- 1; L["s2"] <- 2 * x0; L["safety:accountability"] <- a0; L["s2:accountability"] <- 2 * x0 * a0
  L[is.na(coef(fit))] <- 0; ok <- !is.na(coef(fit))
  slope <- sum(L[ok] * coef(fit)[ok])
  se_of <- function(V) sqrt(drop(t(L[ok]) %*% V[ok, ok] %*% L[ok]))
  p_t <- function(est, se, df) 2 * pt(-abs(est / se), df)
  boot_p <- if (G < 50) wcr_boot_p(f, d, term, cl, B = 9999, seed = 20261217)$p_boot else NA
  rows[[length(rows) + 1]] <- data.frame(study = s$study, outcome = s$y, model = s$label, n = nrow(d), clusters = G,
    interaction = b, se_iid = sqrt(Vi[term, term]), p_iid = p_t(b, sqrt(Vi[term, term]), fit$df.residual),
    se_hc1 = sqrt(Vh[term, term]), p_hc1 = p_t(b, sqrt(Vh[term, term]), fit$df.residual),
    se_cr1 = sqrt(Vc[term, term]), p_cr1 = p_t(b, sqrt(Vc[term, term]), G - 1), p_wild_bootstrap = boot_p,
    slope_hi_safety_lo_acc = slope, slope_se_iid = se_of(Vi), slope_p_iid = p_t(slope, se_of(Vi), fit$df.residual),
    slope_se_cr1 = se_of(Vc), slope_p_cr1 = p_t(slope, se_of(Vc), G - 1),
    slope_lo95_cr1 = slope - qt(.975, G - 1) * se_of(Vc), slope_hi95_cr1 = slope + qt(.975, G - 1) * se_of(Vc))
}
A <- do.call(rbind, rows); write.csv(A, file.path(outdir, "moderation_models_clustered.csv"), row.names = FALSE)
print(format(A[, c("study","outcome","model","n","clusters","interaction","p_iid","p_cr1","p_wild_bootstrap",
                   "slope_hi_safety_lo_acc","slope_p_iid","slope_p_cr1","slope_lo95_cr1","slope_hi95_cr1")], digits = 3), row.names = FALSE)

# ---- B ----
d4 <- load_study("S4", dep); d4 <- d4[complete.cases(d4[, c("safety", "accountability", "performance", "tenure")]), ]
low <- order(d4$safety)[1:2]; d4b <- d4[-low, ]
r <- run_q2(d4b, "S4", "performance", covars = c("tenure", "cluster"), cluster = "cluster", B = 9999, seed = 20261217, corner = "thirds")
B4 <- cbind(run = "two lowest units omitted", omitted_safety = paste(round(sort(d4$safety[low]), 2), collapse = " and "),
            n = r$counts$n, corner_sd = r$counts$sd_corner, corner_thirds = r$counts$thirds_corner, r$decision[, c("slope", "p", "verdict")])
write.csv(B4, file.path(outdir, "q2_S4_two_lowest_omitted.csv"), row.names = FALSE)
write.csv(r$model$curve, file.path(outdir, "q2_S4_two_lowest_omitted_curve.csv"), row.names = FALSE)
print(B4)

# ---- C ----
d <- load_study("S5", dep); d$yearf <- factor(d$year)
W <- list()
catch <- function(job, expr) withCallingHandlers(expr, warning = function(w) {
  W[[length(W) + 1]] <<- data.frame(job = job, call = paste(deparse(conditionCall(w))[1], collapse = ""), message = substr(conditionMessage(w), 1, 120))
  invokeRestart("muffleWarning") })
for (y in c("service", "productivity")) for (sp in list(A = c("seniority", "cluster"), B = c("cluster", "yearf"), C = c("seniority", "yearf")))
  catch(paste(y, paste(sp, collapse = "+")), { run_q1(d, y, "safety", sp, "cluster", if (y == "service") 4.09 else NA, 99, 19, 1); spline_fit(d, y, "safety", sp) })
W <- if (length(W)) do.call(rbind, W) else data.frame(job = character(0), call = character(0), message = character(0))
write.csv(W, file.path(outdir, "s5_year_warnings.csv"), row.names = FALSE)
if (nrow(W)) print(aggregate(list(count = rep(1, nrow(W))), W[, c("job", "message")], sum))
cat("warnings:", nrow(W), "\ndone\n")
