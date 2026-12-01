-- tests/test_container_render.lua — the renderer (modules/Container.lua, NS.Container, with the
-- element files and modules/Style.lua): one pooled instance per enabled container, its elements built
-- on demand and laid out by `elements.order`, text set only when it changes, colors set only when
-- the band does. The v0.1.0 plan, Task 5; design spec section 5.3.
--
-- Every case runs on a FRESH profile with the kit's paint recorder installed (tests/_kit/
-- mock_paint.lua: textures and font strings that remember what they were told), so the instance's
-- regions are distinct objects a spy can be laid on. The renderer's pool is dropped before and after,
-- so every case builds its own frames under the recorder.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local CM, B, Container = NS.CM, NS.BandSets, NS.Container
local C = NS.Constants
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

-- ---------------------------------------------------------------------------
-- The pool
-- ---------------------------------------------------------------------------

test("render: an enabled container gets one pooled instance, watching its unit, drawn at once", function()
  withRenderer(function()
    local id, _, inst = newContainer()
    assertTrue(inst ~= nil, "Sync acquired an instance")
    assertEqual(inst.unit, "target")
    assertTrue(NS.Ticker.IsWatched("target"), "the instance watches its unit")
    assertTrue(inst.frame:IsShown())
    assertEqual(inst.elements.number.text, "20\226\128\14725", "the watch's first read was rendered")
    assertEqual(inst.bandIndex, 3, "(20, 25) by max is MID, 20 to 30")
    assertTrue(Container.Acquire(id) == inst, "Acquire on a live id hands back the same instance")
  end)
end)

test("render: Release returns the frame to the pool cleanly, and the next Acquire reuses it", function()
  withRenderer(function()
    local id, _, inst = newContainer()
    local frame = inst.frame
    inst:Release()
    local free, active = Container.__counts()
    assertEqual(free, 1, "parked")
    assertEqual(active, 0, "nothing left out")
    assertFalse(frame:IsShown(), "hidden")
    assertFalse(NS.Ticker.IsWatched("target"), "its watch went with it")
    assertNil(Container.Get(id))
    assertNil(inst.bandIndex, "no band remembered for the next container it serves")
    local again = Container.Acquire(id)
    assertTrue(again.frame == frame, "the same frame, not a new one")
    assertEqual(again.elements.number.text, "20\226\128\14725", "and it renders from scratch")
  end)
end)

test("render: a deleted or disabled container's instance goes back to the pool on the next apply", function()
  withRenderer(function()
    local a = newContainer()
    local b = CM.Create("target", { bandSet = CM.Get(a).bandSet })
    CM.FlushPending()
    assertTrue(Container.Get(b) ~= nil)
    CM.Get(b).enabled = false
    CM.Delete(a)
    CM.FlushPending()
    assertNil(Container.Get(a), "deleted")
    assertNil(Container.Get(b), "disabled")
    local free, active = Container.__counts()
    assertEqual(free .. "/" .. active, "2/0")
    assertFalse(NS.Ticker.IsWatched("target"))
  end)
end)

test("render: a nameplates container gets no single instance (the plate anchors own those)", function()
  withRenderer(function()
    local id = newContainer({ unit = "nameplates" })
    assertNil(Container.Get(id))
    assertFalse(NS.Ticker.IsWatched("nameplates"), "no watch on a token that is not a unit")
  end)
end)

test("render: the stand-down parks every instance, and the stand-up draws them again", function()
  withRenderer(function()
    local id, _, inst = newContainer()
    NS.SetByPath("enabled", false)
    NS.SyncEnabledHold()
    assertFalse(inst.frame:IsShown(), "nothing drawn while stood down")
    assertNil(Container.Get(id))
    NS.SetByPath("enabled", true)
    NS.SyncEnabledHold()
    CM.FlushPending()
    local back = Container.Get(id)
    assertTrue(back ~= nil and back.frame:IsShown(), "back after the stand-up's apply")
  end)
end)

-- ---------------------------------------------------------------------------
-- Painting only what changed
-- ---------------------------------------------------------------------------

test("render: test_text_set_only_on_change — two identical renders set the text once", function()
  withRenderer(function()
    local _, _, inst = newContainer()
    local fs = inst.elements.number.fs
    local n = count(fs, "SetText", function()
      inst:Render("known", 30, 35)
      inst:Render("known", 30, 35)
    end)
    assertEqual(n, 1, "SetText once for one new string")
    assertEqual(fs:GetText(), "30\226\128\14735")
    n = count(fs, "SetText", function() inst:Render("known", 30, 35) end)
    assertEqual(n, 0, "nothing new, nothing set")
  end)
end)

test("render: test_recolor_only_on_band_change — a new bracket in the same band paints no color", function()
  withRenderer(function()
    local _, setId, inst = newContainer({ elements = { text = { enabled = true } } })
    local num, label = inst.elements.number.fs, inst.elements.text.fs
    local strip = inst.border.strips[1]
    local function spyAll(fn)
      local labels, strips = 0, 0
      local numbers = count(num, "SetTextColor", function()
        labels = count(label, "SetTextColor", function()
          strips = count(strip, "SetColorTexture", fn)
        end)
      end)
      return numbers + labels + strips
    end
    local colors = spyAll(function() inst:Render("known", 25, 28) end)
    assertEqual(colors, 0, "(25, 28) is still MID: no color written")
    assertEqual(inst.elements.number.text, "25\226\128\14728", "but the number moved")
    colors = spyAll(function() inst:Render("known", 30, 35) end)
    assertEqual(inst.bandIndex, 4, "(30, 35) is LONG")
    assertEqual(colors, 3, "the number, the label and the border strip, once each")
    assertColor(color3({ num:GetTextColor() }), band(setId, 4).textColor, "the number wears LONG's text color")
    assertEqual(label:GetText(), "LONG", "the label moves with the band")
  end)
end)

test("render: test_color_modes — band, fixed and class, for the number, the border and the fill", function()
  withRenderer(function()
    local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    local _, setId, inst = newContainer({
      frame = { background = { enabled = true, colorMode = "band", bandAlpha = 0.25 } },
      elements = { number = { colorMode = "band" } },
    })
    local mid = band(setId, 3)
    assertColor(color3({ inst.elements.number.fs:GetTextColor() }), mid.textColor, "number by band")
    assertColor(M.__paint(inst.border.strips[1]).color, mid.frameColor, "border by band")
    local fill = M.__paint(inst.background).color
    assertColor(fill, mid.frameColor, "fill by band")
    assertTrue(near(fill[4], 0.25), "the band fill takes bandAlpha")

    -- Fixed with each Use the skin's color companion off: the swatch.
    local _, _, inst2 = newContainer({
      frame = { border = { colorMode = "fixed", color = fixed, colorFromSkin = false },
                background = { enabled = true, colorMode = "fixed", color = { r = 0, g = 0, b = 0, a = 0.5 },
                               colorFromSkin = false } },
      elements = { number = { colorMode = "fixed", color = fixed, colorFromSkin = false } },
    })
    assertColor(color3({ inst2.elements.number.fs:GetTextColor() }), fixed, "number fixed")
    assertColor(M.__paint(inst2.border.strips[1]).color, fixed, "border fixed")
    assertTrue(near(M.__paint(inst2.background).color[4], 0.5), "a fixed fill keeps its own alpha")

    local _, _, inst3 = newContainer({
      frame = { border = { colorMode = "class", color = fixed } },
      elements = { number = { colorMode = "class", color = fixed } },
    })
    local mage = M.RAID_CLASS_COLORS.MAGE
    assertColor(color3({ inst3.elements.number.fs:GetTextColor() }), mage, "number in the player's class")
    assertColor(M.__paint(inst3.border.strips[1]).color, mage, "border in the player's class")
  end, "MAGE")
end)

test("render: test_fixed_follows_skin — Fixed with Use the skin's color draws the skin's color, Band and Class ahead of it", function()
  -- red under: the v0.1.0 Style.Color, whose Fixed returned the stored swatch with no companion
  -- (the skin-defaults audit's SD-SK-RM.3 and RM.4; the owner's R-2 and U-30, 2026-11-20).
  withRenderer(function()
    local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    local _, setId, inst = newContainer({
      frame = { border = { colorMode = "fixed", color = fixed, alpha = 1, colorFromSkin = true },
                background = { enabled = true, colorMode = "fixed", color = fixed, colorFromSkin = true } },
      label = { enabled = true, colorFromSkin = true },
      elements = { number = { colorMode = "fixed", color = fixed, colorFromSkin = true },
                   indicator = { enabled = true, colorMode = "fixed", color = fixed, colorFromSkin = true } },
    })
    assertColor(color3({ inst.elements.number.fs:GetTextColor() }), { NS.Skin.HudTextColor() }, "number: hud.text")
    assertColor(M.__paint(inst.elements.indicator.tex).vertex, { NS.Skin.HudTextColor() }, "dot: hud.text")
    assertColor(M.__paint(inst.border.strips[1]).color, { NS.Skin.Color("bar.border") }, "border: bar.border")
    assertColor(M.__paint(inst.background).color, { NS.Skin.Color("bar.bg") }, "background: bar.bg")
    assertColor(color3({ inst.caption.fs:GetTextColor() }), { NS.Skin.HudLabelColor() }, "caption: hud.label")
    -- Band and Class come first: the companion is on in both, and neither reads the skin.
    local _, _, banded = newContainer({ elements = { number = { colorMode = "band", colorFromSkin = true } } })
    assertColor(color3({ banded.elements.number.fs:GetTextColor() }), band(setId, 3).textColor,
      "band: the band's color (a meaning color, owner U-30)")
    local _, _, classed = newContainer({ elements = { number = { colorMode = "class", color = fixed, colorFromSkin = true } } })
    assertColor(color3({ classed.elements.number.fs:GetTextColor() }), M.RAID_CLASS_COLORS.MAGE, "class: the unit's")
  end, "MAGE")
end)

