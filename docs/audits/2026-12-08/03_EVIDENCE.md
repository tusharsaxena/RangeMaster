# 03 — Evidence: Ka0s Range Master

Every command below was run from the repo root (`/mnt/d/Profile/Users/Tushar/Documents/GIT/RangeMaster`)
at HEAD `ed7ff7a` on 2026-12-08, clean tree. Each `file:line` was re-read before it was written, and the
cited text is quoted beside it. Scope is stated per census.

## E1 — Kind, standard, roster

```
$ dev-copilot-profile
profile=wow  kind=addon  name=RangeMaster  reason=toc:## Interface
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
```

`../WowAddonStandards/standards/ADDONS.md:36`:
`| Ka0s Range Master | ../../RangeMaster/ | … | Retail · Forever | Enabled · Locked · Test mode · Sim mode | test | next to Test mode |`

## E2 — Root docs (README, CLAUDE.md)

- `README.md:1` `# Ka0s Range Master` (RM-02 closed).
- `README.md:5` `![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)` — bare.
- `README.md:6` `![Tests](…Tests-900%2F900_passing-green)` = suite's 900 passed.
- `grep -nE '!\[[^]]*\]\(media/logos|<img' README.md` → no output. `grep -nE '^[[:space:]]*[0-9]+[.)][[:space:]]' README.md` → no output.
- `grep -inE 'font|OFL' README.md` → `:59` "in its own font and color" and `:146` (Version History) — content, no font credit or license text.
- `README.md:77` "`/rm skin` opens the skin picker" inside `## Usage` (`:28`).
- `README.md:148-153` `## Credits` names Open Iconic by Waybury (MIT); the shipped icons are all Open Iconic (E3).
- `CLAUDE.md:38` `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`; `CLAUDE.md:39` `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`; `grep -n 'Bundles \[LibKa0s\]' README.md` → no output.

## E3 — Vendored LibKa0s and the kit against the tag the provenance line names

