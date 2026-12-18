"""Narrative figures redrawn with Stata's lowess, plus three new ones (17 December 2026). Run from the repository root
after make_data_stata.R:  python3 newsletter-figures-stata/draw_stata.py
Same look as newsletter-figures/draw.py: blue, orange and grey, solid against dashed and filled against hollow; no
red/green coding. Numbers come from committed results files, named beside each figure."""
import os, numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
OUT = "newsletter-figures-stata"
plt.rcParams.update({"font.size": 12, "axes.titlesize": 13, "axes.labelsize": 13, "xtick.labelsize": 11, "ytick.labelsize": 11,
                     "legend.fontsize": 11, "axes.spines.top": False, "axes.spines.right": False, "axes.titlelocation": "left",
                     "savefig.dpi": 300, "savefig.bbox": "tight", "xtick.direction": "out", "ytick.direction": "out"})
BLUE, ORANGE, GREY, DARK = "#0072B2", "#E69F00", "#8a8a8a", "#222222"; W = 6.5
FIGS = {}
def save(fig, name): fig.savefig(os.path.join(OUT, name)); FIGS[name] = fig

# Figure 5S: the first twelve synthetic datasets, Stata's line (twelve_lines_stata.csv)
tw = pd.read_csv(os.path.join(OUT, "twelve_lines_stata.csv")); tw = tw[tw.smoother == "stata"]
fig, axs = plt.subplots(4, 3, figsize=(W, 7.4), sharex=True, sharey=True, gridspec_kw=dict(hspace=0.22, wspace=0.1)); ndip = 0
for s, a in zip(range(1, 13), axs.ravel()):
    t = tw[tw.seed == s].sort_values("x"); end = float(t.y.iloc[-1]); dip = end < 0; ndip += dip
    a.axhline(0, color=DARK, lw=1, ls="--"); a.plot(t.x, t.y, color=BLUE, lw=2.6, ls="-" if dip else (0, (4, 1.5)))
    a.plot(t.x.iloc[-1], end, "o", ms=7, mfc=BLUE if dip else "white", mec=BLUE, mew=1.8, clip_on=False)
    a.text(0.05, 0.93, "dip" if dip else "no dip", transform=a.transAxes, va="top", fontweight="bold" if dip else "normal", color=DARK)
    a.set_xticks([1, 3, 5]); a.set_xlim(0.9, 5.1)
for a in axs[-1]: a.set_xlabel("Safety score")
for a in axs[:, 0]: a.set_ylabel("Slope")
fig.suptitle(f"Twelve synthetic datasets, none with a dip in it.\nWith the paper's smoothing step, the chart draws a dip in {ndip} of the 12.", x=0.125, ha="left", y=0.965, fontsize=13)
save(fig, "fig5_twelve_datasets_stata.png")

# Figure 6S: how often (simulation/results/stata_summary_stages1_2.csv: 167 and 168 of 200;
# known-answer/results-stata/summary.txt at n = 474: 58.5% and 74.0%; hybrid-test/results-stata/summary.txt: 151 of 200).
rows = [("Synthetic survey data\n474 people", 83.5, "not run on this set"), ("Family heights\n474 children", 58.5, "0 in 200"),
        ("Diamond prices\n474 diamonds", 74.0, "0 in 200"), ("Real team safety scores,\nsynthetic performance (161 teams)", 75.5, "1 in 200")]
fig, ax = plt.subplots(figsize=(W, 4.9)); yy = [5.3, 4.2, 3.1, 2.0]
ax.barh(yy, [r_[1] for r_ in rows], height=0.72, color=BLUE)
ax.barh([0.45], [84.0], height=0.72, color="white", edgecolor=BLUE, hatch="///", lw=1.2)
for yv, r_ in zip(yy, rows):
    ax.text(r_[1] + 1.5, yv, f"{r_[1]:g}%", va="center", color=DARK, fontweight="bold"); ax.text(101, yv, r_[2], va="center", ha="left", color=DARK)
ax.text(85.5, 0.45, "84%", va="center", color=DARK, fontweight="bold")
ax.text(101, 6.15, "Standard test\nfinds a rise and fall", va="center", ha="left", color=DARK, fontweight="bold")
ax.text(1.5, 6.15, "Chart draws a dip (share of 200 samples)", va="center", ha="left", color=DARK, fontweight="bold")
ax.text(1.5, 1.18, "For comparison, synthetic data with a real dip built in:", va="center", ha="left", color=DARK)
ax.set_yticks(yy + [0.45]); ax.set_yticklabels([r_[0] for r_ in rows] + ["Synthetic survey data\n474 people"])
ax.set_xlim(0, 100); ax.set_ylim(-0.1, 6.6); ax.set_xticks([0, 25, 50, 75, 100]); ax.set_xticklabels(["0", "25%", "50%", "75%", "100%"]); ax.tick_params(axis="y", length=0)
ax.set_title("How often the chart drew a dip that is not there\n(with the paper's smoothing step)", pad=10)
save(fig, "fig6_how_often_stata.png")

