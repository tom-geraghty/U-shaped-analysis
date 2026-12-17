# Writes the known-answer input files from their R packages, for the Stata-lowess re-run (17 December 2026).
# GaltonFamilies from HistData; diamonds from ggplot2; cars from base R. NHANES is not written: it is not available on
# this machine's package index, and it failed the known-answer check and was dropped in the original run.
# Usage: Rscript export_data_stata_rerun.R <data dir>
d <- commandArgs(TRUE)[1]; dir.create(d, recursive = TRUE, showWarnings = FALSE)
write.csv(HistData::GaltonFamilies, file.path(d, "GaltonFamilies.csv"), row.names = FALSE)
write.csv(as.data.frame(ggplot2::diamonds), file.path(d, "diamonds.csv"), row.names = FALSE)
write.csv(datasets::cars, file.path(d, "cars.csv"), row.names = FALSE)
cat("HistData", as.character(packageVersion("HistData")), "ggplot2", as.character(packageVersion("ggplot2")), "\n")
