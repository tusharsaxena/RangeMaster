-- tests/test_debug_login.lua — the lines of what runs before logging can be on (debug-logging-§8): the
-- settings upgrade, a new profile's first displays, the band set a character is given (or the wait for
-- its spec), and the spells each range role asks. Each is held and written after [Init].

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local D = dofile("tests/debug_env.lua")

--- `body()` with the ladder's steps swapped for `steps` over a store stamped `from`.
local function withLadder(from, steps, body)
  local live, saved, savedDb = NS.__migrationSteps, {}, NS.db
  for i, s in ipairs(live) do saved[i] = s end
  for i = #live, 1, -1 do live[i] = nil end
  for i, s in ipairs(steps) do live[i] = s end
  NS.db = { profile = nil, global = { schemaVersion = from } }
  local ok, err = pcall(body)
  NS.db = savedDb
  for i = #live, 1, -1 do live[i] = nil end
  for i, s in ipairs(saved) do live[i] = s end
  if not ok then error(err, 0) end
end

local function nothing() end

--- A fresh account of one character on class `class`, whose spec reads `spec()`; `body(db)`.
local function withCharacter(class, spec, body)
  local savedDb, savedClass, realSpec = NS.db, M.__context.classToken, NS.Compat.PlayerSpecID
  NS.CM.__reset()
  M.__context.classToken, NS.Compat.PlayerSpecID = class, spec
  local profile, char = {}, {}
  NS.db = { profile = profile, char = char, global = { schemaVersion = NS.SCHEMA_VERSION },
    sv = { profiles = { Default = profile }, char = { A = char } }, keys = { profile = "Default", char = "A" } }
  function NS.db.GetCurrentProfile() return "Default" end
  local ok, err = pcall(body, NS.db)
  NS.CM.__reset()
  NS.db, M.__context.classToken, NS.Compat.PlayerSpecID = savedDb, savedClass, realSpec
  if not ok then error(err, 0) end
end

