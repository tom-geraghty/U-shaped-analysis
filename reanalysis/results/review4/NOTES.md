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
