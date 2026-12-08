# 01 — Current state: Ka0s Range Master

Run date 2026-12-08. Second audit of this repo; deviation prefix **`RM-`** (assigned 2026-11-18) reused.
The previous bundle is `docs/audits/2026-11-18/` (frozen, not edited); 182 commits separate its HEAD
(`1e3654e`) from this run's.

## What was measured

| Item | Value |
|---|---|
| Repo | `RangeMaster`, branch `feat/2026-12-08-collection-sweep`, HEAD `ed7ff7a7890a433e50bc1dd412e81d15e0071cfc` (2026-12-08 00:49 +0530), clean working tree |
| Kind | **Addon** (`RangeMaster.toc` present). `dev-copilot-profile` answered `profile=wow kind=addon reason=toc:## Interface`; `AUDIT.md` step 1's kind table and `standards/ADDONS.md`'s addon table agree. Audited against the whole addon rule set. |
| Standard | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**: `standards/STANDARDS.md` plus every section file its Sections list links (`standards/standards/*.md`), and `AUDIT.md` at the same commit |
| Standard source | **Sibling checkout** `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. All three checks passed: `git status --porcelain` empty; `git rev-parse HEAD` = `git ls-remote origin refs/heads/master` = `969d90b…`. No network copy was fetched, so the third (`diff -rq` against a fetch) had nothing to compare. |
| Roster row | `standards/ADDONS.md:36`: `Ka0s Range Master · ../../RangeMaster/ · Retail · Forever · Enabled · Locked · Test mode · Sim mode · test · next to Test mode`. The row now exists (it was missing at the last audit, RM-06). |
| LibKa0s vendored | **v1.124.1** (`CLAUDE.md:38`), sibling `../LibKa0s` tag `v1.124.1` = `4b3d69b4`. Not the newest tag; that is a scheduling question, not a finding. |

## Status of the previous run's deviations

| ID | 2026-11-18 | Now | Evidence |
|---|---|---|---|
| RM-01 / RM-01a | quirks block missing | **Closed** — both blocks present, stamped v2.127.0, byte-identical to the standard's section files | 03_EVIDENCE E4 |
| RM-02 | README H1 | **Closed** — `README.md:1` reads `# Ka0s Range Master` | E2 |
| RM-03 | `test_disabled.lua` walk incomplete | **Open, narrowed** — steps 1–10 now carried, `-- red under:` on 3, 6, 10; residual gaps are v2.127.0's callback and one-way-registration halves and the `debug diagnostics` form | E8 |
| RM-04 | skin-notice `C_Timer.After` | **Closed** — the wait is a tracked `PLAYER_REGEN_ENABLED` target dropped by `NS.DropSkinNoticeWait` at stand-down, pinned by a step-4 case | E7 |
| RM-05 | second writer of `seeded` | **Closed** — `NS.CM.MarkSeeded` (`modules/ContainerManager.lua:424-425`) is the one writer, named in the hub | E10 |
| RM-06 | no roster row | **Closed** (upstream row added) | above |
| RM-07 | in-repo `path:line` and undated counts | **Closed** — 0 `path:line` citations in live docs; the remaining counts are dated or name their members | E11 |
| RM-08 | seed lists not DB2-validated | **Closed** — `tools/seeds/seeds.py`, contract `docs/validate-seeds.md`, frozen bundles `docs/seed-research/2026-11-25-{retail,forever}/`, hub sentence `docs/ARCHITECTURE.md:74-87` | E12 |
| RM-09 | superpowers pair (2026-11-18) | History — not re-filed (documentation-§3, v2.127.0: a pair is reported once) | — |
| RM-10 | no `docs/revendor/` | **Closed** — store opened 2026-11-20; every in-scope tag recorded | E13 |

## Layout (layout)

- Folders `core/ defaults/ locales/ modules/ settings/ media/ libs/ tests/ tools/ docs/`. No `Bindings.xml`.
  New since the last audit: `tools/` (`indicator_art.py`, which draws the committed indicator TGAs, and
  `tools/seeds/` — the seed-validation tool, its rulings JSON and its pytest suite). Both are generators or
  record writers kept under `tools/`, out of every load list and `.pkgmeta`-ignored (layout-§1, compliant).
