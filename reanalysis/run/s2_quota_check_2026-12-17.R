# Study 2: are ratings spread evenly within each unit, as a quota would make them? EXPLORATORY, 17 December 2026,
# committed before it was run (Tom's question about forced-distribution ratings). Descriptive only.
# For in-role (1 to 5, head of unit) and service (1 to 4, nurse supervisor): the overall shares; per unit with at least
# 10 rated nurses, the shares and a chi-square test against an even spread (simulated p, B = 9999); how much unit means
# vary compared with random allocation of the same ratings to the same unit sizes (a quota per unit makes unit means
# nearly equal); and the correlation of unit mean safety with unit mean rating.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
set.seed(20261217); d0 <- load_study("S2", dep); rows <- list(); units <- list()
for (y in c("inrole", "service")) {
  d <- d0[!is.na(d0[[y]]), ]; k <- sort(unique(d[[y]])); tab <- table(factor(d[[y]], levels = k))
  cat("\n==", y, ": n =", nrow(d), "in", length(unique(d$cluster)), "units; overall counts", paste(tab, collapse = " / "), "\n")
  um <- tapply(d[[y]], d$cluster, mean); sz <- tapply(d[[y]], d$cluster, length)
  sim <- replicate(9999, { s <- sample(d[[y]]); sd(tapply(s, d$cluster, mean)[names(sz)]) })
  obs_sd <- sd(um); p_low <- mean(sim <= obs_sd)
  cat(sprintf("SD of unit means: observed %.3f; under random allocation median %.3f (2.5%%-97.5%%: %.3f-%.3f); share of random allocations at or below observed: %.4f\n",
      obs_sd, median(sim), quantile(sim, .025), quantile(sim, .975), p_low))
  ms <- tapply(d$safety, d$cluster, mean)[names(um)]
  cat(sprintf("Correlation of unit mean safety with unit mean rating: %.3f (units: %d)\n", cor(ms, um), length(um)))
  for (u in names(sz)[sz >= 10]) { x <- table(factor(d[[y]][d$cluster == u], levels = k))
    ch <- suppressWarnings(chisq.test(x, simulate.p.value = TRUE, B = 9999))
    units[[length(units) + 1]] <- data.frame(outcome = y, unit = u, n = sum(x), t(as.vector(x)), chisq_p_even = ch$p.value, mean_rating = mean(d[[y]][d$cluster == u]), mean_safety = mean(d$safety[d$cluster == u])) }
  rows[[length(rows) + 1]] <- data.frame(outcome = y, n = nrow(d), units = length(um), sd_unit_means = obs_sd, sd_random_median = median(sim),
    share_random_at_or_below = p_low, cor_unit_safety_rating = cor(ms, um))
}
# Fixed after the first run stopped here (the two outcomes have 5 and 4 categories, so their rows cannot be bound):
# pad to five count columns.
U <- do.call(rbind, lapply(units, function(z) { cnt <- as.numeric(z[1, 4:(ncol(z) - 3)]); cnt <- c(cnt, rep(NA, 5 - length(cnt)))
  data.frame(z[, 1:3], t(setNames(cnt, paste0("count_", 1:5))), z[, (ncol(z) - 2):ncol(z)]) }))
write.csv(do.call(rbind, rows), file.path(outdir, "s2_quota_summary.csv"), row.names = FALSE)
write.csv(U, file.path(outdir, "s2_quota_by_unit.csv"), row.names = FALSE)
print(U, row.names = FALSE); cat("units with 10+ rated nurses whose spread differs from even at p < .05:", sum(U$chisq_p_even < .05), "of", nrow(U), "\ndone\n")
