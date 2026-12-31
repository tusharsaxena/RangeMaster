local _, NS = ...
-- core/Database.lua — AceDB, the profile backfill and the schemaVersion migration runner
-- (savedvariables-§1). Called from core/RangeMaster.lua's OnInitialize and headlessly by the harness.
--
-- NOTHING HERE TOUCHES A FRAME. The defaults tree is defaults/Profile.lua's NS.defaults.

NS.Database = NS.Database or {}
local Database = NS.Database

--- Recursive copy. A table default is never handed out by reference.
function Database.DeepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = Database.DeepCopy(x) end
    return out
end

--- Fill every key `template` has and `dst` lacks, recursively. Tested with `== nil`, never `or`, so a
--- stored `false`, `0` or empty string is the player's choice and survives (savedvariables-§5).
---
--- An ARRAY in the template (a non-empty sequence, like a container's `elements.order`) is filled
--- whole when missing and never index by index: filling slot 3 of a stored two-name list with the
--- template's third name would duplicate an entry. A MAP the player fills (a spell list, the bands) is
--- empty in the template, so there is nothing to fill into it.
---
--- `repair`, for the load pass only: a stored value that is not a table where the template holds a
--- section (a hand-edited `visibility = "junk"`) is replaced by the template's section.
--- @return number  how many leaves were filled or repaired
function Database.Backfill(dst, template, repair)
    local filled = 0
    for k, tv in pairs(template) do
        local dv = dst[k]
        if dv == nil then
            dst[k] = Database.DeepCopy(tv)
            filled = filled + 1
        elseif type(tv) == "table" then
            if type(dv) ~= "table" then
                if repair then
                    dst[k] = Database.DeepCopy(tv)
                    filled = filled + 1
                end
            elseif #tv == 0 then
                filled = filled + Database.Backfill(dv, tv, repair)
            end
        end
    end
    return filled
end

-- ---------------------------------------------------------------------------
-- The registries' load pass (architecture-§5, savedvariables-§1)
-- ---------------------------------------------------------------------------
-- Two structural registries live in the profile: the containers (profile.containers, containerOrder,
-- nextContainerId; runtime writer modules/ContainerManager.lua, Task 4) and the band sets
-- (profile.bandSets, bandSetOrder, nextBandSetId; runtime writer modules/BandSets.lua), plus the
-- first-run sentinel profile.seeded (the container preset picker; runtime writer NS.CM.MarkSeeded,
-- which modules/Presets.lua's MarkPickerSeen calls). PrepareProfile is their
-- load pass: reached only from RunMigrations (InitDB and the AceDB profile callbacks), it repairs and
-- seeds and never applies a player's choice. A brand-new profile's starter containers are seeded after
-- it, by SeedStarters (below), through the container registry's own writer.

--- `t[k]` as a table, replacing anything else.
local function tableAt(t, k)
    if type(t[k]) ~= "table" then t[k] = {} end
    return t[k]
end

--- Re-key a registry's members by positive integer id: a numeric string key ("3") is moved to its
--- number, any other key or a member that is not a table is dropped. Keys are collected first,
--- because adding a key while `pairs` walks the table is not allowed.
local function rekey(members)
    local moves = {}
    for k, v in pairs(members) do
        local id = tonumber(k)
        if type(v) ~= "table" or not id or id < 1 or id % 1 ~= 0 then
            moves[#moves + 1] = { k }
        elseif id ~= k then
            moves[#moves + 1] = { k, id, v }
        end
    end
    for _, m in ipairs(moves) do
        members[m[1]] = nil
        if m[2] and members[m[2]] == nil then members[m[2]] = m[3] end
    end
end

--- Rebuild an order array to hold exactly the stored ids: dangling and duplicate ids dropped, orphans
--- appended in id order. Answers the new array and the highest id stored.
local function rebuildOrder(members, order)
    local seen, out, maxId = {}, {}, 0
    for _, id in ipairs(order) do
        id = tonumber(id)
        if id and members[id] and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    local orphans = {}
    for id in pairs(members) do
        if id > maxId then maxId = id end
        if not seen[id] then orphans[#orphans + 1] = id end
    end
    table.sort(orphans)
    for _, id in ipairs(orphans) do out[#out + 1] = id end
    return out, maxId
end

--- One registry: members re-keyed and backfilled from `template` (with repair), the order rebuilt,
--- the counter bumped past the highest stored id.
local function prepareRegistry(p, key, orderKey, counterKey, template)
    local members = tableAt(p, key)
    rekey(members)
    for _, m in pairs(members) do Database.Backfill(m, template, true) end
    local maxId
    p[orderKey], maxId = rebuildOrder(members, tableAt(p, orderKey))
    if type(p[counterKey]) ~= "number" or p[counterKey] <= maxId then p[counterKey] = maxId + 1 end
end

--- A container's `elements.order`: each known element once, unknown names dropped, any name a later
--- build added appended in the template's order.
local function repairElementOrder(c)
    local known, seen, out = {}, {}, {}
    for _, name in ipairs(NS.CONTAINER_TEMPLATE.elements.order) do known[name] = true end
    for _, name in ipairs(c.elements.order) do
        if known[name] and not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    for _, name in ipairs(NS.CONTAINER_TEMPLATE.elements.order) do
        if not seen[name] then out[#out + 1] = name end
    end
    c.elements.order = out
end

--- A container's `elements.spells.list`: a map of class token to that class's chip list
--- (RangeMaster#14). A list stored before it was keyed by class (a bare array, which only a hand edit
--- could write) becomes the loading character's own, unless that class already has one; any other
--- entry that is not a class's array is dropped, so every reader sees the one shape.
local function repairSpellList(c)
    local sp = c.elements.spells
    if type(sp.list) ~= "table" then sp.list = {} end
    local list, legacy = sp.list, {}
    for i, id in ipairs(list) do legacy[i] = id end
    for k, v in pairs(list) do
        if type(k) ~= "string" or type(v) ~= "table" then list[k] = nil end
    end
    local class = NS.Compat and NS.Compat.PlayerClass and NS.Compat.PlayerClass()
    if #legacy > 0 and class and list[class] == nil then list[class] = legacy end
end

--- The band sets: seeded on a profile with none, each normalized; then every container reference
--- that names no set is pointed at the default (a dangling friendly override falls away).
local function prepareBandSets(p)
    local BandSets = NS.BandSets
    if not BandSets then return end
    BandSets.Seed(p)
    for _, set in pairs(p.bandSets) do BandSets.NormalizeSet(set) end
    local default = p.bandSetOrder[1]
    for _, c in pairs(p.containers) do
        if c.bandSet == nil or not p.bandSets[c.bandSet] then c.bandSet = default end
        if c.bandSetFriendly ~= nil and not p.bandSets[c.bandSetFriendly] then c.bandSetFriendly = nil end
    end
end

--- Put a profile's registries into a shape every reader can trust. Idempotent: a second call changes
--- nothing.
function Database.PrepareProfile(p)
    if type(p) ~= "table" then return end
    prepareRegistry(p, "containers", "containerOrder", "nextContainerId", NS.CONTAINER_TEMPLATE)
    prepareRegistry(p, "bandSets", "bandSetOrder", "nextBandSetId", NS.BANDSET_TEMPLATE)
    for _, c in pairs(p.containers) do
        repairElementOrder(c)
        repairSpellList(c)
    end
    if p.seeded == nil then p.seeded = false end
    prepareBandSets(p)
end

--- The starter seed (spec docs/superpowers/specs/2026-12-10-seed-simple-design.md; the owner,
--- 2026-12-10: "yes, seed Simple up front like Aura Master"): a brand-new profile gets the Simple
--- preset's containers once, before the first-run picker shows. `starterSeeded` records that the
--- decision was made, so a profile the player empties later is never reseeded. The seed writes only
--- while the picker is still owed (`seeded` not true) and the profile holds no container: a profile
--- stored before this build whose picker was shown and left empty stays empty (the player's choice),
--- and one still owed its picker with nothing in it is effectively new and is seeded. A copy carries
--- the source's decision; a reset empties the profile, so it is seeded again.
---
--- NOT IN PrepareProfile: the write is modules/Presets.lua's Seed, the same walk an Apply of Simple
--- takes through the container registry's writer, which writes the ACTIVE profile; RunMigrations
--- calls this on the active profile alone, after the band sets and this character's assignment exist.
--- @return number  containers seeded
function Database.SeedStarters(p)
    if type(p) ~= "table" or p.starterSeeded == true then return 0 end
    local n = 0
    local empty = type(p.containers) ~= "table" or next(p.containers) == nil
    if p.seeded ~= true and empty and NS.Presets and NS.Presets.Seed and NS.db and NS.db.profile == p then
        n = NS.Presets.Seed()
    end
    p.starterSeeded = true
    return n
end

function NS:InitDB()
    local AceDB = LibStub and LibStub("AceDB-3.0", true)
    if AceDB then
        NS.db = AceDB:New("RangeMasterDB", NS.defaults, true)
        if NS.db.RegisterCallback then
            -- A profile switch, copy or reset re-reads the latch and refreshes the panel; each is
            -- traced by its own handler, in the event's words (debug-logging-§10).
            NS.db.RegisterCallback(NS, "OnProfileChanged", function() NS.OnProfileChanged() end)
            NS.db.RegisterCallback(NS, "OnProfileCopied", function(_, _, source) NS.OnProfileCopied(source) end)
            NS.db.RegisterCallback(NS, "OnProfileReset", function() NS.OnProfileReset() end)
            -- A deleted profile's per-character band set picks go with it (modules/BandSetChoice.lua).
            NS.db.RegisterCallback(NS, "OnProfileDeleted", function(_, _, name) NS.OnProfileDeleted(name) end)
            -- Before a switch and before SavedVariables are written: a preset preview goes back.
            NS.db.RegisterCallback(NS, "OnProfileShutdown", function() NS.OnProfileShutdown() end)
            NS.db.RegisterCallback(NS, "OnDatabaseShutdown", function() NS.OnProfileShutdown() end)
        end
    end
    -- Soft fallback when AceDB is absent: a db-shaped table over the raw SavedVariables global, so the
    -- addon still loads and still answers its CLI (savedvariables-§1).
    if not NS.db then
        RangeMasterDB = RangeMasterDB or {}
        RangeMasterDB.profile = RangeMasterDB.profile or {}
        RangeMasterDB.global = RangeMasterDB.global or {}
        Database.Backfill(RangeMasterDB.profile, NS.defaults.profile)
        Database.Backfill(RangeMasterDB.global, NS.defaults.global)
        NS.db = { profile = RangeMasterDB.profile, global = RangeMasterDB.global }
    end
    NS:RunMigrations()
end

-- The migration ladder. Each step is idempotent against a fresh default profile; the runner owns the
-- stamp and advances it only past a step that returned without raising. The declared default stays 0
-- (AceDB strips a stored value equal to it at logout, so 0 is safe); a fresh install climbs every step
-- at once against a profile with no container, which changes nothing.

--- Every stored profile once: AceDB's db.profiles (the raw SavedVariables' table), the kit's db.sv
--- view of the same, and the active profile (the only one the soft fallback has).
local function eachProfile(db, fn)
    local seen = {}
    local function visit(p)
        if type(p) == "table" and not seen[p] then
            seen[p] = true
            fn(p)
        end
    end
    local function visitAll(list)
        if type(list) == "table" then
            for _, p in pairs(list) do visit(p) end
        end
    end
    visitAll(db.profiles)
    visitAll(type(db.sv) == "table" and db.sv.profiles)
    visit(db.profile)
end

--- `t[key]` as a table: made where it is missing or not a table (the load pass then fills the rest).
local function subtable(t, key)
    if type(t[key]) ~= "table" then t[key] = {} end
    return t[key]
end

--- v0 -> v1, the frame defaults: a new container's border is drawn at 25%, its background is on and
--- its dot is matte. A container already stored keeps its v0 look where unset: full border opacity,
--- no background and the plain dot. A section a hand-edited container lacks is made here, so the
--- load pass after the ladder cannot fill it from the new template instead.
local function keepStoredLook(db)
    eachProfile(db, function(p)
        if type(p.containers) ~= "table" then return end
        for _, c in pairs(p.containers) do
            if type(c) == "table" then
                local frame = subtable(c, "frame")
                local border, background = subtable(frame, "border"), subtable(frame, "background")
                if border.alpha == nil then border.alpha = 1 end
                if background.enabled == nil then background.enabled = false end
                local ind = subtable(subtable(c, "elements"), "indicator")
                if ind.style == nil then ind.style = "plain" end
            end
        end
    end)
end

--- Whether a stored set name is the Healer preset's, in the running locale or in English.
local function isHealerName(name)
    if type(name) ~= "string" then return false end
    name = name:match("^%s*(.-)%s*$"):lower()
    return name == "healer" or name == tostring(NS.L["Healer"]):lower()
end

--- The sets of one profile used only as a friendly override: some container's bandSetFriendly, no
--- container's own bandSet (a container with none reads the default set, the first in the order; with
--- no usable order, as in a hand-edited profile the load pass has not repaired yet, it counts for none).
local function friendlyOnlySets(p)
    local own, friendly = {}, {}
    local default
    for _, id in ipairs(type(p.bandSetOrder) == "table" and p.bandSetOrder or {}) do
        if p.bandSets[id] ~= nil then
            default = id
            break
        end
    end
    for _, c in pairs(type(p.containers) == "table" and p.containers or {}) do
        if type(c) == "table" then
            local key = c.bandSet
            if key == nil then key = default end
            if key ~= nil then own[key] = true end
            if c.bandSetFriendly ~= nil then friendly[c.bandSetFriendly] = true end
        end
    end
    local out = {}
    for id in pairs(friendly) do
        if not own[id] then out[id] = true end
    end
    return out
end

--- v1 -> v2, band rules (plan 2026-11-19-dynamic-bands, D4): every stored band set, custom ones
--- included, in every profile, gets the rules its yards suggest (NS.BandSets.ConvertSet), spell(friendly)
--- in place of spell(ranged) for a set used only as a friendly override or named Healer. The yards stay,
--- as each band's fallback. A fresh install climbs it against a profile with no band set (the load pass
--- then seeds the presets, which carry their rules).
local function convertBandRules(db)
    eachProfile(db, function(p)
        if type(p.bandSets) ~= "table" then return end
        local friendlyOnly = friendlyOnlySets(p)
        for id, set in pairs(p.bandSets) do
            if type(set) == "table" then
                NS.BandSets.ConvertSet(set, friendlyOnly[id] or isHealerName(set.name))
            end
        end
    end)
end

-- Step 3: undo the retired step onto the skin's defaults (the owner, 2026-11-23). A step of
-- 2026-11-20 (never released) wrote `skin.defaultsFollowSkin` on each profile it reached, turned each
-- companion on beside the template's value and turned "OUTLINE" into "@skin". In a profile carrying
-- that record those go back and the record is cleared. A companion on beside a value of the player's
-- own was never that step's write and stays.
local TEXT_PARTS = { "label", "number", "text" }
local WHITE, HALF_BLACK = NS.Constants.HexColor("ffffff"), NS.Constants.HexColor("000000", 0.5)

--- Whether stored color `c` is the template's `want` (none stored is, and alpha reads 1 where none is).
local function isColor(c, want)
    if c == nil then return true end
    if type(c) ~= "table" then return false end
    for _, k in ipairs({ "r", "g", "b", "a" }) do
        local got, at = c[k], want[k]
        if got == nil and k == "a" then got = 1 end
        if at == nil then at = 1 end
        if type(got) ~= "number" or math.abs(got - at) > 0.002 then return false end
    end
    return true
end

local function off(part, key, atTemplate)
    if type(part) == "table" and part[key] == true and atTemplate(part) then part[key] = false end
end

local function whiteColor(part) return isColor(part.color, WHITE) end
local function noShadow(part) return part.shadow ~= true end
local function solidLine(part)
    return (part.texture == nil or part.texture == "") and tonumber(part.size or 1) == 1
end
local function halfBlack(part) return isColor(part.color, HALF_BLACK) end

local function restoreText(part)
    if type(part) ~= "table" then return end
    if part.outline == "@skin" then part.outline = "OUTLINE" end
    off(part, "colorFromSkin", whiteColor)
    off(part, "shadowFromSkin", noShadow)
end

local function restoreContainer(c)
    local elements = type(c.elements) == "table" and c.elements or {}
    local frame = type(c.frame) == "table" and c.frame or {}
    for _, key in ipairs(TEXT_PARTS) do
        if key == "label" then restoreText(c.label) else restoreText(elements[key]) end
    end
    off(elements.indicator, "colorFromSkin", whiteColor)
    off(frame.border, "textureFromSkin", solidLine)
    off(frame.border, "colorFromSkin", whiteColor)
    off(frame.background, "colorFromSkin", halfBlack)
end

local function restoreOwnLooks(db)
    eachProfile(db, function(p)
        if type(p.skin) ~= "table" or p.skin.defaultsFollowSkin ~= true then return end
        for _, c in pairs(type(p.containers) == "table" and p.containers or {}) do
            if type(c) == "table" then restoreContainer(c) end
        end
        p.skin.defaultsFollowSkin = nil
    end)
end

--- v3 -> v4, band set origins (RangeMaster#21): a set stored before a set remembered its preset gets
--- `origin` when its name, trimmed and without case, is the localized name of exactly one preset on
--- this client (NS.BandSets.PresetKeys). A set that already has one, a renamed set and a name two
--- presets share are left alone; a set seeded after this step gets its origin from the seed itself.
local function presetsByName()
    local P, keys = NS.BandSetPresets, NS.BandSets.PresetKeys()
    local byName, shared = {}, {}
    for _, list in ipairs({ keys.classes, keys.general }) do
        for _, key in ipairs(list) do
            local name = tostring(P[key].name):match("^%s*(.-)%s*$"):lower()
            if byName[name] and byName[name] ~= key then shared[name] = true end
            byName[name] = key
        end
    end
    for name in pairs(shared) do byName[name] = nil end
    return byName
end

local function backfillOrigins(db)
    local byName = presetsByName()
    eachProfile(db, function(p)
        if type(p.bandSets) ~= "table" then return end
        for _, set in pairs(p.bandSets) do
            if type(set) == "table" and set.origin == nil and type(set.name) == "string" then
                set.origin = byName[set.name:match("^%s*(.-)%s*$"):lower()]
            end
        end
    end)
end

local SCHEMA_STEPS = {
    { to = 1, apply = keepStoredLook },
    { to = 2, apply = convertBandRules },
    { to = 3, apply = restoreOwnLooks },
    { to = 4, apply = backfillOrigins },
    -- v4 -> v5, the band set a container uses is the character's own (spec 2026-11-26, C7): the
    -- loading character keeps each container's set as its own pick, unless it is another class's.
    { to = 5, apply = function(db) NS.BandSetChoice.Migrate(db) end },
    -- v5 -> v6, the band set assigned to each character (R4-RM-01): the table its first load fills.
    { to = 6, apply = function(db) NS.BandSetChoice.MigrateAssigned(db) end },
}

--- The runner's target: the highest step's `to`, or 0 with no step.
NS.SCHEMA_VERSION = SCHEMA_STEPS[#SCHEMA_STEPS] and SCHEMA_STEPS[#SCHEMA_STEPS].to or 0
-- Suite seam: tests/test_database.lua drives the runner with steps of its own.
NS.__migrationSteps = SCHEMA_STEPS

--- Climb the ladder from `g.schemaVersion`. A step that raises stops the climb with the stamp where it
--- was, prints one line, and the next load retries from that step. Answers true when every step ran.
--- The climb runs at login, before logging can be on, so its lines wait for it (NS.DebugAtEnable).
local function climbLadder(g)
    local first, steps = g.schemaVersion, 0
    local function sayClimbed()
        if steps == 0 then return end
        NS.DebugAtEnable("Migrate", "v%s -> v%s (%s step%s)", first, g.schemaVersion, steps, steps == 1 and "" or "s")
    end
    for _, step in ipairs(SCHEMA_STEPS) do
        if g.schemaVersion < step.to then
            local from = g.schemaVersion
            local ok, err = pcall(step.apply, NS.db)
            if not ok then
                sayClimbed()
                NS.DebugAtEnable("Migrate", "v%s -> v%s failed: %s", from, step.to, err)
                NS.Printf(NS.L["Settings upgrade stopped at v%s -> v%s; it will try again at the next login."],
                    from, step.to)
                return false
            end
            g.schemaVersion, steps = step.to, steps + 1
        end
    end
    sayClimbed()
    return true
end

--- Run the ladder, then backfill the active profile from the defaults, run the registries' load
--- pass (PrepareProfile) and this character's band set pass, and seed a brand-new profile
--- (SeedStarters), before anything reads it.
function NS:RunMigrations()
    local g = NS.db and NS.db.global
    if not g then return end
    g.schemaVersion = g.schemaVersion or 0
    climbLadder(g)
    if type(NS.db.profile) == "table" then
        Database.Backfill(NS.db.profile, NS.defaults.profile)
        Database.PrepareProfile(NS.db.profile)
        if NS.BandSetChoice then NS.BandSetChoice.Prepare() end
        Database.SeedStarters(NS.db.profile)
    end
end
