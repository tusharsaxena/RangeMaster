-- tests/perf.lua — the offline perf scenario runner (performance-§9). OUTSIDE the green gate: it is
-- run by tests/_kit/run-automated-tests.sh's `perf` suite and recorded, never used to fail a commit.
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- It asserts only DETERMINISTIC quantities (allocations and call counts, never wall-clock time) and
-- ships the zero-overhead scenario: a dormant perf bracket must cost nothing measurable, which is the
-- evidence that instrumentation is free while capture is off. The bracketed paths are the combat
-- edge (core/RangeMaster.lua's OnCombatChanged, bucket `combatEdge`), the range read on a memo miss
-- (modules/Range.lua, `range.get`), the range ticker's tick (modules/Ticker.lua, `ticker.tick`),
-- the last measured at the design spec's load: ten containers over four units plus twenty plates,
-- the renderer's fan-out over those ten containers and over a nameplates container's twenty
-- per-plate instances (modules/Container.lua, `container.render`), the same twenty plates on a rule
-- band set whose bands the anchors' spell answers decide (modules/BandSets.lua's Resolve through
-- modules/Range.lua's memo), and the cursor follow's one
-- OnUpdate over three cursor containers (modules/Anchors_Cursor.lua, `cursor.follow`).
--
-- Its scenarios are not counted in docs/test-cases.md or the README's [tests] badge.
--
-- The frame-budget section at the bottom (performance-§13) is the one place wall clock is judged: each
-- check's largest iteration against the owner's budget times the kit's machine factor, beside the
-- deterministic ceilings it holds strictly (docs/performance.md -> Frame budgets).

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

Loader.addonName = "RangeMaster"

local opts = { out = nil, label = "offline" }
do
  local i = 1
  while arg and arg[i] do
    local a = arg[i]
    if a == "--out" then opts.out = arg[i + 1]; i = i + 2
    elseif a == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
    else
      io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
      io.stderr:write("usage: lua tests/perf.lua [--out <path>] [--label <text>]\n")
      os.exit(2)
    end
  end
end

-- The same load the suite uses: the library from its XML, the addon from its TOC.
local mocks = buildMocks()
local NS = {}

-- Frames created, for the frame-budget checks at the bottom: CreateFrame wrapped before the files
-- load, so a file that captures it at load time captures the counting one. The wrapper allocates
-- nothing per call.
local framesMade = 0
do
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
end
Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
-- LibRangeCheck-3.0, by its own TOC line as tests/run.lua loads it, so modules/Range.lua captures
-- the real library at load.
Loader.loadAll({ "libs/LibRangeCheck-3.0/LibRangeCheck-3.0.lua" }, NS, mocks)
Loader.loadAll(Loader.tocFiles("RangeMaster.toc"), NS, mocks)
NS:InitDB()
-- InitDB's load pass seeds a brand-new profile with the Simple preset (core/Database.lua's
-- SeedStarters, RM-SEED-01). The scenarios below count watches, ticks and range calls from an empty
-- registry, as tests/run.lua's suites do, so the seeded containers go before the first one.
NS.CM.Clear()
NS.CM.FlushPending()
NS.Container.__reset()

local results, failures = {}, {}

