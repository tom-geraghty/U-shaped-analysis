# Study 2: are ratings spread evenly within each unit? (EXPLORATORY, 17 December 2026)

Script `run/s2_quota_check_2026-12-17.R`, committed (c2822ae) before it ran; the first run stopped while binding the
per-unit table (five categories against four), fixed in 2711949 and run again; the summary lines were identical.

Overall the ratings are spread almost evenly: in-role 59 / 54 / 64 / 57 / 50 of 284 nurses (1 to 5), service
76 / 74 / 74 / 77 of 301 (1 to 4), across 58 units of about five rated nurses each.

A quota set unit by unit would make unit means nearly equal, so they would vary less than if the same ratings were
dealt out at random to units of the same sizes. They do not:
- In-role: SD of unit means 0.797, against a median of 0.680 (95% range 0.562 to 0.796) under random allocation;
  only 2.3% of random allocations vary as much. Units differ more than chance, not less.
- Service: 0.519 against 0.538 (0.445 to 0.631); about what chance gives.
- Only five units have ten or more rated nurses; none of their spreads differs from even (chi-square, simulated p).
- Unit mean safety and unit mean rating correlate .28 (in-role) and .12 (service).

Reading. There is no sign of a quota applied ward by ward. The even spread is across the hospital as a whole. If it
comes from a hospital-wide quota or a conversion to ranks, the scale still runs out at both ends (the top fifth all
get a 5 however far ahead they are), which flattens the relationship at both ends; but high-safety wards are not
forced to hand out middling marks. The data cannot say which, so it stays a question for the authors.

Added 18 December 2026 (exploratory). The sentence above overstates the flattening. A synthetic check
(`newsletter-figures-stata/draw_quota.py`) gives performance a straight-line link with safety and then grades it to a
hospital-wide quota of a fifth per grade. With a link as weak as this study's (r = 0.19; the published correlation of
safety with in-role ratings is 0.187) the average rating at the top of the safety scale is 3.52 against 3.54 for a
straight line, so the quota barely changes the shape. The flattening is marked only when the link is strong (r = 0.8:
4.93 against 5.94). A quota remains a fair question about what the ratings mean, but it is not a likely cause of a dip
at the top here.
