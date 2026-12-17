# Mapping from the authors' variable names to ours. Written on 17 December 2026 after reading only the deposit's
# read-me and each file's variable names, Stata labels, row counts, numbers of distinct values and of missing values.
# No mean, SD, correlation, model or plot of the data had been computed when this file was committed. Where the choice
# was not certain from names and labels, the reason is given and step zero (the counts and descriptives checks against
# the printed tables) is the test of it; if step zero fails, the other candidate is tried and both are reported.
#
# Deposit: OSF project p3r2q, files added 16 December 2026 (MD5s in the commit message and in the project notes).
# The read-me says the Study 1 "_paper" file (N = 474) holds 47 duplicate records found in December 2026, and that the
# "_updated" file (N = 427) has them removed. Under the update to the registration (section A), "_paper" is primary.

study_mapping <- list(
  S1 = list(file = "DatafileStudy1_paper.dta", secondary = "DatafileStudy1_updated.dta",
            vars = c(cluster = "NameOrg", safety = "PsychoSafety", performance = "PerformanceIndvidual",
                     tenure = "TotalYTOrg"),
            notes = c(tenure = paste("Two tenure variables: TotalYTOrg ('Employee tenure in the organization') and",
                                     "TotalYWork ('in the workforce'). The paper and Fig. 1 caption say 'employees' tenure'; tenure in",
                                     "the organisation is the usual reading. TotalYWork has 2 missing values, TotalYTOrg none, and the",
                                     "paper's N is 474. Checked against Table 1 at step zero."),
                      cluster = "NameOrg has 11 values; the paper reports 11 companies with organisation fixed effects.")),
  S2 = list(file = "DatafileStudy2_paper.dta",
            vars = c(cluster = "Department", safety = "PsychoSafety", service = "NurseService", inrole = "WorkPerformance",
                     tenure = "NurTenureDep"),
            notes = c(tenure = paste("Three tenure variables (occupation, hospital, department). The Fig. 2 caption says 'nurse",
                                     "tenure in the department': NurTenureDep. Checked against Table 2 at step zero."),
                      inrole = "WorkPerformance has 17 missing values: 301 - 17 = 284, the N the paper's Table A2 gives for the in-role models.")),
  S3 = list(file = "DatafileStudy3_paper.dta",
            vars = c(cluster = "Unit", safety = "PsychoSafety", accountability = "Accountability",
                     performance = "Unit_Performance", tenure = "NumofYearsTotal", organisation = "Org"),
            notes = c(cluster = "Unit has 37 values (the paper does not report the number of units for Study 3).",
                      organisation = "Org has 2 values; the Fig. 3 caption says organisation fixed effects.",
                      performance = "Labelled 'In-role performance' although named Unit_Performance.")),
  S4 = list(file = "DatafileStudy4_paper.dta",
            vars = c(unit = "Unit", cluster = "Org", safety = "PsychoSafety", accountability = "Accountability",
                     performance = "Unit_Performance", tenure = "NumofYearsTotal"),
            notes = c(tenure = paste("Two tenure variables: NumYofCurrent ('Employee Tenure', 11 missing) and NumofYearsTotal",
                                     "('Total employee Tenure', none missing). The paper's models use all 82 units, so",
                                     "NumofYearsTotal. Checked against Table 6 (mean 14.04) at step zero."),
                      cluster = "Org has 4 values; the paper reports organisation fixed effects. Unit is one row per unit (82).")),
  S5 = list(file = "DatafileStudy5_paper.dta",
            vars = c(cluster = "Branch", year = "Year", safety = "PsychoSafety", accountability = "CoreV_2",
                     service = "SQ_3", productivity = "Productivity_P", seniority = "Branch_Seniority",
                     employees = "NumOfEmp"),
            notes = c(accountability = "CoreV_2 is labelled 'Collective accountability'.",
                      seniority = "The Fig. 7 caption controls for store seniority: Branch_Seniority. Checked against Table 9 at step zero."))
)

# Read one study's file and rename to our conventions. Variables not mapped are kept under their own names.
load_study <- function(study, dir, which = c("file", "secondary")) {
  which <- match.arg(which); m <- study_mapping[[study]]
  if (is.null(m[[which]])) stop(study, " has no ", which, " file")
  d <- read_deposit(file.path(dir, m[[which]]))
  for (k in names(m$vars)) names(d)[names(d) == m$vars[[k]]] <- k
  if ("cluster" %in% names(d)) d$cluster <- factor(d$cluster)
  attr(d, "mapping") <- m$vars
  d
}
