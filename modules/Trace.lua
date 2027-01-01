local _, NS = ...
-- modules/Trace.lua — the debug lines of a repeating path (debug-logging-§8, §9): which band each
-- display shows and why, and when it hides or shows and by which rule.
--
--   NS.Trace.Band(inst)      the band a shown instance draws, when it is not the one last said
--   NS.Trace.Shown(inst)     shown or hidden, when that (or the reason) is not what was last said
--   NS.Trace.Steady(inst, showAll)   a steady read: the two above, for the first pass after logging
--                            starts (the band alone while every container shows, unlocked)
--   NS.Trace.Settled(key, tag, fmt, ...)   one line, HOLD after the last call for `key` (a color drag)
--   NS.Trace.Forget(id)      a parked display: its next life is said again
--   NS.Trace.Rearm()         logging turned on, or the console cleared: every display is said again
--   NS.Trace.StandDown()     no timer survives it (slash-commands-§7)
--   NS.Trace.HideReason(why) `inst.why` in words, for the report (modules/Diagnostics.lua) as well
--
-- ONE LINE PER CHANGE, AND ONE A SECOND. A display is read up to 20 times a second, so a line is
-- written only when the band (or the hide reason) differs from the last one said, and at most once
-- every HOLD seconds per display and kind. The last change held back is written when that second is
-- over; one that went back to what was last said is dropped. A new bracket inside one band is no
-- change: the report gives the range now.
--
-- WHAT IS NEVER SAID. A per-plate instance (plates come and go by the dozen), a preview's fake range,
-- and the unlocked placeholder. A display's FIRST state is said only when it is hidden by something
-- other than having no unit: otherwise a preset would write a line for each display it makes.
--
-- EVERY ENTRY IS BEHIND THE GATE: the renderer asks NS.State.debug before it calls in, so with
-- logging off nothing here runs, and no text is built and no timer armed (debug-logging-§4).

NS.Trace = NS.Trace or {}
local Trace = NS.Trace

local HOLD = 1   -- seconds between two lines of one kind for one display

local bands, shows = {}, {}   -- [container id] = { sig, at, held, timer }
local settling = {}           -- [key] = { tag, fmt, n, args..., timer }

local function pack(...) return { n = select("#", ...), ... } end

local function cancel(rec)
    if rec.timer then rec.timer:Cancel() end
    rec.timer = nil
end

local function write(rec, sig, line)
    rec.sig, rec.at, rec.held = sig, GetTime(), nil
    NS.Debug(unpack(line, 1, line.n))
end

