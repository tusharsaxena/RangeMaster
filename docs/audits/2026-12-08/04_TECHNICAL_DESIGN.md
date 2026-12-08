# 04 — Technical design: Ka0s Range Master

Remediation for the deviations in `02_DEVIATIONS.md`, measured against standard v2.127.0. No High or
Medium finding; two code changes (RM-15, RM-16), one test extension (RM-03), one refactor-or-ruling
pass before the tag (RM-18), and a documentation pass (RM-11 to RM-14, RM-17 optional, RM-19 none).

## Code

### RM-16 — the frame picker's one-shot timer

`modules/FramePicker.lua:127`: replace `C_Timer.After(0, fn)` with a module-held handle,
`propagateTimer = C_Timer.NewTimer(0, fn)`, canceling a previous one first, and cancel/nil it inside the
module's `stop()` (which `FP.Stop()` and therefore the stand-down's first step already reach). The body is
unchanged. Add the case to `tests/test_disabled.lua` step 4: start a pick, press Escape, disable in the same
frame, `assertNoTimers`. Risk: none; the timer's only effect is restoring keyboard propagation on the
addon's own overlay, which `stop()` already hides.

### RM-15 / RM-15a — position writes through the row seam

Two shapes, pick one:

1. **Seam-first (preferred).** `NS.Anchors.Screen.DragStop` and `NS.ResetPositions` write the four fields with
   `NS.SetByPath("container.anchor.point", …)` etc. against the dragged container — which needs the selection
   or a per-id path form. Since the rows are selection-relative, the cleaner route is (2).
2. **Writer-delegating.** Keep `NS.CM.SetPosition` as the entry point, but have it validate and store each
   field through `CM.SetField(id, "anchor.x", v)` (the function the stamped rows reach), so the row's
   `validate` (`min = -2000, max = 2000`, the point enumeration) and SetField's normalization apply to a drag
   exactly as to `/rm set container.anchor.x`. Clamp the drag's `round(x)` into the row range before the write.

Either way, name `SetPosition` and `ResetPosition` in `docs/ARCHITECTURE.md` → Settings Schema's container
writer list (or in `docs/schema.md` if RM-11a spills first). Characterization test first: a drag to a known
point stores the same four values before and after; a drag past ±2000 stores the clamped value.

### RM-03 — the conformance suite's remaining halves

- **Callback half (steps 1, 3).** In `bringUp()`'s baseline add a hand-written callback record: whether
  `LibStub("LibRangeCheck-3.0").callbacks` holds the addon's `CHECKERS_CHANGED` handler (the CallbackHandler
  registry's `events[CHECKERS_CHANGED][NS.addon]`). Assert present in `R_on`, absent after `disable()`, present
  after `enable()`. `-- red under:` drop `self:SubscribeRangeLibrary(false)` from `UnregisterLifecycleEvents`.
- **One-way half (step 6).** With a plate instance on *Cast bar while casting*, disable, call the hooked
  `OnShow` script of the cast bar mock (and `SettingsPanel`'s `OnHide`), assert zero writes, prints, shows and
  no re-place; then `enable()` and assert the instance is placed on its current cast-bar state.
- **`debug diagnostics` (step 7).** After the `NS.COMMANDS` loop, dispatch `"debug diagnostics"` while
  disabled and assert it reaches `RunDiagnostics` without the refusal line.

### RM-18 — complexity before the 0.1.0 tag

Six functions above CCN 15. The release gate (`suites.complexity.warnings == 0`) refuses the tag today.
Order by size: `Instance.Layout` (37) — split along its natural seams (the cell pass, the caption box, the
sizing, the strip refresh) into named locals at module level (no per-call tables; this is a render path,
anti-pattern #43); `Instance.Render` (19), `Instance.Paint` (18), `paintTile` (18), `Range.Near` (16) — guard
chains; extract named predicates or rule each as dense guarding in the watch list's `Disposition`;
`tests/wow_mock.lua`'s anonymous 16 — a mock, a ruling is acceptable. Every refactor gets a characterization
test first (testing-§13), and no `t.k = stored.k or D.k` over a field whose stored `false` is a choice
(anti-pattern #54). Then record a release run so `RESULTS.md` carries the six (or none).

## Documentation

### RM-11, RM-11a, RM-11b — spill the hub

- Move `## Known Limitations`' body (`docs/ARCHITECTURE.md:277-379`) to a new `docs/known-limitations.md`
  (Tier 2), leaving a three-to-five-line summary and one link; change the Conditional row to *Present*, its
  trigger "the section passed ~60 lines (106 as measured on 2026-12-08)".
- Spill `## Settings Schema`'s registry and named-state paragraphs whole into `docs/schema.md` (which already
  holds the key tables), leaving the summary and one link; the names live only there afterwards.
- The hub falls to roughly 300 lines (RM-11b closes).

### RM-12 — Known Limitations in sync

Do this in the same edit as RM-11 (the text moves anyway): rewrite the SOUND-1, interact-rung/seed and
RANGE-7 claims from the 2026-11-24 smoke results, and `docs/midnight-quirks.md:368`'s RANGE-7 clause.

### RM-13 — quirks own sections

Delete the four restated behaviors from the own sections (keep each addon-specific *Do* that the catalog lacks
as one line naming the catalog section), and move the Forever measurements out of `midnight-quirks.md` into
`forever-quirks.md`'s own section. Nothing inside the `VENDORED` markers is touched.

### RM-14 — the probe sheet decision

With the owner, decide the three *not measured* Forever entries (item yards, `NAME_PLATE_UNIT_ADDED` timing,
the talent event, whose RANGE-9 result should record the printed event names). Any still open → create
`docs/forever-probes.md` in documentation-§3's shape (verb or steps, what to read, safe default, owner-only
`Result:` line) and register it *Present*; none open → add the row *Not applicable* and write the results into
the own section. An agent never fills a `Result:` line.

### RM-17 — Display tabs (SHOULD)

Merge to six: the least-churn option is folding *Label* (the caption) into *Text*, or *Number* and *Text* into
one *Number and text* tab (one more tab label edit, `docs/settings-panel.md:90`, smoke CONT rows). A page
whose tabs change re-runs its Defaults scope check (options-ui-§14).

### RM-19, RM-20, RM-21

RM-19: nothing to rename; the next spec/plan pair shares a `<topic>`. RM-20: close #19 `state:done`, relabel
#17. RM-21: optionally narrow the `options-ui-§14` row to the second row only.

## Ordering constraints

RM-11 before RM-12 and RM-15a (both edit text that moves). RM-15's characterization test before its change.
RM-18 last before any tag, after the code changes, so the recorded run measures the final tree.
