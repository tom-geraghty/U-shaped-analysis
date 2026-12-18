# Does the chart's dip grow with the size of a real fall? (18 December 2026)

Exploratory, prompted by a red-team reading of the narrative article: our main comparison (83.5% of charts dip with no
fall, 84% with one) used a built-in fall of only about 0.006 points between 4.75 and 5.0, so a critic could say we
compared no fall with an invisible one. Script: `run_stata.R` (written and run in one step), seed 601, 200 datasets per
size, KRLS 1.7.1 at the 2023 defaults, Stata's lowess rule. About 6 minutes on two cores.

Truth set directly in performance points: a straight-line rise of 0.26 points per point of safety up to 4.75, then a
straight-line fall of F points between 4.75 and 5.0. F = 0 rises and then levels off at 4.75. Everything else as the
main Study 1 simulation. About 13 of 474 people sit above 4.75 in each dataset; the safety-performance correlation
averages 0.22 to 0.25.

| Fall from 4.75 to 5.0 (points) | Charts that draw a dip (of 200) | 95% interval | Median end of the line |
|---|---|---|---|
| 0 (levels off) | 85.0% | 79 to 90 | −0.100 |
| 0.006 (main simulation's built-in fall) | 91.5% | 87 to 95 | −0.109 |
| 0.0184 (the fall the paper's chart implies) | 87.5% | 82 to 92 | −0.097 |
| 0.05 | 89.0% | 84 to 93 | −0.114 |
| 0.1 | 91.5% | 87 to 95 | −0.110 |
| 0.25 | 96.0% | 92 to 98 | −0.139 |
| 0.5 | 100% | 98 to 100 | −0.200 |

Reading. Up to a fall of 0.1 points (about an eighth of the outcome's SD), the chart draws a dip about as often as with
no fall at all (85% to 92%), and the line ends about as low. Only at a quarter of a point does the rate move, and at
half a point the line also ends clearly lower. So the chart does carry some information about large falls, mainly in
how deep the dip is, not whether there is one; for falls of the size the paper describes, it carries none we can see.
Per-run results: `perrun_seed601.csv` (true and observed falls at the top included); summary `summary_seed601.csv`.
