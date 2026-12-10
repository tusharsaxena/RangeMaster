-- tests/test_seed.lua — a new profile starts on the Simple preset (spec
-- docs/superpowers/specs/2026-12-10-seed-simple-design.md; the owner, 2026-12-10: "yes, seed Simple up
-- front like Aura Master"): core/Database.lua's Database.SeedStarters at the end of NS:RunMigrations,
-- modules/Presets.lua's Seed and the untouched-seed fingerprint, and the first-run picker over it
-- (settings/Presets.lua).
--
-- Every case runs on a FRESH profile, loaded through the real load pass (RunMigrations), with the
-- real db, the apply queue, the Undo slot, the picker and the popup function put back however it ends.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local E = dofile("tests/settings_env.lua")
local CM, Presets, B, Choice = NS.CM, NS.Presets, NS.BandSets, NS.BandSetChoice
local P = NS.PresetPicker

--- The units of the containers, in order, joined.
local function units()
  local out = {}
  for i, id in ipairs(CM.List()) do out[i] = CM.Get(id).unit end
  return table.concat(out, ",")
end

--- Whether every container shows the dot alone (Simple's one element).
local function dotsOnly()
  for _, id in ipairs(CM.List()) do
    local el = CM.Get(id).elements
    if not (el.indicator.enabled and not el.number.enabled and not el.text.enabled
        and not el.spells.enabled) then return false end
  end
  return #CM.List() > 0
end

--- Run `body(p)` with profile `p` (a new empty table by default) loaded through RunMigrations.
local function withLoad(body, p)
  local saved = { db = NS.db, popup = M.StaticPopup_Show, combat = M.InCombatLockdown }
  p = p or {}
  NS.db = { profile = p, global = saved.db.global }
  CM.__reset()
  Presets.__reset()
  local ok, err = pcall(function()
    NS:RunMigrations()
    body(p)
  end)
  E.capture(function() NS.HidePresetPicker(true) end)
  NS.SetTestMode(false, "suite")
  NS.Container.__reset()
  CM.__reset()
  Presets.__reset()
  NS.db = saved.db
  M.StaticPopup_Show, M.InCombatLockdown = saved.popup, saved.combat
  if not ok then error(err, 0) end
end

--- Count NS.MaybeShowSkinPicker calls while `body` runs (the skin picker itself is not shown).
local function quietSkin(body)
  local saved = NS.MaybeShowSkinPicker
  NS.MaybeShowSkinPicker = function() end
  local ok, err = pcall(body)
  NS.MaybeShowSkinPicker = saved
  if not ok then error(err, 0) end
end

-- ── the seed ─────────────────────────────────────────────────────────────────────────────────

test("seed: a new profile loads with the Simple preset's four containers, once", function()
  -- red under: a load pass that leaves a new profile empty (the picker's Not now then shows nothing).
  withLoad(function(p)
    assertEqual(units(), "target,focus,pet,mouseover", "Simple's four containers, in its order")
    assertTrue(dotsOnly(), "each the dot alone, as Simple")
    assertEqual(p.starterSeeded, true, "the seed decision is recorded")
    assertEqual(type(p.seedPrint), "number", "with the untouched seed's fingerprint")
    assertEqual(p.seeded, false, "the first-run picker is still owed")
    assertTrue(Presets.SeedUntouched(), "the seed is untouched")
    assertFalse(Presets.CanUndo(), "a seed is no preset the player applied: nothing to undo")
    NS:RunMigrations()
    assertEqual(#CM.List(), 4, "a second load writes nothing more")
  end)
end)

test("seed: the seeded containers are the ones an Apply of Simple writes", function()
  local seeded, applied = {}, {}
  local function strip(c)
    local out = NS.Database.DeepCopy(c)
    out.id = nil
    return out
  end
  withLoad(function()
    for i, id in ipairs(CM.List()) do seeded[i] = strip(CM.Get(id)) end
  end)
  withLoad(function()
    CM.Clear()
    Presets.Apply("simple")
    for i, id in ipairs(CM.List()) do applied[i] = strip(CM.Get(id)) end
  end, { seeded = true, starterSeeded = true })
  assertEqual(#seeded, #applied)
  for i = 1, #seeded do
    local fa = Presets.Fingerprint({ seeded[i] }, {})
    local fb = Presets.Fingerprint({ applied[i] }, {})
    assertEqual(fa, fb, "container " .. i .. " matches the Apply's field for field")
  end
end)

test("seed: the real InitDB seeded the harness's brand-new boot profile", function()
  -- tests/run.lua boots through OnInitialize (NS:InitDB) on an empty RangeMasterDB, then clears the
  -- seed so the suites start from an empty registry; it kept the count.
  assertEqual(T.bootSeeded, 4, "the boot profile held Simple's four containers")
end)

test("seed: a seeded profile the player emptied is never reseeded", function()
  withLoad(function(p)
    CM.Clear()
    NS:RunMigrations()
    assertEqual(#CM.List(), 0, "the player's empty profile stays empty")
    assertEqual(p.starterSeeded, true)
  end)
end)

test("seed: an upgrade seeds only a profile still owed its picker with nothing in it", function()
  -- Spec section 2. A profile stored before this build has no starterSeeded.
  withLoad(function(p)
    assertEqual(#CM.List(), 0, "picker seen, left empty: the player's choice stands")
    assertEqual(p.starterSeeded, true, "decided once")
  end, { seeded = true })
  withLoad(function(p)
    assertEqual(units(), "target,focus,pet,mouseover", "picker still owed and empty: effectively new")
    assertEqual(p.starterSeeded, true)
  end, { seeded = false })
  local own = {}
  NS.Database.PrepareProfile(own)
  own.containers[1] = NS.Database.DeepCopy(NS.CONTAINER_TEMPLATE)
  own.containers[1].unit = "focus"
  own.containerOrder, own.nextContainerId = { 1 }, 2
  withLoad(function(p)
    assertEqual(units(), "focus", "a profile with containers is never written")
    assertEqual(p.starterSeeded, true)
    assertNil(p.seedPrint, "and holds no seed to leave untouched")
  end, own)
end)

-- ── the picker over the seed ─────────────────────────────────────────────────────────────────

--- E.with's fresh profile, loaded through RunMigrations (the seed), the picker taken down after.
local function withSeededPicker(body)
  E.with(function(p)
    local ok, err = pcall(function()
      NS:RunMigrations()
      quietSkin(function() body(p, P.__controls) end)
    end)
    E.capture(function() NS.HidePresetPicker() end)
    NS.SetTestMode(false, "suite")
    if not ok then error(err, 0) end
  end)
end

local function shownNow() return P.frame ~= nil and P.frame:IsShown() == true end

test("seed: Not now, the close mark and Escape on the first-run picker all keep the seed", function()
  -- red under: a new profile whose Not now restores an empty set.
  withSeededPicker(function(p, C)
    assertTrue(NS.MaybeShowPresetPicker(), "the first-run picker still shows once")
    assertNil(Presets.Previewed(), "the seed is on screen: nothing previewed until a pick")
    C.pick("expert")
    E.capture(function() C.dismiss() end)
    assertFalse(shownNow())
    assertTrue(dotsOnly(), "Not now puts back the seed")
    assertEqual(#CM.List(), 4)

    p.seeded = false
    NS.MaybeShowPresetPicker()
    C.pick("numbers")
    E.capture(function() C.close() end)
    assertTrue(dotsOnly(), "the close mark keeps the seed")

    p.seeded = false
    NS.MaybeShowPresetPicker()
    C.pick("text")
    E.capture(function()
      P.frame:Hide()
      P.frame:GetScript("OnHide")(P.frame)
    end)
    assertTrue(dotsOnly(), "Escape keeps the seed")
    assertEqual(#CM.List(), 4)
  end)
end)

test("seed: Apply over the untouched seed replaces it with no confirm, and Undo puts the seed back", function()
  withSeededPicker(function(_, C)
    local shown = E.spyPopups()
    NS.MaybeShowPresetPicker()
    C.pick("numbers")
    local out = E.capture(function() C.apply() end)
    assertEqual(#shown, 0, "nothing of the player's is lost: no confirm")
    assertFalse(shownNow(), "applied and closed")
    assertTrue(E.said(out, "Intermediate (Range Numbers) preset applied"))
    assertTrue(CM.Get(CM.List()[1]).elements.number.enabled, "the pick replaced the seed")
    assertTrue(Presets.CanUndo())
    E.capture(function() assertTrue(NS.UndoPreset()) end)
    assertTrue(dotsOnly(), "Undo puts back the seed")
    assertEqual(#CM.List(), 4)
  end)
end)

test("seed: Apply over a seed the player edited asks first", function()
  withSeededPicker(function(_, C)
    local shown = E.spyPopups()
    CM.SetField(CM.List()[1], "elements.number.enabled", true)
    assertFalse(Presets.SeedUntouched(), "an edited field moves the fingerprint")
    NS.MaybeShowPresetPicker()
    C.pick("numbers")
    E.capture(function() C.apply() end)
    assertEqual(#shown, 1, "the confirm is asked")
    assertEqual(shown[1].b, 4, "naming the four containers it replaces")
    E.capture(function() C.dismiss() end)
  end)
end)

test("seed: Apply over a seed with a container deleted asks first", function()
  withSeededPicker(function(_, C)
    local shown = E.spyPopups()
    assertTrue(Presets.SeedUntouched(), "fresh seed reads untouched")
    CM.Delete(CM.List()[4])
    assertFalse(Presets.SeedUntouched(), "a deleted container moves the fingerprint")
    NS.MaybeShowPresetPicker()
    C.pick("text")
    E.capture(function() C.apply() end)
    assertEqual(#shown, 1, "a deleted container asks too")
    assertEqual(shown[1].b, 3)
  end)
end)

test("seed: only the first-run showing skips the confirm; /rm preset over the seed asks", function()
  withSeededPicker(function(p, C)
    local shown = E.spyPopups()
    NS.MaybeShowPresetPicker()
    E.capture(function() C.dismiss() end)
    assertNil(p.seedPrint, "the first-run showing's close drops the record")
    NS.ShowPresetPicker()
    C.pick("advanced")
    E.capture(function() C.apply() end)
    assertEqual(#shown, 1, "on demand, the seed is the player's set like any other")
  end)
end)

-- ── the band sets ────────────────────────────────────────────────────────────────────────────

--- A fresh account shaped as real AceDB-3.0 (a character scope, as tests/test_bandset_choice.lua's).
local function withAccount(body)
  local savedDb, savedClass = NS.db, M.__context.classToken
  local sv = { profiles = { Default = {} }, char = {}, global = { schemaVersion = NS.SCHEMA_VERSION } }
  local db = { sv = sv, profiles = sv.profiles, global = sv.global, keys = { profile = "Default" } }
  db.profile = sv.profiles.Default
  function db.GetCurrentProfile() return db.keys.profile end
  local acct = { sv = sv, db = db }
  function acct.login(charKey, classToken)
    M.__context.classToken = classToken
    sv.char[charKey] = sv.char[charKey] or {}
    db.char, db.keys.char = sv.char[charKey], charKey
    NS.db = db
    NS:RunMigrations()
    return db.profile
  end
  local ok, err = pcall(body, acct)
  E.capture(function() NS.HidePresetPicker(true) end)
  NS.SetTestMode(false, "suite")
  NS.db = savedDb
  M.__context.classToken = savedClass
  Choice.Invalidate()
  NS.Container.__reset()
  CM.__reset()
  Presets.__reset()
  if not ok then error(err, 0) end
end

test("seed: the seeded containers use the character's band set exactly as an Apply of Simple does", function()
  withAccount(function(acct)
    local p = acct.login("Hunt - Realm", "HUNTER")
    local hunter = Choice.Assigned()
    assertTrue(hunter ~= nil, "the hunter is assigned its class set")
    local seededSets = {}
    for i, id in ipairs(CM.List()) do
      local c = CM.Get(id)
      assertEqual(c.bandSet, B.DefaultId(), "each stores the profile's default set, as Create does")
      assertEqual(Choice.Hostile(id, c), hunter, "and reads the hunter's own set")
      seededSets[i] = Choice.Hostile(id, c)
    end
    -- A paladin on the same profile: its own set, and no second seed.
    acct.login("Pal - Realm", "PALADIN")
    local paladin = Choice.Assigned()
    assertTrue(paladin ~= nil and paladin ~= hunter, "the paladin has its own assignment")
    assertEqual(#CM.List(), 4, "the profile is not seeded twice")
    for _, id in ipairs(CM.List()) do
      assertEqual(Choice.Hostile(id, CM.Get(id)), paladin, "the paladin reads its own set on the seed")
    end
    -- Simple applied by the hunter resolves the same as the seed did.
    acct.login("Hunt - Realm", "HUNTER")
    Presets.Apply("simple")
    for i, id in ipairs(CM.List()) do
      assertEqual(Choice.Hostile(id, CM.Get(id)), seededSets[i], "an Apply of Simple reads the same set")
    end
    assertEqual(p.starterSeeded, true)
  end)
end)

-- ── the AceDB profile events ─────────────────────────────────────────────────────────────────

test("seed: a new profile and a reset are seeded; a copy is not", function()
  withAccount(function(acct)
    acct.login("Hunt - Realm", "HUNTER")
    -- A switch to a new profile, as AceDB does it.
    NS.OnProfileShutdown()
    acct.sv.profiles.Raid = {}
    acct.db.keys.profile, acct.db.profile = "Raid", acct.sv.profiles.Raid
    quietSkin(function() E.capture(function() NS.OnProfileChanged() end) end)
    E.capture(function() NS.HidePresetPicker() end)
    assertEqual(units(), "target,focus,pet,mouseover", "a new profile is seeded")
    assertTrue(dotsOnly())

    -- The player empties Raid, then copies it to Alt: the copy carries the decision.
    CM.Clear()
    acct.sv.profiles.Alt = NS.Database.DeepCopy(acct.sv.profiles.Raid)
    acct.db.keys.profile, acct.db.profile = "Alt", acct.sv.profiles.Alt
    quietSkin(function() E.capture(function() NS.OnProfileCopied("Raid") end) end)
    assertEqual(#CM.List(), 0, "a copy is never seeded over")

    -- A reset, as AceDB does it: the profile emptied in place.
    for k in pairs(acct.db.profile) do acct.db.profile[k] = nil end
    quietSkin(function() E.capture(function() NS.OnProfileReset() end) end)
    assertEqual(units(), "target,focus,pet,mouseover", "a reset profile starts on Simple again")
    assertEqual(acct.db.profile.seeded, true, "and its first-run picker showed again")
  end)
end)
