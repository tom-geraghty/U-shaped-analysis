# Hybrid test: open workplace survey data we could use

Written 5 December 2026. A first look, from two web searches and the record pages only.
**Nothing has been downloaded or opened.** The plan is in PLAN.md.

## What the test needs

Real predictor scores from a workplace survey: a multi-item Likert composite, with its real
skew, ceiling and clustering in teams. We would keep the predictor as it is and attach a synthetic
outcome with a known shape (straight line, rise then flat, real fall). Then run the paper's method.
The outcome in the dataset is not used, so the dataset need not measure performance.

## Candidates

| Dataset | Where | Level | Size | Licence | Fit |
|---|---|---|---|---|---|
| Verwijs and Russo, diversity, conflict and psychological safety in Agile teams | zenodo.org/records/7537784 (a newer version exists) | Team means per item. Individual responses not included | 161 teams, from 1,118 respondents | CC BY-NC-SA 4.0 | Chosen for the first test: see PLAN.md. Latest version is record 10092333. Team level only. The scale is called psychological safety but is adapted from the DLOQ Inquiry and Dialogue scale, not Edmondson's (paper, arXiv 2301.12954) |
| Verwijs and Russo, Agile scaling approaches | zenodo.org/records/8396487 | Team means per item | 4,013 teams, from 15,078 respondents | CC BY-NC-SA 4.0 | Large. Not yet checked whether it has a psychological safety scale |
| Verwijs and Russo, a theory of Scrum team effectiveness | zenodo.org/records/6905812 | Team means per item | 1,978 teams, from 4,940 respondents | Not checked | As above |
| Sijbom and Grutterink, participative leadership and workgroup commitment, Study 2 | osf.io/3f8vu | Employees in workgroups | 206 employees, 54 workgroups | Not stated on the page we read | Individual level and nested, which is what we want. Small. No psychological safety scale that we know of |
| Lasser, Mol and others, STAIRCASE researcher mental health survey | Journal of Open Psychology Data, 14, 1, doi 10.5334/jopd.136 | Individuals | Not checked | Paper is CC BY 4.0; data licence not checked | Workplace survey of researchers. Nesting and scales not checked |

## What is not open

Castro, Englmaier and Guadalupe (over 1,000 teams, over 7,000 employees, psychological safety
measured twice) would be the best fit by far. We found the working paper only, and no data deposit.

## Where this leaves us

- The first Zenodo set is the only one we know has psychological safety scores, and it is at team
  level. That suits a team-level or unit-level analysis. It does not give employees within teams.
- The OSF set gives employees within workgroups but is small and may have no safety scale.
- Still to do before a plan: open each record's codebook (not the data) to confirm the scales;
  check the two unchecked licences; search OSF and Zenodo directly, which web search covers poorly.
- The non-commercial licence on the Zenodo sets: Tom confirmed on 5 December 2026 that this use is fine.
  It is research, and nothing is being sold. Any reuse must credit the authors and keep the same licence.
