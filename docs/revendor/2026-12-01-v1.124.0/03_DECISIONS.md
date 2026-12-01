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
