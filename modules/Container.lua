local _, NS = ...
-- modules/Container.lua — the renderer (design spec 5.3): one pooled instance per enabled container,
-- its elements laid out by `elements.order`, painted from the shared band sets.
--
--   NS.Container.Acquire(id) -> inst     the live instance of container `id`, applied from its
--                                        settings now (a live id hands back the same instance)
--   inst:Render(state, minYd, maxYd, spellResults)   draw one range triple (NS.Range.Get's), the
--                                        spell answers indexed as the element's list
--   inst:Update(state, minYd, maxYd)     ask the spell answers, then Render
--   inst:Release()                       back to the pool: hidden, its watch dropped, nothing remembered
--   inst.bandIndex                       the band drawn: an index, "unknown", or "none" (no unit)
--   NS.Container.ForEach(fn)             fn(inst) for every live instance
--   NS.Container.UnitChanged(unit)       a different unit sits behind `unit`: its instances forget
--                                        what they drew, so the next render paints everything
--   NS.Container.Get(id), Sync(), Repaint(), StandDown()
--   NS.Container.AcquirePlate(id, token) -> inst   the instance of `nameplates` container `id` on
--                                        the plate behind `token` (modules/Anchors_Nameplate.lua
--                                        decides which plates get one), applied now
--   NS.Container.ReleasePlate(id, token), GetPlate(id, token), ForEachPlate(fn(inst, id, token))
--   inst:SetAnchorHidden(hidden)         the anchor's say: hidden while its frame or plate is missing
--   inst:RefreshStrips()                 the drag strip showed or hid, or the root came onto or off
--                                        a nameplate: the preview strips follow
--                                        (modules/Anchors_Nameplate.lua)
--   NS.Container.SetPreview(kind|nil)    Test mode ("test") or Sim mode ("sim") draws, or neither
--                                        (modules/Preview.lua is its one caller)
--   NS.Container.RefreshVisibility()     ask every instance's visibility again (the combat edge,
--                                        the General visibility and Master opacity rows)
--   NS.Container.RefreshLock()           the `locked` setting moved: unlocked shows every container
--   NS.Container.Unlocked() -> boolean   the displays are unlocked out of combat (every one shows,
--                                        every one wears its drag strip, modules/Anchors*.lua)
--
-- WHO DRIVES IT. CONTAINERS_CHANGED (modules/ContainerManager.lua, coalesced to the next frame and
-- held through combat) runs Sync: an instance for every enabled container, back to the pool for a
-- deleted or disabled one. BANDSETS_CHANGED runs Repaint, and so does ANCHORS_CHANGED (modules/Range.lua:
-- a band rule's anchor spell or its range moved). RANGE_UPDATED (modules/Ticker.lua, only on
-- change) reaches the instances watching that unit and no other: the cost scales with units read,
-- never with a per-container query. A skin change (the owner's OnLooksChanged) asks ContainerManager
-- for an apply (NS.CM.RequestApply), so the HUD face follows the skin on the next frame, and a change
-- that lands in combat (EllesmereUI repainting, a media registration) waits for the leave edge like
-- every other apply: nothing here is placed in combat.
--
-- A NEW UNIT BEHIND THE TOKEN. A retarget, a new focus, a mouseover, the player's pet, a plate token
-- handed to a new plate and a reaction change (core/RangeMaster.lua's unitChanged) run UnitChanged
-- here, then NS.Ticker.Changed, which sends the token's triple even when the bracket is the same. So
-- the band set is resolved again for the new unit's reaction (bandSetFriendly), the class color is
-- the new unit's, and every spell chip is asked again, whatever the bracket did.
--
-- SPELL CHIPS ARE ASKED EVERY READ. A spell's range edge can fall inside one LibRangeCheck bracket
-- (a 30 yd spell inside 28 to 35), where the triple never moves and RANGE_UPDATED never goes out.
-- The ticker's OnSteady hook reaches the instances on the unit read, and one with chips asks each
-- chip again and renders only when an answer moved. An instance without chips does nothing there.
--
-- PAINT ONLY WHAT CHANGED. A render recolors the border, the fill and every element only when the
-- band index or the band set differs from the last one drawn, and an element sets its text only when
-- the string differs (modules/Elements_*.lua). A render inside one band with the same figure touches
-- no region at all. The layout runs on an apply and when a cell's width moved.
--
-- THE POOL is LibKa0s-Pool-1.0's keyed shape (core/PoolSetup.lua), keyed by container id. The library
-- deliberately has no per-object release, and a renderer needs one (a deleted container, and plan
-- Task 6's recycled nameplate), so releaseKeyed below parks one object on the documented plain
-- `{ free, active }` shape, exactly as the library's ReleaseAllKeyed parks each.
--
-- PER-PLATE INSTANCES. A `nameplates` container has no single instance: it owns one per eligible
-- plate, from a second keyed pool keyed "<id>|<token>", each watching its plate token. Which plates
-- get one is the plate anchors' call (modules/Anchors_Nameplate.lua, NS.Plates); this file only
-- builds, applies and parks them, so it stays the one owner of every instance. A plate arrives and
-- goes in combat, so a plate instance is the one instance built or parked in combat: it is this
-- addon's own frame, anchored to a nameplate, which is no secure frame.
--
-- PLACEMENT is NS.Anchors.Apply (modules/Anchors.lua), which picks the mode and may hide the
-- instance (SetAnchorHidden) while the frame or plate it belongs on is missing. Every frame here is
-- this addon's own and none is protected, and an apply of a container never runs in combat: Sync is
-- reached only through CONTAINERS_CHANGED, which ContainerManager holds to PLAYER_REGEN_ENABLED (the
-- skin's re-apply included). A shown-state change is told to the anchors (NS.Anchors.ShownChanged),
-- so the cursor follow runs only while a cursor container is shown.
--
-- SHOWN OR HIDDEN is the anchor's say first (SetAnchorHidden), then NS.Visibility.Evaluate
-- (modules/Visibility.lua: the Master controls' General visibility, the container's combat, reaction
-- and no-unit rules), whose opacity multiplies the layout's. Both are asked on every render, and again
-- over every instance on the combat edge and on a master row's write (RefreshVisibility). A render of
-- a hidden instance stops there, so it paints nothing and plays nothing.
--
-- THE PREVIEW MODES (modules/Preview.lua) draw through this same path, from NS.Range's fake source.
-- While one runs every instance shows whatever its visibility says, an instance whose anchor hides
-- it (a missing frame, no plate) is placed at its screen point instead (NS.Anchors.Screen.Place),
-- and a `nameplates` container gets one stand-in instance of its own (the main pool, keyed by its
-- id) so it has a placeholder with no plate on screen; the stand-in fades out and goes when the
-- preview ends (THE FADE). Each instance wears LibKa0s-Widgets' TestStrip while a preview runs
-- (preview-mode: amber for Test mode, cyan for Sim mode), built on first use and kept with the
-- frame. A container instance's strip docks beyond its drag strip (`dock = "anchor"`, LibKa0s#120:
-- built hidden for it if need be, and while that is hidden the TestStrip takes its slot on the
-- display's top edge, both flipped under it at the screen's top; modules/Anchors_Screen.lua, WHERE
-- THE STRIP SITS). A per-plate instance wears no drag strip, so its TestStrip docks on its own top
-- edge (`dock = "hud"`, lifted over an outside-top caption). A preview never runs in combat
-- (refused in it, ended by it), so the stand-ins are built out of combat. When a preview ends, a
-- root that fades out keeps the ended preview's strip (`inst.trail`, set in setShown) until its
-- real Hide, so the placeholder never fades out bare; a live show mid-fade takes it off at once,
-- and a park hides it.
--
-- A ROOT ON A NAMEPLATE CANNOT BE MEASURED (the client refuses GetTop and its kin on a region
-- anchored to a nameplate). Both docks measure the display to flip the strip near the screen's top,
-- and a refused read answers nil (the HUD dock from LibKa0s-Widgets minor 28, v1.106.0,
-- RangeMaster#17; the anchor dock from WidgetsDragPlace 1), so a strip on a root riding a plate sits
-- on its top edge, unflipped, and raises nothing.
--
-- WHILE ITS DRAG STRIP SHOWS TAGGED, a display wears no TestStrip: the drag strip's TEST or SIM tag
-- is its preview marker (preview-mode, *Where the strip sits*, v2.114.0; NS.Anchors.Screen.Tagged).
-- The TestStrip shows again the moment the drag strip hides while the preview still draws.
--
-- UNLOCKED SHOWS EVERY CONTAINER TOO, out of combat, so each can be found and placed: the same rule
-- as a preview (no visibility rule asked, a missing frame or plate at its screen point, a
-- `nameplates` container through its stand-in), but on the live range. A container whose unit is not
-- there draws the preview's placeholder triple (NS.Preview.PLACEHOLDER) so it is not an empty box; it
-- keeps "none" as its state, so the combat edge, which ends this (as it ends a preview), hides it on
-- its own rules, and a placeholder plays no band sound. No preview strip is worn.
--
-- THE CAPTION (`label`) NAMES THE DISPLAY and is no element: it is not in `elements.order`, cannot be
-- dragged, and draws no range. One FontString on the overlay, built on first use; its text is the
-- stored `label.text`, else the container's name, read on every apply, so a rename (NS.CM.Rename asks
-- for one) shows on the next frame. Instance:Layout places it on its side of the elements' block
-- (top, bottom, left or right, `label.gap` px off it) INSIDE the root, so the root's size includes it
-- and the strips docked on the root's top edge clear it; a fixed-size container keeps its box and the
-- caption goes inside it with the elements. An OUTSIDE position ("outsideTop" ...) anchors it on the
-- root's edge, `gap` px off it, beyond the border and the background, and the root keeps the elements'
-- size; an outside-top caption lifts the drag strip and the preview strips by its height and gap
-- (`inst.captionLift`, its laid-out size: nothing is measured, so a root on a nameplate is safe), and
-- an outside-bottom one keeps a flipped strip clear under it the same way (`inst.captionDrop`). Its
-- color is read in Paint, as an element's is.
--
-- THE FADE (standalone-windows' *Fading in and out*; LibKa0s#98, LibKa0s v1.134.0). A screen
-- container's root is a HUD display: every show and hide the visibility rules, a preview, the unlock
-- or an apply make goes through LibKa0s-Widgets-1.0's fader (setShown), at the General > Window
-- tab's speed (the profile's `general`, registered by core/RangeMaster.lua). The resting alpha is
-- the instance's opacity (the layout's times the visibility's), read by the fader at every step, and
-- a write of it while a fade runs is left to the fade. `inst.shown` is the LOGICAL state: false from
-- the start of a fade-out. A per-plate instance is a pooled frame that comes and goes with its plate
-- (C8 of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER): it shows and hides at once,
-- like every root without the library. A parked root finishes its fade first (Instance:Hide). A
-- preview's strip rides the fade-out that ends it (THE PREVIEW MODES). A `nameplates` stand-in fades
-- out too when its preview or the unlock ends, and is parked at its root's real Hide (leave, the
-- root's OnHide); a show-all starting again mid-fade takes it back. A container the player disables
-- or deletes, and the stand-down, still park at once.
--
-- BAND SOUNDS (modules/Sounds.lua) hear every shown render's band and every steady read of a shown
-- instance's unit; a unit change forgets the instance's sound state (UnitChanged), as does a preview
-- starting or ending.

NS.Container = NS.Container or {}
local Container = NS.Container

local Perf = NS.Perf
local LAYERS = NS.Constants.LAYERS
local Style = NS.Style
local Pool = NS.Pool
local E = NS.Elements

local ELEMENT = { number = E.Number, text = E.Text, indicator = E.Indicator, spells = E.Spells }

local KW = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local L = NS.L

local pool = Pool.NewKeyed()
local platePool = Pool.NewKeyed()   -- the per-plate instances, keyed "<id>|<token>"
local byUnit = {}   -- [unit] = { [inst] = true }: the RANGE_UPDATED fan-out
local NO_SPELLS = {}
local preview      -- nil, "test" or "sim": the preview drawing (SetPreview)
local ending       -- the preview SetPreview is ending, while its restage runs (nil otherwise)
local unlockShow = false   -- unlocked and out of combat: every container shows (RefreshLock)
local dockHudStrips     -- defined with the strips below; Layout calls it for HUD-docked strips
local showStrips       -- defined with the strips below; setShown calls it for a trailing strip

--- Whether every container shows whatever its rules say: a preview runs, or the displays are
--- unlocked out of combat.
local function showsAll() return preview ~= nil or unlockShow end
local STRIP_KINDS = { "test", "sim" }

local Instance = {}
local InstanceMT = { __index = Instance }

-- The pool's Acquire calls Show and its release calls Hide (core/PoolSetup.lua). Show does nothing:
-- the root is built hidden and the first render's visibility shows it, through the fader. Hide is the
-- park: a fade still running finishes first, so no fade runs on a recycled frame.
function Instance.Show() end
function Instance:Hide()
    if self.fader then self.fader:Finish() end
    self.frame:Hide()
end

-- ---------------------------------------------------------------------------
-- Building
-- ---------------------------------------------------------------------------

local function layer(root, offset)
    local f = CreateFrame("Frame", nil, root)
    f:SetAllPoints(root)
    Style.Stack(f, root, offset)
    return f
end

local nextSlot = 0   -- the last per-instance level slot handed out (1..LAYERS.LEVEL.SLOTS, cycling)

--- One pooled instance: the root at its own base level (a pooled instance keeps it), then the fill,
--- the border and the overlay as levels over it (core/Constants.lua LAYERS).
local function newInstance()
    local root = CreateFrame("Frame", nil, UIParent)
    -- Built hidden: its first show is the visibility's, so it fades in like every later one.
    root:Hide()
    root:SetFrameStrata(LAYERS.STRATA.HUD)
    local LV = LAYERS.LEVEL
    nextSlot = nextSlot % LV.SLOTS + 1
    local slotLevel = LV.BASE + nextSlot * LV.STRIDE
    Style.Stack(root, UIParent, slotLevel)
    local fill = layer(root, LAYERS.LEVEL.FILL)
    local bg = fill:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(fill)
    local borderFrame = layer(root, LAYERS.LEVEL.BORDER)
    return setmetatable({
        frame = root, fill = fill, background = bg, overlay = layer(root, LAYERS.LEVEL.OVERLAY),
        border = { frame = borderFrame, strips = Style.NewEdges(borderFrame, "BORDER") },
        elements = {}, layout = {}, ctx = {}, spells = {}, spellCount = 0, seen = {},
        slotLevel = slotLevel,
    }, InstanceMT)
end

-- ---------------------------------------------------------------------------
-- Watching
-- ---------------------------------------------------------------------------

local function unwatch(inst)
    local unit = inst.unit
    if not unit then return end
    local set = byUnit[unit]
    if set then set[inst] = nil end
    inst.unit = nil
    NS.Ticker.Unwatch(unit)
end

--- Watch `unit`. Answers false when the instance already watched it. The watch reads the unit at
--- once, so the instance hears its first RANGE_UPDATED inside this call.
local function watch(inst, unit)
    if inst.unit == unit then return false end
    unwatch(inst)
    inst.unit = unit
    local set = byUnit[unit]
    if not set then
        set = {}
        byUnit[unit] = set
    end
    set[inst] = true
    NS.Ticker.Watch(unit)
    return true
end

-- ---------------------------------------------------------------------------
-- Applying
-- ---------------------------------------------------------------------------

--- The anchors place it (modules/Anchors.lua); without them, at its stored point on UIParent.
local function place(inst, c)
    if NS.Anchors and NS.Anchors.Apply then return NS.Anchors.Apply(inst, c) end
    local a, root = c.anchor, inst.frame
    root:ClearAllPoints()
    root:SetPoint(a.point or "CENTER", UIParent, a.relPoint or "CENTER", tonumber(a.x) or 0, tonumber(a.y) or 0)
end

--- The opacity a fade-in ends at and a fade-out puts back: the instance's own (THE FADE).
local function restingAlpha(inst) return inst.alpha or inst.baseAlpha or 1 end

--- The root's fader, or nil where the root shows and hides at once: a per-plate instance, or no
--- library (THE FADE). Attached on first use; it keeps its instance across the pool.
local function faderOf(inst)
    if inst.plateToken or not (KW and KW.Fader) then return nil end
    if not inst.fader then
        inst.fader = KW.Fader(inst.frame, { owner = NS.name, host = inst, alpha = restingAlpha })
    end
    return inst.fader
end

--- Remember what hides this instance (nil: it shows), for the log and the report. Written on a change
--- only: Lua gives an absent key a slot even for a nil.
local function setWhy(inst, why)
    if inst.why ~= why then inst.why = why end
end

--- Show or hide the root (through its fader), and tell the anchors when that changed. A root that
--- starts fading out as a preview ends keeps that preview's strip (`inst.trail`) until its real Hide;
--- any later show takes it off at once (THE FADE).
local function setShown(inst, show)
    if show == inst.shown then return end
    inst.shown = show
    local fd = faderOf(inst)
    if fd then
        fd:SetShown(show)
    elseif show then
        inst.frame:Show()
    else
        inst.frame:Hide()
    end
    local trail = not show and ending and fd and fd:IsFading() == "out" and ending or nil
    if trail ~= inst.trail then
        inst.trail = trail
        showStrips(inst)
    end
    local A = NS.Anchors
    if A and A.ShownChanged then A.ShownChanged(inst) end
end

--- Put `v` on the root, unless a fade runs: a fade-in reads the resting alpha at every step, and a
--- fade-out puts it back when it ends.
local function paintAlpha(inst, v)
    local fd = inst.fader
    if fd and fd:IsFading() then return end
    inst.frame:SetAlpha(v)
end

--- The root's opacity: the layout's, times the visibility's (`a`). Set only when it moved.
local function setAlpha(inst, a)
    local v = (inst.baseAlpha or 1) * (a or 1)
    if v == inst.alpha then return end
    inst.alpha = v
    paintAlpha(inst, v)
end

--- The root's level over UIParent's: the container's own Frame level (1 to SLOTS, a STRIDE apart
--- from FLOOR, so 1 is the lowest) when it set one, else the slot this instance took when it was
--- built (0, Auto).
local function levelOffset(inst, c)
    local LV = LAYERS.LEVEL
    local n = math.floor(tonumber(c.anchor.level) or 0)
    if n >= 1 and n <= LV.SLOTS then return LV.FLOOR + (n - 1) * LV.STRIDE end
    return inst.slotLevel
end

--- Seat the root at its level and every layer over it again. The client resets a frame's level, and
--- its children's, when its strata is written (EllesmereUINameplates relies on it: its
--- EUI_Nameplates_Cast.lua re-seats its cast art after every strata change), so the ladder is laid
--- again after each write: the root, the fill, the border, the overlay, each element's frame over
--- the overlay, and the drag strip (LibKa0s-Widgets' ApplyLevel, its offset over the root).
local function restack(inst, c)
    local root, LV = inst.frame, LAYERS.LEVEL
    Style.Stack(root, UIParent, levelOffset(inst, c))
    Style.Stack(inst.fill, root, LV.FILL)
    Style.Stack(inst.border.frame, root, LV.BORDER)
    Style.Stack(inst.overlay, root, LV.OVERLAY)
    for _, el in pairs(inst.elements) do Style.Stack(el.frame, inst.overlay, LV.ELEMENT) end
    -- The drag strip's extent sits level with the root: the strips docked on it take its level + 5.
    if inst.dragExtent then Style.Stack(inst.dragExtent, root, 0) end
    local h = inst.dragHandle
    if h and type(h.ApplyLevel) == "function" then pcall(h.ApplyLevel, h) end
end

local function applyFrame(inst, c)
    local root, lay = inst.frame, c.layout
    -- Only the values the Frame strata row offers (settings/Containers.lua, read at call time): a
    -- hand-edited DIALOG or higher is no HUD tier and falls back (frame-layering-§1).
    local V = NS.ContainerValues
    local strata = c.anchor.strata
    root:SetFrameStrata(V and V.STRATA and V.STRATA[strata] and strata or LAYERS.STRATA.HUD)
    restack(inst, c)
    -- The container's own scale inside the Master controls' Master scale.
    inst.appliedScale = (tonumber(lay.scale) or 1) * (tonumber(NS.GetSetting("scale")) or 1)
    root:SetScale(inst.appliedScale)
    inst.baseAlpha, inst.alpha = tonumber(lay.alpha) or 1, nil
    paintAlpha(inst, inst.baseAlpha)
    Style.Border(inst.border, c.frame.border)
    inst.background:SetShown(c.frame.background.enabled and true or false)
    place(inst, c)
end

--- Build the enabled elements this frame does not have yet, style them, and hide the rest.
local function applyElements(inst, c)
    -- The chips this character shows, resolved once per apply (NS.CM.SpellChips): the stored list,
    -- else the logged-in class's seeds. The per-tick reads use this, never the resolver.
    inst.chipList = NS.CM.SpellChips(c)
    for name, mod in pairs(ELEMENT) do
        local cfg, el = c.elements[name], inst.elements[name]
        if type(cfg) == "table" and cfg.enabled then
            if not el then
                el = mod.Build(inst)
                inst.elements[name] = el
            end
            mod.Style(el, cfg, c)
            el.on = true
            el.frame:Show()
        elseif el then
            el.on = false
            el.frame:Hide()
        end
    end
    -- One line (NS.Elements.Number.Joins): the number writes the band's label too, so the text
    -- element draws nothing and takes no cell.
    local tx = inst.elements.text
    if tx and tx.on and E.Number.Joins(c) then
        tx.on = false
        tx.frame:Hide()
    end
end

--- The caption's text: the stored one, else the container's name (blank or spaces read as unset).
local function captionText(c)
    local own = c.label.text
    if type(own) == "string" and own:match("%S") then return own end
    return type(c.name) == "string" and c.name or ""
end

--- Build (on first use), style and measure the caption, or hide it while `label.enabled` is off.
local function applyCaption(inst, c)
    local lab, cap = c.label, inst.caption
    if not (type(lab) == "table" and lab.enabled) then
        if cap then
            cap.on = false
            cap.fs:Hide()
        end
        return
    end
    if not cap then
        cap = { fs = inst.overlay:CreateFontString(nil, "OVERLAY") }
        inst.caption = cap
    end
    local size = Style.Font(cap.fs, lab)
    local text = captionText(c)
    cap.text, cap.size = text, size
    cap.fs:SetText(text)
    cap.w = Style.TextWidth(cap.fs, text, size)
    cap.h = cap.w > 0 and size or 0
    cap.on = cap.w > 0
    if cap.on then cap.fs:Show() else cap.fs:Hide() end
end

--- Forget what was drawn, so the next render paints everything.
function Instance:Invalidate()
    self.bandIndex, self.setId, self.layoutDirty = nil, nil, true
end

--- Draw the last triple again (or the unit's current one).
function Instance:Rerender()
    if self.state == nil then return self:Update(NS.Range.Get(self.unit)) end
    return self:Update(self.state, self.lo, self.hi)
end

--- Take container `c`'s settings (id `id`) and draw from them. A plate instance watches its plate's
--- token, every other its container's unit.
function Instance:Apply(id, c)
    self.id, self.container = id, c
    self.applying = true
    applyFrame(self, c)
    applyElements(self, c)
    applyCaption(self, c)
    self.applying = nil
    self:Invalidate()
    if not watch(self, self.plateToken or c.unit) then self:Rerender() end
end

--- The anchor's say on whether this instance may show: hidden while the frame or plate it belongs on
--- is missing. Shown again, it draws its unit's range from scratch (outside an apply, which draws on
--- its own).
function Instance:SetAnchorHidden(hidden)
    hidden = hidden and true or false
    if (self.anchorHidden or false) == hidden then return end
    self.anchorHidden = hidden
    if hidden and showsAll() and self.container then
        -- A preview shows it anyway, at its screen point (the frame or plate it belongs on is missing).
        return NS.Anchors.Screen.Place(self, self.container)
    end
    if hidden then
        setWhy(self, "anchor")
        setShown(self, false)
        if NS.State.debug then NS.Trace.Shown(self) end
        return
    end
    if self.applying or not self.container then return end
    self:Invalidate()
    self:Rerender()
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

--- The enabled, sized elements in `elements.order`, each once, into inst.layout's cells.
local function collect(inst, c)
    local cells, seen, n = inst.layout, inst.seen, 0
    for k in pairs(seen) do seen[k] = nil end
    for _, name in ipairs(c.elements.order or {}) do
        local el = inst.elements[name]
        if not seen[name] and el and el.on and el.w > 0 then
            seen[name] = true
            n = n + 1
            local cell = cells[n] or {}
            cells[n] = cell
            cell.name, cell.el, cell.w, cell.h = name, el, el.w, el.h
        end
    end
    for i = #cells, n + 1, -1 do cells[i] = nil end
    return cells, n
end

--- A fixed size's side: the stored number, at least 1 px (the template's while it is not a number).
local function side(v, fallback)
    v = tonumber(v) or fallback
    return v >= 1 and v or 1
end

--- A stored `label.position` as its side and whether the caption sits outside the root. The plain
--- sides ("top", ...) are inside (what M7 stored, so no stored value moves); "outsideTop" ... are
--- outside. Anything else reads as inside top.
local OUTSIDE_SIDES = { outsideTop = "top", outsideBottom = "bottom", outsideLeft = "left", outsideRight = "right" }
local INSIDE_SIDES = { top = true, bottom = true, left = true, right = true }
local function captionSide(pos)
    if OUTSIDE_SIDES[pos] then return OUTSIDE_SIDES[pos], true end
    if INSIDE_SIDES[pos] then return pos, false end
    return "top", false
end
Container.CaptionSide = captionSide

-- An outside caption's anchor on the root, per side (and alignment for top / bottom): the caption's
-- point, the root's point, and the gap's sign along x and y.
local OUTSIDE_ANCHOR = {
    top    = { left = { "BOTTOMLEFT", "TOPLEFT" }, center = { "BOTTOM", "TOP" },
               right = { "BOTTOMRIGHT", "TOPRIGHT" }, dx = 0, dy = 1 },
    bottom = { left = { "TOPLEFT", "BOTTOMLEFT" }, center = { "TOP", "BOTTOM" },
               right = { "TOPRIGHT", "BOTTOMRIGHT" }, dx = 0, dy = -1 },
    left   = { center = { "RIGHT", "LEFT" }, dx = -1, dy = 0 },
    right  = { center = { "LEFT", "RIGHT" }, dx = 1, dy = 0 },
}

--- An outside caption: anchored on the root's edge, `gap` px off it, and no part of the root's size
--- (the border and the background stay the elements'). Keeps its anchor on `cap` (`point`, `rel`,
--- `ox`, `oy`) and how far it reaches over the root's top (`lift`) or under its bottom (`drop`): the
--- strips clear it, on top or flipped under (modules/Anchors_Screen.lua's extent).
local function outsideCaption(cap, lab, where)
    local g = math.max(tonumber(lab.gap) or 0, 0)
    local a = OUTSIDE_ANCHOR[where]
    local pair = (where == "top" or where == "bottom") and a[lab.align] or a.center
    cap.outside, cap.point, cap.rel, cap.ox, cap.oy = true, pair[1], pair[2], a.dx * g, a.dy * g
    cap.lift = where == "top" and (g + cap.h) or 0
    cap.drop = where == "bottom" and (g + cap.h) or 0
end

--- The caption beside the cells' block (`bw` x `bh`): answers the block's offset inside the content
--- and the content's size, and keeps the caption's own offset and anchor point on `cap`. Top and
--- bottom center the block across the wider of the two; left and right center both down. An outside
--- caption takes no room in the content (outsideCaption).
--- `room` split by `align`: nothing before the block (left), all of it (right), half (center).
local function alignOff(room, align)
    if align == "left" then return 0 end
    if align == "right" then return room end
    return room / 2
end

local function captionBox(cap, lab, bw, bh, hasCells, align)
    if cap then cap.outside, cap.lift, cap.drop = false, 0, 0 end
    if not (cap and cap.on) then return 0, 0, bw, bh end
    local where, outside = captionSide(lab.position)
    if outside then
        outsideCaption(cap, lab, where)
        return 0, 0, bw, bh
    end
    local g = hasCells and math.max(tonumber(lab.gap) or 0, 0) or 0
    if where == "left" or where == "right" then
        local cw, ch = cap.w + g + bw, math.max(cap.h, bh)
        cap.y = (ch - cap.h) / 2
        if where == "left" then
            -- Hugging the elements: its right edge sits `gap` px before the block.
            cap.point, cap.x = "TOPRIGHT", cap.w
            return cap.w + g, (ch - bh) / 2, cw, ch
        end
        cap.point, cap.x = "TOPLEFT", bw + g
        return 0, (ch - bh) / 2, cw, ch
    end
    local cw, ch = math.max(cap.w, bw), cap.h + g + bh
    local capAlign = lab.align
    if capAlign == "left" then
        cap.point, cap.x = "TOPLEFT", 0
    elseif capAlign == "right" then
        cap.point, cap.x = "TOPRIGHT", cw
    else
        cap.point, cap.x = "TOP", cw / 2
    end
    if where == "bottom" then
        cap.y = bh + g
        return alignOff(cw - bw, align), 0, cw, ch
    end
    cap.y = 0
    return alignOff(cw - bw, align), cap.h + g, cw, ch
end

--- The cells along the main axis from 0, `gap` apart, each centered across the block: answers the
--- block's width and height (before the caption and the padding).
local function placeCells(cells, n, row, gap)
    local cross = 0
    for i = 1, n do cross = math.max(cross, row and cells[i].h or cells[i].w) end
    local pos = 0
    for i = 1, n do
        local cell = cells[i]
        if row then
            cell.x, cell.y, pos = pos, (cross - cell.h) / 2, pos + cell.w + gap
        else
            cell.x, cell.y, pos = (cross - cell.w) / 2, pos, pos + cell.h + gap
        end
    end
    local main = n > 0 and (pos - gap) or 0
    if row then return main, cross end
    return cross, main
end

--- The root's size and the content's offset in it: the content's own size ("fit"), or the stored box
--- with the content aligned across it and centered down it ("fixed").
local function fixedBox(lay, w, h)
    if lay.sizing ~= "fixed" then return 0, 0, w, h end
    local T = NS.CONTAINER_TEMPLATE.layout
    local fw, fh = side(lay.width, T.width), side(lay.height, T.height)
    return alignOff(fw - w, lay.align), (fh - h) / 2, fw, fh
end

--- Size and anchor every cell's frame at its place, shifted by the fixed box's offset.
local function pinCells(inst, cells, n, dx, dy)
    for i = 1, n do
        local cell = cells[i]
        local f = cell.el.frame
        f:SetSize(cell.w, cell.h)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", inst.frame, "TOPLEFT", cell.x + dx, -(cell.y + dy))
    end
end

--- Anchor the caption: on the root's edge when outside, else at its place inside the padding.
local function pinCaption(inst, cap, pad, dx, dy)
    if not (cap and cap.on) then return end
    cap.fs:ClearAllPoints()
    if cap.outside then
        cap.fs:SetPoint(cap.point, inst.frame, cap.rel, cap.ox, cap.oy)
    else
        cap.fs:SetPoint(cap.point, inst.frame, "TOPLEFT", pad + cap.x + dx, -(pad + cap.y + dy))
    end
end

--- How far an outside caption reaches over the root's top (lift) and under its bottom (drop).
local function captionReach(cap)
    if not (cap and cap.on) then return 0, 0 end
    return cap.lift or 0, cap.drop or 0
end

--- An outside caption reaches past the root's top (or bottom): the strips are kept clear of it (no
--- measure: the reach is the caption's own laid-out size). A new reach or a new size (`resized`)
--- places the drag strip and the TestStrip beyond it again (Screen.RefreshLift: the extent, then
--- Place).
local function refreshReach(inst, cap, resized)
    local lift, drop = captionReach(cap)
    local reach = lift ~= (inst.captionLift or 0) or drop ~= (inst.captionDrop or 0)
    inst.captionLift, inst.captionDrop = lift, drop
    -- HUD-docked strips (a per-plate instance's, or any without the library's place spec, whose
    -- handle is false) take the new gap; strips docked on the drag strip follow its extent.
    if reach and (inst.plateToken or not inst.dragHandle) then dockHudStrips(inst) end
    if inst.plateToken or not (reach or resized) then return end
    local S = NS.Anchors and NS.Anchors.Screen
    if S and S.RefreshLift then S.RefreshLift(inst) end
end

--- Place the cells along the main axis, centered across it, the caption on its side of them, all
--- inside the padding, and size the root: to that content (`layout.sizing` "fit"), or at
--- `layout.width` x `layout.height` with the content centered in it ("fixed"; content larger than the
--- box overflows it evenly on both sides). The caption is anchored by the point its alignment names
--- and keeps its own drawn width, so a measure that ran short never truncates it.
function Instance:Layout()
    self.layoutDirty = false
    local c = self.container
    local lay = c.layout
    local pad, gap = tonumber(lay.padding) or 0, tonumber(lay.spacing) or 0
    local cells, n = collect(self, c)
    local bw, bh = placeCells(cells, n, lay.direction ~= "column", gap)
    local cap = self.caption
    local ex, ey, cw, ch = captionBox(cap, c.label, bw, bh, n > 0, lay.align)
    for i = 1, n do
        local cell = cells[i]
        cell.x, cell.y = cell.x + pad + ex, cell.y + pad + ey
    end
    local dx, dy, w, h = fixedBox(lay, cw + pad * 2, ch + pad * 2)
    pinCells(self, cells, n, dx, dy)
    pinCaption(self, cap, pad, dx, dy)
    local resized = w ~= self.width or h ~= self.height
    self.width, self.height = w, h
    self.frame:SetSize(w, h)
    refreshReach(self, cap, resized)
    -- Beside a stand-in nameplate (unlocked), the drag strip's lift over it follows the new size.
    if self.anchorMode == "mockplate" then NS.Anchors.Mockplate.Relaid(self) end
end

-- ---------------------------------------------------------------------------
-- Rendering
-- ---------------------------------------------------------------------------

--- A stored opacity factor clamped to [0, 1]; anything not a number reads as 1.
local function clamp01(v)
    local k = tonumber(v) or 1
    if k < 0 then return 0 end
    if k > 1 then return 1 end
    return k
end

--- The root's own colors: the border (times its opacity) and the fill (a band fill at its band
--- opacity).
local function paintFrame(inst, c, ctx)
    local bd, bg = c.frame.border, c.frame.background
    if inst.border.shown then
        local r, g, b, a = Style.Color(bd.colorMode, bd.color, ctx, "frameColor", Style.SkinColor(bd, "bar.border"))
        Style.PaintBorder(inst.border, r, g, b, a * clamp01(bd.alpha))
    end
    if bg.enabled then
        local r, g, b, a = Style.Color(bg.colorMode, bg.color, ctx, "frameColor", Style.SkinColor(bg, "bar.bg"))
        if bg.colorMode == "band" then a = a * (tonumber(bg.bandAlpha) or 0.15) end
        inst.background:SetColorTexture(r, g, b, a)
    end
end

--- The caption's color, and its width measured again, as the Number and Text elements are: a face
--- not loaded at the apply's measure (the estimate stood in) is corrected on the next band change.
--- Answers whether its width moved.
local function paintCaption(inst, c, ctx)
    local cap = inst.caption
    if not (cap and cap.on) then return false end
    local lab = c.label
    cap.fs:SetTextColor(Style.Color(lab.colorMode, lab.color, ctx, "textColor", Style.SkinColor(lab, "label")))
    local w = Style.TextWidth(cap.fs, cap.text, cap.size)
    if w > 0 and w ~= cap.w then
        cap.w = w
        return true
    end
    return false
end

--- Every color: the border, the fill, the caption, then each element. Answers whether a cell's or the
--- caption's width moved.
function Instance:Paint(ctx)
    local c = self.container
    paintFrame(self, c, ctx)
    local moved = paintCaption(self, c, ctx)
    for name, mod in pairs(ELEMENT) do
        local el = self.elements[name]
        if el and el.on and mod.Paint(el, c.elements[name], ctx) then moved = true end
    end
    return moved
end

--- The band to draw and the set it is read from, into ctx. Answers whether it differs from the last.
local function resolveBand(inst, state, lo, hi)
    local B = NS.BandSets
    local setId = B.ForUnit(inst.container, inst.unit, inst.id)
    local band = B.Resolve(setId, state, lo, hi, inst.unit) or "none"
    if band == inst.bandIndex and setId == inst.setId then return false end
    local ctx, set = inst.ctx, B.Get(setId)
    ctx.set, ctx.band = set, band
    ctx.row = type(band) == "number" and set and set.bands[band] or nil
    ctx.unknownLabel = set and set.unknown and set.unknown.label
    inst.bandIndex, inst.setId = band, setId
    return true
end

--- The dock of this instance's strips (THE PREVIEW MODES): beyond its drag strip, else (a per-plate
--- instance, which wears none) on its own top edge over an outside-top caption.
local function dockSpec(inst)
    local h = not inst.plateToken and NS.Anchors.Screen.Handle(inst)
    if h then return { dock = "anchor", handle = h } end
    return { dock = "hud", target = inst.frame, gap = inst.captionLift or 0 }
