# For the second reviewer: the reanalysis on the authors' data (17 December 2026)

This is the place to start. It says what was done, where everything is, how to run it again and what we would most
like checked. The day's full account, with every number and its file, is `results/REPORT-2026-12-17.md`.

## Background in three lines

Eldor, Hodor and Cappelli (2023, OBHDP 177, 104255) claim performance falls at high psychological safety (Hypothesis 1)
and that accountability offsets this (Hypothesis 2). We registered a reanalysis plan on OSF (hx9wj, 1 December 2026)
before any data existed. The authors deposited their data on OSF (project p3r2q) late on 16 December 2026; we
submitted a dated update to the registration at 10:16 UTC on 17 December, before opening any file, and committed the
code for it at 10:22 (6567199).

## What was done, in order

| Step | What | Script | Results |
|---|---|---|---|
| 0 | Variable mapping from names and labels only | `R/mapping.R` | |
| 1 | Step zero: published counts, means, SDs, correlations; KRLS settings that reproduce each published figure | `run/step0_2026-12-17.R` | `results/step0/` |
| 2 | Question 1 (plan section 4; update C and D): two-lines test, test at the paper's turning points, fall size, sensitivity runs, spline, KRLS at every setting | `run/q1_2026-12-17.R` | `results/q1/` |
| 3 | Checks on Question 1: the two Study 1 files compared; warnings | `run/q1_checks_2026-12-17.R`, `run/q1_singleton_check_2026-12-17.R` | `results/q1_checks/`, `results/q1/NOTES.md` |
| 4 | Question 2 (plan section 5; update F) | `run/q2_2026-12-17.R` | `results/q2/` |
| 5 | Section 6, the measures, and the score-grid check | `run/measures_2026-12-17.R`, `run/measures_score_grids_2026-12-17.R` | `results/measures/` |
| 6 | Study 5 with year effects (exploratory) | `run/s5_year_effects_2026-12-17.R` | `results/s5_year/` |
| 7 | Study 3's descriptive table, missing from the paper | `run/s3_table3_2026-12-17.R` | `results/s3_table3/` |
| 8 | Follow-ups (exploratory): the paper's moderation models with clustered errors; Study 4 Q2 sensitivity; warnings | `run/followups_2026-12-17.R` | `results/followups/` |
| 9 | Figures: effect plots with histograms; performance against safety with the two lines | `run/effect_figures_2026-12-17.py`, `run/twolines_data_2026-12-17.R`, `run/twolines_figure_2026-12-17.py` | `results/figures/` |
| 9b | Which smoother drew the published lines (Stata's lowess, not R's) | `run/lowess_check_2026-12-17.py` | `results/lowess_check/` |
| 9c | Earlier simulations re-run with Stata's lowess (originals untouched): stages 1 to 6, including the shape search and whole-curve comparison (`../figure1-search/run_stata.R`, `../whole-curve/run_stata.R`), and the fall sizes for all five studies with a tie-order check (`../simulation/fall-size/fallsize_all_stata.R`) | `../simulation/STATA-LOWESS-PLAN.md` and the `_stata` copies | `../simulation/results/STATA-LOWESS-RESULTS.md` |
| 9d | The moderation contrast from the independent audit, in our code (exploratory) | `run/contrast_2026-12-17.R` | `results/contrast/` |
| 10 | Fresh-clone re-run of everything, compared with the committed results | see `results/rerun/` when present | `results/rerun/` |

Each folder in `results/` has a `NOTES.md` that says how to read its files. Registered analyses and exploratory ones
are kept apart and labelled.

## The findings in two sentences (wording agreed with Tom)

- Hypothesis 1: "the authors' data show no reliable fall at high safety."
- Hypothesis 2: "the authors' data contain too few high-safety, low-accountability cases to test the claim, so the
  study provides no evidence for it."

The Hypothesis 2 sentence is about the harm the paper claims at high safety and low accountability. It does not deny
moderation: within the paper's own models, the slope at high safety differs by accountability in Study 3 and for
Study 5 service (`results/contrast/`), mostly through a positive slope where accountability is high.

## How to run it again

1. Get the deposit from https://osf.io/p3r2q/ and unpack it into one folder, `<dep>`. Check the six data files and
   the read-me against `data/deposit_2026-12-17_md5.txt` (the MD5s we read on 17 December).
2. R 4.5 with haven, mgcv, sandwich and lmtest, and KRLS 1.7-1 pinned to commit f71767c (see the top-level README).
3. Tests: `Rscript reanalysis/tests/<file>.R` for each file in `reanalysis/tests/`; all should report 0 failures.
4. Each script in `reanalysis/run/`: `Rscript reanalysis/run/<script>.R <dep> <output folder>`, in the order of the
   table above (Question 1 reads step zero's results from `reanalysis/results/step0/`). Question 1 and the Study 5
   year-effects run take about 15 to 35 minutes each; everything else is under a few minutes.
   `twolines_data_2026-12-17.R` takes a third argument, the path for the observations it writes: they are the
   authors' data and are not kept in the repository.
5. Figures: `python3 reanalysis/run/effect_figures_2026-12-17.py` and
   `python3 reanalysis/run/twolines_figure_2026-12-17.py <observations.csv>` (matplotlib, pandas). The committed PNGs
   were drawn by the same code with Claude Science's style helpers, so fonts and spacing may differ slightly.

## What we would most like checked

1. The mapping in `R/mapping.R`: each study's cluster, safety, outcome and control variables. Step zero supports it
   (65 of 66 printed values match), but a second pair of eyes on Study 3's `Unit_Performance` and Study 5's `CoreV_2`
   (accountability) and `SQ_3` (service) is worth having.
2. The two-lines test with clustered errors (`R/twolines_cl.R`): the decision rule, and the wild cluster bootstrap
   below 50 clusters.
3. The fall-size estimate (`R/q1.R`, `fall_size`) and why its verdict is "undetermined" for the primary outcomes.
4. Study 5: whether year effects belong in the model. Our registered model followed the paper's (store fixed effects
   and store seniority); the exploratory run with year effects removes the within-store fall.
5. The score-grid check (`run/measures_score_grids_2026-12-17.R`): whether its reading, that the scores are not simple
   means of the printed number of items, is sound.
6. The ICCs recomputed in `results/measures/measures_icc_recomputed.csv` against the paper's.

## Known limits and findings against ourselves

Listed in full at the end of `results/REPORT-2026-12-17.md`. In short: some follow-up scripts were written and run in
one step rather than committed first (each is marked); step zero's driver was committed only after the event, rebuilt
from the recorded cells; our registered Study 5 model left out year effects; and update section B miscounts its
settings (nine listed, ten run).

## Outside material

`external/independent-followup-2026-12-17/`: a second independent audit in Python, of this repository at 3c25550,
supplied by Tom and added unchanged. Its finding that the published lines follow Stata's lowess is confirmed in
`results/lowess_check/`.

`external/chatgpt-exploratory-2026-12-17/`: an independent exploratory check in Python, supplied by Tom, added
unchanged. Where it overlaps with our results it agrees; its Study 5 year-effects finding and its clustered refit of
the moderation models are reproduced in our own code (steps 6 and 8).

## Private material

None of the correspondence with the paper's authors, the method's authors or the journal is in this repository, and
none should be added.
