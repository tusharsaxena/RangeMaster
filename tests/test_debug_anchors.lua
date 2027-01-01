-- tests/test_debug_anchors.lua — what the log says of where a display sits (debug-logging-§8, §10): a
-- display on its unit's own nameplate, a plate the client refuses, the drag strip's close mark, and
-- the work a fight held, once it has run.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local H = dofile("tests/anchors_env.lua")
local D = dofile("tests/debug_env.lua")

local function env(body)
  H.with(function() D.on(body) end)
end

local ON_PLATE = { anchor = { mode = "nameplate" } }

test("debug anchors: a display on its unit's plate says no plate, on it, and refused, each once", function()
  -- red under: placeOwn silent (a missing unit frame has a line, a missing nameplate had none).
  env(function()
    local id = H.container("target", ON_PLATE)
    local none = ("[Anchor] container %s: no nameplate for target; hidden until one appears"):format(id)
    assertEqual(D.last("[Anchor]"), none, D.all())
    for _ = 1, 100 do NS.Anchors.UnitChanged("target") end
    assertEqual(#D.lines("[Anchor]"), 1, "100 looks at a missing plate: " .. D.all())
    H.plate("target", true)
    NS.Anchors.UnitChanged("target")
    assertEqual(D.last("[Anchor]"), ("[Anchor] container %s: on target's nameplate"):format(id), D.all())
    M.__plates.target = nil
    M.__unitExists.target = nil
    NS.Anchors.UnitChanged("target")
    assertEqual(#D.lines("[Anchor]"), 2, "no unit has no plate to miss: " .. D.all())
    M.__unitExists.target = true
    H.plate("target", true)
    local root = NS.Container.Get(id).frame
    rawset(root, "SetPoint", function() error("refused") end)
    NS.Anchors.UnitChanged("target")
    rawset(root, "SetPoint", nil)
    assertEqual(D.last("[Anchor]"), ("[Anchor] container %s: the client refused target's nameplate; hidden"):format(id),
      D.all())
  end)
end)

test("debug anchors: a container on every plate says its first refusal alone, and nothing for plates in and out", function()
  -- red under: a line per plate, or a refusal nobody hears of.
  env(function()
    local id = H.container("nameplates", { anchor = { mode = "nameplate" } })
    NS.DebugLog:Clear()
    for i = 1, 100 do
      H.plate("nameplate" .. i % 5, true)
      H.added("nameplate" .. i % 5)
      H.removed("nameplate" .. i % 5)
    end
    assertEqual(#D.lines(), 0, D.all())
    local before = NS.Plates.Refusals(id)
    H.plate("nameplate1", true)
    H.added("nameplate1")
    local inst = NS.Container.GetPlate(id, "nameplate1")
    rawset(inst.frame, "SetPoint", function() error("refused") end)
    for _ = 1, 3 do
      NS.CM.RequestApply()
      NS.CM.FlushPending()
    end
    rawset(inst.frame, "SetPoint", nil)
    assertTrue(NS.Plates.Refusals(id) - before >= 3, "each is counted")
    assertEqual(#D.lines("the client refused a nameplate anchor"), 1, D.all())
    assertEqual(D.last("refused a nameplate"),
      ("[Anchor] container %s: the client refused a nameplate anchor (%d so far)"):format(id, before + 1))
  end)
end)

test("debug anchors: the drag strip's close mark writes the switch it made", function()
  -- red under: the close mark's SetField with chat alone to show for it.
  env(function()
    local id, inst = H.container("target")
    NS.db.profile.locked = false
    NS.Container.RefreshLock()
    D.quietly(NS.Anchors.Screen.__marks(inst).close)
    assertEqual(#D.lines(("[Containers] %s enabled = false (drag strip)"):format(id)), 1, D.all())
    NS.db.profile.locked = true
    NS.Container.RefreshLock()
  end)
end)

test("debug anchors: work a fight held says that it ran, and a fight that held nothing says nothing", function()
  -- red under: the hold's line with no line at its flush.
  env(function()
    local party = H.frame("RMTestHeldFrame")
    M.RMTestHeldFrame = party
    local ok, err = pcall(function()
      local _, inst = H.container("target",
        { anchor = { mode = "frame", frame = { provider = "custom", name = "RMTestHeldFrame" } } })
      M.InCombatLockdown = function() return true end
      NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
      M.InCombatLockdown = function() return false end
      NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
      assertEqual(#D.lines("held"), 0, "nothing was held: " .. D.all())
      M.InCombatLockdown = function() return true end
      NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
      NS.CM.RequestApply()
      NS.CM.FlushPending()
      NS.Anchors.Apply(inst, inst.container)
      M.InCombatLockdown = function() return false end
      NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
      assertEqual(#D.lines("[Containers] held apply done: 1 container(s)"), 1, D.all())
      assertEqual(#D.lines("[Anchor] held anchors done: 1 container(s)"), 1, D.all())
      NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
      assertEqual(#D.lines("done:"), 2, "said once: " .. D.all())
    end)
    M.RMTestHeldFrame = nil
    assertTrue(ok, tostring(err))
  end)
end)

test("debug anchors: with logging off no key is joined and no frame name is looked up for a line", function()
  -- red under: the missing frame's key, or a plate's, built before the check that logging is on.
  env(function()
    D.logging(false)
    local names, gates, real = 0, 0, { NS.FrameProviders.NameFor, NS.DebugChanged, NS.DebugOnce }
    NS.DebugChanged, NS.DebugOnce = function() gates = gates + 1 end, function() gates = gates + 1 end
    local resolve = NS.FrameProviders.Resolve
    NS.FrameProviders.Resolve = function() return nil end
    NS.FrameProviders.NameFor = function(...) names = names + 1 return real[1](...) end
    local ok, err = pcall(function()
      H.container("target", { anchor = { mode = "frame", frame = { provider = "custom", name = "RMTestNoFrame" } } })
      H.container("target", ON_PLATE)
    end)
    NS.FrameProviders.NameFor, NS.DebugChanged, NS.DebugOnce = real[1], real[2], real[3]
    NS.FrameProviders.Resolve = resolve
    D.logging(true)
    assertTrue(ok, tostring(err))
    assertEqual(names, 0, "a name looked up for a line nobody reads")
    assertEqual(gates, 0, "a gate entered")
  end)
end)
