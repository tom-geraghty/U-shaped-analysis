# Hybrid test: departures from PLAN.md and things to know

Written 5 December 2026, after the run.

1. **The file.** `Replication Package.zip` was supplied by Tom, because this workspace cannot reach
   Zenodo. Its md5 matched the record (f1bdbd18f5ea311ebcc9380018423748).
2. **The safety score.** The dataset has three safety items (ContinuousImprovementPS1 to PS3), so the
   three-or-five question in the plan did not arise. Their mean passed the advance check exactly:
   161 teams, mean 5.542, SD 0.661, skewness -0.80 (published 5.54, 0.66, -0.80).
3. **One extra thing was looked at before the run.** The file also has a ready-made column called
   PsychologicalSafety. Its mean, SD, skewness and correlation with our score were printed
   (-0.30, 0.38, -0.73, r = .77). It is on a different scale and looks like a model-based factor
   score. It was not used. The plan's rule (the mean of the items) was followed.
4. **No code test.** The script was run once, as planned, with no trial run and no changes.
5. **The plan's two plots.** Drawn after the run (typical = run 95, worst = run 27 of the 200
   straight-line datasets at 10%). The figure and the points behind it show the real safety scores,
   which are under CC BY-NC-SA 4.0, so both are kept out of this repository. The figure is in the
   summary document, with the dataset credited. `run.R` says how to rebuild the scores from Zenodo.
6. **Scale range.** The plan did not say what the response scale was. Scores run from 2.83 to 6.92,
   which fits a 1 to 7 scale. We looked for confirmation on 5 December 2026 and found none: the paper
   (arXiv 2301.12954) does not state the response scale, and the data file carries no answer labels
   for the three items. So the drafts give the range of the scores and do not name a scale.
