local _, NS = ...
-- modules/Anchors_Screen.lua — the `screen` anchor (design spec 5.4): free on screen, at the stored
-- point on UIParent, dragged by LibKa0s-Widgets-1.0's drag strip while the displays are unlocked.
--
--   NS.Anchors.Screen.Place(inst, c)    the stored point on UIParent (also the frame anchor's
--                                       placement while its frame is missing)
--   NS.Anchors.Screen.DragStop(inst)    save where a drag left the frame (NS.CM.SetPosition)
--   NS.Anchors.Screen.Track(inst), Untrack(inst)   a container instance (never a per-plate one) is
--                                       placed or parked: its drag strip follows (modules/Anchors.lua)
--   NS.Anchors.Screen.Tagged(inst) -> boolean   its drag strip shows, carrying the preview's tag:
--                                       the display's preview marker (modules/Container.lua)
--   NS.Anchors.Screen.SetLift(inst, up, down)   a stand-in nameplate reaches `up` px over the root's
--                                       top and `down` px under its bottom (modules/Anchors_Mockplate.lua)
--   NS.Anchors.Screen.RefreshLift(inst) the root's laid-out size or an outside caption's reach moved
--                                       (`inst.captionLift` over the top, `inst.captionDrop` under the
--                                       bottom, modules/Container.lua): the extent follows, and the
--                                       strip is placed again while it or a preview strip shows
--                                       (out of combat)
--   NS.Anchors.Screen.Handle(inst) -> strip|nil   the drag strip, built (hidden) when it is not yet:
--                                       the preview strips dock beyond it (modules/Container.lua)
--
-- THE POSITION IS THE REGISTRY'S. A drag ends in StopMovingOrSizing, then the frame's first point is
-- read back (the client re-anchors a moved frame to the screen) and written through the container
-- registry's own writer, NS.CM.SetPosition, rounded to whole pixels; the coalesced apply that follows
-- places the frame from what was stored. A drag cannot start in combat.
--
-- THE STRIP (AuraMaster's drag strip: the display's name, then the help mark, a settings mark and a
-- close mark that disables the display, read ? settings close from LibKa0s v1.107.0, each mark with
-- its own tooltip, which the library opens above the strip) shows while `locked` is false (Master
-- controls, `/rm unlock`, the launcher) on every screen container, in combat too, and, while every
-- container shows unlocked out of combat (NS.Container.Unlocked), on every other container as well
-- (never a per-plate instance: a `nameplates` container wears it on its stand-in). Only a container
-- on the screen anchor drags; one held at its screen point while unlocked (a cursor or own-plate container,
-- modules/Anchors.lua) is on it, and a drag moves where it waits. One on a unit frame shows its name
-- muted and does not drag: it follows its frame. In Test mode the label ends in the TEST tag, in
-- Sim mode in the SIM tag, and while it shows so tagged the strip is the display's preview marker:
-- the renderer hides the TestStrip (preview-mode, *Where the strip sits*, the tagged drag handle,
-- v2.114.0), and puts it back the moment the strip hides.
-- `RefreshLock` follows the setting and the modes. The strip is built on its first show, or hidden
-- when a preview strip first needs it to dock on, and kept with the pooled frame. Without
-- LibKa0s-Widgets-1.0 (or a copy older than its place spec) a screen frame itself takes the drag.
--
-- WHERE THE STRIP SITS IS THE LIBRARY'S (LibKa0s#120, WidgetsDragHandle 18's place spec). The strip
-- is built with `place = { extent }`: the library centers it on the extent's top edge,
-- `DRAG_HANDLE.GAP` out, as wide as the extent or its own label and marks, whichever is wider, and
-- flips it, with the preview strips docked beyond it (`dock = "anchor"`, modules/Container.lua),
-- under the display when the stack would leave the screen's top. The EXTENT is the whole visible
-- block, not the root alone: an invisible child of the root, as wide as it, reaching over its top by
-- the higher of a stand-in nameplate's reach and an outside-top caption's (the strip clears both, as
-- the old lift did), and under its bottom by the lower pair's (a flipped strip clears an
-- outside-bottom caption or a stand-in below). No `grow`: a display has no growth direction (a fit
-- container grows around the stored point, which a drag rewrites to the corner the client picks, so
-- a side read from it would hop as the display crosses the screen's middle), so the strip stays on
-- top, today's side, and only the screen edge flips it. No `onDrop` and no `snap`: the drop stays
-- DragStop's (THE POSITION IS THE REGISTRY'S). Without `onDrop` the library places only on the
-- strip's show and hide and the extent's resize, so every move here calls `handle:Place()`: an
-- apply (Track: a drag's save, Reset position, a profile change, an appearance pass), a drag's stop,
-- a re-layout of the root (RefreshLift, out of combat and while the strip or a docked preview strip
-- shows; the extent's resize places it otherwise) and a label change. Hidden, the strip carries no
-- label: it is the slot a locked preview strip takes, as wide as the display or the bare marks.
-- One `openSettings` is the gear's click and every right-click (the strip, each mark and a docked
-- preview strip).

local Anchors = NS.Anchors
local Screen = {}
Anchors.Screen = Screen

local LAYERS = NS.Constants.LAYERS
local L = NS.L
local KW = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

local members = {}   -- [inst] = true: every instance placed on screen
local tracked = {}   -- [inst] = true: every container instance that may wear the strip

local function unlocked()
    return NS.GetSetting("locked") == false
end

--- Whether `inst` drags: placed on the screen anchor (beside a stand-in nameplate too).
local function draggable(inst) return inst.anchorMode == "screen" or inst.anchorMode == "mockplate" end

function Screen.Place(inst, c)
    local a, root = c.anchor, inst.frame
    root:ClearAllPoints()
    root:SetPoint(Anchors.Point(a.point), UIParent, Anchors.Point(a.relPoint), Anchors.Offset(a.x),
        Anchors.Offset(a.y))
end

local function round(v) return math.floor(v + 0.5) end

function Screen.DragStop(inst)
    if not inst.id then return end
    local point, _, relPoint, x, y = inst.frame:GetPoint(1)
    if not Anchors.POINTS[point] or type(x) ~= "number" or type(y) ~= "number" then return end
    if NS.Compat.IsSecret(x) or NS.Compat.IsSecret(y) then return end
    NS.CM.SetPosition(inst.id, point, Anchors.Point(relPoint, point), round(x), round(y))
    -- Released elsewhere on the screen: the stack's side is decided again now, not on the apply.
    local h = inst.dragHandle
    if h then h:Place() end
end

local function canDrag(inst) return draggable(inst) and not InCombatLockdown() end

--- `text` in the skin's color token `token` as a chat escape (LibKa0s Skin minor 19's `S.Escape`);
--- r, g, b only where the skin hands the text back plain, as the no-library facade always does.
local function tinted(text, token, r, g, b)
    local s = NS.Skin.Escape(token, text)
    if s ~= text then return s end
    return string.format("|cff%02x%02x%02x%s|r", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5),
        math.floor(b * 255 + 0.5), text)
