# Independent check of the accountability calculations

**5 December 2026 | Second AI review (ChatGPT)**

## Verdict

The central numerical finding survives. At the published high-safety evaluation point (+1 SD), with accountability at −1 SD, only Study 5 productivity has a negative slope significant at the conventional two-sided 5% level. At +1 SD safety and +1 SD accountability, two outcomes have a significantly positive slope (Study 3 in-role and Study 5 service). No outcome satisfies both directional simple-slope predictions at that evaluation point at 5%. This is not the same as finding no moderation: all four published squared-safety × accountability interactions are positive and marked significant at 5%. The evidence for moderation within the specified quadratic models must be acknowledged.

The reconstructed significance regions agree materially with the first pass. I found minor numerical differences arising from solving for roots directly rather than evaluating a 0.01-SD grid, using all three printed slopes for the fitted intercept rather than privileging the middle value, and using exact normal critical values. I would retain the central conclusion and qualify the scope of all inferred regions.

**Independence limitation:** I transcribed from the original PDF and wrote and executed a separate Python implementation before reopening `squeeze.py` or its CSVs in this turn. However, I had already seen the previous findings in our earlier conversation, and the plan returned its own first-pass findings in the same fetch. This is an independent recalculation, not a blinded review as requested. It is also AI review, not independent human validation. The current long draft and ten-problems summary were not in the repository and could not be retrieved in the available files; the available long draft v0.11 (15 November) is reviewed below. I did not edit the repository or the manuscripts.

## 1. Transcription

Source: Eldor, Hodor & Cappelli (2023), doi:10.1016/j.obhdp.2023.104255, PDF supplied by Tom. Inspected pages 9, 11 and 14 visually and against extracted text. All 24 B/SE/star triplets agree cell by cell with `squeeze.py` and `coefficient_star_check.csv`. No transcription discrepancies in the simple-slope tables. See `transcribed_slopes.csv` for the complete transcription.

For both safety (X) and accountability (Z), low = sample mean − 1 SD, medium = mean, high = mean + 1 SD (Eq. 1 and pp. 8–9). Table 5: 365 employees; Table 8: 82 units; Table 11: 800 store-year observations. Study 3: Table 3 repeats Study 2, so safety and accountability means/SDs cannot be recovered from a valid descriptive table. Study 4 (Table 6, p. 10): X mean 5.286, SD 0.824; Z mean 3.827, SD 0.900. Study 5 (Table 9, p. 13): X mean 3.390, SD 0.425; Z mean 4.536, SD 0.409. Thus high safety is 6.110 in Study 4 and 3.815 in Study 5.

At high safety, the original table values and independently calculated two-sided normal p-values are:

| Outcome | Low CA: B (SE) | p | High CA: B (SE) | p |
|---|---:|---:|---:|---:|
| S3 in-role | −0.314 (0.187) | .0931 | 0.346 (0.109) | .0015 |
| S4 unit | 0.045 (0.211) | .8311 | 0.224 (0.129) | .0825 |
| S5 service | −0.305 (0.177) | .0849 | 0.254 (0.101) | .0119 |
| S5 productivity | −27.486 (13.339) | .0393 | 3.060 (9.441) | .7458 |

At 10%, both predicted signs have individually significant slopes in S3 in-role and S5 service under the normal approximation, but not the other two. These are pointwise tests, not simultaneous confidence statements. Study 4's positive low-CA estimate is not significantly positive at high safety. The non-significant estimates should not be taken as proof of zero slope or proof of a slope of the opposite sign.

Small differences between prose and tables in the original: p. 14 text gives high-CA service SEs 0.183 and 0.0908 (table 0.184 and 0.091), high-safety service B 0.253 (table 0.254); high-CA productivity medium SE 5.782 (table 5.783). The table values were used consistently. These do not alter the main finding.

## 2. Independent derivation

From Eq. (1), with controls and fixed effects held fixed:

