-- tests/debug_env.lua — the shared harness of the debug-line suites (tests/test_debug_*.lua): the real
-- console with logging on, its lines read back as "[Tag] text", and a clock the case moves by hand.
-- Not a suite: each suite loads it with dofile.
--
-- Lines are read out of the library's own buffer, so a gate that drops a line drops it here too.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks

local D = {}

--- `fn` with chat swallowed (SetEnabled and the refusals print).
function D.quietly(fn, ...)
  local cf = M.DEFAULT_CHAT_FRAME
  local old = rawget(cf, "AddMessage")
  cf.AddMessage = function() end
  local ok, err = pcall(fn, ...)
  cf.AddMessage = old
  if not ok then error(err, 0) end
end

--- Switch session logging, quietly.
function D.logging(on) D.quietly(NS.DebugLog.SetEnabled, NS.DebugLog, on) end

--- The console's lines holding `needle` (all of them without one), from the "[Tag]" on.
function D.lines(needle)
  local out = {}
  for _, l in ipairs(NS.DebugLog.buffer) do
    if not needle or l:find(needle, 1, true) then out[#out + 1] = l:match("%[%a+%].*$") or l end
  end
  return out
end

--- The last line holding `needle`, or nil.
function D.last(needle)
  local l = D.lines(needle)
  return l[#l]
end

--- Every line as one string, for an assertion's message.
function D.all() return "\n  " .. table.concat(D.lines(), "\n  ") end

--- Run `body(advance)` with logging on over an empty console. `advance(seconds)` moves GetTime and
--- runs the one-shot timers that fall due, in order. Everything is put back however the case ends.
function D.on(body)
  local savedNow, timer = M.__now, M.C_Timer
  local queue = {}
  M.__now = 1000
  M.C_Timer = setmetatable({
    NewTimer = function(delay, fn)
      local t = { at = M.__now + delay, fn = fn }
      function t.Cancel() t.dead = true end
      queue[#queue + 1] = t
      return t
    end,
  }, { __index = timer })
  local function advance(seconds)
    local target = M.__now + seconds
    while true do
      local due
      for _, t in ipairs(queue) do
        if not t.dead and t.at <= target + 1e-9 and (not due or t.at < due.at) then due = t end
      end
      if not due then break end
      M.__now, due.dead = math.max(M.__now, due.at), true
      due.fn()
    end
    M.__now = target
  end
  D.logging(true)
  NS.DebugLog:Clear()
  local ok, err = pcall(body, advance, queue)
  D.logging(false)
  NS.DebugLog:Clear()
  M.__now, M.C_Timer = savedNow, timer
  if not ok then error(err, 0) end
end

--- What `fn` leaves for the moment logging is turned on: `fn` runs with logging off over an empty
--- console and an empty at-enable queue, then logging goes on and `check()` reads the lines.
function D.heldBy(fn, check)
  D.logging(true)
  D.logging(false)
  NS.DebugLog:Clear()
  local ok, err = pcall(fn)
  if ok and #NS.DebugLog.buffer > 0 then ok, err = false, "written with logging off:" .. D.all() end
  D.logging(true)
  if ok then ok, err = pcall(check) end
  D.logging(false)
  NS.DebugLog:Clear()
  if not ok then error(err, 0) end
end

return D
