# Test and sim mode re-look, 2026-12-26: fix list

Phase 2a, the proposal. Nothing here has been executed. Matrix rows refer to `02_COVERAGE.md`.

## Coverage now

No data set, scenario, step or sample changed since `2.1.0-release`; the TS2 rows of 2026-12-16 all landed and hold
(the gate is green: 1005 passed, 0 failed, 1 skipped on both clients; luacheck 0/0). The release's one change that
meets the modes is **IDLE** (e5766ad): the first-run preset picker, a test-mode flavor that unlocks the containers
and previews Simple, now opens 5 s after world entry instead of inside `OnEnable`. That moves it into a window where
the player can already have started the sweep or Test mode, and nothing guards either meeting (I2, I3). The icon crop
(I4) draws through every mode already.

Five rows, the same on Retail and WoW Forever: 2 drawn (T/U/S), 1 K only (timing), 2 `—`.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test (red under) | Smoke | Clients | Effort |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | **P2** | **The preset picker's preview starts under a running sweep.** The first-run picker (idle job, `core/RangeMaster.lua:59-70`) and `/rm preset` (`settings/Presets.lua:704-710`) open while Sim mode runs; Test mode is refused, but `Presets.BeginPreview` (`modules/Presets.lua:288-297`) builds Simple into the profile under the sweep's cyan strip, and the picker claims "in test mode". RM refuses Test mode itself in that state (`core/RangeMaster.lua:329-331`), so the flavor should be refused too. IDLE made it reachable with no act of the player's. | I2 | **standard-adjacent refusal** (the addon's own mode rule) + a suite case + a smoke row | `settings/Presets.lua` (`NS.ShowPresetPicker`: refuse while `NS.IsSimMode()` with one gray line naming `/rm sim stop`); `core/RangeMaster.lua` (the idle job: while a sweep runs, wait for its stop, e.g. re-check on `MODE_CHANGED` sim off, rather than skip, so the first run is still offered once); `tests/test_settings_presets.lua`; `docs/smoke-tests.md` | `test_settings_presets`, "[TS-1] the preset picker never opens under a running sweep; the first-run one waits for its stop". (a) Start the sweep, call `NS.ShowPresetPicker()`: nil, one gray line, no `Presets.IsPreviewing()`, the profile's containers unchanged. (b) Queue the first-run job, start the sweep, `Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)`: no picker; stop the sweep: the picker shows once. Red under today's code: (a) the picker shows and `Presets.IsPreviewing()` is true; (b) it shows at the idle run. | **PRESET-7** (new), Retail then Forever: on a new character (the idle first-run showing; a new profile asks at once instead), type `/rm sim` within 5 s of the world loading. The sweep plays; no preset picker appears over it; stop it, and the picker appears. Also `/rm sim`, then `/rm preset`: one gray line, nothing previewed. Results blank. | Retail, Forever | S |
| TS-2 | P3 | **The first-run picker turns off a Test mode the player started.** If the player ticks Test mode in the 5 s before the idle job, the picker's close (`settle` -> `testMode(false)`, `settings/Presets.lua:287-288`) ends it. The picker should put the mode back as it found it (as the skin picker does under skinning-§10). | I3 | suite case + a small fix in `settle` (remember `NS.IsTestMode()` at open, restore it at close) | `settings/Presets.lua`, `tests/test_settings_presets.lua` | `test_settings_presets`, "[TS-2] a picker opened over Test mode leaves it on at its close". Test mode on, show the picker, Not now: `NS.IsTestMode()` still true. Red under today's code: false. | Folded into **PRESET-7** as a step: tick Test mode within 5 s of login; when the picker comes, close it with Not now: Test mode stays on. | Retail, Forever | S |
| TS-3 | P3 | **Docs.** `docs/scope.md` / `docs/data-flow.md` name the picker's refusal under a sweep and its wait; `docs/smoke-tests.md` index and *Pending sign-off* gain PRESET-7; `docs/test-cases.md` and the README badge regenerated (1005 -> 1007). | all (doc) | doc | the files named | none | none | Both | S |

No data change, no state word and no new scenario are proposed.

## Trade-offs, and the choice made

- **Refuse or stop the sweep.** The picker could stop the sweep and go on. Refusing matches how RM already orders the
  two modes (Test mode refused while Sim runs) and never ends a session the player started; the first-run picker
  then waits for the sweep's stop so it is still offered once.
- **Wait or skip at the idle moment.** Skipping would lose the first-run offer for the session; waiting costs one
  `MODE_CHANGED` listener that drops itself.
- **A scenario or a case.** The collision is not something to watch; a case plus a smoke row.
- **Test churn.** Two new cases; no existing case moves.

## Side findings (reported, left alone)

- **Carried from 2026-12-16, S-1:** `docs/smoke-tests.md`'s ANCHOR results table and `## Pending sign-off` drift from
  the owner-marked rows. A smoke-record pass owns it.
- **Carried, S-2:** `modules/Anchors_Frame.lua:58`'s debug line ("hidden until it appears") while a preview shows the
  container. Debug-console only.

## Upstream items

- **Carried from 2026-12-16 (enhancement):** the fader has no completion callback; TS2-2 hooks the root's `OnHide`
  locally. Not filed yet, as far as this bundle can see; still optional.

## Deferred carry-overs

None. Every row of 2026-12-09, 2026-12-14 and 2026-12-16 landed.

## Open decisions (for the lead or the owner)

1. **TS-1: refuse, or stop the sweep?** Recommended refuse, with the first-run picker waiting for the stop.
2. **TS-2: take it now?** Recommended yes; it is a two-line fix with its case, and it touches the same file as TS-1.
