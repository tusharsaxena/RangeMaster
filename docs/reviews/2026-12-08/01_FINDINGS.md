# RangeMaster v0.1.0: review findings (2026-12-08)

**Verdict: blocking issues.** One High finding (F-001): after Range Master is switched off in combat and
back on after the fight, it still treats the player as in combat until the next pull. The other blocker
is the release gate: six functions are above CCN 15 today (F-002), so `/dev-copilot:bump-version` cannot
tag v0.1.0 until they are split. The rest are Medium and Low design, evidence and wording findings.
One finding is upstream (F-003, LibKa0s) and one is cross-addon (F-009).

**Resolved scope:** `all`. That is the whole repository on branch `feat/2026-12-08-collection-sweep` at
`ed7ff7a` (clean tree). I read the authored source (`core/`, `defaults/`, `modules/`, `settings/`,
`locales/`, the TOC) and the addon's own test and perf code (`tests/*.lua` outside `tests/_kit/`), and
checked `.luacheckrc`, `docs/` for drift and `tools/seeds/` through its suite. `libs/` and `tests/_kit/`
were read only for the vendor-sync diff, the cross-addon pass and the one upstream finding.

**Standards cross-check:** Ka0s WoW Addon Standard v2.127.0 (2026-12-07), read from the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. That checkout is clean and its HEAD
is `origin/master` (`git ls-remote origin refs/heads/master`). No fetched copy exists, so the `diff -rq`
check did not apply.

## Measurement run

Every Lua and lint run went through `~/.claude/dev-copilot/bin/ka0s-bounded` (written `ka0s-bounded`
below) from the repo root. Output went to a scratch path outside the repo. Nothing in the repo was
written except this bundle. Tools: Lua 5.1.5 (`/usr/bin/lua`), luacheck 1.2.0, lizard 1.24.0,
Python 3.12.3. No luajit. There is no root `Makefile`, so there is no `make test` row.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 119 files | `ka0s-bounded luacheck .` |
| Headless suite, Retail profile | **pass**: 900 passed, 0 failed, 1 skipped, 901 total | `ka0s-bounded lua tests/run.lua` |
| Headless suite, Forever profile | **pass**: 900 passed, 0 failed, 1 skipped, 901 total | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` |
| Seed tool suite | **pass**: 23 passed | `python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| Test-case inventory | **pass**: Total 900, Skipped 1. The fresh `--list` output is byte-identical to the committed `docs/test-cases.md` (after CR strip), and identical under both profiles | `ka0s-bounded lua tests/run.lua --list` (and with `KA0S_KIT_CLIENT=forever`) |
| Offline perf runner, Retail | **ran**, exit 0, 15 scenarios, no assertion failed | `ka0s-bounded lua tests/perf.lua` |
| Offline perf runner, Forever | **ran**, exit 0, 15 scenarios, no assertion failed | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/perf.lua` |
| Complexity (sighted, kit revision 68) | **pass (recorded, non-gating)**: **6 warnings**, max CCN 37, 4038 functions, 27279 NLOC, 0 blind files, 0 crashed files. The six are named in F-002 (shadow procedure from the brief, run in scratch) | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| Vendor sync | **clean** against the tag the provenance line names (`v1.124.1`, `git -C ../LibKa0s archive v1.124.1`). `tests/_kit/`: no difference. `libs/LibKa0s/`: code identical; the only lines are `Only in <tag>/LibKa0s/media/icons: …` and `media/sounds: callout`, the icon subset this addon keeps on purpose (CLAUDE.md lists its 13 icons) | `diff -rq libs/LibKa0s <tag>/LibKa0s` and `diff -rq tests/_kit <tag>/testkit` |
| Cross-addon class 1 (slash tokens) | **clean**: 40 roots over 21 roster repos, no collision, no raw `SLASH_*` in loaded source. RangeMaster's roots: `rangemaster`, `rm` | the two loops in the brief, from `../`, `$@` from `WowAddonStandards/standards/ADDONS.md` (21 rows) |
| Cross-addon class 2 (vendored minors) | **split, two lines** (F-009). 19 consumers at v1.124.1 agree (`… Feed:4 ForeverDB:4 …`). LootHistory (v1.128.0) and TradeCraft (v1.127.0) carry `Feed:5 ForeverDB:5 Recipes:1`. RangeMaster's line matches the per-major minors at `v1.124.1` exactly | the class-2 loop in the brief |
| Cross-addon class 3 (payload bytes) | **clean** among the 19 v1.124.1 consumers, reference AbsorbTracker, 109 non-media files each. `media/` differs by icon subset only | `diff -rq AbsorbTracker/libs/LibKa0s "$a/libs/LibKa0s"`, `media/` filtered |
| Cross-addon class 4 (`## Interface:`) | **clean per slot**: Retail `120105`, Forever `16001`. RangeMaster carries `120105, 16001` (`retail+forever`) | the class-4 loop in the brief |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md`: the newest row is `20261118-100423` at `856a672`, which the runner
  reports as **176 commits behind HEAD**. It records 619/1/620 tests, max CCN 15 and 0 CCN warnings.
  Today the numbers are 900/1/901, max CCN 37 and 6 warnings. That is stale, not non-compliant: it is
  regenerated at release. The growth since that run is F-002.
