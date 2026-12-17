"""Effect plots with histograms (update D of the registration), one per outcome, 17 December 2026.

Run from the repo:  python3 reanalysis/run/effect_figures_2026-12-17.py
Reads reanalysis/results/q1/ and writes reanalysis/results/figures/effect_<study>_<outcome>.png.

Panel a: mean outcome in bins of safety with 95% intervals, and the penalised spline (update C) with its 95% band,
fitted with the paper's controls and fixed effects; the curve is shifted so that its average over the binned safety
scores equals the average binned outcome (bins weighted by size), i.e. fixed effects averaged rather than set to one
reference unit. For Study 5 the spline is the registered within-store model (store fixed effects, no year effects);
see results/s5_year/ for the exploratory model with year effects.
Panel b: the paper's method (KRLS) at the setting that reproduces the published figure: each observation's slope with
its 95% interval, and the lowess smooth (span 0.8) of those slopes, as drawn in the paper. Revised 17 December 2026,
16:40: the smooth is now Stata's lowess (window by rank, truncated at the ends; tied safety scores averaged), which
drew the published lines (results/lowess_check/); the first version used R's lowess (results/q1/krls_line_*.csv),
which ends with the opposite sign in Study 1.
Panel c: number of observations at each safety score, in bins of 0.1.
Dashed line: the paper's stated turning point, where it states one.
(The figures in the results folder were drawn by the same code in a Claude Science cell with its style helpers; this
script uses plain matplotlib settings in their place, so fonts and spacing may differ slightly.)
"""
from pathlib import Path
import numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator
from matplotlib.lines import Line2D
from matplotlib.patches import Patch

HERE = Path(__file__).resolve().parent
R = HERE.parent / "results" / "q1"
OUT = HERE.parent / "results" / "figures"
OUT.mkdir(parents=True, exist_ok=True)
plt.rcParams.update({"font.size": 9, "axes.labelsize": 9, "axes.titlesize": 9, "xtick.labelsize": 7, "ytick.labelsize": 7,
                     "legend.fontsize": 7, "axes.spines.top": False, "axes.spines.right": False, "xtick.direction": "out",
                     "ytick.direction": "out", "axes.titlelocation": "left", "savefig.dpi": 400, "savefig.bbox": "tight"})
JOBS = [("S1", "performance", "Study 1, in-role performance\n(paper file)", 4.75),
        ("S1u", "performance", "Study 1, in-role performance\n(corrected file)", 4.75),
        ("S2", "inrole", "Study 2, nurses' in-role\nperformance", 6.3),
        ("S2", "service", "Study 2, nurses' service\nperformance", None),
        ("S3", "performance", "Study 3, in-role performance", 3.7),
        ("S4", "performance", "Study 4, unit performance", None),
        ("S5", "service", "Study 5, store service quality", 4.09),
        ("S5", "productivity", "Study 5, store productivity", None)]
def stata_lowess(x, y, bw=0.8):
    o = np.argsort(x, kind="stable"); x, y = np.asarray(x, float)[o], np.asarray(y, float)[o]; n = len(x); k = int(np.floor((n * bw - .5) / 2)); out = np.empty(n)
    for i in range(n):
        lo, hi = max(0, i - k), min(n, i + k + 1); dx = x[lo:hi] - x[i]; yy = y[lo:hi]; dl = 1.0001 * np.max(np.abs(dx))
        w = (1 - (np.abs(dx) / dl) ** 3) ** 3 if dl > 0 else np.ones(len(dx))
        s0, s1, s2, t0, t1 = w.sum(), w @ dx, w @ (dx * dx), w @ yy, w @ (dx * yy); det = s0 * s2 - s1 * s1
        out[i] = (s2 * t0 - s1 * t1) / det if det > 1e-15 else t0 / s0
    g = pd.Series(out).groupby(x).mean()   # one value per safety score, ties averaged
    return g.index.values, g.values
