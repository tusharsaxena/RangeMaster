-- tests/test_anchors_screen.lua — the free-on-screen anchor (modules/Anchors_Screen.lua) and the
-- dispatcher it is the default of (modules/Anchors.lua): a container sits at its stored point on
-- UIParent, shows LibKa0s-Widgets' drag strip while unlocked, and a drag saves its point and offsets
-- through the container registry's own writer. The v0.1.0 plan, Task 6; design spec section 5.4.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local H = dofile("tests/anchors_env.lua")

local function unlock(on) NS.SetByPath("locked", not on) end

test("anchors: a screen container sits at its stored point on UIParent", function()
  H.with(function()
    local id, inst = H.container("target", { anchor = { point = "TOPLEFT", relPoint = "CENTER", x = 12, y = -34 } })
    assertEqual(inst.anchorMode, "screen")
    local calls = H.points(inst.frame, function() NS.Anchors.Apply(inst, NS.CM.Get(id)) end)
    assertEqual(#calls, 1, "one SetPoint")
    local p = calls[1]
    assertEqual(p[1], "TOPLEFT")
    assertTrue(p[2] == M.UIParent, "relative to UIParent")
    assertEqual(p[3] .. " " .. p[4] .. " " .. p[5], "CENTER 12 -34")
  end)
end)

test("anchors: a stored point the client does not know falls back to CENTER", function()
  H.with(function()
    local id, inst = H.container("target", { anchor = { point = "MIDDLE", relPoint = 7 } })
    local calls = H.points(inst.frame, function() NS.Anchors.Apply(inst, NS.CM.Get(id)) end)
    assertEqual(calls[1][1] .. " " .. calls[1][3], "CENTER CENTER")
  end)
end)

test("anchors: a locked screen container shows no drag strip; unlocking shows it, locking hides it", function()
  H.with(function()
    local _, inst = H.container("target")
    assertFalse(inst.dragHandle ~= nil and inst.dragHandle:IsShown(), "locked: no strip")
    unlock(true)
    assertTrue(inst.dragHandle ~= nil and inst.dragHandle:IsShown(), "unlocked: the strip shows")
    unlock(false)
    assertFalse(inst.dragHandle:IsShown(), "locked again: hidden")
  end)
end)

--- The TOPRIGHT offset the extent was last given, and the strip's last point, while `fn` runs.
local function extentAndStrip(inst, fn)
  local ext, h = inst.dragExtent, inst.dragHandle
  local hc
  local ec = H.points(ext, function() hc = H.points(h, fn) end)
  local top
  for _, p in ipairs(ec) do if p[1] == "TOPRIGHT" then top = p end end
  return top or {}, hc[#hc] or {}
end

test("anchors: test_strip_clears_outside_caption — the drag strip sits over an outside-top caption", function()
  -- red under: a strip left on the root's top edge over the caption (plan 2026-11-19 M11), or a lift
  -- that takes the stand-in's and the caption's sum rather than the higher of the two.
  -- PS-RM re-pin (LibKa0s#120): the strip sits on its extent's top edge, DRAG_HANDLE.GAP out, and the
  -- extent carries the lift (the strip was at 2 + lift on the root; the figure it reaches is the same).
  local GAP = M.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.GAP
  H.with(function()
    local _, inst = H.container("target")
    unlock(true)
    local top, p = extentAndStrip(inst, function()
      inst.captionLift = 16
      NS.Anchors.Screen.RefreshLift(inst)
    end)
    assertTrue(top[2] == inst.frame and top[3] == "TOPRIGHT" and top[5] == 16, "the extent reaches the caption's top")
    assertEqual(p[1] .. " " .. p[3] .. " " .. p[5], "BOTTOM TOP " .. GAP, "the strip on the extent's top edge")
    assertTrue(p[2] == inst.dragExtent, "anchored on the extent")
    top = extentAndStrip(inst, function() NS.Anchors.Screen.SetLift(inst, 10) end)
    assertEqual(top[5], 16, "a lower stand-in lift: the caption's still wins")
    top = extentAndStrip(inst, function() NS.Anchors.Screen.SetLift(inst, 30) end)
    assertEqual(top[5], 30, "a higher stand-in lift wins")
    inst.captionLift = 0
    NS.Anchors.Screen.SetLift(inst, 0)
    unlock(false)
  end)
end)

test("anchors: test_screen_drag_saves_point — a drag on the strip saves point and offsets through NS.CM", function()
  H.with(function()
    local id, inst = H.container("target")
    unlock(true)
    local h = inst.dragHandle
    h:__fire("OnDragStart")
    rawset(inst.frame, "GetPoint", function() return "TOPLEFT", M.UIParent, "BOTTOMLEFT", 100.4, 200.6 end)
    h:__fire("OnDragStop")
    rawset(inst.frame, "GetPoint", nil)
    local a = NS.CM.Get(id).anchor
    assertEqual(a.point .. " " .. a.relPoint .. " " .. a.x .. " " .. a.y, "TOPLEFT BOTTOMLEFT 100 201",
      "rounded to whole pixels, stored on the container")
    assertTrue(NS.CM.__pending(), "the writer asked for an apply")
    NS.CM.FlushPending()
    local calls = H.points(inst.frame, function() NS.Anchors.Apply(inst, NS.CM.Get(id)) end)
    assertEqual(calls[1][1] .. " " .. calls[1][4] .. " " .. calls[1][5], "TOPLEFT 100 201", "and placed from it")
    unlock(false)
  end)
end)

test("anchors: test_screen_drag_clamps_to_rows — a drag past the X and Y rows' range stores the range's edge", function()
  -- red under: CM.SetPosition writing container.anchor.x/y directly again, around CM.SetField and
  -- the rows' -2000..2000 range (the CLI clamps a typed value to it; the drag takes the same seam).
  H.with(function()
    local id, inst = H.container("target")
    unlock(true)
    local h = inst.dragHandle
    h:__fire("OnDragStart")
    rawset(inst.frame, "GetPoint", function() return "TOPLEFT", M.UIParent, "BOTTOMLEFT", 2500.4, -3000 end)
    h:__fire("OnDragStop")
    rawset(inst.frame, "GetPoint", nil)
    local a = NS.CM.Get(id).anchor
    assertEqual(a.point .. " " .. a.relPoint .. " " .. a.x .. " " .. a.y, "TOPLEFT BOTTOMLEFT 2000 -2000",
      "clamped to the rows' range")
    assertTrue(NS.CM.ResetPosition(id), "Reset position takes the same seam")
    a = NS.CM.Get(id).anchor
    assertEqual(a.point .. " " .. a.relPoint .. " " .. a.x, "CENTER CENTER 0", "back at the new-container point")
    NS.CM.FlushPending()
    unlock(false)
  end)
end)

test("anchors: a drag is refused in combat, and nothing is saved", function()
  H.with(function()
    local id, inst = H.container("target", { anchor = { x = 5, y = 6 } })
    unlock(true)
    M.InCombatLockdown = function() return true end
    rawset(inst.frame, "GetPoint", function() return "TOPLEFT", M.UIParent, "BOTTOMLEFT", 1, 2 end)
    inst.dragHandle:__fire("OnDragStart")
    inst.dragHandle:__fire("OnDragStop")
    rawset(inst.frame, "GetPoint", nil)
    local a = NS.CM.Get(id).anchor
    assertEqual(a.x .. " " .. a.y, "5 6", "unmoved")
    M.InCombatLockdown = function() return false end
    unlock(false)
  end)
end)

test("anchors: test_unlock_parks_cursor — unlocked, a cursor container waits at its screen point with a strip", function()
  -- red under: an unlock that leaves a cursor container following the cursor, with no strip.
  H.with(function()
    local id, inst = H.container("mouseover", { anchor = { mode = "cursor", x = 40, y = -60 } })
    assertEqual(inst.anchorMode, "cursor", "locked: it follows the cursor")
    assertFalse(inst.dragHandle ~= nil and inst.dragHandle:IsShown(), "with no strip")
    local calls = H.points(inst.frame, function() unlock(true) end)
    assertEqual(inst.anchorMode, "screen", "unlocked: on the screen anchor")
    local last = calls[#calls]
    assertTrue(last and last[2] == M.UIParent and last[4] == 40 and last[5] == -60, "at its stored screen point")
    assertFalse(NS.Anchors.Cursor.__has(inst), "out of the cursor follow")
    assertTrue(inst.dragHandle ~= nil and inst.dragHandle:IsShown(), "wearing the strip")
    -- A drag moves where it waits, and leaves it a cursor container.
    rawset(inst.frame, "GetPoint", function() return "CENTER", M.UIParent, "CENTER", 10, 20 end)
    inst.dragHandle:__fire("OnDragStart")
    inst.dragHandle:__fire("OnDragStop")
    rawset(inst.frame, "GetPoint", nil)
    NS.CM.FlushPending()
    local a = NS.CM.Get(id).anchor
    assertEqual(a.mode .. " " .. a.x .. " " .. a.y, "cursor 10 20", "the wait point moved, the mode kept")
    assertEqual(inst.anchorMode, "screen", "still waiting while unlocked")
    -- Combat ends the unlocked show-all: it follows the cursor again.
    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertEqual(inst.anchorMode, "cursor", "combat: back on the cursor")
    assertFalse(inst.dragHandle:IsShown(), "and the strip is down")
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    assertEqual(inst.anchorMode, "screen", "combat over: waiting again")
    unlock(false)
    assertEqual(inst.anchorMode, "cursor", "locked: on the cursor")
    assertFalse(inst.dragHandle:IsShown(), "with no strip")
  end)
end)

test("anchors: test_unlock_strip_on_every_container — a frame container wears a muted strip it cannot drag by", function()
  -- red under: drag strips only on screen containers.
  H.with(function()
    local tf = H.frame("TargetFrame")
    local had = rawget(_G, "TargetFrame")
    rawset(_G, "TargetFrame", tf)
    local ok, err = pcall(function()
      local id, inst = H.container("target", { anchor = { mode = "frame", frame = { provider = "blizzard", name = "" } } })
      assertEqual(inst.anchorMode, "frame")
      unlock(true)
      assertEqual(inst.anchorMode, "frame", "it stays on its frame")
      local h = inst.dragHandle
      assertTrue(h ~= nil and h:IsShown(), "and wears the strip")
      assertTrue(h.__label:find("|cff", 1, true) ~= nil, "its name muted")
      rawset(inst.frame, "GetPoint", function() return "CENTER", M.UIParent, "CENTER", 99, 99 end)
      h:__fire("OnDragStart")
      h:__fire("OnDragStop")
      rawset(inst.frame, "GetPoint", nil)
      local a = NS.CM.Get(id).anchor
      assertFalse(a.x == 99, "a drag saves nothing")
      -- Test mode tags the label.
      assertTrue(NS.SetTestMode(true, "test"))
      assertTrue(h.__label:find(NS.L["TEST"], 1, true) ~= nil, "Test mode tags it")
      NS.SetTestMode(false, "test")
      assertTrue(h.__label:find(NS.L["TEST"], 1, true) == nil, "and the tag goes with it")
      unlock(false)
      assertFalse(h:IsShown(), "locked: no strip")
    end)
    rawset(_G, "TargetFrame", had)
    if not ok then error(err, 0) end
  end)
end)

test("anchors: test_tagged_handle_is_the_marker — while the tagged drag strip shows, the TestStrip hides", function()
  -- red under: a TestStrip stacked over every unlocked display's TEST-tagged drag strip
  -- (preview-mode, *Where the strip sits*, the tagged drag handle, v2.114.0).
  H.with(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local strip = inst.strips and inst.strips.test
    assertTrue(strip and strip:IsShown(), "locked: the TestStrip marks the display")
    unlock(true)
    local h = inst.dragHandle
    assertTrue(h:IsShown() and h.__label:find(NS.L["TEST"], 1, true) ~= nil, "unlocked: the drag strip, tagged")
    assertFalse(strip:IsShown(), "and no TestStrip beside it")
    unlock(false)
    assertTrue(strip:IsShown(), "locked again: the TestStrip is back")
    unlock(true)
    NS.SetTestMode(false, "test")
    assertTrue(h:IsShown() and h.__label:find(NS.L["TEST"], 1, true) == nil, "Test mode off: untagged")
    assertFalse(strip:IsShown(), "and no TestStrip")
    unlock(false)
  end)
  NS.EndModes("test reset")
end)

test("anchors: test_strip_label_escapes — the strip's tints are the skin's token escapes, else the host colors", function()
  -- Pins the bytes of the label's three tints: text.muted on a frame display's name, sem.warn on the
  -- TEST tag, sem.info on the SIM tag, under the default skin; and the host's own RGB when the skin
  -- answers no color (the no-library facade's Escape hands the text back plain).
  local function strip(fn)
    H.with(function()
      local tf = H.frame("TargetFrame")
      local had = rawget(_G, "TargetFrame")
      rawset(_G, "TargetFrame", tf)
      local ok, err = pcall(function()
        local _, inst = H.container("target", { anchor = { mode = "frame", frame = { provider = "blizzard", name = "" } } })
        unlock(true)
        fn(inst.dragHandle, inst.container.name)
        unlock(false)
      end)
      rawset(_G, "TargetFrame", had)
      NS.EndModes("test reset")
      if not ok then error(err, 0) end
    end)
  end
  local function check(h, name, muted, warn, info)
    assertEqual(h.__label, muted .. name .. "|r", "the name, muted")
    assertTrue(NS.SetTestMode(true, "test"))
    assertEqual(h.__label, muted .. name .. "|r  " .. warn .. NS.L["TEST"] .. "|r", "and the TEST tag")
    NS.SetTestMode(false, "test")
    assertTrue(NS.SetSimMode(true, "test"))
    assertEqual(h.__label, muted .. name .. "|r  " .. info .. NS.L["SIM"] .. "|r", "and the SIM tag")
    NS.SetSimMode(false, "test")
  end
  -- The default skin's text.muted is per client (WoW Forever's parchment gray); the two sem tokens are not.
  local muted = NS.Compat.ClientKey() == "forever" and "|cffa39e97" or "|cffb3b3b8"
  strip(function(h, name) check(h, name, muted, "|cffff8000", "|cff4dccff") end)
  local S = NS.Skin
  local realEscape, realColor = S.Escape, S.Color
  -- The escape comes from the skin's Escape, not a host format over its Color: stub Escape alone (Color stays
  -- real) with a sentinel, and the label must carry the sentinel. A tinted() built on S.Color fails here.
  S.Escape = function(token, text) return "<E:" .. token .. ">" .. text end
  local okE, errE = pcall(strip, function(h, name)
    assertEqual(h.__label, "<E:text.muted>" .. name, "the name, through S.Escape")
    assertTrue(NS.SetTestMode(true, "test"))
    assertEqual(h.__label, "<E:text.muted>" .. name .. "  <E:sem.warn>" .. NS.L["TEST"], "the TEST tag, through S.Escape")
    NS.SetTestMode(false, "test")
    assertTrue(NS.SetSimMode(true, "test"))
    assertEqual(h.__label, "<E:text.muted>" .. name .. "  <E:sem.info>" .. NS.L["SIM"], "the SIM tag, through S.Escape")
    NS.SetSimMode(false, "test")
  end)
  S.Escape = realEscape
  if not okE then error(errE, 0) end
  S.Escape = function(_, text) return text end
  S.Color = function() return nil end
  local ok, err = pcall(strip, function(h, name) check(h, name, "|cff999999", "|cffffa600", "|cff4dccff") end)
  S.Escape, S.Color = realEscape, realColor
  if not ok then error(err, 0) end
end)

test("anchors: test_strip_marks — the strip's settings mark opens the display, its close mark disables it", function()
  H.with(function()
    local id, inst = H.container("target")
    unlock(true)
    local opened
    local realOpen = NS.OpenOptionsPanel
    NS.OpenOptionsPanel = function(page) opened = page end
    local ok, err = pcall(function()
      NS.Anchors.Screen.__marks(inst).settings()
      assertEqual(opened, "containers", "the Containers page")
      assertEqual(select(2, NS.SelectedContainer()), id, "on this display")
      NS.Anchors.Screen.__marks(inst).close()
      assertFalse(NS.CM.Get(id).enabled, "the close mark disables it")
    end)
    NS.OpenOptionsPanel = realOpen
    if not ok then error(err, 0) end
    unlock(false)
  end)
end)

test("anchors: test_strip_three_marks — the built strip carries ? settings close, each mark wired and explained", function()
  -- The HUD header rule's drag strip (standalone-windows, *The drag strip's marks*, v2.115.0; LibKa0s
  -- v1.107.0): all three marks on every strip, the settings mark opening this display's page, the X
  -- disabling it with its settings kept and saying how to bring it back, each mark with its own
  -- tooltip, and no host tooltipPlace hook (the library always opens the strip's tooltip above it).
  H.with(function()
    local KW = M.LibStub("LibKa0s-Widgets-1.0")
    local realDH, seen = KW.DragHandle, nil
    KW.DragHandle = function(parent, spec) seen = spec; return realDH(parent, spec) end
    local realOpen, opened = NS.OpenOptionsPanel, nil
    NS.OpenOptionsPanel = function(page) opened = page end
    -- every Button the build makes records the frame its first SetPoint is relative to
    local realCF = M.CreateFrame
    M.CreateFrame = function(kind, ...)
      local f = realCF(kind, ...)
      if kind == "Button" and f then
        local realSP = f.SetPoint
        rawset(f, "SetPoint", function(self, a, rel, ...)
          if rawget(self, "__anchoredTo") == nil then rawset(self, "__anchoredTo", rel) end
          if realSP then return realSP(self, a, rel, ...) end
        end)
      end
      return f
    end
    local ok, err = pcall(function()
      local id, inst = H.container("target")
      unlock(true)
      M.CreateFrame = realCF
      local h = inst.dragHandle
      assertTrue(h and seen ~= nil, "the strip is built through DragHandle")
      assertTrue(seen.settings ~= false and type(seen.onClose) == "function", "settings and close are both asked for")
      assertTrue(seen.tooltipPlace == nil, "no tooltipPlace hook: the strip's tooltip opens above it")
      assertTrue(type(seen.settingsTooltip) == "table" and seen.settingsTooltip.body[1] == NS.L["Click to open this display's settings."],
        "the settings mark explains itself, never the strip's description")
      local closeBody = seen.closeTooltip and seen.closeTooltip.body[1]
      assertTrue(type(closeBody) == "string" and closeBody:find("Containers page", 1, true) ~= nil,
        "the X says where to bring the display back")
      assertTrue(h.help and h.settings and h.close, "all three marks are built")
      -- [?][settings][close] left to right (LibKa0s v1.107.0): the X in the strip's corner, the gear
      -- against the X's left, the "?" against the gear's. v1.106.0 put the "?" in the corner.
      local function beside(mark) return mark.__anchoredTo end
      assertTrue(beside(h.close) == h, "the X sits in the strip's right corner")
      assertTrue(beside(h.settings) == h.close, "the gear sits left of the X")
      assertTrue(beside(h.help) == h.settings, "the ? sits left of the gear")
      h.settings:GetScript("OnClick")(h.settings, "LeftButton")
      assertEqual(opened, "containers", "the gear opens the Containers page")
      assertEqual(select(2, NS.SelectedContainer()), id, "on this display")
      local function snapshot(t)
        local keys, out = {}, {}
        for k in pairs(t) do if k ~= "enabled" then keys[#keys + 1] = tostring(k) end end
        table.sort(keys)
        for _, k in ipairs(keys) do
          local v = t[k]
          out[#out + 1] = k .. "=" .. (type(v) == "table" and "{" .. snapshot(v) .. "}" or tostring(v))
        end
        return table.concat(out, ",")
      end
      local before = snapshot(NS.CM.Get(id))
      h.close:GetScript("OnClick")(h.close, "LeftButton")
      local c = NS.CM.Get(id)
      assertFalse(c.enabled, "the X disables the display")
      assertEqual(snapshot(c), before, "and keeps every other setting")
    end)
    KW.DragHandle, NS.OpenOptionsPanel, M.CreateFrame = realDH, realOpen, realCF
    if not ok then error(err, 0) end
    unlock(false)
  end)
end)

test("anchors: Reset position puts every screen container back at its default point", function()
  H.with(function()
    local a = H.container("target", { anchor = { point = "TOPLEFT", x = 300, y = 300 } })
    local b = H.container("focus", { anchor = { x = -40, y = 90 } })
    H.container("mouseover", { anchor = { mode = "cursor", cursor = { x = 9, y = 9 } } })
    assertEqual(NS.ResetPositions(), 2, "the two screen containers")
    local sa, sb = NS.CM.Get(a).anchor, NS.CM.Get(b).anchor
    assertEqual(sa.point .. " " .. sa.relPoint .. " " .. sa.x .. " " .. sa.y, "CENTER CENTER 0 0")
    assertEqual(sb.x .. " " .. sb.y, "0 -30", "staggered by id, as a new container is")
  end)
end)

test("anchors: switching a container's mode detaches the old anchor", function()
  H.with(function()
    local id, inst = H.container("target")
    unlock(true)
    assertTrue(inst.dragHandle:IsShown())
    unlock(false)
    NS.CM.Get(id).anchor.mode = "cursor"
    NS.CM.RequestApply()
    NS.CM.FlushPending()
    assertEqual(inst.anchorMode, "cursor")
    assertFalse(inst.dragHandle:IsShown(), "the strip went with the screen anchor")
  end)
end)

test("anchors: a container leaving the screen anchor is no longer clamped to the screen", function()
  -- red under: Screen.Detach without SetClampedToScreen(false) (a container moved to a nameplate, a
  -- frame or the cursor stays pinned at the screen's edge).
  local restore = dofile("tests/_kit/mock_layers.lua")(M)
  local ok, err = pcall(H.with, function()
    local id, inst = H.container("target")
    assertTrue(M.__layers(inst.frame).clamped, "on screen: clamped")
    NS.CM.Get(id).anchor.mode = "cursor"
    NS.CM.RequestApply()
    NS.CM.FlushPending()
    assertEqual(inst.anchorMode, "cursor")
    assertFalse(M.__layers(inst.frame).clamped, "at the cursor: the clamp went with the screen anchor")
  end)
  restore()
  if not ok then error(err, 0) end
end)

test("anchors: a right-click anywhere on the screen strip opens what its gear opens", function()
  -- SRC-RM-01 (standalone-windows, *A right-click opens what the gear opens*, standard v2.118.0): the
  -- gear's left click and a right-click on the band, the ?, the gear and the X each open the Containers
  -- page on this display. From DragHandle minor 17 the strip takes the gear's action with no
  -- onRightClick, so the host passes none (red under the old redundant `onRightClick = openSettings`).
  local f = io.open("modules/Anchors_Screen.lua", "r")
  assertTrue(f ~= nil, "cannot open modules/Anchors_Screen.lua (tests run from the repo root)")
  local src = f:read("*a")
  f:close()
  assertFalse(src:find("onRightClick%s*=") ~= nil, "the strip passes no onRightClick")
  local show, panel = NS.ShowContainer, NS.OpenOptionsPanel
  local ok, err = pcall(H.with, function()
    local id, inst = H.container("target")
    unlock(true)
    local seen = {}
    NS.ShowContainer = function(cid) seen[#seen + 1] = "show " .. tostring(cid) end
    NS.OpenOptionsPanel = function(page) seen[#seen + 1] = "page " .. tostring(page) end
    local h = inst.dragHandle
    h.settings:__fire("OnClick", "LeftButton")
    h:__fire("OnClick", "RightButton")
    h.help:__fire("OnClick", "RightButton")
    h.settings:__fire("OnClick", "RightButton")
    h.close:__fire("OnClick", "RightButton")
    assertEqual(#seen, 10, "the gear's click and four right-clicks, each showing the display and its page")
    for i = 1, 10, 2 do
      assertEqual(seen[i], "show " .. tostring(id), "click " .. ((i + 1) / 2) .. " picks this display")
      assertEqual(seen[i + 1], "page containers", "click " .. ((i + 1) / 2) .. " opens the Containers page")
    end
    assertTrue(NS.CM.Get(id).enabled ~= false, "the X's right-click disables nothing")
    -- PS-RM: the TestStrip docked beyond the strip (`dock = "anchor"`). Unlocked, the tagged strip is
    -- the marker and the TestStrip is hidden, so no right-click reaches it; locked, it marks the
    -- display but takes no mouse, and a right-click on it opens nothing (it is not a drag surface).
    assertTrue(NS.SetTestMode(true, "test"))
    local strip = inst.strips.test
    assertTrue(h:IsShown() and not strip:IsShown(), "unlocked: the tagged strip shows, the TestStrip does not")
    local mouse
    rawset(strip, "EnableMouse", function(_, v) mouse = v end)
    unlock(false)
    rawset(strip, "EnableMouse", nil)
    assertTrue(strip:IsShown() and not h:IsShown(), "locked: the TestStrip marks the display")
    assertEqual(mouse, false, "and takes no mouse")
    seen = {}
    strip:__fire("OnMouseUp", "RightButton")
    assertEqual(#seen, 0, "a right-click on the locked TestStrip opens nothing")
    NS.SetTestMode(false, "test")
  end)
  NS.ShowContainer, NS.OpenOptionsPanel = show, panel
  NS.EndModes("test reset")
  if not ok then error(err, 0) end
end)

-- ---------------------------------------------------------------------------
-- PS-RM characterization (LibKa0s#120 place spec): what the strip and the preview strip draw today,
-- pinned before the adoption so each figure that moves is re-pinned with its reason.
-- ---------------------------------------------------------------------------

test("anchors: test_strip_refits_to_its_label — the strip is sized to its label on the unlock and on a tag", function()
  H.with(function()
    local _, inst = H.container("target")
    unlock(true)
    local h = inst.dragHandle
    local widths = {}
    rawset(h, "SetWidth", function(_, w) widths[#widths + 1] = w end)
    local ok, err = pcall(function()
      assertTrue(NS.SetTestMode(true, "test"))
      assertTrue(#widths >= 1, "the tag re-fits the shown strip")
      assertEqual(widths[#widths], h:Measure(), "to its own measure: label and marks")
    end)
    rawset(h, "SetWidth", nil)
    NS.SetTestMode(false, "test")
    unlock(false)
    if not ok then error(err, 0) end
  end)
  NS.EndModes("test reset")
end)

test("anchors: test_locked_preview_strip_on_display_edge — locked, the TestStrip sits on the display's top edge, over an outside-top caption", function()
  -- PS-RM re-pin (LibKa0s#120): the strip docks beyond the drag strip (`dock = "anchor"`) and, while
  -- that is hidden, takes its slot: the extent's top edge, DRAG_HANDLE.GAP out (the HUD dock put it
  -- flush on the root's top, the caption's reach as its gap). The extent carries the caption's reach.
  local GAP = M.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.GAP
  H.with(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local strip = inst.strips.test
    assertTrue(strip:IsShown(), "the TestStrip marks the locked display")
    local calls = H.points(strip, function() strip:Place() end)
    local p = calls[1] or {}
    assertEqual(p[1] .. " " .. p[3] .. " " .. p[5], "BOTTOM TOP " .. GAP, "in the hidden drag strip's slot")
    assertTrue(p[2] == inst.dragExtent, "on the extent's top edge")
    local top = extentAndStrip(inst, function()
      inst.captionLift = 16
      NS.Anchors.Screen.RefreshLift(inst)
    end)
    assertEqual(top[5], 16, "the extent lifted over the caption's reach")
    inst.captionLift = 0
    NS.Anchors.Screen.RefreshLift(inst)
    NS.SetTestMode(false, "test")
  end)
  NS.EndModes("test reset")
end)

-- ---------------------------------------------------------------------------
-- PS-RM new behavior: the place spec (LibKa0s#120, WidgetsDragHandle 18, WidgetsDragPlace 1).
-- ---------------------------------------------------------------------------

test("anchors: test_strip_place_spec — the strip hands its placement to the library: an extent, no grow, no drop", function()
  -- red under: a host that places and sizes its own strip (placeHandle, ApplyWidth), a free drop or a
  -- snap that would rewrite the stored point, or a settings function beside openSettings.
  H.with(function()
    local KW = M.LibStub("LibKa0s-Widgets-1.0")
    local realDH, seen = KW.DragHandle, nil
    KW.DragHandle = function(parent, spec) seen = spec; return realDH(parent, spec) end
    local ok, err = pcall(function()
      local _, inst = H.container("target")
      unlock(true)
      local h = inst.dragHandle
      assertTrue(type(seen.place) == "table" and seen.place.extent == inst.dragExtent, "placed on the extent")
      assertTrue(h:Extent() == inst.dragExtent, "which the strip reports")
      assertTrue(seen.place.grow == nil and seen.place.side == nil, "no growth: on top, the screen edge alone flips it")
      assertTrue(seen.place.onDrop == nil and seen.place.snap == nil, "no drop record and no snap: DragStop saves")
      assertTrue(type(seen.openSettings) == "function" and seen.settings == nil, "one openSettings")
      local src = io.open("modules/Anchors_Screen.lua", "r"):read("*a")
      assertFalse(src:find("ApplyWidth", 1, true) ~= nil, "the host sizes no strip")
      assertFalse(src:find("h:SetPoint", 1, true) ~= nil, "and anchors none")
    end)
    KW.DragHandle = realDH
    unlock(false)
    if not ok then error(err, 0) end
  end)
end)

test("anchors: test_strip_width_floors_on_extent — the strip is as wide as the display, or its own label and marks", function()
  H.with(function()
    local _, inst = H.container("target")
    unlock(true)
    local h = inst.dragHandle
    local widths = {}
    rawset(h, "SetWidth", function(_, w) widths[#widths + 1] = w end)
    local ok, err = pcall(function()
      inst.dragExtent:__setGeom(h:Measure() + 120, 30)
      h:Place()
      assertEqual(widths[#widths], h:Measure() + 120, "a wide display: its width")
      inst.dragExtent:__setGeom(4, 30)
      h:Place()
      assertEqual(widths[#widths], h:Measure(), "a narrow one: the strip's own measure")
    end)
    rawset(h, "SetWidth", nil)
    unlock(false)
    if not ok then error(err, 0) end
  end)
end)

--- Spy on `h`'s width as the client would answer it: SetWidth arms the read, and Measure grows with
--- the label it was last given (the mock's font strings measure 0 wide, so a label could not move it
--- otherwise).
local function liveWidth(h)
  local D = M.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE
  local bare = D.FIT_SLACK + h:Reserve() * 2
  local measure = rawget(h, "Measure")
  rawset(h, "SetWidth", function(self, w) self:__setGeom(w, D.HEIGHT) end)
  rawset(h, "Measure", function(self) return bare + 6 * #(self.__label or "") end)
  return bare, function() rawset(h, "SetWidth", nil); rawset(h, "Measure", measure) end
end

--- The width the TestStrip was last given while `fn` runs.
local function stripWidth(strip, fn)
  local w
  rawset(strip, "SetWidth", function(_, v) w = v end)
  local ok, err = pcall(fn)
  rawset(strip, "SetWidth", nil)
  if not ok then error(err, 0) end
  return w
end

test("anchors: test_locked_preview_strip_width — locked, the TestStrip is as wide as the display or the bare marks, whatever the last unlock left", function()
  -- PS-RM review F1: the anchor dock sizes the strip to the hidden drag strip (the HUD dock pinned it
  -- to the root's two top corners). red under: a hidden drag strip that keeps the label (the name and
  -- the TEST tag) of the last unlock, so the same display drew a wider TestStrip after an unlock.
  H.with(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local strip, h = inst.strips.test, inst.dragHandle
    local bare, restore = liveWidth(h)
    local ok, err = pcall(function()
      local function locked()
        return stripWidth(strip, function()
          NS.SetTestMode(false, "test")
          assertTrue(NS.SetTestMode(true, "test"))
        end)
      end
      inst.dragExtent:__setGeom(40, 20)
      assertTrue(bare > 40, "a display narrower than the bare marks")
      local before = locked()
      assertEqual(before, bare, "a narrow display: the bare marks' width, never the display's 40")
      unlock(true)
      assertTrue(#h.__label > 0 and h:IsShown(), "unlocked: the strip carries the name and the tag")
      unlock(false)
      assertEqual(h.__label, "", "locked again: the hidden strip carries no label")
      assertEqual(locked(), before, "the same width after an unlock and a lock")
      inst.dragExtent:__setGeom(bare + 60, 20)
      assertEqual(locked(), bare + 60, "a wide display: its own width")
    end)
    restore()
    NS.SetTestMode(false, "test")
    if not ok then error(err, 0) end
  end)
  NS.EndModes("test reset")
end)

test("anchors: test_refresh_lift_spares_hidden_and_combat — a re-layout re-places the strip only while something shows, out of combat", function()
  -- PS-RM review N1: Layout calls RefreshLift on every root resize (a locked display's text change).
  -- red under: a RefreshLift that places (and re-measures) a hidden strip, or does so in combat,
  -- where the library's OnSizeChanged watch on the extent places it without the re-measure.
  H.with(function()
    local _, inst = H.container("target")
    unlock(true)
    unlock(false)
    local h = inst.dragHandle
    local real, n = h.Place, 0
    rawset(h, "Place", function(self) n = n + 1; return real(self) end)
    local ok, err = pcall(function()
      local function lift(up)
        n = 0
        local top = extentAndStrip(inst, function() NS.Anchors.Screen.SetLift(inst, up) end)
        assertEqual(top[5], up, "the extent follows the reach every time")
        return n
      end
      assertEqual(lift(5), 0, "locked, nothing shown: no re-place")
      unlock(true)
      assertTrue(lift(6) >= 1, "unlocked: the shown strip is placed")
      M.InCombatLockdown = function() return true end
      assertEqual(lift(7), 0, "in combat: the extent's resize places it, not the host")
      M.InCombatLockdown = function() return false end
      unlock(false)
      assertTrue(NS.SetTestMode(true, "test"))
      assertTrue(lift(8) >= 1, "locked with the TestStrip showing: placed (its width follows)")
    end)
    M.InCombatLockdown = function() return false end
    rawset(h, "Place", real)
    NS.SetTestMode(false, "test")
    NS.Anchors.Screen.SetLift(inst, 0)
    if not ok then error(err, 0) end
  end)
  NS.EndModes("test reset")
end)

test("anchors: test_strip_flips_at_screen_top — near the top the drag strip and the TestStrip go under the display together", function()
  -- red under: the HUD dock beside a host-placed handle (the strip flipped alone, the handle stayed
  -- over the screen's edge).
  local scr = dofile("tests/_kit/mock_screen.lua")(M, { width = 1920, height = 1080, scale = 1 })
  local GAP = M.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.GAP
  local ok, err = pcall(H.with, function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local strip, h, ext = inst.strips.test, inst.dragHandle, inst.dragExtent
    strip:__setGeom(200, 18)
    local function at(top)
      rawset(ext, "GetTop", function() return top end)
      rawset(ext, "GetBottom", function() return top - 30 end)
      rawset(ext, "GetEffectiveScale", function() return 1 end)
    end
    at(600)
    assertEqual(h:Place(), "TOP", "mid-screen: on top")
    assertFalse(strip:IsFlipped(), "the TestStrip with it")
    at(1075)
    local calls = H.points(strip, function() h:Place() end)
    assertTrue(h:IsFlipped() and strip:IsFlipped(), "at the top: both flipped")
    local p = calls[#calls] or {}
    assertEqual(p[1] .. " " .. p[3] .. " " .. p[5], "TOP BOTTOM " .. -GAP, "the TestStrip under the extent")
    unlock(true)
    assertEqual(h:Side(), "BOTTOM", "unlocked, the drag strip sits under the display")
    unlock(false)
    NS.SetTestMode(false, "test")
  end)
  scr.restore()
  NS.EndModes("test reset")
  if not ok then error(err, 0) end
end)

test("anchors: test_every_move_places_strip — a drag's stop, an apply, a lock change and a re-layout each place the strip", function()
  -- red under: a place spec with no onDrop and no host Place call (the library places only on show,
  -- hide and resize, so a moved display would keep a stale side and width).
  H.with(function()
    local id, inst = H.container("target")
    unlock(true)
    local h = inst.dragHandle
    local real, n = h.Place, 0
    rawset(h, "Place", function(self) n = n + 1; return real(self) end)
    local ok, err = pcall(function()
      local function placed(what, fn)
        n = 0
        fn()
        assertTrue(n >= 1, what .. " places the strip")
      end
      placed("a drag's stop", function()
        rawset(inst.frame, "GetPoint", function() return "CENTER", M.UIParent, "CENTER", 10, 20 end)
        h:__fire("OnDragStart")
        h:__fire("OnDragStop")
        rawset(inst.frame, "GetPoint", nil)
      end)
      placed("the apply a save asks for", function() NS.CM.FlushPending() end)
      placed("Reset position", function()
        NS.ResetPositions()
        NS.CM.FlushPending()
      end)
      placed("an appearance pass", function()
        NS.CM.RequestApply()
        NS.CM.FlushPending()
      end)
      placed("a re-layout to a new size", function()
        inst.width = (inst.width or 0) + 37
        inst:Layout()
      end)
      placed("an outside caption's reach", function() NS.Anchors.Screen.SetLift(inst, 0, 14) end)
      placed("a lock", function() unlock(false) end)
      assertEqual(NS.CM.Get(id).anchor.x, 0, "and the drop was saved by DragStop, then reset")
    end)
    rawset(h, "Place", nil)
    NS.Anchors.Screen.SetLift(inst, 0, 0)
    unlock(false)
    if not ok then error(err, 0) end
  end)
end)

test("anchors: test_extent_clears_below — a flipped strip clears an outside-bottom caption and a stand-in below", function()
  -- red under: an extent on the root alone (a strip flipped under the display would cover them).
  H.with(function()
    local _, inst = H.container("target")
    unlock(true)
    local function bottom(fn)
      local calls = H.points(inst.dragExtent, fn)
      for _, p in ipairs(calls) do if p[1] == "BOTTOMLEFT" then return p[5] end end
    end
    assertEqual(bottom(function()
      inst.captionDrop = 12
      NS.Anchors.Screen.RefreshLift(inst)
    end), -12, "an outside-bottom caption's reach")
    assertEqual(bottom(function() NS.Anchors.Screen.SetLift(inst, 0, 9) end), -12, "a shorter stand-in: the caption's")
    assertEqual(bottom(function() NS.Anchors.Screen.SetLift(inst, 0, 20) end), -20, "a longer one wins")
    inst.captionDrop = 0
    NS.Anchors.Screen.SetLift(inst, 0, 0)
    unlock(false)
  end)
end)
