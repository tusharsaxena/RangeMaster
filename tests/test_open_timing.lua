-- tests/test_open_timing.lua — the debug console's open timers on this addon's own windows and
-- settings pages (performance-§13, *Measured in game*; LibKa0s DebugLogTiming 1; PL-R-RangeMaster of
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, 01_AUDIT.md §5 RangeMaster item 1).
--
-- Each open and transition writes one [TIMING] line through the gated sink and is counted whether
-- logging is on or not, so these cases read the console's kept counts (D:Timings()) rather than its
-- buffer. What the line says is the library's (its own suite); what is OURS is which surfaces are
-- bracketed, the labels the owner reads, the kind each is judged as (first draw an open, later a
-- transition), the diagnostics section and the long-frame watch.

local T = _G.RM_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local E = dofile("tests/settings_env.lua")

--- How many times `label` was timed this session (0 before its first).
local function count(label)
  for _, k in ipairs(NS.DebugLog:Timings()) do
    if k.label == label then return k.count end
  end
  return 0
end

--- Run `body`, answering how many timers each label gained.
local function delta(labels, body)
  local before = {}
  for _, l in ipairs(labels) do before[l] = count(l) end
  body()
  local out = {}
  for _, l in ipairs(labels) do out[l] = count(l) - before[l] end
  return out
end

test("open timing: the preset picker's open, a pick and its close are each timed", function()
  E.with(function()
    local d = delta({ "Preset picker", "Preset pick", "Preset picker close" }, function()
      E.capture(function()
        NS.ShowPresetPicker()
        NS.PresetPicker.__controls.pick("text")
        NS.PresetPicker.__controls.dismiss()
      end)
    end)
    -- The open previews Simple on an empty profile, which is a pick of its own.
    assertEqual(d["Preset picker"], 1, "the open is timed once")
    assertEqual(d["Preset pick"], 2, "the open's Simple preview and the Text pick")
    assertEqual(d["Preset picker close"], 1, "Not now is timed")
    E.capture(function() NS.HidePresetPicker() end)
    NS.SetTestMode(false, "suite")
  end)
end)

test("open timing: the band set dialog's open is timed", function()
  E.with(function()
    local d = delta({ "Band set dialog" }, function()
      NS.ShowNewBandSetDialog({})
      NS.HideBandSetDialog()
    end)
    assertEqual(d["Band set dialog"], 1)
  end)
end)

test("open timing: the Containers and Band sets pages time every draw", function()
  E.with(function()
    NS.SelectContainer(NS.CM.Create("target"))
    local d = delta({ "Containers page", "Band sets page" }, function()
      local c = E.page("containers", "Containers")
      NS.__renderContainersPage(c)
      local b = E.page("bandsets", "Band sets")
      NS.__renderBandSetsPage(b)
    end)
    assertTrue(d["Containers page"] >= 2, "a draw and a redraw (" .. d["Containers page"] .. ")")
    assertTrue(d["Band sets page"] >= 2, "a draw and a redraw (" .. d["Band sets page"] .. ")")
  end)
end)

test("open timing: the first draw is judged as an open, every later one as a transition", function()
  local kinds = {}
  local real = NS.DebugLog.OpenTimer
  NS.DebugLog.OpenTimer = function(self, label, kind)
    kinds[#kinds + 1] = kind
    return real(self, label, kind)
  end
  local ok, err = pcall(function()
    NS.OpenTimer("Suite probe"):Done()
    NS.OpenTimer("Suite probe"):Done()
    NS.OpenTimer("Suite probe", "transition"):Done()
  end)
  NS.DebugLog.OpenTimer = real
  if not ok then error(err, 0) end
  assertEqual(kinds[1], "open")
  assertEqual(kinds[2], "transition")
  assertEqual(kinds[3], "transition")
end)

test("open timing: diagnostics carry a timing section, and the long-frame watch is armed", function()
  local names = {}
  for _, s in ipairs(NS.Diagnostics.Sections()) do names[s[1]] = true end
  assertTrue(names.timing, "the timing section is listed")
  local r = NS.DebugLog:BuildDiagnostics()
  local found = false
  for _, l in ipairs(r.lines) do
    if l[1] == "TIMING" or tostring(l[2]):find("Preset picker", 1, true) or tostring(l[2]):find("timed opens", 1, true) then
      found = true
    end
  end
  assertTrue(found, "the report prints the kept timings")
  -- The watch is wanted from setup; its frame is made the first time logging is on with it wanted.
  local watcher, scripted
  E.capture(function()
    NS.DebugLog:SetEnabled(true)
    watcher = NS.DebugLog:__longFrameWatcher()
    scripted = watcher ~= nil and watcher:GetScript("OnUpdate") ~= nil
    NS.DebugLog:SetEnabled(false)
  end)
  assertTrue(watcher ~= nil and scripted, "D:WatchLongFrames(true) at setup: the watch runs while logging is on")
  assertTrue(watcher:GetScript("OnUpdate") == nil, "and stops when it is off")
end)
