-- tests/test_settings_containers.lua — the Containers page (settings/Containers*.lua) and the
-- selection-relative paths under it (settings/Schema.lua): surface parity for every row, the
-- `container.<field>` paths on the CLI, the rail, the acts, the combat refusal, the General entry and the
-- Display entry's Layout tab. The Display entry's other tabs are tests/test_settings_containers_display.lua.
-- The v0.1.0 plan, Task 8; design spec section 5.6.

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
    .. "visibility.reaction,visibility.hideNoUnit,visibility.oocAlpha,sounds.enabled,sounds.channel,sounds.delay,sounds.interval",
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
  assertEqual(level.label, L["Frame level (0 = automatic)"])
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

test("settings: test_layout_tab_order — Arrangement, then Size and opacity, then the element order; Width and Height only for Fixed size", function()
  -- red under: ten unheaded Layout rows (options-ui-§7, D-4), Number and text on one line still on
  -- Layout (D-2), or Width and Height dimmed under Fit its content instead of hidden (options-ui-§22).
  local L = NS.L
  local fields, runs = E.displayFields(L["Layout"])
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

-- LibKa0s#127 (OptionsWidgets minor 47, `O.TextRow{gapBelow}`): a note this page draws itself with
-- TextRow gets no row gap, so one standing over a control the host draws (the drag list, the tile
-- holder) sat flush on it. Kit.flushNotes reads the scroll's children; an empty answer is a clean page.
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
