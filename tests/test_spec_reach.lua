-- tests/test_spec_reach.lua — where each Retail spec's bands end (RangeMaster#25). Every spec is walked
-- from 1 to 60 yd through the real band set, rules and spell lists, with the client answering from
-- tests/spec_reach.lua, which tools/seeds/spec_reach.py reads off a build's own data: the last band that
-- is not OOR has to end where the spec's main spell does. A class-wide check cannot see this: the Demon
-- Hunter list asked a 30 yd Throw Glaive first, for a Devourer whose spells reach 25.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local B = NS.BandSets
local H = dofile("tests/anchors_env.lua")
local LRC = M.LibStub("LibRangeCheck-3.0", true)
local RETAIL = NS.Compat.ClientKey() == "retail"
local SPECS, ASKED = dofile("tests/spec_reach.lua")
local FAR = 60

--- Talents and passives that lengthen one spell, which the generated rows leave out: `more` yards on
--- `spell`, and where the spec's bands have to end with it.
local LONGER = {
  { spec = 250, spell = 49576, more = 10, reach = 30, why = "Death's Reach: Death Grip alone" },
  { spec = 251, spell = 49576, more = 10, reach = 30, why = "Death's Reach: Death Grip alone" },
  { spec = 252, spell = 49576, more = 10, reach = 30, why = "Death's Reach: Death Grip alone" },
  { spec = 1480, spell = 185123, more = 10, reach = 25, why = "Champion of the Glaive: Throw Glaive alone" },
  { spec = 1473, spell = 361469, more = 5, reach = 25, why = "Arcane Reach: Living Flame, not Eruption" },
  { spec = 1468, spell = 361469, more = 5, reach = 30, why = "Preservation's own Living Flame, its main spell" },
  { spec = 260, spell = 185763, more = 10, reach = 30, why = "Precision Shot: Pistol Shot, its main shot" },
}

--- Swap `swaps` ({ table, field, value }) in for `body`, and back whether or not it raised.
local function swapped(swaps, body)
  local real = {}
  for i, s in ipairs(swaps) do
    real[i] = s[1][s[2]]
    s[1][s[2]] = s[3]
  end
  local ok, err = pcall(body)
  for i, s in ipairs(swaps) do s[1][s[2]] = real[i] end
  NS.Range.__rebuildNow()
  NS.Range.BeginTick()
  if not ok then error(err, 0) end
end

--- Run `body(reachOf)` as a character of `row`'s spec who knows all of its class's shipped spells the
--- spec can have; `extra` lengthens one (LONGER). `at.yd` is how far the target stands.
local function asSpec(row, extra, at, body)
  local known, byName = {}, {}
  for _, id in ipairs(row.known) do known[id] = true end
  local function info(id)
    local s = row.spells[type(id) == "string" and byName[id] or id]
    if not s then return nil end
    local spell = type(id) == "string" and byName[id] or id
    local more = extra and extra.spell == spell and extra.more or 0
    return { name = s[1], iconID = 1, castTime = 0, spellID = spell, minRange = s[2], maxRange = s[3] + more }
  end
  for id, s in pairs(row.spells) do
    if known[id] then byName[s[1]] = id end
  end
  swapped({
    { M.__context, "classToken", row.class },
    { NS.Compat, "PlayerSpecID", function() return row.spec end },
    { M, "__unitExists", { player = true, target = true } },
    { M, "CheckInteractDistance", function() return nil end },
    { M.C_SpellBook, "IsSpellKnown", function(id) return known[id] == true end },
    { M.C_Spell, "IsSpellUsable", function() return true, false end },
    { M.C_Spell, "GetOverrideSpell", function(id) return row.over[id] or id end },
    { M.C_Spell, "GetSpellInfo", info },
    { M.C_Spell, "IsSpellInRange", function(id)
      local s = info(id)
      return s and at.yd >= s.minRange and at.yd <= s.maxRange
    end },
    { LRC, "GetRange", function()
      local near = math.floor((at.yd - 0.01) / 5) * 5
      return near, near + 5
    end },
  }, function()
    NS.Range.__rebuildNow()
    body()
  end)
