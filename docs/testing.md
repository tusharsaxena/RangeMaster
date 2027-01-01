# Testing

How to verify Ka0s Range Master (testing-§6). What to install first is root `DEPENDENCIES.md`; this
page is how to run it. Every command runs from the repo root.

## The green commit gate

All five must pass before **every** commit (testing-§4):

| Check | Command | Expected |
|---|---|---|
| Headless suite | `lua tests/run.lua` | every suite green; exits non-zero on any failure |
| Headless suite, as WoW Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua` | the same, under the kit's `forever` profile. The addon serves Retail and WoW Forever, so both runs gate (clients-§6); `tests/test_compat.lua` asserts the client answer each profile gives, and the kit's `test_client_globals` suite checks the tracked source against both clients' API sets |
| Headless suite, sharded | `lua tests/run.lua --jobs auto`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` | the same totals as the serial runs: every suite stands on its own (see [Suite order and `--jobs`](#suite-order-and---jobs)) |
| Lint | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | `0 warnings / 0 errors` |
| Seed tool | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | every case passes; no network (the seed-validation contract's own gate, `docs/validate-seeds.md`) |
| Syntax-check one file | `luac -p path/to/file.lua` | no output |

The kit bounds the suite on load; `luacheck` loads no kit, so it runs through the bounded runner
(testing-§15). `tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle` runs lint and
the Retail suite and writes nothing; with `KA0S_KIT_CLIENT=forever` in front, its `tests` suite runs as
WoW Forever.

## The four out-of-game suites and their checkpoints

There are two checkpoints — the run and the commit it gates, and the release tag — and a suite's
answer differs between them (automated-tests-§3):

| Suite | Command | Run + commit | Release tag |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **gates** | **gates** |
| `tests` | `lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua` | **gates**, both profiles | **gates**, both profiles |
| `perf` | `lua tests/perf.lua` | does not gate — recorded | **gates** — must be `pass` |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard over the kit's sighted shadow) | does not gate — recorded | **gates** — `pass` with zero functions above CCN 15 and no blind or crashed file |

`perf` and `complexity` never fail a run and never block a commit (performance-§9, performance-§10): a
threshold that fails a run teaches everyone to reach for `--no-verify`. The **tag** is a separate
checkpoint: `/dev-copilot:bump-version` cuts the release only when the release run's `manifest.json`
shows all four suites at `pass`, `suites.complexity.warnings` at `0` and `blindFiles` at `0`. A
**skip** there is **not evaluated**, never a pass. The runner's own exit code is unchanged. Recording
those runs is `docs/automated-tests/README.md`.
`tests/perf.lua` also holds every window, settings page, report verb and mode start to the frame
budgets (performance-§13, `docs/performance.md` -> Frame budgets): its widget, frame, API-call, byte
and report-line ceilings are hard assertions, and a breach exits non-zero.

**The complexity suite is sighted.** lizard loses whole Lua functions over `#` and a handful of bare
words, so the runner never runs it over the tree: it measures a sanitized shadow built by
`tests/_kit/lizard_sighted.lua` and compares each file's `function` tokens with what lizard lists. The
kit's `test_lizard_sighted` suite pins the sanitizer.

## What the headless suite is

`tests/run.lua` loads the vendored LibKa0s files in `LibKa0s.xml` order, then the vendored
LibRangeCheck-3.0 (its own TOC line, which `Loader.tocFiles` skips), then the addon's own files
straight from `RangeMaster.toc` (testing-§9), on the mock from `tests/wow_mock.lua` (a thin extender
over the kit's `mock_base.lua`). It mirrors the in-game lifecycle (`OnInitialize`, then `OnEnable`)
and runs the declared suite list through `Kit.run`, which fails the run on a suite on disk but not
declared, or declared but missing. Every kit suite is declared by its directory.

It proves what can be proved without a client: the setup files' descriptors and their degradation
stubs (loaded for real with LibKa0s absent, `tests/degraded_env.lua`), the schema and its write seam,
the latch and the disabled state, the range engine over a scripted LibRangeCheck and Compat ladder
(secrets, raises, a unit vanishing mid-tick), the ticker's rate and stop, the anchor resolver and its
rebuild triggers, where each of the 40 Retail specs goes out of range (`tests/test_spec_reach.lua`), the band-set normalizer and resolver with its spell, dead-zone and beyond rules (the
owner's Hawk Eye case among them), the v1 -> v2 band-rule migration, the container registry and the presets, the renderer's elements, the four anchor modes
(screen drag, unit frames missing and then loaded, combat-held writes, nameplate recycling, the
cursor), the visibility and sound rules, Test mode and Sim mode (a chip answered only as live would
ask it, the class's own chip row, a preview on every frame provider, the marker kept through a
preview's fade-out, a sweep's band sounds at each pace), the slash surface, the launcher, the
skin seam, the settings pages and their selection-relative rows, and the documentation gates. The
anchor suites share `tests/anchors_env.lua`, the debug-line suites (`test_debug_*`; `test_debug_cost`
reads the source instead) `tests/debug_env.lua`, the renderer suites (`test_container_render`,
`test_container_art`, `test_container_caption`) `tests/container_render_env.lua`, and the settings
suites `tests/settings_env.lua`.

**The fade.** The kit (revision 78) sets `LIBKA0S_FADE_MODE = "instant"`, so every show and hide routed
through LibKa0s-Widgets-1.0's fader completes in its call and an end-state assertion needs no change.
`tests/test_fade.lua` pins the General > Window tab, the registered config and each routed family (the
screen containers and an All nameplates stand-in as a preview or the unlock ends, Test mode, a sweep
and the unlock each reversed mid-fade, the preset picker, the band set dialog) and its exclusion (a
per-plate instance):
its ramp cases set `W.FadeMode("live")`, step with `W.FadeStep(seconds)`, and restore with an
explicit `W.FadeMode(nil)` after `W.FadeFinish()`, however the case ends. The kit's frames fire no
`OnHide` on a Hide, so a case that needs the client's `OnHide` at a fade-out's end fires it with
`f:__fire("OnHide")`. It
cannot see a real range, a secret value the client returns, taint or drawn frames: that is the smoke
suite, `docs/smoke-tests.md`.

Suites named by the rules that mandate them: `tests/test_surface_parity.lua` (testing-§8: every
degradation stub carries the live surface), `tests/test_vendor_sync.lua` (testing-§11: delegates to the
kit's `vendor_sync.lua` against the tag on `CLAUDE.md`'s Bundles line) and `tests/test_disabled.lua`
(slash-commands-§7, the ten steps; its walk also covers the LibRangeCheck `CHECKERS_CHANGED`
subscription, the one-way cast-bar and Settings panel hooks, and `/rm debug diagnostics`). The kit's own suites are wired too: `test_prose`, `test_eol`,
`test_layout_cap`, `test_diagnostics_contract`, `test_lizard_sighted`, `test_skin_values`,
`test_skin_switch`, `test_client_globals`, `test_foreverdb_loads` (no addon code loads ForeverDB itself, performance-§14) and `test_toc_paths` (every `core\`, `modules\` or
`settings\` path a TOC comment names must exist, toc-file-§5). The kit is revision 84, vendored with
LibKa0s v1.152.0 (`Kit.VERSION` in `tests/_kit/framework.lua`).

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each started with
`--shard I/N`. Every shard loads every suite file, so what a suite publishes at load time is there,
but runs only its own contiguous slice of the `suites` list in `tests/run.lua`. `auto` picks N from
the machine and its free memory, so the slice boundaries move from one machine and one moment to the
next, and **every suite has to stand on its own**: it may not lean on state an earlier suite left
behind, and it must not leave behind state a later one would trip on. The boot already runs
`OnInitialize` and `OnEnable` and clears the seeded containers, so no helper is needed for that; the
rest is each suite's own job. A case that renders a settings page shows it first (`panel:Show()`,
then `OnShow`), as the client does: the boot leaves the pages hidden, and LibKa0s-Options re-renders
only a page on screen (`SelectTab` on a hidden page just marks it dirty). `tests/test_fade.lua`'s
Window-tab case once passed only because an earlier suite had left General on screen, and
`tests/test_skin_picker.lua`'s login case only because an earlier suite's profile switch had shown the
first-run preset picker, which goes before the skin picker (RM-24): its `clean` marks that one seen.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in the `suites` list and I the suite's place in it (and again with
`KA0S_KIT_CLIENT=forever`). The green gate's `--jobs auto` rows are what catch a new order
dependency, but a green `auto` run proves little alone, since its N changes with the load: sweep
every `--shard I/N` after reshaping a suite's setup.

## The case inventory

`docs/test-cases.md` is generated: `lua tests/run.lua --list > docs/test-cases.md`. Its Total is the
authoritative pass count, and the README's `[tests]` badge equals it (testing-§5). Regenerate both in
the change that adds or removes a case.

## In-game

`docs/smoke-tests.md` holds the checks only a client can make, by theme, each with a `Result:` line.
In-game perf captures are `/rm perf` and are recorded with `/dev-copilot:wow-perf-analysis` into
`docs/perf-analysis/`.
