# Effect plots with histograms (update D), 17 December 2026

One figure per outcome, at one journal column. Drawn by the code in `../../run/effect_figures_2026-12-17.py` (the
committed PNGs came from the same code run in a Claude Science cell with its style helpers). Methods in that script's
docstring.

Revised 17 December 2026, 16:40: the smoothed line in panel b is now drawn with Stata's lowess (ties averaged), which drew
the published lines; the first version used R's lowess and, for Study 1, ended above zero where the published line
ends below it. With Stata's rule our Study 1 line crosses zero near 4.75 and ends near -0.17, as the published one does.

Reading note for Study 5 service: the spline in panel a is the registered within-store model (store fixed effects,
no year effects), which slopes down, while the raw binned means, which compare stores with each other, rise. The
exploratory model with year effects (`../s5_year/`) gives a rising straight line. In panel b, slopes for individual observations
near the top of the safety range dip below zero in Studies 1, 2, 3 and 5, and the smoothed line (R's lowess, first version)
ended below zero in Studies 2, 3 and 5 (and 4); under the one-way rule (update D) that is not evidence of a
fall; the histograms show how few observations sit there.

## twolines_over_data.png (17 December 2026)

Performance itself, not slopes: every observation, binned means, and the two lines of the two-lines test fitted
without covariates (the registered "no covariates" run, so the lines describe the points drawn). Data by
`../../run/twolines_data_2026-12-17.R` (committed first; the authors' observations are written outside the
repository), drawing by `../../run/twolines_figure_2026-12-17.py`. Above every breakpoint the line rises except in
Study 4 (−0.22, p = .79, four organisations). Study 5 here pools stores and years; within stores and allowing for
years, see `../s5_year/`.
