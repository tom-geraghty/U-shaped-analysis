# Effect plots with histograms (update D), 17 December 2026

One figure per outcome, at one journal column. Drawn by the code in `../../run/effect_figures_2026-12-17.py` (the
committed PNGs came from the same code run in a Claude Science cell with its style helpers). Methods in that script's
docstring.

Reading note for Study 5 service: the spline in panel a is the registered within-store model (store fixed effects,
no year effects), which slopes down, while the raw binned means, which compare stores with each other, rise. The
exploratory model with year effects (`../s5_year/`) gives a rising straight line. In panel b, slopes for individual observations
near the top of the safety range dip below zero in Studies 1, 2, 3 and 5, and the smoothed line ends below zero
in Studies 2, 3 and 5 (and 4); under the one-way rule (update D) that is not evidence of a
fall; the histograms show how few observations sit there.