end

--- The furthest yard at which `row`'s own set does not read out of range.
local function lastInRange(row, extra)
  local at, last = { yd = 1 }, 0
  asSpec(row, extra, at, function()
    local id = B.Create("Reach", NS.BandSetPresets.DefaultFor(row.class, row.spec))
    local bands = B.Get(id).bands
    for yd = 1, FAR do
      at.yd = yd
      NS.Range.BeginTick()
      local state, lo, hi = NS.Range.Get("target")
      if B.Resolve(id, state, lo, hi, "target") ~= #bands then last = yd end
    end
    B.Delete(id)
  end)
  return last
end

test("spec reach: the data was made for the spells shipped now", function()
  -- A seed added or moved without a new run of tools/seeds/spec_reach.py would go unwalked.
  for classFile, seed in pairs(NS.SpellSeeds.retail) do
    local found, n = {}, 0
    local function add(v)
      if type(v) == "table" then for _, x in pairs(v) do add(x) end
      elseif not found[v] then found[v], n = true, n + 1 end
    end
    for role, list in pairs(seed.anchors) do if role ~= "friendly" then add(list) end end
    add(seed.specs or {})
    assertEqual(#ASKED[classFile], n, classFile .. ": run tools/seeds/spec_reach.py")
    for _, id in ipairs(ASKED[classFile]) do assertTrue(found[id], classFile .. " no longer ships " .. id) end
  end
end)

test("spec reach: every Retail spec reads out of range right where its main spell stops", function()
  -- red under: one ranged list per class (Devourer 30 not 25, Survival 50 not 40, Holy Paladin 30 not 40).
  if not RETAIL then return end
  assertEqual(#SPECS, 40, "every spec")
  for _, row in ipairs(SPECS) do
    assertEqual(lastInRange(row), row.reach, row.name .. " " .. row.class .. ", " .. row.spells[row.main][1])
  end
end)

test("spec reach: a talent that lengthens another spell never moves a spec's edge", function()
  -- red under: Death Grip in the Death Knight's ranged list (40 yd with Death's Reach).
  if not RETAIL then return end
  local bySpec = {}
  for _, row in ipairs(SPECS) do bySpec[row.spec] = row end
  for _, extra in ipairs(LONGER) do
    assertEqual(lastInRange(bySpec[extra.spec], extra), extra.reach, extra.spec .. ": " .. extra.why)
  end
end)

test("spec reach: no spec's set has a band named for a spell the spec cannot have", function()
  -- red under: STEP for an Outlaw with no Shadowstep, BASH for a Balance Druid with no Skull Bash.
  if not RETAIL then return end
  for _, row in ipairs(SPECS) do
    local known = {}
    for _, id in ipairs(row.known) do known[id] = true end
    local key = NS.BandSetPresets.DefaultFor(row.class, row.spec)
    for _, band in ipairs(NS.BandSetPresets[key].bands) do
      local role = band.rule and band.rule.role
      if role and role:find("^tier") then
        local has = false
        for _, id in ipairs(NS.SpellSeeds.retail[row.class].anchors[role]) do has = has or known[id] == true end
        assertTrue(has, row.name .. " " .. row.class .. ": " .. band.label)
      end
    end
  end
end)

test("spec reach: a spec with none of its own spells learned asks its class's list", function()
  if not RETAIL then return end
  local row = { spec = 1480, class = "DEMONHUNTER", known = { 185245 }, over = {},
    spells = { [185245] = { "Torment", 0, 30 } } }
  asSpec(row, nil, { yd = 10 }, function()
    assertEqual((NS.Range.Anchor("ranged") or {}).id, 185245, "Torment, until Consume is learned")
  end)
end)

-- ---------------------------------------------------------------------------
-- The same lists under the two preview modes (test-sim re-look 2027-01-01, TS-1 and TS-2)
-- ---------------------------------------------------------------------------

--- The farthest distance the running sweep draws in range on `inst`, whose set ends with OOR.
local function sweptReach(inst, oor)
  local session, last = NS.Sim.Session(), 0
  for _ = 1, 60 do
    local step = session:Steps()[session:Status().pos]
    if step and step.kind == "distance" and inst.bandIndex ~= oor then last = math.max(last, step.yd) end
    session:Step()
    if not session:IsActive() then break end
  end
  return last
end

test("spec reach: test_sim_ends_where_the_spec_does — a sweep reads each Retail spec out of range where live play does", function()
  -- red under: a sweep that read the class's list, or a class list with no spec's own (Devourer 30 not 25).
  if not RETAIL then return end
  NS.EndModes("test reset")
  for _, row in ipairs(SPECS) do
    asSpec(row, nil, { yd = 1 }, function()
      H.with(function()
        local setId = B.Create("Swept", NS.BandSetPresets.DefaultFor(row.class, row.spec))
        local _, inst = H.container("target", { bandSet = setId })
        assertTrue(NS.SetSimMode(true, "test"), "the sweep starts")
        assertEqual(sweptReach(inst, #B.Get(setId).bands), row.reach, row.name .. " " .. row.class)
        NS.EndModes("test reset")
      end)
    end)
  end
end)

test("spec reach: test_modes_follow_a_spec_change — a spec change redraws Test mode and a held sweep on the new spec's set", function()
  -- red under: a set that stays on a spec change (modules/BandSetChoice.lua's followSpec), or one spell
  -- list for the class, which leaves the held 30 yd in range for a Devourer.
  if not RETAIL then return end
  NS.EndModes("test reset")
  local bySpec, spec = {}, 577
  for _, row in ipairs(SPECS) do bySpec[row.spec] = row end
  local restore = dofile("tests/_kit/mock_paint.lua")(M)
  --- The band label the display has on screen, and the preset its set came from.
  local function shown(id)
    local label = NS.Container.Get(id).elements.text.fs:GetText()
    return B.Get(B.ForUnit(NS.CM.Get(id), "target", id)).origin .. " " .. tostring(label)
  end
  -- A Devourer's row knows Consume and Throw Glaive both, so only the spec decides what is asked.
  local ok, err = pcall(asSpec, bySpec[1480], nil, { yd = 1 }, function()
    NS.Compat.PlayerSpecID = function() return spec end
    H.with(function()
      -- A character's own store, which the assignment is kept in (H.with's db has none).
      NS.db.char, NS.db.GetCurrentProfile = {}, function() return "Default" end
      NS:OnSpellsChanged()
      local id = H.container("target", { elements = { text = { enabled = true }, number = { enabled = false } } })
      --- The event, then the frame its apply waits for and the rebuild that runs half a second after it.
      local function respec(to)
        spec = to
        NS:OnSpellsChanged()
        NS.CM.FlushPending()
        NS.Range.__rebuildNow()
      end
      assertTrue(NS.SetTestMode(true, "test"))
      assertEqual(shown(id), "demonhunter RANGE", "Test mode's 20-25 on the class's set")
      respec(1480)
      assertEqual(shown(id), "devourer CAST", "and on the spec's, with the mode still on")
      assertTrue(NS.IsTestMode(), "a spec change ends no mode")
      NS.SetTestMode(false, "test")
      respec(577)
      assertTrue(NS.SetSimMode(true, "test"))
      local session = NS.Sim.Session()
      for _ = 1, 20 do
        if session:Steps()[session:Status().pos].yd == 30 then break end
        session:Step()
      end
      assertEqual(shown(id), "demonhunter RANGE", "the sweep at 30 yd on the class's set")
      respec(1480)
      assertEqual(shown(id), "devourer OOR", "the same 30 yd is past a Devourer's reach")
      assertTrue(NS.IsSimMode(), "the sweep goes on")
      NS.EndModes("test reset")
    end)
  end)
  restore()
  if not ok then error(err, 0) end
end)
