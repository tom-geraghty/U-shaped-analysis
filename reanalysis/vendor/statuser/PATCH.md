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
Rechecked 1 Dec 2026 from a fresh script against the unmodified file:
- Still present in 0.4.1 on CRAN and in the author's development repo (github.com/urisohn/statuser, commit e623f44).
- The trigger is the length of the formula once x is removed, not a count of covariates: with R's default deparse width
  it splits above about 65 characters. An ordinary model such as `y ~ x + age + gender + tenure + education + department
  + team_size + shift` already loses `shift`.
- The only signal is R's generic deprecation warning ("Using formula(x) is deprecated when x is a character vector of
  length > 1"), which says nothing about a dropped variable. Current R-devel source behaves the same way.
- Size: in two simulated datasets the breakpoint moved from 6.21 to 6.27 and from 6.14 to 6.27, and the test's verdict did
  not change. So it is a correctness bug whose effect depends on the data; we have not shown it changes conclusions.
- Separately, `twolines()` stops with a contrasts error when a covariate is a factor or character, which is why our code
  passes fixed effects as numeric dummies (and so makes long formulas).
Reported to the author by email, 1 Dec 2026.
