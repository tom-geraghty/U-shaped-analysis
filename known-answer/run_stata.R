# COPY made 17 December 2026 of known-answer/run.R, changed only to (1) add Stata's lowess endpoint beside R's from the
# same fits (columns end_slope_stata, false_fall_stata; see simulation/STATA-LOWESS-PLAN.md) and (2) skip NHANES when
# its file is absent: it failed the known-answer check in the original run and was dropped there, so the datasets kept,
# their order and the seeds are unchanged. Usage as run.R.
# Known-answer test on real data. Follows known-answer/PLAN.md (commit b808c42), written before this was run.
# Usage: Rscript run.R <data dir> <output dir> [samples per size, default 200]
suppressMessages({library(KRLS); library(parallel)})
a <- commandArgs(trailingOnly = TRUE); ddir <- a[1]; odir <- a[2]; REPS <- if (length(a) > 2) as.integer(a[3]) else 200L
dir.create(odir, showWarnings = FALSE, recursive = TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1])))
v <- file.path(here, "..", "reanalysis", "vendor", "statuser")
for (f in c("message2.R", "validate.R", "twolines.R")) source(file.path(v, f))   # Simonsohn's own two-lines code, vendored unchanged
source(file.path(here, "..", "simulation", "stata_lowess.R"))

# ---- data -------------------------------------------------------------------------------------------------------
g <- read.csv(file.path(ddir, "GaltonFamilies.csv"))
has_nh <- file.exists(file.path(ddir, "NHANES.rda"))
if (has_nh) { e <- new.env(); load(file.path(ddir, "NHANES.rda"), envir = e); nh <- as.data.frame(e$NHANES)
nh <- nh[!is.na(nh$Age) & nh$Age >= 2 & nh$Age <= 20 & !is.na(nh$Height), c("ID", "Age", "Height")]
nh <- nh[!duplicated(nh$ID), ] }          # the package repeats some people; one row per person
dm <- read.csv(file.path(ddir, "diamonds.csv")); cr <- read.csv(file.path(ddir, "cars.csv"))
D <- list("1 Galton: parents' height -> child's height" = data.frame(x = g$midparentHeight, y = g$childHeight),
          "2 NHANES ages 2-20: age -> height"            = if (has_nh) data.frame(x = nh$Age, y = nh$Height) else NULL,
          "3 Diamonds: carat -> price"                   = data.frame(x = dm$carat, y = dm$price),
          "4 Cars: speed -> stopping distance"           = data.frame(x = cr$speed, y = cr$dist))
D <- D[!vapply(D, is.null, logical(1))]

# ---- check on the known answer, before any KRLS -----------------------------------------------------------------
sink(file.path(odir, "known_answer_check.txt"), split = TRUE)
cat("CHECK ON THE KNOWN ANSWER (all rows; mean outcome in the top 2.5% of the predictor against the 90th-97.5th band)\n")
keep <- character(0)
for (nm in names(D)) { d <- D[[nm]]; q <- quantile(d$x, c(.9, .975)); top <- d$x >= q[2]; band <- d$x >= q[1] & d$x < q[2]; note <- ""
  if (!any(band)) { band <- d$x >= max(d$x[d$x <= q[1]]) & d$x < q[2]      # DEVIATION from the plan, made before any KRLS run: with few rows and tied
    note <- " [band empty because of ties; widened down to the nearest observed value]" }   # values the band can be empty (cars). See DEVIATIONS.md
  ok <- mean(d$y[top]) >= mean(d$y[band])
  cat(sprintf("  %-46s rows %5d | r %.2f | band mean %9.2f (n %d) | top mean %9.2f (n %d) | %s\n", nm, nrow(d), cor(d$x, d$y),
              mean(d$y[band]), sum(band), mean(d$y[top]), sum(top), paste0(if (ok) "passes" else "FAILS: dropped", note)))
  if (ok) keep <- c(keep, nm) }
sink()

# ---- one sample ---------------------------------------------------------------------------------------------------
one <- function(d, keep_curve = FALSE) {
  x <- d$x; y <- d$y
  f <- krls(X = matrix(x, ncol = 1), y = y, sigma = 1, approx = "none", print.level = 0)   # as in our simulations: sigma = number of predictors, exact fit
  pw <- f$derivatives[, 1]; l8 <- lowess(x, pw, f = .8, iter = 0)
  e8 <- tail(l8$y, 1); nonneg <- which(l8$y >= 0)
  share <- if (e8 < 0) (max(x) - (if (length(nonneg)) l8$x[max(nonneg)] else min(x))) / diff(range(x)) else 0
  q <- summary(lm(y ~ x + I(x^2)))$coefficients; pk <- -q[2, 1] / (2 * q[3, 1])
  quad <- q[3, 1] < 0 && q[3, 4] < .05 && pk > min(x) && pk < max(x)
  tl <- tryCatch(twolines(y ~ x, graph = 0, data = data.frame(x = x, y = y), quiet = TRUE), error = function(e) NULL)
  tl_fall <- if (is.null(tl)) NA else as.numeric(tl$b2 < 0 && tl$p2 < .05)
  tl_u <- if (is.null(tl)) NA else as.numeric(tl$b1 > 0 && tl$p1 < .05 && tl$b2 < 0 && tl$p2 < .05)
  s8 <- stata_lowess_end(x, pw)
  r <- c(n = length(x), cor = cor(x, y), end_slope = e8, false_fall = as.numeric(e8 < 0), end_slope_stata = s8, false_fall_stata = as.numeric(s8 < 0), share_range_below = share,
         top_mean_slope = mean(pw[x >= quantile(x, .975)]), quad_inverted_u = as.numeric(quad), twolines_fall = tl_fall, twolines_u = tl_u)
  if (keep_curve) list(r = r, x = x, pw = pw, l8 = l8) else r
}