test("render: test_font_follows_skin — Font flags From skin read the skin's outline; Use the skin's shadow reads its shadow", function()
  -- red under: the v0.1.0 template's "OUTLINE" and the direct SetShadowOffset, which drew the
  -- player's row over the skin's shadow (SD-SK-RM.1, RM.2).
  withRenderer(function()
    local _, _, inst = newContainer({ elements = { number = { shadow = true, outline = "@skin", shadowFromSkin = true } } })
    local font = M.__paint(inst.elements.number.fs).font
    assertEqual(NS.CONTAINER_TEMPLATE.elements.number.outline, "OUTLINE", "the template's flags are its own")
    assertEqual(font[3], NS.Skin.FontFlags("@skin"), "drawn with the skin's HUD outline")
    local offset = M.__paint(inst.elements.number.fs).shadowOffset or { 0, 0 }
    local sx = NS.Skin.HudShadow()
    local want = sx and sx ~= false and sx or 0
    assertEqual(offset[1], want, "the skin's shadow, not the stored toggle, while its companion is on")
    local _, _, picked = newContainer({ elements = { number = { outline = "THICKOUTLINE" } } })
    assertEqual(M.__paint(picked.elements.number.fs).font[3], "THICKOUTLINE", "a picked flag draws as stored")
  end)
end)

test("render: test_border_follows_skin — Use the skin's border draws a skin's real bar border, a skin's None the stored one", function()
  -- red under: the v0.1.0 Style.Border, which never read S.BarBorder (SD-SK-RM.5).
  local Skin = M.LibStub("LibKa0s-Skin-1.0")
  local source, skin = Skin:GetChoice("RangeMaster")
  withRenderer(function()
    local _, _, follows = newContainer({ frame = { border = { enabled = false, textureFromSkin = true } } })
    local _, _, own = newContainer({ frame = { border = { enabled = false, textureFromSkin = false } } })
    assertFalse(follows.border.shown, "Ka0s Default's None: the stored Show border (off) stands")
    local ok, err = pcall(function()
      Skin:SetChoice("RangeMaster", "ka0s", "azeroth")
      CM.FlushPending()
      assertTrue(follows.border.shown, "Azeroth's Solid 1 px border wins over Show border")
      assertFalse(own.border.shown, "with the companion off the stored three stand")
    end)
    Skin:SetChoice("RangeMaster", source, skin)
    CM.FlushPending()
    if not ok then error(err, 0) end
    assertFalse(follows.border.shown, "back on Ka0s Default, the stored Show border again")
  end)
end)

test("render: the border paints at its own opacity, 25% by default, in every color mode", function()
  -- Red under the v0.1.0 Paint, which drew the border at its color's own alpha.
  withRenderer(function()
    local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 0.8 }
    local _, setId, inst = newContainer()
    local bandA = band(setId, 3).frameColor.a or 1
    assertTrue(near(M.__paint(inst.border.strips[1]).color[4], bandA * 0.25), "band: 25% by default")
    assertTrue(inst.background:IsShown(), "the background is on by default")

    local _, _, migrated = newContainer({ frame = { border = { alpha = 1 } } })
    assertTrue(near(M.__paint(migrated.border.strips[1]).color[4], bandA), "a migrated container keeps 100%")

    local _, _, inst2 = newContainer({ frame = { border = { colorMode = "fixed", color = fixed, alpha = 0.5,
      colorFromSkin = false } } })
    assertTrue(near(M.__paint(inst2.border.strips[1]).color[4], 0.4), "fixed: the color's alpha times the opacity")

    local _, _, inst3 = newContainer({ frame = { border = { colorMode = "class", color = fixed, alpha = 0.5 } } })
    assertTrue(near(M.__paint(inst3.border.strips[1]).color[4], 0.4), "class: the same")

    local _, _, over = newContainer({ frame = { border = { colorMode = "fixed", color = fixed, alpha = 3,
      colorFromSkin = false } } })
    assertTrue(near(M.__paint(over.border.strips[1]).color[4], 0.8), "an opacity over 1 is clamped to 1")
    local _, _, under = newContainer({ frame = { border = { colorMode = "fixed", color = fixed, alpha = -1,
      colorFromSkin = false } } })
    assertTrue(near(M.__paint(under.border.strips[1]).color[4], 0), "and one under 0 to 0")
  end, "MAGE")
end)

test("render: an unknown range reads the set's gray ? on every element, never a band", function()
  withRenderer(function(_, LRC)
    -- A raise: unknown on both clients (a nil answer on Forever walks the Compat ladder instead).
    LRC.GetRange = function() error("no answer") end
    local _, setId, inst = newContainer({ elements = { text = { enabled = true },
      indicator = { enabled = true, shape = "dot" } } })
    assertEqual(inst.bandIndex, "unknown")
    assertEqual(inst.elements.number.fs:GetText(), "?")
    assertEqual(inst.elements.text.fs:GetText(), "?")
    local gray = B.Get(setId).unknown.color
    assertColor(color3({ inst.elements.number.fs:GetTextColor() }), gray, "number gray")
    assertColor(M.__paint(inst.border.strips[1]).color, gray, "border gray")
    assertColor(M.__paint(inst.elements.indicator.tex).vertex, gray, "indicator gray")
    assertColor(gray, C.HexColor(C.UNKNOWN_COLOR), "the set's gray is the design's #9ca3af")
  end)
end)

test("render: an open-ended bracket reads 40+ and the out-of-range band", function()
  withRenderer(function(_, LRC)
    LRC.GetRange = function() return 40, nil end
    local _, _, inst = newContainer()
    assertEqual(inst.elements.number.fs:GetText(), "40+")
    assertEqual(inst.bandIndex, 5)
  end)
end)

test("render: no unit hides a container that hides with no unit, and shows one that does not", function()
  withRenderer(function()
    M.__unitExists.target = false
    local _, _, inst = newContainer()
    assertFalse(inst.frame:IsShown(), "hideNoUnit (the default)")
    local _, _, inst2 = newContainer({ visibility = { hideNoUnit = false } })
    assertTrue(inst2.frame:IsShown())
    assertEqual(inst2.elements.number.fs:GetText(), "", "no unit, no figure")
  end)
end)

-- ---------------------------------------------------------------------------
-- Elements and layout
-- ---------------------------------------------------------------------------

test("render: test_hidden_elements_not_created — only the enabled elements are built", function()
  withRenderer(function()
    local _, _, inst = newContainer()
    assertTrue(inst.elements.number ~= nil)
    assertNil(inst.elements.text, "the label is off by default")
    assertNil(inst.elements.indicator, "the indicator is off by default")
    assertNil(inst.elements.spells, "the chips are off by default")
  end)
end)

test("render: an element turned off after it was built is hidden and laid out of the row", function()
  withRenderer(function()
    local id, _, inst = newContainer({ elements = { text = { enabled = true } } })
    CM.Get(id).elements.text.enabled = false
    CM.RequestApply()
    CM.FlushPending()
    assertFalse(inst.elements.text.frame:IsShown())
    assertEqual(#inst.layout, 1, "only the number is placed")
  end)
end)

test("render: test_element_order_row_and_column — elements.order, in a row and in a column", function()
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { direction = "row", spacing = 4, padding = 4 },
      elements = { order = { "text", "indicator", "number", "spells" }, text = { enabled = true },
                   indicator = { enabled = true, size = 12 } } })
    local names = {}
    for i, cell in ipairs(inst.layout) do names[i] = cell.name end
    assertEqual(table.concat(names, ","), "text,indicator,number", "the order, enabled ones only")
    local L1, L2, L3 = inst.layout[1], inst.layout[2], inst.layout[3]
    assertEqual(L1.x, 4, "the first cell starts at the padding")
    assertEqual(L2.x, L1.x + L1.w + 4, "each next cell one spacing after the last")
    assertEqual(L3.x, L2.x + L2.w + 4)
    assertTrue(inst.width == L3.x + L3.w + 4, "the row's width closes on the padding")

    CM.Get(id).layout.direction = "column"
    CM.RequestApply()
    CM.FlushPending()
    L1, L2, L3 = inst.layout[1], inst.layout[2], inst.layout[3]
    assertEqual(L1.y, 4)
    assertEqual(L2.y, L1.y + L1.h + 4, "a column stacks downward in order")
    assertEqual(L3.y, L2.y + L2.h + 4)
    assertTrue(inst.height == L3.y + L3.h + 4)
  end)
end)

