# Range Master: debug coverage, coverage and counts, 2026-12-30

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`; the rest is written before logging can be on | `state` | the upgrade, the first displays, the band set given (DC-4) |
| F2 range to band | none | the units watched | the band drawn and why (DC-1, DC-11) |
| F3 spells asked | none | none | which spells, and when they changed (DC-3, DC-12) |
| F4 shown, hidden | none | none | every reason (DC-2, DC-11) |
| F5 displays | `[Containers]`, `[Anchor]` | the selected one's settings | a missing or refused nameplate (DC-7), the close mark (DC-8), held work done (DC-10); one line per display in a bulk act (DC-18) |
| F6 band set chosen | `[BandSets]`, `[Set]` | none | waiting for the spec (DC-6), the choice itself in the report (DC-12) |
| F7 band sets edited | the dialogs, and `[Set]` for rows with a path | the selected set's name and own rows | bands added, edited, removed; a set duplicated or deleted (DC-5) |
| F8 presets | `[Presets]` | none | the first-run window waiting (DC-13) |
| F9 settings | `[Set]`, `[Cfg]`, `[TIMING]` | `settings`, `timing` | |
| F10 profile, off and on | `[Profile]`, `[Set]`, `[Lifecycle]` | `state`, `lifecycle` | a profile deleted (DC-15) |
| F11 modes, combat, loading | `[Mode]`, `[Combat]`, `[World]` | `state` | written twice (DC-19) |
| F12 sounds, chips, rate | none | `ticker` | a sound that cannot play (DC-17); the rest is left out on purpose (DC-20) |
| F13 skin window | `[Set]` when it closes | `settings` | held, shown, queued (DC-13) |
| F14 commands, picker | the library's `[Cmd]`, `[Anchor]` | none | the addon's own refusals (DC-14) |
| F15 errors | none | none | caught errors go to chat only (DC-16) |

## Bug reports tried

The repository has one open bug that a player saw (#25) and one closed one (#17). A third (#24) is about the test runner. The
CurseForge journal holds no comments for this addon. The other reports are ones its flows make likely.

| Report | From the log and the report today |
|---|---|
| "My Devourer shows in range at 25 to 30 yards, but Consume does not reach" (#25) | No. Neither output names the spec, the band set in use, the spell asked, the range read or the band drawn. The issue's own cause was taken from the saved file and the code. |
| "The display on my nameplate is gone" (near #17) | No. The nameplate anchor writes nothing. |
| "My target display does not show" | Only for a missing unit frame. A visibility rule, a missing unit or a nameplate leaves no line. |
| "My displays use other colors since I deleted a band set" | No. The deletion and the move to another set leave no line. |
| "My settings changed after the update" | No. The upgrade's lines are written before logging can be on. |
| "The display does not move when I drag it" | Yes. `moved` gives the point, and a held change says so. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever gave the
same output, line for line.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 160 | 160 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, running | 63, of 1200 allowed (18 are the library's) | 63 |
| Lines in the report, stood down | 60 | 60 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 33 | 33 |

The steady state is 0 partly because the range engine has no line at all. In a separate probe the same fakes did give the
display different bands: band 2 at 25-30 yd, band 1 at 0-5 yd, band 3 when the band's spell answered no. The empty range steps
are therefore missing lines and not a display that never drew. The 33 calls are DC-9. The script finds only the places the
session passes through; the other places of that row were found by reading.

A hundred loading screens wrote 100 lines and a hundred fights 200. Each one is something that happened, not a steady state.

```text
cap: 1200
Lines per step, logging on (retail):
   3  1 login, first loading screen, then debug on
   0  2 range: a target appears at 25-30
   0  2 range: the target walks through four bands
   0  2 range: the client gives no range
   0  2 range: the range library raises
   0  2 range: the band's spell answers no
   0  2 range: the target is gone
   0  2 range: a spell learned, the spells resolved again
   2  2 hidden: only in combat, in and out
   0  2 hidden: the reaction rule
   2  2 container: two made
   2  2 container: renamed, duplicated, copied
   1  2 container: moved by a drag
   2  2 container: a setting of it
   8  2 container: reset positions
   1  2 container: deleted, then an unknown one
   4  2 container: changed in combat, flushed after
   2  2 frame anchor: the frame is missing, then found
   1  2 nameplates: a container, three plates in, one out
   0  2 band set: made, renamed, a band added, edited, removed
   0  2 container: closed by its strip's close mark, turned on again
   1  2 band set: a pick for this character
   0  2 band set: deleted, and the last one refused
   2  2 band set: made and undone in the dialog
  16  2 preset: Expert applied
   2  2 preset: undone, then nothing to undo
   0  2 preset: an unknown one
   9  2 preset picker: opened, a preview, closed
  12  2 preset picker: due in combat, shown after
   4  2 test mode: on, off
  13  2 sim mode: on, a step, off
   9  2 test mode: combat ends it, and refuses it
   7  2 unlock: on, combat, off
  23  2 profile: another, copied, back
   0  2 profile: deleted
  16  2 profile: reset all
   3  3 settings: opened, each page once
   3  3 settings: refused in combat
   2  3 a setting
   1  3 a setting refused
   1  3 a verb with a wrong argument
   2  3 combat
   1  3 a loading screen
   5  3 off, a verb refused, on
   0  (first) the ticker, the target standing still
   0  4 the ticker, the target standing still x100
   0  (first) the ticker, the target moving in and out
   0  4 the ticker, the target moving in and out x100
   0  (first) a target change
   0  4 a target change x100
   0  (first) mouseover
   0  4 mouseover x100
   0  (first) a nameplate in and out
   0  4 a nameplate in and out x100
   0  (first) the spells resolved again
   0  4 the spells resolved again x100
   0  (first) a frame that never comes
   0  4 a frame that never comes x100
 200  (edges) combat in and out x100
 100  (edges) 100 loading screens
