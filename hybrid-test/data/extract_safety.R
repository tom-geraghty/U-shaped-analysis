# Builds data/safety_scores.csv from the Verwijs and Russo replication package (data/Replication_Package.zip):
# safety = mean of ContinuousImprovementPS1, PS2 and PS3 in "Data/8. Aggregated (Interaction Terms).sav", as in run.R.
# Usage, from hybrid-test/: Rscript data/extract_safety.R
z <- "data/Replication_Package.zip"; td <- tempfile(); dir.create(td)
unzip(z, files = "Data/8. Aggregated (Interaction Terms).sav", exdir = td)
d <- haven::read_sav(file.path(td, "Data", "8. Aggregated (Interaction Terms).sav"))
s <- rowMeans(as.data.frame(d[, c("ContinuousImprovementPS1", "ContinuousImprovementPS2", "ContinuousImprovementPS3")]))
stopifnot(length(s) == 161, abs(mean(s) - 5.54) <= .03, abs(sd(s) - .66) <= .03)   # run.R's advance check
write.csv(data.frame(safety = s), "data/safety_scores.csv", row.names = FALSE)
cat(sprintf("161 teams, mean %.3f, SD %.3f\n", mean(s), sd(s)))
