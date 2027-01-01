-- tests/test_modes.lua — Test mode and Sim mode (preview-mode, options-ui-§15): session state with one
-- writer each (core/RangeMaster.lua), reached by the Master controls checkboxes, the launcher menu,
-- `/rm test` and `/rm sim`, refused in combat and ended by it, announced on MODE_CHANGED, and never
-- persisted; and what each mode draws (modules/Preview.lua, modules/Sim.lua; the v0.1.0 plan, Task 7).

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function off()
  NS.EndModes("test reset")
  M.InCombatLockdown = function() return false end
end

--- Run `fn` with InCombatLockdown answering true.
local function inCombat(fn)
  M.InCombatLockdown = function() return true end
  local ok, err = pcall(fn)
  M.InCombatLockdown = function() return false end
  if not ok then error(err, 0) end
end

--- Count MODE_CHANGED messages and their payloads while `fn` runs.
local function heard(fn)
  local got = {}
  local probe = NS.NewBusTarget()
  probe:RegisterMessage(NS.MSG.MODE_CHANGED, function(_, mode, on)
    got[#got + 1] = mode .. "=" .. tostring(on)
  end)
  fn()
  probe:UnregisterAllMessages()
  return got
end

test("modes: each writer sets its mode, announces once on a change, and a repeat is silent", function()
  off()
  local got = heard(function()
    assertTrue(NS.SetTestMode(true, "test"), "the start was accepted")
    assertTrue(NS.SetTestMode(true, "test"), "a repeat answers true")
    NS.SetTestMode(false, "test")
    assertTrue(NS.SetSimMode(true, "test"), "Sim mode too")
  end)
  assertEqual(table.concat(got, ","), "test=true,test=false,sim=true", "one message per change")
  assertTrue(NS.IsSimMode(), "Sim mode is still on")
  off()
end)

test("modes: test_refuse_in_combat — a start is refused in combat with one gray line, and nothing changes", function()
  -- red under: a setMode with no combat gate.
  off()
  M.__resetPrinted()
  inCombat(function()
    assertFalse(NS.SetTestMode(true, "test"), "Test mode refused")
    assertFalse(NS.SetSimMode(true, "test"), "Sim mode refused")
  end)
  assertFalse(NS.IsTestMode() or NS.IsSimMode(), "neither mode started")
  local printed = M.__printed()
  assertEqual(#printed, 2, "one line per refusal: " .. table.concat(printed, " / "))
  assertTrue(printed[1]:find("|cff808080", 1, true) ~= nil, "the refusal is gray: " .. printed[1])
end)

test("modes: test_combat_ends_modes — entering combat ends both modes", function()
  off()
  -- The two are never on together (each refuses beside the other), so each is ended on its own.
  NS.SetTestMode(true, "test")
  NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
  assertFalse(NS.IsTestMode(), "combat ended Test mode")
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
  assertTrue(NS.SetSimMode(true, "test"))
  NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
  assertFalse(NS.IsSimMode(), "combat ended Sim mode")
  NS.SetTestMode(true, "test")
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
  assertTrue(NS.IsTestMode(), "leaving combat ends nothing")
  off()
end)

test("modes: neither mode is ever written to SavedVariables", function()
  off()
  M.__resetSvWrites()
  NS.SetTestMode(true, "test")
  NS.SetTestMode(false, "test")
  assertTrue(NS.SetSimMode(true, "test"))
  off()
  assertEqual(#M.__svWrites(), 0, "a preview mode wrote SavedVariables")
end)

test("modes: /rm test and /rm sim toggle, take on and off, and refuse another word", function()
  off()
  NS.Slash:OnSlash("test")
  assertTrue(NS.IsTestMode(), "a bare /rm test turns it on")
  NS.Slash:OnSlash("test")
  assertFalse(NS.IsTestMode(), "and off again")
  NS.Slash:OnSlash("sim on")
  assertTrue(NS.IsSimMode(), "/rm sim on")
  NS.Slash:OnSlash("sim on")
  assertTrue(NS.IsSimMode(), "on is a set, not a toggle")
  NS.Slash:OnSlash("sim off")
  assertFalse(NS.IsSimMode(), "/rm sim off")
  M.__resetPrinted()
  NS.Slash:OnSlash("test maybe")
  assertFalse(NS.IsTestMode(), "an unknown word changes nothing")
  assertTrue((M.__printed()[1] or ""):find("Usage: /rm test", 1, true) ~= nil, "and prints the usage")
  off()
end)

test("modes: the Master controls carry Test mode, then Sim mode, as session rows on the one writer", function()
  off()
  local testAt, simAt
  for i, row in ipairs(NS.Schema) do
    if row.path == "state.testMode" then testAt = i end
    if row.path == "state.sim" then simAt = i end
  end
  assertTrue(testAt ~= nil and simAt ~= nil, "both rows are composed")
  assertEqual(simAt, testAt + 1, "Sim mode sits straight after Test mode (options-ui-§15)")
  assertTrue(NS.Schema[testAt].sessionOnly, "Test mode is session-only")
  NS.SetByPath("state.testMode", true)
  assertTrue(NS.IsTestMode(), "the checkbox reaches NS.SetTestMode")
  assertTrue(NS.GetSetting("state.testMode"), "and reads the mode back")
  NS.SetByPath("state.testMode", false)
  NS.SetByPath("state.sim", true)
  assertTrue(NS.IsSimMode(), "the Sim mode box reaches the sim toggle")
  off()
end)

test("modes: Reset all settings ends test mode, and a reset with test mode off says nothing of it", function()
  -- options-ui-§15: test mode is ended by Reset all settings because its row declares default =
  -- false (LibKa0s v1.130.0, OptionsComposeMaster minor 2). Red under OptionsComposeMaster 1, whose row
  -- carried no default, so the reset never reached NS.SetTestMode.
  local E = dofile("tests/settings_env.lua")
  off()
  E.with(function()
    local row
    for _, r in ipairs(NS.Schema) do if r.path == "state.testMode" then row = r end end
    assertEqual(row and row.default, false, "the composed row declares default = false")
    assertTrue(NS.SetTestMode(true, "test"), "test mode on")
    local got = heard(function() E.capture(function() NS.Helpers.RestoreAllDefaults() end) end)
    assertFalse(NS.IsTestMode(), "Reset all settings ended it")
    assertEqual(table.concat(got, ","), "test=false", "through the one writer, announced once")
    local lines
    got = heard(function() lines = E.capture(function() NS.Helpers.RestoreAllDefaults() end) end)
    assertEqual(#got, 0, "with test mode off the reset changes no mode")
    for _, line in ipairs(lines) do
      assertTrue(line:lower():find("test mode", 1, true) == nil, "and prints nothing about it: " .. line)
    end
  end)
  off()
end)

local function launcherObject()
  if not M.LibStub("LibDataBroker-1.1", true) then
    local ldb = M.LibStub:NewLibrary("LibDataBroker-1.1", 4)
    ldb.objects = {}
    function ldb:NewDataObject(name, tbl)
      if self.objects[name] then return nil end
      self.objects[name] = tbl
      return tbl
    end
    function ldb:GetDataObjectByName(name) return self.objects[name] end
    local icons = M.LibStub:NewLibrary("LibDBIcon-1.0", 45)
    icons.Register = function() end
    icons.Show     = function() end
    icons.Hide     = function() end
  end
  NS.Launcher:Register()
  return NS.Launcher:Object()
end

test("modes: test_launcher_and_slash_same_handler — the launcher menu is Enabled, Locked, Test mode, Sim mode, each the verb's handler", function()
  -- launcher-§2: the entries the roster row records, and each toggle the slash verb's own handler.
  off()
  local object = launcherObject()
  local Menu = dofile("tests/mock_menu.lua")(M)
  Menu.install()
  local ok, err = pcall(function()
    object.OnClick(object, "RightButton")
    local menu = assert(Menu.last, "the right click opened no menu")
    assertEqual(table.concat(menu:Texts(), " / "), "Enabled / Locked / Test mode / Sim mode")
    local real, calls = NS.Slash.ToggleTestMode, 0
    NS.Slash.ToggleTestMode = function() calls = calls + 1; return real() end
    menu:Click("Test mode")
    NS.Slash.ToggleTestMode = real
    assertEqual(calls, 1, "the Test mode entry runs `/rm test`'s handler")
    assertTrue(NS.IsTestMode(), "and the mode is on")
    object.OnClick(object, "RightButton")
    assertTrue(Menu.last:Checked("Test mode"), "the entry reads the mode on the next open")
    Menu.last:Click("Test mode")
    object.OnClick(object, "RightButton")
    Menu.last:Click("Sim mode")
    assertTrue(NS.IsSimMode(), "the Sim mode entry starts the sim")
  end)
  Menu.remove()
  off()
  assertTrue(ok, tostring(err))
end)

-- ---------------------------------------------------------------------------
-- What the modes draw (modules/Preview.lua, modules/Sim.lua)
-- ---------------------------------------------------------------------------

local H = dofile("tests/anchors_env.lua")
local installPaint = dofile("tests/_kit/mock_paint.lua")

--- H.with under the kit's paint recorder (font strings that keep their text, frames their opacity and
--- scale), with the combat edge put back however the case ends.
local function withEnv(body)
  local restore = installPaint(M)
  local ok, err = pcall(H.with, body)
  restore()
  M.InCombatLockdown = function() return false end
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
  if not ok then error(err, 0) end
end
local EN = "\226\128\147"

--- The instance drawing container `id`: its own, or (for a `nameplates` container) its stand-in.
local function drawn(id) return NS.Container.Get(id) end

--- Run `body` with the client naming each spell in `named` (id -> { name, maxRange }) and the player
--- knowing each id `known` marks; the kit's mocks name nothing and know nothing otherwise.
local function withSpellbook(named, known, body)
  local book, spell = M.C_SpellBook, M.C_Spell
  local realKnown, realInfo = book.IsSpellKnown, spell.GetSpellInfo
  book.IsSpellKnown = function(id) return known[id] == true end
  spell.GetSpellInfo = function(id)
    local s = named[id]
    if s then return { name = s[1], iconID = 135846, castTime = 0, minRange = 0, maxRange = s[2], spellID = id } end
    return realInfo(id)
  end
  local ok, err = pcall(body)
  book.IsSpellKnown, spell.GetSpellInfo = realKnown, realInfo
  if not ok then error(err, 0) end
end

test("modes: test_test_mode_placeholders_all_containers — every enabled container shows a placeholder", function()
  off()
  withEnv(function()
    M.__unitExists.target = false
    local ids = {
      screen   = NS.CM.Create("target"),
      combat   = NS.CM.Create("focus", { visibility = { combat = "in" } }),
      frame    = NS.CM.Create("pet", { anchor = { mode = "frame", frame = { provider = "custom", name = "NoSuchFrame" } } }),
      ownPlate = NS.CM.Create("target", { anchor = { mode = "nameplate" } }),
      plates   = NS.CM.Create("nameplates", { anchor = { mode = "nameplate" } }),
      cursor   = NS.CM.Create("mouseover", { anchor = { mode = "cursor" } }),
    }
    local disabled = NS.CM.Create("target", { enabled = false })
    NS.CM.FlushPending()
    for name, id in pairs(ids) do
      local inst = drawn(id)
      assertFalse(inst ~= nil and inst.frame:IsShown(), name .. " is hidden before Test mode")
    end
    assertTrue(NS.SetTestMode(true, "test"))
    for name, id in pairs(ids) do
      local inst = drawn(id)
      assertTrue(inst ~= nil, name .. " has an instance in Test mode")
      assertTrue(inst.frame:IsShown(), name .. " shows its placeholder")
      assertEqual(inst.elements.number.fs:GetText(), "20" .. EN .. "25", name .. " reads the placeholder range")
      assertEqual(inst.state, "known", name .. " drew it through the real render path")
      -- red under: a redraw that never shows the strip.
      local strip = inst.strips and inst.strips.test
      assertTrue(strip and strip:IsShown(), name .. " carries the test strip")
      assertEqual(strip.kind, "test", name .. "'s strip is the amber Test mode flavor")
    end
    -- red under: no screen-point fallback (present() placing nothing while the anchor is missing).
    for _, name in ipairs({ "frame", "ownPlate" }) do
      local a, inst = NS.CM.Get(ids[name]).anchor, drawn(ids[name])
      local calls = H.points(inst.frame, function() inst:Rerender() end)
      assertEqual(#calls, 1, name .. " is placed once a draw")
      local point, rel, relPoint, x, y = unpack(calls[1])
      assertEqual(point, NS.Anchors.Point(a.point), name .. " sits at its stored point")
      assertTrue(rel == M.UIParent, name .. " is placed on UIParent while its own anchor is missing")
      assertEqual(relPoint, NS.Anchors.Point(a.relPoint), name .. "'s relative point")
      assertEqual(x, NS.Anchors.Offset(a.x), name .. "'s x")
      assertEqual(y, NS.Anchors.Offset(a.y), name .. "'s y")
    end
    assertEqual(drawn(disabled), nil, "a disabled container shows nothing")
    assertEqual(NS.Preview.Kind(), "test")
    NS.SetTestMode(false, "test")
    assertEqual(NS.Preview.Kind(), nil)
    assertEqual(drawn(ids.plates), nil, "the nameplates stand-in goes with the mode")
    for name, id in pairs(ids) do
      local inst = drawn(id)
      assertFalse(inst ~= nil and inst.frame:IsShown(), name .. " is hidden again")
      if inst then
        assertTrue(inst.strips and inst.strips.test, name .. " kept its strip")
        -- The kit's fade is instant, so the root hid at once and its strip with it (a live fade-out
        -- keeps it on until the real Hide: test_preview_end_keeps_the_strip_through_the_fade_out).
        assertFalse(inst.strips.test:IsShown(), name .. "'s strip is hidden with its root")
      end
    end
    assertFalse(NS.Range.HasSource(), "the live range is back")
  end)
  off()
end)

test("modes: test_preview_end_keeps_the_strip_through_the_fade_out — ending Test mode or a sweep leaves the display's strip on until its fade-out ends, and a live show mid-fade takes it off", function()
  -- red under: showStrips hiding every strip the moment the preview ends (modules/Container.lua),
  -- so the display fades out still drawing the placeholder with no marker (preview-mode, the marker
  -- in every state that shows placeholder data; docs/test-sim/2026-12-16 TS-1).
  off()
  local W = M.LibStub("LibKa0s-Widgets-1.0")
  withEnv(function(p)
    p.general = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }
    M.__unitExists.target = false
    local _, inst = H.container("target")
    local f = inst.frame
    W.FadeMode("live")
    local ok, err = pcall(function()
      for _, kind in ipairs({ "test", "sim" }) do
        local set = kind == "test" and NS.SetTestMode or NS.SetSimMode
        assertTrue(set(true, "test"), kind .. " started")
        W.FadeStep(1)
        local strip = inst.strips and inst.strips[kind]
        assertTrue(f:IsShown() and strip and strip:IsShown(), kind .. ": shown with its strip")
        set(false, "test")
        assertEqual(W.FadeIsFading(f), "out", kind .. ": the display fades out")
        assertTrue(strip:IsShown(), kind .. ": and keeps its strip while it fades")
        W.FadeStep(0.5)
        assertFalse(f:IsShown(), kind .. ": hidden at the fade-out's end, the strip with it")
      end
      -- A live show mid-fade: the fade reverses and the strip goes at once (live data, no marker).
      assertTrue(NS.SetTestMode(true, "test"))
      W.FadeStep(1)
      NS.SetTestMode(false, "test")
      W.FadeStep(0.05)
      assertEqual(W.FadeIsFading(f), "out")
      assertTrue(inst.strips.test:IsShown(), "the strip rides the fade-out")
      M.__unitExists.target = true
      NS.Range.BeginTick()
      inst:Update(NS.Range.Get("target"))
      assertEqual(W.FadeIsFading(f), "in", "the target arriving reverses the fade")
      assertFalse(inst.strips.test:IsShown(), "and the strip is off at once")
      W.FadeStep(1)
      assertTrue(f:IsShown(), "the live display stays")
      assertFalse(inst.strips.test:IsShown() or inst.strips.sim:IsShown(), "with no strip")
    end)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
  end)
  off()
end)

test("modes: test_unlock_shows_all — unlocked shows every container out of combat, the absent ones on the placeholder", function()
  off()
  withEnv(function()
    M.__unitExists.target = true
    M.__unitExists.focus, M.__unitExists.mouseover, M.__unitExists.pet = false, false, false
    local ids = {
      target = NS.CM.Create("target"),
      focus  = NS.CM.Create("focus"),
      cursor = NS.CM.Create("mouseover", { anchor = { mode = "cursor" } }),
      frame  = NS.CM.Create("pet", { anchor = { mode = "frame", frame = { provider = "custom", name = "NoSuchFrame" } } }),
      plates = NS.CM.Create("nameplates", { anchor = { mode = "nameplate" } }),
    }
    NS.CM.FlushPending()
    for _, name in ipairs({ "focus", "cursor", "frame" }) do
      local inst = drawn(ids[name])
      assertFalse(inst ~= nil and inst.frame:IsShown(), name .. " is hidden while locked: no unit")
    end
    local function shownAll(why)
      for name, id in pairs(ids) do
        local inst = drawn(id)
        assertTrue(inst ~= nil and inst.frame:IsShown(), name .. " shows " .. why)
      end
    end
    NS.SetByPath("locked", false)
    -- red under: unlock moving only the drag strips (focus, mouseover and the plates stay hidden).
    shownAll("while unlocked")
    local focus = drawn(ids.focus)
    assertEqual(focus.state, "none", "an absent unit keeps its own state")
    assertEqual(focus.elements.number.fs:GetText(), "20" .. EN .. "25", "and draws the placeholder")
    assertFalse(focus.strips and focus.strips.test and focus.strips.test:IsShown(), "no preview strip")
    assertFalse(NS.IsTestMode(), "unlock is not Test mode")

    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertFalse(drawn(ids.focus).frame:IsShown(), "combat puts each container back on its own rules")
    assertTrue(drawn(ids.target).frame:IsShown(), "a unit that is there still shows")
    assertEqual(drawn(ids.plates), nil, "and parks the nameplates stand-in")
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    shownAll("again once combat ends")

    NS.SetByPath("locked", true)
    for _, name in ipairs({ "focus", "cursor", "frame" }) do
      assertFalse(drawn(ids[name]).frame:IsShown(), name .. " hides again once locked")
    end
    assertEqual(drawn(ids.plates), nil, "the stand-in goes with the unlock")
  end)
  M.__unitExists.target = false
  NS.SetByPath("locked", true)
  off()
end)

test("modes: test_test_strip_on_late_instances — a container or plate that appears during Test mode wears the strip", function()
  -- red under: an Acquire or AcquirePlate that never shows the running preview's strip.
  off()
  withEnv(function()
    H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local id, inst = H.container("focus")
    assertTrue(inst ~= nil and inst.frame:IsShown(), "the new container shows its placeholder")
    local strip = inst.strips and inst.strips.test
    assertTrue(strip and strip:IsShown(), "and carries the test strip")
    -- A pooled frame coming back (park hid its strip) wears it again.
    NS.CM.Delete(id)
    NS.CM.FlushPending()
    local _, again = H.container("pet")
    assertTrue(again.frame == inst.frame, "the deleted container's frame came back from the pool")
    assertTrue(again.strips and again.strips.test and again.strips.test:IsShown(), "a reused frame wears it again")
    -- A plate added while the preview runs.
    local plates = NS.CM.Create("nameplates", { anchor = { mode = "nameplate" } })
    NS.CM.FlushPending()
    H.plate("nameplate1", true)
    H.added("nameplate1")
    local plate = NS.Container.GetPlate(plates, "nameplate1")
    assertTrue(plate ~= nil, "the plate has an instance")
    assertTrue(plate.strips and plate.strips.test and plate.strips.test:IsShown(), "and it wears the strip")
    -- PS-RM: a per-plate instance wears no drag strip, so its TestStrip stays on its own top edge.
    assertTrue(plate.dragHandle == nil and plate.strips.test.__dock.dock == "hud"
      and plate.strips.test.__dock.target == plate.frame, "docked on the plate instance itself")
    NS.SetTestMode(false, "test")
    assertFalse(again.strips.test:IsShown() or plate.strips.test:IsShown(), "the strips go with the mode")
  end)
  off()
end)

test("modes: test_strip_clears_drag_handle — a strip built while locked docks beyond the handle an unlock shows", function()
  -- red under: a strip docked before the drag handle existed, left over it.
  -- PS-RM re-pin (LibKa0s#120): the strip docks `dock = "anchor"` on the drag handle, which is built
  -- hidden for it (it was built on the first unlock and the strip re-docked then), and the library
  -- stacks it beyond the shown handle on the extent's side: GAP + the handle + GAP.
  local D = M.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE
  off()
  withEnv(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local strip = inst.strips.test
    local h = inst.dragHandle
    assertTrue(h and not h:IsShown(), "locked: the handle is built hidden, for the strip to dock on")
    assertTrue(strip.__dock.dock == "anchor" and strip.__dock.handle == h, "docked on the handle")
    NS.SetByPath("locked", false)
    assertTrue(inst.dragHandle == h and h:IsShown(), "the unlock showed that handle")
    local calls = H.points(strip, function() strip:Place() end)
    local point, rel, relPoint, _, y = unpack(calls[1])
    assertEqual(point, "BOTTOM")
    assertTrue(rel == inst.dragExtent and relPoint == "TOP", "on the display's top edge")
    assertEqual(y, D.GAP + D.HEIGHT + D.GAP, "stacked beyond the handle, never over it")
    NS.SetByPath("locked", true)
  end)
  off()
end)

--- Run `fn` with every frame made in it recording what it is anchored on (`__anchoredOn`).
local function recordingAnchors(fn)
  local real = M.CreateFrame
  M.CreateFrame = function(...)
    local f = real(...)
    rawset(f, "__anchoredOn", {})
    rawset(f, "SetPoint", function(self, _, rel)
      if type(rel) == "table" then table.insert(rawget(self, "__anchoredOn"), rel) end
    end)
    rawset(f, "ClearAllPoints", function(self) rawset(self, "__anchoredOn", {}) end)
    rawset(f, "SetAllPoints", function(self, rel) rawset(self, "__anchoredOn", { rel or self:GetParent() }) end)
    return f
  end
  local ok, err = pcall(fn)
  M.CreateFrame = real
  if not ok then error(err, 0) end
end

--- Whether `f`'s anchors reach `target`, through every frame it is anchored on.
local function reaches(f, target, seen)
  if f == target then return true end
  seen = seen or {}
  if type(f) ~= "table" or seen[f] then return false end
  seen[f] = true
  for _, rel in ipairs(rawget(f, "__anchoredOn") or {}) do
    if reaches(rel, target, seen) then return true end
  end
  return false
end

test("modes: test_strip_on_a_plate — a display on a nameplate wears its docked strip, and nothing raises", function()
  -- red under: LibKa0s-Widgets minor 27, whose HUD dock measured the root unguarded from its OnShow /
  -- OnSizeChanged hooks ("Can't measure restricted regions" on a plate; RangeMaster#17).
  off()
  withEnv(function() recordingAnchors(function()
    local plate = H.plate("nameplate1", true)
    M.__plates.target = plate
    M.__unitExists.target = true
    local _, inst = H.container("target", { anchor = { mode = "nameplate" } })
    assertTrue(NS.SetTestMode(true, "test"))
    assertTrue(inst.anchorPlate == plate, "the display sits on the target's plate")
    -- The client's rule: a region anchored on a plate cannot be measured.
    local function restrict(f)
      for _, m in ipairs({ "GetTop", "GetBottom", "GetLeft", "GetRight" }) do
        rawset(f, m, function(self)
          if reaches(self, plate) then error("Can't measure restricted regions") end
          return 100
        end)
      end
      rawset(f, "GetEffectiveScale", function() return 1 end)
    end
    restrict(inst.frame)
    local strip = inst.strips and inst.strips.test
    assertTrue(strip and strip:IsShown(), "it wears the test strip")
    -- PS-RM re-pin (LibKa0s#120): docked beyond the display's drag strip, which sits on the display.
    assertTrue(strip.__dock ~= nil and strip.__dock.dock == "anchor" and strip.__dock.handle == inst.dragHandle,
      "docked beyond the display's drag strip")
    assertTrue(reaches(strip, plate), "so it rides the plate too")
    restrict(strip)
    for _, f in ipairs({ inst.frame, strip }) do
      for _, script in ipairs({ "OnShow", "OnSizeChanged" }) do
        local ok, err = pcall(f.__fire, f, script)
        assertTrue(ok, script .. " raised on the plate: " .. tostring(err))
      end
    end
    assertTrue(pcall(strip.Place, strip), "a re-place raises nothing either")
    assertFalse(strip:IsFlipped(), "unflipped: the dock could not measure it")
    -- Off the plate (the target's plate gone, the preview places it on screen): the same strip.
    M.__plates.target = nil
    H.removed("nameplate1")
    assertTrue(inst.anchorPlate == nil, "off the plate")
    assertTrue(inst.strips.test == strip and strip:IsShown(), "the same strip, still shown")
    NS.SetTestMode(false, "test")
    assertFalse(strip:IsShown(), "the strip goes with the mode")
  end) end)
  M.__unitExists.target = false
  off()
end)

test("modes: test_sim_strip_and_pinned_panel — Sim mode wears the cyan strip, and its step panel cannot be closed while it runs", function()
  -- red under: a redraw with no strip, or a panel left with its default close mark.
  off()
  withEnv(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetSimMode(true, "test"))
    local strip = inst.strips and inst.strips.sim
    assertTrue(strip and strip:IsShown(), "the container carries the sim strip")
    assertEqual(strip.kind, "sim", "the cyan Sim mode flavor")
    assertFalse(inst.strips.test and inst.strips.test:IsShown(), "and not the test strip")
    local name = "RangeMasterSimPanel"
    local frame = _G[name]
    assertTrue(type(frame) == "table" and frame:IsShown(), "the step panel shows")
    local function closeShown() return frame.closeButton ~= nil and frame.closeButton:IsShown() end
    assertFalse(closeShown(), "with no close mark while the session runs")
    for _, n in ipairs(M.UISpecialFrames) do assertFalse(n == name, "and Escape does not close it") end
    NS.SetSimMode(false, "test")
    assertFalse(strip:IsShown(), "the strip goes with the mode")
    -- The pin is the descriptor's `panel.close = "session"` (LibKa0s Sim 8, G-21): pinned only while
    -- a session runs, so the idle panel a bare `/rm sim panel` opens has its close mark and closes on
    -- Escape. red under `close = false` (Sim 7): the idle panel stayed pinned.
    local function listed()
      local n = 0
      for _, f in ipairs(M.UISpecialFrames) do if f == name then n = n + 1 end end
      return n
    end
    local session = NS.Sim.Session()
    session:ShowPanel()
    assertTrue(frame:IsShown(), "the idle panel shows")
    assertTrue(closeShown(), "with its close mark once the session ended")
    assertEqual(listed(), 1, "and on UISpecialFrames once, so Escape closes it")
    session:HidePanel()
    assertFalse(frame:IsShown(), "HidePanel still closes it")
    -- A new session pins it again.
    assertTrue(NS.SetSimMode(true, "test"))
    assertTrue(frame:IsShown() and not closeShown(), "a new session pins the panel again")
    assertEqual(listed(), 0, "and takes it off UISpecialFrames")
    NS.SetSimMode(false, "test")
  end)
  off()
end)

test("modes: Test mode keeps the ticker reading the placeholder while it is on", function()
  off()
  withEnv(function()
    M.__unitExists.target = false
    local id = NS.CM.Create("target")
    NS.CM.FlushPending()
    assertFalse(NS.Ticker.IsRunning(), "no live unit: no ticker")
    NS.SetTestMode(true, "test")
    assertTrue(NS.Ticker.IsRunning(), "the placeholder is live")
    withSpellbook({ [116] = { "Frostbolt", 40 } }, { [116] = true }, function()
      assertEqual(NS.Range.InSpellRange(116, "target"), true, "a known chip reads in range")
    end)
    NS.SetTestMode(false, "test")
    assertFalse(NS.Ticker.IsRunning(), "and stops with it")
    assertFalse(drawn(id).frame:IsShown())
  end)
  off()
end)

--- r, g, b of the first edge strip of spell chip `chip` as last painted (the paint recorder's record).
local function edgeRGB(chip)
  local c = chip.edge[1].__color or {}
  return c[1], c[2], c[3]
end

--- Whether `chip`'s edge is painted in skin token `token` (the colors modules/Elements_Spells.lua reads).
local function edgeIs(chip, token)
  local r, g, b = edgeRGB(chip)
  local wr, wg, wb = NS.Skin.Color(token)
  return type(r) == "number" and type(wr) == "number"
    and math.abs(r - wr) < 1e-6 and math.abs(g - wg) < 1e-6 and math.abs(b - wb) < 1e-6
end

test("modes: test_preview_chip_matches_live — Test mode and the sweep draw a question-mark chip and a spell the character does not know in the unknown color, a known spell lit", function()
  -- red under: a preview source that answers a chip without asking whether the live engine would
  -- (Test mode's InSpell answering true for every ID; the sweep's inSpell never asking IsSpellKnown),
  -- so the question mark and another class's spell drew in range where live they never light.
  off()
  local savedClass = M.__context.classToken
  local ok, err = pcall(withEnv, function()
    M.__context.classToken = "MAGE"
    M.__unitExists.target = false
    -- 116 a known spell, 999999 no spell the client names, 585 a named spell this character lacks.
    withSpellbook({ [116] = { "Frostbolt", 40 }, [585] = { "Smite", 40 } }, { [116] = true }, function()
      local _, inst = H.container("target",
        { elements = { spells = { enabled = true, list = { MAGE = { 116, 999999, 585 } } } } })
      local function answers()
        local out = {}
        for i, id in ipairs({ 116, 999999, 585 }) do out[i] = tostring(NS.Range.InSpellRange(id, "target")) end
        return table.concat(out, ",")
      end
      local function looks(why)
        local chips = inst.elements.spells.chips
        assertEqual(#chips, 3, why .. ": three chips")
        assertTrue(edgeIs(chips[1], "sem.good"), why .. ": the known spell is lit")
        assertTrue(edgeIs(chips[2], "sem.unknown"), why .. ": the question mark has no answer")
        assertTrue(edgeIs(chips[3], "sem.unknown"), why .. ": the unknown spell has no answer")
      end
      assertTrue(NS.SetTestMode(true, "test"))
      NS.Ticker.Refresh()
      assertEqual(answers(), "true,nil,nil", "Test mode answers as live would")
      looks("Test mode")
      NS.SetTestMode(false, "test")
      assertTrue(NS.SetSimMode(true, "test"))
      assertEqual(NS.Sim.Session():Steps()[1].yd, 0, "the sweep's first step is 0 yd")
      NS.Ticker.Refresh()
      assertEqual(answers(), "true,nil,nil", "the sweep's 0 yd step answers as live would")
      looks("the sweep at 0 yd")
      NS.SetSimMode(false, "test")
    end)
  end)
  M.__context.classToken = savedClass
  if not ok then error(err, 0) end
  off()
end)

test("modes: test_test_mode_draws_the_class_list — Test mode draws the logged-in class's stored list, re-styles on an editor write, and a full list draws 12 chips in one row", function()
  -- red under: a chip Style that cached the list at create, read the seeds over a stored list, or read
  -- another class's list (the player's own list is Test mode's chip sample: test-sim re-look
  -- 2026-12-14, TS-2).
  off()
  local savedClass = M.__context.classToken
  local ok, err = pcall(withEnv, function()
    M.__context.classToken = "MAGE"
    M.__unitExists.target = false
    local id = H.container("target", { elements = { spells = { enabled = true } } })
    local seeds = NS.CM.SeedChips()
    assertTrue(#seeds > 0, "the mage has seed chips on this client")
    assertTrue(NS.SetTestMode(true, "test"))
    local function row()
      NS.CM.FlushPending()
      local inst = drawn(id)
      assertTrue(inst ~= nil and inst.frame:IsShown(), "the container shows in Test mode with no target")
      assertTrue(inst.strips and inst.strips.test and inst.strips.test:IsShown(), "with the amber strip")
      return inst.elements.spells
    end
    assertEqual(#row().chips, #seeds, "the mage's seeds, while nothing is stored")
    local full = { 116, 118, 120, 122, 133, 130, 475, 543, 1449, 1953, 2136, 2139 }
    assertEqual(#full, NS.CM.MAX_SPELL_CHIPS, "a full list")
    assertTrue(NS.CM.SetField(id, "elements.spells.list.MAGE", full), "the editor's write")
    local el = row()
    assertEqual(#el.chips, 12, "an editor write re-styles the row: 12 chips")
    assertEqual(el.w, 12 * 20 + 11 * 2, "in one row at the default 20 px, 2 px apart")
    assertEqual(el.h, 20, "one chip high")
    assertTrue(NS.CM.SetField(id, "elements.spells.list.PRIEST", { 585, 589 }), "a priest's list beside it")
    assertEqual(#row().chips, 12, "another class's list is never drawn")
    assertTrue(NS.CM.SetField(id, "elements.spells.list.MAGE", { 116 }), "a shorter list")
    el = row()
    assertEqual(#el.chips, 1, "the row follows the edit")
    assertEqual(el.w, 20)
    assertTrue(NS.CM.SetField(id, "elements.spells.list.MAGE", {}), "an empty write")
    assertEqual(#row().chips, #seeds, "returns the row to the seeds")
    NS.SetTestMode(false, "test")
  end)
  M.__context.classToken = savedClass
  if not ok then error(err, 0) end
  off()
end)

--- Play the running sweep one step at a time, a steady read between steps, half a second apart;
--- answers the target container's band after each step, until the session ends (bounded).
local function sweep(inst)
  local session = NS.Sim.Session()
  local bands = { inst.bandIndex }
  for _ = 1, 60 do
    if not session:IsActive() then break end
    M.__now = M.__now + 0.5
    session:Step()
    M.__now = M.__now + 0.5
    NS.Ticker.Refresh()
    if bands[#bands] ~= inst.bandIndex and session:IsActive() then bands[#bands + 1] = inst.bandIndex end
  end
  return bands
end

test("modes: test_sim_sweeps_bands — Sim mode walks 0 to 50 to 0 yd through every band, with sounds", function()
  off()
  withEnv(function()
    local played, savedPlay, savedNow = 0, M.PlaySoundFile, M.__now
    M.PlaySoundFile = function() played = played + 1 return true end
    local ok, err = pcall(function()
      local setId = NS.BandSets.Create("Sweep", "melee_ranged")
      for i = 1, 5 do NS.BandSets.SetBandSound(setId, i, NS.Presets.OOR_SOUND) end
      local _, inst = H.container("target", { bandSet = setId, sounds = { enabled = true } })
      M.__now = 50
      assertTrue(NS.SetSimMode(true, "test"))
      assertTrue(NS.Sim.IsRunning(), "a LibKa0s-Sim session runs")
      assertEqual(NS.Preview.Kind(), "sim")
      local steps = NS.Sim.Session():Steps()
      assertEqual(steps[1].yd, 0)
      assertEqual(steps[3].yd, 7, "the 7 yd step between 5 and 10 (Sim.EXTRA_YD)")
      assertEqual(steps[12].yd, 50, "out to 50 yd")
      assertEqual(steps[21].yd, 7, "7 yd on the way back too")
      assertEqual(steps[23].yd, 0, "and back to 0")
      assertEqual(steps[24].kind, "unknown", "then the unknown step")
      assertEqual(#steps, 25, "23 distances, the unknown step and the end")
      assertEqual(inst.bandIndex, 1, "the first step is in melee")
      M.__now = M.__now + 0.5
      NS.Ticker.Refresh()                -- the ticker's steady read settles melee, silently
      assertEqual(played, 0, "the first band is silent")
      local bands = sweep(inst)
      assertEqual(table.concat(bands, ","), "1,2,3,4,5,4,3,2,1,unknown", "every band, out and back, then unknown")
      assertEqual(played, 8, "a sound on each band entered after the first, none on unknown")
      assertFalse(NS.IsSimMode(), "the sweep ends the mode")
      assertFalse(NS.Range.HasSource())
      assertEqual(inst.elements.number.fs:GetText(), "20" .. EN .. "25", "the live range is drawn again")
    end)
    M.PlaySoundFile, M.__now = savedPlay, savedNow
    if not ok then error(err, 0) end
  end)
  off()
end)

test("modes: test_sim_paces_sounds — a sweep plays the band sounds its pace leaves room for, by the container's own delay and interval", function()
  -- red under: a sweep that stops reading the step delay, or band sounds timed by anything but the
  -- container's own Sound delay and Sound interval (test-sim re-look 2026-12-31, TS-1).
  off()
  --- Sounds heard over one sweep of the five Melee / Ranged bands (eight crossings) at `pace` seconds a
  --- step, the ticker reading every 0.1 s between steps as it does live.
  local function heardAt(pace, delay, interval)
    local played = 0
    withEnv(function()
      local savedPlay, savedNow = M.PlaySoundFile, M.__now
      M.PlaySoundFile = function() played = played + 1 return true end
      local ok, err = pcall(function()
        local setId = NS.BandSets.Create("Paced", "melee_ranged")
        for i = 1, 5 do NS.BandSets.SetBandSound(setId, i, NS.Presets.OOR_SOUND) end
        H.container("target", { bandSet = setId, sounds = { enabled = true, delay = delay, interval = interval } })
        NS.SetByPath("general.simStepDelay", pace)
        M.__now = 50
        assertTrue(NS.SetSimMode(true, "test"))
        local session = NS.Sim.Session()
        local reads = math.floor(NS.Sim.StepDelay() * 10 + 0.5)
        for step = 1, 60 do
          if not session:IsActive() then break end
          for tick = 1, reads do
            M.__now = 50 + ((step - 1) * reads + tick) / 10
            NS.Ticker.Refresh()
          end
          session:Step()
        end
        assertFalse(session:IsActive(), "the sweep ran to its end")
      end)
      M.PlaySoundFile, M.__now = savedPlay, savedNow
      NS.db.profile.general.simStepDelay = 1
      if not ok then error(err, 0) end
    end)
    off()
    return played
  end
  assertEqual(heardAt(2, 0.2, 1), 8, "a slow sweep plays every crossing")
  assertEqual(heardAt(0.2, 0, 0), 8, "so does the fastest, on a container with no delay and no interval")
  local fast = heardAt(0.2, 0.2, 1)
  assertTrue(fast > 0 and fast < 8, "the fastest sweep skips what comes inside the interval: " .. fast)
  local late = heardAt(1, 2, 1)
  assertTrue(late > 0 and late < 8, "a delay longer than the step skips a band one step wide: " .. late)
  assertEqual(heardAt(5, 2, 1), 8, "and a slower pace brings them all back")
end)

test("modes: test_sim_shows_unknown — the sweep's last step draws the set's unknown label and color, and every chip reads no answer", function()
  -- red under: a sweep with no unknown step (the fake range always answers known, so the gray ? and
  -- a chip's no-answer look are reachable only live).
  off()
  withEnv(function()
    local setId = NS.BandSets.Create("Unknown look", "melee_ranged")
    local _, inst = H.container("target", { bandSet = setId })
    assertTrue(NS.SetSimMode(true, "test"))
    local session = NS.Sim.Session()
    local steps = session:Steps()
    assertEqual(steps[#steps].kind, "end", "the end step is last")
    assertEqual(steps[#steps - 1].kind, "unknown", "the unknown step comes just before it")
    assertEqual(steps[#steps - 1].label, "Range unknown")
    assertEqual(steps[#steps - 2].yd, 0, "after the walk back to 0 yd")
    for _ = 1, 60 do
      if session:Status().pos >= #steps - 1 or not session:IsActive() then break end
      session:Step()
    end
    assertTrue(session:IsActive(), "the session still runs on the unknown step")
    assertEqual(session:Status().pos, #steps - 1)
    NS.Ticker.Refresh()
    assertEqual(inst.bandIndex, "unknown", "every element draws the set's unknown band")
    local set = NS.BandSets.Get(setId)
    assertEqual(inst.elements.number.fs:GetText(), set.unknown.label, "the number reads the set's unknown label")
    local gray = set.unknown.color
    local r, g, b = inst.elements.number.fs:GetTextColor()
    local gr, gg, gb = gray.r or gray[1], gray.g or gray[2], gray.b or gray[3]
    assertTrue(math.abs(r - gr) < 1e-6 and math.abs(g - gg) < 1e-6 and math.abs(b - gb) < 1e-6,
      "in the set's unknown color")
    withSpellbook({ [116] = { "Frostbolt", 40 } }, { [116] = true }, function()
      assertEqual(NS.Range.InSpellRange(116, "target"), nil, "a known spell chip reads no answer")
    end)
    assertEqual(NS.Range.RoleInRange("ranged", "target"), nil, "a band rule reads no answer")
    session:Step()
    assertFalse(NS.IsSimMode(), "the end step ends the mode")
    assertEqual(inst.elements.number.fs:GetText(), "20" .. EN .. "25", "and the live range is drawn again")
  end)
  off()
end)

test("modes: the sweep's run plays on its own timers, and Sim mode off stops it", function()
  off()
  withEnv(function()
    local _, inst = H.container("target")
    NS.SetSimMode(true, "test")
    assertEqual(inst.elements.number.fs:GetText(), "0" .. EN .. "1", "the first step drew at once")
    M.__fireTimers()
    assertEqual(NS.Sim.Session():Status().pos, 2, "the next step came on a timer")
    NS.SetSimMode(false, "test")
    assertFalse(NS.Sim.IsRunning(), "the session stopped with the mode")
    assertFalse(NS.Range.HasSource())
  end)
  off()
end)

test("modes: Test mode is refused while a sim runs", function()
  off()
  withEnv(function()
    local _, inst = H.container("target")
    NS.SetSimMode(true, "test")
    assertEqual(NS.Preview.Kind(), "sim")
    assertEqual(inst.elements.number.fs:GetText(), "0" .. EN .. "1", "the sweep draws")
    M.__resetPrinted()
    assertFalse(NS.SetTestMode(true, "test"), "Test mode refused while the sim runs")
    assertEqual(#M.__printed(), 1, "with one line")
    NS.SetSimMode(false, "test")
    assertTrue(NS.SetTestMode(true, "test"), "accepted once it ends")
  end)
  off()
end)

test("modes: test_sim_refused_in_test_mode — every start route refuses a sim while Test mode is on, with one line", function()
  -- red under: a sim refusal that reads combat alone (preview-mode, *The in-game simulator*; the Sim
  -- major's H5): the sim starts over Test mode and Preview.Kind answers "sim".
  off()
  withEnv(function()
    local _, inst = H.container("target")
    assertTrue(NS.SetTestMode(true, "test"))
    local routes = {
      { "the writer", function() return NS.SetSimMode(true, "test") end },
      { "/rm sim", function() NS.Slash:OnSlash("sim") end },
      { "/rm sim on", function() NS.Slash:OnSlash("sim on") end },
      { "the toggle (box, launcher)", function() NS.ToggleSimMode() end },
      { "/rm sim start sweep", function() NS.Slash:OnSlash("sim start sweep") end },
    }
    for _, r in ipairs(routes) do
      M.__resetPrinted()
      local answer = r[2]()
      if r[1] == "the writer" then assertFalse(answer, "the writer answers false") end
      assertFalse(NS.Sim.IsRunning(), r[1] .. ": no session runs")
      assertFalse(NS.IsSimMode(), r[1] .. ": Sim mode stays off")
      assertEqual(NS.Preview.Kind(), "test", r[1] .. ": Test mode still draws")
      local printed = M.__printed()
      assertEqual(#printed, 1, r[1] .. ": one line: " .. table.concat(printed, " / "))
      assertTrue(printed[1]:find("Cannot start Sim mode while Test mode is on.", 1, true) ~= nil,
        r[1] .. ": the refusal names Test mode: " .. printed[1])
    end
    assertEqual(inst.elements.number.fs:GetText(), "20" .. EN .. "25", "the placeholder is still drawn")
    NS.SetTestMode(false, "test")
    assertTrue(NS.SetSimMode(true, "test"), "accepted once Test mode is off")
  end)
  off()
end)

test("modes: test_sim_refused_in_instance_or_group — a sim start in an instance or a group is refused on every route, Test mode still starts", function()
  -- red under: a sim refusal with no instance or group rule (preview-mode, *The in-game simulator*:
  -- refused "in combat, in an instance, or in a group"): the sweep starts.
  off()
  local ctx = M.__context
  local saved = { ctx.inInstance, ctx.instanceType, ctx.inGroup }
  local ok, err = pcall(withEnv, function()
    H.container("target")
    local cases = {
      { "an instance", function() ctx.inInstance, ctx.instanceType = true, "party" end,
        "Cannot start Sim mode in an instance." },
      { "a group", function() ctx.inGroup = true end, "Cannot start Sim mode in a group." },
    }
    for _, c in ipairs(cases) do
      ctx.inInstance, ctx.instanceType, ctx.inGroup = false, "none", false
      c[2]()
      for _, route in ipairs({ "writer", "sim", "sim start sweep" }) do
        M.__resetPrinted()
        if route == "writer" then
          assertFalse(NS.SetSimMode(true, "test"), c[1] .. ": the writer answers false")
        else
          NS.Slash:OnSlash(route)
        end
        assertFalse(NS.Sim.IsRunning(), c[1] .. ", " .. route .. ": no session runs")
        assertFalse(NS.IsSimMode(), c[1] .. ", " .. route .. ": Sim mode stays off")
        local printed = M.__printed()
        assertEqual(#printed, 1, c[1] .. ", " .. route .. ": one line: " .. table.concat(printed, " / "))
        assertTrue(printed[1]:find(c[3], 1, true) ~= nil, c[1] .. ", " .. route .. ": " .. printed[1])
      end
      assertTrue(NS.SetTestMode(true, "test"), c[1] .. ": Test mode is not refused there")
      NS.SetTestMode(false, "test")
    end
    ctx.inInstance, ctx.instanceType, ctx.inGroup = false, "none", false
    assertTrue(NS.SetSimMode(true, "test"), "accepted solo in the open world")
  end)
  ctx.inInstance, ctx.instanceType, ctx.inGroup = saved[1], saved[2], saved[3]
  off()
  if not ok then error(err, 0) end
end)

test("modes: NS.Compat.IsInInstance and IsInGroup read the client at call time, plain booleans", function()
  -- red under: no such members, or a member that caches its first answer.
  local ctx = M.__context
  local saved = { ctx.inInstance, ctx.instanceType, ctx.inGroup }
  ctx.inInstance, ctx.instanceType, ctx.inGroup = false, "none", false
  assertEqual(NS.Compat.IsInInstance(), false)
  assertEqual(NS.Compat.IsInGroup(), false)
  ctx.inInstance, ctx.instanceType, ctx.inGroup = true, "raid", 1
  assertEqual(NS.Compat.IsInInstance(), true, "read again, not cached")
  assertEqual(NS.Compat.IsInGroup(), true, "a truthy answer is a plain true")
  ctx.inInstance, ctx.instanceType, ctx.inGroup = saved[1], saved[2], saved[3]
end)

test("modes: test_sim_box_ticks_for_idle_panel — /rm sim panel ticks the Sim mode box and the launcher entry, and unticking hides the panel", function()
  -- red under: a box and a launcher entry that read the session alone (options-ui-§15, *Sim mode
  -- belongs here*: ticked while the sim window is shown or a session runs), or no panel.onShown.
  off()
  local object = launcherObject()
  local realRefresh, refreshed = NS.RefreshOptionsPanel, 0
  NS.RefreshOptionsPanel = function(...) refreshed = refreshed + 1; return realRefresh(...) end
  local ok, err = pcall(withEnv, function()
    H.container("target")
    local session = NS.Sim.Session()
    assertFalse(session:IsPanelShown(), "the panel starts hidden")
    assertFalse(NS.GetSetting("state.sim"), "the box starts unticked")
    NS.Sim.RunVerb("panel")
    assertTrue(session:IsPanelShown(), "/rm sim panel shows the idle panel")
    assertFalse(NS.Sim.IsRunning(), "and starts no session")
    assertTrue(refreshed >= 1, "the show refreshed the settings panel (panel.onShown)")
    assertTrue(NS.GetSetting("state.sim"), "the Sim mode box reads ticked")
    local Menu = dofile("tests/mock_menu.lua")(M)
    Menu.install()
    local okMenu, errMenu = pcall(function()
      object.OnClick(object, "RightButton")
      assertTrue(Menu.last:Checked("Sim mode"), "the launcher entry reads ticked")
    end)
    Menu.remove()
    if not okMenu then error(errMenu, 0) end
    NS.SetByPath("state.sim", false)
    assertFalse(session:IsPanelShown(), "unticking the box hides the idle panel")
    assertFalse(NS.Sim.IsRunning(), "and starts nothing")
    assertFalse(NS.GetSetting("state.sim"), "the box reads unticked again")
    -- With nothing shown, ticking starts the sweep as before.
    NS.SetByPath("state.sim", true)
    assertTrue(NS.Sim.IsRunning(), "ticking with nothing shown starts the sweep")
    NS.SetByPath("state.sim", false)
    assertFalse(NS.Sim.IsRunning(), "and unticking stops it")
    assertFalse(session:IsPanelShown(), "taking the panel with it")
  end)
  NS.RefreshOptionsPanel = realRefresh
  off()
  if not ok then error(err, 0) end
end)

test("modes: entering combat stops the sim session and puts the live range back", function()
  off()
  withEnv(function()
    local _, inst = H.container("target")
    NS.SetSimMode(true, "test")
    NS.SetTestMode(false, "test")
    M.InCombatLockdown = function() return true end
    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertFalse(NS.Sim.IsRunning(), "combat stopped the session")
    assertFalse(NS.IsSimMode())
    assertFalse(NS.Range.HasSource())
    assertEqual(inst.elements.number.fs:GetText(), "20" .. EN .. "25")
    M.InCombatLockdown = function() return false end
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
  end)
  off()
end)

test("modes: /rm sim passes any other word to the simulator's own verbs", function()
  off()
  withEnv(function()
    H.container("target")
    M.__resetPrinted()
    NS.Slash:OnSlash("sim status")
    assertTrue(#M.__printed() >= 1, "the status line printed in chat")
    NS.Slash:OnSlash("sim start sweep")
    assertTrue(NS.IsSimMode(), "a typed start turns Sim mode on")
    NS.Slash:OnSlash("sim stop")
    assertFalse(NS.IsSimMode(), "a typed stop turns it off")
  end)
  off()
end)

test("modes: the simulator's seam leaves no Compat member unwrapped", function()
  local seam = NS.Sim.Seam()
  assertTrue(seam ~= nil, "the seam exists")
  assertEqual(#seam:Unwrapped(), 0)
end)

-- ---------------------------------------------------------------------------
-- The previews and the band rules (dynamic-bands plan D3)
-- ---------------------------------------------------------------------------

local RULE_BANDS = {
  { from = 0, to = 5, label = "MELEE", rule = { type = "spell", role = "melee" } },
  { from = 5, to = 8, label = "DEAD", rule = { type = "gap" } },
  { from = 8, to = 35, label = "AUTO", rule = { type = "spell", role = "ranged" } },
  { from = 35, label = "OOR", rule = { type = "beyond" } },
}

--- Run `body` with NS.Range.Anchor answering a hunter's anchors as the client reports them (Auto
--- Shot 8-41, a Hawk Eye range), restored however it ends.
local function withHunterAnchors(body)
  local real = NS.Range.Anchor
  local A = { melee = { id = 2973, minRange = 0, maxRange = 5 }, ranged = { id = 75, minRange = 8, maxRange = 41 } }
  NS.Range.Anchor = function(role) return A[role] end
  local ok, err = pcall(body)
  NS.Range.Anchor = real
  if not ok then error(err, 0) end
end

test("modes: Sim mode answers band rules from its distance and the anchors' reported ranges", function()
  -- red under: a sweep whose rule bands read their yards (40 yd is past AUTO's 35 yd edge) or every
  -- chip's in-range answer (Auto Shot in range at 0 yd would never read MELEE first).
  off()
  withEnv(function()
    withHunterAnchors(function()
      local setId = NS.BandSets.Create("Sim rules", RULE_BANDS)
      local _, inst = H.container("target", { bandSet = setId })
      assertTrue(NS.SetSimMode(true, "test"))
      assertEqual(NS.Range.RoleInRange("ranged", "target"), false, "at 0 yd, inside Auto Shot's 8 yd min: false")
      local session = NS.Sim.Session()
      local bands = { inst.bandIndex }
      for _ = 1, 30 do
        session:Step()
        if not session:IsActive() then break end
        bands[#bands + 1] = inst.bandIndex
      end
      assertEqual(table.concat(bands, ","), "1,1,2,3,3,3,3,3,3,3,4,4,4,3,3,3,3,3,3,3,2,1,1,unknown",
        "melee to 5 yd, the dead zone at 7, Auto Shot to 41 yd, then beyond, out and back, then unknown")
    end)
  end)
  off()
end)

test("modes: Sim reads a melee anchor reported at 0 yd as melee reach, and walks through the dead zone (review D6)", function()
  -- red under: a reported max of 0 read as a real reach (MELEE false past 0 yd, DEAD from 1 to 7 yd).
  off()
  local realAnchor, realStep = NS.Range.Anchor, NS.Sim.STEP_YD
  local A = { melee = { id = 2973, minRange = 0, maxRange = 0 }, ranged = { id = 75, minRange = 8, maxRange = 41 } }
  NS.Range.Anchor = function(role) return A[role] end
  NS.Sim.STEP_YD = 1
  local ok, err = pcall(withEnv, function()
    local setId = NS.BandSets.Create("Sim melee 0", RULE_BANDS)
    local _, inst = H.container("target", { bandSet = setId })
    assertTrue(NS.SetSimMode(true, "test"))
    local session = NS.Sim.Session()
    local byYd = { [0] = inst.bandIndex }
    for yd = 1, 44 do
      session:Step()
      byYd[yd] = inst.bandIndex
    end
    local got = {}
    for yd = 0, 44 do got[#got + 1] = byYd[yd] end
    assertEqual(table.concat(got, ","), "1,1,1,1,1,1,2,2" .. string.rep(",3", 34) .. ",4,4,4",
      "MELEE to 5 yd, DEAD at 6-7, AUTO 8-41, OOR past it")
    NS.SetSimMode(false, "test")
  end)
  NS.Range.Anchor, NS.Sim.STEP_YD = realAnchor, realStep
  off()
  if not ok then error(err, 0) end
end)

test("modes: test_sim_draws_the_dead_zone — the shipped sweep draws a 5-8 band after a melee rule (the Forever Hunter's DEAD, the Warrior's CLOSE)", function()
  -- red under: a sweep stepping 5 yd alone (5 yd reads the melee rule, 10 yd the next band, so a
  -- 5-8 band is never drawn).
  off()
  withEnv(function()
    withHunterAnchors(function()
      local setId = NS.BandSets.Create("Sim dead zone", RULE_BANDS)
      local _, inst = H.container("target", { bandSet = setId })
      assertTrue(NS.SetSimMode(true, "test"))
      local session = NS.Sim.Session()
      local seen = {}
      for _ = 1, 40 do
        local st = session:Status()
        local step = session:Steps()[st.pos]
        if step and step.kind == "distance" and inst.bandIndex == 2 then seen[#seen + 1] = step.yd end
        session:Step()
        if not session:IsActive() then break end
      end
      assertEqual(table.concat(seen, ","), "7,7", "DEAD drawn at 7 yd on the way out and on the way back")
    end)
  end)
  off()
end)

--- The reach each of `set`'s band rules asks for, as its anchor would report it: a tier its number, melee
--- 5 yd, any other role its band's far edge; from 8 yd where the set has a dead zone.
local function reachOf(set)
  local gap, reach = false, {}
  for _, b in ipairs(set.bands) do gap = gap or (b.rule and b.rule.type == "gap") end
  for _, b in ipairs(set.bands) do
    local role = b.rule and b.rule.role
    if role then
      reach[role] = { id = 1, minRange = role ~= "melee" and gap and 8 or 0,
        maxRange = tonumber(role:match("^tier(%d+)$")) or (role == "melee" and 5) or b.to }
    end
  end
  return reach
end

test("modes: test_sim_draws_every_shipped_band — the sweep draws every band of every shipped band set, by rule and by yards", function()
  -- red under: a shipped band the sweep's steps jump (EXTRA_YD without 7 loses the 5-8 bands), so a
  -- preset added or re-cut later owes the sweep a yard inside its bands.
  off()
  local realAnchor = NS.Range.Anchor
  local keys, missed = {}, {}
  for key, v in pairs(NS.BandSetPresets) do
    if type(v) == "table" and v.bands then keys[#keys + 1] = key end
  end
  table.sort(keys)
  local ok, err = pcall(withEnv, function()
    for _, key in ipairs(keys) do
      local setId = NS.BandSets.Create("Every band " .. key, key)
      local set = NS.BandSets.Get(setId)
      local id, inst = H.container("target", { bandSet = setId })
      for _, how in ipairs({ "rule", "yards" }) do
        local reach = how == "rule" and reachOf(set) or {}
        NS.Range.Anchor = function(role) return reach[role] end
        assertTrue(NS.SetSimMode(true, "test"))
        local session, seen = NS.Sim.Session(), {}
        for _ = 1, 60 do
          seen[inst.bandIndex or "none"] = true
          session:Step()
          if not session:IsActive() then break end
        end
        for i, b in ipairs(set.bands) do
          if not seen[i] then missed[#missed + 1] = ("%s by %s: %s"):format(key, how, b.label) end
        end
      end
      NS.CM.Delete(id)
      NS.CM.FlushPending()
    end
  end)
  NS.Range.Anchor = realAnchor
  off()
  if not ok then error(err, 0) end
  assertTrue(#keys >= #NS.BandSetPresets.CLASS_KEYS + 3, "this client's class sets and the general ones: " .. #keys)
  assertEqual(table.concat(missed, "; "), "", "bands the sweep never draws")
end)

test("modes: Test mode draws its placeholder band on a set of band rules", function()
  -- red under: a Test-mode rule read through its every-spell-in-range chip answer (MELEE at 20-25).
  off()
  withEnv(function()
    withHunterAnchors(function()
      local setId = NS.BandSets.Create("Test rules", RULE_BANDS)
      local _, inst = H.container("target", { bandSet = setId })
      assertTrue(NS.SetTestMode(true, "test"))
      assertEqual(inst.bandIndex, 3, "the 20-25 placeholder reads AUTO by its yards")
      NS.SetTestMode(false, "test")
    end)
  end)
  off()
end)

test("modes: test_no_real_name — Test mode, an unlock and a whole Sim sweep never draw the player's name", function()
  -- LibKa0s#138 (Sim minor 9, kit revision 75): test and sim modes stage screenshots, so neither may
  -- draw the player's real character name or realm. Range Master names no one in either (its sim is a
  -- distance, its placeholder a range, its stand-in plate "Nameplate (Target)"), so there is no
  -- SampleYou / SampleYouAs to adopt; this case holds that line. The kit's guard swaps a sentinel into
  -- every player-name reader the mock has and fails on any frame, tooltip or chat line that carries it.
  -- red under: any text in these paths built from UnitName("player"), UnitFullName or GetRealmName.
  off()
  withEnv(function()
    local savedNow = M.__now
    local ok, err = pcall(function()
      T.assertNoRealName(M, function()
        assertEqual(M.UnitName("player"), T.REAL_NAME.name, "the guard is live: the player reads the sentinel")
        local _, inst = H.container("target", {})
        NS.CM.Create("target", { anchor = { mode = "nameplate" } })
        NS.CM.FlushPending()
        assertTrue(NS.SetTestMode(true, "test"), "Test mode on")
        NS.SetByPath("locked", false)
        NS.SetByPath("locked", true)
        NS.SetTestMode(false, "test")
        M.__now = 50
        assertTrue(NS.SetSimMode(true, "test"), "Sim mode on")
        sweep(inst)
        assertFalse(NS.IsSimMode(), "the sweep ran to its end")
      end)
    end)
    M.__now = savedNow
    if not ok then error(err, 0) end
  end)
  off()
end)
