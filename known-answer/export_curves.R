# Writes the slopes and smoothed line for two of the saved family-height samples of 474 (typical and worst), for the figure.
suppressMessages(library(KRLS))
g <- read.csv("/home/claude/kadata/GaltonFamilies.csv"); d <- data.frame(x = g$midparentHeight, y = g$childHeight)
res <- read.csv("results/per_run.csv"); s <- res[grepl("^1 Galton", res$dataset) & res$n == 474, ]
pick <- c(typical = s$run[which.min(abs(s$end_slope - median(s$end_slope)))], worst = s$run[which.min(s$end_slope)])
set.seed(s$seed[1]); idx <- lapply(seq_len(200), function(i) sample(nrow(d), 474))
out <- NULL
for (w in names(pick)) { smp <- d[idx[[pick[w]]], ]; f <- krls(X = matrix(smp$x, ncol = 1), y = smp$y, sigma = 1, approx = "none", print.level = 0)
  pw <- f$derivatives[, 1]; l8 <- lowess(smp$x, pw, f = .8, iter = 0)
  cat(w, "run", pick[w], "end of line", round(tail(l8$y, 1), 4), "saved end_slope", round(s$end_slope[s$run == pick[w]], 4), "\n")
  out <- rbind(out, data.frame(sample = w, run = pick[w], kind = "dot", x = smp$x, v = pw), data.frame(sample = w, run = pick[w], kind = "line", x = l8$x, v = l8$y)) }
write.csv(out, "results/galton_474_curves.csv", row.names = FALSE)
