# 02 — Deviations: Ka0s Range Master

Audited against Ka0s WoW Addon Standard **v2.154.0**. Prefix `RM-`; new IDs start at RM-31. Grades follow impact,
not rule strength; each row names the rule's strength beside its grade.

**Verdict: minor deviations.** Nothing here is Medium or higher.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline: root deviations only** | 0 | 0 | 2 | 0 | **2** |
| Total, including `derived from` dependents | 0 | 0 | 3 | 0 | **3** |

MUST failures: **2** roots, 3 including dependents. SHOULD failures: 0.

## Deviations

| ID | Section | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| **RM-31** | debug-logging-§10 | Low | MUST | A spell chip added, removed or dragged on a container's Spell chips list, and *Use class defaults*, are stored with no log line. `writeList` calls the registry writer directly (`settings/Containers_SpellChips.lua:80`), and that writer leaves the line to the schema seam. `/rm set` on the same list does write its `[Set]` line. | Write one line per edit. The owner has already said yes to this, as `DEBUG:missing:settings/Containers_SpellChips.lua:writeList`; the debug step applies it. |
| RM-31a | debug-logging-§8 | Low | MUST | *derived from RM-31.* The same hand-built controls and dialogs turn the player down in chat only: `settings/Containers_SpellChips.lua:115` and `:120`, `settings/BandSetDialogs.lua:516`, `:519`, `:549` and `:616`, `settings/BandSets.lua:181` and `:420`. | One line per refusal. Also answered yes, as `DEBUG:missing:settings/BandSetDialogs.lua:copyBands`. |
| **RM-32** | documentation-§5 | Low | MUST | The hub's *Settings Schema* section says which rows make up the schema (`docs/ARCHITECTURE.md:103-106`) and leaves out General's own: the four Window rows and the Simulator row (`settings/General.lua:154`, `:129`). The Overview's page list (`:18-19`) leaves out the Window and Skin tabs. `docs/schema.md`, `docs/settings-panel.md` and the hub's Module Map have them. | Name the rows and the tabs in the two paragraphs. |

**Why RM-31 is Low.** The list is stored and drawn correctly. What is missing is a line a support report would
want. The debug step's own rule holds a release for it; this audit's grading does not change that.

## Recorded deviations (accepted; not counted)

| Register row | Rule | Decided | State |
|---|---|---|---|
| Containers keep their own looks | `skinning-§9` | 2026-11-23 | Trigger not fired |
| Band sets origin line under the picker row | `options-ui-§14` | 2026-11-25 | Trigger not fired |

## Upstream (not this addon's to fix; not counted)

- `O.SkinNotice`'s `recordOnly` argument still writes when another addon has claimed the notice: the write
  (`libs/LibKa0s/OptionsSkinPicker.lua:1362`) comes before the check (`:1365`). This addon no longer calls it that
  way.
- options-ui-§21 allows a one-row *Simulator* tab only where the General page has no other schema-drawn tab, and
  options-ui-§24 requires a schema-drawn *Window* tab that takes no other row and places it after *Simulator*. Read
  together the tab here is compliant; §21 should name *Window* among the tabs that do not count.

## Not findings, stated

- **Pick on screen** stores three settings through the registry writer and logs one `[Anchor] frame picked` line
  (`modules/FramePicker.lua:109`). The act is logged once, so it is not a silent write like RM-31.
- **The complexity record** is older than the code (03, E4). The release run replaces it.
- **Issue #25** (open, `severity:high`, untriaged) is a product defect no rule measures. It matters to a release.
- **#12 and #13** are declined features, not declined rules, so no register row is owed.
