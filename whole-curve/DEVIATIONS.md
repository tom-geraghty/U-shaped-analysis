# Whole-curve comparison: departures from PLAN.md and things seen before the run

Written 5 December 2026, while the run was in progress and before any result was seen.

1. **A code test was seen before the run.** To check that `run.R` worked, it was run once on 3
   datasets per truth with throwaway seeds (999, 998, 997). Its printed output, including a
   "verdict" on 18 datasets, was seen. Those seeds are not used in the run. The test output is not kept.
2. **One fix after the test.** The test stopped with an error while printing the sensitivity
   section, because one line printed a table of per-feature distances with the truth labels dropped.
   That line was changed to print the labels. Nothing that affects features, distances, shares or the
   verdict rule was changed.
3. **File names.** Feature files are named `features_seed401.csv`, `features_seed402.csv` and
   `features_seed403_sigma8.csv`.