`E[Y|X,Z] = b0 + b1 X + b2 X² + b3 Z + b4 XZ + b5 X²Z + controls + FE`.

At fixed Z, the derivative with respect to X is

`g(X,Z) = b1 + b4 Z + 2X(b2 + b5 Z)`.

Put `u=(X−mean_X)/SD_X`. The derivative (in original outcome per original X units, not a derivative per SD) is then `a + d*u`. Its estimated sampling variance is `Var(a) + 2u Cov(a,d) + u² Var(d)`. The published standard errors at u=−1,0,+1 give exactly three equations for the three variance coefficients if these are contrasts of one estimated coefficient vector using one covariance matrix, conditional on the published evaluation values. Therefore with `v_i=SE_i²`,

- `C=v_0`
- `B=(v_+−v_−)/2`
- `A=(v_+ + v_−)/2−v_0`
- `V(u)=A*u²+B*u+C`.

I fit the two linear slope parameters by least squares to the three equally spaced printed slopes: `a=mean(g_−,g_0,g_+)`, `d=(g_+−g_−)/2`. All reconstructed 2×2 covariance matrices are positive definite. The slope triplets are almost exactly collinear. Midpoint gaps `g_−+g_+−2g_0` range from −.002 to +.001; S5 high-CA productivity is at the extreme of what three-decimal rounding can explain (−.002), worth noting but immaterial to inference here. The first pass instead takes `a=g_0` exactly. Neither approach recovers the unrounded coefficients. Rounded regression coefficients in Tables 7 and 10 give slopes close to, but not exactly matching, the simple slopes (e.g. Study 4 low CA +1 SD gives .059 rather than .045; Study 5 productivity low CA +1 SD gives −27.70 rather than −27.486). Cancellation of large rounded terms makes these discrepancies plausible. Prefer the more directly reported simple slopes rather than recomputing them from rounded regression coefficients.

For a two-sided pointwise test, significance requires `|g(u)| > q*sqrt(V(u))`, where q is the normal or t critical value. I solve `(a+d*u)^2 − q² V(u)=0` analytically and determine the sign of g in each interval. This avoids discretisation and arbitrary clipping at ±6 SD. The reconstruction is valid only if these slopes come from the same quadratic interaction model and the same covariance estimator, as the methods indicate. It does not recover full model covariance, contrasts between accountability levels, confidence intervals for predicted levels, or uncertainty in the means/SDs used for evaluation. If instead the slopes come from separate fits or a nonstandard procedure that changes covariance by evaluation point, the reconstruction is not justified. Actual observed joint support, clustering adjustment, precise df and any multiplicity corrections are not recoverable from these tables alone.

## 3. Comparison with first pass

All ranges are mathematical model-implied, **not** necessarily supported by observed data. For S3, units are SD from mean; for S4/S5, units are original safety scores. Infinity denotes the mathematical continuation only. The first pass stops at ±6 SD and uses a grid of .01 SD, so its printed interval ends are approximate last significant grid points rather than exact thresholds. Below, first-pass values are copied from its CSV; independent values rounded to 3 decimals. A dash means no such interval.

| Outcome / CA | First pass negative 5% | Independent negative 5% | First pass negative 10% | Independent negative 10% | First pass positive 5% | Independent positive 5% | Independent positive 10% (not reported in first pass) |
|---|---|---|---|---|---|---|---|
| S3 low | — | — | .74–6 | .736–∞ | — | — | −∞ to −8.392 |
| S3 high | −6 to −1.62 | −∞ to −1.612 | −6 to −1.43 | −∞ to −1.429 | −.14–6 | −.144–∞ | −.276–∞ |
| S4 low | 7.08–10.23 | 7.082–∞ | 6.85–10.23 | 6.849–∞ | .34–5.77 | −∞ to 5.774 | −∞ to 5.823 |
| S4 high | — | — | — | — | — | — | 5.281–6.295 |
| S5 service low | 2.93–3.51 | 2.924–3.514 | 2.87–3.96 | 2.863–3.963 | — | — | — |
| S5 service high | — | — | — | — | 3.58–4.89 | 3.576–4.896 | 3.526–15.113 |
| S5 productivity low | 2.79–4.02 | 2.793–4.020 | 2.74–5.65 | 2.741–5.652 | — | — | — |
| S5 productivity high | — | — | — | — | — | — | — |

