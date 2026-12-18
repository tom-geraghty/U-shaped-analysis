# Results on the authors' data, 17 December 2026

*Written on 17 December 2026; three exploratory results added on 18 December (marked below). Published here rather than on OSF because registration hx9wj was made without an OSF project to hold it.*

The authors of Eldor, Hodor and Cappelli (2023) deposited their data on OSF (osf.io/p3r2q) late on 16 December 2026, with a corrected Study 1 file from which 47 duplicate records had been removed. We submitted a dated update to our registration (osf.io/hx9wj) at 10:16 UTC on 17 December, before opening any data file, and committed the analysis code before running it.

Everything is in the repository https://github.com/tom-geraghty/U-shaped-analysis, at commit ea11d03 or later (the 18 December additions at the commit that adds this file):
- the day's report, with every number and the file it comes from: reanalysis/results/REPORT-2026-12-17.md
- a guide for anyone checking the work: reanalysis/REVIEWER.md
- the scripts (reanalysis/run/), the results (reanalysis/results/) and the figures (reanalysis/results/figures/)
- the simulations re-run with the paper's smoother: simulation/results/STATA-LOWESS-RESULTS.md

A fresh copy of the repository, run again on the same deposit, gave byte-identical results (reanalysis/results/rerun/).

**Registered analyses**

- Reproduction. 65 of 66 printed counts, means, standard deviations and correlations match; the one that does not is a rounding difference. The points of all seven published KRLS figures are reproduced, each at the software's 2023 default kernel width. The smoothed lines through them were drawn with Stata's lowess, not R's: drawn that way, five of the six lines we digitised are reproduced almost exactly (reanalysis/results/lowess_check/).
- Hypothesis 1 (plan section 4). The authors' data show no reliable fall at high safety. None of 22 runs of the two-lines test meets the decision rule for an inverted U. For the primary outcomes, performance rises above the breakpoint in Studies 1, 2 and 3. At the paper's stated turning points no line falls reliably. The fall-size verdict is undetermined: the estimates are zero, but the intervals cannot rule out a small fall.
- The paper's method (plan 4.5, update D). At the settings that reproduce each figure, the slope plot dips below zero near the top of the safety range in most studies. Under the reading rule registered on 17 December, which reads the pointwise intervals, none of these dips counts as evidence of a fall.
- Hypothesis 2 (plan section 5). The authors' data contain too few high-safety, low-accountability cases to test the claim, so the study provides no evidence for it. The corner holds 17, 12 and 18 observations in Studies 3, 4 and 5, against the 20 the plan requires.
- Measures (plan section 6). The deposit holds scale scores only, so alpha and within-group agreement cannot be recomputed. Several points are questions for the authors; they are listed in the report.

**Exploratory analyses (not registered)**

- Study 5 with year effects. Mean safety and accountability drop sharply in 2016 while service rises. With year as well as store fixed effects, the within-store fall in service disappears (slope +0.054, p = .35). Our registered model followed the paper's and left year out.
- The paper's moderation models with clustered errors. The safety-squared by accountability interaction holds in Study 3 but not in Studies 4 and 5. A direct contrast of the slopes at high and low accountability, at high safety, is significant in Study 3 (p = .003) and for Study 5 service (p = .016), so accountability does moderate the relationship within the paper's model. In both, the difference comes mostly from a positive slope where accountability is high. The slope at high safety and low accountability, the harm Hypothesis 2 describes, is negative but not significant at 5% for any outcome.
- Hypothesis 2 without the 20-observation minimum (added 18 December; reanalysis/results/q2_no_minimum/). The registered verdict stands, but if the minimum is ignored the decision rule still finds no support in any study. Study 3 comes closest: among 29 people in 15 units with low accountability and above-median safety, the slope is -1.31 (wild bootstrap p = .053). Study 4's test sample spans two units, so it cannot be tested. Study 5 shows nothing (service +0.39, p = .17; productivity -11.6, p = .84).
- Study 3 with accountability averaged within units (added 18 December; reanalysis/results/review3/). The paper says accountability was aggregated to the unit, but it varies within all 36 units with two or more people. Replacing it with the unit mean, the safety-squared by accountability interaction goes from 0.605 (p = .003) to 0.564 (p = .088, CR1).
- Study 5, leaving one year out (added 18 December; reanalysis/results/review3/). In the paper's service model the slope on safety is -0.204 (p < .001) on all years. Without 2015 it is -0.026 (p = .68); without 2016, +0.065 (p = .48); without 2017 or 2018 it stays negative and significant. Productivity is not significant whichever year is left out.
- Study 3's descriptive table, which the paper does not print, and figures of performance against safety with the two lines drawn over the data.
- Two independent exploratory checks, run with different software, prompted the year-effects, clustering and smoothing analyses. Both are in the repository unchanged (reanalysis/external/). Where they overlap with our results they agree, and the points that were new to us have been checked in our own code.

**Our simulations, re-run with the paper's smoother (exploratory)**

Our earlier simulations drew the smoothed line with R's lowess. Re-run with Stata's rule on the same datasets:
- Synthetic data shaped like Study 1: with no fall built in, the line ends below zero in 83.5% of 200 datasets; with a real fall, in 84.0% (R: 64.5% and 78.5%). At the default kernel width a line ending below zero is about equally likely either way (likelihood ratio 1.006). The two separate as the kernel width grows (39% against 80% at four times the default).
- Expected-direction benchmarks (family heights, diamond prices): a false fall in 44% to 83.5% of samples (R: 20.5% to 77%). Real team safety scores with a straight-line outcome: 75.5% (R: 53%).
- Which kinds of data could produce the published Study 1 plot: data with and without a fall at the top both can. At the default kernel width the closest shapes have no fall at the top; at twice the default, a shape with a fall above 4.5 fits best. Which fits best depends on the kernel width, which the paper does not report.
- Shuffling the order of tied safety scores never changed the sign of the line's end, in 3,000 datasets across the five studies.

**Added 18 December: the low end of the paper's line (exploratory)**

- In Study 1 the paper's line is below zero at the bottom of the safety scale as well as the top. The low-end stretch covers 69 of the 474 people (scores up to 2.45) and reaches −0.28; the top-end stretch the paper reads as a fall covers 9 (scores from 4.8) and reaches −0.17.
- Read the way the paper reads the top, that would mean the people with the least psychological safety perform better than those just above them.
- The registered two-lines runs find no reliable fall there: below the break at 2.95 the slope is −0.08 (p = .51); above it, +0.42 (p = .0009).
- The same low-end dip appears in Study 2 (both outcomes) and Study 3. Details: `results/low_end/NOTES.md`.

**Deviations and errors we found in our own work**

These are listed in full at the end of the report. In short:
- Some follow-up scripts were written and run in one step rather than committed first.
- Step zero's driver script was committed after it ran, rebuilt from the recorded cells.
- The registered Study 5 model omitted year effects.
- We reproduced the published points but did not check the published lines, and drew our own lines with R's lowess. Our simulations used R's lowess too; they have been re-run with Stata's, and both sets of figures are kept.
- Update section B says "ten settings" but lists nine; the code runs those nine plus the default, ten in all.

The authors will see these results before any publication, and we will print their reply.
