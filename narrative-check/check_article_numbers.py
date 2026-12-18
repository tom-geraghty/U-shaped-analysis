"""Check the numbers quoted in the narrative article against the results files in this repository.

Each check names a figure the article quotes, the results file it comes from, and how to read it from that file.
The script reads the file, compares, and prints PASS or FAIL. It runs no analysis: it only reads committed results.

Run from the repository root:
    python3 narrative-check/check_article_numbers.py [article.txt]

With an article text file (plain text, not kept in this repository), it also reports:
  - any checked figure whose wording no longer appears in the text (the text was edited, so re-check it);
  - every number in the text that no check here covers (to be checked by hand, or added below).

Figures the article takes from the published paper itself (for example the printed squared terms and ICCs) are not
checked here; they are checked against the paper. Figures with no results file in the repository yet are listed
under UNPINNED at the end.
"""
import re, sys
import pandas as pd

R = "reanalysis/results/"
def csv(p): return pd.read_csv(p)
def txt(p): return open(p, encoding="utf-8").read()
def row(df, **k):
    for c, v in k.items(): df = df[df[c] == v]
    assert len(df) == 1, (k, len(df)); return df.iloc[0]

CHECKS = []   # (label, wording expected in the article, source file, function -> value, expected value, decimals)
def add(label, wording, src, fn, expected, dp=None): CHECKS.append((label, wording, src, fn, expected, dp))

# --- Study 1, the paper's chart on the authors' data
P1 = R + "q1/krls_points_S1_performance.csv"; P1u = R + "q1/krls_points_S1u_performance.csv"
add("Study 1 records", ["474"], P1, lambda: len(csv(P1)), 474)
add("Study 1 records above 4.75", ["9 of the 474", "9 people"], P1, lambda: int((csv(P1).x > 4.75).sum()), 9)
add("Share above 4.75, %", ["1.9%"], P1, lambda: 100 * (csv(P1).x > 4.75).mean(), 1.9, 1)
add("Study 1 corrected file records", ["427"], P1u, lambda: len(csv(P1u)), 427)
add("Records removed as duplicates", ["47 records"], P1u, lambda: len(csv(P1)) - len(csv(P1u)), 47)
add("Above 4.75 in the corrected file", ["in both files"], P1u, lambda: int((csv(P1u).x > 4.75).sum()), 9)

# --- Synthetic data shaped like Study 1
S = "simulation/results/stata_summary_stages1_2.csv"
add("No dip built in: charts with a dip, of 200", ["167"], S, lambda: int(row(csv(S), kind="main", truth="straight line").Stata_line_neg), 167)
add("No dip built in, %", ["83.5%"], S, lambda: row(csv(S), kind="main", truth="straight line").Stata_pct, 83.5, 1)
add("Real dip built in: charts with a dip, of 200", ["168"], S, lambda: int(row(csv(S), kind="matched", truth="paper's reading (performance peaks then falls)").Stata_line_neg), 168)
add("Real dip built in, %", ["84%"], S, lambda: row(csv(S), kind="matched", truth="paper's reading (performance peaks then falls)").Stata_pct, 84.0, 1)
add("First runs (R smoother), no dip, %", ["two times in three"], S, lambda: row(csv(S), kind="main", truth="straight line").R_pct, 64.5, 1)
T12 = "newsletter-figures-stata/twelve_lines_stata.csv"
def twelve():
    t = csv(T12); t = t[t.smoother == "stata"]
    return int(sum(t[t.seed == s].sort_values("x").y.iloc[-1] < 0 for s in range(1, 13)))
add("First twelve datasets: charts with a dip", [], T12, twelve, 10)

# --- Real data with a known direction
KA = "known-answer/results-stata/summary.txt"
def ka():
    out = []
    for ln in txt(KA).splitlines():
        m = re.match(r"^(\d) (Galton|Diamonds).*?\s(\d+)\s+200\s.*\|\s+[\d.]+%\s+[\d.]+\s+\|\s+[\d.]+%\s+([\d.]+)%\s+[\d.]+%\s+\|\s+([\d.]+)%", ln)
        if m: out.append((m.group(2), int(m.group(3)), float(m.group(4)), float(m.group(5))))
    assert len(out) == 8, len(out); return out