- `docs/performance.md`, *What it cannot resolve*: two ratios there are contradicted on Retail by today's
  run (F-005).
- `docs/test-cases.md` and the README `Tests-900/900` badge: **agree** with the fresh run.

The standard's census rule: every count below gives its command and scope. The default scope is
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (authored Lua, `tests/` included).

## High

### F-001: Switched off in combat and back on after it, the addon still thinks it is in combat `[correctness]`

- **Where:** `modules/Visibility.lua:30` `local inCombat = false`. It is written only by
  `core/RangeMaster.lua:265` `NS.Visibility.SetCombat(entering)`, inside `OnCombatChanged`, the handler
  of `PLAYER_REGEN_DISABLED` and `PLAYER_REGEN_ENABLED`. The stand-up (`core/LifecycleSetup.lua:46`
  `local UP_STEPS = {`: Ticker, Plates, CM) never syncs it again. Compare `modules/Ticker.lua:216`
  `inCombat = InCombatLockdown() and true or false`, which syncs the ticker's own copy on stand-up.
- **Problem:** `Visibility.InCombat()` (`modules/Visibility.lua:37`
  `return inCombat or (InCombatLockdown() and true or false)`) ORs a remembered flag with the client.
  Suppose the addon stands down while that flag is true, so the hold is taken in combat. Its events are
  then unregistered (slash-commands-§7), and the `PLAYER_REGEN_ENABLED` that would clear the flag is
  never heard. If the stand-up then comes after the fight, the flag is still `true`, and nothing clears
  it until the next pull's leave edge.
- **Impact:** Until the next combat ends:
  - every container whose combat rule is `in` stays on screen out of combat;
  - every `out` container stays hidden;
  - the out-of-combat opacity (`vis.oocAlpha`) is ignored;
  - the General visibility row reads the wrong state;
  - unlocking shows nothing, because `modules/Container.lua:914`
    `return NS.GetSetting("locked") == false and not NS.Visibility.InCombat()` answers false.
- **Reachability:** two paths, both normal use. (1) Any player who types `/rm disable` (a documented verb
  the dispatcher answers in combat) or clears *Enable Range Master* during a fight, then turns it back on
  after the fight. (2) Any player whose `/rm perf` suspended arm takes the `perf` hold in combat and
  releases it after combat ends; the standard's capture protocol opens its windows on the combat state.
- **Coverage:** `tests/test_disabled.lua` has no case that takes a hold in combat and releases it out of
  combat. Its combat cases (`disabled 4`, line 189; the baseline fire set, line 260) never release a hold
  across a combat edge. So the inventory claims nothing over this path, and the gap is honest, not a
  sleeping test.
- **Fix direction:** the stand-up rebuilds from current state (performance-§6). Visibility takes the
  edge from the client on the way back up, exactly as the ticker does.

## Medium

### F-002: Six functions are above CCN 15, so the release gate cannot pass `[complexity]`

