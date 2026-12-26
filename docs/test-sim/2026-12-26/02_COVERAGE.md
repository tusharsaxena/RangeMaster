# Test and sim mode re-look, 2026-12-26: coverage

Rows from `01_INVENTORY.md` 1.1, narrowed to what changed since `2.1.0-release`. The matrices of
`docs/test-sim/2026-12-09`, `2026-12-14` and `2026-12-16` stand as their fixes left them.

Sources: **T** test mode (and the preset picker's preview, a flavor of it), **U** the unlock, **S:sweep#n** the
sweep's steps, **K** a headless case, **M** a smoke row. Each row is the same on Retail and WoW Forever.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| I1 | The first-run picker opens 5 s after world entry, unlocked, in test mode, Simple previewed on an empty profile | T | U | n/a | `test_settings_presets:336-361`, `test_skin_picker:127-128` | INSTALL-10 |
| I2 | **The first-run picker (or `/rm preset`) arriving while a sweep runs** | **— (Test mode refused; Simple built into the profile under the sweep's strip; the picker says "in test mode")** | — | **— (no step or refusal)** | **—** | **—** |
| I3 | The first-run picker arriving after the player turned Test mode on: its close turns it off | — | n/a | n/a | — | — |
| I4 | A spell icon cropped 0.08 on the indicator and the chips | T | U | S:sweep (every distance step lights a chip) | `test_icon*`, IR cases | IR rows |
| I5 | The open timers on the picker's preview | n/a (timing only) | n/a | n/a | `test_settings_presets` (MEASURE) | — |

## Totals

| Best mark | Rows (both clients) |
|---|---|
| T, U or S | 2 (I1, I4) |
| K only | 1 (I5, timing, not drawable) |
| `—` | 2 (I2, I3) |
| `n/a` | 0 |

## Event-driven features with no scenario step

None new. The sweep still plays to `Sweep complete` headless (`test_modes`, `test_sim_start_panel`, green). I2 is a collision between a
preview flavor and the sweep, which a step cannot show; it is a refusal and a case.

## The standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* (session-only, refused in combat, ended by combat, the three surfaces) | Compliant; unchanged. |
| preview-mode, *The in-game simulator*, the refusals (stood down, test mode, combat, instance, group) | Compliant for the sweep's own start. **The reverse is unguarded:** a test-mode flavor (the preset picker's preview) can start while a sweep runs. RM's own rule refuses Test mode itself in that state (`core/RangeMaster.lua:329-331`); the picker's `BeginPreview` bypasses it (I2). The standard does not name this order, so it is RM's own consistency rather than a MUST; graded P2. |
| preview-mode, *MUST NOT … write SavedVariables from a simulated event* | Not breached: the profile write in I2 is the player's picker, not a simulated event. But the sweep's stop must leave "the addon exactly as it was", and a preset built mid-session is restored or kept by the picker, not the session, so the two stores' order at stop is untested. |
| preview-mode, *A test mode MUST say so on the display* | In I2 the displays carry the sweep's cyan strip (correct for the engine's data) while the picker's copy claims test mode; no marker is missing, the window's text is wrong. |
| preview-mode, *Sample characters* | n/a (no named person drawn). |
| preview-mode, *Kept current at every release*: coverage | Nothing new to draw (1.1). |
| currency | Unchanged; seed ids governed by validate-seeds. |
| fidelity | Every step still drives a present control; no field unread. |
| performance-§13 (*never stacked on the login frame*) | Met by IDLE; I2 and I3 are what the moved moment now meets. |
