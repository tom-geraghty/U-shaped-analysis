"""Which smoother drew the published lines? 17 December 2026. Written and run in one step (not committed first),
prompted by the independent follow-up audit (external/independent-followup-2026-12-17), which proposed that the
published lines use Stata's lowess rule.

For each published KRLS figure with a digitised line (digitisation/digitised_all.npy), compare the digitised line with
two smooths of our pointwise slopes at the matched setting (results/q1/krls_points_*.csv): R's lowess as used in our
runs (results/q1/krls_line_*.csv), and Stata's documented rule (lowess, bwidth .8: a centred subset of N x bwidth
observations by rank, truncated at the ends; tricube weights on distance; local linear; no robustness iterations).
Both are evaluated at the digitised line's x positions. Errors are scaled by the published line's range.
Run: python3 reanalysis/run/lowess_check_2026-12-17.py   (needs numpy and pandas)
"""
from pathlib import Path
import numpy as np, pandas as pd

ROOT = Path(__file__).resolve().parents[2]
R = ROOT / "reanalysis" / "results" / "q1"
dig = np.load(ROOT / "digitisation" / "digitised_all.npy", allow_pickle=True).item()

def stata_lowess(x, y, bw=0.8):
    o = np.argsort(x, kind="stable"); x, y = x[o], y[o]; n = len(x); k = int(np.floor((n * bw - .5) / 2)); out = np.empty(n)
    for i in range(n):
        lo, hi = max(0, i - k), min(n, i + k + 1); dx = x[lo:hi] - x[i]; yy = y[lo:hi]; dl = 1.0001 * np.max(np.abs(dx))
        w = (1 - (np.abs(dx) / dl) ** 3) ** 3 if dl > 0 else np.ones(len(dx))
        s0, s1, s2, t0, t1 = w.sum(), w @ dx, w @ (dx * dx), w @ yy, w @ (dx * yy); det = s0 * s2 - s1 * s1
        out[i] = (s2 * t0 - s1 * t1) / det if det > 1e-15 else t0 / s0
    return x, out

figs = {"Fig 1 (Study 1, in-role)": "S1_performance", "Fig 2a (Study 2, service)": "S2_service", "Fig 2b (Study 2, in-role)": "S2_inrole",
        "Fig 3 (Study 3, in-role)": "S3_performance", "Fig 7a (Study 5, service)": "S5_service", "Fig 7b (Study 5, productivity)": "S5_productivity"}
rows = []
for f, k in figs.items():
    lx, ly = np.asarray(dig[f]["lx"], float), np.asarray(dig[f]["ly"], float); o = np.argsort(lx); lx, ly = lx[o], ly[o]
    pts = pd.read_csv(R / f"krls_points_{k}.csv"); rl = pd.read_csv(R / f"krls_line_{k}.csv").sort_values("x")
    sx, sy = stata_lowess(pts.x.values, pts.effect.values)
    m = (lx >= pts.x.min()) & (lx <= pts.x.max())
    r_at = np.interp(lx[m], rl.x.values, rl.y.values); s_at = np.interp(lx[m], sx, sy); scale = np.ptp(ly)
    rows.append(dict(figure=f.split(" (")[0], published_end=ly[-1], R_end=rl.y.values[-1], Stata_end=sy[-1],
                     R_rmse=np.sqrt(np.mean((r_at - ly[m]) ** 2)) / scale, Stata_rmse=np.sqrt(np.mean((s_at - ly[m]) ** 2)) / scale,
                     R_maxerr=np.max(np.abs(r_at - ly[m])) / scale, Stata_maxerr=np.max(np.abs(s_at - ly[m])) / scale))
t = pd.DataFrame(rows); print(t.round(3).to_string())
t.to_csv(ROOT / "reanalysis" / "results" / "lowess_check" / "lowess_vs_published_lines.csv", index=False)
