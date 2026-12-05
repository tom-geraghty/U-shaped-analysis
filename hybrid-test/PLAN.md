# Hybrid test: real psychological safety scores, synthetic outcome. Plan.

Written 5 December 2026, before the data file was obtained. Nothing in the dataset has been
opened: not the values, and not the variable list. What we know comes from the Zenodo record
page and the paper's arXiv text.

## The question

Our synthetic tests draw safety scores from a tidy distribution. Real survey scores are lumpy,
skewed and bunched near the top. Does the paper's reading still show a fall at the top when the
safety scores are real and we know there is no fall in the outcome, because we built it?

## Data

Verwijs, C. and Russo, D., "The Double-Edged Sword of Diversity: How Diversity, Conflict, and
Psychological Safety Impacts Software Teams: Dataset and Supplementary Materials", Zenodo,
version 1.1.1, doi 10.5281/zenodo.10092333. One file, `Replication Package.zip`, 162.7 kB,
md5 f1bdbd18f5ea311ebcc9380018423748. Licence CC BY-NC-SA 4.0. Tom confirmed on 5 December 2026
that this use is non-commercial.

What the sources say about it:

- 161 Agile software teams, built from 1,118 respondents. Team means only. No individual responses.
- Teams have at least four respondents.
- The psychological safety scale is **not** Edmondson's. The paper says it is adapted from the
  "Inquiry and Dialogue" scale of the Dimensions of the Learning Organization Questionnaire.
  The paper's text says three items and its Table II lists five. Reliability .791.
- Published team-level mean 5.54, SD 0.66, skewness -0.80.

So this is a real workplace scale that its authors call psychological safety, at team level. It
is not the scale Eldor et al. used, and it is not individuals nested in teams.

## Building the predictor

1. Open the variable list and labels first, without values. Record the item names.
2. Safety score = the mean of the items the dataset labels as psychological safety. If the file
   holds both a three-item and a five-item version, use the set in the paper's Table II.
3. **Check before going on:** our score must have a mean within 0.03 of 5.54 and an SD within 0.03
   of 0.66, with 161 teams. If not, stop, record it in DEVIATIONS.md, and do not run.
4. The safety scores are then used exactly as they are. No trimming, rescaling or jitter.

## Building the outcome

For each of three truths, 200 synthetic outcomes: outcome = shape(safety) + normal noise. The
safety scores stay fixed. Only the noise changes. Seed 501.

- **Straight line.** Outcome rises in a straight line with safety.
- **Rises then flat.** The same line up to the mean of safety, flat above it.
- **Real fall.** The same line up to the 97.5th percentile of safety, then falling at the same
  rate it rose. (In Eldor et al. Study 1 the line turns at what the paper gives as the 97.5th
  percentile.)

Noise is set so that the straight-line truth explains 10% of the variance in the outcome. The
other two truths use the same slope and the same noise. The 10% is our pick. Sensitivity: 5% and
25%, 200 outcomes per truth each, seeds 502 and 503.

## The reading

As in the known-answer test: `krls(X, y, sigma = 1, approx = "none")` from KRLS 1.7.1; pointwise
derivatives; `lowess(x, derivative, f = 0.8, iter = 0)`. "The plot showed a fall at the top" means
the lowess line is below zero at the highest safety score.

Also run on every dataset, for comparison: Simonsohn's two-lines test (vendored code, a fall
counted when the second line is negative with p < .05 and the first positive with p < .05), and a
squared term (inverted U counted when the squared term is negative with p < .05 and the turning
point is inside the data).

## A second run at the paper's smallest sample size

Eldor et al.'s smallest study has 82 units. Draw 200 random subsets of 82 teams from the 161
(seed 504), and repeat the straight-line truth only, one outcome per subset, at 10%.

## What we will report

For each truth and each method: the count and share of datasets showing a fall, with a 95% Wilson
interval. The distribution of the real safety scores (histogram, share at or near the top). One
typical plot and the worst plot for the straight-line truth, chosen as in the known-answer test
(typical = median end value of the line; worst = lowest).

There is no pass mark. We expect a fall in more than 5% of straight-line datasets. If the share is
under 10%, we will say plainly that the artefact did not show up with these scores.

## Limits known in advance

- Not Edmondson's scale, and not the paper's data.
- Team means, which are smoother than individual scores. 161 teams.
- One predictor. No control variables or fixed effects, which the paper's models have.
- The outcome is synthetic, so this says nothing about real performance.
- The software's settings are our assumption, as before.

## Order of work

1. This plan is committed before the file is opened.
2. Variable names and labels are read. Any ambiguity is settled by the rules above and recorded.
3. The check in "Building the predictor" is run.
4. The run. Everything is reported whichever way it comes out. Departures go in DEVIATIONS.md.
