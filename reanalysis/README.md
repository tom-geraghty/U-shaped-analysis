# Reanalysis code (in progress)

Code for the preregistered reanalysis plan, https://osf.io/hx9wj/ (doi:10.17605/OSF.IO/HX9WJ), registered on
1 December 2026. The plan (decision 5) commits us to writing this code to the plan, testing it on simulated data, and
committing it here **before the real data are opened**. No real data have been received or used. Everything below
runs on made-up data with the studies' structure (`R/simulate.R`).

## Run the tests

From the repository root, with R (tested on 4.3.3) and the packages mgcv, sandwich and lmtest:

    Rscript reanalysis/tests/test_core.R

## What is built (1 December 2026)

| Plan section | What | File |
|---|---|---|
| 3, step zero | Counts against the article; means, SDs and correlations against the printed tables at their printed precision; rating-grid check; matching recomputed pointwise effects to the 2,014 published dots within two pixels | `R/step0.R`, `R/published.R`, `data/published_dots.csv` |
| 4.1 | Binned means (0.25-point bins merged to at least 10 each, 95% intervals); smooth of the outcome with a 95% band | `R/q1.R` |
| 4.2 | Two-lines test: Simonsohn's Robin Hood breakpoint (his `twolines()`, vendored), then both lines re-estimated with cluster-robust (CR1) errors and t(G − 1) p-values, and the restricted wild cluster bootstrap below 50 clusters (six-point weights below 10); the same test on unit means | `R/twolines_cl.R` |
| 4.3 | Two lines at the paper's stated turning points: `two_lines_cl()` with `xc` set to 4.75, 6.3, 3.7 or 4.09 | `R/twolines_cl.R` |
| 4.4 | Size of any fall (fitted peak to highest score) with a cluster bootstrap interval, in points and SDs, read against 0.2 SD (decision 1) | `R/q1.R` |

## Still to build, before any data are opened

- Step zero: the KRLS settings search that reproduces the published lines, wired to the dot match.
- 4.5: KRLS re-run with pointwise standard errors.
- 4.6: the sensitivity runs.
- Section 5 (Hypothesis 2): corner counts, interaction model, binning estimator, low-third slope.
- Section 6: the measures (items, grids, ICCs, rwg).
- One script per study that runs everything in order and writes a results file, tested end to end on made-up data.

## Notes

- `published.R` holds the values typed from the article, with their tables and pages.
- `vendor/statuser/` holds Simonsohn's code (GPL-3). We fixed one bug in it, which silently dropped covariates from long formulas; see `vendor/statuser/PATCH.md`. The unpatched file is kept beside it.
- The variable names here (`cluster`, `safety`, `tenure`, `accountability`, one column per outcome) are ours; the authors' files will need mapping to them, which will be recorded when it is done.