BLUE, GREY, ORANGE = "#1F5A96", "#7A7A7A", "#B85C14"
bins_all = pd.read_csv(R / "q1_binned_means.csv")
for st, y, title, turn in JOBS:
    pts = pd.read_csv(R / f"krls_points_{st}_{y}.csv"); ln = pd.read_csv(R / f"krls_line_{st}_{y}.csv").sort_values("x")
    sp = pd.read_csv(R / f"spline_curve_{st}_{y}.csv"); bm = bins_all[(bins_all.study == st) & (bins_all.outcome == y)]
    n = len(pts)
    w = bm.n.values
    shift = np.sum(w * bm["mean"].values) / w.sum() - np.sum(w * np.interp(bm.x_mean.values, sp.x, sp.fit)) / w.sum()
    fig, axs = plt.subplots(3, 1, figsize=(3.0, 5.9), sharex=True, gridspec_kw={"height_ratios": [1.1, 1.1, 0.55], "hspace": 0.22})
    a, b, c = axs
    a.fill_between(sp.x, sp.lo95 + shift, sp.hi95 + shift, color=BLUE, alpha=0.15, lw=0)
    a.plot(sp.x, sp.fit + shift, color=BLUE, lw=1.6)
    a.errorbar(bm.x_mean, bm["mean"], yerr=[bm["mean"] - bm.lo95, bm.hi95 - bm["mean"]], fmt="s", ms=3, color="black",
               ecolor="#9A9A9A", elinewidth=0.7, capsize=0)
    a.set_ylabel("Outcome"); a.yaxis.set_major_locator(MaxNLocator(5))
    b.vlines(pts.x, pts.lo, pts.hi, color=GREY, alpha=0.22, lw=0.6)
    b.plot(pts.x, pts.effect, "o", ms=2, color=GREY, alpha=0.8, mec="none")
    sx, sy = stata_lowess(pts.x.values, pts.effect.values)
    b.plot(sx, sy, color=BLUE, lw=1.6, ls=(0, (5, 1.5)))
    b.axhline(0, color="black", lw=0.7)
    b.set_ylabel("Slope per point of\nsafety (paper's method)"); b.yaxis.set_major_locator(MaxNLocator(5))
    lo, hi = pts.x.min(), pts.x.max()
    c.hist(pts.x, bins=np.arange(np.floor(lo * 10) / 10, hi + 0.1001, 0.1), color="#8C8C8C", edgecolor="white", lw=0.3)
    c.yaxis.set_major_locator(MaxNLocator(3, integer=True)); c.set_ylabel("Count"); c.set_xlabel("Psychological safety")
    handles = [Patch(color=BLUE, alpha=0.4, label="Spline, 95% band"),
               Line2D([], [], marker="s", ls="none", color="black", ms=3, label="Binned mean, 95% CI"),
               Line2D([], [], marker="o", ls="none", color=GREY, ms=3, label="Slope per observation"),
               Line2D([], [], color=BLUE, lw=1.6, ls=(0, (5, 1.5)), label="Smoothed slope (Stata's lowess, as in paper)")]
    if turn is not None:
        for ax in axs: ax.axvline(turn, color=ORANGE, ls="--", lw=1)
        handles.append(Line2D([], [], color=ORANGE, ls="--", lw=1, label="Paper's turning point"))
    fig.legend(handles=handles, loc="upper left", bbox_to_anchor=(-0.02, 0.035), ncol=1, handlelength=1.6, frameon=False)
    for ax, L in zip(axs, "abc"):
        ax.text(-0.18, 1.02, L, transform=ax.transAxes, fontsize=10, fontweight="bold", va="bottom")
        ax.margins(x=0.03)
    a.set_title(f"{title}, n = {n}")
    # Shows: Effect plot per outcome: binned means and spline (a), each observation's KRLS slope with Stata's smoothed line (b), and counts by safety (c).
    # Methods:
    # 1. Panel a: mean outcome in bins of safety with 95% intervals, and the registered penalised spline with its 95% band, shifted to the binned means.
    # 2. Panel b: KRLS at the setting that reproduces the published figure; each observation's slope and 95% interval.
    # 3. Panel b line: Stata's lowess (span 0.8) of those slopes, tied safety scores averaged, as in the published figures.
    # 4. Panel c: number of observations per 0.1 of safety; dashed line at the paper's stated turning point.
    # Changed: the smoothed line now uses Stata's lowess instead of R's.
    fig.savefig(OUT / f"effect_{st}_{y}.png")
    plt.close(fig)