add("False-dip range across real datasets, low %", ["44-83.5%", "two samples in five"], KA, lambda: min(r[3] for r in ka()), 44.0, 1)
add("False-dip range across real datasets, high %", ["five in six"], KA, lambda: max(r[3] for r in ka()), 83.5, 1)
add("Family heights at n = 474, %", ["58.5%", "three in five"], KA, lambda: [r[3] for r in ka() if r[0] == "Galton" and r[1] == 474][0], 58.5, 1)
add("Two-lines test finds a rise and fall: samples", ["3 of 1,600"], KA, lambda: round(sum(r[2] * 200 / 100 for r in ka())), 3)
add("Samples tested", ["1,600"], KA, lambda: 200 * len(ka()), 1600)
add("3 of 1,600 as %", ["0.2%"], KA, lambda: 100 * 3 / 1600, 0.2, 1)
HY = "hybrid-test/results-stata/summary.txt"
add("Software teams", ["161 software teams"], HY, lambda: int(re.search(r"Safety scores: (\d+) teams", txt(HY)).group(1)), 161)
add("Software teams, straight-line outcome: charts with a dip, %", ["75.5%", "three times in four"], HY,
    lambda: float(re.search(r"straight line\s+plot.*?Stata plot\s+\d+ of 200 =\s+([\d.]+)%", txt(HY)).group(1)), 75.5, 1)

# --- Could the published chart come from data with or without a dip?
FA = "figure1-search/results-stata/stageA/summary.txt"
m_fa = lambda: re.search(r"Not ruled out: (\d+) of (\d+) recipes without a fall at the top; (\d+) of (\d+) recipes with one", txt(FA)).groups()
add("Kinds of data without a dip that fit the chart", ["17 of the 18"], FA, lambda: " of ".join(m_fa()[:2]), "17 of 18")
add("Kinds of data with a dip that fit the chart", ["25 of the 28"], FA, lambda: " of ".join(m_fa()[2:]), "25 of 28")
add("Kinds of data tried", ["46 kinds"], FA, lambda: int(m_fa()[1]) + int(m_fa()[3]), 46)
add("17 of 18 as %", ["94%"], FA, lambda: 100 * 17 / 18, 94, 0)
add("25 of 28 as %", ["89%"], FA, lambda: 100 * 25 / 28, 89, 0)
SL = "simulation/results/STATA-LOWESS-RESULTS.md"
m_depth = lambda: re.search(r"straight line ([\d.]+)%, rises then flat ([\d.]+)%, real fall ([\d.]+)%", txt(SL)).groups()
add("Charts ending as low as the paper's, no dip, %", ["21.5%"], SL, lambda: float(m_depth()[0]), 21.5, 1)
add("Charts ending as low as the paper's, real dip, %", ["25%"], SL, lambda: float(m_depth()[2]), 25.0, 1)
WC = "whole-curve/results-stata/summary.txt"
def wc():
    t = txt(WC); blk = t[t.index("closest 5% (75 datasets)"):t.index("closest 1%")]
    return [int(x) for x in re.findall(r"^\s+(?:straight line|rises then flat above the mean|real fall \(peak at 4\.75\))\s+(\d+)\s", blk, re.M)]
add("Closest 75 charts: straight line, levelling off, real dip", ["71", "one from the levelling off and three from the real dip"], WC, wc, [71, 1, 3])
add("Charts drawn for the whole-curve comparison", ["1,500", "500"], WC, lambda: int(re.search(r"(\d+) datasets, 500 / 500 / 500", txt(WC)).group(1)), 1500)

# --- The authors' data: reproduction
add("Published values reproduced", ["65 of the 66"], R + "step0/NOTES.md", lambda: re.search(r"(\d+ of \d+) published values match", txt(R + "step0/NOTES.md")).group(1), "65 of 66")
add("Published lines reproduced", ["five of the six lines"], R + "lowess_check/NOTES.md", lambda: bool(re.search(r"For five of the six figures", txt(R + "lowess_check/NOTES.md"))), True)

# --- The authors' data: the direct test
Q = R + "q1/q1_two_lines_fall_sensitivity.csv"
add("Two-lines runs", ["22 versions"], Q, lambda: len(csv(Q)), 22)
add("Two-lines runs finding a rise then a fall", ["It never found"], Q, lambda: int((csv(Q).test_inverted_u.astype(str) == "True").sum()), 0)
s4 = lambda: row(csv(Q), study="S4", run="no covariates")
add("Study 4 teams", ["82 teams"], Q, lambda: int(s4().n), 82)
add("Study 4 companies", ["four companies"], Q, lambda: int(s4().clusters), 4)
add("Study 4 teams above the break", ["20 teams"], Q, lambda: int(s4().test_n_above), 20)
add("Study 4 second-line slope", ["-0.22"], Q, lambda: s4().test_slope2, -0.22, 2)
add("Study 4 second-line p", ["p = .79"], Q, lambda: s4().test_p2, 0.79, 2)

