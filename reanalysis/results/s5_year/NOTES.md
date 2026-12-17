# Study 5 with year effects, 17 December 2026 (EXPLORATORY, not registered)

Script: reanalysis/run/s5_year_effects_2026-12-17.R, committed (29191f4) before it was run. Prompted by the outside
check in external/chatgpt-exploratory-2026-12-17. Specs: A store FE + seniority (the paper's, and our registered
run); B store FE + year FE; C year FE + seniority. Seniority is exactly collinear with store + year (R-squared 1), so B
drops it. The run printed 32 warnings, not captured; by analogy with Question 1 (one-store-year groups in
twolines()) they are probably the same kind, but that is not checked.

Service:
- Linear safety slope: A −0.204 (−0.302 to −0.106, p < .001); B +0.054 (−0.059 to 0.167, p = .35); C +0.175
  (0.078 to 0.271, p < .001). Matches the outside check.
- Two-lines: no inverted U in any spec. B: breakpoint 3.07, below +0.08 (p = .60), above +0.10 (p = .26).
  At the paper's turn (4.09), B: slope above +0.20 (p = .78). Fall size B: 0 SD (upper bound 0.42 SD).
- Spline B: straight line (edf 1.0), highest at the top of the safety range.
So the within-store fall in spec A goes once years are allowed for; with years, service does not fall at high safety.

Productivity: linear slope A −3.3 (p = .23), B −6.5 (p = .096), C −7.7 (p = .54); no inverted U in any spec (C: above
its breakpoint +67, p = .046).

Section 5 under B: safety by accountability interaction +0.149 (SE 0.136) for service, +5.0 (SE 8.8) for
productivity. Slope of service on safety at the 10th percentile of accountability +0.016 (−0.137 to 0.169).
Productivity at the 10th percentile −10.3 (−21.1 to 0.39); at the 20th and 30th the upper bounds are just below zero
(−0.07, −0.19). Hypothesis 2 stays untestable under the registered corner rule; none of this changes that.
