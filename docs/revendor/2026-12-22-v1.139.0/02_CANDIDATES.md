# 02 Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`, the tag's `CHANGELOG.md` v1.139.0 block,
and the `Since` markers in the new API documents it links (`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md`,
`docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md`,
`docs/api/Export/version-2.4.1-docs.md`, `docs/api/TooltipBlock/version-5.2-docs.md`).
No contract blocker (01_DELTA 3g); the degraded Options stub's two new members are a gate fix in the
re-vendor commit, not a candidate.

## A. Delivered on the copy (no host change)

- **A1 VirtualBand never redraws inside its own pass** (WidgetsVirtualBand 2, CHANGELOG "The band is
  never redrawn inside its own pass"). This addon draws no band; delivered with no effect.
- **A2 ReorderPool minor 2 / Reorder minor 9 behave as minor 1 / 8 without the new options**
  (CHANGELOG "A list that passes none of the new options is minor 1's"). The element-order list
  (`settings/Containers_Display.lua:572`) passes none, so it is unchanged; the drag's new
  `__dropAt`/`__clamp` asks fall back to the stride and boundary.
- **A3 A ReorderPool `Release` after a stepped build re-arms stepping** (FU-LK-REV). Not reached
  (no stepped build here).

## B. Host change required

- **B1 `O.KeepOwn` / `O.KeepDefer`** (OptionsTabbed 6): host objects and late fills on a kept tab body.
  Would touch `settings/BandSets.lua`, `settings/Containers.lua`. Additive. This addon draws no kept
  body (`keep` is not set on any `RenderTabbedSchema` call). Recommendation: defer.
- **B2 ReorderPool kinds, heights, headings, host widgets, stepped first build; `W.RowBox`**
  (WidgetsReorderPool 2, WidgetsReorder 9). Would touch `settings/Containers_Display.lua`. Additive.
  The element-order list is one kind of fixed-height row; nothing to gain. Recommendation: defer.

## C. Whole-module or unconsumed-major adoption

- **C1 Export window chat, rows and memory** (ExportWindow 4, ExportChat 1). This addon does not
  consume `LibKa0s-Export-1.0` (01_DELTA 3e). Recommendation: defer.
- **C2 TooltipBlock role fonts survive another addon's show** (TooltipBlock 5, TooltipBlockRoles 2).
  Not consumed. Recommendation: defer.
