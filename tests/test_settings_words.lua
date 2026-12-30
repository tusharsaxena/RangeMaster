-- tests/test_settings_words.lua -- what the Containers and Band sets rows say and when they gray
-- (docs/settings/2026-12-30/, D-7 to D-15): the default in every tooltip, the tails after it, and the
-- rows under a switch grayed while it is off. The rows are settings/Containers.lua's,
-- settings/Containers_Display.lua's and settings/BandSets.lua's, stamped by NS.StampSelectionRows.

local T = _G.RM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local E = dofile("tests/settings_env.lua")
local CM = NS.CM
local Lib = M.LibStub("LibKa0s-Options-1.0")

--- The tooltip row `path` draws at the hover, its default sentence included.
local function tipOf(path)
  local row = NS.FindSchemaRow(path)
  assertTrue(row ~= nil, path .. " is a row")
  return Lib.__withDefault(row, row.tooltip or row.desc)
end

--- Whether row `path` is grayed right now, its `disabledIf` read as the library reads it.
local function grayed(path)
  local row = NS.FindSchemaRow(path)
  if type(row.disabledIf) == "function" then return row.disabledIf(row) end
  return row.disabledIf ~= nil and NS.GetSetting(row.disabledIf) and true or false
end

--- Run `body(id)` with one selected container on `unit`.
local function withContainer(unit, body)
  E.with(function()
    local id = CM.Create(unit)
    NS.SelectContainer(id)
    body(id)
  end)
end

--- The rows of `paths` gray with their switch off and wake with it on.
local function followsSwitch(switch, paths)
  withContainer("target", function()
    for _, on in ipairs({ false, true, false }) do
      E.capture(function() NS.SetByPath(switch, on) end)
      for _, path in ipairs(paths) do
        assertEqual(grayed(path), not on, path .. " while " .. switch .. " is " .. tostring(on))
      end
    end
  end)
end

-- What has no one default to say: a name, a frame's name (blank), a color no skin gives.
local NO_DEFAULT = { ["container.name"] = true, ["bandSet.name"] = true, ["container.anchor.frame.name"] = true }

