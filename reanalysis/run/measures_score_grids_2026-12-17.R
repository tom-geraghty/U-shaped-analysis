# Section 6 follow-up, 17 December 2026: is each score a mean of the printed number of items? For every value, the
# smallest denominator q (1 to 400) for which value * q is a whole number. A mean of k items on a whole-number scale
# has q dividing k (q no larger than k). Written and run in one step after the measures run (not committed first);
# it computes descriptions only and decides nothing.
# Note on the column share_fits_printed_items: it is the share whose denominator is no larger than the printed item
# count, which is what proration (a mean over the items answered) would also give.
options(reanalysis.dir="/home/claude/u-shaped-analysis/reanalysis"); source(file.path(getOption("reanalysis.dir"),"R","common.R")); load_reanalysis()
dep <- file.path(Sys.getenv("CS_WORKDIR"), ".cache/deposit_2026-12-17")
den <- function(x) vapply(x, function(v) { if (is.na(v)) return(NA_integer_); for (q in 1:400) if (abs(v*q - round(v*q)) < 1e-6) return(q); NA_integer_ }, 1L)
items <- c(S1.safety = 7, S1.performance = 4, S2.safety = 7, S3.safety = 7, S3.performance = 3)
out <- list()
for (s in c("S1","S2","S3")) { d <- load_study(s, dep)
  for (v in intersect(c("safety","accountability","performance"), names(d))) {
    q <- den(d[[v]]); k <- items[paste0(s, ".", v)]
    out[[length(out)+1]] <- data.frame(study = s, variable = v, n = sum(!is.na(q)) + sum(is.na(q)), printed_items = unname(k),
      share_fits_printed_items = if (is.na(k)) NA else mean(q %in% seq_len(k)[k %% seq_len(k) == 0 | TRUE] & (k %% q == 0 | q <= k), na.rm = TRUE),
      share_denominator_le_7 = mean(q <= 7, na.rm = TRUE), share_no_denominator_le_400 = mean(is.na(q)),
      median_denominator = median(q, na.rm = TRUE), max_denominator = max(q, na.rm = TRUE),
      common_denominators = paste(names(sort(table(q), decreasing = TRUE))[1:min(6, length(unique(na.omit(q))))], collapse = " "))
  } }
r <- do.call(rbind, out); print(r, right = FALSE)
write.csv(r, file.path(Sys.getenv("CS_WORKDIR"), "results", "measures", "measures_score_grids.csv"), row.names = FALSE)
