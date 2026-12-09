# Settings rework 2026-12-09: plan and ledger

Phase 2b of `/dev-copilot:wow-settings-rework`, run on `02_PROPOSAL.md` as approved in `APPROVAL.md`
(approve-amended). The proposal files are frozen; only the ledger below moves. Work lands on
`feat/2026-12-09-addon-polish` (the run's branch, per the run lead's fences in
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md`), not on a branch of its own.

## The approved layout

`02_PROPOSAL.md` section 2, with the five open decisions answered (a):

- **Containers rail:** General, Display. Visibility and Sounds are subsections of General > General.
  Sounds is `shownWhen` the unit is a single one (`V.SINGLE_UNITS`).
- **General > General:** Enable this container alone (`solo`), then *Name and what it tracks* (Name,
  Unit, Band set, Friendly band set), *Visibility*, *Sounds* and its note, then the acts.
- **Display > Layout:** *Arrangement* (Direction, Align, Spacing, Padding), *Size and opacity*
  (Container scale, Container opacity, Size, Width, Height), then the Element order list. Width and
  Height are `shownWhen` Size is Fixed size.
- **Display > Number:** Show number alone, *Reading* (Format, Number and text on one line), Font.
- **Display > Text:** Show band label alone, Font with Uppercase last, *Caption*, *Caption font*.
- **Display > Dot:** Show dot alone, *Shape and size*, *Style* (`shownWhen` an art shape), *Color*.
- **Display > Frame:** Band tint opacity at order 140 (S-3).
- **Band sets > General:** *Name and matching* with the Used by readout under it, then *Unknown range*.
- **General page:** the header Defaults tooltip says it is a page reset; the preset picker's footer
  reads *Change it later on the General page > Presets.*

## The owner's answers

Q1 to Q5 all (a), and the eight amendments of `APPROVAL.md`, all applied:

1. S-3 fixed: Band tint opacity 130 -> 140; `test_display_order_unique` pins it.
2. `containers_visibility` and `containers_sounds` retired from `VALID_PAGES` (comment: two rail
   entries), the two rail-tooltip locale keys removed, the test references updated. The rows moved into
   `settings/Containers.lua`, the smaller change: `settings/Containers_Visibility.lua` and
   `settings/Containers_Sounds.lua` are deleted, with their TOC lines.
3. Row 50's tooltip: the final text of `APPROVAL.md`, the old sentence replaced.
4. The Containers General entry's rail tooltip rewritten; the header Defaults sentence (XC-28) kept
   word for word.
5. Width and Height lost `disabledIf` and *while Size is Fixed size*.
6. S-4 covered by the CONT-7 rewrite. S-1, S-2 and the two gap candidates: see below.
7. Smoke sign-offs cleared only on the rows whose steps changed.

## Claude's calls

- **The rail's `hiddenFor` went with its one user.** No entry hides any more, so `railSections` lists
  every entry; a page still held on a retired key heals to General (`settleSection`).
- **The Sounds note gained `gapBelow`.** It now sits over Duplicate container, which the flush-note
  case caught.
- **The no-style note went.** With Style hidden for Bar and Spell icon, the note over grayed tiles
  can no longer draw; its locale key is removed. The tiles keep their gray paint for the frame between
  a Shape write and the redraw.
- **Style while Show dot is off.** It stays shown for an art shape (options-ui-§22, *Hidden is not
  disabled*). No row on any Display tab is dimmed by its master switch today, so none was added to
  Style alone: that would be a behavior change outside the move fence, and the Dot tab's other rows
  would still read undimmed beside it.
- **The master switches are `solo`.** Show number, Show band label and Show dot sit alone on their
  lines, as the proposal's diagrams draw them. Shape and Size (px) pair, and Format pairs with the
  join.
- **The General Defaults tooltip** reads *Restore every Master controls and Skin setting on this
  profile to its default. The minimap button, your containers, your band sets and your other profiles
  are kept.* The minimap claim was checked headlessly: `H.RestoreDefaults("general")` leaves a hidden
  minimap button hidden.
- **Smoke rows whose steps changed:** PANEL-3 (the tooltip check), DRAW-7, CONT-1, CONT-2, CONT-5,
  CONT-7, CONT-9, CONT-11, VIS-1..3. CONT-10, CONT-12 and PRESET-6 had no sign-off and got the new
  words. CONT-4 kept its sign-off (one word, *caption text*, where the act is unchanged). SOUND-1 and
  SOUND-2 kept theirs: their steps name no settings path and did not change.

## Side findings left alone

- **S-1** (`skin.pickerSeen` reset by the General Defaults): owed as a `state:untriaged` GitHub issue.
  This run's fences allow no GitHub writes, so it is recorded, with evidence, as a side-findings row
  for the run lead (Ka0sAddonsCommonTasks
  `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/RangeMaster.md`), which the run lead's ruling
  counts as filed.
- **S-2** (*Never* missing from per-container *Show*), **the Name-row gap** (Q4) and **the
  acts-after-subsection gap**: standards gap candidates, sent to the run lead
  (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/gaps/RangeMaster.md`). Not rows in
  this repo's register.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | 985c180 |
