-- tests/test_debug_displays.lua — what the log says of a display (modules/Trace.lua, debug-logging-§8,
-- §9): the band it shows and why, and when it hides or shows and by which rule. On change, at most once
-- a second per display and kind, and nothing at all with logging off.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local H = dofile("tests/anchors_env.lua")
local D = dofile("tests/debug_env.lua")
local installPaint = dofile("tests/_kit/mock_paint.lua")

--- A container on the target over a set of `bands`, logging on; `body(inst, LRC, advance, setId, id)`.
local function withDisplay(opts, body)
  local restore = installPaint(M)
  local ok, err = pcall(H.with, function()
    D.on(function(advance, queue)
      local setId = NS.BandSets.Create("Steps", opts.bands or {
        { from = 0, to = 10, label = "NEAR" }, { from = 10, to = 30, label = "RANGE" }, { from = 30, label = "OOR" },
      })
      opts.container = opts.container or {}
      opts.container.bandSet, opts.container.name = setId, "Watch"
      local id, inst = H.container("target", opts.container)
      local LRC = M.LibStub("LibRangeCheck-3.0", true)
      body(inst, LRC, advance, setId, id, queue)
    end)
  end)
  restore()
  M.InCombatLockdown = function() return false end
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
  if not ok then error(err, 0) end
end

--- One read of the target answering `lo`, `hi`, then the message or the steady poll it causes.
local function read(LRC, lo, hi)
  LRC.GetRange = function() return lo, hi end
  NS.Ticker.Refresh("target")
end