No substantive difference. The additional remote positive region in Study 3 low CA at 10% is an extrapolation beyond the first pass's grid and has no practical evidentiary value. The remote upper bounds at 10% for high-CA service likewise have no substantive meaning. Exact roots and full normal/t/rounding/alternative results are in `independent_results.txt` (reproducible with `python derive.py`).

Zero crossing, comparing the first-pass u value with mine (rounded to 2 decimals), respectively: S3 low −.73/−.73; S3 high −.81/−.81; S4 low 1.07/1.07; S4 high −1.91/−1.91; S5 service low −2.29/−2.30; S5 service high −.35/−.35; S5 productivity low −2.46/−2.46; S5 productivity high .69/.69. The sole rounded difference is due to the intercept fitting convention. Asymptotic z ratios agree to two decimals (−1.69, 3.46, −4.21, .75, −1.10, 1.60, −1.39, 1.16).

Substantive reading:

- S3 low CA: no significant negative slope anywhere at 5% under the recovered quadratic variance. At 10%, the negative slope begins near +.74 SD (normal); exact observed range unknown.
- S4 low CA: negative slope becomes significant at 5% only beyond the maximum possible score of 7. On the model, a negative point estimate begins near 6.165, but it is not statistically distinguishable from zero at 5% anywhere on the scale. The 10% region starts near 6.85, very near the top. Positive slopes significant below about 5.77. At high CA, only 10% significance in part of the range.
- S5 service low CA: significant negative slope occurs around the middle, 2.924–3.514, not at +1 SD (3.815). S5 productivity low CA: 2.793–4.020, includes +1 SD, but excludes the extreme high range above 4.02. At high CA, service is significantly positive from 3.576 to 4.896 under the model; productivity is nowhere significant. The earlier digitised observed maximum of about 4.4, if correct, means the service upper boundary lies outside observed support. Fig. 8 itself extends to 5, so distinguish plot extent from observed range. I did not independently redigitise the extrema in this check.

## 4. Stress tests

### SE rounding

All 24 printed SEs have three decimal places. I evaluated all eight combinations of ±.0005 for each triplet, retaining PSD covariance matrices (all eight feasible in each group). This is a rounding-corner sensitivity check, not a proof of sharp bounds over every continuously varying rounding error. Slopes held at their reported-value linear fit. Selected boundary ranges (see output for every region):

| Key region | Nominal boundary | Across SE corners |
|---|---:|---:|
| S3 low CA, negative 10%, lower u | .736 | .704–.768 |
| S4 low CA, negative 5%, lower score | 7.082 | 7.073–7.090 |
| S4 low CA, positive 5%, upper score | 5.774 | 5.773–5.775 |
| S5 service low CA, negative 5%, lower score | 2.924 | 2.917–2.930 |
| S5 service low CA, negative 5%, upper score | 3.514 | 3.505–3.522 |
| S5 productivity low CA, negative 5%, lower score | 2.793 | 2.7930–2.7933 |
| S5 productivity low CA, negative 5%, upper score | 4.020 | 4.0197–4.0204 |

All 5% conclusions at +1 SD survive these perturbations. Study 4 cannot become significantly negative at 5% within the scale simply through SE rounding. Upper extrapolation limits at 10% for high-CA service and the remote positive region of low-CA S3 are more sensitive, but irrelevant to the substantive claim. Rounding of B and descriptive means/SDs adds uncertainty to the reconstructed boundaries, so avoid implying precision beyond about two decimals.

### t reference distribution