| 2 | Rows: Visibility and Sounds folded into General; Layout, Number, Text, Dot and Band sets subsections; S-3 | done | 985c180 |
| 3 | Hooks: the Sounds note on `afterSubgroup` (merged with Pick on screen's), the Used by readout on `afterSubgroup` | done | 985c180 |
| 4 | Duplicates: the Visibility and Sounds rail entries and their files removed | done | 985c180 |
| 5 | Words: Caption / Show band label, row 50's tail, Width and Height, the rail and Defaults tooltips, the preset footer, retired keys removed | done | 985c180 |
| 6 | Tests: layout cases updated; strip-order cases for General, Layout, Number and Text, Dot, Band sets General, the order tie and the General Defaults tooltip; inventory and badge (920) | done | 985c180 |
| 7 | Docs: settings-panel, module-map, ARCHITECTURE, common-tasks, README, file headers, TOC comments, smoke-tests | done | 985c180 |
| 8 | Gate: luacheck 0/0; lua tests/run.lua 920 passed, 0 failed, 1 skipped, under Retail and Forever; seeds pytest green | done | 985c180 |
| 9 | Side findings and gaps: S-1 as a side-findings row; S-2, the Name-row gap and the acts-after-subsection gap already gap rows | done | this commit |

## Gap triage follow-up (standard v2.129.0, LibKa0s v1.130.0)

The run lead's triage (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`) ruled on the gaps
this rework sent up. Each consumer note, closed against the released rule:

| Gap | Ruling | Outcome here |
|---|---|---|
| G-09, the Name-row gap (Q4) | options-ui-§7 widens the unheaded leading row to an instance's Name and its master switch; a Name heading shared with a subject stays compliant | Nothing owed. Containers > General keeps *Enable this container* unheaded, then *Name and what it tracks*; Band sets > General keeps *Name and matching*. The optional move of Name above the switch is not taken |
| G-10, the acts-after-subsection gap | options-ui-§7: a tab-wide act goes after the last subsection through `afterGroup`, and its label names its whole object | Nothing owed. *Duplicate container* and *Delete container…* are `afterGroup` on General (`settings/Containers.lua:469-478`) with whole-object labels; *Pick on screen* closes *Frame* through `afterSubgroup`. The *Copy settings from* heading `renderCopy` draws is the section name options-ui-§21 *Copy-from* requires, not a heading over a lone act. The Sounds note's `gapBelow` is that note row's own spacing; the separation comes from placement and wording |
| G-44, S-2 (*Never* missing from per-container *Show*) | options-ui-§21 *Shared family names*: an instance with its own enable switch drops *Never* and offers the other three | Nothing owed. *Show* offers Always, Only in combat, Only out of combat, in that order (`settings/Containers.lua:170-171`), under *Enable this container*. No deviation row was ever written, so none is deleted |
| G-36, the Band sets header bridge | `O.PageHeader{layout}` hands the builder a library-managed container (OptionsHeader 2) | Done at the v1.130.0 re-vendor, B3 (`f64924b`) |
| G-11, Test mode row default | OptionsComposeMaster 2 declares `default = false` | Arrived with the v1.130.0 re-vendor; its case is B2 (`754550e`) |

The standards reference was re-vendored to v2.129.0 in the same pass: both vendored quirks blocks are
restamped (their content is unchanged since v2.127.0), and the sweep found nothing else to change.
