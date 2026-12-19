-- Forever (issue #46): ShowUIPanel/HideUIPanel on the options pages went through Blizzard's panel manager (taint,
-- ADDON_ACTION_FORBIDDEN) and could leave several pages displayed at once. Plain Show/Hide is enough for these
-- unprotected frames.
-- Forever : Show/Hide simples à la place de ShowUIPanel/HideUIPanel (pages d'options superposées, erreurs de taint).
local function Necrosis_ShowFrame(f)
	if f and not (InCombatLockdown() and f:IsProtected()) then f:Show() end
end
local function Necrosis_HideFrame(f)
	if f and not (InCombatLockdown() and f:IsProtected()) then f:Hide() end
end
-- Title of an options page; the reminder page is not in Config.Panel || Titre d'une page
local function Necrosis_PanelTitle(id)
	if id == 8 then
		local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
		return L["CONFIG_REMINDER"]
	end
	return Necrosis.Config.Panel[id]
end

--[[
    Necrosis
    Copyright (C) - copyright file included in this release
--]]

--print("|cFFFFFF00[LOADED] Panel.lua is loading|r")

-- On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)


------------------------------------------------------------------------------------------------------
-- CRÉATION ET INVOCATION DU PANNEAU DE CONFIGURATION
------------------------------------------------------------------------------------------------------

