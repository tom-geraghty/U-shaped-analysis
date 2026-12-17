# Outside exploratory check, 17 December 2026

A briefing and its code, prepared by ChatGPT for Tom on 17 December 2026 from the authors' OSF deposit (p3r2q) and our
report of that day (commit 67c0b9b). Added here unchanged, as Tom supplied them; we did not write or run this code.
Everything in it is post hoc and exploratory, as it says itself. It is not part of the registered reanalysis (hx9wj).

Files: `eldor_exploratory_analysis_2026-12-17.pdf` (the briefing, 6 pages), `explore.py` and `retail_moderation.py`
(Python, statsmodels), and their printed outputs.

What it agrees with in our results: Study 1's updated file is the paper file with exact repeats removed; the corner
counts for Hypothesis 2 (0, 1, 1 by SDs; 17, 12, 18 by thirds); the sign of Study 5's within-store safety slope.

What it adds:
- The 47 repeated rows in Study 1 come from four organisations (20, 15, 9 and 3), and none has safety above 4.75.
- Study 5: mean safety and accountability fall sharply in 2016 while service rises; with year fixed effects as well as
  store fixed effects, the linear safety slope on service is +0.054 (p = .35). We follow this up in our own code in
  `run/s5_year_effects_2026-12-17.R` (exploratory, not registered).
- Study 5's published quadratic interactions with accountability reproduce, but with store-clustered errors their
  p-values are .074 (service) and .084 (productivity), and the slopes at high safety and low accountability have
  intervals that include zero.

Differences from our specification to keep in mind if citing its numbers: its Study 3 hinge model uses organisation
fixed effects (the paper's Table 4, and our runs, use unit fixed effects); its hinge models put the knot at the
paper's turning point and force the two lines to meet, unlike the registered two-lines test.

SHA-256 of the files as received:
```
fad25298625fad11e4bc772f8b9181c7448ebb607169cc2604ef3b5e60c8087d  eldor_exploratory_analysis_2026-12-17.pdf
b68dbdcb4b5787779159b1e42fb6626efcb2cb59e1e73842ec463fd6eecd66a8  explore.py
f6a89a0f350b3d7c046fea52dc3f8fca5840297e3ae47e02da90e6b75fdd64db  explore_output.txt
6a2d86f945c52b1d857f710e99ec7cd7d4de3b9fb7181e1f0e2172d1cdd670a6  retail_moderation.py
28ff50961342fc2474e5efc9584eb0aa68f64eb476e541ee3db0c58959c3d54c  retail_moderation_output.txt
```
