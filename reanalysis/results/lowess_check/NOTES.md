# Which smoother drew the published lines? (17 December 2026)

Script: `../../run/lowess_check_2026-12-17.py` (written and run in one step). Prompted by the independent follow-up
audit in `../../external/independent-followup-2026-12-17/`.

| Figure | Published line ends at | Our R lowess ends at | Stata-rule lowess ends at | Error over the line, R | Error over the line, Stata rule |
|---|---|---|---|---|---|
| Fig 1 (Study 1) | −0.165 | +0.158 | −0.169 | 11.8% | 0.2% |
| Fig 2a (Study 2 service) | +0.004 | +0.018 | +0.004 | 11.5% | 0.4% |
| Fig 2b (Study 2 in-role) | −0.221 | −0.021 | −0.223 | 12.5% | 0.4% |
| Fig 3 (Study 3) | −0.192 | −0.152 | −0.192 | 6.1% | 0.1% |
| Fig 7a (Study 5 service) | −0.428 | −0.146 | −0.429 | 20.9% | 0.2% |
| Fig 7b (Study 5 productivity) | 0.000 | +63.1 | +32.1 | 21.6% | 16.9% |

Error: root mean square difference from the digitised line, as a share of the line's range.

Reading. For five of the six figures, Stata's documented lowess rule applied to our pointwise slopes reproduces the
published line almost exactly, along its whole length; R's lowess, which our runs used, does not, and at the top of
the range it can differ in sign (Study 1: +0.158 against the published −0.165). The published lines were very likely
drawn with Stata's lowess. Neither rule recovers Fig 7b. Fig 5 (Study 4) is not in the digitised set.

What this changes:
- Step zero reproduced the published dots, not the lines; our report said "figures". Corrected in the report.
- Every statement in our results about where "the smoothed line" ends used R's lowess and needs restating with the
  Stata rule. Under the Stata rule the line ends below zero for Studies 1, 2 (in-role), 3 and 5 (service).
- Our earlier simulations of how often the method draws a false dip used R's lowess. The audit's paired simulation
  (fixed setting, Study 1's corrected design) found the Stata-rule endpoint negative in 717 of 1,000 straight-line
  datasets against 459 with R's: the dip is drawn more often, not less. Our simulations need re-running with the
  Stata rule, keeping the originals.
- The registered reading rule (update D) reads the pointwise intervals, not the smoothed line, so the registered
  verdicts do not change.
