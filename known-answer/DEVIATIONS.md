# Deviations from PLAN.md, and things the plan did not foresee

Recorded 5 December 2026, in the order they came up. Both were settled before any KRLS model was run.

1. **NHANES duplicates.** The NHANES teaching dataset repeats some people. Ages 2 to 20 with a height: 2,606 rows,
   1,960 people. We keep one row per person (1,960).

2. **NHANES fails the known-answer check and is dropped, as the plan requires.** Mean height at age 20 (the top 2.5%)
   is 169.86 cm (n = 92); at age 19 (the 90th to 97.5th band) it is 170.51 cm (n = 177). The top is 0.65 cm lower.
   Adult height has levelled off by then, so the two means differ only by sampling error, but the rule was written as a
   plain comparison with no allowance for that, and we do not change a rule after seeing its result. No KRLS model
   was fitted to these data.

3. **Cars: the comparison band is empty.** With 50 rows and tied speeds, no car lies between the 90th percentile
   (23.1 mph) and the 97.5th (24 mph). The band was widened down to the nearest observed speed (23 mph). This is a
   change to the check, not to the test, and it was made before any KRLS run.

4. **Exact fit, not the package's new default.** A timing test (2 samples per size) showed that the installed KRLS
   1.7.1 switches to a Nystrom approximation above 500 rows. Our simulations, and the package as it was when the paper
   was written, use the exact fit with sigma equal to the number of predictors. The run uses `sigma = 1,
   approx = "none"` to match. This affects only the samples of 800.

5. **We saw a timing test before the full run.** That test fitted 2 samples per size and printed their results. It is
   not part of the reported results, and nothing about the datasets, sizes or rules was changed after it except item 4.

6. **The first full run stopped before writing its summary.** A typing error of ours in the summary text (a quotation
   mark inside a quoted string) stopped the script after all 1,601 fits had been saved to `results/per_run.csv`. The
   text was corrected and the summary and plots were made from the saved file with `REUSE=1`, without refitting. The
   saved file was confirmed unchanged byte for byte. The first run's log is `run.log`.

7. **The run used one processor core, not two.** Our script asked for one fewer than the number of cores. It took 43
   minutes. Results are unaffected.
