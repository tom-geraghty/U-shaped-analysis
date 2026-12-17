# Checks after the Question 1 run of 17 December 2026:
#  1. compare_files on Study 1's "_paper" and "_updated" files;
#  2. h1_agreement: the two-lines verdict for each Study 1 run, paper against updated;
#  3. the warnings: the run printed 24 and kept none. This repeats the same calls with small bootstrap counts
#     (B = 99, B_fall = 19; the warnings come from the fits, not the resampling count) and records each warning
#     with the job and the step that raised it. No result from this script replaces a result of the main run.
args <- commandArgs(TRUE); dep <- args[1]; outdir <- args[2]; dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
here <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))), ".."))
options(reanalysis.dir = here); source(file.path(here, "R", "common.R")); load_reanalysis()

# 1
pf <- deposit_files(dep); s1 <- pf[pf$study == "S1", ]
cmp <- compare_files(read_deposit(s1$path[1]), read_deposit(s1$path[2]), s1$version[1:2])
print(s1[, c("study", "version")]); print(cmp$summary); print(cmp$rows)
write.csv(cmp$per_variable, file.path(outdir, "s1_paper_vs_updated_variables.csv"), row.names = FALSE)
write.csv(cbind(cmp$rows, identical = cmp$identical), file.path(outdir, "s1_paper_vs_updated_rows.csv"), row.names = FALSE)

# 2
q <- read.csv(file.path(here, "results", "q1", "q1_two_lines_fall_sensitivity.csv"))
q <- q[q$study == "S1", ]
verdict <- function(r) if (isTRUE(r$test_inverted_u)) "inverted U" else if (r$test_slope2 > 0 && r$test_p2 < .05) "rises above breakpoint" else "no inverted U"
agree <- do.call(rbind, lapply(unique(q$run), function(run) {
  rr <- q[q$run == run, ]
  res <- h1_agreement(list(results = setNames(lapply(seq_len(nrow(rr)), function(i) rr[i, ]), rr$file)), verdict)
  cbind(run = run, res)
}))
print(agree); write.csv(agree, file.path(outdir, "s1_h1_agreement.csv"), row.names = FALSE)

# 3
jobs <- data.frame(study = c("S1", "S2", "S2", "S3", "S4", "S5", "S5", "S1u"),
                   outcome = c("performance", "inrole", "service", "performance", "performance", "service", "productivity", "performance"),
                   turn = c(4.75, 6.3, NA, 3.7, NA, 4.09, NA, 4.75),
                   control = c(rep("tenure", 5), "seniority", "seniority", "tenure"), stringsAsFactors = FALSE)
W <- list()
catch <- function(job, step, expr) withCallingHandlers(expr, warning = function(w) {
  W[[length(W) + 1]] <<- data.frame(job = job, step = step, call = paste(deparse(conditionCall(w))[1], collapse = ""),
                                     message = conditionMessage(w), stringsAsFactors = FALSE)
  invokeRestart("muffleWarning") })
krls_X <- function(d, study, control) {
  X <- cbind(safety = d$safety, d[[control]]); colnames(X)[2] <- control
  org <- if (study == "S3") d$organisation else if (study == "S4") d$cluster else NULL
  if (!is.null(org)) { m <- model.matrix(~ factor(org))[, -1, drop = FALSE]; colnames(m) <- paste0("org", seq_len(ncol(m))); X <- cbind(X, m) }
  X
}
for (i in seq_len(nrow(jobs))) {
  j <- jobs[i, ]; st <- sub("u$", "", j$study); job <- paste(j$study, j$outcome)
  d <- if (j$study == "S1u") load_study("S1", dep, "secondary") else load_study(st, dep)
  d <- d[complete.cases(d[, c("safety", j$outcome, j$control)]), ]; covars <- c(j$control, "cluster")
  catch(job, "two lines, fall, sensitivity", sensitivity_q1(d, st, j$outcome, "safety", covars, "cluster", j$turn, 99, 19, 1))
  catch(job, "binned means", binned_means(d$safety, d[[j$outcome]]))
  catch(job, "spline", spline_fit(d, j$outcome, "safety", covars))
  catch(job, "KRLS every setting", krls_every_setting(krls_X(d, st, j$control), d[[j$outcome]]))
}
W <- if (length(W)) do.call(rbind, W) else data.frame(job = character(0), step = character(0), call = character(0), message = character(0))
write.csv(W, file.path(outdir, "q1_warnings.csv"), row.names = FALSE)
if (nrow(W)) print(aggregate(list(count = rep(1, nrow(W))), W[, c("job", "step", "message")], sum)) else cat("no warnings\n")
cat("warnings:", nrow(W), "\n")
