local _, NS = ...
-- modules/BandSets.lua — the shared band sets (design spec 5.2, 5.3): the ONE runtime writer of the
-- band-set registry (profile.bandSets, bandSetOrder, nextBandSetId; architecture-§5) and the sole
-- sender of NS.MSG.BANDSETS_CHANGED.
--
--   NS.BandSets.Create(name, bandsOrPresetKey?) -> id     a preset key, a bands array, or nil (Melee / Ranged)
--   NS.BandSets.Delete(id, reassignTo?) -> boolean        never the last set
--   NS.BandSets.Duplicate(id) -> id, Rename(id, name) -> boolean
--   NS.BandSets.UniqueName(base, exceptId?) -> name   every writer's name: unique, case-blind
--   NS.BandSets.List() -> { id, ... }, Get(id) -> set, DefaultId() -> id
--   NS.BandSets.SetBandSound(id, bandIndex, sound?) -> boolean   one band's LSM sound key (nil clears)
--   NS.BandSets.SetField(id, field, value) -> boolean    matchBy, unknown.label, unknown.color
--   NS.BandSets.SetBand(id, bandIndex, field, value) -> boolean   to, label, frameColor, textColor, indicatorColor
--   NS.BandSets.SetBandRule(id, bandIndex, rule?) -> boolean   one band's rule (nil: a yard band)
--   NS.BandSets.AddBand(id) -> index, RemoveBand(id, bandIndex) -> boolean
--   NS.BandSets.Resolve(setId, state, minYd, maxYd, unit?) -> bandIndex | "unknown" | nil (state "none")
--   NS.BandSets.ForUnit(container, unit, id?) -> setId   this character's (modules/BandSetChoice.lua)
--   NS.BandSets.ConvertSet(set, friendly?) -> set       the v1 -> v2 step's band rules (core/Database.lua)
--   NS.BandSets.Snapshot() -> snap, RestoreSnapshot(snap) -> boolean   the registry whole, for an Undo
--   NS.BandSets.PresetKeys() -> { classes = { key, ... }, general = { key, ... } }   each preset once
--   NS.BandSets.PresetSet(key) -> set | nil              a fresh, normalized copy of a preset, stored nowhere
--   NS.BandSets.Diff(id) -> { { band?, field, mine, preset }, ... } | nil   nil: no origin on this client
--   NS.BandSets.IsModified(id) -> boolean                 Diff has an entry
--   NS.BandSets.RestorePreset(id, keepSounds?) -> boolean  bands, matchBy, unknown back to the origin
--   NS.BandSets.ReplaceWithPreset(id, key) -> boolean   the set becomes preset `key`, its id kept
--   NS.BandSets.CopyFrom(id, source, opts?) -> boolean     source a set id or { preset = key };
--                                                          opts { sounds?, general? }
--
-- A SET REMEMBERS ITS PRESET (RangeMaster#21): `set.origin` is the preset key it was made from, or
-- nil. Create from a preset key (or nil, the Melee / Ranged copy) and the seed store it; Duplicate
-- copies it; a set made from a bands array has none; CopyFrom sets it to the source preset, or to the
-- source set's own origin. core/Database.lua's step 4 back-fills it on sets stored before it by name.
-- A preset is still copied, never referenced: Diff and RestorePreset build a fresh copy of the
-- origin and compare with, or take, that. A sound is the player's layer on top (no preset carries
-- one), so Diff never counts it and RestorePreset keeps it by band index only when asked.
--
-- THE DEFAULT SET IS THE FIRST ONE IN bandSetOrder. The first-run seed puts the class default there
-- (defaults/BandSetPresets.lua's DefaultFor), so a fresh container lands on it; deleting it makes the
-- next set the default. A container whose set no longer exists reads the default (ForUnit), and the
-- load pass and Delete both rewrite such a reference, so no container is ever left without bands.
--
-- EVERY STORED SET IS NORMALIZED: bands sorted by edge, contiguous from 0 (band n's `from` is band
-- n-1's `to`), the last one open-ended, none of zero width, at least one. That is what makes Resolve
-- total over [0, infinity) whatever the editor or a hand-edited SavedVariables file handed in. Create,
-- Duplicate and RestoreSnapshot normalize on write; core/Database.lua's load pass normalizes
-- every stored set. SetBandSound and SetBandRule touch no edge, so they have nothing to normalize; SetBand, AddBand
-- and RemoveBand, which can, normalize after the write.
--
-- A BAND MAY CARRY A RULE (dynamic-bands plan): `band.rule = { type = "spell", role, spells? }`,
-- `{ type = "gap" }` or `{ type = "beyond" }`; its yards stay, as the band's fallback. The role is
-- melee, ranged, friendly or a class's range tier, `tier<N>` (RangeMaster#20; core/Constants.lua
-- TIER_ROLES): a tier band is a spell band like any other, so a class preset's 5-10 JUDGE band holds
-- on Judgment's true and reads its yards when the class has no 10 yd list. Resolve, given
-- the unit, walks the bands in order and takes the first that holds:
--   a yard band (no rule, or one it cannot read) holds when the bracket falls in its yards;
--   spell(role) holds on its anchor's true (NS.Range.RoleInRange); on a nil it is a yard band;
--   gap holds when the ranged anchor says false, the melee anchor does not say true and a shorter
--     check confirms the unit is near (NS.Range.Near);
--   beyond holds when no spell band's anchor said true, the farthest one said false past its reach
--     (a min-range anchor's false counts only once the bracket's near bound is at its min: inside it,
--     "false" may mean too close), a nearer one with no answer (a class with no melee spell) does not
--     stop it, and no gap holds, whatever its fallback yards say (the owner, 2026-11-19: a 30 yd spell
--     out of range reads OOR, not unknown), unless the bracket still reaches into a gap band's yards
--     (its near bound under that band's `to`): a dead zone the shorter check could not confirm is
--     never called out of range on a guess. Beyond is asked BEFORE the walk: when it holds it wins
--     over a yard band whose yards match too (the owner, 2026-11-19: an Evoker's 25-30 yd friend is
--     not NEAR when Living Flame cannot reach).
-- When none holds, the band the yards pick is taken unless that band's own anchor contradicts it
-- (a spell band whose anchor said false, a gap band while an anchor says true): then, as with no
-- bracket, the answer is "unknown", never out of range. A set with no rule reads its yards alone
-- and asks no spell.
--
-- Two of the registry's helpers are the load pass's too (architecture-§5): the seed routine (Seed)
-- and the per-set repair (NormalizeSet), both called from core/Database.lua's PrepareProfile. A third,
-- ConvertSet, is the v1 -> v2 migration step's (core/Database.lua): it gives each band of a stored set
-- the rule its yards suggest.

NS.BandSets = NS.BandSets or {}
local BandSets = NS.BandSets

local L = NS.L
local HUGE = math.huge

local function profile()
    return NS.db and NS.db.profile
end

local function copy(v) return NS.Database.DeepCopy(v) end

local function announce()
    if NS.BandSetChoice and NS.BandSetChoice.Invalidate then NS.BandSetChoice.Invalidate() end
    NS.bus:SendMessage(NS.MSG.BANDSETS_CHANGED)
end

-- ---------------------------------------------------------------------------
-- Normalizing
-- ---------------------------------------------------------------------------

--- A usable yard: a finite number, or nil.
local function yard(v)
    if type(v) ~= "number" or v ~= v or v == HUGE or v == -HUGE then return nil end
    return v
end

-- A BAND'S KEY names the band for the session: a table of its own, never stored. A band has no id, its
-- place in the set moves when a band is added or removed, and the repair below replaces its table, so
-- the key is carried from the band repaired to its repair. A copy (Duplicate, CopyFrom) is another band.
local bandKeys = setmetatable({}, { __mode = "k" })

--- What `band` is called while the session lasts (the Band sets page keeps a band's unsaved text by
--- it), or nil for no band.
function BandSets.BandKey(band)
    if type(band) ~= "table" then return nil end
    local key = bandKeys[band]
    if not key then
        key = {}
        bandKeys[band] = key
    end
    return key
end

--- One stored band, repaired: edges read as yards (a reversed pair swapped, `from` clamped to 0), the
--- template's fields filled. Answers nil for an entry that is not a band or has no width.
local function sanitizeBand(b, index)
    if type(b) ~= "table" then return nil end
    local from, to = yard(b.from) or 0, yard(b.to)
    if to and to < from then from, to = to, from end
    if from < 0 then from = 0 end
    if to and to <= from then return nil end
    local out = copy(b)
    bandKeys[out] = bandKeys[b]
    NS.Database.Backfill(out, NS.BAND_TEMPLATE, true)
    out.from, out.to = from, to
    if type(out.label) ~= "string" then out.label = tostring(out.label or "") end
    if type(out.sound) ~= "string" then out.sound = nil end
    out._pos = index
    return out
end

--- Sort order: by `from`, then by `to` (open-ended last), then by input position, so equal edges keep
--- the order the player gave them.
local function byEdge(a, b)
    if a.from ~= b.from then return a.from < b.from end
    local at, bt = a.to or HUGE, b.to or HUGE
    if at ~= bt then return at < bt end
    return a._pos < b._pos
end

--- Chain the sorted bands: each starts where the kept one before it ends (the first at 0), an
--- open-ended band that is not last ends where the next one starts, a band left with no width is
--- dropped, and the last kept band is open-ended.
local function chain(sorted)
    local out = {}
    for i, b in ipairs(sorted) do
        local nextBand = sorted[i + 1]
        if b.to == nil and nextBand then b.to = nextBand.from end
        b.from = out[#out] and out[#out].to or 0
        if b.to == nil or b.to > b.from then out[#out + 1] = b end
    end
    if #out == 0 then out[1] = copy(NS.BAND_TEMPLATE) end
    out[#out].to = nil
    for _, b in ipairs(out) do b._pos = nil end
    return out
end

--- A normalized copy of `bands` (any input; see the file header for the guarantee).
--- @return table
function BandSets.NormalizeBands(bands)
    local sorted = {}
    for i, b in ipairs(type(bands) == "table" and bands or {}) do
        sorted[#sorted + 1] = sanitizeBand(b, i)
    end
    table.sort(sorted, byEdge)
    return chain(sorted)
end

--- Repair one stored set in place: the template filled, matchBy and the unknown band made readable,
--- the bands normalized. The load pass and every writer below call it.
function BandSets.NormalizeSet(set)
    NS.Database.Backfill(set, NS.BANDSET_TEMPLATE, true)
    if set.matchBy ~= "max" and set.matchBy ~= "min" then set.matchBy = "max" end
    if type(set.name) ~= "string" then set.name = tostring(set.name) end
    if type(set.unknown.label) ~= "string" then set.unknown.label = NS.Constants.UNKNOWN_LABEL end
    if type(set.origin) ~= "string" then set.origin = nil end
    set.bands = BandSets.NormalizeBands(set.bands)
    return set
end

--- The rule schema v2 gives band `i` of a normalized set from its yards (ConvertSet), or nil (yards).
--- `ranged` is the index of the outermost band whose far edge is 20 to 45 yd: only that one asks the
--- ranged anchor, because the first band that holds wins and a nearer one would take every true.
local function suggestedRule(bands, i, ranged, friendly)
    local b = bands[i]
    if i == #bands and b.to == nil then return { type = "beyond" } end
    if i == 1 and b.to and b.to <= 5 then return { type = "spell", role = "melee" } end
    if i > 1 and b.from == 5 and b.to == 8 and bands[i + 1] then return { type = "gap" } end
    if i == ranged then return { type = "spell", role = friendly and "friendly" or "ranged" } end
    return nil
end

--- Convert one stored set to rule bands, in place (core/Database.lua's step to v2; the plan's D4):
--- the last, open-ended band is `beyond`; a first band ending at 5 yd or less is `spell(melee)`; a
--- 5 to 8 yd band with a band after it is `gap`; the outermost band whose far edge is 20 to 45 yd is
--- `spell(ranged)`, or `spell(friendly)` when `friendly` (a set used only as a friendly override, or
--- named Healer); any other band stays a yard band. The set is normalized first; no yard moves. A
--- band that already carries a rule table keeps it, so a second run changes nothing.
function BandSets.ConvertSet(set, friendly)
    BandSets.NormalizeSet(set)
    local bands, ranged = set.bands, nil
    for i = 1, #bands do
        local to = bands[i].to
        if to and to >= 20 and to <= 45 then ranged = i end
    end
    for i = 1, #bands do
        if type(bands[i].rule) ~= "table" then bands[i].rule = suggestedRule(bands, i, ranged, friendly) end
    end
    return set
end

-- ---------------------------------------------------------------------------
-- Reading
-- ---------------------------------------------------------------------------

--- The first stored id in `p.bandSetOrder` that names a set, or nil.
local function defaultIdOf(p)
    if not (p and p.bandSetOrder and p.bandSets) then return nil end
    for _, id in ipairs(p.bandSetOrder) do
        if p.bandSets[id] then return id end
    end
    return nil
end

--- The default band set's id: the first in the order.
function BandSets.DefaultId()
    return defaultIdOf(profile())
end

--- The stored set `id` (the live table), or nil.
function BandSets.Get(id)
    local p = profile()
    return p and p.bandSets and p.bandSets[id]
end

--- The set ids in order, as a new array.
function BandSets.List()
    local p, out = profile(), {}
    for i, id in ipairs(p and p.bandSetOrder or {}) do out[i] = id end
    return out
end

--- The band the yards pick for a known bracket, or nil. matchBy "max" picks by the far bound (an
--- open-ended bracket reads as infinitely far) and a band holds (from, to]; "min" picks by the near
--- bound and a band holds [from, to).
local function yardPick(set, minYd, maxYd)
    local byMin = set.matchBy == "min"
    local v
    if byMin then v = minYd or 0 else v = maxYd or HUGE end
    if type(v) ~= "number" then return nil end
    local bands = set.bands
    for i = 1, #bands do
        local to = bands[i].to
        if to == nil or v < to or (not byMin and v == to) then return i end
    end
    return #bands
end

local RULE_TYPES = { spell = true, gap = true, beyond = true }

--- The band's rule when it is one Resolve can read, else nil (a yard band).
local function ruleOf(band)
    local r = band.rule
    if type(r) ~= "table" or not RULE_TYPES[r.type] then return nil end
    if r.type == "spell" and type(r.role) ~= "string" then return nil end
    return r
end

local function hasRule(bands)
    for i = 1, #bands do
        if ruleOf(bands[i]) then return true end
    end
    return false
end

-- One Resolve's reading, reused (Resolve never re-enters): each spell band's answer, NONE for nil.
local NONE = {}
local answers = {}
local answeredBy = {}   -- [i] = the anchor that gave band i's answer (its min range matters)
local cur = { bands = nil, unit = nil, state = nil, minYd = nil, maxYd = nil, gap = nil }
local lastRuled   -- the bands the last Resolve read through their rules, false for yards alone (Explain)

local function answerOf(i, rule)
    local v = answers[i]
    if v == nil then
        local a
        v, a = NS.Range.RoleInRange(rule.role, cur.unit, rule.spells)
        if v == nil then v = NONE end
        answers[i], answeredBy[i] = v, a or false
    end
    if v == NONE then return nil end
    return v
end

--- The dead zone's test, asked once a Resolve.
local function gapHolds()
    if cur.gap == nil then
        local R, unit = NS.Range, cur.unit
        cur.gap = R.RoleInRange("ranged", unit) == false and R.RoleInRange("melee", unit) ~= true
            and R.Near(unit, cur.state, cur.maxYd, cur.minYd) == true
    end
    return cur.gap
end

--- Whether the bracket may still lie in a gap band's yards (its near bound under that band's `to`):
--- the unit may be in the dead zone, so beyond may not call it out of range.
local function inGapYards()
    if cur.state ~= "known" then return false end
    local lo = type(cur.minYd) == "number" and cur.minYd or 0
    local bands = cur.bands
    for i = 1, #bands do
        local r, to = ruleOf(bands[i]), bands[i].to
        if r and r.type == "gap" and type(to) == "number" and lo < to then return true end
    end
    return false
end

--- Whether band `i`'s false means beyond its anchor's reach, not inside its min range: an anchor with
--- no min range, or a bracket whose near bound is at that min or past it. Without a bracket a min-range
--- spell's false (Auto Shot, Throw, Charge at 6 yd) may only mean "too close".
local function outPastReach(i)
    local a = answeredBy[i]
    local min = a and a.minRange
    if type(min) ~= "number" or min <= 0 then return true end
    return cur.state == "known" and type(cur.minYd) == "number" and cur.minYd >= min
end

--- Whether the beyond band holds (see the header): no spell band in range, the farthest spell band's
--- anchor out of range past its reach (a nearer one with no answer, such as a class with no melee
--- spell, does not stop it), no gap holding, and no dead-zone yards in reach.
local function beyondHolds()
    if inGapYards() then return false end
    local bands, last, lastAt = cur.bands, nil, nil
    for i = 1, #bands do
        local r = ruleOf(bands[i])
        if r and r.type == "spell" then
            local v = answerOf(i, r)
            if v == true then return false end
            last, lastAt = v, i
        elseif r and r.type == "gap" and gapHolds() then
            return false
        end
    end
    return last == false and outPastReach(lastAt)
end

--- Whether band `i`'s own rule says the unit is not in it, so its yards may not be taken.
local function contradicts(i)
    local r = ruleOf(cur.bands[i])
    if not r then return false end
    if r.type == "spell" then return answerOf(i, r) == false end
    if r.type == "gap" then
        local R = NS.Range
        return R.RoleInRange("ranged", cur.unit) == true or R.RoleInRange("melee", cur.unit) == true
    end
    return false
end

--- Whether band `i` holds (see A BAND MAY CARRY A RULE in the header); `pick` is the yards' band.
local function holds(i, pick)
    local r = ruleOf(cur.bands[i])
    if r and r.type == "spell" then
        local v = answerOf(i, r)
        if v ~= nil then return v end
    elseif r and r.type == "gap" then
        return gapHolds()
    elseif r then
        return beyondHolds()
    end
    return pick == i
end

--- The beyond band's index when it holds, before any band is walked: every spell out of range is
--- out of range, whatever a yard band's yards say (the owner, 2026-11-19: an Evoker's 25-30 yd friend
--- is not NEAR when Living Flame cannot reach).
local function beyondFirst(bands)
    for i = 1, #bands do
        local r = ruleOf(bands[i])
        if r and r.type == "beyond" then return beyondHolds() and i or nil end
    end
    return nil
end

local function resolveRules(bands, pick, state, minYd, maxYd, unit)
    for i = 1, #bands do answers[i], answeredBy[i] = nil, nil end
    cur.bands, cur.unit, cur.state, cur.minYd, cur.maxYd, cur.gap = bands, unit, state, minYd, maxYd, nil
    local out = beyondFirst(bands) or "unknown"
    for i = 1, out == "unknown" and #bands or 0 do
        if holds(i, pick) then
            out = i
            break
        end
    end
    if out == "unknown" and pick and not contradicts(pick) then out = pick end
    cur.bands, cur.unit = nil, nil
    lastRuled = bands
    return out
end

--- The farthest spell band's index in `bands`, or nil.
local function lastSpellBand(bands)
    for i = #bands, 1, -1 do
        local r = ruleOf(bands[i])
        if r and r.type == "spell" then return i end
    end
    return nil
end

--- What gave the last Resolve its answer `band`: "in" or "out", then the spell band's role and the
--- spell that answered; "gap" for a dead zone; nil for the yards. Read straight after a Resolve
--- (modules/Trace.lua): it reads what that one kept, and asks no spell again.
--- @return string|nil how, string|nil role, number|nil spellID
function BandSets.Explain(band)
    local bands = lastRuled
    local rule = bands and bands[band] and ruleOf(bands[band])
    if not rule then return nil end
    if rule.type == "gap" then return cur.gap and "gap" or nil end
    local i = rule.type == "beyond" and lastSpellBand(bands) or band
    local how = answers[i] == true and "in" or answers[i] == false and "out"
    if not how or (rule.type == "beyond") ~= (how == "out") then return nil end
    return how, ruleOf(bands[i]).role, answeredBy[i] and answeredBy[i].id
end

--- The band a bracket falls in. `state` is NS.Range.Get's: "none" answers nil, "unknown" (or a set
--- with nothing to read) answers "unknown", "known" answers the band's index (yardPick). A set
--- with band rules is read through them for `unit` first (see the header). A set id that does not
--- exist reads the default.
--- @param unit string|nil the unit token the bracket is for; without one every rule is no answer
--- @return number|string|nil
function BandSets.Resolve(setId, state, minYd, maxYd, unit)
    if state == "none" then return nil end
    local set = BandSets.Get(setId) or BandSets.Get(BandSets.DefaultId())
    if not set or #set.bands == 0 then return "unknown" end
    local pick = state == "known" and yardPick(set, minYd, maxYd) or nil
    if not hasRule(set.bands) then
        lastRuled = false
        return pick or "unknown"
    end
    return resolveRules(set.bands, pick, state, minYd, maxYd, unit)
end

--- The set container `container` (id `id`) uses for `unit`: its friendly override when one applies and
--- the client says the unit is friendly; else its own set. Both are this character's
--- (modules/BandSetChoice.lua: the character's pick, its class default, the profile's field, the
--- default set). Without `id`, or without a character store, the profile's fields alone, as before.
function BandSets.ForUnit(container, unit, id)
    local Choice = NS.BandSetChoice
    if id == nil or not (Choice and Choice.HasStore()) then
        local p = profile()
        local sets = p and p.bandSets or {}
        local friendly = container.bandSetFriendly
        if friendly ~= nil and sets[friendly] and NS.Compat.IsFriend(unit) == true then return friendly end
        if container.bandSet ~= nil and sets[container.bandSet] then return container.bandSet end
        return BandSets.DefaultId()
    end
    local friendly = Choice.Friendly(id, container)
    if friendly ~= nil and NS.Compat.IsFriend(unit) == true then return friendly end
    return Choice.Hostile(id, container)
end

-- ---------------------------------------------------------------------------
-- Writing (the registry's one runtime writer)
-- ---------------------------------------------------------------------------

--- Mint the next id and store `set` under it, after `afterId` in the order when given, else last.
local function insert(p, set, afterId)
    local id = p.nextBandSetId or 1
    p.nextBandSetId = id + 1
    p.bandSets[id] = set
    local pos = #p.bandSetOrder + 1
    for i, other in ipairs(p.bandSetOrder) do
        if other == afterId then pos = i + 1 end
    end
    table.insert(p.bandSetOrder, pos, id)
    return id
end

--- A trimmed non-empty name, or nil.
local function cleanName(name)
    if type(name) ~= "string" then return nil end
    name = name:match("^%s*(.-)%s*$")
    if name == "" then return nil end
    return name
end

--- A name no other set uses: `base`, else `base 2`, `base 3`, ... Names that differ only in case are
--- taken, because `/rm bands <name>` matches without case (as NS.CM.UniqueName for containers).
--- `exceptId`'s own name is free (a rename to itself).
function BandSets.UniqueName(base, exceptId)
    base = cleanName(base) or L["New band set"]
    local taken, p = {}, profile()
    for id, set in pairs(p and p.bandSets or {}) do
        if id ~= exceptId and type(set.name) == "string" then taken[set.name:lower()] = true end
    end
    if not taken[base:lower()] then return base end
    local n = 2
    while taken[("%s %d"):format(base, n):lower()] do n = n + 1 end
    return ("%s %d"):format(base, n)
end

--- Whether `key` names a shipped preset on this client: one of CLASS_KEYS or ORDER that holds bands
--- (a class WoW Forever lacks has a nil key there; the module's own fields are never a preset).
local function isPresetKey(key)
    local P = NS.BandSetPresets
    if type(key) ~= "string" or type(P[key]) ~= "table" or type(P[key].bands) ~= "table" then return false end
    for _, list in ipairs({ P.CLASS_KEYS, P.ORDER }) do
        for _, k in ipairs(list) do
            if k == key then return true end
        end
    end
    return false
end

--- A new set from a preset key, a bands array, or nothing (Melee / Ranged). Nil for an unknown key.
--- A set made from a preset carries its key as `origin`.
local function build(name, arg)
    local set = copy(NS.BANDSET_TEMPLATE)
    local key = arg == nil and "melee_ranged" or arg
    local preset = isPresetKey(key) and NS.BandSetPresets[key] or nil
    if type(arg) == "table" then
        set.bands = copy(arg)
    elseif preset then
        set.bands, set.matchBy, set.origin = copy(preset.bands), preset.matchBy, key
    else
        return nil
    end
    set.name = cleanName(name) or (type(arg) ~= "table" and preset.name) or L["New band set"]
    return BandSets.NormalizeSet(set)
end

--- Create a set. Answers its id, or nil for an unknown preset key or before the db exists.
function BandSets.Create(name, bandsOrPresetKey)
    local p = profile()
    if not (p and p.bandSets) then return nil end
    local set = build(name, bandsOrPresetKey)
    if not set then return nil end
    set.name = BandSets.UniqueName(set.name)
    local id = insert(p, set)
    announce()
    return id
end

-- THE LOG'S LINES. A writer the player reaches with no settings path behind it says what it did, or
-- that it refused, in one line. Rename and SetField say nothing: the settings seam's [Set] line names
-- the write. Create says nothing: whoever asked for the set does. A bulk act passes `quiet` and has a
-- line of its own.

--- `value` of band field `field` in words: a color as #RRGGBB, a rule by its type, role and spells.
local function valueText(field, value)
    if field == "rule" then
        if type(value) ~= "table" then return "yards" end
        local spells = type(value.spells) == "table" and (" (%s)"):format(table.concat(value.spells, ", ")) or ""
        return tostring(value.type) .. (value.role and " " .. tostring(value.role) or "") .. spells
    end
    if type(value) == "table" then
        local function byte(v) return math.floor((tonumber(v) or 0) * 255 + 0.5) end
        return ("#%02X%02X%02X"):format(byte(value.r), byte(value.g), byte(value.b))
    end
    if value == nil then return "none" end
    return value
end

--- Say what a write of `field` on band `index` of set `id` came to; answers `ok`. A color is written
--- again and again while its picker is dragged, so its line waits for the last one.
local function told(ok, id, index, field, value)
    if not NS.State.debug then return ok end
    local set = BandSets.Get(id)
    local how = ok and "" or " refused"
    if not set then
        NS.Debug("BandSets", "set %s: no such set", id)
    elseif type(value) == "table" and field ~= "rule" then
        NS.Trace.Settled(("%s|%s|%s"):format(id, index, field), "BandSets", "set %s '%s': band %s %s = %s%s",
            id, set.name, index, field, valueText(field, value), how)
    else
        NS.Debug("BandSets", "set %s '%s': band %s %s = %s%s", id, set.name, index, field,
            valueText(field, value), how)
    end
    return ok
end

--- Duplicate set `id` (deep-copied) right after it, named "<name> copy" (made unique). Answers the
--- new id, or nil.
function BandSets.Duplicate(id, quiet)
    local p = profile()
    local src = p and p.bandSets and p.bandSets[id]
    if not src then
        if not quiet then NS.Debug("BandSets", "duplicate %s refused: no such set", id) end
        return nil
    end
    local set = BandSets.NormalizeSet(copy(src))
    set.name = BandSets.UniqueName(L["%s copy"]:format(src.name))
    local newId = insert(p, set, id)
    announce()
    if not quiet then NS.Debug("BandSets", "duplicated %s -> %s", id, newId) end
    return newId
end

--- Rename set `id` (trimmed, made unique against the others). Refuses a blank name or an unknown id.
function BandSets.Rename(id, name)
    local set = BandSets.Get(id)
    name = cleanName(name)
    if not (set and name) then return false end
    set.name = BandSets.UniqueName(name, id)
    announce()
    return true
end

--- Put LSM sound key `sound` on band `bandIndex` of set `id` (nil clears it). Refuses an unknown set,
--- a band the set does not have and a sound that is neither a string nor nil. `quiet` writes no line
--- (a preset's own sound, modules/Presets.lua).
function BandSets.SetBandSound(id, bandIndex, sound, quiet)
    local set = BandSets.Get(id)
    local band = set and set.bands[bandIndex]
    if not band or (sound ~= nil and type(sound) ~= "string") then
        return told(false, id, bandIndex, "sound", sound)
    end
    band.sound = sound
    announce()
    return quiet or told(true, id, bandIndex, "sound", sound)
end

--- The set fields SetField writes, and the check each value passes. The name is Rename's.
local SET_FIELDS = {
    matchBy = function(v) return v == "max" or v == "min" end,
    ["unknown.label"] = function(v) return type(v) == "string" end,
    ["unknown.color"] = function(v) return type(v) == "table" end,
}

--- Store one field of set `id` (the settings pages' and `/rm set bandSet.<field>`'s writer).
--- Refuses an unknown set, a field not in SET_FIELDS and a value its check rejects.
function BandSets.SetField(id, field, value)
    local set = BandSets.Get(id)
    local check = SET_FIELDS[field]
    if not (set and check and check(value)) then return false end
    if field == "matchBy" then
        set.matchBy = value
    else
        set.unknown[field:match("^unknown%.(.+)$")] = copy(value)
    end
    announce()
    return true
end

--- The band fields SetBand writes besides `to`, and the type each holds.
local BAND_FIELDS = { label = "string", frameColor = "table", textColor = "table", indicatorColor = "table" }

--- Whether `to` is a usable far edge for band `i` of `bands`: past the band's own start and short of
--- the next band's far edge, so no band is left without width. The last band is always open-ended.
local function edgeFits(bands, i, to)
    local b, nextBand = bands[i], bands[i + 1]
    if not (nextBand and yard(to)) or to <= b.from then return false end
    return nextBand.to == nil or to < nextBand.to
end

--- Store one field of band `bandIndex` of set `id`: its far edge `to` (the next band starts there),
--- its label, or one of its three colors. Refuses an unknown set or band, an unknown field, a value of
--- the wrong type and an edge that would leave a band without width.
function BandSets.SetBand(id, bandIndex, field, value)
    local set = BandSets.Get(id)
    local band = set and set.bands[bandIndex]
    if band and field == "to" and edgeFits(set.bands, bandIndex, value) then
        band.to = value
        BandSets.NormalizeSet(set)
    elseif band and BAND_FIELDS[field] and type(value) == BAND_FIELDS[field] then
        band[field] = copy(value)
    else
        return told(false, id, bandIndex, field, value)
    end
    announce()
    return told(true, id, bandIndex, field, value)
end

--- The roles a spell rule names (defaults/SpellSeeds.lua's anchor lists): the three, and the tier
--- roles (core/Constants.lua TIER_ROLES, RangeMaster#20).
local ROLES = { melee = true, ranged = true, friendly = true }
for _, role in ipairs(NS.Constants.TIER_ROLES) do ROLES[role] = true end

--- A spell override list SetBandRule takes: nil, or a non-empty array of whole spell IDs from 1.
local function spellList(v)
    if v == nil then return true end
    if type(v) ~= "table" or #v == 0 then return false end
    for _, id in ipairs(v) do
        if type(id) ~= "number" or id < 1 or id % 1 ~= 0 then return false end
    end
    return true
end

--- Whether `rule` is one SetBandRule stores: nil (a yard band), gap, beyond, or spell(role, spells?).
local function ruleFits(rule)
    if rule == nil then return true end
    if type(rule) ~= "table" or not RULE_TYPES[rule.type] then return false end
    if rule.type ~= "spell" then return true end
    return ROLES[rule.role] == true and spellList(rule.spells)
end

--- Store band `bandIndex`'s rule in set `id` (the Band sets page's Defined by, role and spell
--- override): nil makes it a yard band, `{ type = "gap" }` a dead zone, `{ type = "beyond" }` the band
--- past the last spell band, `{ type = "spell", role, spells? }` a spell band. The stored rule is a
--- fresh copy holding only those fields, so a band's own `spells` list is never the caller's table
--- (modules/Range.lua caches a band's list by table until the next rebuild). The yards never move.
--- Refuses an unknown set or band and a rule ruleFits rejects.
function BandSets.SetBandRule(id, bandIndex, rule)
    local set = BandSets.Get(id)
    local band = set and set.bands[bandIndex]
    if not (band and ruleFits(rule)) then return told(false, id, bandIndex, "rule", rule) end
    if rule == nil then
        band.rule = nil
    elseif rule.type == "spell" then
        band.rule = { type = "spell", role = rule.role, spells = rule.spells and copy(rule.spells) or nil }
    else
        band.rule = { type = rule.type }
    end
    announce()
    return told(true, id, bandIndex, "rule", rule)
end

--- How wide a band AddBand splits off the open-ended last one, in yards.
local NEW_BAND_WIDTH = 5

--- Add a band to set `id`, split off the front of its open-ended last band, colored by its place on
--- the ramp. Answers the new band's index, or nil.
function BandSets.AddBand(id)
    local set = BandSets.Get(id)
    if not set then
        NS.Debug("BandSets", "add a band to %s refused: no such set", id)
        return nil
    end
    local bands = set.bands
    local last = bands[#bands]
    local band = copy(NS.BAND_TEMPLATE)
    local ramp = NS.Constants.BAND_RAMP
    local hex = ramp[math.min(#bands, #ramp)]
    band.from, band.to = last.from, last.from + NEW_BAND_WIDTH
    band.frameColor = NS.Constants.HexColor(hex)
    band.textColor, band.indicatorColor = copy(band.frameColor), copy(band.frameColor)
    last.from = band.to
    table.insert(bands, #bands, band)
    BandSets.NormalizeSet(set)
    announce()
    local index = #set.bands - 1
    NS.Debug("BandSets", "set %s '%s': band %s added", id, set.name, index)
    return index
end

--- Remove band `bandIndex` of set `id`; the band after it starts where the removed one did. Refuses
--- the last band left.
function BandSets.RemoveBand(id, bandIndex)
    local set = BandSets.Get(id)
    if not (set and set.bands[bandIndex]) or #set.bands <= 1 then
        NS.Debug("BandSets", "set %s: remove band %s refused: %s", id, bandIndex,
            not (set and set.bands[bandIndex]) and "no such band" or "the last band")
        return false
    end
    table.remove(set.bands, bandIndex)
    BandSets.NormalizeSet(set)
    announce()
    NS.Debug("BandSets", "set %s '%s': band %s removed", id, set.name, bandIndex)
    return true
end

--- Point every container reference to `id` at `target`. The friendly override follows only a set the
--- caller named; otherwise it falls away, and the container uses its own set for every reaction.
--- Through the container registry's one writer, NS.CM.SetField (architecture-§5), whose type check
--- passes: `id` is already gone and `target` is a survivor. Its apply request coalesces. Answers how
--- many containers it touched.
local function reassign(id, target, named)
    local CM, n = NS.CM, 0
    for _, cid in ipairs(CM.List()) do
        local c = CM.Get(cid)
        if type(c) == "table" then
            if c.bandSet == id or c.bandSetFriendly == id then n = n + 1 end
            if c.bandSet == id then CM.SetField(cid, "bandSet", target) end
            if c.bandSetFriendly == id then CM.SetField(cid, "bandSetFriendly", named and target or nil) end
        end
    end
    return n
end

--- Take set `id` out of profile `p`: the set and its place in the order.
local function drop(p, id)
    p.bandSets[id] = nil
    for i = #p.bandSetOrder, 1, -1 do
        if p.bandSetOrder[i] == id then table.remove(p.bandSetOrder, i) end
    end
end

--- Delete set `id`; the containers on it move to `reassignTo` when that names another set, else to
--- the default. Refuses an unknown id and the last set.
function BandSets.Delete(id, reassignTo)
    local p = profile()
    local set = p and p.bandSets and p.bandSets[id]
    if not set or #p.bandSetOrder <= 1 then
        NS.Debug("BandSets", "delete %s refused: %s", id, set and "the last set" or "no such set")
        return false
    end
    drop(p, id)
    local named = reassignTo ~= nil and reassignTo ~= id and p.bandSets[reassignTo] ~= nil
    local target = named and reassignTo or defaultIdOf(p)
    local moved = reassign(id, target, named)
    -- Every character's pick on it (modules/BandSetChoice.lua) moves with the named set, else clears;
    -- every character's assignment on it moves where the containers went (R4-RM-01).
    if NS.BandSetChoice then NS.BandSetChoice.Forget(id, named and reassignTo or nil, target) end
    announce()
    NS.Debug("BandSets", "deleted %s '%s': %s container(s) moved to set %s", id, set.name, moved, target)
    return true
end

--- The seed routine (the load pass calls it on a profile with no band set): the creating
--- character's own set alone, its class or spec default (DefaultFor: the spec's override, else the
--- class's own preset, RangeMaster#20). Every other set joins the profile only when something
--- assigns or picks it (R4-RM-02; the owner, round 4: "Only bandsets that have been assigned to a
--- character should show up in 'Your band sets'"): another character's first load
--- (modules/BandSetChoice.lua), the Ka0s container preset's class set, or the player's New, Duplicate
--- or Use this preset. No other set is ever made for the player (R5-RM-04: a container preset no longer
--- makes the Healer set).
--- A profile that has sets is never seeded, so an existing one keeps all it has (the owner: "New
--- profiles only"). Announces nothing: no reader is up yet.
--- @return number  how many sets were seeded
function BandSets.Seed(p)
    if defaultIdOf(p) then return 0 end
    local key = NS.BandSetPresets.DefaultFor(NS.Compat.PlayerClass(), NS.Compat.PlayerSpecID())
    insert(p, build(nil, key))
    return 1
end

--- Make stored set `id` a fresh copy of preset `key` in place: same id, so every reference to it
--- stays. The seed a deferred spec left (R4-REV): Seed cannot wait for the spec, so a Devourer's new
--- profile is seeded with the Demon Hunter set, and modules/BandSetChoice.lua turns that seed, while
--- it is still unmodified and no other character's, into the Caster 40 the Devourer is assigned.
--- Refuses an unknown id or key.
function BandSets.ReplaceWithPreset(id, key)
    local p, set = profile(), build(nil, key)
    if not (set and p and p.bandSets and p.bandSets[id]) then return false end
    set.name = BandSets.UniqueName(set.name, id)
    p.bandSets[id] = set
    announce()
    return true
end

-- ---------------------------------------------------------------------------
-- Origins: a set's preset, how it differs, Restore and Copy bands from (RangeMaster#21)
-- ---------------------------------------------------------------------------

--- Every shipped preset on this client, each once: the class presets (CLASS_KEYS, in class order),
--- then the generic ones (ORDER) that are not a class's own. The Hunter preset is in both lists, and
--- it is the class's, so it is listed under the classes.
--- @return table { classes = { key, ... }, general = { key, ... } }
function BandSets.PresetKeys()
    local P = NS.BandSetPresets
    local out, listed = { classes = {}, general = {} }, {}
    local function add(list, key)
        if isPresetKey(key) and not listed[key] then
            list[#list + 1], listed[key] = key, true
        end
    end
    for _, key in ipairs(P.CLASS_KEYS) do add(out.classes, key) end
    for _, key in ipairs(P.ORDER) do add(out.general, key) end
    return out
end

--- A fresh, normalized copy of preset `key` as a set (its name, matchBy, unknown band and bands,
--- `origin` the key), stored nowhere: what the Band sets page shows while a preset is viewed
--- read-only. Nil for a key that is no preset on this client.
--- @return table|nil
function BandSets.PresetSet(key)
    if not isPresetKey(key) then return nil end
    return build(nil, key)
end

--- How close two stored numbers must be to read as the same (a color picker's floats).
local EPSILON = 0.002

--- Deep equality, numbers within EPSILON.
local function same(a, b)
    if type(a) == "number" and type(b) == "number" then return math.abs(a - b) <= EPSILON end
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do
        if not same(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

--- Two colors, a missing alpha reading 1.
local function sameColor(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return same(a, b) end
    for _, k in ipairs({ "r", "g", "b", "a" }) do
        local x, y = a[k], b[k]
        if k == "a" then x, y = x == nil and 1 or x, y == nil and 1 or y end
        if not same(x, y) then return false end
    end
    return true
end

--- The band fields Diff compares, in the order it lists them, each with its test. Not `from` (it is
--- the band before's `to`) and not `sound` (the player's layer; see the header).
local BAND_DIFF = {
    { "to", same }, { "label", same }, { "rule", same },
    { "frameColor", sameColor }, { "textColor", sameColor }, { "indicatorColor", sameColor },
}

local function entry(out, band, field, mine, preset)
    out[#out + 1] = { band = band, field = field, mine = copy(mine), preset = copy(preset) }
end

--- A fresh, normalized copy of set `set`'s origin preset, or nil (no origin, or none on this client).
local function originOf(set)
    if not (set and isPresetKey(set.origin)) then return nil end
    return build(nil, set.origin)
end

--- Set `id`'s differences from its origin preset: the set's own fields (matchBy, unknown.label,
--- unknown.color, `band` nil), one `bands` entry when the band counts differ, then each band both
--- have, field by field. Nil when the set has no origin or this client has no such preset; an empty
--- list when the two match.
--- @return table|nil { { band = i|nil, field, mine, preset }, ... }
function BandSets.Diff(id)
    local set = BandSets.Get(id)
    local ref = originOf(set)
    if not ref then return nil end
    local out = {}
    if set.matchBy ~= ref.matchBy then entry(out, nil, "matchBy", set.matchBy, ref.matchBy) end
    local unknown = type(set.unknown) == "table" and set.unknown or {}
    if unknown.label ~= ref.unknown.label then entry(out, nil, "unknown.label", unknown.label, ref.unknown.label) end
    if not sameColor(unknown.color, ref.unknown.color) then
        entry(out, nil, "unknown.color", unknown.color, ref.unknown.color)
    end
    local mine, theirs = set.bands, ref.bands
    if #mine ~= #theirs then entry(out, nil, "bands", #mine, #theirs) end
    for i = 1, math.min(#mine, #theirs) do
        for _, f in ipairs(BAND_DIFF) do
            local field, eq = f[1], f[2]
            if not eq(mine[i][field], theirs[i][field]) then entry(out, i, field, mine[i][field], theirs[i][field]) end
        end
    end
    return out
end

--- Whether set `id` differs from its origin preset (Diff has an entry). False with no origin.
function BandSets.IsModified(id)
    local diff = BandSets.Diff(id)
    return diff ~= nil and #diff > 0
end

--- Give each of `bands` the sound of the band at its index in `old`, where there is one.
local function soundsByIndex(bands, old)
    for i, b in ipairs(bands) do
        b.sound = old[i] and old[i].sound or nil
    end
end

--- Put set `id` back to its origin preset: its bands, matchBy and unknown band replaced by a fresh
--- copy; its name, id, origin and the containers on it stay. With `keepSounds` each band keeps the
--- sound of its index where that band exists (every band, when the counts match); without, the
--- preset's bands carry none. Refuses an unknown set and one with no origin on this client.
function BandSets.RestorePreset(id, keepSounds)
    local set = BandSets.Get(id)
    local ref = originOf(set)
    if not ref then return false end
    local old = set.bands
    set.bands, set.matchBy, set.unknown = ref.bands, ref.matchBy, ref.unknown
    if keepSounds then soundsByIndex(set.bands, old) end
    BandSets.NormalizeSet(set)
    announce()
    return true
end

--- CopyFrom's source: a fresh copy of a preset (`{ preset = key }`) or the stored set, and the origin
--- the target takes from it. Nil for an unknown source and for the target itself.
local function copySource(id, source)
    if type(source) == "table" then
        if not isPresetKey(source.preset) then return nil end
        return build(nil, source.preset), source.preset
    end
    if source == id then return nil end
    local src = BandSets.Get(source)
    if not src then return nil end
    return src, src.origin
end

--- Copy bands into set `id` from `source`, a set id or `{ preset = key }`. Its bands are replaced by
--- a copy of the source's; with `opts.sounds` they bring the source's sounds (a preset has none),
--- otherwise each keeps the sound its index had. With `opts.general` matchBy and the unknown band
--- come too. The name, id and containers stay; `origin` becomes the preset, or the source set's own
--- origin (none when it has none). Refuses an unknown target or source and copying a set into itself.
function BandSets.CopyFrom(id, source, opts)
    local set = BandSets.Get(id)
    if not set then return false end
    local src, origin = copySource(id, source)
    if not src then return false end
    opts = type(opts) == "table" and opts or {}
    local old = set.bands
    set.bands = copy(src.bands)
    if not opts.sounds then soundsByIndex(set.bands, old) end
    if opts.general then set.matchBy, set.unknown = src.matchBy, copy(src.unknown) end
    set.origin = origin
    BandSets.NormalizeSet(set)
    announce()
    return true
end

-- ---------------------------------------------------------------------------
-- Snapshot (a preset's one-level Undo, modules/Presets.lua through NS.CM.Snapshot)
-- ---------------------------------------------------------------------------

local SNAPSHOT_FIELDS = { "bandSets", "bandSetOrder", "nextBandSetId" }

--- A deep copy of the band-set registry, in the shape RestoreSnapshot takes. Nil with no profile.
function BandSets.Snapshot()
    local p = profile()
    if type(p) ~= "table" then return nil end
    local snap = {}
    for _, field in ipairs(SNAPSHOT_FIELDS) do snap[field] = copy(p[field]) end
    return snap
end

--- Put snapshot `snap` back: the sets and their order replaced by copies, ids kept (a container
--- names its set by id), every set normalized. The id counter is never rewound (the higher of its own
--- and the snapshot's), so an id is never reused. Refuses a snapshot with no set in it, because the
--- registry is never left empty.
function BandSets.RestoreSnapshot(snap)
    local p = profile()
    if type(p) ~= "table" or type(snap) ~= "table" or not defaultIdOf(snap) then return false end
    local counter = math.max(tonumber(p.nextBandSetId) or 1, tonumber(snap.nextBandSetId) or 1)
    for _, field in ipairs(SNAPSHOT_FIELDS) do p[field] = copy(snap[field]) end
    p.nextBandSetId = counter
    for _, set in pairs(p.bandSets) do BandSets.NormalizeSet(set) end
    announce()
    return true
end
