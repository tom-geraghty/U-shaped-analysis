# Does bunching at the top of the scales change the result? (4 December 2026)

Question (Tom): real ratings bunch up at the top of a scale; our synthetic data are tidy. Does that change how often
KRLS draws a fall that is not there?

Method: `ceiling.R`, Study 1 stand-in (N 474, the paper's Table 1 means, SDs and correlations), KRLS at the 2023
defaults, lowess span 0.8 read at the top score. 200 synthetic datasets, seed 401. The design is paired: every condition
in a run uses the same random draws. Two truths: a straight line, and the paper's reading (peak at 4.75, then a fall).

Conditions:
- **base**: as in our earlier runs. About 7% of performance ratings sit at the maximum of 5.
- **perf10, perf13**: performance ratings bunched at the top, about 10% and 13% at the maximum, with the published mean
  and SD kept. Those two published figures cap the share at the maximum at about 16% in this family, so 20% or 30% is
  not consistent with Table 1.
- **safeHigh**: safety scores skewed so people bunch towards the top (nobody above about 4.5).
- **safeLow**: safety scores skewed the other way, with a long, sparse top end.
- **safeDots**: safety scores drawn from the positions of the 288 visible dots in the paper's Figure 1. Hidden dots are
  missed, so this sample has a lower mean (3.24 against 3.335) and a wider spread (0.82 against 0.751) than Table 1.
- **dots+perf13**: both.

Results (`output_seed401.txt`): share of datasets where the smoothed line ended below zero at the top.

| Condition | Straight line (no fall) | Real fall | Ratio |
|---|---|---|---|
| base | 58.0% | 80.5% | 1.4 |
| perf10 | 57.0% | 81.0% | 1.4 |
| perf13 | 59.0% | 84.5% | 1.4 |
| safeHigh | 50.0% | 62.0% | 1.2 |
| safeLow | 62.5% | 94.5% | 1.5 |
| safeDots | 61.5% | 85.5% | 1.4 |
| dots+perf13 | 61.0% | 85.0% | 1.4 |

Reading:
- Bunching in the performance ratings, as far as the published figures allow it, makes no difference (57% to 59%
  against 58%). Claude's prediction that it would raise the false-fall rate was wrong.
- Bunching in the safety scores towards the top lowers the false-fall rate, to 50%, as predicted. It lowers the rate
  for a real fall by more (to 62%), so the plot separates the two no better.
- With safety scores placed as in the paper's own Figure 1, the false-fall rate is 61.5%.
- Across all seven conditions a straight line produced a fall in 50% to 62.5% of datasets, and a real fall was 1.2 to
  1.5 times as likely to produce one. The conclusion does not depend on how tidy the synthetic scores are.

Limits: one study shape, one seed, default kernel width only. The base rate here (58.0%) is lower than the 64.5% of the
15 November run; the two differ by seed and are within sampling error of each other (200 runs: roughly plus or minus 7
points). Paired comparisons against base are in `paired_seed401.txt`. The shapes used for bunching are assumptions; the
real distributions are unknown without the data.
