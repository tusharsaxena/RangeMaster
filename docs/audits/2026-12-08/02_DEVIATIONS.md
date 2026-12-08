# 02 — Deviations: Ka0s Range Master

Audited against Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**. Prefix `RM-` (assigned 2026-11-18),
reused; recurring deviations keep their IDs, new ones continue from RM-11. Grades follow `AUDIT.md` step 5:
impact, not rule strength, and every row names the rule's strength beside its grade.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline: root deviations only** | 0 | 0 | 10 | 2 | **12** |
| Total, including `derived from` dependents | 0 | 0 | 13 | 2 | **15** |

| MUST failures | Roots | Including dependents |
|---|---|---|
| Count | **8** (RM-03, RM-11, RM-12, RM-13, RM-14, RM-15, RM-16, RM-18) | **10** (+ RM-11a, RM-15a) |

SHOULD failures: 2 roots (RM-17, RM-19), 3 including RM-11b. Info: 2 (RM-20, RM-21). The recorded
(accepted) deviations and the owed-at-adoption list below carry no severity and are in neither tally.

Register reconciliation: `## Documented deviations` holds two ratified rows; both gaps are filed below as
**recorded deviations**, not counted. No `state:will-not-do` issue exists, so nothing is declined without a
row.

## Deviations

| ID | Section | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| **RM-03** | slash-commands-§7 (*The conformance test every addon ships*), testing-§12, debug-logging-§14 | Low | MUST | *Recurs, narrowed.* `tests/test_disabled.lua` now walks all ten steps with `-- red under:` on 3, 6 and 10. Three halves remain, two of them new in v2.127.0: (a) step 1's `R_on` and step 3's empty set omit the one callback registration the addon owns, LibRangeCheck-3.0's `CHECKERS_CHANGED` (`core/RangeMaster.lua:144`/`:146`); its stand-down is pinned only in `tests/test_range.lua:827`, by calling `UnregisterLifecycleEvents` directly rather than through the write seam; (b) step 6 never fires the two one-way registrations (`HookScript` on the cast bar's `OnShow`/`OnHide`, `modules/Anchors_Nameplate.lua:99-100`; `SettingsPanel:HookScript("OnHide")`, `settings/BandSetDialogs.lua:138`) with the three zeros asserted, nor checks stand-up applies what they skipped; (c) step 7 dispatches every row bare, so `diagnostics`' second form `/rm debug diagnostics` is never dispatched while disabled. | Add the LRC callback to the baseline/empty-set assertions through `disable()`; a step-6 case that fires `barToggled` and the SettingsPanel hook while disabled (zero writes/prints/shows) and asserts the re-place after `enable()`; dispatch `debug diagnostics` in step 7. |
| **RM-11** | documentation-§3 (*the spill rule*; Tier 2 `known-limitations.md`) | Low | MUST | `## Known Limitations` (`docs/ARCHITECTURE.md:275-380`) is **106 lines**, past the ~60 that makes `docs/known-limitations.md` required, and the map's Conditional row (`:410`) records it *Not applicable* because the section "is under ~60 lines" — a row asserting something false, which §3 grades above the bare omission (doc-only, so it stays Low). | Spill the section to `docs/known-limitations.md`, leave a summary and one link, and change the map row to *Present*. |
| RM-11a | documentation-§3 (*the spill rule*) | Low | MUST | *derived from RM-11.* `## Settings Schema` (`:89-168`) is **80 lines** and has not spilled; its naming obligations would move whole to `docs/schema.md`. | Spill to `schema.md`, moving the registry and named-state sentences complete (never split). |
| RM-11b | documentation-§3 (*whole file ~400 lines*) | Low | SHOULD | *derived from RM-11.* The hub is **441 lines**; the two spills above bring it back under ~400. | Closes with RM-11 and RM-11a. |
| **RM-12** | documentation-§5 (docs in sync with code) | Low | MUST | Known Limitations states three things the recorded owner smoke results contradict: the chime "not yet heard on WoW Forever (SOUND-1)" (`docs/ARCHITECTURE.md:330-331`) vs SOUND-1 *PASS (owner, 2026-11-24, both clients)* (`docs/smoke-tests.md:1009`); Forever's interact rungs and both clients' seed IDs "not yet confirmed in a client" (`:336-338`) vs RANGE-3 and RANGE-5 PASS; "Retail and RANGE-7 still open" (`:342`) vs RANGE-7 PASS. The same RANGE-7 claim repeats in `docs/midnight-quirks.md:368`. | Run `/dev-copilot:sync-docs`; rewrite each claim from the smoke results (or reopen the smoke row if the result is wrong). |
| **RM-13** | forever-quirks-§1 (own section MUST NOT restate the block; one file per client) | Low | MUST | v2.127.0's Forever catalog promoted four RangeMaster entries; the own sections still carry them: `docs/forever-quirks.md:329` (nameplate on WORLD strata) and `:339` (which event a talent point fires), and in `docs/midnight-quirks.md` the entries at `:345` (a 0-to-0 melee spell answers in range from any distance) and `:363` (reported range includes talents) whose Forever measurements of 2026-11-19 and 2026-11-24 belong under the Forever file, not the Retail one. | Prune the four restatements (keep any addon-specific *Do* that the block lacks as a one-line pointer to the catalog entry), and move the remaining Forever measurements into `docs/forever-quirks.md`'s own section. |
| **RM-14** | documentation-§3 (Tier 2 `forever-probes.md`, v2.127.0; *Not applicable is a valid state, and it MUST be stated*) | Low | MUST | `## Documentation map`'s Conditional table (`docs/ARCHITECTURE.md:399-412`) has **no row** for `forever-probes.md`, and the probe state cannot be read from the tree: the Forever own section still lists entries as *not measured* (`docs/forever-quirks.md:324` item yards, `:339-341` talent event, `:346` `NAME_PLATE_UNIT_ADDED`) while the smoke file records RANGE-9 (the talent-event probe) as PASS with no event names written down. Clients includes Forever, so the trigger turns on whether an owner probe is unanswered. | Decide each *not measured* entry with the owner: unanswered ones go on a `docs/forever-probes.md` sheet (verb or steps, what to read, safe default, owner-only `Result:` line) and the row reads *Present*; if none is open, the row reads *Not applicable* and the own section records the results. |
| **RM-15** | architecture-§5 (single write seam; (a) a schema-row write outside the helper), documentation-§3 (registry writers named) | Low | MUST | A drag's stop and *Reset position* write `container.anchor.point/relPoint/x/y` — paths the Position tab's rows address (`settings/Containers.lua:252-261`) — through `NS.CM.SetPosition` (`modules/ContainerManager.lua:244-252`, called at `modules/Anchors_Screen.lua:96`) and `NS.CM.ResetPosition` (`:322-324`), not through the rows' seam (`NS.SetByPath` → the stamped row `set` → `NS.CM.SetField`). The drag stores whatever `round(x)` gives, bypassing the row's `min = -2000, max = 2000` validation. No user-visible defect was found; latent. | Route both through `NS.SetByPath("container.anchor.*", …)` (or have `SetPosition` call `CM.SetField` per field with the row validation), as `/rm set container.anchor.x` already does. |
| RM-15a | architecture-§5 (registry writer named) | Low | MUST | *derived from RM-15.* The hub's container-writer list (`docs/ARCHITECTURE.md:152-156`) names `SetField` and `MarkSeeded` but neither `SetPosition` nor `ResetPosition`, though `docs/data-flow.md:304-306` describes both. | Closes with RM-15 (or name both in the list if they stay). |
| **RM-16** | slash-commands-§7 (every timer canceled; the one-shot `C_Timer.After`, v2.127.0) | Low | MUST | `modules/FramePicker.lua:127` arms `C_Timer.After(0, …)` on Enter or Escape to restore the overlay's keyboard propagation. It returns no handle, so `FramePicker.Stop` (`core/LifecycleSetup.lua:33-34`) cannot cancel it. The window is one frame and the body touches only the addon's own overlay, so it is effectively unreachable — but v2.127.0 names exactly this shape as the finding "whatever its body checks". | Arm it on `C_Timer.NewTimer(0, …)`, keep the handle on the module, cancel it in `FP.Stop()`. |
| **RM-17** | options-ui-§13 (strip length: at most six labels on a rail page) | Low | SHOULD | The Containers page's **Display** rail entry draws seven tabs — Layout, Frame, Number, Text, Label, Dot, Spell chips (`settings/Containers_Display.lua:71-72`; `docs/settings-panel.md:90`). | Merge two tabs (e.g. Number and Text, or Label into Text), or move one to its own rail entry. |
| **RM-18** | automated-tests-§3 (*The release gate*: zero functions above CCN 15), automated-tests-§4, anti-pattern #51 | Low | MUST | The sighted complexity suite now reports **6 functions above CCN 15** (max **37**, `Instance.Layout`, `modules/Container.lua:520-588`), where the newest record `20261118-100423` read 0 / max 15; that record is **176 commits behind HEAD** and the `RESULTS.md` watch list is empty because nothing has been recorded since. No release has been cut since, so this is not a missed checkpoint yet — but the 0.1.0 tag would be refused today. | Before the tag: refactor or rule on each of the six (most are mixed real branching and guard chains, see 03_EVIDENCE E15), then record a release run so the watch list carries them. |
| **RM-19** | documentation-§3 (*The shape of `docs/superpowers/`*) | Low | SHOULD | Two plans written after the last audit have no matching spec: `plans/2026-11-19-dynamic-bands.md` (its research sits in `specs/` as `2026-11-19-dynamic-bands-research.md`, not `-design.md`) and `plans/2026-11-19-presets-and-dot-styles.md` (no spec). The 2026-11-25 and 2026-11-26 pairs are well formed. | Nothing is renamed; the next pair uses one `<topic>`, and research goes under `research/`. Reported once; history from here. |
| **RM-20** | audit-review-history (issue store as the decision store) | Info | — | RangeMaster#19 ("Dead exports: Container.PreviewKind and Container.ShowsAll") is still open though `f22cf87` removed both exports; #17 is closed but still labeled `state:untriaged`. Label strays, not deviations. | Close #19 `state:done`; relabel #17. |
| **RM-21** | audit-review-history (report a register row whose cited rule changed) | Info | — | The `options-ui-§14` row's rule changed in v2.127.0: the band row may now carry the picker and **four** acts (`O.PageBanner{ acts }`). The Band sets picker row already carries exactly four, so that half is now plainly compliant; the row's substance — the origin line drawn as a second band row — is still outside §14, and its trigger has not fired. The row stands. | Optionally narrow the row's *What differs* to the second row alone. |