end

--- The preview's tag ending the label: TEST in Test mode, SIM in Sim mode, else nil.
local function tag()
    if NS.IsSimMode and NS.IsSimMode() then return tinted(L["SIM"], "sem.info", 0.3, 0.8, 1) end
    if NS.IsTestMode and NS.IsTestMode() then return tinted(L["TEST"], "sem.warn", 1, 0.65, 0) end
    return nil
end

--- The strip's label: the display's name, muted while it does not drag, and the preview's tag.
local function label(inst)
    local c = inst.container
    local name = c and c.name or ""
    if not draggable(inst) then name = tinted(name, "text.muted", 0.6, 0.6, 0.6) end
    local t = tag()
    if t then name = name .. "  " .. t end
    return name
end

local MODE_LINE = {
    cursor    = L["Follows the cursor once the displays are locked. Drag to choose where it waits while unlocked."],
    nameplate = L["Sits on a nameplate once the displays are locked, where it sits on the preview nameplate now. Drag to move both; set how it attaches in its settings."],
    frame     = L["Sits on its unit frame, so it cannot be dragged. Set its offsets in its settings."],
}

--- What the strip does for this display, read on every hover.
local function howTo(inst)
    local c = inst.container
    local mode = c and c.anchor and c.anchor.mode
    if mode == "frame" and NS.Anchors.Frame.UsesCursor(c) then mode = "cursor" end
    if inst.anchorMode == "frame" then mode = "frame" end
    if inst.anchorMode == "mockplate" then mode = "nameplate" end
    return MODE_LINE[mode] or L["Drag to move. Lock the displays to hide this strip."]
