# Reanalysis code (in progress)

Code for the preregistered reanalysis plan, https://osf.io/hx9wj/ (doi:10.17605/OSF.IO/HX9WJ), registered on
1 December 2026. The plan (decision 5) commits us to writing this code to the plan, testing it on simulated data, and
committing it here **before the real data are opened**. No real data have been received or used. Everything below
runs on made-up data with the studies' structure (`R/simulate.R`).

## Run the tests

From the repository root, with R (tested on 4.3.3) and the packages mgcv, sandwich and lmtest:

    Rscript reanalysis/tests/test_core.R     # about 1 minute
    Rscript reanalysis/tests/test_krls.R     # about 30 seconds; needs KRLS 1.7-1 (pinned in the repository README)
    Rscript reanalysis/tests/test_sensitivity.R   # about 30 seconds
    Rscript reanalysis/tests/test_q2.R            # about 1 minute
    Rscript reanalysis/tests/test_measures.R      # about 10 seconds

## What is built (1 December 2026)

| Plan section | What | File |
|---|---|---|
| 3, step zero | Counts against the article; means, SDs and correlations against the printed tables at their printed precision; rating-grid check; matching recomputed pointwise effects to the 2,014 published dots within two pixels | `R/step0.R`, `R/published.R`, `data/published_dots.csv` |
| 4.1 | Binned means (0.25-point bins merged to at least 10 each, 95% intervals); smooth of the outcome with a 95% band | `R/q1.R` |
| 4.2 | Two-lines test: Simonsohn's Robin Hood breakpoint (his `twolines()`, vendored), then both lines re-estimated with cluster-robust (CR1) errors and t(G − 1) p-values, and the restricted wild cluster bootstrap below 50 clusters (six-point weights below 10); the same test on unit means | `R/twolines_cl.R` |
| 4.3 | Two lines at the paper's stated turning points: `two_lines_cl()` with `xc` set to 4.75, 6.3, 3.7 or 4.09 | `R/twolines_cl.R` |
| 3, step zero | KRLS settings search, as registered: the 2023 default and the ten settings of our existing grid, each scored by the share of published dots matched within two pixels (ties: smaller median distance). Every fit pins 2023 behaviour (width given, exact solution, penalty by leave-one-out, dummies as numeric columns) because KRLS 1.7 changed its defaults | `R/krls.R` (`krls_search`) |
| 3, step zero (proposed, not registered) | Continuous search over width and penalty, with the best fit confirmed by the package itself. See "A gap in the registered search" below | `R/krls.R` (`krls_search_continuous`) |
| 4.5 | KRLS with its uncertainty: pointwise effects with standard errors and 95% intervals, fitted values with their band, the average effect, and the lowess line (span 0.8). KRLS gives no standard error for each pointwise effect, so we apply the package's own formula (the one it uses for the average) to each point; the tests show it reproduces the package exactly | `R/krls.R` (`krls_uncertainty`) |
| 4.6 | Sensitivity: 4.2 to 4.4 repeated without covariates; for Study 4 without the two lowest units; for Studies 1 to 3 on unit means. Choices the plan left open, fixed 1 December before any data: the two lowest units by rank (the figure note says below 3; the dots suggest only one is); unit means use units with at least 3 respondents and run only with at least 10 such units, labelled low-information below 30; unit-level fixed effects cannot be estimated on unit means and are dropped with a note; a turning point with fewer than 2 observations on one side is reported as not testable | `R/sensitivity.R` (`sensitivity_q1`) |
| 5 | Hypothesis 2, the low-accountability, high-safety corner: corner counts by SDs and by thirds (5.1); linear interaction with CR1 errors and the slope of safety across the 10th to 90th percentiles of accountability, with the support at each point (5.2); the binning estimator of Hainmueller, Mummolo and Xu (2019) by thirds of accountability, beside the linear model's slope (5.3); the decision rule, with the wild cluster bootstrap below 50 clusters (5.4); accountability's own association and the safety range over which less accountability goes with higher performance (5.5). Readings fixed before any data: "above the median of safety" uses the whole-sample median; thirds cut at the 1/3 and 2/3 quantiles. The 20-observation threshold uses the thirds corner, with the SD count always reported (decided 1 December, before any data) | `R/q2.R` (`run_q2`) |
| 6 | The measures: safety score against the mean of its items (reverse-coding as stated); Cronbach's alpha; distribution of each outcome and Study 2's rating categories; group sizes (mean, ANOVA k0, harmonic mean, groups of one); ICC1 and ICC2 by one-way ANOVA; rwg(J) against a uniform null; Study 5's panel (stores by years, respondents by store and year); tenure units. Plus a check, runnable now, of whether each printed ICC1/ICC2 pair fits the printed group size: see `notes/printed-icc-questions-2026-12-01.md` | `R/measures.R` |
| 4.4 | Size of any fall (fitted peak to highest score) with a cluster bootstrap interval, in points and SDs, read against 0.2 SD (decision 1) | `R/q1.R` |

