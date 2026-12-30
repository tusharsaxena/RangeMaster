# 01 — Current state: Ka0s Range Master

Run date 2026-12-30. Third audit of this repo; deviation prefix **`RM-`** reused. The previous bundle is
`docs/audits/2026-12-08/` (frozen, not edited).

## What was measured

| Item | Value |
|---|---|
| Repo | `RangeMaster`, branch `feat/2026-12-30-pre-release`, HEAD `e2052301e103de954539a1f4c5622a6a3e0b5901`, clean tree, version 2.2.0 plus 21 commits |
| Kind | **Addon** (`RangeMaster.toc`; the detector and the roster agree). The whole standard binds. |
| Standard | **Ka0s WoW Addon Standard v2.153.1**: `AUDIT.md`, `STANDARDS.md` and the 33 section files its Sections list links |
| Standard source | **Network fetch** from raw `master`; `diff -rq` against the sibling `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8` is empty |
| Roster row | `standards/ADDONS.md:36`: Clients `Retail · Forever`; launcher `Enabled · Locked · Test mode · Sim mode`; preview `test`; Sim next to Test mode |
| LibKa0s vendored | **v1.150.0** (`CLAUDE.md:39`), kit revision 84 |

## Status of the previous run's deviations

| ID | Now | Evidence |
|---|---|---|
| RM-03 | **Open, narrowed again**: the callback, one-way and `debug diagnostics` halves are closed; step 8 omits one menu entry | E4 |
| RM-11, RM-11a, RM-11b | **Closed**: the hub is 306 lines, no section over 57; `known-limitations.md` holds the spill, `schema.md` the write routes | E9 |
| RM-12 | **Closed**: `docs/known-limitations.md` agrees with the smoke record | E9 |
| RM-13 | **Closed**: both quirks blocks stamped v2.153.1; the own sections point instead of restating | E9 |
| RM-14 | **Closed**: `docs/forever-probes.md` holds three unanswered probes, with its map row | E9 |
| RM-15, RM-15a | **Closed**: `CM.SetPosition` writes each field through `CM.SetField`, and `docs/schema.md` names both position writers | E10 |
| RM-16 | **Closed**: `modules/FramePicker.lua:143` arms `C_Timer.NewTimer`, canceled at `:86`; no `C_Timer.After` is left in the load list | E3 |
| RM-17 | **Closed**: Display draws six tabs (Layout, Frame, Number, Text, Dot, Spell chips) | E10 |
| RM-18 | **Closed**: 0 functions above CCN 15, max 15 | E7 |
| RM-19 | **Closed as history**: its direction was forward-looking ("Nothing is renamed"), and no plan without a spec has been added since | E9 |
| RM-20 | **Closed**: #19 is closed `state:done`; #17 is `state:done` | E11 |
| RM-21 | **Closed**: the register row now says the picker row's four acts are within `options-ui-§14` | E11 |

New IDs start at **RM-26**: `RM-10`, `RM-14` and `RM-24` already open commit subjects that mean GitHub
*issue* numbers (issues run to #25), and releasing-§2.B17 reads a commit subject as the closing evidence.

## Section by section

- **layout.** `core/ defaults/ locales/ modules/ settings/ media/ libs/ tests/ tools/ docs/`. 127 authored Lua
  files, 43,046 lines; none over 1500. On notice: `tests/test_settings_containers.lua` 1407,
  `tests/test_range.lua` 1343, `modules/Container.lua` 1247, `tests/test_modes.lua` 1129.
- **toc-file.** `## Interface: 120107, 16001`, no load gating, own 128 TGA icon, `LibKa0s.xml` listed once,
  every position annotated; 58 authored files load.
- **library-stack.** Ship folder and kit match the tag; only declared prunings differ (E2). Every shared
  subsystem is consumed through a setup file with a library-absent branch. No hand-rolled console, panel
  toolkit, dispatcher, perf harness or test framework.
- **architecture, savedvariables.** One write seam; container writes go through `NS.CM.SetField`. No raw
  `db.profile` write in the load list outside the registry writers and the load pass. Bus messages are sent
  and heard through `NS.MSG`, never as literals.
- **slash-commands.** 27 commands; reserved verbs answer in either state. One latch
  (`core/LifecycleSetup.lua`) with the `disabled` and `perf` holds. One write survives the stand-down
  (**RM-26**). `tests/test_disabled.lua` carries all ten steps, less one assertion (**RM-03**).
- **launcher.** One broker object; label `Ka0s Range Master`; left opens settings, right the menu.
- **options-ui, skinning.** Composed blocks, `FadeRows` with the tool window scale, header groups, combat
  refusals through the library. The fixed-by-design register is missing (**RM-27**).
- **standalone-windows.** Every title reads without the brand word; not every one is pinned (**RM-30**).
- **debug-logging, performance.** Debug lines gated; 55 offline budget checks, 0 over; the large-data line
  reads none; one in-game capture bundle.
- **clients.** Client questions are asked only through `NS.Compat`; one non-compat reader
  (`modules/Range.lua:205`), which asks it.
- **localization.** No non-ASCII literal in code; dashes are escaped.
- **testing, automated-tests.** E6, E7. The watch list renews four acceptances past their limit (**RM-28**).
- **documentation.** README, `CLAUDE.md`, `DEPENDENCIES.md` in shape. The four-table map covers every live
  doc. One hub sentence is wrong (**RM-29**).
- **line-endings, packaging.** 0 stragglers; every tracked dot-entry is ignored in `.pkgmeta`.

## Recorded-deviation register

Two ratified rows (`skinning-§9`, 2026-11-23; `options-ui-§14`, 2026-11-25), neither trigger fired: both are
recorded deviations, not counted. The two `state:will-not-do` issues, #12 (Edit Mode) and #13 (finer distance
estimate), decline **features**, not rules of the standard, so neither owes a register row.