normal session (steps 1 to 3): 160 lines
steady state (step 4, 100 passes): 0 lines
report, running: 63 lines, capped=false
      state          5 lines
      lifecycle      3 lines
      ticker         3 lines
      settings       22 lines
      events         4 lines
      rejected       1 lines
      ui             3 lines
      timing         4 lines
      (library)      18 lines
report, stood down: 60 lines, capped=false
      state          5 lines
      lifecycle      3 lines
      ticker         3 lines
      settings       22 lines
      events         1 lines
      rejected       1 lines
      ui             3 lines
      timing         4 lines
      (library)      18 lines
logging off: 0 lines in the buffer, 33 calls made on the way to a debug call
     1  modules/Presets.lua:267 List
     2  modules/Anchors_Frame.lua:101 tostring
     2  modules/Anchors_Frame.lua:58 tostring
     2  modules/Anchors_Frame.lua:59 NameFor
     4  modules/Anchors_Frame.lua:59 tostring
     6  modules/Sim.lua:228 tostring
    16  core/RangeMaster.lua:351 tostring
```

## The script

It lives outside the repository while it is used, and this is its copy.

```lua
-- measure.lua: one normal session of Range Master, headless, with its console lines counted.
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> [lines]
local VERBOSE = arg and arg[1] == "lines"
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "RangeMaster"
local LIB = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")
local RC = { "libs/CallbackHandler-1.0/CallbackHandler-1.0.lua", "libs/LibRangeCheck-3.0/LibRangeCheck-3.0.lua" }
local FILES = Loader.tocFiles("RangeMaster.toc")
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"

-- The lines of the addon's own files that belong to a debug call: [file][line] = true.
local SINKS = "NS%.Debug[A-Z]?%a*%s*%b()"
local spans = {}
for _, file in ipairs(FILES) do
  if not file:find("^libs/") then
    local fh = assert(io.open(file, "rb"))
    local src, at = fh:read("*a"), 1
    fh:close()
    while true do
      local s, e = src:find(SINKS, at)
      if not s then break end
      local _, first = src:sub(1, s):gsub("\n", "")
      local _, more = src:sub(s, e):gsub("\n", "")
      spans[file] = spans[file] or {}
      for l = first + 1, first + 1 + more do spans[file][l] = true end
      at = e + 1
    end
  end
