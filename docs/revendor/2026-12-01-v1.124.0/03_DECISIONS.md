# 03 Decisions (RangeMaster): LibKa0s v1.113.0 -> v1.124.0

Pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` ("Owner rulings",
asked upfront on 2026-12-01, and the lead's detail rulings). No interview, and no issues are filed
(owner rulings of 2026-11-06 and 2026-12-01).

| Candidate | Decision | Ruling | Item | Reason |
|---|---|---|---|---|
| shownwhen-all | **Adopted** | Clear-win adoptions: the lead adopts every candidate both discovery passes rated `adopt` | RV124A-RM | Fixes a real orphan row with one declarative clause. Re-verified on the v1.124.0 tree: the characterization case drew Frame name on screen with Custom stored, and now draws it only on the unit frame with Custom chosen. The vendored OptionsSwitch 2 always wins LibStub; an older copy would only fall back to today's drawing. |
| tooltip-showlines | **Adopted** | Clear-win adoptions (as above) | RV124A-RM | The addon's only bespoke tooltip is the wrapper LibKa0s#124 promoted. The host's Own / AddLine / Show / PlaceBeside / fallback body and its unconditional hide are retired, not wrapped. Feature-detected (`Tip.ShowLines`, `Tip.HideFor`): with no Tooltip minor 2 the tick shows no tooltip, because the element list it sits in is a LibKa0s-Widgets ReorderList and does not exist without the library. HideFor fixes the hide of another frame's tooltip. |
| draghandle-placespec | **Adopted** | DragHandle place spec (#120): adopt in all six (AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, RangeMaster, QuickComms) | PS-RM | Owner ruling. Lead detail: `place = { extent = <frame>, grow = <growth> }`, no `onDrop` and no snap, so the addon's own save path keeps saving the point; the TEST/SIM strip docks with `dock = "anchor"`; every host move path calls `handle:Place()`; keep all three strip marks (AF-STRIP-AT); re-pin the draghandle, sim-strip and perf cases that move. |
| pagebanner-four-acts | **Declined** | `plan-data/declined.tsv`: skeptic skip | none | Only one of the three reasons for the bespoke Band sets header goes away; moving to PageBanner would lose the origin line and the grouped picker with disabled headers. The comment at `settings/BandSets.lua:21-23` is reworded at sync-docs (SD124-RM). |

## PS-RM detail decisions (2026-12-01)

- **Extent, not the bare root.** `place.extent` is an invisible child of the root, as wide as it,
  reaching over its top by the higher of the mockplate stand-in's and an outside-top caption's reach
  and under its bottom by the lower pair's. The place spec has no lift or offset field, and the extent
  is "the whole visible block" the library docs ask for. This keeps the caption and stand-in
  clearance the retired `placeHandle` lift gave, and gives a flipped strip the same clearance below
  (an outside-bottom caption, a stand-in hanging under the display), which the old code never needed.
- **No `grow`.** A display has no growth direction: a Fit container grows around its stored point,
  which a drag rewrites to whatever corner the client picks, so a side read from that point would move
  the strip from one side to the other as the display crosses the middle of the screen. Without
  `grow` the strip stays on top, where it is today, and only the screen's top edge flips it.
- **No `onDrop`, no `snap`.** `Screen.DragStop` keeps saving the client's point through
  `NS.CM.SetPosition`. Every move path calls `handle:Place()`: `Track` (every apply: a drag's save,
  Reset position, a profile change, an appearance pass), `DragStop`, `RefreshLift` (a lift, a caption
  reach or a root resize) and the lock change.
- **The handle is built hidden for a preview strip.** The TestStrip docks with `dock = "anchor"` on
  the handle, so a strip built while locked builds the hidden handle first. This retires
  `inst:DockStrips` and the re-dock on the first unlock. A per-plate instance wears no handle, so its
  TestStrip keeps `dock = "hud"`.
- **Degraded.** Without `KW.AnchorSide` (no WidgetsDragPlace), the frame drags itself, as it does
  without the library.

## PS-RM review follow-up (2026-12-01)

The independent review of the PS-RM commit failed it on one visible change the commit did not
record. These are the changes made for it.

- **Visible change: the locked TEST/SIM strip's width.** The HUD dock pinned the locked TestStrip to
  the root's two top corners, so it was exactly as wide as the display. The anchor dock sizes it to
  the hidden drag strip, which is as wide as the extent or its own label and marks, whichever is
  wider. Over a display narrower than the bare marks (about 116 px) the strip now overhangs it
  evenly on both sides. This follows from the lead's `dock = "anchor"` ruling and is kept.
- **The hidden strip carries no label.** `showHandle` set the label only on a show, so a display
  that had been unlocked kept the name and the preview tag, and its locked TestStrip was wider than
  the same display's before the unlock. The label is now emptied whenever the strip hides, as it is
  when it is built for a preview strip, so the locked width depends on the display alone. Pinned by
  `test_locked_preview_strip_width`. ANCHOR-16 and its pending row state the width.
- **RefreshLift re-places only while something shows, out of combat.** `Layout` calls it on every
  root resize. The extent always follows; `handle:Place()` (which re-measures the width) runs only
  while the drag strip or a docked preview strip shows and never in combat, where the library's
  OnSizeChanged watch on the extent places the stack without the re-measure. Pinned by
  `test_refresh_lift_spares_hidden_and_combat`.
- **No read of the library's private `__dock`.** `showStrips` places through the drag strip whenever
  the instance has one and is not on a plate, which is exactly when `dockSpec` docks on it.
- **The degraded path re-docks on a caption change.** Without the place spec the handle is false and
  the TestStrip is HUD-docked; `Layout` now re-docks it on a new caption reach as it does a per-plate
  instance's (`dockPlateStrips`, renamed `dockHudStrips`). Pinned by
  `test_caption_lift_without_place_spec`.
- **The TestStrip right-click case** now pins what a client can reach: unlocked the TestStrip is
  hidden beside the tagged drag strip, and locked it takes no mouse and a right-click opens nothing.
