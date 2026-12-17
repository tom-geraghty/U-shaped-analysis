# Narrative figures with Stata's lowess (17 December 2026)

The narrative's figures that depend on the smoothing step, redrawn with Stata's lowess (which drew the published lines;
`simulation/STATA-LOWESS-PLAN.md`), and three new ones. `newsletter-figures/` is unchanged.

| File | What it shows | Numbers from |
|---|---|---|
| `fig5_twelve_datasets_stata.png` | First twelve synthetic Study 1 datasets (no dip): 10 of 12 lines end below zero (R: 7) | `twelve_lines_stata.csv` (`make_data_stata.R`) |
| `fig6_how_often_stata.png` | How often the chart drew a dip: 83.5%, 58.5%, 74%, 75.5%; with a real dip 84% | `simulation/results/stata_summary_stages1_2.csv`, `known-answer/results-stata/summary.txt` (n = 474), `hybrid-test/results-stata/summary.txt` |
| `fig_family_heights_stata.png` | Two family-height samples of 474: typical and worst, by Stata end | `galton_474_curves_stata.csv` |
| `fig9_smoothing_step.png` | R against Stata: 64.5% and 78.5% against 83.5% and 84% | stage 1-2 summaries |
| `fig10_whole_curve.png` | Closest 75 of 1,500 charts: 71 straight line, 1 flattening, 3 real dip | `whole-curve/results-stata/summary.txt` |
| `fig11_shops_by_year.png` | Study 5 yearly means of safety and service | `reanalysis/results/review3/s5_yearly_means.csv` |

Run from the repository root: `Rscript newsletter-figures-stata/make_data_stata.R <Galton data dir>`, then
`python3 newsletter-figures-stata/draw_stata.py`. The R lines in `twelve_lines_stata.csv` match
`newsletter-figures/twelve_lines.csv` (one seed differs in the third decimal, the usual small fit difference). The
typical family-height sample is chosen by the Stata end at the last rank; its ties-averaged end is -0.110 against the
saved -0.126.
