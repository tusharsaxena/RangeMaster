# 03 — Evidence: Ka0s Range Master

All commands ran at the repo root at HEAD `e205230` on 2026-12-30. Default census scope:
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (127 files; `tests/` in, vendored code out). Runtime
claims use the **TOC load list** (58 authored files).

## E1 — Standard

`curl -fsSL` of `AUDIT.md`, `standards/STANDARDS.md`, `standards/ADDONS.md` and 33 section files. Version
v2.153.1. `diff -rq` against the sibling checkout: no difference.

## E2 — Vendored LibKa0s against its tag

`git -C ../LibKa0s archive v1.150.0 LibKa0s testkit`, then `diff -r` of each folder:

- Ship folder: 223 lines, every one an `Only in <source>` line. 212 are undeclared icons, one is
  `media/sounds/callout`, ten are the Forever data files, matching `CLAUDE.md`'s `LibKa0s forever: no.`. No
  file differs and none is extra on the addon's side.
- `testkit` against `tests/_kit`: 0 lines.

## E3 — Disabled state (RM-26; RM-16 closed)

Census: `Register(Unit)?Event(`, `SafeRegister`, `RegisterCallback`, `RegisterMessage`, `C_Timer`, `OnUpdate`
over the load list. Lifecycle events and the LibRangeCheck callback are undone at
`core/RangeMaster.lua:159` and `:174`; bus targets by the tracked stand-down; each timer is a
`C_Timer.NewTimer` or `NewTicker` handle with a cancel. AceDB's profile callbacks (`core/Database.lua:211-218`)
are setup and stay. `C_Timer.After`: 0 hits.

The write that survives:

- `core/RangeMaster.lua:85` — `queueFirstRunPickers()`, outside the `IsStoodDown` test on `:80`.
- `core/SkinSetup.lua:346-350` — `if NS.IsStoodDown and NS.IsStoodDown() then` ...
  `O.SkinNotice(nil, noticeStore, true)`.
- `core/SkinSetup.lua:317` — `set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,`
- `libs/LibKa0s/OptionsSkinPicker.lua:1361-1362` — `if lib.__noticeClaimed and lib.__noticeClaimed >= v then`,
  `store.set(v)`, ahead of the `recordOnly` return on `:1365`.
- `tests/test_disabled.lua:159` — `Stepper.__resetIdle()`, which drops the queued job from every baseline.

Reproduced in a scratch **clone** (nothing in this tree changed): disable, set the library's claim, clear this
addon's record, run `OnEnable`, then let the idle queue run after `PLAYER_ENTERING_WORLD`:

```
REPRO queued frame  true  before  nil  true  0     (record nil, stood down, 0 SavedVariables writes)
REPRO after  1  1                                  (record 1, 1 write)
```

The preset picker is not affected: `settings/Presets.lua:676` returns when stood down.

## E4 — `tests/test_disabled.lua` walk (RM-03)

| Step | State |
|---|---|
| 1 to 7, 9, 10 | Carried. The LibRangeCheck callback is counted (`lrcSubscribed`, `:32`), each fired event must reach a handler, 3, 6 and 10 carry `-- red under:`, step 10 takes the holds in both orders |
| 8 | Left click, zero writes and shows, *Enabled* live. `:576` — `for _, entry in ipairs({ "Locked", "Test mode", "Sim mode" }) do` |

The fourth gated entry: `libs/LibKa0s/Launcher.lua:670` —
`if skinEntry() then actionRow(root, text("MENU_SKIN"), true, enabled, chooseSkin) end`, turned on by
`core/LauncherSetup.lua:141` — `openSkinPicker = function() ...`. No key binding ships, so that half is not
applicable.

## E5 — Fixed-by-design register (RM-27)

`grep -n '^## ' docs/settings-panel.md`: `26:## General`, `125:## Containers`, `159:## Band sets`,
`263:## The launcher`. `ls docs/settings`: no such directory.

## E6 — Suites and lint

