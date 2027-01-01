local _, NS = ...
-- modules/Presets.lua — the container presets (design spec 5.2, "Container presets"; the mockup's
-- presets board; the five-preset plan of 2026-11-19, M4): Simple, Intermediate (Range Text),
-- Intermediate (Range Numbers), Advanced and Expert, shown on first run and on General › Presets
-- (plan Task 8).
--
--   NS.Presets.Apply(key) -> snapshotBefore   key ∈ NS.Presets.ORDER; nil (and nothing done) otherwise
--   NS.Presets.Undo() -> boolean              one level: the snapshot the last Apply took
--   NS.Presets.CanUndo() -> boolean
--   NS.Presets.ForgetUndo()                   drop the slot (a profile switch, copy or reset)
--   NS.Presets.Describe(key) -> { name, count, items }   what the preset card shows
--   NS.Presets.PickerDue() -> boolean        the first-run picker has not been shown on this profile
--   NS.Presets.MarkPickerSeen()              it has (profile.seeded, written by NS.CM.MarkSeeded)
--   NS.Presets.BeginPreview(key) -> boolean  the first-run picker's pick: the preset put on screen
--   NS.Presets.EndPreview(keep) -> boolean   kept (Undo then restores what was there) or restored
--   NS.Presets.DropPreview()                 forget a preview the profile no longer holds
--   NS.Presets.IsPreviewing(), Previewed()   whether one is up, and its key
--   NS.Presets.OwnContainerCount()           the player's own container count, under a preview too
--   NS.Presets.Seed() -> n                   a new profile's starter set: Simple (SEED_KEY), written
--                                            once by core/Database.lua's SeedStarters (spec 2026-12-10)
--   NS.Presets.SeedUntouched() -> boolean    the profile still holds exactly what the seed wrote
--   NS.Presets.ForgetSeed()                  drop that record (the first-run showing closed)
--   NS.Presets.Fingerprint(containers, order) -> number   a registry's 32-bit fingerprint
--
-- APPLYING REPLACES THE PROFILE'S CONTAINERS, and only through the registry's writer (NS.CM): every
-- container goes, the preset's are created, and the coalesced apply announces once on the next frame.
-- The confirm before it is the caller's (the Presets tab, `/rm preset`, plan Task 8).
--
-- THE BAND SETS ARE THE PLAYER'S, picked for their class on first run: every preset container uses
-- the default set. A preset never adds a set (R5-RM-04; the owner, round 5: "it should only be there
-- if i create it - only that should get auto created is the class one"): Expert's and Ka0s's friendly
-- override is the player's own Healer set (healerSet: the one named so, else one made from the healer
-- preset), and with none a friend reads the same set as a foe. Ka0s's class set is the one exception,
-- the class's set the player may always be given (classSet). Expert's out-of-range warning puts
-- OOR_SOUND on the last band of the target's set when that band has no sound yet
-- (NS.BandSets.SetBandSound). Undo restores both registries (NS.CM.Snapshot).
--
-- THE UNDO SLOT BELONGS TO THE PROFILE IT WAS TAKEN ON. A switch, copy or reset replaces the profile
-- whole, so core/RangeMaster.lua's adoptProfile calls ForgetUndo: an Undo there would otherwise put
-- the old profile's containers and band sets over the new one's.
--
-- EVERY UNIT HAS ONE HOME ON SCREEN, the same in every preset (HOME, below): a grid of two columns
-- below the screen's center, wide enough that two drag strips side by side never overlap and tall
-- enough for a preview nameplate over a nameplate container. A screen container sits at its home; a
-- nameplate container waits there while the displays are unlocked.
--
-- What each preset holds (the owner's rulings of 2026-11-19). Every one puts Target, Focus, Pet and
-- Mouseover FREE ON SCREEN at their homes, each named by its caption at Outside top, on a faint frame
-- (background and band-colored border on, the border and the band tint at 10%: every preset container,
-- the plate ones too) with the template's dot (shape and matte style are the template's,
-- defaults/Profile.lua, so neither is written here); only the elements shown differ:
--   Simple                         the dot.
--   Intermediate (Range Text)      the band's text label.
--   Intermediate (Range Numbers)   the range number.
--   Advanced                       dot + number + text.
--   Expert                         dot + number + text + spell chips; the player's Healer set, when
--                                  they have one, for friendly target, focus and mouseover, the OOR
--                                  sound on Target; plus Target
--                                  on its own nameplate (diamond + number) and every other
--                                  nameplate, friend or foe (dot + the short `max` number), both shown whenever
--                                  their unit is there (no caption on a plate).

