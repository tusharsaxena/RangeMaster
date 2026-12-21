# 02 Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the tag's `CHANGELOG.md` v1.138.0 block (lines 13-170, each "What a consumer owes" / "To adopt")
and the `Since` markers of `docs/api/` for the moved majors this addon consumes (3e).

## A. Delivered on the re-vendor alone

- A1 (#140) Header titles bound against the far-side controls, centred while they fit
  (`SkinPaintTitle` 1, `WidgetsHeader` 8). No host change: RangeMaster never lays a title itself.
- A2 (#160) Kept tab bodies survive rail, section, profile, skin and unit switches; a first visit draws
  above the fold first (Options 43, OptionsFlow 5, OptionsTabbed 5, OptionsScroll 15, OptionsNav 8).
- A3 (icon crop) `S.IconBorder` and `W.IconText` default to `Core.ICON_CROP` 0.08 (CoreIcon 1,
  SkinPaintExtras 20, Widgets 35); library-drawn icon art crops at 0.08 with no host change.
- A4 (#143) `S.Font` takes a role; the fold's mode word wears the title's face (SkinEUI 6).
- A5 (#161) `IsDragging()` on `ReorderList` (WidgetsReorder 8); the existing sites keep working.
- A6 (#153) `LibKa0sForever.xml` split: this addon ships none of ForeverDB, Recipes or GatherNodes
  (`LibKa0s forever: no.`), which it never looked up.

## B. Host change required

| # | Candidate | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Hand-written crops of game icon art -> `Core.CropIcon`/`Core.SetIcon`/`W.IconText`; player zoom through `Core.IconFloor` | CHANGELOG v1.138.0 line 29; owner R10, R11, R18 | spell chips, presets, any `SetTexCoord` on icon art | replaces host constants | adopt: this run (IR-R-RangeMaster step 1) |
| B2 | `ReorderList` sites -> pooled `ReorderPool` (or stay with the reason recorded) | CHANGELOG line 142 (WidgetsReorder 8, WidgetsReorderPool 1); owner R17 | `settings/Containers_Display.lua:569`, `settings/Containers_SpellChips.lua:297` | replaces | adopt: this run (IR-R-RangeMaster step 2, matrix row "QuickComms, RangeMaster: #161") |
| B3 | #142 TooltipBlock roles | CHANGELOG line 74 | — | additive | deferred, out of scope (R16 names four other addons) |
| B4 | #141 shared waypoint provider | CHANGELOG line 82 | — | additive | deferred, out of scope (no waypoint feature) |
| B5 | #154 `stepReports` diagnostics | CHANGELOG line 66 | `core/DebugLogSetup.lua` | additive | deferred, out of scope (not in this addon's matrix row) |
| B6 | #159 stepped export job | CHANGELOG line 121 | — | additive | deferred, out of scope (not in this addon's matrix row) |
| B7 | #162 `W.VirtualBand` | CHANGELOG line 150 | — | additive | deferred, out of scope (DropWatcher, CharacterLedger only) |
| B8 | `KeepProbe` for host tab shapes no refresher redraws | `OptionsTabbed.lua:345` | settings pages | additive | adopt: this run (IR-R-RangeMaster's #160 suite check) |

## C. Whole-module adoption

Unconsumed majors (TooltipBlock, WaypointArrow, Recipes, ForeverDB) have no RangeMaster use; none offered.
