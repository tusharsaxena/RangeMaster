local addonName, NS = ...
-- modules/Sim.lua — Sim mode (design spec 5.5): a simulated unit walks 0 to 50 to 0 yd, a step a second by default, on
-- LibKa0s-Sim-1.0's session, timeline and step panel, through every container's real render path.
--
--   NS.Sim.SetSimMode(on, why?) -> boolean   Sim mode through its one writer, NS.SetSimMode
--                                       (core/RangeMaster.lua); false when a start was refused
--   NS.Sim.IsRunning() -> boolean        a sweep session runs
--   NS.Sim.Refusal() -> string|nil       why a sweep may not start now (every start route asks it)
--   NS.Sim.Source                        the fake range the sweep answers (modules/Preview.lua sets it)
--   NS.Sim.RunVerb(rest)                 `/rm sim <verb>`: the library's own verbs, printed in chat
--   NS.Sim.Session(), NS.Sim.Seam()      the LibKa0s-Sim instance and its seam (nil without the library)
--   NS.Sim.TOP, STEP_YD                  50 yd, 5 yd a step
--   NS.Sim.StepDelay() -> seconds        the player's step delay (`general.simStepDelay`), at least 0.2
--   NS.Sim.EXTRA_YD                      { 7 }: yards walked besides the 5 yd steps, out and back
--
-- THE WORLD is one number, the simulated distance, and one flag, `unknown`, which the sweep's last step
-- before its end raises: the range then answers "unknown" and every chip and rule no answer. Each
-- timeline step sets them and asks the ticker for a pass (NS.Ticker.Refresh), so every container
-- hears RANGE_UPDATED and renders through the live path: band changes repaint, and band sounds
-- settle and play (modules/Sounds.lua). The range is the bracket one yard either side of the distance, `50+` at the far end, and a spell chip reads in range
-- while the distance is inside the spell's own range (NS.Compat.GetSpellInfo); a chip the live engine
-- would never ask about (NS.Range.ChipAsks: unnamed, or a spell the character does not know) reads
-- no answer at every distance, as it does live (test-sim re-look 2026-12-14, TS-1). A band rule reads in
-- range while the distance is inside its anchor's range as the client reported it at the last
-- rebuild (NS.Range.Anchor: Hawk Eye's 41 yd, not the 35 stored); an anchor with no reported max
-- range gives no answer, and the band reads its yards (dynamic-bands plan D3). Nothing is read from
-- the client for it, so the seam wraps nothing (an empty compat table, as AbsorbTracker's), and
-- nothing is stored: the panel's position is session-only and no setting is written.
--
-- THE MODE AND THE SESSION ARE ONE. Sim mode on (the Master controls box, the launcher, `/rm sim`)
-- starts the sweep and runs it; the session ending, however it ends (its last step, `/rm sim stop`,
-- the panel's Stop, combat, a stand-down, Sim mode off), turns the mode off and puts the live range
-- back. A session a typed `/rm sim start sweep` began turns the mode on. The step panel shows for the
-- whole session (preview-mode: it is the session's mark) and every container carries the cyan strip.
--
-- THE PANEL IS PINNED WHILE A SESSION RUNS: no window strip marks this addon's session, so the panel
-- may not be closed by a click while it runs (preview-mode, *The in-game simulator*). The descriptor
-- says so (`panel.close = "session"`, LibKa0s-Sim-1.0 minor 8): while a session runs no close mark and
-- off UISpecialFrames, so Escape leaves it; idle (the panel a bare `/rm sim` opens) its close mark and
-- Escape close it, the library re-pinning it at the next start. Until v1.130.0 it was `close = false`,
-- pinned idle too. Its Stop row, `/rm sim stop`, combat and Sim mode off still end the session.
--
-- LINES. The library's lines go to the debug console (tag `Sim`), so a running sweep does not print
-- a line a step into chat; a typed `/rm sim <verb>` prints its answer in chat.

NS.Sim = NS.Sim or {}
local Sim = NS.Sim
local L = NS.L

Sim.TOP, Sim.STEP_YD = 50, 5
-- 7 yd sits inside every shipped 5-8 band (the Forever Hunter's DEAD, the Warrior's and the Forever
-- Rogue's CLOSE), which the 5 yd steps jump: 5 yd reads the melee rule and 10 yd the next band. A
-- fixed list rather than each set's band edges, so the sweep is the same on every run, client and
-- character (test-sim re-look 2026-12-09, TS-4). On a set with no 5-8 band it reads as 5 or 10 does.
Sim.EXTRA_YD = { 7 }

--- The seconds between two steps: General > Simulator's row, read at each step, so a change is taken by
--- the next one. Never under 0.2, whatever is stored: each step redraws every container.
function Sim.StepDelay()
    return math.max(0.2, tonumber(NS.GetSetting("general.simStepDelay")) or 1)
end

local Lib = LibStub and LibStub("LibKa0s-Sim-1.0", true)
local session, seam
local distance = 0
-- The sweep's last step before its end: the fake range answers "unknown" and every rule and chip no
-- answer, so each container draws its set's unknown look through the live path (test-sim TS-5).
local unknown = false
local chatty = false
-- The reach a melee anchor stands for in the fake world (the client's 5 yd combat range).
local MELEE_REACH_YD = 5

-- ---------------------------------------------------------------------------
-- The fake range
-- ---------------------------------------------------------------------------

local function bracket()
    if unknown then return "unknown", nil, nil end
    if distance >= Sim.TOP then return "known", Sim.TOP, nil end
    return "known", math.max(0, distance - 1), distance + 1
end

local function inSpell(id)
    if unknown or not NS.Range.ChipAsks(id) then return nil end
    local C = NS.Compat
    local name, _, _, minRange, maxRange = C.GetSpellInfo(id)
    if not name or C.IsSecret(minRange) or C.IsSecret(maxRange) or type(maxRange) ~= "number" then return nil end
    return distance >= (tonumber(minRange) or 0) and distance <= maxRange
end

--- A band rule's answer: the distance inside the anchor's reported range, or nil with no max. A
--- reported max of 0 or less is a melee spell's (the client gives no number for melee reach), read as
--- MELEE_REACH_YD.
local function inRole(anchor)
    if unknown then return nil end
    local maxRange = anchor and anchor.maxRange
    if type(maxRange) ~= "number" then return nil end
    if maxRange <= 0 then maxRange = MELEE_REACH_YD end
    return distance >= (tonumber(anchor.minRange) or 0) and distance <= maxRange
end

Sim.Source = {
    Get = function() return bracket() end,
    InSpell = function(id) return inSpell(id) end,
    InRole = function(_, _, anchor) return inRole(anchor) end,
}

-- ---------------------------------------------------------------------------
-- The scenario
-- ---------------------------------------------------------------------------

local function distanceStep(yd)
    return { kind = "distance", yd = yd, label = L["Target at %d yd"]:format(yd) }
end

--- The yards one leg walks, nearest first: every STEP_YD from 0 to TOP and each EXTRA_YD inside it,
--- in order and each once (a step that already lands on an extra yard does not add it twice).
local function legYards()
    local seen, yards = {}, {}
    local function add(yd)
        if yd >= 0 and yd <= Sim.TOP and not seen[yd] then
            seen[yd] = true
            yards[#yards + 1] = yd
        end
    end
    for yd = 0, Sim.TOP, Sim.STEP_YD do add(yd) end
    for _, yd in ipairs(Sim.EXTRA_YD) do add(yd) end
    table.sort(yards)
    return yards
end

--- 0, 5, 7, 10, ... 50, 45, ... 10, 7, 5, 0 yd, then one step where the range is unknown, then the
--- step that ends the session. The unknown step sits at the end so the walk out and back is unbroken
--- and no second out-of-range chime plays (the unknown band carries no sound). Fresh tables each
--- call: the library previews the timeline while idle.
local function timeline()
    local steps, yards = {}, legYards()
    for i = 1, #yards do steps[#steps + 1] = distanceStep(yards[i]) end
    for i = #yards - 1, 1, -1 do steps[#steps + 1] = distanceStep(yards[i]) end
    steps[#steps + 1] = { kind = "unknown", label = L["Range unknown"] }
    steps[#steps + 1] = { kind = "end", label = L["Sweep complete"] }
    return steps
end

-- THE ONE SCENARIO walks the distance (bands, band sounds, the chips) and ends on an unknown range.
-- No step for a target change (one distance, no unit identity), a nameplate coming or going (plates
-- are the client's own tokens), a talent or form change (the sweep reads the reach the client
-- reported at the last rebuild), combat (the sweep is refused in it and ended by it) or a late unit
-- frame (another addon's frame): the reasons in full are docs/known-limitations.md's.
local SCENARIOS = {
    names = { "sweep" },
    defs = { sweep = { label = L["A target walking out to 50 yd and back"], timeline = timeline } },
}

local function play(step)
    if step.kind == "end" then
        session:Stop("finished")
        return step.label
    end
    unknown = step.kind == "unknown"
    if not unknown then distance = step.yd end
    NS.Ticker.Refresh()
    return step.label
end

local function prepare(_, _, _, ready)
    distance, unknown = 0, false
    NS.Preview.Refresh()
    session:ShowPanel()
    ready()
end

--- Why a sweep may not start now, as the line to print, or nil (preview-mode, *The in-game simulator*:
--- refused while test mode is on, in combat, in an instance and in a group, on every surface alike;
--- the instance and group reads are NS.Compat's). ONE refusal for every route:
--- the descriptor's `refusal` is this function, which the library reads inside the seam's Live on its
--- own routes (`/rm sim start sweep`, the panel's Start, `restart`), and core/RangeMaster.lua's
--- startRefusal asks it for the mode's routes (the box, the launcher, `/rm sim [on]`).
function Sim.Refusal()
    if InCombatLockdown() then return L["Cannot start a preview mode during combat."] end
    if NS.IsTestMode() then return L["Cannot start Sim mode while Test mode is on."] end
    if NS.Compat.IsInInstance() then return L["Cannot start Sim mode in an instance."] end
    if NS.Compat.IsInGroup() then return L["Cannot start Sim mode in a group."] end
    return nil
end

-- ---------------------------------------------------------------------------
-- The mode
-- ---------------------------------------------------------------------------

--- MODE_CHANGED's `why` as the session's stop reason (H6: a stand-down stops it as "standDown").
local STOP_REASON = { ["combat started"] = "combat", ["stood down"] = "standDown" }

function Sim.SetSimMode(on, why)
    return NS.SetSimMode(on, why or "sim")
end

function Sim.IsRunning()
    return session ~= nil and session:IsActive() == true
end

function Sim.Session() return session end
function Sim.Seam() return seam end

local function start()
    if not session then
        NS.Printf("|cff808080%s|r", L["Sim mode needs LibKa0s-Sim-1.0, which did not load."])
        return NS.SetSimMode(false, "no simulator")
    end
    if session:IsActive() then return end
    if not session:Start({ scenario = "sweep" }) then return NS.SetSimMode(false, "sim refused") end
    session:Run()
end

local function onModeChanged(_, mode, on, why)
    if mode ~= "sim" then return end
    if on then return start() end
    if Sim.IsRunning() then session:Stop(STOP_REASON[why] or "mode") end
end

function Sim.RunVerb(rest)
    if not session then
        NS.Printf("|cff808080%s|r", L["Sim mode needs LibKa0s-Sim-1.0, which did not load."])
        return false
    end
    chatty = true
    local ok, res = pcall(session.RunVerb, session, rest or "")
    chatty = false
    if not ok then error(res, 0) end
    return res
end

local function say(line)
    if chatty then return NS.Print(line) end
    NS.Debug("Sim", "%s", tostring(line))
end

if Lib then
    seam = Lib:NewSeam({}, {
        name = addonName,
        debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
    })
    session = Lib:New({
        name = addonName,
        seam = seam,
        slash = "/rm sim",
        deliver = function() return 0 end,
        isStoodDown = function() return NS.IsStoodDown() end,
        scenarios = SCENARIOS,
        prepare = prepare,
        play = play,
        refusal = function() return Sim.Refusal() end,
        stepDelay = Sim.StepDelay,
        stopText = {
            finished = L["Simulation finished."],
            mode = L["Simulation stopped: Sim mode is off."],
            combat = L["Simulation stopped: combat started."],
        },
        print = say,
        debug = function(_, fmt, ...) NS.Debug("Sim", fmt, ...) end,
        panel = {
            title = function() return L["%s - SIM"]:format(NS.Constants.BRAND_SHORT) end,
            check = NS.Icon("confirm"),
            -- Pinned while a session runs, closable idle (Sim 8, LibKa0s v1.130.0).
            close = "session",
            -- The Master controls Sim mode box reads the window's shown state (NS.SimShown), so every
            -- show and hide redraws an open settings panel (Sim 7's onShown). The launcher's menu reads
            -- it each time it opens.
            onShown = function() if NS.RefreshOptionsPanel then NS.RefreshOptionsPanel() end end,
        },
    })
    -- A session a typed verb began is Sim mode too (the mode's writer refuses what the session would).
    session:AddListener(function(s)
        if s:IsActive() and not NS.IsSimMode() then NS.SetSimMode(true, "sim session") end
    end)
    -- However it ended: the live range back, the panel away, the mode off.
    session:OnStop(function(_, reason)
        distance, unknown = 0, false
        NS.Preview.Refresh()
        session:HidePanel()
        NS.SetSimMode(false, "sim " .. tostring(reason))
    end)
end

local target = NS.NewBusTarget()
if target then target:RegisterMessage(NS.MSG.MODE_CHANGED, onModeChanged) end