local function assert_(cond, msg)
  if not cond then failures[#failures + 1] = msg end
  return cond
end

local function measure(name, iterations, fn)
  collectgarbage("collect")
  collectgarbage("collect")
  local kbBefore = collectgarbage("count")
  local t0 = os.clock()
  for i = 1, iterations do fn(i) end
  local elapsed = os.clock() - t0
  local kbAfter = collectgarbage("count")
  local r = {
    name         = name,
    iterations   = iterations,
    totalMs      = elapsed * 1000,
    msPerIter    = (elapsed * 1000) / iterations,
    bytesPerIter = ((kbAfter - kbBefore) * 1024) / iterations,
  }
  results[#results + 1] = r
  return r
end

local BURST = 1000

-- The combat-leave edge: no mode to end, so the pass is the bracket and one gated debug call.
local combatEdge = measure("combatEdge", BURST, function()
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
end)
assert_(combatEdge.bytesPerIter < 64,
  ("combatEdge allocates %.1f bytes/edge; an edge with nothing to end must be near-free")
    :format(combatEdge.bytesPerIter))

-- The settings read every surface makes: the schema runtime's walk, with the split cached.
local settingsRead = measure("settingsRead", BURST * 10, function()
  NS.GetSetting("visibility")
end)
assert_(settingsRead.bytesPerIter < 16,
  ("settingsRead allocates %.1f bytes/read; the read path must not allocate")
    :format(settingsRead.bytesPerIter))

-- The range engine. LibRangeCheck's own GetRange is the library's cost and is measured upstream;
-- here it answers a fixed bracket, so what is measured is ours: the guards, the memo and the
-- RANGE_UPDATED change test. Ten containers over target, focus, pet and mouseover, and twenty
-- enemy plates (design spec 6).
local LRC = mocks.LibStub("LibRangeCheck-3.0", true)
local farther = false
LRC.GetRange = function() if farther then return 30, 35 end return 20, 25 end
local WATCHES = { target = 4, focus = 2, pet = 2, mouseover = 2 }
for unit, n in pairs(WATCHES) do
  mocks.__unitExists[unit] = true
  for _ = 1, n do NS.Ticker.Watch(unit) end
end
for i = 1, 20 do
  mocks.__unitExists["nameplate" .. i] = true
  NS.Ticker.Watch("nameplate" .. i)
end
local tickFn = NS.Ticker.__handle().fn

-- A memo miss: a new tick, one read. Reuses the token's memo entry, so it must not allocate.
local rangeGet = measure("range.get", BURST * 10, function()
  NS.Range.BeginTick()
  NS.Range.Get("target")
end)
assert_(rangeGet.bytesPerIter < 16,
  ("range.get allocates %.1f bytes/read; a memo miss must reuse the token's entry")
    :format(rangeGet.bytesPerIter))

-- A memo hit: the second container on a unit inside one tick.
local rangeHit = measure("range.get.hit", BURST * 10, function()
  NS.Range.Get("target")
end)
assert_(rangeHit.bytesPerIter < 1,
  ("a memo hit allocates %.1f bytes/read; it must be a table read"):format(rangeHit.bytesPerIter))

-- The steady state: 24 units, nothing moved, so nothing is sent.
local tickQuiet = measure("ticker.tick", BURST, function() tickFn() end)
assert_(tickQuiet.bytesPerIter < 64,
  ("ticker.tick allocates %.1f bytes/tick with nothing moving; a quiet tick must be near-free")
    :format(tickQuiet.bytesPerIter))

-- Every unit moving every tick: 24 RANGE_UPDATED sends per tick (orientation only, not asserted:
-- the send is AceEvent's).
measure("ticker.tick.moving", BURST, function(i)
  farther = i % 2 == 0
  tickFn()
end)

for unit, n in pairs(WATCHES) do for _ = 1, n do NS.Ticker.Unwatch(unit) end end
for i = 1, 20 do NS.Ticker.Unwatch("nameplate" .. i) end
assert_(not NS.Ticker.IsRunning(), "the ticker did not stop when the last watch went")

-- The renderer (modules/Container.lua): the same ten containers, drawn. A quiet tick sends nothing,
-- so it renders nothing; a moving one re-renders every instance (bucket container.render), each
-- setting its text once and recoloring only on a band change. (20, 25) and (30, 35) are two bands
-- of the default set, so every moving tick is the worst case: a new band on every instance.
local ids = {}
for unit, n in pairs(WATCHES) do
  for _ = 1, n do ids[#ids + 1] = NS.CM.Create(unit) end
end
NS.CM.FlushPending()
farther = false
tickFn = NS.Ticker.__handle().fn
local renderQuiet = measure("render.quiet", BURST, function() tickFn() end)
assert_(renderQuiet.bytesPerIter < 64,
  ("a quiet tick with ten containers allocates %.1f bytes; nothing moved, so nothing may be drawn")
    :format(renderQuiet.bytesPerIter))
measure("container.render", BURST, function(i)
  farther = i % 2 == 0
  tickFn()
end)

-- The dormant-bracket scenario (performance-§2, §9): with capture off, the hot paths are compared
-- against NO instrumentation at all, by call count. A moving tick over the ten containers runs the
-- ticker.tick, range.get and container.render brackets, and the combat edge runs combatEdge; with
-- Perf.on false not one of them may read the clock or reach Perf.Note. The armed pass is the control:
-- the same work with Perf.on true must count calls, or the counters measure nothing.
-- red under: a bracket that reads debugprofilestop before testing Perf.on.
local function countBracketCalls(on, iterations)
  local realClock, realNote, n = mocks.debugprofilestop, NS.Perf.Note, 0
  mocks.debugprofilestop = function(...) n = n + 1; return realClock(...) end
  NS.Perf.Note = function(...) n = n + 1; if on then return realNote(...) end end
  NS.Perf.on = on
  local ok, err = pcall(function()
    for i = 1, iterations do
      farther = i % 2 == 0
      tickFn()
      NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    end
  end)
  NS.Perf.on = false
  mocks.debugprofilestop, NS.Perf.Note = realClock, realNote
  if not ok then error(err, 0) end
  return n
end
local dormantCalls = countBracketCalls(false, BURST)
assert_(dormantCalls == 0,
  ("with capture off the hot paths made %d clock reads or Perf.Note calls; a dormant bracket must make none")
    :format(dormantCalls))
assert_(countBracketCalls(true, 10) > 0,
  "the armed control counted no bracket calls; the dormant count above proves nothing")
for _, id in ipairs(ids) do NS.CM.Delete(id) end
NS.CM.FlushPending()
assert_(not NS.Ticker.IsRunning(), "the ticker did not stop when the last container went")

-- The nameplates unit (modules/Anchors_Nameplate.lua): one `nameplates` container over the twenty
-- enemy plates is twenty per-plate instances, each on its own token, read once per tick like any
-- unit. A quiet tick draws nothing; a moving one re-renders all twenty (bucket container.render).
for i = 1, 20 do
  local token = "nameplate" .. i
  local plate = mocks.CreateFrame("Frame")
  rawset(plate, "IsForbidden", function() return false end)
  mocks.__plates[token] = plate
  NS.Plates.Added(token)
end
local realAttack = mocks.UnitCanAttack
mocks.UnitCanAttack = function() return true end
local platesId = NS.CM.Create("nameplates")
NS.CM.FlushPending()
local _, plateCount = NS.Container.__plateCounts()
assert_(plateCount == 20, ("a nameplates container over 20 hostile plates holds %d instances"):format(plateCount))
farther = false
tickFn = NS.Ticker.__handle().fn
-- The mock ticker re-queues its handle on every fire; emptied in place first, so the queue's own
-- growth (a harness cost, not the addon's) does not land inside the measured window.
for i = #mocks.__timers, 1, -1 do mocks.__timers[i] = nil end
local platesQuiet = measure("render.plates.quiet", BURST, function() tickFn() end)
assert_(platesQuiet.bytesPerIter < 64,
  ("a quiet tick over 20 plate instances allocates %.1f bytes; nothing moved, so nothing may be drawn")
    :format(platesQuiet.bytesPerIter))
measure("render.plates", BURST, function(i)
  farther = i % 2 == 0
  tickFn()
end)
NS.CM.Delete(platesId)
NS.CM.FlushPending()

-- The same twenty plates on a rule band set (dynamic-bands plan D7): the Forever hunter shape
-- (MELEE melee, DEAD gap, AUTO ranged, OOR beyond) on a hunter whose anchors are known, so every
-- instance's band is decided by the anchors' C_Spell.IsSpellInRange answers through the Range memo.
-- A quiet tick re-resolves each shown instance's band (the steady read), asking each anchor once per
-- plate per tick; a moving one flips Auto Shot with the bracket, so every plate swaps AUTO for OOR.
do
  local client, savedClass = NS.Compat.ClientKey(), mocks.__context.classToken
  local seeds = NS.SpellSeeds[client]
  local realSeed = seeds.HUNTER
  local book, spell = mocks.C_SpellBook, mocks.C_Spell
  local real = { book.IsSpellKnown, spell.IsSpellUsable, spell.GetSpellInfo, spell.IsSpellInRange }
  local INFO = {
    [2973] = { name = "Raptor Strike", iconID = 1, castTime = 0, spellID = 2973, minRange = 0, maxRange = 5 },
    [75]   = { name = "Auto Shot", iconID = 1, castTime = 0, spellID = 75, minRange = 8, maxRange = 41 },
  }
  INFO["Raptor Strike"], INFO["Auto Shot"] = INFO[2973], INFO[75]
  local asked = 0
  mocks.__context.classToken = "HUNTER"
  seeds.HUNTER = { chips = {}, ladder = {}, anchors = { melee = { 2973 }, ranged = { 75 } } }
  book.IsSpellKnown = function(id) return INFO[id] ~= nil end
  spell.IsSpellUsable = function() return true, false end
  spell.GetSpellInfo = function(id) return INFO[id] end
  spell.IsSpellInRange = function(id)
    asked = asked + 1
    if id == 75 then return not farther end
    return false
  end
  NS.Range.__rebuildNow()
  local ruleSet = NS.BandSets.Create("Perf rules", {
    { from = 0, to = 5, label = "MELEE", rule = { type = "spell", role = "melee" } },
    { from = 5, to = 8, label = "DEAD", rule = { type = "gap" } },
    { from = 8, to = 35, label = "AUTO", rule = { type = "spell", role = "ranged" } },
    { from = 35, label = "OOR", rule = { type = "beyond" } },
  })
  local rulesId = NS.CM.Create("nameplates", { bandSet = ruleSet })
  NS.CM.FlushPending()
  _, plateCount = NS.Container.__plateCounts()
  assert_(plateCount == 20, ("a rule-band nameplates container holds %d instances"):format(plateCount))
  farther = false
  tickFn = NS.Ticker.__handle().fn
  for i = #mocks.__timers, 1, -1 do mocks.__timers[i] = nil end
  asked = 0
  tickFn()
  assert_(asked > 0, "a tick over rule bands asked no anchor; the scenario measures the yard path")
  assert_(asked <= 20 * 2, ("a tick over 20 rule-band plates made %d range calls; the memo allows one per anchor per plate")
    :format(asked))
  local rulesQuiet = measure("render.plates.rules.quiet", BURST, function() tickFn() end)
  assert_(rulesQuiet.bytesPerIter < 64,
    ("a quiet tick over 20 rule-band plates allocates %.1f bytes; the rule path must not allocate")
      :format(rulesQuiet.bytesPerIter))
  measure("render.plates.rules", BURST, function(i)
    farther = i % 2 == 0
    tickFn()
  end)
  NS.CM.Delete(rulesId)
  NS.CM.FlushPending()
  NS.BandSets.Delete(ruleSet)
  seeds.HUNTER = realSeed
  book.IsSpellKnown, spell.IsSpellUsable, spell.GetSpellInfo, spell.IsSpellInRange = real[1], real[2], real[3], real[4]
  mocks.__context.classToken = savedClass
  NS.Range.__rebuildNow()
  farther = false
end
for i = 1, 20 do
  NS.Plates.Removed("nameplate" .. i)
  mocks.__plates["nameplate" .. i] = nil
end
mocks.UnitCanAttack = realAttack
_, plateCount = NS.Container.__plateCounts()
assert_(plateCount == 0, "the plate instances outlived their container")

-- The cursor follow (modules/Anchors_Cursor.lua, bucket cursor.follow): three cursor containers,
-- one shared OnUpdate. A frame places each shown container once; it must not allocate.
local cursorIds = {}
for i = 1, 3 do cursorIds[i] = NS.CM.Create("target", { anchor = { mode = "cursor" } }) end
NS.CM.FlushPending()
local driver = NS.Anchors.Cursor.__driver()
local followFn = driver and driver:GetScript("OnUpdate")
-- The kit's frame stub answers a method it does not define with a fresh closure on each access,
-- which is the harness allocating, not the addon: the three placement calls are defined plainly.
local function noop() end
for _, id in ipairs(cursorIds) do
  local f = NS.Container.Get(id).frame
  rawset(f, "ClearAllPoints", noop)
  rawset(f, "SetPoint", noop)
end
rawset(mocks.UIParent, "GetEffectiveScale", function() return 1 end)
assert_(followFn ~= nil, "three shown cursor containers armed no follow")
if followFn then
  local follow = measure("cursor.follow", BURST * 10, function(i)
    mocks.__cursor[1], mocks.__cursor[2] = i % 800, i % 600
    followFn(driver, 0.016)
  end)
  assert_(follow.bytesPerIter < 16,
    ("the cursor follow allocates %.1f bytes/frame; a per-frame pass must not allocate"):format(follow.bytesPerIter))
end
rawset(mocks.UIParent, "GetEffectiveScale", nil)
for _, id in ipairs(cursorIds) do
  local f = NS.Container.Get(id).frame
  rawset(f, "ClearAllPoints", nil)
  rawset(f, "SetPoint", nil)
  NS.CM.Delete(id)
end
NS.CM.FlushPending()
assert_(driver == nil or driver:GetScript("OnUpdate") == nil, "the follow stayed armed with no cursor container")

-- The zero-overhead scenario: the same pass with the probe dormant and armed. A dormant bracket is
-- one upvalue read, one field read and one boolean test (performance-§2), so it must allocate no
-- more than the armed one.
local probeOff = measure("probeOverheadOff", BURST, function()
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
end)
NS.Perf.on = true
local probeOn = measure("probeOverheadOn", BURST, function()
  NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
end)
NS.Perf.on = false
assert_(probeOff.bytesPerIter <= probeOn.bytesPerIter + 1,
  "a dormant bracket allocated more than an armed one — the gating idiom is wrong")

print(("Ka0s Range Master \226\128\148 offline perf  (v%s, label '%s')"):format(NS.version, opts.label))
print()
print(("%-26s %10s %12s %12s %12s"):format("scenario", "iters", "ms/iter", "total-ms", "bytes/iter"))
for _, r in ipairs(results) do
  print(("%-26s %10d %12.5f %12.3f %12.1f"):format(r.name, r.iterations, r.msPerIter, r.totalMs, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")

if #failures > 0 then
  print()
  print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
  for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- Every check below goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line.
-- Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine
-- factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic
-- figures are held strictly to BUDGET_CEIL: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and per report the lines it wrote. The AceGUI
-- is the kit's MOCK, so the ms is the Lua logic alone; the widget counts carry the in-client cost
-- (the audit's 5-10x estimates rest on them), and a count that grows is the regression this
-- section exists to catch.
--
-- WHAT IS COVERED. The addon has no primary window: its HUD is the containers above. Its own windows
-- are the preset picker (settings/Presets.lua: first open, re-open, a pick of each of the six
-- presets, the dismiss) and the band set dialog (settings/BandSetDialogs.lua: New, Copy bands and
-- Restore preset, each a body built per open). The library windows it configures: the debug
-- console, the perf panel, the sim step panel and the first-run skin picker (first open and re-open
-- each). Its settings pages, the Containers and Band sets pages of its own building: first draw,
-- re-show, the Containers rail to Display, every tab of each entry, the banner's container switch
-- and a structural write's coalesced refresh; the Band sets set switch, band select and tab switch.
-- The General page (with the host-drawn Presets tab) and the About page. The report verbs that walk
-- SavedVariables or the schema: `/rm diagnostics`, `/rm list`, `/rm profile`, `/rm containers` and
-- `/rm bands`. The two mode starts: `/rm test on` and `/rm sim on`. A transition that queues the
-- next frame's work (a pick's CONTAINERS_CHANGED, a write's panel refresh) is measured with that
-- frame's work inside it, so each figure is the two frames together, never less than either. Not
-- here: the Profiles page (AceDBOptions' rows, not mocked, so it self-skips offline) and the frame
-- picker overlay (built once; its OnUpdate is a few parent hops). Nothing in the addon is stepped,
-- so there is no B:stepped check.
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two, plus about 2%,
-- rounded up (a byte ceiling never below 200, so a 0-byte re-show is not a hair trigger). A count
-- that has to grow moves its row in the same commit, and the commit says why.
-- 2026-12-20, the open timers (PL-R-RangeMaster MEASURE): each timed surface reads the clock at its
-- start, at each named part and at Done, so its `api` count grew by 2 to 4; the diagnostics report
-- gains its timing section (6 lines) and, the first time logging turns on, the long-frame watch's one frame.
-- 2026-12-22, LibKa0s v1.138.0 (IR-RV-RangeMaster): the General page's Window tab measures 89514 bytes on
-- both profiles (OptionsTabbed 5's kept-body bookkeeping and first-visit draw), so its byte ceiling
-- moves 88800 -> 91400 (the measure plus about 2%).
-- 2026-12-22, LibKa0s#161 (IR-R-RangeMaster): the element order and the spell list move from
-- ReorderList to the pooled ReorderPool, built once and bound again. The first visit builds the pool
-- (the list's frame, and each row's frame, handle and pixel-edged box): containersRailDisplay (the
-- first Layout draw) measures api 32 and frames 22 on both profiles, so its ceiling moves api 29 -> 33
-- and frames 19 -> 23; containersDisplayTabSpellchips (the spell list's first draw) measures 573051
-- bytes, so 524100 -> 584600. A repaint makes no row: containersDisplayTabLayout falls from about
-- 830000 to 317350 bytes, and its ceiling is held down to 323700 (the measure plus about 2%).
--
-- LibKa0s v1.148.0 (RV-RM, 2026-12-28). The payload alone moves three: showing the console applies the
-- Tool window scale (debugConsoleReopen 192 -> 336), a composed row carries the default sentence's
-- stamp (containersDisplayTabFrame 391725 -> 414605) and the diagnostics report is about 4.5 KB larger
-- (reportDiagnostics 120316 -> 124894, the same 56 lines). generalTabWindow draws a fourth row, Tool
-- window scale (89514 -> 105154, 7 -> 8 widgets).
--
-- The settings review (docs/settings/2026-12-30/, 2026-12-31). Three new container rows, a new General
-- tab and the rows that gray under a switch. Each figure is the LARGEST of ten iterations, and one of
-- the ten now meets a mock table doubling (a step of 40 bytes times a power of two): the usual draw of
-- the Dot tab moves 296203 -> 297579, Layout 317350 -> 319110, Text 615823 -> 620463. The real growth
-- is the two sound sliders on Containers > General (49 -> 53 widgets, 482691 -> 523795), the Simulator
-- tab (58093, 3 widgets, and a fifth tab button on every General draw) and four more `/rm list` lines.
-- The preset picks store three more fields a container. Every time stays far inside its budget.
--
-- The debug coverage rows (docs/debug-coverage/2026-12-30/, 2026-12-31). The diagnostics report's own
-- ceiling moves and no other: a run that turns logging on now says which spells the range roles ask
-- (DC-3), so it measures 129850 bytes and api 72 (was 127400 and 68 allowed): 132500 and 74. The report
-- then gains the displays and band sets sections (DC-11, DC-12), 15 lines on this profile: 153700
-- bytes, api 90 and 72 lines, so 156800, 92 and 74 (lines was 59).
local BUDGET_CEIL = {
  debugConsoleFirstOpen          = { bytes = 149100, api = 56, widgets = 0, frames = 18 },
  debugConsoleReopen             = { bytes = 350, api = 0, widgets = 0, frames = 0 },
  perfPanelFirstOpen             = { bytes = 111200, api = 63, widgets = 0, frames = 14 },
  perfPanelReopen                = { bytes = 7300, api = 0, widgets = 0, frames = 0 },
  simPanelFirstOpen              = { bytes = 494600, api = 227, widgets = 0, frames = 58 },
  simPanelReopen                 = { bytes = 32500, api = 0, widgets = 0, frames = 0 },
  skinPickerFirstOpen            = { bytes = 426400, api = 60, widgets = 6, frames = 21 },
  skinPickerReopen               = { bytes = 77500, api = 23, widgets = 6, frames = 0 },
  presetPickerFirstOpen          = { bytes = 697900, api = 247, widgets = 0, frames = 49 },
  presetPickerReopen             = { bytes = 90900, api = 74, widgets = 0, frames = 0 },
  presetPickSimple               = { bytes = 107100, api = 68, widgets = 0, frames = 0 },
  presetPickText                 = { bytes = 139400, api = 92, widgets = 0, frames = 5 },
  presetPickNumbers              = { bytes = 116600, api = 88, widgets = 0, frames = 0 },
  presetPickAdvanced             = { bytes = 123000, api = 105, widgets = 0, frames = 0 },
  presetPickExpert               = { bytes = 482300, api = 288, widgets = 0, frames = 33 },
  presetPickKa0s                 = { bytes = 136300, api = 123, widgets = 0, frames = 0 },
  presetPickerDismiss            = { bytes = 114400, api = 48, widgets = 6, frames = 0 },
  aboutPageFirstOpen             = { bytes = 338800, api = 4, widgets = 33, frames = 0 },
  generalPageFirstOpen           = { bytes = 343000, api = 9, widgets = 26, frames = 7 },
  generalPageReshow              = { bytes = 1900, api = 2, widgets = 0, frames = 0 },
  generalTabSimulator            = { bytes = 57900, api = 2, widgets = 4, frames = 0 },
  generalTabWindow               = { bytes = 107300, api = 2, widgets = 9, frames = 0 },
  generalTabPresets              = { bytes = 708800, api = 2, widgets = 70, frames = 0 },
  generalTabAppearance           = { bytes = 577600, api = 2, widgets = 49, frames = 0 },
  generalTabMastercontrols       = { bytes = 271000, api = 2, widgets = 24, frames = 0 },
  containersPageFirstOpen        = { bytes = 614400, api = 14, widgets = 56, frames = 8 },
  containersPageReshow           = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  containersGeneralTabPosition   = { bytes = 252400, api = 6, widgets = 24, frames = 0 },
  containersGeneralTabGeneral    = { bytes = 701400, api = 6, widgets = 54, frames = 0 },
  containersRailDisplay          = { bytes = 779100, api = 33, widgets = 33, frames = 23 },
  containersDisplayTabFrame      = { bytes = 422900, api = 10, widgets = 38, frames = 0 },
  containersDisplayTabNumber     = { bytes = 344100, api = 6, widgets = 32, frames = 0 },
  containersDisplayTabText       = { bytes = 716500, api = 6, widgets = 62, frames = 0 },
  containersDisplayTabDot        = { bytes = 637800, api = 6, widgets = 27, frames = 0 },
  containersDisplayTabSpellchips = { bytes = 584600, api = 15, widgets = 24, frames = 0 },
  containersDisplayTabLayout     = { bytes = 659800, api = 6, widgets = 33, frames = 0 },
  containersRailGeneral          = { bytes = 534600, api = 7, widgets = 54, frames = 0 },
  containersBannerSwitch         = { bytes = 543100, api = 7, widgets = 54, frames = 0 },
  containersStructuralWrite      = { bytes = 574700, api = 39, widgets = 54, frames = 0 },
  bandSetsPageFirstOpen          = { bytes = 341700, api = 18, widgets = 26, frames = 5 },
  bandSetsPageReshow             = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  bandSetsTabBands               = { bytes = 414000, api = 18, widgets = 33, frames = 7 },
  bandSetsTabGeneral             = { bytes = 279800, api = 12, widgets = 24, frames = 0 },
  bandSetsSwitchSet              = { bytes = 274100, api = 13, widgets = 24, frames = 0 },
  bandSetsSelectBand             = { bytes = 650100, api = 20, widgets = 40, frames = 7 },
  bandSetDialogNewFirstOpen      = { bytes = 175300, api = 25, widgets = 11, frames = 6 },
  bandSetDialogNew               = { bytes = 133800, api = 16, widgets = 11, frames = 0 },
  bandSetDialogCopy              = { bytes = 103700, api = 12, widgets = 10, frames = 0 },
  bandSetDialogRestore           = { bytes = 72800, api = 5, widgets = 7, frames = 0 },
  reportDiagnostics              = { bytes = 156800, api = 92, widgets = 0, frames = 2, lines = 74 },
  reportList                     = { bytes = 81800, api = 3, widgets = 0, frames = 0, lines = 137 },
  reportProfile                  = { bytes = 1900, api = 0, widgets = 0, frames = 0, lines = 4 },
  reportContainers               = { bytes = 4300, api = 0, widgets = 0, frames = 0, lines = 6 },
  reportBands                    = { bytes = 2900, api = 0, widgets = 0, frames = 0, lines = 4 },
  testModeStart                  = { bytes = 34000, api = 13, widgets = 0, frames = 0 },
  simModeStart                   = { bytes = 257400, api = 49, widgets = 0, frames = 6 },
}

local PB = dofile("tests/_kit/perf_budget.lua")
local budgetOver
do
  -- As OnInitialize and OnEnable do, past the InitDB above: the profile's skin, then the settings
  -- panel (stashes NS.AceGUI and runs every settings/<page>.lua builder).
  NS.ApplySkinChoice()
  NS.CreateOptionsPanel()

  local AceGUI = mocks.LibStub("AceGUI-3.0", true)
  local H = NS.Helpers

  -- Chat lines, for the verbs that print to chat (the schema CLI, `/rm containers`, `/rm bands`), and
  -- to keep every verb quiet.
  local chatLines = 0
  local cf = mocks.DEFAULT_CHAT_FRAME
  local savedAdd = rawget(cf, "AddMessage")
  cf.AddMessage = function() chatLines = chatLines + 1 end
  -- Report lines: every line a `D:Report` body writes (`/rm profile`), counted on the way.
  local reportLines = 0
  do
    local D = NS.DebugLog
    local real = D.Report
    D.Report = function(self, cat, title, fn, ...)
      return real(self, cat, title, function(out, ...)
        return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
      end, ...)
    end
  end

  local api = PB.countCalls(mocks)
  local B = PB.new{ counters = {
    api     = api.count,
    widgets = function() return #AceGUI.__created end,
    frames  = function() return framesMade end,
  } }
  local function spec(name, t)
    t = t or {}
    t.ceilings = BUDGET_CEIL[name]
    return t
  end
  local function slash(line) NS.Slash:OnSlash(line) end
  -- The panel refresh coalescer (settings/Containers.lua's NS.RequestPanelRefresh), stood in for: the
  -- HUD scenarios above empty the timer queue while a refresh their band set create asked for is
  -- pending, so the real one holds a handle that never fires. The stand-in does what it does, one
  -- RefreshOptionsPanel on the next frame however many asks came first, and every caller reaches it
  -- through NS at call time.
  local realRequestRefresh, refreshOwed = NS.RequestPanelRefresh, false
  NS.RequestPanelRefresh = function() refreshOwed = true end
  -- The next frame's queued work (a container apply, a coalesced panel refresh), run now.
  local function nextFrame()
    NS.CM.FlushPending()
    mocks.__fireTimers()
    if refreshOwed then
      refreshOwed = false
      NS.RefreshOptionsPanel()
    end
  end

  -- ── the library windows this addon configures ──
  B:open("debugConsoleFirstOpen", function() NS.DebugLog:Show() end, spec("debugConsoleFirstOpen"))
  NS.DebugLog:Hide()
  B:frame("debugConsoleReopen", function() NS.DebugLog:Show() end,
    spec("debugConsoleReopen", { iters = 10, setup = function() NS.DebugLog:Hide() end }))
  NS.DebugLog:Hide()

  B:open("perfPanelFirstOpen", function() NS.Perf.ShowPanel() end, spec("perfPanelFirstOpen"))
  NS.Perf.HidePanel()
  B:frame("perfPanelReopen", function() NS.Perf.ShowPanel() end,
    spec("perfPanelReopen", { iters = 10, setup = function() NS.Perf.HidePanel() end }))
  NS.Perf.HidePanel()

  local session = NS.Sim.Session()
  B:open("simPanelFirstOpen", function() session:ShowPanel() end, spec("simPanelFirstOpen"))
  session:HidePanel()
  B:frame("simPanelReopen", function() session:ShowPanel() end,
    spec("simPanelReopen", { iters = 10, setup = function() session:HidePanel() end }))
  session:HidePanel()

  -- The first-run skin picker shows only while `skin.pickerSeen` is false; put back after each show.
  local function showSkinPicker()
    local seen = NS.db.profile.skin.pickerSeen
    NS.db.profile.skin.pickerSeen = false
    NS.MaybeShowSkinPicker()
    NS.db.profile.skin.pickerSeen = seen
  end
  B:open("skinPickerFirstOpen", showSkinPicker, spec("skinPickerFirstOpen"))
  NS.HideSkinPicker()
  B:frame("skinPickerReopen", showSkinPicker,
    spec("skinPickerReopen", { iters = 10, setup = function() NS.HideSkinPicker() end }))
  NS.HideSkinPicker()

  -- ── the preset picker (settings/Presets.lua) ──
  -- On an empty profile the open previews Simple at once (the header), and its container apply is the
  -- next frame's: both are inside the check.
  local P = NS.PresetPicker.__controls
  B:open("presetPickerFirstOpen", function() NS.ShowPresetPicker(); nextFrame() end,
    spec("presetPickerFirstOpen"))
  NS.HidePresetPicker(); nextFrame()
  B:frame("presetPickerReopen", function() NS.ShowPresetPicker(); nextFrame() end,
    spec("presetPickerReopen", { iters = 10, setup = function() NS.HidePresetPicker(); nextFrame() end }))
  -- Each pick from Simple: the preview restored, the preset built, the HUD re-synced next frame.
  for _, key in ipairs(NS.Presets.ORDER) do
    local name = "presetPick" .. key:gsub("^%l", string.upper)
    B:transition(name, function() P.pick(key); nextFrame() end,
      spec(name, { iters = 10, setup = function() P.pick("simple"); nextFrame() end }))
  end
  -- The dismiss after a pick of the largest preset: the player's set restored and re-synced.
  B:transition("presetPickerDismiss", function() P.dismiss(); nextFrame() end,
    spec("presetPickerDismiss", { iters = 10, setup = function()
      NS.ShowPresetPicker(); nextFrame()
      P.pick("expert"); nextFrame()
    end }))
  NS.HidePresetPicker(); nextFrame()

  -- ── the settings pages ──
  -- Five containers over every unit kind, so the banner and the band-set pickers have a list.
  local held = {}
  for _, unit in ipairs({ "target", "focus", "pet", "mouseover", "nameplates" }) do
    held[#held + 1] = NS.CM.Create(unit)
  end
  NS.CM.FlushPending()
  NS.SelectContainer(held[1])

  -- Shown the way the client shows one: on screen first, then OnShow (the mock's Show fires none).
  local function show(panel) panel:Show(); panel:__fire("OnShow") end
  local function hide(panel) panel:Hide(); panel:__fire("OnHide") end
  local function pageCtx(pageKey)
    for _, c in ipairs(H.__panels()) do
      if c.pageKey == pageKey and c.scroll then return c end
    end
  end
  -- The strip's buttons in tab order (ctx.__tabKids also holds the content Frame). A click is the
  -- strip's own OnClick, the library's selectTab.
  local function tabButtons(ctx)
    local out = {}
    for _, f in ipairs(ctx.__tabKids or {}) do
      if f.__frameType == "Button" then out[#out + 1] = f end
    end
    return out
  end
  -- Each tab of the strip from tab 1, and tab 1 from tab 2; ends on tab 1. A check is named by the
  -- tab's key, read off the ctx after a click on it (the mock's font strings keep no text).
  local function eachTab(prefix, ctx)
    local n = #tabButtons(ctx)
    local function click(i) return function() tabButtons(ctx)[i]:__fire("OnClick") end end
    local keys = {}
    for i = 1, n do
      click(i)()
      keys[i] = prefix .. tostring(ctx.activeTab):gsub("%W", "")
    end
    click(1)()
    local function tabName(_, _, i) return keys[i] end
    for i = 2, n do
      local name = tabName(prefix, ctx, i)
      B:transition(name, click(i), spec(name, { iters = 10, setup = click(1) }))
    end
    if n >= 2 then
      local name = tabName(prefix, ctx, 1)
      B:transition(name, click(1), spec(name, { iters = 10, setup = click(2) }))
      click(1)()
    end
  end

  local mainPanel = mocks.__mainPanel
  B:open("aboutPageFirstOpen", function() show(mainPanel) end, spec("aboutPageFirstOpen"))
  hide(mainPanel)

  local general = mocks.__subcategories["General"]
  B:open("generalPageFirstOpen", function() show(general) end, spec("generalPageFirstOpen"))
  hide(general)
  B:repaint("generalPageReshow", function() show(general) end,
    spec("generalPageReshow", { iters = 10, setup = function() hide(general) end }))
  eachTab("generalTab", pageCtx("general"))
  hide(general)

  -- The Containers page: the banner, the rail and the entry's tabs, one full render per transition.
  local containers = mocks.__subcategories["Containers"]
  B:open("containersPageFirstOpen", function() show(containers) end, spec("containersPageFirstOpen"))
  hide(containers)
  B:repaint("containersPageReshow", function() show(containers) end,
    spec("containersPageReshow", { iters = 10, setup = function() hide(containers) end }))
  do
    local ctx = pageCtx("containers")
    local function rail(i) return function() ctx.__railKids[i]:__fire("OnClick") end end
    eachTab("containersGeneralTab", ctx)
    B:transition("containersRailDisplay", rail(2), spec("containersRailDisplay", { iters = 10, setup = rail(1) }))
    eachTab("containersDisplayTab", ctx)
    B:transition("containersRailGeneral", rail(1), spec("containersRailGeneral", { iters = 10, setup = rail(2) }))
    -- The banner's switch (NS.ShowContainer), and its refresh of every shown page next frame.
    B:transition("containersBannerSwitch", function() NS.ShowContainer(held[2]); nextFrame() end,
      spec("containersBannerSwitch", { iters = 10, setup = function() NS.ShowContainer(held[1]); nextFrame() end }))
    -- A structural write (a rename through the registry) and its coalesced refresh.
    local n = 0
    B:repaint("containersStructuralWrite", function()
      n = n + 1
      NS.CM.Rename(held[1], "Perf " .. (n % 2))
      NS.RequestPanelRefresh()
      nextFrame()
    end, spec("containersStructuralWrite", { iters = 10 }))
  end
  hide(containers)

  -- The Band sets page: the header's picker, the General and Bands tabs, the band rail.
  local bandsets = mocks.__subcategories["Band sets"]
  -- A second set beside the class's own, so the header's picker has a switch to make.
  NS.BandSets.Create(nil, "healer")
  local sets = NS.BandSets.List()
  NS.ShowBandSet(sets[1]); nextFrame()
  B:open("bandSetsPageFirstOpen", function() show(bandsets) end, spec("bandSetsPageFirstOpen"))
  hide(bandsets)
  B:repaint("bandSetsPageReshow", function() show(bandsets) end,
    spec("bandSetsPageReshow", { iters = 10, setup = function() hide(bandsets) end }))
  do
    local ctx = pageCtx("bandsets")
    eachTab("bandSetsTab", ctx)
    if #sets >= 2 then
      B:transition("bandSetsSwitchSet", function() NS.ShowBandSet(sets[2]); nextFrame() end,
        spec("bandSetsSwitchSet", { iters = 10, setup = function() NS.ShowBandSet(sets[1]); nextFrame() end }))
      NS.ShowBandSet(sets[1]); nextFrame()
    end
    -- The Bands tab's side rail: band 2 from band 1.
    local bandsTab = #tabButtons(ctx)
    tabButtons(ctx)[bandsTab]:__fire("OnClick")
    local function band(i) return function() NS.__bandRail()[i]:__fire("OnClick"); nextFrame() end end
    B:transition("bandSetsSelectBand", band(2), spec("bandSetsSelectBand", { iters = 10, setup = band(1) }))
    tabButtons(ctx)[1]:__fire("OnClick")
  end

  -- ── the band set dialog (settings/BandSetDialogs.lua): one window, a body built per open ──
  B:open("bandSetDialogNewFirstOpen", function() NS.ShowNewBandSetDialog({}) end,
    spec("bandSetDialogNewFirstOpen"))
  NS.HideBandSetDialog()
  B:frame("bandSetDialogNew", function() NS.ShowNewBandSetDialog({}) end,
    spec("bandSetDialogNew", { iters = 10, setup = NS.HideBandSetDialog }))
  B:frame("bandSetDialogCopy", function() NS.ShowCopyBandsDialog({ into = sets[1] }) end,
    spec("bandSetDialogCopy", { iters = 10, setup = NS.HideBandSetDialog }))
  -- Restore preset needs a set made from a preset with an edit to put back.
  do
    local restoreId
    for _, id in ipairs(sets) do
      if NS.BandSets.Get(id).origin then restoreId = id; break end
    end
    if restoreId then
      local set = NS.BandSets.Get(restoreId)
      local savedLabel = set.bands[1].label
      set.bands[1].label = "PERF"
      B:frame("bandSetDialogRestore", function() NS.ShowRestoreBandSetDialog(restoreId) end,
        spec("bandSetDialogRestore", { iters = 10, setup = NS.HideBandSetDialog }))
      set.bands[1].label = savedLabel
    end
  end
  NS.HideBandSetDialog()
  hide(bandsets)

  -- ── report verbs ──
  -- Each into an emptied console, so every iteration is the same report. `lines` is what it wrote.
  local diagLines = 0
  B:frame("reportDiagnostics", function()
    diagLines = diagLines + (NS.DebugLog:RunDiagnostics() or 0)
  end, spec("reportDiagnostics", { iters = 10, setup = function() NS.DebugLog:Clear() end,
    counters = { lines = function() return diagLines end } }))
  NS.DebugLog:Hide()
  B:frame("reportList", function() slash("list") end, spec("reportList", { iters = 10,
    counters = { lines = function() return chatLines end } }))
  B:frame("reportProfile", function() slash("profile") end, spec("reportProfile", {
    iters = 10, setup = function() NS.DebugLog:Clear() end,
    counters = { lines = function() return reportLines + chatLines end } }))
  NS.DebugLog:Hide()
  B:frame("reportContainers", function() slash("containers") end, spec("reportContainers", { iters = 10,
    counters = { lines = function() return chatLines end } }))
  B:frame("reportBands", function() slash("bands") end, spec("reportBands", { iters = 10,
    counters = { lines = function() return chatLines end } }))

  -- ── mode starts (performance-§13: test and sim starts are transitions) ──
  -- Test mode: placeholder ranges on the five containers.
  B:transition("testModeStart", function() slash("test on"); nextFrame() end, spec("testModeStart", {
    iters = 10, setup = function() slash("test off"); nextFrame() end }))
  slash("test off"); nextFrame()
  -- Sim mode: the sweep session starts, opens its step panel and plays step one.
  B:transition("simModeStart", function() slash("sim on") end, spec("simModeStart", {
    iters = 10, setup = function() slash("sim off"); session:HidePanel() end }))
  slash("sim off"); session:HidePanel()

  for _, id in ipairs(held) do NS.CM.Delete(id) end
  NS.CM.FlushPending()
  NS.RequestPanelRefresh = realRequestRefresh
  cf.AddMessage = savedAdd
  api.restore()
  budgetOver = B:finish(true)
end

if opts.out then
  local buckets = {}
  for _, r in ipairs(results) do
    buckets[r.name] = {
      calls        = r.iterations,
      totalMs      = r.totalMs,
      maxMs        = r.msPerIter,
      bytesPerIter = r.bytesPerIter,
    }
  end
  local record = {
    schema    = NS.Perf.SCHEMA,
    addon     = "RangeMaster",
    source    = "offline",
    version   = NS.version,
    interface = 0,          -- no client involved
    timestamp = os.time(),
    label     = opts.label,
    buckets   = buckets,
    fps       = {           -- fixed shape; an offline run has no frames to sample
      active    = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
      suspended = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
      deltaMsPerFrame = 0,
    },
    failures  = failures,
  }
  local fh, err = io.open(opts.out, "w")
  if not fh then
    io.stderr:write("cannot write " .. opts.out .. ": " .. tostring(err) .. "\n")
    os.exit(2)
  end
  fh:write(NS.Perf.EncodeJSON(record), "\n")
  fh:close()
  print("wrote " .. opts.out)
end

os.exit((#failures == 0 and budgetOver == 0) and 0 or 1)
