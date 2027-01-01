# Test and sim mode re-look, 2027-01-01, second run: coverage

Only what 4d65070 touched. The matrix of `docs/test-sim/2027-01-01/02_COVERAGE.md` stands, with its two gaps closed in
f43ef1d.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| N3 | The band set moving on a spec change (Retail) | T | U | S (a real change under a running sweep) | `test_modes_follow_a_spec_change`, passing after 4d65070 | BANDS-47 (live) |
| N4 | Why a set stays through a spec change: a debug log line and a line of the report (Retail) | n/a (a) | n/a (a) | n/a (a) | `tests/test_debug_login.lua`, `tests/test_diagnostics.lua` | BANDS-48 |

(a) Log and report text, drawn on no display. A step cannot play it either: the spec is the character's own and the
assignment is saved data. `docs/known-limitations.md` has that reason since f43ef1d.

On WoW Forever both rows are `n/a`, because it has no specs.

## The standards check (v2.154.0)

`preview-mode` is the text the last bundle graded, and no preview or simulator code changed, so its results stand. Under
*Kept current at every release*: coverage gained no uncovered row, and the delta touches no id (currency) and no field a
renderer reads (fidelity).
