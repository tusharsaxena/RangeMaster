# RangeMaster: owed before the release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (B7, docs/smoke-tests.md:1638, result at :1642): log in and `/reload` on Retail and on WoW Forever with Lua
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
| RANGE-22 | docs/smoke-tests.md:600 | a Devourer is out of range past 25 yards (#25) |
| RANGE-23 | docs/smoke-tests.md:604 | where Survival and Holy Paladin end (#25) |
| RANGE-24 | docs/smoke-tests.md:607 | a Death Knight with Death's Reach (#25) |
| RANGE-25 | docs/smoke-tests.md:609 | an Augmentation Evoker with Arcane Reach (#25) |
| DRAW-14 | docs/smoke-tests.md:683 | the gap between spell chips |
| CONT-25 | docs/smoke-tests.md:834 | rows under an off switch |
| CONT-26 | docs/smoke-tests.md:845 | what the tooltips say |
| BANDS-46 | docs/smoke-tests.md:1155 | the band set header's buttons and three tooltips |
| BANDS-47 | docs/smoke-tests.md:1162 | a shipped set follows your spec (#25) |
| BANDS-48 | docs/smoke-tests.md:1166 | your own set stays on a spec change (#25) |
| BANDS-49 | docs/smoke-tests.md:1169 | the labels of Outlaw and the caster Druids (#25) |
| PRESET-8 | docs/smoke-tests.md:1241 | the preset picker over the skin picker |
| PRESET-9 | docs/smoke-tests.md:1248 | the preset cards' lines, and Undo |
| SOUND-3 | docs/smoke-tests.md:1469 | Sound delay and Sound interval |
| FADE-13 | docs/smoke-tests.md:1546 | Tool window scale names this addon's windows |

## The owner, a decision

- **Three debug questions**, open in the attempt file. All three change code:
  - `DEBUG:missing:modules/BandSetChoice.lua:followSpec` (modules/BandSetChoice.lua:321; blocks the release).
    DC-1: When a spec change does not move the character's band set, shall the log say why it stays?
    Recommendation: Yes. "I changed spec and my bands did not change" is the likeliest report about the new behavior, and today nothing explains it.
  - `DEBUG:missing:diagnostics:bandsets:held` (modules/Diagnostics.lua:128; does not block by itself, but the verdict stays blocked while it is open).
    DC-2: Shall the diagnostics report say whether the character's band set follows its spec, and if not, why?
    Recommendation: Yes. The reason is often older than the log, so only the report can show it. It shares its code with DC-1.
  - `DEBUG:noise:modules/BandSetChoice.lua:followSpec` (modules/BandSetChoice.lua:330; does not block by itself, but the verdict stays blocked while it is open).
    DC-3: Shall a spec change that turns the profile's one band set into the spec's own write one line in place of two?
    Recommendation: Yes. The second line repeats the first and says that the set took its own place.
- **Issue #25** (B9, https://github.com/tusharsaxena/RangeMaster/issues/25): bug, severity:high, still open. The fix is in this
  branch (4cb9103). Run RANGE-22 to RANGE-25 and BANDS-47 to BANDS-49, then close it, or ask for it to be closed. It blocks while
  it is open with that label.
- **B11**: waive the capture for this release, if you would rather not take one. The change is small (01_CHECKLIST.md, B11).
- **The version**: confirm 2.3.0 and its notes (03_VERSION.md). The first two highlights rest on the seven rows of #25.

The other 61 questions in the attempt file are answered and applied.

### Warnings to read

- W1: 18 older smoke checks (INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, RANGE-6, BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30, ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19).
- W2: 3 open enhancements (#23, #11, #9).
- W3: the settings pages changed after the screenshots.
- W6: RM-31 and RM-31a, already fixed and open in form only.
- W7: DC-2 and DC-3, above.

## A command

`/dev-copilot:wow-pre-release RangeMaster`, once the three questions are answered, runs these in order and this check again:

- **B18** and W7, `/dev-copilot:wow-debug-coverage fix`: the rows the owner accepts.
- **B4**, `/dev-copilot:wow-automated-tests release=2.3.0 commit`, after that work. It is waiting for
  `DEBUG:missing:modules/BandSetChoice.lua:followSpec`.
- Optional, W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
