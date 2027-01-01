# RangeMaster: version proposal, 2026-12-31

- Base: 2.2.0
- Level: minor
- Proposed: **2.3.0** (the owner confirms it)

Set by b055031, "RV-RM: re-vendor LibKa0s v1.148.0 and add Tool window scale": a new settings row (settings/General.lua:141,
default in defaults/Profile.lua). The diff confirms it, and no level was raised or lowered.

No breaking change found: `proposal.flags` is empty, the schema did not change, and no setting or slash verb was removed.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| e4fff3e | README: when applying a preset asks first, and a two-paragraph description | patch | player files changed, nothing new named |
| 01f7344 | docs: sync with the code: the preset picker's waits and close, the login order, the debug tags | none | touches only paths .pkgmeta ignores |
| e4ed8bd | TS4-1 + TS4-2: test and sim re-look 2026-12-30: the sweep is held to every shipped band set | patch | player files changed, nothing new named |
| 332bd64 | docs: the debug coverage check of 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 50fdc50 | Seeds: save the Distract question, drop four that belong to Bank Ledger | none | touches only paths .pkgmeta ignores |
| f98964b | Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30) | patch | player files changed, nothing new named |
| ca3c27f | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | patch | player files changed, nothing new named |
| 86ca95e | docs: a heading in the settings review the sample-name rule refused | none | touches only paths .pkgmeta ignores |
| 088186f | docs: the settings review of 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 0fd8bca | Audit 2026-12-30 against standard v2.153.1: 6 deviations, 1 blocks the release | none | touches only paths .pkgmeta ignores |
| e205230 | Re-vendor LibKa0s v1.150.0: kit revision 84, no change in game | none | touches only paths .pkgmeta ignores |
| f4c8179 | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 19cfdcf | R2-RM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| afd3041 | RM-24: the skin picker's suite marks the preset picker seen itself, so it passes at every shard count | none | touches only paths .pkgmeta ignores |
| ee266a5 | Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| fd6e4e8 | RV-RM-F: the Color from rows say their default | patch | player files changed, nothing new named |
| b055031 | RV-RM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | reads as something new a player can use |
| e479992 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 3b18f9b | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| b559413 | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| ab1a201 | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 91be8ba | Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 3323b3c | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Release notes

- Added a Tool window scale slider under General → Window. It resizes the debug, copy, Sim mode, performance and skin picker windows from half to double size and leaves your range displays alone<br>- Tooltips on many settings now say the default, so you can see what to go back to after a change

Drafted by the chain's version step, not by the owner, and checked there for AI-writing patterns by hand, not with the
/humanize skill. Two highlights, below the usual three to five, because the range holds only two changes a player would
notice. If accepted fixes are built before the bump, the notes have to be drafted again.

No perf sentence: the addon ships tests/perf.lua, and the trial battery ran it.
