# Simulations re-run with Stata's lowess: results (17 December 2026)

Plan: `../STATA-LOWESS-PLAN.md` (committed c11b88a before running). Summary table: `stata_summary_stages1_2.csv`.
Per-dataset files: `stata_perrun_S1_seed101.csv`, `stata_perrun_S1_seed102.csv`, `stata_matched_perrun_S1_seed101.csv`,
`stata_matched_perrun_S1_seed102.csv` (column `s8` = Stata lowess endpoint, `e8` = R lowess endpoint); logs `stata_*.log`.

## Faithfulness check

The copies simulate the same datasets as the originals (every dataset's correlation is identical). In 7% to 13% of
datasets the KRLS fit itself differs from the original at about the third decimal place (median absolute difference
0.0005 to 0.0014 in the pointwise summaries), most likely because the penalty search runs on a different machine and
linear-algebra library from the first runs. Every count of signs that the paper and narrative quote reproduces
exactly: R line below zero 129, 169, 158 (main) and 177, 157 (matched); raw slopes at the top below zero 171 for the
straight line.

## Stages 1 and 2: Study 1, 200 datasets per truth

| Truth | R lowess line ends below zero | Stata lowess line ends below zero | Raw slopes at the top below zero |
|---|---|---|---|
| Straight line (no fall) | 129 (64.5%) | **167 (83.5%)** | 171 (85.5%) |
| Rises then flat (no fall) | 169 (84.5%) | 152 (76.0%) | 155 (77.5%) |
| Real fall (paper's reading, main run) | 158 (79.0%) | 170 (85.0%) | 172 (86.0%) |
| Rises then flat, matched signal | 177 (88.5%) | 156 (78.0%) | 159 (79.5%) |
| Real fall, matched signal | 157 (78.5%) | **168 (84.0%)** | 169 (84.5%) |

Paired, straight line: both negative 127, Stata only 40, R only 2, neither 31.

Reading. With the smoother the paper used, a straight line with no fall draws a dip at the top in 83.5% of datasets,
and a real fall draws one in 84.0%: the chart looks the same either way. With R's smoother the gap was 64.5% against
78.5%. The Stata line also tracks the raw slopes at the top far more closely (167 against 171) than R's line did.

## Stage 3: the kernel-width grid (Study 1 stand-in, 150 datasets per cell, seed 777)

Script `../krls_official_grid_stata.R sigma 150`; log `stata_grid_sigma.log`. The R column reproduces
`archive-2026-11-14/logs/grid_sigma.log` exactly (73%, 62%, 52%, 28% for the straight line).

| Kernel width (sigma^2) | Straight line: R line | Straight line: Stata line | Real fall: R line | Real fall: Stata line |
|---|---|---|---|---|
| 1 | 73% | 87% | 89% | 88% |
| 2 (the 2023 default) | 62% | 79% | 81% | 87% |
| 4 | 52% | 69% | 79% | 81% |
| 8 | 28% | 39% | 77% | 80% |

Reading. With the paper's smoother, a straight line draws a dip in 87% to 39% of datasets across kernel widths
(R: 73% to 28%). At the default width the two truths are 79% against 87%.
