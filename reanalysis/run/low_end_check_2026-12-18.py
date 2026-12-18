"""How much of the data sits under each end of the paper's line where it is below zero? 18 December 2026.
Exploratory: not in the registration or its update. Written and run in one step (not committed first).

The paper reads a fall in performance where the smoothed line through the pointwise slopes drops below zero at the
top of the safety scale. The same line is below zero at the bottom of the scale in Study 1, which the paper does not
discuss. This script counts, for every KRLS figure we reproduced, how many observations sit under each stretch of the
line that is below zero, and how low the line goes there.

Input: results/q1/krls_points_*.csv (our pointwise slopes on the authors' data at the matched setting).
Line: Stata's documented lowess rule, bwidth .8, as in run/lowess_check_2026-12-17.py (it reproduces the published
lines; see results/lowess_check/NOTES.md).
The two-lines results quoted beside these counts in results/low_end/NOTES.md are the registered runs in
results/q1/q1_two_lines_fall_sensitivity.csv; the script copies the first-segment columns for convenience.
Run: python3 reanalysis/run/low_end_check_2026-12-18.py   (needs numpy and pandas)
"""
from pathlib import Path
import numpy as np, pandas as pd

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "reanalysis" / "results"
OUT = RES / "low_end"; OUT.mkdir(exist_ok=True)


def stata_lowess(x, y, bw=0.8):
    o = np.argsort(x, kind="stable"); x, y = x[o], y[o]; n = len(x); k = int(np.floor((n * bw - .5) / 2)); out = np.empty(n)
    for i in range(n):
        lo, hi = max(0, i - k), min(n, i + k + 1); dx = x[lo:hi] - x[i]; yy = y[lo:hi]; dl = 1.0001 * np.max(np.abs(dx))
        w = (1 - (np.abs(dx) / dl) ** 3) ** 3 if dl > 0 else np.ones(len(dx))
        s0, s1, s2, t0, t1 = w.sum(), w @ dx, w @ (dx * dx), w @ yy, w @ (dx * yy); det = s0 * s2 - s1 * s1
        out[i] = (s2 * t0 - s1 * t1) / det if det > 1e-15 else t0 / s0
    return x, out


rows = []
for f in sorted((RES / "q1").glob("krls_points_*.csv")):
    key = f.stem.replace("krls_points_", ""); p = pd.read_csv(f)
    x, line = stata_lowess(p.x.values, p.effect.values)
    neg = line < 0; n = len(x)
    # the stretch below zero that touches the bottom of the scale, and the one that touches the top
    i = 0
    while i < n and neg[i]: i += 1
    j = n
    while j > 0 and neg[j - 1]: j -= 1
    if i == n: j = n  # line below zero throughout: count it once, as the low end
    rows.append(dict(
        figure=key, n=n, x_min=x[0], x_max=x[-1],
        low_n_below_zero=i, low_up_to_x=x[i - 1] if i else np.nan, low_line_min=line[:i].min() if i else np.nan,
        low_slopes_ci_excl_zero=int((p.sort_values("x", kind="stable").hi.values[:i] < 0).sum()) if i else 0,
        top_n_below_zero=n - j, top_from_x=x[j] if j < n else np.nan, top_line_min=line[j:].min() if j < n else np.nan,
        top_slopes_ci_excl_zero=int((p.sort_values("x", kind="stable").hi.values[j:] < 0).sum()) if j < n else 0,
        n_below_zero_anywhere=int(neg.sum())))
t = pd.DataFrame(rows)
t.to_csv(OUT / "line_below_zero_by_end.csv", index=False)
print(t.round(3).to_string(index=False))

q = pd.read_csv(RES / "q1" / "q1_two_lines_fall_sensitivity.csv")
q["n_at_or_below_break"] = q.n - q.test_n_above
c = ["file", "study", "outcome", "run", "n", "test_xc", "n_at_or_below_break", "test_slope1", "test_p1", "test_slope2",
     "test_p2", "test_p_method"]
q[c].to_csv(OUT / "two_lines_first_segment.csv", index=False)
print(q[q.study.isin(["S1"])][c].round(4).to_string(index=False))
