Delta: LibKa0s v1.133.0 -> v1.134.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` (tag
object e977ef52, commit a7d4b3a8), never the sibling tree. The tag is **local only** and is pushed at the
run's finalize. Run under Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (M2, item FF-1,
branch `feat/2026-12-15-fade-fold-marker`), following `/dev-copilot:wow-revendor-libka0s` 2.30.0 with no
owner interview: the run's plan (calls C1-C8) and its host brief (`plan-data/api-brief.md`) decide
adoption, and the run makes no GitHub writes.

## Step 0 pre-flight (this addon)

Newest single-tag bundle `2026-12-14-v1.133.0`, line 1 base v1.132.0; the provenance line before the
commit that vendored v1.133.0 (RV133-RM) names v1.132.0: `ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` printed `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).`
- The last payload commit's line names v1.133.0. The two answers agree.
- Before the copy, `diff -rq --strip-trailing-cr <v1.133.0>/testkit tests/_kit` was empty, and the same
  against `libs/LibKa0s` listed only the undeclared icons and voice packs: `payload-matches`.
- Base: **v1.133.0**. `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: `dae90103` LK-139 releasing.md,
  `c0f12ea0` the merge of the issue batch, `dad7f028` LK-FOLD, `0605e005` LK-FADE, `c3d7a6a8` LK-REV,
  `fda63234` LK-REL v1.134.0, `c80e28ef` the release gate's CCN splits, `a7d4b3a8` the release record.
  `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit`: 15 files, 932 insertions, 44
  deletions.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | 6 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | 9 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | 14 |
| `DebugLog.lua` | `MINOR = 24` | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | 2 |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | 8 |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | 5 |
| `WaypointArrow.lua` | `MINOR = 4` | 5 |

Every other file at its v1.133.0 minor. One file added (`WidgetsFade.lua`, loaded after
`WidgetsFramePick.lua`), no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

After the whole-folder copy and before the prune, all four diffs (content and bytes, both payloads) were
empty. The prune kept the 15 declared icons and removed `media/sounds/` (362 files), as before.

## 3e Consumption

Unchanged from the v1.133.0 bundle. Widgets is looked up at `modules/Container.lua:142`,
`modules/Anchors_Screen.lua:70`, `modules/Elements_Indicator.lua:32`, `settings/Presets.lua:186`,
`settings/BandSetDialogs.lua:45` and inside two page builders; Options at `settings/OptionsSetup.lua:37`.

## 3f Kit revision

`Kit.VERSION` 75 -> **76** (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`); the whole-folder copy
keeps the pairing. No suite here pins `KIT_VERSION`.

## 3g Contract delta

- **Library windows' `IsShown` is logical** (DebugLog 25, PerfPanel 15, SimPanelRender 8, WaypointArrow 5).
  Host readers: `core/PerfSetup.lua:96` (`not NS.DebugLog:IsShown()` before a Show: a show during a
  fade-out now reverses it, which is the wanted answer) and `NS.SimShown` (the Sim mode row's tick, which
  now drops at the start of a fade-out). Neither needs a change.
- **Blocker, fixed in the re-vendor commit:** `tests/test_surface_parity.lua`'s Options case reported the
  new instance member `FadeRows` missing from the degraded stub. Under the parity file's no-caller rule it
  is exempt in FF-1, and the commit that gives it a caller (FF-2) moves it into the stub.

`grep -rn '__Attach[A-Za-z]*' core modules settings --include='*.lua'`: no site.

## 3h Unrecorded tags

None: v1.133.0 has its bundle (`../2026-12-14-v1.133.0/`).

## 3i Icons

`LibKa0s icons:` at `CLAUDE.md:40`, kept: chevron-down, chevron-up, clear, close, confirm, copy, expand,
eye, info, minimise, move, reset, segment, settings, volume-high. v1.134.0 adds no library-drawn icon (the
fold's marker is a FontString). No `LibKa0s sounds:` line; no provenance split owed.

## 3j Whole-folder icon tests

Unchanged: none.

## Re-pins

`grep -rnE 'MODULES\.|_MINOR|KIT_VERSION' tests/*.lua` finds no pin of a moved minor. Prose pins moved with
the tag: `DEPENDENCIES.md` (the LibKa0s row and the verify line), `docs/ARCHITECTURE.md:49`,
`docs/testing.md:79-80`.
