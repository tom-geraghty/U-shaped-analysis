# Questions about the printed ICC values (1 December 2026, before any data)

Run: `Rscript -e 'source("reanalysis/R/common.R"); load_reanalysis(); print(published_icc_consistency())'`

With one-way ANOVA estimates, ICC2 = k ICC1 / (1 + (k − 1) ICC1), where k is the group size. So each printed pair
implies a group size, which can be set beside the sample the paper describes. The range allows for rounding to two
decimals.

| Study, measure | ICC1 | ICC2 | Implied group size | Printed group size | ICC2 expected at the printed size |
|---|---|---|---|---|---|
| 1, safety (companies) | .10 | .51 | 9.4 (8.7–10.1) | 556 responses / 11 companies = 50.5 | .85 |
| 4, safety (units) | .36 | .77 | 6.0 (5.7–6.3) | 12.93 per unit (1,075 / 82) | .88 |
| 4, accountability (units) | .34 | .52 | 2.1 (2.0–2.2) | 12.93 per unit, same respondents | .87 |
| 5, safety (stores) | .28 | .89 | 20.8 (19.3–22.5) | not printed | |
| 5, accountability (stores) | .30 | .87 | 15.6 (14.6–16.7) | not printed | |

Questions for the authors, not findings:

1. **Study 1.** The printed pair implies about 9 respondents per company; the sample has about 50. Was ICC2 computed at
   another level, on another sample, or by another estimator?
2. **Study 4.** Safety and accountability come from the same 1,075 people in the same 82 units, yet their pairs imply
   about 6 and about 2 respondents per unit. Unequal unit sizes do not reconcile this: the printed spread ("SE =
   14.19", which we read as the SD) makes many units very small, and if ICC2 used the harmonic mean size, simulated
   unit sizes with that mean and spread give 2.9 to 4.5 (90% range), which neither pair fits. The same simulation
   suggests roughly 8 to 19 units with a single respondent, for whom agreement (rwg) cannot be computed; it rests on an
   assumed distribution of unit sizes, so it is a question, not an estimate.
3. **Study 4, footnote 12** describes ICC1 values of .36 and .34 as "a relatively small unit-level effect according to
   LeBreton and Senter (2008)". From memory, their guidelines treat values around .25 and above as large. To check
   against LeBreton and Senter (2008) before this is raised anywhere.
4. **Study 5.** The two measures come from the same surveys; their pairs imply about 21 and about 16 respondents per
   store-year. Possible if item non-response differs; worth asking for the response counts (plan section 6).

When the data arrive, `icc_anova()` and `group_sizes()` recompute these directly (plan section 6), and the printed
values are in `R/published.R` (`published_measures`, `published_groups`).