--- Say `line` (NS.Debug's arguments) for `rec`, whose state is now `sig`: at once, or when the
--- second since the last line is over.
local function say(rec, sig, line)
    local wait = rec.at and HOLD - (GetTime() - rec.at) or 0
    if wait <= 0 then return write(rec, sig, line) end
    rec.held = { sig = sig, line = line }
    if rec.timer then return end
    rec.timer = C_Timer.NewTimer(wait, function()
        rec.timer = nil
        local held = rec.held
        if held then write(rec, held.sig, held.line) end
    end)
end

local function record(from, id)
    local rec = from[id]
    if not rec then
        rec = {}
        from[id] = rec
    end
    return rec
end

--- Whether `sig` is what `rec` last said (a change held back is dropped then) or is already held.
local function known(rec, sig)
    if rec.sig == sig then
        rec.held = nil
        return true
    end
    return rec.held ~= nil and rec.held.sig == sig
end

local function traced(inst)
    return NS.State.debug and inst.id ~= nil and inst.container ~= nil and not inst.plateToken
        and not NS.Range.HasSource()
end

-- ---------------------------------------------------------------------------
-- The band
-- ---------------------------------------------------------------------------

--- The bracket in words: "25-30 yd", "40+ yd", or that there was none and why.
local function spanText(inst)
    if inst.state ~= "known" then return ("no range (%s)"):format(NS.Range.Why(inst.unit)) end
    if inst.hi then return ("%s-%s yd"):format(NS.SafeToString(inst.lo), NS.SafeToString(inst.hi)) end
    return ("%s+ yd"):format(NS.SafeToString(inst.lo))
end

--- What picked the band: the spell that answered, the dead zone, or the yards.
local function pickedBy(inst)
    local how, role, spell = NS.BandSets.Explain(inst.bandIndex)
    if how == "gap" then return "too close for the 'ranged' spell" end
    if not how then return "by its yards" end
    return ("'%s' spell %s %s"):format(role, NS.SafeToString(spell), how == "in" and "in range" or "out of range")
end

local NO_UNIT = "none"   -- the signature of a display with no unit

local function bandLine(inst)
    local id, name, band = inst.id, inst.container.name, inst.bandIndex
    if band == "none" then return pack("Range", "%s '%s': no unit", id, name) end
    if band == "unknown" then
        local why = inst.state == "known" and "the spells do not agree with " .. spanText(inst)
            or NS.Range.Why(inst.unit)
        return pack("Range", "%s '%s': unknown, %s", id, name, why)
    end
    local row = inst.ctx.row
    local label = row and row.label ~= "" and row.label or ("band %s"):format(tostring(band))
    return pack("Range", "%s '%s': %s at %s (set %s, %s)", id, name, label, spanText(inst), inst.setId, pickedBy(inst))
end

function Trace.Band(inst)
    if not traced(inst) or inst.stand or inst.bandIndex == nil then return end
    local rec = record(bands, inst.id)
    if rec.sig == nil and inst.bandIndex == "none" then rec.sig = NO_UNIT end   -- as Shown, below
    -- An unknown band is one state per reason: a range the client keeps is not a library that raised.
    local why = inst.bandIndex == "unknown" and inst.state ~= "known" and NS.Range.Why(inst.unit) or ""
    local sig = inst.bandIndex == "none" and NO_UNIT
        or tostring(inst.bandIndex) .. "|" .. tostring(inst.setId) .. "|" .. why
    if known(rec, sig) then return end
    say(rec, sig, bandLine(inst))
end

-- ---------------------------------------------------------------------------
-- Shown or hidden
-- ---------------------------------------------------------------------------

--- `why` (NS.Visibility.Evaluate's, or "anchor") in words.
function Trace.HideReason(why)
    if why == "general" then
        return ("General visibility '%s'"):format(tostring(NS.GetSetting("visibility")))
    end
    if why == "anchor" then return "its frame or nameplate is missing" end
    return why
end

--- Why `inst` is hidden, nil when it shows. A display whose plate went with its unit has no unit:
--- its own rules are asked again before the missing plate is blamed.
local function reasonOf(inst)
    if inst.shown then return nil end
    if inst.why ~= "anchor" then return inst.why or "no unit" end
    local _, _, why = NS.Visibility.Evaluate(inst.container, inst.unit)
    return why or "anchor"
end

function Trace.Shown(inst)
    if not traced(inst) or not inst.unit or inst.leaving then return end
    local rec = record(shows, inst.id)
    local why = reasonOf(inst)
    local sig = why == "general" and Trace.HideReason(why) or why or "shown"
    if why and bands[inst.id] then bands[inst.id].held = nil end   -- no band after "hidden"
    if known(rec, sig) then return end
    if rec.sig == nil and (why == nil or why == "no unit") then
        rec.sig = sig   -- a first state that explains itself (the header)
        return
    end
    local id, name = inst.id, inst.container.name
    if not why then return say(rec, sig, pack("Visibility", "%s '%s' shown", id, name)) end
    say(rec, sig, pack("Visibility", "%s '%s' hidden: %s", id, name, Trace.HideReason(why)))
end

function Trace.Steady(inst, showAll)
    if not showAll then Trace.Shown(inst) end
    if inst.shown then Trace.Band(inst) end
end

-- ---------------------------------------------------------------------------
-- A control that writes while it is dragged
-- ---------------------------------------------------------------------------

function Trace.Settled(key, ...)
    if not NS.State.debug then return end
    local rec = settling[key]
    if rec then cancel(rec) else rec = {}; settling[key] = rec end
    rec.line = pack(...)
    rec.timer = C_Timer.NewTimer(HOLD, function()
        settling[key] = nil
        NS.Debug(unpack(rec.line, 1, rec.line.n))
    end)
end

-- ---------------------------------------------------------------------------
-- Forgetting
-- ---------------------------------------------------------------------------

function Trace.Forget(id)
    for _, from in ipairs({ bands, shows }) do
        if id ~= nil and from[id] then
            cancel(from[id])
            from[id] = nil
        end
    end
end

function Trace.Rearm()
    for _, from in ipairs({ bands, shows }) do
        for id, rec in pairs(from) do
            cancel(rec)
            from[id] = nil
        end
    end
end

function Trace.StandDown()
    Trace.Rearm()
    -- A color picked just before the switch was still picked: said now, its timer dropped.
    for key, rec in pairs(settling) do
        cancel(rec)
        settling[key] = nil
        NS.Debug(unpack(rec.line, 1, rec.line.n))
    end
end
