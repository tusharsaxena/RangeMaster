-- tests/test_settings_containers.lua — the Containers page (settings/Containers*.lua) and the
-- selection-relative paths under it (settings/Schema.lua): surface parity for every row, the
-- `container.<field>` paths on the CLI, the rail, the acts and the combat refusal. The v0.1.0 plan,
-- Task 8; design spec section 5.6.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local E = dofile("tests/settings_env.lua")
local CM = NS.CM

local CONTAINER_PAGES = {
  containers = "General", containers_display = "Display",
}

local function slash(line) return E.capture(function() NS.Slash:OnSlash(line) end) end

--- The rows of the new pages, in schema order.
local function rowsOf(pages)
  local out = {}
  for _, row in ipairs(NS.Schema) do
    if pages[row.page] then out[#out + 1] = row end
  end
  return out
end

--- What `/rm set` is handed to store `row`'s current value again (a round trip), or a value for an
--- empty free-text row, which the parser refuses empty.
local function cliValue(row, v)
  if row.type == "color" then return ("%s %s %s %s"):format(v.r, v.g, v.b, v.a or 1) end
  if row.type == "bool" then return v and "true" or "false" end
  if row.type == "string" and v == "" then return "Probe" end
  return tostring(v)
end

--- Spy on the two registries' writers; `counts` gains one per call that reached each.
local function spyWriters(body)
  local counts = { container = 0, bandSet = 0 }
  local B = NS.BandSets
  local saved = { CM.SetField, CM.Rename, B.SetField, B.Rename }
  local function wrap(kind, fn)
    return function(...) counts[kind] = counts[kind] + 1; return fn(...) end
  end
  CM.SetField, CM.Rename = wrap("container", saved[1]), wrap("container", saved[2])
  B.SetField, B.Rename = wrap("bandSet", saved[3]), wrap("bandSet", saved[4])
  local ok, err = pcall(body, counts)
  CM.SetField, CM.Rename, B.SetField, B.Rename = saved[1], saved[2], saved[3], saved[4]
  if not ok then error(err, 0) end
end

test("settings: surface parity — every Containers and Band sets row answers /rm get and /rm set, through its registry's writer", function()
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local pages = { bandsets = true }
    for k in pairs(CONTAINER_PAGES) do pages[k] = true end
    local rows = rowsOf(pages)
    assertTrue(#rows > 60, "the pages register their rows (" .. #rows .. ")")
    spyWriters(function(counts)
      for _, row in ipairs(rows) do
        local kind = row.path:match("^(%a+)%.")
        assertTrue(kind == "container" or kind == "bandSet", row.path .. " is selection-relative")
        assertEqual(type(row.get), "function", row.path .. " reads through its own get")
        assertEqual(type(row.set), "function", row.path .. " writes through its own set, never a raw path store")
        local got = slash("get " .. row.path)
        assertTrue(E.said(got, row.path), "/rm get " .. row.path .. " answers: " .. table.concat(got, " | "))
        local before = counts[kind]
        local out = slash("set " .. row.path .. " " .. cliValue(row, NS.GetSetting(row.path)))
        assertEqual(counts[kind], before + 1,
          "/rm set " .. row.path .. " reached the " .. kind .. " writer once: " .. table.concat(out, " | "))
      end
    end)
  end)
end)

--- The labels each page key and tab draws, over every placement, so a row a selector hides under
--- one placement is seen under another.
local function drawnLabels(ctx)
  local seen = {}
  local variants = {
    { unit = "target", mode = "screen" }, { unit = "target", mode = "frame", provider = "custom" },
    { unit = "target", mode = "cursor" }, { unit = "target", mode = "nameplate", sizing = "fixed" },
    { unit = "nameplates", mode = "nameplate" },
  }
  for _, v in ipairs(variants) do
    local id = CM.Create(v.unit)
    CM.SetField(id, "anchor.mode", v.mode)
    if v.provider then CM.SetField(id, "anchor.frame.provider", v.provider) end
    if v.sizing then CM.SetField(id, "layout.sizing", v.sizing) end
    NS.SelectContainer(id)
    for key in pairs(CONTAINER_PAGES) do
      for _, row in ipairs(NS.SchemaForPage(key)) do
        ctx.activeSection, ctx.sectionTabs = key, { [key] = row.group }
        NS.__renderContainersPage(ctx)
        local where = key .. "/" .. row.group
        seen[where] = seen[where] or {}
        for label in pairs(E.labels(ctx)) do seen[where][label] = true end
      end
    end
  end
  return seen
end

test("settings: surface parity — every Containers row is drawn on its rail entry's tab", function()
  E.with(function()
    local ctx = E.page("containers", "Containers")
    assertTrue(ctx ~= nil, "the Containers page rendered")
    local seen = drawnLabels(ctx)
    for key in pairs(CONTAINER_PAGES) do
      for _, row in ipairs(NS.SchemaForPage(key)) do
        local where = key .. "/" .. row.group
        assertTrue(seen[where] and seen[where][row.label],
          row.path .. " (" .. row.label .. ") is drawn on " .. where)
      end
    end
  end)
end)

test("settings: test_container_paths_get_set — /rm set container.unit focus changes the selected container", function()
  E.with(function()
    local a, b = CM.Create("target"), CM.Create("pet")
    NS.SelectContainer(b)
    slash("set container.unit focus")
    assertEqual(CM.Get(b).unit, "focus", "the selected container moved to focus")
    assertEqual(CM.Get(a).unit, "target", "the other one did not")
    assertTrue(E.said(slash("get container.unit"), "focus"), "/rm get reads the selected container")
    NS.SelectContainer(a)
    assertTrue(E.said(slash("get container.unit"), "target"), "and follows the selection")
    slash("set container.elements.number.size 20")
    assertEqual(CM.Get(a).elements.number.size, 20, "a nested field lands on the selected container")
    assertEqual(CM.Get(b).elements.number.size, NS.CONTAINER_TEMPLATE.elements.number.size)
    local out = slash("set container.unit bogus")
    assertEqual(CM.Get(a).unit, "target", "a value outside the list is refused")
    assertTrue(#out > 0, "and the refusal is said")
  end)
end)

test("settings: a band-set reference reads 0 for none, and 0 writes nil back", function()
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    assertEqual(NS.GetSetting("container.bandSetFriendly"), 0, "no friendly set reads as 0")
    local healer = NS.BandSets.Create(nil, "healer")
    assertTrue(NS.SetByPath("container.bandSetFriendly", healer))
    assertEqual(CM.Get(id).bandSetFriendly, healer)
    assertTrue(NS.SetByPath("container.bandSetFriendly", 0))
    assertNil(CM.Get(id).bandSetFriendly, "0 stores nil: the container's own set for every reaction")
    assertTrue(NS.SetByPath("container.bandSet", 0))
    assertEqual(CM.Get(id).bandSet, NS.BandSets.DefaultId(), "0 is the default band set")
  end)
end)

test("settings: with no container, a container. write is refused with how to make one", function()
  E.with(function()
    local ok, err, why = NS.SetByPath("container.unit", "focus")
    assertFalse(ok)
    assertTrue(tostring(why or err):find("/rm new", 1, true) ~= nil, "the refusal names /rm new")
    assertNil(NS.GetSetting("container.unit"), "and nothing reads")
  end)
end)

test("settings: no selection reads the first container, and the selection never outlives its container", function()
  E.with(function()
    local a, b = CM.Create("target"), CM.Create("focus")
    local _, id = NS.SelectedContainer()
    assertEqual(id, a, "nothing selected reads the first")
    assertFalse(NS.SelectContainer(999), "an id that names nothing is refused")
    assertTrue(NS.SelectContainer(b))
    CM.Delete(b)
    _, id = NS.SelectedContainer()
    assertEqual(id, a, "a selection whose container went reads the first")
  end)
end)

test("settings: deleting the selected container selects its neighbor, not the first", function()
  E.with(function()
    local a, b, c = CM.Create("target"), CM.Create("focus"), CM.Create("pet")
    NS.SelectContainer(b)
    assertEqual(NS.DeleteContainer(b), "Focus")
    local _, id = NS.SelectedContainer()
    assertEqual(id, c, "the next one takes the selection")
    NS.DeleteContainer(c)
    _, id = NS.SelectedContainer()
    assertEqual(id, a, "the last one's delete selects the one before it")
    NS.SelectContainer(a)
    local other = CM.Create("pet")
    NS.DeleteContainer(other)
    _, id = NS.SelectedContainer()
    assertEqual(id, a, "deleting another container keeps the selection")
  end)
end)

test("settings: test_sounds_section_hidden_for_nameplates — the General tab draws no Sounds subsection for a nameplates container", function()
  -- red under: Sounds rows with no shownWhen (a plate container offered sounds its instances never
  -- play), or the Sounds note still drawn after the rows it explains are hidden.
  local L = NS.L
  E.with(function()
    local ctx = E.page("containers", "Containers")
    local target, plates = CM.Create("target"), CM.Create("nameplates")
    NS.SelectContainer(target)
    ctx.activeSection, ctx.sectionTabs = "containers", { containers = L["General"] }
    NS.__renderContainersPage(ctx)
    assertEqual(table.concat(E.railLabels(ctx), ","), "General,Display", "the rail is two entries")
    local labels = E.labels(ctx)
    assertTrue(labels[L["Visibility"]] and labels[L["Show"]], "a target container draws Visibility")
    assertTrue(labels[L["Sounds"]] and labels[L["Play band sounds"]] and labels[L["Sound channel"]],
      "and Sounds")
    assertTrue(labels[L["Each band's own sound is chosen on Band sets > Bands."]], "with its note")
    NS.SelectContainer(plates)
    NS.__renderContainersPage(ctx)
    assertEqual(table.concat(E.railLabels(ctx), ","), "General,Display", "the same rail for a nameplates container")
    labels = E.labels(ctx)
    assertTrue(labels[L["Visibility"]] and labels[L["Show"]], "it still draws Visibility")
    assertNil(labels[L["Sounds"]], "but no Sounds heading")
    assertNil(labels[L["Play band sounds"]], "no Sounds rows")
    assertNil(labels[L["Each band's own sound is chosen on Band sets > Bands."]], "and no note")
  end)
end)

test("settings: test_general_tab_order — Enable leads alone, then Name and what it tracks, Visibility, Sounds", function()
  -- red under: Name beside Enable above the first heading (options-ui-§7: one unheaded master
  -- switch), or Visibility and Sounds back on rail entries of their own (options-ui-§21).
  local L = NS.L
  local got, subs = {}, {}
  for _, row in ipairs(NS.SchemaForPage("containers")) do
    if row.group == L["General"] then
      got[#got + 1] = row.path:match("^container%.(.+)$")
      if row.subgroup and subs[#subs] ~= row.subgroup then subs[#subs + 1] = row.subgroup end
    end
  end
  assertEqual(table.concat(got, ","), "enabled,name,unit,bandSet,bandSetFriendly,visibility.combat,"
    .. "visibility.reaction,visibility.hideNoUnit,visibility.oocAlpha,sounds.enabled,sounds.channel",
    "the General tab's rows, in strip order")
  assertEqual(table.concat(subs, ","), table.concat({ L["Name and what it tracks"], L["Visibility"],
    L["Sounds"] }, ","), "three headings, each once")
  local enabled = NS.FindSchemaRow("container.enabled")
  assertNil(enabled.subgroup, "Enable this container is unheaded")
  assertTrue(enabled.solo, "and alone on its line")
end)

test("settings: the Containers page draws the banner with New container, and New selects what it made", function()
  E.with(function()
    local ctx = E.page("containers", "Containers")
    NS.__renderContainersPage(ctx)
    local labels = E.labels(ctx)
    assertTrue(labels["No containers yet. Click New container, or type /rm new."],
      "with no container each tab says how to make one")
    local id = NS.NewContainer("focus")
    local _, selected = NS.SelectedContainer()
    assertEqual(selected, id, "a new container is selected")
    assertEqual(ctx.activeSection, "containers", "and the page lands on its General entry")
    NS.__renderContainersPage(ctx)
    labels = E.labels(ctx)
    assertTrue(labels["Duplicate container"] and labels["Delete container\226\128\166"],
      "the General tab carries the acts on the selected container")
    -- Red under the General tab still drawing the band Preview section (plan M8).
    assertNil(labels["Preview"], "and no band preview")
  end)
end)

test("settings: Delete container… confirms first, and the confirm deletes the one it named", function()
  E.with(function()
    local shown = E.spyPopups()
    local a, b = CM.Create("target"), CM.Create("focus")
    NS.SelectContainer(b)
    local ctx = E.page("containers", "Containers")
    NS.__renderContainersPage(ctx)
    local button
    local function find(w)
      for _, child in ipairs(w.children or {}) do
        if child.text == "Delete container\226\128\166" then button = child end
        find(child)
      end
    end
    find(ctx.scroll)
    assertTrue(button ~= nil, "the button is drawn")
    button:__fire("OnClick")
    assertEqual(#shown, 1, "a confirm, not a delete")
    assertTrue(CM.Get(b) ~= nil, "nothing is deleted before the answer")
    shown[1].data = b
    NS.SelectContainer(a)
    E.accept(shown[1])
    assertNil(CM.Get(b), "the answer deletes the container the confirm named")
    assertTrue(CM.Get(a) ~= nil)
  end)
end)

test("settings: the Containers Defaults button restores the entry on screen, for the selected container only", function()
  E.with(function()
    local ctx = E.page("containers", "Containers")
    local a, b = CM.Create("target"), CM.Create("focus")
    CM.SetField(a, "layout.spacing", 30)
    CM.SetField(b, "layout.spacing", 30)
    CM.SetField(a, "visibility.combat", "in")
    CM.SetField(a, "label.gap", 33)
    NS.SelectContainer(a)
    ctx.activeSection = "containers_display"
    ctx.panel.defaultsOnClick()
    assertEqual(CM.Get(a).layout.spacing, NS.CONTAINER_TEMPLATE.layout.spacing, "the Display entry reset")
    assertEqual(CM.Get(a).label.gap, NS.CONTAINER_TEMPLATE.label.gap,
      "the caption, on the Text tab's Caption block since RNG-11, reset with the entry")
    assertEqual(CM.Get(a).visibility.combat, "in", "another entry is not reached")
    assertEqual(CM.Get(b).layout.spacing, 30, "nor another container")
    assertEqual(CM.Get(a).name, "Target", "a container keeps its name")
    -- The General entry's Defaults reaches its Visibility rows, folded onto it (2026-12-09 rework).
    CM.SetField(b, "visibility.combat", "in")
    ctx.activeSection = "containers"
    ctx.panel.defaultsOnClick()
    assertEqual(CM.Get(a).visibility.combat, NS.CONTAINER_TEMPLATE.visibility.combat,
      "the General entry resets the Visibility subsection")
    assertEqual(CM.Get(b).visibility.combat, "in", "on the selected container only")
  end)
end)

test("settings: test_open_in_combat_refused — opening a page in combat is refused with the gray line, and a shown page is covered", function()
  E.with(function()
    M.InCombatLockdown = function() return true end
    local answer
    local out = E.capture(function() answer = NS.OpenOptionsPanel("containers") end)
    assertEqual(answer, false, "the open is refused")
    assertTrue(E.said(out, "cannot open settings during combat"), "with the canonical line")
    local lib = M.LibStub("LibKa0s-Options-1.0")
    for _, name in ipairs({ "Containers", "Band sets" }) do
      local panel = M.__subcategories[name]
      panel:Show()
      E.capture(function() panel:__fire("OnShow") end)
      local page
      for c in pairs(lib.__shownPages) do if c.panel == panel then page = c end end
      assertTrue(page ~= nil and page.__combatCover ~= nil and page.__combatCover:IsShown(),
        name .. " is covered in combat")
      panel:Hide()
      panel:__fire("OnHide")
    end
  end)
end)

test("settings: every rail entry is one page key, and every Containers row names a template field", function()
  for key in pairs(CONTAINER_PAGES) do
    assertTrue(#NS.SchemaForPage(key) > 0, key .. " has rows")
  end
  local errors, _, missing = NS.ValidateSchema()
  assertEqual(errors, 0)
  assertEqual(missing, 0, "every container. and bandSet. path resolves against its template")
end)

test("settings: test_element_order_paths_get_set — /rm get|set container.elements.order reads and moves the selected container's elements", function()
  E.with(function()
    local a, b = CM.Create("target"), CM.Create("pet")
    NS.SelectContainer(a)
    local function order(id) return table.concat(CM.Get(id).elements.order, ",") end
    assertTrue(E.said(slash("get container.elements.order"), "indicator,number,text,spells"),
      "the order reads as the element names, comma-separated")
    slash("set container.elements.order spells,text,number,indicator")
    assertEqual(order(a), "spells,text,number,indicator", "a full list is the new order")
    assertEqual(order(b), "indicator,number,text,spells", "on the selected container only")
    slash("set container.elements.order number")
    assertEqual(order(a), "number,spells,text,indicator", "a shorter list moves those to the front, the rest kept in order")
    local out = slash("set container.elements.order number,bogus")
    assertEqual(order(a), "number,spells,text,indicator", "a name that is no element is refused")
    assertTrue(#out > 0, "and the refusal is said")
    slash("set container.elements.order text,text")
    assertEqual(order(a), "number,spells,text,indicator", "an element named twice is refused")
  end)
end)

--- The Display entry's Layout tab, drawn for the selected container: its ctx.
local function layoutTab()
  local ctx = E.page("containers", "Containers")
  ctx.activeSection, ctx.sectionTabs = "containers_display", { containers_display = "Layout" }
  NS.__renderContainersPage(ctx)
  return ctx
end

test("settings: the Display entry's Layout tab draws the element order as a drag list, and a drop writes through the writer", function()
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.indicator.enabled", true)
    local ctx = layoutTab()
    local list = ctx.rmOrderList
    assertTrue(list ~= nil, "a LibKa0s-Widgets ReorderList is live for the tab")
    assertEqual(#list.rows, 4, "one row per element, every element (an element turned off is still listed)")
    -- Indicator and number on, text and spells off: the ones on first, and only they drag.
    local order = {}
    for i, row in ipairs(ctx.rmOrderRows) do order[i] = row.rmName end
    assertEqual(table.concat(order, ","), "indicator,number,text,spells", "the elements turned on first")
    assertEqual(list.boundary, 2, "a drag stays among the two turned on")
    local labels = E.labels(ctx)
    assertTrue(labels["Element order"], "the list is headed")
    local writes = 0
    local saved = CM.SetField
    CM.SetField = function(cid, field, v)
      if field == "elements.order" then writes = writes + 1 end
      return saved(cid, field, v)
    end
    local ok, err = pcall(function() list.onMove(1, 2) end)
    CM.SetField = saved
    if not ok then error(err, 0) end
    assertEqual(writes, 1, "the drop is one write, through NS.CM.SetField")
    assertEqual(table.concat(CM.Get(id).elements.order, ","), "number,indicator,text,spells",
      "the dragged element lands where it was dropped")
  end)
end)

test("settings: test_element_tick — the tick turns an element on at the end of the drawn ones, the cross off at the head of the rest", function()
  -- red under: an element list with no on/off control, or a toggle that leaves an element turned
  -- on below the ones turned off (drawn in a place the list does not show).
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.order", { "text", "indicator", "spells", "number" })
    CM.SetField(id, "elements.indicator.enabled", true)
    local ctx = layoutTab()
    local function rowOf(name)
      for _, row in ipairs(ctx.rmOrderRows) do if row.rmName == name then return row end end
    end
    local shown = {}
    for i, row in ipairs(ctx.rmOrderRows) do shown[i] = row.rmName end
    assertEqual(table.concat(shown, ","), "indicator,number,text,spells", "on first, each group in its stored order")
    rowOf("spells").rmGlyph:__fire("OnClick")
    assertTrue(CM.Get(id).elements.spells.enabled, "the tick turned spell chips on")
    assertEqual(table.concat(CM.Get(id).elements.order, ","), "indicator,number,spells,text",
      "at the end of the drawn ones")
    rowOf("indicator").rmGlyph:__fire("OnClick")
    assertFalse(CM.Get(id).elements.indicator.enabled, "the cross turned the indicator off")
    assertEqual(table.concat(CM.Get(id).elements.order, ","), "number,spells,indicator,text",
      "at the head of the ones turned off")
  end)
end)

test("settings: the element order list leaves its slot before the next render clears it, and is bound again, not rebuilt (options-ui-§18, LibKa0s#161)", function()
  -- red under: a list whose frame rides its AceGUI slot back into the pool on the clear, or one
  -- rebuilt (a new ReorderList and new rows) on every render rather than the pool bound again.
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = layoutTab()
    local first = ctx.rmOrderList
    assertTrue(type(first.Stats) == "function", "the list is LibKa0s-Widgets' ReorderPool")
    local built = first:Stats().built
    -- Where the list's frame is put, in order (the settings mock's frames keep no parent).
    local parents, cleared = {}, false
    rawset(first.frame, "SetParent", function(_, p) parents[#parents + 1] = { p = p, cleared = cleared } end)
    local savedClear = NS.Helpers.ClearScroll
    NS.Helpers.ClearScroll = function(...)
      cleared = true
      assertTrue(parents[1] ~= nil, "the list's frame left its slot before the scroll is cleared")
      assertFalse(first:IsDragging(), "and no drag is in flight")
      return savedClear(...)
    end
    local ok, err = pcall(NS.__renderContainersPage, ctx)
    NS.Helpers.ClearScroll = savedClear
    rawset(first.frame, "SetParent", nil)
    assertTrue(#parents == 2 and parents[2].cleared and parents[2].p ~= parents[1].p,
      "parked before the clear, then put on the new slot")
    if not ok then error(err, 0) end
    assertTrue(cleared, "the render cleared the scroll")
    assertTrue(ctx.rmOrderList == first, "the same list is drawn again")
    assertEqual(first:Stats().built, built, "and no row was made for it")
    assertEqual(#ctx.rmOrderRows, 4, "every element still listed")
    ctx.activeSection, ctx.sectionTabs = "containers", {}
    NS.__renderContainersPage(ctx)
    assertTrue(ctx.rmOrderList == nil, "another tab leaves no live controller")
  end)
end)

test("settings: test_position_rows — each attach mode reads as AuraMaster's: its anchor point, this container's, then X and Y", function()
  -- red under: the old single-word "Anchor point" / "Relative point" rows, this container's point first.
  local L = NS.L
  local byPath = {}
  for _, row in ipairs(NS.Schema) do byPath[row.path] = row end
  local function pair(first, second, firstLabel)
    local a, b = byPath[first], byPath[second]
    assertTrue(a ~= nil and b ~= nil, first .. " and " .. second .. " are rows")
    assertEqual(a.label, firstLabel, first)
    assertTrue(a.startsLine == true and not b.startsLine, first .. " opens the line, " .. second .. " beside it")
    assertTrue(a.order < b.order, first .. " first")
    assertEqual(a.subgroup, b.subgroup, "one subsection")
  end
  local THIS = L["This container anchor point"]
  pair("container.anchor.frame.relPoint", "container.anchor.frame.point", L["Unit frame anchor point"])
  assertEqual(byPath["container.anchor.frame.point"].label, THIS)
  pair("container.anchor.frame.x", "container.anchor.frame.y", L["X offset"])
  pair("container.nameplate.relPoint", "container.nameplate.point", L["Nameplate anchor point"])
  assertEqual(byPath["container.nameplate.point"].label, THIS)
  pair("container.nameplate.x", "container.nameplate.y", L["X offset"])
  pair("container.anchor.relPoint", "container.anchor.point", L["Screen anchor point"])
  pair("container.anchor.x", "container.anchor.y", L["X position"])
  pair("container.anchor.cursor.x", "container.anchor.cursor.y", L["X offset"])
  assertEqual(byPath["container.anchor.cursor.point"].label, THIS)
  local strata = byPath["container.anchor.strata"]
  assertNil(strata.shownWhen, "Frame strata applies in every mode, so every mode draws it")
  assertEqual(strata.subgroup, byPath["container.anchor.mode"].subgroup, "under Attach to")
end)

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
    assertEqual(row.tooltip, tip, path .. "'s tooltip")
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

test("settings: test_element_order_dot — the element order list calls the indicator Dot", function()
  -- red under: the list naming it Indicator, after its rail entry is gone.
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = layoutTab()
    local label
    for i, row in ipairs(ctx.rmOrderRows) do
      if row.rmName == "indicator" then label = ctx.rmOrderList.rows[i].ghostText end
    end
    assertEqual(label, NS.L["Dot"])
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

test("settings: test_plate_part_and_level_rows — Attach to part opens On the nameplate wherever it shows; Frame level sits under Attach to in every mode", function()
  local L = NS.L
  local byPath = {}
  for _, row in ipairs(NS.Schema) do byPath[row.path] = row end
  local part, point = byPath["container.nameplate.attachTo"], byPath["container.nameplate.relPoint"]
  assertTrue(part ~= nil, "container.nameplate.attachTo is a row")
  assertEqual(part.label, L["Attach to part"])
  assertEqual(part.subgroup, point.subgroup, "in On the nameplate")
  assertTrue(part.order < point.order, "before the anchor points it measures from")
  assertTrue(part.shownWhen == point.shownWhen, "shown exactly where the nameplate rows are (ON_PLATE)")
  assertEqual(part.values.plate, L["Nameplate"])
  assertEqual(part.values.castbar, L["Cast bar"])
  assertEqual(part.values.castbarWhenCasting, L["Cast bar while casting, else nameplate"])
  assertEqual(table.concat(part.sorting, ","), "plate,castbar,castbarWhenCasting")
  local level, strata = byPath["container.anchor.level"], byPath["container.anchor.strata"]
  assertTrue(level ~= nil, "container.anchor.level is a row")
  assertEqual(level.label, L["Frame level"])
  assertNil(level.shownWhen, "every mode draws it")
  assertEqual(level.subgroup, strata.subgroup, "under Attach to, beside Frame strata")
  assertTrue(level.order > strata.order)
  assertEqual(level.min, 0); assertEqual(level.max, NS.Constants.LAYERS.LEVEL.SLOTS); assertEqual(level.step, 1)
end)

-- ── RV124A-RM: the Frame name row and the element tick's tooltip ────────────────────────────────

--- Whether the Position tab draws "Frame name" for a target container attached by `mode`, its
--- unit frames from `provider`.
local function drawsFrameName(mode, provider)
  local id = CM.Create("target")
  CM.SetField(id, "anchor.mode", mode)
  CM.SetField(id, "anchor.frame.provider", provider)
  NS.SelectContainer(id)
  local ctx = E.page("containers", "Containers")
  ctx.activeSection, ctx.sectionTabs = "containers", { containers = NS.L["Position"] }
  NS.__renderContainersPage(ctx)
  return E.labels(ctx)[NS.L["Frame name"]] == true
end

test("settings: test_frame_name_row — Frame name is drawn only on the unit frame, with a custom frame chosen", function()
  -- red under: the Frame name row gated on the provider alone (LibKa0s OptionsSwitch 2's `all`
  -- form unused), so a screen, cursor or nameplate container with a custom provider stored drew
  -- a lone Frame name box under On the unit frame.
  E.with(function()
    assertTrue(drawsFrameName("frame", "custom"), "on the unit frame, custom: drawn")
    assertFalse(drawsFrameName("frame", "blizzard"), "on the unit frame, Blizzard: not drawn")
    assertFalse(drawsFrameName("screen", "custom"), "on screen, custom stored: not drawn")
    assertFalse(drawsFrameName("cursor", "custom"), "at the cursor, custom stored: not drawn")
    assertFalse(drawsFrameName("nameplate", "custom"), "on the nameplate, custom stored: not drawn")
  end)
  local row
  for _, r in ipairs(NS.Schema) do if r.path == "container.anchor.frame.name" then row = r end end
  assertTrue(row ~= nil and type(row.shownWhen) == "table" and type(row.shownWhen.all) == "table",
    "the row is gated by an `all` clause")
end)

--- Run `body(log)` with the kit's GameTooltip recording what it is told, in order.
local function withTipLog(body)
  local tip, log = T.mocks.GameTooltip, {}
  local names = { "SetOwner", "GetOwner", "AddLine", "Show", "Hide", "ClearAllPoints", "SetPoint" }
  local saved = {}
  for _, k in ipairs(names) do saved[k] = rawget(tip, k) end
  local owner
  rawset(tip, "SetOwner", function(_, o, anchor) owner = o; log[#log + 1] = { op = "SetOwner", owner = o, anchor = anchor } end)
  rawset(tip, "GetOwner", function() return owner end)
  rawset(tip, "AddLine", function(_, text, r, g, b, wrap)
    log[#log + 1] = { op = "AddLine", text = text, r = r, g = g, b = b, wrap = wrap }
  end)
  rawset(tip, "Show", function() log[#log + 1] = { op = "Show" } end)
  rawset(tip, "Hide", function() owner = nil; log[#log + 1] = { op = "Hide" } end)
  rawset(tip, "ClearAllPoints", function() log[#log + 1] = { op = "ClearAllPoints" } end)
  rawset(tip, "SetPoint", function(_, p, rel, relP, x, y)
    log[#log + 1] = { op = "SetPoint", point = p, rel = rel, relPoint = relP, x = x, y = y }
  end)
  local ok, err = pcall(body, log, function(o) owner = o end)
  for _, k in ipairs(names) do rawset(tip, k, saved[k]) end
  if not ok then error(err, 0) end
end

local function opsOf(log, op)
  local out = {}
  for _, e in ipairs(log) do if e.op == op then out[#out + 1] = e end end
  return out
end

test("settings: test_element_tick_tip — the tick's tooltip is owned by the tick, one line in gtip.value, placed", function()
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    CM.SetField(id, "elements.indicator.enabled", true)
    local ctx = layoutTab()
    local rows = {}
    for _, row in ipairs(ctx.rmOrderRows) do rows[row.rmName] = row end
    withTipLog(function(log)
      local glyph = rows.indicator.rmGlyph
      glyph:__fire("OnEnter")
      local owners = opsOf(log, "SetOwner")
      assertEqual(#owners, 1, "owned once")
      assertTrue(owners[1].owner == glyph, "by the tick")
      local lines = opsOf(log, "AddLine")
      assertEqual(#lines, 1, "one line")
      assertEqual(lines[1].text, NS.L["Click to turn this element off"], "what a click on a drawn element does")
      local r, g, b = NS.Skin.Color("gtip.value")
      assertEqual(type(r), "number", "the skin answers gtip.value")
      assertEqual(lines[1].r, r); assertEqual(lines[1].g, g); assertEqual(lines[1].b, b)
      assertTrue(#opsOf(log, "Show") == 1, "shown")
      local points = opsOf(log, "SetPoint")
      assertTrue(#points >= 1, "and placed")
      glyph:__fire("OnLeave")
      assertEqual(#opsOf(log, "Hide"), 1, "leaving the tick hides its tooltip")

      rows.spells.rmGlyph:__fire("OnEnter")
      lines = opsOf(log, "AddLine")
      assertEqual(lines[#lines].text, NS.L["Click to turn this element on"], "an element turned off says on")
    end)
  end)
end)

test("settings: test_element_tick_tip_owner — leaving the tick leaves another frame's tooltip up", function()
  -- red under: an OnLeave that hides GameTooltip whoever owns it now.
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = layoutTab()
    withTipLog(function(log, setOwner)
      local glyph = ctx.rmOrderRows[1].rmGlyph
      glyph:__fire("OnEnter")
      setOwner({})   -- another frame took the tooltip before the tick's OnLeave arrived
      glyph:__fire("OnLeave")
      assertEqual(#opsOf(log, "Hide"), 0, "another frame's tooltip is not hidden")
    end)
  end)
end)

-- LibKa0s#127 (OptionsWidgets minor 47, `O.TextRow{gapBelow}`): a note this page draws itself with
-- TextRow gets no row gap, so one standing over a control the host draws (the drag list, the tile
-- holder) sat flush on it. Kit.flushNotes reads the scroll's children; an empty answer is a clean page.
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

--- The rows of `group` on the Display entry in schema order: their fields (after `container.`),
--- and the subgroup runs as they come.
local function displayTab(group)
  local fields, runs = {}, {}
  for _, row in ipairs(NS.SchemaForPage("containers_display")) do
    if row.group == group then
      fields[#fields + 1] = row.path:match("^container%.(.+)$")
      local sub = row.subgroup or "-"
      if runs[#runs] ~= sub then runs[#runs + 1] = sub end
    end
  end
  return fields, runs
end

test("settings: test_layout_tab_order — Arrangement, then Size and opacity, then the element order; Width and Height only for Fixed size", function()
  -- red under: ten unheaded Layout rows (options-ui-§7, D-4), Number and text on one line still on
  -- Layout (D-2), or Width and Height dimmed under Fit its content instead of hidden (options-ui-§22).
  local L = NS.L
  local fields, runs = displayTab(L["Layout"])
  assertEqual(table.concat(fields, ","), "layout.direction,layout.align,layout.spacing,layout.padding,"
    .. "layout.scale,layout.alpha,layout.sizing,layout.width,layout.height,elements.order", "the strip order")
  assertEqual(table.concat(runs, ","), table.concat({ L["Arrangement"], L["Size and opacity"], "-" }, ","),
    "two headings, each once, then the drag list's row")
  for _, path in ipairs({ "container.layout.width", "container.layout.height" }) do
    local row = NS.FindSchemaRow(path)
    assertNil(row.disabledIf, path .. " is never dimmed")
    assertEqual(row.shownWhen.path, "container.layout.sizing", path .. " follows Size")
    assertEqual(row.shownWhen.equals, "fixed", path .. " is drawn for Fixed size")
  end
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local labels = E.labels(layoutTab())
    assertTrue(labels[L["Arrangement"]] and labels[L["Size and opacity"]], "both headings are drawn")
    assertNil(labels[L["Width (px)"]], "Fit its content draws no Width")
    assertNil(labels[L["Number and text on one line"]], "the join is not on Layout")
    CM.SetField(id, "layout.sizing", "fixed")
    labels = E.labels(layoutTab())
    assertTrue(labels[L["Width (px)"]] and labels[L["Height (px)"]], "Fixed size draws Width and Height")
  end)
end)

test("settings: test_number_text_tab_order — Show number leads, Reading holds the join; Uppercase closes the band label's Font run", function()
  -- red under: Format beside Show number above the first heading (options-ui-§7, D-3); the join two
  -- tabs away from the element it changes (D-2); Uppercase unheaded, or a second Font heading.
  local L = NS.L
  local fields, runs = displayTab(L["Number"])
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
  fields, runs = displayTab(L["Text"])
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
  local _, runs = displayTab(L["Dot"])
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

local function flushOf(ctx)
  local out = {}
  for _, f in ipairs(T.flushNotes(ctx.scroll)) do out[#out + 1] = tostring(f.text) .. " -> " .. tostring(f.next) end
  return out
end

test("settings: the Layout tab has no flush note (the element order's note over its drag list)", function()
  -- red under: the order note's TextRow without gapBelow (settings/Containers_Display.lua renderOrder).
  E.with(function()
    local id = CM.Create("target")
    NS.SelectContainer(id)
    local ctx = layoutTab()
    assertTrue(ctx.rmOrderList ~= nil, "precondition: the drag list is drawn")
    local flush = flushOf(ctx)
    assertEqual(#flush, 0, "a note sits flush on the control below it: " .. table.concat(flush, "; "))
  end)
end)

test("settings: the General tab has no flush note (the Sounds note over the acts)", function()
  -- red under: the Sounds note's TextRow flush on Duplicate container below it.
  E.with(function()
    NS.SelectContainer(CM.Create("target"))
    local ctx = E.page("containers", "Containers")
    ctx.activeSection, ctx.sectionTabs = "containers", { containers = NS.L["General"] }
    NS.__renderContainersPage(ctx)
    local flush = flushOf(ctx)
    assertEqual(#flush, 0, "a note sits flush on the control below it: " .. table.concat(flush, "; "))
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
