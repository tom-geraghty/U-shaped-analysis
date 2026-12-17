# Shared helpers. Source this first: source("reanalysis/R/common.R") from the repository root.
reanalysis_dir <- function() {
  d <- getOption("reanalysis.dir", "reanalysis")
  if (!dir.exists(d)) stop("Run from the repository root, or set options(reanalysis.dir = ...)")
  d
}
load_reanalysis <- function() {
  for (f in c("published.R", "step0.R", "twolines_cl.R", "q1.R", "simulate.R", "krls.R", "sensitivity.R", "q2.R", "measures.R", "update_2026_12_17.R", "mapping.R")) source(file.path(reanalysis_dir(), "R", f), local = globalenv())
  load_twolines()
  invisible(TRUE)
}
