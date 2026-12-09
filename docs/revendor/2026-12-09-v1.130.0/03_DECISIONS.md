# Decisions

No owner was present for this run. The run lead's ruling for the adoption interview stands in for it: adopt every
candidate the addon polish's `GAPS.md` names for RangeMaster in a consumer list (G-02, G-11, G-21, G-22, G-23, G-36),
plus any other whose value clearly beats its cost, and decline the rest with a reason here. A decline would
normally be filed as a GitHub issue. This run makes no GitHub writes, so a decline worth tracking is a row in
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/RangeMaster.md` instead.

Order: fixes a live defect, then closes a recorded gap, then new capability; ties go to the smallest blast radius.
Each decision was written here as it landed.

| # | Candidate | Decision | Why | Recorded |
|---|---|---|---|---|
| B1 | `O.RefuseInCombat` at the settings confirmations | adopt | A live defect: four confirmations accept mid-pull today, and options-ui-§2 makes the refusal a MUST from this re-vendor (anti-pattern #132). GAPS G-37 asks every host with a settings-page StaticPopup to sweep its confirmations at re-vendor | commit `eb38b9d` |
| B2 | *Reset all settings ends test mode* case | adopt | G-11's consumer list names RangeMaster | commit `754550e` |
| B6 | Documentation map names `docs/settings-rework/`; the dead seed-research waiver goes | adopt | G-23's consumer list names RangeMaster; it also settles side finding TS-S-1 | commit `4c56a54` |
| B5 | Kit 73's secret simulator off `Kit.expose`, and `installSecretType` on the form guard | adopt | G-22's consumer list names RangeMaster (optional cleanup). `installSecretType` is taken too, because it makes one existing case able to fail | commit `b7e8ff4` |
| B3 | `O.PageHeader{ layout = "Flow" }` for the Band sets header | adopt | G-36's consumer list names RangeMaster's `settings/BandSets.lua:886-905` block | commit `f64924b` |
| B4 | Sim `close = "session"` | adopt | G-21's consumer list names RangeMaster ("compliant, re-check on re-vendor"); the LG-02 entry says RangeMaster MAY switch. The value clearly beats the cost: the idle panel gets its close mark and Escape back, and a running session is pinned exactly as now | commit `cc6c4f3` |
| B7 | composer `needs` | not now | The composed half alone would leave the hand rows on the same tabs without the tail; worth one sweep of both halves. G-29 does not name RangeMaster | side-findings row `RV130-1` (severity low) |
| B8 | `O.Section{ parent }` | never | No bespoke editor container here; every heading draws into the page scroll | here only (no tracking value) |
| C1 | Callout `tag` | never (settled) | Callout is unwired here | here only |
| C2 | WaypointArrow `sampleStrip` | never (settled) | WaypointArrow is unwired here | here only |
