"""Three checks that use only what Eldor, Hodor and Cappelli (2023) print. No data are needed or used.

1. Percentiles: the paper states the percentile of several safety scores. Compare each with what a normal
   distribution with the published mean and SD would give, to see how the real scores are spread.
2. Stars: every coefficient with its standard error and significance stars, checked for consistency.
3. Simple slopes: each simple-slopes table gives the slope of performance on safety at three safety levels
   (mean - 1 SD, mean, mean + 1 SD) with standard errors. The slope is a straight line in safety and its
   variance is a quadratic in safety, so three points fix both. That gives the slope's z-ratio at any
   safety level, and so where (if anywhere) it can be told apart from zero.

Written 5 December 2026. Numbers typed from the published PDF (pages and tables as marked).
Run: python3 published-record/squeeze.py   (needs numpy and scipy; part 1b needs digitisation/digitised_all.npy)
"""
import csv
import os
import numpy as np
from scipy import stats

here = os.path.dirname(os.path.abspath(__file__))
out = os.environ.get("SQUEEZE_OUT", here)

# ---------------------------------------------------------------- 1. percentiles
print("1. STATED PERCENTILES AGAINST A NORMAL DISTRIBUTION WITH THE PUBLISHED MEAN AND SD")
P = [  # study, mean, sd, score, stated percentile, page
    ("Study 1", 3.335, 0.751, 4.00, 80, 6), ("Study 1", 3.335, 0.751, 4.75, 97.5, 6),
    ("Study 2", 4.020, 1.306, 5.00, 80, 7), ("Study 2", 4.020, 1.306, 5.50, 86, 7), ("Study 2", 4.020, 1.306, 6.30, 97, 7),
    ("Study 4", 5.286, 0.824, 5.56, 56, 11),
    ("Study 5", 3.390, 0.425, 2.40, 3, 14), ("Study 5", 3.390, 0.425, 2.70, 7, 14), ("Study 5", 3.390, 0.425, 3.02, 20, 14),
    ("Study 5", 3.390, 0.425, 3.16, 26, 14), ("Study 5", 3.390, 0.425, 3.44, 52, 14), ("Study 5", 3.390, 0.425, 3.64, 72, 14),
    ("Study 5", 3.390, 0.425, 4.02, 96, 14), ("Study 5", 3.390, 0.425, 4.09, 97, 14),
]
rows = []
for s, m, sd, x, pct, pg in P:
    npct = 100 * stats.norm.cdf((x - m) / sd)
    rows.append((s, x, pct, round(npct, 1), round(pct - npct, 1), pg))
    print(f"  {s}: score {x:.2f} stated {pct:>5}th, normal gives {npct:5.1f}th, difference {pct - npct:+5.1f}  (p. {pg})")
