"""Write the published dot positions to reanalysis/data/published_dots.csv for the step-zero dot check.

Reads digitisation/digitised_all.npy (Figures 1, 2a, 2b, 3, 7a, 7b) and digitisation/fig5_digitised.npz (Figure 5).
Pixel sizes come from the axis calibrations in archive-2026-11-14/code/digitise_all.py and digitisation/digitise_fig5.py.
Run from the repository root: python3 reanalysis/data/export_dots.py
"""
import csv, os
import numpy as np

root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# (x units per pixel, y units per pixel) from each figure's calibration: (xb-xa)/(cb-ca), (yb-ya)/(rb-ra)
cal = {
    "Fig 1 (Study 1, in-role)":       ((5 - 1) / (905 - 108.5), (0 - .6) / (409 - 49)),
    "Fig 2a (Study 2, service)":      ((7 - 1) / (678 - 81), (-.02 - .03) / (417 - 47)),
    "Fig 2b (Study 2, in-role)":      ((7 - 2) / (1387 - 889), (-.2 - .6) / (409 - 29)),
    "Fig 3 (Study 3, in-role)":       ((4 - 2.5) / (905 - 170), (-.2 - .3) / (577 - 39)),
    "Fig 7a (Study 5, service)":      ((4.5 - 2) / (735 - 118), (-.4 - .6) / (449 - 61)),
    "Fig 7b (Study 5, productivity)": ((4.5 - 2) / (1502 - 886), (-100 - 100) / (461 - 58)),
    "Fig 5 (Study 4, solid line)":    ((7 - 2) / (905 - 108), (-.5 - 1) / (578 - 38.5)),
}
study = {"Fig 1": "S1", "Fig 2a": "S2", "Fig 2b": "S2", "Fig 3": "S3", "Fig 5": "S4", "Fig 7a": "S5", "Fig 7b": "S5"}
outcome = {"Fig 1": "performance", "Fig 2a": "service", "Fig 2b": "inrole", "Fig 3": "performance",
           "Fig 5": "performance", "Fig 7a": "service", "Fig 7b": "productivity"}
d = np.load(os.path.join(root, "digitisation", "digitised_all.npy"), allow_pickle=True).item()
f5 = np.load(os.path.join(root, "digitisation", "fig5_digitised.npz"))
d["Fig 5 (Study 4, solid line)"] = {"dx": f5["dx"], "dy": f5["dy"]}
out = os.path.join(root, "reanalysis", "data", "published_dots.csv")
with open(out, "w", newline="") as fh:
    w = csv.writer(fh); w.writerow(["figure", "study", "outcome", "x", "y", "x_per_px", "y_per_px"])
    n = 0
    for name, v in d.items():
        key = name.split(" (")[0]; xpp, ypp = cal[name]
        for x, y in zip(v["dx"], v["dy"]):
            w.writerow([name, study[key], outcome[key], f"{x:.5f}", f"{y:.5f}", f"{abs(xpp):.6f}", f"{abs(ypp):.6f}"]); n += 1
print(f"{n} dots written to {os.path.relpath(out, root)}")
