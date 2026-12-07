"""Draws the eight newsletter visuals. Run from the repository root, after make_data.R:
    python3 newsletter-figures/draw.py [output folder]
The PNGs committed here were drawn on 6 December 2026 with this drawing code plus a house style helper,
so a fresh run can differ from them in small matters of styling (fonts, tick marks). The data do not differ.
No red/green colour coding: blue, orange and grey, with solid against dashed and filled against hollow."""
import sys, os
import numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = sys.argv[1] if len(sys.argv) > 1 else "newsletter-figures"
plt.rcParams.update({"font.size": 12, "axes.titlesize": 13, "axes.labelsize": 13, "xtick.labelsize": 11, "ytick.labelsize": 11,
                     "legend.fontsize": 11, "axes.spines.top": False, "axes.spines.right": False, "axes.titlelocation": "left",
                     "savefig.dpi": 400, "savefig.bbox": "tight", "xtick.direction": "out", "ytick.direction": "out"})
BLUE, ORANGE, GREY, DARK = "#0072B2", "#E69F00", "#8a8a8a", "#222222"
REP, NL = "report-2026-12-04/", "newsletter-figures/"
raw = pd.read_csv(REP + "raw_points.csv"); dots = pd.read_csv(REP + "krls_dots.csv"); line = pd.read_csv(REP + "krls_line.csv")
cur = pd.read_csv(NL + "curve81.csv"); twelve = pd.read_csv(NL + "twelve_lines.csv")
W = 6.5
save = lambda fig, name: (fig.savefig(os.path.join(OUT, name)), plt.close(fig))

# ---------- Figure 1: the synthetic data (the middle one of 25, chosen by the rule in report-2026-12-04/make_data.R)
rng = np.random.default_rng(1)
fig, ax = plt.subplots(figsize=(W, 4.2))
ax.scatter(raw.safety + rng.uniform(-0.05, 0.05, len(raw)), raw.performance, s=12, color=GREY, alpha=0.45, linewidths=0)
ax.plot(cur.safety, cur.straight, color=ORANGE, lw=3)
ax.annotate("straight-line fit", xy=(1.9, np.interp(1.9, cur.safety, cur.straight)), xytext=(1.05, 4.85), color=DARK, arrowprops=dict(arrowstyle="-", color=DARK, lw=0.8), va="center")
ax.set_xlabel("Psychological safety score (1 to 5)"); ax.set_ylabel("Performance rating (1 to 5)")
ax.set_xlim(0.85, 5.15); ax.set_ylim(0.9, 5.25); ax.set_xticks([1, 2, 3, 4, 5])
ax.set_title("Synthetic data: 474 people, a steady rise, no dip")
save(fig, "fig1_synthetic_data.png")

# ---------- Figure 2: how KRLS builds a curve. A toy example, an illustration and not a result.
# 18 invented people; performance = 2.6 + 0.35 x safety + noise. The toy is draw 6 of twelve random draws,
# picked because it shows the bending clearly. Kernel width 1 (the default for one predictor); weights solve
# (K + penalty x I) c = y on standardised scores; penalty by smallest leave-one-out error.
n = 18; r = np.random.default_rng(6)
x = np.clip(np.round(r.normal(3.4, 0.75, n), 1), 1.2, 4.9); x.sort()
y = 2.6 + 0.35 * x + r.normal(0, 0.25, n)
xs, ys = (x - x.mean()) / x.std(ddof=1), (y - y.mean()) / y.std(ddof=1)
K = np.exp(-(xs[:, None] - xs[None, :]) ** 2 / 1.0)
def loo(l):
    G = np.linalg.inv(K + l * np.eye(n)); c = G @ ys; return np.sum((c / np.diag(G)) ** 2)
