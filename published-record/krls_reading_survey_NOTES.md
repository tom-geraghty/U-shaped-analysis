# How other papers read KRLS slope plots: working notes (5 Dec 2026)

Status: first pass, incomplete. Four papers read of about thirty planned. Not for citation yet.

## Rule fixed before reading

1. The ten most-cited open-access social-science works from an OpenAlex full-text search for
   KRLS with nonlinear terms, keeping only those that use KRLS as an estimator.
2. Every work in psychology or business and management that cites Hainmueller and Hazlett (2014).

For each: does it claim a turning point from the plot of pointwise slopes, and does it test
that any other way? Everything is reported whichever way it falls.

## Problem found with the rule

The full-text search matches reference lists. Two of the first four papers read do not use KRLS
at all; it appears only in a cited title. So the search counts (676 works, 606 open access)
overstate use, and "most cited" pulls in non-users. A better frame is works citing the how-to
paper below, which are users by construction. Not yet adopted; for Tom to agree.

## Counts (OpenAlex, 5 Dec 2026)

- Works citing Hainmueller and Hazlett 2014 (W3124700334) in business and management: 19.
  None on teams, leadership or behaviour at work.
- Same, in psychology: 3. One is Eldor, Hodor and Cappelli (2023). The others are a wellbeing
  prediction preprint (Wilckens and Hall 2015) and a political science paper (Lindholm et al. 2024).

## Papers read

All read through a summarising fetch tool, not line by line by us. Each needs a direct check
before it is cited.

| Paper | Uses KRLS? | Turning point claimed from slope plot? | Other test? | Caution about edges or small n? |
|---|---|---|---|---|
| Sarkodie and Owusu 2020, MethodsX 7, 101160 (how-to; 179 citations in OpenAlex) | Yes, worked example | Yes. Lowess line through pointwise derivatives of nuclear energy; read as a threshold with increasing then decreasing marginal returns | None | None. KRLS table reports 40 observations |
| Schraff 2021, Eur J Polit Res 60(4) | Yes, main estimator, n = 1,585 | No. Reports average marginal effects and predicted values | Spline on time in the OLS part | None on edges |
| Alola, Ozkan and Usman 2023, Energies 16(6), 2847 | No. Only in a cited title | n/a | n/a | n/a |
| Xu and Zhao 2023, Resources Policy 83, 103531 | No. Only in a cited title | n/a | n/a | n/a |

Two fetches of the how-to paper agreed on the reading, the 40 observations and the absence of
any caution. Fig. 7 itself was not seen. The second fetch noted the text and the Stata command
disagree on which variable is on the x-axis.

## Not reached

Pata et al. 2023; Adebayo et al. 2024; Distelhorst and Hou 2017; Peisakhin and Rozenas 2018;
Andree et al. 2019; Kerwin and Thornton 2021; Ozkan et al. 2023; Adedoyin et al. 2021 (repository
blocked the fetch); Acaroglu et al. 2023; Javed et al. 2024; the 19 business and management
citers; the two other psychology citers.

## Access note

Paper links from OpenAlex cannot be opened directly in this session. Each paper has to be found
by web search first. SciSpace search did not find applied KRLS papers.

## Second batch, amended rule (5 Dec 2026, afternoon)

Frame: open-access works citing Sarkodie and Owusu 2020 (OpenAlex W3109823287; 111 open access),
most cited first. Read directly in Tom's Chrome: the passage around each mention of pointwise
slopes was pulled from the article page by keyword. Whole papers were not read.

| Rank | Paper | Uses KRLS? | Turning point or threshold claimed from the slope plot? |
|---|---|---|---|
| 1 | Adedoyin et al. 2021, Renewable Energy | not reached | |
| 2 | Nurgazina et al. 2022, Front. Environ. Sci. 10:868740 | Yes | Yes. Emissions rise "until they reach a limit", then declining marginal returns. Wording follows the how-to paper closely |
| 3 | Rahman, Zhang and Musa 2023, Econ. Change Restruct. | No (cites the how-to for dynamic ARDL only) | n/a |
| 4 | Dogan and Shah 2021, Sustainability 14(1):227 | No | n/a |
| 5 | Ali et al. 2021, Front. Energy Res. 8:592061 | No | n/a |
| 6 | Adedoyin et al. 2023, Energy Reports | Yes | Yes. Coal raises emissions "only up to a point"; renewables lower them up to "the threshold point", after which the effect turns positive |
| 7 | Bergougui and Meziane 2025, Sustainability 17(5):1815 | Yes | Yes. Three plots read as rise, threshold, decline and recovery |
| 8 | Kartal, Magazzino and Pata 2024, Energy Strategy Reviews | Yes (main method, daily data) | None found by keyword. No threshold or turning-point wording in the paper's own text |
| 9 | Ali et al. 2025, Discover Sustainability | Yes | Yes. Inverted U and a "turning point" read from the pointwise plot. The paper also fits a squared income term |
| 10 | Bergougui et al. 2024, J. Cleaner Production | not reached | |

