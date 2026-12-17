# Question 1, run 17 December 2026

Script: reanalysis/run/q1_2026-12-17.R, committed (7c43e81) before it was run. Seed 20261217, B = 9999, B_fall = 999.
Run 10:40 to 10:57 UTC on the authors' deposit (MD5s as in step zero).

Not yet done in this run: compare_files and h1_agreement (paper against updated file, side by side), and the
24 R warnings the run printed, which were not captured. Both before the write-up.

Reading the files:
- q1_two_lines_fall_sensitivity.csv: plan 4.2 to 4.4 and 4.6, one row per study, outcome and run.
- q1_spline_summary.csv and spline_curve_*: update C.
- q1_krls_best_setting.csv, krls_points_*, krls_line_*: 4.5 and update D at step zero's best setting.
- q1_krls_every_setting.csv: update D, every setting.
- q1_binned_means.csv: 4.1.
