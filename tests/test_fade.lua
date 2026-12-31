-- tests/test_fade.lua — the window fade (LibKa0s#98, LibKa0s v1.134.0 WidgetsFade minor 1;
-- Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, FF-2, calls C1-C5 and C8): the
-- General > Window tab's rows (Tool window scale too, LibKa0s#167), the config the addon registers with the fader, and every window
-- and HUD display this addon builds routed through it (the screen containers, the preset picker and
-- the band set dialog). A per-plate instance is a pooled frame that follows its plate and is left out.
--
-- The kit runs every fade instant (LIBKA0S_FADE_MODE, revision 76), so an end-state case needs no
-- mode. A ramp case sets W.FadeMode("live"), steps with W.FadeStep and restores with an explicit
-- W.FadeMode(nil), however the case ends (live()).

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local W = M.LibStub("LibKa0s-Widgets-1.0")
local Container = NS.Container
local R = dofile("tests/container_render_env.lua")
local E = dofile("tests/settings_env.lua")

--- Run `body` with the fader live (ramps stepped by W.FadeStep), put back to the kit's instant mode
--- however it ends; every fade still running is finished first.
local function live(body)
  W.FadeMode("live")
  local ok, err = pcall(body)
  W.FadeFinish()
  W.FadeMode(nil)
  if not ok then error(err, 0) end
end

local function near(a, b) return math.abs((a or -1) - b) < 1e-6 end

