-- tests/test_debug_refusals.lua — the log of what did not happen (debug-logging-§8): a verb's own
-- refusals, a first-run window held back, an error caught behind a band set button, a sound that
-- cannot be heard. And one act, one line (§10) for the two modes and the lock.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local H = dofile("tests/anchors_env.lua")
local D = dofile("tests/debug_env.lua")

local function env(body)
  H.with(function() D.on(body) end)
end

local function slash(line) D.quietly(NS.Slash.OnSlash, NS.Slash, line) end

test("debug refusals: each refused verb writes one line, and an accepted one none", function()
  -- red under: a verb answering in chat alone (the log had only the dispatcher's own refusals).
  env(function()
    H.container("target", { name = "Watch" })
    local cases = {
      { "new banana", "[Cmd] refused new: banana" },
      { "delete nothing", "[Cmd] refused delete: no display 'nothing'" },
      { "delete", "[Cmd] refused delete: no name given" },
      { "select nothing", "[Cmd] refused select: no display 'nothing'" },
      { "bands nothing", "[Cmd] refused bands: no band set 'nothing'" },
      { "bands undo", "[Cmd] refused bands undo: nothing to undo" },
      { "preset nonsense", "[Cmd] refused preset: nonsense" },
      { "preset undo", "[Cmd] refused preset undo: nothing to undo" },
      { "test maybe", "[Cmd] refused test: maybe" },
    }
    NS.Presets.ForgetUndo()
    NS.ForgetBandSetUndo()
    for _, c in ipairs(cases) do
      NS.DebugLog:Clear()
      slash(c[1])
      assertEqual(table.concat(D.lines("[Cmd]"), "; "), c[2], "/rm " .. c[1])
    end
    NS.DebugLog:Clear()
    slash("select watch")
    slash("containers")
    slash("bands")
    assertEqual(#D.lines("[Cmd]"), 0, D.all())
    M.InCombatLockdown = function() return true end
    slash("preset")
    assertEqual(D.last("[Cmd]"), "[Cmd] refused preset: in combat", D.all())
  end)
end)

test("debug refusals: the first-run picker held by a fight says so once", function()
  -- red under: MaybeShowPresetPicker returning held without a word.
  env(function()
    NS.HidePresetPicker()
    NS.db.profile.seeded = false
    M.InCombatLockdown = function() return true end
    for _ = 1, 5 do NS.MaybeShowPresetPicker() end
    assertEqual(#D.lines("[Presets] first-run picker held: in combat"), 1, D.all())
    M.InCombatLockdown = function() return false end
    NS.HidePresetPicker()
    local real = NS.IsSimMode
    NS.IsSimMode = function() return true end
    for _ = 1, 5 do NS.MaybeShowPresetPicker() end
    NS.IsSimMode = real
    assertEqual(#D.lines("[Presets] first-run picker held: Sim mode is on"), 1, D.all())
    NS.HidePresetPicker()
    NS.db.profile.seeded = true
  end)
end)

test("debug refusals: the skin picker says held, queued and shown, once each", function()
  -- red under: core/SkinSetup.lua silent on every showing.
  local O = NS.Helpers
  local realPicker, realNotice, seen = O.SkinPicker, O.SkinNotice, NS.GetSetting("skin.pickerSeen")
  local answer = {}
  O.SkinPicker = function() return answer[1], answer[2] end
  O.SkinNotice = function() return nil, "seen" end
  local realCombat = M.InCombatLockdown
  D.quietly(NS.SetByPath, "skin.pickerSeen", false)
  local ok, err = pcall(D.on, function()
    M.InCombatLockdown = function() return true end
    for _ = 1, 3 do NS.MaybeShowSkinPicker() end
    assertEqual(table.concat(D.lines("[Skin]"), "; "), "[Skin] picker held: in combat", D.all())
    M.InCombatLockdown = function() return false end
    answer = { nil, "queued" }
    for _ = 1, 3 do NS.MaybeShowSkinPicker() end
    assertEqual(D.last("[Skin]"), "[Skin] picker queued behind another addon's")
    answer = { {} }
    for _ = 1, 3 do NS.MaybeShowSkinPicker() end
    assertEqual(D.last("[Skin]"), "[Skin] picker shown (first run)")
    assertEqual(#D.lines("[Skin]"), 3, D.all())
  end)
  M.InCombatLockdown = realCombat
  O.SkinPicker, O.SkinNotice = realPicker, realNotice
  NS.HideSkinPicker()
  D.quietly(NS.SetByPath, "skin.pickerSeen", seen)
  assertTrue(ok, tostring(err))
end)

test("debug refusals: an error caught behind a band set control is in the log, once per error", function()
  -- red under: the caught error going to chat alone.
  D.on(function()
    D.quietly(function()
      NS.BandSetError("boom")
      NS.BandSetError("boom")
      NS.BandSetError("bang")
    end)
    assertEqual(table.concat(D.lines("[BandSets]"), "; "), "[BandSets] button failed: boom; [BandSets] button failed: bang")
  end)
end)

test("debug refusals: a sound that cannot be heard says why once, however often its band is entered", function()
  -- red under: Sounds' play answering false without a word.
  local savedPlay = M.PlaySoundFile
  local ok, err = pcall(env, function()
    local setId = NS.BandSets.Create("Sounding", "melee_ranged")
    local id, inst = H.container("target", { bandSet = setId, sounds = { enabled = true, channel = "SFX" } })
    M.PlaySoundFile = function() return false end
    local t = 0
    local function cross(key, times)
      for i = 1, #NS.BandSets.Get(setId).bands do NS.BandSets.SetBandSound(setId, i, key, true) end
      for i = 1, times do
        t = t + 10
        NS.Sounds.OnBand(inst, i % 2 + 1, t)
        NS.Sounds.OnBand(inst, i % 2 + 1, t + 5)
      end
    end
    cross("Not installed here", 100)
    cross(NS.Presets.OOR_SOUND, 100)
    assertEqual(table.concat(D.lines("[Sound]"), "; "),
      ("[Sound] 'Not installed here' not found: container %s stays silent; [Sound] '%s' not played by the client (channel SFX)")
        :format(id, NS.Presets.OOR_SOUND), D.all())
  end)
  M.PlaySoundFile = savedPlay
  assertTrue(ok, tostring(err))
end)

test("debug refusals: a mode is one line on and one off, and the lock is said by its own write", function()
  -- red under: `drawing test` beside `test on`, or `unlocked` beside `[Set] locked = false`.
  env(function()
    H.container("target")
    D.quietly(NS.SetTestMode, true, "suite")
    D.quietly(NS.SetTestMode, false, "suite")
    assertEqual(#D.lines("[Mode]"), 2, D.all())
    NS.DebugLog:Clear()
    D.quietly(NS.SetSimMode, true, "suite")
    D.quietly(NS.SetSimMode, false, "suite")
    assertEqual(#D.lines("[Mode]"), 2, D.all())
    assertEqual(#D.lines("drawing"), 0, D.all())
    NS.db.profile.locked = false
    NS.Container.RefreshLock()
    assertEqual(#D.lines("[Containers]"), 0, "the [Set] line says it: " .. D.all())
    M.InCombatLockdown = function() return true end
    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertEqual(#D.lines("[Containers] show-all ended: own rules"), 1, "a fight did this one: " .. D.all())
    M.InCombatLockdown = function() return false end
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    assertEqual(#D.lines("[Containers] unlocked: every container shows"), 1, D.all())
    NS.db.profile.locked = true
    NS.Container.RefreshLock()
  end)
end)