# --- Study 4's squared-term model and Study 3's top bands (review4)
R4 = R + "review4/s4_squared_term_model.csv"; R3 = R + "review4/s3_top_bands.csv"
r4 = lambda: csv(R4).iloc[0]
add("Study 4 squared term", ["-0.133"], R4, lambda: r4().b_safety_squared, -0.133, 3)
add("Study 4 squared-term model: peak", ["6.70"], R4, lambda: r4().peak, 6.70, 2)
add("Study 4: teams beyond the peak", ["one team of the 82"], R4, lambda: int(r4().units_above_peak), 1)
add("Study 4: predicted drop from peak to top of scale", ["0.012 points"], R4, lambda: r4().predicted_drop_peak_to_max, 0.012, 3)
add("Study 4: slope at the top, p", ["p = .72"], R4, lambda: r4().p_slope_at_max, 0.72, 2)
add("Study 3: people above the turning point", ["29 people above"], R3, lambda: int(row(csv(R3), band="above 3.70").n), 29)
add("Study 3: their mean performance", ["4.38"], R3, lambda: row(csv(R3), band="above 3.70").mean_performance, 4.38, 2)
add("Study 3: people in the band just below", ["45 people"], R3, lambda: int(row(csv(R3), band="3.575 to 3.70").n), 45)
add("Study 3: their mean performance", ["4.53"], R3, lambda: row(csv(R3), band="3.575 to 3.70").mean_performance, 4.53, 2)
add("Study 3: slope above the turning point, p (no adjustments)", ["p = .86"], Q, lambda: row(csv(Q), study="S3", run="no covariates").turn_p2, 0.86, 2)

# --- The shops
S5 = R + "s5_year/s5_linear_slopes.csv"; L1 = R + "review3/s5_leave_one_year_out.csv"
add("Shops, paper's model: service slope is negative", ["looked lower when safety was higher"], S5, lambda: row(csv(S5), outcome="service", spec="A").slope < 0 and row(csv(S5), outcome="service", spec="A").p < .05, True)
add("Shops, paper's model: productivity not reliable", ["no reliable link"], S5, lambda: row(csv(S5), outcome="productivity", spec="A").p > .05, True)
add("Shops with year effects: service slope not negative", ["if anything it rose slightly"], S5, lambda: row(csv(S5), outcome="service", spec="B").slope > 0 and row(csv(S5), outcome="service", spec="B").p > .05, True)
add("Shops without 2015: link does not hold", ["Leave out either 2015 or 2016"], L1, lambda: row(csv(L1), outcome="service", left_out="15").p_cr1 > .05, True)
add("Shops without 2016: link does not hold", [], L1, lambda: row(csv(L1), outcome="service", left_out="16").p_cr1 > .05, True)

# --- The low end of the line
LE = R + "low_end/line_below_zero_by_end.csv"; LT = R + "low_end/two_lines_first_segment.csv"
le = lambda f: row(csv(LE), figure=f)
add("Study 1 low end: people under the line below zero", ["69 people", "bottom 69"], LE, lambda: int(le("S1_performance").low_n_below_zero), 69)
add("Study 1 low end: up to a score of", ["about 2.5"], LE, lambda: le("S1_performance").low_up_to_x, 2.45, 2)
add("Study 1 top end: people under the line below zero", ["against 9", "top 9"], LE, lambda: int(le("S1_performance").top_n_below_zero), 9)
add("Low-end dip deeper than top-end dip", ["deeper than the one at the top"], LE, lambda: le("S1_performance").low_line_min < le("S1_performance").top_line_min, True)
add("Study 1 low end: first-line p", ["p = .51"], LT, lambda: row(csv(LT), file="paper", study="S1", run="as planned").test_p1, 0.51, 2)
add("Nursing study in-role: low end", ["48 nurses"], LE, lambda: int(le("S2_inrole").low_n_below_zero), 48)
add("Nursing study in-role: top end", ["against 10"], LE, lambda: int(le("S2_inrole").top_n_below_zero), 10)
def ends():
    t = csv(LE); t = t[t.figure != "S1u_performance"]; lo = t.low_n_below_zero > 0; hi = t.top_n_below_zero > 0
    studies = sorted({f[:2] for f in t.figure[lo]})
    return [len(t), int((lo | hi).sum()), len(studies)]
