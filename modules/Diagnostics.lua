local _, NS = ...
-- modules/Diagnostics.lua — the addon's sections of `/rm diagnostics` (debug-logging-§14).
--
-- The library writes everything around the sections: both markers, its half of the identity header
-- (client build, locale, debug flag, combat reads, the running LibKa0s minors, the [Init] summary), a
-- pcall per section, the cap and the truncated line. This file writes SECTIONS ONLY; a hand-rolled
-- buffer, pcall wrapper, marker or Add loop would be anti-pattern #90.
--
-- Read state, never act: no hold, no event, no timer, no stand-up, and safe in combat. `out:add` runs
-- every argument through safeToString, so raw values go in. docs/debug.md lists every section.
NS.Diagnostics = NS.Diagnostics or {}
local D = NS.Diagnostics

-- The rows the settings section prints whatever their value.
local ALWAYS = { "enabled", "visibility", "alpha", "scale", "locked", "global.minimap.shown" }

-- The libraries the addon resolves through LibStub, named once for the missing-library line.
local LIBRARIES = {
    "AceAddon-3.0", "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0", "AceDB-3.0", "AceGUI-3.0",
    "AceConfig-3.0", "AceDBOptions-3.0", "LibDataBroker-1.1", "LibDBIcon-1.0",
    "LibSharedMedia-3.0", "LibRangeCheck-3.0",
    "LibKa0s-Core-1.0", "LibKa0s-Env-1.0", "LibKa0s-Compat-1.0", "LibKa0s-Lifecycle-1.0",
    "LibKa0s-Bus-1.0", "LibKa0s-Schema-1.0", "LibKa0s-Media-1.0", "LibKa0s-Skin-1.0",
    "LibKa0s-DebugLog-1.0", "LibKa0s-Slash-1.0", "LibKa0s-Launcher-1.0", "LibKa0s-Options-1.0",
    "LibKa0s-Perf-1.0",
}

local function stoodDown() return NS.IsStoodDown and NS.IsStoodDown() or false end

local function holdsText()
    local holds = NS.lifecycle and NS.lifecycle:Holds() or {}
    if #holds == 0 then return "none" end
    return table.concat(holds, ", ")
end

local function stateSection(out)
    local db = NS.db
    local global = db and db.global
    out:add(nil, "schema: stored=%s code=%s", global and global.schemaVersion, NS.SCHEMA_VERSION)
    local ok, profile = pcall(function() return db:GetCurrentProfile() end)
    out:add(nil, "profile: %s", ok and profile or "unreadable")
    out:add(nil, "client: %s", NS.Compat.ClientKey() or "unknown")
    out:add(nil, "enabled (stored)=%s stood down=%s", NS.GetSetting("enabled") ~= false, stoodDown())
    out:add(nil, "test mode=%s sim mode=%s", NS.IsTestMode(), NS.IsSimMode())
end

local function lifecycleSection(out)
    out:add("Life", "holds: %s", holdsText())
    local P = NS.Perf
    out:add("Life", "perf: capturing=%s", P and P.on)
    out:add("Life", "bus: %s", stoodDown() and "stood down (every tracked subscription released)" or "live")
end