lams = np.exp(np.linspace(np.log(1e-3), np.log(50), 500)); lam = lams[np.argmin([loo(l) for l in lams])]
c = np.linalg.solve(K + lam * np.eye(n), ys)
g = np.linspace(1, 5, 300); gs = (g - x.mean()) / x.std(ddof=1)
Kg = np.exp(-(gs[:, None] - xs[None, :]) ** 2); bumps = Kg * c[None, :] * y.std(ddof=1); fit = y.mean() + bumps.sum(1)
print("toy: penalty", round(float(lam), 2), "| fit at 1:", round(fit[0], 2), "(true 2.95) | fit at 5:", round(fit[-1], 2), "(true 4.35)")
fig, axs = plt.subplots(3, 1, figsize=(W, 8.6), sharex=True, gridspec_kw=dict(height_ratios=[0.9, 0.9, 1.5], hspace=0.36))
a = axs[0]
for j in range(n): a.plot(g, Kg[:, j], color=GREY, lw=1.1)
a.plot(x, np.zeros_like(x), "o", color=DARK, ms=5, clip_on=False)
a.set_ylim(0, 1.12); a.set_yticks([]); a.set_title("1. Put the same bell-shaped bump on every person")
a = axs[1]
for j in range(n): a.plot(g, bumps[:, j], color=GREY, lw=1.1)
a.axhline(0, color=DARK, lw=0.8); a.set_yticks([]); a.set_title("2. Give each bump a weight: up or down, large or small")
a = axs[2]
a.axhline(y.mean(), color=DARK, lw=1, ls=":")
a.plot(g, 2.6 + 0.35 * g, color=ORANGE, lw=2.5, ls="--"); a.plot(g, fit, color=BLUE, lw=3); a.plot(x, y, "o", color=DARK, ms=5)
a.text(1.75, y.mean() + 0.03, "average", color=DARK, va="bottom", ha="left")
a.text(1.02, 2.72, "true line", color=DARK, va="bottom")
a.text(3.0, 4.78, "fitted curve: the bumps added up", color=BLUE, va="center", ha="center")
a.annotate("", xy=(3.55, np.interp(3.55, g, fit) + 0.03), xytext=(3.3, 4.68), arrowprops=dict(arrowstyle="-", color=BLUE, lw=0.8))
a.annotate("few people:\npulled up", xy=(1.15, np.interp(1.15, g, fit) + 0.03), xytext=(1.02, 4.3), color=DARK, va="center", ha="left", arrowprops=dict(arrowstyle="-", color=DARK, lw=0.8))
a.annotate("few people:\npulled down", xy=(4.92, np.interp(4.92, g, fit) - 0.03), xytext=(4.98, 3.15), color=DARK, va="center", ha="right", arrowprops=dict(arrowstyle="-", color=DARK, lw=0.8))
a.set_ylim(2.6, 4.95); a.set_ylabel("Performance"); a.set_xlabel("Psychological safety score (1 to 5)"); a.set_xticks([1, 2, 3, 4, 5]); a.set_xlim(0.95, 5.05)
a.set_title("3. Add them up to get the fitted curve")
save(fig, "fig2_how_krls_works.png")

# ---------- Figure 3: the curve KRLS fits to the Figure 1 data (KRLS 1.7.1, safety and tenure, width 2, exact, penalty by leave-one-out)
fig, axs = plt.subplots(2, 1, figsize=(W, 5.6), sharex=True, gridspec_kw=dict(height_ratios=[3, 1], hspace=0.12))
a = axs[0]
a.axhline(raw.performance.mean(), color=DARK, lw=1, ls=":")
a.plot(cur.safety, cur.straight, color=ORANGE, lw=2.5, ls="--"); a.plot(cur.safety, cur.krls, color=BLUE, lw=3)
a.text(4.98, raw.performance.mean() - 0.03, "average", ha="right", va="top", color=DARK)
a.text(1.3, 3.0, "straight-line fit to the same data", color=DARK, va="top")
a.annotate("curve fitted by the method", xy=(4.2, np.interp(4.2, cur.safety, cur.krls) + 0.02), xytext=(3.2, 4.2), color=BLUE, va="center", ha="center", arrowprops=dict(arrowstyle="-", color=BLUE, lw=0.8))
a.set_ylabel("Performance rating"); a.set_ylim(2.9, 4.3); a.set_title("The fitted curve bends back towards the average")
b = axs[1]
edges = np.arange(1, 5.01, 0.25); cnt, _ = np.histogram(raw.safety, bins=edges); top = edges[:-1] >= 4.75
b.bar(edges[:-1][~top], cnt[~top], width=0.25, align="edge", color=GREY, edgecolor="white", lw=0.6)
b.bar(edges[:-1][top], cnt[top], width=0.25, align="edge", color=DARK, edgecolor="white", lw=0.6)
ntop = int((raw.safety > 4.75).sum())
b.annotate(f"{ntop} people\nabove 4.75", xy=(4.875, cnt[-1]), xytext=(4.55, 62), ha="center", va="center", color=DARK, arrowprops=dict(arrowstyle="-", color=DARK, lw=0.8))
b.set_ylabel("People"); b.set_xlabel("Psychological safety score (1 to 5)"); b.set_xticks([1, 2, 3, 4, 5]); b.set_xlim(0.95, 5.05)
save(fig, "fig3_curve_bends_back.png")

