-- tests/test_container_layout.lua — the renderer's layout (modules/Container.lua, Instance:Layout):
-- every caption position (off, the four inside sides, the four outside sides) by sizing (fit, fixed)
-- by direction (row, column) by alignment (left, center, right), pinned as a snapshot of the root's
-- size, every cell's anchor, the caption's anchor and its reach over the root's top and bottom.
--
-- A characterization suite (RNG-2): written against the layout as it stood before Instance:Layout,
-- Paint and Render were split under the release gate's CCN 15, so the split is proved to move no
-- pixel. A real layout change regenerates GOLDEN on purpose, never to quiet a failure.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual = T.test, T.assertEqual

local CM, B, Container = NS.CM, NS.BandSets, NS.Container
local installPaint = dofile("tests/_kit/mock_paint.lua")

--- `body()` on a fresh profile under the paint recorder, the target at 20 to 25 yd.
local function withRenderer(body)
  local savedDb = NS.db
  local LRC = M.LibStub("LibRangeCheck-3.0", true)
  local savedGet, hadTarget = LRC.GetRange, M.__unitExists.target
  local restorePaint = installPaint(M)
  local p = {}
  NS.db = { profile = p, global = savedDb.global }
  CM.__reset()
  Container.__reset()
  LRC.GetRange = function() return 20, 25 end
  M.__unitExists.target = true
  local ok, err = pcall(function()
    NS.Database.PrepareProfile(p)
    body()
  end)
  Container.__reset()
  CM.__reset()
  restorePaint()
  NS.db = savedDb
  LRC.GetRange, M.__unitExists.target = savedGet, hadTarget
  if not ok then error(err, 0) end
end

local POSITIONS = { "off", "top", "bottom", "left", "right",
  "outsideTop", "outsideBottom", "outsideLeft", "outsideRight" }
local SIZINGS, DIRECTIONS, ALIGNS = { "fit", "fixed" }, { "row", "column" }, { "left", "center", "right" }

local function num(v) return ("%.2f"):format(v) end

--- One element's or the caption's last anchor, as the recorder saw it: "POINT>RELPOINT@x,y".
local function anchor(region)
  local a = region.__lastPoint or {}
  return ("%s>%s@%s,%s"):format(tostring(a[1]), tostring(a[3]), num(a[4] or 0), num(a[5] or 0))
end

