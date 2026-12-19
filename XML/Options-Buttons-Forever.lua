-- Localized text for the mounts page (Locales keys, enUS fallback) || Textes de la page montures (clés Locales, repli enUS)
local function NecrosisMountsL(key, fallback)
	local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
	return (L and L[key]) or fallback
end

--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

-- On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)

local NECROSIS_COMPANIONS_PER_PAGE = 12;
local NECROSIS_PAGE_NUMBER = "Page %s of %s";

------------------------------------------------------------------------------------------------------
-- CREATING THE FRAME OF THE OPTIONS || CREATION DE LA FRAME DES OPTIONS
------------------------------------------------------------------------------------------------------

--We create or display the configuration panel of the sphere ||  On crée ou on affiche le panneau de configuration de la sphere
function Necrosis:SetButtonsConfig()

	local frame = _G["NecrosisButtonsConfig"]
	if not frame then
		-- Création de la fenêtre
		frame = CreateFrame("Frame", "NecrosisButtonsConfig", NecrosisGeneralFrame)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(452)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT")

		-- Création de la sous-fenêtre 1
		frame = CreateFrame("Frame", "NecrosisButtonsConfig1", NecrosisButtonsConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(452)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT")
		
		local FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 45, 80)
		FontString:SetText("1 / 2")

		FontString = frame:CreateFontString("NecrosisButtonsConfig1Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 45, 400)
		
		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisButtonsConfig1, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisButtonsConfig, "BOTTOMRIGHT", 120, 80)

		frame:SetScript("OnClick", function()
			NecrosisButtonsConfig2:Show()
			NecrosisButtonsConfig1:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisButtonsConfig1, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisButtonsConfig, "BOTTOMLEFT", 40, 80)

		frame:SetScript("OnClick", function()
			NecrosisButtonsConfig2:Show()
			NecrosisButtonsConfig1:Hide()
		end)
		
		-- Création de la sous-fenêtre 2
		frame = CreateFrame("Frame", "NecrosisButtonsConfig2", NecrosisButtonsConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(452)
		frame:Hide()
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT")
		
		local FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 45, 80)
		FontString:SetText("2 / 2")

		FontString = frame:CreateFontString("NecrosisButtonsConfig2Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 45, 400)
		
		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisButtonsConfig2, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisButtonsConfig, "BOTTOMRIGHT", 120, 80)

		frame:SetScript("OnClick", function()
			NecrosisButtonsConfig1:Show()
			NecrosisButtonsConfig2:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisButtonsConfig2, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisButtonsConfig, "BOTTOMLEFT", 40, 80)

		frame:SetScript("OnClick", function()
			NecrosisButtonsConfig1:Show()
			NecrosisButtonsConfig2:Hide()
		end)
		
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Sub Menu 1
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Attach or detach the necrosis buttons || Attache ou détache les boutons de Necrosis
		frame = CreateFrame("CheckButton", "NecrosisLockButtons", NecrosisButtonsConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisButtonsConfig, "BOTTOMLEFT", 45, 395)

		frame:SetScript("OnClick", function(self)
			if (self:GetChecked()) then
				NecrosisConfig.NecrosisLockServ = true
				Necrosis:ClearAllPoints()
				Necrosis:ButtonSetup()
				Necrosis:NoDrag()
				if not NecrosisConfig.NoDragAll then
					NecrosisButton:RegisterForDrag("LeftButton")
					NecrosisSpellTimerButton:RegisterForDrag("LeftButton")
				end
			else
				NecrosisConfig.NecrosisLockServ = false
				Necrosis:ClearAllPoints()
				local ButtonName = {
					Necrosis.Warlock_Buttons.fire_stone.f, --"NecrosisFirestoneButton",
					Necrosis.Warlock_Buttons.spell_stone.f, --"NecrosisSpellstoneButton",
					Necrosis.Warlock_Buttons.health_stone.f, --"NecrosisHealthstoneButton",
					Necrosis.Warlock_Buttons.soul_stone.f, --"NecrosisSoulstoneButton",
					Necrosis.Warlock_Buttons.buffs.f, --"NecrosisBuffMenuButton",
					Necrosis.Warlock_Buttons.mounts.f, --"NecrosisMountButton",
					Necrosis.Warlock_Buttons.pets.f, --"NecrosisPetMenuButton",
					Necrosis.Warlock_Buttons.curses.f, --"NecrosisCurseMenuButton"
				}
				local loc = {-121, -87, -53, -17, 17, 53, 87, 121}
				-- Initialize FramePosition table if needed
				if not NecrosisConfig.FramePosition then
					NecrosisConfig.FramePosition = {}
				end
				for i in ipairs(ButtonName) do
					if _G[ButtonName[i]] then
						_G[ButtonName[i]]:SetPoint("CENTER", "UIParent", "CENTER", loc[i], -100)
						NecrosisConfig.FramePosition[ButtonName[i]] = {
							"CENTER",
							"UIParent",
							"CENTER",
							loc[i],
							-100
						}
					end
				end
				Necrosis:Drag()
				NecrosisConfig.NoDragAll = false
				NecrosisButton:RegisterForDrag("LeftButton")
				NecrosisSpellTimerButton:RegisterForDrag("LeftButton")
			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

	-- Affiche ou cache les boutons autour de Necrosis


	-- Groupe 1: Boutons Pierres
	local boutons_pierres = {"HealthStone", "Soulstone", "Firestone", "Spellstone"}
	local pierre_indices = {1, 2, 8, 9}  -- Forever: 1=HS 2=SS 3=sorts 4=monture 5=démons 6=malédictions 7=fragments 8=feu 9=sort
	local firstCheckboxPierres = nil
	local initY_pierres = 340
	for i in ipairs(boutons_pierres) do
		frame = CreateFrame("CheckButton", "NecrosisShow"..boutons_pierres[i], NecrosisButtonsConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisButtonsConfig, "BOTTOMLEFT", 45, initY_pierres - (25 * (i - 1)))
		if i == 1 then
			firstCheckboxPierres = frame
		end

		local globalIndex = pierre_indices[i]
		frame:SetScript("OnClick", function(self)
			if (self:GetChecked()) then
				NecrosisConfig.StonePosition[globalIndex] = math.abs(NecrosisConfig.StonePosition[globalIndex])
			else
				NecrosisConfig.StonePosition[globalIndex] = - math.abs(NecrosisConfig.StonePosition[globalIndex])
			end
			Necrosis:ButtonSetup()
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)
	end

	-- Position header "Boutons Pierres" relative to first checkbox text
		local headerPierres = NecrosisButtonsConfig1:CreateFontString(nil, nil, "GameFontNormalSmall")
		headerPierres:Show()
		headerPierres:ClearAllPoints()
		headerPierres:SetPoint("LEFT", NecrosisButtonsConfig1, "BOTTOMLEFT", 74, 365)
		headerPierres:SetTextColor(1, 0.82, 0)
		headerPierres:SetText(self.Config.Buttons["Boutons Pierres"] or "Stone Buttons")


	-- Groupe 2: Boutons d'Action
	local boutons_action = {"SpellMenu", "Mount", "PetMenu", "CurseMenu", "DestroyShards"}
	local firstCheckboxAction = nil
	local initY_action = 205
	for i in ipairs(boutons_action) do
		frame = CreateFrame("CheckButton", "NecrosisShow"..boutons_action[i], NecrosisButtonsConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisButtonsConfig, "BOTTOMLEFT", 45, initY_action - (25 * (i - 1)))
		if i == 1 then
			firstCheckboxAction = frame
		end

		local globalIndex = i + 2 -- 3 SpellMenu, 4 Mount, 5 PetMenu, 6 CurseMenu, 7 DestroyShards
		frame:SetScript("OnClick", function(self)
			local current = NecrosisConfig.StonePosition[globalIndex] or globalIndex
			if (self:GetChecked()) then
				NecrosisConfig.StonePosition[globalIndex] = math.abs(current)
			else
				NecrosisConfig.StonePosition[globalIndex] = - math.abs(current)
			end

				Necrosis:ButtonSetup()
			end)

			FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
			FontString:Show()
			FontString:ClearAllPoints()
			FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
			FontString:SetTextColor(1, 1, 1)
			frame:SetFontString(FontString)
			if i == 1 then
				firstCheckboxActionText = FontString
			end
		end

	-- Position header "Boutons d'Action" relative to first checkbox text
		local headerAction = NecrosisButtonsConfig1:CreateFontString(nil, nil, "GameFontNormalSmall")
		headerAction:Show()
		headerAction:ClearAllPoints()
		headerAction:SetPoint("LEFT", NecrosisButtonsConfig1, "BOTTOMLEFT", 74, 230)
		headerAction:SetTextColor(1, 0.82, 0)
		headerAction:SetText(self.Config.Buttons["Boutons d'Action"] or "Action Buttons")

		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Sub Menu 2
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- The rotation slider ("NecrosisRotation") lives on the Sphere page only: a second slider with the same global name
		-- on this page replaced the first one's global and confused both (issue #46).
		-- Le slider de rotation n'existe plus que sur la page Sphère (doublon de nom global supprimé).

		-- lets create a hidden frame container for the mount selection buttons
		frame = CreateFrame("Frame", "NecrosisMountsSelectionFrame", NecrosisButtonsConfig2, BackdropTemplateMixin and "BackdropTemplate")
		frame:SetWidth(200);
		frame:SetHeight(75);
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("CENTER", NecrosisGeneralFrame, "CENTER", 0, -25)

		--frame:SetBackdrop({	bgFile 		= "Interface/Tooltips/UI-Tooltip-Background", 
	    --                  edgeFile 	= "Interface/Tooltips/UI-Tooltip-Border", 
	    --                  tile 			= true, tileSize = 16, edgeSize = 16, 
	    --                  insets 		= { left = 4, right = 4, top = 4, bottom = 4 }});
		frame:SetBackdropColor(0,0,0,1);

		-- create the navbar page info text


		
		-- create the left/right mount containers which will hold the selected mounts
		frame = CreateFrame("Button", "NecrosisSelectedMountLeft", NecrosisMountsSelectionFrame)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetWidth(32)
		frame:SetHeight(32)
		frame.Tooltip="Drag and Drop your mount here";

		local texture = frame:CreateTexture("NecrosisSelectedMountLeftTexture", "BACKGROUND")
		texture:SetAllPoints()
		frame.mountTexture = texture

		frame:SetPoint("BOTTOM", NecrosisMountsSelectionFrame, "TOP", -25, 10)
		frame:SetScript("OnEnter", NecrosisCompanionButton_OnEnter)
		frame:SetScript("OnDragStart", nil)
		frame:SetScript("OnReceiveDrag", NecrosisSelectedMountButton_OnReceiveDrag)
		-- Boutons reset
		button = CreateFrame("Button", "ResetMountLeft", NecrosisMountsSelectionFrame,"UIPanelButtonTemplate")
		button:SetText("Reset")
		button:EnableMouse(true)
		button:Show()
		button:ClearAllPoints()
		button:SetPoint("RIGHT", NecrosisSelectedMountLeft, "RIGHT", 70, 0)
		button:SetWidth(70)
        button:SetHeight(17)
		button:SetScript("OnClick", function()
			NecrosisConfig.LeftMount = 23161
			NecrosisInitSelectedMountButton(NecrosisSelectedMountLeft, 23161)
			Necrosis:StoneAttribute("Own")
		end)		
	
		frame = CreateFrame("Button", "NecrosisSelectedMountRight", NecrosisMountsSelectionFrame)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetWidth(32)
		frame:SetHeight(32)

		local texture = frame:CreateTexture("NecrosisSelectedMountRightTexture", "BACKGROUND")
		texture:SetAllPoints()
		frame.mountTexture = texture

		frame:SetPoint("BOTTOM", NecrosisMountsSelectionFrame, "TOP", -25, -25)
		frame:SetScript("OnEnter", NecrosisCompanionButton_OnEnter)
		frame:SetScript("OnDragStart", nil)
		frame:SetScript("OnReceiveDrag", NecrosisSelectedMountButton_OnReceiveDrag)
		-- Boutons reset
		button = CreateFrame("Button", "ResetMountRight", NecrosisMountsSelectionFrame,"UIPanelButtonTemplate")
		button:SetText("Reset")
		button:EnableMouse(true)
		button:Show()
		button:ClearAllPoints()
		button:SetPoint("RIGHT", NecrosisSelectedMountRight, "RIGHT", 70, 0)
		button:SetWidth(70)
        button:SetHeight(17)
		button:SetScript("OnClick", function()
			NecrosisConfig.RightMount = 5784
			NecrosisInitSelectedMountButton(NecrosisSelectedMountRight, 5784)
			Necrosis:StoneAttribute("Own")
		end)
			
		frame = CreateFrame("Button", "NecrosisSelectedMountCtrlLeft", NecrosisMountsSelectionFrame)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetWidth(32)
		frame:SetHeight(32)

		local texture = frame:CreateTexture("NecrosisSelectedMountCtrlLeftTexture", "BACKGROUND")
		texture:SetAllPoints()
		frame.mountTexture = texture

		frame:SetPoint("BOTTOM", NecrosisMountsSelectionFrame, "TOP", -25, -60)
		frame:SetScript("OnEnter", NecrosisCompanionButton_OnEnter)
		frame:SetScript("OnDragStart", nil)
		frame:SetScript("OnReceiveDrag", NecrosisSelectedMountButton_OnReceiveDrag)
	-- Boutons reset
		button = CreateFrame("Button", "ResetMountCtrlLeft", NecrosisMountsSelectionFrame,"UIPanelButtonTemplate")
		button:SetText("Reset")
		button:EnableMouse(true)
		button:Show()
		button:ClearAllPoints()
		button:SetPoint("RIGHT", NecrosisSelectedMountCtrlLeft, "RIGHT", 70, 0)
		button:SetWidth(70)
        button:SetHeight(17)
		button:SetScript("OnClick", function()
			NecrosisConfig.CtrlLeftMount = 23161
			NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlLeft, 23161)
			Necrosis:StoneAttribute("Own")
		end)	

		
		frame = CreateFrame("Button", "NecrosisSelectedMountCtrlRight", NecrosisMountsSelectionFrame)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetWidth(32)
		frame:SetHeight(32)

		local texture = frame:CreateTexture("NecrosisSelectedMountCtrlRightTexture", "BACKGROUND")
		texture:SetAllPoints()
		frame.mountTexture = texture

		frame:SetPoint("BOTTOM", NecrosisMountsSelectionFrame, "TOP", -25, -95)
		frame:SetScript("OnEnter", NecrosisCompanionButton_OnEnter)
		frame:SetScript("OnDragStart", nil)
		frame:SetScript("OnReceiveDrag", NecrosisSelectedMountButton_OnReceiveDrag)
		-- Boutons reset
		button = CreateFrame("Button", "ResetMountCtrlRight", NecrosisMountsSelectionFrame,"UIPanelButtonTemplate")
		button:SetText("Reset")
		button:EnableMouse(true)
		button:Show()
		button:ClearAllPoints()
		button:SetPoint("RIGHT", NecrosisSelectedMountCtrlRight, "RIGHT", 70, 0)
		button:SetWidth(70)
        button:SetHeight(17)
		button:SetScript("OnClick", function()
			NecrosisConfig.CtrlRightMount = 23161
			NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlRight, 23161)
			Necrosis:StoneAttribute("Own")
		end)
		
		--Text Frame/button Mount
		local FontString = frame:CreateFontString("NecrosisChooseMountsText", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", NecrosisMountsSelectionFrame, "TOP", 0, 50)
		FontString:SetTextColor(1, 1, 1)
		-- Localized (Locales key MOUNTS_HELP), enUS fallback || Texte traduit (clé MOUNTS_HELP), repli anglais
		FontString:SetWidth(300) -- wrap the longer localized help text inside the page
		FontString:SetJustifyH("CENTER")
		FontString:SetText(NecrosisMountsL("MOUNTS_HELP", "Select your mounts: drag a mount from your collection onto a slot to bind it."))
		
		local FontString = frame:CreateFontString("NecrosisLeftMountText", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("RIGHT", NecrosisSelectedMountLeft, "LEFT", -10, 0)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText(self.Config.Buttons["Monture - Clic gauche"])

		local FontString = frame:CreateFontString("NecrosisRightMountText", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("RIGHT", NecrosisSelectedMountRight, "LEFT", -10, 0)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText(self.Config.Buttons["Monture - Clic droit"])
		
		local FontString = frame:CreateFontString("NecrosisCtrlLeftMountText", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("RIGHT", NecrosisSelectedMountCtrlLeft, "LEFT", -10, 0)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText(self.Config.Buttons["Monture - Ctrl+Clic gauche"])

		local FontString = frame:CreateFontString("NecrosisCtrlRightMountText", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("RIGHT", NecrosisSelectedMountCtrlRight, "LEFT", -10, 0)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText(self.Config.Buttons["Monture - Ctrl+Clic droit"])

		-- Add button to open Collections/Mounts interface || Bouton pour ouvrir l'interface Collections/Montures
		local collectionsButton = CreateFrame("Button", "NecrosisOpenCollectionsButton", NecrosisMountsSelectionFrame)
		collectionsButton:EnableMouse(true)
		collectionsButton:Show()
		collectionsButton:ClearAllPoints()
		collectionsButton:SetPoint("LEFT", NecrosisChooseMountsText, "RIGHT", 10, 0)
		collectionsButton:SetWidth(32)
		collectionsButton:SetHeight(32)

		-- Set texture from spell 150544 (Summon Random Favorite Mount)
		local texture = collectionsButton:CreateTexture("NecrosisOpenCollectionsButtonTexture", "BACKGROUND")
		texture:SetAllPoints()
		texture:SetTexture(C_Spell.GetSpellTexture(150544))
		collectionsButton.texture = texture

		-- Get locale for tooltip (stored as upvalue for OnEnter access)
		local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
		local tooltipText = L and L["OPEN_COLLECTIONS"] or "Open Collections"

		collectionsButton:SetScript("OnClick", function()
			-- Open Collections Journal
			if ToggleCollectionsJournal then
				ToggleCollectionsJournal(2)  -- 2 = Mounts tab
			else
				-- Fallback
				CollectionsJournal_LoadUI()
				if CollectionsJournalFrame then
					ShowUIPanel(CollectionsJournalFrame)
					if CollectionsJournalFrame.tabGroup then
						CollectionsJournalFrame.tabGroup:SelectTab("mounts")
					end
				end
			end
		end)

		-- Add tooltip
		collectionsButton:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(tooltipText)
		end)
		collectionsButton:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
	end
	
	-- the frame is created, so set some defaults
	-- NecrosisMountsSelectionFrame.idMount = GetCompanionInfo("MOUNT", 1); //TODO broke ? 
	--   SetCompanionInfo is a API add in game on WOTLK
	-- set to 1st page
	--Necrosis:SetCompanionPage(0)

	-- make sure our mount buttons are updated
	
	
	-- the spellID's (not creatureID's) for the selected left & right mounts are stored in savedvariables
	-- if nothing is specified (empty / reset config) then use felsteed (5784) and dreadsteed (23161) as the default spellids
	
	--print("mounts ",NecrosisConfig.LeftMount,NecrosisConfig.RightMount)
	
	if (NecrosisConfig.LeftMount) then
		NecrosisInitSelectedMountButton(NecrosisSelectedMountLeft, NecrosisConfig.LeftMount);
	else
		NecrosisInitSelectedMountButton(NecrosisSelectedMountLeft, 5784);
	end
	
	if (NecrosisConfig.RightMount) then
		NecrosisInitSelectedMountButton(NecrosisSelectedMountRight, NecrosisConfig.RightMount);
	else
		NecrosisInitSelectedMountButton(NecrosisSelectedMountRight, 23161);
	end

	if (NecrosisConfig.CtrlLeftMount) then
		NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlLeft, NecrosisConfig.CtrlLeftMount);
	else
		NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlLeft, 23161);
	end

	if (NecrosisConfig.CtrlRightMount) then
		NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlRight, NecrosisConfig.CtrlRightMount);
	else
		NecrosisInitSelectedMountButton(NecrosisSelectedMountCtrlRight, 23161);
	end

	--Set the value save in savedvariables
	
	
	if NecrosisConfig.LeftMount ==23161 or NecrosisConfig.LeftMount ==5784  or NecrosisConfig.LeftMount == nil then
	LM = 132238
	else
	local _, _, _, _, _, _, _, _, _, _, icon = C_MountJournal.GetMountInfoExtraByID(NecrosisConfig.LeftMount)
	LM = icon or 132238
	end
	
	
	if NecrosisConfig.RightMount ==23161 or NecrosisConfig.RightMount ==5784 or NecrosisConfig.RightMount == nil then
	RM = 132238
	else
	local _, _, _, _, _, _, _, _, _, _, icon = C_MountJournal.GetMountInfoExtraByID(NecrosisConfig.RightMount)
	RM = icon or 132238
	end
	
	
	if NecrosisConfig.CtrlLeftMount ==23161 or NecrosisConfig.CtrlLeftMount ==5784 or NecrosisConfig.CtrlLeftMount == nil then
	CTRL_LM = 132238
	else
	local _, _, _, _, _, _, _, _, _, _, icon = C_MountJournal.GetMountInfoExtraByID(NecrosisConfig.CtrlLeftMount)
	CTRL_LM = icon or 132238
	end
	
	
	if NecrosisConfig.CtrlRightMount ==23161 or NecrosisConfig.CtrlRightMount ==5784 or NecrosisConfig.CtrlRightMount == nil then
	CTRL_RM = 132238
	else
	local _, _, _, _, _, _, _, _, _, _, icon = C_MountJournal.GetMountInfoExtraByID(NecrosisConfig.CtrlRightMount)
	CTRL_RM = icon or 132238
	end
	
	Necrosis:UpdateMountButtons()
	--print(LM,RM,CTRL_LM,CTRL_RM)
	
	NecrosisSelectedMountLeft.mountTexture:SetTexture(LM)
	NecrosisSelectedMountRight.mountTexture:SetTexture(RM)
	NecrosisSelectedMountCtrlLeft.mountTexture:SetTexture(CTRL_LM)
	NecrosisSelectedMountCtrlRight.mountTexture:SetTexture(CTRL_RM)
	
	if NecrosisRotation then NecrosisRotation:SetValue(NecrosisConfig.NecrosisAngle) end
	NecrosisLockButtons:SetChecked(NecrosisConfig.NecrosisLockServ)


	local boutons = {"HealthStone", "Soulstone", "SpellMenu", "Mount", "PetMenu", "CurseMenu"}
	for i in ipairs(boutons) do
		_G["NecrosisShow"..boutons[i]]:SetChecked(NecrosisConfig.StonePosition[i] > 0)
		_G["NecrosisShow"..boutons[i]]:SetText(self.Config.Buttons.Name[i])
	end

	-- Firestone and Spellstone (8th and 9th entries)
	local StoneLbl = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
	for _, stone in ipairs({ {"Firestone", 8, "SHOW_FIRE_STONE"}, {"Spellstone", 9, "SHOW_SPELL_STONE"} }) do
		local check = _G["NecrosisShow"..stone[1]]
		check:SetChecked((NecrosisConfig.StonePosition[stone[2]] or stone[2]) > 0)
		check:SetText((StoneLbl and StoneLbl[stone[3]]) or ("Show "..stone[1].." button"))
	end

	-- Destroy Shards button (7th entry, ported from the Anniversary version, issue #46)
	if NecrosisShowDestroyShards then
		NecrosisShowDestroyShards:SetChecked((NecrosisConfig.StonePosition[7] or 7) > 0)
		local Lbl = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
		NecrosisShowDestroyShards:SetText((Lbl and Lbl["SHOW_DESTROY_SHARDS"]) or "Show Destroy Shards button")
	end

	NecrosisButtonsConfig1Text:SetText(self.Config.Buttons["Choix des boutons a afficher"])
	-- Page 2 holds the mounts selection, not general options (issue #46)
	NecrosisButtonsConfig2Text:SetText(NecrosisMountsL("MOUNTS_PAGE_TITLE", self.Config.Menus["Options Generales"]))
	for _, slot in ipairs({"NecrosisSelectedMountLeft", "NecrosisSelectedMountRight", "NecrosisSelectedMountCtrlLeft", "NecrosisSelectedMountCtrlRight"}) do
		if _G[slot] then _G[slot].Tooltip = NecrosisMountsL("MOUNTS_SLOT_TIP", "Drag and drop a mount here.") end
	end
	if NecrosisRotationText then NecrosisRotationText:SetText(self.Config.Buttons["Rotation des boutons"]) end
	NecrosisLockButtons:SetText(self.Config.Buttons["Fixer les boutons autour de la sphere"])

	-- Ensure we start on page 2 (mount management)
	NecrosisButtonsConfig1:Hide()
	NecrosisButtonsConfig2:Show()

	local frame = _G["NecrosisButtonsConfig"]
	frame:Show()
end

------------------------------------------------------------------------------------------------------
-- MOUNT FUNCTIONS
------------------------------------------------------------------------------------------------------
function Necrosis:SetCompanionPage(num)
	NecrosisMountsSelectionFrame.pageMount = num;
	
	num = num + 1;	--For easier usage
	-- local maxpage = ceil(GetNumCompanions("MOUNT")/NECROSIS_COMPANIONS_PER_PAGE);
	local maxpage = 1 

	NecrosisCompanionPageNumber:SetFormattedText(NECROSIS_PAGE_NUMBER, num, maxpage);
	
	if ( num <= 1 ) then
		NecrosisCompanionPrevButton:Disable();
	else
		NecrosisCompanionPrevButton:Enable();
	end
	
	if ( num >= maxpage ) then
		NecrosisCompanionNextButton:Disable();
	else
		NecrosisCompanionNextButton:Enable();
	end
	
	Necrosis:UpdateMountButtons();
	--PetPaperDollFrame_UpdateCompanionCooldowns();
end

function Necrosis:UpdateMountButtons()
	local button, iconTexture, id;
	local creatureID, creatureName, spellID, icon, active;
	local offset, selected;

	offset = (NecrosisMountsSelectionFrame.pageMount or 0)*NECROSIS_COMPANIONS_PER_PAGE;
	
	selected = FindCompanionIndex(NecrosisMountsSelectionFrame.idMount);
	
	
	if ( selected > 0 ) then
		creatureID, creatureName, spellID, icon, active = GetCompanionInfo("MOUNT", selected);

	end
end

function FindCompanionIndex(creatureID, mode)
	return 0
end


function NecrosisCompanionButton_OnDrag(self)
	local offset = (NecrosisMountsSelectionFrame.pageMount or 0) * NECROSIS_COMPANIONS_PER_PAGE;
	local dragged = self:GetID() + offset;
	PickupCompanion("MOUNT", dragged );
end

function NecrosisCompanionButton_OnEnter(self)
	if ( GetCVar("UberTooltips") == "1" ) then
		GameTooltip_SetDefaultAnchor(GameTooltip, self);
	else
		GameTooltip:SetOwner(self, "ANCHOR_LEFT");
	end

	if (self.spellID) then
		if ( GameTooltip:SetHyperlink("spell:"..self.spellID) ) then
			self.UpdateTooltip = NecrosisCompanionButton_OnEnter;
		else
			self.UpdateTooltip = nil;
		end
	elseif self.Tooltip then
		GameTooltip:SetText(self.Tooltip, 1, 1, 1, 1, true)
	end
	GameTooltip:Show()
end


function isMount(self)
	
	

	if self then
	
	local itemName, itemLink, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount,itemEquipLoc, itemTexture, sellPrice, classID, subclassID, bindType, expacID, setID, isCraftingReagent
    = GetItemInfo(self) 
	
	
	local spellName, spellID = GetItemSpell(self)
	
	if classID == 15 then -- == Test is Mout
		if  subclassID == 5 then
			return true
		else
			return false
			
		end
		return false
	else
	return false
	end
	
	end
end

function NecrosisSelectedMountButton_OnReceiveDrag(self)
	local dragType, mountID = GetCursorInfo()

	if dragType == "mount" then
		local mountInfo = {C_MountJournal.GetMountInfoByID(mountID)}

		if mountInfo[12] then  -- mountID valid
			local button = _G[self:GetName()]
			local mountName = mountInfo[1]
			local icon = mountInfo[3]  -- texture FileID

			-- Get extra mount info to find spellID
			local extraInfo = {C_MountJournal.GetMountInfoExtraByID(mountID)}
			local spellID = extraInfo[11]  -- spellID is at position 11 in GetMountInfoExtraByID

			-- Store spellID (not mountID) to the appropriate config slot
			if button == NecrosisSelectedMountLeft then
				NecrosisConfig.LeftMount = mountID
			elseif button == NecrosisSelectedMountRight then
				NecrosisConfig.RightMount = mountID
			elseif button == NecrosisSelectedMountCtrlLeft then
				NecrosisConfig.CtrlLeftMount = mountID
			elseif button == NecrosisSelectedMountCtrlRight then
				NecrosisConfig.CtrlRightMount = mountID
			end

			-- Update button texture
			if icon then
				button:SetNormalTexture(icon)
				button:Enable()
			else
				button:Disable()
			end

			-- Update mount button and keybindings
			Necrosis:StoneAttribute("Own")
		end
	end

	ClearCursor()
end

function NecrosisInitSelectedMountButton(button, id)
	if id then
		local mountInfo = {C_MountJournal.GetMountInfoByID(id)}

		if mountInfo[12] then  -- Valid mountID
			local icon = mountInfo[3]  -- texture FileID

			if icon then
				-- Use SetNormalTexture with FileID format
				button:SetNormalTexture(icon)
				button:Enable()
			else
				button:Disable()
			end
		end
	end
end

-- A11: on Forever the warlock steeds are SPELLS (5784 / 23161), not mount journal entries.
-- A11 : les destriers du demoniste sont des SORTS, ils passent par les attributs securises du bouton.
local MOUNT_SLOTS = {
	{key = "LeftMount",      prefix = "",      suffix = "1", label = "Clic gauche"},
	{key = "RightMount",     prefix = "",      suffix = "2", label = "Clic droit"},
	{key = "CtrlLeftMount",  prefix = "ctrl-", suffix = "1", label = "Ctrl+Gauche"},
	{key = "CtrlRightMount", prefix = "ctrl-", suffix = "2", label = "Ctrl+Droit"},
}

local function GetJournalMount(id)
	if not id or id == 5784 or id == 23161 then return nil end
	if not (C_MountJournal and C_MountJournal.GetMountInfoByID) then return nil end
	local name, _, icon, _, isUsable = C_MountJournal.GetMountInfoByID(id)
	if name then return name, icon, isUsable end
end

-- Returns the steed spell to cast for a slot, or nil if no steed is known yet
local function GetSteed(slot)
	local felsteed = IsPlayerSpell(5784) and 5784
	local dreadsteed = IsPlayerSpell(23161) and 23161
	local wanted = NecrosisConfig[slot.key]
	if wanted == 5784 and felsteed then return felsteed end
	if wanted == 23161 and dreadsteed then return dreadsteed end
	-- default: right click keeps the 60% steed, the others take the best one
	if slot.key == "RightMount" and felsteed then return felsteed end
	return dreadsteed or felsteed or nil
end

function Necrosis:MountAttribute(f)
	if not f or InCombatLockdown() then return end
	for _, slot in ipairs(MOUNT_SLOTS) do
		local typeAttr = slot.prefix.."type"..slot.suffix
		local macroAttr = slot.prefix.."macrotext"..slot.suffix
		local spellID = not GetJournalMount(NecrosisConfig[slot.key]) and GetSteed(slot)
		if spellID then
			-- cast when on foot, dismount when already mounted
			f:SetAttribute(macroAttr, "/cast [nomounted] "..C_Spell.GetSpellName(spellID).."\n/dismount [mounted]")
			f:SetAttribute(typeAttr, "macro")
		else
			f:SetAttribute(typeAttr, nil)
			f:SetAttribute(macroAttr, nil)
		end
	end
end

function NecrosisMountButton_OnEnter(self)
	if not GameTooltip:IsOwned(self) then
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
	end

	GameTooltip:ClearLines()
	GameTooltip:AddLine(Necrosis.Config.Buttons["Montures"] or "Mounts", 1, 1, 1)
	GameTooltip:AddLine(" ")

	for _, slot in ipairs(MOUNT_SLOTS) do
		local name, icon = GetJournalMount(NecrosisConfig[slot.key])
		if not name then
			local spellID = GetSteed(slot)
			if spellID then
				name, icon = C_Spell.GetSpellName(spellID), C_Spell.GetSpellTexture(spellID)
			end
		end
		local text = "|cff00ff00"..slot.label..":|r "..(name or "-")
		if icon then
			text = CreateTextureMarkup(icon, 16, 16, 16, 16, 0, 1, 0, 1).." "..text
		end
		GameTooltip:AddLine(text, 1, 1, 1)
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine("|cffffaa00Clic central:|r Config + Collection", 1, 1, 1)

	GameTooltip:Show()
end

function NecrosisMountButton_OnLeave(self)
	GameTooltip:Hide()
end

-- PostClick: the steed spells are already handled by the secure attributes above;
-- here only the configuration (middle click) and the mount journal entries.
function NecrosisMountButton_OnClick(self, button)
	if button == "MiddleButton" then
		-- Middle-click: Open mount configuration and collection
		Necrosis:OpenConfigPanel()
		Necrosis:SetPanel(3)
		if ToggleCollectionsJournal then ToggleCollectionsJournal(1) end
		return
	end

	for _, slot in ipairs(MOUNT_SLOTS) do
		local ctrl = slot.prefix == "ctrl-"
		local left = slot.suffix == "1"
		if ctrl == (IsControlKeyDown() and true or false) and left == (button == "LeftButton") then
			local _, _, isUsable = GetJournalMount(NecrosisConfig[slot.key])
			if isUsable then
				C_MountJournal.SummonByID(NecrosisConfig[slot.key])
			end
			return
		end
	end
end
