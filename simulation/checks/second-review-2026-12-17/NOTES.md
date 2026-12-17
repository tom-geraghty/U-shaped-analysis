# Re-check of the second reviewer's calculations (17 December 2026, afternoon)

Script `recheck.py` (committed 4013be7 before it ran); output `recheck_output.txt`; tables
`whole_curve_feature_sensitivity.csv` and `fallsize_discrimination.csv`.

Every number the reviewer reported reproduces exactly from our committed files:
- Whole-curve comparison, closest 75 of 1,500: all eleven features 71 / 1 / 3 (straight line / flattening / real fall);
  leaving one feature out, the straight line supplies 62 to 73 (without peak position 63 / 6 / 6; without the upper zero
  crossing 62 / 5 / 8); lower tail left out 63 / 2 / 10; upper-tail features only 59 / 4 / 12 (79% straight line).
- Fall sizes with Stata's lowess: AUC for a real fall against a straight line 0.650, 0.575, 0.685, 0.727, 0.511 (Studies
  1 to 5); against a flattening rise 0.465, 0.475, 0.479, 0.334, 0.567. In four studies of five a flattening rise gives
  larger falls than a real fall.
- Shares with a fall at least as large as published, at the digitised values to full precision: straight line 45%, 22%,
  33%, 22.5%, 32.5%; flattening 68.5%, 38%, 62.5%, 73%, 30.5%; real fall 70%, 31%, 58%, 49.5%, 35.5%. With the rounded
  values used in `fall-size/fallsum_stata.R` the straight-line shares are 47.5%, 22%, 34%, 24%, 32.5%; the "22% to 48%"
  in STATA-LOWESS-RESULTS.md uses the rounded values and is 22% to 45% at full precision.
These are relative comparisons among the shapes simulated; none is a probability that a shape is true.
