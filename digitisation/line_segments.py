"""Where each digitised line sits above and below zero, and what each stretch adds up to.

published_falls.py reports only the fall at the top and bottom of each line. This reports every stretch between
zero crossings: the change in the outcome over it (the plotted slope added up, trapezium rule) and the share of
visible dots in it. Written on 5 December 2026 for Fig. 7b (Study 5, productivity), whose line is below zero through
the middle of the range and above zero towards the top.

Dots hidden behind other dots are not counted, so the shares are of visible points, not of observations.
Needs only numpy. Run: python3 digitisation/line_segments.py
"""
import os
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
d = np.load(os.path.join(here, "digitised_all.npy"), allow_pickle=True).item()
for name, v in d.items():
    xs, ys = np.asarray(v["lx"], float), np.asarray(v["ly"], float)
    o = np.argsort(xs); xs, ys = xs[o], ys[o]
    dots = np.asarray(v["dx"], float)
    s = np.sign(ys)
    for i in range(1, len(s)):          # a point exactly on zero takes the sign before it
        if s[i] == 0:
            s[i] = s[i - 1]
    cross = [xs[i] - ys[i] * (xs[i + 1] - xs[i]) / (ys[i + 1] - ys[i])
             for i in range(len(xs) - 1) if s[i] * s[i + 1] < 0]
    edges = [xs[0]] + cross + [xs[-1]]
    print(f"{name}: {len(dots)} visible dots; line crosses zero at {', '.join(f'{c:.2f}' for c in cross) or 'no point'}")
    for a, b in zip(edges[:-1], edges[1:]):
        m = (xs >= a) & (xs <= b)
        if m.sum() < 2:
            continue
        change = float(np.sum((ys[m][1:] + ys[m][:-1]) / 2 * np.diff(xs[m])))
        n = int(((dots >= a) & (dots < b)).sum())
        print(f"  {a:.2f} to {b:.2f}: {'above' if change > 0 else 'below'} zero, change {change:+.3f}, "
              f"{n} dots ({100 * n / len(dots):.0f}%)")
