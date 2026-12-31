-- tests/test_debug_cost.lua — a debug call's own lines cost nothing with logging off (debug-logging-§4):
-- no argument of one calls a function or joins text. The console turns every argument
-- into text itself, safely, so the values are passed as they are.
--
-- Read out of the source, because the cost is in the call's arguments, which run before any gate.

local T = _G.RM_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local Loader = dofile("tests/_kit/loader.lua")

-- The calls whose arguments run behind a check that logging is on, and how many each file may hold.
local GATED = {
  ["core/Bus.lua"] = 1,                  -- the joined list, inside the NS.State.debug branch
  ["modules/BandSets.lua"] = 2,          -- told(), which returns first while logging is off
  ["modules/Trace.lua"] = 3,             -- entered with logging on alone (its header)
  ["modules/Anchors_Nameplate.lua"] = 2, -- the gates' keys, each behind NS.State.debug
  ["modules/Sounds.lua"] = 1,            -- the gate's key, behind NS.State.debug
  ["settings/BandSets.lua"] = 1,         -- the same, for a caught error
  ["modules/ContainerManager.lua"] = 1,  -- the held apply's count, on a line that asks first
}

--- `src` with comments and strings blanked, so a call named in one is not found.
local function code(src)
  src = src:gsub('"[^"\n]*"', '""'):gsub("%-%-[^\n]*", "")
  return src
end

--- How many debug calls in `src` have an argument that calls or joins.
local function costly(src)
  local n, found = 0, {}
  for args in code(src):gmatch("NS%.Debug%w*(%b())") do
    local inner = args:sub(2, -2):gsub("%.%.%.", "")   -- a vararg joins nothing
    if inner:find("[%w_]%s*%(") or inner:find("..", 1, true) then
      n = n + 1
      found[#found + 1] = args
    end
  end
  return n, found
end

test("debug cost: no debug call works for its arguments before the check that logging is on", function()
  -- red under: `NS.Debug(tag, fmt, tostring(x))`, a name looked up or a key joined on the call's own line.
  local seen = 0
  for _, path in ipairs(Loader.tocFiles("RangeMaster.toc")) do
    local f = assert(io.open(path, "rb"))
    local src = f:read("*a")
    f:close()
    local n, found = costly(src)
    if src:find("NS%.Debug%w*%(") then seen = seen + 1 end
    assertEqual(n, GATED[path] or 0, path .. " " .. table.concat(found, " "))
  end
  assertTrue(seen > 10, "the scan found the addon's debug calls")
end)

test("debug cost: the scan is falsifiable", function()
  assertEqual((costly('NS.Debug("A", "%s", tostring(x))')), 1)
  assertEqual((costly('NS.Debug("A", "%d", #NS.CM.List())')), 1)
  assertEqual((costly('NS.DebugOnce("k:" .. id, "A", "x")')), 1)
  assertEqual((costly('NS.Debug("A (b)", "%s", x) -- tostring(x)')), 0)
  assertEqual((costly('NS.Debug(tag, fmt, ...)')), 0)
end)

test("debug cost: a drawing that changes asks the modes nothing for its line while logging is off", function()
  -- red under: Preview.Refresh working out what the mode line said before NS.State.debug.
  local realPreview, realRun, asked = NS.Preview.Kind, NS.IsSimMode, 0
  local wasOn = NS.State.debug
  NS.State.debug = false
  local kind = "test"
  NS.Preview.Kind = function() return kind end
  NS.IsSimMode = function(...)
    if (debug.getinfo(2, "S").source or ""):find("Preview.lua", 1, true) then asked = asked + 1 end
    return realRun(...)
  end
  local ok, err = pcall(function()
    NS.Preview.Refresh()
    kind = nil
    NS.Preview.Refresh()
  end)
  NS.Preview.Kind, NS.IsSimMode, NS.State.debug = realPreview, realRun, wasOn
  assertTrue(ok, tostring(err))
  assertEqual(asked, 0)
end)
