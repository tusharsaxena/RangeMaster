# Candidates: LibKa0s v1.140.1 -> v1.141.0

Sources: `CHANGELOG.md` v1.141.0 block; `docs/api/ForeverDB/version-11.4.3.1-docs.md` (`Since` marker on
`IsToy`); `git -C ../LibKa0s log --oneline v1.140.1..v1.141.0`.

- **Class A (delivered):** none. No file this addon loads moved a minor (01_DELTA 3c).
- **Class B:** none. The one new surface, `ForeverDB.IsToy(itemID)` (CHANGELOG v1.141.0, "Toys in
  ForeverDB"), lives in a Forever-only major this addon does not load.
- **Class C:** ForeverDB (with the new ForeverDBSpots). Settled: this addon has no ForeverDB reader
  (`docs/revendor/2026-12-20-v1.137.0/03_DECISIONS.md:11`, "C1: not applicable (no ForeverDB reader)"),
  and `LibKa0s forever: no.` stands. The new version changes no premise: `IsToy` answers a toy question
  RangeMaster never asks. Not offered.

Recommendation: nothing to adopt.
