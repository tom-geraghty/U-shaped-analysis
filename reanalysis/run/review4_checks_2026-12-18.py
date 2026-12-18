"""Two exploratory checks prompted by an outside review of the narrative article, 18 December 2026.
Not in the registration or its update. Written and run in one step.

1. Study 4's squared-term model (the paper's Table 7, Model 2: unit performance on safety, safety squared,
   accountability and unit tenure, with organisation fixed effects, conventional OLS errors). Where is its peak, how many
   units sit beyond it, how big is the predicted drop to the top of the scale, and is the slope at the top negative?
2. Study 3: mean performance above the paper's stated turning point (3.70) and in the band just below it (3.575 to 3.70).

Run: python3 reanalysis/run/review4_checks_2026-12-18.py <folder holding the authors' deposited .dta files>
Needs numpy, pandas, scipy. Writes reanalysis/results/review4/.
"""
import sys
from pathlib import Path
import numpy as np, pandas as pd
from scipy import stats
D = Path(sys.argv[1]); OUT = Path(__file__).resolve().parents[1] / "results" / "review4"; OUT.mkdir(exist_ok=True)

d = pd.read_stata(D / "DatafileStudy4_paper.dta", convert_categoricals=False)
ps = d.PsychoSafety.values.astype(float); y = d.Unit_Performance.values.astype(float)
X = np.column_stack([np.ones(len(d)), ps, ps ** 2, d.Accountability.values.astype(float), d.NumofYearsTotal.values.astype(float)]
                    + [(d.Org == g).values.astype(float) for g in sorted(d.Org.unique())[1:]])
b = np.linalg.lstsq(X, y, rcond=None)[0]; r = y - X @ b; n, k = X.shape
V = (r @ r / (n - k)) * np.linalg.inv(X.T @ X); se = np.sqrt(np.diag(V)); p = lambda t: 2 * stats.t.sf(abs(t), n - k)
peak = -b[1] / (2 * b[2]); mx = ps.max(); c = np.zeros(k); c[1] = 1; c[2] = 2 * mx; sl = c @ b; ssl = np.sqrt(c @ V @ c)
s4 = pd.DataFrame([dict(n=n, b_safety=b[1], se_safety=se[1], b_safety_squared=b[2], se_safety_squared=se[2], p_safety_squared=p(b[2] / se[2]),
                        b_accountability=b[3], peak=peak, max_score=mx, units_above_peak=int((ps > peak).sum()),
                        predicted_drop_peak_to_max=-(b[1] * (mx - peak) + b[2] * (mx ** 2 - peak ** 2)), slope_at_max=sl, se_slope_at_max=ssl, p_slope_at_max=p(sl / ssl))])
s4.to_csv(OUT / "s4_squared_term_model.csv", index=False); print(s4.round(4).T.to_string())

t = pd.read_stata(D / "DatafileStudy3_paper.dta", convert_categoricals=False); x = t.PsychoSafety.astype(float); yy = t.Unit_Performance.astype(float)
rows = [dict(band=lab, n=int(m.sum()), mean_performance=yy[m].mean()) for lab, m in [("3.575 to 3.70", (x >= 3.575) & (x <= 3.70)), ("above 3.70", x > 3.70)]]
s3 = pd.DataFrame(rows); s3.to_csv(OUT / "s3_top_bands.csv", index=False); print(s3.round(3).to_string(index=False))
