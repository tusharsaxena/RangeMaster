Delta: LibKa0s v1.130.1 -> v1.131.0

The 2026-12-10 perf findings re-vendor (item PF-RV-RM of Ka0sAddonsCommonTasks
`docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`), on `feat/2026-12-10-perf-findings`. v1.131.0 is the library
half (M1) of that run: PF-LK-01 (an empty perf report says so), PF-LK-02 (the tooltip block's perf parent)
and PF-LK-04 (a skin picker closed with no choice leaves the client's default skin). The payload is
`git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag object 503b26c7, commit 1eb4f011). The tag
is **local only**: it is cut on the library's run branch and pushed at the run's finalize, so
`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing today. This is a new tag for this addon,
not a refresh of one it already carries. This file was written before the copy into the repo.

## Step 0 pre-flight (this addon)

The skill's Step 0 loop, restricted to RangeMaster (this run's scope is one repo):
`RangeMaster  2026-12-10-v1.130.1  base v1.130.0  vendored-before v1.130.0@9376254  ok`. No base correction
is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `9376254` (*SF-RV: Re-vendor LibKa0s v1.130.1
  (kit 74)*), and the line as that commit left it names v1.130.1. `git log --format='%h %s' 9376254..HEAD --
  CLAUDE.md` lists no roll since. The two answers agree.
- `diff -rq --strip-trailing-cr` of the v1.130.1 extract against `libs/LibKa0s` shows only `Only in <extract>`
  lines (the undeclared icons and `media/sounds/`), and against `tests/_kit` nothing. The payload is v1.130.1
  as claimed.
- Base: **v1.130.1**. `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists eight commits: `86dfe54f`
  (the v1.130.1 merge), `247cee3e` PF-LK-01, `075790de` PF-LK-02, `75db4188` and `889da520` PF-LK-04 (the
  second its review fix, a close in combat settles after combat), `7b1687f1` PF-LK-02's review fix (docs),
  `034cfdcb` and `1eb4f011` PF-LK-03 (release and release record). No tag sits between the two.
  `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit` reports 4 files changed, all under
  `LibKa0s/`: `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`. Nothing
  under `testkit/` changes.

## 3b/3c Per-file minors

Command: the skill's 3c loop over `git -C ../LibKa0s show v1.131.0:LibKa0s/LibKa0s.xml`, printing only rows
whose old and new constants differ:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0`, 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 17 | 18 |

Every other shipped file is at its v1.130.1 minor; no file is added (no empty `old:` column) and no
`NEEDS_*` floor rises (CHANGELOG v1.131.0, *Versions in this block*). The 3b grep of the addon's copy
matches the claimed v1.130.1, so there is no cross-major skew.

## 3d Diffs before the copy

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: the four files above `differ`; 215
  `Only in <extract>` lines (the undeclared icons and `media/sounds/`). No `Only in libs/LibKa0s` line, so no
  upstream removal is owed.
- `diff -rq <extract>/LibKa0s libs/LibKa0s` (bytes): the same four `differ` lines and nothing else, so no
  line-ending drift.
- `diff -rq` and `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit`: both empty.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v
'/tests/'`: the same set as at v1.130.1 (Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media,
Options, Perf, Pool, Schema, Sim, Skin, Slash, Tooltip, Widgets and the rest named there). Of the moved
majors this addon looks up **Options** (the skin picker, `core/SkinSetup.lua`) and **Perf**
(`core/PerfSetup.lua`). It does not look up `LibKa0s-TooltipBlock-1.0` (no match, and
`grep -rn TooltipBlock core settings modules ui --include='*.lua'` finds nothing), so PF-LK-02 is not read
for a contract here.

## 3f Kit revision

`grep -n 'Kit.VERSION'`: `Kit.VERSION = 74` in both the extract and `tests/_kit/framework.lua`. The kit does
not move. The two payloads still move together, as the pairing rule (kit revision 11 or newer with LibKa0s
v1.9.0 or newer) requires; the whole-folder copy satisfies it by construction.

## 3g Contract delta

Read for the two consumed majors whose minor moved.

- **Options** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`
  against `...12.2.1.2.5.2-docs.md`, the v1.130.1 document). *What changed at this version*: every close the
  player makes settles a store whose `spec.get` answers **no** skin on `Skin:DefaultSkin()`, applied and
  written through `spec.set`; a stored skin is never touched; `O.HideSkinPicker()` settles nothing. "What a
  consumer owes at its re-vendor: nothing in code. A host whose `get` already answers `DefaultSkin()` for an
  empty store sees no change." This addon's `get` is `NS.SkinChoice` (`core/SkinSetup.lua:119-121`), which
  answers `stored("skin.skin") or NS.DEFAULT_SKIN`, and `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()`
  (`core/SkinSetup.lua:88`); `defaults/Profile.lua:35` stores the same value in every new profile. The
  `get` therefore never answers no skin, so the settle is a no-op here: a new profile's close already wore
  and stored the client default before v1.131.0. Not a blocker. `onClose` (`pickerClosed`) still runs once
  per close, as before; the host's own close (`NS.HideSkinPicker` through `O.HideSkinPicker`) is unchanged.