--- The General page's rows filed under `group`.
local function rowsOf(group)
  local out = {}
  for _, row in ipairs(NS.Schema or {}) do
    if row.page == "general" and row.group == group then out[#out + 1] = row end
  end
  return out
end

-- ── the Window tab and the config ────────────────────────────────────────────────────────────

test("fade: the General page's Window tab carries the library's fade rows, on the profile at 0.2 s", function()
  -- red under: no O.FadeRows call in settings/General.lua (no Window group on the page).
  local rows = rowsOf("Window")
  assertEqual(#rows, 4, "Fade windows and displays, Fade-in duration (s), Fade-out duration (s), Tool window scale")
  assertEqual(rows[1].path, "general.fade")
  assertEqual(rows[2].path, "general.fadeIn")
  assertEqual(rows[3].path, "general.fadeOut")
  assertEqual(rows[1].label, "Fade windows and displays", "the library's words (options-ui-§24)")
  assertEqual(rows[2].label, "Fade-in duration (s)")
  assertEqual(rows[3].label, "Fade-out duration (s)")
  local d = NS.defaults.profile.general
  assertTrue(d ~= nil, "the defaults live on the profile (an additive path, no schema step)")
  assertEqual(d.fade, true)
  assertTrue(near(d.fadeIn, 0.2) and near(d.fadeOut, 0.2), "0.2 s each way (C1)")
  assertEqual(rows[2].min .. "/" .. rows[2].max .. "/" .. rows[2].step, "0/1/0.05", "0 to 1 s in 0.05 s steps")
end)

test("fade: the Window tab is the strip's third, after Master controls and Simulator and before the host tabs", function()
  -- red under: the rows filed under another group, or PRESETS_TAB without `before` (the strip read
  -- Master controls, Simulator, Window, Skin, Presets: options-ui-§24 puts Window before the host tabs and
  -- skinning-§3 keeps Skin last).
  local panel = M.__subcategories["General"]
  -- On screen first, as the client shows a page before its OnShow: SelectTab re-renders only a shown
  -- page (a hidden one is marked dirty), and the boot leaves General hidden. A serial run passed only
  -- because an earlier suite had left it shown; --shard runs this suite first.
  panel:Show()
  panel:__fire("OnShow")
  local ctx = NS.Helpers.__panelFor("general")
  assertTrue(ctx ~= nil, "the General page rendered")
  assertTrue(NS.Helpers.SelectTab("general", "Window"), "the page has a Window tab")
  local tabs = {}
  for _, f in ipairs(ctx.__tabKids or {}) do
    if f.__frameType == "Button" then tabs[#tabs + 1] = f end
  end
  local order = {}
  for i, b in ipairs(tabs) do order[i] = tostring(b.__ka0sTabTipLabel) end
  assertEqual(table.concat(order, ","), "Master controls,Simulator,Window,Presets,Skin", "the strip's order")
  assertFalse(tabs[3].__enabled, "the selected tab is the third")
  local labels = {}
  local function walk(w)
    for _, child in ipairs(w.children or {}) do
      if child.labelText then labels[child.labelText] = true end
      walk(child)
    end
  end
  walk(ctx.scroll)
  assertTrue(labels["Fade windows and displays"] and labels["Fade-in duration (s)"]
    and labels["Fade-out duration (s)"], "its fade rows are drawn")
  assertTrue(labels["Tool window scale"], "and the scale row (LibKa0s#167)")
  NS.Helpers.SelectTab("general", "Master controls")
  -- Off screen again, so the library lets go of its combat events (tests/test_disabled.lua counts them).
  panel:Hide()
  panel:__fire("OnHide")
end)

test("window tab: SETTINGS:move:general/window — Fade windows and displays leads, then the durations, then the scale", function()
  -- red under: NS.SchemaForPage's sort with no tie-break, which drew the library's four rows (none
  -- carries an `order`) as the scale, the two durations and the switch last.
  local paths = {}
  for _, row in ipairs(NS.SchemaForPage("general")) do
    if row.group == "Window" then paths[#paths + 1] = row.path end
  end
  assertEqual(table.concat(paths, " "), "general.fade general.fadeIn general.fadeOut general.toolScale")
end)

test("fade: the addon registers its profile with the fader, read at every show and hide", function()
  -- red under: no W.RegisterFade(addonName, ...) in core/RangeMaster.lua's OnInitialize (the
  -- library's defaults answer whatever the profile holds).
  E.with(function(p)
    p.general = { fade = false, fadeIn = 0.5, fadeOut = 0.35 }
    local on, fin, fout = W.FadeConfig(NS.name)
    assertFalse(on, "the profile's switch")
    assertTrue(near(fin, 0.5) and near(fout, 0.35), "and its two durations")
    assertEqual(NS.GetSetting("general.fadeIn"), 0.5, "the rows' paths are the same keys")
  end)
end)

test("fade: /rm set general.fadeOut writes the profile, and holds it within the slider's 0 to 1 s", function()
  -- red under: no general.* rows (the set is refused as an unknown path).
  E.with(function(p)
    E.capture(function() NS.Slash:OnSlash("set general.fadeOut 0.5") end)
    assertTrue(near(p.general and p.general.fadeOut, 0.5), "written through the single write seam")
    E.capture(function() NS.Slash:OnSlash("set general.fadeOut 3") end)
    local v = p.general.fadeOut
    assertTrue(near(v, 0.5) or near(v, 1), "a value past the range is refused or held at 1 s, never stored")
  end)
end)

-- ── Tool window scale and the composed tooltips (LibKa0s v1.148.0, RV-RM) ─────────────────────

test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
  -- red under: FadeRows without `toolScale = true` (three rows), or no `general.toolScale` default.
  local row = rowsOf("Window")[4]
  assertTrue(row ~= nil, "a fourth row")
  assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
  assertEqual(row.label, "Tool window scale")
  assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2)
  assertTrue(near(row.step, 0.05))
  assertNil(row.disabledIf, "the fade switch does not dim it")
  assertEqual(NS.defaults.profile.general.toolScale, 1, "the profile default")
  E.with(function(p)
    E.capture(function() NS.Slash:OnSlash("set general.toolScale 1.5") end)
    assertTrue(near(p.general and p.general.toolScale, 1.5), "written through the single write seam")
    assertTrue(near(W.ToolScale(NS.name), 1.5), "the library reads the profile")
    E.capture(function() NS.Slash:OnSlash("set general.toolScale 5") end)
    local v = p.general.toolScale
    assertTrue(near(v, 1.5) or near(v, 2), "a value past the range is refused or held at 2, never stored")
  end)
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
  -- red under: a host onChange put over the library's (the console keeps its size until reopened).
  E.with(function()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local setScale, getScale, got = rawget(f, "SetScale"), rawget(f, "GetScale"), {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    E.capture(function()
      NS.Slash:OnSlash("set general.toolScale 1.5")
      NS.Slash:OnSlash("set general.toolScale 1")
    end)
    f.SetScale, f.GetScale = setScale, getScale
    NS.DebugLog:Hide()
    assertEqual(#got, 2, "resized on each write, while open")
    assertTrue(near(got[1], 1.5) and near(got[2], 1), table.concat(got, ","))
  end)
end)

-- LibKa0s#179 (v1.149.0): the tooltip is composed from the windows settings/General.lua names. This addon
-- opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
  -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
  -- opens left out, or masterScale left out.
  local byPath = {}
  for _, row in ipairs(NS.Schema) do byPath[row.path] = row end
  local tip = byPath["general.toolScale"].desc
  for word, here in pairs({ ["debug console"] = true, copy = true, simulator = true, performance = true,
                            ["skin picker"] = true, export = false, icon = false }) do
    assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
  end
  assertEqual(byPath.scale.label, "Master scale", "the row the last sentence speaks of")
  assertEqual(tip, "Scales this addon's debug console, copy, simulator, performance and skin picker windows. " ..
    "Separate from Master scale.")
end)

-- LibKa0s#168: the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
  -- red under: a row rebuilt without the library's stamp, or words that already say the default.
  local H, byPath = NS.Helpers, {}
  for _, row in ipairs(NS.Schema) do byPath[row.path] = row end
  local ctx, tip = H.__panelFor("general"), M.GameTooltip
  for path, want in pairs({ scale = "Default: 1.", ["general.fadeIn"] = "Default: 0.2 seconds.",
                            ["general.toolScale"] = "Default: 1.",
                            -- the color companions, reworded after the composer (V.ColorModeCompanion)
                            ["container.elements.number.colorMode"] = "Default: Band color.",
                            ["container.label.colorMode"] = "Default: Fixed color." }) do
    local widget, body = H.RenderField(ctx, byPath[path], H.EnsureScroll(ctx)), ""
    local saved = rawget(tip, "AddLine")
    tip.AddLine = function(_, text) body = body .. tostring(text) end
    widget:__fire("OnEnter")
    tip.AddLine = saved
    local _, n = body:gsub("Default: ", "")
    assertEqual(n, 1, path .. ": " .. body)
    assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
  end
end)

-- ── the screen containers (HUD displays) ─────────────────────────────────────────────────────

test("fade: a screen container shows and hides through the fader, at its resting opacity", function()
  -- red under: modules/Container.lua's setShown calling the root's bare Show/Hide (no fader on it).
  R.withRenderer(function(p)
    p.alpha = 0.5
    local _, _, inst = R.newContainer()
    assertTrue(W.FaderOf(inst.frame) ~= nil, "the root carries a fader")
    assertTrue(inst.frame:IsShown(), "shown")
    assertTrue(near(inst.frame:GetAlpha(), 0.5), "at the Master opacity, its resting alpha")
    p.visibility = "never"
    Container.RefreshVisibility()
    assertFalse(inst.frame:IsShown(), "General visibility Never hides it after its fade-out")
    assertTrue(near(inst.frame:GetAlpha(), 0.5), "and the resting alpha is put back on the hidden frame")
    p.visibility = "always"
    Container.RefreshVisibility()
    assertTrue(inst.frame:IsShown() and near(inst.frame:GetAlpha(), 0.5), "shown again at its opacity")
  end)
end)

test("fade: a container fades out and in over the configured time, and a show mid-fade reverses it", function()
  -- red under: the bare Show/Hide (no fade runs: IsFading answers nil and the hide is at once).
  R.withRenderer(function(p)
    p.general = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }
    local _, _, inst = R.newContainer()
    local f = inst.frame
    live(function()
      p.visibility = "never"
      Container.RefreshVisibility()
      assertEqual(W.FadeIsFading(f), "out", "fading out")
      assertTrue(f:IsShown(), "still on screen while it fades")
      assertFalse(W.FadeShown(f), "but logically hidden (C5)")
      W.FadeStep(0.1)
      assertTrue(f:GetAlpha() < 1 and f:GetAlpha() > 0, "half way down")
      p.visibility = "always"
      Container.RefreshVisibility()
      assertEqual(W.FadeIsFading(f), "in", "a show during the fade-out reverses it")
      W.FadeStep(0.5)
      assertTrue(f:IsShown(), "never hidden")
      assertTrue(near(f:GetAlpha(), 1), "and back at its resting alpha")
      assertNil(W.FadeIsFading(f))
    end)
  end)
end)

test("fade: Fade windows and displays off, or a 0 s duration, shows and hides at once", function()
  -- red under: a fader not reading the addon's registered config (the defaults would fade).
  R.withRenderer(function(p)
    local _, _, inst = R.newContainer()
    local f = inst.frame
    live(function()
      p.general = { fade = false, fadeIn = 0.2, fadeOut = 0.2 }
      p.visibility = "never"
      Container.RefreshVisibility()
      assertFalse(f:IsShown(), "off: hidden at once")
      p.general = { fade = true, fadeIn = 0, fadeOut = 0.2 }
      p.visibility = "always"
      Container.RefreshVisibility()
      assertTrue(f:IsShown() and near(f:GetAlpha(), 1), "0 s fade-in: shown at once, at full")
      assertNil(W.FadeIsFading(f))
    end)
  end)
end)

test("fade: a container released mid-fade (disable, delete, stand-down) finishes its fade before it is parked", function()
  -- red under: Instance:Hide parking the root without fader:Finish() (a fade left running on a
  -- recycled frame, standalone-windows' *Fading in and out*).
  R.withRenderer(function(p)
    local id, _, inst = R.newContainer()
    local f = inst.frame
    live(function()
      p.visibility = "never"
      Container.RefreshVisibility()
      assertEqual(W.FadeIsFading(f), "out")
      inst:Release()
      assertNil(W.FadeIsFading(f), "no fade runs on the parked frame")
      assertFalse(f:IsShown(), "parked hidden")
      p.visibility = "always"
      local again = Container.Acquire(id)
      assertTrue(again.frame == f, "the same frame comes back")
      assertEqual(W.FadeIsFading(f), "in", "and fades in afresh")
    end)
  end)
end)

test("fade: an All nameplates stand-in fades out when the preview or the unlock ends, and a restart mid-fade brings the same one back", function()
  -- red under: restage parking the stand-in at once (releaseStale -> Instance:Hide finishing the fade),
  -- so it vanished while every other container faded out beside it (preview-mode, *A display fades
  -- in and out*; anti-pattern #134; docs/test-sim/2026-12-16 TS-2).
  local H = dofile("tests/anchors_env.lua")
  H.with(function(p)
    p.general = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }
    local id = H.container("nameplates", { anchor = { mode = "nameplate" } })
    assertNil(Container.Get(id), "no stand-in while locked with no preview")
    local ok, err = pcall(live, function()
      --- Turn the show-all on, let it fade in, and answer the stand-in's root.
      local function on(start)
        start()
        W.FadeStep(1)
        local inst = Container.Get(id)
        assertTrue(inst ~= nil and inst.frame:IsShown(), "the stand-in shows")
        return inst.frame
      end
      local function testOn() assertTrue(NS.SetTestMode(true, "suite")) end
      local function testOff() NS.SetTestMode(false, "suite") end
      local function unlock() NS.SetByPath("locked", false) end
      local function lock() NS.SetByPath("locked", true) end
      for _, mode in ipairs({ { "Test mode", testOn, testOff }, { "the unlock", unlock, lock } }) do
        local name, start, stop = mode[1], mode[2], mode[3]
        local f = on(start)
        stop()
        local inst = Container.Get(id)
        assertTrue(inst ~= nil and inst.frame == f, name .. ": the stand-in is still drawn as it ends")
        assertTrue(f:IsShown(), name .. ": on screen")
        assertEqual(W.FadeIsFading(f), "out", name .. ": fading out with the others")
        if name == "Test mode" then
          assertTrue(inst.strips.test:IsShown(), "Test mode: wearing its amber strip as it goes (TS-1)")
        end
        W.FadeStep(0.5)
        assertFalse(f:IsShown(), name .. ": hidden at the fade-out's end")
        f:__fire("OnHide")   -- the client's OnHide on the fade-out's real Hide
        assertNil(Container.Get(id), name .. ": then parked")
        assertNil(W.FadeIsFading(f), name .. ": with no fade running")
        -- A restart during the fade-out reverses it on the same instance.
        f = on(start)
        stop()
        W.FadeStep(0.05)
        assertEqual(W.FadeIsFading(f), "out")
        start()
        local again = Container.Get(id)
        assertTrue(again ~= nil and again.frame == f, name .. ": a restart mid-fade keeps the same stand-in")
        assertEqual(W.FadeIsFading(f), "in", name .. ": and reverses its fade")
        W.FadeStep(1)
        f:__fire("OnHide")   -- a stray OnHide (the UI hidden) no longer parks it once it is back
        assertTrue(Container.Get(id) == again and f:IsShown(), name .. ": still drawn")
        stop()
        W.FadeStep(1)
        f:__fire("OnHide")
        assertNil(Container.Get(id), name .. ": parked after the second fade-out")
      end
      -- The stand-down still parks it at once (FF-2: disable, delete and the stand-down go at once).
      local f = on(testOn)
      Container.StandDown()
      assertNil(Container.Get(id), "the stand-down parks it at once")
      assertFalse(f:IsShown(), "hidden")
      assertNil(W.FadeIsFading(f), "with no fade left running")
    end)
    NS.SetTestMode(false, "suite")
    NS.SetByPath("locked", true)
    if not ok then error(err, 0) end
  end)
end)

test("fade: Test mode, a sweep and the unlock each reverse a container's fade-out from its alpha when pressed again mid-fade", function()
  -- red under: a preview path that re-acquires or parks the instance on a mode edge, or one that shows
  -- the root with a bare Show (the fade would restart from 0 or blink); standalone-windows, *Fading in
  -- and out*, Testing: each routed toggle pressed twice inside a fade-out (docs/test-sim/2026-12-16
  -- TS-3). It pins today's reversal (restage -> present -> setShown -> fader:SetShown(true)).
  local H = dofile("tests/anchors_env.lua")
  local restore = dofile("tests/_kit/mock_paint.lua")(M)   -- frames that keep their alpha
  local done, failure = pcall(H.with, function(p)
    p.general = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }
    M.__unitExists.target = false
    local id, inst = H.container("target")
    local f = inst.frame
    assertFalse(f:IsShown(), "no target: hidden on its own rules")
    local toggles = {
      { "Test mode", function() assertTrue(NS.SetTestMode(true, "suite")) end,
        function() NS.SetTestMode(false, "suite") end },
      { "a sweep", function() assertTrue(NS.SetSimMode(true, "suite")) end,
        function() NS.SetSimMode(false, "suite") end },
      { "the unlock", function() NS.SetByPath("locked", false) end,
        function() NS.SetByPath("locked", true) end },
    }
    local ok, err = pcall(live, function()
      for _, t in ipairs(toggles) do
        local name, on, off = t[1], t[2], t[3]
        on()
        W.FadeStep(1)
        assertTrue(f:IsShown() and near(f:GetAlpha(), 1), name .. ": faded in")
        off()
        W.FadeStep(0.1)
        assertEqual(W.FadeIsFading(f), "out", name .. ": fading out")
        local a = f:GetAlpha()
        assertTrue(a > 0 and a < 1, name .. ": part way down")
        on()
        assertEqual(W.FadeIsFading(f), "in", name .. ": pressed again, the fade reverses")
        assertTrue(f:IsShown(), name .. ": never hidden")
        assertTrue(near(f:GetAlpha(), a), name .. ": from the alpha it had reached")
        assertTrue(Container.Get(id) == inst, name .. ": on the same instance")
        W.FadeStep(1)
        assertTrue(f:IsShown() and near(f:GetAlpha(), 1), name .. ": back at its resting alpha")
        assertNil(W.FadeIsFading(f))
        off()
        W.FadeStep(1)
        assertFalse(f:IsShown(), name .. ": hidden again once it ends")
      end
    end)
    NS.SetTestMode(false, "suite")
    NS.SetSimMode(false, "suite")
    NS.SetByPath("locked", true)
    if not ok then error(err, 0) end
  end)
  restore()
  if not done then error(failure, 0) end
end)

test("fade: a per-plate instance is not routed (a pooled frame that follows its plate, C8)", function()
  local H = dofile("tests/anchors_env.lua")
  H.with(function()
    H.plate("nameplate1", true)
    local id = H.container("nameplates", { nameplate = { includeFriendly = false } })
    H.added("nameplate1")
    local inst
    Container.ForEachPlate(function(i, cid) if cid == id then inst = i end end)
    assertTrue(inst ~= nil and inst.frame:IsShown(), "the plate's instance shows")
    assertNil(W.FaderOf(inst.frame), "with no fader")
  end)
end)

-- ── the preset picker ────────────────────────────────────────────────────────────────────────

local P = NS.PresetPicker

local function withPicker(body)
  E.with(function(p)
    local ok, err = pcall(body, p, P.__controls)
    E.capture(function() NS.HidePresetPicker() end)
    W.FadeFinish()
    NS.SetTestMode(false, "suite")
    if not ok then error(err, 0) end
  end)
end

test("fade: the preset picker fades in and out, and its own close is not read as Escape", function()
  -- red under: settings/Presets.lua's bare f:Show()/f:Hide() (no fader on the window), or its
  -- OnHide reading the `closing` flag the fade-out's later real Hide no longer sees.
  withPicker(function()
    E.capture(function() NS.ShowPresetPicker() end)
    local f = P.frame
    assertTrue(W.FaderOf(f) ~= nil and f:IsShown(), "shown through the fader")
    live(function()
      local out = E.capture(function() P.__controls.dismiss() end)
      assertEqual(W.FadeIsFading(f), "out", "Not now fades it out")
      assertFalse(NS.PresetPickerShown() or NS.__presetPickerHeld(), "logically down: the skin picker may have its turn")
      assertEqual(#out, 1, "one unlock hint")
      local later = E.capture(function()
        W.FadeStep(1)
        f:__fire("OnHide")   -- the client's OnHide on the fade-out's real Hide
      end)
      assertFalse(f:IsShown(), "hidden at the end of the fade")
      assertEqual(#later, 0, "the real Hide is not a second dismiss")
    end)
  end)
end)

test("fade: /rm preset during the picker's fade-out reverses it rather than hiding it", function()
  -- red under: the toggle reading f:IsShown() (fresh would be false, and the fade-out would still
  -- end in a Hide).
  withPicker(function()
    E.capture(function() NS.ShowPresetPicker() end)
    local f = P.frame
    live(function()
      E.capture(function() P.__controls.dismiss() end)
      assertEqual(W.FadeIsFading(f), "out")
      E.capture(function() NS.ShowPresetPicker() end)
      assertEqual(W.FadeIsFading(f), "in", "reversed")
      W.FadeStep(1)
      assertTrue(f:IsShown() and W.FadeShown(f), "still up")
      assertFalse(NS.GetSetting("locked"), "and opened fresh: the containers unlocked again")
      assertTrue(NS.PresetPickerShown(), "up, so the skin picker waits")
    end)
  end)
end)

test("fade: the picker's buttons do nothing while it fades out", function()
  -- red under: the click wrapper not reading the logical state (a second Not now prints again).
  withPicker(function()
    E.capture(function() NS.ShowPresetPicker() end)
    live(function()
      E.capture(function() P.__controls.dismiss() end)
      local out = E.capture(function() P.frame.notNow:__fire("OnClick") end)
      assertEqual(#out, 0, "a press during the fade-out is ignored")
    end)
  end)
end)

test("fade: the close mark during the picker's fade-out is not a second close", function()
  -- red under: dismiss() without its state.open guard (the close mark is no textButton, so the
  -- click wrapper does not cover it: a second finish runs and offers the skin picker again).
  withPicker(function()
    E.capture(function() NS.ShowPresetPicker() end)
    local real, offers = NS.MaybeShowSkinPicker, 0
    NS.MaybeShowSkinPicker = function() offers = offers + 1 end
    local ok, err = pcall(live, function()
      E.capture(function() P.__controls.dismiss() end)
      assertEqual(W.FadeIsFading(P.frame), "out")
      E.capture(function() P.__controls.close() end)
      assertEqual(offers, 1, "one close, one skin picker offer")
    end)
    NS.MaybeShowSkinPicker = real
    if not ok then error(err, 0) end
  end)
end)

-- ── the band set dialog ──────────────────────────────────────────────────────────────────────

test("fade: the band set dialog fades in and out, its body released at the real Hide", function()
  -- red under: settings/BandSetDialogs.lua's bare f:Show()/f:Hide() (no fader on the window).
  E.with(function()
    NS.HideBandSetDialog()
    local d = NS.ShowNewBandSetDialog({})
    local f = d.frame
    assertTrue(W.FaderOf(f) ~= nil and f:IsShown(), "shown through the fader")
    live(function()
      local block = d.block
      d.w.cancel:__fire("OnClick")
      assertEqual(W.FadeIsFading(f), "out", "Cancel fades it out")
      assertFalse(block.__released, "the body stays drawn while it fades")
      local before = #NS.BandSets.List()
      d.w.act:__fire("OnClick")
      assertEqual(#NS.BandSets.List(), before, "Create during the fade-out does nothing")
      W.FadeStep(1)
      f:__fire("OnHide")   -- the client's OnHide on the fade-out's real Hide
      assertFalse(f:IsShown(), "hidden")
      assertTrue(block.__released, "and the body released")
    end)
    NS.HideBandSetDialog()
  end)
end)

test("fade: opening a band set dialog during the fade-out reverses it", function()
  -- red under: open() reading f:IsShown() and the bare Show (the fade-out would end in a Hide).
  E.with(function()
    NS.HideBandSetDialog()
    local d = NS.ShowNewBandSetDialog({})
    local f = d.frame
    live(function()
      d.w.cancel:__fire("OnClick")
      assertEqual(W.FadeIsFading(f), "out")
      NS.ShowNewBandSetDialog({})
      W.FadeStep(1)
      assertTrue(f:IsShown() and W.FadeShown(f), "still up")
      assertEqual(NS.__bandSetDialog().kind, "new", "with a fresh body")
    end)
    NS.HideBandSetDialog()
  end)
end)
