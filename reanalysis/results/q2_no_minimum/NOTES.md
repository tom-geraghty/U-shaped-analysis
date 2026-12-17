# Hypothesis 2 without the 20-observation minimum, 17 December 2026 (EXPLORATORY)

Script `run/q2_no_minimum_2026-12-17.R`, committed (b4c7883) before it ran, at Tom's request. The registered verdict
(not testable: the thirds corner holds 17, 12 and 18 against 20) stands; this shows what the registered decision rule
(plan 5.4) gives if the minimum is ignored. Test sample: low third of accountability, safety above the whole-sample median.

| Study, outcome, model | People in test (units) | Slope | p (method) | CR1 95% CI |
|---|---|---|---|---|
| 3, performance, registered | 29 (15) | -1.31 | .053 (wild bootstrap) | -2.10 to -0.52 |
| 4, performance, registered | 18 (2) | +0.36 | .16 (wild bootstrap) | not meaningful: two units |
| 5, service, registered | 50 (42) | +0.39 | .17 (wild bootstrap) | -0.79 to 1.57 |
| 5, productivity, registered | 50 (42) | -11.6 | .84 (wild bootstrap) | -162 to 139 |
| 5, service, store and year effects | 50 (42) | -0.18 | .48 | -1.48 to 1.11 |
| 5, productivity, store and year effects | 50 (42) | -7.5 | .88 | -216 to 201 |

Reading. Even without the minimum, the decision rule finds no support in any study. Study 3 comes closest: a negative
slope among 29 people in 15 units, with a wild-bootstrap p of .053 (the registered method below 50 clusters); the CR1
interval alone would exclude zero. Study 4's test sample spans two units, so it cannot be tested at all. Study 5 shows
nothing either way. Study 3 is therefore weak, borderline evidence in the paper's direction, from very few people, and
should be described as such rather than as no evidence at all.

Why 20. The plan set the minimum in November, before any data, as a round floor: below it a slope rests on so few
people that it says more about them than about a pattern. It was not derived from a formula or a citation. On
1 December, before any data, we chose the more generous of the plan's two corner definitions (thirds), which the
paper's published correlations suggested would hold about 26 to 50 (Study 3), 12 (Study 4) and 34 (Study 5).
