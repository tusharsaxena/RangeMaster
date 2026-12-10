# Design: a new profile starts on the Simple preset

- **Date:** 2026-12-10.
- **Branch:** `feat/2026-12-10-rm-seed-simple`.
- **Commit prefix:** `RM-SEED-01`.

## The ruling

The owner, 2026-12-10, verbatim: "yes, seed Simple up front like Aura Master".

## Why

Until now a new profile held no containers. The first-run preset picker previewed Simple over it, and
since PF-PR-RM (3fb8eb6) its close mark and Escape kept Simple, but **Not now** restored the empty set:
a new profile that pressed Not now loaded to an empty screen. Aura Master seeds Simple into every
brand-new profile once, before its picker shows (`AuraMaster/core/Database.lua`, `seedStarters`), so
every close of its picker leaves something on screen.

## The design

### 1. The seed (core/Database.lua, modules/Presets.lua)

`NS:RunMigrations` ends with `Database.SeedStarters(NS.db.profile)`, after the backfill, the
registries' load pass (`PrepareProfile`) and `NS.BandSetChoice.Prepare()`, so the band sets and this
character's assignment exist before a container is written. It seeds once per profile:

- A new bookkeeping key, `profile.starterSeeded`, records that the seed decision was made. It is set
  `true` on the first load pass that reaches the profile, whether the seed wrote anything or not, so a
  profile emptied by the player later is never reseeded.
- The seed writes only when `starterSeeded` is not `true`, the picker sentinel `seeded` is not `true`,
  and the profile holds no container. It is written by `NS.Presets.Seed()`, the same walk an Apply of
  Simple takes (`build("simple")`, through `NS.CM.Create`), so each seeded container is exactly what
  Apply writes: `bandSet` the profile's default set, resolved at render time through the character's
  own pick, then its assignment (`NS.BandSetChoice.Hostile`). No Undo slot is taken: the seed is not
  a preset the player applied.
- `PrepareProfile` stays a pure repair pass (its tests build profiles through it without a seed). The
  seed runs on the ACTIVE profile only, as `NS.CM` writes the active profile; `RunMigrations` is only
  ever called on the active profile.

**AceDB profile events** reach `RunMigrations` through `adoptProfile` (`core/RangeMaster.lua`):

| Event | What the profile holds | Seeded? |
|---|---|---|
| New profile (switch to a name never used) | nothing | yes, Simple |
| Copy from another profile | the source's containers, `seeded` and `starterSeeded` | no |
| Reset profile | nothing (AceDB wiped it) | yes, Simple, and its picker shows again |
| Switch to an existing profile | whatever it holds | only if it is effectively new (below) |

### 2. Upgrading profiles (decision)

`starterSeeded` is absent on every profile stored before this build, so the first load pass decides:

- `seeded == true` and no containers: the picker was shown and the player left it empty (Not now on a
  build before this one, or deleted every container). It **stays empty**: the player's choice.
- `seeded == false` (the picker still due) and no containers: the profile has never been offered a
  preset; it is effectively new and **gets the seed**.
- Any profile holding containers keeps them, untouched.

In every case `starterSeeded` becomes `true`, so the decision is made once.

### 3. The untouched seed (modules/Presets.lua)

The seed records a fingerprint of the registry it wrote, `profile.seedPrint` (a 32-bit number over
`containers` and `containerOrder`, keys sorted, numbers to three places, as Aura Master's
`Presets.Fingerprint`). `NS.Presets.SeedUntouched()` compares the player's own containers (the
preview's snapshot while one is up) against it. The first-run picker's **Apply** over an untouched
seed keeps the pick with no "replace your containers?" confirm; a container made, deleted, edited or
reordered since moves the fingerprint, and the confirm is asked as before. The record is dropped
(`NS.Presets.ForgetSeed()`) when the first-run showing closes: only that showing reads it.
`modules/Presets.lua` is its one writer.

### 4. The picker

- It still shows once per profile (`seeded`, marked as it shows). With the seed on screen it opens
  over four containers of the player's own, so it previews nothing until a pick.
- **Not now**, the close mark and Escape all restore the player's own set, which on a new profile is
  the seed: never an empty screen.
- **Apply** of another preset over an untouched seed replaces it at once; over a seed the player
  edited, the normal confirm applies. Undo then puts back the seed (the snapshot the picker took).

### 5. PF-PR-RM retired

The first-run default (`close()`, `DEFAULT_KEY`, the combat-owed default `oweDefault` /
`payOwedDefault`) existed only because a new profile was empty. With the seed, the first-run showing
over a profile with no containers of its own can only be reached by a player who emptied it, whose
choice an empty screen is. The close mark and Escape go back to closing as Not now does, and the
fourth bus target (the owed default) goes.

## Tests (red before the change)

- A new profile loaded through `RunMigrations` holds Simple's four containers, `starterSeeded` true,
  `seedPrint` recorded; a second load writes nothing more.
- A seeded profile emptied by the player stays empty on the next load.
- Upgrade: `seeded == true`, no containers, no `starterSeeded` stays empty; `seeded == false`, no
  containers gets the seed; a profile with containers is never written.
- The first-run picker over the seed: Not now, the close mark and Escape keep it.
- Apply over the untouched seed shows no confirm and Undo restores the seed; Apply over an edited seed
  asks.
- Each seeded container stores the profile's default band set, and resolves through the character's
  assignment as a Simple Apply's does.
- Profile reset reseeds; a new profile (switch) is seeded; a copy is not.
