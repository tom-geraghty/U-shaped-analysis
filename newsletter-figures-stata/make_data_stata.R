# Data for the narrative's figures redrawn with Stata's lowess (17 December 2026). Committed before it was run.
# Run from the repository root: Rscript newsletter-figures-stata/make_data_stata.R <Galton data dir>
# 1. The first twelve synthetic Study 1 datasets (seeds 1 to 12, straight line, no dip), exactly as
#    newsletter-figures/make_data.R, with the line through the pointwise slopes drawn by Stata's lowess (span 0.8,
#    ties in safety averaged, as in stage 6). Writes twelve_lines_stata.csv (and R's line beside it for the check).
# 2. Two of the 200 family-height samples of 474 (known-answer/run_stata.R; seed 1474): the typical one (Stata end
#    nearest the median) and the worst (lowest Stata end), refitted, with both lines. Writes galton_474_curves_stata.csv.
source("reanalysis/R/common.R"); load_reanalysis(); source("simulation/stata_lowess.R"); suppressMessages(library(KRLS))
out <- "newsletter-figures-stata"; a <- commandArgs(TRUE)
st_line <- function(x, pw) { s <- stata_lowess(x, pw); m <- tapply(s$y, s$x, mean); data.frame(x = as.numeric(names(m)), y = as.vector(m)) }
L <- list(); ends <- numeric(12)
for (s in 1:12) { d <- simulate_study("S1", "straight", seed = s)
  f <- fit_krls(cbind(safety = d$safety, tenure = d$tenure), d$performance, sigma = 2)
  pw <- f$derivatives[, "safety"]; sl <- st_line(d$safety, pw); r8 <- lowess(d$safety, pw, f = .8, iter = 0); r8 <- r8[c("x", "y")]; r8 <- as.data.frame(r8)[!duplicated(r8$x), ]
  ends[s] <- tail(sl$y, 1)
  L[[s]] <- rbind(data.frame(seed = s, smoother = "stata", sl), data.frame(seed = s, smoother = "r", x = r8$x, y = r8$y)) }
write.csv(do.call(rbind, L), file.path(out, "twelve_lines_stata.csv"), row.names = FALSE)
cat("Stata line ends below zero in", sum(ends < 0), "of the first 12\n"); print(round(ends, 4))
g <- read.csv(file.path(a[1], "GaltonFamilies.csv")); d <- data.frame(x = g$midparentHeight, y = g$childHeight)
res <- read.csv("known-answer/results-stata/per_run.csv"); s <- res[grepl("^1 Galton", res$dataset) & res$n == 474, ]
pick <- c(typical = s$run[which.min(abs(s$end_slope_stata - median(s$end_slope_stata)))], worst = s$run[which.min(s$end_slope_stata)])
set.seed(s$seed[1]); idx <- lapply(seq_len(200), function(i) sample(nrow(d), 474)); G <- NULL
for (w in names(pick)) { smp <- d[idx[[pick[w]]], ]; f <- krls(X = matrix(smp$x, ncol = 1), y = smp$y, sigma = 1, approx = "none", print.level = 0)
  pw <- f$derivatives[, 1]; sl <- st_line(smp$x, pw)
  cat(w, "run", pick[w], "Stata end (ties averaged)", round(tail(sl$y, 1), 4), "saved end_slope_stata", round(s$end_slope_stata[s$run == pick[w]], 4), "\n")
  G <- rbind(G, data.frame(sample = w, run = pick[w], kind = "dot", x = smp$x, v = pw), data.frame(sample = w, run = pick[w], kind = "line", x = sl$x, v = sl$y)) }
write.csv(G, file.path(out, "galton_474_curves_stata.csv"), row.names = FALSE); cat("done\n")
