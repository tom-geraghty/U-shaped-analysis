# Published values from Eldor, Hodor and Cappelli (2023), OBHDP 177, 104255, used by the step-zero checks.
# Every number is typed from the article; the page or table is given beside it. Read from the published PDF's text
# layer on 1 Dec 2026. Values the article does not report are NA.

published <- list(
  S1 = list(
    n = 474, clusters = 11, cluster_unit = "company", fe = "organisation",            # Table 1 note; p. 5
    vars = list(
      tenure      = c(mean = 5.504, sd = 7.306),                                     # Table 1
      safety      = c(mean = 3.335, sd = 0.751),
      performance = c(mean = 3.695, sd = 0.752)),
    cor = list(c("tenure", "safety", -0.1724), c("tenure", "performance", -0.0789),   # Table 1
               c("safety", "performance", 0.2595)),
    safety_scale = c(1, 5), safety_items = 7,
    outcomes = list(performance = list(scale = c(1, 5), items = 4, primary = TRUE, turn = 4.75,  # p. 6
                                       figure = "Fig 1 (Study 1, in-role)")),
    quadratic = list(performance = c(linear = -0.824, squared = 0.166))),             # Appendix Table A1, Model 2
  S2 = list(
    n = 301, clusters = 58, cluster_unit = "department", fe = "department",          # Table 2 note; p. 6
    vars = list(
      tenure      = c(mean = 31.94, sd = 18.67),                                      # Table 2 ("nurse tenure")
      safety      = c(mean = 4.020, sd = 1.306),
      service     = c(mean = 2.505, sd = 1.127),
      inrole      = c(mean = 2.947, sd = 1.389)),
    cor = list(c("tenure", "safety", 0.00964), c("tenure", "service", -0.0269), c("tenure", "inrole", 0.0234),
               c("safety", "service", 0.0769), c("safety", "inrole", 0.187), c("service", "inrole", 0.0192)),
    safety_scale = c(1, 7), safety_items = 7,                                         # scale as plotted (Fig. 2); text says 1 to 5
    outcomes = list(service = list(scale = c(1, 4), primary = FALSE, turn = NA, figure = "Fig 2a (Study 2, service)"),
                    inrole  = list(scale = c(1, 5), primary = TRUE, turn = 6.3, figure = "Fig 2b (Study 2, in-role)")),  # p. 7
    quadratic = list(service = c(linear = NA, squared = 0.0858), inrole = c(linear = -0.212, squared = 0.0491))),
  S3 = list(
    n = 365, clusters = NA, cluster_unit = "unit", fe = "unit",                       # p. 8; Table 4; counts not reported
    vars = list(), cor = list(),                                                      # Table 3 repeats Table 2: none reported
    safety_scale = c(1, 5), safety_items = 7,
    outcomes = list(performance = list(scale = c(1, 5), items = 3, primary = TRUE, turn = 3.7,       # p. 9
                                       figure = "Fig 3 (Study 3, in-role)")),
    quadratic = list(performance = c(linear = NA, squared = 0.129))),
  S4 = list(
    n = 82, clusters = 4, cluster_unit = "company", fe = "organisation",              # p. 10 (footnote 12 says one organisation)
    vars = list(
      tenure         = c(mean = 14.04, sd = 4.727),                                   # Table 6
      safety         = c(mean = 5.286, sd = 0.824),
      accountability = c(mean = 3.827, sd = 0.900),
      performance    = c(mean = 5.145, sd = 0.589)),
    cor = list(c("tenure", "safety", 0.0564), c("tenure", "accountability", -0.292), c("tenure", "performance", 0.158),
               c("safety", "accountability", -0.228), c("safety", "performance", 0.483),
               c("accountability", "performance", -0.284)),
    safety_scale = c(1, 7), safety_items = 7,
    outcomes = list(performance = list(scale = c(1, 7), items = 4, primary = FALSE, turn = NA, figure = "Fig 5 (Study 4, solid line)")),
    quadratic = list(performance = c(linear = NA, squared = -0.133))),               # Table 7
  S5 = list(
    n = 800, stores = 229, years = 4, clusters = 229, cluster_unit = "store", fe = "store",   # Table 9 note; p. 12
    vars = list(
      seniority      = c(mean = 13.37, sd = 8.534),                                    # Table 9
      safety         = c(mean = 3.390, sd = 0.425),
      accountability = c(mean = 4.536, sd = 0.409),
      service        = c(mean = 9.122, sd = 0.487),
      productivity   = c(mean = 516.295, sd = 93.778)),
    cor = list(c("seniority", "safety", -0.0843), c("seniority", "accountability", -0.1196),
               c("seniority", "service", -0.240), c("seniority", "productivity", 0.509),
               c("safety", "accountability", 0.534), c("safety", "service", 0.178), c("safety", "productivity", -0.0497),
               c("accountability", "service", -0.0118), c("accountability", "productivity", -0.0425),
               c("service", "productivity", -0.2927)),
    safety_scale = c(1, 5), safety_items = 7,
    outcomes = list(service = list(scale = c(1, 10), primary = TRUE, turn = 4.09, figure = "Fig 7a (Study 5, service)"),  # p. 14
                    productivity = list(scale = c(NA, NA), primary = FALSE, turn = NA, figure = "Fig 7b (Study 5, productivity)")),
    quadratic = list(service = c(linear = NA, squared = 0.0937), productivity = c(linear = NA, squared = 0.727)))
)

