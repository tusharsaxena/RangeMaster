# Test and sim mode re-look, 2027-01-01, second run: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release
chain, on `feat/2026-12-30-pre-release` at 8ac431f. Read-only on addon code.

- **Why a new run:** 4d65070 (the debug check's DC-1 to DC-3) changed `modules/` after `docs/test-sim/2027-01-01/`.
- **Scope:** the delta `git diff f43ef1d..8ac431f` only. The inventory and matrices of `docs/test-sim/2027-01-01/`, and
  of the bundles behind it, stand for everything else and were not walked again.
- **Standard:** v2.154.0 (2026-12-31), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (e0d5927), the same commit the last bundle read.
- **Vendored library:** LibKa0s v1.152.0 (root `CLAUDE.md`), unchanged.
- **Clients:** `retail+forever`.
- **Open answers or questions of this step:** none.

## 1.1 What changed that the modes draw or play

| Change | Commit | Effect on Test mode, the unlock or the sweep |
|---|---|---|
| `followSpec` logs why a band set stays through a spec change (`modules/BandSetChoice.lua`) | 4d65070 | None. By reading, the set it picks is the same: the checks moved into `whyStays`, and only the log line is new. |
| A set turned into the spec's own in place is one log line, not two (the same file) | 4d65070 | None. |
| The report says whether the set follows the spec (`Choice.FollowText`, `modules/Diagnostics.lua`) | 4d65070 | None. It writes nothing and no mode calls it. |
| The two checklist records, the docs sync and the closed debug plan | 4402ae1, ab6a0f3, e94345d, 8ac431f | None: documents only. |

## 1.2 The inventory of test and sim data

`modules/Preview.lua`, `modules/Sim.lua` and `modules/Container.lua` did not change, and neither did any sample, step or
scenario. Groups A to H are as `docs/test-sim/2027-01-01/01_INVENTORY.md` lists them, with two differences:

- **F. Suites.** Two cases joined `tests/test_debug_login.lua` in 4d65070. Neither turns a mode on.
- **G. Smoke rows.** BANDS-48 gained the log line and the report's wording. Its Result is blank, as are MODES-18 and
  MODES-19.

## 1.4 and 1.5 The client split, secret values and combat

Unchanged. No game content was added, and no combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 139 files |
| `lua tests/run.lua`, and with `--jobs 4` (Retail) | 1084 passed, 0 failed, 1 skipped, both |
| the same two under `KA0S_KIT_CLIENT=forever` | 1084 passed, 0 failed, 1 skipped, both |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 25 passed |
