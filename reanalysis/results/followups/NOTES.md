# Follow-ups, 17 December 2026

Script: reanalysis/run/followups_2026-12-17.R, committed (5d55cda) before it was run.

A. The paper's moderation models, refitted (EXPLORATORY; the registered test of Hypothesis 2 is section 5).
Interaction of safety squared with accountability, p-values: classical / clustered CR1, t(G-1) / wild cluster
bootstrap where fewer than 50 clusters.
- Study 3 (unit FE + tenure, 37 units): 0.605; p .016 / .0028 / .0072. Holds with clustering.
- Study 4 (organisation FE + tenure, 4 organisations): 0.252; p .0007 / .011 / .19 (six-point weights). Does not hold
  under the bootstrap, which is the one that can be trusted with four clusters.
- Study 5 service (store FE + seniority): 0.403; p .015 / .074. With store + year FE: 0.364; .024 / .111.
- Study 5 productivity: 25.84; p .041 / .084. With store + year FE: 25.95; .041 / .087.
Study 5 matches the outside check exactly.
Slope of the outcome on safety at +1 SD safety and −1 SD accountability (the paper's evaluation point), classical p /
clustered p (clustered 95% CI): Study 3 −0.31, .13 / .12 (−0.71 to 0.09); Study 4 +0.04, .83 / .80; Study 5 service
−0.31, .068 / .15 (−0.72 to 0.11); productivity −27.5, .032 / .083 (−58.6 to 3.7). Classically one of four is
significant at 5% (productivity); with clustered errors none is.

B. Plan 4.6 for section 5, Study 4 without its two lowest-safety units (2.5 and 3.11): 80 units; corner 12 by
thirds, 3 by SDs; not testable.

C. The 32 warnings of the Study 5 year-effects run: all from sandwich's meatHC (HC1 and HC3 with hat values of 1) for
stores with a single year, inside Simonsohn's twolines() breakpoint search, in the specifications with store fixed
effects. The same kind as Question 1's; they do not touch the CR1 errors the decisions use. Checked, as the
s5_year NOTES said it had not been.
