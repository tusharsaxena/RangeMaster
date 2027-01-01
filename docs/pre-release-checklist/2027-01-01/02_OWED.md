# RangeMaster: owed before the release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (B7, docs/smoke-tests.md:1632, result at :1636): log in and `/reload` on Retail and on WoW Forever with Lua
  errors on. Its passes are dated 2026-12-25, before the last tag. Run it on the final build.
- **An in-game capture** (B11), or a waiver with your reason. The handlers are `addon:OnPlateCast` (core/RangeMaster.lua:234)
  and `addon:OnCombatChanged` (core/RangeMaster.lua:282); the range ticker changed with them. Have a display on a nameplate set
  to *Cast bar while casting*, fight something that casts, and record the run with `/dev-copilot:wow-perf-analysis`.
- **26 smoke rows** (B8), each new since 2.2.0 with a blank Result:

| Check | At | What it looks at |
|---|---|---|
| PANEL-7 | docs/smoke-tests.md:168 | what each window title says |
| PANEL-8 | docs/smoke-tests.md:175 | the General > Window tab, top to bottom |
| MODES-18 | docs/smoke-tests.md:293 | the simulation's pace |
| MODES-19 | docs/smoke-tests.md:298 | a sweep's sounds at its pace |
| DIAG-8 | docs/smoke-tests.md:362 | what a display shows and why |
| DIAG-9 | docs/smoke-tests.md:371 | what the login did |
| DIAG-10 | docs/smoke-tests.md:377 | one act, one log line |
| DIAG-11 | docs/smoke-tests.md:384 | where a display sits |
| DIAG-12 | docs/smoke-tests.md:392 | the report's displays and band sets |
| DIAG-13 | docs/smoke-tests.md:398 | what did not happen |
| DIAG-14 | docs/smoke-tests.md:406 | the spell list, and what a page turns down |
| RANGE-22 | docs/smoke-tests.md:599 | a Devourer is out of range past 25 yards (#25) |
| RANGE-23 | docs/smoke-tests.md:603 | where Survival and Holy Paladin end (#25) |
| RANGE-24 | docs/smoke-tests.md:606 | a Death Knight with Death's Reach (#25) |
| RANGE-25 | docs/smoke-tests.md:608 | an Augmentation Evoker with Arcane Reach (#25) |
| DRAW-14 | docs/smoke-tests.md:682 | the gap between spell chips |
| CONT-25 | docs/smoke-tests.md:833 | rows under an off switch |
| CONT-26 | docs/smoke-tests.md:844 | what the tooltips say |
| BANDS-46 | docs/smoke-tests.md:1150 | the band set header's buttons and three tooltips |
| BANDS-47 | docs/smoke-tests.md:1157 | a shipped set follows your spec (#25) |
| BANDS-48 | docs/smoke-tests.md:1161 | your own set stays on a spec change (#25) |
| BANDS-49 | docs/smoke-tests.md:1164 | the labels of Outlaw and the caster Druids (#25) |
| PRESET-8 | docs/smoke-tests.md:1236 | the preset picker over the skin picker |
| PRESET-9 | docs/smoke-tests.md:1243 | the preset cards' lines, and Undo |
| SOUND-3 | docs/smoke-tests.md:1464 | Sound delay and Sound interval |
| FADE-13 | docs/smoke-tests.md:1541 | Tool window scale names this addon's windows |

## The owner, a decision

- **Issue #25** (B9, https://github.com/tusharsaxena/RangeMaster/issues/25): bug, severity:high, still open. The fix is in this
  branch (4cb9103). Run RANGE-22 to RANGE-25 and BANDS-47 to BANDS-49, then close it, or ask for it to be closed. It blocks while
  it is open with that label.
- **B11**: waive the capture for this release, if you would rather not take one. The change is small (01_CHECKLIST.md, B11).
- **The version**: confirm 2.3.0 and its notes (03_VERSION.md). The first two highlights rest on the seven rows of #25.

The attempt file has no open question: all 61 are answered and applied.

### Warnings to read

- W1: 18 older smoke checks (INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, RANGE-6, BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30, ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19).
- W2: 3 open enhancements (#23, #11, #9).
- W3: the settings pages changed after the screenshots.
- W6: RM-31 and RM-31a, already fixed and open in form only.

## A command

`/dev-copilot:wow-pre-release RangeMaster` runs all of these in order, and the release battery and this check again:

- **B13**, `/dev-copilot:sync-docs`, then commit:
  - docs/module-map.md:42: the `NS.SpellSeeds` shape leaves out `specs`, a spec's own spell list (defaults/SpellSeeds.lua:7).
  - docs/module-map.md:43: the `NS.BandSetPresets` members leave out `SPEC_KEYS` and `CLASS_OF` (defaults/BandSetPresets.lua:11-12).
  - docs/module-map.md:45: the `NS.BandSetChoice` row leaves out the held mark, `db.char.bandSetHeld`, and that an assignment follows the spec.
  - docs/module-map.md:46: `Anchor` is described as one list per role; a spec's own list is now asked first (modules/Range.lua:459).
  - docs/schema.md:169-176: the writer list for `db.char` names two keys, not `bandSetHeld`, and says `EnsureAssigned` runs on the spec events only for a character whose default waits on its spec. It now also moves an assignment there.
  - docs/ARCHITECTURE.md:160-161, docs/data-flow.md:41-43: the spell and spec events are shown as a range rebuild only. `addon:OnSpellsChanged` also runs `ensureAssigned`, which can change the band set.
  - docs/settings-panel.md:307: cites modules/Range.lua:108 for the 0.5 s wait; it is now line 110.
  - docs/settings-panel.md:309: cites modules/Range.lua:131 for the 8 yd limit; it is now line 133.
  - docs/validate-seeds.md:31: `ranged-reach` is said to cover `anchors.ranged`; the tool now checks a spec's list by it too (tools/seeds/seeds.py:517).
  - docs/known-limitations.md:58-70: the features with no sweep step leave out a spec change that swaps the band set (the battery's own note, a P3).
  - docs/smoke-tests.md:563-564, 937, 942-944, 1580: RANGE-16 and BANDS-15 still expect a Devourer on Caster 40 and the class bands on Outlaw and the caster Druids, and the amendments table sends the reader to BANDS-38, itself superseded by BANDS-47. Their results are not in question.
- **B18** and W7, `/dev-copilot:wow-debug-coverage`: the last check is older than 4cb9103.
- Not a blocker: docs/test-sim/2026-12-31-2 is older than 4cb9103 too. `/dev-copilot:wow-test-sim-mode-data` makes a new one.
- Optional, W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
