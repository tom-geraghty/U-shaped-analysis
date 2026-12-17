# Simulations re-run with Stata's lowess: results (17 December 2026)

Plan: `../STATA-LOWESS-PLAN.md` (committed c11b88a before running). Summary table: `stata_summary_stages1_2.csv`.
Per-dataset files: `stata_perrun_S1_seed101.csv`, `stata_perrun_S1_seed102.csv`, `stata_matched_perrun_S1_seed101.csv`,
`stata_matched_perrun_S1_seed102.csv` (column `s8` = Stata lowess endpoint, `e8` = R lowess endpoint); logs `stata_*.log`.

## Faithfulness check

The copies simulate the same datasets as the originals (every dataset's correlation is identical). In 7% to 13% of
datasets the KRLS fit itself differs from the original at about the third decimal place (median absolute difference
0.0005 to 0.0014 in the pointwise summaries), most likely because the penalty search runs on a different machine and
linear-algebra library from the first runs. Every count of signs that the paper and narrative quote reproduces
exactly: R line below zero 129, 169, 158 (main) and 177, 157 (matched); raw slopes at the top below zero 171 for the
straight line.

## Stages 1 and 2: Study 1, 200 datasets per truth

| Truth | R lowess line ends below zero | Stata lowess line ends below zero | Raw slopes at the top below zero |
|---|---|---|---|
| Straight line (no fall) | 129 (64.5%) | **167 (83.5%)** | 171 (85.5%) |
| Rises then flat (no fall) | 169 (84.5%) | 152 (76.0%) | 155 (77.5%) |
| Real fall (paper's reading, main run) | 158 (79.0%) | 170 (85.0%) | 172 (86.0%) |
| Rises then flat, matched signal | 177 (88.5%) | 156 (78.0%) | 159 (79.5%) |
| Real fall, matched signal | 157 (78.5%) | **168 (84.0%)** | 169 (84.5%) |

Paired, straight line: both negative 127, Stata only 40, R only 2, neither 31.

Reading. With the smoother the paper used, a straight line with no fall draws a dip at the top in 83.5% of datasets,
and a real fall draws one in 84.0%: the chart looks the same either way. With R's smoother the gap was 64.5% against
78.5%. The Stata line also tracks the raw slopes at the top far more closely (167 against 171) than R's line did.

## Stage 3: the kernel-width grid (Study 1 stand-in, 150 datasets per cell, seed 777)

Script `../krls_official_grid_stata.R sigma 150`; log `stata_grid_sigma.log`. The R column reproduces
`archive-2026-11-14/logs/grid_sigma.log` exactly (73%, 62%, 52%, 28% for the straight line).

| Kernel width (sigma^2) | Straight line: R line | Straight line: Stata line | Real fall: R line | Real fall: Stata line |
|---|---|---|---|---|
| 1 | 73% | 87% | 89% | 88% |
| 2 (the 2023 default) | 62% | 79% | 81% | 87% |
| 4 | 52% | 69% | 79% | 81% |
| 8 | 28% | 39% | 77% | 80% |

Reading. With the paper's smoother, a straight line draws a dip in 87% to 39% of datasets across kernel widths
(R: 73% to 28%). At the default width the two truths are 79% against 87%.

## Stage 4: real data with known answers (200 samples per size)

Script `known-answer/run_stata.R` (data from HistData 1.1.1, ggplot2 4.0.3 and base R; NHANES not available here and
dropped in the original run anyway). Results `known-answer/results-stata/`; log `known-answer/results-stata.log`.

Faithfulness. Same samples (same seeds and data). The R-lowess false-fall rates differ from the original run
(`known-answer/results/summary.txt`) by one or two samples in 200 in most cells (for example Galton at 474: 49.5%
against 48.5%; diamonds at 82: 37.0% against 38.0%), from the small fit differences noted above, which flip the sign
of endpoints sitting near zero. The two-lines and quadratic columns are unchanged.

| Data, sample size | R line falls (original run) | Stata line falls |
|---|---|---|
| Family heights, 82 | 77.0% | 83.5% |
| Family heights, 301 | 60.0% | 64.5% |
| Family heights, 474 | 48.5% | 58.5% |
| Family heights, 800 | 20.5% | 44.0% |
| Diamonds, 82 | 38.0% | 67.5% |
| Diamonds, 301 | 32.0% | 64.5% |
| Diamonds, 474 | 39.0% | 74.0% |
| Diamonds, 800 | 38.0% | 82.5% |

Reading. Read the paper's way, with its smoother, the chart shows a false fall in 44% to 83.5% of samples from real
data where the direction is not in doubt (R: 20.5% to 77%). The two-lines test finds a rise and fall in 3 of the
1,600 samples, as before.

## Stage 5: real team safety scores with a synthetic outcome (200 samples per row)

Script `hybrid-test/run_stata.R` on `hybrid-test/data/safety_scores.csv` (161 teams, Verwijs and Russo, Zenodo
10.5281/zenodo.10092333; mean 5.542, SD 0.661, the advance check passed). Results `hybrid-test/results-stata/`;
log `hybrid-test/results-stata.log`.

Faithfulness. Same samples. The R-lowess rates match the original run (`hybrid-test/results/summary.txt`) to within
three samples in 200 (for example straight line at 10%: 105 against 106; real fall at 25%: 115 against 112), from the
same small fit differences. The two-lines and squared-term columns are unchanged.

| Truth, share of variance | R line falls (original run) | Stata line falls |
|---|---|---|
| Straight line, 10% | 53.0% | 75.5% |
| Rises then flat, 10% | 79.0% | 67.5% |
| Real fall, 10% | 70.5% | 83.5% |
| Straight line, 5% | 66.5% | 82.0% |
| Rises then flat, 5% | 77.0% | 74.5% |
| Real fall, 5% | 78.0% | 92.5% |
| Straight line, 25% | 34.5% | 60.0% |
| Rises then flat, 25% | 72.5% | 67.0% |
| Real fall, 25% | 56.0% | 78.0% |
| Straight line, 82 teams, 10% | 65.0% | 85.5% |

Reading. On real team scores, with the paper's smoother, a straight line draws a fall in about three samples in four
(75.5%; R: 53%), close to the rate for a real fall (83.5%). The chart cannot tell the two apart. The rise-then-flat
rows move the other way (67.5% against 79%), but stay high. The two-lines test finds a rise and fall in at most
5.5% of samples, and in 0.5% where the truth is a straight line.

## Stage 6: what kind of data produces the published Figure 1? (shape search and whole-curve comparison)

Scripts `figure1-search/run_stata.R` and `whole-curve/run_stata.R` (plan detail in `../STATA-LOWESS-PLAN.md`, committed
before running). Results `figure1-search/results-stata/` and `whole-curve/results-stata/`. The published target is
unchanged (it was drawn with Stata's lowess); only the simulated lines change.

Faithfulness. Same datasets in every case (the squared-term fits and correlations match the original files). R's end
sign matches the original in all 9,200 Stage A plots, 3,598 of 3,600 whole-curve plots and 12,786 of 12,800 Stage B
plots (11 of the 14 differences at width 8), from the small fit differences seen in every stage.

Stage A (46 recipes, 200 datasets each, default width 2). Not ruled out: 17 of 18 recipes without a fall at the top
(R: 15 of 18) and 25 of 28 with one (R: 21 of 28). The plot still cannot tell the two kinds apart. The ranking moves:

| Recipe | Fall at the top? | Share of own plots farther out, Stata (R) |
|---|---|---|
| 33 The paper's own squared-term model, plain | No | 80.5% (42.0%) |
| 34 The same, rating grid | No | 76.0% (35.0%) |
| 37 Falls to 2.5, then rises, plain | No | 71.5% (58.0%) |
| 38 The same, rating grid | No | 45.0% (41.5%) |
| 44 Squared-term model, then falls above 4.5, rating grid | Yes | 41.5% (53.5%) |
| 43 The same, plain | Yes | 40.0% (74.0%) |
| 1 and 2 Straight line | No | 10.0% and 11.5% (10.0% and 11.0%) |

With R's smoother the closest recipe had a fall at the top; with the paper's smoother the closest four have none. The
six closest are the same six as before, so Stage B ran on the same recipes. Why: the paper's own squared-term model
bends upwards, and R's line through it almost never ended below zero (10.5%); Stata's does half the time (53%).

Whole-curve comparison (three truths, 500 datasets each, width 2). Of the 75 plots closest to the published one, 71
came from a straight line, 1 from rises-then-flat and 3 from a real fall (R: 70, 0, 5). By the plan's rule this
favours the straight line, as before. At width 8 (200 each): 17, 3 and 10 of 30, which by the rule does not separate
them (R: 18, 4, 8, which favoured the straight line). Every truth still misses the published dip at the low end and
the height of the peak (the published values sit above 87% to 100% of simulated plots on those features).

Stage B (the six closest recipes and both straight lines, 400 datasets each, four kernel widths). Share of own plots
lying farther out than the published plot, Stata (R):

| Recipe | Fall at top? | Width 1 | Width 2 | Width 4 | Width 8 |
|---|---|---|---|---|---|
| 33 Squared-term model, plain | No | 93.2 (36.0) | 74.8 (37.5) | 14.0 (18.0) | 5.0 (5.8) |
| 34 Squared-term model, grid | No | 91.8 (34.0) | 70.8 (27.5) | 9.8 (10.0) | 1.2 (2.0) |
| 37 Falls to 2.5, then rises, plain | No | 64.8 (60.2) | 54.2 (48.5) | 29.5 (7.5) | 2.8 (2.0) |
| 38 The same, grid | No | 66.8 (52.2) | 54.5 (41.2) | 20.8 (8.0) | 3.5 (1.8) |
| 43 Squared-term model, then falls above 4.5, plain | Yes | 30.0 (69.0) | 38.8 (81.5) | 59.5 (36.2) | 7.5 (5.2) |
| 44 The same, grid | Yes | 25.8 (63.2) | 30.0 (71.2) | 40.5 (25.2) | 7.0 (3.2) |
| 1 Straight line, plain | No | 25.0 (25.5) | 15.2 (16.8) | 8.5 (3.8) | 1.5 (0.5) |
| 2 Straight line, grid | No | 20.0 (19.2) | 13.0 (12.2) | 4.8 (6.5) | 0.8 (0.5) |

Reading. At the package's default width (2) and below, the published plot looks most like data with no fall at the
top: the paper's own squared-term model, which falls at low safety and then rises ever faster. At twice the default
(width 4), it looks most like the same low-end shape with a real fall above 4.5 (59.5% against 14.0% and 8.5%). At
four times the default (width 8), nothing fits well, and only the two recipes with a fall, and one without, stay above
the 5% bar. (Corrected 17 December, 16:30: this paragraph first called widths 4 and 8 "four times" and "eight times"
the default; the default is 2, as the second reviewer pointed out.) The percentages are compatibility scores: the
share of a recipe's own plots lying farther from its centre than the published plot. They are not probabilities that
a shape is true, and "not ruled out" does not make a shape a good explanation. So the answer
depends on the kernel width the paper did not report: at the default the closest shapes have no fall at the top; at
wider widths a fall above 4.5 fits better. Both kinds stay "not ruled out" at widths 1 to 4. The proper tests on these
recipes (two-lines, squared term) do not use the smoother and stand as before (`figure1-search/DEVIATIONS.md`).

## Fall sizes in all five studies, and the tie order (17 December 2026, at the second reviewer's request)

Script `fall-size/fallsize_all_stata.R` (committed before running), summary `fall-size/fallsize_stata_summary.log`.
Same datasets as the original fall-size runs; R's top-fall sign matches the original in all 3,000.

Share of datasets whose line ends below zero, R against Stata, by study (straight line / rises then flat / real fall):
S1 62/88/88 against 85/80/85; S2 80/91/90 against 92/87/90; S3 70/96/96 against 79/92/92; S4 43/96/86 against
60/94/90; S5 93/96/94 against 99/85/96. The size of the fall, where there is one, changes little (for example S1
straight line median 0.024 against 0.023 outcome points). With Stata's smoother a straight line produces a fall at
least as large as the published one in 22% to 48% of datasets across the five studies (R: 15% to 34%). (Those use the published falls rounded to three decimals; at full precision the straight-line range is 22% to 45%, `checks/second-review-2026-12-17/`.)

Tie order. For each of the 3,000 datasets, 20 random orderings of tied safety scores changed Stata's end value by at
most 4e-11, and never its sign. The end is computed at the highest score, where every tied observation sits in the
same window whatever the order. Averaging tied values (stage 6) and taking the last rank (stages 1 to 5) give the same
sign in 2,994 of 3,000 datasets. The six that differ all have ends near zero, but not all within rounding: the
largest pair is -0.0068 against +0.0103 (Study 1, rises then flat, run 68); the others lie within 0.009 of zero
(`fall-size/fallsize_stata_*.csv`, columns `s_end` and `s_end_last`). Corrected 17 December, 16:30, at the second
reviewer's prompting: this sentence first said all six sat within rounding of zero.

Integration (second reviewer, 17 December). `fallsize_all.R` and its Stata copy clip the line at zero before the
trapezoid rule rather than interpolating the exact crossing, as `whole-curve/run.R` does. This can slightly overstate
the size of a fall. The effect has not been measured; the share of datasets with a fall, and the end values, are
unaffected.

## Checks of the second reviewer's calculations (17 December 2026)

Recomputed here from `stata_perrun_S1_seed101/102.csv` and `stata_matched_perrun_S1_seed101/102.csv`: share of
Stata ends at or below the published -0.165, straight line 21.5%, rises then flat 22.0%, real fall 25.0%; area under
the ROC curve for telling a real fall from a straight line by the end value, R 0.667, Stata 0.553; likelihood ratio
of a negative end, R 157/129 = 1.217, Stata 168/167 = 1.006. All match the reviewer's figures.

## The second reviewer's further calculations, re-run (17 December 2026)

Whole-curve sensitivity to the choice of features, and fall-size AUCs: all reproduce exactly. See
`../checks/second-review-2026-12-17/NOTES.md`.