--- Record every SetPoint `region` takes from now on (the base mock's frames keep no anchor).
local function recordPoints(region)
  local real = region.SetPoint
  rawset(region, "SetPoint", function(self, ...)
    self.__lastPoint = { ... }
    return real(self, ...)
  end)
end

-- Each cell's and the caption's measure (width, height), all different, laid over what was measured.
local SIZES = { indicator = { 18, 18 }, number = { 50, 14 }, text = { 30, 12 }, caption = { 40, 13 } }

--- A target container laid out for one cell of the matrix, on a fresh band set: answers its id and
--- the set's.
local function newCell(pos, sizing, dir, align)
  local setId = B.Create("Layout bands", "melee_ranged")
  local label = { enabled = pos ~= "off", gap = 2, align = align }
  if pos ~= "off" then label.position = pos end
  local id = CM.Create("target", {
    bandSet = setId,
    layout = { joinText = false, sizing = sizing, width = 200, height = 80, padding = 4, spacing = 3,
      direction = dir, align = align },
    label = label,
    -- Three cells of three sizes, so the cross-axis centering and the spacing both show.
    elements = { indicator = { enabled = true, size = 18 }, text = { enabled = true } },
  })
  CM.FlushPending()
  return id, setId
end

--- Fixed measures, so the snapshot is the layout's arithmetic alone: a client's font metrics (the
--- kit measures text per client profile) never move it. Every region's anchor is recorded from here.
local function fixMeasures(inst)
  for name, el in pairs(inst.elements) do
    local size = SIZES[name]
    if size and el.on then el.w, el.h = size[1], size[2] end
    if el.frame then recordPoints(el.frame) end
  end
  local cap = inst.caption
  if not cap then return end
  if cap.on then cap.w, cap.h = SIZES.caption[1], SIZES.caption[2] end
  if cap.fs then recordPoints(cap.fs) end
end

--- The laid-out instance as one line: the root's size, each drawn cell's anchor, the caption's.
local function describe(inst, head)
  local parts = { ("%s %sx%s"):format(head, num(inst.width), num(inst.height)) }
  for _, name in ipairs({ "indicator", "number", "text", "spells" }) do
    local el = inst.elements[name]
    if el and el.on and el.w > 0 then parts[#parts + 1] = name .. "=" .. anchor(el.frame) end
  end
  local cap = inst.caption
  if cap and cap.on then
    parts[#parts + 1] = "caption=" .. anchor(cap.fs)
    parts[#parts + 1] = ("reach=%s,%s"):format(num(inst.captionLift or 0), num(inst.captionDrop or 0))
  end
  return table.concat(parts, " ")
end

--- The laid-out instance for one cell of the matrix, as one line.
local function snapshot(pos, sizing, dir, align)
  local id, setId = newCell(pos, sizing, dir, align)
  local inst = Container.Get(id)
  fixMeasures(inst)
  inst:Layout()
  local line = describe(inst, ("%s/%s/%s/%s"):format(pos, sizing, dir, align))
  CM.Delete(id)
  CM.FlushPending()
  B.Delete(setId)
  return line
end

local GOLDEN = {
    "off/fit/row/left 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00",
    "off/fit/row/center 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00",
    "off/fit/row/right 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00",
    "off/fit/column/left 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00",
    "off/fit/column/center 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00",
    "off/fit/column/right 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00",
    "off/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00",
    "off/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-31.00 number=TOPLEFT>TOPLEFT@69.00,-33.00 text=TOPLEFT>TOPLEFT@122.00,-34.00",
    "off/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00",
    "off/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00",
    "off/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-15.00 number=TOPLEFT>TOPLEFT@75.00,-36.00 text=TOPLEFT>TOPLEFT@85.00,-53.00",
    "off/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00",
    "top/fit/row/left 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-19.00 number=TOPLEFT>TOPLEFT@25.00,-21.00 text=TOPLEFT>TOPLEFT@78.00,-22.00 caption=TOPLEFT>TOPLEFT@4.00,-4.00 reach=0.00,0.00",
    "top/fit/row/center 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-19.00 number=TOPLEFT>TOPLEFT@25.00,-21.00 text=TOPLEFT>TOPLEFT@78.00,-22.00 caption=TOP>TOPLEFT@56.00,-4.00 reach=0.00,0.00",
    "top/fit/row/right 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-19.00 number=TOPLEFT>TOPLEFT@25.00,-21.00 text=TOPLEFT>TOPLEFT@78.00,-22.00 caption=TOPRIGHT>TOPLEFT@108.00,-4.00 reach=0.00,0.00",
    "top/fit/column/left 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-19.00 number=TOPLEFT>TOPLEFT@4.00,-40.00 text=TOPLEFT>TOPLEFT@14.00,-57.00 caption=TOPLEFT>TOPLEFT@4.00,-4.00 reach=0.00,0.00",
    "top/fit/column/center 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-19.00 number=TOPLEFT>TOPLEFT@4.00,-40.00 text=TOPLEFT>TOPLEFT@14.00,-57.00 caption=TOP>TOPLEFT@29.00,-4.00 reach=0.00,0.00",
    "top/fit/column/right 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-19.00 number=TOPLEFT>TOPLEFT@4.00,-40.00 text=TOPLEFT>TOPLEFT@14.00,-57.00 caption=TOPRIGHT>TOPLEFT@54.00,-4.00 reach=0.00,0.00",
    "top/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-38.50 number=TOPLEFT>TOPLEFT@25.00,-40.50 text=TOPLEFT>TOPLEFT@78.00,-41.50 caption=TOPLEFT>TOPLEFT@4.00,-23.50 reach=0.00,0.00",
    "top/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-38.50 number=TOPLEFT>TOPLEFT@69.00,-40.50 text=TOPLEFT>TOPLEFT@122.00,-41.50 caption=TOP>TOPLEFT@100.00,-23.50 reach=0.00,0.00",
    "top/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-38.50 number=TOPLEFT>TOPLEFT@113.00,-40.50 text=TOPLEFT>TOPLEFT@166.00,-41.50 caption=TOPRIGHT>TOPLEFT@196.00,-23.50 reach=0.00,0.00",
    "top/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-22.50 number=TOPLEFT>TOPLEFT@4.00,-43.50 text=TOPLEFT>TOPLEFT@14.00,-60.50 caption=TOPLEFT>TOPLEFT@4.00,-7.50 reach=0.00,0.00",
    "top/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-22.50 number=TOPLEFT>TOPLEFT@75.00,-43.50 text=TOPLEFT>TOPLEFT@85.00,-60.50 caption=TOP>TOPLEFT@100.00,-7.50 reach=0.00,0.00",
    "top/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-22.50 number=TOPLEFT>TOPLEFT@146.00,-43.50 text=TOPLEFT>TOPLEFT@156.00,-60.50 caption=TOPRIGHT>TOPLEFT@196.00,-7.50 reach=0.00,0.00",
    "bottom/fit/row/left 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPLEFT>TOPLEFT@4.00,-24.00 reach=0.00,0.00",
    "bottom/fit/row/center 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOP>TOPLEFT@56.00,-24.00 reach=0.00,0.00",
    "bottom/fit/row/right 112.00x41.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPRIGHT>TOPLEFT@108.00,-24.00 reach=0.00,0.00",
    "bottom/fit/column/left 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPLEFT>TOPLEFT@4.00,-56.00 reach=0.00,0.00",
    "bottom/fit/column/center 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOP>TOPLEFT@29.00,-56.00 reach=0.00,0.00",
    "bottom/fit/column/right 58.00x73.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPRIGHT>TOPLEFT@54.00,-56.00 reach=0.00,0.00",
    "bottom/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-23.50 number=TOPLEFT>TOPLEFT@25.00,-25.50 text=TOPLEFT>TOPLEFT@78.00,-26.50 caption=TOPLEFT>TOPLEFT@4.00,-43.50 reach=0.00,0.00",
    "bottom/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-23.50 number=TOPLEFT>TOPLEFT@69.00,-25.50 text=TOPLEFT>TOPLEFT@122.00,-26.50 caption=TOP>TOPLEFT@100.00,-43.50 reach=0.00,0.00",
    "bottom/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-23.50 number=TOPLEFT>TOPLEFT@113.00,-25.50 text=TOPLEFT>TOPLEFT@166.00,-26.50 caption=TOPRIGHT>TOPLEFT@196.00,-43.50 reach=0.00,0.00",
    "bottom/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-7.50 number=TOPLEFT>TOPLEFT@4.00,-28.50 text=TOPLEFT>TOPLEFT@14.00,-45.50 caption=TOPLEFT>TOPLEFT@4.00,-59.50 reach=0.00,0.00",
    "bottom/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-7.50 number=TOPLEFT>TOPLEFT@75.00,-28.50 text=TOPLEFT>TOPLEFT@85.00,-45.50 caption=TOP>TOPLEFT@100.00,-59.50 reach=0.00,0.00",
    "bottom/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-7.50 number=TOPLEFT>TOPLEFT@146.00,-28.50 text=TOPLEFT>TOPLEFT@156.00,-45.50 caption=TOPRIGHT>TOPLEFT@196.00,-59.50 reach=0.00,0.00",
    "left/fit/row/left 154.00x26.00 indicator=TOPLEFT>TOPLEFT@46.00,-4.00 number=TOPLEFT>TOPLEFT@67.00,-6.00 text=TOPLEFT>TOPLEFT@120.00,-7.00 caption=TOPRIGHT>TOPLEFT@44.00,-6.50 reach=0.00,0.00",
    "left/fit/row/center 154.00x26.00 indicator=TOPLEFT>TOPLEFT@46.00,-4.00 number=TOPLEFT>TOPLEFT@67.00,-6.00 text=TOPLEFT>TOPLEFT@120.00,-7.00 caption=TOPRIGHT>TOPLEFT@44.00,-6.50 reach=0.00,0.00",
    "left/fit/row/right 154.00x26.00 indicator=TOPLEFT>TOPLEFT@46.00,-4.00 number=TOPLEFT>TOPLEFT@67.00,-6.00 text=TOPLEFT>TOPLEFT@120.00,-7.00 caption=TOPRIGHT>TOPLEFT@44.00,-6.50 reach=0.00,0.00",
    "left/fit/column/left 100.00x58.00 indicator=TOPLEFT>TOPLEFT@62.00,-4.00 number=TOPLEFT>TOPLEFT@46.00,-25.00 text=TOPLEFT>TOPLEFT@56.00,-42.00 caption=TOPRIGHT>TOPLEFT@44.00,-22.50 reach=0.00,0.00",
    "left/fit/column/center 100.00x58.00 indicator=TOPLEFT>TOPLEFT@62.00,-4.00 number=TOPLEFT>TOPLEFT@46.00,-25.00 text=TOPLEFT>TOPLEFT@56.00,-42.00 caption=TOPRIGHT>TOPLEFT@44.00,-22.50 reach=0.00,0.00",
    "left/fit/column/right 100.00x58.00 indicator=TOPLEFT>TOPLEFT@62.00,-4.00 number=TOPLEFT>TOPLEFT@46.00,-25.00 text=TOPLEFT>TOPLEFT@56.00,-42.00 caption=TOPRIGHT>TOPLEFT@44.00,-22.50 reach=0.00,0.00",
    "left/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@46.00,-31.00 number=TOPLEFT>TOPLEFT@67.00,-33.00 text=TOPLEFT>TOPLEFT@120.00,-34.00 caption=TOPRIGHT>TOPLEFT@44.00,-33.50 reach=0.00,0.00",
    "left/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@69.00,-31.00 number=TOPLEFT>TOPLEFT@90.00,-33.00 text=TOPLEFT>TOPLEFT@143.00,-34.00 caption=TOPRIGHT>TOPLEFT@67.00,-33.50 reach=0.00,0.00",
    "left/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00 caption=TOPRIGHT>TOPLEFT@90.00,-33.50 reach=0.00,0.00",
    "left/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@62.00,-15.00 number=TOPLEFT>TOPLEFT@46.00,-36.00 text=TOPLEFT>TOPLEFT@56.00,-53.00 caption=TOPRIGHT>TOPLEFT@44.00,-33.50 reach=0.00,0.00",
    "left/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@112.00,-15.00 number=TOPLEFT>TOPLEFT@96.00,-36.00 text=TOPLEFT>TOPLEFT@106.00,-53.00 caption=TOPRIGHT>TOPLEFT@94.00,-33.50 reach=0.00,0.00",
    "left/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00 caption=TOPRIGHT>TOPLEFT@144.00,-33.50 reach=0.00,0.00",
    "right/fit/row/left 154.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPLEFT>TOPLEFT@110.00,-6.50 reach=0.00,0.00",
    "right/fit/row/center 154.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPLEFT>TOPLEFT@110.00,-6.50 reach=0.00,0.00",
    "right/fit/row/right 154.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPLEFT>TOPLEFT@110.00,-6.50 reach=0.00,0.00",
    "right/fit/column/left 100.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPLEFT>TOPLEFT@56.00,-22.50 reach=0.00,0.00",
    "right/fit/column/center 100.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPLEFT>TOPLEFT@56.00,-22.50 reach=0.00,0.00",
    "right/fit/column/right 100.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPLEFT>TOPLEFT@56.00,-22.50 reach=0.00,0.00",
    "right/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00 caption=TOPLEFT>TOPLEFT@110.00,-33.50 reach=0.00,0.00",
    "right/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@27.00,-31.00 number=TOPLEFT>TOPLEFT@48.00,-33.00 text=TOPLEFT>TOPLEFT@101.00,-34.00 caption=TOPLEFT>TOPLEFT@133.00,-33.50 reach=0.00,0.00",
    "right/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@50.00,-31.00 number=TOPLEFT>TOPLEFT@71.00,-33.00 text=TOPLEFT>TOPLEFT@124.00,-34.00 caption=TOPLEFT>TOPLEFT@156.00,-33.50 reach=0.00,0.00",
    "right/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00 caption=TOPLEFT>TOPLEFT@56.00,-33.50 reach=0.00,0.00",
    "right/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@70.00,-15.00 number=TOPLEFT>TOPLEFT@54.00,-36.00 text=TOPLEFT>TOPLEFT@64.00,-53.00 caption=TOPLEFT>TOPLEFT@106.00,-33.50 reach=0.00,0.00",
    "right/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@120.00,-15.00 number=TOPLEFT>TOPLEFT@104.00,-36.00 text=TOPLEFT>TOPLEFT@114.00,-53.00 caption=TOPLEFT>TOPLEFT@156.00,-33.50 reach=0.00,0.00",
    "outsideTop/fit/row/left 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=BOTTOMLEFT>TOPLEFT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fit/row/center 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=BOTTOM>TOP@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fit/row/right 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=BOTTOMRIGHT>TOPRIGHT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fit/column/left 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=BOTTOMLEFT>TOPLEFT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fit/column/center 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=BOTTOM>TOP@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fit/column/right 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=BOTTOMRIGHT>TOPRIGHT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00 caption=BOTTOMLEFT>TOPLEFT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-31.00 number=TOPLEFT>TOPLEFT@69.00,-33.00 text=TOPLEFT>TOPLEFT@122.00,-34.00 caption=BOTTOM>TOP@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00 caption=BOTTOMRIGHT>TOPRIGHT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00 caption=BOTTOMLEFT>TOPLEFT@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-15.00 number=TOPLEFT>TOPLEFT@75.00,-36.00 text=TOPLEFT>TOPLEFT@85.00,-53.00 caption=BOTTOM>TOP@0.00,2.00 reach=15.00,0.00",
    "outsideTop/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00 caption=BOTTOMRIGHT>TOPRIGHT@0.00,2.00 reach=15.00,0.00",
    "outsideBottom/fit/row/left 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPLEFT>BOTTOMLEFT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fit/row/center 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOP>BOTTOM@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fit/row/right 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=TOPRIGHT>BOTTOMRIGHT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fit/column/left 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPLEFT>BOTTOMLEFT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fit/column/center 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOP>BOTTOM@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fit/column/right 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=TOPRIGHT>BOTTOMRIGHT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00 caption=TOPLEFT>BOTTOMLEFT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-31.00 number=TOPLEFT>TOPLEFT@69.00,-33.00 text=TOPLEFT>TOPLEFT@122.00,-34.00 caption=TOP>BOTTOM@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00 caption=TOPRIGHT>BOTTOMRIGHT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00 caption=TOPLEFT>BOTTOMLEFT@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-15.00 number=TOPLEFT>TOPLEFT@75.00,-36.00 text=TOPLEFT>TOPLEFT@85.00,-53.00 caption=TOP>BOTTOM@0.00,-2.00 reach=0.00,15.00",
    "outsideBottom/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00 caption=TOPRIGHT>BOTTOMRIGHT@0.00,-2.00 reach=0.00,15.00",
    "outsideLeft/fit/row/left 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fit/row/center 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fit/row/right 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fit/column/left 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fit/column/center 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fit/column/right 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-31.00 number=TOPLEFT>TOPLEFT@69.00,-33.00 text=TOPLEFT>TOPLEFT@122.00,-34.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-15.00 number=TOPLEFT>TOPLEFT@75.00,-36.00 text=TOPLEFT>TOPLEFT@85.00,-53.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideLeft/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00 caption=RIGHT>LEFT@-2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/row/left 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/row/center 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/row/right 112.00x26.00 indicator=TOPLEFT>TOPLEFT@4.00,-4.00 number=TOPLEFT>TOPLEFT@25.00,-6.00 text=TOPLEFT>TOPLEFT@78.00,-7.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/column/left 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/column/center 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fit/column/right 58.00x58.00 indicator=TOPLEFT>TOPLEFT@20.00,-4.00 number=TOPLEFT>TOPLEFT@4.00,-25.00 text=TOPLEFT>TOPLEFT@14.00,-42.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/row/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@4.00,-31.00 number=TOPLEFT>TOPLEFT@25.00,-33.00 text=TOPLEFT>TOPLEFT@78.00,-34.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/row/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@48.00,-31.00 number=TOPLEFT>TOPLEFT@69.00,-33.00 text=TOPLEFT>TOPLEFT@122.00,-34.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/row/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@92.00,-31.00 number=TOPLEFT>TOPLEFT@113.00,-33.00 text=TOPLEFT>TOPLEFT@166.00,-34.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/column/left 200.00x80.00 indicator=TOPLEFT>TOPLEFT@20.00,-15.00 number=TOPLEFT>TOPLEFT@4.00,-36.00 text=TOPLEFT>TOPLEFT@14.00,-53.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/column/center 200.00x80.00 indicator=TOPLEFT>TOPLEFT@91.00,-15.00 number=TOPLEFT>TOPLEFT@75.00,-36.00 text=TOPLEFT>TOPLEFT@85.00,-53.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
    "outsideRight/fixed/column/right 200.00x80.00 indicator=TOPLEFT>TOPLEFT@162.00,-15.00 number=TOPLEFT>TOPLEFT@146.00,-36.00 text=TOPLEFT>TOPLEFT@156.00,-53.00 caption=LEFT>RIGHT@2.00,0.00 reach=0.00,0.00",
}

test("layout: every caption position x sizing x direction x alignment lays out as the snapshot", function()
  -- red under: a Layout split that moves any cell, the caption or the root's size by a pixel (each
  -- matrix cell is its own line, so the failing combination is named).
  withRenderer(function()
    local i = 0
    for _, pos in ipairs(POSITIONS) do
      for _, sizing in ipairs(SIZINGS) do
        for _, dir in ipairs(DIRECTIONS) do
          for _, align in ipairs(ALIGNS) do
            i = i + 1
            local got = snapshot(pos, sizing, dir, align)
            if os.getenv("RM_LAYOUT_DUMP") then
              io.stderr:write(("    %q,\n"):format(got))
            else
              assertEqual(got, GOLDEN[i], "matrix cell " .. i)
            end
          end
        end
      end
    end
    assertEqual(i, 108, "every cell of the matrix was laid out")
  end)
end)
