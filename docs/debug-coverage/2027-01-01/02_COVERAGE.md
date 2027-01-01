# Range Master: debug coverage, coverage and counts, 2027-01-01

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Presets]`, `[BandSets]`, `[Range]`, held until logging starts | `state` | |
| F2 range to band | `[Range]` | `displays`, `ticker` | each read, on purpose (`docs/debug.md`) |
| F3 spells asked | `[Range]` | `band sets` | |
| F4 shown, hidden | `[Visibility]` | `displays` | |
| F5 displays | `[Containers]`, `[Anchor]` | `displays` | plates coming and going, on purpose |
| F6 band set chosen | `[BandSets]`, `[Set]` | `band sets` | |
| F7 band sets edited | `[BandSets]`, `[Set]` | `band sets` | |
| F8 presets | `[Presets]` | none | |
| F9 settings | `[Set]`, `[Cfg]`, `[TIMING]`, `[Containers]`, `[BandSets]` | `settings`, `timing` | |
| F10 profile, off and on | `[Profile]`, `[Set]`, `[Lifecycle]` | `state`, `lifecycle` | |
| F11 modes, combat, loading | `[Mode]`, `[Combat]`, `[World]`, `[Containers]` | `state` | |
| F12 sounds, chips, rate | `[Sound]` | `ticker` | on purpose |
| F13 skin window | `[Skin]`, `[Set]` | `settings` | |
| F14 commands, picker | `[Cmd]`, `[Anchor]` | none | |
| F15 errors | `[BandSets] button failed` | none | |
| F16 spec change | `[BandSets] spec 1480: band set 3 assigned (devourer), in place of 1`, `[Range] spells for ... spec 1480` | `band sets` | a set that stays says nothing (DC-1), and the report leaves out the player's choice (DC-2) |

## Bug reports tried

Issue #25 is still the one open bug a player saw. The CurseForge journal holds no comments for this addon.

| Report | From the log and the report today |
|---|---|
| "My Devourer shows in range at 25 to 30 yards, but Consume does not reach" (#25) | Yes. The report names the class, the spec, the band set it was given and the preset that came from, and the spells asked. The `[Range]` line gives the band, the yards and the spell that answered. |
| "The display on my nameplate is gone" (near #17) | Yes. `[Anchor]` says no nameplate, or refused by the client, and the report repeats it. |
| "My target display does not show" | Yes. `[Visibility]` names the rule, and so does the report. |
| "My displays use other colors since I deleted a band set" | Yes. `[BandSets] deleted 2 'Yours': 1 container(s) moved to set 1`. |
| "My settings changed after the update" | Yes. `[Migrate]` waits for logging to start. |
| "My spell chips are not the ones I picked" | Yes. For the selected display the report prints the list as it is now, and `[Containers] 1 spell chips (HUNTER) = ...` says what each edit on the page left. `/rm set` has its `[Set]` line. |
| "My band set changed by itself when I changed spec" (new with #25) | Yes. `[BandSets] spec 1480: band set 3 assigned (devourer), in place of 1`. At a login it waits for logging to start. |
| "I changed to Devourer and my bands did not change" (new with #25) | **No.** The log has the `[Range]` line for the new spec and nothing about the set. The report says `assigned set 1 'Demon Hunter' (from demonhunter, edited=false)`, which reads like a set that should have moved. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever gave the
same output, line for line.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 171 | 171 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, running | 78, of 1200 allowed (19 are the library's) | 78 |
| Lines in the report, stood down | 75 | 75 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 0 | 0 |

The worst case is a target that crosses the edge between two bands at every tick: 100 ticks, five seconds, 5 lines.

The first session is the one of the check of 2026-12-31, second run, unchanged, and gives the same counts. It plays a hunter
with no store per character, so it cannot see F16. A second session was added for that: a Demon Hunter with a store, who logs
in, changes spec with one shipped set and with two, edits a band, puts it back and uses **Use for this character**. On Retail
it writes 21 lines. WoW Forever has no specs, so it plays a druid there and writes 9: no set moves, as intended.

| The second session | Retail | WoW Forever |
|---|---|---|
| Lines when the set moves, one shipped set in the profile | 3 (one of them a repeat, DC-3) | no specs |
| Lines when the set moves, more than one set | 2 | no specs |
| Lines that say why a set stays | 0 (DC-1) | no specs |
| 100 more spell events with nothing changed | 0 | 0 |
| Logging off: lines, and calls on the way to a debug call | 0, 0 | 0, 0 |

A move made while logging is off is held for the next start of logging (`NS.DebugAtEnable`), which builds one short line per
move inside the library. The queue is bounded and drops repeats, so this is the login path's rule and not a finding.

Not measured: the frame picker (`tests/test_slash.lua`), and a value the client keeps secret (`tests/test_debug_displays.lua`).

The commit gate was run with this bundle in place: 1080 passed, 0 failed and 1 skipped on each client, serial and with 4 jobs;
luacheck 0 warnings and 0 errors in 139 files; the seed tool's 25 cases. The perf checks and the complexity suite were not run
again: `docs/automated-tests/20270101-144458` passed both, and no Lua has changed since its commit.

```text
cap: 1200
Lines per step, logging on (retail):
   5  1 login, first loading screen, then debug on
   2  2 range: a target appears at 25-30
   2  2 range: the target walks through four bands
   1  2 range: the client gives no range
   2  2 range: the range library raises
   2  2 range: the band's spell answers no
   2  2 range: the target is gone
   2  2 range: a spell learned, the spells resolved again
   6  2 hidden: only in combat, in and out
   2  2 hidden: the reaction rule
   2  2 container: two made
   2  2 container: renamed, duplicated, copied
   1  2 container: moved by a drag
   2  2 container: a setting of it
  11  2 container: its spell list edited on the page: a drag, a remove, an add twice, the defaults
   3  2 settings: turned down by the page: a restore with no preset, spell IDs that are not numbers
   1  2 container: reset positions
   1  2 container: deleted, then an unknown one
   5  2 container: changed in combat, flushed after
   2  2 frame anchor: the frame is missing, then found
   1  2 nameplates: a container, three plates in, one out
   6  2 nameplate: a display on the target's own, no plate, a plate
   6  2 band set: made, renamed, a band added, edited, removed
   2  2 container: closed by its strip's close mark, turned on again
   2  2 band set: a pick for this character
   3  2 band set: deleted, and the last one refused
   2  2 band set: made and undone in the dialog
   5  2 preset: Expert applied
   3  2 preset: undone, then nothing to undo
   1  2 preset: an unknown one
   5  2 preset picker: opened, a preview, closed
  10  2 preset picker: due in combat, shown after
   2  2 test mode: on, off
  11  2 sim mode: on, a step, off
   7  2 test mode: combat ends it, and refuses it
   6  2 unlock: on, combat, off
  14  2 profile: another, copied, back
   0  2 profile: deleted
   8  2 profile: reset all
   3  3 settings: opened, each page once
   3  3 settings: refused in combat
   2  3 a setting
   1  3 a setting refused
   3  3 a verb with a wrong argument
   2  3 combat
   1  3 a loading screen
   6  3 off, a verb refused, on
   0  (first) the ticker, the target standing still
   0  4 the ticker, the target standing still x100
   5  (worst case) the ticker, the target moving in and out x100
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
normal session (steps 1 to 3): 171 lines
steady state (step 4, 100 passes): 0 lines
report, running: 78 lines, capped=false
      state          5 lines
      lifecycle      3 lines
      ticker         3 lines
      displays       11 lines
      band sets      3 lines
      settings       22 lines
      events         4 lines
      rejected       1 lines
      ui             3 lines
      timing         4 lines
      (library)      19 lines