- **Perf** (`docs/api/Perf/version-18.1.1.14-docs.md` against `version-17.1.1.14-docs.md`): "the same
  surface; an empty bucket table printed its header and nothing under it". `P.FormatReport` adds one line,
  `(no bucket fired)`, under an empty bucket table. `grep -rn 'FormatReport' tests --include='*.lua'` (the
  kit excluded) finds nothing, so no host suite pins an empty report's line count. Not a blocker.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing.
- `grep -rn 'MODULES' tests --include='*.lua'` (kit excluded) pins no moved minor
  (`tests/test_loadorder.lua:208` checks `PerfPanel ~= nil` only).

**Blockers.** None.

## 3h Unrecorded vendored tags

The skill's 3h listing (horizon 2026-11-20): every vendored tag is recorded (the `grep -vxF` printed
nothing). No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 40, the next non-blank line under the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
Kept unchanged (decided by the run: the re-vendor adopts nothing that draws a new catalog name). There is no
`LibKa0s sounds:` line, so `media/sounds/` prunes to none. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke
stays the backstop: a pruned icon still resolves to a path and draws blank.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (the kit excluded) finds
`tests/test_mediasetup.lua:116,144` and `tests/test_optionssetup.lua:433-434`, all narrowed to declared names
at earlier re-vendors (`info` is declared). None is a blocker.

## Dead stub mirrors and README

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. The
README carries no provenance line, and its Credits (Open Iconic) stay as they are: no icon file moves.

## Prose pins

The docs that name v1.130.1 as the vendored version: `DEPENDENCIES.md:38,98`, `docs/ARCHITECTURE.md:49`,
`docs/testing.md:79`. They move to v1.131.0 in the re-vendor commit; the kit revision (74) does not move.

## After the copy (a harness consequence, found at the gate)

Both content and byte diffs were empty against the whole copy before the prune. The prune
(`lua <extract>/tools/prune-icons.lua .`) kept the same 15 files in `media/icons/` and removed the 362 files
under `media/sounds/` (no `LibKa0s sounds:` line), so `libs/LibKa0s/` differs from the tree it replaced in
the four files of 3c only.

The first gate run then went red in `tests/test_disabled.lua` (5 cases, both clients): a
`frame|PLAYER_REGEN_ENABLED` registration survived the stand-down. Bisected by running the suite with the
v1.131.0 payload and the host tests as they were at HEAD: still red, so the payload, not this run's new test,
is the cause. The survivor is the Options major's end-of-combat park frame (`lib.__parkFrame`,
`libs/LibKa0s/OptionsRegistry.lua:125-145`): `tests/test_skin_picker_preview.lua`'s "the eye in combat starts
nothing, and the close undoes nothing" closes the picker in combat, and OptionsSkinPickerQueue minor 3 parks
the client-default settle there (`settleDefault`, the PF-LK-04 review fix). The case never ended combat, so
the park stayed registered into `test_disabled.lua`. In the client combat ends and the park lets go
(`lib.__OnParkEvent` unregisters first, `OptionsRegistry.lua:109-112`), so this is a harness gap, not a game
defect. Fixed on the host side in the re-vendor commit: the case now fires `PLAYER_REGEN_ENABLED` at the park
frame after leaving combat and asserts the settle left the stored skin as it was. No `libs/` edit.