with open(os.path.join(out, "percentiles.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["study", "score", "stated_percentile", "normal_percentile", "difference", "page"]); w.writerows(rows)

# Study 5: the eight stated points as an empirical distribution
s5 = [(x, p) for s, m, sd, x, p, pg in P if s == "Study 5"]
xs, ps = np.array([a for a, b in s5]), np.array([b for a, b in s5]) / 100
def share_between(lo, hi):
    return float(np.interp(hi, xs, ps) - np.interp(lo, xs, ps))
print("  Study 5, from the stated percentiles (straight lines between them):")
print(f"    share of store-years between 3.16 and 3.61 (productivity line below zero): {100 * share_between(3.16, 3.61):.0f}%")
print(f"    share at or below 3.84 (upper end of the range where low accountability is predicted higher for service): "
      f"{100 * float(np.interp(3.84, xs, ps)):.0f}%  (2.09, the lower end, is below the lowest stated point, the 3rd percentile at 2.40)")
print(f"    normal approximation for 2.09 to 3.84: {100 * (stats.norm.cdf((3.84 - 3.39) / .425) - stats.norm.cdf((2.09 - 3.39) / .425)):.0f}%")
z = stats.norm.ppf(ps); slope, icpt = np.polyfit(z, xs, 1)
print(f"    a normal curve fitted to the eight stated points has mean {icpt:.3f} and SD {slope:.3f} (published: 3.390, 0.425)")

# 1b. Study 3: the only stated percentile is 3.34 = 47th; no mean or SD is published
print("  Study 3: stated 3.34 = 47th percentile (p. 9); no mean or SD is published.")
try:
    d = np.load(os.path.join(here, "..", "digitisation", "digitised_all.npy"), allow_pickle=True).item()
    dx = np.asarray(d["Fig 3 (Study 3, in-role)"]["dx"], float)
    print(f"    visible dots in Fig. 3: {len(dx)} of 365; mean {dx.mean():.3f}, SD {dx.std(ddof=1):.3f}, "
          f"min {dx.min():.2f}, max {dx.max():.2f}, median {np.median(dx):.3f}")
    print(f"    share of visible dots below 3.34: {100 * (dx < 3.34).mean():.0f}%  (the paper says 47% of the sample)")
    print(f"    share of visible dots above 3.70: {100 * (dx > 3.70).mean():.0f}%")
    print("    hidden dots are not counted, and they are most likely where scores are densest, so these understate the middle.")
except Exception as e:
    print("    (digitised dots not available:", e, ")")

# ---------------------------------------------------------------- 2. stars
print("\n2. COEFFICIENTS, STANDARD ERRORS AND STARS  (** p < .05, * p < .10, as the tables define them)")
# table, model, term, b, se, stars, N, df_low (a deliberately low residual df, to give the stars the benefit of the doubt)
C = []
def add(table, n, dflow, items):
    for model, term, b, se, st in items:
        C.append((table, model, term, b, se, st, n, dflow))
add("A1", 474, 450, [(1, "PS", .225, .0474, 2), (1, "tenure", .000471, .00593, 0), (1, "const", 2.943, .169, 2),
                     (2, "PS", -.824, .302, 2), (2, "PS2", .166, .0464, 2), (2, "tenure", .00103, .00586, 0), (2, "const", 4.558, .482, 2)])
add("A2 service", 301, 235, [(1, "PS", .0734, .0614, 0), (1, "tenure", -.00208, .00413, 0), (1, "const", 2.276, .274, 2),
                             (2, "PS", -.597, .281, 2), (2, "PS2", .0858, .0349, 2), (2, "tenure", -.00168, .00408, 0), (2, "const", 3.428, .551, 2)])
add("A2 in-role", 284, 220, [(3, "PS", .179, .0674, 2), (3, "tenure", .0000502, .00478, 0), (3, "const", 2.220, .298, 2),
                             (4, "PS", -.212, .329, 0), (4, "PS2", .0491, .0400, 0), (4, "tenure", .000505, .00478, 0), (4, "const", 2.913, .640, 2)])
add("4", 365, 250, [(1, "PS", -.910, 1.135, 0), (1, "PS2", .161, .173, 0), (1, "tenure", -.0221, .0124, 1), (1, "const", 5.687, 1.861, 2),
                    (2, "PS", -.803, .915, 0), (2, "PS2", .129, .142, 0), (2, "CA", .244, .0634, 2), (2, "tenure", -.0244, .0123, 1), (2, "const", 4.651, 1.565, 2),
                    (3, "PS", 16.16, 5.391, 2), (3, "PS2", -2.563, .841, 2), (3, "CA", 6.199, 1.807, 2), (3, "PSxCA", -3.814, 1.142, 2),
                    (3, "PS2xCA", .605, .178, 2), (3, "tenure", -.0242, .0118, 2), (3, "const", -21.83, 8.551, 2)])
add("5 slopes", 365, 250, [("lowCA", "PS low", .048, .092, 0), ("lowCA", "PS mean", -.133, .101, 0), ("lowCA", "PS high", -.314, .187, 1),
                           ("highCA", "PS low", -.036, .061, 0), ("highCA", "PS mean", .155, .069, 2), ("highCA", "PS high", .346, .109, 2)])
add("7", 82, 70, [(1, "PS", 1.777, .498, 2), (1, "PS2", -.133, .0499, 2), (1, "tenure", .0132, .0118, 0), (1, "const", -.639, 1.282, 0),
                  (2, "PS", 1.780, .502, 2), (2, "PS2", -.133, .0502, 2), (2, "CA", .0226, .0889, 0), (2, "tenure", .0131, .0119, 0), (2, "const", -.730, 1.338, 0),
                  (3, "PS", 13.73, 3.232, 2), (3, "PS2", -1.143, .297, 2), (3, "CA", 8.508, 2.103, 2), (3, "PSxCA", -2.978, .784, 2),
                  (3, "PS2xCA", .252, .0712, 2), (3, "tenure", .00305, .0108, 0), (3, "const", -34.73, 8.604, 2)])
add("8 slopes", 82, 70, [("lowCA", "PS low", 1.384, .189, 2), ("lowCA", "PS mean", .714, .122, 2), ("lowCA", "PS high", .045, .211, 0),
                         ("highCA", "PS low", .07, .143, 0), ("highCA", "PS mean", .147, .089, 1), ("highCA", "PS high", .224, .129, 1)])
add("10 service", 800, 560, [(1, "PS", -.639, .346, 1), (1, "PS2", .0685, .0541, 0), (1, "seniority", .177, .0153, 2), (1, "const", 8.119, .622, 2),
                             (2, "PS", -.632, .346, 1), (2, "PS2", .0937, .0546, 1), (2, "CA", -.241, .0468, 2), (2, "seniority", .156, .0158, 2), (2, "const", 9.185, .661, 2),
                             (3, "PS", 10.39, 5.542, 1), (3, "PS2", -1.771, .834, 2), (3, "CA", 3.234, 2.196, 0), (3, "PSxCA", -2.390, 1.283, 1),
                             (3, "PS2xCA", .403, .190, 2), (3, "seniority", .153, .0156, 2), (3, "const", -6.730, 9.341, 0)])
add("10 productivity", 800, 560, [(4, "PS", -13.23, 25.19, 0), (4, "PS2", 1.567, 4.027, 0), (4, "seniority", 10.69, 1.342, 2), (4, "const", 400.0, 45.36, 2),
                                  (5, "PS", -13.47, 25.26, 0), (5, "PS2", .727, 4.040, 0), (5, "CA", 8.033, 3.519, 2), (5, "seniority", 11.42, 1.457, 2), (5, "const", 364.4, 48.45, 2),
                                  (6, "PS", 703.2, 344.4, 2), (6, "PS2", -116.0, 54.54, 2), (6, "CA", 252.4, 133.4, 1), (6, "PSxCA", -159.8, 81.25, 1),
                                  (6, "PS2xCA", 25.84, 12.58, 2), (6, "seniority", 11.24, 1.449, 2), (6, "const", -720.5, 554.9, 0)])
add("11 service slopes", 800, 560, [("lowCA", "PS low", -.12, .056, 2), ("lowCA", "PS mean", -.212, .101, 2), ("lowCA", "PS high", -.305, .177, 1),
                                    ("highCA", "PS low", -.121, .184, 0), ("highCA", "PS mean", .066, .091, 0), ("highCA", "PS high", .254, .101, 2)])
add("11 productivity slopes", 800, 560, [("lowCA", "PS low", -11.620, 4.352, 2), ("lowCA", "PS mean", -19.553, 8.118, 2), ("lowCA", "PS high", -27.486, 13.339, 2),
                                         ("highCA", "PS low", -17.002, 11.336, 0), ("highCA", "PS mean", -6.970, 5.783, 0), ("highCA", "PS high", 3.060, 9.441, 0)])
add("A3", 82, 70, [(1, "strength", -.504, .159, 2), (1, "tenure", .0119, .0142, 0), (1, "const", 5.478, .226, 2),
                   (2, "strength", -.151, .177, 0), (2, "PS", 1.856, .508, 2), (2, "PS2", -.146, .0523, 2), (2, "tenure", .0163, .0123, 0), (2, "const", -.571, 1.286, 0),
                   (3, "strength", -5.229, 1.859, 2), (3, "PS", -1.396, 1.218, 0), (3, "PS2", .141, .112, 0), (3, "PSxS", 1.792, .739, 2),
                   (3, "PS2xS", -.149, .0744, 2), (3, "tenure", .0125, .0119, 0), (3, "const", 8.391, 3.291, 2)])
add("A4 slopes", 82, 70, [("lowS", "PS low", .116, .181, 0), ("lowS", "PS mean", .213, .113, 1), ("lowS", "PS high", .310, .182, 1),
                          ("highS", "PS low", .524, .101, 2), ("highS", "PS mean", .404, .159, 2), ("highS", "PS high", .283, .270, 0)])
def level(p):
    return 2 if p < .05 else 1 if p < .10 else 0
recs, clear, border = [], [], []
for table, model, term, b, se, st, n, dfl in C:
    t = b / se
    p_norm = 2 * stats.norm.sf(abs(t)); p_t = 2 * stats.t.sf(abs(t), dfl)
    ln, lt = level(p_norm), level(p_t)
    verdict = "consistent" if st in (ln, lt) else "MISMATCH"
    if verdict == "consistent" and ln != lt: verdict = "borderline"
    recs.append((table, model, term, b, se, st, round(t, 2), round(p_norm, 4), round(p_t, 4), verdict))
    if verdict == "MISMATCH": clear.append(recs[-1])
    if verdict == "borderline": border.append(recs[-1])
with open(os.path.join(out, "coefficient_star_check.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["table", "model", "term", "b", "se", "stars_printed", "t", "p_normal", "p_t_lowdf", "verdict"]); w.writerows(recs)
print(f"  {len(recs)} coefficients checked across {len(set(r[0] for r in recs))} tables.")
print(f"  clear mismatches between stars and b/SE: {len(clear)}")
for r in clear: print("    ", r)
print(f"  borderline (the star depends on the degrees of freedom): {len(border)}")
for r in border: print("    ", r)
star2 = sum(1 for r in recs if r[5] == 2 and r[2] not in ("const",)); star1 = sum(1 for r in recs if r[5] == 1)
print(f"  printed with one star (p < .10 only): {star1}; with two stars, constants aside: {star2}")

# ---------------------------------------------------------------- 3. simple slopes
print("\n3. WHERE EACH SIMPLE SLOPE CAN BE TOLD APART FROM ZERO")
print("   u = safety in SDs from its mean. z = slope / SE. |z| > 1.96 is p < .05; |z| > 1.645 is p < .10.")
S = [  # label, mean, sd, lowest and highest plotted or possible safety score, slopes(3), ses(3)
    ("Study 3, low accountability", None, None, None, None, (.048, -.133, -.314), (.092, .101, .187)),
    ("Study 3, high accountability", None, None, None, None, (-.036, .155, .346), (.061, .069, .109)),
    ("Study 4, low accountability", 5.286, .824, 2.5, 7.0, (1.384, .714, .045), (.189, .122, .211)),
    ("Study 4, high accountability", 5.286, .824, 2.5, 7.0, (.07, .147, .224), (.143, .089, .129)),
    ("Study 5 service, low accountability", 3.390, .425, 1.88, 4.40, (-.12, -.212, -.305), (.056, .101, .177)),
    ("Study 5 service, high accountability", 3.390, .425, 1.88, 4.40, (-.121, .066, .254), (.184, .091, .101)),
    ("Study 5 productivity, low accountability", 3.390, .425, 1.88, 4.40, (-11.620, -19.553, -27.486), (4.352, 8.118, 13.339)),
    ("Study 5 productivity, high accountability", 3.390, .425, 1.88, 4.40, (-17.002, -6.970, 3.060), (11.336, 5.783, 9.441)),
]
grid = np.round(np.arange(-6, 6.0001, .01), 2)
srow = []
for label, m, sd, lo, hi, sl, se in S:
    s_m1, s0, s1 = sl; v_m1, v0, v1 = [e ** 2 for e in se]
    lin_gap = (s1 - s0) - (s0 - s_m1)               # zero if the three slopes lie on a line, as they must
    a, b = s0, (s1 - s_m1) / 2
    Cq, Bq = (v1 + v_m1) / 2 - v0, (v1 - v_m1) / 2
    V = v0 + Bq * grid + Cq * grid ** 2
    ok = V > 0
    zz = np.where(ok, (a + b * grid) / np.sqrt(np.where(ok, V, 1)), np.nan)
    def spans(mask):
        idx = np.where(mask)[0]
        if len(idx) == 0: return "nowhere"
        parts, start, prev = [], idx[0], idx[0]
        for i in idx[1:]:
            if i != prev + 1: parts.append((grid[start], grid[prev])); start = i
            prev = i
        parts.append((grid[start], grid[prev]))
        def fmt(u0, u1):
            t = f"u {u0:+.2f} to {u1:+.2f}"
            if m is not None: t += f" (safety {m + sd * u0:.2f} to {m + sd * u1:.2f})"
            return t
        return "; ".join(fmt(*p) for p in parts)
    zero = -a / b if b != 0 else np.nan
    zlim = b / np.sqrt(Cq) if Cq > 0 else np.nan     # z as u grows without limit
    print(f"  {label}")
    print(f"    slopes on a line? gap {lin_gap:+.4f}.  z at -1, 0, +1 SD: {s_m1 / se[0]:+.2f}, {s0 / se[1]:+.2f}, {s1 / se[2]:+.2f}")
    print(f"    slope is zero at u = {zero:+.2f}" + (f" (safety {m + sd * zero:.2f}; plotted range {lo} to {hi})" if m is not None else ""))
    print(f"    z approaches {zlim:+.2f} as safety rises without limit, and {-zlim:+.2f} as it falls")
    print(f"    negative at p < .05: {spans(zz < -1.96)}")
    print(f"    negative at p < .10: {spans(zz < -1.645)}")
    print(f"    positive at p < .05: {spans(zz > 1.96)}")
    srow.append((label, round(zero, 2), round(float(zlim), 2), spans(zz < -1.96), spans(zz < -1.645), spans(zz > 1.96)))
    # how much could rounding of the printed SEs matter for the limit?
    lims = []
    for d1 in (-.0005, .0005):
        for d2 in (-.0005, .0005):
            for d3 in (-.0005, .0005):
                c = ((se[2] + d3) ** 2 + (se[0] + d1) ** 2) / 2 - (se[1] + d2) ** 2
                if c > 0: lims.append(b / np.sqrt(c))
    print(f"    (allowing for rounding of the printed SEs, the limit lies between {min(lims):+.2f} and {max(lims):+.2f})")
with open(os.path.join(out, "simple_slope_regions.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["slope", "zero_at_u", "z_limit_high_safety", "negative_p05", "negative_p10", "positive_p05"]); w.writerows(srow)
