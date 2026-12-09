Delta: LibKa0s v1.129.0 -> v1.130.0

The 2026-12-09 addon polish re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, the P4 follow-up
of its LG work list). The payload is `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag object
aef8b29e, commit b59690cd, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints it). This file was
written before the copy into the repo. The gate questions below were first answered on a throwaway copy of the
repo in the session scratchpad, so the blocker found there is recorded here, before the real copy.

## Step 0 pre-flight (this addon)

The skill's Step 0 loop, restricted to RangeMaster (this run's scope is one repo):
`RangeMaster  2026-12-08-v1.129.0  base v1.124.1  vendored-before v1.124.1@91a1a84  ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `91a1a84` (the v1.129.0 re-vendor), and the line as
  that commit left it names v1.129.0. `git log --format='%h %s' 91a1a84..HEAD -- CLAUDE.md` lists no roll since.
  The two answers agree.
- `diff -rq --strip-trailing-cr` of the v1.129.0 extract against `libs/LibKa0s` shows only `Only in <extract>`
  lines (the 214 undeclared icons and `media/sounds/callout`), and against `tests/_kit` nothing. The payload is
  v1.129.0 as claimed.
- Base: **v1.129.0**. `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` lists 26 commits (LG-01 to LG-13,
  LG-REL, and the ISS-LK129 / LK-REL-129 follow-ups of v1.129.0's own release). No tag sits between the two.
  `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit` reports 18 files changed: 13 under
  `LibKa0s/`, 5 under `testkit/`.

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.130.0)

Command: the skill's 3c loop over `git -C ../LibKa0s show v1.130.0:LibKa0s/LibKa0s.xml`. Only changed rows are
shown. No file is new and none was removed (`LibKa0s.xml` is unchanged).

| File | Old | New |
|---|---|---|
| `Callout.lua` | `MINOR` 7 | 8 |
| `WaypointArrow.lua` | `MINOR` 3 | 4 |
| `Options.lua` | `MINOR` 40 | 41 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 47 | 48 |
| `OptionsFlow.lua` | `FLOW_MINOR` 3 | 4 |
| `OptionsHeader.lua` | `HEADER_MINOR` 1 | 2 |
| `OptionsCompose.lua` | `COMPOSE_MINOR` 21 | 22 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 1 | 2 |
| `Sim.lua` | `MINOR` 7 | 8 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 12 | 13 |
| `SimPanelRender.lua` | `RENDER_MINOR` 5 | 6 |

`Schema.lua` and `SimTimeline.lua` change in comments only, with no minor (the v1.130.0 CHANGELOG says so for
both). The version keys (CHANGELOG v1.130.0, *Versions in this block*): Options
41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2, Sim 8.3.13.6, Callout 8.1.1.7, WaypointArrow 4.3, kit
revision 73. No `NEEDS_*` floor rises. The 3b grep of the addon's own copy matches the claimed v1.129.0, and
the addon is behind on no file, so there is no cross-major skew.

## 3d Diffs before the copy

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: the 13 files above (the 11 with a minor, plus
  `Schema.lua` and `SimTimeline.lua`) differ in content; `Only in <extract>` for the 214 undeclared icons and
  `media/sounds/callout` (no sounds line, so none). No `Only in libs/LibKa0s` line, so no upstream removal is
  owed.
