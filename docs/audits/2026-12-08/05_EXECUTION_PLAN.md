# 05 — Execution plan: Ka0s Range Master

Ordered, checkable steps keyed to `02_DEVIATIONS.md`. Gate after every code step: `lua tests/run.lua` and
`KA0S_KIT_CLIENT=forever lua tests/run.lua` (both green), `ka0s-bounded luacheck .` (0/0),
`python3 -m pytest -q -p no:cacheprovider tools/seeds`. Counts here match `02_DEVIATIONS.md`: 12 roots
(10 Low, 2 Info), 15 including dependents; 8 MUST roots, 10 including dependents.

## Sprint 1 — code (RM-16, RM-15, RM-15a)

- [ ] **RM-16** `modules/FramePicker.lua`: `C_Timer.After(0, …)` → held `C_Timer.NewTimer(0, …)` handle,
      canceled in `stop()`. Add the same-frame Escape-then-disable case to `tests/test_disabled.lua` step 4.
- [ ] **RM-15** characterization test: a drag stores the four `container.anchor.*` values; then route
      `NS.CM.SetPosition` / `ResetPosition` through `CM.SetField` (or `NS.SetByPath`) with the row validation;
      add the out-of-range drag case.
- [ ] **RM-15a** name `SetPosition` and `ResetPosition` among the container writers (hub, or `docs/schema.md`
      after Sprint 3's spill).

## Sprint 2 — conformance suite (RM-03)

- [ ] Step 1/3: LibRangeCheck `CHECKERS_CHANGED` in the baseline and in the empty set, through `disable()`,
      with a `-- red under:` line.
- [ ] Step 6: fire the cast-bar `OnShow`/`OnHide` hooks and `SettingsPanel`'s `OnHide` while disabled (three
      zeros), and assert stand-up re-places the cast-bar instance.
- [ ] Step 7: dispatch `/rm debug diagnostics` while disabled.
- [ ] Regenerate `docs/test-cases.md`; update the README `[tests]` badge to the new pass count.

## Sprint 3 — documentation (RM-11, RM-11a, RM-11b, RM-12, RM-13, RM-14)

- [ ] **RM-11** create `docs/known-limitations.md` from `## Known Limitations`; leave a summary and one link;
      Conditional row → *Present* with a dated trigger.
- [ ] **RM-12** in the moved text, correct the SOUND-1, interact-rung/seed and RANGE-7 claims; fix
      `docs/midnight-quirks.md:368`.
- [ ] **RM-11a** spill Settings Schema's registry and named-state paragraphs whole to `docs/schema.md`.
- [ ] **RM-11b** confirm the hub is under ~400 lines.
- [ ] **RM-13** prune the four restated quirks; move the Forever measurements to `docs/forever-quirks.md`.
- [ ] **RM-14** owner decision on the three *not measured* Forever entries → `docs/forever-probes.md` *Present*
      (owner fills `Result:`), or a *Not applicable* row with the results recorded.
- [ ] Run `/dev-copilot:sync-docs` to catch anything the edits above moved.

## Sprint 4 — panel (RM-17, SHOULD; optional this cycle)

- [ ] Merge the Display rail entry to six tabs; update `docs/settings-panel.md`, the smoke CONT rows and the
      page's Defaults test.

## Sprint 5 — before the 0.1.0 tag (RM-18)

- [ ] Characterization tests, then refactor `Instance.Layout`, `Instance.Render`, `Instance.Paint`,
      `paintTile`, `Range.Near` (module-level helpers, no per-call tables), or rule each in the watch list.
- [ ] `bash tests/_kit/run-automated-tests.sh --release 0.1.0` on a clean tree; confirm
      `suites.complexity.warnings == 0` (or every remaining entry ruled) and `## Preview and simulation data`
      answered in the bundle's `ANALYSIS.md`.

## Housekeeping (RM-19, RM-20, RM-21)

- [ ] RM-20: close RangeMaster#19 `state:done` (fixed by `f22cf87`); relabel #17 `state:done`.
- [ ] RM-21: optionally narrow the `options-ui-§14` register row to the second band row.
- [ ] RM-19: nothing to do now; the next spec/plan pair shares one `<topic>`.
