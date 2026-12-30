-- tests/test_settings_presets.lua — the presets' surfaces (settings/Presets.lua): the confirm every
-- Apply takes, the Undo, the General page's Presets tab and the first-run picker. The v0.1.0 plan,
-- Task 8; design spec sections 5.2 and 5.6.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local E = dofile("tests/settings_env.lua")
local CM, Presets = NS.CM, NS.Presets

--- The units of the containers, in order, joined.
local function units()
  local out = {}
  for i, id in ipairs(CM.List()) do out[i] = CM.Get(id).unit end
  return table.concat(out, ",")
end

test("presets: test_preset_apply_confirms — Apply asks first when there is something to replace, and Undo puts it back", function()
  E.with(function()
    local shown = E.spyPopups()
    CM.Create("pet")
    local answer
    E.capture(function() answer = NS.ConfirmPreset("simple") end)
    assertEqual(answer, "shown", "a profile with containers is asked first")
    assertEqual(#shown, 1)
    assertEqual(shown[1].which, "RANGEMASTER_APPLY_PRESET")
    assertEqual(shown[1].a, "Simple", "the confirm names the preset")
    assertEqual(shown[1].b, 1, "and the count it replaces")
    assertEqual(units(), "pet", "nothing changes before the answer")
    local out = E.capture(function() E.accept(shown[1]) end)
    assertEqual(units(), "target,focus,pet,mouseover", "the answer applies the preset it named")
    assertTrue(E.said(out, "Simple preset applied"), "and says so")
    assertTrue(Presets.CanUndo())
    E.capture(function() assertTrue(NS.UndoPreset()) end)
    assertEqual(units(), "pet", "Undo puts back what was there")
    local again = E.capture(function() assertFalse(NS.UndoPreset()) end)
    assertTrue(E.said(again, "No preset to undo"), "one level: a second Undo says there is none")
  end)
end)

test("presets: an empty profile applies at once, with nothing to confirm", function()
  E.with(function()
    local shown = E.spyPopups()
    local answer
    E.capture(function() answer = NS.ConfirmPreset("text") end)
    assertEqual(answer, "applied")
    assertEqual(#shown, 0, "no confirm: nothing of the player's is replaced")
    assertEqual(#CM.List(), 4)
    assertFalse(Presets.PickerDue(), "applying a preset marks the first-run picker seen")
    assertEqual(NS.ConfirmPreset("bogus"), nil, "an unknown key does nothing")
  end)
end)

local P = NS.PresetPicker

--- Run `body(p, C)` on a fresh profile with the picker's controls `C`; the window is taken down
--- quietly however the case ends, and test mode and the lock put back.
local function withPicker(body)
  E.with(function(p)
    local ok, err = pcall(body, p, P.__controls)
    E.capture(function() NS.HidePresetPicker() end)
    NS.SetTestMode(false, "suite")
    if not ok then error(err, 0) end
  end)
end

local function shownNow() return P.frame ~= nil and P.frame:IsShown() == true end

--- Count NS.MaybeShowSkinPicker calls while `body` runs (the picker itself is not shown).
local function countSkinAsks(body)
  local saved, n = NS.MaybeShowSkinPicker, 0
  NS.MaybeShowSkinPicker = function() n = n + 1 end
  local ok, err = pcall(body)
  NS.MaybeShowSkinPicker = saved
  if not ok then error(err, 0) end
  return n
end

test("presets: test_first_run_picker_once — the picker shows once per profile, marks it seen as it shows, and waits out combat", function()
  withPicker(function(p)
    assertEqual(p.seeded, false, "a fresh profile owes the picker")
    assertTrue(NS.MaybeShowPresetPicker(), "it shows")
    assertTrue(shownNow(), "the window is up")
    assertEqual(p.seeded, true, "marked seen as it shows: a /reload never offers it again")
    assertFalse(NS.MaybeShowPresetPicker(), "a second ask shows nothing")
    E.capture(function() NS.HidePresetPicker() end)

    p.seeded = false
    M.InCombatLockdown = function() return true end
    assertTrue(NS.MaybeShowPresetPicker(), "in combat it is held, which keeps the skin picker back too")
    assertFalse(shownNow(), "nothing shows in combat")
    assertTrue(NS.__presetPickerHeld())
    assertFalse(NS.PresetPickerShown(), "held, not up")
    M.InCombatLockdown = function() return false end
    M.__fireEvent("PLAYER_REGEN_ENABLED")
    -- Never in the regen frame (performance-§13): every addon's deferred combat work runs there.
    assertFalse(shownNow(), "not in the PLAYER_REGEN_ENABLED frame itself")
    assertTrue(NS.__presetPickerHeld(), "still held until the next frame")
    M.__fireTimers()
    assertTrue(shownNow(), "the frame after combat ends shows it")
    assertFalse(NS.__presetPickerHeld())
    assertEqual(p.seeded, true)
  end)
end)

test("presets: the picker opens unlocked in test mode, a pick previews, and Not now restores", function()
  withPicker(function(_, C)
    CM.Create("pet")
    NS.SetByPath("locked", true)
    NS.MaybeShowPresetPicker()
    assertFalse(NS.GetSetting("locked"), "opening unlocks the containers")
    assertTrue(NS.IsTestMode(), "and turns test mode on")
    assertEqual(units(), "pet", "nothing is previewed until a pick")
    C.pick("expert")
    assertEqual(#CM.List(), 6, "a pick puts the preset on the screen")
    assertEqual(Presets.Previewed(), "expert")
    C.pick("simple")
    assertEqual(units(), "target,focus,pet,mouseover", "a second pick swaps the preview")
    local asks = countSkinAsks(function() E.capture(function() C.dismiss() end) end)
    assertFalse(shownNow(), "Not now closes it")
    assertEqual(units(), "pet", "and puts the player's own containers back")
    assertFalse(NS.IsTestMode(), "test mode goes off")
    assertTrue(NS.GetSetting("locked"), "the lock the window found goes back")
    assertEqual(asks, 1, "the skin picker is offered next")
    assertFalse(Presets.CanUndo(), "a preview never kept leaves nothing to undo")
  end)
end)

test("presets: the picker's title carries no brand (standalone-windows, Title text)", function()
  -- The addon's name is on the owner line under it, which is not a title and keeps the brand.
  -- red under: a "Ka0s ..." title in settings/Presets.lua's buildChrome.
  -- The window is built afresh with the painting mock on (the plain one keeps no text), then put back.
  local restore, built = dofile("tests/_kit/mock_paint.lua")(M), P.frame
  P.frame = nil
  local ok, err = pcall(withPicker, function()
    CM.Create("pet")
    NS.MaybeShowPresetPicker()
    assertTrue(shownNow(), "precondition: the window is up")
    assertEqual(P.frame.title:GetText(), "Choose a preset")
    assertEqual(P.frame.owner:GetText(), NS.Constants.BRAND)
  end)
  restore()
  P.frame = built
  assertTrue(ok, tostring(err))
end)

test("presets: the picker's Apply asks over the player's containers, keeps the pick and locks", function()
  withPicker(function(_, C)
    local shown = E.spyPopups()
    CM.Create("pet")
    NS.MaybeShowPresetPicker()
    C.pick("simple")
    C.apply()
    assertEqual(#shown, 1, "the player has a container to lose: asked first")
    assertEqual(shown[1].which, "RANGEMASTER_APPLY_PRESET")
    assertEqual(shown[1].a, "Simple")
    assertEqual(shown[1].b, 1, "the count is the player's own, not the preview's")
    assertTrue(shownNow(), "the window stays up under the confirm")
    local out = E.capture(function() countSkinAsks(function() E.accept(shown[1]) end) end)
    assertTrue(E.said(out, "Simple preset applied"), "the answer keeps the pick")
    assertFalse(shownNow(), "and closes the window")
    assertEqual(units(), "target,focus,pet,mouseover")
    assertTrue(NS.GetSetting("locked"), "Apply locks")
    assertFalse(NS.IsTestMode(), "and turns test mode off")
    E.capture(function() assertTrue(NS.UndoPreset()) end)
    assertEqual(units(), "pet", "Undo puts back what was there before the picker")
  end)
end)

test("presets: test_picker_lists_six — the picker's dropdown offers the six presets, each pick previewed with its blurb", function()
  -- red under: the three-preset dropdown (simple, intermediate, advanced).
  withPicker(function()
    NS.MaybeShowPresetPicker()
    local values, labels = {}, {}
    for i, o in ipairs(P.frame.dd._options or {}) do values[i], labels[i] = o.value, o.label end
    assertEqual(table.concat(values, ","), "simple,text,numbers,advanced,expert,ka0s")
    assertEqual(labels[6], "Ka0s - 5 containers")
    assertEqual(labels[2], "Intermediate (Range Text) - 4 containers")
    assertEqual(labels[3], "Intermediate (Range Numbers) - 4 containers")
    assertEqual(labels[5], "Expert - 6 containers")
    -- The kit's font strings may not answer GetText: the blurb is captured as it is set.
    local fs, blurb = P.frame.blurb, nil
    local setText = fs.SetText
    fs.SetText = function(self, text, ...) blurb = text; if setText then return setText(self, text, ...) end end
    local blurbs = {}
    local ok, err = pcall(function()
      for _, key in ipairs(Presets.ORDER) do
        blurb = nil
        P.__controls.pick(key)
        assertEqual(Presets.Previewed(), key, key .. " previews")
        assertEqual(#CM.List(), Presets.Describe(key).count, key .. ": its containers on screen")
        assertTrue(type(blurb) == "string" and blurb ~= "", key .. " has a blurb")
        assertTrue(blurbs[blurb] == nil, key .. "'s blurb is its own")
        blurbs[blurb] = true
      end
    end)
    fs.SetText = setText
    if not ok then error(err, 0) end
  end)
end)

test("presets: test_picker_previews_on_empty_profile — a picker over an empty profile puts Simple on screen as it opens", function()
  -- red under: a picker that previews nothing until a pick (an empty screen under the window). A new
  -- profile is seeded with Simple (tests/test_seed.lua); this one, built without the seed, stands for
  -- a profile the player emptied.
  withPicker(function(_, C)
    NS.MaybeShowPresetPicker()
    assertEqual(units(), "target,focus,pet,mouseover", "Simple, the selection, is on screen")
    assertEqual(Presets.Previewed(), "simple")
    C.pick("expert")
    assertEqual(#CM.List(), 6, "a pick swaps it as before")
    E.capture(function() C.dismiss() end)
    assertEqual(#CM.List(), 0, "Not now leaves the profile empty again")
  end)
end)

test("presets: Apply over an empty profile keeps the pick at once; with no pick it keeps what is there", function()
  withPicker(function(_, C)
    local shown = E.spyPopups()
    NS.MaybeShowPresetPicker()
    C.pick("numbers")
    E.capture(function() C.apply() end)
    assertEqual(#shown, 0, "nothing of the player's is replaced: no confirm")
    assertEqual(#CM.List(), 4)
    assertFalse(shownNow())

    NS.ShowPresetPicker()
    assertTrue(shownNow(), "/rm preset opens it on demand")
    E.capture(function() C.apply() end)
    assertEqual(#CM.List(), 4, "Apply with nothing picked keeps the profile as it is")
    assertFalse(shownNow())
  end)
end)

test("presets: taking the picker down offers no skin picker and restores; a replaced profile is not restored", function()
  withPicker(function(_, C)
    CM.Create("pet")
    NS.MaybeShowPresetPicker()
    C.pick("expert")
    assertEqual(countSkinAsks(function() E.capture(function() NS.HidePresetPicker() end) end), 0,
      "the stand-down and a profile event close it quietly")
    assertEqual(units(), "pet", "its preview restored")

    NS.ShowPresetPicker()
    C.pick("simple")
    E.capture(function() NS.HidePresetPicker(true) end)
    assertFalse(Presets.IsPreviewing(), "a reset or a copy drops the preview")
    assertEqual(#CM.List(), 4, "without writing the old set over the replacement")
  end)
end)

test("presets: Escape is the player's close; the settings mark closes it and opens General > Presets", function()
  withPicker(function(_, C)
    NS.MaybeShowPresetPicker()
    local out
    local asks = countSkinAsks(function()
      out = E.capture(function()
        P.frame:Hide()
        P.frame:GetScript("OnHide")(P.frame)
      end)
    end)
    assertEqual(asks, 1, "Escape (UISpecialFrames) offers the skin picker next")
    assertEqual(#CM.List(), 0, "Escape restores the player's own set, as Not now does")
    assertFalse(E.said(out, "preset applied"), "and applies nothing")

    local opened
    local saved = NS.OpenOptionsPanel
    NS.OpenOptionsPanel = function(key) opened = key; return true end
    local ok, err = pcall(function()
      NS.ShowPresetPicker()
      C.pick("simple")
      assertEqual(countSkinAsks(function() E.capture(function() C.settings() end) end), 0,
        "no skin picker over the panel")
      assertFalse(shownNow())
      assertEqual(#CM.List(), 0, "the preview is restored to the player's own")
      assertFalse(Presets.IsPreviewing())
      assertEqual(opened, "general", "the General page")
      local ctx = E.page("general", "General")
      assertEqual(ctx.activeTab, "Presets", "on its Presets tab")
    end)
    NS.OpenOptionsPanel = saved
    NS.__generalTab = nil
    if not ok then error(err, 0) end
  end)
end)

test("presets: the close mark closes as Not now does, even on a first run over an empty profile", function()
  -- PF-PR-RM retired (spec 2026-12-10-seed-simple-design.md, section 5): a new profile is seeded with
  -- Simple, so a first run over no containers is a profile the player emptied, and the close mark
  -- keeps that choice. red under: a close mark that still applies a default preset.
  withPicker(function(p, C)
    NS.SetByPath("locked", true)
    NS.MaybeShowPresetPicker()
    local out
    local asks = countSkinAsks(function() out = E.capture(function() C.close() end) end)
    assertFalse(shownNow(), "the close mark closes it")
    assertEqual(#CM.List(), 0, "the preview is restored: no default preset")
    assertFalse(E.said(out, "preset applied"))
    assertFalse(Presets.CanUndo(), "nothing was applied")
    assertFalse(NS.IsTestMode(), "test mode goes off")
    assertTrue(NS.GetSetting("locked"), "the lock the window found goes back")
    assertEqual(asks, 1, "the skin picker is offered next")

    p.seeded = false
    CM.Create("pet")
    NS.MaybeShowPresetPicker()
    C.pick("simple")
    E.capture(function() countSkinAsks(function() C.close() end) end)
    assertEqual(units(), "pet", "a first run over the player's own containers restores them")
  end)
end)

test("presets: combat starting restores a preview, and a pick in combat is refused", function()
  withPicker(function(_, C)
    CM.Create("pet")
    NS.MaybeShowPresetPicker()
    C.pick("expert")
    NS.PresetPickerCombat()
    assertEqual(units(), "pet", "the player's set is back for the fight")
    assertTrue(shownNow(), "the window stays up")
    M.InCombatLockdown = function() return true end
    local out = E.capture(function() C.pick("simple") end)
    assertTrue(E.said(out, "cannot preview a preset during combat"))
    assertEqual(units(), "pet")
    M.InCombatLockdown = function() return false end
  end)
end)

test("presets: a profile change while the picker is up shows only the new profile's preset picker", function()
  withPicker(function(p)
    NS.MaybeShowPresetPicker()
    local other = {}
    NS.Database.PrepareProfile(other)
    NS.db.profile = other
    local asks = countSkinAsks(function() E.capture(function() NS.OnProfileChanged() end) end)
    assertEqual(asks, 0, "the skin picker waits behind the new profile's preset picker")
    assertTrue(shownNow(), "the new profile's preset picker showed")
    assertEqual(other.seeded, true)
    NS.db.profile = p
  end)
end)

test("presets: a /rm preset opened and closed before the idle moment is not followed by the first-run picker", function()
  -- red under: the idle job asking only whether the picker is up NOW (PL-R-RangeMaster review): the
  -- player's own showing, closed before the idle moment, came back as the first-run one, unlocking
  -- and previewing Simple over the answer just given.
  local Stepper = M.LibStub("LibKa0s-Stepper-1.0", true)
  withPicker(function(p, C)
    Stepper.__resetIdle()
    local ok, err = pcall(function()
      E.capture(function() NS.addon:OnEnable() end)
      assertEqual(Stepper.IdleState(NS.FIRST_RUN_IDLE_KEY), "queued", "the first-run prompts wait for idle")
      assertFalse(shownNow(), "nothing in the login frame")
      NS.ShowPresetPicker()
      assertTrue(shownNow(), "/rm preset opens it on demand")
      E.capture(function() countSkinAsks(function() C.dismiss() end) end)
      assertFalse(shownNow(), "Not now closes it")
      assertEqual(p.seeded, false, "an on-demand showing marks nothing seen")
      local asks = countSkinAsks(function()
        E.capture(function() assertTrue(Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)) end)
      end)
      assertFalse(shownNow(), "the idle job does not show the picker a second time")
      assertEqual(asks, 0, "nor the skin picker: the close already offered it")
    end)
    Stepper.__resetIdle()
    if not ok then error(err, 0) end
  end)
end)

test("presets: with no showing before the idle moment, the idle job shows the first-run picker", function()
  local Stepper = M.LibStub("LibKa0s-Stepper-1.0", true)
  withPicker(function(p)
    Stepper.__resetIdle()
    local ok, err = pcall(function()
      E.capture(function() NS.addon:OnEnable() end)
      assertFalse(shownNow(), "nothing in the login frame")
      E.capture(function() assertTrue(Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)) end)
      assertTrue(shownNow(), "the idle job shows it")
      assertEqual(p.seeded, true)
    end)
    Stepper.__resetIdle()
    if not ok then error(err, 0) end
  end)
end)

test("presets: [TS-1] the preset picker never opens under a running sweep; the first-run one waits for its stop", function()
  -- red under: NS.ShowPresetPicker and NS.MaybeShowPresetPicker asking nothing of Sim mode (test-sim
  -- 2026-12-26 TS-1): the picker showed under the sweep's strip and previewed Simple into the profile.
  local Stepper = M.LibStub("LibKa0s-Stepper-1.0", true)
  withPicker(function(p)
    CM.Create("pet")
    assertTrue(NS.SetSimMode(true, "suite"), "the sweep starts")
    local answer, out
    local okA, errA = pcall(function()
      out = E.capture(function() answer = NS.ShowPresetPicker() end)
    end)
    NS.SetSimMode(false, "suite")
    if not okA then error(errA, 0) end
    assertEqual(answer, nil, "/rm preset is refused while the sweep runs")
    assertFalse(shownNow(), "no window")
    assertTrue(E.said(out, "while Sim mode runs"), "one gray line names the reason")
    assertFalse(Presets.IsPreviewing(), "nothing previewed")
    assertEqual(units(), "pet", "the profile's containers are unchanged")
    E.capture(function() NS.HidePresetPicker() end)
    CM.Delete(CM.List()[1])

    Stepper.__resetIdle()
    local ok, err = pcall(function()
      E.capture(function() NS.addon:OnEnable() end)
      assertTrue(NS.SetSimMode(true, "suite"), "the sweep starts before the idle moment")
      local asks = countSkinAsks(function()
        E.capture(function() assertTrue(Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)) end)
      end)
      assertFalse(shownNow(), "the idle job shows no picker under the sweep")
      assertEqual(asks, 0, "nor the skin picker: it waits behind the held preset picker")
      assertEqual(p.seeded, false, "the first run is still owed")
      assertTrue(NS.__presetPickerHeld(), "the showing is held")
      E.capture(function() NS.SetSimMode(false, "suite") end)
      assertFalse(shownNow(), "not in the stop's own frame")
      E.capture(function() M.__fireTimers() end)
      assertTrue(shownNow(), "the frame after the sweep stops shows it")
      assertEqual(p.seeded, true, "once")
      assertFalse(NS.__presetPickerHeld(), "the hold is gone")
    end)
    Stepper.__resetIdle()
    NS.SetSimMode(false, "suite")
    if not ok then error(err, 0) end
  end)
end)

test("presets: [TS-2] a picker opened over Test mode leaves it on at its close", function()
  -- red under: settle() turning Test mode off whatever the picker found (test-sim 2026-12-26 TS-2).
  withPicker(function(_, C)
    assertTrue(NS.SetTestMode(true, "suite"), "the player's own Test mode")
    E.capture(function() NS.ShowPresetPicker() end)
    assertTrue(shownNow())
    E.capture(function() countSkinAsks(function() C.dismiss() end) end)
    assertFalse(shownNow(), "Not now closes it")
    assertTrue(NS.IsTestMode(), "Test mode stays on, as the picker found it")
    NS.SetTestMode(false, "suite")
    E.capture(function() NS.ShowPresetPicker() end)
    E.capture(function() countSkinAsks(function() C.dismiss() end) end)
    assertFalse(NS.IsTestMode(), "a picker opened with Test mode off still turns it off")
  end)
end)

test("presets: [TS-2] a picker opened over the skin picker's preview turns Test mode off at its close", function()
  -- red under: show() recording the Test mode it opens on before it takes the skin picker down. The
  -- skin picker previews in Test mode (core/SkinSetup.lua, THE EYE), so the preset picker took the
  -- skin picker's Test mode for the player's and left it on at its close (the release battery's
  -- presetPickerDismiss scenario, 2026-12-26).
  withPicker(function(_, C)
    local skin
    E.capture(function() skin = NS.MaybeShowSkinPicker() end)
    assertTrue(skin ~= nil and skin:IsShown(), "the skin picker shows")
    assertTrue(NS.IsTestMode(), "and previews in Test mode")
    E.capture(function() NS.ShowPresetPicker() end)
    assertTrue(shownNow())
    assertFalse(skin:IsShown(), "the preset picker takes the skin picker down")
    E.capture(function() countSkinAsks(function() C.dismiss() end) end)
    assertFalse(shownNow(), "Not now closes it")
    assertFalse(NS.IsTestMode(), "Test mode is off: the player never had it on")
  end)
end)

test("presets: test_presets_tab_five — the Presets tab draws the five cards with Apply and the Undo button", function()
  -- red under: the tab's three cards (Simple, Intermediate, Advanced).
  E.with(function()
    local ctx = E.page("general", "General")
    ctx.activeTab = "Presets"
    NS.Helpers.RefreshPanel(ctx, true)
    local labels = E.labels(ctx)
    for _, text in ipairs({ "Apply Simple\226\128\166", "Apply Intermediate (Range Text)\226\128\166",
        "Apply Intermediate (Range Numbers)\226\128\166", "Apply Advanced\226\128\166", "Apply Expert\226\128\166",
        "Expert \194\183 6 containers", "Advanced \194\183 4 containers", "Undo last preset" }) do
      assertTrue(labels[text], "the tab carries " .. text)
    end
    ctx.activeTab = "Master controls"
    NS.Helpers.RefreshPanel(ctx, true)
  end)
end)

test("presets: SETTINGS:move:general/presets — the tab draws six headings, the cards', and none over Undo", function()
  -- red under: H.Section(ctx, L["Undo"]) over the one button that names its own object (a seventh
  -- section, past options-ui-§34's six), and card lines joined with a plus sign.
  E.with(function()
    local ctx = E.page("general", "General")
    if ctx.panel and ctx.panel.Show then ctx.panel:Show() end
    ctx.activeTab = "Presets"
    NS.Helpers.RefreshPanel(ctx, true)
    local headings, labels = {}, E.labels(ctx)
    for _, child in ipairs(ctx.scroll.children) do
      if child.type == "Heading" then headings[#headings + 1] = tostring(child.text) end
    end
    ctx.activeTab = "Master controls"
    NS.Helpers.RefreshPanel(ctx, true)
    assertEqual(#headings, 6, "one heading a card: " .. table.concat(headings, "; "))
    assertTrue(labels["Undo last preset"], "the button is still drawn")
    for text in pairs(labels) do
      assertTrue(not tostring(text):find(" + ", 1, true), "no plus sign in the player's words: " .. tostring(text))
    end
    assertTrue(labels["  Dot, range number and band label"], "the Advanced card's line")
  end)
end)

test("presets: the Presets tab has no flush note (each card's last item line over its Apply button)", function()
  -- red under: the card's item lines without gapBelow on the last one (settings/Presets.lua
  -- renderCard): LibKa0s#127, a TextRow note flush on the host-drawn InlineButtonPair under it.
  E.with(function()
    local ctx = E.page("general", "General")
    if ctx.panel and ctx.panel.Show then ctx.panel:Show() end   -- a hidden page only marks itself dirty
    ctx.activeTab = "Presets"
    NS.Helpers.RefreshPanel(ctx, true)
    assertTrue(E.labels(ctx)["Apply Simple\226\128\166"], "precondition: the Presets tab is drawn")
    local flush = {}
    for _, f in ipairs(T.flushNotes(ctx.scroll)) do flush[#flush + 1] = tostring(f.text) .. " -> " .. tostring(f.next) end
    ctx.activeTab = "Master controls"
    NS.Helpers.RefreshPanel(ctx, true)
    assertEqual(#flush, 0, "a note sits flush on the control below it: " .. table.concat(flush, "; "))
  end)
end)

test("presets: test_unlock_with_nothing_says_so — /rm unlock on an empty profile points at /rm preset; with containers it shows them", function()
  -- red under: an unlock that shows nothing and says nothing on a profile with no containers.
  E.with(function()
    local out = E.capture(function() NS.Slash:OnSlash("unlock") end)
    assertTrue(table.concat(out, "\n"):find("/rm preset", 1, true) ~= nil, "an empty profile is told how to get some")
    NS.SetByPath("locked", true)
    Presets.Apply("simple")
    CM.FlushPending()
    out = E.capture(function() NS.Slash:OnSlash("unlock") end)
    assertTrue(table.concat(out, "\n"):find("/rm preset", 1, true) == nil, "no hint once it has containers")
    for _, id in ipairs(CM.List()) do
      local inst = NS.Container.Get(id)
      assertTrue(inst ~= nil and inst.frame:IsShown(), CM.Get(id).name .. " shows unlocked")
      assertTrue(inst.dragHandle ~= nil and inst.dragHandle:IsShown(), CM.Get(id).name .. " wears its drag strip")
    end
    NS.SetByPath("locked", true)
  end)
end)

-- FB2-RM-01 (Ka0sAddonsCommonTasks docs/2026-11-24-FEEDBACK_BATCH, decision D3; WidgetsDropdown
-- minor 4): the picker's dropdown is LibKa0s-Widgets-1.0's, so its selected row paints the library's
-- selected color, which always stands off a plain row's, under every skin the case walks. FB2-RM-02
-- (the owner's ruling of 2026-11-24 on round 2, FB2-LK-04): that color is Ka0s Default's gold in every
-- shipped skin, WoW Forever's (the Forever default, whose tan accent round 2 kept) and Obsidian's
-- included; a skin's own `menu.textSel` stands in only where the gold sits too near its `menu.text`.

--- The shared menu `dd` opened, found by its open registration (the menu is the library's own
--- frame, built once for the whole suite).
local function openedMenu(dd)
  dd:__fire("OnClick")
  for f in pairs(M.__kitHeldFrames or {}) do
    if rawget(f, "__dd") == dd and f.__frameEvents and f.__frameEvents.GLOBAL_MOUSE_DOWN then return f end
  end
  return nil
end

--- Close the shared menu as the client does: its OnHide drops the open registration (the mock's
--- Hide fires no script), so no later stand-down case finds it still registered.
local function closeMenu(W, menu)
  W.CloseMenu()
  if menu and menu.__fire then menu:__fire("OnHide") end
end

--- Spy each row's label: the color it was last given.
local function spyRows(menu)
  for _, b in ipairs(menu.buttons or {}) do
    local fs = b.fs
    if not rawget(fs, "__ddSpy") then
      local setColor = fs.SetTextColor
      rawset(fs, "__ddSpy", true)
      rawset(fs, "SetTextColor", function(self, r, g, bb, ...)
        rawset(self, "__ddColor", ("%.3f,%.3f,%.3f"):format(r, g, bb))
        return setColor(self, r, g, bb, ...)
      end)
    end
  end
end

test("presets: the picker dropdown's selected row stands off its plain rows, under every skin walked", function()
  -- red under: a host-painted selection, WidgetsDropdown 3's raw menu.textSel (Azeroth's 16.3 dE00), or
  -- round 2's first cut of minor 4, which kept a skin's accent (WoW Forever's tan, Obsidian's) when far enough.
  local Skin = M.LibStub("LibKa0s-Skin-1.0")
  local W = M.LibStub("LibKa0s-Widgets-1.0")
  withPicker(function(_, C)
    NS.MaybeShowPresetPicker()
    C.pick("text")
    local dd = P.frame.dd
    assertEqual(dd._value, "text", "the dropdown holds the pick")
    local ok, err = pcall(function()
      for _, key in ipairs({ "ka0s", "azeroth", "obsidian", "forever" }) do
        Skin:SetChoice("RangeMaster", "ka0s", key)
        local menu = openedMenu(dd)
        assertTrue(menu ~= nil, key .. ": the dropdown opened the shared menu")
        spyRows(menu)
        closeMenu(W, menu)
        menu = openedMenu(dd)
        -- One row per option, in order (the picker lists no titles), so row 2 is "text".
        local sel, plain = nil, {}
        for i, b in ipairs(menu.buttons) do
          local color = rawget(b.fs, "__ddColor")
          if i <= #dd._options and b:IsShown() and color then
            if dd._options[i].value == dd._value then sel = color else plain[#plain + 1] = color end
          end
        end
        closeMenu(W, menu)
        local r, g, b = W.SelectedColor("RangeMaster")
        assertEqual(sel, ("%.3f,%.3f,%.3f"):format(r, g, b), key .. ": the selected row is the library's selected color")
        assertEqual(sel, ("%.3f,%.3f,%.3f"):format(1, 0.82, 0), key .. ": the selected row is Ka0s Default's gold")
        assertTrue(#plain >= 5, key .. ": the five other presets are plain rows")
        for _, c in ipairs(plain) do assertTrue(c ~= sel, key .. ": a plain row is not the selected color") end
      end
    end)
    Skin:SetChoice("RangeMaster", "ka0s", "ka0s")
    closeMenu(W, openedMenu(dd))
    if not ok then error(err, 0) end
  end)
end)
