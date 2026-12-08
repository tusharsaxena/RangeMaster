# RangeMaster v0.1.0: execution plan (2026-12-08)

The work lands on the current feature branch `feat/2026-12-08-collection-sweep` unless the owner says
otherwise (versioning-git). Nothing is committed, merged or tagged without the owner's go-ahead.

## Milestones

### M1: the High fix (F-001)

- **Done when:** L-1 has landed with its two `tests/test_disabled.lua` cases, both suites (Retail and
  Forever) are green, and `docs/test-cases.md` and the badge read 902.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1.1 | lua-fixer | F-001 / L-1 | `modules/Visibility.lua`, `core/LifecycleSetup.lua` |
| T1.2 | test-author | F-001 / L-1 | `tests/test_disabled.lua`, `docs/test-cases.md`, `README.md` (badge) |

### M2: small fixes and wording (F-005, F-006, F-007, F-008, F-010, F-011)

- **Done when:** L-5 to L-8 have landed, the suites are green, lint is 0/0, and the inventory and badge
  have moved for L-7's case.

| Task | Role | Implements | Files |
|---|---|---|---|
| T2.1 | ux-cleanup | F-006 / L-6 | `settings/Slash.lua`, `locales/enUS.lua`, `README.md` |
| T2.2 | ux-cleanup | F-010 / L-8 | `core/Database.lua`, `locales/enUS.lua` |
| T2.3 | lua-fixer | F-008 / L-7 | `modules/Container.lua`, `tests/test_container_render.lua` (or its L-4 successor), `docs/test-cases.md`, `README.md` |
| T2.4 | lua-fixer | F-011 / L-8 | `modules/FramePicker.lua` |
| T2.5 | lint-cleanup | F-007 / L-8 | `.luacheckrc` |
| T2.6 | doc-writer | F-005 / L-5 | `docs/performance.md` |

### M3: renderer back under the release gate (F-002, F-004)

- **Done when:**
  - L-2 to L-4 have landed.
  - The scratch complexity run (`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`)
    prints 0 warnings.
  - `tests/perf.lua` shows no new allocation in `render.*` within the run.
  - The suites are green and the inventory has been regenerated.

| Task | Role | Implements | Files |
|---|---|---|---|
| T3.1 | test-author | F-004 / L-4 | `tests/test_container_render.lua` → plus `tests/test_container_plates.lua`, `tests/test_container_layout.lua`; `docs/test-cases.md` |
| T3.2 | test-author | F-002 / L-2 (characterization) | `tests/test_container_layout.lua` |
| T3.3 | lua-refactorer | F-002 / L-2, L-3 (renderer) | `modules/Container.lua` |
| T3.4 | lua-refactorer | F-002 / L-3 | `modules/Range.lua`, `settings/Containers_Display.lua`, `tests/wow_mock.lua` |

### M4: upstream and re-vendor (F-003, F-009): cross-repo handoff

- **Done when:**
  - U-1 is released in LibKa0s with Sim minor 7 and SimPanel minor 12.
  - RangeMaster has re-vendored that tag in its own commit, with the provenance line bumped and
    `tests/test_vendor_sync.lua` green.
  - L-9 has landed in the commit after the re-vendor.
  - Class 2 of the cross-addon pass prints one line.

| Task | Role | Implements | Repo / files |
|---|---|---|---|
| T4.1 | library-author | F-003 / U-1 | **LibKa0s**: `LibKa0s/Sim.lua`, `LibKa0s/SimPanelRender.lua`, its tests and docs |
| T4.2 | revendor | F-009, F-003 / U-2 | RangeMaster: `libs/LibKa0s/`, `tests/_kit/` (whole-folder copy), `CLAUDE.md` provenance line |
| T4.3 | lua-fixer | F-003 / L-9 | RangeMaster: `modules/Sim.lua` |

## Critical path and concurrency map

- **`modules/Container.lua`:** T2.3 and T3.3 both touch it, so **serialize, T2.3 first**. L-7's guard
  then moves into T3.3's `reportBand` helper rather than being written twice.
- **`tests/test_container_render.lua`:** T2.3 and T3.1 both touch it, so **serialize**. Either T2.3 goes
  before T3.1, or T2.3's case lands in the post-split file.
- **`docs/test-cases.md`, `README.md` badge:** T1.2, T2.3 and T3.1 all touch them, so **serialize**.
  Each regenerates both in its own commit.
- **`locales/enUS.lua`:** T2.1 and T2.2 both touch it, so **serialize** (or do them as one task).
- **`README.md`:** T1.2 (badge) and T2.1 (the changelog row) both touch it, so **serialize**.
- **Parallelizable:** T1.1 with T2.4, T2.5 and T2.6 (disjoint files), and T3.4 with T3.1 and T3.2.
- **T4.1** runs in LibKa0s in parallel with M1 to M3. T4.2 waits for T4.1's tag, and T4.3 waits for
  T4.2.

## Checkpoints

1. **After M1:** the owner runs `03_SMOKE_TESTS.md` L-1 (Retail and Forever) before anything else lands.
2. **Before M3:** characterization cases (T3.2) are green on the unrefactored code, and the owner
   confirms before the refactor starts.
3. **After M3:** a scratch complexity run shows 0 warnings, the perf scenarios are compared within a run,
   and L-2/L-3 are smoke-tested.
4. **Before T4.2:** the LibKa0s release tag exists and its own gate is green.

## Commit strategy

One commit per task, in the order above. Each runs the green gate (both suites, `luacheck`, seeds
pytest), and the inventory and badge move in the commit that moves the count.

- `RV-RM-01: Visibility stands up from the client after a stand-down taken in combat (F-001)`
- `RV-RM-02: Tests for the in-combat hold released out of combat (F-001)`
- `RV-RM-03: /rm pick help and README say point and press Enter (F-006)`
- `RV-RM-04: Migration failure line no longer promises untouched settings (F-010)`
- `RV-RM-05: Steady reads report no placeholder band to the band sounds (F-008)`
- `RV-RM-06: FramePicker.Stop clears its callbacks (F-011)`
- `RV-RM-07: Drop two unused luacheck globals (F-007)`
- `RV-RM-08: performance.md states the rule-path ratios per client (F-005)`
- `RV-RM-09: Split the container render suite by topic (F-004)`
- `RV-RM-10: Characterization cases for container layout (F-002)`
- `RV-RM-11: Split Instance:Layout, Paint and Render along their decisions (F-002)`
- `RV-RM-12: Split Range.Near, paintTile and the mock factory (F-002)`
- `RV-RM-13: Re-vendor LibKa0s <tag> (F-009, F-003)`: a whole-folder copy, its own commit
- `RV-RM-14: Sim panel pinned through the library's close = false (F-003)`