- Authored Lua (default census, `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): **119** files,
  37,743 lines. Nothing over 1500. **On notice (1000–1500):** `tests/test_container_render.lua` 1495,
  `tests/test_range.lua` 1314, `modules/Container.lua` 1075, `settings/BandSets.lua` 1000 (the runner's
  `bandFiles: 4`). The hub's `### Files over the 1500-line cap` reads "Nothing is over the cap today" and
  `test_layout_cap` is declared from `tests/_kit/`.
- Own media: logos (128 TGA plus project-page PNG/JPG, ignored by `.pkgmeta`) and 42 indicator TGAs (seven
  shapes × six styles), none duplicating the LibKa0s payload.

## TOC (toc-file)

`RangeMaster.toc`: `## Interface: 120105, 16001`, no load-gating line (dual client); `## IconTexture` names
`media\logos\rangemaster.logo.128.tga`; `## SavedVariables: RangeMasterDB, RangeMasterPerfDB`; `EllesmereUI`
in `## OptionalDeps` only; `# X-Curse-Project-ID: not published on CurseForge yet` (compliant). Libraries
block lists `libs\LibKa0s\LibKa0s.xml` once after Ace3. Every listed position carries a `LOAD-BEARING:` or
`Conventional:` comment, and the kit's `test_toc_paths` (kit revision 68) is declared and green.

## Libraries (library-stack)

- Vendored: LibStub, CallbackHandler, the Ace3 stack, LibDataBroker, LibDBIcon, LibSharedMedia,
  LibRangeCheck-3.0 MINOR 39, LibKa0s v1.124.1.
- `diff -r` against the sibling's `v1.124.1`: the ship folder differs **only** by `Only in <LibKa0s>` lines
  under `media/icons/` (214 undeclared icons) and `media/sounds/callout` (no `LibKa0s sounds:` line = none);
  `testkit` vs `tests/_kit` is **empty**. Thirteen declared icons present, plus `CREDITS.txt` and
  `LICENSE-open-iconic.txt`.
- Shared subsystems consumed through setup files (`core/CoreSetup.lua`, `EnvSetup`, `MediaSetup`,
  `SkinSetup`, `Bus`, `LifecycleSetup`, `PerfSetup`, `PoolSetup`, `DebugLogSetup`, `LauncherSetup`,
  `settings/Schema.lua`, `Slash.lua`, `OptionsSetup.lua`, `modules/Sim.lua`), each `LibStub(..., true)` with
  a library-absent branch; `tests/test_surface_parity.lua` pins the stubs. No hand-built console,
  dispatcher, widget maker or harness. Two host `plainClose` builders exist only as the library-absent arm
  of the close wrapper (`settings/BandSetDialogs.lua:83-88`, `settings/Presets.lua:399-403`).

## Patterns (architecture, savedvariables, events-frames-taint, frame-layering)

- One closed bus of **five** messages declared in `core/Bus.lua:94-108` (PascalCase wire names), no
  literal at a call site; receivers on tracked `NS.NewBusTarget()`s.
- Schema on `LibKa0s-Schema-1.0`, one write seam `NS.SetByPath`; selection-relative `container.*` /
  `bandSet.*` rows stamped onto the registry writers. Three registries named with writers in the hub
  (band set picks in `db.char`, band sets, containers). **The drag and Reset position write
  `container.anchor.{point,relPoint,x,y}` — paths four rows address — through `NS.CM.SetPosition` /
  `ResetPosition`, outside the row seam, and the hub's writer list names neither (RM-15).**
- AceDB defaults with a migration ladder (schema now v6 per the hub).
- Events from one list (`NS.__lifecycleEvents`) through `NS.SafeRegisterEvent`; rejected names in
  `NS.State.rejectedEvents`. Hooks: `HookScript` on a nameplate cast bar's `OnShow`/`OnHide`
  (`modules/Anchors_Nameplate.lua:99-100`, body gated on `NS.IsStoodDown()` at `:370`) and on
  `SettingsPanel`'s `OnHide` (`settings/BandSetDialogs.lua:138`, hides the addon's own dialog). Both names
  resolve in `Gethe/wow-ui-source@440c243e` (E14). No chat sent as the player (events-frames-taint-§11:
  no `SendChatMessage`/`macrotext` hit).
- Frame layering: five `SetFrameStrata` calls read `LAYERS.STRATA.*` or the player's strata row; two
  relative `SetFrameLevel`s; both movable windows (band set dialog, preset picker) call `SetToplevel(true)`.

## Settings (options-ui, skinning)

`LibKa0s-Options-1.0`: landing page, General (Master controls composed by `H.MasterControls` with Test mode
and Sim mode; Presets; Skin last), Containers (nav rail General · Display · Visibility · Sounds), Band sets
(the new manager: grouped picker, New…, Duplicate, Copy bands from…, Delete… on the band row, an origin row
under it — a ratified deviation), Profiles. The **Display** rail entry carries seven tabs (Layout, Frame,
Number, Text, Label, Dot, Spell chips) against options-ui-§13's six-on-a-rail SHOULD (RM-17). Skins adopted
(`Skin:RegisterOwner(addonName, …)` at `core/SkinSetup.lua:447`), picker preview `mode = "test"` matching the
roster. No `LSM30_`, no SharedMediaWidgets, no arrow reorder; the three `disabledIf` hits are on size and
style rows, not color rows.

## Slash (slash-commands)

`/rm`, `/rangemaster` over 27 `NS.COMMANDS` rows; `liveVerbs` = `SlashLib.LIVE_VERBS` + `diagnostics`,
`profile`; `skin` refused while disabled; a host wrapper answers the perf-hold line by hold. No `probe` verb
(no in-game probe shipped), no alias for `diagnostics`.