# ---------- Figure 4: the slope chart (pointwise effects for safety; lowess, span 0.8)
fig, ax = plt.subplots(figsize=(W, 4.4))
ax.axhline(0, color=DARK, lw=1.2, ls="--")
ax.scatter(dots.x + rng.uniform(-0.03, 0.03, len(dots)), dots.effect, s=12, color=GREY, alpha=0.45, linewidths=0)
ln = line.drop_duplicates("x").sort_values("x"); ax.plot(ln.x, ln.y, color=BLUE, lw=3)
cross = float(np.interp(0, ln.y[ln.x > 3.7].values[::-1], ln.x[ln.x > 3.7].values[::-1]))
ax.annotate(f"line drops below zero at {cross:.2f}:\nread as 'performance falls'", xy=(cross, 0), xytext=(3.55, -0.2), ha="center", va="top", color=BLUE, arrowprops=dict(arrowstyle="-", color=BLUE, lw=0.8))
ax.text(0.97, 0.47, "each dot: one person's slope\ndashed line: zero", va="top", color=DARK)
ax.set_xlabel("Psychological safety score (1 to 5)"); ax.set_ylabel("Slope: change in performance\nper extra point of safety")
ax.set_xticks([1, 2, 3, 4, 5]); ax.set_xlim(0.9, 5.1); ax.set_ylim(-0.36, 0.5)
ax.set_title("The paper's kind of chart, on data with no dip")
save(fig, "fig4_slope_chart.png")

# ---------- Figure 5: the first twelve synthetic datasets (seeds 1 to 12, no selection)
fig, axs = plt.subplots(4, 3, figsize=(W, 7.4), sharex=True, sharey=True, gridspec_kw=dict(hspace=0.22, wspace=0.1))
ndip = 0
for s, a in zip(range(1, 13), axs.ravel()):
    t = twelve[twelve.seed == s].sort_values("x"); end = float(t.y.iloc[-1]); dip = end < 0; ndip += dip
    a.axhline(0, color=DARK, lw=1, ls="--")
    a.plot(t.x, t.y, color=BLUE, lw=2.6, ls="-" if dip else (0, (4, 1.5)))
    a.plot(t.x.iloc[-1], end, "o", ms=7, mfc=BLUE if dip else "white", mec=BLUE, mew=1.8, clip_on=False)
    a.text(0.05, 0.93, "dip" if dip else "no dip", transform=a.transAxes, va="top", fontweight="bold" if dip else "normal", color=DARK)
    a.set_xticks([1, 3, 5]); a.set_xlim(0.9, 5.1)
for a in axs[-1]: a.set_xlabel("Safety score")
for a in axs[:, 0]: a.set_ylabel("Slope")
fig.suptitle(f"Twelve synthetic datasets, none with a dip in it.\nThe chart draws a dip in {ndip} of the 12.", x=0.125, ha="left", y=0.965, fontsize=13)
save(fig, "fig5_twelve_datasets.png")

# ---------- Figure 6: how often. Sources: simulation/ (129 and 157 of 200), known-answer/results/summary.txt (n = 474 rows),
# hybrid-test/results/summary.txt (106 of 200; two-lines 1 of 200).
rows = [("Synthetic survey data\n474 people", 64.5, "not run on this set"), ("Family heights\n474 children", 48.5, "0 in 200"),
        ("Diamond prices\n474 diamonds", 39.0, "0 in 200"), ("Real team safety scores\n161 teams", 53.0, "1 in 200")]
fig, ax = plt.subplots(figsize=(W, 4.9)); yy = [5.3, 4.2, 3.1, 2.0]
ax.barh(yy, [r_[1] for r_ in rows], height=0.72, color=BLUE)
ax.barh([0.45], [78.5], height=0.72, color="white", edgecolor=BLUE, hatch="///", lw=1.2)
for yv, r_ in zip(yy, rows):
    ax.text(r_[1] + 1.5, yv, f"{r_[1]:g}%", va="center", color=DARK, fontweight="bold"); ax.text(101, yv, r_[2], va="center", ha="left", color=DARK)
ax.text(80, 0.45, "78.5%", va="center", color=DARK, fontweight="bold")
ax.text(101, 6.15, "Standard test\nfinds a rise and fall", va="center", ha="left", color=DARK, fontweight="bold")
ax.text(1.5, 6.15, "Chart draws a dip (share of 200 samples)", va="center", ha="left", color=DARK, fontweight="bold")
ax.text(1.5, 1.18, "For comparison, synthetic data with a real dip built in:", va="center", ha="left", color=DARK)
ax.set_yticks(yy + [0.45]); ax.set_yticklabels([r_[0] for r_ in rows] + ["Synthetic survey data\n474 people"])
ax.set_xlim(0, 100); ax.set_ylim(-0.1, 6.6); ax.set_xticks([0, 25, 50, 75, 100]); ax.set_xticklabels(["0", "25%", "50%", "75%", "100%"]); ax.tick_params(axis="y", length=0)
ax.set_title("How often the chart drew a dip that is not there", pad=10)
save(fig, "fig6_how_often.png")