end

--- A new preview strip of `kind`, docked on the display; false without the library.
local function newStrip(inst, kind)
    if not (KW and KW.TestStrip) then return false end
    local opts = dockSpec(inst)
    opts.text, opts.icon, opts.kind, opts.owner = kind == "sim" and L["SIM"] or L["TEST"], NS.Icon("info"),
        kind, NS.name
    local ok, s = pcall(KW.TestStrip, inst.frame, opts)
    return ok and s or false
end

--- An outside-top caption moved its reach: HUD-docked strips (a per-plate instance's, or a display's
--- without the library's place spec) take the new gap.
function dockHudStrips(inst)
    if not (inst.strips and KW and KW.DockTestStrip) then return end
    for _, s in pairs(inst.strips) do
        if s then pcall(KW.DockTestStrip, s, dockSpec(inst)) end
    end
end

-- Docked beyond the drag strip (dockSpec: a display's, whenever it has one), the strip is placed
-- and sized through it; a HUD-docked strip places itself.
local function placeStrip(inst, s)
    local h = not inst.plateToken and inst.dragHandle
    if h then pcall(h.Place, h) elseif s.Place then pcall(s.Place, s) end
end

-- One strip kind: built on first use by the running preview, then shown (and placed) or hidden.
local function showStrip(inst, kind, marker)
    local s = inst.strips[kind]
    if s == nil and preview == kind then
        s = newStrip(inst, kind)
        inst.strips[kind] = s
    end
    if not s then return end
    local on = marker and preview == kind or (preview == nil and inst.trail == kind)
    s:SetShown(on)
    if on then placeStrip(inst, s) end
end

--- Show the running preview's strip (built on first use) and hide every other strip (every strip
--- with no preview, and every one while the drag strip shows tagged: the header). With no preview,
--- the strip of one that just ended stays while the root fades out (`inst.trail`, setShown).
function showStrips(inst)
    if not preview and not inst.strips then return end
    local marker = preview ~= nil and not NS.Anchors.Screen.Tagged(inst)
    inst.strips = inst.strips or {}
    for _, kind in ipairs(STRIP_KINDS) do showStrip(inst, kind, marker) end
end

function Instance:RefreshStrips() showStrips(self) end

--- Show or hide for the anchor's say and the visibility rules (or the preview); answers whether to
--- draw on.
local function present(inst, state)
    if inst.leaving then return false end   -- a stand-in fading out to its park draws nothing new
    if showsAll() then
        if inst.anchorHidden then NS.Anchors.Screen.Place(inst, inst.container) end
        setAlpha(inst, 1)
        setWhy(inst, nil)
        setShown(inst, true)
        return true
    end
    local show, alpha, why = NS.Visibility.Evaluate(inst.container, inst.unit, state)
    show = show and not inst.anchorHidden
    setWhy(inst, why or (not show and "anchor") or nil)
    -- The opacity first, so a fade-in starts out for the alpha it ends at.
    if show then setAlpha(inst, alpha) end
    setShown(inst, show)
    if NS.State.debug then NS.Trace.Shown(inst) end
    return show
end

--- The unit a class color resolves while the tracked one does not exist: a preview (test, sim) or
--- the unlocked placeholder draws for a unit that may not be there, so its class mode shows the
--- stand-in, the player (options-ui-§17 *A preview shows a class*, FB-RM-01). nil when live.
local function standInFor(stand)
    if preview or stand then return "player" end
    return nil
end

--- Unlocked with no unit: the placeholder's state, so the display has something to show (see the
--- header). Answers whether it stands in, then the state, near and far bounds to draw.
local function placeholderTriple(state, lo, hi)
    if not (unlockShow and not preview and (state == nil or state == "none")) then
        return false, state, lo, hi
    end
    local PH = NS.Preview.PLACEHOLDER
    return true, PH[1], PH[2], PH[3]
