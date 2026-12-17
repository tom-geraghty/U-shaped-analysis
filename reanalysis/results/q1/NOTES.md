# Question 1, run 17 December 2026

Script: reanalysis/run/q1_2026-12-17.R, committed (7c43e81) before it was run. Seed 20261217, B = 9999, B_fall = 999.
Run 10:40 to 10:57 UTC on the authors' deposit (MD5s as in step zero).

Checks run afterwards (run/q1_checks_2026-12-17.R, committed 1169c73 before running; results in results/q1_checks/):
- compare_files: same 10 variables; 474 against 427 rows; no row in either file that is not in the other, so the
  updated file is the paper file with repeated rows removed. h1_agreement: the two files give the same two-lines
  verdict in all three Study 1 runs.
- The 24 warnings: all from sandwich inside Simonsohn's twolines() (HC3 and HC1 with hat values near 1), in Study 3
  (1 unit with one respondent) and Study 5 (11 stores with one year). They touch only the breakpoint search, not the
  CR1 errors the decisions use. Dropping those one-observation groups moves the breakpoint by at most 0.004
  (S3 3.1437 to 3.1452; S5 service 3.6818 to 3.6807; S5 productivity 3.6761 to 3.6800) and changes no verdict
  (printed output of a check cell, 17 Dec 2026, 11:04 UTC; not saved as a file).
- Study 5's fixed effects: the paper's Table 9 note reports store fixed effects (published.R), as run.

Reading the files:
- q1_two_lines_fall_sensitivity.csv: plan 4.2 to 4.4 and 4.6, one row per study, outcome and run.
- q1_spline_summary.csv and spline_curve_*: update C.
- q1_krls_best_setting.csv, krls_points_*, krls_line_*: 4.5 and update D at step zero's best setting.
- q1_krls_every_setting.csv: update D, every setting.
- q1_binned_means.csv: 4.1.