report, stood down: 75 lines, capped=false
      state          5 lines
      lifecycle      3 lines
      ticker         3 lines
      displays       11 lines
      band sets      3 lines
      settings       22 lines
      events         1 lines
      rejected       1 lines
      ui             3 lines
      timing         4 lines
      (library)      19 lines
The second session, a character's band set and its spec:
   6  login, then debug on
   3  spec: to Devourer, the one shipped set follows
   3  spec: and back
   2  spec: a second set in the profile, to Devourer
   2  spec: and back
   1  edit: a band renamed
   1  spec: the set is edited, so it stays
   1  spec: and back
   0  edit: put back
   1  Use for this character
   1  spec: the set was chosen, so it stays
   0  (first) the spell event, a set that stays
   0  4 the spell event, a set that stays x100
logging off: 0 lines in the buffer, 0 calls made on the way to a debug call
logging off, second session: 0 lines, 0 calls
```

## The script

From the addon's root: `KA0S_KIT_CLIENT=forever ka0s-bounded lua <this file> lines` (no variable for Retail, no `lines` for the
counts alone).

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
  -- The clock moves with the ticker, a twentieth of a second a tick; a step of the player's takes two.
  local function pass(seconds) m.__now = (m.__now or 0) + (seconds or 2) end
  local function step(name, fn, quiet)
    pass()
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
  local function tick(seconds)
    pass(seconds or 0.05)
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
    for _, b in ipairs({ { 0, 5 }, { 5, 8 }, { 30, 35 }, { 40, 45 } }) do lo, hi = b[1], b[2] tick(2) end
  end)
  step("2 range: the client gives no range", function()
    inRange = nil lo, hi = nil, nil tick(2)
  end)
  step("2 range: the range library raises", function()
    LRC.GetRange = function() error("no") end tick(2)
    LRC.GetRange = function() return lo, hi end inRange = true lo, hi = 25, 30 tick(2)
  end)
  step("2 range: the band's spell answers no", function() inRange = false tick(2) inRange = true tick(2) end)
  step("2 range: the target is gone", function()
    m.__unitExists.target = nil m.__fireEvent("PLAYER_TARGET_CHANGED") tick(2)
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
    pass() combat(true) tick(2) combat(false) tick(2)
    assert(CM.SetField(first(), "visibility.combat", "any")) CM.FlushPending()
  end)
  step("2 hidden: the reaction rule", function()
    assert(CM.SetField(first(), "visibility.reaction", "friendly")) CM.FlushPending() tick(2)
    CM.SetField(first(), "visibility.reaction", "any") CM.FlushPending() tick(2)
  end)

  -- containers
  local a, b
  step("2 container: two made", function() a = CM.Create("focus") b = CM.Create("pet") CM.FlushPending() end)
  step("2 container: renamed, duplicated, copied", function()
    CM.Rename(a, "Watch") CM.Duplicate(a) CM.CopySettings(a, b) CM.FlushPending()
  end)
  step("2 container: moved by a drag", function() CM.SetPosition(a, "CENTER", "CENTER", 40, 60) CM.FlushPending() end)
  step("2 container: a setting of it", function() slash("set container.enabled false") slash("set container.enabled true") end)
  -- the Spell chips tab of the settings page, drawn for the first container: its list's own handlers
  step("2 container: its spell list edited on the page: a drag, a remove, an add twice, the defaults", function()
    NS.SelectContainer(first())
    local function tab()
      local panel, ctx = m.__subcategories["Containers"], nil
      panel:Show() panel:__fire("OnShow")
      for _, c in ipairs(NS.Helpers.__panels()) do if c.pageKey == "containers" and c.scroll then ctx = c end end
      ctx.activeSection, ctx.sectionTabs = "containers_display", { containers_display = "Spell chips" }
      NS.__renderContainersPage(ctx)
      return ctx
    end
    local function named(ctx, text)
      local function walk(w)
        for _, child in ipairs(w.children or {}) do
          if child.labelText == text or child.text == text then return child end
          local hit = walk(child)
          if hit then return hit end
        end
      end
      return assert(walk(ctx.scroll), text)
    end
    local ctx = tab() ctx.rmChipList.onMove(1, 2)
    ctx = tab() ctx.rmChipRows[1].rmRemove:__fire("OnClick")
    ctx = tab() named(ctx, "Add a spell"):__fire("OnEnterPressed", "30451")
    ctx = tab() named(ctx, "Add a spell"):__fire("OnEnterPressed", "30451")
    ctx = tab() named(ctx, "Use class defaults"):__fire("OnClick")
    m.__subcategories["Containers"]:Hide()
    CM.FlushPending()
  end)
  -- what a settings page and a dialog turn down
  step("2 settings: turned down by the page: a restore with no preset, spell IDs that are not numbers", function()
    local bare = BS.Create("Bare", { { from = 0, label = "A", rule = { type = "spell", role = "ranged" } } })
    NS.ShowRestoreBandSetDialog(bare)
    for _, it in ipairs(NS.__bandItems(bare, BS.Get(bare), 1)) do
      if it.label == "Spell IDs" then it.set("Arcane Shot") end
    end
    BS.Delete(bare) CM.FlushPending()
  end)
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

  step("2 nameplate: a display on the target's own, no plate, a plate", function()
    local own = CM.Create("target", { anchor = { mode = "nameplate" } }) CM.FlushPending()
    local real = m.C_NamePlate.GetNamePlateForUnit
    local f = m.CreateFrame("Frame")
    rawset(f, "IsForbidden", function() return false end)
    m.C_NamePlate.GetNamePlateForUnit = function(u) if u == "target" then return f end return real(u) end
    m.__fireEvent("PLAYER_TARGET_CHANGED")
    m.C_NamePlate.GetNamePlateForUnit = real
    CM.Delete(own) CM.FlushPending()
  end)

  -- band sets
  local set
  step("2 band set: made, renamed, a band added, edited, removed", function()
    set = BS.Create("Mine") BS.Rename(set, "Yours")
    BS.AddBand(set) BS.SetBand(set, 1, "to", 6) BS.SetBand(set, 1, "label", "NEAR") BS.SetBandRule(set, 1, { type = "gap" })
    BS.SetBandSound(set, 1, "Alarm") BS.RemoveBand(set, 1)
  end)
  step("2 container: closed by its strip's close mark, turned on again", function()
    NS.Anchors.Screen.__marks(NS.Container.Get(first())).close() CM.FlushPending()
    CM.SetField(first(), "enabled", true) CM.FlushPending()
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
  -- Five seconds on the edge of two bands: not a steady state, the most a display may write.
  local function worst(name, fn)
    step("(worst case) " .. name .. " x100", function() for _ = 1, 100 do fn() end end)
  end
  lo, hi = 25, 30
  warm("the ticker, the target standing still", tick)
  local n = 0
  worst("the ticker, the target moving in and out", function() n = n + 1 lo, hi = n % 2 == 0 and 0 or 25, n % 2 == 0 and 5 or 30 tick() end)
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

-- The second session: a character with a store of its own, so that its band set is assigned, and a spec
-- that changes. Retail plays a Demon Hunter (577 Havoc, 1480 Devourer); WoW Forever has no specs.
local function respec(logging)
  local NS, m = {}, buildMocks()
  _G.RangeMasterDB = nil
  m.__context.class, m.__context.classToken = "Player", FOREVER and "DRUID" or "DEMONHUNTER"
  m.C_SpellBook.IsSpellKnown = function() return true end
  m.C_Spell.IsSpellUsable = function() return true, false end
  m.C_Spell.IsSpellInRange = function() return true end
  m.C_Spell.GetSpellInfo = function(id)
    return { name = "Spell " .. tostring(id), spellID = tonumber(id) or 75, iconID = 1, castTime = 0, minRange = 0, maxRange = 25 }
  end
  Loader.loadAll(LIB, NS, m) Loader.loadAll(RC, NS, m) Loader.loadAll(FILES, NS, m)
  local spec = 577
  if not FOREVER then NS.Compat.PlayerSpecID = function() return spec end end
  NS.addon:OnInitialize()
  NS.db.char = {}
  NS.addon:OnEnable()
  local D, BS, Choice, buffer, rows = NS.DebugLog, NS.BandSets, NS.BandSetChoice, NS.DebugLog.buffer, {}
  local function strip(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local function change(to) spec = to m.__fireEvent("SPELLS_CHANGED") NS.Range.__rebuildNow() end
  local function step(name, fn, quiet)
    m.__now = (m.__now or 0) + 2
    local before = #buffer
    local ok, err = pcall(fn)
    if not ok then io.stderr:write("STEP FAILED ", name, ": ", tostring(err), "\n") end
    for _ = 1, 3 do pcall(m.__fireTimers) end
    rows[#rows + 1] = { name = name, n = #buffer - before, quiet = quiet }
    if VERBOSE and logging then
      print(("-- %s: %d"):format(name, #buffer - before))
      for i = before + 1, #buffer do print("   " .. strip(buffer[i])) end
      for _, l in ipairs(D:BuildDiagnostics().lines) do
        l = strip(tostring(type(l) == "table" and (l.text or l.msg or l[2]) or l))
        if l:find("class .- spec") then print("   report: " .. l) end
      end
    end
  end
  local function assigned() return Choice.Assigned() end
  step("login, then debug on", function()
    m.__fireEvent("PLAYER_ENTERING_WORLD", true, false)
    if logging then D:SetEnabled(true) end
  end)
  NS.HidePresetPicker()
  step("spec: to Devourer, the one shipped set follows", function() change(1480) end)
  step("spec: and back", function() change(577) end)
  step("spec: a second set in the profile, to Devourer", function() BS.Create(nil, "healer") change(1480) end)
  step("spec: and back", function() change(577) end)
  step("edit: a band renamed", function() BS.SetBand(assigned(), 1, "label", "MINE") end)
  step("spec: the set is edited, so it stays", function() change(1480) end)
  step("spec: and back", function() change(577) end)
  step("edit: put back", function() BS.ReplaceWithPreset(assigned(), BS.Get(assigned()).origin) end)
  step("Use for this character", function() Choice.Assign(assigned()) end)
  step("spec: the set was chosen, so it stays", function() change(1480) end)
  local function warm(name, fn)
    step("(first) " .. name, fn)
    step("4 " .. name .. " x100", function() for _ = 1, 100 do fn() end end, true)
  end
  warm("the spell event, a set that stays", function() change(spec) end)
  return rows, #buffer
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

print("The second session, a character's band set and its spec:")
for _, r in ipairs((respec(true))) do print(("%4d  %s"):format(r.n, r.name)) end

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
local offFirst, totalFirst = off, total
debug.sethook(hook, "c")
local _, off2 = respec(false)
debug.sethook()
print(("logging off: %d lines in the buffer, %d calls made on the way to a debug call"):format(offFirst, totalFirst))
print(("logging off, second session: %d lines, %d calls"):format(off2, total - totalFirst))
local list = {}
for id, n in pairs(calls) do list[#list + 1] = ("%6d  %s"):format(n, id) end
table.sort(list)
for _, l in ipairs(list) do print(l) end
```
