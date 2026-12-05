# Re-running the two newest tests: plan for a second reviewer

Written 5 December 2026. For a reviewer, human or AI, who did not write the code. Not yet carried out.

## Why

The whole-curve comparison (`whole-curve/`) and the real-scores test (`hybrid-test/`) were each
planned, coded, run and read by one session. Both are now quoted in the drafts. Nobody else has
run either one.

## What to do

### A. Reproduce (same code, same seeds)

1. Install R with the KRLS package, version 1.7.1. Record the R and package versions.
2. Whole-curve. From `whole-curve/`:
   `Rscript run.R sim 401 2 250 a.csv`, `Rscript run.R sim 402 2 250 b.csv`,
   `Rscript run.R sim 403 8 200 c.csv`, then `Rscript run.R score a.csv b.csv c.csv out`.
   Compare `out/summary.txt` with `results/summary.txt`. Report every difference.
3. Real-scores test. Get `Replication Package.zip` from Zenodo, doi 10.5281/zenodo.10092333
   (md5 f1bdbd18f5ea311ebcc9380018423748). Build `safety.csv` as the header of `hybrid-test/run.R`
   says. Then `Rscript run.R safety.csv out 200`. Compare `out/summary.txt` with
   `results/summary.txt`. Report every difference.

### B. Read the code against the plans

4. Read `whole-curve/PLAN.md` then `whole-curve/run.R`. Does the code do what the plan says? Check
   in particular: the three truths, the eleven features, how the gaps are scaled, the closest 5%,
   and the two-standard-error rule. Read `DEVIATIONS.md`. Is anything missing from it?
5. The same for `hybrid-test/PLAN.md`, `run.R` and `DEVIATIONS.md`. Check in particular: the noise
   level for "explains 10% of the variance", the turning points of the two curved truths, and the
   definitions of a fall for each of the three methods.

### C. Rebuild one piece independently

6. Without copying `run.R`, write your own short script for the real-scores test, straight-line
   truth at 10%, 200 datasets, with a seed of your choice. Your rate will not equal 53% exactly.
   Say whether it falls inside or outside the published 95% interval of 46% to 60%.

### D. Stress the conclusions

7. Whole-curve: the result depends on which features are compared. Drop each feature in turn and
   re-score (the per-dataset features are in `results/features_seed*.csv`, so no re-fitting is
   needed). Does the straight line still come first every time? Then try the two features where no
   truth fits (`fall_bottom`, `peak`) removed together.
8. Whole-curve: none of the three truths reproduces the published figure well. Suggest what a
   fourth truth would need to look like to do so.
9. Real-scores test: say whether "explains 10% of the variance" is a reasonable level against the
   correlations that Eldor et al. (2023) report between safety and performance.

## What to hand back

One file, `SECOND-RUN-REPORT.md`: versions; whether A reproduced exactly; findings from B, item by
item; the rate from C; the tables from D; and anything else that looks wrong. Do not edit the
scripts, the results or the drafts. Report disagreements; do not resolve them.

If either result does not hold up, say so plainly. That is the finding we most need.