--- The range ticker: whether it runs, what it watches, and the reads it made since login. A tick
--- reads each watched unit once; a forced refresh (an event, a retarget, a new watcher) reads outside
--- the cadence, so `range.get` calls per tick in a perf capture are watched units plus refreshes.
local function tickerSection(out)
    local T = NS.Ticker
    out:add("Ticker", "running=%s interval=%s", T.IsRunning(), T.Interval() or "none")
    local list = T.WatchList()
    out:joined("Ticker", ("watched units (%d):"):format(#list), list)
    local c = T.Counts()
    out:add("Ticker", "since login: ticks=%d forced refreshes=%d forced unit reads=%d",
        c.ticks, c.forced, c.forcedReads)
end

-- THE DISPLAYS: what each one holds, never a read made for the report. A range printed here is the last
-- one the ticker gave the display, and with the addon switched off there is none.

--- How many live nameplate displays container `id` has.
local function platesOf(id)
    local n = 0
    NS.Container.ForEachPlate(function(_, cid) if cid == id then n = n + 1 end end)
    return n
end

--- The band `inst` draws, in words: "band 3 RANGE", "unknown band", or none.
local function bandText(inst)
    local band = inst.bandIndex
    if type(band) ~= "number" then return tostring(band or "no") .. " band" end
    local row = inst.ctx and inst.ctx.row
    return ("band %d %s"):format(band, row and tostring(row.label) or "")
end

local function rangeText(inst)
    if inst.state ~= "known" then return tostring(inst.state or "not read") end
    if inst.hi then return ("known %s-%s yd"):format(NS.SafeToString(inst.lo), NS.SafeToString(inst.hi)) end
    return ("known %s+ yd"):format(NS.SafeToString(inst.lo))
end

local WAITS = { frame = ", waits for its frame", combat = ", its anchor is held until combat ends" }

--- What container `id` shows now, as its second line.
local function nowText(id, c)
    if NS.CM.IsPlates(c.unit) then
        return ("on %d nameplate(s), refused %d"):format(platesOf(id), NS.Plates.Refusals(id))
    end
    local inst = NS.Container.Get(id)
    if not inst then return "not drawn" end
    local why = inst.why and (" (%s)"):format(NS.Trace.HideReason(inst.why)) or ""
    local waits = WAITS[NS.Anchors.Frame.WaitsFor(inst) or ""] or ""
    return ("%s, %s, shown=%s%s%s"):format(rangeText(inst), bandText(inst), tostring(inst.shown == true), why, waits)
end

local function displaysSection(out)
    local ids, plates = NS.CM.List(), 0
    NS.Container.ForEachPlate(function() plates = plates + 1 end)
    out:add("Displays", "stored=%d nameplate displays=%d unlocked=%s apply owed=%s", #ids, plates,
        NS.Container.Unlocked(), NS.CM.ApplyOwed())
    for _, id in ipairs(ids) do
        local c = NS.CM.Get(id)
        out:add("Displays", "%s '%s' unit=%s enabled=%s anchor=%s set=%s friendly=%s", id, c.name, c.unit, c.enabled,
            c.anchor and c.anchor.mode, NS.BandSetChoice.Hostile(id, c), NS.BandSetChoice.Friendly(id, c) or "none")
        out:add("Displays", "  now: %s", nowText(id, c))
    end
end

-- THE BAND SETS: who the character is, the set it was given, each set's bands and the spells asked.

--- One band in words: its yards, its label and its rule ("15-30 RANGE ranged").
local function oneBand(b)
    local rule = type(b.rule) == "table" and (b.rule.role or b.rule.type) or "yards"
    local own = type(b.rule) == "table" and type(b.rule.spells) == "table" and "/" .. table.concat(b.rule.spells, "/") or ""
    local yards = b.to and ("%s-%s"):format(tostring(b.from), tostring(b.to)) or tostring(b.from) .. "+"
    return ("%s %s %s%s"):format(yards, tostring(b.label), tostring(rule), own)
end

local function assignedText()
    local id = NS.BandSetChoice.Assigned()
    local set = id and NS.BandSets.Get(id)
    if not set then return "no set assigned" end
    return ("assigned set %s '%s' (from %s, edited=%s, follows the spec=%s)"):format(tostring(id), tostring(set.name),
        tostring(set.origin or "no preset"), tostring(NS.BandSets.IsModified(id) == true),
        tostring(NS.BandSetChoice.FollowText()))
end

local function bandSetsSection(out)
    out:add("BandSets", "class %s spec %s; %s", NS.Compat.PlayerClass() or "unknown",
        NS.Compat.PlayerSpecID() or "unknown", assignedText())
    for _, id in ipairs(NS.BandSets.List()) do
        local set, bands = NS.BandSets.Get(id), {}
        for i, b in ipairs(set.bands) do bands[i] = oneBand(b) end
        out:joined("BandSets", ("%s '%s':"):format(tostring(id), tostring(set.name)), bands)
    end
    out:add("BandSets", "spells: %s", NS.Range.SpellsText() or "not chosen yet")
end

local function settingsSection(out)
    out:nonDefaults(NS.Schema,
        function(row) return NS.GetSetting(row.path) end,
        nil,
        function(row, v) return NS.FormatSchemaValue(row, v) end,
        { always = ALWAYS })
end

local function aceEventNames()
    local AceEvent = LibStub and LibStub("AceEvent-3.0", true)
    local registry = AceEvent and AceEvent.events and AceEvent.events.events
    local names = {}
    if type(registry) ~= "table" then return names end
    for name, owners in pairs(registry) do
        if type(owners) == "table" and owners[NS.addon] ~= nil then names[#names + 1] = name end
    end
    table.sort(names)
    return names
end

local function eventsSection(out)
    if stoodDown() then
        return out:add("Events", "stood down: every registration released (holds: %s)", holdsText())
    end
    out:joined("Events", "AceEvent registered:", aceEventNames())
end

local function rejectedSection(out)
    out:list("Events", "rejected events:", NS.State and NS.State.rejectedEvents or {})
end

local function uiSection(out)
    local panel = _G.SettingsPanel
    local open = type(panel) == "table" and type(panel.IsShown) == "function" and panel:IsShown()
    out:add("UI", "settings panel open=%s", open and true or false)
    local L = NS.Launcher
    out:add("UI", "launcher: registered=%s shown=%s", L and L:IsRegistered(), L and L:IsShown())
    out:joined("UI", "libraries missing:", D.MissingLibraries())
end

--- The majors from LIBRARIES that did not load, in that order. Read by the [Init] summary too.
function D.MissingLibraries()
    local missing = {}
    for _, major in ipairs(LIBRARIES) do
        if not (LibStub and LibStub(major, true)) then missing[#missing + 1] = major end
    end
    return missing
end

local SECTIONS = {
    { "state",     stateSection },
    { "lifecycle", lifecycleSection },
    { "ticker",    tickerSection },
    { "displays",  displaysSection },
    { "band sets", bandSetsSection },
    { "settings",  settingsSection },
    { "events",    eventsSection },
    { "rejected",  rejectedSection },
    { "ui",        uiSection },
    -- The open timers' kept counts (performance-§13; LibKa0s DebugLogTiming 1): per window and page,
    -- how many, the first, the last and the largest ms this session. Read at call time.
    { "timing",    function(out) return NS.DebugLog.TimingSection(out) end },
}

--- The sections, as `{ name, fn }` pairs, a fresh list per run.
function D.Sections()
    local out = {}
    for i, entry in ipairs(SECTIONS) do out[i] = { entry[1], entry[2] } end
    return out
end
