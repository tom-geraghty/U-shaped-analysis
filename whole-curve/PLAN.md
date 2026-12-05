# Which truth does the published curve most resemble? Plan

Drafted 5 December 2026. Not yet approved, not yet run. To be committed before the first run.

## Question

Our simulations so far ask one thing: does the smoothed line end below zero? The published figures
hold more than that. Taking the whole of Figure 1 (Study 1, in-role performance), is it more like
what the method draws when performance truly falls at the top, when it rises and flattens, or when
it rises in a straight line?

## What already exists, and why it does not settle this

- 14 Nov: summaries of start, crossings, peak and end by truth and kernel width (`archive-2026-11-14/logs/match_*.log`). Descriptive; no scoring rule.
- 17 Nov: a Python pilot scored whole-curve distance to the digitised line (`simulation/checks/python-extended-2026-11-17/`). Not the official package.
- 17 Nov: a three-part rule (`simulation/checks/joint-claim-2026-11-17/`). Its own note says the rule was set after seeing results.
- 17 Nov: sizes of the falls at top and bottom (`simulation/fall-size/`).

All are exploratory. None fixed its measures first with the official package.

## We are not blind, and say so

We have seen all of the above. In the pilot, straight-line datasets were closer to the published line
than real-fall datasets. So we expect this test not to favour a real fall. To limit the effect of
that knowledge: the features below are every feature of the figure that a reviewer listed, not a
selection; all are weighted equally; seeds are new; and every feature is reported on its own as well
as in the total.

## Target

The digitised line and visible dots of Figure 1, from `digitisation/`.

## Truths

Three, as in the main simulation (`simulation/study1_official_perrun.R`), each giving the published
correlation of .26 between safety and performance:
1. straight line;
2. rises, then flat above the mean score;
3. the paper's reading: a peak at 4.75, then a fall.

## Simulated data

Study 1 stand-in as in the main simulation (n = 474, tenure as second predictor). 500 datasets per
truth. New seeds: 401 and 402. KRLS package 1.7.1, sigma = 2, exact fit, lowess span 0.8.

## Features, all fixed now

From the lowess line through the pointwise slopes, over the range of scores in each dataset:
1. value at the lowest score;
2. whether the line is below zero at the bottom;
3. where it first rises above zero, if it starts below;
4. height of the peak;
5. score at which the peak sits;
6. whether the line is below zero at the top;
7. where it last falls below zero, if it ends below;
8. value at the highest score;
9. size of the fall at the top (area below zero after the last crossing);
10. size of the fall at the bottom (area below zero before the first crossing);
11. spread of the dots around the line (standard deviation of dot minus line).

## Distance

Each numeric feature's gap from the published value is divided by that feature's standard deviation
across all 1,500 simulated datasets pooled, so no truth sets the scale. Yes/no features score 0 for a
match and 1 for a mismatch. A crossing that exists in only one of the pair scores 1. Distance is the
mean over the eleven.

## Result to report

Take the 75 simulated datasets (5%) closest to the published figure. Report how many came from each
truth. With equal numbers generated, a truth that explains the figure no better than the others
would supply about a third.

Also report: the same split for the closest 1% and 10%; the median distance by truth; each feature
on its own; and the published figure's rank on each feature within each truth.

## How we will word it, fixed now

- "Favours" a truth only if its share of the closest 5% is more than two standard errors above the
  share of each of the others. For two shares p1 and p2 out of k datasets, the standard error of
  their difference is sqrt((p1 + p2 - (p1 - p2)^2) / k), worked out from the result itself.
- For orientation only: with k = 75 and equal shares of a third, two standard errors is about
  19 points. The rule is the formula, not that number.
- Otherwise: "does not separate them".
- The three shares are reported with 95% intervals whatever the verdict, so a reader can judge
  without relying on the word "favours".
- If the real fall is favoured, we say so plainly. It would count against our reading of Study 1.

Why two standard errors: it is the usual bar for calling a difference more than chance. An earlier
draft of this plan said "20 points", a round number chosen before this reasoning. Tom asked where it
came from, and the rule was rewritten on 5 December 2026 before anything was run. The 75 closest
datasets are not strictly independent draws, so the bar is approximate.

## Sensitivity, reported beside the main result

Kernel width at four times the default, 200 datasets per truth (seed 403), same features and rule.

## Limits

- Study 1 only. The other studies' stand-ins leave out grouping and repeated measures.
- Three truths cannot cover every possible shape. Earlier runs suggest none of them reproduces the
  size of the published dip at the bottom; if so, we report that as a misfit of all three.
- The paper's settings are unknown.
- Resemblance is not proof. A close match does not recover the data or identify the true curve.