test("render: test_fixed_size — a fixed-size container keeps its width and height, the elements centered", function()
  -- red under: a Layout that sizes every container to its elements.
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { direction = "row", spacing = 4, padding = 4 },
      elements = { text = { enabled = true } } })
    local fitW, fitH = inst.width, inst.height
    local L1, L2 = inst.layout[1], inst.layout[2]
    local blockW = L2.x + L2.w + 4
    assertEqual(fitW, blockW, "Fit its content: the width closes on the padding")
    local c = CM.Get(id)
    c.layout.sizing, c.layout.width, c.layout.height = "fixed", fitW + 100, fitH + 20
    CM.RequestApply()
    CM.FlushPending()
    assertEqual(inst.width, fitW + 100, "Fixed size: the stored width")
    assertEqual(inst.height, fitH + 20, "and height")
    -- The block sits 50 px in from each side and 10 from top and bottom.
    local f = inst.layout[1].el.frame
    local placed
    rawset(f, "SetPoint", function(_, ...) placed = { ... } end)
    inst:Layout()
    rawset(f, "SetPoint", nil)
    assertTrue(placed ~= nil, "the first element was placed")
    assertEqual(placed[4], L1.x + 50, "the block centered across")
    assertEqual(placed[5], -(L1.y + 10), "and down")
    c.layout.sizing = "fit"
    CM.RequestApply()
    CM.FlushPending()
    assertEqual(inst.width, fitW, "back to fitting its content")
  end)
end)

test("render: the layout's scale and alpha reach the root frame", function()
  withRenderer(function()
    local _, _, inst = newContainer({ layout = { scale = 1.5, alpha = 0.6 } })
    assertTrue(near(inst.frame:GetAlpha(), 0.6))
    assertEqual(inst.appliedScale, 1.5)
  end)
end)

test("render: the indicator shapes draw this addon's textures, recolored by band", function()
  withRenderer(function()
    local id, setId, inst = newContainer({ elements = { indicator = { enabled = true, shape = "diamond" } } })
    local tex = inst.elements.indicator.tex
    assertEqual(M.__paint(tex).texture, C.INDICATOR_PATH .. "diamond_matte", "the diamond art, matte by default")
    assertColor(M.__paint(tex).vertex, band(setId, 3).indicatorColor, "MID's indicator color")
    CM.Get(id).elements.indicator.shape = "square"
    CM.RequestApply()
    CM.FlushPending()
    assertTrue(tostring(M.__paint(tex).texture):find("indicators\\square_matte", 1, true) ~= nil, "re-shaped")
  end)
end)

test("render: the indicator draws its stored shape in its stored style, unknowns falling back", function()
  -- red under: the old path (C.INDICATOR_PATH .. shape, no style), and under a SHAPES list without
  -- hexagon and star (they fell back to the dot).
  withRenderer(function()
    local id, _, inst = newContainer({ elements = { indicator = { enabled = true, shape = "hexagon",
                                                                   style = "gem" } } })
    local tex = inst.elements.indicator.tex
    local function art() return M.__paint(tex).texture end
    local function restyle(shape, style)
      local cfg = CM.Get(id).elements.indicator
      cfg.shape, cfg.style = shape, style
      CM.RequestApply()
      CM.FlushPending()
    end
    assertEqual(art(), C.INDICATOR_PATH .. "hexagon_gem", "the stored shape and style")
    restyle("star", "neon")
    assertEqual(art(), C.INDICATOR_PATH .. "star_neon", "a star, neon")
    restyle("hexagon", "plain")
    assertEqual(art(), C.INDICATOR_PATH .. "hexagon_plain", "plain is a style like the rest")
    restyle("blob", "glossy")
    assertEqual(art(), C.INDICATOR_PATH .. "dot_glossy", "an unknown shape draws the dot")
    restyle("ring", "sparkly")
    assertEqual(art(), C.INDICATOR_PATH .. "ring_matte", "an unknown style draws matte")
    restyle("ring", nil)
    assertEqual(art(), C.INDICATOR_PATH .. "ring_matte", "no style draws matte")
    restyle("icon", "gem")
    assertFalse(tostring(art()):find("indicators", 1, true) ~= nil, "the spell icon takes no style")
  end)
end)

test("render: every shape and style the panel offers is one the element draws, none falling back", function()
  -- red under: a shape or style the Display rows list that modules/Elements_Indicator.lua's SHAPES
  -- or STYLES lacks (the element then draws the dot, or matte, instead of what was picked).
  local shapes, styles = artChoices()
  withRenderer(function()
    local id, _, inst = newContainer({ elements = { indicator = { enabled = true } } })
    local tex = inst.elements.indicator.tex
    for _, shape in ipairs(shapes) do
      for _, style in ipairs(styles) do
        local cfg = CM.Get(id).elements.indicator
        cfg.shape, cfg.style = shape, style
        CM.RequestApply()
        CM.FlushPending()
        assertEqual(M.__paint(tex).texture, C.INDICATOR_PATH .. shape .. "_" .. style, shape .. " " .. style)
      end
    end
  end)
end)

test("render: the default indicator style is matte", function()
  -- red under: defaults/Profile.lua without elements.indicator.style.
  assertEqual(NS.CONTAINER_TEMPLATE.elements.indicator.style, "matte")
end)

test("render: the bar indicator is LibKa0s-Widgets' data bar, fuller the nearer the band", function()
  withRenderer(function()
    local _, _, inst = newContainer({ elements = { indicator = { enabled = true, shape = "bar" } } })
    local bar = inst.elements.indicator.bar
    assertTrue(bar ~= nil and type(bar.SetValues) == "function", "a W.Bar")
    assertTrue(near(bar.geom.fill, 3 / 5), "MID of five bands is three fifths full")
    inst:Render("known", 0, 5)
    assertTrue(near(bar.geom.fill, 1), "MELEE is full")
    inst:Render("unknown")
    assertTrue(near(bar.geom.fill, 0), "unknown is empty")
  end)
end)