# Rounding used when comparing: the published value is matched if the recomputed value rounds to it at the
# precision printed (for example 0.2595 matches anything in [0.25945, 0.25955)).
printed_match <- function(recomputed, printed) {
  s <- format(printed, scientific = FALSE); d <- if (grepl("\\.", s)) nchar(sub(".*\\.", "", s)) else 0
  abs(recomputed - printed) <= 0.5 * 10^(-d) + 1e-12
}

# Controls in each KRLS figure, as the captions state them. The settings search takes these as given.
krls_controls <- list(
  S1 = list(figure = "Fig 1", controls = "tenure",                               caption = "controlling for employees' tenure"),
  S2 = list(figure = "Fig 2", controls = "tenure",                               caption = "controlling for nurse tenure in the department"),
  S3 = list(figure = "Fig 3", controls = c("tenure", "organisation dummies"),    caption = "controlling for employee's tenure and organization fixed effects"),
  S4 = list(figure = "Fig 5", controls = c("tenure", "organisation dummies"),    caption = "controlling for unit tenure and organization fixed effects; dots for all 82 units, solid line omits the two below 3"),
  S5 = list(figure = "Fig 7", controls = "tenure",                               caption = "controlling for store seniority; store-year observations, N = 800"))

# Measure statistics as printed (single-column text of the PDF, checked 1 Dec 2026; line refs to pdftotext output).
# rwg for Study 1 is printed as a range, "0.38 < Rwg < 0.63". NA = not printed.
published_measures <- data.frame(
  study   = c("S1", "S1", "S2", "S2", "S2", "S3", "S3", "S3", "S4", "S4", "S4", "S5", "S5"),
  measure = c("safety", "inrole", "safety", "service", "inrole", "safety", "accountability", "inrole",
              "safety", "accountability", "unit_performance", "safety", "accountability"),
  alpha   = c(.86, .83, .90, NA, NA, .88, .83, .90, .88, .89, .84, .84, .87),
  icc1    = c(.10, .05, .13, .04, .11, .12, .14, .07, .36, .34, NA, .28, .30),
  icc2    = c(.51, NA, NA, NA, NA, NA, NA, NA, .77, .52, NA, .89, .87),
  rwg     = c(NA, NA, NA, NA, NA, NA, NA, NA, .75, .76, NA, .76, .73),
  scale_points = c(5, 5, 5, 4, 5, 5, 5, 5, 5, 5, 7, 5, 5),
  stringsAsFactors = FALSE)
published_rwg_range <- list(S1_safety = c(0.38, 0.63))
# Group sizes as printed: Study 1, 556 survey responses from 11 companies (474 matched); Study 4, 1,075 respondents in
# 82 units, "Mean = 12.93, SE = 14.19" (SE as printed; probably the SD); Study 5, 229 stores, store-years.
published_groups <- list(S1 = c(groups = 11, respondents = 556), S4 = c(groups = 82, respondents = 1075, mean = 12.93, sd = 14.19))
