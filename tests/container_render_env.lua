-- tests/container_render_env.lua — the shared harness of the renderer suites
-- (tests/test_container_render.lua, tests/test_container_art.lua, tests/test_container_caption.lua):
-- a fresh profile under the kit's paint recorder, a container on a fresh Melee / Ranged set, and the
-- spies and color checks the cases share. Not a suite: each renderer suite loads it with dofile.
--
-- Every case runs on a FRESH profile with the kit's paint recorder installed (tests/_kit/
-- mock_paint.lua: textures and font strings that remember what they were told), so the instance's
-- regions are distinct objects a spy can be laid on. The renderer's pool is dropped before and after,
-- so every case builds its own frames under the recorder.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local assertTrue = T.assertTrue


local CM, B, Container = NS.CM, NS.BandSets, NS.Container
local installPaint = dofile("tests/_kit/mock_paint.lua")

local function withRenderer(body, classToken)
  local savedDb, savedClass, savedFriend = NS.db, M.__context.classToken, M.UnitIsFriend
  local LRC = M.LibStub("LibRangeCheck-3.0", true)
  local savedGet, hadTarget = LRC.GetRange, M.__unitExists.target
  if classToken then M.__context.classToken = classToken end
  local restorePaint = installPaint(M)
  local p = {}
  NS.db = { profile = p, global = savedDb.global }
  CM.__reset()
  Container.__reset()
  LRC.GetRange = function() return 20, 25 end
  M.__unitExists.target = true
  local ok, err = pcall(function()
    NS.Database.PrepareProfile(p)
    body(p, LRC)
  end)
  Container.__reset()
  CM.__reset()
  restorePaint()
  NS.db = savedDb
  M.__context.classToken, M.UnitIsFriend = savedClass, savedFriend
  LRC.GetRange, M.__unitExists.target = savedGet, hadTarget
  if not ok then error(err, 0) end
end

--- A target container on a fresh Melee / Ranged set, applied (the next frame's flush run now).
local function newContainer(opts)
  local setId = B.Create("Test bands", "melee_ranged")
  opts = opts or {}
  opts.bandSet = opts.bandSet or setId
  -- These cases pin the two-element layout; the one-line join has its own (below).
  opts.layout = opts.layout or {}
  if opts.layout.joinText == nil then opts.layout.joinText = false end
  local id = CM.Create(opts.unit or "target", opts)
  CM.FlushPending()
  return id, setId, Container.Get(id)
end

--- Count calls of `method` on `obj` while `fn` runs; the method still runs.
local function count(obj, method, fn)
  local real, raw, n = obj[method], rawget(obj, method), 0
  rawset(obj, method, function(...) n = n + 1; return real(...) end)
  local ok, err = pcall(fn)
  rawset(obj, method, raw)
  if not ok then error(err, 0) end
  return n
end

local function color3(t) return { t[1], t[2], t[3] } end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function assertColor(got, want, msg)
  assertTrue(got ~= nil, msg .. ": nothing was painted")
  if got.r then got = { got.r, got.g, got.b } end
  local r, g, b = want.r or want[1], want.g or want[2], want.b or want[3]
  assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b),
    ("%s: got %.3f %.3f %.3f, want %.3f %.3f %.3f"):format(msg, got[1], got[2], got[3], r, g, b))
end

local function band(setId, i) return B.Get(setId).bands[i] end

--- The Display entry's Shape and Style rows' choices that are art: the shapes but Bar and Spell
--- icon, and every style. The art, the element and the panel must agree on these lists.
local function artChoices()
  local shapes, styles
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if row.path == "container.elements.indicator.shape" then shapes = row.sorting end
    if row.path == "container.elements.indicator.style" then styles = row.sorting end
  end
  local art = {}
  for _, s in ipairs(shapes or {}) do
    if s ~= "bar" and s ~= "icon" then art[#art + 1] = s end
  end
  return art, styles or {}
end

return {
  withRenderer = withRenderer, newContainer = newContainer, count = count, color3 = color3,
  near = near, assertColor = assertColor, band = band, artChoices = artChoices,
}