test("render: spell chips are colored by each spell's own answer, and only when it changes", function()
  withRenderer(function()
    local answers = { [100] = true, [200] = false }
    local real = NS.Range.InSpellRange
    NS.Range.InSpellRange = function(id) return answers[id] end
    local ok, err = pcall(function()
      local _, _, inst = newContainer({ elements = { spells = { enabled = true, list = { 100, 200, 300 } } } })
      local chips = inst.elements.spells.chips
      assertEqual(#chips, 3)
      -- The skin's meaning colors (SD-SK-RM.10): sem.good, sem.bad, sem.unknown.
      assertColor(M.__paint(chips[1].edge[1]).color, { NS.Skin.Color("sem.good") }, "in range: the skin's good")
      assertColor(M.__paint(chips[2].edge[1]).color, { NS.Skin.Color("sem.bad") }, "out of range: the skin's bad")
      assertColor(M.__paint(chips[3].edge[1]).color, { NS.Skin.Color("sem.unknown") }, "no answer: the skin's unknown")
      local n = count(chips[1].edge[1], "SetColorTexture", function()
        inst:Update("known", 25, 28)
      end)
      assertEqual(n, 0, "an unchanged answer paints nothing")
      answers[100] = false
      n = count(chips[1].edge[1], "SetColorTexture", function() inst:Update("known", 25, 28) end)
      assertEqual(n, 1, "a changed answer paints its chip once")
    end)
    NS.Range.InSpellRange = real
    if not ok then error(err, 0) end
  end)
end)

test("render: a steady read re-resolves a rule band when its anchor's answer moves", function()
  -- red under: a steady read that asks the chips alone (the bracket stays 35-40 while the anchor
  -- comes into range, so no RANGE_UPDATED would ever repaint the band).
  withRenderer(function()
    local real = NS.Range.RoleInRange
    local ans = { melee = false, ranged = false }
    NS.Range.RoleInRange = function(role) return ans[role] end
    local ok, err = pcall(function()
      local setId = NS.BandSets.Create("Rules", {
        { from = 0, to = 5, label = "MELEE", rule = { type = "spell", role = "melee" } },
        { from = 5, to = 35, label = "AUTO", rule = { type = "spell", role = "ranged" } },
        { from = 35, label = "OOR", rule = { type = "beyond" } },
      })
      local _, _, inst = newContainer({ bandSet = setId })
      inst:Update("known", 35, 40)
      assertEqual(inst.bandIndex, 3, "every anchor out: OOR")
      ans.ranged = true
      assertTrue(inst:PollSpells(), "the steady read rendered")
      assertEqual(inst.bandIndex, 2, "AUTO, the bracket unchanged")
      assertFalse(inst:PollSpells(), "nothing moved: no render")
    end)
    NS.Range.RoleInRange = real
    if not ok then error(err, 0) end
  end)
end)

test("render: test_friendly_uses_friendly_set — a friendly unit reads the friendly override", function()
  withRenderer(function()
    local healer = B.Create("Healer", "healer")
    M.UnitIsFriend = function() return true end
    local _, setId, inst = newContainer({ bandSetFriendly = healer })
    inst:Render("known", 35, 40)
    assertEqual(inst.setId, healer, "the friendly set")
    assertEqual(inst.bandIndex, 2, "(35, 40] is the healer's 30 to 40 band")
    M.UnitIsFriend = function() return false end
    inst:Render("known", 35, 40)
    assertEqual(inst.setId, setId, "a hostile unit reads the container's own set")
    assertEqual(inst.bandIndex, 4, "LONG, 30 to 40, of Melee / Ranged")
  end)
end)

test("render: a band set edit repaints every instance on it", function()
  withRenderer(function()
    local _, setId, inst = newContainer()
    B.Get(setId).bands[3].textColor = { r = 0, g = 0, b = 1, a = 1 }
    B.Normalize(setId)
    assertColor(color3({ inst.elements.number.fs:GetTextColor() }), { 0, 0, 1 }, "BANDSETS_CHANGED repainted")
  end)
end)

test("render: RANGE_UPDATED reaches every instance on that unit, and only those", function()
  withRenderer(function()
    M.__unitExists.focus = true
    local _, _, a = newContainer()
    local _, _, b = newContainer()
    local _, _, f = newContainer({ unit = "focus" })
    NS.bus:SendMessage(NS.MSG.RANGE_UPDATED, "target", "known", 30, 35)
    assertEqual(a.elements.number.text, "30\226\128\14735")
    assertEqual(b.elements.number.text, "30\226\128\14735")
    assertEqual(f.elements.number.text, "20\226\128\14725", "focus did not move")
    M.__unitExists.focus = nil
  end)
end)

-- ---------------------------------------------------------------------------
-- The unit behind the token changed (review fixes)
-- ---------------------------------------------------------------------------

--- Run `fn` with NS.Range.InSpellRange answering from `answers` (keyed by spell id), then restore.
local function withSpellAnswers(answers, fn)
  local real = NS.Range.InSpellRange
  NS.Range.InSpellRange = function(id) return answers[id] end
  local ok, err = pcall(fn)
  NS.Range.InSpellRange = real
  if not ok then error(err, 0) end
end

test("render: the bar indicator repaints its fill in each new band's indicator color", function()
  -- red under: one color table reused across paints; W.Bar's SetValues repaints only on a new table.
  withRenderer(function()
    local _, setId, inst = newContainer({ elements = { indicator = { enabled = true, shape = "bar" } } })
    local bar = inst.elements.indicator.bar
    local function fillColor()
      local p = M.__paint(bar.fill)
      return p.color or p.vertex   -- a flat fill (no bar texture) is SetColorTexture's, vertex white
    end
    assertColor(fillColor(), band(setId, 3).indicatorColor, "MID's indicator color")
    inst:Render("known", 0, 5)
    assertColor(fillColor(), band(setId, 1).indicatorColor, "MELEE's, after the band moved")
    inst:Render("known", 40, nil)
    assertColor(fillColor(), band(setId, 5).indicatorColor, "OOR's, after it moved again")
  end)
end)

test("render: a target swap at the same bracket re-resolves the band set through the event path", function()
  -- red under: PLAYER_TARGET_CHANGED reaching only Ticker.Refresh, which sends nothing for a bracket
  -- that did not move, so the hostile set's band, label and colors stay on a friendly target.
  withRenderer(function()
    local healer = B.Create("Healer", "healer")
    M.UnitIsFriend = function() return false end
    local _, setId, inst = newContainer({ bandSetFriendly = healer, elements = { text = { enabled = true } } })
    assertEqual(inst.setId, setId, "a hostile target reads the container's own set")
    assertEqual(inst.elements.text.fs:GetText(), "MID")
    M.UnitIsFriend = function() return true end
    M.__fireEvent("PLAYER_TARGET_CHANGED")
    assertEqual(inst.setId, healer, "the friendly target, at the same (20, 25), reads the friendly set")
    assertEqual(inst.bandIndex, 1, "(20, 25) is the healer's 0 to 30 band")
    assertColor(color3({ inst.elements.number.fs:GetTextColor() }), band(healer, 1).textColor,
      "and wears its color")
  end)
end)

test("render: a reaction change on the same unit (UNIT_FACTION) re-resolves the band set", function()
  withRenderer(function()
    local healer = B.Create("Healer", "healer")
    M.UnitIsFriend = function() return true end
    local _, setId, inst = newContainer({ bandSetFriendly = healer })
    assertEqual(inst.setId, healer)
    M.UnitIsFriend = function() return false end
    M.__fireEvent("UNIT_FACTION", "target")
    assertEqual(inst.setId, setId, "the unit turned hostile: the container's own set")
    M.UnitIsFriend = function() return true end
    M.__fireEvent("UNIT_FACTION", "party1")
    assertEqual(inst.setId, setId, "another unit's faction change reaches no container on target")
  end)
end)

test("render: a target swap at the same bracket asks every spell chip again", function()
  withRenderer(function()
    local answers = { [100] = true }
    withSpellAnswers(answers, function()
      local _, _, inst = newContainer({ elements = { spells = { enabled = true, list = { 100 } } } })
      local chip = inst.elements.spells.chips[1]
      assertEqual(chip.result, true)
      answers[100] = false
      M.__fireEvent("PLAYER_TARGET_CHANGED")
      assertEqual(chip.result, false, "the new target's answer")
      assertColor(M.__paint(chip.edge[1]).color, { NS.Skin.Color("sem.bad") }, "painted the skin's bad")
    end)
  end)
end)

test("render: a spell chip's answer moving inside one bracket is drawn on the next tick", function()
  -- A 30 yd spell's edge falls inside LibRangeCheck's 28 to 35 bracket: the triple never moves, so
  -- RANGE_UPDATED never goes out, and the chip is asked on the tick's steady read instead.
  withRenderer(function()
    local answers = { [100] = true }
    withSpellAnswers(answers, function()
      local _, _, inst = newContainer({ elements = { spells = { enabled = true, list = { 100 } } } })
      local chip = inst.elements.spells.chips[1]
      local num = inst.elements.number.fs
      answers[100] = false
      local sets = count(num, "SetText", function() NS.Ticker.__handle().fn() end)
      assertEqual(chip.result, false, "the tick asked the chip again")
      assertEqual(sets, 0, "and the figure, which did not move, was not set")
      local paints = count(chip.edge[1], "SetColorTexture", function() NS.Ticker.__handle().fn() end)
      assertEqual(paints, 0, "an unchanged answer on the next tick paints nothing")
    end)
  end)
end)

test("render: colorMode class reads the TRACKED unit's class, and follows a target swap", function()
  -- options-ui-§17: a range container describes its unit, so class is the unit's, not the player's.
  withRenderer(function()
    local classOf = { player = "MAGE", target = "WARRIOR" }
    local realClass = M.UnitClass
    M.UnitClass = function(unit) local t = classOf[unit or "player"]; return t, t end
    local ok, err = pcall(function()
      local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
      local _, _, inst = newContainer({ frame = { border = { colorMode = "class", color = fixed } },
        elements = { number = { colorMode = "class", color = fixed } } })
      local fs = inst.elements.number.fs
      assertColor(color3({ fs:GetTextColor() }), M.RAID_CLASS_COLORS.WARRIOR, "the target's class")
      assertColor(M.__paint(inst.border.strips[1]).color, M.RAID_CLASS_COLORS.WARRIOR, "border too")
      classOf.target = "PRIEST"
      M.__fireEvent("PLAYER_TARGET_CHANGED")
      assertColor(color3({ fs:GetTextColor() }), M.RAID_CLASS_COLORS.PRIEST, "the new target's class")
      classOf.target = nil
      M.__fireEvent("PLAYER_TARGET_CHANGED")
      assertColor(color3({ fs:GetTextColor() }), fixed, "an unresolvable class falls through to the swatch")
    end)
    M.UnitClass = realClass
    if not ok then error(err, 0) end
  end, "MAGE")
end)

-- FB-RM-01 (owner feedback 2026-11-24, P; options-ui-§17 *A preview shows a class*, standard v2.119.0):
-- in test mode with no target the tracked unit does not exist, so its class never resolves. The preview
-- resolves its stand-in, the player, through LibKa0s Core minor 20's standIn; a real unit still wins.
test("render: colorMode class in test mode with no unit draws the player's class, a real unit still wins", function()
  withRenderer(function()
    local classOf = { player = "MAGE", target = "WARRIOR" }
    local realClass = M.UnitClass
    M.UnitClass = function(unit) local t = classOf[unit or "player"]; return t, t end
    local ok, err = pcall(function()
      local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
      M.__unitExists.target = false
      classOf.target = nil
      local _, _, inst = newContainer({ frame = { border = { colorMode = "class", color = fixed } },
        elements = { number = { colorMode = "class", color = fixed } } })
      assertTrue(NS.SetTestMode(true, "test"), "test mode started")
      local fs = inst.elements.number.fs
      -- red under: Style.Color passing no stand-in, which draws the stored swatch
      assertColor(color3({ fs:GetTextColor() }), M.RAID_CLASS_COLORS.MAGE, "the preview's stand-in class")
      assertColor(M.__paint(inst.border.strips[1]).color, M.RAID_CLASS_COLORS.MAGE, "border too")
      M.__unitExists.target = true
      classOf.target = "WARRIOR"
      M.__fireEvent("PLAYER_TARGET_CHANGED")
      assertColor(color3({ fs:GetTextColor() }), M.RAID_CLASS_COLORS.WARRIOR, "a real target's class wins")
      NS.SetTestMode(false, "test")
    end)
    NS.SetTestMode(false, "test")
    M.UnitClass = realClass
    if not ok then error(err, 0) end
  end, "MAGE")
end)

test("render: a skin change in combat re-applies nothing until combat ends", function()
  -- red under: OnLooksChanged calling Container.Sync directly, which places frames mid-combat.
  withRenderer(function()
    local _, _, inst = newContainer()
    local realLock = M.InCombatLockdown
    M.InCombatLockdown = function() return true end
    local ok, err = pcall(function()
      local placed = count(inst.frame, "SetPoint", function()
        M.LibStub("LibKa0s-Skin-1.0"):__NotifyLooks("RangeMaster")
        CM.FlushPending()
      end)
      assertEqual(placed, 0, "nothing placed while in combat")
      assertTrue(CM.__pending(), "the re-apply is owed")
      M.InCombatLockdown = realLock
      placed = count(inst.frame, "SetPoint", function() CM.FlushPending("regen") end)
      assertTrue(placed > 0, "the leave edge runs the held re-apply")
    end)
    M.InCombatLockdown = realLock
    if not ok then error(err, 0) end
  end)
end)

--- Run `fn` with NS.GetLSM answering a fake LibSharedMedia that knows one font and one border.
local FAKE_FONT, FAKE_EDGE = "Interface\\AddOns\\Fake\\Fancy.ttf", "Interface\\AddOns\\Fake\\Edge"
local function withFakeLSM(fn)
  local real = NS.GetLSM
  local lsm = { Fetch = function(_, kind, key)
    if kind == "font" and key == "Fancy" then return FAKE_FONT end
    if kind == "border" and key == "Edge" then return FAKE_EDGE end
    if kind == "border" and key == "Solid" then return "Interface\\Buttons\\WHITE8X8" end
  end }
  NS.GetLSM = function() return lsm end
  local ok, err = pcall(fn)
  NS.GetLSM = real
  if not ok then error(err, 0) end
end

test("render: an element font naming a LibSharedMedia key draws that face at the stored size", function()
  withRenderer(function()
    withFakeLSM(function()
      local _, _, inst = newContainer({ elements = { number = { font = "Fancy", size = 17 } } })
      local font = M.__paint(inst.elements.number.fs).font
      assertEqual(font[1], FAKE_FONT, "LSM's path for the key")
      assertEqual(font[2], 17, "at the stored size")
      -- red under: the v0.1.0 fontPath, which answered Fonts\FRIZQT__.TTF (SD-SK-RM.11). The harness's
      -- skin face falls back to that same path, so the drawn face cannot tell the two apart: the face
      -- handed to S.HudFont can (nil is the skin's face, a path the host's own).
      local S, faces = NS.Skin, {}
      local realHudFont = S.HudFont
      S.HudFont = function(fs, opts)
        faces[#faces + 1] = { fs = fs, face = opts and opts.face or "(the skin's)" }
        return realHudFont(fs, opts)
      end
      local ok, inst2 = pcall(function() return select(3, newContainer({ elements = { number = { font = "Unknown" } } })) end)
      S.HudFont = realHudFont
      if not ok then error(inst2, 0) end
      local number, drawn = inst2.elements.number.fs, 0
      for _, call in ipairs(faces) do
        if call.fs == number then
          drawn = drawn + 1
          assertEqual(call.face, "(the skin's)", "no face of the host's own reaches S.HudFont for an unknown key")
        end
      end
      assertTrue(drawn > 0, "the number was drawn through S.HudFont")
      local _, _, own = newContainer()
      assertEqual(M.__paint(inst2.elements.number.fs).font[1], M.__paint(own.elements.number.fs).font[1],
        "a key LSM does not know draws the skin's face")
    end)
  end)
end)

test("render: an element's shadow turns the font string's shadow offset on and off", function()
  -- With Use the skin's shadow off, the player's Font shadow row is the one read.
  withRenderer(function()
    local id, _, inst = newContainer({ elements = { number = { shadow = true, shadowFromSkin = false },
      text = { enabled = true, shadowFromSkin = false } } })
    local offset = M.__paint(inst.elements.number.fs).shadowOffset
    assertEqual(offset[1], 1, "shadow on: offset one right")
    assertEqual(offset[2], -1, "and one down")
    offset = M.__paint(inst.elements.text.fs).shadowOffset
    assertEqual(offset[1], 0, "the text element's shadow is its own, off")
    assertEqual(offset[2], 0)
    CM.SetField(id, "elements.number.shadow", false)
    CM.FlushPending()
    offset = M.__paint(inst.elements.number.fs).shadowOffset
    assertEqual(offset[1], 0, "shadow off: no offset")
    assertEqual(offset[2], 0)
  end)
end)

test("render: a LibSharedMedia border draws on a backdrop of its own, band-colored, its tiling tracked", function()
  withRenderer(function()
    local resized = 0
    local realMixin, realMixinFn = M.BackdropTemplateMixin, M.Mixin
    M.BackdropTemplateMixin = { OnBackdropSizeChanged = function() resized = resized + 1 end }
    M.Mixin = function(o, m) for k, v in pairs(m) do o[k] = v end return o end
    local ok, err = pcall(withFakeLSM, function()
      local _, setId, inst = newContainer({ frame = { border = { enabled = true, texture = "Edge", size = 8 } } })
      local host = inst.border.backdrop
      assertTrue(host ~= nil and host:IsShown(), "the media border's host is shown")
      assertEqual(host:GetBackdrop().edgeFile, FAKE_EDGE)
      assertEqual(host:GetBackdrop().edgeSize, 8)
      assertFalse(inst.border.strips[1]:IsShown(), "the Solid strips are down")
      assertColor({ host:GetBackdropBorderColor() }, band(setId, 3).frameColor, "the band's frame color")
      local onSize = host:GetScript("OnSizeChanged")
      assertTrue(onSize ~= nil, "the host re-tiles its edge when its size moves, as the template does")
      onSize(host, 10, 10)
      assertEqual(resized, 1, "through the mixin's own OnBackdropSizeChanged")
      local _, _, solid = newContainer({ frame = { border = { enabled = true, texture = "Solid", size = 2 } } })
      assertTrue(solid.border.strips[1]:IsShown(), "Solid draws the strips")
      assertNil(solid.border.backdrop, "and builds no backdrop")
    end)
    M.BackdropTemplateMixin, M.Mixin = realMixin, realMixinFn
    if not ok then error(err, 0) end
  end)
end)

--- `path`'s pixels as TGA BGRA quads: assert a transparent corner, some drawn pixel, and gray
--- (R == G == B) wherever a pixel is drawn, so SetVertexColor tints it true and no square shows.
local function assertWhiteArt(path, data)
  local drawn, colored = 0, nil
  for i = 1, #data, 4 do
    local bl, gr, rd, al = data:byte(i, i + 3)
    if al > 0 then
      drawn = drawn + 1
      if not colored and not (rd == gr and gr == bl) then colored = (i - 1) / 4 end
    end
  end
  assertEqual(data:byte(4), 0, path .. ": the corner pixel is transparent (no background square)")
  assertTrue(drawn > 0, path .. ": draws something")
  assertNil(colored, path .. ": gray wherever it draws (pixel " .. tostring(colored) .. " is colored)")
end

test("render: every indicator shape x style ships as a white 128x128 uncompressed 32-bit TGA", function()
  -- An RLE or 24-bit TGA draws nothing and raises nothing in the client (anti-pattern #82), so the
  -- header is the check: image type 2 (uncompressed true-color), 128 x 128, 32 bits, 8 alpha bits;
  -- then the pixels: white or gray art on a transparent ground, tinted by SetVertexColor.
  -- tools/indicator_art.py draws them; red under the old single-file art (<shape>.tga, 64x64), and
  -- under art with a colored RGB, an opaque ground or nothing drawn.
  local shapes, styles = artChoices()
  assertEqual(table.concat(shapes, ","), "dot,ring,square,diamond,triangle,hexagon,star",
    "the panel's shapes that are art")
  assertEqual(#styles, 6, "the panel's six styles")
  for _, shape in ipairs(shapes) do
    for _, style in ipairs(styles) do
      local path = "media/textures/indicators/" .. shape .. "_" .. style .. ".tga"
      local fh = io.open(path, "rb")
      assertTrue(fh ~= nil, path .. " is missing")
      local h = fh:read(18)
      local data = fh:read("*a")
      fh:close()
      local w = h:byte(13) + h:byte(14) * 256
      local ht = h:byte(15) + h:byte(16) * 256
      assertEqual(h:byte(1), 0, path .. ": no image id before the pixels")
      assertEqual(h:byte(3), 2, path .. ": uncompressed true-color")
      assertEqual(w .. "x" .. ht, "128x128", path)
      assertEqual(h:byte(17), 32, path .. ": 32 bits per pixel")
      assertEqual(h:byte(18) % 16, 8, path .. ": 8 alpha bits")
      assertEqual(18 + #data, 18 + 128 * 128 * 4, path .. ": the whole image, nothing after it")
      assertWhiteArt(path, data)
    end
  end
  -- The old single files are gone, so nothing can still be drawing them.
  for _, shape in ipairs({ "dot", "ring", "square", "diamond", "triangle" }) do
    local fh = io.open("media/textures/indicators/" .. shape .. ".tga", "rb")
    if fh then fh:close() end
    assertNil(fh, shape .. ".tga is retired")
  end
end)

--- A 128x128 indicator tile's pixels (TGA BGRA quads, after the 18-byte header).
local function artPixels(shape, style)
  local fh = assert(io.open("media/textures/indicators/" .. shape .. "_" .. style .. ".tga", "rb"))
  fh:read(18)
  local data = fh:read("*a")
  fh:close()
  return data
end

--- The bounding box of the pixels over half opaque, as its width and height, and the most opaque
--- pixel on the tile's outer edge.
local function artExtent(data)
  local x0, y0, x1, y1, edge = 128, 128, -1, -1, 0
  for y = 0, 127 do
    for x = 0, 127 do
      local a = data:byte((y * 128 + x) * 4 + 4)
      if a > 127 then
        if x < x0 then x0 = x end
        if x > x1 then x1 = x end
        if y < y0 then y0 = y end
        if y > y1 then y1 = y end
      end
      if (x == 0 or x == 127 or y == 0 or y == 127) and a > edge then edge = a end
    end
  end
  return x1 - x0 + 1, y1 - y0 + 1, edge
end

test("render: the halo-free styles draw each shape at the old art's fill, glowing and neon smaller", function()
  -- The v0.1.0 single-file art (64x64, cb7ca0a) filled the box: dot and ring 56 of 64, square 52,
  -- diamond 58, triangle 54 x 49 (over-half-opaque extent), so a migrated container (style plain)
  -- must draw that size at the same Size. Doubled for the 128 tiles; hexagon and star are new and
  -- take the dot's extent on their long side. Red under the M1 art, which drew every style at about
  -- 70% of the box (the dot 90 px wide), and under halo styles drawn at the full fill (their halo
  -- clips the border).
  local old = { dot = { 112, 112 }, ring = { 112, 112 }, square = { 104, 104 },
    diamond = { 116, 116 }, triangle = { 108, 98 } }
  local shapes, styles = artChoices()
  for _, shape in ipairs(shapes) do
    local fullW, fullH
    for _, style in ipairs(styles) do
      local w, h, edge = artExtent(artPixels(shape, style))
      local tile = shape .. "_" .. style
      assertTrue(edge <= 1, tile .. ": the border is transparent (alpha " .. edge .. "), nothing clips")
      if style ~= "glowing" and style ~= "neon" then
        if old[shape] then
          assertTrue(math.abs(w - old[shape][1]) <= 3 and math.abs(h - old[shape][2]) <= 3,
            tile .. ": " .. w .. "x" .. h .. " is the old art's " .. old[shape][1] .. "x" .. old[shape][2])
        else
          local long = math.max(w, h)
          assertTrue(math.abs(long - 112) <= 3, tile .. ": its long side " .. long .. " is the dot's 112")
        end
        if fullW then
          assertEqual(w .. "x" .. h, fullW .. "x" .. fullH, tile .. ": every halo-free style the same size")
        end
        fullW, fullH = w, h
      end
    end
    for _, style in ipairs({ "glowing", "neon" }) do
      local w, h = artExtent(artPixels(shape, style))
      assertTrue(w <= fullW - 10 and h <= fullH - 6,
        shape .. "_" .. style .. ": a smaller core (" .. w .. "x" .. h .. ") with room for its halo")
    end
  end
end)

-- ---------------------------------------------------------------------------
-- The first draw
-- ---------------------------------------------------------------------------

test("render: a stored container draws at login, whatever the skin settings are", function()
  -- red under: OnEnable's NS.CM.RequestApply() removed (the first draw rides on the skin's callback,
  -- which a default skin with "Ignore settings panel" unticked never fires).
  withRenderer(function(p)
    p.skin = p.skin or {}
    p.skin.ignorePanel = false
    local id = newContainer()
    Container.__reset()
    CM.__reset()
    assertNil(Container.Get(id), "the pool starts empty, as after a /reload")
    local savedPreset, savedSkin = NS.MaybeShowPresetPicker, NS.MaybeShowSkinPicker
    NS.MaybeShowPresetPicker, NS.MaybeShowSkinPicker = function() end, function() end
    local ok, err = pcall(function()
      NS.addon:OnEnable()
      M.__fireTimers()
    end)
    NS.MaybeShowPresetPicker, NS.MaybeShowSkinPicker = savedPreset, savedSkin
    if not ok then error(err, 0) end
    assertTrue(Container.Get(id) ~= nil, "the stored container drew on the login's own apply")
  end)
end)

test("render: a container with no stored chip list draws the logged-in character's class chips", function()
  -- red under: a renderer that reads elements.spells.list alone (an empty stored list draws nothing).
  withRenderer(function()
    newContainer({ elements = { spells = { enabled = true } } })   -- made by a mage
    M.__context.classToken = "PRIEST"                                -- a priest logs in on the profile
    Container.__reset()
    CM.RequestApply()
    CM.FlushPending()
    local inst = Container.Get(CM.List()[1])
    local seeds = NS.SpellSeeds[NS.Compat.ClientKey()].PRIEST.chips
    assertEqual(#inst.elements.spells.chips, #seeds, "the priest's chips are drawn")
    local asked = {}
    local real = NS.Range.InSpellRange
    NS.Range.InSpellRange = function(id) asked[#asked + 1] = id; return true end
    local ok, err = pcall(function() inst:Update("known", 20, 25) end)
    NS.Range.InSpellRange = real
    if not ok then error(err, 0) end
    assertEqual(asked[1], seeds[1], "and the priest's spells are the ones asked")
  end, "MAGE")
end)

-- ---------------------------------------------------------------------------
-- The caption (`label`, plan 2026-11-19 M7): no element, laid out beside the elements inside the root
-- ---------------------------------------------------------------------------

--- Store `fields` onto container `id`'s label and apply now.
local function relabel(id, fields)
  local lab = CM.Get(id).label
  for k, v in pairs(fields) do lab[k] = v end
  CM.RequestApply()
  CM.FlushPending()
end

--- The caption's one anchor: point, relative frame, relative point, x, y.
local function capPoint(inst)
  local fs = inst.caption.fs
  assertEqual(fs:GetNumPoints(), 1, "the caption is anchored once")
  return fs:GetPoint(1)
end

test("render: test_caption_text — the caption reads the container's name until it has its own, and follows a rename", function()
  -- red under: a renderer with no caption (inst.caption nil), and under a caption whose name is read
  -- once at build (the rename would need a /reload).
  withRenderer(function()
    local id, _, inst = newContainer({ label = { enabled = true } })
    assertTrue(inst.caption ~= nil, "an enabled label builds the caption")
    assertEqual(inst.caption.fs:GetText(), CM.Get(id).name, "empty text: the container's name")
    assertTrue(inst.caption.fs:IsShown())
    CM.Rename(id, "Boss")
    CM.FlushPending()
    assertEqual(inst.caption.fs:GetText(), "Boss", "a rename shows on the next apply")
    relabel(id, { text = "Focus me" })
    assertEqual(inst.caption.fs:GetText(), "Focus me", "its own text wins over the name")
    relabel(id, { text = "   " })
    assertEqual(inst.caption.fs:GetText(), "Boss", "blank text reads as unset")
    local names = {}
    for i, cell in ipairs(inst.layout) do names[i] = cell.name end
    assertEqual(table.concat(names, ","), "number", "the caption is no element of the order")
  end)
end)

test("render: test_caption_hidden — off by default and while disabled, the root sized as before", function()
  -- red under: a caption drawn or measured while label.enabled is off.
  withRenderer(function()
    local id, _, inst = newContainer()
    assertNil(inst.caption, "no caption is built while the label is off")
    local w0, h0 = inst.width, inst.height
    relabel(id, { enabled = true })
    assertTrue(inst.height > h0, "the caption grows the root")
    relabel(id, { enabled = false })
    assertFalse(inst.caption.fs:IsShown(), "turned off, it hides")
    assertEqual(inst.width .. "x" .. inst.height, w0 .. "x" .. h0, "and the root shrinks back")
    -- Red under an applyCaption that never shows the FontString again after an off / on cycle.
    relabel(id, { enabled = true })
    assertTrue(inst.caption.fs:IsShown(), "turned on again, it shows")
  end)
end)

test("render: test_caption_no_text — an enabled caption with no text and no name draws nothing", function()
  -- red under: a caption that grows the root by its gap, or shows an empty FontString, when its text
  -- and the container's name both read "" (a hand-edited SavedVariables with no name).
  withRenderer(function()
    local id, _, inst = newContainer({ label = { gap = 6 } })
    local w0, h0 = inst.width, inst.height
    CM.Get(id).name = nil
    relabel(id, { enabled = true, text = "" })
    assertTrue(inst.caption == nil or not inst.caption.fs:IsShown(), "no caption shows")
    assertEqual(inst.width .. "x" .. inst.height, w0 .. "x" .. h0, "the root keeps the elements' size")
    CM.Get(id).name = ""
    relabel(id, { text = "  " })
    assertTrue(inst.caption == nil or not inst.caption.fs:IsShown(), "an empty name: still nothing")
    assertEqual(inst.width .. "x" .. inst.height, w0 .. "x" .. h0)
  end)
end)

test("render: test_caption_wider_taller — a caption larger than the elements centers them on it", function()
  -- red under: a Layout that sizes a top caption's root from the elements alone, or drops the
  -- block's centering on the caption (across for top / bottom, down for left / right).
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { padding = 4 },
      label = { enabled = true, gap = 3, size = 30, text = string.rep("W", 30) } })
    local cap, num = inst.caption, inst.elements.number
    local cw, chh, bw, bh = cap.w, cap.h, num.w, num.h
    assertTrue(cw > bw and chh > bh, "the caption is the wider and the taller")
    assertEqual(inst.width, cw + 8, "top: the root as wide as the caption")
    assertEqual(inst.layout[1].x, 4 + (cw - bw) / 2, "the number centered across under it")
    assertEqual(inst.layout[1].y, 4 + chh + 3)
    relabel(id, { position = "bottom" })
    assertEqual(inst.width, cw + 8, "bottom: the same width")
    assertEqual(inst.layout[1].x, 4 + (cw - bw) / 2, "the number centered across over it")
    relabel(id, { position = "left" })
    assertEqual(inst.height, chh + 8, "left: the root as tall as the caption")
    assertEqual(inst.layout[1].y, 4 + (chh - bh) / 2, "the number centered down beside it")
    relabel(id, { position = "right" })
    assertEqual(inst.layout[1].y, 4 + (chh - bh) / 2, "right: the same")
    assertEqual(inst.layout[1].x, 4)
  end)
end)

test("render: test_caption_alone — with every element off the caption is drawn with no gap", function()
  -- red under: a captionBox that adds the gap with no cell beside it.
  withRenderer(function()
    local _, _, inst = newContainer({ layout = { padding = 4 }, elements = { number = { enabled = false } },
      label = { enabled = true, gap = 9 } })
    assertEqual(#inst.layout, 0, "no element is laid out")
    local cap = inst.caption
    assertTrue(cap.fs:IsShown() and cap.w > 0)
    assertEqual(inst.height, cap.h + 8, "the caption and the padding, no gap")
    assertEqual(inst.width, cap.w + 8)
  end)
end)

test("render: test_caption_remeasured — a caption measured short at the apply is corrected on a band change", function()
  -- red under: a caption measured on Apply only (a face not loaded yet at login keeps the estimate's
  -- width until a setting change).
  withRenderer(function()
    local _, _, inst = newContainer({ layout = { padding = 4 }, label = { enabled = true } })
    local num = inst.elements.number
    rawset(inst.caption.fs, "GetStringWidth", function() return 300 end)
    inst:Update("known", 0, 5)
    assertEqual(inst.caption.w, 300, "measured again on the band change")
    assertEqual(inst.width, math.max(300, num.w) + 8, "and the root laid out again to it")
  end)
end)

test("render: test_caption_positions — top, bottom, left and right, inside the padding, the root grown to hold it", function()
  -- red under: a Layout that sizes the root to the elements alone (a caption outside the root would
  -- sit under the drag strip and the preview strips docked on its top edge).
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { padding = 4 }, label = { enabled = true, gap = 3 } })
    relabel(id, { enabled = false })
    local w0, h0 = inst.width, inst.height
    local num = inst.elements.number
    local bw, bh = num.w, num.h
    relabel(id, { enabled = true })
    local cap = inst.caption
    local cw, chh = cap.w, cap.h
    assertTrue(cw > 0 and chh > 0, "the caption measured")

    -- Top, centered (the default): above the elements, the elements below it by the gap.
    local cwide = math.max(cw, bw)
    assertEqual(inst.height, h0 + chh + 3, "top: the root grows by the caption and the gap")
    assertEqual(inst.width, cwide + 8, "and is as wide as the wider of the caption and the elements")
    local p, rel, rp, x, y = capPoint(inst)
    assertEqual(p, "TOP"); assertTrue(rel == inst.frame); assertEqual(rp, "TOPLEFT")
    assertEqual(x, 4 + cwide / 2, "centered across the content")
    assertEqual(y, -4, "at the padding")
    assertEqual(inst.layout[1].y, 4 + chh + 3, "the number sits under it by the gap")

    relabel(id, { align = "left" })
    p, _, _, x = capPoint(inst)
    assertEqual(p .. " " .. x, "TOPLEFT 4", "left aligned: from the padding")
    relabel(id, { align = "right" })
    p, _, _, x = capPoint(inst)
    assertEqual(p .. " " .. x, "TOPRIGHT " .. (4 + cwide), "right aligned: to the content's right edge")

    relabel(id, { position = "bottom", align = "center" })
    _, _, _, _, y = capPoint(inst)
    assertEqual(inst.height, h0 + chh + 3, "bottom: the same growth")
    assertEqual(y, -(4 + bh + 3), "under the elements by the gap")
    assertEqual(inst.layout[1].y, 4, "the number stays at the padding")

    relabel(id, { position = "left" })
    p, _, _, x, y = capPoint(inst)
    assertEqual(inst.width, w0 + cw + 3, "left: the root grows across")
    assertEqual(inst.height, math.max(chh, bh) + 8)
    assertEqual(y, -(4 + (math.max(chh, bh) - chh) / 2), "centered down beside the elements")
    assertEqual(p .. " " .. x, "TOPRIGHT " .. (4 + cw), "its right edge before the elements")
    assertEqual(inst.layout[1].x, 4 + cw + 3, "the number after it by the gap")

    relabel(id, { position = "right" })
    p, _, _, x = capPoint(inst)
    assertEqual(inst.width, w0 + cw + 3, "right: the same growth")
    assertEqual(p .. " " .. x, "TOPLEFT " .. (4 + bw + 3), "after the elements by the gap")
    assertEqual(inst.layout[1].x, 4, "the number stays at the padding")
  end)
end)

test("render: test_caption_outside — outside on each side: on the root's edge by the gap, the root the elements' size", function()
  -- red under: a Layout that reads "outsideTop" ... as inside (or as top), grows the root by an outside
  -- caption, or anchors it from the content's TOPLEFT (plan 2026-11-19 M11).
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { padding = 4 }, label = { enabled = false, gap = 3 } })
    local w0, h0 = inst.width, inst.height
    local cases = {
      { "outsideTop", "center", "BOTTOM", "TOP", 0, 3 },
      { "outsideTop", "left", "BOTTOMLEFT", "TOPLEFT", 0, 3 },
      { "outsideTop", "right", "BOTTOMRIGHT", "TOPRIGHT", 0, 3 },
      { "outsideBottom", "center", "TOP", "BOTTOM", 0, -3 },
      { "outsideBottom", "left", "TOPLEFT", "BOTTOMLEFT", 0, -3 },
      { "outsideBottom", "right", "TOPRIGHT", "BOTTOMRIGHT", 0, -3 },
      { "outsideLeft", "left", "RIGHT", "LEFT", -3, 0 },
      { "outsideRight", "right", "LEFT", "RIGHT", 3, 0 },
    }
    for _, k in ipairs(cases) do
      relabel(id, { enabled = true, position = k[1], align = k[2] })
      local p, rel, rp, x, y = capPoint(inst)
      local what = k[1] .. "/" .. k[2]
      assertEqual(p .. " " .. rp, k[3] .. " " .. k[4], what .. ": its point on the root's edge")
      assertTrue(rel == inst.frame, what .. ": on the root")
      assertEqual(x .. "," .. y, k[5] .. "," .. k[6], what .. ": the gap off the edge")
      assertEqual(inst.width .. "x" .. inst.height, w0 .. "x" .. h0, what .. ": the root keeps the elements' size")
      assertEqual(inst.layout[1].x .. "," .. inst.layout[1].y, "4,4", what .. ": the number stays at the padding")
      assertTrue(inst.caption.fs:IsShown(), what .. ": shown")
    end
  end)