NS.Presets = NS.Presets or {}
local Presets = NS.Presets

local L = NS.L

Presets.ORDER = { "simple", "text", "numbers", "advanced", "expert", "ka0s" }

--- The LSM sound key Expert puts on the out-of-range band. Registered with LibSharedMedia by the
--- band sounds (modules/Sounds.lua's BUILTIN, the raid warning chime), so it plays without LSM too.
Presets.OOR_SOUND = "Ka0s Range Master: Out of range"

local lastSnapshot   -- the one Undo level
local preview        -- the picker's preview while one is up: { key, origin = the player's snapshot }

-- ---------------------------------------------------------------------------
-- The presets, as (unit, opts) lists for NS.CM.Create
-- ---------------------------------------------------------------------------

-- The homes (EVERY UNIT HAS ONE HOME ON SCREEN): columns COL_X either side of the center line, rows
-- from ROW_Y down by ROW_STEP. Target and focus share the first row, pet and mouseover the second,
-- the two nameplate containers the third.
local COL_X, ROW_Y, ROW_STEP = 135, -100, 90
local HOME = {
    target = { -1, 0 }, focus = { 1, 0 }, pet = { -1, 1 }, mouseover = { 1, 1 },
    targetPlate = { -1, 2 }, nameplates = { 1, 2 },
}
Presets.HOME = HOME

--- `anchor` (a preset's anchor table) given the screen point of home `slot`; answers it.
local function home(anchor, slot)
    local h = HOME[slot]
    anchor.point, anchor.relPoint = "CENTER", "CENTER"
    anchor.x, anchor.y = h[1] * COL_X, ROW_Y - h[2] * ROW_STEP
    return anchor
end
Presets.__home = function(slot) return home({}, slot) end

--- Every preset container's faint frame (the owner, 2026-11-19 M12): border and background on, the
--- border at 10% and the background's band tint at 10%. A new table per call.
local function faintFrame()
    return { border = { enabled = true, alpha = 0.1 }, background = { enabled = true, bandAlpha = 0.1 } }
end

--- One of the four unit containers, free on screen at its home, showing the elements `show` names
--- (`dot`, `number`, `text`, `spells`) and no other, named by its caption at Outside top (the caption
--- reads the container's name: Target, Focus, Pet, Mouseover). Shown for any unit, friend or foe
--- (the owner, 2026-11-20, undoing the hostile-only rule of the same day).
local function onScreen(unit, show)
    return { unit = unit, opts = {
        visibility = { reaction = "any" },
        anchor = home({ mode = "screen" }, unit),
        frame = faintFrame(),
        label = { enabled = true, text = "", position = "outsideTop", align = "center" },
        elements = {
            indicator = { enabled = show.dot == true }, number = { enabled = show.number == true },
            text = { enabled = show.text == true }, spells = { enabled = show.spells == true },
        },
    } }
end

--- The four units on screen, each showing `show`.
local function four(show)
    return { onScreen("target", show), onScreen("focus", show), onScreen("pet", show),
        onScreen("mouseover", show) }
end

--- The player's Healer band set: the stored set named so, else the first made from the healer preset;
--- nil when they have none. Never made here (R5-RM-04): until round 5 this created the set from the
--- preset when the profile had none, and since R4-RM-02 seeds a new profile with its class set alone,
--- picking Expert or Ka0s put a Healer set under Your band sets that the player never made.
local function healerSet()
    local fromPreset
    for _, id in ipairs(NS.BandSets.List()) do
        local set = NS.BandSets.Get(id)
        if set.name == L["Healer"] then return id end
        if fromPreset == nil and set.origin == "healer" then fromPreset = id end
    end
    return fromPreset
end

--- Every preset's nameplate attachment (the owner, 2026-11-20): on the cast bar while the unit
--- casts, else on the plate, flush with it (no offset). `more`'s keys (includeFriendly) join it.
local function onPlate(more)
    local np = { attachTo = "castbarWhenCasting", x = 0, y = 0 }
    for k, v in pairs(more or {}) do np[k] = v end
    return np
end

--- One nameplate container: indicator `shape` + number in `format`, on the faint frame, shown at any
--- time its unit is there (in combat only, the owner saw none out of combat: M12), attached by
--- onPlate; `extra`'s keys (a name, a section) replace the opts' own.
local function plate(unit, slot, shape, format, extra)
    local opts = {
        anchor = home({ mode = "nameplate" }, slot),
        frame = faintFrame(),
        elements = { indicator = { enabled = true, shape = shape }, number = { format = format } },
        visibility = { combat = "any", hideNoUnit = true },
        nameplate = onPlate(),
    }
    for k, v in pairs(extra or {}) do opts[k] = v end
    return { unit = unit, opts = opts }
end

local function expert()
    local list = four({ dot = true, number = true, text = true, spells = true })
    local healer = healerSet()
    for i = 1, #list do
        if list[i].unit ~= "pet" then list[i].opts.bandSetFriendly = healer end
    end
    list[1].opts.sounds = { enabled = true }
    list[#list + 1] = plate("target", "targetPlate", "diamond", "range", { name = L["Target plate"],
        visibility = { combat = "any", reaction = "any", hideNoUnit = true } })
    -- Friendly plates too (any unit, friend or foe: the owner, 2026-11-20).
    list[#list + 1] = plate("nameplatesExceptTarget", "nameplates", "dot", "max", {
        visibility = { combat = "any", reaction = "any", hideNoUnit = true },
        nameplate = onPlate({ includeFriendly = true }),
    })
    return list
