"""Re-run of the second reviewer's calculations of 17 December 2026 (afternoon), from our committed files.
A. Whole-curve comparison (Stata lowess, width 2, seeds 401 and 402): the closest 75 of 1,500 plots by truth, with all
   eleven features, leaving each feature out in turn, and with groups of features (lower tail out; upper tail only).
   Distance as whole-curve/run.R: numeric features |sim - published| / SD over all 1,500; yes/no features 0 or 1;
   crossings 1 if present in only one of the pair, else scaled like numeric; mean over the features used.
B. Fall sizes (fall-size/fallsize_stata_*): AUC of the Stata top-fall size for telling a real fall from a straight line
   and from a flattening rise (ties count half), and the share of datasets with a fall at least as large as the
   published one, using the digitised values to full precision (digitisation/published_falls.py) and the rounded ones.
Run: python3 -I recheck.py <repo root>
"""
import sys, os, glob
import numpy as np, pandas as pd
root = sys.argv[1]
num = ["start", "peak", "peak_x", "end", "fall_top", "fall_bottom", "spread"]; binf = ["neg_bottom", "neg_top"]; cross = ["first_up", "last_down"]
allf = num + binf + cross
# published target, as run.R: feat() on the digitised line
tg = pd.read_csv(os.path.join(root, "whole-curve", "target_fig1.csv"))
def trapz(x, y): return 0.0 if len(x) < 2 else float(np.sum(np.diff(x) * (y[:-1] + y[1:]) / 2))
def feat(lx, ly, dx, dy):
    o = np.argsort(lx, kind="stable"); lx = np.asarray(lx)[o]; ly = np.asarray(ly)[o]; k = ~pd.Series(lx).duplicated().values; lx, ly = lx[k], ly[k]; n = len(lx)
    start, end = ly[0], ly[-1]; nn = np.where(ly >= 0)[0]; fu = ld = np.nan; ft = fb = 0.0
    if start < 0 and len(nn): i = nn.min(); fu = lx[i-1] + (0 - ly[i-1]) * (lx[i] - lx[i-1]) / (ly[i] - ly[i-1]); fb = -trapz(np.r_[lx[:i], fu], np.r_[ly[:i], 0])
    if end < 0 and len(nn): i = nn.max(); ld = lx[i] + (0 - ly[i]) * (lx[i+1] - lx[i]) / (ly[i+1] - ly[i]); ft = -trapz(np.r_[ld, lx[i+1:]], np.r_[0, ly[i+1:]])
    if not len(nn): ft = -trapz(lx, ly); fb = ft
    return dict(start=start, neg_bottom=float(start < 0), first_up=fu, peak=ly.max(), peak_x=lx[np.argmax(ly)], neg_top=float(end < 0),
                last_down=ld, end=end, fall_top=ft, fall_bottom=fb, spread=float(np.std(np.asarray(dy) - np.interp(dx, lx, ly), ddof=1)))
L = tg[tg.kind == "line"]; Dt = tg[tg.kind == "dot"]; T = feat(L.x.values, L.v.values, Dt.x.values, Dt.v.values)
S = pd.concat([pd.read_csv(os.path.join(root, "whole-curve", "results-stata", f)) for f in ("features_seed401.csv", "features_seed402.csv")], ignore_index=True)
def dist(cols):
    parts = []
    for v in cols:
        if v in num: parts.append((S[v] - T[v]).abs() / S[v].std())
        elif v in binf: parts.append((S[v] != T[v]).astype(float))
        else:
            a = S[v].isna(); c = np.isnan(T[v]); sd = S[v].std()
            parts.append(pd.Series(np.where(a != c, 1.0, 0.0 if c else (S[v] - T[v]).abs() / sd), index=S.index).fillna(0.0))
    return pd.concat(parts, axis=1).mean(axis=1)
def top75(cols):
    d = dist(cols); top = S.loc[d.nsmallest(75).index, "truth"].value_counts()
    return [int(top.get(t, 0)) for t in ("straight line", "rises then flat above the mean", "real fall (peak at 4.75)")]
rows = [("all 11 features", top75(allf))] + [(f"without {v}", top75([f for f in allf if f != v])) for v in allf]
rows += [("lower tail out (start, neg_bottom, first_up, fall_bottom)", top75([f for f in allf if f not in ("start", "neg_bottom", "first_up", "fall_bottom")])),
         ("upper tail only (end, neg_top, last_down, fall_top)", top75(["end", "neg_top", "last_down", "fall_top"]))]
A = pd.DataFrame([(r, *c) for r, c in rows], columns=["features", "straight line", "rises then flat", "real fall"])
print("A. Whole-curve comparison, closest 75 of 1,500 (Stata lowess, width 2)\n"); print(A.to_string(index=False))
lo = A.iloc[1:12]["straight line"]; print(f"\nleaving one feature out: straight line {lo.min()} to {lo.max()} of 75")
A.to_csv("whole_curve_feature_sensitivity.csv", index=False)
# B
d = np.load(os.path.join(root, "digitisation", "digitised_all.npy"), allow_pickle=True).item()   # our own digitisation file
f5 = np.load(os.path.join(root, "digitisation", "fig5_digitised.npz")); d["Fig 5"] = {"lx": f5["lx"], "ly": f5["ly"]}
def pub_top(name):
    xs, ys = np.asarray(d[name]["lx"], float), np.asarray(d[name]["ly"], float); o = np.argsort(xs); xs, ys = xs[o], ys[o]
    F = np.r_[0, np.cumsum((ys[1:] + ys[:-1]) / 2 * np.diff(xs))]; return F.max() - F[-1]
keys = {"S1": "Fig 1", "S2": "Fig 2b", "S3": "Fig 3", "S4": "Fig 5", "S5": "Fig 7a"}
names = {k: next(n for n in d if n.startswith(v)) for k, v in keys.items()}
rounded = {"S1": .018, "S2": .080, "S3": .025, "S4": .011, "S5": .071}
def auc(pos, neg): p = np.asarray(pos)[:, None]; n = np.asarray(neg)[None, :]; return float((p > n).mean() + .5 * (p == n).mean())
out = []
for st in keys:
    F = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(os.path.join(root, "simulation", "fall-size", f"fallsize_stata_{st}_seed*.csv")))])
    g = {t: F[F.truth == t].s_top.values for t in F.truth.unique()}
    lin, pla, fal = g["straight line"], g["rises then flat above the mean"], g["paper's reading (peaks then falls)"]
    th = pub_top(names[st])
    out.append(dict(study=st, published_top_precise=round(th, 5), published_top_rounded=rounded[st],
        auc_fall_vs_line=round(auc(fal, lin), 3), auc_fall_vs_plateau=round(auc(fal, pla), 3),
        line_ge_precise=100 * np.mean(lin >= th), plateau_ge_precise=100 * np.mean(pla >= th), fall_ge_precise=100 * np.mean(fal >= th),
        line_ge_rounded=100 * np.mean(lin >= rounded[st]), plateau_ge_rounded=100 * np.mean(pla >= rounded[st]), fall_ge_rounded=100 * np.mean(fal >= rounded[st]),
        median_fall_if_any_line=np.median(lin[lin > 0]), median_fall_if_any_plateau=np.median(pla[pla > 0]), median_fall_if_any_fall=np.median(fal[fal > 0])))
B = pd.DataFrame(out); B.to_csv("fallsize_discrimination.csv", index=False)
print("\nB. Fall sizes with Stata lowess: AUC, and share with a fall at least as large as published (%)\n"); print(B.round(4).to_string(index=False))
