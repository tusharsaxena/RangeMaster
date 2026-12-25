# Test and sim mode re-look, 2026-12-26: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, all three rows (TS-1, TS-2, TS-3).** The owner asked for the test and sim data of every
roster addon to be regenerated before the 2026-12-26 release and said "use your best judgement for this, dont
wait for my approval". The run lead's rulings under that go-ahead are recorded in Ka0sAddonsCommonTasks
`docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: RangeMaster takes TS-1 (refuse the picker during a sweep), TS-2
and TS-3; nothing is deferred. The work runs on `feat/2026-12-26-release`, the run's branch.

The two open decisions stand as recommended: TS-1 refuses (it never stops the sweep), with the first-run picker
waiting for the sweep's stop; TS-2 is taken now.

## Claude's calls

- **The wait lives in `NS.MaybeShowPresetPicker`, not in the idle job.** Every first-run showing goes through
  it (the idle job and a profile event alike), and it already holds a showing through combat. A running sweep
  now holds it the same way: a one-shot `MODE_CHANGED` target waits for sim off, and the showing runs a frame
  later on the same timer the combat hold uses, never inside the stop's own dispatch. The hold counts as
  `NS.PresetPickerHolding()`, so the skin picker waits behind it, and `dropHold` (the stand-down, every
  profile event) drops it.
- **The refusal's words:** "cannot open the preset picker while Sim mode runs; /rm sim off ends it". The fix
  list named `/rm sim stop`; `/rm sim off` is the mode's own writer (`settings/Slash.lua`'s `runSim`), the
  same path the Master controls row takes, so the line names that.
- **TS-2 restores what the picker found.** `openUnlocked` records `NS.IsTestMode()` as `state.testAtOpen`;
  `settle` sets Test mode back to it. A picker opened with Test mode off still turns it off at its close, as
  before.
- **Smoke:** one new row, PRESET-7, carrying both TS-1 and TS-2, with its Results blank, and a *Pending
  sign-off* row. No existing row's steps change, so no sign-off is cleared.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS3-1 + TS3-2 + TS3-3:` commit on `feat/2026-12-26-release` |
| TS-2 | done | the same commit |
| TS-3 | done | the same commit (docs/data-flow.md, docs/slash-dispatch.md, docs/smoke-tests.md, docs/test-cases.md and the README badge 1005 -> 1007) |

## Left for later

Nothing from this fix list. The side findings S-1 and S-2 and the optional fader-callback upstream item stay as
03_FIX_LIST.md records them.
