# Test and sim mode re-look, 2026-12-09: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, with the fix list's recommendations.** The run lead made this call on the owner's
behalf, under the owner's ruling in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that
this run executes each addon's test-and-sim fix list with the run lead approving. Recorded 2026-12-09,
before any addon code changed, on branch `feat/2026-12-09-addon-polish` (the run's branch, which takes
precedence over a `feat/<date>-test-sim` branch). The owner reviews this bundle and the smoke rows before
merge, and can reverse any call below.

The four open decisions of 03_FIX_LIST.md, answered:

| ID | Question | Answer |
|---|---|---|
| D1 | TS-2: conform or ratify a deviation? | **Conform.** preview-mode's refusal list is a MUST and names the instance and the group. The library document's looser wording is already a gap row (`plan-data/gaps/RangeMaster.md`); the fix does not wait on it. |
| D2 | TS-5: a sweep step or a `/rm test unknown` state word? | **A sweep step.** The box and the launcher drive Test mode and cannot pick a state; the step needs no slash grammar. |
| D3 | Which rows to take now? | **All six**, TS-1 to TS-6. |
| D4 | TS-5: where does the unknown step go? | **At the end, before `end`.** The walk out and back stays unbroken, and no second out-of-range chime is added. |

## Claude's calls

- **One refusal, two callers.** `NS.Sim.Refusal()` (modules/Sim.lua) holds the simulator's world rules in
  one order: combat, Test mode on, an instance, a group. The descriptor's `refusal` is that function, so the
  library reads it inside `seam:Live` on every library route (`/rm sim start sweep`, the panel's Start,
  `restart`). `startRefusal("sim")` in core/RangeMaster.lua asks it after its own stand-down check, so the
  mode routes (the box, the launcher, `/rm sim`, `/rm sim on`) print the same line. Test mode's own
  refusals are unchanged: the instance and group rules are the simulator's alone.
- **The instance and group reads are Compat members** (`NS.Compat.IsInInstance`, `NS.Compat.IsInGroup`),
  read at call time with the global looked up then, each answering a plain boolean, false where the
  client lacks the API (MultiMeters' shape). The simulator's seam stays empty: nothing it plays reads them.
- **TS-3's launcher refresh is the menu's own.** The LibKa0s launcher reads `isSimMode` each time its
  menu opens, so `panel.onShown` refreshes the settings panel only. The row and the launcher both read
  `NS.SimShown()`.
- **TS-3's toggle.** `NS.ToggleSimMode` (the box's and the launcher's set) branches on what shows: a
  running session turns Sim mode off; an idle panel alone is hidden; otherwise the bare `/rm sim` runs
  as today and starts the sweep. `/rm sim [on|off]` keeps reading the mode, not the panel, so a typed
  `/rm sim` over an idle panel still starts the sweep.
- **TS-4's extra yard merges in order and dedups.** `Sim.EXTRA_YD = { 7 }` is merged into both legs, and
  a yard the step walk already lands on is not added twice (the 1 yd walk in the dead-zone case keeps
  its 45 steps).
- **TS-5 resets with the distance.** The unknown flag is cleared in `prepare` and `OnStop`, beside the
  distance, so a stopped or restarted sweep never leaves the fake range unknown.
- **Commits.** This plan first, then one commit per fix in the order TS-1, TS-2, TS-3, TS-4, TS-5, then
  TS-6 with the housekeeping. Every commit updates this ledger.
- **Side finding S-1** (`docs/settings-rework/` missing from the Documentation map's frozen stores) is
  left alone, as 03_FIX_LIST.md says, and recorded as a side-findings row in Ka0sAddonsCommonTasks
  `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/RangeMaster.md` (this run makes no GitHub writes).

## Rows left for later

None. All six rows are taken.

## Ledger

Gate at the last fix, both kit profiles: luacheck 0 warnings / 0 errors in 121 files; `lua tests/run.lua`
926 passed, 0 failed, 1 skipped (Retail and `KA0S_KIT_CLIENT=forever`); `tools/seeds` 23 passed. The
case count moved 920 to 926 (`docs/test-cases.md` and the README badge regenerated). Smoke rows owed:
MODES-4 (amended, Result cleared) and MODES-10 to MODES-14, every Result blank.

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | A sim is refused while Test mode is on, on every route | done: the route case was red before the fix (the sim started over Test mode); `test_modes` and `test_disabled` cases that turned both modes on now start each alone; MODES-10 added, MODES-4 amended with its Result cleared | e2612ab |
| TS-2 | A sim is refused in an instance or a group | done: the refusal case and the Compat members case were red before the fix (the sweep started; no such members); shims 21 and 22 in `docs/compat-layer.md`; MODES-11 added | 88c17f0 |
| TS-3 | The Sim mode box and the launcher entry follow the idle panel | done: the idle-panel case was red before the fix (no refresh on the show, the box read unticked); `NS.SimShown` read by the row and the launcher, `panel.onShown` passed; MODES-12 added, MODES-9 unchanged | 7fed678 |
| TS-4 | The sweep walks a 7 yd step out and back | done: the dead-zone case was red before the fix (DEAD never drawn); `test_sim_sweeps_bands` moved to 24 steps and the band-rule sequence gained band 2 twice; MODES-13 added, MODES-6 keeps its text and sign-off | 1fff2f9 |
| TS-5 | The sweep ends on an unknown step | done: the unknown case was red before the fix (no such step); `test_sim_sweeps_bands` moved to 25 steps with a trailing `unknown` band and its sound count held at 8, the band-rule sequence gained a trailing `unknown`; MODES-14 added | 9e7bca3 |
| TS-6 | The scenario list says why the other event-driven features have no step | done: doc and comment only (no case owed); `docs/known-limitations.md` names the five features and their reasons, `modules/Sim.lua`'s scenario comment points there; `docs/test-sim/` registered in the Documentation map | c05701c |

## Gap triage follow-up (standard v2.129.0, LibKa0s v1.130.0)

The run lead's triage (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`) named this addon in
these clusters. Each consumer note, closed against the released rule:

| Gap | Consumer note | Outcome here |
|---|---|---|
| G-02 | Re-check the refusal covers combat, an instance and a group | Nothing owed. `Sim.Refusal` refuses all three on every route (`modules/Sim.lua:171-174`), since TS-2. No doc here copies the stale Sim API text (slash-only, the title marker, per-host world rules, a library-absent copy of the rows) |
| G-03 | A host whose engine reads no group or instance state MAY waive those refusals | Not taken. The condition looks met (the range engine reads target, focus, pet, mouseover and nameplate units, no party, raid, group-type or instance state, and the simulator sends nothing), but the waiver is a host's option, and TS-2's refusals were approved in this run. Dropping them is the owner's call, recorded as a side finding |
| G-21 | `close = false`; re-check at re-vendor | Done at the v1.130.0 re-vendor, B4 (`cc6c4f3`): `close = "session"` |
| G-22 | Optional: drop hand-threaded Kit and secret members | Done at the v1.130.0 re-vendor, B5 (`b7e8ff4`) |
| G-23 | Name both stores in the Documentation map | Done at the v1.130.0 re-vendor, B6 (`4c56a54`) |
| G-48 (late row) | The unlock-is-preview Exception and a simulator's test-mode refusal | Nothing owed. Test mode here is its own mode, independent of the lock, so the Exception does not apply |