add("Charts, charts with a dip at an end, studies with a low-end dip", ["six of the seven charts", "three of the paper's five studies"], LE, ends, [7, 6, 3])

add("Charts whose line never goes below zero at the top: nursing service, store productivity", ["two of the paper's seven charts"], LE,
    lambda: [int(le("S2_service").top_n_below_zero), int(le("S5_productivity").top_n_below_zero)], [0, 0])

# --- Accountability
CC = R + "q2/q2_corner_counts.csv"; NM = R + "q2_no_minimum/q2_without_minimum.csv"
cc = lambda col: [int(row(csv(CC), study=s, outcome=o)[col]) for s, o in [("S3", "performance"), ("S4", "performance"), ("S5", "service")]]
add("High safety, low accountability cases by thirds", ["17, 12 and 18"], CC, lambda: cc("corner_thirds"), [17, 12, 18])
add("Cases at or beyond the paper's evaluation point", ["0, 1 and 1"], CC, lambda: cc("corner_sd"), [0, 1, 1])
s3 = lambda: row(csv(NM), study="S3", outcome="performance")
add("Study 3 without a minimum: people", ["29 people"], NM, lambda: int(s3().n_test), 29)
add("Study 3 without a minimum: units", ["15 units"], NM, lambda: int(s3().clusters_test), 15)
add("Study 3 without a minimum: p", ["p = .053"], NM, lambda: s3().p, 0.053, 3)
add("Study 3 without a minimum: slope negative", ["performance was lower where safety was higher"], NM, lambda: s3().slope < 0, True)
add("Study 4 without a minimum: companies", ["only two companies"], NM, lambda: int(row(csv(NM), study="S4", outcome="performance").clusters_test), 2)
add("Study 5 without a minimum: nothing", ["found nothing in the fifth study"], NM, lambda: all(csv(NM)[csv(NM).study == "S5"].p > .05), True)

# --- Remaining questions about the data
SG = R + "measures/measures_score_grids.csv"; IC = R + "measures/measures_icc_recomputed.csv"
add("Study 1 safety scores move in steps of 1/", ["a twentieth"], SG, lambda: int(row(csv(SG), study="S1", variable="safety").max_denominator), 20)
add("Study 1 performance scores move in steps of 1/", ["a thirteenth"], SG, lambda: int(row(csv(SG), study="S1", variable="performance").max_denominator), 13)
add("Study 3 safety scores fitting no simple average, share", ["about half"], SG, lambda: row(csv(SG), study="S3", variable="safety").share_no_denominator_le_400, 0.49, 2)
add("Study 1 safety ICC2 from the data", ["0.85"], IC, lambda: row(csv(IC), study="S1", variable="safety").icc2, 0.85, 2)
add("Study 3 accountability ICC1 from the data", ["0.82"], IC, lambda: row(csv(IC), study="S3", variable="accountability").icc1, 0.82, 2)
TN = R + "measures/measures_tenure.csv"
add("Nursing tenure maximum", ["up to 68"], TN, lambda: int(row(csv(TN), study="S2", variable="tenure")["max"]), 68)
UM = R + "review3/s3_unit_mean_accountability.csv"
add("Study 3 accountability result as deposited, p", [".003"], UM, lambda: row(csv(UM), accountability="as deposited").p_cr1, 0.003, 3)
add("Study 3 accountability result with unit means, p", ["p = .088"], UM, lambda: row(csv(UM), accountability="unit mean").p_cr1, 0.088, 3)

# --- Statements pinned on 18 December (previously listed as unpinned)
TO = R + "review4/s2_tenure_orderings.csv"; EC = R + "review4/expected_corner_by_correlation.csv"
add("Nurses breaking at least one tenure ordering", [], TO, lambda: int(csv(TO).iloc[0].break_at_least_one), 239)
add("...as a share of nurses with all three values", ["four in five"], TO, lambda: csv(TO).iloc[0].share_of_complete, 0.80, 2)
ec = lambda r, col: float(csv(EC)[(csv(EC).correlation - r).abs() < 1e-9][col].iloc[0])
add("Expected cases, Study 3, low end of range (correlation +0.3)", ["roughly 26 to 50"], EC, lambda: ec(0.3, "n365"), 26, 0)
add("Expected cases, Study 3, high end of range (correlation -0.2)", [], EC, lambda: ec(-0.2, "n365"), 50, 0)
add("Expected cases, Study 5 (published correlation 0.534)", ["about 34"], EC, lambda: ec(0.534, "n800"), 34, 0)
import glob
def tl_dip():
    t = pd.concat([csv(f) for f in sorted(glob.glob("figure1-search/results/stageA_tests_*.csv"))])
    t["inv"] = (t.tl_b1 > 0) & (t.tl_p1 < .05) & (t.tl_b2 < 0) & (t.tl_p2 < .05)
    g = 100 * t[t.fall].groupby("id").inv.mean(); return [round(float(g.min()), 1), round(float(g.max()), 1)]
