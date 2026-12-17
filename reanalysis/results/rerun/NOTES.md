# Fresh-clone re-run, 17 December 2026

A fresh clone of the repository at 9b8f851, from GitHub, run from 12:02 to 13:00 UTC on the same deposit (MD5s in
`../../data/deposit_2026-12-17_md5.txt`), R 4.5.3, KRLS 1.7-1 at f71767c. Every script wrote into the clone's own
`reanalysis/results/`, overwriting the committed files, and `git status` then showed what changed.

- Tests: all six suites, 0 failures (`rerun_test_*.log`).
- Scripts: step zero, Question 1, the Question 1 checks, Question 2, the measures, Study 5 with year effects, the
  Study 3 table, the score grids and the one-observation check all exited 0 (`rerun_*.log`).
- Results: all 60 CSV files under step0, q1, q1_checks, q2, measures, s5_year and s3_table3 are byte-identical to the
  committed ones. The only changed files were four `session.txt` files (the run time on their first line) and the
  eight effect-plot PNGs, which the script redraws with plain matplotlib settings in place of the Claude Science style
  helpers used for the committed ones (expected; noted in the script).
- The one-observation check printed the same numbers as before.

Not in this re-run: the follow-ups (`run/followups_2026-12-17.R`) and the two-lines figure data, both committed after
9b8f851; their scripts were committed before they ran.