-- Ouverture du cadre des menus des options
function Necrosis:OpenConfigPanel()
	PlaySound(SOUNDKIT.UT_QUESTLOG_OPEN or 4384)

	-- On affiche les messages d'aide
	if self.ChatMessage.Help[1] then
		for i = 1, #self.ChatMessage.Help, 1 do
			self:Msg(self.ChatMessage.Help[i], "USER")
		end
	end
    local me = self
	local frame = _G["NecrosisGeneralFrame"]
	-- Si la fenêtre n'existe pas, on la crée
	if not frame then
		frame = CreateFrame("Frame", "NecrosisGeneralFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")

		-- Définition de ses attributs
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:SetToplevel(true)
		frame:SetWidth(512)
		frame:SetHeight(512)
		frame:Show()
		frame:ClearAllPoints()
		if NecrosisConfig and NecrosisConfig.FramePosition and NecrosisConfig.FramePosition.NecrosisGeneralFrame then
			frame:SetPoint(
				NecrosisConfig.FramePosition["NecrosisGeneralFrame"][1],
				NecrosisConfig.FramePosition["NecrosisGeneralFrame"][2],
				NecrosisConfig.FramePosition["NecrosisGeneralFrame"][3],
				NecrosisConfig.FramePosition["NecrosisGeneralFrame"][4],
				NecrosisConfig.FramePosition["NecrosisGeneralFrame"][5]
			)
		else
			frame:SetPoint("TOPLEFT", 100, -100)
		end

		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnMouseUp", function(self) Necrosis:OnDragStop(self) end)
		frame:SetScript("OnDragStart", function(self) Necrosis:OnDragStart(self) end)
		frame:SetScript("OnDragStop", function(self) Necrosis:OnDragStop(self) end)

		-- Texture en haut à gauche : icone
		--local texture = frame:CreateTexture("NecrosisGeneralIcon", "BACKGROUND")
		--texture:SetWidth(60)
		--texture:SetHeight(60)
		--texture:SetTexture("Interface\\AddOns\\Necrosis\\XML\\Interface\\Spellbook-Icon")
		--texture:Show()
		--texture:ClearAllPoints()
		--texture:SetPoint("TOPLEFT", 10, -10)

		-- Textures du cadre
		texture = frame:CreateTexture(nil, "BORDER")
		texture:SetWidth(256)
		texture:SetHeight(frame:GetHeight()/2) -- BLP format need proportion 1:1 or 2:1-1:2
		texture:SetTexture("Interface\\AddOns\\Necrosis\\XML\\Interface\\UI-Character-General-TopLeft.blp")
		texture:Show()
		texture:ClearAllPoints()
		texture:SetPoint("TOPLEFT")

		texture = frame:CreateTexture(nil, "BORDER")
		texture:SetWidth(256)
		texture:SetHeight(frame:GetHeight()/2)
		texture:SetTexture("Interface\\AddOns\\Necrosis\\XML\\Interface\\UI-Character-General-TopRight.blp")
		texture:Show()
		texture:ClearAllPoints()
		texture:SetPoint("TOPRIGHT")

		texture = frame:CreateTexture(nil, "BORDER")
		texture:SetWidth(256)
		texture:SetHeight(frame:GetHeight()/2)
		texture:SetTexture("Interface\\AddOns\\Necrosis\\XML\\Interface\\UI-Character-General-BottomLeft.blp")
		texture:Show()
		texture:ClearAllPoints()
		texture:SetPoint("BOTTOMLEFT")

		texture = frame:CreateTexture(nil, "BORDER")
		texture:SetWidth(256)
		texture:SetHeight(frame:GetHeight()/2)
		texture:SetTexture("Interface\\AddOns\\Necrosis\\XML\\Interface\\UI-Character-General-BottomRight.blp")
		texture:Show()
		texture:ClearAllPoints()
		texture:SetPoint("BOTTOMRIGHT")
		
		

		-- Texte du titre
		local FontString = frame:CreateFontString(nil, nil, "GameFontNormal")
		FontString:SetTextColor(255, 255, 0)
		FontString:SetText(self.Data.Label)
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("CENTER", 0, 210)
--[[
		-- Crédits
		FontString = frame:CreateFontString(nil, nil, "GameFontNormal")
		FontString:SetTextColor(1, 0.8, 0)
		FontString:SetText("Developed by Lomig & Tarcalion")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("TOP", 0, -48)
--]]
		-- Sous Titre de section haut de la page
		FontString = frame:CreateFontString("NecrosisGeneralPageText", nil, "GameFontNormal")
		FontString:SetTextColor(1, 0.8, 0)
		FontString:SetWidth(250) -- 102
		FontString:SetHeight(0)
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("TOP", 0, -55)

		-- Bouton de fermeture de la fenêtre
		frame = CreateFrame("Button", "NecrosisGeneralCloseButton", NecrosisGeneralFrame, "UIPanelCloseButton")
		frame:ClearAllPoints()
		frame:SetPoint("CENTER", "NecrosisGeneralFrame", "TOPRIGHT",-32,-32)

		-- Premier onglet du panneau de configuration
		frame = CreateFrame("CheckButton", "NecrosisGeneralTab1", NecrosisGeneralFrame)
		frame:SetWidth(32)
		frame:SetHeight(32)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", "NecrosisGeneralFrame", "TOPRIGHT", -18, -90)

		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(me.Config.Panel[1])
		end)
		frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
		frame:SetScript("OnClick", function() Necrosis:SetPanel(1) end)


		texture = frame:CreateTexture(nil, "BACKGROUND")
		texture:SetWidth(64)
		texture:SetHeight(64)
		texture:SetTexture("Interface\\SpellBook\\SpellBook-SkillLineTab")
		texture:Show()
		texture:ClearAllPoints()
		texture:SetPoint("TOPLEFT", -3, 11)

		frame:SetNormalTexture("Interface\\Icons\\Ability_Creature_Cursed_03")
		frame:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
		frame:GetHighlightTexture():SetBlendMode("ADD")
		frame:SetCheckedTexture("Interface\\Buttons\\CheckButtonHilight")
		frame:GetCheckedTexture():SetBlendMode("ADD")

		-- Autres onglets
		local tex = {
			"INV_Misc_Gem_Amethyst_02",
			"Trade_Engineering",
			"INV_Wand_1H_Stratholme_D_02",
			"Spell_Nature_TimeStop",
			"Ability_Creature_Disease_05",
		"Spell_Demonic_Summon_Infernal",  -- SummonQueue
		"INV_Misc_PocketWatch_01",  -- Reminders
			--"spell_fire_playingwithfire",
		}
	 
		for i in ipairs(tex) do
			frame = CreateFrame("CheckButton", "NecrosisGeneralTab"..(i + 1), NecrosisGeneralFrame)
			frame:SetWidth(32)
			frame:SetHeight(32)
			frame:Show()
			frame:ClearAllPoints()
			frame:SetPoint("TOPLEFT", "NecrosisGeneralTab"..i, "BOTTOMLEFT", 0, -17)
			
			frame:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				
				GameTooltip:SetText(Necrosis_PanelTitle(i + 1))
			end)
			frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
			frame:SetScript("OnClick", function() Necrosis:SetPanel(i + 1) end)


			texture = frame:CreateTexture(nil, "BACKGROUND")
			texture:SetWidth(64)
			texture:SetHeight(64)
			texture:SetTexture("Interface\\SpellBook\\SpellBook-SkillLineTab")
			texture:Show()
			texture:ClearAllPoints()
			texture:SetPoint("TOPLEFT", -3, 11)

			-- Use custom SummonQueue icon for the 7th tab
		if i == 6 then
			frame:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\SummonQueue-Icon.png")
		else
			frame:SetNormalTexture("Interface\\Icons\\"..tex[i])
		end
			frame:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
			frame:GetHighlightTexture():SetBlendMode("ADD")
			frame:SetCheckedTexture("Interface\\Buttons\\CheckButtonHilight")
			frame:GetCheckedTexture():SetBlendMode("ADD")
		end

		self:SetPanel(1)
	else

		if frame:IsVisible() then
			frame:Hide()
		else
			frame:Show()
		end
	end
