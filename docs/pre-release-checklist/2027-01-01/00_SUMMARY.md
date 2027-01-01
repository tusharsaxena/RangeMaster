# RangeMaster: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0
- HEAD: fe93cfd on feat/2026-12-30-pre-release
- Last tag: 2.2.0-release (2026-12-26), 95 commits since

Verdict: blocked by B4, not evaluated: the commit gate was not run at HEAD, because this run was told to run no suite. The
four-suite battery itself passes and still covers the tree. B11 is waived by the owner. No question is open in the attempt file.

Proposed version: 2.3.0 (minor; the owner confirms it)

Next: releasing-§4 step 2. Run the commit gate of CLAUDE.md at HEAD, by running `/dev-copilot:wow-release-checklist commit` again
with its suites allowed. If it is green and nothing else moved, the record reads ready and `/dev-copilot:wow-release` follows.

Blockers: 13 passed / 1 blocking and waived (B11) / 2 owed / 1 n/a / 1 not evaluated.
Warnings raised: 4 (W1, W2, W3, W6).
