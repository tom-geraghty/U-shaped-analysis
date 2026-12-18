# The low end of the paper's line (18 December 2026)

Exploratory: not in the registration or its update. Script: `../../run/low_end_check_2026-12-18.py` (written and run
in one step). Output: `line_below_zero_by_end.csv`, `two_lines_first_segment.csv`.

The paper reads a fall in performance where the smoothed line through the pointwise slopes drops below zero at the top
of the safety scale. In several figures the same line is also below zero at the bottom of the scale. Read the same way,
that would mean performance is higher at the very lowest safety scores than just above them. The paper does not
discuss it. This table counts the observations under each stretch of the line that is below zero and touches an end of
the scale. Line: Stata's lowess rule on our pointwise slopes at the matched setting (see `../lowess_check/NOTES.md`).

| Figure | n | Low end: observations under the line below zero | up to a score of | line's lowest value | Top end: observations | from a score of | line's lowest value |
|---|---|---|---|---|---|---|---|
| Study 1, as deposited | 474 | 69 | 2.45 | −0.282 | 9 | 4.80 | −0.169 |
| Study 1, corrected file | 427 | 59 | 2.35 | −0.282 | 8 | 4.90 | −0.109 |
| Study 2, in-role | 284 | 48 | 2.67 | −0.096 | 10 | 6.33 | −0.223 |
| Study 2, service | 301 | 102 | 3.33 | −0.013 | 0 | | |
| Study 3 | 365 | 22 | 2.95 | −0.145 | 27 | 3.71 | −0.192 |
| Study 4 | 82 | 0 | | | 1 | 7.00 | −0.068 |
| Study 5, service | 800 | 0 | | | 24 | 4.09 | −0.429 |
| Study 5, productivity | 800 | 0 | | | 0 | | |

In Study 5 productivity the line is below zero through the middle of the scale (517 store-years) and above it at both
ends. The csv also counts, at each end, the pointwise slopes whose own 95% interval lies below zero (Study 1 as
deposited: none of the 69 at the low end, 4 of the 9 at the top; Study 3: 6 of 22 and 8 of 27). Those intervals are
least trustworthy at the edges of the data, where the estimate is pulled towards the mean and the interval is too
narrow.

Study 1 is the paper's headline figure. Its low-end dip is deeper than its top-end dip and sits over nearly eight
times as many people (69 against 9).

**Is there a real fall at the low end of Study 1?** The registered two-lines runs already answer this, because the
test fits a line on each side of its break (`../q1/q1_two_lines_fall_sensitivity.csv`, columns `test_slope1`,
`test_p1`):

| File | Run | Break | Observations at or below the break | First-line slope | p | Second-line slope | p |
|---|---|---|---|---|---|---|---|
| As deposited | as planned | 2.95 | 119 | −0.081 | .51 | +0.423 | .0009 |
| As deposited | no covariates | 2.80 | 101 | −0.193 | .45 | +0.417 | .002 |
| Corrected | as planned | 2.96 | 118 | −0.079 | .52 | +0.423 | .002 |
| Corrected | no covariates | 2.77 | 94 | −0.188 | .58 | +0.394 | .002 |

p-values by wild cluster bootstrap, 11 organisations. No reliable fall at the low end; a reliable rise above the break.

Reading. The edge effect works at both ends. At the bottom of the scale average performance is above the data, so a
curve drifting back to the average bends upwards towards the edge, which gives a negative slope. A reading of the
chart that takes the top-end dip as a fall in performance has to take the low-end dip as one too. Neither is supported
by a direct test.
