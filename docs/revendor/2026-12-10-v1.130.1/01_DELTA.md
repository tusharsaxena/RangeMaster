Delta: LibKa0s v1.130.0 -> v1.130.1

The 2026-12-10 side-findings re-vendor, on `feat/2026-12-10-side-findings`. v1.130.1 is a patch release
for KickCD's side finding KC-AT-1 of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/SIDE_FINDINGS.md`). The payload is
`git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag object 871239e8, commit 0fb3ee3e,
pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints it). This file was written before the
copy into the repo.

## Step 0 pre-flight (this addon)

The skill's Step 0 loop, restricted to RangeMaster (this run's scope is one repo):
`RangeMaster  2026-12-09-v1.130.0  base v1.129.0  vendored-before v1.129.0@ac6e95e  ok`. No base correction
is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `ac6e95e` (*LG: Re-vendor LibKa0s v1.130.0
  (kit 73)*), and the line as that commit left it names v1.130.0. `git log --format='%h %s' ac6e95e..HEAD --
  CLAUDE.md` lists no roll since. The two answers agree.
- `diff -rq --strip-trailing-cr` of the v1.130.0 extract against `libs/LibKa0s` shows only `Only in <extract>`
  lines (215: the undeclared icons and `media/sounds/callout`), and against `tests/_kit` nothing. The payload
  is v1.130.0 as claimed.
- Base: **v1.130.0**. `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists four commits: `97540632`
  (the v1.130.0 feature-branch merge into the library's `master`), `67f4cb8f` (*kit revision 74, the runner
  reads perf rows wider than five columns*), `8fbfb952` (*v1.130.1*) and `0fb3ee3e` (the release record).
  No tag sits between the two. `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s testkit` reports
  3 files changed, all under `testkit/`: `README.md`, `framework.lua`, `run-automated-tests.sh`. Nothing
  under `LibKa0s/` changes.

## 3b/3c Per-file minors

Command: the skill's 3c loop over `git -C ../LibKa0s show v1.130.1:LibKa0s/LibKa0s.xml`, printing only rows
whose old and new constants differ. **It printed nothing**: every shipped file is at its v1.130.0 minor, and
`LibKa0s.xml` is unchanged (`git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s/LibKa0s.xml` is
empty). The v1.130.1 CHANGELOG block says the same: "every file at its v1.130.0 minor, and the test kit at
revision **74**. No payload file changes, no major is new, and no `NEEDS_*` floor rises." The 3b grep of the
addon's copy matches the claimed v1.130.0, so there is no cross-major skew.

## 3d Diffs before the copy

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: no `differ` line; 215 `Only in <extract>`
  lines (the undeclared icons and `media/sounds/callout`, no sounds line, so none). No `Only in libs/LibKa0s`
  line, so no upstream removal is owed.
- `diff -rq <extract>/LibKa0s libs/LibKa0s` (bytes): no `differ` line either. `git archive` applies the
  library's own `eol=crlf` on export, so the extract's Lua is CRLF like this working tree
  (`git check-attr eol -- libs/LibKa0s/Core.lua` answers `crlf`).
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit`: `README.md`, `framework.lua` and
  `run-automated-tests.sh` differ, the three files the range touches. The byte diff lists the same three.
  No kit file is new or removed.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings --include='*.lua'`: the addon's
own code looks up Bus, Compat, Core (3 sites), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf,
Pool, Schema, Sim, Skin (2), Slash (2), Tooltip (2) and Widgets (6), the same set as at v1.130.0. No major
moved in this range, so no consumed major is in scope for 3g.

## 3f Kit revision

`grep -n 'Kit.VERSION'`: `Kit.VERSION = 74` in the extract, `73` in `tests/_kit/framework.lua`. Revision 74
changes `run-automated-tests.sh` alone (plus the version constant and one README paragraph): the perf suite
counts and tables a scenario row with five fields and an integer second field, as before, or more than five
with every field from the third on a number. Through revision 73 only five-field rows counted. This addon's
`tests/perf.lua:352-354` prints five columns (`scenario  iters  ms/iter  total-ms  bytes/iter`), and its last
`RESULTS.md` Perf table (`docs/automated-tests/RESULTS.md:63-75`) records 15 scenarios, so the change reaches
it as a no-op: a five-column table "renders byte for byte as before" (CHANGELOG v1.130.1). The two payloads
move together, as the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) requires; the
whole-folder copy satisfies it by construction.

## 3g Contract delta

No LibStub minor moved, so no consumed major is read. The one changed contract is the kit's, read from
`docs/api/testkit/version-74-docs.md` against `version-73-docs.md` (`git -C ../LibKa0s diff --stat v1.130.0
v1.130.1 -- docs/api` lists those two, the new 74 page and `docs/api/README.md`): "no file is added or removed,
no kit suite is added, removed or renamed, and no public member moves." The CHANGELOG's *What a consumer
owes* is the whole-folder re-vendor of `tests/_kit/` and a re-pin for a suite pinning `KIT_VERSION` 73.
`grep -rnE 'KIT_VERSION|Kit.VERSION' tests --include='*.lua'`, the kit excluded, finds no pin.
`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing.

**Blockers.** None.

## 3h Unrecorded vendored tags

The skill's 3h listing (horizon 2026-11-20): vendored `v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0
v1.124.1 v1.129.0 v1.130.0`, recorded the same nine. Nothing is unrecorded, so no span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 40, the next non-blank line under the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
Kept unchanged. The tag's `docs/releasing.md` changes only its semver example, the v1.130.1 release line and
the provenance example (`git -C ../LibKa0s diff v1.130.0 v1.130.1 -- docs/releasing.md`); the section
*Library-drawn icons are the host's to declare* is untouched. There is no `LibKa0s sounds:` line, so
`media/sounds/` prunes to none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke stays the backstop: a pruned icon
still resolves to a path and draws blank.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (the kit excluded) finds
`tests/test_mediasetup.lua:116,144` and `tests/test_optionssetup.lua:433-434`, all narrowed to declared names
at earlier re-vendors. None is a blocker.

## Dead stub mirrors and README

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. The
README carries no provenance line, and its Credits (Open Iconic) stay as they are: no icon file moves.

## Prose pins

The docs that name v1.130.0 or kit 73 as the vendored version: `DEPENDENCIES.md:38,98`,
`docs/ARCHITECTURE.md:49`, `docs/testing.md:78-79`. They move to v1.130.1 / kit 74 in the re-vendor commit.
`docs/ARCHITECTURE.md:227` ("skips the test-sim, settings-rework and seed-research stores itself (kit revision
73)") names the revision a behavior arrived in and stays, as do the code and test comments that cite v1.130.0
or revision 73 as the release a surface arrived in (for example `settings/OptionsSetup.lua:173`,
`tests/test_compat.lua:49`).