end

local function nameOf(inst)
    return function() return inst.container and inst.container.name or L["Range display"] end
end

--- The settings mark: the Containers page on this display.
local function openSettings(inst)
    if not inst.id then return end
    if NS.ShowContainer then NS.ShowContainer(inst.id) end
    if NS.OpenOptionsPanel then NS.OpenOptionsPanel("containers") end
end

--- The close mark: this display disabled (its settings kept), said in chat.
local function disable(inst)
    local id, c = inst.id, inst.container
    if not (id and c) then return end
    if NS.CM.SetField(id, "enabled", false) then
        NS.Debug("Containers", "%s enabled = false (drag strip)", id)
        NS.Printf(L["%s disabled. Turn it back on with Enable on the Containers page."], c.name or "")
    end
end

--- Lay the extent over the root and whatever reaches past its edges (WHERE THE STRIP SITS): over
--- the top by the higher of the stand-in's and an outside-top caption's reach, under the bottom by
--- the lower pair's.
local function reachExtent(inst, ext)
    local up = math.max(inst.handleLift or 0, inst.captionLift or 0)
    local down = math.max(inst.handleDrop or 0, inst.captionDrop or 0)
    ext:ClearAllPoints()
    ext:SetPoint("BOTTOMLEFT", inst.frame, "BOTTOMLEFT", 0, -down)
    ext:SetPoint("TOPRIGHT", inst.frame, "TOPRIGHT", 0, up)
end

--- The extent the strip measures and sits on: the root's invisible child, built with the strip.
local function buildExtent(inst)
    local ext = CreateFrame("Frame", nil, inst.frame)
    ext:EnableMouse(false)
    inst.dragExtent = ext
    reachExtent(inst, ext)
    return ext
end

--- The strip, or (without the widget library or its place spec) nil: a screen frame then takes the
--- drag itself. No `onRightClick` (SRC-RM-01) and no `settings` function: `openSettings` is the
--- gear's click and every right-click (standalone-windows, *A right-click opens what the gear opens*).
local function buildHandle(inst)
    if not (KW and KW.DragHandle and KW.AnchorSide) then return nil end
    return KW.DragHandle(inst.frame, {
        owner = NS.name, label = "", moveFrame = inst.frame, helpIcon = NS.Icon("info"),
        place = { extent = inst.dragExtent or buildExtent(inst) },
        canDrag = function() return canDrag(inst) end, onDragStop = function() Screen.DragStop(inst) end,
        tooltip = { title = nameOf(inst), body = { function() return howTo(inst) end } },
        openSettings = function() openSettings(inst) end, settingsIcon = NS.Icon("settings"),
        settingsTooltip = { title = nameOf(inst), body = { L["Click to open this display's settings."] } },
        onClose = function() disable(inst) end, closeIcon = NS.Icon("close"),
        closeTooltip = { title = nameOf(inst),
            body = { L["Click to disable this display. Its settings are kept; turn Enable back on for it on the Containers page to bring it back."] } },
        level = LAYERS.LEVEL.HANDLE, ignoreParentAlpha = true,
    })
end

--- The strip, built hidden when it is not yet; nil without the library (WHERE THE STRIP SITS).
function Screen.Handle(inst)
    if inst.dragHandle == nil then inst.dragHandle = buildHandle(inst) or false end
    return inst.dragHandle or nil
end

--- Whether a preview strip docked on `inst`'s strip shows (modules/Container.lua's inst.strips).
local function stripShown(inst)
    for _, s in pairs(inst.strips or {}) do
        if s and s:IsShown() then return true end
    end
    return false
end

