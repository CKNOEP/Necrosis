--[[
	Necrosis - modern options: "Mounts" page (was part of classic tab 3, XML/Options-Buttons-Forever.lua)
	Four slots (left click, right click, Ctrl+left, Ctrl+right) of the mount button. Drag a mount from the collection
	onto a slot. Same NecrosisConfig keys as the classic page (LeftMount, RightMount, CtrlLeftMount, CtrlRightMount);
	5784 / 23161 are the warlock steed spells (the default), anything else is a mount journal ID.
	Page « Montures » : quatre emplacements du bouton de monture ; on y glisse une monture de la collection.
]]

local Modern = Necrosis.Modern
local Kit = Necrosis.ModernKit
Modern.Build = Modern.Build or {}

local FELSTEED, DREADSTEED = 5784, 23161

-- key, classic label key, default spell || clé, libellé classique, sort par défaut
local SLOTS = {
	{ "LeftMount",      "Monture - Clic gauche",       DREADSTEED },
	{ "RightMount",     "Monture - Clic droit",        FELSTEED },
	{ "CtrlLeftMount",  "Monture - Ctrl+Clic gauche",  DREADSTEED },
	{ "CtrlRightMount", "Monture - Ctrl+Clic droit",   DREADSTEED },
}

-- Name and icon of what a slot holds || Nom et icône du contenu d'un emplacement
local function Describe(id, default)
	id = id or default
	if id == FELSTEED or id == DREADSTEED then
		return C_Spell.GetSpellName(id), C_Spell.GetSpellTexture(id)
	end
	if C_MountJournal and C_MountJournal.GetMountInfoByID then
		local name, _, icon = C_MountJournal.GetMountInfoByID(id)
		if name then return name, icon end
	end
	return nil, 132238
end

-- The mount button reads the config in its secure attributes: refresh them out of combat
local function Apply()
	Kit.AfterCombat("mounts", function()
		if Necrosis.StoneAttribute then Necrosis:StoneAttribute("Own") end
	end)
end

local function SlotRow(page, slot)
	local T = Modern.T
	local key, labelKey, default = slot[1], slot[2], slot[3]
	local label = (Necrosis.Config and Necrosis.Config.Buttons and Necrosis.Config.Buttons[labelKey]) or labelKey

	local row = CreateFrame("Frame", nil, page.content)
	row:SetHeight(56)
	local text = Kit.Text(row, 15, label)
	text:SetPoint("LEFT", 14, 0)
	text:SetPoint("RIGHT", row, "RIGHT", -280, 0)
	text:SetWordWrap(false)

	-- Drop target || Cible du glisser-déposer
	local slotButton = CreateFrame("Button", nil, row)
	slotButton:SetSize(36, 36)
	slotButton:SetPoint("RIGHT", -190, 0)
	slotButton:RegisterForClicks("LeftButtonUp")
	local icon = slotButton:CreateTexture(nil, "ARTWORK")
	icon:SetAllPoints()
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local frameLine = Kit.Surface(slotButton, "field", "line")
	frameLine:SetAllPoints()
	frameLine:SetFrameLevel(slotButton:GetFrameLevel() - 1)

	local name = Kit.Text(row, 13, "", Kit.muted)
	name:SetPoint("LEFT", slotButton, "RIGHT", 10, 0)
	name:SetPoint("RIGHT", row, "RIGHT", -110, 0)
	name:SetWordWrap(false)

	local function Drop()
		local kind, mountID = GetCursorInfo()
		if kind == "mount" and mountID then
			NecrosisConfig[key] = mountID
			Apply()
			ClearCursor()
			row:Refresh()
		end
	end
	slotButton:SetScript("OnReceiveDrag", Drop)
	slotButton:SetScript("OnClick", Drop)
	Kit.Tooltip(slotButton, label, T("MOUNTS_SLOT_TIP", "Drag and drop a mount here."))

	local reset = Kit.Button(row, 90, T("MODERN_RESET", "Reset"), function()
		NecrosisConfig[key] = default
		Apply()
		row:Refresh()
	end)
	reset:SetPoint("RIGHT", -14, 0)

	function row:Refresh()
		local mountName, mountIcon = Describe(NecrosisConfig[key], default)
		icon:SetTexture(mountIcon or 132238)
		name:SetText(mountName or "-")
	end
	row:Refresh()
	return row
end

Modern.Build.mounts = function(page)
	local T = Modern.T

	page:Section(T("MOUNTS_PAGE_TITLE", "Mounts"))
	page:Note(T("MOUNTS_HELP", "Select your mounts: drag a mount from your collection onto a slot to bind it."))
	for _, slot in ipairs(SLOTS) do
		page:Add(SlotRow(page, slot))
	end

	page:Section()
	page:Action(T("MOUNTS_PAGE_TITLE", "Mounts"), T("OPEN_COLLECTIONS", "Open Collections"), function()
		if ToggleCollectionsJournal then
			ToggleCollectionsJournal(1) -- 1 = Mounts tab
		elseif CollectionsJournal_LoadUI then
			CollectionsJournal_LoadUI()
			if CollectionsJournal then ShowUIPanel(CollectionsJournal) end
		end
		-- The collection must stay visible next to this window to drag a mount: lower the window while it is open
		local window, journal = Necrosis.ModernFrame, _G["CollectionsJournal"]
		if window and journal then
			window:SetFrameStrata("HIGH")
			if not journal.necrosisStrataHook then
				journal.necrosisStrataHook = true
				journal:HookScript("OnHide", function()
					if Necrosis.ModernFrame then Necrosis.ModernFrame:SetFrameStrata("DIALOG") end
				end)
			end
		end
	end)
end
