# KRLS at the top of a straight line (1 December 2026)

Question: does KRLS pull its estimate at the extremes towards the local average (so that, if anything, it understates
a real downturn) or towards the overall mean of the outcome?

Method: 60 made-up datasets shaped like Study 1 (`reanalysis/R/simulate.R`), where performance rises in a straight line
across the whole range of safety. KRLS fitted at the 2023 default (kernel width 2 for two columns, penalty by
leave-one-out). At the highest safety score, with tenure at its mean, we compare KRLS's fitted value with the straight
line fitted by ordinary least squares (the truth here is a straight line), the average outcome of the top 2.5% of
scorers, and the overall mean. We also record the pointwise slopes of the top 2.5%.

Results (`output.txt`), averaged over the 60 runs:

| | Value |
|---|---|
| Straight line at the top | 4.090 |
| Average outcome of the top 2.5% | 4.023 |
| KRLS fitted value at the top | 3.905 |
| Overall mean | 3.683 |
| True slope (straight line) | +0.245 |
| KRLS slope among the top 2.5% | −0.088 |

KRLS's value at the top sits below the line in 58 of 60 runs, and below the top scorers' own average: it is pulled past
the local average towards the overall mean, as Hainmueller and Hazlett (2014, section 4.3, p.157) describe. The average
slope among the top scorers is negative in 55 of 60 runs, although the truth rises throughout.

Limits: one study shape, one setting, straight-line truth only. Fuller runs across settings and truths are in
`simulation/` and `simulation/fall-size/`.
