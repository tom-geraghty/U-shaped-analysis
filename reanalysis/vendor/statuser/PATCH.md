# statuser twolines.R: source and one patch

Source: Uri Simonsohn's statuser package, version 0.4.1, from the CRAN mirror at github.com/cran/statuser,
commit 56173248d48627db9f965ba565e948a9a87e0f39 (31 Oct 2026). Licence: GPL-3 (the files in this folder stay under it).
`message2.R` and `validate.R` are copied unchanged, because `twolines()` calls functions defined in them.

`original/twolines.R` is the file as published. `twolines.R` differs in two lines (196 and 564), found on 1 Dec 2026:

    - gam.f <- paste0(format(nox.f), "+", sx.f)
    + gam.f <- paste0(paste(format(nox.f), collapse = " "), "+", sx.f)

Why: `format()` splits a long formula over several lines, so with more than a handful of covariates `gam.f` became a
character vector, the smoother term was pasted onto each line, and `as.formula()` kept only the first line. The
covariates on later lines were silently dropped from the GAM that sets the Robin Hood breakpoint (R warns that
formula() of a character vector is deprecated, nothing more). Our models carry fixed effects as many dummy columns, so
this would have changed the breakpoint. Example, R 4.3.3: with tenure and ten company dummies, `format()` returns three
lines and the GAM keeps only tenure and four dummies. The fix joins the lines first; nothing else changes.
We intend to report this to the package's author.