# ---------- Figure 7: a dip or no dip, both fit. Counts from figure1-search/results/stageA/summary.txt.
fig, ax = plt.subplots(figsize=(W, 3.9))
def grid(y0, total, fits):
    for i in range(total):
        ax.plot(0.35 + (i % 14) * 0.42, y0 - (i // 14) * 0.42, "o", ms=13, mfc=BLUE if i < fits else "white", mec=BLUE, mew=1.8)
ax.text(0.14, 4.05, "28 kinds of data with a real dip at the top: 21 fit", va="center", color=DARK, fontweight="bold"); grid(3.55, 28, 21)
ax.text(0.14, 2.25, "18 kinds of data with no dip: 15 fit", va="center", color=DARK, fontweight="bold"); grid(1.75, 18, 15)
ax.plot(0.35, 0.5, "o", ms=13, mfc=BLUE, mec=BLUE, mew=1.8); ax.text(0.62, 0.5, "fits: could have produced the paper's chart", va="center", color=DARK)
ax.plot(0.35, 0.05, "o", ms=13, mfc="white", mec=BLUE, mew=1.8); ax.text(0.62, 0.05, "ruled out", va="center", color=DARK)
ax.set_xlim(0, 6.3); ax.set_ylim(-0.25, 4.45); ax.axis("off")
ax.set_title("A dip or no dip: the paper's chart fits both")
save(fig, "fig7_both_fit.png")
# ---------- Figure 8: how to read the slope chart (added 7 December 2026)
# Top: the curve KRLS fits (curve81.csv). Bottom: its steepness, taken directly from that curve (numerical derivative),
# which is what the paper's kind of chart plots. The paper's charts smooth one slope per person instead, so on these data
# their line crosses zero a little later (4.84, Figure 4) than the curve's own highest point (4.55).
xs, ys = cur.safety.values, cur.krls.values
sl = np.gradient(ys, xs); peak_x = xs[np.argmax(ys)]; steep_x = xs[np.argmax(sl)]
WB = dict(fc="white", ec="none", pad=1.5); ARW = dict(arrowstyle="-", color=DARK, lw=0.8)
fig, axs = plt.subplots(2, 1, figsize=(6.4, 7.4), sharex=True, gridspec_kw=dict(height_ratios=[1, 1.2], hspace=0.38))
a, b = axs
for v in (steep_x, peak_x):
    for ax in axs:
        ax.axvline(v, color=GREY, lw=0.9, ls=(0, (2, 3)), zorder=0)
a.axhline(raw.performance.mean(), color=DARK, lw=1, ls=":"); a.plot(xs, ys, color=BLUE, lw=3)
a.text(1.05, raw.performance.mean() + 0.03, "average performance", color=DARK, va="bottom", ha="left")
a.plot([peak_x], [ys.max()], "o", color=BLUE, ms=7)
a.annotate("highest point", xy=(peak_x, ys.max()), xytext=(4.62, 4.2), color=DARK, ha="center", va="bottom", bbox=WB, arrowprops=ARW)
a.annotate("still rising\nhere", xy=(4.15, np.interp(4.15, xs, ys)), xytext=(3.2, 4.07), color=DARK, ha="center", va="center", bbox=WB, arrowprops=ARW)
a.set_ylabel("Estimated performance"); a.set_ylim(3.3, 4.35)
a.set_title("1. The curve the method fits (the paper never shows it)")
b.axhspan(-0.46, 0, color="#eeeeee", zorder=-1); b.axhline(0, color=DARK, lw=1.6); b.plot(xs, sl, color=BLUE, lw=3)
b.text(1.05, 0.24, "above zero:\nperformance rising", color=DARK, va="center")
b.text(1.05, -0.33, "below zero:\nperformance falling", color=DARK, va="center")
b.text(2.4, -0.04, "zero is here, not\nat the bottom edge", color=DARK, ha="left", va="top")
b.annotate("steepest rise", xy=(steep_x, sl.max()), xytext=(3.4, 0.47), color=DARK, ha="right", va="center", arrowprops=ARW)
b.annotate("downhill, but above zero:\nstill rising, more slowly", xy=(4.3, np.interp(4.3, xs, sl)), xytext=(5.05, 0.62), color=DARK, ha="right", va="center", bbox=WB, arrowprops=ARW)
b.annotate("only here does it\nmean a fall", xy=(4.85, np.interp(4.85, xs, sl)), xytext=(4.45, -0.35), color=DARK, ha="right", va="center", arrowprops=ARW)
b.set_ylim(-0.46, 0.72); b.set_ylabel("Steepness of the curve above"); b.set_xlabel("Psychological safety score (1 to 5)")
b.set_xticks([1, 2, 3, 4, 5]); b.set_xlim(0.95, 5.05)
b.set_title("2. What the paper's kind of chart plots: how steep it is")
save(fig, "fig8_reading_the_slope_chart.png")
print("drawn 8 figures to", OUT, "| dips in first twelve:", ndip, "| people above 4.75:", ntop, "| crossing:", round(cross, 2), "| curve peak:", peak_x)