Tally so far among papers that use KRLS and were read: 4 of 5 in this frame claim a threshold or
turning point from the slope plot. Adding the how-to paper (yes) and Schraff 2021 (no, other
frame): 5 of 7.

Not checked for these five: sample sizes, whether any caution is given about the edges, and
whether the nonlinearity is tested another way (except Ali et al. 2025). These papers all cite
the same how-to paper, so they are one cluster, not independent cases.

## Third batch (5 Dec 2026, late afternoon), same method (passage pulled by keyword in Chrome)

Rest of the top ten citing the how-to:

| Rank | Paper | Uses KRLS? | Turning point or threshold claimed from the slope plot? |
|---|---|---|---|
| 1 | Adedoyin et al. 2021, Renewable Energy | Yes | Yes, loosely. Plots of pointwise effects read as a pattern that holds "until it reaches a point". The passage is muddled |
| 10 | Bergougui et al. 2024, J. Cleaner Production | Yes, as a check | No. Average marginal effects only; one mention of pointwise derivatives |

Top ten now complete: 7 use KRLS; 5 of the 7 read a threshold, limit or turning point from the
slope plot (Nurgazina 2022; Adedoyin 2023; Bergougui and Meziane 2025; Ali 2025; Adedoyin 2021),
2 do not (Kartal 2024; Bergougui 2024); 3 do not use KRLS.

Psychology and management citers of Hainmueller and Hazlett 2014:

| Paper | Field (OpenAlex) | Uses KRLS? | Turning point claimed? |
|---|---|---|---|
| Eldor, Hodor and Cappelli 2023 | Psychology | Yes | Yes (the paper under review) |
| Lindholm, Hjorth and Schuessler 2024, PSRM | Psychology | Yes, appendix check that results are not artefacts of linearity | No |
| Wilckens and Hall 2015, SSRN | Psychology | not reached (PDF only) | |
| Svitak, Tichem and Haasbeek 2021, Int. J. Ind. Organ. | Management | Cited only, by keyword | n/a |
| Li, Li and Guo 2022, Front. Public Health | Management | Yes, alternative estimator | No. Average effects compared with OLS |
| Ivanov and Sharman 2018, J. Manage. Inf. Syst. | Management | not read (paywall) | |
| 16 others in management | | not reached | |

Reading so far: the threshold reading is a habit among energy and environment papers that follow
the how-to. In psychology and management, the only paper found so far that reads a turning point
from the plot is Eldor et al.

## Closer reads of three papers (5 Dec 2026, evening), text taken from the article pages in Chrome

Extent: the how-to paper was read in full (references removed). For the other two, the data
section, the KRLS section and the conclusion were read; the introduction, literature review and
ARDL sections were not. No figure was seen for any of them.

| | Sarkodie and Owusu 2020 (how-to) | Nurgazina et al. 2022 | Adedoyin et al. 2023 |
|---|---|---|---|
| Data | Switzerland, yearly, 1970 to 2018 | China, yearly, 1979 to 2019 | Germany, yearly, 1981 to 2020 |
| Observations in the KRLS model | 40 (Table 8; the ARDL model has 47; the gap is not explained) | not printed; 41 years of data | 40 (Table 7) |
| Predictors | 4 | 5 | 4 |
| KRLS R-squared | 0.998 | 0.997 | 0.986 |
| What is plotted | Lowess of the pointwise slope for nuclear energy, against GDP (the outcome) | Pointwise slopes for growth and energy use (Fig. 7) | Pointwise slopes for coal and renewables "against" CO2 (Fig. 9) |
| What is claimed | A threshold: increasing marginal returns, then decreasing | A limit, then declining marginal returns | "Only up to a point"; a "threshold point"; "a U-shape" |
| Confidence band or test on the curve | None mentioned | None mentioned | None mentioned |
| Caution about few observations or the ends of the range | None | None in the sections read | None in the sections read |
| Other test of the curve | None | None in the sections read; the ARDL model is linear in logs | None in the sections read; the stated model is linear in logs |
| Causal wording | "to examine the causal-effect relationship" | "evidence of a causal-effect correlation" | "causal-impact connection" |

Points to keep straight:

