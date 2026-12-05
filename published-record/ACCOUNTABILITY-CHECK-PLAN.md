# Independent check of the accountability calculations: plan for a second reviewer

Written 5 December 2026 by the session that did the original calculation. It is for a reviewer,
human or AI, who has **not** seen that calculation. Carried out once on 5 December 2026 by a second AI
reviewer, not blind: see `check/README.md`. A blind check by a person is still wanted.

## Why

Section 4.2 of the long draft, and row 8 of the summary's "ten other problems", rest on
`published-record/squeeze.py`. One session typed the numbers from the paper, wrote the algebra and
read the result. Nobody else has checked any of the three steps. The claim matters: it says the
negative slope that Hypothesis 2 predicts is reliably present, at high safety, for one outcome of four.

## The rule for the reviewer

Do steps 1 to 3 **before** opening `squeeze.py`, `squeeze_output.txt`, `simple_slope_regions.csv`,
section 4.2 of the draft, or this file's "What the first pass found" section at the bottom.
The point is a second derivation, not a re-read of the first.

## What you need

- The published paper: Eldor, Hodor and Cappelli (2023), OBHDP 177, 104255. Tom has the PDF. It is
  not in this repository and must not be added to it.
- Tables 5, 8 and 11 (simple slopes), Tables 4, 7 and 10 (the regression models behind them), and
  the descriptive statistics for Studies 4 and 5 (Tables 6 and 9). Study 3 has no usable
  descriptive table (Table 3 repeats Table 2).

## Steps

1. **Transcribe.** From Tables 5, 8 and 11, type out every simple slope of performance on
   psychological safety, with its standard error and stars, at each level of safety and each level of
   accountability the tables give. Record the page, the table and what "low" and "high" mean in each
   (the paper's own definition). Save as `check/transcribed_slopes.csv`.

2. **Say what can be derived, and derive it.** Decide for yourself, from the models in Tables 4, 7
   and 10, how the simple slope and its standard error should change with the level of safety. Write
   down the assumptions. Then work out, for each study, outcome and accountability level, the range of
   safety scores (if any) where the slope differs from zero at p < .05 and at p < .10, in both
   directions. Give ranges in safety-score units where the mean and SD are published, and in SD units
   otherwise. Save your working as a script that runs from the transcribed file alone.

3. **Stress it.** Report how the ranges move if each printed standard error is at either end of its
   rounding interval; if a t distribution with the model's degrees of freedom is used in place of the
   normal; and if your assumption about the shape of the standard error is wrong in the most
   plausible alternative way.

4. **Only now compare.** Open `squeeze.py` and its outputs. Compare (a) the transcribed numbers,
   cell by cell, and (b) every range. List every difference, however small, and say which version you
   believe and why.

5. **Check the wording.** Read section 4.2 of the long draft and row 8 of the summary appendix.
   For each sentence say: supported, supported with a caveat, or not supported.

6. **Separate two questions the draft may be blurring.** The paper's second hypothesis could be read
   as (i) accountability moderates the safety-performance relationship, or (ii) performance falls
   with safety when accountability is low and safety is high. These are different. From Tables 4, 7
   and 10, report what the interaction terms show for (i), separately from what the simple slopes show
   for (ii). Say whether the draft's criticism applies to one, the other or both.

7. **Spot-check the other two parts of the first pass.** Pick 20 of the 130 coefficients in
   `coefficient_star_check.csv` at random (record the seed) and check each against the paper. Check
   all 14 rows of `percentiles.csv` against the paper.

## What to hand back

One file, `published-record/check/REPORT.md`, with: the transcription differences; your ranges
beside the first pass's; the stress results; the sentence-by-sentence verdicts; the answer to step 6;
the spot-check results; and anything else that looks wrong. Do not edit `squeeze.py`, the draft or
the summary. Report disagreements; do not resolve them.

If the first pass is wrong, say so plainly. That is the result we most need to hear.

## What would count as a problem

- Any transcribed number that differs from the paper.
- Any range that moves enough to change a sentence in section 4.2.
- A reading of the tables under which the slope's standard error cannot be recovered from three
  printed values (for example, if the three slopes come from separate models).
- Evidence for moderation that the draft does not acknowledge.

---

## What the first pass found (do not read before step 4)

Under low accountability, slope reliably below zero (p < .05): Study 3, at no level of safety;
Study 4, only above a safety score of 7.08, beyond the plotted range of 2.5 to 7.0, with the slope
reliably positive up to 5.77; Study 5 service, only between 2.93 and 3.51; Study 5 productivity,
from 2.79 to 4.02. Under high accountability, slope reliably above zero: Study 3, from just below
the mean upward; Study 5 service, from 3.58 upward; nowhere in Study 4 or Study 5 productivity.
Method: the slope taken as linear in safety and its variance as quadratic, each fixed by the three
printed values.