The paper does not identify the exact reference df for the simple slopes or sufficient details of the covariance estimator. With ordinary full-rank fixed-effects OLS, S4 has 82−4−6=72 residual df (four organisations, six slopes); S5 has 800−229−6=565 (assuming all stores and no additional parameters). S3 unit count unavailable; I illustrate df=300, not an assertion of actual df. I also test S3 df=30, S5 df=228 (store-cluster count minus one) and a very conservative df=3 scenario, relevant to possible four-organisation inference for S4. Changing only reference df does NOT reconstruct cluster-robust SEs. The numerical output provides every region under each scenario.

Under the illustrative ordinary residual df, S4 low-CA 5% negative threshold rises to 7.110, S5 service 5% negative interval becomes 2.925–3.510, S5 productivity 2.794–4.010, high-CA service positive interval 3.577–4.879. Under df=228 the S5 productivity negative interval is 2.795–3.996; +1 SD remains significant. Under df=30 S3 low-CA +1 SD is no longer significant even at 10%, although the recovered 10% negative interval begins at +1.236 SD. At df=3 the S4 significant negative region is pushed farther outside the scale, and the high-CA positive region is absent. All nominal 5% results at the high-safety evaluation points persist under the ordinary residual df scenarios. Inference under genuine re-estimated clustered covariance remains unknown.

### Alternative SE shape

The quadratic variance is an algebraic consequence of a single quadratic-interaction regression and fixed covariance matrix, not merely a smoothing choice. For a sensitivity check if that condition is wrong, interpolate the printed SEs piecewise linearly between −1,0,+1 SD and do not extrapolate beyond them. This is an illustrative alternative, not a valid substitute for the model-based covariance. It reproduces the pointwise conclusions, but moves significance boundaries: e.g. S3 low CA at 10% begins +.838 SD rather than +.736; S4 low CA positive 5% ends 5.750 rather than 5.774; S5 service low CA 5% ends 3.498 rather than 3.514. No inference outside the three evaluation points is justified under the alternative. Under completely unrelated fits, only the directly printed evaluations are defensible. See output for all alternative intervals, clipped to [−1,+1].

## 5. Wording review

I could locate only the 15 November v0.11 long draft, not the current version referred to by the plan. For the available section 4.2:

| Sentence/claim | Verdict | Reason |
|---|---|---|
| H2 predicts a negative slope at low CA and high safety. | Supported with caveat | H2 also predicts a positive slope at high CA and high safety, and explicitly predicts moderation. |
| Paper reports the slope for four outcomes. | Supported | Tables 5, 8, 11. |
| Low and high mean one SD below/above mean. | Supported | p. 8–9. |
| Table E values and significance. | Supported | All match; productivity rounded to −27.49. |
| Tables mark p<.10 with a star, and text reports H2 supported in all three studies. | Supported | Note * versus **; the paper explicitly accepts .10, so avoid implying authors concealed this. |
| At conventional 5%, predicted slope found for one of four outcomes. | Supported with caveat | Say *negative slope under low CA at +1 SD safety*; not a test of moderation in general; pointwise, conditional on reported SEs. |
| In Study 4 the slope is positive. | Supported with caveat | Positive point estimate, not significantly positive at the specified high-safety point. |

Current row 8 of the ten-problems appendix: unavailable; no sentence-by-sentence verdict claimed. Based on the plan's description, a statement that one of four has a significant negative slope at +1 SD is supported, but must not be broadened to no moderation or no evidence of accountability buffering.

Suggested wording:

> All four outcomes show a positive interaction between squared psychological safety and accountability, significant at the 5% level as reported. That is evidence of moderation within the specified quadratic models. But the more specific conditional relationship predicted by Hypothesis 2 is less consistently supported. At the authors' high-safety evaluation point (+1 SD), only one of four outcomes has a significantly negative slope under low accountability at the conventional 5% threshold; two of four have significantly positive slopes under high accountability. No outcome has both individually significant slopes at that threshold. In Study 4, the low-accountability slope is positive, although not statistically distinguishable from zero. Reconstructing the pointwise significance regions from the printed slopes and standard errors suggests that the negative slope for service in Study 5 is distinguishable from zero only near the middle of the safety range, while Study 4's negative slope would reach 5% significance only beyond the maximum possible safety score. These results do not rule out moderation or a negative relationship, but qualify the claim that accountability buffers a demonstrated adverse effect of high psychological safety.

