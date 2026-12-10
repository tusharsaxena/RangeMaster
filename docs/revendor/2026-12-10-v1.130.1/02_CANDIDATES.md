# 02 Candidates: LibKa0s v1.130.0 -> v1.130.1

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (four commits, 01 3a), the
CHANGELOG `## v1.130.1 — 2026-12-10` block, and the `Since` markers of every major whose minor moved. No
major's minor moved (01 3c), so there is no `docs/api/<Major>/` document to diff; the one changed contract is
the kit's, `docs/api/testkit/version-74-docs.md` against `version-73-docs.md`.

## Class A: delivered on the re-vendor alone

- **A1. Kit revision 74: the runner reads perf rows wider than five columns.** CHANGELOG v1.130.1, *The runner
  reads perf rows wider than five columns (SF-LIB, KC-AT-1)*; `docs/api/testkit/version-74-docs.md`, *What
  changed*. `tests/_kit/run-automated-tests.sh` now counts a row with more than five fields when every field
  from the third on is a number, and tables it as wide as its widest row. This addon's `tests/perf.lua:352-354`
  prints five columns, so its runs read exactly as before ("A five-column table renders byte for byte as
  before"). Nothing to wire. Recorded as delivered, not offered.

## Class B: host change required

None. v1.130.1 adds no descriptor field, public surface, row type or seam. The kit 74 page: "No file is added
or removed, no kit suite is added, removed or renamed, and no public member moves."

## Class C: whole-module adoption

None new. No major is added in this range (`LibKa0s.xml` unchanged), and the unwired majors in the payload
(Callout, WaypointArrow and the rest 01 3e does not list) carry no change here that moves any earlier
premise.

**Candidates offered: 0.**