## Recorded deviations (accepted; not counted)

| Register row | Rule | Decided | Re-check trigger | State |
|---|---|---|---|---|
| Containers keep their own looks (`NS.CONTAINER_TEMPLATE`) | `skinning-§9` (*Every option default follows the skin*) | 2026-11-23 | The owner names these options | Not fired; RangeMaster#15 (open, triaged) reasons the follow-up |
| Band sets origin line under the picker row | `options-ui-§14` (*The band is ONE ROW*) | 2026-11-25 | The standard rules on a second band row, or the owner moves the origin acts | Not fired (RM-21 reports the rule's v2.127.0 change) |

## Owed at adoption (no severity; not counted, no issue filed)

library-stack-§7, *What a re-vendor owes and what adoption owes*. Read from code: the report seam
(`:Report(`, no hit; LibKa0s#79), the launcher's `extraEntries` (no hit; #87) and the tooltip placers of
`LibKa0s-Tooltip-1.0` (`PlaceBeside`/`PlaceAttached`, no hit; #92) are not adopted. The title-bar strip
(`HeaderButtons(`) **is** adopted (`settings/BandSetDialogs.lua:97`, `settings/Presets.lua:409`) and was
checked: owner = `addonName` (= the launcher's `name`), the dialog is a `companion` with no gear, the preset
picker carries settings · close. No sample person is typed (`Sim.Sample` not needed: the sweep has no named
unit). Per the run's instruction, adoption declines are collated here rather than filed as issues.

## Checked and compliant (not entries)

Kind and roster row; TOC fields, order, position annotations, `test_toc_paths`; IconTexture; unpublished-ID
comment; whole LibKa0s vendoring, icon and sound subsets, provenance and icons lines, both `diff -r`s;
README (H1, bare badge, no logo, no library inventory, no numbered list, no font text, `/rm skin` in Usage,
Credits for Open Iconic, Reporting a bug); `.pkgmeta` (a)–(c) incl. v2.127.0's `CLAUDE.md`/`DEPENDENCIES.md`;
`.gitattributes` body and 0 strays; generator placement (`tools/`); no `Bindings.xml`; LOC census and gate;
re-vendor store complete; bus constants and casing; `SafeRegisterEvent`; hooks resolve in wow-ui-source and
drive no Blizzard handler; no chat sent as the player; no `probe` verb; clients checks (dual TOC, no project
reads, per-client table, two seed lists, both profiles green, DB2 validation); frame layering (a)–(i);
skinning (a)–(k) as read; display characters; close-button wrapper; no settings-window close in combat;
media pickers; Master controls incl. Test mode and Sim mode; launcher; diagnostics dump; library debug
sinks; enable/disable aliases; lock/unlock (MAY); the latch (one, two holds, perf session-only); lint scope
and no top-level `ignore`; complexity sighted (kit 68); doc map four tables, Tier 1, other Tier 2 rows;
documentation-§6 citation forms; quirks blocks byte-identical to v2.127.0.
