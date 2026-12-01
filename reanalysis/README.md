# Reanalysis code (in progress)

Code for the preregistered reanalysis plan, https://osf.io/hx9wj/ (doi:10.17605/OSF.IO/HX9WJ), registered on
1 December 2026. The plan (decision 5) commits us to writing this code to the plan, testing it on simulated data, and
committing it here **before the real data are opened**. No real data have been received or used. Everything below
runs on made-up data with the studies' structure (`R/simulate.R`).

## Run the tests

From the repository root, with R (tested on 4.3.3) and the packages mgcv, sandwich and lmtest:

    Rscript reanalysis/tests/test_core.R     # about 1 minute
    Rscript reanalysis/tests/test_krls.R     # about 30 seconds; needs KRLS 1.7-1 (pinned in the repository README)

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
| 4.4 | Size of any fall (fitted peak to highest score) with a cluster bootstrap interval, in points and SDs, read against 0.2 SD (decision 1) | `R/q1.R` |

## Still to build, before any data are opened

- 4.6: the sensitivity runs.
- Section 5 (Hypothesis 2): corner counts, interaction model, binning estimator, low-third slope.
- Section 6: the measures (items, grids, ICCs, rwg).
- One script per study that runs everything in order and writes a results file, tested end to end on made-up data.

## A gap in the registered search (found 1 December 2026, before any data)

The registered search covers eleven settings. On made-up data with nothing changed, a figure drawn at a setting
between them (width 2.2, or width 2 with penalty 3) is matched at under half its dots by every one of the eleven. The
penalty chosen by leave-one-out is also numerically fragile: KRLS's own release notes (1.7-1) say its objective is
nearly flat, so different maths libraries pick different values, and Stata in 2023 may have picked a different penalty
from R today with the same data and the same width. Under the registered search, either would look like a mismatch in
the data, which is the false alarm the plan's "settings before conclusions" rule exists to prevent.

`krls_search_continuous()` searches width (0.25 to 32) and penalty (0.001 to 1,000) on a fine grid, then refines twice.
On made-up data it recovers settings off the grid at 100% of dots, and still cannot match data that differ: with 1% of
outcomes reshuffled, 10% of safety scores moved one step, or 10 rows missing, the best it finds is 37% to 60% of dots;
a different data set of the same shape reaches 21%. Two free settings cannot fake hundreds of dots.

Both searches will be run and reported. Using the continuous one to decide whether the data match is a change to the
registered plan, to be added on OSF as a dated amendment before any data are received, if Tom agrees.

The check is sensitive in both directions: a handful of rows corrected or dropped after the figures were drawn would also
fail it. A poor match is a question for the authors, as the plan says, not a finding.

## Notes

- `published.R` holds the values typed from the article, with their tables and pages.
- `vendor/statuser/` holds Simonsohn's code (GPL-3). We fixed one bug in it, which silently dropped covariates from long formulas; see `vendor/statuser/PATCH.md`. The unpatched file is kept beside it.
- The variable names here (`cluster`, `safety`, `tenure`, `accountability`, one column per outcome) are ours; the authors' files will need mapping to them, which will be recorded when it is done.