--- The extent follows the root and the reaches at once. The re-place (and its re-measure of the
--- width) runs only while something it places shows, and never in combat: the library's
--- OnSizeChanged watch on the extent places the stack then (anchoring, no re-measure), and a show
--- places it again (showHandle, Container's showStrips). A locked display's render resizes the root
--- on a text change, so this keeps Layout's hot path from measuring a hidden strip.
function Screen.RefreshLift(inst)
    local h = inst.dragHandle
    if not h then return end
    reachExtent(inst, inst.dragExtent)
    if InCombatLockdown() or not (h:IsShown() or stripShown(inst)) then return end
    h:Place()
end

local function px(v) return math.floor((tonumber(v) or 0) + 0.5) end

function Screen.SetLift(inst, up, down)
    up, down = px(up), px(down)
    if (inst.handleLift or 0) == up and (inst.handleDrop or 0) == down then return end
    inst.handleLift, inst.handleDrop = up, down
    Screen.RefreshLift(inst)
end

local function dragFrameItself(inst, on)
    local root = inst.frame
    root:EnableMouse(on)
    if not on then return end
    root:RegisterForDrag("LeftButton")
    root:SetScript("OnDragStart", function() if canDrag() then root:StartMoving() end end)
    root:SetScript("OnDragStop", function()
        root:StopMovingOrSizing()
        Screen.DragStop(inst)
    end)
end

--- Whether `inst` wears the strip now (THE STRIP, above).
local function wantsHandle(inst)
    if not (tracked[inst] and unlocked()) then return false end
    return draggable(inst) or NS.Container.Unlocked()
end

--- Show the strip while `on`, hide it otherwise.
local function showHandle(inst, on)
    local h = on and Screen.Handle(inst) or inst.dragHandle
    if not h then return dragFrameItself(inst, on and draggable(inst)) end
    -- Hidden, the strip is the slot a locked preview strip takes and gives it its width (the anchor
    -- dock: modules/Container.lua dockSpec). Its label is emptied, as it is built, so that width is
    -- the display's or the bare marks' (DRAG_HANDLE: about 116 px), whichever is wider, and never
    -- a name and tag left over from the last unlock (PS-RM review F1).
    h:SetLabel(on and label(inst) or "")
    if on then h:Show() else h:Hide() end
    -- Placed (and re-fitted to the label) on every apply and lock change: the root may have moved.
    h:Place()
    -- The preview's TestStrip follows: hidden while this strip is the marker (THE STRIP, above).
    if inst.RefreshStrips then inst:RefreshStrips() end
end

function Screen.Tagged(inst)
    local h = inst.dragHandle
    return h and h:IsShown() == true and tag() ~= nil or false
end

function Screen.Apply(inst, c)
    members[inst] = true
    inst:SetAnchorHidden(false)
    Screen.Place(inst, c)
    inst.frame:SetMovable(true)
    inst.frame:SetClampedToScreen(true)
end

function Screen.Detach(inst)
    members[inst] = nil
    if inst.dragHandle == nil then dragFrameItself(inst, false) end
    inst.frame:SetMovable(false)
    -- The clamp is the screen anchor's: a container on a plate, a frame or the cursor is not pinned.
    inst.frame:SetClampedToScreen(false)
end

--- A container instance placed (any mode): its strip follows. A per-plate instance wears none.
function Screen.Track(inst)
    if inst.plateToken then return end
    tracked[inst] = true
    local on = wantsHandle(inst)
    if on or inst.dragHandle then showHandle(inst, on) end
end

--- A container instance parked: its strip goes.
function Screen.Untrack(inst)
    tracked[inst] = nil
    if inst.dragHandle then showHandle(inst, false) end
end

function Screen.RefreshLock()
    for inst in pairs(tracked) do
        local on = wantsHandle(inst)
        if on or inst.dragHandle then showHandle(inst, on) end
    end
end

-- Suite seam (tests/test_anchors_screen.lua): the strip's two marks as its buttons call them.
function Screen.__marks(inst)
    return { settings = function() openSettings(inst) end, close = function() disable(inst) end }
end

function Screen.__reset()
    for inst in pairs(members) do members[inst] = nil end
    for inst in pairs(tracked) do tracked[inst] = nil end
end

Anchors.Register("screen", Screen)
