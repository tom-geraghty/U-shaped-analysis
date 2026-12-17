# Section 6 (the measures) on the authors' data, 17 December 2026. Committed before it was run.
# The deposit holds scale scores only, no item responses, so the item-level checks of section 6 (the safety score as the
# mean of the items, Cronbach's alpha, rwg(J)) cannot be run; the script records that and does the rest:
#   - distribution of every score and outcome; for Study 2, the share in each rating value;
#   - group sizes for the clustering unit of each study;
#   - ICC1 and ICC2 (one-way ANOVA, k0) recomputed where the file holds individual scores (Studies 1, 2, 3), beside
#     the printed values; Studies 4 and 5 hold unit scores only, so their printed ICCs cannot be recomputed;
#   - whether each printed ICC1/ICC2 pair fits the printed group size (no data needed);
#   - Study 5: stores by number of years contributed;
#   - tenure: distribution and units;
#   - whether each outcome is constant within its unit (a unit-level rating entered for each person).
# Only the "_paper" files, plus Study 1's "_updated" file for the Study 1 rows.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

load_one <- function(s) if (s == "S1u") load_study("S1", dep, "secondary") else load_study(s, dep)
studies <- c("S1", "S1u", "S2", "S3", "S4", "S5")
scores <- list(S1 = c("safety", "performance", "tenure"), S1u = c("safety", "performance", "tenure"),
               S2 = c("safety", "inrole", "service", "tenure"),
               S3 = c("safety", "accountability", "performance", "tenure"),
               S4 = c("safety", "accountability", "performance", "tenure"),
               S5 = c("safety", "accountability", "service", "productivity", "seniority"))
dist <- list(); sizes <- list(); icc <- list(); within <- list(); ten <- list()
for (s in studies) {
  d <- load_one(s)
  for (v in scores[[s]]) {
    x <- d[[v]]
    dist[[length(dist) + 1]] <- cbind(study = s, variable = v, distribution_summary(x),
                                      share_at_observed_max = mean(x[!is.na(x)] == max(x, na.rm = TRUE)),
                                      missing = sum(is.na(x)))
    if (v %in% c("tenure", "seniority")) ten[[length(ten) + 1]] <- cbind(study = s, variable = v, tenure_summary(x))
    # constant within the clustering unit?
    if (!(s %in% c("S4", "S5"))) {
      sdw <- tapply(x, d$cluster, function(z) if (sum(!is.na(z)) > 1) sd(z, na.rm = TRUE) else NA)
      within[[length(within) + 1]] <- data.frame(study = s, variable = v, groups_with_2plus = sum(!is.na(sdw)),
                                                 groups_constant = sum(sdw < 1e-10, na.rm = TRUE))
    }
  }
  sizes[[length(sizes) + 1]] <- cbind(study = s, unit = "cluster", group_sizes(d$cluster))
  if (s == "S4") sizes[[length(sizes) + 1]] <- cbind(study = s, unit = "unit (rows)", group_sizes(d$unit))
  if (!(s %in% c("S4", "S5"))) for (v in setdiff(scores[[s]], "tenure"))
    icc[[length(icc) + 1]] <- cbind(study = s, variable = v, icc_anova(d[[v]], d$cluster))
}
b <- function(x) do.call(rbind, x)
write.csv(b(dist), file.path(outdir, "measures_distributions.csv"), row.names = FALSE)
write.csv(b(sizes), file.path(outdir, "measures_group_sizes.csv"), row.names = FALSE)
write.csv(b(icc), file.path(outdir, "measures_icc_recomputed.csv"), row.names = FALSE)
write.csv(b(within), file.path(outdir, "measures_constant_within_unit.csv"), row.names = FALSE)
write.csv(b(ten), file.path(outdir, "measures_tenure.csv"), row.names = FALSE)
write.csv(published_icc_consistency(), file.path(outdir, "measures_printed_icc_consistency.csv"), row.names = FALSE)

d2 <- load_one("S2")
write.csv(rbind(cbind(variable = "inrole", category_shares(d2$inrole)), cbind(variable = "service", category_shares(d2$service))),
          file.path(outdir, "measures_study2_categories.csv"), row.names = FALSE)
d5 <- load_one("S5"); p5 <- study5_panel(d5$cluster, d5$year)
write.csv(cbind(stores = p5$stores, store_years = p5$store_years, as.data.frame(p5$stores_by_years)),
          file.path(outdir, "measures_study5_panel.csv"), row.names = FALSE)
writeLines(c(format(Sys.time()), capture.output(sessionInfo())), file.path(outdir, "session.txt"))
print(b(icc)); print(published_icc_consistency()); print(b(within)); print(b(sizes)); print(p5$stores_by_years)
cat("done\n")
