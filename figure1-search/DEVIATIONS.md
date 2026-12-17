# Figure 1 search: departures from PLAN.md and things to know

Written 6 December 2026, after Stage A was read.

1. **A code test was run before Stage A**, on 3 datasets for each of 8 recipes, with seed base 9000
   (not used in the run). Only whether it ran, and the signal strength each recipe uses (a design
   value), were looked at.
2. **Signal strength.** To make every recipe match the published correlation of .2595, each shape is
   given the strength that produces it. This was in the plan as "scaled to match Table 1". The values
   are in the `rg` column.
3. **A labelling slip, fixed.** In the first scoring the group letter F was printed as FALSE. The
   score code now takes the letter from the recipe list. No number changed.
4. **The proper tests were added after Stage A was read.** The plan says to run them on recipes that
   are not ruled out. That turned out to be 36 of 46. They were run on ten: the eight closest recipes
   and the two straight-line recipes. The `tests` mode was added to `run.R` for this. It redraws
   exactly the same datasets as Stage A (same seeds; all of a recipe's data are drawn before any fit).
   The other 26 not-ruled-out recipes have not been tested yet.
5. **Stage B has not been run.**
6. **Safety grid.** This run puts safety on a 0.05 grid, as the plan says. The whole-curve comparison
   used sevenths. So recipe A here is not identical to the whole-curve straight line.

Added 6 December 2026, after Stage B was read.

7. **Stage B ran as planned**: the six closest recipes from Stage A (ids 43, 37, 44, 33, 38, 34) plus
   both straight-line recipes (1 and 2), 400 datasets each, kernel widths 1, 2, 4 and 8, seed base 2000.
   No changes to the code between Stage A and Stage B other than items 3 and 4 above.
8. **Not compared in Stage B.** The two recipes that add a fall above 4.5 to "falls to 2.5, then rises"
   (ids 45 and 46) were seventh and eighth in Stage A, so they were not in Stage B. In Stage A they
   fitted less well than the same shape without the fall (32% and 30%, against 58% and 42%).

Added 17 December 2026, Stata-lowess re-run (`run_stata.R`, `results-stata/`).

9. **A slow first start.** The first launch ran each R process with two maths-library threads on a two-core machine,
   which made it about twenty times slower. It was stopped after two recipes, and the whole Stage A was restarted from
   scratch with one thread per process. Nothing was read from the stopped run.
10. **Ties.** Stata's rule gives tied safety scores slightly different line values; the copy averages them to give one
    value per score (the plan says so). The tie order does not change the end value (`../simulation/fall-size`).
