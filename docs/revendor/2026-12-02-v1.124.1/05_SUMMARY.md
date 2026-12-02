# Summary: LibKa0s v1.124.0 to v1.124.1 (RV1241-RM)

- **Delta.** The base is v1.124.0, which the CLAUDE.md provenance line names and the payload matched. The new tag is
  v1.124.1 (2189d2e0, pushed). These minors moved: WidgetsDragPlace 1 -> 2, Feed 3 -> 4, FeedModel 5 -> 6,
  FeedRow 4 -> 5, FeedRowFit 1 -> 2, FeedInput 2 -> 3, FeedPreview 1 -> 2 and Callout 6 -> 7. The version keys
  are now Widgets 31.4.7.18.3.8.8.7.3.2.2, Feed 4.6.5.2.3.2 and Callout 7.1.1.6. No file was added or removed,
  and the kit stays at revision 68. No base correction and no span bundle were needed.
- **What arrived for free.** Every private `finite` number reader in these eight files now asks `issecretvalue`
  before it compares a value. The fix matters most for the place spec this addon adopted at PS-RM. Under the old
  reader, a secret extent or screen edge raised "attempt to compare ... a secret number value" on the first
  placement. Now it reads as "does not read".
- **Copied.** Both payloads came whole from `git -C ../LibKa0s archive v1.124.1`. After the copy, the content and
  byte diffs against the extract were empty. The tag's `prune-icons.lua` then kept the 13 declared icons, removed
  the 214 undeclared ones, and removed `media/sounds/` (there is no sounds line). Net of the prune, the media tree
  matches HEAD. The provenance line rolls to v1.124.1, and the `LibKa0s icons:` line under it is unchanged. The
  README credits are unchanged.
- **Re-pins.** These lines named v1.124.0 as the bundled version and now name v1.124.1: `DEPENDENCIES.md` (the
  dependency row and the `rev-parse` verify line), `docs/ARCHITECTURE.md` and `docs/testing.md`. No test pins an
  exact Widgets, Feed or Callout minor.
- **Blockers.** None (`01_DELTA.md`, 3g). No member or contract moved.
- **Candidates.** None. The release adds no surface, so nothing was adopted or declined.
- **Gate.** `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 119 files. `ka0s-bounded lua tests/run.lua`:
  900 passed, 0 failed, 1 skipped (901), under both the Retail profile and `KA0S_KIT_CLIENT=forever`.
  `pytest tools/seeds`: 23 passed. The largest file is 1495 lines, under the 1500-line cap. The totals are
  unchanged, so `docs/test-cases.md` and the README badge stay as they are.
- **Smoke.** The owner should re-run the unlock checks ANCHOR-14..16 (`docs/smoke-tests.md`, still owed from
  v1.124.0), because RangeMaster is one of the six place-spec hosts.
