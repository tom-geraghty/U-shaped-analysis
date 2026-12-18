"""The two reanalysis figures used in the narrative article, redrawn in the narrative style (18 December 2026).

Drawing only: no statistics are run here. Every number plotted is read from the results files the registered runs
wrote, exactly as the report figures read them:
  reanalysis/run/twolines_figure_2026-12-17.py   -> reanalysis/results/figures/twolines_over_data.png
  reanalysis/run/effect_figures_2026-12-17.py    -> reanalysis/results/figures/effect_S1_performance.png
Those report figures are left as they are. This script draws the same data with the fonts, colours and line weights
of newsletter-figures-stata/draw_stata.py (blue, orange and grey; solid against dashed; no red/green coding).
newsletter-figures-stata/check_reanalysis_redraw.py confirms the plotted values are identical to the report figures'.

Run from the repository root:
    python3 newsletter-figures-stata/draw_reanalysis.py <observations.csv written by reanalysis/run/twolines_data_2026-12-17.R>
The observations file holds the authors' data points and is not in the repository.
Writes fig13_two_lines_authors_data.png and fig14_study1_three_panels.png.
"""
import os, sys
import numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Patch
from matplotlib.ticker import MaxNLocator
OUT = "newsletter-figures-stata"; RES = "reanalysis/results"
plt.rcParams.update({"font.size": 12, "axes.titlesize": 13, "axes.labelsize": 13, "xtick.labelsize": 11, "ytick.labelsize": 11,
                     "legend.fontsize": 11, "axes.spines.top": False, "axes.spines.right": False, "axes.titlelocation": "left",
                     "savefig.dpi": 300, "savefig.bbox": "tight", "xtick.direction": "out", "ytick.direction": "out"})
BLUE, ORANGE, GREY, DARK = "#0072B2", "#E69F00", "#8a8a8a", "#222222"; W = 6.5
FIGS = {}
def save(fig, name): fig.savefig(os.path.join(OUT, name)); FIGS[name] = fig

# Figure 13: performance against safety with the two lines of the two-lines test, every outcome
obs = pd.read_csv(sys.argv[1])
lines = pd.read_csv(f"{RES}/twolines_data/twolines_nocov_lines.csv")
q = pd.read_csv(f"{RES}/q1/q1_two_lines_fall_sensitivity.csv"); q = q[q.run == "no covariates"]
bins = pd.read_csv(f"{RES}/q1/q1_binned_means.csv")
jobs = [("S1", "performance", "Study 1", 4.75, "paper"), ("S1u", "performance", "Study 1, corrected file", 4.75, "updated"),
        ("S2", "inrole", "Study 2, in-role", 6.3, "paper"), ("S2", "service", "Study 2, service", None, "paper"),
        ("S3", "performance", "Study 3", 3.7, "paper"), ("S4", "performance", "Study 4", None, "paper"),
        ("S5", "service", "Study 5, service", 4.09, "paper"), ("S5", "productivity", "Study 5, productivity", None, "paper")]
rng = np.random.default_rng(20261217)   # same seed and order as the report figure, so the Study 2 jitter is identical
fig, axs = plt.subplots(3, 3, figsize=(W, 7.6), gridspec_kw={"hspace": 0.62, "wspace": 0.46})
for ax, (st, y, title, turn, file) in zip(axs.flat, jobs):
    o = obs[(obs.study == st) & (obs.outcome == y)]; ln = lines[(lines.study == st) & (lines.outcome == y)]
    sq = q[(q.study == st.rstrip("u")) & (q.outcome == y) & (q.file == file)].iloc[0]
    bm = bins[(bins.study == st) & (bins.outcome == y)]
    yy = o.y.values + (rng.uniform(-0.15, 0.15, len(o)) if st == "S2" else 0)
    ax.plot(o.safety, yy, "o", ms=2.2, color=GREY, alpha=0.4 if len(o) > 300 else 0.65, mec="none", zorder=1)
    ax.errorbar(bm.x_mean, bm["mean"], yerr=[bm["mean"] - bm.lo95, bm.hi95 - bm["mean"]], fmt="s", ms=3.6, color=DARK,
                ecolor=DARK, elinewidth=0.9, capsize=0, zorder=3)
    l1, l2 = ln[ln.line == 1], ln[ln.line == 2]
    ax.plot(l1.x, l1.fit, color=BLUE, lw=2.6, zorder=4); ax.plot(l2.x, l2.fit, color=ORANGE, lw=2.6, ls=(0, (4, 1.5)), zorder=4)
    if turn is not None: ax.axvline(turn, color=DARK, ls=":", lw=1.2, zorder=2)
    p2 = sq.test_p2; ptxt = "p < .001" if p2 < .001 else (f"p = {p2:.3f}" if p2 < .01 else f"p = {p2:.2f}").replace("0.", ".")
    s2 = sq.test_slope2; stxt = f"{s2:+.2f}".replace("-", "\u2212") if abs(s2) < 10 else f"{s2:+.0f}"
    ax.set_title(title, fontsize=11.5, pad=20)
    ax.text(0, 1.03, f"above {sq.test_xc:.2f}: {stxt}, {ptxt}", transform=ax.transAxes, fontsize=8.8, color=DARK, va="bottom")
    ax.margins(x=0.03); ax.tick_params(labelsize=10)
    ax.yaxis.set_major_locator(MaxNLocator(5, steps=[1, 2, 5, 10])); ax.xaxis.set_major_locator(MaxNLocator(5, steps=[1, 2, 5, 10]))
