# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and the Options document it links.

- **Delivered by the copy alone:** the save box on every text row, unsaved text surviving a refresh, and a page's Defaults
  forgetting the unsaved text of the rows it resets.
- **Owed, not offered:** `O.DropSaveDrafts()` and the `draftKey`s, in `01_DELTA.md`, *Blockers*.
- **Not candidates:** `O.SaveBox` and `W.SaveBox` are for a text box an addon draws itself. The only ones here are the band
  set dialogs' (`settings/BandSetDialogs.lua`), which have their own buttons and are exempt. Add a spell is the library's
  `IdInput`.