# Figure E-S: two family-height samples of 474 (galton_474_curves_stata.csv)
g = pd.read_csv(os.path.join(OUT, "galton_474_curves_stata.csv"))
fig, axs = plt.subplots(1, 2, figsize=(W, 3.4), sharey=True, gridspec_kw=dict(wspace=0.08))
for a, (w, lab) in zip(axs, [("typical", "A typical sample"), ("worst", "The worst sample")]):
    dd = g[(g["sample"] == w) & (g.kind == "dot")]; ll = g[(g["sample"] == w) & (g.kind == "line")].sort_values("x")
    a.scatter(dd.x, dd.v, s=8, color=GREY, alpha=0.5, linewidths=0); a.plot(ll.x, ll.v, color=BLUE, lw=2.6); a.axhline(0, color=DARK, lw=1, ls="--")
    a.set_title(lab, fontsize=12)
axs[0].set_ylabel("Slope: change in child's height\nper inch of parents' height"); fig.supxlabel("Parents' average height (inches)", y=-0.04, fontsize=13)
fig.suptitle("Family heights, 474 children: the chart draws a dip at the top", x=0.125, ha="left", y=1.04, fontsize=13)
save(fig, "fig_family_heights_stata.png")

# Figure 9: the smoothing step (simulation/results/stata_summary_stages1_2.csv; R: 129 and 157 of 200)
fig, ax = plt.subplots(figsize=(W, 3.3))
labs = ["No dip in the data", "A real dip in the data"]; r_v = [64.5, 78.5]; s_v = [83.5, 84.0]; y0 = np.array([1.0, 0.0])
ax.barh(y0 + 0.19, r_v, height=0.36, color="white", edgecolor=BLUE, hatch="///", lw=1.2, label="Our first runs (R's smoothing step)")
ax.barh(y0 - 0.19, s_v, height=0.36, color=BLUE, label="The paper's smoothing step (Stata)")
for yv, v in zip(y0 + 0.19, r_v): ax.text(v + 1.5, yv, f"{v:g}%", va="center", color=DARK)
for yv, v in zip(y0 - 0.19, s_v): ax.text(v + 1.5, yv, f"{v:g}%", va="center", color=DARK, fontweight="bold")
ax.set_yticks(y0); ax.set_yticklabels(labs); ax.tick_params(axis="y", length=0); ax.set_xlim(0, 100); ax.set_ylim(-0.55, 1.95)
ax.set_xticks([0, 25, 50, 75, 100]); ax.set_xticklabels(["0", "25%", "50%", "75%", "100%"])
ax.legend(loc="upper right", frameon=False, ncol=1, bbox_to_anchor=(1.0, 1.06))
ax.set_title("How often the chart drew a dip, 200 synthetic datasets each", pad=8)
save(fig, "fig9_smoothing_step.png")

# Figure 10: whole-curve comparison (whole-curve/results-stata/summary.txt: closest 75 of 1,500 split 71, 1, 3)
fig, ax = plt.subplots(figsize=(W, 2.9)); cats = ["Straight-line rise", "Rise, then flat", "Real dip at the top"]; v = [71, 1, 3]
yb = [2, 1, 0]; ax.barh(yb, v, height=0.6, color=[BLUE, GREY, ORANGE])
for yv, c in zip(yb, v): ax.text(c + 1, yv, f"{c} of 75", va="center", color=DARK, fontweight="bold")
ax.set_yticks(yb); ax.set_yticklabels(cats); ax.tick_params(axis="y", length=0); ax.set_xlim(0, 80); ax.set_xlabel("Number of the 75 closest charts")
ax.set_title("Which kind of data drew charts most like the paper's?\n(75 closest of 1,500, 500 of each kind)", pad=8)
save(fig, "fig10_whole_curve.png")

# Figure 11: the shops, year by year (reanalysis/results/review3/s5_yearly_means.csv)
ym = pd.read_csv("reanalysis/results/review3/s5_yearly_means.csv"); yrs = 2000 + ym.year.astype(int)
fig, axs = plt.subplots(1, 2, figsize=(W, 3.0), gridspec_kw=dict(wspace=0.35))
for a, col, lab, fmt in [(axs[0], "safety", "Psychological safety (1 to 5)", "{:.2f}"), (axs[1], "service", "Secret-shopper service (1 to 10)", "{:.2f}")]:
    a.plot(yrs, ym[col], "-o", color=BLUE, lw=2.2, ms=6)
    vals = list(ym[col])
    for i, (x_, y_) in enumerate(zip(yrs, vals)):
        low = (i > 0 and y_ < vals[i - 1]) or (i == 0 and y_ < vals[1])   # a point lower than its neighbour gets its label below
        a.annotate(fmt.format(y_), (x_, y_), textcoords="offset points", xytext=(0, -16 if low else 9), ha="center", fontsize=10, color=DARK)
    a.set_xticks(list(yrs)); a.set_title(lab, fontsize=12); a.margins(x=0.15, y=0.3)
fig.suptitle("The shops, year by year: in 2016 safety fell and service rose", x=0.125, ha="left", y=1.06, fontsize=13)
save(fig, "fig11_shops_by_year.png")
print("drawn:", ", ".join(FIGS), "| dips in twelve:", ndip)