- **Where (fresh sighted run, shadow procedure from the brief):**

  | Function | CCN | NLOC | Location | At `856a672` (20261118-100423 `complexity.txt`) |
  |---|---|---|---|---|
  | `Instance.Layout` | 37 | 63 | `modules/Container.lua:520` `function Instance:Layout()` | CCN 11 (310-334): **grew** |
  | `Instance.Render` | 19 | 22 | `modules/Container.lua:721` `function Instance:Render(state, lo, hi, spellResults)` | CCN 14: **grew** |
  | `Instance.Paint` | 18 | 30 | `modules/Container.lua:596` `function Instance:Paint(ctx)` | CCN 9: **grew** |
  | `paintTile` | 18 | 18 | `settings/Containers_Display.lua:696` `local function paintTile(tile, key, shape, picked, off, r, g, b)` | absent: new |
  | `Range.Near` | 16 | 12 | `modules/Range.lua:505` `function Range.Near(unit, state, maxYd, minYd)` | absent: new |
  | anonymous | 16 | 42 | `tests/wow_mock.lua:14` `return function()` | not listed above 15 |
- **Problem:** automated-tests-§3 (*The release gate*) gates the tag on `suites.complexity.warnings == 0`.
  Today there are 6. The three renderer functions crossed the threshold after the last record, while
  the caption and outside-caption work landed. `Layout` is the real case. It holds cell placement,
  caption placement, fixed sizing, strip lift and the mockplate relay in one 69-line body. Most of
  `paintTile`'s and `Range.Near`'s CCN is dense `and`/`or` defaulting and type guards, not tangled flow.
- **Impact:** v0.1.0 cannot be tagged through `/dev-copilot:bump-version`. `Layout` is also the
  renderer's least testable function, and every new caption mode adds branches to it.
- **Reachability:** the maintainer at release time, and every future change to the renderer's layout.
  No player effect.
- **Fix direction:** extract named, single-purpose helpers behind characterization tests that pin
  today's output first. Never `part2` helpers (anti-pattern #52), and never a commit gate on
  complexity: the release is its checkpoint.

### F-003: `[upstream]` Sim mode keeps its panel pinned by reaching into LibKa0s-Sim's private frame fields

- **Where:** `modules/Sim.lua:126` `local close = frame.closeButton` and `modules/Sim.lua:134`
  `if on and at then table.remove(special, at) end` (`pinPanel`, lines 123-137). The library side is
  `libs/LibKa0s/Sim.lua:664`
  `error(("%s: New: descriptor.panel.%s is not a panel field (title, stepLabel, stepTip, startTip, "`.
  Its own renderer already supports the option: `libs/LibKa0s/SimPanelRender.lua:199`
  `local showClose = d.close ~= false`. The unconditional Escape registration is
  `libs/LibKa0s/SimPanelRender.lua:357`
  `if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, d.name) end`.
- **Problem:** preview-mode requires the in-game simulator's panel to be pinned (`close = false`). Sim's
  `New` rejects `descriptor.panel.close`, even though the StepPanel under it honors `close == false`.
  So the host gets the global frame by its documented name, hides `frame.closeButton` (a field the
  renderer sets, not a documented member) and edits `UISpecialFrames` back and forth. The module comment
  says KickCD does the same.
- **Impact:** the pin works today, but only by contract-less coupling. A re-vendor that renames
  `closeButton`, or makes the panel register on Escape some other way, silently unpins the panel with
  every suite green. This is also the "re-hand-roll beside the library" shape in two consumers.
- **Reachability:** any player who starts Sim mode (`/rm sim`, the launcher, the Master controls box) on
  a re-vendored LibKa0s whose SimPanel internals moved. Today, nobody.
- **Owning project:** LibKa0s, `LibKa0s/Sim.lua` (descriptor validation) and
  `LibKa0s/SimPanelRender.lua` (Escape registration). **Not a local edit.** Fix it upstream: accept
  `descriptor.panel.close = false`, pass it through to the StepPanel, and skip the `UISpecialFrames`
  insert when it is false. Bump the Sim and SimPanel minors, then re-vendor the whole folder into this
  addon (and KickCD) as its own commit. Only after that does `pinPanel` go.

### F-004: One test file is 5 lines under the 1500-line cap; two source files are in the on-notice band `[design]`

- **Where (census, default scope):**
  `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>=1000'`
  prints `1075 modules/Container.lua`, `1000 settings/BandSets.lua`, `1495 tests/test_container_render.lua`,
  `1314 tests/test_range.lua`. None is over 1500, which agrees with `docs/ARCHITECTURE.md`'s
  *Files over the 1500-line cap* ("Nothing is over the cap today").
