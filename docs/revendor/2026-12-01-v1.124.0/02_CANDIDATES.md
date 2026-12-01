# 02 Candidates (RangeMaster): LibKa0s v1.113.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`"addon": "RangeMaster"` (one scan, then one skeptic pass that refuted, corrected and added). No
candidate was refuted. Line numbers were re-verified against the tree after the re-vendor commit
(RV124-RM) and are given as they stood before RV124A-RM.

## shownwhen-all: `shownWhen = { all = ... }` for the Frame name row

- **Library:** LibKa0s-Options OptionsSwitch minor 2 (v1.123.0, LK-125). `all = { clause, ... }` is an
  AND form, nestable, every path a watched selector. A minor 1 copy reads `all` as no switch, so the
  row would be drawn as today.
- **Evidence:** `settings/Containers.lua:242-245`. The Frame name row (`container.anchor.frame.name`,
  subgroup *On the unit frame*) was gated only by `{ path = "container.anchor.frame.provider", equals
  = "custom" }`. Every other row in that subgroup uses `whenMode("frame")` (defined at `:211`). No
  runtime reader of `frame.name` exists outside the frame anchor and the frame picker
  (`modules/FrameProviders.lua:15`). So a container on screen, at the cursor or on the nameplate,
  with Custom stored, drew a lone Frame name box.
- **Change:** `shownWhen = { all = { whenMode("frame"), { path = "container.anchor.frame.provider",
  equals = "custom" } } }`.
- **Recommendation:** adopt (both passes). Risk minimal: the row is hidden only where it has no effect.

## tooltip-showlines: the element tick's tooltip on Tooltip minor 2 `ShowLines` / `HideFor`

- **Library:** LibKa0s-Tooltip-1.0 minor 2 (v1.123.0, LK-124A). `libs/LibKa0s/Tooltip.lua`
  `lib.ShowLines` (Own, then one AddLine per entry, a `{ left, token, wrap = false }` entry coloured by
  the skin owner's token through `Core.__SkinFacade`, then Show and `PlaceOr`), `lib.PlaceOr`
  (PlaceBeside, else PlaceAttached, else BOTTOM on the element's TOP + `TIP_GAP`) and `lib.HideFor`
  (hides only while the owner still owns the tooltip).
- **Evidence:** `settings/Containers_Display.lua:478-492` `glyphTip`: Own (else `SetOwner(ANCHOR_NONE)`),
  one AddLine coloured by `NS.Skin.Color("gtip.value")` with a `HIGHLIGHT_FONT_COLOR` fallback, Show,
  then PlaceBeside (else the attach-above fallback). `:511` OnLeave hid GameTooltip whoever owned it.
  No test covered the tooltip.
- **Change:** `Tip.ShowLines(glyph, nil, { { left = <text>, token = "gtip.value", wrap = false } },
  nil, { skin = addonName })`; OnLeave becomes `Tip.HideFor(GameTooltip, glyph)`.
- **Recommendation:** adopt (both passes). Two accepted differences: PlaceOr adds a PlaceAttached rung
  between PlaceBeside and the fallback, and with no skin answer the line takes AddLine's default colour
  (cannot happen while RangeMaster's skin owner is registered, `core/SkinSetup.lua:446`).

## draghandle-placespec: DragHandle place spec / unlock anchor / `dock = "anchor"` / openSettings

- **Library:** LK-120, WidgetsDragHandle 18, Widgets 31, WidgetsDragPlace 1. Place fields are exactly
  `{ extent, grow, side, onDrop, snap }` (no lift or offset field).
- **Evidence:** `modules/Anchors_Screen.lua:135-141` placeHandle (BOTTOM on the root's TOP at
  `2 + max(handleLift, captionLift)`), `:146-161` buildHandle, `:163-180` RefreshLift / SetLift;
  `modules/Container.lua:628-652` dockSpec `{ dock = "hud", clear = dragHandle, gap = captionLift }` and
  DockStrips. Lifts set at `modules/Anchors_Mockplate.lua:118,135` and `modules/Container.lua:565-566`.
- **Change (if the owner wants it):** a lifted invisible extent frame per instance, `place = { extent
  = thatFrame }`, strips on `dock = "anchor"`; retire placeHandle, the strip loop in RefreshLift and
  DockStrips; no `onDrop`, no snap.
- **Recommendation:** owner (changes the look: the strip widens to the display and flips under it near
  the top edge).

## pagebanner-four-acts: `O.PageBanner` holds four acts

- **Library:** OptionsTabs minor 18 (v1.124.0, F32): the cap rises to four acts, no member change.
- **Evidence:** `settings/BandSets.lua:21-23` names the act count as one of three reasons the header is
  `O.PageHeader`; the origin line under the band and the grouped picker with disabled header rows
  (`:28-33`) are the other two, and PageBanner still has neither.
- **Change:** none. The comment is reworded at sync-docs.
- **Recommendation:** skip.

## Checked and not applicable

From the discovery record's `notApplicable`: `Core.PixelSize` (no `__PixelSize` read), the TooltipBlock
major (no client item or currency tooltip hooks), Tooltip `FollowGrowth` (no tooltip refilled after
Show), `O.IconChooser` / `IB.Lease` / IconBrowser 3 (no icon setting), WidgetsHeader 3 badge, crop and
shown state (the two HeaderButtons uses, `settings/BandSetDialogs.lua` and `settings/Presets.lua`, have
nothing to badge, crop or hide), Feed (no Feed or Toast), ForeverDB 1-4 (no runtime Forever lookups),
Verdict (no gear logic), Sim 6 `Sim:Cover` (nothing wrapped), Media 14 dash icon (no dash drawn), the kit
`keybindThroughTab` mock (no test swaps it), DragHandle 18's optional X (the close mark deliberately
disables the display), kit revisions 62-67 (no host action), and the other `shownWhen` sites, which are
already correct single or `any` clauses.
