# 04 Execution plan (RangeMaster): LibKa0s v1.113.0 -> v1.124.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, branch
`feat/2026-12-01-revendor-libka0s-v1-124`. Git is the state: an item is done when a commit whose
subject starts `<ID>: ` exists on the branch.

| Order | Item | Milestone | What | Depends on | Smoke |
|---|---|---|---|---|---|
| 1 | RV124-RM | M1 | Re-vendor LibKa0s v1.113.0 -> v1.124.0 (blockers: kit suite `test_toc_paths`, the Options parity case ignores the five IconChooser members) | - | SM-01 |
| 2 | RV124A-RM | M2 | Clear-win adoptions `shownwhen-all` (the Frame name row on an `all` clause) and `tooltip-showlines` (the element tick's tooltip on `ShowLines` / `HideFor`); this bundle's 02-05 land with it | RV124-RM | CONT-15, CONT-16 |
| 3 | PS-RM | M2 | DragHandle place spec on the unlock handle and the TEST/SIM strips (#120), per the lead's PS-* detail rulings | RV124A-RM | SM-PS |
| 4 | SD124-RM | M3 | Comprehensive sync-docs (includes the `settings/BandSets.lua:21-23` comment) | M2 | - |

Each item: characterization tests first (asserting what is drawn or stored), then the new-behaviour
test, then the adoption. Gate per commit: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua
tests/run.lua` and `KA0S_KIT_CLIENT=forever` both 0 failed, `pytest tools/seeds`, the 1500-line cap,
`tests/perf.lua`; `docs/test-cases.md` regenerated and the README badge in step.
