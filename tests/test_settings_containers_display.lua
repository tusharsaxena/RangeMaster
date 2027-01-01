-- tests/test_settings_containers_display.lua — the Containers page's Display entry past its Layout tab
-- (settings/Containers_Display.lua, settings/Containers_SpellChips.lua): Frame, Number, Text, Dot with
-- its style tiles, and Spell chips with its list editor. Split from tests/test_settings_containers.lua,
-- which keeps the page itself, the General entry and the Layout tab (RM-28).

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local E = dofile("tests/settings_env.lua")
local CM = NS.CM

local function slash(line) return E.capture(function() NS.Slash:OnSlash(line) end) end

test("settings: Display > Frame > Border ends with Border opacity, a percent slider after the color pair", function()
  -- Red under the v0.1.0 page, which had no border opacity row.
  local border = {}
  for _, row in ipairs(NS.Schema) do
    if row.page == "containers_display" and row.subgroup == NS.L["Border"] then border[#border + 1] = row end
  end
  table.sort(border, function(a, b) return a.order < b.order end)
  local opacity = border[#border]
  assertEqual(opacity.path, "container.frame.border.alpha", "the last Border row")
  assertEqual(opacity.label, NS.L["Border opacity"])
  assertEqual(opacity.group, NS.L["Frame"])
  -- LibKa0s v1.108.0 (SD-SK-RM.4, .5): the block's two skin companions sit between the color pair
  -- and the extra, the style's first, then the color's.
  assertEqual(border[#border - 1].path, "container.frame.border.colorFromSkin", "Use the skin's color before it")
  assertEqual(border[#border - 2].path, "container.frame.border.textureFromSkin", "the style's companion first")
  assertEqual(border[#border - 3].path, "container.frame.border.colorMode", "after the color pair")
  -- Each Use the skin's color says it is read in Fixed mode only (Band and Class come first, U-30).
  local tip = NS.L["While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it."]
  for _, path in ipairs({ "container.frame.border.colorFromSkin", "container.frame.background.colorFromSkin",
                          "container.elements.number.colorFromSkin", "container.elements.indicator.colorFromSkin",
                          "container.label.colorFromSkin" }) do
    local row = NS.FindSchemaRow(path)
    assertTrue(row ~= nil, path .. " is a row")
    -- An element's companion says which switch it needs after these words (D-11 to D-13 of
    -- docs/settings/2026-12-30/); the frame's two have none.
    assertEqual(row.tooltip:sub(1, #tip), tip, path .. "'s tooltip")
    assertTrue(row.tooltip == tip or row.tooltip:sub(#tip + 1):find("^ Needs Show %a+%.$") ~= nil,
      path .. "'s tail: " .. row.tooltip)
    assertEqual(row.default, false, path .. " defaults off (owner 2026-11-23)")
  end
  assertEqual(NS.FindSchemaRow("container.elements.number.outline").default, "OUTLINE", "Font flags default OUTLINE")
  assertNil(NS.FindSchemaRow("container.elements.number.fontFromSkin"), "the face takes no companion")
  assertTrue(opacity.isPercent, "shown as a percent")
  assertEqual(opacity.min, 0); assertEqual(opacity.max, 1); assertEqual(opacity.step, 0.05)
end)

-- ── the Display entry's Dot and Spell chips tabs (plan 2026-11-19, M3) ──────────────────────

--- The rows of the Display entry, by path.
local function displayRows()
  local out = {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do out[row.path] = row end
  return out
end

test("settings: test_display_tabs — Display carries Layout, Frame, Number, Text, Dot and Spell chips; the rail has no Indicator", function()
  -- red under: the v0.1.0 rail, whose Indicator entry held the dot and the spell chips; and a seventh
  -- tab (the Label tab of its own, RNG-11: options-ui-§13 holds a rail page to six labels).
  local L = NS.L
  local groups, seen = {}, {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if not seen[row.group] then seen[row.group] = true; groups[#groups + 1] = row.group end
  end
  assertEqual(table.concat(groups, ","), table.concat({ L["Layout"], L["Frame"], L["Number"], L["Text"],
    L["Dot"], L["Spell chips"] }, ","), "the tabs, in order")
  assertTrue(#groups <= 6, "at most six tabs on a rail page (options-ui-§13): " .. #groups)
  for _, row in ipairs(NS.Schema) do
    assertTrue(row.page ~= "containers_indicator", tostring(row.path) .. " still names the Indicator entry")
  end
  local rows = displayRows()
  for path, group in pairs({
    ["container.elements.indicator.enabled"] = "Dot", ["container.elements.indicator.shape"] = "Dot",
    ["container.elements.indicator.style"] = "Dot", ["container.elements.indicator.size"] = "Dot",
    ["container.elements.indicator.color"] = "Dot", ["container.elements.indicator.colorMode"] = "Dot",
    ["container.elements.spells.enabled"] = "Spell chips", ["container.elements.spells.style"] = "Spell chips",
    ["container.elements.spells.size"] = "Spell chips",
  }) do
    assertTrue(rows[path] ~= nil, path .. " is on the Display entry")
    assertEqual(rows[path].group, L[group], path .. " on the " .. group .. " tab")
  end
  assertEqual(rows["container.elements.indicator.enabled"].label, L["Show dot"])
  local dot = {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if row.group == L["Dot"] then dot[#dot + 1] = row.path:match("indicator%.(%a+)$") end
  end
  assertEqual(table.concat(dot, ","), "enabled,shape,size,style,color,colorMode,colorFromSkin",
    "Show dot, Shape, Size, the Style tiles, then the color pair")
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = E.page("containers", "Containers")
    NS.__renderContainersPage(ctx)
    assertEqual(table.concat(E.railLabels(ctx), ","), "General,Display")
  end)
end)

test("settings: test_label_tab — the Text tab's Caption block, in order: show, text, position, align, gap, the Caption font block", function()
  -- red under: no container.label rows (the caption reachable only by a raw store); or the caption
  -- back on a Label tab of its own (RNG-11), or its rows ahead of the text element's.
  local L = NS.L
  local got, textRows, subs = {}, {}, {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if row.group == L["Text"] then
      local field = row.path:match("^container%.label%.(.+)$")
      if field then
        got[#got + 1] = field
        subs[row.subgroup or "-"] = true
      elseif #got == 0 then
        textRows[#textRows + 1] = row.path
      end
    end
  end
  assertEqual(#textRows, 10, "the text element's own rows (show, uppercase, its Font block) come first")
  assertTrue(subs[L["Caption"]] and subs[L["Caption font"]], "under a Caption heading and a Caption font heading")
  -- Red under the old words: Show text label and Show label, two "label" switches on one tab (D-1).
  assertEqual(displayRows()["container.elements.text.enabled"].label, L["Show band label"], "the band's word")
  assertEqual(displayRows()["container.label.enabled"].label, L["Show caption"], "the caption's switch")
  assertEqual(displayRows()["container.label.text"].label, L["Caption text"])
  -- LibKa0s v1.108.0 (SD-SK-RM.2, .3): the Font block ends with its two skin companions, and the
  -- face takes none (its "Skin's font" value is the skin's own).
  assertEqual(table.concat(got, ","),
    "enabled,text,position,align,gap,font,size,color,colorMode,outline,shadow,colorFromSkin,shadowFromSkin",
    "every Caption block row is a container.label field, the Font block's color pair and companions included")
end)

test("settings: test_label_tab_rows — the Caption rows' controls, Align's shownWhen and the /rm set round trip", function()
  -- red under: a Caption text that is not typed, a Position or Align list that moved, an Align shown
  -- for the sides, or a caption /rm set and /rm reset cannot reach. (Split out of test_label_tab for
  -- the release gate's CCN 15 line; the assertions are the ones it carried.)
  local L = NS.L
  local rows = displayRows()
  local text = rows["container.label.text"]
  assertEqual(text.dialogControl, "EditBox", "the text is typed, and applies on Enter")
  assertEqual(text.default, "", "empty by default: the container's name")
  -- Plan 2026-11-19 M11: inside and outside on every side; the plain sides stay the inside ones.
  assertEqual(table.concat(rows["container.label.position"].sorting, ","),
    "top,outsideTop,bottom,outsideBottom,left,outsideLeft,right,outsideRight")
  assertEqual(rows["container.label.position"].values.top, L["Inside top"], "a stored side reads as inside")
  assertEqual(table.concat(rows["container.label.align"].sorting, ","), "left,center,right")
  -- Red under an Align shownWhen that matches Left / Right, or nothing (the path alone was checked).
  local when = rows["container.label.align"].shownWhen
  assertEqual(when.path, "container.label.position", "Align follows Position")
  local eq = {}
  for i, v in ipairs(type(when.equals) == "table" and when.equals or { when.equals }) do eq[i] = v end
  table.sort(eq)
  assertEqual(table.concat(eq, ","), "bottom,outsideBottom,outsideTop,top", "Align is drawn for the tops and bottoms only")
  assertEqual(table.concat(rows["container.label.colorMode"].sorting or {}, ","), "band,fixed,class",
    "the color mode is the elements' three")
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    slash("set container.label.enabled true")
    slash("set container.label.position outsideLeft")
    slash("set container.label.text Healer")
    local c = CM.Get(id)
    assertTrue(c.label.enabled, "/rm set reaches the label")
    assertEqual(c.label.position, "outsideLeft")
    assertEqual(c.label.text, "Healer")
    slash("reset container.label.text")
    assertEqual(c.label.text, "", "a reset gives the name back")
  end)
end)

test("settings: test_dot_style_row — the Style row is a dropdown in the schema, reached by /rm set, hidden for Bar and Spell icon", function()
  -- red under: no container.elements.indicator.style row (the style only reachable by a raw store).
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local row = displayRows()["container.elements.indicator.style"]
    assertTrue(row ~= nil, "the style row exists")
    assertEqual(table.concat(row.sorting, ","), "plain,matte,glossy,glowing,neon,gem")
    assertEqual(row.default, "matte", "matte is the default")
    assertTrue(row.skipRender, "the tiles are its surface")
    slash("set container.elements.indicator.style gem")
    assertEqual(CM.Get(id).elements.indicator.style, "gem", "/rm set reaches it")
    slash("set container.elements.indicator.style chrome")
    assertEqual(CM.Get(id).elements.indicator.style, "gem", "a style that is none is refused")
    -- options-ui-§22: a section no selector value uses is hidden, not dimmed.
    assertNil(row.disabledIf, "never dimmed")
    assertEqual(row.shownWhen.path, "container.elements.indicator.shape", "Shape chooses it")
    local shown = {}
    for _, v in ipairs(row.shownWhen.equals) do shown[v] = true end
    for shape, off in pairs({ dot = false, ring = false, star = false, hexagon = false, bar = true, icon = true }) do
      assertEqual(shown[shape] == nil, off, shape .. (off and " takes no style" or " takes a style"))
    end
  end)
end)

--- The Display entry's Dot tab, drawn for the selected container: its ctx.
local function dotTab()
  local ctx = E.page("containers", "Containers")
  ctx.activeSection, ctx.sectionTabs = "containers_display", { containers_display = NS.L["Dot"] }
  NS.__renderContainersPage(ctx)
  return ctx
end

test("settings: test_dot_style_tiles — the Dot tab draws a tile per style in the stored shape, and a click writes the style", function()
  -- red under: a Dot tab with no tiles (the style only on the CLI), or tiles drawing the old art.
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.indicator.shape", "hexagon")
    CM.SetField(id, "elements.indicator.enabled", true)
    local ctx = dotTab()
    local labels = E.labels(ctx)
    assertTrue(labels[NS.L["Style"]], "the Style heading is drawn")
    assertTrue(labels[NS.L["Show dot"]] and labels[NS.L["Shape"]], "with the rows above it")
    local tiles = ctx.rmStyleTiles or {}
    assertEqual(#tiles, 6, "one tile per style")
    local keys = {}
    for i, tile in ipairs(tiles) do
      keys[i] = tile.rmStyle
      local art = tostring(tile.rmArtPath)
      assertTrue(art:find("indicators\\hexagon_" .. tile.rmStyle, 1, true) ~= nil,
        tile.rmStyle .. " draws the stored shape in that style: " .. art)
    end
    assertEqual(table.concat(keys, ","), "plain,matte,glossy,glowing,neon,gem")
    tiles[5]:__fire("OnClick")
    assertEqual(CM.Get(id).elements.indicator.style, "neon", "a click writes the style")
  end)
end)

test("settings: the style tiles gray in place while Show dot is off, and a click then writes nothing", function()
  -- red under: tiles that read the shape alone (SR-22 of docs/settings/2026-12-30/).
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.indicator.enabled", true)
    local ctx = dotTab()
    local tiles = ctx.rmStyleTiles
    assertFalse(tiles[1].rmOff, "live while the dot shows")
    local before = CM.Get(id).elements.indicator.style
    NS.SetByPath("container.elements.indicator.enabled", false)
    for _, fn in ipairs(ctx.refreshers) do fn() end
    assertTrue(tiles[1].rmOff, "grayed by the refresher, with no redraw")
    tiles[5]:__fire("OnClick")
    assertEqual(CM.Get(id).elements.indicator.style, before, "a click writes nothing")
  end)
end)

test("settings: test_dot_style_tiles_off — for Bar and Spell icon the Style subsection is not drawn", function()
  -- red under: tiles drawn (grayed) for a shape that takes no style (options-ui-§22: hidden, not
  -- dimmed), or the Color subsection lost with them.
  local L = NS.L
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    for _, shape in ipairs({ "bar", "icon" }) do
      CM.SetField(id, "elements.indicator.shape", shape)
      local ctx = dotTab()
      local labels = E.labels(ctx)
      assertNil(labels[L["Style"]], shape .. ": no Style heading")
      assertEqual(#(ctx.rmStyleTiles or {}), 0, shape .. ": no tiles")
      assertTrue(labels[L["Shape and size"]] and labels[L["Color"]], shape .. ": the other subsections stay")
      assertEqual(CM.Get(id).elements.indicator.style, "matte", "the stored style is kept")
    end
  end)
end)

--- Whether `got` (r, g, b) is `want`'s first three components.
local function sameRGB(got, want)
  for i = 1, 3 do
    if type(got[i]) ~= "number" or math.abs(got[i] - want[i]) > 1e-6 then return false end
  end
  return true
end

test("settings: test_dot_style_tiles_scope — stock while Ignore settings panel is on, the skin's with it cleared, live", function()
  -- red under: tiles painted through NS.Skin.Color, which knows no Scope, so they wore the skin while
  -- the labels beside them went stock (the skin-defaults audit's SD-SK-RM.12).
  local Skin = M.LibStub("LibKa0s-Skin-1.0")
  local panel, fonts = Skin:GetIgnore("RangeMaster")
  local ok, err = pcall(E.with, function()
    NS.SelectContainer(CM.Create("target"))
    Skin:SetIgnore("RangeMaster", true, fonts)
    local ctx = dotTab()
    local plain = ctx.rmStyleTiles[1]   -- not the stored style (matte), so edged in input.border
    local stockBg, stockEdge = { 0.08, 0.07, 0.06 }, { 0.25, 0.22, 0.16 }
    assertTrue(sameRGB(plain.rmBgRGB, stockBg), "ignored: the stock fill")
    assertTrue(sameRGB(plain.rmEdgeRGB, stockEdge), "ignored: the stock edge")
    local picked = ctx.rmStyleTiles[2]  -- the stored style (matte): edged in the accent
    assertTrue(picked.rmPicked and sameRGB(picked.rmEdgeRGB, { 1, 0.82, 0 }), "ignored: the stock accent edge")
    assertTrue(sameRGB(picked.rmBgRGB, stockBg), "ignored: the picked tile takes the same fill")
    Skin:SetIgnore("RangeMaster", false, fonts)
    assertTrue(sameRGB(plain.rmBgRGB, { NS.Skin.Color("input.bg") }), "cleared: the skin's input.bg, repainted live")
    assertTrue(sameRGB(plain.rmEdgeRGB, { NS.Skin.Color("input.border") }), "cleared: the skin's input.border")
    assertTrue(sameRGB(picked.rmEdgeRGB, { NS.Skin.Color("text.accent") }), "cleared: the skin's text.accent")
    Skin:SetIgnore("RangeMaster", true, fonts)
    assertTrue(sameRGB(plain.rmBgRGB, stockBg), "ignored again: stock, live")
  end)
  Skin:SetIgnore("RangeMaster", panel, fonts)
  if not ok then error(err, 0) end
end)

test("settings: the style tiles are handed back before the next render clears the scroll", function()
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = dotTab()
    local first = ctx.rmStyleTiles[1]
    local savedClear = NS.Helpers.ClearScroll
    local released
    NS.Helpers.ClearScroll = function(...)
      released = #ctx.rmStyleTiles == 0
      return savedClear(...)
    end
    local ok, err = pcall(NS.__renderContainersPage, ctx)
    NS.Helpers.ClearScroll = savedClear
    if not ok then error(err, 0) end
    assertTrue(released, "the old tiles are released before the clear")
    assertEqual(#ctx.rmStyleTiles, 6, "and the new render drew six")
    -- red under: a release that empties the list but never hands the tiles to the free list (every
    -- render would then build six new Buttons and leak the old ones).
    local reused = false
    for _, tile in ipairs(ctx.rmStyleTiles) do
      if tile == first then reused = true end
    end
    assertTrue(reused, "the next render reuses a released tile")
  end)
end)

--- Run `ctx`'s refreshers, as a write from any of its widgets does (O.RefreshScalars).
local function refresh(ctx)
  for _, fn in ipairs(ctx.refreshers or {}) do pcall(fn) end
end

--- Each tile's art tint as "r,g,b", in tile order: what a repaint by the tiles' refresher hands
--- SetVertexColor (the kit's default texture stub keeps no vertex color, so it is recorded here).
local function tints(ctx)
  local out = {}
  for i, tile in ipairs(ctx.rmStyleTiles) do
    rawset(tile.rmArt, "SetVertexColor", function(_, r, g, b) out[i] = table.concat({ r, g, b }, ",") end)
  end
  refresh(ctx)
  for _, tile in ipairs(ctx.rmStyleTiles) do rawset(tile.rmArt, "SetVertexColor", nil) end
  return out
end

test("settings: test_dot_style_tiles_paint — the stored style is the picked tile, tinted as the dot draws, the dot's art for Bar and Spell icon", function()
  -- red under: every tile (or none) edged as picked, a picked fallback other than matte, a tint from
  -- the wrong band or one that ignores the fixed swatch, and Bar or Spell icon tiles drawing no art.
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local function picked(ctx)
      local out = {}
      for _, tile in ipairs(ctx.rmStyleTiles) do
        if tile.rmPicked then out[#out + 1] = tile.rmStyle end
      end
      return table.concat(out, ",")
    end
    CM.SetField(id, "elements.indicator.style", "glossy")
    local ctx = dotTab()
    assertEqual(picked(ctx), "glossy", "the stored style alone is picked")
    local c = CM.Get(id)
    c.elements.indicator.style = nil
    ctx = dotTab()
    assertEqual(picked(ctx), "matte", "no stored style picks matte")
    local band1 = NS.BandSets.Get(c.bandSet or NS.BandSets.DefaultId()).bands[1].indicatorColor
    assertEqual(tints(ctx)[2], table.concat({ band1.r, band1.g, band1.b }, ","),
      "band mode: the first band's dot color")
    CM.SetField(id, "elements.indicator.colorMode", "fixed")
    CM.SetField(id, "elements.indicator.color", { r = 0.25, g = 0.5, b = 0.75, a = 1 })
    ctx = dotTab()
    assertEqual(tints(ctx)[4], "0.25,0.5,0.75", "fixed mode: the swatch")
    for _, shape in ipairs({ "bar", "icon" }) do
      CM.SetField(id, "elements.indicator.shape", shape)
      ctx = dotTab()
      for _, tile in ipairs(ctx.rmStyleTiles) do
        assertTrue(tostring(tile.rmArtPath):find("indicators\\dot_" .. tile.rmStyle, 1, true) ~= nil,
          shape .. ": the " .. tile.rmStyle .. " tile draws the dot's art")
      end
    end
  end)
end)

test("settings: test_dot_style_tiles_refresh — a Shape or color write repaints the tiles in place, a move to or from Bar redraws the tab", function()
  -- red under: tiles with no refresher of their own (options-ui-§11): they keep the old shape's art
  -- and the old tint, and stay lit for Bar, until something else re-renders the page.
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local ctx = dotTab()
    local tiles = ctx.rmStyleTiles
    local savedRefresh, asked = NS.RequestPanelRefresh, 0
    NS.RequestPanelRefresh = function() asked = asked + 1 end
    local ok, err = pcall(function()
      NS.SetByPath("container.elements.indicator.shape", "star")
      refresh(ctx)
      assertTrue(tostring(tiles[1].rmArtPath):find("indicators\\star_plain", 1, true) ~= nil,
        "the tiles draw the new shape: " .. tostring(tiles[1].rmArtPath))
      assertEqual(asked, 0, "a shape that takes a style repaints in place, no redraw")
      NS.SetByPath("container.elements.indicator.colorMode", "fixed")
      NS.SetByPath("container.elements.indicator.color", { r = 0.5, g = 0.25, b = 1, a = 1 })
      assertEqual(tints(ctx)[3], "0.5,0.25,1", "the new tint")
      NS.SetByPath("container.elements.indicator.shape", "bar")
      refresh(ctx)
      assertTrue(asked > 0, "Bar asks for a redraw (the Style subsection goes)")
    end)
    NS.RequestPanelRefresh = savedRefresh
    if not ok then error(err, 0) end
    ctx = dotTab()
    assertEqual(#(ctx.rmStyleTiles or {}), 0, "and the redraw draws no tiles")
  end)
end)

test("settings: test_dot_style_tiles_onrelease — a release the page does not see still takes the tiles off their slot", function()
  -- red under: no OnRelease on the tiles' slot (options-ui-§19): a clear the Containers renderer
  -- does not run pools the SimpleGroup with the six Buttons still on it.
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = dotTab()
    local tiles = {}
    for i, tile in ipairs(ctx.rmStyleTiles) do tiles[i] = tile end
    local slot = tiles[1].rmSlot
    assertTrue(slot ~= nil, "the tile knows its slot")
    -- What a parent's ReleaseChildren (or another page's clear) does to the slot in the client.
    NS.AceGUI:Release(slot)
    for _, tile in ipairs(tiles) do
      assertTrue(tile.rmParked, "every tile is parked")
      assertFalse(tile:IsShown(), "and hidden")
    end
    assertEqual(#ctx.rmStyleTiles, 0, "the page forgets them")
    ctx = dotTab()
    assertEqual(#ctx.rmStyleTiles, 6, "the next render draws six again")
  end)
end)

test("settings: test_dot_shape_row — the Shape row offers the seven shapes, Bar and Spell icon, and /rm set takes the new ones", function()
  -- red under: SHAPES or SHAPES_SORT without hexagon or star (the panel could not pick them and
  -- /rm set would refuse them).
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local row = displayRows()["container.elements.indicator.shape"]
    assertEqual(table.concat(row.sorting, ","), "dot,ring,square,diamond,triangle,hexagon,star,bar,icon")
    for _, key in ipairs(row.sorting) do
      assertTrue(row.values[key] ~= nil, key .. " has a label")
    end
    for _, shape in ipairs({ "hexagon", "star" }) do
      slash("set container.elements.indicator.shape " .. shape)
      assertEqual(CM.Get(id).elements.indicator.shape, shape, "/rm set takes " .. shape)
    end
    slash("set container.elements.indicator.shape blob")
    assertEqual(CM.Get(id).elements.indicator.shape, "star", "a shape that is none is refused")
  end)
end)

--- Every label and text drawn in `ctx`'s scroll, in draw order.
local function drawnOrder(ctx)
  local out = {}
  local function walk(w)
    for _, child in ipairs(w.children or {}) do
      if child.labelText then out[#out + 1] = child.labelText end
      if child.text then out[#out + 1] = child.text end
      walk(child)
    end
  end
  walk(ctx.scroll)
  return out
end

test("settings: test_number_text_tab_order — Show number leads, Reading holds the join; Uppercase closes the band label's Font run", function()
  -- red under: Format beside Show number above the first heading (options-ui-§7, D-3); the join two
  -- tabs away from the element it changes (D-2); Uppercase unheaded, or a second Font heading.
  local L = NS.L
  local fields, runs = E.displayFields(L["Number"])
  assertEqual(table.concat(fields, ",", 1, 3), "elements.number.enabled,elements.number.format,layout.joinText",
    "Show number, then Format and the join")
  assertEqual(table.concat(runs, ","), table.concat({ "-", L["Reading"], L["Font"] }, ","),
    "the master switch, then Reading, then Font")
  assertTrue(NS.FindSchemaRow("container.elements.number.enabled").solo, "Show number is alone on its line")
  local join = NS.FindSchemaRow("container.layout.joinText")
  local tail = "Needs Show number and Show band label (Containers > Display > Text)."
  local desc = tostring(join.desc)
  assertEqual(desc:sub(-#tail), tail, "the join's tooltip ends with the dependent tail (options-ui-§21)")
  assertNil(desc:find("Needs both", 1, true), "and not the old sentence")
  fields, runs = E.displayFields(L["Text"])
  assertEqual(fields[1], "elements.text.enabled", "Show band label leads")
  assertEqual(table.concat(runs, ","), table.concat({ "-", L["Font"], L["Caption"], L["Caption font"] }, ","),
    "each heading once")
  local lastFont
  for i, f in ipairs(fields) do
    if f:match("^elements%.text%.") then lastFont = i end
  end
  assertEqual(fields[lastFont], "elements.text.upper", "Uppercase is the Font run's last row")
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = E.page("containers", "Containers")
    ctx.activeSection, ctx.sectionTabs = "containers_display", { containers_display = L["Number"] }
    NS.__renderContainersPage(ctx)
    assertTrue(E.labels(ctx)[L["Number and text on one line"]], "the join is drawn on Number")
  end)
end)

test("settings: test_display_order_unique — no two rows of a Display tab share an order (S-3)", function()
  -- red under: Band tint opacity at order 130 beside the composed Use the skin's color, also 130:
  -- table.sort is not stable, so the two could swap between loads.
  local seen = {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    local key = row.group .. "/" .. tostring(row.order)
    assertNil(seen[key], row.path .. " shares order " .. tostring(row.order) .. " with " .. tostring(seen[key]))
    seen[key] = row.path
  end
  local bg = {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if row.subgroup == NS.L["Background"] then bg[#bg + 1] = row.path end
  end
  assertEqual(bg[#bg], "container.frame.background.bandAlpha", "Band tint opacity closes Background")
end)

test("settings: test_dot_tab_order — Show dot leads, then Shape and size, Style, Color", function()
  -- red under: Shape, Size and the color pair unheaded under Show dot (options-ui-§7, D-3).
  local L = NS.L
  local _, runs = E.displayFields(L["Dot"])
  assertEqual(table.concat(runs, ","), table.concat({ "-", L["Shape and size"], L["Style"], L["Color"] }, ","),
    "the headings, each once")
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local order = drawnOrder(dotTab())
    local at = {}
    for i, text in ipairs(order) do at[text] = at[text] or i end
    assertTrue(at[L["Shape and size"]] < at[L["Style"]] and at[L["Style"]] < at[L["Color"]],
      "drawn in that order: " .. table.concat(order, " | "))
  end)
end)

-- ── the Spell chips tab's list editor (RangeMaster#14) ──────────────────────────────────────

local L_SPELLS = NS.L["Spell chips"]

--- The Display entry's Spell chips tab, drawn for the selected container: its ctx.
local function spellsTab()
  local ctx = E.page("containers", "Containers")
  ctx.activeSection, ctx.sectionTabs = "containers_display", { containers_display = L_SPELLS }
  NS.__renderContainersPage(ctx)
  return ctx
end

--- The first widget in `ctx`'s scroll whose label or text is `text`.
local function widgetNamed(ctx, text)
  local function walk(w)
    for _, child in ipairs(w.children or {}) do
      if child.labelText == text or child.text == text then return child end
      local hit = walk(child)
      if hit then return hit end
    end
  end
  return walk(ctx.scroll)
end

local function shownIds(ctx)
  local out = {}
  for i, row in ipairs(ctx.rmChipRows) do out[i] = row.rmSpell end
  return table.concat(out, ",")
end

test("settings: test_spell_list_editor — the Spell chips tab lists the class's seeds, and a drag stores the class's own list through the writer", function()
  -- red under: a Spell chips tab with no list, a drag that writes around NS.CM.SetField, or a list
  -- stored for every class rather than the logged-in one (the owner's ruling, 2026-12-13).
  E.with(function()
    M.__context.classToken = "MAGE"
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local seeds = NS.SpellSeeds[NS.Compat.ClientKey()].MAGE.chips
    local ctx = spellsTab()
    assertTrue(ctx.rmChipList ~= nil, "a LibKa0s-Widgets ReorderList is live for the tab")
    assertEqual(shownIds(ctx), table.concat(seeds, ","), "the mage's seeds, while nothing is stored")
    assertEqual(ctx.rmChipList.boundary, #seeds, "every spell drags")
    local labels = E.labels(ctx)
    assertTrue(labels["Spell list"], "the list is headed")
    assertTrue(widgetNamed(ctx, "Add a spell") ~= nil, "the add box is drawn")
    assertNil(widgetNamed(ctx, "Use class defaults"), "no Use class defaults while the seeds show")
    local writes = 0
    local saved = CM.SetField
    CM.SetField = function(cid, field, v)
      if field == "elements.spells.list.MAGE" then writes = writes + 1 end
      return saved(cid, field, v)
    end
    local ok, err = pcall(function() ctx.rmChipList.onMove(1, 2) end)
    CM.SetField = saved
    if not ok then error(err, 0) end
    assertEqual(writes, 1, "the drop is one write, through NS.CM.SetField")
    local want = { seeds[2], seeds[1] }
    for i = 3, #seeds do want[i] = seeds[i] end
    assertEqual(table.concat(CM.Get(id).elements.spells.list.MAGE, ","), table.concat(want, ","),
      "the seeds were copied, then the dragged spell landed where it was dropped")
    assertNil(CM.Get(id).elements.spells.list.PRIEST, "no other class gained a list")
    assertEqual(table.concat(CM.SpellChips(CM.Get(id)), ","), table.concat(want, ","), "and the chips follow")
  end)
end)

test("settings: test_spell_list_pool — the spell list is LibKa0s-Widgets' ReorderPool, bound again on a repaint, never rebuilt (LibKa0s#161)", function()
  -- red under: the old ReorderList (a new controller and new rows on every render), or a repaint
  -- that makes a row for a list no longer than the last.
  E.with(function()
    M.__context.classToken = "MAGE"
    NS.SelectContainer(CM.Create("target"))
    local ctx = spellsTab()
    local list = ctx.rmChipList
    assertTrue(list ~= nil and type(list.Stats) == "function", "the list is a ReorderPool")
    local built = list:Stats().built
    ctx = spellsTab()
    assertTrue(ctx.rmChipList == list, "the same list is drawn again")
    assertEqual(list:Stats().built, built, "and no row was made for it")
    assertFalse(list:IsDragging(), "no drag in flight after a repaint")
    assertEqual(#ctx.rmChipRows, list:Stats().count, "one row per spell")
  end)
end)

test("settings: test_spell_list_remove_add_defaults — remove, add by ID, and Use class defaults return to the seeds", function()
  E.with(function()
    M.__context.classToken = "MAGE"
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local seeds = NS.SpellSeeds[NS.Compat.ClientKey()].MAGE.chips
    local ctx = spellsTab()
    ctx.rmChipRows[1].rmRemove:__fire("OnClick")
    local rest = {}
    for i = 2, #seeds do rest[#rest + 1] = seeds[i] end
    assertEqual(table.concat(CM.Get(id).elements.spells.list.MAGE, ","), table.concat(rest, ","),
      "the first seed is gone and the rest are stored")
    local realInfo = M.C_Spell.GetSpellInfo
    M.C_Spell.GetSpellInfo = function(key)
      if key == 30451 or (type(key) == "string" and key:lower() == "arcane blast") then
        return { name = "Arcane Blast", iconID = 135735, castTime = 0, minRange = 0, maxRange = 40, spellID = 30451 }
      end
      return realInfo(key)
    end
    local ok, err = pcall(function()
      ctx = spellsTab()
      assertTrue(widgetNamed(ctx, "Use class defaults") ~= nil, "Use class defaults shows once a list is stored")
      widgetNamed(ctx, "Add a spell"):__fire("OnEnterPressed", "30451")
      local list = CM.Get(id).elements.spells.list.MAGE
      assertEqual(list[#list], 30451, "an ID typed in the box is added at the end")
      ctx = spellsTab()
      local last = ctx.rmChipRows[#ctx.rmChipRows]
      assertEqual(last.rmSpell, 30451, "and drawn last")
      assertEqual(last.rmText, "Arcane Blast", "by name")
      local n = #CM.Get(id).elements.spells.list.MAGE
      E.capture(function() widgetNamed(ctx, "Add a spell"):__fire("OnEnterPressed", "30451") end)
      assertEqual(#CM.Get(id).elements.spells.list.MAGE, n, "a spell already listed is not added twice")
    end)
    M.C_Spell.GetSpellInfo = realInfo
    if not ok then error(err, 0) end
    widgetNamed(ctx, "Use class defaults"):__fire("OnClick")
    assertNil(CM.Get(id).elements.spells.list.MAGE, "Use class defaults forgets the mage's list")
    assertEqual(table.concat(CM.SpellChips(CM.Get(id)), ","), table.concat(seeds, ","), "and the seeds show again")
  end)
end)

test("settings: test_spell_chips_tab_names_the_sweep — the Spell chips tab draws a note naming /rm sim, above the Spell list", function()
  -- red under: a Spell chips tab whose notes name the class list and never the sweep, the one source
  -- of a chip drawn out of range or lit then dimmed (preview-mode, *Kept current at every release*,
  -- Coverage; test-sim re-look 2026-12-14, TS-4).
  E.with(function()
    M.__context.classToken = "MAGE"
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local ctx = spellsTab()
    local note
    for text in pairs(E.labels(ctx)) do
      if type(text) == "string" and text:find("/rm sim", 1, true) then note = text end
    end
    assertTrue(note ~= nil, "a drawn label names /rm sim")
    assertTrue(note:find("Test mode", 1, true) ~= nil, "beside what Test mode shows: " .. tostring(note))
    -- Drawn whether or not the class is known: the note is the tab's, not the list's.
    M.__context.classToken = nil
    local ok, labels = pcall(function() return E.labels(spellsTab()) end)
    M.__context.classToken = "MAGE"
    if not ok then error(labels, 0) end
    local found = false
    for text in pairs(labels) do
      if type(text) == "string" and text:find("/rm sim", 1, true) then found = true end
    end
    assertTrue(found, "and with no class known yet")
  end)
end)

test("settings: test_spell_list_unknown_row — a stored spell this client cannot name is listed as unknown, with its ID", function()
  E.with(function()
    M.__context.classToken = "MAGE"
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.spells.list.MAGE", { 999999 })
    -- The row icon's coords, as the seam set them (the settings mock's regions record nothing).
    local real, coords = NS.SetIcon, nil
    NS.SetIcon = function(tex, icon, z)
      rawset(tex, "SetTexCoord", function(_, l, r, t, b) coords = { l, r, t, b } end)
      local ok, out = pcall(real, tex, icon, z)
      rawset(tex, "SetTexCoord", nil)
      if not ok then error(out, 0) end
      return out
    end
    local drew, ctx = pcall(spellsTab)
    NS.SetIcon = real
    if not drew then error(ctx, 0) end
    local row = ctx.rmChipRows[1]
    assertEqual(row.rmSpell, 999999)
    assertEqual(row.rmText, "Unknown spell", "named as unknown")
    assertEqual(row.rmArt, "Interface\\Icons\\INV_Misc_QuestionMark", "drawn with the question mark")
    -- IR-R-RangeMaster: the row's spell icon takes the library's crop, 0.08 a side, not the old
    -- private 0.07. red under: a row icon cropped by a hand-written number.
    assertTrue(coords ~= nil, "the row icon went through NS.SetIcon")
    assertEqual(coords[1], 0.08, "the row icon is cropped 0.08 on the left")
    assertEqual(coords[3], 0.08, "and on the top")
  end)
end)

test("settings: test_spell_list_paths_get_set — /rm get|set container.elements.spells.list reads the chips and stores the class's list", function()
  E.with(function()
    M.__context.classToken = "MAGE"
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local seeds = table.concat(NS.SpellSeeds[NS.Compat.ClientKey()].MAGE.chips, ",")
    assertTrue(E.said(slash("get container.elements.spells.list"), seeds), "the get reads what the chips show")
    slash("set container.elements.spells.list 116, 118")
    assertEqual(table.concat(CM.Get(id).elements.spells.list.MAGE, ","), "116,118", "IDs store the mage's list")
    local out = slash("set container.elements.spells.list 116,frost")
    assertEqual(table.concat(CM.Get(id).elements.spells.list.MAGE, ","), "116,118", "a word that is no ID is refused")
    assertTrue(#out > 0, "and the refusal is said")
    slash("set container.elements.spells.list 116,116")
    assertEqual(table.concat(CM.Get(id).elements.spells.list.MAGE, ","), "116,118", "a spell twice is refused")
    slash("set container.elements.spells.list default")
    assertNil(CM.Get(id).elements.spells.list.MAGE, "default returns the mage to the seeds")
  end)
end)