- **Problem:** layout-§1 caps any `.lua` at 1500 LOC with `tests/` in scope. 1000-1500 is on notice.
  `tests/test_container_render.lua` has room for about one more case. `modules/Container.lua` is the
  file that holds F-002's three warned functions.
- **Impact:** the next renderer change that adds a case turns the kit's `test_layout_cap` red at commit
  time, forcing an unplanned split in the middle of a feature.
- **Reachability:** the next developer to add a renderer test. No player effect.
- **Fix direction:** split the render suite by topic before the next renderer change. The case count
  does not move, but the per-file rows of `docs/test-cases.md` do, in the same change.

## Low

### F-005: `docs/performance.md`'s rule-path ratios disagree with today's Retail run `[perf]` `[docs]`

- **Where:** `docs/performance.md:63` "costs about three times the yard" and `:65` "moving tick
  allocates what the same band swap costs on a yard set".
- **Problem:** today's run, compared within each run:
  - **Retail:** `render.plates.rules.quiet` 0.26732 ms/iter against `render.plates.quiet` 0.13395, so
    **2.0x**. `render.plates.rules` allocates 7675.6 B/iter against `render.plates` 1921.1, so **4.0x**,
    not "the same".
  - **Forever:** the ratios are 0.24447 / 0.19339 = **1.26x**, and 7675.6 against 7675.3 B, so the
    allocation claim holds on Forever only.
- **Impact:** a reader sizing the rule path's cost from the write-up gets the time ratio wrong on both
  clients, and the Retail allocation wrong by 4x.
- **Reachability:** a maintainer reading the doc. No runtime effect.

### F-006: `/rm pick` help and the README say "click"; the picker takes Enter `[ux]`

- **Where:** `settings/Slash.lua:75`
  `{"pick",          L["Attach the selected range display to a frame you click on screen"],`
  (key at `locales/enUS.lua:229`). README.md:146 (`## Version History`, row 0.1.0): "or any frame you click".
- **Problem:** since the 2026-11-18 review's F-002, the picker never takes a click. It says
  `L["Press Enter to pick, Escape to cancel"]` (`modules/FramePicker.lua:104`), and `runPick` prints
  "Point at a frame and press Enter …".
- **Impact:** `/rm help` tells the player to click, and a click lands on the frame under the cursor,
  which is the very behavior the picker was changed to avoid.
- **Reachability:** any player who reads `/rm help` or the README before picking a frame.

### F-007: `.luacheckrc` still allows two globals no file reads `[lint]`

- **Where:** `.luacheckrc:34` `"C_NamePlate", "GetMouseFoci", "GetCursorPosition", "IsMouseButtonDown",`
  and `.luacheckrc:38` `"GameTooltip", "HIGHLIGHT_FONT_COLOR",`.
- **Problem:** `git grep -n 'IsMouseButtonDown\|HIGHLIGHT_FONT_COLOR' -- ':!libs'` finds them only in
  `.luacheckrc`, frozen bundles and the kit's client-globals list. `IsMouseButtonDown` was the click
  picker's poll, retired in `856a672`.
- **Impact:** if either is ever used again by mistake (the click poll, for one), it lints clean.
- **Reachability:** lint configuration only; no runtime effect.

### F-008: A steady read reports the unlocked placeholder's band to the band sounds `[correctness]`

- **Where:** `modules/Container.lua:1043` `local snd = inst.shown and inst.container and inst.container.sounds`
  and `:1046` `NS.Sounds.OnBand(inst, inst.bandIndex, now)`. The render path guards it:
  `:737` `if c.sounds and c.sounds.enabled and not stand then NS.Sounds.OnBand(…)`. The header promises
  `:112` "a placeholder plays no band sound".
- **Problem:** while unlocked with no unit, `inst.bandIndex` is the placeholder's band, and `onSteady`
  feeds it to `Sounds.OnBand` with no `stand` check, so the placeholder band settles in the sound state.
- **Impact:** no sound plays today. The placeholder settles silently on the `first` flag, and every event
  that brings a real unit (`PLAYER_TARGET_CHANGED`, `UPDATE_MOUSEOVER_UNIT`, `UNIT_PET`,
  `PLAYER_FOCUS_CHANGED`) runs `Sounds.Reset` first. But the guarantee rests on that coincidence, not
  on the guard the render path has.
- **Reachability:** any unlocked player with sounds on and no unit, while another watched unit keeps
  the ticker running. Nothing audible today.

