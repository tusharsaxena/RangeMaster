local _, NS = ...
-- modules/Range.lua — the range engine (design spec 5.1): one question, "how far is this unit",
-- answered as an honest bracket or as unknown, never as a guess.
--
--   NS.Range.Get(unit)                 -> state, minYd, maxYd
--       state "none"     the unit does not exist (minYd, maxYd nil)
--             "unknown"  it exists and nothing could bound it: no checker answered, the estimator
--                        raised, or an answer was a secret value (minYd, maxYd nil)
--             "known"    minYd is a number (0 at the closest rung), maxYd a number or nil for
--                        open-ended ("40+")
--   NS.Range.Why(unit)                 -> why the last read has no bracket, in words (debug, report)
--   NS.Range.InSpellRange(id, unit)    -> true | false | nil (nil: not known, no unit, no answer)
--   NS.Range.ChipAsks(id)              -> boolean: whether the live engine would ask the client about
--                                         chip `id` at all (the client names it and the character knows
--                                         it); the preview sources answer no chip it says no to
--   NS.Range.Anchor(role)              -> { id, name, minRange, maxRange } | nil: the anchor spell a
--                                         band rule of `role` ("melee", "ranged", "friendly", or a
--                                         tier role "tier<N>", core/Constants.lua TIER_ROLES) asks
--                                         first right now, of the candidates the last rebuild
--                                         resolved (see THE ANCHORS below)
--   NS.Range.SpellsText()              -> the spells each role asks, in words (the log, the report)
--   NS.Range.AnchorFor(role, spells?)  -> the anchor a band rule asks: its own `spells` list's, or
--                                         the role's (Anchor); what the Band sets page names
--   NS.Range.RoleInRange(role, unit, spells?) -> true | false | nil, anchor: the first candidate's
--                                         answer that can vouch for `unit` (a band's own `spells`
--                                         list in place of the class's), and the anchor that gave it,
--                                         through the per-tick memo the chips share (THE RULES below)
--   NS.Range.Near(unit, state, maxYd, minYd) -> boolean: a check shorter than the ranged anchor's reach
--                                         puts `unit` inside that anchor's min range (a dead zone)
--   NS.Range.BeginTick()               clear the per-tick memo
--   NS.Range.SetPerfParent(key|false)  the bucket the reads that follow run inside (performance-§3):
--                                      modules/Ticker.lua names "ticker.tick" for its tick, false after
--   NS.Range.Rebuild()                 rebuild the ladder, the known-spell cache and the anchors,
--                                      0.5 s after the last call (SPELLS_CHANGED comes in bursts);
--                                      while stood down it arms nothing and the rebuild is owed
--   NS.Range.RunOwedRebuild()          the stand-up's step (modules/Ticker.lua): an owed rebuild, now
--   NS.Range.SetSource(src|nil)        the preview modes' fake range (modules/Preview.lua is its one
--                                      caller): while set, every read answers src.Get(unit) and
--                                      src.InSpell(spellID, unit) instead of the client, and a band
--                                      rule src.InRole(role, unit, anchor) (nil: no answer)
--   NS.Range.HasSource()               whether a fake range is set
--
-- THE ESTIMATOR is LibRangeCheck-3.0's GetRange(unit, true, nil, 0), called inside pcall with both
-- answers passed through NS.Compat.IsSecret before anything compares them. The 0 is maxCacheAge: the
-- library otherwise keeps an answer 0.1 s, keyed by the unit TOKEN whenever the GUID is a secret, so a
-- target swap or a recycled nameplateN inside that window would read back the previous unit's bracket,
-- and a 20 Hz ticker would see fresh data only every other tick. This file's memo is the only cache. It already restricts a friendly
-- unit in combat to its spell-only checker lists. On WoW Forever, when it answers nothing for a
-- unit that exists, the Compat ladder is walked instead (NS.Compat.RangeLadder: items at the three
-- reliable yards, the two interact distances, known seed spells); in combat on a unit the player
-- cannot attack that walk asks the spell rungs only, because the client refuses item and interact
-- checks there.
--
-- A SPELL is trusted only while it is known AND usable (research lesson 9): a spell unusable in the
-- current form or stance can report "in range" from anywhere. Knowing is cached until the next
-- Rebuild; usability is asked on every check, because a shapeshift fires no SPELLS_CHANGED.
--
-- THE MEMO is keyed by unit token (nameplateN included), never by GUID: a GUID can be a secret on
-- 12.x and a secret is not a legal table key. N containers on one unit cost one query per tick.
-- Each token's entry is one reused table, so a tick allocates nothing once every token is seen.
--
-- THE ANCHORS (dynamic-bands plan D2). A band rule names a ROLE; the class's ordered anchor lists
-- (defaults/SpellSeeds.lua) name the spells. The roles are melee, ranged, friendly and the tier roles
-- (RangeMaster#20: `tier10` is the class's 10 yd spells, the Forever paladin's Judgment), which
-- resolve and answer exactly as ranged does. A spec with a list of its own for a role is asked that one
-- (RangeMaster#25: a Devourer's 25 yd Consume, not the class's 30 yd Throw Glaive). Each rebuild takes,
-- per role, every seed the player
-- knows once NS.Compat.CurrentSpellID has resolved it to the learned rank and a known override (a
-- Forever seed is rank 1, and the rank-1 ID may not read as known once a higher rank is learned),
-- with the name and the min and max range the client reports for that ID, a secret read as none.
-- These are the role's candidates: a ranged or friendly list longest reported reach first (the
-- client reports the talented range, so Shadow Reach's 36 yd Mind Blast goes before a 30 yd Smite),
-- seed order among equals; a melee list in seed order, without a seed reported past MELEE_REACH_YD
-- (Improved Disrupt's 10 yd). A read asks the candidates in order and takes the first answer: an
-- unusable one (Charge in combat) passes to the next. The cross-validation round, 2026-11-19.
-- A role the class has no list for, or none of whose seeds is known, is unresolved (nil), and its
-- band falls back to its yards. A druid's melee list is keyed by form: every form's anchor is
-- resolved at rebuild and the one in use is picked on each read from the current form, so a shift
-- never asks the old form's strike while the debounce runs. A rebuild sends ANCHORS_CHANGED only
-- when an anchor, its reported range or the form's pick moved.
--
-- THE RULES (dynamic-bands plan D3). A spell answer, a chip's or a band rule's anchor's, is asked of
-- the client once per spell per unit per tick: the spell memo, keyed by unit token then spell ID,
-- holds it until BeginTick. modules/BandSets.lua's Resolve asks RoleInRange per rule band and Near
-- for a dead-zone band. A nil (no anchor, not usable, not applicable, a secret) is never read as
-- false. A melee true is voided (nil), for every class, when the bracket's near bound is
-- MELEE_REACH_YD or more, when a ranged anchor with a min range says true (the unit is past that
-- min), or when the anchor or its live override (Aspect of the Eagle, Ascendance) reaches past
-- MELEE_REACH_YD: a melee spell can answer true from anywhere (docs/midnight-quirks.md; a Forever
-- hunter's Raptor Strike read MELEE at 45-100 yd, the owner, 2026-11-19). A band's own `spells`
-- list is resolved as a role's list is, once per list until the next rebuild. A preview's fake
-- source asks only the anchor it names (Range.AnchorFor).
--
-- THE FAKE SOURCE. Test mode and Sim mode draw through the real render path (design spec 5.5): the
-- ticker, the memo, RANGE_UPDATED and the renderer are the live ones, and only the answer comes from
-- a table the preview owns. It answers for any token, so a container with no unit draws too. Setting
-- or clearing it starts a new tick, so no memo entry from the other source is read back.

NS.Range = NS.Range or {}
local Range = NS.Range
local Compat = NS.Compat

-- The perf probe, a load-time upvalue (performance-§2).
local Perf = NS.Perf

-- Resolved once at file load (library-stack-§4): the TOC's lib block loads it long before this file.
-- Absent (a partial install, the degraded harness), every existing unit reads unknown.
local LRC = LibStub and LibStub("LibRangeCheck-3.0", true)

local REBUILD_DELAY = 0.5

local tickId = 0
local memo = {}            -- [unit] = { tick, state, minYd, maxYd }
local ladder               -- NS.Compat.RangeLadder(), built on the first Forever walk; Rebuild drops it
local rebuilds = 0         -- how many rebuilds ran (a suite seam's count)
local known = {}           -- [spellID] = boolean, wiped on Rebuild
local rebuildTimer
local rebuildOwed = false  -- a rebuild asked for or canceled while stood down: the stand-up runs it
local perfParent = false   -- the observed parent handed to Perf.Note("range.get")
local source               -- the preview's fake range, or nil (live)
local anchors = {}         -- [role] = anchor, or { forms = { [formKey] = anchor } }; nil unresolved
local anchorsResolved = false
local anchorSig = ""       -- the last resolve's signature: a rebuild announces only a move
local spellTick = {}       -- [unit] = { [spellID] = tickId }: the spell memo's freshness
local spellAns = {}        -- [unit] = { [spellID] = answer | NO_ANSWER }: the spell memo's answers
local NO_ANSWER = {}       -- a memoized nil (a nil cannot sit in a table)
local overrides = setmetatable({}, { __mode = "k" })   -- [a band's spells list] = anchor | false

-- A melee anchor reaching past this is no melee spell: a talented Disrupt (10 or 25 yd), or a buff's
-- override (Aspect of the Eagle's 40 yd Raptor Strike, Ascendance's 30 yd Windstrike). A melee true is
-- also voided, for every class, at a bracket near bound this far or past it (THE RULES above): a
-- Forever hunter's Raptor Strike answered true from 45-100 yd (the owner, 2026-11-19).
local MELEE_REACH_YD = 8
-- The interact distance a dead zone's "near" may be confirmed by: 3, the duel distance (10 yd).
local NEAR_INTERACT = 3

-- ---------------------------------------------------------------------------
-- The Forever ladder walk
-- ---------------------------------------------------------------------------

local CHECK = {
    item     = function(e, unit) return Compat.ItemInRange(e.id, unit) end,
    interact = function(e, unit) return Compat.InteractInRange(e.id, unit) end,
    -- An unusable spell rung answers nothing: its "in range" is not evidence (research lesson 9).
    spell    = function(e, unit)
        if not Compat.IsSpellUsable(e.id) then return nil end
        return Compat.SpellInRange(e.id, unit)
    end,
}

local function currentLadder()
    if not ladder then ladder = Compat.RangeLadder() end
    return ladder
end

--- Item and interact checks are refused on a unit the player cannot attack while in combat; a
--- secret or missing "can attack" answer is read as cannot, the side that never asks a blocked
--- check.
local function spellsOnly(unit)
    return InCombatLockdown() and Compat.CanAttack(unit) ~= true
end

--- Walk the sorted ladder from its shortest rung. The first rung answering "in range" is the max;
--- every rung of a shorter yard that answered "out" raises the min. A yard with no answer bounds
--- nothing. Answers minYd, maxYd (maxYd nil past the last answering rung), or nil when no rung
--- answered at all.
local function walkLadder(unit)
    local restricted = spellsOnly(unit)
    local lo, curYd, curOut, answered = 0, nil, false, false
    for _, e in ipairs(currentLadder()) do
        if not restricted or e.kind == "spell" then
            if e.yd ~= curYd then
                if curOut then lo = curYd end
                curYd, curOut = e.yd, false
            end
            local r = CHECK[e.kind](e, unit)
            if r == true then return lo, e.yd end
            if r == false then curOut, answered = true, true end
        end
    end
    if not answered then return nil end
    if curOut then lo = curYd end
    return lo, nil
end

-- ---------------------------------------------------------------------------
-- The query
-- ---------------------------------------------------------------------------

--- LibRangeCheck's answer, guarded: minYd, maxYd, or nil, nil for none; false for "unusable"
--- (raised or secret), which no fallback may paper over, then which of the two (Range.Why).
local function estimator(unit)
    if not LRC then return nil, nil end
    local ok, lo, hi = pcall(LRC.GetRange, LRC, unit, true, nil, 0)
    if not ok then return false, "the range library raised an error" end
    if Compat.IsSecret(lo) or Compat.IsSecret(hi) then return false, "the client gave no range (secret)" end
    return lo, hi
end

local function bracket(lo, hi)
    if type(lo) ~= "number" and type(hi) ~= "number" then
        return "unknown", nil, nil, "the client gave no range"
    end
    return "known", type(lo) == "number" and lo or 0, type(hi) == "number" and hi or nil
end

local whys = {}   -- [unit] = why its last read has no bracket (Range.Why), apart from the memo it sits by

local function query(unit)
    if source then return source.Get(unit) end
    if not UnitExists(unit) then return "none", nil, nil, "no unit" end
    local lo, hi = estimator(unit)
    if lo == false then return "unknown", nil, nil, hi end
    if lo == nil and hi == nil and Compat.IsForever() then lo, hi = walkLadder(unit) end
    return bracket(lo, hi)
end

-- ---------------------------------------------------------------------------
-- The public reads
-- ---------------------------------------------------------------------------

--- The unit's range bracket, memoized for the current tick. See the file header for the states.
--- @param unit string a unit token
--- @return string state, number|nil minYd, number|nil maxYd
function Range.Get(unit)
    local m = memo[unit]
    if m and m[1] == tickId then return m[2], m[3], m[4] end
    local t0 = Perf.on and debugprofilestop()
    local state, lo, hi, why = query(unit)
    if t0 then Perf.Note("range.get", debugprofilestop() - t0, perfParent) end
    if not m then
        m = {}
        memo[unit] = m
    end
    m[1], m[2], m[3], m[4] = tickId, state, lo, hi
    if whys[unit] ~= why then whys[unit] = why end
    return state, lo, hi
end

--- Why `unit`'s last read has no bracket ("no unit", a raise, no answer), in words for the log and the
--- report. Reads what that read kept: it asks the client nothing.
--- @return string
function Range.Why(unit)
    return whys[unit] or "the client gave no range"
end

--- A chip's read: known (cached until the next rebuild), usable now, then the range answer.
local function chipRead(spellID, unit)
    local k = known[spellID]
    if k == nil then
        k = Compat.IsSpellKnown(spellID)
        known[spellID] = k
    end
    if not k or not Compat.IsSpellUsable(spellID) then return nil end
    return Compat.SpellInRange(spellID, unit)
end

--- Whether the live engine would ask the client about chip `spellID` at all: the client names the
--- spell and the character knows it. A chip it says no to draws no answer live, so Test mode and the
--- sweep (modules/Preview.lua, modules/Sim.lua) answer it no answer too (test-sim re-look 2026-12-14,
--- TS-1). Usability is not asked: it moves with the character's resource, form or stance, and a
--- preview would flicker with it. Uncached, so a preview never waits on the next rebuild.
--- @return boolean
function Range.ChipAsks(spellID)
    if type(spellID) ~= "number" then return false end
    local name = Compat.GetSpellInfo(spellID)
    if Compat.IsSecret(name) or type(name) ~= "string" then return false end
    return Compat.IsSpellKnown(spellID) == true
end

--- `read(spellID, unit)` once per spell per unit per tick: a second ask in the tick, from a chip or
--- a band rule, reads the first one's answer back. Each token's two tables are reused.
local function memoSpell(spellID, unit, read)
    local t, a = spellTick[unit], spellAns[unit]
    if not t then
        t, a = {}, {}
        spellTick[unit], spellAns[unit] = t, a
    end
    if t[spellID] == tickId then
        local v = a[spellID]
        if v == NO_ANSWER then return nil end
        return v
    end
    local v = read(spellID, unit)
    t[spellID] = tickId
    if v == nil then a[spellID] = NO_ANSWER else a[spellID] = v end
    return v
end

--- Whether `unit` is within the spell's range: true, false, or nil when the player does not know
--- the spell, cannot use it right now, the unit does not exist, or the client gave no usable answer.
--- @return boolean|nil
function Range.InSpellRange(spellID, unit)
    if type(spellID) ~= "number" then return nil end
    if source then return source.InSpell(spellID, unit) end
    if type(unit) ~= "string" or not UnitExists(unit) then return nil end
    return memoSpell(spellID, unit, chipRead)
end

-- ---------------------------------------------------------------------------
-- The anchors (dynamic-bands plan D2)
-- ---------------------------------------------------------------------------

-- Every role a band rule may name: the three, then the tier roles (core/Constants.lua TIER_ROLES).
local ROLES = { "melee", "ranged", "friendly" }
for _, role in ipairs(NS.Constants.TIER_ROLES) do ROLES[#ROLES + 1] = role end

-- GetShapeshiftFormID's answer to the key a form-keyed anchor list uses (defaults/SpellSeeds.lua,
-- druid melee): 1 Cat Form, 5 Bear Form, 8 Dire Bear Form where a client tells the two apart.
local FORM_KEY = { [1] = "cat", [5] = "bear", [8] = "bear" }

local function plainRange(v)
    if Compat.IsSecret(v) or type(v) ~= "number" then return nil end
    return v
end

local function anchorOf(id, order)
    local name, _, _, minRange, maxRange = Compat.GetSpellInfo(id)
    if Compat.IsSecret(name) or type(name) ~= "string" then name = nil end
    return { id = id, name = name, minRange = plainRange(minRange), maxRange = plainRange(maxRange),
        order = order }
end

local function reachesPast(range, yd)
    return type(range) == "number" and range > yd
end

local function longerFirst(x, y)
    local rx, ry = x.maxRange or -1, y.maxRange or -1
    if rx ~= ry then return rx > ry end
    return x.order < y.order
end

--- Every seed in `list` the player knows, at its current rank and override, as a candidate list:
--- a ranged or friendly list longest reach first (the client reports the talented range, so a talent
--- stretching a later seed puts it first), seed order among equals; a melee list in seed order,
--- without a spell reaching past MELEE_REACH_YD. Nil when the player knows none.
local function knownList(list, role)
    local out, seen = {}, {}
    for i, seed in ipairs(list) do
        local id = Compat.CurrentSpellID(seed)
        if id and not seen[id] and Compat.IsSpellKnown(id) then
            seen[id] = true
            local a = anchorOf(id, i)
            if role ~= "melee" or not reachesPast(a.maxRange, MELEE_REACH_YD) then out[#out + 1] = a end
        end
    end
    if #out == 0 then return nil end
    if role ~= "melee" then table.sort(out, longerFirst) end
    return out
end

--- One role's resolution: a candidate list, a form map of candidate lists, or nil.
local function resolveRole(list, role)
    if type(list) ~= "table" then return nil end
    if #list > 0 then return knownList(list, role) end
    local forms = {}
    for key, ids in pairs(list) do
        if type(key) == "string" and type(ids) == "table" then forms[key] = knownList(ids, role) end
    end
    return { forms = forms }
end

--- The candidate list of a resolved slot in use right now: a form map picks by the current form.
local function inUse(slot)
    if slot and slot.forms then
        local key = FORM_KEY[Compat.ShapeshiftFormID() or 0]
        return key and slot.forms[key] or nil
    end
    return slot
end

--- The candidate a read asks first: the first one usable right now, else the first.
local function pick(list)
    if not list then return nil end
    for _, a in ipairs(list) do
        if Compat.IsSpellUsable(a.id) then return a end
    end
    return list[1]
end

local function sigOf(list)
    if not list then return "-" end
    local parts = {}
    for i, a in ipairs(list) do
        parts[i] = tostring(a.id) .. ":" .. tostring(a.minRange) .. ":" .. tostring(a.maxRange)
    end
    return table.concat(parts, ",")
end

--- Everything a band reads of the anchors, as one string: each role's anchor (each form's, for a
--- form map) and the one in use.
local function signature()
    local parts = {}
    for _, role in ipairs(ROLES) do
        local slot = anchors[role]
        if slot and slot.forms then
            local keys = {}
            for key in pairs(slot.forms) do keys[#keys + 1] = key end
            table.sort(keys)
            for _, key in ipairs(keys) do parts[#parts + 1] = role .. "." .. key .. "=" .. sigOf(slot.forms[key]) end
        end
        parts[#parts + 1] = role .. "=" .. sigOf(inUse(slot))
    end
    return table.concat(parts, ";")
end

-- THE SPELLS IN WORDS, for the log and the report: each role's candidates in the order a read asks
-- them ("melee 162243"), a druid's melee by form, the tier roles only when they have one.
local SAID_ORDER = { "melee", "ranged" }
for _, role in ipairs(NS.Constants.TIER_ROLES) do SAID_ORDER[#SAID_ORDER + 1] = role end
SAID_ORDER[#SAID_ORDER + 1] = "friendly"

local function idsText(list)
    local ids = {}
    for i, a in ipairs(list or {}) do ids[i] = tostring(a.id) end
    return #ids > 0 and table.concat(ids, "/") or "none"
end

local function slotText(slot)
    if not (slot and slot.forms) then return idsText(slot) end
    local keys = {}
    for key in pairs(slot.forms) do keys[#keys + 1] = key end
    table.sort(keys)
    for i, key in ipairs(keys) do keys[i] = key .. " " .. idsText(slot.forms[key]) end
    return #keys > 0 and table.concat(keys, " and ") or "none"
end

--- The spells each role asks, as the last resolve left them, or nil before the first one.
--- @return string|nil
function Range.SpellsText()
    if not anchorsResolved then return nil end
    local parts = {}
    for _, role in ipairs(SAID_ORDER) do
        if anchors[role] or not role:find("^tier") then
            parts[#parts + 1] = role .. " " .. slotText(anchors[role])
        end
    end
    return table.concat(parts, ", ")
end

local spellsSaid   -- the last [Range] spells line, so a rebuild that chose the same ones is silent

--- Say which spells are asked, when they are not the ones last said. Called behind the gate by a
--- resolve, and by the console as logging turns on (core/DebugLogSetup.lua), which holds the line
--- until its [Init] line is written.
function Range.SaySpells()
    local text = Range.SpellsText()
    if not text then return end
    text = ("spells for %s spec %s: %s"):format(tostring(Compat.PlayerClass()),
        tostring(Compat.PlayerSpecID() or "unknown"), text)
    if text == spellsSaid then return end
    spellsSaid = text
    NS.DebugAtEnable("Range", "%s", text)
end

--- One role's resolution for spec lists `own` over the class's `lists`: the spec's own list when the
--- player knows a spell of it (RangeMaster#25), else the class's.
local function resolveFor(own, lists, role)
    return own and own[role] and resolveRole(own[role], role) or resolveRole(lists[role], role)
end

--- Resolve every role from this client's seed for the player's class and spec. Answers whether
--- anything a band reads moved since the last resolve.
local function resolveAnchors()
    local byClass = NS.SpellSeeds and NS.SpellSeeds[Compat.ClientKey() or "retail"]
    local seed = byClass and byClass[Compat.PlayerClass() or ""]
    local lists = seed and seed.anchors or {}
    local own = seed and seed.specs and seed.specs[Compat.PlayerSpecID() or 0]
    for _, role in ipairs(ROLES) do anchors[role] = resolveFor(own, lists, role) end
    anchorsResolved = true
    local sig = signature()
    local moved = sig ~= anchorSig
    anchorSig = sig
    if NS.State.debug then Range.SaySpells() end
    return moved
end

local function candidates(role)
    if not anchorsResolved then resolveAnchors() end
    return inUse(anchors[role])
end

--- The anchor spell a band rule of `role` asks first right now, of the candidates the last rebuild
--- resolved (see THE ANCHORS): `{ id, name, minRange, maxRange }` (name and the ranges nil when the
--- client will not say), or nil when the role is unresolved. A druid's melee anchor follows the
--- current form. Resolved on the first read when no rebuild has run yet. The table is the
--- resolver's own: read it, never write it.
--- @param role string "melee" | "ranged" | "friendly" | a tier role ("tier10", ...)
--- @return table|nil
function Range.Anchor(role)
    return pick(candidates(role))
end

-- ---------------------------------------------------------------------------
-- The rules (dynamic-bands plan D3)
-- ---------------------------------------------------------------------------

--- A band's own spell list as a candidate list for `role` (its known spells, at their learned rank,
--- ordered as a role's list is), or nil. Cached per list until the next rebuild.
local function overrideList(list, role)
    if type(list) ~= "table" then return nil end
    local e = overrides[list]
    if e == nil or e.role ~= role then
        e = { role = role, list = knownList(list, role) }
        overrides[list] = e
    end
    return e.list
end

local function candidatesFor(role, spells)
    if spells ~= nil then return overrideList(spells, role) end
    return candidates(role)
end

--- The anchor a band rule of `role` asks first: of its own `spells` list when it has one, else of
--- the role's (Range.Anchor), or nil when unresolved. What the Band sets page's read-out names.
--- Read it, never write it.
--- @param role string "melee" | "ranged" | "friendly" | a tier role
--- @param spells table|nil a band's own spell IDs
--- @return table|nil
function Range.AnchorFor(role, spells)
    if spells ~= nil then return pick(overrideList(spells, role)) end
    return Range.Anchor(role)
end

local function spellReach(id)
    if not id then return nil end
    return plainRange(select(5, Compat.GetSpellInfo(id)))
end

local roleAnswer   -- Range.RoleInRange, below

--- Whether a melee true on `unit` from anchor `a` is voided: the anchor (or what stands in for it
--- now, a buff's override) reaches past MELEE_REACH_YD; the bracket's near bound is MELEE_REACH_YD
--- or more; or a ranged anchor with a min range says true (the unit is past that min, out of melee).
local function meleeVoided(unit, a)
    if reachesPast(spellReach(a.id), MELEE_REACH_YD) then return true end
    local ov = Compat.OverrideSpell(a.id)
    if ov and ov ~= a.id and reachesPast(spellReach(ov), MELEE_REACH_YD) then return true end
    local state, lo = Range.Get(unit)
    if state == "known" and type(lo) == "number" and lo >= MELEE_REACH_YD then return true end
    local v, r = roleAnswer("ranged", unit)
    return v == true and r ~= nil and type(r.minRange) == "number" and r.minRange > 0
end

local function askOne(role, unit, a)
    if source then
        local v = source.InRole and source.InRole(role, unit, a)
        if v == true or v == false then return v end
        return nil
    end
    return memoSpell(a.id, unit, Compat.AnchorInRange)
end

--- Whether `unit` is within range for a band rule of `role`, and the anchor that answered: the
--- first candidate (see THE ANCHORS) that can vouch gives the answer, true or false; nil when the
--- role is unresolved here (or `spells`, a band's own list, holds no known spell), no candidate can
--- vouch (NS.Compat.AnchorInRange: an unusable one passes to the next), the unit does not exist, or
--- a melee true is voided (see THE RULES in the header). A preview's fake source answers through
--- its InRole.
--- @param role string "melee" | "ranged" | "friendly" | a tier role
--- @param spells table|nil a band's own spell IDs, in place of the class's anchors for `role`
--- @return boolean|nil, table|nil
function Range.RoleInRange(role, unit, spells)
    if type(unit) ~= "string" then return nil end
    -- A preview asks the one anchor it would name (Range.AnchorFor): its answer comes from the
    -- anchor's reported range, so a second candidate adds nothing.
    local list = candidatesFor(role, spells)
    if source then
        local a = Range.AnchorFor(role, spells)
        list = a and { a } or nil
    end
    if not list or (not source and not UnitExists(unit)) then return nil end
    for _, a in ipairs(list) do
        local v = askOne(role, unit, a)
        if v ~= nil then
            if v == true and role == "melee" and meleeVoided(unit, a) then return nil, a end
            return v, a
        end
    end
    return nil
end
roleAnswer = Range.RoleInRange

--- The bracket's proof (Range.Near): a known far bound at or under the anchor's min, or one under its
--- max with the near bound under the min.
local function bracketProvesNear(a, min, state, maxYd, minYd)
    if state ~= "known" or type(maxYd) ~= "number" then return false end
    if maxYd <= min then return true end
    local max, lo = a.maxRange, type(minYd) == "number" and minYd or 0
    return type(max) == "number" and maxYd < max and lo < min
end

--- The duel interact distance's proof (Range.Near): never asked of a preview, a unit that is not
--- there, or one the client refuses the check on.
local function duelProvesNear(unit)
    if source or type(unit) ~= "string" or not UnitExists(unit) or spellsOnly(unit) then return false end
    return Compat.InteractInRange(NEAR_INTERACT, unit) == true
end

--- Whether a check shorter than the ranged anchor's reach puts `unit` inside that anchor's min
--- range: the bracket's far bound at or under the min; or, with its near bound under the min, under
--- the anchor's max range, so the
--- anchor's false (the gap asks it first) can only mean too close (the owner, 2026-11-24: a Forever
--- hunter at a 5-10 bracket read unknown where the duel check gave no answer); or the duel interact
--- distance in range (not asked of a preview, nor where the client refuses it: a unit the player
--- cannot attack, in combat). False when the ranged anchor is unresolved or has no min range, so
--- there is no dead zone.
--- @return boolean
function Range.Near(unit, state, maxYd, minYd)
    local a = Range.Anchor("ranged")
    local min = a and a.minRange
    if type(min) ~= "number" or min <= 0 then return false end
    if bracketProvesNear(a, min, state, maxYd, minYd) then return true end
    return duelProvesNear(unit)
end

--- Start a new tick: every memo entry from the last one goes stale. Nothing is freed.
function Range.BeginTick()
    tickId = tickId + 1
end

--- Set (or, with nil, clear) the fake range every read answers from. A new tick starts at once.
--- @param src table|nil  { Get = fn(unit) -> state, minYd, maxYd, InSpell = fn(spellID, unit) -> bool|nil }
function Range.SetSource(src)
    source = src
    tickId = tickId + 1
end

function Range.HasSource()
    return source ~= nil
end

--- Name the perf bucket the reads that follow run inside, or false for none: what range.get records
--- as its OBSERVED parent (performance-§3), so a capture shows it nested in ticker.tick on a tick and
--- at top level on an event's forced refresh, rather than a reader summing the two.
--- @param key string|false
function Range.SetPerfParent(key)
    perfParent = key or false
end

--- The bucket the reads now running sit inside, or false: what a reader nested the same way (the
--- renderer's container.render, modules/Container.lua) records as its observed parent.
--- @return string|false
function Range.PerfParent()
    return perfParent
end

--- The rebuild itself: the known-spell cache is taken again from the client, and the ladder is
--- dropped, to be built again on the first Forever walk (currentLadder). Retail never walks one, so
--- it never builds one. The anchors are resolved again (with every band's own list a read has asked),
-- and ANCHORS_CHANGED goes out when they moved.
local function rebuildNow()
    rebuildTimer = nil
    rebuildOwed = false
    ladder = nil
    for id in pairs(known) do known[id] = nil end
    local was = {}
    for list, e in pairs(overrides) do
        was[list] = { role = e.role, sig = sigOf(e.list) }
        overrides[list] = nil
    end
    local moved = resolveAnchors()
    -- A band's own list a read has asked is resolved again now, so a spell it learned or lost is a
    -- change too (the Band sets page's read-out follows it).
    for list, w in pairs(was) do
        if sigOf(overrideList(list, w.role)) ~= w.sig then moved = true end
    end
    Range.BeginTick()
    rebuilds = rebuilds + 1
    if moved and NS.bus then NS.bus:SendMessage(NS.MSG.ANCHORS_CHANGED) end
end
-- Suite seams: tests/test_range.lua rebuilds synchronously around a swapped spell API, and counts
-- the rebuilds that ran (the ladder build is lazy, so it is no witness of one).
Range.__rebuildNow = rebuildNow
function Range.__rebuildCount() return rebuilds end

--- Rebuild the ladder and the known-spell cache, REBUILD_DELAY after the last call. A stood-down
--- addon arms nothing (slash-commands-§7): the rebuild is owed, and the stand-up runs it.
function Range.Rebuild()
    if NS.IsStoodDown and NS.IsStoodDown() then
        local owed = rebuildOwed
        Range.CancelRebuild()
        rebuildOwed = true
        if not owed then NS.Debug("Range", "spells wait for the addon to be switched on") end
        return
    end
    if rebuildTimer then rebuildTimer:Cancel() end
    rebuildTimer = C_Timer.NewTimer(REBUILD_DELAY, rebuildNow)
end

--- Cancel a pending rebuild (the stand-down: no timer survives it, slash-commands-§7). A rebuild
--- that was pending stays owed.
function Range.CancelRebuild()
    if rebuildTimer then
        rebuildTimer:Cancel()
        rebuildOwed = true
    end
    rebuildTimer = nil
end

--- Run an owed rebuild now (the stand-up, modules/Ticker.lua): synchronous, no timer.
function Range.RunOwedRebuild()
    if rebuildOwed then rebuildNow() end
end
