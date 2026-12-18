# Illustration: what rating to a quota does to the line (synthetic data, exploratory).
# Performance rises in a straight line with safety. Ratings are then given to a quota:
# the bottom fifth get a 1, the next fifth a 2, and so on up to 5.
# Two strengths of link: as weak as the nursing study's (r = 0.19, its published
# correlation of safety with in-role ratings is 0.187) and a strong one (r = 0.8).
import numpy as np, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fig12_quota_flattening.png")
rng = np.random.default_rng(20261218)
N = 2_000_000
MEAN, SD = 4.02, 1.306          # Study 2's published safety mean and SD (1 to 7 scale)
BLUE, GREY, DARK = "#0072B2", "#8a8a8a", "#222222"

def curve(r):
    z = rng.normal(size=N)
    perf = r * z + np.sqrt(1 - r * r) * rng.normal(size=N)
    cuts = np.quantile(perf, [.2, .4, .6, .8])
    grade = 1 + np.searchsorted(cuts, perf)
    x = MEAN + SD * z
    edges = np.arange(1.0, 7.01, 0.25)
    mid, mg = [], []
    for a, b in zip(edges[:-1], edges[1:]):
        k = (x >= a) & (x < b)
        if k.sum() > 500:
            mid.append(x[k].mean()); mg.append(grade[k].mean())
    mid, mg = np.array(mid), np.array(mg)
    c = (mid > MEAN - 0.5 * SD) & (mid < MEAN + 0.5 * SD)      # slope through the middle
    slope, icpt = np.polyfit(mid[c], mg[c], 1)
    return mid, mg, slope, icpt

# Shows: Rating to a quota: line plots, safety score across, average rating (1 to 5) up, two panels
# (a link as weak as the nursing study's; a strong link), quota'd rating against a straight line.
# Methods:
# 1. Two million synthetic people; safety scores with the nursing study's published mean and spread.
# 2. Performance rises in a straight line with safety, plus noise, at two strengths (r = 0.19, r = 0.8).
# 3. Ratings given to a quota across everyone: a fifth of people in each grade from 1 to 5.
# 4. Solid line: average rating in each quarter-point band of safety.
# 5. Dashed line: a straight line with the slope the solid line has through the middle of the scale.
plt.rcParams.update({"font.size": 9, "axes.spines.top": False, "axes.spines.right": False,
                     "axes.titlelocation": "left", "legend.frameon": False})
fig, axes = plt.subplots(1, 2, figsize=(7.2, 3.1), sharey=True)
res = {}
for ax, r, title in zip(axes, (0.19, 0.8), ("A link as weak as the nursing study's", "A strong link")):
    mid, mg, slope, icpt = curve(r)
    res[r] = (mid, mg, slope, icpt)
    xs = np.array([mid.min(), mid.max()])
    ax.plot(xs, np.clip(icpt + slope * xs, 0.6, 5.4), ls="--", color=GREY, lw=1.4, label="Straight line (no ceiling or floor)")
    ax.plot(mid, mg, color=BLUE, lw=2.2, label="Average rating under a quota")
    ax.set_title(title, fontsize=9)
    ax.set_xlabel("Psychological safety score")
    ax.set_xlim(0.9, 7.1); ax.set_ylim(0.8, 5.2); ax.set_yticks([1, 2, 3, 4, 5])
    ax.tick_params(labelsize=7)
axes[0].set_ylabel("Average rating (1 to 5)")
axes[1].legend(fontsize=8, loc="lower right")
fig.tight_layout()
fig.savefig(OUT, dpi=300)
plt.close(fig)
for r, (mid, mg, slope, icpt) in res.items():
    top = (mg[-1] - mg[-3]) / (mid[-1] - mid[-3])
    print(f"r={r}: slope through middle {slope:.3f} per point; slope over top half-point {top:.3f}; ratio {top/slope:.2f}; "
          f"rating at top band {mg[-1]:.2f} vs straight line {icpt + slope*mid[-1]:.2f}")
print(OUT)
