# Candidates: LibKa0s v1.124.1 -> v1.129.0

Sources: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`, the CHANGELOG blocks v1.125.0 to v1.129.0, the
`Since` markers in each moved consumed major's new API document (`01_DELTA.md` 3g), and the tag's
`docs/adoption-prompt.md` index. The sweep's plan pre-decides part of this list (01_SPEC.md §6, items RNG-3 and
RV-RangeMaster); the rest the run lead decides under the owner's ruling (adopt the clear wins, each with a
characterization test first; every decline a row in the sweep's `DECLINES.md`, never a GitHub issue).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- LKA-25's secret-first readers: `Core.positive` behind `MakeResizable` and `WidgetsDragHandle`'s `dhNumber`. A
  secret size or width now takes the fallback where it raised (`docs/api/Core/version-21.3-docs.md`,
  `Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`).
- OptionsAppearance minor 8: one 8 px spacer under the Skin tab's skin note (Options 40 doc, line 27).
- LIB-ORB-3's cheaper `M.__fire` in the kit, and LKA-7's receiver renames (no behavior change).

## Class B: host change required

| # | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Sim `d.panel.close = false` (LIB-RNG-3) | `docs/api/Sim/version-7.3.12.5-docs.md:20-41` | `modules/Sim.lua` | replaces host code (`pinPanel`, `PANEL_NAME`) | **adopt, mandated** (RNG-3): fixes a live reach into the library's private `closeButton` |
| B2 | `O.TextRow{gapBelow}` (ISS-LK127) | Options 40 doc `:24`, `:2787` | `settings/Presets.lua`, `settings/Containers_Display.lua` | additive option at 3 sites | **adopt, mandated** (the #127 sites for RangeMaster) |
| B3 | Slash descriptor `isPerfHeld` (LIB-ABT-6) | `docs/api/Slash/version-24.2-docs.md:49-68` | `settings/Slash.lua`, `core/LifecycleSetup.lua` | replaces host code (the per-verb wrap, `NS.RefusalLine`) | **adopt**: retires a host workaround the library now owns, same wording, testable headless |
| B4 | `O.SkinNoticeArm` (LIB-PCS-25) | Options 40 doc `:48-50`, `:4115` | `core/SkinSetup.lua` | replaces host code | decline: mandated only for a `NOTICE_RETRY` poll; this addon's wait is an event edge already dropped on stand-down |
| B5 | Sim `d.panel.onShown` (LIB-ABT-13) | Sim 7 doc `:46-62` | `modules/Sim.lua` | additive | decline: nothing to retire |
| B6 | DebugLog `unchangedSuffix` (LIB-CM-17) | DebugLog 24.17.2.5 doc `:25-39` | `core/DebugLogSetup.lua` | additive, rewords lines | decline: no host gate to retire |
| B7 | `Core.PixelStop` / `Footer{pixelStopAt}` (ISS-LK132) | Core 21.3 doc `:29-37`; Widgets 32 doc `:38` | none | additive | decline: no widget under a foreign frame |
| B8 | `place.width` (ISS-LK131) | Widgets 32 doc `:31` | `modules/Anchors_Screen.lua` | additive | decline: plain-geometry extent |
| B9 | function `tooltip` / `desc` (ISS-LK133) | Options 40 doc | none | additive | decline: every tooltip is static |
| B10 | `O.Section{gapAbove}` (ISS-LK127) | Options 40 doc `:25` | none | additive | decline: no copied `10` or hand-set `lastGroup` |
| B11 | `lib.CreateMediaPicker` (LIB-LKST-17) | Options 40 doc `:40-44` | none | additive | decline: no internal media-picker reach |
| B12 | IconBrowser `fileIdOnly`, `onPickerOpen` / `onPickerClose` | CHANGELOG v1.129.0, *The icon browser* | none | additive | decline: IconBrowser not consumed |
| B13 | Kit `M.__hooks` / `M.__fireHooks` (LIB-DW-18) | `docs/api/testkit/version-72-docs.md` | `tests/test_disabled.lua` | test-only | decline: the mock frames' `__fire` already reaches the hooks |
| B14 | Skin facade `S.Escape(token, text)` (Skin minor 19, LIB-TC-35) | `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.4.10-docs.md:23-35`, `:433`, `:475` | `modules/Anchors_Screen.lua` (`tinted()`, the strip label's three tints) | replaces host code (a `\|cffRRGGBB` format over `S.Color`) | **adopt**: the library now builds the token escape the host formatted itself; the host RGB stays only as the plain-text fallback. Added after review (RV-RangeMaster-ESCAPE: the candidate was missing from this list) |

## Class C: whole-module adoption

| # | Major | Recommendation |
|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new, v1.129.0) | decline: no exportable table view |
| C2 | `LibKa0s-Recipes-1.0` (new, v1.127.0) | decline: out of scope |

The majors already in the payload before this range and still unwired (TooltipBlock, ForeverDB, Verdict, Toast,
Feed, Callout, Charts) moved only by fixes and opt-in fields aimed at their adopters; their premise for this addon
did not move, so they are not re-offered.