end)

test("render: test_caption_inside_sides — the stored plain sides read as inside, an unknown one as inside top", function()
  -- red under: a CaptionSide that reads "top" ... as outside, or drops an unknown stored value.
  local side = NS.Container.CaptionSide
  for _, s in ipairs({ "top", "bottom", "left", "right" }) do
    local w, out = side(s)
    assertEqual(w, s); assertFalse(out, s .. " is inside")
  end
  local w, out = side("outsideRight")
  assertEqual(w, "right"); assertTrue(out)
  w, out = side("sideways")
  assertEqual(w, "top", "an unknown value: top"); assertFalse(out, "inside")
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { padding = 4 }, label = { enabled = false, gap = 3 } })
    local h0 = inst.height
    relabel(id, { enabled = true, position = "top" })
    assertEqual(inst.height, h0 + inst.caption.h + 3, "a stored top still grows the root (inside)")
  end)
end)

test("render: test_caption_outside_lift — an outside-top caption lifts the drag strip and the preview strips over it", function()
  -- red under: strips docked on the root's top edge with no lift (the strip would cover the caption).
  withRenderer(function()
    local id, _, inst = newContainer({ label = { enabled = true, gap = 5, position = "outsideTop" } })
    assertEqual(inst.captionLift, inst.caption.h + 5, "the caption's height and its gap")
    assertEqual(inst.captionDrop, 0, "nothing under the root")
    relabel(id, { position = "outsideBottom" })
    assertEqual(inst.captionLift, 0, "below the root: nothing to clear")
    -- PS-RM: a strip flipped under the display (LibKa0s#120's place spec) clears it there.
    assertEqual(inst.captionDrop, inst.caption.h + 5, "under it: a flipped strip clears it")
    relabel(id, { position = "top" })
    assertEqual(inst.captionLift, 0, "inside: the root already holds it")
    relabel(id, { position = "outsideTop" })
    relabel(id, { enabled = false })
    assertEqual(inst.captionLift, 0, "turned off: the lift goes")
  end)
end)

test("render: test_caption_lift_without_place_spec — without the library's place spec, the HUD-docked TestStrip takes a caption's new gap", function()
  -- PS-RM review N4: a display whose drag strip could not be built (no KW.AnchorSide) docks its
  -- TestStrip on the HUD, gapped by the caption's reach. red under: a re-dock run for per-plate
  -- instances alone, which left the display's strip at the old gap, over the moved caption.
  local KW = M.LibStub("LibKa0s-Widgets-1.0")
  local side = KW.AnchorSide
  KW.AnchorSide = nil
  local ok, err = pcall(withRenderer, function()
    local id, _, inst = newContainer({ label = { enabled = true, gap = 5, position = "outsideTop" } })
    assertTrue(NS.SetTestMode(true, "test"), "test mode started")
    local strip = inst.strips and inst.strips.test
    assertTrue(inst.dragHandle == false and strip, "no drag strip; the TestStrip is built")
    assertEqual(strip.__dock.dock, "hud", "docked on the HUD")
    assertEqual(strip.__dock.gap, inst.captionLift, "gapped by the caption's reach")
    relabel(id, { gap = 12 })
    assertEqual(strip.__dock.gap, inst.caption.h + 12, "a new reach: the new gap")
    relabel(id, { position = "outsideBottom" })
    assertEqual(strip.__dock.gap, 0, "the caption moved under the display: flush on its top")
    NS.SetTestMode(false, "test")
  end)
  KW.AnchorSide = side
  NS.EndModes("test reset")
  if not ok then error(err, 0) end
end)

test("render: test_caption_fixed_size — a fixed-size container keeps its box, the caption inside it", function()
  -- red under: a Layout that grows a fixed box by the caption.
  withRenderer(function()
    local id, _, inst = newContainer({ layout = { sizing = "fixed", width = 200, height = 80, padding = 4 },
      label = { enabled = true, gap = 2 } })
    assertEqual(inst.width .. "x" .. inst.height, "200x80", "the stored box")
    local cap, num = inst.caption, inst.elements.number
    local cwide = math.max(cap.w, num.w)
    local contentH = cap.h + 2 + num.h + 8
    local _, _, _, x, y = capPoint(inst)
    assertEqual(x, 4 + cwide / 2 + (200 - (cwide + 8)) / 2, "centered across the box")
    assertEqual(y, -(4 + (80 - contentH) / 2), "the caption and the elements centered down it together")
    assertTrue(id ~= nil)
  end)
end)

test("render: test_caption_color_modes — band, fixed and class, as the elements", function()
  -- red under: a caption painted once at build, or in the number's color.
  withRenderer(function()
    local fixed = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    local _, setId, inst = newContainer({ label = { enabled = true, colorMode = "band" } })
    assertColor(color3({ inst.caption.fs:GetTextColor() }), band(setId, 3).textColor, "band: the band's text color")
    local _, _, inst2 = newContainer({ label = { enabled = true, colorMode = "fixed", color = fixed,
      colorFromSkin = false } })
    assertColor(color3({ inst2.caption.fs:GetTextColor() }), fixed, "fixed: the swatch")
    local _, _, inst3 = newContainer({ label = { enabled = true, colorMode = "class", color = fixed } })
    assertColor(color3({ inst3.caption.fs:GetTextColor() }), M.RAID_CLASS_COLORS.MAGE, "class: the unit's class")
    -- red under: a follow-the-skin sweep (the gold caption of 2026-11-20).
    local _, _, inst4 = newContainer({ label = { enabled = true } })
    assertColor(color3({ inst4.caption.fs:GetTextColor() }), { 1, 1, 1 }, "the default: fixed white")
  end, "MAGE")
end)

-- ---------------------------------------------------------------------------
-- One line, alignment and the band span (the owner, 2026-11-20)
-- ---------------------------------------------------------------------------

--- A target container at the template's own layout (joinText on), on a fresh Melee / Ranged set.
local function joinedContainer(opts)
  local setId = B.Create("Join bands", "melee_ranged")
  opts = opts or {}
  opts.bandSet = setId
  local id = CM.Create("target", opts)
  CM.FlushPending()
  return id, setId, Container.Get(id)
end

test("render: test_join_default — number and text are one line by default, the label in its own color", function()
  -- red under: two cells of different widths (the owner: "28+    OOR" read as slots).
  withRenderer(function()
    local _, setId, inst = joinedContainer({ elements = { text = { enabled = true } } })
    local text = inst.elements.number.fs:GetText()
    local hex = text:match("^20\226\128\14725 |cff(%x%x%x%x%x%x)MID|r$")
    assertTrue(hex ~= nil, "one line, figure then label: " .. tostring(text))
    local c = band(setId, 3).textColor
    assertEqual(hex, ("%02x%02x%02x"):format(math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5),
      math.floor(c.b * 255 + 0.5)), "the label wears the band's text color")
    assertFalse(inst.elements.text.on, "the text element takes no cell")
    assertEqual(#inst.layout, 1, "one cell")
  end)
end)

test("render: test_join_order_and_off — text first follows the order; off draws two cells again", function()
  withRenderer(function()
    local id, _, inst = joinedContainer({ elements = { text = { enabled = true },
      order = { "text", "number", "indicator", "spells" } } })
    assertTrue(inst.elements.number.fs:GetText():match("^|cff%x+MID|r 20\226\128\14725$") ~= nil, "label first")
    local c = CM.Get(id)
    c.layout.joinText = false
    CM.RequestApply()
    CM.FlushPending()
    inst:Render("known", 20, 25)
    assertEqual(inst.elements.number.fs:GetText(), "20\226\128\14725", "off: the number alone")
    assertEqual(inst.elements.text.fs:GetText(), "MID", "and the text in its own cell")
    assertEqual(#inst.layout, 2)
  end)
end)

test("render: test_join_needs_both — with the text hidden the number reads as before", function()
  withRenderer(function()
    local _, _, inst = joinedContainer()
    assertEqual(inst.elements.number.fs:GetText(), "20\226\128\14725")
  end)
end)

test("render: test_align — left, center and right place the line in its cell and the block in a fixed box", function()
  withRenderer(function()
    local id, _, inst = joinedContainer({ layout = { sizing = "fixed", width = 300, height = 40, align = "left" } })
    local f = inst.elements.number.frame
    assertEqual(inst.elements.number.fs:GetJustifyH(), "LEFT")
    local placed
    rawset(f, "SetPoint", function(_, ...) placed = { ... } end)
    inst:Layout()
    assertEqual(placed[4], 4, "left: at the padding")
    local c = CM.Get(id)
    c.layout.align = "right"
    CM.RequestApply()
    CM.FlushPending()
    inst:Layout()
    rawset(f, "SetPoint", nil)
    assertEqual(inst.elements.number.fs:GetJustifyH(), "RIGHT")
    assertEqual(placed[4], 300 - 4 - inst.elements.number.w, "right: against the far padding")
  end)
end)

test("render: test_band_span — the Band span format writes the band's reach, not the bracket", function()
  -- red under: only the bracket's formats (the owner's 5 yd steps did not match the bands).
  withRenderer(function()
    local _, _, inst = joinedContainer({ elements = { number = { format = "band" } } })
    assertEqual(inst.elements.number.fs:GetText(), "20\226\128\14730", "MID's yards, 20 to 30")
    inst:Render("known", 40, nil)
    assertEqual(inst.elements.number.fs:GetText(), "40+", "beyond: from the reach before it")
    inst:Render("unknown")
    assertEqual(inst.elements.number.fs:GetText(), "?", "no band: the bracket's unknown label")
  end)
end)

test("render: test_band_span_spell — a spell band's span is its anchor's reported reach (Hawk Eye 8-41)", function()
  local N = NS.Elements.Number
  local set = { bands = {
    { from = 0, to = 5, rule = { type = "spell", role = "melee" } },
    { from = 5, to = 8, rule = { type = "gap" } },
    { from = 8, to = 35, rule = { type = "spell", role = "ranged" } },
    { from = 35, rule = { type = "beyond" } },
  } }
  local real = NS.Range.AnchorFor
  NS.Range.AnchorFor = function(role)
    if role == "ranged" then return { id = 75, minRange = 8, maxRange = 41 } end
    return { id = 2973, minRange = 0, maxRange = 0 }
  end
  local ok, err = pcall(function()
    local ctx = { state = "known", set = set }
    ctx.band = 1; assertEqual(N.BandSpan(ctx), "0\226\128\1475", "melee reported 0: its yards")
    ctx.band = 2; assertEqual(N.BandSpan(ctx), "5\226\128\1478", "the dead zone's yards")
    ctx.band = 3; assertEqual(N.BandSpan(ctx), "8\226\128\14741", "Auto Shot's talented reach")
    ctx.band = 4; assertEqual(N.BandSpan(ctx), "41+", "beyond starts where Auto Shot stops")
  end)
  NS.Range.AnchorFor = real
  if not ok then error(err, 0) end
end)

test("render: test_align_with_caption — the elements follow the container's Align, not the caption's", function()
  -- red under: the block offset read from the caption's own alignment.
  withRenderer(function()
    local _, _, inst = joinedContainer({ name = "A very long caption for this one",
      label = { enabled = true, position = "top", align = "center" }, layout = { align = "left" } })
    local f = inst.elements.number.frame
    local placed
    rawset(f, "SetPoint", function(_, ...) placed = { ... } end)
    inst:Layout()
    rawset(f, "SetPoint", nil)
    assertEqual(placed[4], 4, "left under a wider centered caption: at the padding")
  end)
end)
