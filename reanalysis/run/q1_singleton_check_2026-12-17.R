# Question 1 follow-up, 17 December 2026: the 24 warnings come from groups with one observation (hat value 1) inside
# Simonsohn's twolines(). Does dropping those groups move the breakpoint or change a verdict? Written and run in one
# step (not committed first); output printed only, recorded in results/q1/NOTES.md.
options(reanalysis.dir="/home/claude/u-shaped-analysis/reanalysis"); source(file.path(getOption("reanalysis.dir"),"R","common.R")); load_reanalysis()
dep <- file.path(Sys.getenv("CS_WORKDIR"), ".cache/deposit_2026-12-17")
for (j in list(c("S3","performance","tenure"), c("S5","service","seniority"), c("S5","productivity","seniority"))) {
  d <- load_study(j[1], dep); d <- d[complete.cases(d[, c("safety", j[2], j[3])]), ]
  sz <- table(d$cluster); single <- names(sz)[sz == 1]
  a <- suppressWarnings(rh_breakpoint(d, j[2], "safety", c(j[3], "cluster")))
  d2 <- d[!as.character(d$cluster) %in% single, ]; d2$cluster <- droplevels(factor(d2$cluster))
  b <- suppressWarnings(rh_breakpoint(d2, j[2], "safety", c(j[3], "cluster")))
  t2 <- summarise_two_lines(two_lines_cl(d2, j[2], "safety", b$xc, c(j[3], "cluster"), "cluster", B = 999, seed = 1))
  cat(sprintf("%s %s: %d one-observation groups of %d; breakpoint %.4f with them, %.4f without; without: slope1 %.3f p %.4f, slope2 %.3f p %.4f, inverted U %s\n",
      j[1], j[2], length(single), length(sz), a$xc, b$xc, t2$slope1, t2$p1, t2$slope2, t2$p2, t2$inverted_u))
}