Sibling `../LibKa0s`, tag `v1.124.1` = `4b3d69b40345326510728e62fefcd3bbf177d8ef`, extracted with
`git archive v1.124.1 LibKa0s testkit` to a scratch directory (the sibling's checkout untouched).

```
$ diff -r <LibKa0s@v1.124.1>/LibKa0s libs/LibKa0s | grep -v media/icons
Only in <LibKa0s@v1.124.1>/LibKa0s/media/sounds: callout
$ diff -r <LibKa0s@v1.124.1>/LibKa0s libs/LibKa0s | grep -c media/icons
214
$ diff -r <LibKa0s@v1.124.1>/LibKa0s libs/LibKa0s | grep media/icons | grep -v '^Only in <LibKa0s'   # (empty)
$ diff -r <LibKa0s@v1.124.1>/testkit tests/_kit                                                    # (empty)
$ find libs/LibKa0s/media/icons libs/LibKa0s/media/sounds | sort
… CREDITS.txt LICENSE-open-iconic.txt chevron-down chevron-up clear close confirm copy eye info move reset segment settings volume-high (.tga) … media/sounds (empty)
```

All 214 icon lines are `Only in <LibKa0s>` for undeclared icons; no `differ`, no `Only in libs/…`; no
`LibKa0s sounds:` line, so `none`, and no sound file shipped. Compliant (#45/#48/#95 not raised).
`grep -n 'VERSION' tests/_kit/framework.lua` → `20:Kit.VERSION = 68`.

## E4 — Quirks blocks (RM-01 closed) and own sections (RM-13)

```
$ grep -n VENDORED docs/midnight-quirks.md | head -1 ; … | grep -n '<!-- END'
5:<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->
325:<!-- END VENDORED -->
$ grep -n VENDORED docs/forever-quirks.md (first/last)
5:<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->
313:<!-- END VENDORED -->
$ diff <(lines 6-324 of docs/midnight-quirks.md, CR stripped, trailing blank trimmed) ../WowAddonStandards/standards/standards/client-quirks.md   # (empty)
$ diff <(lines 6-312 of docs/forever-quirks.md, CR stripped) ../WowAddonStandards/standards/standards/forever-quirks.md                         # (empty)
```

Both blocks are whole, right catalog, unedited. Own sections:

- `../WowAddonStandards/standards/standards/forever-quirks.md:253-259` (the block now vendored) carries:
  "A nameplate sits on WORLD strata at level 100 … *Source:* RangeMaster."; "`C_Spell.GetSpellInfo(id).maxRange`
  reports the talented range … *Source:* RangeMaster, filed in its `docs/midnight-quirks.md`."; "A melee spell
  whose range is 0 to 0 (Raptor Strike, Attack) answers in range from any distance … *Source:* RangeMaster, filed
  in its `docs/midnight-quirks.md`."; `:275-277` "Which event a talent point fires … RangeMaster calls it unknown."
- Restated in the own sections: `docs/forever-quirks.md:329` "- **A nameplate sits on WORLD strata, under every UI
  strata.**"; `:339` "- **Which event a WoW Forever talent point fires is unknown.**"; `docs/midnight-quirks.md:345`
  "- **A spell can report "in range" from any distance.** On WoW Forever a melee spell whose range is"; `:355`
  "*Measured (2026-11-19, the owner):* a Forever hunter's"; `:363` "- **Whether a spell's reported range includes
  talents is undocumented.**"; `:366` "*Measured:* WoW Forever 2026-11-19, the owner's hunter at Hawk".
- Rule: `forever-quirks.md` §1 — "The own section **MUST NOT** restate a behavior the block carries, and a harvest
  that promotes an entry prunes the addon's copy." and "files each own finding under the client it was measured on".

## E5 — Hub shape and the Known Limitations row (RM-11, RM-11a, RM-11b)

```
$ wc -l docs/ARCHITECTURE.md
441 docs/ARCHITECTURE.md
$ tr -d '\r' < docs/ARCHITECTURE.md | awk '/^## /{if(h)print h, NR-s; h=$0; s=NR} END{print h, NR-s+1}'
## Overview 47 | ## Module Map 36 | ## Settings Schema 80 | ## Message Bus 16 | ## Slash Commands 12
## Event Subscriptions 33 | ## Taint Notes 45 | ## Known Limitations 106 | ## Documentation map 51 | ## Documented deviations 10
```

- `docs/ARCHITECTURE.md:275` `## Known Limitations`; `:410` `| \`known-limitations.md\` | Not applicable | \`## Known Limitations\` above is under ~60 lines |`.
- `docs/ARCHITECTURE.md:89` `## Settings Schema` (80 lines to `:168`).
- Rule: documentation-§3, Tier 2 table "`docs/known-limitations.md` | `ARCHITECTURE.md`'s **Known Limitations** section passes roughly **60 lines**"; spill rule "A mandated section that exceeds roughly 60 lines MUST spill"; "The whole file SHOULD stay under roughly 400 lines."

## E6 — Known Limitations vs the smoke record (RM-12)

- `docs/ARCHITECTURE.md:330-331` "The built-in out-of-range chime … it is / not yet heard on WoW Forever (`docs/smoke-tests.md`, SOUND-1)." vs `docs/smoke-tests.md:1009` "retargeting while out of range is silent. Result: PASS (owner, 2026-11-24, both clients)".
- `docs/ARCHITECTURE.md:336` "Forever's interact rungs (duel 10 yd, follow 28 yd, race-adjusted) and both clients' seed spell IDs" (continuing "are not yet confirmed in a client") vs `docs/smoke-tests.md:230` "edges are 8 and 25 yd for the two interact rungs. Result: PASS (owner, 2026-11-24, both clients)" (RANGE-3) and RANGE-5's "Result: PASS (owner, 2026-11-24, both clients)".
- `docs/ARCHITECTURE.md:342` "Retail and RANGE-7 still open)" and `docs/midnight-quirks.md:368` "`IsSpellInRange` following the talent is still unmeasured" vs `docs/smoke-tests.md:253` (RANGE-7) "Result: PASS (owner, 2026-11-24, both clients)".

## E7 — Disabled-state census (RM-16; RM-04 closed)

Scope: the TOC-derived load list (59 authored `.lua`, `libs/` excluded), runtime claims only.

```
loadlist() { find . -maxdepth 1 -name '*.toc' -exec cat {} + | tr -d '\r' | grep -v '^#' | grep -iE '\.lua[[:space:]]*$' \
  | sed 's|\\|/|g; s/[[:space:]]*$//' | grep -v '^libs/' | sort -u; }
loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript'
```

Registrations and where each is undone:

| Site | Registration | Undone by |
|---|---|---|
| `core/RangeMaster.lua:121` | lifecycle events via `NS.SafeRegisterEvent` | `addon:UnregisterLifecycleEvents()` (`core/LifecycleSetup.lua:64`) |
| `core/RangeMaster.lua:144` `pcall(lrc.RegisterCallback, self, lrc.CHECKERS_CHANGED, "OnCheckersChanged")` | LibRangeCheck callback | `:146` `pcall(lrc.UnregisterCallback, self, lrc.CHECKERS_CHANGED)`, from `UnregisterLifecycleEvents` (`:133`) |
| `core/Database.lua:167-174` | AceDB profile callbacks | kept — slash-commands-§7: "The AceDB handle, the single write seam, and AceDB's `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks … cannot drop them" |
| `modules/Container.lua:1054-1057`, `modules/Preview.lua:72`, `modules/Sim.lua:246`, `settings/BandSets.lua:979-980`, `settings/Presets.lua:499` | bus messages on tracked targets | `NS.BusStandDown()` (`core/LifecycleSetup.lua:66`) |
| `core/SkinSetup.lua:278`, `:317`, `settings/Presets.lua:599` | one-shot `PLAYER_REGEN_ENABLED` on tracked targets | the bus record; `NS.DropSkinNoticeWait` (`core/SkinSetup.lua:308`, called at `core/LifecycleSetup.lua:61`) |
| `modules/Anchors_Nameplate.lua:99-100` `pcall(bar.HookScript, bar, "OnShow", function(self) barToggled(self) end)` | one-way | body gates: `:370` `if NS.IsStoodDown() then return end` |
| `settings/BandSetDialogs.lua:138` `SettingsPanel:HookScript("OnHide", function() hide() end)` | one-way | body only hides the addon's own dialog |

Timers: `loadlist | xargs grep -nE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleTimer|ScheduleRepeatingTimer|SetScript\("OnUpdate"'`
→ handles at `modules/Anchors_Nameplate.lua:295`, `:321`, `modules/ContainerManager.lua:120`, `modules/Range.lua:587`,
`modules/Ticker.lua:125`, `settings/Containers.lua:305` (`NewTimer`/`NewTicker`, canceled by the module
stand-downs `core/LifecycleSetup.lua:31-44` or a one-frame settings repaint), `OnUpdate` cleared in
`modules/Anchors_Cursor.lua:75`, `modules/FramePicker.lua:75/186`, and **one handle-less one-shot**:
`modules/FramePicker.lua:127` `    C_Timer.After(0, function()` (body: `if self.SetPropagateKeyboardInput and not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end`).
`grep -n 'NOTICE_RETRY\|C_Timer.After' core/*.lua modules/*.lua settings/*.lua` → only `modules/FramePicker.lua:127`.
Rule (slash-commands-§7, v2.127.0): "`C_Timer.After` returns no handle, so a callback armed through it cannot be canceled … A callback that can fire after a stand-down **MUST** be armed on a cancelable `C_Timer.NewTimer` or AceTimer handle canceled at stand-down."

## E8 — `tests/test_disabled.lua` walk (RM-03)

| Step | Cite | Covered |
|---|---|---|
| 1 | `:144` `test("disabled 1: …")`, asserts `#R_on > 0`, `T_on`, `F_on` | yes, **except** the callback half: `addonRegistrations()` lists events/messages; the LRC callback is pinned only at `tests/test_range.lua:827` `test("anchors: LibRangeCheck's CHECKERS_CHANGED rebuilds while up, and is dropped by the stand-down", …)`, which calls `NS.addon:UnregisterLifecycleEvents()` directly |
| 2 | `:140` `local function disable() NS.SetByPath("enabled", false) end` | yes |
| 3 | `:168`, `-- red under:` at `:171` | yes (events, bus); callback half as step 1 |
| 4 | `:178`, `:189` (`-- red under:` `:192`), `assertNoTimers` after step 6 and step 7 | yes |
| 5 | `:226` iterates `F_on` | yes |
| 6 | `:256`, `__fireUnconditional(...) >= 1` per event, combat event by name, `-- red under:` `:287` | yes for events; **no** fire of the one-way `HookScript` bodies (cast bar, SettingsPanel) and no stand-up-applies-skipped check |
| 7 | `:298`, `:311` `for _, entry in ipairs(NS.COMMANDS) do` (bare verbs), `:344`, `:362` (perf line) | yes, **except** `/rm debug diagnostics` is never dispatched while disabled (`grep -rn 'debug diagnostics' tests/test_disabled.lua` → no output; the only two-form loop is `tests/test_diagnostics.lua:174`, on a library-absent load) |
| 8 | `:411` LeftButton (zero writes, zero shows), RightButton (Enabled live, others grayed) | yes (no binding ships) |
| 9 | `:454`, `:465`, `:491` | yes |
| 10 | `:505` (both orders, `-- red under:` `:513`), `:530` | yes |

## E9 — Suites, lint, pytest

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
900 passed, 0 failed, 1 skipped, 901 total        (exit 0)
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
900 passed, 0 failed, 1 skipped, 901 total        (exit 0)
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 119 files         (exit 0)
$ python3 -m pytest -q -p no:cacheprovider tools/seeds
23 passed in 0.16s                                 (exit 0)
$ lua tests/run.lua --list | diff - docs/test-cases.md     # (empty, CR stripped); Total row: | **Total** | **900** |
```

The skip: `SKIP diagnostics contract: an addon that opts out …` (this addon keeps the default). `.luacheckrc:9`
`exclude_files = { "libs/", "tests/_kit/", "docs/audits/", "docs/reviews/", "docs/revendor/",` (frozen stores and
vendored kit only); `files["tests/"]` at `:51`; per-file `ignore` stanzas at `:58`, `:64`, `:70`; no top-level
`ignore`.

## E10 — Write paths (RM-15, RM-15a; RM-05 closed)

- `modules/ContainerManager.lua:244-252` `function CM.SetPosition(id, point, relPoint, x, y)` … `:248` `a.point, a.relPoint, a.x, a.y = point, relPoint or point, x, y`.
- `modules/ContainerManager.lua:322-324` `function CM.ResetPosition(id)` / `return CM.SetPosition(id, "CENTER", "CENTER", 0, staggerY(id))`.
- `modules/Anchors_Screen.lua:96` `NS.CM.SetPosition(inst.id, point, Anchors.Point(relPoint, point), round(x), round(y))`.
- Rows addressing the same paths: `settings/Containers.lua:252` `pointRow("container.anchor.relPoint", …)`, `:254` `pointRow("container.anchor.point", …)`, `:256` `{ path = "container.anchor.x", … type = "number", min = -2000, max = 2000`, `:259` `{ path = "container.anchor.y", …`.
- Hub list `docs/ARCHITECTURE.md:153-155` "Runtime writer `modules/ContainerManager.lua` (`NS.CM`: `Create`, `Delete`, `Duplicate`, … `SetField` for one dotted field, which the `container.*` rows reach, and `MarkSeeded` for `seeded`" — no `SetPosition`/`ResetPosition`; `docs/data-flow.md:304` "a drag ends in `NS.CM.SetPosition`, the registry's own writer".
- RM-05: `modules/ContainerManager.lua:424-425` `if type(p) == "table" and p.seeded ~= true then` / `p.seeded = true`; `modules/Presets.lua:13` "(profile.seeded, written by NS.CM.MarkSeeded)".
- Rule (architecture-§5, via `AUDIT.md` step 4): "(a) a schema-row write … is a MUST failure wherever it sits, inside a registry writer included"; "a drag's write to a row path is (a)".

## E11 — documentation-§6 sweeps (RM-07 closed)

Scope: tracked `.md`, frozen stores, `docs/seed-research/*/`, `docs/superpowers/`, `libs/`, `tests/_kit/` excluded.

```
$ git ls-files -z -- '*.md' ':!:docs/audits/**' ':!:docs/reviews/**' ':!:docs/automated-tests/*/**' ':!:docs/perf-analysis/*/**' \
    ':!:docs/revendor/*/**' ':!:docs/seed-research/*/**' ':!:docs/superpowers/**' ':!:docs/investigations/**' ':!:libs/**' ':!:tests/_kit/**' \
  | xargs -0 grep -nE '§[0-9]+\.[0-9]' | wc -l
0
$ (same pathspecs) | xargs -0 grep -nE '\.(lua|py|xml|toc|md):[0-9]+'      # in-repo path:line
(no output)
```

Count words (same scope, minus `test-cases.md`, `RESULTS.md` and the two quirks files): `four suites` ×4 (a
rule-set name), `docs/ARCHITECTURE.md:404` "27 commands … as measured on 2026-11-18" (dated; re-counted 27),
`:407` "23 shims … as measured on 2026-11-20" (dated; `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` → 23),
`:171` "Five messages" (named in the table), `docs/smoke-tests.md:16` "three tabs" (names them). No undated count.

## E12 — Clients and seeds (RM-08 closed; RM-14)

- `grep -rnE 'WOW_PROJECT_|GetBuildInfo' --include='*.lua' core modules settings defaults locales` → `core/Compat.lua:13` (a comment) only.
- ForeverDB greps (strict and plain) → no output.
- `docs/ARCHITECTURE.md:74` "**How the seed lists are maintained (clients-§10).**"; bundles `docs/seed-research/2026-11-25-retail/`, `docs/seed-research/2026-11-25-forever/`.
- RM-14: `docs/ARCHITECTURE.md:399-412` Conditional table rows: `perf-analysis/README.md`, `slash-dispatch.md`, `midnight-quirks.md`, `forever-quirks.md`, `compat-layer.md`, `message-bus.md`, `profiles.md`, `known-limitations.md`, `taint.md`, `debug.md` — no `forever-probes.md`. `docs/forever-quirks.md:324` "- **WoW Forever's item checks are reliable only at 20, 30 and 35 yards.**" (`:325` "*Measured:* not measured here"); `:341` "*Measured:* not measured."; `:346` "*Measured:* not measured here;". `docs/smoke-tests.md:260-263` RANGE-9 "…write down every event name it prints, in order. … Result: PASS (owner, 2026-11-24, both clients)".

## E13 — Re-vendor store (RM-10 closed)

The `AUDIT.md` step-4 script (horizon `2026-11-20`, `git log --since="2026-11-20 00:00" -- libs/LibKa0s tests/_kit`, tags read off `CLAUDE.md` at each commit; recorded tags read from folder names / span line 1):

```
vendored: v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0 v1.124.1
recorded: v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0 v1.124.1
unrecorded: (none)
```

## E14 — Hooks against the UI source

`gh api repos/Gethe/wow-ui-source/commits/live` → `440c243e015489ff216f2f57a92530ee10643c2d`.
- `wow-ui-source@440c243e:Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsPanel.xml:4` `<Frame name="SettingsPanel" mixin="SettingsPanelMixin" …>`.
- `wow-ui-source@440c243e:Interface/AddOns/Blizzard_NamePlates/Blizzard_NamePlates.xml:176` `<StatusBar parentKey="castBar" inherits="NamePlateCastingBarTemplate" …/>`; the addon resolves the bar at runtime under `pcall` (`modules/Anchors_Nameplate.lua:99`), so a missing bar hooks nothing.
Both hook bodies call only the addon's own functions (no Blizzard `*_OnClick`/`*_Update` driven; events-frames-taint-§10 clear).

## E15 — Complexity (RM-18)

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 6 warnings (fun rate 0.00), 27279 NLOC / 4038 funcs, avg NLOC 6.3, avg CCN 2.3 (max 37), avg tokens 53.9 (recorded, non-gating)
  record:  newest bundle 20261118-100423 measured 856a672, 176 commit(s) behind HEAD — its figures describe a tree this one is no longer
```

To name the six without writing into the repo, the same runner was run with a bundle inside a scratch copy of
the repo (`cp -r` of the working tree, nothing written here). Its `complexity.txt` warning rows (NLOC, CCN, tokens, params, length, function):

```
  12  16  141  4  12  Range.Near@505-516@./modules/Range.lua
  63  37  712  1  69  Instance.Layout@520-588@./modules/Container.lua
  30  18  351  2  32  Instance.Paint@596-627@./modules/Container.lua
  22  19  263  5  23  Instance.Render@721-743@./modules/Container.lua
  42  16  388  0 103  (anonymous)@14-116@./tests/wow_mock.lua
  18  18  270  8  19  paintTile@696-714@./settings/Containers_Display.lua
manifest suites.complexity: warnings 6, maxCcn 37, bandFiles 4, overCapFiles 0, blindFiles 0, crashedFiles 0
```

Recorded (`docs/automated-tests/20261118-100423/manifest.json`): `warnings 0, maxCcn 15, nloc 16813, functions 2601`.
`Instance.Layout` (`modules/Container.lua:520-588`) is **mixed**: real branching (row vs column, fixed sizing,
caption outside vs inside, plate vs screen strip refresh, mockplate) plus `tonumber(x) or 0` / `cap and cap.on
and …` guard chains; the others are guard-dense paints. `git tag` → no tags (0.1.0 unreleased).

## E16 — Line endings, packaging

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'   → 26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'      → 36:*.sh text eol=lf / 37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'                         → 20
$ diff <(head -n 84 .gitattributes | tr -d '\r') <canonical client-bound body, line-endings.md>   → (empty); tail → (empty)
$ (AUDIT.md (e) working-tree loop over git ls-files -z, whole tracked set)  → 0
$ (AUDIT.md packaging (a)–(c))                                             → no NOT IGNORED / UNACCOUNTED / FALSE CLAIM line
```

## E17 — Settings content (RM-17)

`settings/Containers_Display.lua:71` `local LAYOUT, FRAME, NUMBER, TEXT, LABEL = L["Layout"], L["Frame"], L["Number"], L["Text"], L["Label"]`;
`:72` `local DOT, SPELLS, S_STYLE = L["Dot"], L["Spell chips"], L["Style"]` (`S_STYLE` is a subgroup);
`docs/settings-panel.md:90` `| Display (\`containers_display\`) | Layout, Frame, Number, Text, Label, Dot, Spell chips | …`.
Rule options-ui-§13: "at most **eight** tab labels, and at most **six** on a page with a nav rail".

## E18 — superpowers store (RM-19)

`ls docs/superpowers/{specs,plans,research}` — newer than 2026-11-18: `plans/2026-11-19-dynamic-bands.md`,
`specs/2026-11-19-dynamic-bands-research.md`, `plans/2026-11-19-presets-and-dot-styles.md`,
`specs/2026-11-25-band-set-manager-design.md` + `plans/2026-11-25-band-set-manager.md`,
`specs/2026-11-26-band-set-per-character-design.md` + `plans/2026-11-26-band-set-per-character.md`.

## E19 — Register and issue store (RM-20, RM-21)

`docs/ARCHITECTURE.md:436` `| \`skinning-§9\` (*Every option default follows the skin*) | A container's looks start as its own: …| 2026-11-23 | The owner names these options. …`;
`:437` `| \`options-ui-§14\` (*The band is ONE ROW*) | The Band sets header draws a second row under the picker row … | 2026-11-25 | The standard rules on a second band row …`.
`../WowAddonStandards/standards/standards/options-ui.md:387` "**Acts beside the picker on one row (v2.127.0).** `O.PageBanner{ acts = { … } }` draws the picker and up to **four** acts on the band's one row".

```
$ gh issue list --state all --limit 200 --json number,title,state,labels
21 CLOSED state:done … 19 OPEN state:untriaged,severity:low "Dead exports: Container.PreviewKind and Container.ShowsAll have no callers"
17 CLOSED bug,state:untriaged,severity:low "Nameplate-anchored display wears a hand-anchored test strip" …
15 OPEN state:triaged "Use "From skin" for container fonts and border" … (no state:will-not-do; no [status] prefix)
$ git log --oneline -1 f22cf87
f22cf87 FU-DX-RM: remove the dead exports Container.PreviewKind, Container.ShowsAll, Frame.__waiting, Preview.__drawn
```
