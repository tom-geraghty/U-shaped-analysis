# Study 3's descriptive table, which the paper does not print (its Table 3 repeats Table 2). 17 December 2026.
# Laid out as the paper's Tables 1, 2, 5 and 8: mean and SD of each variable, and the correlations among them, on the
# 365 employees of the "_paper" file. Correlations are plain Pearson correlations across employees, as the paper's
# other tables appear to be; two-sided p-values with n - 2 df ignore clustering in units and are given only to match
# the paper's convention. Cronbach's alpha cannot be computed (no item responses deposited); the paper's printed values
# for Study 3 (safety .88, accountability .83, in-role .90) are carried in the note.
# Also, beside it, the same correlations at the unit level (37 unit means), since performance is unit-rated.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()
d <- load_study("S3", dep)
v <- c(tenure = "Tenure (years)", safety = "Psychological safety", accountability = "Accountability", performance = "In-role performance")
tab <- function(x, label) {
  k <- names(v); n <- nrow(x)
  desc <- data.frame(level = label, variable = unname(v), n = n, mean = sapply(x[k], mean), sd = sapply(x[k], sd), row.names = NULL)
  r <- cor(x[k]); p <- outer(seq_along(k), seq_along(k), Vectorize(function(i, j) cor.test(x[[k[i]]], x[[k[j]]])$p.value))
  for (j in seq_along(k)) { desc[[paste0("r", j)]] <- ifelse(seq_along(k) > j, r[, j], NA); desc[[paste0("p", j)]] <- ifelse(seq_along(k) > j, p[, j], NA) }
  desc
}
um <- aggregate(d[names(v)], by = list(unit = d$cluster), FUN = mean)
out <- rbind(tab(d, "employees"), tab(um, "unit means"))
write.csv(out, file.path(outdir, "s3_table3_descriptives_correlations.csv"), row.names = FALSE)
cat("organisations:", length(unique(d$organisation)), " units:", length(unique(d$cluster)), "\n")
print(table(organisation = d$organisation))
print(format(out, digits = 3), row.names = FALSE)
