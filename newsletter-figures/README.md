# Explanatory figures (6 December 2026)

Eight charts that explain how the paper's method works and what our checks found. They are drawn from
results already in this repository. No new analysis is reported here. The article text is not in this repository.

| File | What it shows | Where the numbers come from |
|---|---|---|
| `fig1_synthetic_data.png` | One synthetic Study 1 dataset: 474 people, a straight-line rise, no dip | `report-2026-12-04/raw_points.csv` |
| `fig2_how_krls_works.png` | How KRLS builds a curve: a bump on each person, a weight on each bump, then the sum | A toy example computed in `draw.py` (see below) |
| `fig3_curve_bends_back.png` | The curve KRLS fits to the Figure 1 data, and how many people sit at each score | `curve81.csv`, `report-2026-12-04/raw_points.csv` |
| `fig4_slope_chart.png` | The paper's kind of chart on the same data: slopes and the smoothed line | `report-2026-12-04/krls_dots.csv`, `krls_line.csv` |
| `fig5_twelve_datasets.png` | The smoothed line for the first twelve synthetic datasets (seeds 1 to 12, none left out) | `twelve_lines.csv` |
| `fig6_how_often.png` | How often the plot showed a fall at the top, by kind of data | `README.md` (simulation table), `known-answer/results/summary.txt`, `hybrid-test/results/summary.txt` |
| `fig7_both_fit.png` | How many of 46 kinds of synthetic data could have produced the published Study 1 plot | `figure1-search/results/stageA/summary.txt` |
| `fig8_reading_the_slope_chart.png` | How to read the paper's kind of chart: the curve KRLS fits (top) and its steepness (bottom), on the Figure 1 data. Added 7 December 2026 | `curve81.csv`; the bottom panel is the numerical derivative of the top curve |

## To reproduce

From the repository root:

    Rscript newsletter-figures/make_data.R      # writes curve81.csv and twelve_lines.csv (25 KRLS fits, about a minute)
    python3 newsletter-figures/draw.py          # draws the eight PNGs

`make_data.R` uses the registered simulation and the same settings as `report-2026-12-04/make_data.R`: KRLS 1.7.1 on
safety and tenure, kernel width 2, exact fit, penalty by leave-one-out, lowess span 0.8. The dataset in Figures 1, 3
and 4 is the middle one of 25, chosen by the rule fixed in that script (seed 19). Of the 25, the smoothed line ended
below zero in 16; of the first twelve, in 7.

The PNGs here were drawn with the code in `draw.py` plus a style helper that is not in this repository, so a fresh
run can differ from them in small matters of styling. Both scripts were re-run on 6 December 2026 and gave the same
numbers (7 of 12 dips; 13 people above 4.75; the line crossing zero at 4.84).

## What to keep in mind

- **Figure 2 is an illustration, not a result.** It uses 18 invented people and the KRLS formula with one predictor
  (kernel width 1, penalty by leave-one-out). The toy is one of twelve random draws, picked because it shows the
  bending clearly.
- **Figures 1, 3 and 4 show one dataset.** The rate across 200 datasets is in Figure 6 (129 of 200).
- **The orange lines in Figures 1 and 3** are ordinary straight-line fits to the synthetic data, not the generating line.
- **Figure 8's bottom line is the exact steepness of its top curve**, so it crosses zero where the curve peaks (4.55). The
  paper's charts, like Figure 4, smooth one slope per person instead, which on these data crosses zero at 4.84.
- **Figure 6** reports a share (106 of 200) from runs that used team safety scores from Verwijs and Russo (2023),
  Zenodo, https://doi.org/10.5281/zenodo.10092333, shared under CC BY-NC-SA 4.0. No scores from that dataset are in
  the figure or in this repository.
- No red/green colour coding is used. Categories are also told apart by solid against dashed or filled against hollow.
