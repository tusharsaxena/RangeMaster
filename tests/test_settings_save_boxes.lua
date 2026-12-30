-- tests/test_settings_save_boxes.lua — the settings pages' text boxes as LibKa0s v1.151.0's save boxes
-- (libs/LibKa0s/OptionsSaveBox.lua): the unsaved text of a box is kept for the band, band set or
-- container it was typed for and is never shown on another, and a profile change forgets it.
-- The library's own suites hold the box itself (its states, its button, its look).

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local E = dofile("tests/settings_env.lua")
local B, CM = NS.BandSets, NS.CM

--- Run `body` on a fresh profile with every AceGUI EditBox holding an input frame, which the save box
--- needs and the base fake lacks. Unsaved text is forgotten and the fake put back however it ends.
local function with(body)
  local gui = NS.Helpers.AceGUI
  local had, range = gui.WidgetRegistry.EditBox, NS.Range.AnchorFor
  gui.WidgetRegistry.EditBox = function()
    local w = M.__makeAceGUIWidget("EditBox")
    w.editbox = M.CreateFrame("EditBox")
    return w
  end
  NS.Range.AnchorFor = function() return nil end
  local ok, err = pcall(E.with, body)
  NS.Helpers.DropSaveDrafts()
  gui.WidgetRegistry.EditBox, NS.Range.AnchorFor = had, range
  if not ok then error(err, 0) end
end

--- The box labeled `label` on `ctx`'s page, or nil.
local function box(ctx, label)
  local function walk(w)
    for _, child in ipairs(w.children or {}) do
      if child.type == "EditBox" and child.labelText == label then return child end
      local hit = walk(child)
      if hit then return hit end
    end
  end
  return walk(ctx.scroll)
end

--- The player types `text` in box `w`: the text, then the input frame's own OnTextChanged.
local function typeIn(w, text)
  w.text = text
  w.editbox:__fire("OnTextChanged", true)
end

--- The player presses Enter in box `w`.
local function enter(w) w:__fire("OnEnterPressed", w:GetText()) end

local function state(w) return NS.Helpers.SaveBoxState(w) end

--- The Band sets page drawn on `tab`, with band `index` of set `id` selected when given.
local function bandSets(tab, id, index)
  if id then NS.SelectBandSet(id) end
  if index then NS.__selectBand(id, index) end
  local ctx = E.page("bandsets", "Band sets")
  ctx.activeTab = tab
  NS.__renderBandSetsPage(ctx)
  return ctx
end

--- The box labeled `label` for band `index` of set `id`, on a page drawn anew.
local function bandBox(id, index, label) return box(bandSets("Bands", id, index), label or "Label") end

local function threeBands(name)
  return B.Create(name, { { from = 0, to = 5, label = "NEAR", rule = { type = "spell", role = "melee" } },
    { from = 5, to = 40, label = "CAST", rule = { type = "spell", role = "ranged" } },
    { from = 40, label = "OOR" } })
end

test("save boxes: a band's unsaved label never shows on another band, and comes back on its own", function()
  -- red under: no draftKey (the text is gone on the way back).
  with(function()
    local id, other = threeBands("One"), threeBands("Two")
    typeIn(bandBox(id, 1), "TYPED")
    local w = bandBox(id, 2)
    assertEqual(w:GetText(), "CAST", "band 2 shows its own label")
    assertEqual(state(w), "saved")
    assertEqual(bandBox(other, 1):GetText(), "NEAR", "the same place in another set shows its own")
    w = bandBox(id, 1)
    assertEqual(w:GetText(), "TYPED", "band 1 shows what was typed for it")
    assertEqual(state(w), "unsaved")
    assertEqual(B.Get(id).bands[1].label, "NEAR", "and nothing was stored")
  end)
end)

test("save boxes: unsaved text follows its band when a band is added, removed or widened", function()
  -- red under: a draftKey made of the set and the band's place in it, or of the band's table.
  with(function()
    local id = threeBands("One")
    typeIn(bandBox(id, 2), "TYPED")
    assertTrue(B.SetBand(id, 1, "to", 8), "an edge moves, which repairs every band")
    assertEqual(bandBox(id, 2):GetText(), "TYPED", "the text is still its band's")
    assertTrue(B.RemoveBand(id, 1))
    assertEqual(bandBox(id, 1):GetText(), "TYPED", "the band moved to the first place, and its text with it")
    assertEqual(bandBox(id, 2):GetText(), "OOR", "the band now in its old place shows its own label")
    assertEqual(B.AddBand(id), 2)
    assertEqual(bandBox(id, 2):GetText(), B.Get(id).bands[2].label, "a new band starts with its own")
    assertTrue(B.RemoveBand(id, 1), "the band the text was typed for goes")
    for i, b in ipairs(B.Get(id).bands) do
      assertEqual(bandBox(id, i):GetText(), b.label, "and no band left shows its text")
    end
  end)
end)

