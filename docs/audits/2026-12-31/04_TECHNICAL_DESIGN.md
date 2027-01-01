# 04 — Technical design: Ka0s Range Master

## RM-31 and RM-31a: the settings pages' silent writes and refusals

**Before.** Editing the Spell chips list on the page stores it and logs nothing. A control that turns the player down
says so in chat only.

**After.** As approved in `docs/debug-coverage/2026-12-31/03_FIX_LIST.md` (DC-1, DC-2): one `[Containers] 1 spell chips
(HUNTER) = 75, 185358` line per edit, and one line per refusal. The line belongs to the page's four acts, not to
`writeList`, because the schema row's own `set` calls `writeList` too and `/rm set` must keep its single `[Set]` line.
Nothing is joined or built while logging is off.

**Tests.** An add, a remove, a move and the defaults write one line each; `/rm set` writes one `[Set]` line and no other;
each refusal writes one line; with logging off nothing is built.

## RM-32: the hub's settings summary

**Before.** *Settings Schema* lists Master controls, Skin, Containers and Band sets. The Overview lists General's
Simulator and Presets tabs.

**After.** *Settings Schema* reads: "The rows are General's composed Master controls, its Simulator row, the library's
Window rows and the Skin tab's skip-render rows (`settings/General.lua`), the Containers page's ... and the Band sets
page's ...". The Overview reads "General with its Simulator, Window, Presets and Skin tabs". No count is written, so
nothing new can go stale. Documents only: no code, no test.
