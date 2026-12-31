# 05 — Execution plan: Ka0s Range Master

## Sprint 1: before the release

| Row | IDs | Work | Size | Waits for |
|---|---|---|---|---|
| 1 | RM-31, RM-31a | Apply DC-1 and DC-2 of `docs/debug-coverage/2026-12-31/`, with their tests | S | Nothing. The owner answered yes to both; the debug step carries them out |

## Sprint 2: any time

| Row | IDs | Work | Size | Waits for |
|---|---|---|---|---|
| 2 | RM-32 | Correct the two paragraphs of `docs/ARCHITECTURE.md` | S | The owner's ruling |

## Check when done

`ka0s-bounded lua tests/run.lua` on both clients and `ka0s-bounded luacheck .`, both clean.

## For other repositories

- **LibKa0s:** `O.SkinNotice` with `recordOnly` should write nothing.
- **WowAddonStandards:** options-ui-§21's *Simulator* wording should name the *Window* tab.
