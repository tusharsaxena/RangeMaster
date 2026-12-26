# Range Master: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: c102b25 on master (re-read after the bump's perf-gate fix; see 01_CHECKLIST.md)
- Last tag: 2.1.0-release (2026-12-17), 50 commits since (38 without merges)
- Run as `/dev-copilot:bump-version` Step 0b, `interface=120107` (owner-confirmed); B4, B12 and B15 owed to the bump's later steps

Verdict: ready

Proposed version: 2.1.1 (patch; the helper's minor lowered: see 03_VERSION.md). The owner confirms it.

Next: releasing-§4 step 4, `/dev-copilot:bump-version 2.1.1`; then the merge and push, then
`/dev-copilot:wow-update-curseforge-project apply` (B14), then a re-run of this check.

Blockers: 10 passed / 0 blocking / 4 owed (B4, B12, B14, B15) / 2 n/a (B10, B11) / 0 not evaluated.
Warnings raised: 3 (W1, W2, W3); W4 passed.
