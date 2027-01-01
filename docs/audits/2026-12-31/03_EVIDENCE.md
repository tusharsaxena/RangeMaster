# 03 — Evidence: Ka0s Range Master

Run on 2026-12-31 at `f39227e`. `$STD` is the fetched standard, `$LK` a `git archive` of LibKa0s `v1.152.0`.

## E1. Gates

| Command | Output |
|---|---|
| `ka0s-bounded lua tests/run.lua --jobs 4` | rc 0: 1071 passed, 0 failed, 1 skipped, 1072 total (4 shards) |
| the same with `KA0S_KIT_CLIENT=forever` | rc 0, same counts |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 137 files |
| `ka0s-bounded lua tests/perf.lua` | rc 0, 56 budget checks, 0 over |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 23 passed |

The skip is the kit's diagnostics opt-out case. No serial run was made.

## E2. Vendored library

`diff -r $LK/LibKa0s libs/LibKa0s`: 223 lines, every one `Only in` the source: icons `CLAUDE.md` does not declare,
ten Forever data files and `media/sounds/callout`. No `differ` line. `diff -r $LK/testkit tests/_kit`: empty.
`CLAUDE.md:39`: "Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT)." The shipped icons are
the fifteen declared.

## E3. Census

`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`: 137 files, 45,452 lines, `tests/` in, vendored code out.
None over 1500. From 1000 up: `tests/test_range.lua` 1343, `modules/Container.lua` 1267, `tests/test_modes.lua` 1230,
`modules/BandSets.lua` 1022. The last is new to the band.

Line endings: the byte check of line-endings-§7 over the whole tracked set gives 0. `.gitattributes` equals
the standard's client-Lua body, compared as text.

Art: `md5sum` of every tracked file under `media/` against `libs/LibKa0s/media` and `$LK`: no file in common.

## E4. Complexity

`tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`: pass, 0 warnings, 33173 NLOC, 5021 functions,
average CCN 2.2, highest 15. The newest record, `docs/automated-tests/20261226-135401`, is 74 commits behind.

## E5. The disabled state

**Read from the code.** `core/LifecycleSetup.lua:69` "if addon and addon.UnregisterLifecycleEvents then
addon:UnregisterLifecycleEvents() end", `:70` "runSteps(DOWN_STEPS)", `:71` "if NS.BusStandDown then
NS.BusStandDown() end". Census over the TOC load list, not `grep -r`:

- Events: one list, registered and unregistered together. Temporary combat and mode waits sit on `NS.NewBusTarget()`
  targets, which the bus stand-down takes.
- Timers: every one is a `C_Timer.NewTimer` or `NewTicker` handle. No `C_Timer.After`. The two in the new
  `modules/Trace.lua` are canceled by `Trace.StandDown`.
- Hooks: three `HookScript` bodies. They cannot be undone; the bodies that act on displays are gated.
- Callbacks: LibRangeCheck's is dropped. AceDB's profile callbacks stay, as setup.
- Saved data: `core/SkinSetup.lua:370` "return nil, "standdown"" comes before any library call. No other write is
  reachable from a game event.

**Proved by breaking it.** In a scratch copy, one line of `core/LifecycleSetup.lua` removed at a time. Unbroken, no
`disabled` case fails there. (Seventeen other cases do, because the copy has no git checkout for them to read.)

| Removed | `disabled` cases that fail |
|---|---|
| `UnregisterLifecycleEvents` | 2, 3, 4, 6 (two), 10 |
| `runSteps(DOWN_STEPS)` | 4 (three), 6 (two) |
| `NS.BusStandDown()` | 2, 3, 4, 9, 10 |

`tests/test_disabled.lua` covers the ten steps of slash-commands-§7. Steps 3, 6 and 10 carry `-- red under:`. `:340`
"assertTrue(M.__fireUnconditional(f.target, f.event) >= 1, f.key .. " reached no handler")" shows every fire lands.

## E6. RM-31, RM-31a

- `settings/Containers_SpellChips.lua:80`: "return CM.SetField(id, "elements.spells.list." .. class, list)".
- `modules/ContainerManager.lua:379-380`: "-- No line of its own: the schema seam's [Set] line already names the
  write." then "writeField(c, field, value)".
- The element order list beside it does it right: `settings/Containers_Display.lua:525`,
  "NS.SetByPath(ORDER_PATH, table.concat(order, ","))".
- Refusals: `settings/Containers_SpellChips.lua:115` "NS.Printf(L["Spell %d is already in the list."], id)";
  `:120` "NS.Printf(L["The list holds at most %d spells: remove one first."], CM.MAX_SPELL_CHIPS)";
  `settings/BandSetDialogs.lua:516` and `:519` "Nothing was copied: the band set or its source is gone."; `:549` "No
  band set exists yet."; `:616` "Nothing was restored: the band set or its preset is gone.";
  `settings/BandSets.lua:181` "The last band set cannot be deleted."; `:420` "Spell IDs are whole numbers, separated by
  commas."

## E7. RM-32

- `docs/ARCHITECTURE.md:103-106`: "The rows are the composed Master controls (`settings/General.lua`), the Skin tab's
  skip-render rows, the Containers page's `container.<field>` rows (`settings/Containers*.lua`) and the Band sets
  page's `bandSet.<field>` rows (`settings/BandSets.lua`)."
- `docs/ARCHITECTURE.md:18-19`: "the settings pages (General with its Simulator and Presets tabs, Containers, Band
  sets, Profiles)".
- `settings/General.lua:129`: "{ path = "general.simStepDelay", page = "general", group = L["Simulator"], ...";
  `:154`: "local windowRows = H.FadeRows({ base = "general", toolScale = TOOL_SCALE })".

## E8. Docs

Over the live docs (frozen folders, `libs/` and `tests/_kit/` out): no `file:line` citation outside *Fixed by design*;
all its *Where* cells resolve; no retired section notation; every `filename-§N` names a real section; no broken relative link;
every authored non-test Lua file is in `docs/module-map.md`. Both quirks blocks carry the v2.154.0 stamp.

## E9. Register and issues

Two register rows, `docs/ARCHITECTURE.md:315-316`. `gh issue list --state all`: open #25, #23, #11, #9;
`state:will-not-do` #12 and #13.

## Not run

- Hooked frames were not looked up in Blizzard's interface source.
- Nothing was run in a client. `docs/smoke-tests.md` has 22 checks with a blank result.
