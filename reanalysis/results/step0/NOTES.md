# Step zero on the authors' data (17 December 2026)

Run at about 10:30 to 10:34 UTC on the "_paper" files deposited on 16 December 2026 (MD5s in commit 923d47b),
with the variable mapping committed before any statistic was computed (`R/mapping.R`). R 4.5.3, KRLS 1.7-1 (pinned),
2023 behaviour pinned as in `R/krls.R`.

## Counts, means, SDs and correlations (`counts_descriptives.csv`)

65 of 66 published values match at the precision printed. The one that does not: Study 1's mean safety score is
3.33554 against a printed 3.335 (3.3355 rounds to 3.336). We read this as a rounding difference in the article, not a
difference in the data. Study 3 has no published descriptives (its Table 3 repeats Table 2); its data have 365 rows in
37 units.

The three uncertain mapping choices (`tenure_candidates.csv`) are confirmed: Study 1 TotalYTOrg (5.504, 7.306 against
printed 5.504, 7.306; the alternative is 14.1, 10.3), Study 2 NurTenureDep, Study 4 NumofYearsTotal.

Study 1's "_updated" file (427 rows, 47 duplicates removed) does not match the printed Table 1, as expected.

## The published KRLS figures (`krls_grid_search.csv`, `krls_fine_search_top10.csv`)

Share of each figure's visible dots matched within two pixels, at the best setting of each search:

| Figure | n | Dots | Search (a) best | Share | Search (b) best: width, penalty | Share |
|---|---|---|---|---|---|---|
| 1 (Study 1, in-role) | 474 | 288 | 2023 default | 99.3% | 2.00, 7.84 | 99.3% |
| 2a (Study 2, service) | 301 | 161 | 2023 default | 100% | 2.01, 190 | 100% |
| 2b (Study 2, in-role) | 284 | 112 | width 2, penalty 15 | 51.8% | 2.00, 13.2 | 100% |
| 3 (Study 3, in-role) | 365 | 182 | 2023 default | 94.5% | 2.99, 28.1 | 94.5% |
| 5 (Study 4) | 82 | 75 | 2023 default, all units | 98.7% | 5.01, 0.398 | 98.7% |
| 7a (Study 5, service) | 800 | 588 | 2023 default | 91.5% | 2.03, 13.7 | 92.0% |
| 7b (Study 5, productivity) | 800 | 608 | 2023 default | 85.7% | 2.02, 1.63 | 88.5% |

Reading, by the registered rule (the data are judged against search (b)):

- Every figure is reproduced. The kernel width in every case is the 2023 default, the number of columns (2 for Studies
  1, 2 and 5; 3 for Study 3 with one organisation dummy; 5 for Study 4 with three).
- Figure 2b is the case the fine search was registered for: the width is the default, but the penalty that R's
  leave-one-out picks today misses (51.8%); the published dots fit penalty 13.2 at 100%.
- Figure 5's dots come from all 82 units (the caption left this open).
- Figures 7a and 7b match less fully (92%, 88.5%): 800 dots overlap heavily there, which makes the digitised dots
  less precise. No setting comes close to the published dots from different data (tests in `tests/test_krls.R`).

So the analysis proceeds on these settings: for each figure, the best setting of search (b).