1. In the how-to paper the Stata command is printed as `lowess deriv_ lnNUKE lnGDP`. Read as
   `lowess deriv_lnNUKE lnGDP`, the slope for nuclear energy is smoothed against GDP, the outcome,
   not against nuclear energy. That is our reading of a command with a stray space; the figure
   was not seen. Adedoyin et al. also describe the slope as plotted against the outcome.
   Eldor et al. plot the slope against the predictor itself (safety). So this is the same family
   of reading (a lowess line through pointwise slopes, read as a threshold, with no test), not an
   identical one.
2. The how-to paper says it finds "no evidence of heterogeneous marginal effects" and then reads
   a threshold from the plot of those same effects. Its quartiles for nuclear energy are 0.001,
   0.036 and 0.057.
3. The how-to paper's ARDL models give nuclear energy a negative long-run coefficient (-0.028 and
   -0.012); its KRLS average is positive (0.023). The text does not reconcile the two.
4. Nurgazina et al. follow the how-to's wording closely (limit, growing then declining marginal
   returns).

## Fourth batch (5 Dec 2026, evening): psychology and management citers of Hainmueller and Hazlett 2014

Same method (passage pulled by keyword in Chrome; PDFs read with pdf.js in the page).

| Paper | Uses KRLS? | Turning point or changing effect read from the slope plot? |
|---|---|---|
| Mahanta et al. 2024, Green Finance | Yes, robustness check beside OLS | No |
| Abdi et al. 2025, Environ. Res. Commun. (Somali food production; follows the how-to) | Yes | Yes, a changing effect: Fig. 5 read as diminishing returns as output rises |
| Kantoglu et al. 2025, Carbon Balance Manage. | Yes | No. No mention of pointwise slopes |
| Becher, Kappner and Stegmueller 2018 (two records: SSRN and Toulouse) | Yes, Appendix G check on an interaction | No |
| Diyarbakirlioglu et al. 2026, Sustainable Development | Wavelet KRLS variant | Abstract only seen |

Status of the 21 records other than Eldor et al.: 8 read (7 distinct papers: Lindholm 2024;
Li 2022; Svitak 2021; Mahanta 2024; Abdi 2025; Kantoglu 2025; Becher et al. 2018 twice),
1 abstract only, 12 not read (paywalled: Ivanov and Sharman 2018; Xu and Wang 2024; Sahu et al.
2025; Dogan et al. 2026; Ngo and Phi 2026; Huang and Wang 2026. PDF or thesis not reached:
Wilckens and Hall 2015; Agcayazi et al. 2024; Taskin et al. 2024; Teapon and Evalia 2025;
Ruggeri 2019; Chowdhury 2017).

Of the 7 distinct papers read: 5 use KRLS and take no turning point from it (4 as a check or
alternative beside a linear model); 1 only cites it; 1 (Abdi et al. 2025) reads a changing
effect from the plot. Among papers read, Eldor et al. is the only one about people or
organisations at work that reads a turning point from the plot.

Note: a link to Taskin et al. 2024 was a file-download address. The tab did not change, so it may
have started a download on Tom's computer. Told Tom.

## Fifth batch (5 Dec 2026, evening)

| Paper | Uses KRLS? | Turning point or changing effect read from the slope plot? |
|---|---|---|
| Taskin, Kilic Depren and Ayhan 2024, J. Sustain. Dev. Issues 2(2), 115-128 (PDF supplied by Tom; data 1990 to 2021) | Yes | Yes. Pointwise effects plotted against the outcome (patents); an effect "around 10 up to 28.000 levels" then "beyond this threshold it starts to decrease to zero" |
| Teapon and Evalia 2025, Jurnal Economia | Yes | Yes. Fig. 6 read as growth rising "to a threshold point" |
| Chowdhury 2017, thesis, UC San Diego | Cited only (one mention, in the references) | n/a |
| Ruggeri 2019, thesis, Milan | not read (site blocks the in-page reader) | |
| Wilckens and Hall 2015; Agcayazi et al. 2024 (both SSRN) | not read (SSRN blocks automated reading) | |

Final status of the 21 records other than Eldor et al.: 11 read (10 distinct papers), 1 abstract
only, 9 not read (6 paywalled, 3 blocked).

Of the 10 distinct papers read: 5 use KRLS and take no turning point from it (Lindholm 2024;
Li 2022; Mahanta 2024; Kantoglu 2025; Becher et al. 2018); 2 only cite it (Svitak 2021;
Chowdhury 2017); 3 read a threshold or changing effect from the slope plot (Abdi 2025;
Taskin 2024; Teapon 2025), all country-level economic time series. Among papers read, Eldor et
al. is the only one about people or organisations at work that reads a turning point from the plot.

The earlier possible download was Taskin et al. 2024; Tom confirmed the file.