for a in axs[:, 0]: a.set_ylabel("Performance", fontsize=12)
for a in list(axs[-1, :2]) + [axs[1, 2]]: a.set_xlabel("Safety score", fontsize=12)
leg = axs.flat[-1]; leg.axis("off")
handles = [Line2D([], [], marker="o", ls="none", color=GREY, ms=4, label="One person, team\nor store-year"),
           Line2D([], [], marker="s", ls="none", color=DARK, ms=4.5, label="Average in a band,\nwith margin of error"),
           Line2D([], [], color=BLUE, lw=2.6, label="Line below the break"),
           Line2D([], [], color=ORANGE, lw=2.6, ls=(0, (4, 1.5)), label="Line above the break"),
           Line2D([], [], color=DARK, ls=":", lw=1.2, label="Paper's turning point")]
leg.legend(handles=handles, loc="center left", bbox_to_anchor=(-0.28, 0.5), frameon=False, handlelength=1.8, fontsize=10, labelspacing=0.7)
fig.suptitle("Performance against psychological safety in the authors' data,\nwith the two lines of the two-lines test",
             x=0.125, ha="left", y=1.02, fontsize=13)
save(fig, "fig13_two_lines_authors_data.png")

# Figure 14: Study 1 in three panels (performance itself, the paper's slope chart, how many people)
def stata_lowess(x, y, bw=0.8):
    o = np.argsort(x, kind="stable"); x, y = np.asarray(x, float)[o], np.asarray(y, float)[o]; n = len(x); k = int(np.floor((n * bw - .5) / 2)); out = np.empty(n)
    for i in range(n):
        lo, hi = max(0, i - k), min(n, i + k + 1); dx = x[lo:hi] - x[i]; yy = y[lo:hi]; dl = 1.0001 * np.max(np.abs(dx))
        w = (1 - (np.abs(dx) / dl) ** 3) ** 3 if dl > 0 else np.ones(len(dx))
        s0, s1, s2, t0, t1 = w.sum(), w @ dx, w @ (dx * dx), w @ yy, w @ (dx * yy); det = s0 * s2 - s1 * s1
        out[i] = (s2 * t0 - s1 * t1) / det if det > 1e-15 else t0 / s0
    g = pd.Series(out).groupby(x).mean()   # one value per safety score, ties averaged
    return g.index.values, g.values
st, y, turn = "S1", "performance", 4.75
pts = pd.read_csv(f"{RES}/q1/krls_points_{st}_{y}.csv"); sp = pd.read_csv(f"{RES}/q1/spline_curve_{st}_{y}.csv")
bm = bins[(bins.study == st) & (bins.outcome == y)]; w = bm.n.values
shift = np.sum(w * bm["mean"].values) / w.sum() - np.sum(w * np.interp(bm.x_mean.values, sp.x, sp.fit)) / w.sum()
fig, axs = plt.subplots(3, 1, figsize=(5.2, 8.0), sharex=True, gridspec_kw={"height_ratios": [1.1, 1.1, 0.55], "hspace": 0.34})
a, b, c = axs
a.fill_between(sp.x, sp.lo95 + shift, sp.hi95 + shift, color=BLUE, alpha=0.15, lw=0)
a.plot(sp.x, sp.fit + shift, color=BLUE, lw=2.6)
a.errorbar(bm.x_mean, bm["mean"], yerr=[bm["mean"] - bm.lo95, bm.hi95 - bm["mean"]], fmt="s", ms=4.5, color=DARK,
           ecolor=GREY, elinewidth=1.0, capsize=0)
a.set_ylabel("Performance"); a.yaxis.set_major_locator(MaxNLocator(5)); a.set_title("Performance itself", fontsize=12)
b.vlines(pts.x, pts.lo, pts.hi, color=GREY, alpha=0.22, lw=0.8)
b.plot(pts.x, pts.effect, "o", ms=2.8, color=GREY, alpha=0.8, mec="none")
sx, sy = stata_lowess(pts.x.values, pts.effect.values)
b.plot(sx, sy, color=BLUE, lw=2.6, ls=(0, (5, 1.5)))
b.axhline(0, color=DARK, lw=1)
b.set_ylabel("Slope"); b.yaxis.set_major_locator(MaxNLocator(5)); b.set_title("The paper's slope chart", fontsize=12)
lo, hi = pts.x.min(), pts.x.max()
c.hist(pts.x, bins=np.arange(np.floor(lo * 10) / 10, hi + 0.1001, 0.1), color=GREY, edgecolor="white", lw=0.3)
c.yaxis.set_major_locator(MaxNLocator(3, integer=True)); c.set_ylabel("People"); c.set_xlabel("Safety score")
c.set_title("How many people at each score", fontsize=12)
for ax in axs: ax.axvline(turn, color=DARK, ls=":", lw=1.2); ax.margins(x=0.03)
handles = [Patch(color=BLUE, alpha=0.4, label="Smooth curve, with margin of error"),
           Line2D([], [], marker="s", ls="none", color=DARK, ms=4.5, label="Average in a band, with margin of error"),
           Line2D([], [], marker="o", ls="none", color=GREY, ms=4, label="One person's slope, with margin of error"),
           Line2D([], [], color=BLUE, lw=2.6, ls=(0, (5, 1.5)), label="Smoothed line through the slopes, as in the paper"),
           Line2D([], [], color=DARK, ls=":", lw=1.2, label="Paper's turning point (4.75)")]
fig.legend(handles=handles, loc="upper left", bbox_to_anchor=(0.06, 0.035), ncol=1, handlelength=1.8, frameon=False, fontsize=10.5)
fig.suptitle("Study 1 in the authors' data", x=0.125, ha="left", y=0.94, fontsize=13)
save(fig, "fig14_study1_three_panels.png")
print("drawn:", ", ".join(FIGS))
