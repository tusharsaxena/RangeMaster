local _, NS = ...
-- modules/Preview.lua — what Test mode draws (design spec 5.5, preview-mode), and the one place that
-- decides which preview the range displays show.
--
--   NS.Preview.SetTestMode(on, why?) -> boolean   Test mode through its one writer, NS.SetTestMode
--                                       (core/RangeMaster.lua); false when a start was refused
--   NS.Preview.Kind() -> "sim"|"test"|nil          the preview drawing now (a sweep first)
--   NS.Preview.Refresh(said)             draw what Kind says: NS.Range's source, the renderer's
--                                       preview (NS.Container.SetPreview) and a ticker pass
--   NS.Preview.PLACEHOLDER               the placeholder triple, { "known", 20, 25 }
--
-- TEST MODE draws one placeholder on every enabled container through the real render path: the
-- range engine answers the placeholder for every token (NS.Range.SetSource), the ticker reads and
-- sends it like a live range, and the renderer shows each container whatever its visibility says,
-- a `nameplates` container through a stand-in and a container whose frame or plate is missing at its
-- screen point, each with the amber TestStrip. Every spell chip the live engine would ask about
-- (NS.Range.ChipAsks: the client names it and the character knows it) reads in range, and any other
-- chip no answer, as it does live (test-sim re-look 2026-12-14, TS-1); a band rule gets no answer, so
-- a rule band reads its fallback yards and the placeholder lands where it always did.
--
-- ONE OWNER OF THE SOURCE. Both modes reach the renderer through Refresh, never on their own: this
-- file listens for MODE_CHANGED, and modules/Sim.lua calls Refresh when its session starts and stops.
-- So the two can never leave a stale source behind. The two are never on together: each is refused
-- while the other is on (core/RangeMaster.lua, modules/Sim.lua's Refusal), so Kind's "a running sweep
-- wins" is only a tie-break.
--
-- Session state only: nothing here is stored, and nothing runs in combat (both modes are refused in
-- it and ended by it, while secure writes are still allowed).

NS.Preview = NS.Preview or {}
local Preview = NS.Preview

Preview.PLACEHOLDER = { "known", 20, 25 }

local PH = Preview.PLACEHOLDER
local placeholder = {
    Get = function() return PH[1], PH[2], PH[3] end,
    InSpell = function(id) return NS.Range.ChipAsks(id) or nil end,
    InRole = function() return nil end,
}

local current = nil   -- the source set now, or nil (live)
local drawnKind = nil

function Preview.SetTestMode(on, why)
    return NS.SetTestMode(on, why or "preview")
end

function Preview.Kind()
    if NS.Sim and NS.Sim.IsRunning and NS.Sim.IsRunning() then return "sim" end
    if NS.IsTestMode() then return "test" end
    return nil
end

local function sourceFor(kind)
    if kind == "sim" then return NS.Sim.Source end
    if kind == "test" then return placeholder end
    return nil
end

--- What the two modes say is drawn: the mode line (core/RangeMaster.lua) has told the log so.
local function modeKind()
    if NS.IsSimMode() then return "sim" end
    return NS.IsTestMode() and "test" or nil
end

--- Draw the preview Kind() names, if it is not the one drawn already. `said` true: the caller moves the
--- mode in the same breath (modules/Sim.lua), so its line names the drawing. The log hears of a
--- drawing here only when it is not the one the mode line named.
function Preview.Refresh(said)
    local kind = Preview.Kind()
    if kind == drawnKind then return end
    drawnKind = kind
    current = sourceFor(kind)
    NS.Range.SetSource(current)
    NS.Container.SetPreview(kind)
    NS.Ticker.Refresh()
    if said or not NS.State.debug or kind == modeKind() then return end
    NS.Debug("Mode", "drawing %s", kind or "live ranges")
end

local target = NS.NewBusTarget()
if target then
    target:RegisterMessage(NS.MSG.MODE_CHANGED, function() Preview.Refresh() end)
end
