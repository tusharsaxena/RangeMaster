-- tests/test_debug_acts.lua — one act, one line (debug-logging-§8, §10): each edit of a band set the
-- player makes, done or refused, and the bulk acts (a preset, its undo, Reset position), which say
-- what they came to once instead of a line for each display.

local T = _G.RM_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local H = dofile("tests/anchors_env.lua")
local D = dofile("tests/debug_env.lua")

--- What `fn` writes, logging on: every line it added, joined.
local function said(fn)
  local before = #NS.DebugLog.buffer
  fn()
  local out, all = {}, D.lines()
  for i = before + 1, #all do out[#out + 1] = all[i] end
  return table.concat(out, "; ")
end

local function withSet(body)
  H.with(function()
    D.on(function(advance)
      local id = NS.BandSets.Create("Yours", { { from = 0, to = 5, label = "MELEE" }, { from = 5, to = 30, label = "RANGE" },
        { from = 30, label = "OOR" } })
      body(id, advance)
    end)
  end)
end

test("debug acts: every band set writer says one line, done or refused", function()
  -- red under: any writer without its line, or a refusal that returns without a word.
  withSet(function(id)
    local B, me = NS.BandSets, ("[BandSets] set %s 'Yours': "):format(id)
    local cases = {
      { function() B.SetBand(id, 1, "to", 6) end, me .. "band 1 to = 6" },
      { function() B.SetBand(id, 1, "to", 400) end, me .. "band 1 to = 400 refused" },
      { function() B.SetBand(id, 2, "label", "NEAR") end, me .. "band 2 label = NEAR" },
      { function() B.SetBandRule(id, 1, { type = "gap" }) end, me .. "band 1 rule = gap" },
      { function() B.SetBandRule(id, 2, { type = "spell", role = "ranged", spells = { 3044, 14281 } }) end,
        me .. "band 2 rule = spell ranged (3044, 14281)" },
      { function() B.SetBandRule(id, 1, nil) end, me .. "band 1 rule = yards" },
      { function() B.SetBandRule(id, 1, { type = "magic" }) end, me .. "band 1 rule = magic refused" },
      { function() B.SetBandSound(id, 3, "Alarm") end, me .. "band 3 sound = Alarm" },
      { function() B.SetBandSound(id, 3, nil) end, me .. "band 3 sound = none" },
      { function() B.SetBandSound(99, 1, "Alarm") end, "[BandSets] set 99: no such set" },
      { function() B.AddBand(id) end, me .. "band 3 added" },
      { function() B.AddBand(99) end, "[BandSets] add a band to 99 refused: no such set" },
      { function() B.RemoveBand(id, 1) end, me .. "band 1 removed" },
      { function() B.RemoveBand(id, 9) end, ("[BandSets] set %s: remove band 9 refused: no such band"):format(id) },
      { function() B.Duplicate(id) end, ("[BandSets] duplicated %s -> %s"):format(id, id + 1) },
      { function() B.Duplicate(99) end, "[BandSets] duplicate 99 refused: no such set" },
    }
    for _, c in ipairs(cases) do assertEqual(said(c[1]), c[2]) end
  end)
end)

test("debug acts: deleting a set names how many displays moved, and the last set is refused", function()
  -- red under: BandSets.Delete silent, or the moved count lost.
  withSet(function(id)
    H.container("target", { bandSet = id })
    local first = NS.BandSets.List()[1]
    assertEqual(said(function() NS.BandSets.Delete(id) end),
      ("[BandSets] deleted %s 'Yours': 1 container(s) moved to set %s"):format(id, first))
    assertEqual(said(function() assertFalse(NS.BandSets.Delete(first)) end),
      ("[BandSets] delete %s refused: the last set"):format(first))
    assertEqual(said(function() NS.BandSets.Delete(77) end), "[BandSets] delete 77 refused: no such set")
  end)
end)

test("debug acts: a color dragged through its picker is one line, the color it ended on", function()
  -- red under: a line per live commit (the picker writes while it is dragged).
  withSet(function(id, advance)
    for i = 1, 50 do
      NS.BandSets.SetBand(id, 1, "frameColor", { r = i / 50, g = 0, b = 0, a = 1 })
      advance(0.05)
    end
    assertEqual(#D.lines("frameColor"), 0, D.all())
    advance(1)
    assertEqual(D.last("frameColor"), ("[BandSets] set %s 'Yours': band 1 frameColor = #FF0000"):format(id))
    assertEqual(#D.lines("frameColor"), 1, D.all())
  end)
end)

test("debug acts: a preset, its undo, the first preview and a kept one are one line each", function()
  -- red under: a line per display from the registry's writers during a bulk act.
  withSet(function()
    local P = NS.Presets
    P.Apply("simple")
    local n = #NS.CM.List()
    assertEqual(said(function() P.Apply("expert") end),
      ("[Presets] applied expert: %d container(s) replaced by %d"):format(n, #NS.CM.List()))
    assertEqual(said(function() P.Undo() end), "[Presets] undo: the displays before it are back")
    assertEqual(#NS.CM.List(), n, "and they are")
    assertEqual(said(function() P.BeginPreview("text") end), "[Presets] previewing text: 4 container(s)")
    assertEqual(said(function() P.BeginPreview("numbers") end), "[Presets] previewing numbers: 4 container(s)")
    assertEqual(said(function() P.EndPreview(false) end), "[Presets] preview of numbers ended: restored")
  end)
end)

test("debug acts: a display made, moved or deleted by hand keeps its line, Reset position has one", function()
  -- red under: the quiet argument reaching the acts of one display.
  withSet(function()
    local id
    assertTrue(said(function() id = NS.CM.Create("target", { name = "Hand" }) end):find("[Containers] created", 1, true) ~= nil)
    assertTrue(said(function() NS.CM.SetPosition(id, "CENTER", "CENTER", 5, 6) end):find("[Containers] moved", 1, true) ~= nil)
    NS.CM.Create("focus")
    local n = #NS.CM.List()
    assertEqual(said(NS.ResetPositions), ("[Position] reset %d display position(s)"):format(n))
    assertEqual(said(function() NS.CM.Delete(id) end), ("[Containers] deleted %s"):format(id))
  end)
end)

test("debug acts: a deleted profile is one line", function()
  -- red under: NS.OnProfileDeleted silent.
  D.on(function()
    assertEqual(said(function() NS.OnProfileDeleted("Alt") end), "[Profile] deleted Alt")
  end)
end)