end


------------------------------------------------------------------------------------------------------
-- FONCTIONS LIÉES AU PANNEAU DE CONFIGURATION
------------------------------------------------------------------------------------------------------

-- Function to display different pages of the control panel || Fonction permettant l'affichage des différentes pages du panneau de configuration
function Necrosis:SetPanel(PanelID)
	local TabName
	for index=1, 8, 1 do -- index a ajuster en focntion
		TabName = _G["NecrosisGeneralTab"..index]
		if index == PanelID then
			TabName:SetChecked(1)
		else
			TabName:SetChecked(nil)
		end
	end
	NecrosisGeneralPageText:SetText(Necrosis_PanelTitle(PanelID))
	if PanelID == 8 then
		for _, name in ipairs({"Messages", "Sphere", "Buttons", "Menus", "Timers", "Misc", "SummonQueue"}) do
			Necrosis_HideFrame(_G["Necrosis"..name.."Config"])
		end
		self:SetReminderConfig()
		return
	end
	Necrosis_HideFrame(NecrosisReminderConfig)
	if PanelID == 1 then
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)

		self:SetMessagesConfig()
	elseif PanelID == 2 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		self:SetSphereConfig()
	elseif PanelID == 3 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		self:SetButtonsConfig()
	elseif PanelID == 4 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		self:SetMenusConfig()
	elseif PanelID == 5 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		self:SetTimersConfig()
	elseif PanelID == 6 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisSummonQueueConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		self:SetMiscConfig()
	elseif PanelID == 7 then
		Necrosis_HideFrame(NecrosisMessagesConfig)
		Necrosis_HideFrame(NecrosisSphereConfig)
		Necrosis_HideFrame(NecrosisButtonsConfig)
		Necrosis_HideFrame(NecrosisMenusConfig)
		Necrosis_HideFrame(NecrosisTimersConfig)
		Necrosis_HideFrame(NecrosisMiscConfig)
		--Necrosis_HideFrame(NecrosisOverlayConfig)
		if self.SetSummonQueueConfig then
			self:SetSummonQueueConfig()
		else
			-- Fallback: Create a simple placeholder frame
			if not _G["NecrosisSummonQueueConfig"] then
				local frame = CreateFrame("Frame", "NecrosisSummonQueueConfig", NecrosisGeneralFrame)
				frame:SetFrameStrata("DIALOG")
				frame:SetMovable(false)
				frame:EnableMouse(true)
				frame:SetWidth(350)
				frame:SetHeight(452)
				frame:Show()
				frame:ClearAllPoints()
				frame:SetPoint("BOTTOMLEFT")

				local text = frame:CreateFontString(nil, nil, "GameFontNormal")
				text:SetPoint("CENTER")
				text:SetText("SummonQueue Configuration\n(Options-SummonQueue.lua not loaded)")
				text:Show()
			end
			NecrosisSummonQueueConfig:Show()
		end
	end
end