**Disabled state.** One `LibKa0s-Lifecycle-1.0` latch, holds `disabled` (stored) and `perf` (session).
`StandDown` (`core/LifecycleSetup.lua:56-67`) ends modes, hides both pickers, drops the skin-notice wait,
unregisters every lifecycle event and the LibRangeCheck callback (`core/RangeMaster.lua:133`, `:146`), runs
the module stand-downs and the bus record. Census (E7): every registration in the load list is undone or is
an AceDB profile callback (kept by slash-commands-§7) or a one-way `HookScript` whose body gates; every
cancelable timer is canceled. **One survivor shape: `modules/FramePicker.lua:127`'s one-shot `C_Timer.After`
(RM-16).** `tests/test_disabled.lua` is listed and green; residual walk gaps are RM-03.

## Debug, launcher, preview

- `diagnostics` one `COMMANDS` row (`settings/Slash.lua:87`) and one `debug` word; the four library
  descriptors pass `debug`; Launcher passes `debugAtEnable`. README `## Reporting a bug` present.
- Launcher: one LDB object, label `NS.Constants.BRAND`, toggles for Enabled, Locked, Test mode, Sim mode
  matching the roster; no host `OnClick`/`OnTooltipShow`.
- Test mode and Sim mode session-only, refused in combat and while stood down; drag strip on the
  `place = { extent }` spec (`modules/Anchors_Screen.lua:192`). Release bundle `20261118-100423` carries
  `## Preview and simulation data` answered *Current*.

## Clients (clients)

Dual client; no `WOW_PROJECT_`/`GetBuildInfo` read outside a comment; per-client table and the seed-list
maintenance sentence in the hub. Suite green under both kit profiles. No `ForeverDB` read.

## Tests, lint, complexity

- `ka0s-bounded lua tests/run.lua`: **900 passed, 0 failed, 1 skipped, 901 total**, exit 0; same under
  `KA0S_KIT_CLIENT=forever`. `docs/test-cases.md` equals `lua tests/run.lua --list` (Total 900); README badge
  `900/900`.
- `ka0s-bounded luacheck .`: **0 warnings / 0 errors in 119 files**; no top-level `ignore`;
  `files["tests/"]` carries the harness global.
- `pytest tools/seeds`: 23 passed.
- Complexity (`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`): pass,
  **6 warnings, max CCN 37**, 27,279 NLOC / 4,038 functions, `blindFiles 0`, `crashedFiles 0`. The newest
  record (`20261118-100423`, commit `856a672`) read 0 warnings / max 15 and is **176 commits behind HEAD**.
  Watch list empty because no run has been recorded since (RM-18).

## Packaging and line endings

`.pkgmeta` ignores every named entry (incl. `tools`, `CLAUDE.md`, `DEPENDENCIES.md`); no unaccounted root
dot-entry; no false claim. `.gitattributes` 84 lines = line-endings-§5's client-bound body, no tail; pin
`* text=auto eol=crlf`, both shebang carve-outs, 20 `binary` lines; **0** tracked files disagree with the pin;
`test_eol` wired.

## Root doc set and docs/

- README, `CLAUDE.md` (stub, provenance + icons lines), `DEPENDENCIES.md` (python3/pytest named) compliant.
- Tier 1 all present. Tier 2: `slash-dispatch`, `midnight-quirks`, `forever-quirks`, `compat-layer` (23 shims),
  `profiles`, `debug`, `perf-analysis/README` present; `message-bus` N/A (5 messages), `taint` N/A (45 lines).
  **`known-limitations.md` is recorded N/A "under ~60 lines" while the section is 106 lines (RM-11).** No
  `forever-probes.md` row (RM-14). Tier 3: `validate-seeds.md`, `seed-research/`.
- Hub `docs/ARCHITECTURE.md` is **441 lines**; section lengths: Overview 47, Module Map 36, **Settings Schema
  80**, Message Bus 16, Slash 12, Event Subscriptions 33, Taint 45, **Known Limitations 106**, map 51,
  deviations 10.
- Quirks own sections restate entries the v2.127.0 Forever block now carries, and two Forever measurements
  sit under `midnight-quirks.md` (RM-13). Known Limitations carries three claims the recorded smoke results
  contradict (RM-12).
- `docs/superpowers/` files newer than 2026-11-18: two plans whose `<topic>` matches no `-design.md` spec (RM-19).

## Recorded-deviation register

`docs/ARCHITECTURE.md:432-437`, two rows, both ratified and accepted here:
`skinning-§9` (containers keep their own looks, decided 2026-11-23, trigger "the owner names these options",
not fired; RangeMaster#15 open/triaged reasons the follow-up) and `options-ui-§14` (Band sets origin row,
decided 2026-11-25, trigger "the standard rules on a second band row", not fired — v2.127.0 changed
§14 to allow four acts on the band's one row, which leaves the second row still a deviation; RM-21 reports
the change). Issue store (`gh issue list --state all`): 21 issues, no `state:will-not-do`, no `[status]`
prefix, no `docs/pending/LEDGER.md`. Two label strays (RM-20). Re-vendor store complete.
