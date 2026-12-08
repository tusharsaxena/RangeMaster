-- tests/test_container_caption.lua — the renderer's caption (`label`) and the one-line join: the
-- caption's text, sides, outside placement and lift, and number and text drawn as one line with its
-- alignment and the band span format. Split from tests/test_container_render.lua (RNG-12); the
-- harness is tests/container_render_env.lua, and tests/test_container_layout.lua pins the layout's
-- snapshot.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local CM, B, Container = NS.CM, NS.BandSets, NS.Container
local R = dofile("tests/container_render_env.lua")
local withRenderer, newContainer, color3, assertColor, band =
  R.withRenderer, R.newContainer, R.color3, R.assertColor, R.band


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