## 6. Evidence for moderation, separately from conditional slopes

Independently read from Tables 4 (model 3), 7 (model 3), 10 (models 3 and 6). Normal p from B/SE; stars as printed:

| Outcome | X×Z B (SE), stars | normal p | X²×Z B (SE), stars | normal p |
|---|---|---:|---|---:|
| S3 in-role | −3.814 (1.142) ** | .00084 | .605 (.178) ** | .00068 |
| S4 unit | −2.978 (.784) ** | .00015 | .252 (.0712) ** | .00040 |
| S5 service | −2.390 (1.283) * | .06249 | .403 (.190) ** | .03392 |
| S5 productivity | −159.8 (81.25) * | .04921 | 25.84 (12.58) ** | .03997 |

Positive quadratic interaction means increasing Z increases curvature of the fitted outcome–safety relationship. The change in slope with Z is `b4+2*b5*X`, not b4 alone. The linear interaction is the difference in safety slope per accountability unit at X=0, outside these scales, and should not be interpreted alone. The interaction terms support moderation in the fitted model, particularly curvature moderation. A joint Wald test of both interactions, or significance of the difference of slopes at any particular X, would require their covariance. Testing two slopes separately does not test their difference. Likewise a higher predicted outcome level under low CA is not a counterexample to the existence of moderation of the slope. Pointwise significant negative slope at +1 SD is evidence for the second, more specific H2 prediction only, and a positive slope at high CA is the other directional prediction. Neither alone establishes a causal buffering effect or justifies increasing accountability as an intervention. All are conditional estimates from observational models.

There is evidence for different curvature, and some evidence consistent with the specific H2 predictions (especially at 10%, which authors explicitly use). The criticism applies to the strength/consistency of the directional conditional-slope evidence and to the causal management narrative, not to the claim that fitted moderation exists.

## 7. Spot checks

### Coefficients

Random sample of 20 data rows (excluding header), seed 20261205. Fisher–Yates shuffle with 32-bit LCG state `(1664525*s+1013904223) mod 2^32`, swap with `s mod (i+1)`, select first 20, sorted for reporting. All checked against the original tables; 20/20 B, SE and star triplets match.

| CSV data row | Table / model / term | B | SE | Stars |
|---:|---|---:|---:|---:|
| 4 | A1/2/PS | −.824 | .302 | 2 |
| 8 | A2 service/1/PS | .0734 | .0614 | 0 |
| 12 | A2 service/2/PS² | .0858 | .0349 | 2 |
| 13 | A2 service/2/tenure | −.00168 | .00408 | 0 |
| 14 | A2 service/2/constant | 3.428 | .551 | 2 |
| 20 | A2 in-role/4/tenure | .000505 | .00478 | 0 |
| 22 | 4/1/PS | −.910 | 1.135 | 0 |
| 24 | 4/1/tenure | −.0221 | .0124 | 1 |
| 28 | 4/2/CA | .244 | .0634 | 2 |
| 40 | 5/low CA/high PS | −.314 | .187 | 1 |
| 42 | 5/high CA/mean PS | .155 | .069 | 2 |
| 44 | 7/1/PS | 1.777 | .498 | 2 |
| 64 | 8/high CA/mean PS | .147 | .089 | 1 |
| 73 | 10 service/2/seniority | .156 | .0158 | 2 |
| 85 | 10 productivity/4/constant | 400.0 | 45.36 | 2 |
| 95 | 10 productivity/6/PS²×CA | 25.84 | 12.58 | 2 |
| 98 | 11 service/low CA/low PS | −.12 | .056 | 2 |
| 106 | 11 productivity/low CA/high PS | −27.486 | 13.339 | 2 |
| 124 | A3/3/constant | 8.391 | 3.291 | 2 |
| 130 | A4/high strength/high PS | .283 | .270 | 0 |

