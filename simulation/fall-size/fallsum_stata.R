# Summary of the Stata-lowess fall sizes beside R's (17 December 2026). Rscript fallsum_stata.R S1 S2 S3 S4 S5
obs <- list(S1=c(.018,.23), S2=c(.080,.12), S3=c(.025,.052), S4=c(.011,.07), S5=c(.071,.073))   # read from the published figures, as fallsum.R
a <- commandArgs(trailingOnly=TRUE)
for (st in a) {
 d <- do.call(rbind, lapply(list.files(pattern=sprintf("^fallsize_stata_%s_seed", st)), read.csv)); o <- obs[[st]]
 cat(sprintf("\n== %s  published top fall %.3f, bottom %.3f\n", st, o[1], o[2]))
 for (nm in unique(d$truth)) { s <- d[d$truth==nm,]
  for (k in c("R", "Stata")) { tp <- if (k == "R") s$top else s$s_top; bt <- if (k == "R") s$bot else s$s_bot; q <- tp[tp > 0]
   cat(sprintf("  %-36s %-5s n %d | top fall %3.0f%% | size if any %.3f [%.3f, %.3f] | >= published top %3.0f%% | bottom %.3f, >= published bottom %3.0f%%\n",
    nm, k, nrow(s), 100*mean(tp>0), median(q), quantile(q,.1), quantile(q,.9), 100*mean(tp>=o[1]), median(bt), 100*mean(bt>=o[2]))) }
  cat(sprintf("  %-36s ties: last-rank end below zero %3.0f%% (stable order); across 20 random tie orders, datasets whose sign never changes %3.0f%%, mean share of orders below zero %3.0f%%; ties-averaged end below zero %3.0f%%\n",
    "", 100*mean(s$s_end_last<0), 100*mean(s$tie_neg_share %in% c(0,1)), 100*mean(s$tie_neg_share), 100*mean(s$s_end<0))) }
}