test("save boxes: a box still on screen when its band goes shows the band now in its place", function()
  -- red under: a draftKey read once, when the row is made.
  with(function()
    local id = threeBands("One")
    local ctx = bandSets("Bands", id, 1)
    local w = box(ctx, "Label")
    typeIn(w, "TYPED")
    B.RemoveBand(id, 1)
    for _, refresh in ipairs(ctx.refreshers) do refresh() end
    assertEqual(w:GetText(), "CAST")
    assertEqual(state(w), "saved")
  end)
end)

test("save boxes: a band's key is its own: a copy of the set has other bands", function()
  with(function()
    local id = threeBands("One")
    typeIn(bandBox(id, 1), "TYPED")
    local copy = B.Duplicate(id)
    assertEqual(bandBox(copy, 1):GetText(), "NEAR")
    assertTrue(B.BandKey(B.Get(id).bands[1]) ~= B.BandKey(B.Get(id).bands[2]))
    assertNil(B.BandKey(nil), "no band, no key")
  end)
end)

test("save boxes: Label and Spell IDs of one band keep apart, and each stores on Enter", function()
  with(function()
    local id = threeBands("One")
    typeIn(bandBox(id, 2), "FAR")
    local ids = bandBox(id, 2, "Spell IDs")
    assertEqual(ids:GetText(), "", "the label's text is not the list's")
    assertEqual(bandBox(id, 1, "Spell IDs"):GetText(), "")
    ids = bandBox(id, 2, "Spell IDs")
    typeIn(ids, "3044, Arcane Shot")
    local out = E.capture(function() enter(ids) end)
    assertTrue(E.said(out, "Spell IDs are whole numbers"), "a list that is not IDs is refused aloud")
    assertEqual(state(ids), "unsaved", "and stays in the box to be mended")
    assertEqual(ids:GetText(), "3044, Arcane Shot")
    typeIn(ids, "3044,14281")
    enter(ids)
    assertEqual(#B.Get(id).bands[2].rule.spells, 2, "a good one is stored")
    assertEqual(ids:GetText(), "3044, 14281", "and shown as it is read back")
    assertFalse(state(ids) == "unsaved")
    typeIn(ids, "3044 14281")
    enter(ids)
    assertFalse(state(ids) == "unsaved", "the same IDs written another way are accepted too")
    local label = bandBox(id, 2)
    assertEqual(label:GetText(), "FAR")
    enter(label)
    assertEqual(B.Get(id).bands[2].label, "FAR")
    assertNil(B.Get(id).bands[1].rule.spells, "band 1 took nothing")
  end)
end)

test("save boxes: a band set's and a container's unsaved name stay with the one they were typed for", function()
  -- red under: no draftKey on the selection rows (`container` and `bandSet` name no stored table, so
  -- the text was gone at the next redraw).
  with(function()
    local one, two = threeBands("One"), threeBands("Two")
    typeIn(box(bandSets("General", one), "Name"), "Typed")
    assertEqual(box(bandSets("General", two), "Name"):GetText(), "Two")
    assertEqual(box(bandSets("General", one), "Name"):GetText(), "Typed")
    assertEqual(B.Get(one).name, "One")

    local function container(id)
      NS.SelectContainer(id)
      local ctx = E.page("containers", "Containers")
      ctx.activeSection, ctx.sectionTabs = "containers", { containers = NS.L["General"] }
      NS.__renderContainersPage(ctx)
      return box(ctx, "Name")
    end
    local a, b = CM.Create("target"), CM.Create("focus")
    typeIn(container(a), "Typed")
    assertEqual(container(b):GetText(), CM.Get(b).name)
    assertEqual(container(a):GetText(), "Typed")
    assertEqual(state(container(a)), "unsaved")
  end)
end)

test("save boxes: a viewed preset's boxes show the preset, never what was typed for a set of yours", function()
  with(function()
    local id = threeBands("One")
    typeIn(box(bandSets("General", id), "Name"), "Typed")
    typeIn(bandBox(id, 1), "TYPED")
    assertTrue(NS.ViewPreset("caster40"))
    local preset = B.PresetSet("caster40")
    assertEqual(box(bandSets("General"), "Name"):GetText(), preset.name)
    assertEqual(box(bandSets("Bands"), "Label"):GetText(), preset.bands[1].label)
  end)
end)

test("save boxes: a profile change, copy and reset each forget unsaved text", function()
  -- red under: no DropSaveDrafts in the profile handler. The profile's tables are left as they are, so
  -- only the handler can have forgotten the text.
  for _, how in ipairs({ "OnProfileChanged", "OnProfileCopied", "OnProfileReset" }) do
    with(function()
      local id = threeBands("One")
    typeIn(box(bandSets("General", id), "Name"), "Typed")
    typeIn(bandBox(id, 1), "TYPED")
      assertEqual(bandBox(id, 1):GetText(), "TYPED")
      E.capture(function() NS[how]("Default") end)
      assertEqual(bandBox(id, 1):GetText(), "NEAR", how .. " forgets a band's text")
      assertEqual(box(bandSets("General", id), "Name"):GetText(), "One", how .. " forgets a row's text")
    end)
  end
end)
