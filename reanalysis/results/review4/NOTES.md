# Two checks prompted by an outside review (18 December 2026)

Exploratory: not in the registration or its update. Script: `../../run/review4_checks_2026-12-18.py` (written and run
in one step).

**Study 4's squared term.** The paper reports a squared term for safety in seven models. Six are positive (Study 1
+0.166, Study 2 service +0.0858, Study 2 in-role +0.0491, Study 3 +0.161, Study 5 service +0.0685, Study 5 productivity
+1.567; the first two significant at 5%). Study 4's is negative and significant (Table 7, Model 2: −0.133). Refitting
that model on the deposited file returns the printed coefficients (safety 1.780, squared −0.133, accountability 0.0226).
Its peak is at 6.70 on a scale that ends at 7; 1 of the 82 units is beyond the peak; the predicted drop from the peak
to the top of the scale is 0.012 points; and the slope at the top of the scale is −0.08 (conventional OLS standard
error 0.22, p = .72). `s4_squared_term_model.csv`.

**Study 3's top bands.** Mean performance is 4.379 among the 29 people above the paper's stated turning point (3.70)
and 4.531 among the 45 people from 3.575 to 3.70. The registered two-lines run at the paper's turning point finds no
reliable slope above it (no covariates: −0.145, p = .86; as planned: +0.003, p = .997; `../q1/q1_two_lines_fall_sensitivity.csv`).
`s3_top_bands.csv`.

**Study 2's tenure measures.** Of the 301 records, 299 have all three tenure values (in the department, in the
hospital, in nursing). 239 of those (80%) break at least one ordering that should hold: 136 have longer in the
department than in the hospital, 134 longer in the hospital than in nursing, 115 longer in the department than in
nursing. Values run from 1 to 68. `s2_tenure_orderings.csv`.

**Expected high-safety, low-accountability cases, before the data.** For a bivariate normal, the share of cases in the
top third of safety and the bottom third of accountability at a given correlation between the two, times each study's
n. At the published correlations this gives about 12 for Study 4 (r = −0.228, n = 82) and about 34 for Study 5
(r = 0.534, n = 800). Study 3's correlation is not recoverable from the paper (its Table 3 repeats Table 2), so a range
was used: 26 at r = +0.3 to 50 at r = −0.2 (n = 365). These are the figures quoted in `../q2_no_minimum/NOTES.md`.
`expected_corner_by_correlation.csv`.
