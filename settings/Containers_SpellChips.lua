local addonName, NS = ...
-- settings/Containers_SpellChips.lua — the Display entry's Spell chips tab, below its four rows: the
-- list editor for which spells the selected container's chips show (RangeMaster#14).
--
--     Spell chips  [Show spell chips] [Style] / [Size (px)] [Spacing (px)]
--                  a note naming /rm sim, the one preview that draws a chip out of range or
--                  lit then dimmed (test-sim re-look 2026-12-14, TS-4)
--                  -- Spell list --  a note naming whose list it is, then a drag list, one row per
--                                    spell: handle, icon, name, gray id, remove mark;
--                                    [Add a spell] [Add] (the library's id input: an ID, a link or a
--                                    name); [Use class defaults] while a list of the class's own is stored
--
-- THE LIST IS KEYED BY CLASS (the owner's ruling, 2026-12-13): `elements.spells.list[CLASS]`, the
-- logged-in character's class token. The Default profile is shared by every character, so a mage's
-- list must never reach the priest on the same profile; each class keeps its own, and a class with
-- none shows its seeds for this client (NS.CM.SpellChips, modules/ContainerManager.lua). The editor
-- edits the logged-in character's class only; the others are left as stored.
--
-- THE SEEDS ARE THE STARTING POINT, NOT A SEPARATE VIEW. While nothing is stored the rows show the
-- class's seeds, and the first add, remove or drag copies them into a stored list and applies the
-- edit to that copy, so a player tunes the defaults rather than rebuilding them. Use class defaults
-- stores an empty list, which the writer stores as no list: the class follows its seeds again.
-- Removing the last spell does the same.
--
-- EVERY WRITE IS ONE NS.CM.SetField("elements.spells.list.<CLASS>", array) (architecture-§5), which
-- holds the list to NS.CM.IsSpellList (at most MAX_SPELL_CHIPS distinct IDs) and asks the coalesced
-- apply, so the chips follow at once. The row `container.elements.spells.list` is skipRender (the
-- drag list is its surface) and reads and takes the class's list as IDs, comma-separated, so
-- `/rm set container.elements.spells.list 116,118` works and `default` (or the reset) returns the
-- class to its seeds. Its read is what the chips show, the seeds included.
--
-- THE ROWS ARE the element order's (settings/Containers_Display.lua): LibKa0s-Widgets' ReorderPool
-- (LibKa0s#161), built once and bound again on every render, on one AceGUI slot as tall as its rows,
-- its frame taken off the slot before the Containers page clears its scroll (NS.CancelSpellChipList,
-- called by settings/Containers.lua).

local L = NS.L
local H = NS.Helpers
local CM = NS.CM

local PAGE = "containers_display"
local SPELLS = L["Spell chips"]
local LIST_PATH = "container.elements.spells.list"
local LIST_LABEL = L["Spell list"]
-- Test mode draws every chip the character knows in range (any other chip no answer, TS-1); only
-- the sweep walks one out and back
-- (preview-mode, *Kept current at every release*, Coverage: a state only a scenario draws is named
-- beside its setting).
local SWEEP_NOTE = L["Test mode shows each chip your character knows as in range; /rm sim walks a target out and back, so you see each one lit, dimmed and with no answer."]
local NO_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
-- The client's cross, the art the element order's off tick wears while the skin gives the panel back.
local REMOVE_STOCK = "Interface\\RaidFrame\\ReadyCheck-NotReady"

-- ── the list and its writes ─────────────────────────────────────────────────────────────────

--- The logged-in character's class token, or nil while the client will not say.
local function classKey() return NS.Compat.PlayerClass() end

--- `v` (spell IDs, comma- or space-separated) as a chip list; "" or "default" is the empty list (the
--- class's seeds). Nil for anything else, or a list NS.CM.IsSpellList refuses.
local function parseIds(v)
    if type(v) ~= "string" then return nil end
    local text = v:match("^%s*(.-)%s*$")
    if text == "" or text:lower() == "default" then return {} end
    local out = {}
    for token in text:gmatch("[^,%s]+") do
        local n = tonumber(token)
        if not n then return nil end
        out[#out + 1] = n
    end
    return CM.IsSpellList(out) and out or nil
end

--- Store `list` as the selected container's list for the logged-in class: one write, through the
--- registry's writer. Answers whether it was stored.
local function writeList(list)
    local _, id = NS.SelectedContainer()
    local class = classKey()
    if id == nil or not class then return false end
    return CM.SetField(id, "elements.spells.list." .. class, list)
end

--- Store an edit made on the page, and say it in the log: these writes have no `[Set]` line, which is
--- the settings seam's (debug-logging-§10). Answers whether it was stored.
local function storeEdit(list)
    if not writeList(list) then return false end
    if NS.State.debug then
        local _, id = NS.SelectedContainer()
        local class = classKey()
        local shown = #list > 0 and table.concat(list, ", ") or "class defaults"
        NS.Debug("Containers", "%s spell chips (%s) = %s", id, class, shown)
    end
    return true
end

--- Say in the log that the page did not add spell `spell`, and why.
local function refuseChip(spell, why)
    local _, id = NS.SelectedContainer()
    NS.Debug("Containers", "%s spell chips: %s refused: %s", id, spell, why)
    return false
end

--- Copy the list the chips show (the stored one, else the seeds), hand it to `fn`, and store it
--- unless `fn` answers false; then redraw the page.
local function editList(fn)
    local c = NS.SelectedContainer()
    if not c then return end
    local list = {}
    for i, id in ipairs(CM.SpellChips(c)) do list[i] = id end
    if fn(list) == false then return end
    if storeEdit(list) then NS.RequestPanelRefresh() end
end

--- Move the spell at `from` to `to`: the drag list's drop.
local function moveChip(from, to)
    editList(function(list)
        if not (list[from] and list[to]) then return false end
        table.insert(list, to, table.remove(list, from))
    end)
end

--- Take the spell at `index` out.
local function removeChip(index)
    editList(function(list)
        if not list[index] then return false end
        table.remove(list, index)
    end)
end

--- Add spell `id` at the end: refused, with one line, when it is listed already or the list is full.
local function addChip(id)
    editList(function(list)
        for _, have in ipairs(list) do
            if have == id then
                NS.Printf(L["Spell %d is already in the list."], id)
                return refuseChip(id, "already listed")
            end
        end
        if #list >= CM.MAX_SPELL_CHIPS then
            NS.Printf(L["The list holds at most %d spells: remove one first."], CM.MAX_SPELL_CHIPS)
            return refuseChip(id, "the list is full")
        end
        list[#list + 1] = id
    end)
end

--- Back to the class's seeds: the empty list, which the writer stores as none.
local function useDefaults()
    if storeEdit({}) then NS.RequestPanelRefresh() end
end

--- The spells the add box searches by name: every class's seeds for this client, then the list shown.
local function candidates()
    local out, seen = {}, {}
    local function take(id)
        if type(id) == "number" and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    local byClient = NS.SpellSeeds and NS.SpellSeeds[NS.Compat.ClientKey()] or {}
    for _, seeds in pairs(byClient) do
        for _, id in ipairs(seeds.chips or {}) do take(id) end
        for _, id in ipairs(seeds.ladder or {}) do take(id) end
    end
    local c = NS.SelectedContainer()
    for _, id in ipairs(c and CM.SpellChips(c) or {}) do take(id) end
    return out
end

-- ── the schema row ──────────────────────────────────────────────────────────────────────────

local listRow = {
    path = LIST_PATH, page = PAGE, group = SPELLS, order = 40, type = "string", skipRender = true,
    -- Free text on the CLI (an EditBox row is left unconstrained by the parser; validate is the
    -- check), and the template's empty map read as "" (`listAsText`, which tests/test_schema.lua reads).
    dialogControl = "EditBox", listAsText = true, label = LIST_LABEL,
    desc = L["Which spells the chips show for your class, by spell ID, comma-separated. default returns your class to its own spells."],
    validate = function(v)
        if not classKey() then return false, L["Your class is not known yet, so no spell list can be stored."] end
        if parseIds(v) then return true end
        return false, L["Give spell IDs, comma-separated (at most %d, none twice), or default for your class's spells."]:format(CM.MAX_SPELL_CHIPS)
    end,
}
NS.StampSelectionRows({ listRow })
-- The row reads and takes IDs as text, not the stored map: its get, set and default are its own, and
-- its set still hands an array to the registry's writer (stamped above for its validate).
listRow.default = ""
listRow.get = function()
    local c = NS.SelectedContainer()
    return c and table.concat(CM.SpellChips(c), ",") or nil
end
listRow.set = function(v)
    local list = parseIds(v)
    if list then writeList(list) end
end
NS.RegisterSchemaRows({ listRow })

-- ── the drag list ───────────────────────────────────────────────────────────────────────────

local ROW_H = 28
local ROW_STRIDE = ROW_H + 4   -- top of a row to the next one's: the library's drop arithmetic
local ICON_X, ICON_SIZE = 42, 20
local HANDLE_ICON = "segment"
local PANEL_TEXT = { panel = true }

local rowAttic = nil
-- The spell list's pooled list (LibKa0s#161): built on the first render that lists a spell, then kept
-- and only bound again. `shownIds` is what its rows bind, written by the render before each Refresh.
local chipList, shownIds = nil, {}

local function widgets()
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    return (W and W.ReorderPool) and W or nil
end

local function attic()
    if not rowAttic then
        rowAttic = CreateFrame("Frame", nil, UIParent)
        rowAttic:Hide()
    end
    return rowAttic
end

--- End the last render's drag and take the list's frame off the AceGUI slot it sat on, onto the
--- attic, the list itself kept for the next render. Called before the Containers page clears its
--- scroll.
function NS.CancelSpellChipList(ctx)
    if not ctx then return end
    if chipList then
        chipList:Cancel()
        local f = chipList.frame
        f:Hide()
        f:ClearAllPoints()
        f:SetParent(attic())
    end
    ctx.rmChipList, ctx.rmChipRows = nil, nil
end

--- Spell `id`'s name and icon, or the unknown words and the question mark for an ID this client
--- cannot name (another client's spell, a typo, a spell not loaded yet).
local function spellFace(id)
    local name, icon = NS.Compat.GetSpellInfo(id)
    if NS.Compat.IsSecret(name) or type(name) ~= "string" or name == "" then
        return L["Unknown spell"], NO_ICON, false
    end
    if NS.Compat.IsSecret(icon) or icon == nil then icon = NO_ICON end
    return name, icon, true
end

--- The remove mark's tooltip, in the skin's `gtip.value`, placed as the handle's is.
local function removeTip(button)
    local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
    if not (Tip and Tip.ShowLines) then return end
    Tip.ShowLines(button, nil, { { left = L["Remove this spell"], token = "gtip.value", wrap = false } }, nil,
        { skin = addonName })
end

local function removeTipHide(button)
    local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
    if Tip and Tip.HideFor then Tip.HideFor(GameTooltip, button) end
end

--- The list's `create`: one row's icon, name, ID and remove mark, built once when the pool grows.
--- Its handle and box are the library's.
local function createRow(row)
    row.rmIcon = row:CreateTexture(nil, "ARTWORK")
    row.rmIcon:SetSize(ICON_SIZE, ICON_SIZE)
    row.rmIcon:SetPoint("LEFT", row, "LEFT", ICON_X, 0)
    -- A spell icon: the library's crop, 0.08 a side (skinning-§11), set by NS.SetIcon in bindRow.
    row.rmLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.rmLabel:SetPoint("LEFT", row.rmIcon, "RIGHT", 8, 0)
    row.rmLabel:SetJustifyH("LEFT")
    local remove = CreateFrame("Button", nil, row)
    remove:SetSize(16, 16)
    remove:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    remove:EnableMouse(true)
    -- The index is read off the row at click time: a pooled row is bound again every render.
    remove.rmRow = row
    remove:SetScript("OnClick", function(self)
        local index = self.rmRow.rmIndex
        if index then removeChip(index) end
    end)
    remove:SetScript("OnEnter", removeTip)
    remove:SetScript("OnLeave", removeTipHide)
    row.rmRemove = remove
    row.rmId = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.rmId:SetPoint("RIGHT", remove, "LEFT", -10, 0)
    row.rmId:SetJustifyH("RIGHT")
end

--- The remove mark: the Ka0s `close` art in the skin's bad color, the client's while the skin gives
--- the settings panel back.
local function paintRemove(row)
    local button = row.rmRemove
    button:SetNormalTexture(REMOVE_STOCK)
    local tex = button.GetNormalTexture and button:GetNormalTexture()
    if tex and NS.Skin and NS.Skin.Mark then
        NS.Skin.Mark(tex, { art = NS.Icon("close"), token = "sem.bad", panel = true,
            stock = function(t) t:SetTexture(REMOVE_STOCK) end })
    end
end

--- The list's `bind`: data row `index`, spell `shownIds[index]`, its icon, name and ID, and the
--- drag's spec (every spell drags).
local function bindRow(row, index)
    local id = shownIds[index]
    local name, icon, known = spellFace(id)
    -- The spell, its words and its art are kept on the row too: what a test (and /dump) reads back.
    row.rmIndex, row.rmSpell, row.rmText, row.rmArt = index, id, name, icon
    NS.SetIcon(row.rmIcon, icon)
    row.rmLabel:SetText(name)
    row.rmId:SetText(tostring(id))
    if NS.Skin and NS.Skin.Text then
        NS.Skin.Text(row.rmLabel, known and "body" or "disabled", PANEL_TEXT)
        NS.Skin.Text(row.rmId, "disabled", PANEL_TEXT)
    end
    paintRemove(row)
    return { draggable = true, ghostText = name, ghostIcon = icon }
end

--- The list, built once on `parent` (LibKa0s#161: a pool that owns its rows and binds them again).
local function ensureList(W, parent)
    if chipList then return chipList end
    chipList = W.ReorderPool(parent, {
        stride = ROW_STRIDE, rowHeight = ROW_H, owner = NS.name,
        count = function() return #shownIds end,
        boundary = function() return #shownIds end,
        create = createRow, bind = bindRow, onMove = moveChip,
        handleIcon = NS.Icon(HANDLE_ICON), handleTooltip = L["Drag to reorder"],
    })
    return chipList
end

--- The spells as a drag list on one AceGUI slot as tall as its rows (and the gap the last row's
--- stride kept below it). Nothing is drawn for an empty list, or without LibKa0s-Widgets.
local function drawList(ctx, scroll, shown)
    local W = widgets()
    if #shown == 0 or not W then return end
    shownIds = shown
    local slot = NS.AceGUI:Create("SimpleGroup")
    slot:SetLayout(nil)
    slot:SetFullWidth(true)
    scroll:AddChild(slot)
    local parent = slot.content or slot.frame
    local list = ensureList(W, parent)
    local f = list.frame
    f:SetParent(parent)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    f:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    f:Show()
    list:Refresh()
    slot:SetHeight(list:Height() + (ROW_STRIDE - ROW_H))
    ctx.rmChipList = list
    for i = 1, list.count do ctx.rmChipRows[i] = list.frames[i] end
end

--- The note over the list: whose spells these are, and what an edit does.
local function listNote(c)
    local className = NS.Compat.PlayerClassName() or classKey()
    if CM.StoredSpellChips(c) then
        return L["Your own spells for %s on this container. Other classes keep their own list or their defaults."]:format(className)
    end
    return L["The default spells for %s. Add, remove or drag one to keep a list of your own for %s on this container."]:format(className, className)
end

--- The Spell chips tab's foot: the note, the drag list, the add box and Use class defaults.
function NS.RenderSpellChipList(ctx)
    local c = NS.SelectedContainer()
    local scroll = H.EnsureScroll(ctx)
    if not (c and scroll and NS.AceGUI) then return end
    H.TextRow(ctx, SWEEP_NOTE, { fontObject = "GameFontDisableSmall", gapBelow = true })
    H.Section(ctx, LIST_LABEL)
    if not classKey() then
        H.TextRow(ctx, L["Your class is not known yet, so no spell list can be stored."], { gapBelow = true })
        return
    end
    H.TextRow(ctx, listNote(c), { fontObject = "GameFontDisableSmall", gapBelow = true })
    local shown = CM.SpellChips(c)
    ctx.rmChipRows = {}
    drawList(ctx, scroll, shown)
    if #shown == 0 then H.TextRow(ctx, L["No spells yet: add one below."], { gapBelow = true }) end
    H.IdInput(ctx, nil, {
        kind = "spell",
        label = L["Add a spell"],
        tooltip = L["A spell ID, a shift-clicked spell link, or a spell's name. A spell your character does not know reads as unknown."],
        candidates = candidates,
        onAdd = addChip,
    })
    if CM.StoredSpellChips(c) then
        H.InlineButtonPair(ctx, {
            text = L["Use class defaults"],
            tooltip = L["Forget this class's own list on this container and show the class's default spells again."],
            onClick = useDefaults,
        }, nil)
    end
end