end

--- The band drawn, reported to the band sounds: never for the placeholder, which is no real read.
local function reportBand(inst, c, stand)
    if stand or not (c.sounds and c.sounds.enabled) then return end
    NS.Sounds.OnBand(inst, inst.bandIndex, GetTime())
end

function Instance:Render(state, lo, hi, spellResults)
    local c = self.container
    if not c then return end
    self.state, self.lo, self.hi = state, lo, hi
    if not present(self, state) then return end
    local stand
    stand, state, lo, hi = placeholderTriple(state, lo, hi)
    self.stand = stand
    local ctx = self.ctx
    ctx.state, ctx.lo, ctx.hi, ctx.spells = state, lo, hi, spellResults or NO_SPELLS
    ctx.unit = self.unit
    ctx.standIn = standInFor(stand)
    local changed = resolveBand(self, state, lo, hi)
    if NS.State.debug then NS.Trace.Band(self) end
    local moved = changed and self:Paint(ctx) or false
    reportBand(self, c, stand)
    for name, mod in pairs(ELEMENT) do
        local el = self.elements[name]
        if el and el.on and mod.Update(el, c.elements[name], ctx) then moved = true end
    end
    if moved or self.layoutDirty then self:Layout() end
end

--- The spell list this instance asks for `state`, or nil when it asks none.
local function spellList(inst, state)
    local c = inst.container
    local sp = c and c.elements.spells
    if sp and sp.enabled and state ~= nil and state ~= "none" then return inst.chipList end
    return nil