end

local function session(logging)
  local NS, m = {}, buildMocks()
  _G.RangeMasterDB = nil
  m.__context.class, m.__context.classToken = "Hunter", "HUNTER"
  -- a target 25 to 30 yards away, and a hunter who knows every spell
  local lo, hi, inRange = 25, 30, true
  m.C_SpellBook.IsSpellKnown = function() return true end
  m.C_Spell.IsSpellUsable = function() return true, false end
  m.C_Spell.IsSpellInRange = function() return inRange end
  m.C_Spell.GetSpellInfo = function(id)
    return { name = "Spell " .. tostring(id), spellID = tonumber(id) or 75, iconID = 1, castTime = 0,
      minRange = 0, maxRange = 40 }
  end
  Loader.loadAll(LIB, NS, m)
  Loader.loadAll(RC, NS, m)
  Loader.loadAll(FILES, NS, m)
  local LRC = m.LibStub("LibRangeCheck-3.0")
  LRC.GetRange = function() return lo, hi end
  NS.addon:OnInitialize()
  NS.addon:OnEnable()
  local D, CM, BS = NS.DebugLog, NS.CM, NS.BandSets
  local buffer, rows = D.buffer, {}
  local function slash(s) NS.Slash:OnSlash(s) end
  local function frames() for _ = 1, 3 do m.__fireTimers() end end
  local function strip(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local function step(name, fn, quiet)
    local before = #buffer
    local ok, err = pcall(fn)
    if not ok then io.stderr:write("STEP FAILED ", name, ": ", tostring(err), "\n") end
    pcall(frames)
    rows[#rows + 1] = { name = name, n = #buffer - before, quiet = quiet }
    if VERBOSE and logging then
      print(("-- %s: %d"):format(name, #buffer - before))
      for i = before + 1, #buffer do print("   " .. strip(buffer[i])) end
    end
  end
  local function combat(on)
    m.__inCombat = on
    m.InCombatLockdown = function() return on end
    m.__fireEvent(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
  end
  local function tick()
    local h = NS.Ticker.__handle and NS.Ticker.__handle()
    if h and h.fn then h.fn() end
  end
  local function first() return CM.List()[1] end
  local function plate(token)
    local f = m.CreateFrame("Frame")
    rawset(f, "IsForbidden", function() return false end)
    f:SetSize(120, 40) f:Show()
    m.__plates[token], m.__unitExists[token] = f, true
    m.__fireEvent("NAME_PLATE_UNIT_ADDED", token)
  end

  step("1 login, first loading screen, then debug on", function()
    m.__fireEvent("PLAYER_ENTERING_WORLD", true, false)
    frames()
    if logging then D:SetEnabled(true) end
  end)
  NS.HidePresetPicker()

  -- the range read
  step("2 range: a target appears at 25-30", function()
    m.__unitExists.target = true m.__fireEvent("PLAYER_TARGET_CHANGED") tick()
  end)
  step("2 range: the target walks through four bands", function()
    for _, b in ipairs({ { 0, 5 }, { 5, 8 }, { 30, 35 }, { 40, 45 } }) do lo, hi = b[1], b[2] tick() end
  end)
  step("2 range: the client gives no range", function() lo, hi = nil, nil tick() end)
  step("2 range: the range library raises", function()
    LRC.GetRange = function() error("no") end tick()
    LRC.GetRange = function() return lo, hi end lo, hi = 25, 30 tick()
  end)
  step("2 range: the band's spell answers no", function() inRange = false tick() inRange = true tick() end)
  step("2 range: the target is gone", function()
    m.__unitExists.target = nil m.__fireEvent("PLAYER_TARGET_CHANGED") tick()
    m.__unitExists.target = true m.__fireEvent("PLAYER_TARGET_CHANGED") tick()
  end)
  step("2 range: a spell learned, the spells resolved again", function()
    m.__fireEvent("SPELLS_CHANGED") frames()
    m.C_SpellBook.IsSpellKnown = function(id) return id ~= 185358 and id ~= 75 end
    m.__fireEvent("SPELLS_CHANGED") NS.Range.__rebuildNow()
    m.C_SpellBook.IsSpellKnown = function() return true end
    m.__fireEvent("SPELLS_CHANGED") NS.Range.__rebuildNow()
  end)

  -- shown and hidden
  step("2 hidden: only in combat, in and out", function()
    assert(CM.SetField(first(), "visibility.combat", "in")) CM.FlushPending()
    combat(true) tick() combat(false) tick()
    assert(CM.SetField(first(), "visibility.combat", "any")) CM.FlushPending()
  end)
  step("2 hidden: the reaction rule", function()
    assert(CM.SetField(first(), "visibility.reaction", "friendly")) CM.FlushPending() tick()
    CM.SetField(first(), "visibility.reaction", "any") CM.FlushPending() tick()
  end)

  -- containers
  local a, b
  step("2 container: two made", function() a = CM.Create("focus") b = CM.Create("pet") CM.FlushPending() end)
  step("2 container: renamed, duplicated, copied", function()
    CM.Rename(a, "Watch") CM.Duplicate(a) CM.CopySettings(a, b) CM.FlushPending()
  end)
  step("2 container: moved by a drag", function() CM.SetPosition(a, "CENTER", "CENTER", 40, 60) CM.FlushPending() end)
  step("2 container: a setting of it", function() slash("set container.enabled false") slash("set container.enabled true") end)
  step("2 container: reset positions", function() NS.ResetPositions() end)
  step("2 container: deleted, then an unknown one", function() CM.Delete(a) CM.Delete(a) CM.FlushPending() end)
  step("2 container: changed in combat, flushed after", function()
    combat(true) CM.Create("focus") frames() combat(false) frames()
  end)
  step("2 frame anchor: the frame is missing, then found", function()
    CM.SetField(b, "anchor.mode", "frame") CM.SetField(b, "anchor.frame.provider", "custom")
    CM.SetField(b, "anchor.frame.name", "RMTestFrame") CM.FlushPending()
    local f = m.CreateFrame("Frame", "RMTestFrame")
    rawset(f, "IsForbidden", function() return false end)
    f:SetSize(100, 30) f:Show()
    _G.RMTestFrame = f
    m.__fireEvent("ADDON_LOADED", "Other") frames() m.__fireEvent("GROUP_ROSTER_UPDATE") frames()
    CM.RequestApply() CM.FlushPending()
    CM.SetField(b, "anchor.mode", "screen") CM.FlushPending()
  end)
  local plates
  step("2 nameplates: a container, three plates in, one out", function()
    plates = CM.Create("nameplates") CM.FlushPending()
    for i = 1, 3 do plate("nameplate" .. i) end tick()
    m.__plates.nameplate3, m.__unitExists.nameplate3 = nil, nil
    m.__fireEvent("NAME_PLATE_UNIT_REMOVED", "nameplate3") tick()
  end)

  -- band sets
  local set
  step("2 band set: made, renamed, a band added, edited, removed", function()
    set = BS.Create("Mine") BS.Rename(set, "Yours")
    BS.AddBand(set) BS.SetBand(set, 1, "to", 6) BS.SetBand(set, 1, "label", "NEAR") BS.SetBandRule(set, 1, { type = "gap" })
    BS.SetBandSound(set, 1, "Alarm") BS.RemoveBand(set, 1)
  end)
  step("2 container: closed by its strip's close mark, turned on again", function()
    CM.SetField(first(), "enabled", false) CM.SetField(first(), "enabled", true) CM.FlushPending()
  end)
  step("2 band set: a pick for this character", function() slash("set container.bandSet " .. set) CM.FlushPending() end)
  step("2 band set: deleted, and the last one refused", function()
    if NS.DeleteBandSet then NS.DeleteBandSet(set) else BS.Delete(set) end
    while #BS.List() > 1 do BS.Delete(BS.List()[#BS.List()]) end
    BS.Delete(BS.List()[1]) CM.FlushPending()
  end)
  step("2 band set: made and undone in the dialog", function()
    if NS.ShowNewBandSetDialog then NS.ShowNewBandSetDialog({}) end
  end)

  -- presets
  step("2 preset: Expert applied", function() NS.ApplyPresetNow("expert") CM.FlushPending() end)
  step("2 preset: undone, then nothing to undo", function() NS.UndoPreset() CM.FlushPending() NS.UndoPreset() end)
  step("2 preset: an unknown one", function() slash("preset nonsense") end)
  step("2 preset picker: opened, a preview, closed", function()
    NS.ShowPresetPicker() frames() NS.HidePresetPicker()
  end)
  step("2 preset picker: due in combat, shown after", function()
    NS.SetByPath("skin.pickerSeen", true)
    NS.db.profile.seeded = false
    combat(true) NS.MaybeShowPresetPicker() combat(false) frames()
    NS.HidePresetPicker() frames() NS.HidePresetPicker() NS.db.profile.seeded = true NS.EndModes("measure")
  end)

  -- modes and the profile
  step("2 test mode: on, off", function() slash("test") slash("test") end)
  step("2 sim mode: on, a step, off", function() slash("sim") frames() slash("sim") end)
  step("2 test mode: combat ends it, and refuses it", function() slash("test") combat(true) slash("test") combat(false) end)
  step("2 unlock: on, combat, off", function() slash("unlock") combat(true) combat(false) slash("lock") end)
  step("2 profile: another, copied, back", function()
    NS.db:SetProfile("Alt") frames() NS.HidePresetPicker()
    NS.db:CopyProfile("Default") frames() NS.db:SetProfile("Default") frames()
    NS.HidePresetPicker()
  end)
  step("2 profile: deleted", function() NS.db:DeleteProfile("Alt") end)
  step("2 profile: reset all", function() NS.Helpers.RestoreAllDefaults() NS.HidePresetPicker() end)
  NS.db.profile.seeded = true

  -- the settings pages, a setting, combat, the stand-down
  step("3 settings: opened, each page once", function()
    slash("config")
    for _, name in ipairs({ "General", "Containers", "Band sets", "Profiles" }) do
      local p = m.__subcategories and m.__subcategories[name]
      if p and p.__fire then p:__fire("OnShow") end
    end
  end)
  step("3 settings: refused in combat", function() combat(true) slash("config") combat(false) end)
  step("3 a setting", function() slash("set scale 1.2") slash("set container.enabled true") end)
  step("3 a setting refused", function() slash("set container.unit banana") end)
  step("3 a verb with a wrong argument", function() slash("delete nothing") slash("new banana") slash("nonsense") end)
  step("3 combat", function() combat(true) combat(false) end)
  step("3 a loading screen", function() m.__fireEvent("PLAYER_ENTERING_WORLD", false, false) end)
  step("3 off, a verb refused, on", function() slash("disable") slash("test") slash("enable") end)

  -- the steady state
  local function warm(name, fn)
    step("(first) " .. name, fn)
    step("4 " .. name .. " x100", function() for _ = 1, 100 do fn() end end, true)
  end
  lo, hi = 25, 30
  warm("the ticker, the target standing still", tick)
  local n = 0
  warm("the ticker, the target moving in and out", function() n = n + 1 lo, hi = n % 2 == 0 and 0 or 25, n % 2 == 0 and 5 or 30 tick() end)
  warm("a target change", function() m.__fireEvent("PLAYER_TARGET_CHANGED") end)
  warm("mouseover", function() m.__fireEvent("UPDATE_MOUSEOVER_UNIT") tick() end)
  CM.Create("nameplates") CM.FlushPending()
  warm("a nameplate in and out", function()
    plate("nameplate5") m.__plates.nameplate5, m.__unitExists.nameplate5 = nil, nil
    m.__fireEvent("NAME_PLATE_UNIT_REMOVED", "nameplate5")
  end)
  warm("the spells resolved again", function() NS.Range.Rebuild() NS.Range.__rebuildNow() end)
  local miss = CM.Create("focus", { anchor = { mode = "frame", frame = { provider = "custom", name = "RMNever" } } })
  CM.FlushPending()
  warm("a frame that never comes", function() CM.RequestApply() CM.FlushPending() end)
  CM.Delete(miss) CM.FlushPending()
  step("(edges) combat in and out x100", function() for _ = 1, 100 do combat(true) combat(false) end end)
  step("(edges) 100 loading screens", function()
    for _ = 1, 100 do m.__fireEvent("PLAYER_ENTERING_WORLD", false, false) end
  end)

  local reports = {}
  if logging then
    local function report(label)
      local r, per, order = D:BuildDiagnostics(), {}, {}
      if VERBOSE then for _, l in ipairs(r.lines) do
        print("   | " .. strip(tostring(type(l) == "table" and (l.text or l.msg or l[2]) or l))) end end
      local real = NS.Diagnostics.Sections
      NS.Diagnostics.Sections = function() return {} end
      local bare = #D:BuildDiagnostics().lines
      for _, sec in ipairs(real()) do
        NS.Diagnostics.Sections = function() return { sec } end
        per[sec[1]], order[#order + 1] = #D:BuildDiagnostics().lines - bare, sec[1]
      end
      NS.Diagnostics.Sections = real
      per["(library)"], order[#order + 1] = bare, "(library)"
      reports[#reports + 1] = { label = label, n = #r.lines, capped = r.capped, per = per, order = order }
    end
    report("running")
    slash("disable") report("stood down") slash("enable")
    print("cap: " .. tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
  end
  _G.RMTestFrame = nil
  return rows, reports, #buffer
end

local rows, reports = session(true)
local normal, steady = 0, 0
print("Lines per step, logging on (" .. (FOREVER and "forever" or "retail") .. "):")
for _, r in ipairs(rows) do
  print(("%4d  %s"):format(r.n, r.name))
  if r.quiet then steady = steady + r.n elseif not r.name:find("^%(") then normal = normal + r.n end
end
print(("normal session (steps 1 to 3): %d lines"):format(normal))
print(("steady state (step 4, 100 passes): %d lines"):format(steady))
for _, r in ipairs(reports) do
  print(("report, %s: %d lines, capped=%s"):format(r.label, r.n, tostring(r.capped)))
  for _, s in ipairs(r.order) do print(("      %-14s %d lines"):format(s, r.per[s])) end
end

-- Logging off: the buffer stays empty, and what is called on a debug call's own lines is counted.
local calls, total = {}, 0
local names = { [tostring] = "tostring", [string.format] = "string.format", [table.concat] = "table.concat" }
local function hook()
  local caller = debug.getinfo(3, "Sl")
  if not caller then return end
  local file = caller.source:gsub("^@", ""):gsub("^%./", "")
  if not (spans[file] and spans[file][caller.currentline]) then return end
  local callee = debug.getinfo(2, "fSn")
  -- the console's own work, and the loader's global lookup, are not the addon's
  if (callee.source or ""):find("DebugLog", 1, true) or (callee.source or ""):find("_kit/", 1, true) then return end
  local id = file .. ":" .. caller.currentline .. " " .. (names[callee.func] or callee.name or "?")
  calls[id], total = (calls[id] or 0) + 1, total + 1
end
debug.sethook(hook, "c")
local _, _, off = session(false)
debug.sethook()
print(("logging off: %d lines in the buffer, %d calls made on the way to a debug call"):format(off, total))
local list = {}
for id, n in pairs(calls) do list[#list + 1] = ("%6d  %s"):format(n, id) end
table.sort(list)
for _, l in ipairs(list) do print(l) end
```
