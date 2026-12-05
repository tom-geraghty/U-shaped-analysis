# The KRLS reading on real data with a known answer: plan

Written 5 December 2026, before any of this is run. No KRLS model has been fitted to any of
these datasets by us. To be committed before the first run, so the date is on record.

## Question

On real data where the outcome is known not to fall as the predictor rises, how often does the
reading used in Eldor, Hodor and Cappelli (2023) show a fall at the top?

"The reading" means: fit KRLS, take the pointwise slopes, draw a lowess line through them
against the predictor, and call it a fall where the line is below zero at the top of the range.

## Datasets, fixed in advance

All are standard teaching datasets. Each was chosen for why the answer is known, not for how
KRLS behaves on it.

| # | Dataset | Predictor and outcome | Rows | Why the answer is known | Why it is a fair analogue |
|---|---|---|---|---|---|
| 1 | Galton's families (HistData::GaltonFamilies) | Mid-parent height, child's height | 934 | Taller parents have taller children across the whole range. One of the oldest results in statistics | Bell-shaped predictor, weak relationship, few cases at the top. Closest to survey scores |
| 2 | NHANES (NHANES::NHANES), ages 2 to 20 | Age, height | to be counted | Children do not get shorter as they get older. Height rises, then levels off | A rise that flattens: the case most likely to be misread as a fall |
| 3 | Diamonds (ggplot2::diamonds) | Carat, price | 53,940 | Heavier stones cost more | Very few cases at the top of the range |
| 4 | Cars (datasets::cars) | Speed, stopping distance | 50 | Physics: stopping distance rises with speed | Small sample, like the 82 units of Study 4 |

No dataset is added or dropped after the first run, except by the rule in the next section.

## Check on the known answer, before KRLS

For each dataset, using all rows: the mean outcome in the top 2.5% of the predictor must be at
least the mean in the band from the 90th to the 97.5th percentile. If a dataset fails this, it is
dropped and reported as dropped, with the numbers.

## Samples

- Datasets 1 to 3: random samples without replacement at the paper's sample sizes: 82, 301, 474
  and 800. 200 samples at each size. Seeds fixed and recorded.
- Dataset 4: all 50 rows, once. It is reported as a single run, not a rate.

## Method

- KRLS: the R package `krls`, the version recorded in `simulation/sessionInfo.txt`, default
  settings, one predictor. If R cannot be used here, the Python version in
  `simulation/checks/python-extended-2026-11-17/`, which was checked against it. Which one was
  used is reported.
- Lowess through the pointwise slopes with span 0.8, as in our simulations.
- Predictor and outcome standardised before fitting.

## What counts as a false fall

Primary: the lowess line through the pointwise slopes is below zero at the highest observed
value of the predictor. This is the `negative_endpoint` rule already used in our simulations.

Secondary, reported beside it:
1. the share of the predictor's range over which the line is below zero at the top;
2. whether a squared term is negative and significant with its peak inside the data;
3. whether the two-lines test (Simonsohn, 2018) finds a significant negative slope above its
   break point.

## What is reported

For every dataset and sample size: the percentage of samples with a false fall under the
primary rule and under each secondary rule. All four datasets and all sizes are reported,
including any with no false falls. One plot per dataset of a typical sample and of the worst.

## What each result would mean

- False falls are common: the reading can show a fall where there is none, on real data as well
  as synthetic.
- False falls are rare or absent: our synthetic result does not carry over to these data, and we
  say so. It would also be worth asking what differs (strength of relationship, shape of the
  predictor).
- Mixed: we report which datasets and sizes, and do not generalise beyond them.

## Limits, stated now

- One predictor, no control variables. The paper's models have controls.
- These are not survey data. Dataset 1 is the nearest in shape.
- "Known" means known in direction. The datasets do not tell us the exact curve.
- Our expectation, for the record: more false falls where the relationship is weak and the top
  is thin (dataset 1) than where it is strong (dataset 3). We may be wrong.
