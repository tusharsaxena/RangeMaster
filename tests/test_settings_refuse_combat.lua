local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- tests/test_settings_refuse_combat.lua — a settings-page confirmation accepted after combat started
-- writes nothing (options-ui-§2, *A host confirmation is refused in combat too*; anti-pattern #132;
-- LibKa0s v1.130.0, Options minor 41's O.RefuseInCombat). A StaticPopup sits at DIALOG, above the
-- page's combat cover, so its Yes can arrive mid-pull. The press that opens each one is a library
-- button (O.InlineButtonPair, or the Band sets header's act through RefuseInCombat), refused there; the
-- accept is the host's half. The refusal is the library's: its gray notice, once per combat.
-- The slash verbs that open the same confirmation keep this addon's own rule (they act in combat).

local E = dofile("tests/settings_env.lua")
local ELLIPSIS = "\226\128\166"

local function findButton(w, text, depth)
  depth = depth or 0
  if type(w) ~= "table" or depth > 10 then return nil end
  if w.text == text and w.callbacks then return w end
  for _, child in ipairs(w.children or {}) do
    local hit = findButton(child, text, depth + 1)
    if hit then return hit end
  end
  return nil
end

local function click(w, what)
  assertTrue(w ~= nil, "the page draws " .. what)
  w.callbacks.OnClick(w)
end

--- The library's notice, re-armed so this case counts its own lines. The library re-arms it at each
--- combat edge through its host hook, which also re-renders every page this run has drawn; the
--- flag alone is cleared here instead (the refusal's own upvalue), which costs nothing.
local function rearm()
  local lib = M.LibStub("LibKa0s-Options-1.0")
  local fn = NS.Helpers.RefuseInCombat
  for i = 1, 60 do
    local name = debug.getupvalue(fn, i)
    if name == nil then break end
    if name == "combatNoticed" then debug.setupvalue(fn, i, false) end
  end
  return lib.STRINGS.COMBAT_LOCKED_NOTICE
end

--- Accept `dialog` in combat; answers the chat lines it printed.
local function acceptInCombat(dialog)
  local notice = rearm()
  M.InCombatLockdown = function() return true end
  local out = E.capture(function()
    E.accept(dialog)
    E.accept(dialog)   -- a second Yes in the same combat: still refused, no second notice
  end)
  M.InCombatLockdown = function() return false end
  local plain, hits = notice:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""), 0
  for _, line in ipairs(out) do
    if line:find(plain, 1, true) then hits = hits + 1 end
  end
  assertEqual(#out, 1, "one line, the library's notice: " .. table.concat(out, " / "))
  assertEqual(hits, 1, "and it is the notice, once per combat")
end

--- The Containers page on its General entry, with container `id` selected, drawn.
local function containersPage(id)
  NS.SelectContainer(id)
  local ctx = E.page("containers", "Containers")
  ctx.activeSection = "containers"
  ctx.sectionTabs = ctx.sectionTabs or {}
  ctx.sectionTabs.containers = "General"
  NS.__renderContainersPage(ctx)
  return ctx
end

test("refuse combat: Delete container's Yes in combat deletes nothing, and out of combat deletes", function()
  -- red under: an OnAccept that deletes whatever the time (the popup outlives the cover).
  E.with(function()
    local shown = E.spyPopups()
    local a = NS.CM.Create("target")
    NS.CM.Create("focus")
    click(findButton(containersPage(a).scroll, "Delete container" .. ELLIPSIS), "Delete container")
    assertEqual(#shown, 1, "the press asks first")
    assertEqual(shown[1].which, "RANGEMASTER_DELETE_CONTAINER")
    acceptInCombat(shown[1])
    assertTrue(NS.CM.Get(a) ~= nil, "the container survives a Yes in combat")
    local out = E.capture(function() E.accept(shown[1]) end)
    assertEqual(NS.CM.Get(a), nil, "and a Yes out of combat deletes it")
    assertTrue(E.said(out, "Deleted container 'Target'"))
  end)
end)

test("refuse combat: /rm delete is a slash verb and keeps its own rule, its Yes acts in combat", function()
  -- options-ui-§2: a slash verb that runs the same act is not the options surface.
  E.with(function()
    local shown = E.spyPopups()
    local a = NS.CM.Create("target")
    E.capture(function() NS.Slash:OnSlash("delete target") end)
    assertEqual(#shown, 1, "the verb asks first")
    M.InCombatLockdown = function() return true end
    E.capture(function() E.accept(shown[1]) end)
    M.InCombatLockdown = function() return false end
    assertEqual(NS.CM.Get(a), nil, "the verb's Yes deletes in combat, as before")
  end)
end)

test("refuse combat: Delete band set's Yes in combat deletes nothing; its press in combat opens nothing", function()
  E.with(function()
    local shown = E.spyPopups()
    local id = NS.BandSets.Create(nil, NS.BandSetPresets.ORDER[1])
    NS.SelectBandSet(id)
    local ctx = E.page("bandsets", "Band sets")
    NS.__renderBandSetsPage(ctx)
    local hdr = NS.__bandSetHeader(ctx)
    -- The press, in combat: the header act refuses through the library, so no popup opens.
    rearm()
    M.InCombatLockdown = function() return true end
    local pressed = E.capture(function() hdr.acts[4]:__fire("OnClick") end)
    M.InCombatLockdown = function() return false end
    assertEqual(#shown, 0, "no confirmation opens in combat")
    assertEqual(#pressed, 1, "the library's notice instead: " .. table.concat(pressed, " / "))
    hdr.acts[4]:__fire("OnClick")
    assertEqual(#shown, 1, "out of combat the press asks first")
    assertEqual(shown[1].which, "RANGEMASTER_DELETE_BANDSET")
    acceptInCombat(shown[1])
    assertTrue(NS.BandSets.Get(id) ~= nil, "the band set survives a Yes in combat")
    E.capture(function() E.accept(shown[1]) end)
    assertEqual(NS.BandSets.Get(id), nil, "and a Yes out of combat deletes it")
  end)
end)

test("refuse combat: Reset all settings' Yes in combat resets nothing", function()
  E.with(function()
    local shown = E.spyPopups()
    local ctx = NS.Helpers.__panelFor("general")
    ctx.activeTab = NS.Helpers.MASTER_GROUP
    ctx.panel:Show()
    NS.Helpers.RefreshPanel(ctx, true)
    click(findButton(ctx.scroll, "Reset all settings"), "Reset all settings")
    assertEqual(#shown, 1, "the press asks first")
    assertEqual(shown[1].which, "RANGEMASTER_RESET_ALL")
    -- The reset itself is the library's (tests/test_launcher.lua and test_optionssetup.lua cover
    -- what it restores); here only whether the Yes reaches it.
    local real, resets = NS.Helpers.RestoreAllDefaults, 0
    NS.Helpers.RestoreAllDefaults = function() resets = resets + 1 end
    local ok, err = pcall(function()
      acceptInCombat(shown[1])
      assertEqual(resets, 0, "a Yes in combat does not reach the reset")
      local out = E.capture(function() E.accept(shown[1]) end)
      assertEqual(resets, 1, "a Yes out of combat does")
      assertTrue(E.said(out, "All settings reset to defaults."))
    end)
    NS.Helpers.RestoreAllDefaults = real
    if not ok then error(err, 0) end
  end)
end)

test("refuse combat: the Presets tab's Apply, accepted in combat, applies nothing; /rm preset keeps its rule", function()
  E.with(function()
    local shown = E.spyPopups()
    NS.CM.Create("pet")
    local ctx = NS.Helpers.__panelFor("general")
    ctx.activeTab = "Presets"
    ctx.panel:Show()
    NS.Helpers.RefreshPanel(ctx, true)
    click(findButton(ctx.scroll, "Apply Simple" .. ELLIPSIS), "Apply Simple")
    assertEqual(#shown, 1, "the press asks first")
    assertEqual(shown[1].which, "RANGEMASTER_APPLY_PRESET")
    acceptInCombat(shown[1])
    assertEqual(#NS.CM.List(), 1, "the profile's one container survives a Yes in combat")
    E.capture(function() E.accept(shown[1]) end)
    assertEqual(#NS.CM.List(), 4, "and a Yes out of combat applies Simple")
    -- The verb's confirm is not the settings page's: it carries the bare key, which the accept does
    -- not refuse (its apply in combat is tests/test_slash.lua's and test_settings_presets.lua's).
    E.capture(function() NS.Slash:OnSlash("preset expert") end)
    assertEqual(#shown, 2, "the verb asks first too")
    assertEqual(shown[2].data, "expert", "with the bare key, not the page's mark")
    assertFalse(NS.IsTestMode())
    -- Leave the page on its first tab, as the Presets suite does: the tab's cards are not kept.
    ctx.activeTab = NS.Helpers.MASTER_GROUP
    NS.Helpers.RefreshPanel(ctx, true)
  end)
end)