end

--- Ask each spell chip's answer for this unit, then render.
function Instance:Update(state, lo, hi)
    local res, n, list = self.spells, 0, spellList(self, state)
    if list then
        for i, id in ipairs(list) do
            res[i] = NS.Range.InSpellRange(id, self.unit)
            n = i
        end
    end
    for i = n + 1, self.spellCount do res[i] = nil end
    self.spellCount = n
    return self:Render(state, lo, hi, res)
end

--- Whether a shown instance's band would move with its triple unchanged: a set's band rules ask
--- spells, whose answers move with no bracket move (dynamic-bands plan D3). A set with no rule never
--- moves here, and a hidden or unit-less instance is left to its next render.
local function bandMoved(inst)
    local state = inst.state
    if not inst.shown or (state ~= "known" and state ~= "unknown") then return false end
    local B = NS.BandSets
    local setId = B.ForUnit(inst.container, inst.unit, inst.id)
    if setId ~= inst.setId then return true end
    return (B.Resolve(setId, state, inst.lo, inst.hi, inst.unit) or "none") ~= inst.bandIndex
end

--- The unit was read again and its triple did not move: ask the chips and the band rules again, and
--- render only when an answer moved. Answers whether it rendered.
function Instance:PollSpells()
    local list = spellList(self, self.state)
    local res = self.spells
    for i, id in ipairs(list or NO_SPELLS) do
        if NS.Range.InSpellRange(id, self.unit) ~= res[i] then
            self:Update(self.state, self.lo, self.hi)
            return true
        end
    end
    if bandMoved(self) then
        self:Update(self.state, self.lo, self.hi)
        return true
    end
    return false