test("settings words: every drawn Containers and Band sets row says its default once", function()
  -- red under: rows stamped with no `defaultAfter` (66 of them said nothing; options-ui-§32).
  local silent, drawn = {}, 0
  for _, row in ipairs(NS.Schema) do
    local relative = row.path:match("^container%.") or row.path:match("^bandSet%.")
    if relative and not row.skipRender and row.type ~= "color" and not NO_DEFAULT[row.path] then
      drawn = drawn + 1
      local _, n = tipOf(row.path):gsub("Default: ", "")
      if n ~= 1 then silent[#silent + 1] = row.path .. " x" .. n end
    end
  end
  assertTrue(drawn > 60, "the pages' rows are walked (" .. drawn .. ")")
  assertEqual(table.concat(silent, ", "), "", "rows that do not say their default once")
end)

test("settings words: the tails follow the default, and a blank default is said in words", function()
  -- red under: the tail typed inside the words, which put the default after it.
  for path, want in pairs({
    ["container.sounds.channel"] = "The game's volume slider the sounds follow. Default: Master. Needs Play band sounds.",
    ["container.sounds.interval"] = "The shortest time between two of this container's sounds. A sound that "
      .. "comes sooner is skipped. Default: 1 second. Needs Play band sounds.",
    ["container.visibility.oocAlpha"] = "Opacity of this container while you are out of combat. Default: 100%. "
      .. "Multiplied by Master opacity on the General page > Master controls.",
    ["container.bandSet"] = "The bands this container colors by. Band sets are shared and edited on the Band sets page. "
      .. "Default: Default band set.",
    ["container.bandSetFriendly"] = "The bands used while the unit is friendly, for healing ranges. Same as Band set uses "
      .. "one set for every unit. Default: Same as Band set.",
    ["bandSet.matchBy"] = "Which end of a range reading picks the band: the farthest the unit may be, or the nearest. "
      .. "Default: Upper bound (farthest range).",
  }) do
    assertEqual(tipOf(path), want, path)
  end
end)

test("settings words: Hide with no unit shows for a single unit only", function()
  -- red under: the row with no shownWhen; a nameplate display exists only on a plate that is there.
  local row = NS.FindSchemaRow("container.visibility.hideNoUnit")
  assertTrue(row.shownWhen ~= nil, "it has a selector")
  assertTrue(row.shownWhen == NS.FindSchemaRow("container.sounds.enabled").shownWhen, "the Sounds rows' own")
end)

test("settings words: Sound channel, delay and interval gray while Play band sounds is off", function()
  -- red under: the row with no disabledIf.
  followsSwitch("container.sounds.enabled", { "container.sounds.channel", "container.sounds.delay",
    "container.sounds.interval" })
  assertFalse(grayed("container.sounds.enabled"), "the switch itself never grays")
end)

test("settings words: each Display element's rows gray while its own switch is off, swatches aside", function()
  -- red under: rows live under an off switch (SR-15, SR-18, SR-22 and SR-24 of docs/settings/2026-12-30/).
  local font = { "font", "size", "outline", "colorFromSkin" }
  local function rowsUnder(prefix, more)
    local out = {}
    for _, leaf in ipairs(font) do out[#out + 1] = prefix .. leaf end
    for _, path in ipairs(more) do out[#out + 1] = path end
    return out
  end
  followsSwitch("container.elements.number.enabled",
    rowsUnder("container.elements.number.", { "container.elements.number.format" }))
  followsSwitch("container.elements.text.enabled",
    rowsUnder("container.elements.text.", { "container.elements.text.upper" }))
  followsSwitch("container.label.enabled", rowsUnder("container.label.",
    { "container.label.text", "container.label.position", "container.label.align", "container.label.gap" }))
  followsSwitch("container.elements.indicator.enabled", { "container.elements.indicator.shape",
    "container.elements.indicator.size", "container.elements.indicator.colorFromSkin" })
  followsSwitch("container.elements.spells.enabled",
    { "container.elements.spells.style", "container.elements.spells.size", "container.elements.spells.spacing" })
  followsSwitch("container.frame.background.enabled", { "container.frame.background.bandAlpha" })
end)

test("settings words: Font shadow keeps its own gray under Use the skin's shadow", function()
  -- red under: GrayWhileOff replacing the composer's disabledIf instead of adding to it.
  withContainer("target", function()
    NS.SetByPath("container.elements.number.enabled", true)
    assertFalse(grayed("container.elements.number.shadow"), "live while the number shows")
    NS.SetByPath("container.elements.number.shadowFromSkin", true)
    assertTrue(grayed("container.elements.number.shadow"), "grayed by the skin's companion")
  end)
end)

test("settings words: Number and text on one line grays until both elements are on", function()
  -- red under: the row naming its two parents and never graying (SR-16).
  withContainer("target", function()
    for _, case in ipairs({ { true, false, true }, { false, true, true }, { true, true, false } }) do
      NS.SetByPath("container.elements.number.enabled", case[1])
      NS.SetByPath("container.elements.text.enabled", case[2])
      assertEqual(grayed("container.layout.joinText"), case[3],
        "number " .. tostring(case[1]) .. ", text " .. tostring(case[2]))
    end
  end)
end)

test("settings words: Band tint opacity shows only while the background's Color from is Band color", function()
  -- red under: the row drawn for Fixed and Class color, which never read it (SR-12).
  local shown = NS.FindSchemaRow("container.frame.background.bandAlpha").shownWhen
  assertEqual(shown and shown.path, "container.frame.background.colorMode")
  assertEqual(shown and shown.equals, "band")
end)

test("settings words: the Display rows' defaults and tails read in the standard's order", function()
  -- red under: the 2026-12-30 words (SR-8 to SR-24).
  for path, want in pairs({
    ["container.layout.scale"] = "Scales this container. Default: 1. "
      .. "Multiplied by Master scale on the General page > Master controls.",
    ["container.layout.width"] = "Width of this container, in pixels. Default: 120 px.",
    ["container.frame.background.bandAlpha"] =
      "Opacity of the band's color in the background. Default: 15%. Needs Show background.",
    ["container.label.text"] = "What the caption reads. Leave it empty to show the container's name. "
      .. "Press Enter to apply. Default: the container's name. Needs Show caption.",
    ["container.label.gap"] = "Gap between the caption and the elements (inside) or the container's edge "
      .. "(outside), in pixels. Default: 2 px. Needs Show caption.",
    ["container.elements.indicator.size"] = "Width and height of the dot, in pixels. The Bar shape is three "
      .. "times as long and half as thick. Default: 12 px. Needs Show dot.",
    ["container.elements.spells.size"] =
      "Width and height of each chip, in pixels. Default: 20 px. Needs Show spell chips.",
  }) do
    assertEqual(tipOf(path), want, path)
  end
  assertTrue(tipOf("container.frame.border.texture"):find("Default: Solid.", 1, true) ~= nil, "the border's blank")
  assertTrue(tipOf("container.elements.text.font"):find("Default: the skin's font. Needs Show band label.", 1, true) ~= nil,
    "the face's blank, then the tail")
  assertTrue(tipOf("container.label.colorMode"):find("Default: Fixed color. Needs Show caption.", 1, true) ~= nil,
    "Color from keeps the composer's tail after this addon's words")
end)