### F-009: `[cross-addon]` Vendored LibKa0s minors split across the roster (RangeMaster, LootHistory, TradeCraft)

- **Where:** the class-2 measurement above. RangeMaster (`v1.124.1`) carries `Feed:4 ForeverDB:4`.
  LootHistory (`v1.128.0`) and TradeCraft (`v1.127.0`) carry `Feed:5 ForeverDB:5 Recipes:1`.
- **Problem:** LibStub admits the higher minor, so in a session with either of the other two loaded,
  RangeMaster's copies of those two majors never load. This is the expected state partway through the
  re-vendor sweep that this branch is named for.
- **Impact:** none on RangeMaster's behavior. It wires neither Feed nor ForeverDB (the authored-source
  grep for `LibKa0s-Feed`/`ForeverDB` is empty outside `tests/_kit/`).
- **Reachability:** any player running RangeMaster beside LootHistory or TradeCraft, whatever the load
  order (the higher minor wins). Nothing RangeMaster calls changes.
- **Fix direction:** re-vendor LibKa0s at the sweep's tag into RangeMaster as its own commit (a
  whole-folder copy, never an edit in `libs/`).

### F-010: The migration-failure line says settings were "left as they were"; they may not be `[ux]`

- **Where:** `core/Database.lua:409`
  `NS.Printf(NS.L["Settings upgrade stopped at v%s -> v%s; saved settings were left as they were."],`
  (key at `locales/enUS.lua:31`).
- **Problem:** each step walks every profile (`eachProfile`), so a step that raises on profile N has
  already rewritten profiles 1 to N-1. The stamp stays put, so the retry is safe (the steps read as
  idempotent), but the line promises something the runner does not do.
- **Impact:** a player who reports this line is told their data is untouched when part of it was
  upgraded.
- **Reachability:** only a player whose saved variables make a step raise. No known path today.

### F-011: `FramePicker.Stop` leaves the last pick's callbacks attached `[correctness]`

- **Where:** `modules/FramePicker.lua:72` `local function stop()` and `:80` `function FP.Stop() stop() end`,
  the stand-down step.
- **Problem:** `Cancel` and `picked` clear `onPick` and `onCancel`. The stand-down's `Stop` does not, so
  the closures (and the settings state they captured) live until the next `Start` overwrites them.
- **Impact:** nothing fires them (`Cancel` is gated on `IsActive()`), so this is retained state, not
  behavior.
- **Reachability:** a player who stands the addon down mid-pick. No visible effect.

## Checked and not raised

- **Taint:** every container root is the addon's own non-secure frame. Unit-frame anchoring is held in
  combat (`modules/Anchors_Frame.lua:62`), and nameplate anchoring in combat targets plates, not secure
  frames. Forbidden plates are filtered (`core/Compat.lua:277-283`). The cast-bar `HookScript`s are
  post-hooks gated on the stand-down (`modules/Anchors_Nameplate.lua:369-370`). `FramePicker` calls
  `SetPropagateKeyboardInput` only out of combat.
- **Secret values:** every client range, spell, spec, form, reaction and frame read in `core/Compat.lua`
  is pcall-wrapped and `IsSecret`-checked before any compare. The memo is keyed by token, never GUID.
- **Disabled state:** total. `UnregisterLifecycleEvents` plus `DOWN_STEPS` cancel the ticker, rebuild,
  plate re-checks, cursor follow, apply timer and bus subscriptions. The `perf`/`disabled` latch is the
  library's.
- **Perf buckets:** all five declared buckets are reached by a bracket, and `within` matches nesting.
  The dormant-bracket scenario counts clock reads (0 with capture off, above 0 armed).
- **Single write path:** no direct `db.profile.x = y` writes outside the registries (`git ls-files -z
  '*.lua' | grep -zvE '^(libs/|tests/)' | xargs -0 grep -nE 'db\.profile(\.[A-Za-z_]+)+ *= *[^=]'`:
  empty).
- **Locale:** no hard-coded English chat or `SetText` strings beyond the brand name.
- **Raw `print`:** every `print(` hit in `settings/` is the file-local `local print = NS.Print`.
- **Prior review (2026-11-18):** F-002 (pick by click), F-005 (zero-overhead scenario) and F-008
  (`/rm delete` confirmation) are fixed at HEAD.
