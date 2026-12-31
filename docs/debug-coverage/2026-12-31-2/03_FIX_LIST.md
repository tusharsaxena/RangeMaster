# Range Master: debug coverage, fix list, 2026-12-31, second check

Nothing to fix.

The two rows of the first check are built, and both are gone from the code:
`DEBUG:missing:settings/Containers_SpellChips.lua:writeList` and `DEBUG:missing:settings/BandSetDialogs.lua:copyBands`. The
newest audit (`docs/audits/2026-12-31`) lists them as RM-31 and RM-31a, so those two rows are met as well.

After two checks that each missed a write, this one listed every call of the stores' writers (`NS.CM`, `NS.BandSets`,
`NS.BandSetChoice`, `NS.SetByPath`) and every chat line of the addon's own files, and looked for the debug line beside each.
With LibKa0s loaded, every write a player can make has one, and so has every refusal of a page, a dialog or a command.

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` is still in v1.152.0 (`LibKa0s/Schema.lua:739`: the settings that
  differ are counted for a line before anything asks whether logging is on). The owner answered it on 2026-12-31 and it is filed
  as LibKa0s#184. It does not block this addon. Nothing new was found.

## Side findings

None.