# ---- samples ------------------------------------------------------------------------------------------------------
sizes <- c(82, 301, 474, 800); tasks <- list()
for (k in seq_along(keep)) { nm <- keep[k]; if (nrow(D[[nm]]) <= 82) next
  for (n in sizes) if (n < nrow(D[[nm]])) tasks[[length(tasks) + 1]] <- list(nm = nm, n = n, seed = 1000 * k + n) }
run_task <- function(t) { set.seed(t$seed); d <- D[[t$nm]]
  idx <- lapply(seq_len(REPS), function(i) sample(nrow(d), t$n))                 # all samples drawn first, so each can be redrawn exactly
  out <- t(sapply(seq_len(REPS), function(i) c(run = i, one(d[idx[[i]], ]))))
  data.frame(dataset = t$nm, seed = t$seed, out) }
pr <- file.path(odir, "per_run.csv")
if (file.exists(pr) && Sys.getenv("REUSE") == "1") { res <- read.csv(pr)       # summarise saved runs without refitting (used once, 5 Dec 2026:
} else {                                                                      # the first full run stopped at a typing error in the summary text below)
res <- do.call(rbind, mclapply(tasks, run_task, mc.cores = max(1, detectCores() - 1), mc.preschedule = FALSE))
small <- keep[sapply(keep, function(nm) nrow(D[[nm]]) <= 82)]
for (nm in small) res <- rbind(res, data.frame(dataset = nm, seed = NA, run = 1, t(one(D[[nm]]))))
write.csv(res, pr, row.names = FALSE) }

# ---- summary ------------------------------------------------------------------------------------------------------
sink(file.path(odir, "summary.txt"), split = TRUE)
cat(sprintf("\nKRLS %s, sigma = 1, exact fit (approx = 'none'), one predictor. Lowess span 0.8 through the pointwise slopes. %d samples per size.\n", packageVersion("KRLS"), REPS))
cat("false fall = the lowess line through the pointwise slopes is below zero at the highest observed value of the predictor\n\n")
cat(sprintf("%-46s %4s %5s %6s | %10s %12s | %9s %13s %10s | %12s\n", "dataset", "n", "runs", "r", "FALSE FALL", "share<0(med)", "quadratic", "2-lines fall", "2-lines U", "STATA FALL"))
for (nm in unique(res$dataset)) for (n in sort(unique(res$n[res$dataset == nm]))) { s <- res[res$dataset == nm & res$n == n, ]
  cat(sprintf("%-46s %4d %5d %6.2f | %9.1f%% %12.2f | %8.1f%% %12.1f%% %9.1f%% | %11.1f%%\n", nm, n, nrow(s), mean(s$cor), 100 * mean(s$false_fall),
              if (any(s$false_fall == 1)) median(s$share_range_below[s$false_fall == 1]) else 0, 100 * mean(s$quad_inverted_u),
              100 * mean(s$twolines_fall, na.rm = TRUE), 100 * mean(s$twolines_u, na.rm = TRUE), 100 * mean(s$false_fall_stata))) }
cat("\nshare<0(med): among samples with a false fall, the median share of the predictor's range over which the line is below zero at the top.\n")
cat("two-lines columns: Simonsohn's own code (vendored). 'fall' = significant negative second line; 'U' = both lines significant with opposite signs.\n")
sink()

# ---- pictures: for each dataset at n = 474 (or all rows), the typical sample and the worst ---------------------------------
for (nm in unique(res$dataset)) { d <- D[[nm]]; n <- if (nrow(d) > 474) 474 else nrow(d); s <- res[res$dataset == nm & res$n == n, ]
  pick <- if (nrow(s) > 1) c(typical = s$run[which.min(abs(s$end_slope - median(s$end_slope)))], worst = s$run[which.min(s$end_slope)]) else c(all = 1)
  png(file.path(odir, sprintf("plot_%s.png", substr(nm, 1, 1))), width = 1500, height = 700, res = 150); par(mfrow = c(1, length(pick)), mar = c(4.5, 4.5, 3, 1))
  for (w in names(pick)) { if (nrow(s) > 1) { set.seed(s$seed[1]); idx <- lapply(seq_len(REPS), function(i) sample(nrow(d), n)); o <- one(d[idx[[pick[w]]], ], TRUE) } else o <- one(d, TRUE)
    plot(o$x, o$pw, pch = 16, cex = .5, col = "#7f7f7f", xlab = "predictor", ylab = "pointwise slope (KRLS)", main = sprintf("%s\n%s sample, n = %d", nm, w, n), cex.main = .85)
    lines(o$l8, col = "#0072B2", lwd = 3); abline(h = 0, lty = 2) }
  dev.off() }
cat("done\n")
