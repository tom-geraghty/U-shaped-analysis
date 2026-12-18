"""Check that the restyled narrative figures plot exactly the same values as the report figures (18 December 2026).

Runs the two report scripts and draw_reanalysis.py without saving anything, collects every plotted value from each
figure (points, lines, error bars, bands, vertical rules and histogram bars), and compares them. Colours, fonts, sizes
and labels are not compared: those are meant to differ.

Run from the repository root:
    python3 newsletter-figures-stata/check_reanalysis_redraw.py <observations.csv>
"""
import sys, runpy, hashlib
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.figure import Figure

def h(arr): return hashlib.sha256(np.round(np.asarray(arr, float), 10).tobytes()).hexdigest()[:16]
def values(fig):
    out = []
    for ax in fig.axes:
        s = set()
        for l in ax.lines:
            xy = np.column_stack([np.asarray(l.get_xdata(), float), np.asarray(l.get_ydata(), float)]) if len(l.get_xdata()) else np.empty((0, 2))
            if len(xy): s.add(("line", len(xy), h(xy)))
        for col in ax.collections:
            for p in col.get_paths(): s.add(("path", len(p.vertices), h(p.vertices)))
        for r in ax.patches: s.add(("bar", 1, h([r.get_x(), r.get_width(), r.get_height()])))
        out.append(s)
    return out

captured = {}
def grab(self, fname, *a, **k): captured[str(fname).split("/")[-1]] = values(self)
Figure.savefig = grab
obs = sys.argv[1]
sys.argv = ["twolines", obs]; runpy.run_path("reanalysis/run/twolines_figure_2026-12-17.py", run_name="__main__")
sys.argv = ["effect"]; runpy.run_path("reanalysis/run/effect_figures_2026-12-17.py", run_name="__main__")
plt.close("all"); plt.rcdefaults()
sys.argv = ["redraw", obs]; runpy.run_path("newsletter-figures-stata/draw_reanalysis.py", run_name="__main__")

ok = True
for old, new in [("twolines_over_data.png", "fig13_two_lines_authors_data.png"), ("effect_S1_performance.png", "fig14_study1_three_panels.png")]:
    A, B = captured[old], captured[new]
    same = len(A) == len(B) and all(a == b for a, b in zip(A, B))
    n = sum(k[1] for s in A for k in s)
    print(f"{old} -> {new}: {len(A)} panels, {sum(len(s) for s in A)} plotted series, {n} values' rows: {'IDENTICAL' if same else 'DIFFERENT'}")
    if not same:
        ok = False
        for i, (a, b) in enumerate(zip(A, B)): print("  panel", i, "only in report:", len(a - b), "only in redraw:", len(b - a))
sys.exit(0 if ok else 1)
