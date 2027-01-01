# RangeMaster: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0
- HEAD: ab6a0f3 on feat/2026-12-30-pre-release
- Last tag: 2.2.0-release (2026-12-26), 83 commits since

Verdict: blocked by B4, B7, B8, B9, B11, B18, and by three open questions: `DEBUG:missing:modules/BandSetChoice.lua:followSpec`, `DEBUG:missing:diagnostics:bandsets:held`, `DEBUG:noise:modules/BandSetChoice.lua:followSpec`.

Proposed version: 2.3.0 (minor; the owner confirms it)

Next: releasing-§4 step 2. The owner answers the three debug questions; then `/dev-copilot:wow-pre-release RangeMaster` builds
what they accept and makes the release battery again (B18, then B4). The owner's own list in 02_OWED.md holds the rest: the load
check and 26 smoke rows, an in-game capture or a waiver, and issue #25.

Blockers: 9 passed / 6 blocking / 2 owed / 1 n/a / 0 not evaluated.
Warnings raised: 5 (W1, W2, W3, W6, W7).