- The byte diff lists the same 13 files and nothing more: the working tree is CRLF by `.gitattributes`
  (`git check-attr eol` answers `crlf`), the blobs are LF on both sides, and this is the expected reading.
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit`: `README.md`, `framework.lua`, `prose_lists.lua`,
  `prose_selftests.lua` and `secrets.lua` differ. No kit file is new.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, `libs/` and `tests/` dropped: the
addon's own code looks up Bus, Compat, Core (3 sites), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf,
Pool, Schema, Sim, Skin (2), Slash (2), Tooltip (2) and Widgets (6), the same set as at v1.129.0. Of the moved
majors it consumes **Options** (six files moved) and **Sim** (three files moved). It does not look up Callout or
WaypointArrow, which load with the payload and stay unwired.

## 3f Kit revision

`grep -n 'Kit.VERSION'`: `Kit.VERSION = 73` in the extract, `72` in `tests/_kit/framework.lua`. Revision 73
carries LG-12 (`Kit.expose` publishes `SECRET_ERROR`, `secret`, `isSecret`, `reveal`, `installSecretValue` and
the new `installSecretType`, each only where the runner left the key nil; `installSecretValue(env)` reaches the
mock env) and LG-13 (`SKIPPED_DIRS` adds `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`).
The two payloads move together, as the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer)
requires; the whole-folder copy satisfies it by construction.

## 3g Contract delta

Read for the two consumed majors that moved: the v1.130.0 CHANGELOG block (LG-01 to LG-09, LG-REL), the new
documents `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` and
`docs/api/Sim/version-8.3.13.6-docs.md`, each against the page it supersedes (the Options 40 page, restored
whole in this release by LG-06's review fix, and the Sim 7.3.12.5 page, corrected in place by LG-01).

Behavior that reaches this addon under an unchanged signature:

- **OptionsComposeMaster 2** (LG-03): the composed *Test mode* row now declares `default = false`, so *Reset all
  settings* and the General page's *Defaults* call the row's bound `set(false)`. This addon binds
  `NS.SetTestMode(v, "settings")` (`settings/General.lua:103-106`), whose writer returns early when the value is
  unchanged (`core/RangeMaster.lua:312`), so a reset while test mode is off does nothing and prints nothing, and a
  reset while it is on ends it, as options-ui-§15 says. Not a blocker; the case is offered as a test (02, B2).
- **OptionsFlow 4** (LG-09): a drawn row with no `subgroup` after a subsection in the same group is reported
  through `geterrorhandler`. The kit does not mock `geterrorhandler`, so the gate cannot see a report. A probe suite on
  the scratch copy installed a collecting `geterrorhandler` on the mock env (checked as reaching the library:
  `getfenv(NS.Helpers.RenderTabbedSchema).geterrorhandler` is that function) and drew every tab of General (Master
  controls, Presets, Skin), Containers (General and Position on the General entry; Layout, Frame, Number, Text,
  Dot and Spell chips on Display) and Band sets (General, Bands) with two containers made. **0 reports.** Not a
  blocker.
- **OptionsCompose 22** (LG-05): the *From skin* flags tooltip and the *Use the skin's font / texture* tooltips
  now name "the General page > Skin". This addon composes `FontGroup` in `settings/Containers_Display.lua:201`, so
  the new words reach its Number, Text and Caption font blocks. No test or smoke row quotes the old words
  (`grep -rn "this addon's Skin tab\|Font outline setting" --include='*.lua' --include='*.md'`, `libs/` and
  the frozen stores excluded, finds none). Not a blocker.
- **Sim 8** (LG-01, LG-02): `close = false` and `true` are unchanged; the document's corrected H5 asks every host
  to refuse in combat, in an instance and in a group. `modules/Sim.lua:171-174` refuses all three (TS-2 of the
  2026-12-09 test-sim re-look). Not a blocker.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing: the
addon hands the library no attach-time members.

**Blockers.**

1. **Options minor 41's new instance member `O.RefuseInCombat`** (Options 41 doc, the instance table; CHANGELOG
   v1.130.0, LG-07). On the scratch copy the only red case, under both kit profiles, was
   `parity: the Options stub carries every helper the degraded build can reach`
   (`tests/test_surface_parity.lua:98`): `RefuseInCombat is missing (live: function)`. The suite's own rule
   (`tests/test_surface_parity.lua:122-125`) says a stub member with no caller is a copy waiting to go stale and
   joins the stub on the commit that gives it a caller. The re-vendor commit therefore adds `RefuseInCombat` to
   that case's exemption list, with that reason; candidate B1 (02) gives it callers and moves it into the stub in
   its own commit. This is an edit to a test's exemption list, not to `libs/`.

No suite pins a moved minor or the kit revision (`grep -rnE 'KIT_VERSION|Kit.VERSION|MODULES|MINOR' tests
--include='*.lua'`, the kit excluded: `tests/test_loadorder.lua:192`'s `39` is LibRangeCheck-3.0's MINOR). The
Skin facade did not move in this range, and its parity case stays green.

## 3h Unrecorded vendored tags

The skill's 3h listing (horizon 2026-11-20): vendored `v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0
v1.124.1 v1.129.0`, recorded the same eight. Nothing is unrecorded, so no span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 40, the next non-blank line under the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
Kept unchanged. The tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is
unchanged in this range (`git -C ../LibKa0s diff v1.129.0 v1.130.0 -- docs/releasing.md` touches no line of it).
Candidate B4 (Sim `close = "session"`) brings the step panel's close mark back on the idle panel; that mark is
`close`, already declared. There is no `LibKa0s sounds:` line, so `media/sounds/` prunes to none. Hand lists have
drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's
in-client smoke stays the backstop: a pruned icon still resolves to a path and draws blank.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (the kit excluded) finds
`tests/test_mediasetup.lua:116,144` and `tests/test_optionssetup.lua:433`, all narrowed to declared names at
earlier re-vendors. None is a blocker.

## Dead stub mirrors and README

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. The README
carries no provenance line, and its Credits (Open Iconic) stay as they are: the prune keeps the same 15 files.

## Prose pins

The docs that name v1.129.0 or kit 72 as the vendored version: `DEPENDENCIES.md:38,98`, `docs/ARCHITECTURE.md:49`,
`docs/testing.md:78-79`. They move to v1.130.0 / kit 73 in the re-vendor commit. Code comments that cite
v1.129.0 as the release a surface arrived in (`core/SkinSetup.lua:429`, `settings/OptionsSetup.lua:167`,
`settings/Slash.lua:395`) are history and stay.
