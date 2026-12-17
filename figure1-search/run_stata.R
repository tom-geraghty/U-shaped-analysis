# Stata-lowess copy of run.R (17 December 2026; simulation/STATA-LOWESS-PLAN.md, stage 6). One change: the eleven features are
# read from Stata's lowess line (simulation/stata_lowess.R), ties in safety averaged; R's line is kept beside it as r_end and
# r_neg_top, and the Stata value at the last rank as s_end_lastrank, for the faithfulness check. Seeds, recipes and scoring unchanged.
# Original header: What kind of data produces the published Figure 1? Follows figure1-search/PLAN.md (commit 4b99947).
#   Rscript run.R sim <part: 0 or 1 of 2> <datasets per recipe> <outdir> [widths, comma separated; default 2] [recipe ids, comma separated; default all] [seed base; default 1000]
#   Rscript run.R score <outdir>
suppressMessages(library(KRLS)); a <- commandArgs(trailingOnly = TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1])))
source(file.path(here, "..", "simulation", "stata_lowess.R")); src <- readLines(file.path(here, "..", "whole-curve", "run.R")); eval(parse(text = src[grep("^trapz <- ", src):(grep("^if \\(a\\[1\\] == \"sim\"\\)", src) - 1)]))   # trapz() and feat(), unchanged
P <- list(N = 474, mu = 3.335, sd = .751, lo = 1, hi = 5, step = .05, r = .2595, rho = -.1724)     # Table 1; safety on the 0.05 grid seen in Figure 1
z01 <- function(v) (v - mean(v)) / sd(v)
quadD <- function(x) -0.824 * x + 0.166 * x^2; dD <- function(x) -0.824 + 0.332 * x
shapes <- c(list(list(g = "A", name = "straight line", fall = FALSE, f = function(x) x)),
  lapply(c(3.335, 4, 4.5), function(k) list(g = "B", name = sprintf("rises, flat above %.2f", k), fall = FALSE, f = function(x) pmin(x, k))),
  unlist(lapply(c(4, 4.25, 4.5, 4.75), function(p) lapply(c(.5, 1, 2), function(r) list(g = "C", name = sprintf("rises, falls above %.2f at %.1fx the rate", p, r), fall = TRUE, f = function(x) ifelse(x <= p, x, p - r * (x - p))))), recursive = FALSE),
  list(list(g = "D", name = "the paper's own squared-term model", fall = FALSE, f = quadD),
       list(g = "E", name = "flat below 2.5, then rises", fall = FALSE, f = function(x) pmax(x, 2.5)),
       list(g = "E", name = "falls to 2.5, then rises", fall = FALSE, f = function(x) ifelse(x < 2.5, 5 - x, x)),
       list(g = "F", name = "S shape centred at 3.0", fall = FALSE, f = function(x) plogis((x - 3) / .4)),
       list(g = "F", name = "S shape centred at 3.5", fall = FALSE, f = function(x) plogis((x - 3.5) / .4)),
       list(g = "G", name = "squared-term model, then falls above 4.5", fall = TRUE, f = function(x) ifelse(x <= 4.5, quadD(x), quadD(4.5) - dD(4.5) * (x - 4.5))),
       list(g = "G", name = "falls to 2.5, rises, then falls above 4.5", fall = TRUE, f = function(x) ifelse(x < 2.5, 5 - x, ifelse(x <= 4.5, x, 4.5 - (x - 4.5))))))
stopifnot(length(shapes) == 23)
recipes <- unlist(lapply(seq_along(shapes), function(s) lapply(c("plain", "rating grid"), function(nz) c(shapes[[s]], list(noise = nz)))), recursive = FALSE)
for (k in seq_along(recipes)) recipes[[k]]$id <- k
drawx <- function(n) { z <- rnorm(n); list(z = z, x = pmin(pmax(round((P$mu + P$sd * z) / P$step) * P$step, P$lo), P$hi)) }
set.seed(999); big <- drawx(200000)
for (k in seq_along(recipes)) { cg <- cor(big$x, recipes[[k]]$f(big$x)); recipes[[k]]$cg <- cg; recipes[[k]]$rg <- min(P$r / cg, .95) }   # so that safety and performance correlate at the published .2595
make <- function(rc) { d <- drawx(P$N); t <- P$rho * d$z + sqrt(1 - P$rho^2) * rnorm(P$N)
  lat <- rc$rg * z01(rc$f(d$x)) + sqrt(1 - rc$rg^2) * rnorm(P$N); y <- 3.695 + .752 * z01(lat)
  if (rc$noise == "rating grid") y <- pmin(pmax(round(y * 4) / 4, 1), 5)
  list(x = d$x, t = t, y = y) }