add("Two-lines test finding a built-in dip, % of datasets, lowest and highest kind", ["1 to 3.5 datasets in 100"], "figure1-search/results/stageA_tests_*.csv", tl_dip, [1.0, 3.5])
SB = "figure1-search/results-stata/stageB/summary.txt"
def widths():
    blocks = re.split(r"==== kernel width (\d+):.*?====", txt(SB))[1:]; out = {}
    for w, body in zip(blocks[0::2], blocks[1::2]): out[int(w)] = re.findall(r"fall:(yes|no)\s+farther", body)
    return out
add("Kernel settings tried", ["four different settings"], SB, lambda: sorted(widths()), [1, 2, 4, 8])
add("Default setting: the four closest kinds have no dip", ["the four closest kinds of data have no dip"], SB, lambda: widths()[2][:4], ["no"] * 4)
add("Twice the default: the closest kind has a real dip", ["a kind with a real dip above 4.5 fits best"], SB, lambda: widths()[4][0], "yes")
S0 = R + "step0/NOTES.md"
dots = lambda: [float(x) for x in re.findall(r"^\| \d[ab]? \(Study.*\| ([\d.]+)% \|$", txt(S0), re.M)]
add("Published charts whose dots were reproduced", ["all seven of the paper's charts"], S0, lambda: len(dots()), 7)
add("Lowest share of a chart's dots matched, %", [], S0, lambda: min(dots()), 88.5, 1)
YM = R + "review3/s5_yearly_means.csv"
def y16():
    y = csv(YM).set_index("year"); return [bool(y.safety[16] < y.safety[15]), bool(y.accountability[16] < y.accountability[15]), bool(y.service[16] > y.service[15])]
add("Shops 2016: safety down, accountability down, service up", ["In 2016, safety and accountability scores dropped sharply"], YM, y16, [True, True, True])
SC = R + "measures/measures_study2_categories.csv"
def even():
    c = csv(SC); c = c[(c.variable == "service") & c.category.notna()]; return [round(float(c.share.min()), 2), round(float(c.share.max()), 2)]
add("Nursing service ratings: smallest and largest category share", ["spread almost perfectly evenly"], SC, even, [0.25, 0.26])
CW = R + "measures/measures_constant_within_unit.csv"
add("Study 3 accountability: units of 2+ where it is constant", ["in every unit with more than one person"], CW, lambda: int(row(csv(CW), study="S3", variable="accountability").groups_constant), 0)

UNPINNED = []

def same(v, e, dp):
    if dp is None: return v == e
    return round(float(v), dp) == round(float(e), dp)

article = txt(sys.argv[1]).replace("\u2019", "'").replace("\u2212", "-") if len(sys.argv) > 1 else None
fails = 0; stale = []; covered = set()
for label, wording, src, fn, expected, dp in CHECKS:
    try: v = fn(); ok = same(v, expected, dp)
    except Exception as e: v = f"ERROR {type(e).__name__}: {e}"; ok = False
    fails += not ok
    shown = round(float(v), dp) if (dp is not None and ok) else v
    print(f"{'PASS' if ok else 'FAIL'}  {label}: file gives {shown}, article says {expected}   [{src}]")
    for w in wording:
        covered.update(re.findall(r"\d[\d,.]*\d|\d", w))
        if article is not None and w not in article: stale.append((label, w))
print(f"\n{len(CHECKS) - fails} of {len(CHECKS)} checks pass.")
if article is not None:
    print(f"\nWording no longer found in the article ({len(stale)}): re-check these against the text")
    for label, w in stale: print(f"  '{w}'  ({label})")
    nums = sorted(set(re.findall(r"(?<![\w.])\d[\d,.]*\d|(?<![\w.])\d", article)) - covered, key=lambda s: (len(s), s))
    print(f"\nNumbers in the article that no check covers ({len(nums)}): from the paper, dates, or to be added")
    print("  " + ", ".join(nums))
print(f"\nUNPINNED ({len(UNPINNED)}): quoted in the article, no results file checked here yet")
for u in UNPINNED: print("  - " + u)
sys.exit(1 if fails else 0)
