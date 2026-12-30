-- tests/test_icon_rule.lua — the icon crop (skinning-§11, anti-pattern #140; the owner's R10 and R11
-- of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, item IR-R-RangeMaster).
--
-- Every game icon this addon draws (the HUD's spell chips, the indicator's spell icon shape and the
-- Spells tab's rows) is cropped the library's ICON_CROP, 0.08 a side, through NS.CropIcon and
-- NS.SetIcon, which core/CoreSetup.lua binds to LibKa0s-Core-1.0's own. No number of this addon's
-- own is left. The per-site cases live with their surfaces (tests/test_container_render.lua and
-- tests/test_settings_containers_display.lua); this suite holds the seam and the source guard.

local T = _G.RM_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("icon: the crop seam is Core's own, 0.08 a side", function()
  -- red under: a private ICON_CROP, or a proxy that is not the library's function.
  local lib = T.mocks.LibStub("LibKa0s-Core-1.0")
  assertEqual(NS.ICON_CROP, 0.08, "the crop is 0.08")
  assertTrue(NS.ICON_CROP == lib.ICON_CROP, "and it is Core's constant")
  assertTrue(NS.CropIcon == lib.CropIcon, "NS.CropIcon is Core's own")
  assertTrue(NS.SetIcon == lib.SetIcon, "NS.SetIcon is Core's own")
end)

test("icon: a degraded install crops game icon art 0.08 and draws the rest whole", function()
  -- red under: a degraded CoreSetup that leaves NS.CropIcon or NS.SetIcon nil (the HUD's chips and
  -- the indicator would raise on their first Style), or one that crops a Ka0s glyph.
  local Loader = dofile("tests/_kit/loader.lua")
  local buildMocks = dofile("tests/wow_mock.lua")
  Loader.addonName = "RangeMaster"
  local mocks2, NS2 = buildMocks(), {}
  Loader.loadAll({
    "locales/enUS.lua", "core/EnvSetup.lua", "core/Constants.lua", "core/Namespace.lua", "core/CoreSetup.lua",
  }, NS2, mocks2)
  assertEqual(NS2.ICON_CROP, 0.08)
  local restorePaint = dofile("tests/_kit/mock_paint.lua")(mocks2)
  local tex = mocks2.CreateFrame("Frame"):CreateTexture()
  restorePaint()
  assertTrue(NS2.SetIcon(tex, "Interface\\Icons\\INV_Misc_QuestionMark"), "icon art is cropped")
  local l, t = tex:GetTexCoord()
  assertEqual(l, 0.08, "left")
  assertEqual(t, 0.08, "top")
  assertEqual(NS2.SetIcon(tex, "Interface\\AddOns\\RangeMaster\\media\\indicators\\dot_matte"), false,
    "a glyph is not")
  l, t = tex:GetTexCoord()
  assertEqual(l, 0, "and is drawn whole again")
  assertEqual(t, 0)
  assertTrue(NS2.CropIcon(tex), "CropIcon crops")
  assertEqual((tex:GetTexCoord()), 0.08)
end)

test("icon: no hand-written crop is left in the addon's own Lua", function()
  -- red under: a SetTexCoord with a literal inset (the Spells tab's old 0.07, 0.93, 0.07, 0.93) or a
  -- private ICON_CROP / ICON_TRIM constant in a file the TOC loads.
  local hits = {}
  for _, path in ipairs(T.loadedAddonFiles) do
    if path:sub(-4) == ".lua" then
      local f = assert(io.open(path, "rb"))
      local src = f:read("*a")
      f:close()
      local n = 0
      for line in (src .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local code = line:gsub("%-%-.*$", "")
        if code:find("SetTexCoord%(%s*0?%.%d") or code:find("ICON_TRIM%s*=") or code:find("local%s+ICON_CROP%s*=") then
          hits[#hits + 1] = path .. ":" .. n
        end
      end
    end
  end
  assertEqual(table.concat(hits, ", "), "", "hand-written crops")
end)
