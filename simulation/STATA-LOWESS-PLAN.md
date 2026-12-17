# Re-running the simulations with Stata's lowess (plan, 17 December 2026)

Why. The published KRLS lines were drawn with Stata's lowess, not R's (reanalysis/results/lowess_check). Every earlier
simulation here judged "the line ends below zero" from R's lowess. The figures quoted in the draft paper and the
narrative (for example 129 of 200 straight-line datasets, 64.5%) therefore describe a smoother the paper did not use.

How. No original script, result or log is changed. Each script to be re-run is copied with the suffix `_stata`, and
the copy changes one thing: it records Stata's lowess endpoint (`stata_lowess_end()` in `stata_lowess.R`, tested
against the Python version in `test_stata_lowess.R`) beside R's, from the same KRLS fits. Seeds, settings and data are
the originals', and the new rule uses no random numbers, so each copy's R column must reproduce the original run
exactly; that is the check that the copy is faithful. Results go beside the originals with the prefix `stata_`.

Stages, in order.

1. Study 1 main simulation: `study1_official_perrun_stata.R S1 100 101` and `... 102` (straight line, rises then
   flat, the paper's reading). Gives the replacement for 129/200 (64.5%) and the raw-slope figure (171/200, which does
   not depend on the smoother and should not change).
2. Study 1 with matched signal: `study1_matched_signal_stata.R S1 100 101` and `... 102`. Gives the replacement for the
   78.5% with a real fall.
3. The kernel-width grid behind "73% to 28% across kernel widths": find the script, copy, re-run.
4. Real data with known answers (`known-answer/run.R`; Galton, diamonds and two others; about 45 minutes as first run).
   Needs the four data files, rebuilt from their R packages (HistData, NHANES, ggplot2, datasets) as the original
   PLAN.md says.
5. Real team safety scores with a synthetic outcome (`hybrid-test/run.R`). Needs the Verwijs and Russo safety
   scores from Zenodo (10.5281/zenodo.10092333), which are not kept in the repository; if this machine cannot reach
   Zenodo, Tom to supply the file.
6. The shape search (`figure1-search/`, `whole-curve/`): the largest; decided after stages 1 to 5, since its
   matching is to the published line and the line rule changes what "matches" means.

What is reported. For each stage: the original R figure (reproduced), the Stata figure, and the paired table (both
negative, Stata only, R only, neither). Then the draft paper and narrative numbers are updated in yellow, with the R
figures kept as a footnote, and the change recorded in the paper's change list and the report's findings.
