# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. Options 43 -> 44, OptionsWidgets 49 -> 50, OptionsSaveBox 1 and WidgetsSaveBox 1
  new. Test kit 84, unchanged.
- **For free:** every text row in the settings pages shows whether its text is stored, with a Save button, and a refresh no
  longer wipes what is being typed.
- **Blockers:** three, fixed in the same commit: the profile handler forgets unsaved text, the band rows keep theirs by band,
  and the container and band set rows by the item selected (`01_DELTA.md`).
- **Declarations:** the icons and forever lines are kept. No TOC line and no README credit changed.
- **Adopted, declined, skipped:** nothing beyond what was owed. The band set dialogs' boxes are exempt.
- **Tests:** `tests/test_settings_save_boxes.lua`, eight cases. Removing each fix in a scratch copy, one at a time, turned at
  least one of them red: no `draftKey` on the band rows, one made of the band's place, the key not carried over a repair, no
  `draftKey` on the selection rows, and no `DropSaveDrafts` call.
- **Smoke, results blank:** BANDS-45, CONT-24 and PROFILE-4 in `docs/smoke-tests.md`.
- **Gate:** `lua tests/run.lua`, serial and with `--jobs 4`, 1022 passed, 0 failed, 1 skipped on the Retail and the
  Forever profile. `luacheck` 0/0 in 128 files. `tools/seeds`: 23 passed. `tests/perf.lua`: 55 budget checks, 0 over.
