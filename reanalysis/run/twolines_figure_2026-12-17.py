"""Performance against psychological safety, with the two lines of the two-lines test, for every outcome.
17 December 2026.

Run after run/twolines_data_2026-12-17.R:
    python3 reanalysis/run/twolines_figure_2026-12-17.py <observations.csv written by that script>
Writes reanalysis/results/figures/twolines_over_data.png.

Grey dots: every observation in the authors' deposited files (Study 2 ratings are whole numbers, so their dots are
jittered up and down by up to 0.15). Black squares: mean outcome in bins of safety, with 95% intervals. Lines:
Simonsohn's two-lines test WITHOUT covariates (the registered "no covariates" sensitivity run, plan 4.6), so the lines
describe the raw points drawn; blue below the breakpoint, orange above it, with the slope above and its p-value
(errors clustered by unit; wild cluster bootstrap below 50 clusters) under each title. Dotted line: the paper's stated
turning point. The runs as planned, with the paper's controls and fixed effects, give the same verdict in every panel.
Study 5 without covariates pools stores and years; see results/s5_year for the within-store and year-effects models.
(The committed PNG was drawn by the same code in a Claude Science cell with its style helpers; plain matplotlib
settings stand in for them here.)
"""
import sys
from pathlib import Path
import numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

HERE = Path(__file__).resolve().parent
RES = HERE.parent / "results"
obs = pd.read_csv(sys.argv[1])
lines = pd.read_csv(RES / "twolines_data" / "twolines_nocov_lines.csv")
q = pd.read_csv(RES / "q1" / "q1_two_lines_fall_sensitivity.csv"); q = q[q.run == "no covariates"]
bins = pd.read_csv(RES / "q1" / "q1_binned_means.csv")
plt.rcParams.update({"font.size": 8, "axes.titlesize": 8, "xtick.labelsize": 7, "ytick.labelsize": 7, "axes.spines.top": False,
                     "axes.spines.right": False, "savefig.dpi": 400, "savefig.bbox": "tight", "axes.titlelocation": "left"})
jobs = [("S1", "performance", "Study 1: in-role performance", 4.75, "paper"), ("S1u", "performance", "Study 1: corrected file", 4.75, "updated"),
        ("S2", "inrole", "Study 2: nurses' in-role", 6.3, "paper"), ("S2", "service", "Study 2: nurses' service", None, "paper"),
        ("S3", "performance", "Study 3: in-role performance", 3.7, "paper"), ("S4", "performance", "Study 4: unit performance", None, "paper"),
        ("S5", "service", "Study 5: store service", 4.09, "paper"), ("S5", "productivity", "Study 5: store productivity", None, "paper")]
BLUE, ORANGE, PT = "#1F5A96", "#B85C14", "#9A9A9A"
rng = np.random.default_rng(20261217)
fig, axs = plt.subplots(3, 3, figsize=(7.2, 7.0), gridspec_kw={"hspace": 0.75, "wspace": 0.38})
for ax, (st, y, title, turn, file), L in zip(axs.flat, jobs, "abcdefgh"):
    o = obs[(obs.study == st) & (obs.outcome == y)]; ln = lines[(lines.study == st) & (lines.outcome == y)]
    sq = q[(q.study == st.rstrip("u")) & (q.outcome == y) & (q.file == file)].iloc[0]
    bm = bins[(bins.study == st) & (bins.outcome == y)]
    yy = o.y.values + (rng.uniform(-0.15, 0.15, len(o)) if st == "S2" else 0)
    ax.plot(o.safety, yy, "o", ms=1.8, color=PT, alpha=0.45 if len(o) > 300 else 0.7, mec="none", zorder=1)
    ax.errorbar(bm.x_mean, bm["mean"], yerr=[bm["mean"] - bm.lo95, bm.hi95 - bm["mean"]], fmt="s", ms=2.8, color="black",
                ecolor="black", elinewidth=0.6, capsize=0, zorder=3)
    l1, l2 = ln[ln.line == 1], ln[ln.line == 2]
    ax.plot(l1.x, l1.fit, color=BLUE, lw=1.8, zorder=4); ax.plot(l2.x, l2.fit, color=ORANGE, lw=1.8, ls=(0, (4, 1.5)), zorder=4)
    if turn is not None: ax.axvline(turn, color="black", ls=":", lw=0.9, zorder=2)
    p2 = sq.test_p2; ptxt = "p < .001" if p2 < .001 else (f"p = {p2:.3f}" if p2 < .01 else f"p = {p2:.2f}").replace("0.", ".")
    s2 = sq.test_slope2; stxt = f"{s2:+.2f}".replace("-", "\u2212") if abs(s2) < 10 else f"{s2:+.0f}"
    ax.set_title(f"{title}\nabove {sq.test_xc:.2f}: {stxt}, {ptxt}")
    ax.margins(x=0.03)
    ax.text(-0.22, 1.2, L, transform=ax.transAxes, fontsize=9, fontweight="bold", va="bottom")
    ax.set_xlabel("Psychological safety"); ax.set_ylabel("Performance")
leg = axs.flat[-1]; leg.axis("off")
handles = [Line2D([], [], marker="o", ls="none", color=PT, ms=3, label="Each observation"),
           Line2D([], [], marker="s", ls="none", color="black", ms=3, label="Binned mean, 95% CI"),
           Line2D([], [], color=BLUE, lw=1.8, label="Line below breakpoint"),
           Line2D([], [], color=ORANGE, lw=1.8, ls=(0, (4, 1.5)), label="Line above breakpoint"),
           Line2D([], [], color="black", ls=":", lw=0.9, label="Paper's turning point")]
leg.legend(handles=handles, loc="center left", frameon=False, handlelength=2)
(RES / "figures").mkdir(parents=True, exist_ok=True)
fig.savefig(RES / "figures" / "twolines_over_data.png")
