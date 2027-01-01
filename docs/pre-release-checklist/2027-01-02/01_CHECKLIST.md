# RangeMaster: release checklist, 2027-01-02

HEAD fc8f7792 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 936cb956^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both fc8f7792 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:39 names v1.152.0, the newest remote tag; the payload byte-identity case passes in the gate at HEAD |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: all three places present; both quirks files stamped v2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (936cb956, the same tree as HEAD): Total: 0 warnings / 0 errors in 139 files; 1084 passed, 0 failed, 1 skipped, 1085 total (4 shards); 1084 passed, 0 failed, 1 skipped, 1085 total (4 shards). The battery docs/automated-tests/20270101-154915 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: RangeMaster.toc:1 reads 120107, 16001. Retail 120107 was worked out by the chain and passed as `retail=120107`; Forever 16001 is clients-§1's number; `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md both present, stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:1644, REL-LOAD-1: `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, after the 2.2.0-release date 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` empty: all 32 checks new since the tag are cleared (list below), 26 of them on the owner's word of 2027-01-01 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/RangeMaster --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: The helper could not tell, so the diff was read: core/Database.lua:446-469 changes only when the upgrade writes its log lines. The ladder ends at step 6 at the tag and at HEAD, and no step was added. `db.char.bandSetHeld` (RangeMaster#25) is a new key with no step: absent reads as "not chosen" |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | carried from the ready record of 2027-01-02: The `UNIT_SPELLCAST_*` and `PLAYER_REGEN_*` handlers run changed code (list below). The newest capture, docs/perf-analysis/20261210-121945 (313823e, 2026-12-10), is older. The waiver is in the attempt file (2590671), so the row does not stop the release |
| releasing-§2.B12 | Version named everywhere | pass | `RangeMaster.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:9` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 4 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at fc8f7792: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-154915/ANALYSIS.md:78, *Preview and simulation data*: Current. docs/test-sim/2027-01-01-2/03_FIX_LIST.md reads "Nothing to fix.", so no P1 is open; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes the README check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 224 lines, Usage 1207 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 3 Low |
| releasing-§2.B18 | The log can explain a bug | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2027-01-01 covers the tree (`holds --step debug` prints `holds`). Its one blocking row, DC-1, is closed by 4d65070 and was read at modules/BandSetChoice.lua:349 |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: medium and low bugs: 0; enhancements: 3 (#23, #11, #9) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: newest screenshot commit 2026-12-27; settings pages and band sets changed after it (list below). Showcase: captured at 5f91a74 (2026-12-13), 55 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists against the current build | pass | carried from the ready record of 2027-01-02: `seeds.py status`, run again: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619. Four ids joined the Retail lists after the newest seed bundle (note below) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | carried from the ready record of 2027-01-02: 2: RM-31 and RM-31a, open in form only (below) |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | carried from the ready record of 2027-01-02: no row open: DC-2 (modules/Diagnostics.lua:134) and DC-3 (modules/BandSetChoice.lua:359) are closed by 4d65070. Counts below |

## B13: the files changed since the ready record

- `README.md`
- `RangeMaster.toc`
- `core/Namespace.lua`
- `docs/ARCHITECTURE.md`