The first pass's two star mismatches should be described as *apparent discrepancies under the assumed reference distribution*, not clear errors. The legends say * p<.10, ** p<.05, so a single star on a value near .05 is potentially due to rounding, different df or reporting choices; the labels are not mathematically mutually exclusive. In particular the S5 productivity linear interaction is extremely close to the 5% threshold (normal .04921; t565 .04970; t228 approximately .0504). The Study 3 tenure example is also near threshold. Neither changes the primary conclusion. The 130 coefficients span 13 outcome/table groups, not 13 separately numbered tables.

### Percentiles

All 14 stated values and their page numbers match the paper; independently confirmed against p. 6 (S1), p. 7 (S2), p. 11 (S4), p. 14 (S5). Normal approximations use Table 1 (S1 mean 3.335, SD .751), Table 2 (S2 4.020, 1.306), Table 6 (S4 5.286, .824), Table 9 (S5 3.390, .425).

| Study | Score | Stated percentile | Normal approximation (%) |
|---|---:|---:|---:|
| 1 | 4.00 | 80 | 81.2 |
| 1 | 4.75 | 97.5 | 97.0 |
| 2 | 5.00 | 80 | 77.3 |
| 2 | 5.50 | 86 | 87.1 |
| 2 | 6.30 | 97 | 96.0 |
| 4 | 5.56 | 56 | 63.0 |
| 5 | 2.40 | 3 | 1.0 |
| 5 | 2.70 | 7 | 5.2 |
| 5 | 3.02 | 20 | 19.2 |
| 5 | 3.16 | 26 | 29.4 |
| 5 | 3.44 | 52 | 54.7 |
| 5 | 3.64 | 72 | 72.2 |
| 5 | 4.02 | 96 | 93.1 |
| 5 | 4.09 | 97 | 95.0 |

These compare empirical reported percentiles with a normal approximation. Deviations are not errors in the paper. The bounded and discrete nature of survey scores makes the normal approximation imperfect. Additional interpolated percentile calculations in the first pass are approximations, not observed counts. Study 3's 3.34 = 47th percentile (p. 9) also matches, but is not among the 14 normal comparisons due to missing valid descriptive statistics.

## 8. Further issues and next steps

- Use the direct reported +1 SD contrast as the headline finding; the reconstructed regions are supplementary pointwise diagnostics conditional on the quadratic model. Restrict interpretation to plausible observed joint support; the raw data are needed to know whether high safety and low accountability actually co-occur in sufficient numbers.
- Request the coefficient covariance matrices, precise df and clustering specification, ideally the original code and data. Directly test the difference of slopes at high safety, joint interaction terms, and both directional hypotheses with an appropriate uncertainty procedure. Avoid interpreting the outcome-level confidence bands in Figs 4, 6 and 8 as confidence bands on slopes.
- The original p. 11 wording about decreasing performance at low accountability is misleading at the three reported safety levels, all of whose slopes are positive; however, the fitted model does eventually slope downward above about 6.16. Say specifically that the three reported slopes are positive (two significant), rather than that performance never falls at any level.
- For the 4.2 analysis, don't infer a causal effect or the absence of an effect from significance alone. The apparent moderation deserves fair reporting.
- Obtain a genuinely blinded human reviewer to check the published-record analysis, and the latest manuscript and appendix for the exact wording review.

## Reproducibility

Run `python derive.py` from any working directory, with Python, NumPy and SciPy installed. The script reads only `transcribed_slopes.csv` (which also contains published means, SDs and illustrative residual df assumptions) and produces the range/sensitivity calculations. No original raw data are needed or included. `independent_results.txt` is the saved output. The report and the three supplementary files can be placed under `published-record/check/` without altering any existing files.
