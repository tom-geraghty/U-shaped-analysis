# Moderation contrast, 17 December 2026 (EXPLORATORY)

Script `run/contrast_2026-12-17.R`, committed (bc01211) before it ran. Models as `followups/` section A. Contrast:
slope of the outcome on safety at +1 SD safety, at +1 SD accountability minus at -1 SD accountability. CR1 errors with
t(G-1); wild cluster bootstrap (9,999 draws, seed 20261217) where fewer than 50 clusters.

| Study, outcome, model | Contrast (95% CI) | p CR1 | p wild | Slope at high accountability (p) | Slope at low accountability (p) |
|---|---|---|---|---|---|
| 3, performance, unit FE + tenure (37 units) | +0.660 (0.235 to 1.085) | .0033 | .0034 | +0.346 (.0047) | -0.314 (.12) |
| 4, performance, organisation FE + tenure (4) | +0.180 (0.006 to 0.353) | .046 | .145 | +0.224 (.13) | +0.045 (.80) |
| 5, service, store FE + seniority (229) | +0.559 (0.107 to 1.012) | .016 | | +0.254 (.036) | -0.305 (.15) |
| 5, productivity, store FE + seniority | +30.5 (-5.8 to 66.9) | .099 | | +3.1 (.78) | -27.5 (.083) |
| 5, service, store + year FE | +0.515 (0.064 to 0.966) | .025 | | +0.278 (.020) | -0.237 (.27) |
| 5, productivity, store + year FE | +30.4 (-6.3 to 67.1) | .104 | | +4.0 (.73) | -26.4 (.11) |

Agreement with the independent follow-up audit: every contrast and CR1 p-value matches its README to the digits it
prints (S3 +.660, p .0033; S4 +.180, .046; S5 service +.559, .0156; productivity +30.55, .099; with year FE +.515,
.0254 and +30.41, .104). Study 4's wild p is .145 here against the audit's exact .148 (it enumerates all 1,296 weight
vectors; we draw 9,999 at random).

Reading. Within the paper's model the slope differs by accountability in Study 3 and Study 5 service. In both, the
difference comes mostly from a positive, significant slope where accountability is high; the negative slope where it
is low is not significant in any study under clustered errors. So the models show moderation, but not the harm at high
safety and low accountability that Hypothesis 2 describes, and the registered test (section 5) still finds too few
people in that corner to test it.