## The update of 17 December 2026

The authors deposited data files on the original OSF project (p3r2q) late on 16 December 2026. Before any of them was
opened, including the read-me, we submitted an update to the registration (17 December, 10:16 UTC; approved by
10:17 UTC). Its sections B, E and F set out choices already built on 1 December (above). Sections A, C and D are new, and
their code is `R/update_2026_12_17.R`, tested on made-up data only by `tests/test_update_2026_12_17.R` (30 tests):

    Rscript reanalysis/tests/test_update_2026_12_17.R   # about 10 seconds; needs haven, mgcv and KRLS 1.7-1

| Update section | What | Function |
|---|---|---|
| A | Which files: the "_paper" file is primary for each study; Study 1's "_updated" file is analysed second and reported beside it; every difference between the two files (rows, variables, types, values by position and as sets of rows); the 2023 macOS placeholder files ignored; an override if the read-me or the authors name another primary file | `deposit_files`, `primary_files`, `compare_files`, `run_primary_then_secondary`, `h1_agreement`, `read_deposit` |
| C | A penalised spline of the outcome on safety beside the two-lines test: mgcv, thin-plate regression spline, REML, the paper's covariates, a 95% band. It describes the shape; the two-lines test stays primary | `spline_fit` |
| D | 4.5 at every setting of search (a); the top of each plot read from the raw pointwise effects (mean of the top 2.5% of safety scores) as well as the lowess line; the one-way reading rule for the pointwise intervals at the highest score, which never counts as evidence of a fall; the effect plot with a histogram of safety scores beneath | `krls_every_setting`, `top_reading`, `one_way_reading`, `effect_plot` |

Choices the update's text left open, fixed here before any file was opened:

- **The interval read by the one-way rule** is the pointwise 95% interval at the highest safety score; where several
  observations share that score, the rule is applied to all of them, and one interval wholly below zero is enough for
  the "not counted as evidence of a fall" reading.
- **"The top 2.5%"** is the highest `ceiling(0.025 n)` scores (12 of 474), and always at least one.
- **Spline basis size** is 10, or one fewer than the number of distinct safety scores if that is smaller.

One discrepancy in our own text: section B of the update says the 2023 default is searched with "ten settings around
them", then lists nine (widths 1, 2, 4 and 8 with the penalty by leave-one-out; width 2 with five penalties). The code
runs exactly the settings listed, plus the default: ten in all. The fine search (b) is unaffected.

## Still to build, before the analysis is run

- One script per study that runs everything in order and writes a results file. It needs the authors' variable names,
  which are mapped to ours (`cluster`, `safety`, `tenure`, `accountability`, one column per outcome) only once the files
  are opened; the mapping will be committed and recorded before any result is read.

## A gap in the registered search (found 1 December 2026, before any data)

The registered text says we search "the software defaults in force in 2023 and a grid around them"; the code's first
version used eleven settings. On made-up data with nothing changed, a figure drawn at a setting
between them (width 2.2, or width 2 with penalty 3) is matched at under half its dots by every one of the eleven. The
penalty chosen by leave-one-out is also numerically fragile: KRLS's own release notes (1.7-1) say its objective is
nearly flat, so different maths libraries pick different values, and Stata in 2023 may have picked a different penalty
from R today with the same data and the same width. Under the registered search, either would look like a mismatch in
the data, which is the false alarm the plan's "settings before conclusions" rule exists to prevent.

`krls_search_continuous()` searches width (0.25 to 32) and penalty (0.001 to 1,000) on a fine grid, then refines twice.
On made-up data it recovers settings off the grid at 100% of dots, and still cannot match data that differ: with 1% of
outcomes reshuffled, 10% of safety scores moved one step, or 10 rows missing, the best it finds is 37% to 60% of dots;
a different data set of the same shape reaches 21%. Two free settings cannot fake hundreds of dots.

Both searches will be run and reported. The registered text left the grid undefined, so the search is to be set out in a
dated update to the OSF registration, drafted 1 December 2026 and to be submitted before any data are received.

The check is sensitive in both directions: a handful of rows corrected or dropped after the figures were drawn would also
fail it. A poor match is a question for the authors, as the plan says, not a finding.

## Notes

- `published.R` holds the values typed from the article, with their tables and pages.
- `vendor/statuser/` holds Simonsohn's code (GPL-3). We fixed one bug in it, which silently dropped covariates from long formulas; see `vendor/statuser/PATCH.md`. The unpatched file is kept beside it.
- The variable names here (`cluster`, `safety`, `tenure`, `accountability`, one column per outcome) are ours; the authors' files will need mapping to them, which will be recorded when it is done.