test("debug: a display's band is one line per change of band, and none for a move inside it", function()
  -- red under: no NS.Trace.Band call in Instance:Render (the log said nothing of any band).
  withDisplay({}, function(inst, LRC, advance, setId)
    assertEqual(D.last("[Range]"),
      ("[Range] %s 'Watch': RANGE at 20-25 yd (set %s, by its yards)"):format(inst.id, setId), D.all())
    advance(2)
    read(LRC, 15, 20)
    assertEqual(#D.lines("[Range]"), 1, "the same band, another bracket: " .. D.all())
    read(LRC, 40, nil)
    assertEqual(D.last("[Range]"),
      ("[Range] %s 'Watch': OOR at 40+ yd (set %s, by its yards)"):format(inst.id, setId), D.all())
  end)
end)

test("debug: a band with no range says why: a raise, no answer, a secret", function()
  -- red under: NS.Range.Why not kept by the read, or a secret passed to the line.
  withDisplay({}, function(_, LRC, advance)
    advance(2)
    LRC.GetRange = function() error("boom") end
    NS.Ticker.Refresh("target")
    assertTrue(D.last("[Range]"):find("unknown, the range library raised an error", 1, true) ~= nil, D.all())
    advance(2)
    local forever = NS.Compat.IsForever
    NS.Compat.IsForever = function() return false end   -- WoW Forever walks its own ladder next
    read(LRC, nil, nil)
    NS.Compat.IsForever = forever
    assertTrue(D.last("[Range]"):find("unknown, the client gave no range", 1, true) ~= nil, D.all())
    advance(2)
    local realSecret, secret = NS.Compat.IsSecret, {}
    NS.Compat.IsSecret = function(v) return v == secret or realSecret(v) end
    local ok, err = pcall(read, LRC, secret, secret)
    NS.Compat.IsSecret = realSecret
    assertTrue(ok, tostring(err))
    assertTrue(D.last("[Range]"):find("unknown, the client gave no range (secret)", 1, true) ~= nil, D.all())
  end)
end)

test("debug: a spell band names the spell that answered, and beyond the one that refused", function()
  -- red under: NS.BandSets.Explain answering the yards for a band its rule gave.
  local answer = true
  local C, real = NS.Compat, {}
  local stub = {
    AnchorInRange = function() return answer end, CurrentSpellID = function(id) return id end,
    IsSpellUsable = function() return true end, IsSpellKnown = function() return true end,
  }
  for name, fn in pairs(stub) do real[name], C[name] = C[name], fn end
  local ok, err = pcall(withDisplay, { bands = {
    { from = 0, to = 30, label = "RANGE", rule = { type = "spell", role = "ranged", spells = { 4242 } } },
    { from = 30, label = "OOR", rule = { type = "beyond" } },
  } }, function(inst, LRC, advance, setId)
    assertEqual(D.last("[Range]"), ("[Range] %s 'Watch': RANGE at 20-25 yd (set %s, 'ranged' spell 4242 in range)")
      :format(inst.id, setId), D.all())
    advance(2)
    answer = false
    read(LRC, 20, 25)
    assertEqual(D.last("[Range]"), ("[Range] %s 'Watch': OOR at 20-25 yd (set %s, 'ranged' spell 4242 out of range)")
      :format(inst.id, setId), D.all())
  end)
  for name, fn in pairs(real) do C[name] = fn end
  assertTrue(ok, tostring(err))
end)

test("debug: 100 steady reads write nothing, and a flap writes one line and then the last band", function()
  -- red under: Trace.Band writing on every render, or dropping the change held inside the second.
  withDisplay({}, function(_, LRC, advance)
    advance(2)
    NS.DebugLog:Clear()
    read(LRC, 20, 25)
    local before = #D.lines()
    for _ = 1, 100 do
      advance(0.05)
      read(LRC, 20, 25)
    end
    assertEqual(#D.lines() - before, 0, "standing still: " .. D.all())
    NS.DebugLog:Clear()
    advance(2)
    for i = 1, 99 do
      advance(0.005)
      read(LRC, i % 2 == 1 and 40 or 20, i % 2 == 0 and 25 or nil)
    end
    assertEqual(#D.lines("[Range]"), 1, "inside one second: " .. D.all())
    advance(1)
    local got = D.lines("[Range]")
    assertTrue(#got <= 2, "one more at most: " .. D.all())
    assertTrue(got[#got]:find("OOR", 1, true) ~= nil, "and it is the band the display ended on: " .. D.all())
  end)
end)

test("debug: a display hides and shows with the rule that did it, once per change", function()
  -- red under: Evaluate's third answer dropped, or no NS.Trace.Shown in present().
  withDisplay({ container = { visibility = { combat = "any", reaction = "any", hideNoUnit = true } } },
    function(inst, LRC, advance, _, id)
      local function step(why, fn)
        advance(2)
        fn()
        local want = why and ("[Visibility] %s 'Watch' hidden: %s"):format(inst.id, why)
          or ("[Visibility] %s 'Watch' shown"):format(inst.id)
        assertEqual(D.last("[Visibility]"), want, D.all())
      end
      local vis = NS.CM.Get(id).visibility
      local function again() NS.Container.RefreshVisibility() end
      assertEqual(#D.lines("[Visibility]"), 0, "a display shown from the start is no news: " .. D.all())
      step("only in combat", function() vis.combat = "in" again() end)
      step(nil, function() vis.combat = "any" again() end)
      step("not hostile", function() vis.reaction = "hostile" again() end)
      step(nil, function() vis.reaction = "any" again() end)
      step("not friendly", function() vis.reaction = "friendly" M.__hostile.target = true
        M.UnitIsFriend = function() return false end again() end)
      step(nil, function() vis.reaction = "any" again() end)
      step("no unit", function() M.__unitExists.target = nil read(LRC, 20, 25) end)
      step(nil, function() M.__unitExists.target = true read(LRC, 20, 25) end)
      step("General visibility 'never'", function() NS.db.profile.visibility = "never" again() end)
      step(nil, function() NS.db.profile.visibility = "always" again() end)
      step("its frame or nameplate is missing", function() inst:SetAnchorHidden(true) end)
      local n = #D.lines("[Visibility]")
      for _ = 1, 100 do advance(0.05) again() read(LRC, 20, 25) end
      assertEqual(#D.lines("[Visibility]"), n, "100 passes hidden: " .. D.all())
    end)
end)

test("debug: no line for a plate's display, a preview or the unlocked placeholder", function()
  -- red under: traced() without its plateToken and preview tests.
  withDisplay({}, function(inst, LRC, advance, setId)
    local pid = NS.CM.Create("nameplates", { bandSet = setId, name = "Plates", anchor = { mode = "nameplate" } })
    NS.CM.FlushPending()
    H.plate("nameplate1", true)
    H.added("nameplate1")
    assertTrue(NS.Container.GetPlate(pid, "nameplate1") ~= nil, "the plate has its display")
    assertEqual(#D.lines("[Range] " .. pid) + #D.lines("[Visibility] " .. pid), 0, D.all())
    advance(2)
    NS.DebugLog:Clear()
    D.quietly(NS.SetTestMode, true, "suite")
    advance(2)
    read(LRC, 40, nil)
    assertEqual(#D.lines("[Range]"), 0, "a preview's range is not real: " .. D.all())
    D.quietly(NS.SetTestMode, false, "suite")
    advance(2)
    M.__unitExists.target = nil
    read(LRC, 20, 25)
    advance(2)
    NS.DebugLog:Clear()
    NS.db.profile.locked = false
    NS.Container.RefreshLock()
    assertTrue(inst.stand, "the placeholder stands in")
    assertEqual(#D.lines("[Range]"), 0, D.all())
    assertEqual(#D.lines("[Visibility]"), 0, "the unlock shows every display: " .. D.all())
    NS.db.profile.locked = true
    NS.Container.RefreshLock()
  end)
end)

test("debug: turning logging on, and Clear, say each display's band again", function()
  -- red under: the descriptor's setEnabled or onClear without NS.Trace.Rearm.
  withDisplay({}, function(_, LRC, advance)
    advance(2)
    NS.DebugLog:Clear()
    read(LRC, 20, 25)
    assertEqual(#D.lines("[Range]"), 1, "after Clear: " .. D.all())
    D.logging(false)
    D.logging(true)
    read(LRC, 20, 25)
    assertEqual(#D.lines("[Range]"), 2, "and after off and on: " .. D.all())
  end)
end)

test("debug: with logging off the trace is never entered, and no timer outlives a stand-down", function()
  -- red under: an ungated NS.Trace call in the renderer, or no Trace.StandDown in the latch's steps.
  withDisplay({}, function(_, LRC, advance, _, _, queue)
    advance(2)
    read(LRC, 40, nil)
    read(LRC, 20, 25)
    local live = 0
    for _, t in ipairs(queue) do if not t.dead then live = live + 1 end end
    assertTrue(live > 0, "a change is held")
    NS.Trace.StandDown()
    for _, t in ipairs(queue) do assertTrue(t.dead == true, "a timer survived the stand-down") end
    D.logging(false)
    local calls, real = 0, {}
    for _, name in ipairs({ "Band", "Shown", "Steady" }) do
      real[name] = NS.Trace[name]
      NS.Trace[name] = function() calls = calls + 1 end
    end
    read(LRC, 40, nil)
    NS.Container.RefreshVisibility()
    for name, fn in pairs(real) do NS.Trace[name] = fn end
    assertEqual(calls, 0, "entered with logging off")
    D.logging(true)
  end)
  assertNil(NS.Trace.Forget(nil))
end)