end

--- This character's band set: its assignment (modules/BandSetChoice.lua, R4-RM-01), so a renamed or
--- hand-picked set is used as it is; without one, the band set of its class (and spec) default preset
--- (defaults/BandSetPresets.lua DefaultFor): the stored set named so, else a new one.
local function classSet()
    local assigned = NS.BandSetChoice and NS.BandSetChoice.Assigned()
    if assigned then return assigned end
    local key = NS.BandSetPresets.DefaultFor(NS.Compat.PlayerClass(), NS.Compat.PlayerSpecID())
    local preset = NS.BandSetPresets[key]
    local name = type(preset) == "table" and preset.name
    for _, id in ipairs(NS.BandSets.List()) do
        if NS.BandSets.Get(id).name == name then return id end
    end
    return NS.BandSets.Create(nil, key)
end
Presets.__classSet = classSet

--- The owner's own setup (the "Ka0s" profile on WoW Forever, re-read 2026-11-20): the four on screen
--- with the range number above the band's label (a column, not one line), for any unit, friend or
--- foe; the class's own band set (Hunter on a hunter), the player's Healer set, when they have one, on
--- friends for target, focus and mouseover; the target's own plate with the number alone (the owner
--- turned its dot off). Every one frameless: no border and no background (the owner turned
--- both off). No every-plate container, and no sound (only Expert sounds, the owner, 2026-11-20).
local function ka0s()
    local list = four({ number = true, text = true })
    local healer, own = healerSet(), classSet()
    for i = 1, #list do
        list[i].opts.bandSet = own
        if list[i].unit ~= "pet" then list[i].opts.bandSetFriendly = healer end
    end
    local tp = plate("target", "targetPlate", "diamond", "range", { name = L["Target plate"],
        visibility = { combat = "any", reaction = "any", hideNoUnit = true } })
    tp.opts.elements.indicator.enabled = false
    tp.opts.bandSet = own
    list[#list + 1] = tp
    for i = 1, #list do
        local f = list[i].opts.frame
        f.border.enabled, f.background.enabled = false, false
        list[i].opts.layout = { direction = "column", joinText = false }
    end
    return list
end

local BUILD = {
    simple   = function() return four({ dot = true }) end,
    text     = function() return four({ text = true }) end,
    numbers  = function() return four({ number = true }) end,
    advanced = function() return four({ dot = true, number = true, text = true }) end,
    expert   = expert,
    ka0s     = ka0s,
}

-- ---------------------------------------------------------------------------
-- Applying
-- ---------------------------------------------------------------------------

--- Put OOR_SOUND on the last (open-ended) band of container `id`'s set, unless it has a sound.
local function addOorSound(id)
    local c = NS.CM.Get(id)
    local setId = c and NS.BandSetChoice.Hostile(id, c)
    local set = setId and NS.BandSets.Get(setId)
    local last = set and set.bands[#set.bands]
    if not last or last.sound ~= nil then return end
    NS.BandSets.SetBandSound(setId, #set.bands, Presets.OOR_SOUND, true)
end

--- Replace the profile's containers with preset `key`'s (a known key), with no line for each: the act
--- that asked says it once. Answers how many went and how many came.
local function build(key)
    local went, made = NS.CM.Clear(), 0
    for _, entry in ipairs(BUILD[key]()) do
        local id = NS.CM.Create(entry.unit, entry.opts, true)
        if id then made = made + 1 end
        if entry.opts.sounds and entry.opts.sounds.enabled then addOorSound(id) end
    end
    return went, made
end

--- Apply preset `key`: snapshot, clear, create. Answers the snapshot taken before, or nil for an
--- unknown key (nothing changed, the Undo slot kept). A preview up is ended with a restore first,
--- so the snapshot is the player's own set.
function Presets.Apply(key)
    if not BUILD[key] or not NS.CM.Get then return nil end
    if preview then Presets.EndPreview(false) end
    local before = NS.CM.Snapshot()
    if not before then return nil end
    local went, made = build(key)
    lastSnapshot = before
    NS.Debug("Presets", "applied %s: %s container(s) replaced by %s", key, went, made)
    return before
end

-- ---------------------------------------------------------------------------
-- Previewing (the first-run picker, settings/Presets.lua)
-- ---------------------------------------------------------------------------
--
-- A PICK IN THE PICKER PUTS THE PRESET ON THE REAL SCREEN through the same writer an Apply uses; the
-- player's own set is snapshotted ONCE, at the first pick, so a second pick swaps one preview for
-- another and the snapshot is still theirs. Keeping it makes that snapshot the Undo slot (Undo puts
-- back what was there before the picker); ending it without keeping restores it. The preview lives in
-- the profile while it is up, so the picker ends it before anything else can read or save that
-- profile: AceDB's OnProfileShutdown (a switch) and OnDatabaseShutdown (a logout or a /reload, before
-- SavedVariables are written) restore it into the profile it was taken on, and a reset or a copy,
-- which replace the profile whole, drop it (DropPreview). Combat start restores it too.

--- Preview preset `key`: the player's set snapshotted at the first pick, then the preset built.
--- A later pick first puts the player's set back, so what an earlier pick added to the band sets
--- (Expert's out-of-range sound) does not outlive it into the preset kept.
--- Answers false for an unknown key or no profile (nothing changed).
function Presets.BeginPreview(key)
    if not BUILD[key] or not NS.CM.Get then return false end
    local origin = preview and preview.origin or NS.CM.Snapshot()
    if not origin then return false end
    if preview then NS.CM.RestoreSnapshot(origin, true) end
    local _, made = build(key)
    preview = { key = key, origin = origin }
    NS.Debug("Presets", "previewing %s: %s container(s)", key, made)
    return true
end

--- End the preview: `keep` true leaves the preset in place (the player's set becomes the Undo slot),
--- false puts the player's set back. Answers false when none was up.
function Presets.EndPreview(keep)
    if not preview then return false end
    local p = preview
    preview = nil
    if keep then
        lastSnapshot = p.origin
        NS.Debug("Presets", "kept the %s preview", p.key)
    else
        NS.CM.RestoreSnapshot(p.origin, true)
        NS.Debug("Presets", "preview of %s ended: restored", p.key)
    end
    return true
end

--- Forget the preview without restoring: the profile it was taken on was replaced whole.
function Presets.DropPreview()
    if preview then NS.Debug("Presets", "preview dropped: the profile was replaced") end
    preview = nil
end

function Presets.IsPreviewing() return preview ~= nil end

--- The key of the preset previewed now, or nil.
function Presets.Previewed() return preview and preview.key or nil end

--- How many containers are the player's own: the snapshot's under a preview, the registry's else.
function Presets.OwnContainerCount()
    if preview then return #(preview.origin.containerOrder or {}) end
    return #NS.CM.List()
end

--- Whether an Undo is available.
function Presets.CanUndo()
    return lastSnapshot ~= nil
end

--- Put back what the last Apply replaced. One level: answers false when there is nothing to undo.
function Presets.Undo()
    if not lastSnapshot then return false end
    local snap = lastSnapshot
    lastSnapshot = nil
    local done = NS.CM.RestoreSnapshot(snap, true)
    NS.Debug("Presets", done and "undo: the displays before it are back" or "undo refused: nothing kept to put back")
    return done
end

--- Drop the Undo slot: the profile it was taken on is no longer the one in use.
function Presets.ForgetUndo()
    if lastSnapshot then NS.Debug("Presets", "undo dropped: the profile changed") end
    lastSnapshot = nil
end

-- ---------------------------------------------------------------------------
-- The first-run picker's sentinel (profile.seeded)
-- ---------------------------------------------------------------------------
--
-- core/Database.lua's load pass creates `seeded` as false on a profile that has none; its one runtime
-- writer is the container registry's (NS.CM.MarkSeeded), which this reaches. settings/Presets.lua shows the picker while it is due and marks it seen as it shows,
-- so a /reload, a dismissal by Escape or a crash never offers it twice on one profile.

--- Whether the first-run preset picker is still owed on the active profile.
function Presets.PickerDue()
    local p = NS.db and NS.db.profile
    return type(p) == "table" and p.seeded == false
end

--- Record that the picker was shown (or a preset applied) on the active profile.
function Presets.MarkPickerSeen()
    NS.CM.MarkSeeded()
end

-- ---------------------------------------------------------------------------
-- The starter seed (spec docs/superpowers/specs/2026-12-10-seed-simple-design.md)
-- ---------------------------------------------------------------------------
--
-- A NEW PROFILE STARTS ON SIMPLE (the owner, 2026-12-10: "yes, seed Simple up front like Aura
-- Master"), so every close of the first-run picker, Not now included, leaves something on screen.
-- core/Database.lua's SeedStarters decides when (once per profile, at the end of the load pass); the
-- write is the same walk an Apply of Simple takes (build, through NS.CM.Create), so each seeded
-- container is exactly what that Apply writes, its band set included. No snapshot and no Undo slot:
-- the seed is no preset the player applied.
--
-- THE UNTOUCHED SEED. The first-run picker skips its Replace confirm only while nothing of the
-- player's would be lost: the profile still holds exactly what the seed wrote. Seed records a
-- fingerprint of the registry it wrote (`profile.seedPrint`, a number; this file is its one writer);
-- SeedUntouched compares the player's own containers against it. A container made, deleted, edited or
-- reordered since moves the fingerprint, and the picker asks. The record lives in the profile, so a
-- /reload before a held first-run showing keeps it; that showing's close drops it (ForgetSeed), as
-- nothing else reads it.

Presets.SEED_KEY = "simple"

local KEY_RANK = { boolean = 1, number = 2, string = 3 }

local function keyBefore(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return (KEY_RANK[ta] or 9) < (KEY_RANK[tb] or 9) end
    if ta == "number" or ta == "string" then return a < b end
    return tostring(a) < tostring(b)
end

--- Append `v` to `out` as text, keys sorted. Numbers to three places, so a value read back from the
--- saved file reads the same.
local function serialize(v, out, depth)
    local t = type(v)
    if t == "number" then out[#out + 1] = string.format("%.3f", v); return end
    if t ~= "table" then out[#out + 1] = t:sub(1, 1) .. tostring(v); return end
    if depth > 16 then out[#out + 1] = "{?}"; return end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, keyBefore)
    out[#out + 1] = "{"
    for _, k in ipairs(keys) do
        serialize(k, out, depth + 1)
        out[#out + 1] = "="
        serialize(v[k], out, depth + 1)
        out[#out + 1] = ";"
    end
    out[#out + 1] = "}"
end

--- A 32-bit fingerprint of a registry's containers and their order (Aura Master's, modules/Presets.lua).
function Presets.Fingerprint(containers, order)
    local out = {}
    serialize({ containers or {}, order or {} }, out, 0)
    local s, h = table.concat(out), 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return h
end

--- Write SEED_KEY's containers into the active profile and record the untouched seed. Answers how
--- many were written. core/Database.lua's SeedStarters calls it on an empty profile only.
function Presets.Seed()
    local p = NS.db and NS.db.profile
    if type(p) ~= "table" or not NS.CM.Get then return 0 end
    local _, n = build(Presets.SEED_KEY)
    p.seedPrint = Presets.Fingerprint(p.containers, p.containerOrder)
    -- A new profile is made at login too, before logging can be on: the line waits for it.
    NS.DebugAtEnable("Presets", "seeded a new profile with %s: %d container(s)", Presets.SEED_KEY, n)
    return n
end

--- Whether the player's own containers (the snapshot's while a preview is up) are still exactly what
--- the seed wrote.
function Presets.SeedUntouched()
    local p = NS.db and NS.db.profile
    if type(p) ~= "table" or type(p.seedPrint) ~= "number" then return false end
    local own = preview and preview.origin or p
    return Presets.Fingerprint(own.containers, own.containerOrder) == p.seedPrint
end

--- Drop the untouched-seed record: the first-run showing that reads it has closed.
function Presets.ForgetSeed()
    local p = NS.db and NS.db.profile
    if type(p) == "table" then p.seedPrint = nil end
end

-- Suite seam (tests/test_presets.lua).
function Presets.__reset() lastSnapshot, preview = nil, nil end

-- ---------------------------------------------------------------------------
-- Describing (the preset cards)
-- ---------------------------------------------------------------------------

local ON_SCREEN = L["Target, Focus, Pet, Mouseover: free on screen, each named above it"]
local ONE_SET = L["One band set (class default)"]
local NO_SOUNDS = L["No sounds; any unit, friend or foe"]

local DESCRIBE = {
    simple = { name = L["Simple"], count = 4, items = {
        ON_SCREEN, L["A dot colored by band"], ONE_SET, NO_SOUNDS,
    } },
    text = { name = L["Intermediate (Range Text)"], count = 4, items = {
        ON_SCREEN, L["The band's label as text"], ONE_SET, NO_SOUNDS,
    } },
    numbers = { name = L["Intermediate (Range Numbers)"], count = 4, items = {
        ON_SCREEN, L["The range number"], ONE_SET, NO_SOUNDS,
    } },
    advanced = { name = L["Advanced"], count = 4, items = {
        ON_SCREEN, L["Dot, range number and band label"], ONE_SET, NO_SOUNDS,
    } },
    expert = { name = L["Expert"], count = 6, items = {
        L["Everything in Advanced, with spell-range chips (class spells)"],
        L["Your Healer band set, if you have one, for friendly target, focus and mouseover"],
        L["Target on its own nameplate, and a dot on every other plate, friend or foe"],
        L["Band-change sound on target (out-of-range warning)"],
        L["Visibility rules: any unit, friend or foe"],
    } },
    ka0s = { name = L["Ka0s"], count = 5, items = {
        L["Target, Focus, Pet, Mouseover: range number over band name, no frame"],
        L["Your Healer band set, if you have one, for friendly target, focus and mouseover"],
        L["Target on its own nameplate: the range number, on the cast bar while casting"],
        L["No sounds"],
        L["Any unit, friend or foe, on the class's own band set"],
    } },
}

--- What preset `key`'s card shows, as a new table: { name, count, items }. Nil for an unknown key.
function Presets.Describe(key)
    local d = DESCRIBE[key]
    if not d then return nil end
    return NS.Database.DeepCopy(d)
end
