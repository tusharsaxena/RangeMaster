Status: closed
Lenses: coverage, layout, words

# 04 - Plan (2026-12-30)

## Rulings

Given by the owner on 2026-12-31 and saved in `docs/pre-release-checklist/attempt.json`.

- **D-1 to D-16:** yes, as recommended.
- **D-17:** yes, as recommended. It is a LibKa0s report, handed on with the owner's other library findings (f0c45bb).
  Nothing changes here until a re-vendor.

Nothing was ruled *keep* or *later*.

## Final layout

The target panel of `03_PROPOSAL.md`, unchanged, because every answer was a yes. Counts after the change:

| Page and tab | Sections | Rows per section |
|---|---|---|
| General > Master controls | 1 | 9, and 2 buttons |
| General > Simulator | 1 | 1 |
| General > Window | 1 | 4 |
| General > Presets | 6 | host-drawn cards, then Undo last preset |
| Containers > General > General | 5 | 1 unheaded, 4, 4, 4, the acts |
| Containers > Display > Spell chips | 1 | 4, the list |

Every other tab keeps the counts in `01_INVENTORY.md`.

## Claude's calls

- The sixteen fixed values are one question, because a yes changes one document and no code.
- The two sound timings are one question, because one tooltip and one note describe both.
- Band sets > General and Bands share a question: together they are three tooltips.
- The offsets keep the glossary's bare names, with the unit in the tooltip.
- *Direction*, *Sound on enter* and the capitals in *Frame strata* are taste notes and are not asked.
- D-7 to D-14 are one commit, because they share one stamping function, one gray condition and one test file. D-5 with
  D-6, and D-15 with D-16, are one commit each.
- The header's acts take 15, 19, 17 and 17 percent of the row and the picker 30, so the longer names fit.
- The tests of the words are a suite of their own, `tests/test_settings_words.lua`.
- D-3's answer was marked applied in the commit after its code (13c4677), not in the same one.
- The new rows put 15 offline frame checks over their byte, widget or line ceilings from 03d23a2 on. 2c22f1a sorts the
  page's rows with less garbage and re-pins the rest to the measure plus about 2%. No time budget moved.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | yes | `modules/Elements_Spells.lua`, `defaults/Profile.lua`, `settings/Containers_Display.lua` | `tests/test_container_render.lua`, `tests/test_settings_words.lua` | DRAW-14 | done | c4d83bd |
| D-2 | SC-2 | yes | `modules/Sounds.lua`, `defaults/Profile.lua`, `settings/Containers.lua` | `tests/test_sounds.lua`, `tests/test_settings_words.lua` | SOUND-3 | done | c72dce1 |
| D-3 | SC-3 | yes | `modules/Sim.lua`, `defaults/Profile.lua`, `settings/General.lua` | `tests/test_sim_start_panel.lua` | MODES-18 | done | e893a94 |
| D-4 | SC-4 | yes | `docs/settings-panel.md` | none (document only) | none | done | d0b9d89 |
| D-5 | SL-1 | yes | `settings/Schema.lua` | `tests/test_fade.lua` | PANEL-8 | done | 03d23a2 |
| D-6 | SL-2, SR-28 | yes | `settings/Presets.lua` | `tests/test_settings_presets.lua` | PRESET-9 | done | 03d23a2 |
| D-7 | SR-1 to SR-5 | yes | `settings/Containers.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-8 | SR-6, SR-7 | yes | `settings/Containers.lua` | `tests/test_settings_words.lua` | CONT-26 | done | dd67cf9 |
| D-9 | SR-8 to SR-10 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-26 | done | dd67cf9 |
| D-10 | SR-11 to SR-13 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-11 | SR-14 to SR-16 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-12 | SR-17 to SR-19 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-13 | SR-20 to SR-22 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-14 | SR-23, SR-24 | yes | `settings/Containers_Display.lua` | `tests/test_settings_words.lua` | CONT-25, CONT-26 | done | dd67cf9 |
| D-15 | SR-25, SR-26 | yes | `settings/BandSets.lua` | `tests/test_settings_bandsets.lua` | BANDS-46 | done | b4c5660 |
| D-16 | SR-27 | yes | `settings/BandSets.lua` | `tests/test_settings_bandsets.lua` | BANDS-46 | done | b4c5660 |
| D-17 | SR-29 | yes | none | none | none | handed to LibKa0s | none |