test("debug login: an upgrade says one line, after [Init], however many steps it took", function()
  -- red under: NS.Debug for the climb (gated off at every login), or a line per step.
  D.heldBy(function()
    withLadder(3, { { to = 4, apply = nothing }, { to = 5, apply = nothing }, { to = 6, apply = nothing } },
      function() NS:RunMigrations() end)
  end, function()
    local got = D.lines("[Migrate]")
    assertEqual(#got, 1, D.all())
    assertEqual(got[1], "[Migrate] v3 -> v6 (3 steps)")
    local all = D.lines()
    local init, at
    for i, l in ipairs(all) do
      if l:find("[Init]", 1, true) then init = i end
      if l == got[1] then at = i end
    end
    assertTrue(init and at and init < at, "after the summary:" .. D.all())
  end)
end)

test("debug login: a step that raises names its error, and a current store says nothing", function()
  -- red under: the failure line left on the gated sink.
  D.heldBy(function()
    D.quietly(withLadder, 3, { { to = 4, apply = nothing }, { to = 5, apply = function() error("bad row", 0) end } },
      function() NS:RunMigrations() end)
  end, function()
    assertEqual(table.concat(D.lines("[Migrate]"), "; "),
      "[Migrate] v3 -> v4 (1 step); [Migrate] v4 -> v5 failed: bad row", D.all())
  end)
  D.heldBy(function()
    withLadder(5, { { to = 5, apply = nothing } }, function() NS:RunMigrations() end)
  end, function() assertEqual(#D.lines("[Migrate]"), 0, D.all()) end)
end)

test("debug login: a new character's band set and first displays wait for logging, once", function()
  -- red under: the first-load or the seed line on the gated sink.
  D.heldBy(function()
    withCharacter("HUNTER", function() return 253 end, function() NS:RunMigrations() NS:RunMigrations() end)
  end, function()
    assertEqual(#D.lines("first load on profile Default: band set 1 assigned (hunter)"), 1, D.all())
    assertEqual(#D.lines("[Presets] seeded a new profile with simple:"), 1, D.all())
  end)
end)

test("debug login: no spec yet is said once, and the assignment once it comes", function()
  -- red under: EnsureAssigned returning without a word while the spec is pending.
  local spec
  D.heldBy(function()
    withCharacter("DEMONHUNTER", function() return spec end, function()
      NS:RunMigrations()
      for _ = 1, 100 do NS.BandSetChoice.EnsureAssigned() end
      if NS.BandSetPresets.SpecDependent("DEMONHUNTER") then spec = 1480 end
      NS.BandSetChoice.EnsureAssigned()
    end)
  end, function()
    if not spec then return end   -- WoW Forever: no class of it waits for a spec
    assertEqual(#D.lines("no band set assigned yet: the spec is not known"), 1, D.all())
    assertEqual(#D.lines("[BandSets] first load on profile Default: band set"), 1, D.all())
  end)
end)

test("debug login: the spells asked are said once logging starts, and again only when they change", function()
  -- red under: no NS.Range.SaySpells in the resolve or in the console's setEnabled.
  local C, realKnown, realId, realClass = NS.Compat, NS.Compat.IsSpellKnown, NS.Compat.CurrentSpellID, M.__context.classToken
  local lost
  M.__context.classToken = "HUNTER"
  C.IsSpellKnown = function(id) return id ~= lost end
  C.CurrentSpellID = function(id) return id end
  local ok, err = pcall(function()
    D.heldBy(NS.Range.__rebuildNow, function()
      local first = D.lines("[Range] spells for HUNTER spec ")
      assertEqual(#first, 1, D.all())
      assertTrue(first[1]:find("ranged %d+") ~= nil and first[1]:find("melee ") ~= nil and first[1]:find("friendly ") ~= nil,
        first[1])
      for _ = 1, 100 do NS.Range.__rebuildNow() end
      assertEqual(#D.lines("[Range] spells for"), 1, "the same spells again: " .. D.all())
      lost = NS.Range.Anchor("ranged").id
      NS.Range.__rebuildNow()
      assertEqual(#D.lines("[Range] spells for"), 2, "a lost spell: " .. D.all())
      assertNil(D.last("[Range] spells for"):find(tostring(lost), 1, true), "and it is gone from the list")
      D.logging(false)
      D.logging(true)
      assertEqual(#D.lines("[Range] spells for"), 2, "off and on with the same spells: " .. D.all())
    end)
  end)
  C.IsSpellKnown, C.CurrentSpellID, M.__context.classToken = realKnown, realId, realClass
  NS.Range.__rebuildNow()
  assertTrue(ok, tostring(err))
end)

test("debug login: a spell change while the addon is off is owed, and says so once", function()
  -- red under: Range.Rebuild's stood-down arm silent.
  D.on(function()
    D.quietly(NS.SetByPath, "enabled", false)
    NS.Range.Rebuild()
    NS.Range.Rebuild()
    assertEqual(#D.lines("[Range] spells wait for the addon to be switched on"), 1, D.all())
    D.quietly(NS.SetByPath, "enabled", true)
  end)
end)

--- A Demon Hunter's fresh account on spec `at.spec`, with logging on; `body(at, respec)`. Retail alone:
--- WoW Forever has no specs.
local function withSpecs(body)
  if not NS.BandSetPresets.devourer then return end
  local at = { spec = 577 }
  withCharacter("DEMONHUNTER", function() return at.spec end, function()
    NS:RunMigrations()
    D.logging(true)
    NS.DebugLog:Clear()
    local ok, err = pcall(body, function(spec)
      at.spec = spec
      NS.BandSetChoice.EnsureAssigned()
    end)
    D.logging(false)
    NS.DebugLog:Clear()
    if not ok then error(err, 0) end
  end)
end

test("debug login: a band set that stays through a spec change says why, once per change", function()
  -- red under: followSpec returning without a word (RangeMaster#25, DC-1).
  local B, Choice = NS.BandSets, NS.BandSetChoice
  local STAYS = "[BandSets] spec 1480: band set 1 stays, not devourer: %s"
  for why, change in pairs({
    ["chosen by hand, or its set was deleted"] = function() Choice.Assign(1) end,
    ["edited, renamed or given a sound"] = function() B.Rename(1, "Mine") end,
    ["not a shipped set of this class"] = function() B.Get(1).origin = nil end,
  }) do
    withSpecs(function(respec)
      change()
      respec(1480)
      for _ = 1, 100 do respec(1480) end
      assertEqual(D.lines(STAYS:format(why))[1], STAYS:format(why), D.all())
      assertEqual(#D.lines("stays, not"), 1, "once: " .. D.all())
      assertTrue(Choice.FollowText() == "no: " .. why, tostring(Choice.FollowText()))
    end)
  end
  withSpecs(function(respec)
    Choice.Assign(1)
    respec(1480)
    respec(577)
    respec(1480)
    assertEqual(#D.lines("stays, not"), 2, "back on a spec it fits, the next change says it again: " .. D.all())
  end)
end)

test("debug login: a spec change that moves the band set says one line", function()
  -- red under: the in-place change said twice (DC-3).
  withSpecs(function(respec)
    assertEqual(NS.BandSetChoice.FollowText(), "yes")
    respec(1480)
    local got = D.lines("[BandSets]")
    assertEqual(got[#got], "[BandSets] spec 1480: band set 1 became the devourer preset, this spec's", D.all())
    assertEqual(#D.lines("devourer"), 1, D.all())
    NS.BandSets.Create(nil, "warrior")
    respec(577)
    assertEqual(#D.lines("spec 577: band set 3 assigned (demonhunter), in place of 1"), 1, D.all())
    assertEqual(#D.lines("stays, not"), 0, D.all())
  end)
end)
