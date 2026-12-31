# RangeMaster: owed before the release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (B7, docs/smoke-tests.md:1604, result at :1608): log in and `/reload` on Retail and on WoW Forever with Lua
  errors on. Its passes are dated 2026-12-25, before the last tag. Run it on the final build.
- **An in-game capture** (B11), or a waiver with your reason. The handlers are `addon:OnPlateCast` (core/RangeMaster.lua:234)
  and `addon:OnCombatChanged` (core/RangeMaster.lua:282); the range ticker changed with them. Have a display on a nameplate set
  to *Cast bar while casting*, fight something that casts, and record the run with `/dev-copilot:wow-perf-analysis`.
- **19 smoke rows** (B8), each new since 2.2.0 with a blank Result:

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
| DRAW-14 | docs/smoke-tests.md:666 | the gap between spell chips |
| CONT-25 | docs/smoke-tests.md:817 | rows under an off switch |
| CONT-26 | docs/smoke-tests.md:828 | what the tooltips say |
| BANDS-46 | docs/smoke-tests.md:1133 | the band set header's buttons and three tooltips |
| PRESET-8 | docs/smoke-tests.md:1209 | the preset picker over the skin picker |
| PRESET-9 | docs/smoke-tests.md:1216 | the preset cards' lines, and Undo |
| SOUND-3 | docs/smoke-tests.md:1437 | Sound delay and Sound interval |
| FADE-13 | docs/smoke-tests.md:1514 | Tool window scale names this addon's windows |

## The owner, a decision

- **Issue #25** (B9, https://github.com/tusharsaxena/RangeMaster/issues/25): bug, severity:high, untriaged. The band sets do not match
  each Retail spec's real range. It blocks while it is open with that label. Fix it, or set a lower severity if it can wait.
- **B11**: waive the capture for this release, if you would rather not take one. The change is small (01_CHECKLIST.md, B11).
- **The version**: confirm 2.3.0 and its notes (03_VERSION.md).

The attempt file has no open question: all 61 are answered and applied.

### Warnings to read

- W1: 18 older smoke checks (INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, RANGE-6, BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30, ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19).
- W2: 3 open enhancements (#23, #11, #9).
- W3: the settings pages changed after the screenshots.
- W6: RM-31 and RM-31a, already fixed and open in form only.

## A command

Optional, W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
