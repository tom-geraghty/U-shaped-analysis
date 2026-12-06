# What kind of data produces the published Figure 1? Plan.

Written 6 December 2026, before any run. Uses only the published paper, our digitised copy of its
Figure 1, and synthetic data.

## The question

Tom's question, 6 December: is there naturally arising data, with a real fall in performance at
high psychological safety, that produces the curve the paper published for Study 1? If only data
without a fall can produce it, the published curve is itself evidence against a fall. If data with
and without a fall can both produce it, the curve cannot tell them apart. And for any data that can
produce it: what do proper tests show?

"Naturally arising" means made forwards: choose a rule for how performance depends on safety, add
random noise, and take what comes. Nothing is adjusted afterwards to fit the figure.

## What we already know, and have already seen

The whole-curve comparison (`whole-curve/`, 5 December) tried three rules: a straight line, a rise
that flattens above the mean, and a real fall with its peak at 4.75. Of the 75 simulated plots
closest to the published one, 70 came from the straight line and 5 from the real fall. None of the
three reproduced the published plot well: its dip at the low end and its peak are larger than in
98% or more of simulated plots under every rule. Those results were seen before this plan was written.

## The rules to try

Each rule is a shape for the true relationship. All are scaled so that the data match what Table 1
publishes for Study 1: 474 people; safety mean 3.335, SD 0.751; performance mean 3.695, SD 0.752;
correlation 0.2595; tenure as published. Safety scores sit on the grid seen in the figure.

| Group | Rule | Real fall at the top? |
|---|---|---|
| A | Straight line | No |
| B | Rises, then flat above 3.335, 4.0 or 4.5 (three rules) | No |
| C | Rises, then falls: peak at 4.0, 4.25, 4.5 or 4.75; falling at half, the same, or twice the rate it rose (twelve rules) | Yes |
| D | The paper's own squared-term model taken as the truth: linear -0.824, squared +0.166 (Appendix Table A1, Model 2). Performance falls to about 2.5 and rises ever faster after | No |
| E | Flat or falling at the low end, then rising: flat below 2.5 then a straight rise; falling below 2.5 then a straight rise (two rules) | No |
| F | Steep in the middle, flat at both ends (an S shape), centred at 3.0 or 3.5 (two rules) | No |
| G | Group D or E at the low end combined with a real fall above 4.5 at the same rate as the rise (two rules) | Yes |

That is 23 rules: 9 with no fall at the top, 14 with one. Groups D to G are there because the
published plot starts well below zero, which the first three rules could not produce.

Each rule is run with two kinds of noise: plain normal noise, and normal noise with the outcome then
rounded to its rating grid (steps of 0.25) and held inside 1 to 5. So 46 recipes.

## Stage A: all 46 recipes at the default setting

200 datasets per recipe. Recipe k uses seed 1000 + k. KRLS 1.7.1, exact fit, default kernel width,
penalty by leave-one-out, lowess span 0.8, tenure as the second predictor, as in `whole-curve/run.R`.
The same eleven features of each plot as in the whole-curve comparison.

## Stage B: the closest recipes, at four kernel widths

The six recipes that come closest in Stage A, plus the straight line if it is not among them.
400 datasets each, at kernel widths 1, 2, 4 and 8 (seeds 2000 + k). This is because the paper does
not report its kernel width.

## When does a recipe count as able to produce the published plot?

For each recipe: find the centre of its own simulated plots (the median of each feature). Measure
how far every simulated plot lies from that centre, using the whole-curve distance. Then measure how
far the published plot lies from the same centre.

**A recipe is "not ruled out" if at least 5% of its own plots lie farther from its centre than the
published plot does.** In words: the published plot would be an unremarkable draw from that recipe.

We also report, for every recipe, each of the eleven features separately: the published value and
where it falls among the recipe's own values.

"Closest" in Stage A means the largest share of own plots lying farther out than the published plot.

## What we do with the recipes that are not ruled out

For each, on every dataset: Simonsohn's two-lines test (vendored code), a squared term, and the
paper's own reading of the plot. We report how often each says there is a fall. This answers
"what do proper tests show?" for data that can produce the published curve.

## How we will read the result

- **Only recipes without a fall are not ruled out.** The published plot is more compatible with no
  fall, within the recipes tried. We say that, and no more.
- **Recipes with and without a fall are both not ruled out.** The plot cannot tell them apart. This
  is what we expect.
- **Only recipes with a fall are not ruled out.** That is evidence for the paper's claim. We report
  it as prominently as we would the opposite.
- **Every recipe is ruled out.** Something outside our list produced the plot: a different shape,
  different settings, or something in the real data we have not thought of. We say so, and show
  which features every recipe misses.

## Limits known in advance

- 23 shapes is a short list. A shape we did not try may fit better than any we did.
- "Not ruled out" is a low bar. It does not mean the recipe is right.
- Our copy of Figure 1 is read from the published image.
- One study, one figure. Clustering by organisation is not modelled.
- Three of the rules have been run before, and we know how they did.

## Size

Stage A: 9,200 fits, about 45 minutes on this machine. Stage B: up to 11,200 fits, about an hour.

## Order of work

1. This plan is committed before any code is run.
2. The script is committed before its results are read.
3. Departures go in DEVIATIONS.md. Everything is reported whichever way it comes out.