if (a[1] == "sim") {
  part <- as.integer(a[2]); reps <- as.integer(a[3]); odir <- a[4]; dir.create(odir, showWarnings = FALSE, recursive = TRUE)
  widths <- if (length(a) > 4) as.numeric(strsplit(a[5], ",")[[1]]) else 2
  ids <- if (length(a) > 5 && a[6] != "all") as.integer(strsplit(a[6], ",")[[1]]) else seq_along(recipes); base <- if (length(a) > 6) as.integer(a[7]) else 1000L
  ids <- ids[seq_along(ids) %% 2 == part]
  for (k in ids) { rc <- recipes[[k]]; set.seed(base + k); D <- lapply(seq_len(reps), function(i) make(rc)); out <- NULL       # all of a recipe's data are drawn before any fit
    for (i in seq_len(reps)) { d <- D[[i]]; q <- summary(lm(d$y ~ d$x + I(d$x^2)))$coefficients; pk <- -q[2, 1] / (2 * q[3, 1])
      for (s in widths) { f <- krls(X = cbind(d$x, d$t), y = d$y, sigma = s, approx = "none", print.level = 0); pw <- f$derivatives[, 1]; l8 <- lowess(d$x, pw, f = .8, iter = 0); sl <- stata_lowess(d$x, pw); sm <- tapply(sl$y, sl$x, mean); fr <- feat(l8$x, l8$y, d$x, pw)
        out <- rbind(out, data.frame(id = k, group = rc$g, recipe = rc$name, fall = rc$fall, noise = rc$noise, rg = rc$rg, sigma = s, run = i, cor = cor(d$x, d$y),
                                     quad_sq = q[3, 1], quad_p = q[3, 4], quad_inverted_u = as.numeric(q[3, 1] < 0 && q[3, 4] < .05 && pk > min(d$x) && pk < max(d$x)), t(feat(as.numeric(names(sm)), as.vector(sm), d$x, pw)), r_end = fr[["end"]], r_neg_top = fr[["neg_top"]], s_end_lastrank = tail(sl$y, 1))) } }
    write.csv(out, file.path(odir, sprintf("recipe_%02d.csv", k)), row.names = FALSE); cat(format(Sys.time(), "%H:%M:%S"), "recipe", k, rc$name, "/", rc$noise, "done\n") }
} else if (a[1] == "score") {
  odir <- a[2]; S <- do.call(rbind, lapply(list.files(odir, "^recipe_.*csv$", full.names = TRUE), read.csv)); S$group <- vapply(recipes, function(r) r$g, "")[S$id]   # read.csv turns the letter F into FALSE
  tg <- read.csv(file.path(here, "..", "whole-curve", "target_fig1.csv")); L <- tg[tg$kind == "line", ]; Dt <- tg[tg$kind == "dot", ]; target <- feat(L$x, L$v, Dt$x, Dt$v)
  num <- c("start", "peak", "peak_x", "end", "fall_top", "fall_bottom", "spread"); bin <- c("neg_bottom", "neg_top"); cross <- c("first_up", "last_down")
  sink(file.path(odir, "summary.txt"), split = TRUE)
  cat("WHAT KIND OF DATA PRODUCES THE PUBLISHED FIGURE 1?\n\nPublished figure, the eleven features:\n"); print(round(target, 4))
  for (sg in sort(unique(S$sigma))) { T <- S[S$sigma == sg, ]; sc <- c(sapply(num, function(v) sd(T[[v]])), sapply(cross, function(v) sd(T[[v]], na.rm = TRUE)))   # one scale for all recipes
    dist_to <- function(F, centre) { d <- matrix(0, nrow(F), 11); j <- 0
      for (v in num) { j <- j + 1; d[, j] <- abs(F[[v]] - centre[[v]]) / sc[v] }
      for (v in bin) { j <- j + 1; d[, j] <- as.numeric(F[[v]] != centre[[v]]) }
      for (v in cross) { j <- j + 1; a1 <- is.na(F[[v]]); c1 <- is.na(centre[[v]]); d[, j] <- ifelse(a1 != c1, 1, ifelse(a1, 0, abs(F[[v]] - centre[[v]]) / sc[v])) }
      rowMeans(d) }
    tgt <- as.data.frame(t(target)); rows <- NULL
    for (k in sort(unique(T$id))) { R <- T[T$id == k, ]
      centre <- as.data.frame(lapply(c(num, bin, cross), function(v) if (v %in% cross) { if (mean(is.na(R[[v]])) > .5) NA else median(R[[v]], na.rm = TRUE) } else if (v %in% bin) round(median(R[[v]])) else median(R[[v]]))); names(centre) <- c(num, bin, cross)
      own <- dist_to(R, centre); pub <- dist_to(tgt, centre); pct <- function(v) mean(R[[v]] < target[v], na.rm = TRUE)
      rows <- rbind(rows, data.frame(id = k, group = R$group[1], recipe = R$recipe[1], noise = R$noise[1], fall = R$fall[1], rg = R$rg[1], n = nrow(R), cor = mean(R$cor),
        share_farther = mean(own > pub), pub_dist = pub, own_median = median(own), plot_fall_top = mean(R$neg_top), plot_neg_bottom = mean(R$neg_bottom), quad_inverted_u = mean(R$quad_inverted_u), quad_sq_pos_sig = mean(R$quad_sq > 0 & R$quad_p < .05),
        below_start = pct("start"), below_peak = pct("peak"), below_peak_x = pct("peak_x"), below_end = pct("end"), below_fall_top = pct("fall_top"), below_fall_bottom = pct("fall_bottom"), below_spread = pct("spread"))) }
    rows$not_ruled_out <- rows$share_farther >= .05; rows <- rows[order(-rows$share_farther, rows$pub_dist), ]
    write.csv(rows, file.path(odir, sprintf("recipes_scored_width%g.csv", sg)), row.names = FALSE)
    cat(sprintf("\n==== kernel width %g: %d recipes, %d datasets each ====\n", sg, nrow(rows), rows$n[1]))
    cat("share_farther = share of the recipe's own plots lying farther from its centre than the published plot does. Not ruled out if 5% or more.\n\n")
    for (i in seq_len(nrow(rows))) with(rows[i, ], cat(sprintf("%-3s %2d %-46s %-11s fall:%-3s  farther %5.1f%%  %s | r %.2f | plot ends below zero %3.0f%%, starts below zero %3.0f%% | published value above this share of own plots: start %3.0f%% peak %3.0f%% low-end dip %3.0f%% end %3.0f%%\n",
      group, id, recipe, noise, ifelse(fall, "yes", "no"), 100 * share_farther, ifelse(not_ruled_out, "NOT RULED OUT", "ruled out    "), cor, 100 * plot_fall_top, 100 * plot_neg_bottom, 100 * below_start, 100 * below_peak, 100 * below_fall_bottom, 100 * below_end)))
    cat(sprintf("\nNot ruled out: %d of %d recipes without a fall at the top; %d of %d recipes with one.\n", sum(rows$not_ruled_out & !rows$fall), sum(!rows$fall), sum(rows$not_ruled_out & rows$fall), sum(rows$fall))) }
  sink()
} else if (a[1] == "tests") {
  # Added after Stage A was read (see DEVIATIONS.md). For chosen recipes, redraw exactly the same datasets as Stage A and run the proper tests.
  #   Rscript run.R tests <recipe ids, comma separated> <datasets per recipe> <out.csv> [seed base]
  v <- file.path(here, "..", "reanalysis", "vendor", "statuser"); for (f in c("message2.R", "validate.R", "twolines.R")) source(file.path(v, f))
  ids <- as.integer(strsplit(a[2], ",")[[1]]); reps <- as.integer(a[3]); base <- if (length(a) > 4) as.integer(a[5]) else 1000L; out <- NULL
  for (k in ids) { rc <- recipes[[k]]; set.seed(base + k); D <- lapply(seq_len(reps), function(i) make(rc))
    for (i in seq_len(reps)) { d <- D[[i]]; tl <- tryCatch(twolines(y ~ x, graph = 0, data = data.frame(x = d$x, y = d$y), quiet = TRUE), error = function(e) NULL)
      q <- summary(lm(d$y ~ d$x + I(d$x^2)))$coefficients
      out <- rbind(out, data.frame(id = k, recipe = rc$name, noise = rc$noise, fall = rc$fall, run = i, cor = cor(d$x, d$y),
        tl_break = if (is.null(tl)) NA else tl$xc, tl_b1 = if (is.null(tl)) NA else tl$b1, tl_p1 = if (is.null(tl)) NA else tl$p1, tl_b2 = if (is.null(tl)) NA else tl$b2, tl_p2 = if (is.null(tl)) NA else tl$p2,
        quad_sq = q[3, 1], quad_p = q[3, 4])) }
    cat(format(Sys.time(), "%H:%M:%S"), "recipe", k, "tested\n") }
  write.csv(out, a[4], row.names = FALSE)
}