end

-- ---------------------------------------------------------------------------
-- The pool
-- ---------------------------------------------------------------------------

--- An instance's teardown before it is parked: no watch, no container, nothing drawn remembered.
local function park(inst)
    if NS.Anchors and NS.Anchors.Detach then NS.Anchors.Detach(inst) end
    unwatch(inst)
    if NS.State.debug and not inst.plateToken then NS.Trace.Forget(inst.id) end
    inst.key, inst.id, inst.container, inst.pool, inst.plateToken = nil, nil, nil, nil, nil
    inst.state, inst.lo, inst.hi, inst.shown, inst.anchorHidden = nil, nil, nil, nil, nil
    inst.bandIndex, inst.setId, inst.sound, inst.alpha, inst.stand = nil, nil, nil, nil, nil
    inst.trail, inst.leaving = nil, nil
    setWhy(inst, nil)
    for _, s in pairs(inst.strips or {}) do
        if s then s:Hide() end
    end
    inst.frame:ClearAllPoints()
end

--- Park the one object filed under `key` in `from`, as Pool.ReleaseAllKeyed parks each.
local function releaseKeyed(from, key)
    local o = from.active[key]
    if not o then return false end
    park(o)
    o:Hide()
    from.active[key] = nil
    from.free[#from.free + 1] = o
    return true
end

function Instance:Release()
    local from = self.pool
    if self.key == nil or not from or from.active[self.key] ~= self then return false end
    return releaseKeyed(from, self.key)
end

--- The live instance of container `id`, applied from its settings now. Nil for an unknown id and for
--- a `nameplates` container (its instances are per plate: AcquirePlate) unless every container
--- shows (a preview, or unlocked), when it gets its one stand-in.
function Container.Acquire(id)
    local c = NS.CM.Get(id)
    if not c or (NS.CM.IsPlates(c.unit) and not showsAll()) then return nil end
    local inst = Pool.AcquireKeyed(pool, id, newInstance)
    inst.key, inst.pool = id, pool
    inst:Apply(id, c)
    showStrips(inst)
    return inst
end

function Container.Get(id) return pool.active[id] end

-- ---------------------------------------------------------------------------
-- Per-plate instances (a `nameplates` container's)
-- ---------------------------------------------------------------------------

local function plateKey(id, token) return tostring(id) .. "|" .. token end

--- The instance of `nameplates` container `id` on the plate behind `token`, applied from its settings
--- now (a live one is re-applied). Nil for any other container or a token that is not a string.
function Container.AcquirePlate(id, token)
    local c = NS.CM.Get(id)
    if not (c and NS.CM.IsPlates(c.unit) and type(token) == "string") then return nil end
    local key = plateKey(id, token)
    local inst = Pool.AcquireKeyed(platePool, key, newInstance)
    inst.key, inst.pool, inst.plateToken = key, platePool, token
    inst:Apply(id, c)
    showStrips(inst)
    return inst
end

function Container.GetPlate(id, token)
    if type(token) ~= "string" then return nil end
    return platePool.active[plateKey(id, token)]
end

--- Park the instance of container `id` on `token`. Answers whether there was one.
function Container.ReleasePlate(id, token)
    if type(token) ~= "string" then return false end
    return releaseKeyed(platePool, plateKey(id, token))
end

--- fn(inst, id, token) for every live plate instance.
function Container.ForEachPlate(fn)
    for _, inst in pairs(platePool.active) do fn(inst, inst.id, inst.plateToken) end
end

function Container.ForEach(fn)
    for _, inst in pairs(pool.active) do fn(inst) end
end

local function wanted(c)
    return c ~= nil and c.enabled and (not NS.CM.IsPlates(c.unit) or showsAll())
end

local function wantsPlates(c)
    return c ~= nil and c.enabled and NS.CM.IsPlates(c.unit)
end

local stale = {}

--- Park every instance in `from` whose container `keep(c, inst)` turns down.
local function releaseStale(from, keep)
    local n = 0
    for key, inst in pairs(from.active) do
        if not keep(NS.CM.Get(inst.id), inst) then
            n = n + 1
            stale[n] = key
        end
    end
    for i = 1, n do
        releaseKeyed(from, stale[i])
        stale[i] = nil
    end
end

--- Every enabled container drawn, every other one parked; then the plate anchors give each enabled
--- `nameplates` container its per-plate instances (NS.Plates.SyncAll).
--- Whether the displays are unlocked out of combat, read now.
local function unlockedNow()
    return NS.GetSetting("locked") == false and not NS.Visibility.InCombat()
end

function Container.Sync()
    if NS.IsStoodDown() then return end
    unlockShow = unlockedNow()
    releaseStale(pool, wanted)
    releaseStale(platePool, wantsPlates)
    for _, id in ipairs(NS.CM.List()) do
        if wanted(NS.CM.Get(id)) then Container.Acquire(id) end
    end
    if NS.Plates and NS.Plates.SyncAll then NS.Plates.SyncAll() end
end

local function repaint(inst)
    inst:Invalidate()
    inst:Rerender()
end

--- A band set changed: every instance paints again from its last triple.
function Container.Repaint()
    for _, inst in pairs(pool.active) do repaint(inst) end
    for _, inst in pairs(platePool.active) do repaint(inst) end
end

--- A different unit sits behind `unit`: its instances forget what they drew. The caller then has the
--- ticker send the token's triple (NS.Ticker.Changed), which renders them in full.
function Container.UnitChanged(unit)
    local set = byUnit[unit]
    if not set then return end
    for inst in pairs(set) do
        inst:Invalidate()
        NS.Sounds.Reset(inst)
    end
end

--- Ask one instance's visibility again from its last triple; one newly shown draws in full.
local function revisit(inst)
    if not inst.container or inst.state == nil then return end
    local was = inst.shown
    if present(inst, inst.state) and not was then repaint(inst) end
end

local restage   -- below: every instance drawn again under the show-all rule as it is now

function Container.RefreshVisibility()
    -- The combat edge ends (and the leave edge brings back) the unlocked show-all.
    if unlockedNow() ~= unlockShow then return Container.RefreshLock(true) end
    for _, inst in pairs(pool.active) do revisit(inst) end
    for _, inst in pairs(platePool.active) do revisit(inst) end
end

--- The `locked` setting moved (settings/General.lua), or the combat edge crossed it: every container
--- shows while unlocked out of combat, and goes back to its own rules otherwise. `edge` true: a fight
--- did it, which the log is told; a press of the lock has its own [Set] line.
function Container.RefreshLock(edge)
    local on = unlockedNow()
    if on == unlockShow then return end
    unlockShow = on
    if edge then NS.Debug("Containers", on and "unlocked: every container shows" or "show-all ended: own rules") end
    -- A cursor or own-plate container waits at its screen point while unlocked (modules/Anchors.lua).
    for _, inst in pairs(pool.active) do NS.Anchors.Refresh(inst) end
    restage()
end

--- Draw one instance again from the current source: everything forgotten, its unit read now.
local function redraw(inst)
    inst:Invalidate()
    NS.Sounds.Reset(inst)
    showStrips(inst)
    if inst.unit then inst:Update(NS.Range.Get(inst.unit)) end
end

--- A `nameplates` stand-in whose preview or unlock ended (THE FADE): it fades out with the other
--- containers and is parked at its root's real Hide, through an OnHide hooked once on the pooled
--- root (the fader has no completion callback). One whose root is already hidden (no fade runs:
--- the fade off, 0 s, the suite's instant fade) is parked now.
local function leave(inst)
    if not inst.leaveHooked then
        inst.leaveHooked = true
        inst.frame:HookScript("OnHide", function()
            if not inst.leaving then return end
            inst.leaving = nil
            inst:Release()
        end)
    end
    inst.leaving = true
    setShown(inst, false)
    if inst.leaving and not inst.frame:IsShown() then
        inst.leaving = nil
        inst:Release()
    end
end

local leavers = {}

--- Keep a wanted instance, and one fading out to its park.
local function wantedOrLeaving(c, inst) return wanted(c) or inst.leaving end

--- Test mode ("test"), Sim mode ("sim") or neither (nil) draws now. The caller (modules/Preview.lua)
--- has set NS.Range's source first, so each redraw reads the preview's range. Starting one gives each
--- enabled `nameplates` container its stand-in; ending one fades them out to their park.
--- Every instance drawn again under the show-all rule as it is now: a `nameplates` stand-in made
--- while every container shows, faded out and parked once none does (leave). A show-all that starts
--- again during that fade-out takes the same stand-in back and reverses its fade.
restage = function()
    if not NS.IsStoodDown() then
        local n = 0
        for _, inst in pairs(pool.active) do
            local c = NS.CM.Get(inst.id)
            if not inst.leaving and not wanted(c) and wantsPlates(c) then
                n = n + 1
                leavers[n] = inst
            end
        end
        for i = 1, n do
            leave(leavers[i])
            leavers[i] = nil
        end
        releaseStale(pool, wantedOrLeaving)
        if showsAll() then
            for _, id in ipairs(NS.CM.List()) do
                local c, cur = NS.CM.Get(id), pool.active[id]
                if wantsPlates(c) and (not cur or cur.leaving) then
                    if cur then cur.leaving = nil end
                    Container.Acquire(id)
                end
            end
        end
    end
    for _, inst in pairs(pool.active) do redraw(inst) end
    for _, inst in pairs(platePool.active) do redraw(inst) end
    -- The drag strips: shown for every container while unlocked, and the TEST tag in their labels.
    NS.Anchors.RefreshLock()
end

function Container.SetPreview(kind)
    ending = kind == nil and preview or nil
    preview = kind
    restage()
    ending = nil
end

function Container.Unlocked() return unlockShow end

--- The stand-down (core/LifecycleSetup.lua): every instance parked and hidden, every watch dropped.
function Container.StandDown()
    Pool.ReleaseAllKeyed(pool, park)
    Pool.ReleaseAllKeyed(platePool, park)
end

-- ---------------------------------------------------------------------------
-- Wiring
-- ---------------------------------------------------------------------------

--- RANGE_UPDATED: the instances on that unit, and only those (bucket container.render).
local function onRangeUpdated(_, unit, state, lo, hi)
    local set = byUnit[unit]
    if not set then return end
    local t0 = Perf.on and debugprofilestop()
    for inst in pairs(set) do inst:Update(state, lo, hi) end
    if t0 then Perf.Note("container.render", debugprofilestop() - t0, NS.Range.PerfParent()) end
end

--- A steady read (NS.Ticker.OnSteady): the instances on that unit re-ask their spell chips and their
--- band rules (bucket container.poll, noted on every poll whether or not one rendered: the resolve is
--- the tick's main cost even when nothing moves). One on a set with no rule and no chips costs its
--- set's yard pick. The unlocked placeholder (inst.stand, set by Render) reports no band to the sounds
--- here either, as on the render path.
local function onSteady(unit)
    local set = byUnit[unit]
    if not set then return end
    local t0 = Perf.on and debugprofilestop()
    local now
    for inst in pairs(set) do
        inst:PollSpells()
        if NS.State.debug then NS.Trace.Steady(inst, showsAll()) end
        local snd = inst.shown and not inst.stand and inst.container and inst.container.sounds
        if snd and snd.enabled then
            now = now or GetTime()
            NS.Sounds.OnBand(inst, inst.bandIndex, now)
        end
    end
    if t0 then Perf.Note("container.poll", debugprofilestop() - t0, NS.Range.PerfParent()) end
end

local target = NS.NewBusTarget()
if target then
    target:RegisterMessage(NS.MSG.RANGE_UPDATED, onRangeUpdated)
    target:RegisterMessage(NS.MSG.CONTAINERS_CHANGED, function() Container.Sync() end)
    target:RegisterMessage(NS.MSG.BANDSETS_CHANGED, function() Container.Repaint() end)
    target:RegisterMessage(NS.MSG.ANCHORS_CHANGED, function() Container.Repaint() end)
end

NS.Ticker.OnSteady(onSteady)

-- The HUD face follows the skin: a skin change asks for an apply of every container, which
-- ContainerManager coalesces to the next frame and holds through combat.
NS.Skin.OnLooksChanged(function() NS.CM.RequestApply() end)

-- Suite seams (tests/test_container_render.lua).
function Container.__counts() return Pool.CountsKeyed(pool) end
function Container.__plateCounts() return Pool.CountsKeyed(platePool) end
function Container.__reset()
    Pool.ReleaseAllKeyed(pool, park)
    Pool.ReleaseAllKeyed(platePool, park)
    pool, platePool = Pool.NewKeyed(), Pool.NewKeyed()
    preview, unlockShow = nil, false
    for unit in pairs(byUnit) do byUnit[unit] = nil end
end