| Command | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | 1013 passed, 0 failed, 1 skipped, 1014 total, rc 0 |
| the same with `KA0S_KIT_CLIENT=forever` | the same |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 127 files, rc 0 |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 23 passed |
| `ka0s-bounded lua tests/perf.lua` | 55 budget checks, 0 over (factor 2), rc 0 |

The one skip is the kit's opt-out case for diagnostics logging, which this addon does not opt out of. The
sharded forms (`--jobs auto`) were **not run**.

## E7 — Complexity and the watch list (RM-28; RM-18 closed)

`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`: 0 warnings, 31,263 NLOC,
4,704 functions, avg CCN 2.2, **max 15**. No drift across a threshold since the newest record
`20261226-135401`, which is 23 commits behind HEAD; the release run replaces it.

`docs/automated-tests/RESULTS.md:178`, `:180` and `:181` each read "Accepted ×3 by the 2.0.0 record's count" ...
"none filed yet" ... "still owed", then name the 2.1.1 and 2.2.0 runs: five release runs (20261210-234344,
20261211-001128, 20261217-224016, 20261226-112921, 20261226-135401). `:179`, `tests/test_modes.lua`, was
"newly crossed at the 2.1.0 release run", so 20261217-224016, 20261226-112921 and 20261226-135401 make three.

## E8 — Hooks and titles (RM-29, RM-30)

`hooksecurefunc|HookScript|SecureHook|RawHook` over the authored non-test Lua, comments aside: four calls,
three hooks. `modules/Anchors_Nameplate.lua:99-100` (a plate's cast bar), `modules/Container.lua:1119`
(`inst.frame:HookScript("OnHide", function()`), `settings/BandSetDialogs.lua:155`
(`SettingsPanel:HookScript("OnHide", function() hide() end)`). `docs/ARCHITECTURE.md:184` opens "The addon's one
hook is a `HookScript` on a nameplate cast bar's `OnShow` and `OnHide`".

Titles: `core/DebugLogSetup.lua:181` and `core/PerfSetup.lua:43` hand `"Range Master"`; `modules/Sim.lua:255`
hands `L["Range Master - SIM"]`; the picker reads "Choose a preset" (`settings/Presets.lua:487`). A search of
`tests/test_*.lua` for `titleText`, `.title`, `- SIM` and the literals finds assertions at
`tests/test_debuglog.lua:192` and `tests/test_settings_bandset_dialogs.lua:61` and `:255` only.

## E9 — Documents

Hub 306 lines; longest section 57. Every `.md` under `docs/` outside the dated stores is in the map once. The
quirks blocks are byte-contained in the standard's section files and stamped v2.153.1. README Usage: 1,152
words, longest sub-section 263. In-repo `path:line` citations in live docs: 0. `docs/superpowers/`: no plan
newer than 2026-11-26, so no new plan lacks a spec.

## E10 — Write paths and tabs (RM-15, RM-17 closed)

`modules/ContainerManager.lua`, `CM.SetPosition`: four `CM.SetField(id, "anchor....", ...)` calls and no raw
write. `docs/schema.md` names `SetPosition` and `ResetPosition` with "both of which write each `anchor.*` field
through `SetField`". `docs/settings-panel.md:141` lists the six Display tabs.

## E11 — Issue store

`gh issue list --state all --limit 200`: 24 issues, #1 to #25 less #16. `state:will-not-do`: #12, #13. Open:
#25, #23, #11, #9.

## E12 — Line endings and packaging

The playbook's byte check over the whole tracked set (`git ls-files -z`, vendored files included): **0**
stragglers against `* text=auto eol=crlf`; the `*.sh` and `*.py` carve-outs are present.

## Not run

- Anything in the client. Every in-game check is the owner's, and none is marked here.
- `docs/smoke-tests.md` has five blank `Result:` lines: INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9 and FADE-13.
  The sign-off table records INSTALL-7 to 9 as passed (`d961aac`) while their own lines stay blank.
