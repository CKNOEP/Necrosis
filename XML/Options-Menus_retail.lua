--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

-- On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)


------------------------------------------------------------------------------------------------------
-- CREATION DE LA FRAME DES OPTIONS
------------------------------------------------------------------------------------------------------
-- A18: hovering a menu slider shows the menu to see the change, leaving it closes it again
-- (only a menu opened by the preview is closed; nothing can be shown or hidden in combat)
-- A18 : le survol d'un curseur affiche le menu, la sortie le referme
local function PreviewMenu(f, open)
	if InCombatLockdown() then return end
	f.necPreviewWanted = open
	local kids = {f:GetChildren()}
	if open then
		for _, kid in ipairs(kids) do
			if kid:IsShown() then return end -- already open: leave it alone
		end
		f.necPreviewOpened = true
		for _, kid in ipairs(kids) do kid:Show() end
	elseif f.necPreviewOpened then
		-- the cursor may leave the slider while it is being dragged: wait for the button release
		if IsMouseButtonDown("LeftButton") then
			C_Timer.After(0.2, function()
				if not f.necPreviewWanted then PreviewMenu(f, false) end
			end)
			return
		end
		f.necPreviewOpened = false
		for _, kid in ipairs(kids) do kid:Hide() end
	end
end

local function SetState(f, state)
	if not f then return end
	if Necrosis.HasMenuSpacing then -- Forever secure menus: the "state" attribute no longer opens them
		PreviewMenu(f, state == "Bloque" and not NecrosisConfig.BlockedMenu)
	else
		f:SetAttribute("state", state)
	end
end
function Necrosis:SetMenusConfig()

	local frame = _G["NecrosisMenusConfig"]
	if not frame then
		-- Création de la fenêtre
		frame = CreateFrame("Frame", "NecrosisMenusConfig", NecrosisGeneralFrame)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(600)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT")

		-- Création de la sous-fenêtre 1
		frame = CreateFrame("Frame", "NecrosisMenusConfig1", NecrosisMenusConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(600)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetAllPoints(NecrosisMenusConfig)

		local FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 90, 95)
		FontString:SetText("1 / 4")

		FontString = frame:CreateFontString("NecrosisMenusConfig1Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 50, 400)

		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisMenusConfig1, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig1, "BOTTOMRIGHT", 120, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig2:Show()
			NecrosisMenusConfig1:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisMenusConfig1, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig1, "BOTTOMLEFT", 40, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig4:Show()
			NecrosisMenusConfig1:Hide()
		end)

		-- Création de la sous-fenêtre 2
		frame = CreateFrame("Frame", "NecrosisMenusConfig2", NecrosisMenusConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(600)
		frame:Hide()
		frame:ClearAllPoints()
		frame:SetAllPoints(NecrosisMenusConfig)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 90, 95)
		FontString:SetText("2 / 4")

		FontString = frame:CreateFontString("NecrosisMenusConfig2Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 50, 400)

		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisMenusConfig2, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig2, "BOTTOMRIGHT", 120, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig3:Show()
			NecrosisMenusConfig2:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisMenusConfig2, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig2, "BOTTOMLEFT", 40, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig1:Show()
			NecrosisMenusConfig2:Hide()
		end)

		-- Création de la sous-fenêtre 3
		frame = CreateFrame("Frame", "NecrosisMenusConfig3", NecrosisMenusConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(600)
		frame:Hide()
		frame:ClearAllPoints()
		frame:SetAllPoints(NecrosisMenusConfig)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 90, 95)
		FontString:SetText("3 / 4")

		FontString = frame:CreateFontString("NecrosisMenusConfig3Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 50, 400)

		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisMenusConfig3, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig3, "BOTTOMRIGHT", 120, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig4:Show()
			NecrosisMenusConfig3:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisMenusConfig3, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 40, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig2:Show()
			NecrosisMenusConfig3:Hide()
		end)

		-- Création de la sous-fenêtre 4
		frame = CreateFrame("Frame", "NecrosisMenusConfig4", NecrosisMenusConfig)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(600)
		frame:Hide()
		frame:ClearAllPoints()
		frame:SetAllPoints(NecrosisMenusConfig)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 90, 95)
		FontString:SetText("4 / 4")

		FontString = frame:CreateFontString("NecrosisMenusConfig4Text", nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("BOTTOM", frame, "BOTTOM", 50, 400)

		-- Boutons
		frame = CreateFrame("Button", nil, NecrosisMenusConfig4, "UIPanelButtonTemplate")
		frame:SetText(">>>")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig4, "BOTTOMRIGHT", 120, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig1:Show()
			NecrosisMenusConfig4:Hide()
		end)

		frame = CreateFrame("Button", nil, NecrosisMenusConfig4, "UIPanelButtonTemplate")
		frame:SetText("<<<")
		frame:EnableMouse(true)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 40, 100)

		frame:SetScript("OnClick", function()
			NecrosisMenusConfig3:Show()
			NecrosisMenusConfig4:Hide()
		end)

		-- Afficher les menus en permanence
		frame = CreateFrame("CheckButton", "NecrosisBlockedMenu", NecrosisMenusConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig, "BOTTOMLEFT", 25, 350)

		frame:SetScript("OnClick", function(self)
			NecrosisConfig.BlockedMenu = self:GetChecked()
			if NecrosisConfig.BlockedMenu then
				local s = "Bloque"
				SetState(_G[Necrosis.Warlock_Buttons.pets.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.buffs.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.curses.f], s)
				NecrosisAutoMenu:Disable()
				NecrosisCloseMenu:Disable()
			else
				local s = "Ferme"
				SetState(_G[Necrosis.Warlock_Buttons.pets.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.buffs.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.curses.f], s)
				NecrosisAutoMenu:Enable()
				NecrosisCloseMenu:Enable()
			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

		-- Afficher les menus en combat
		frame = CreateFrame("CheckButton", "NecrosisAutoMenu", NecrosisMenusConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig1, "BOTTOMLEFT", 25, 325)

		frame:SetScript("OnClick", function(self)
			NecrosisConfig.AutomaticMenu = self:GetChecked()
			if not NecrosisConfig.AutomaticMenu then
				local s = "Ferme"
				SetState(_G[Necrosis.Warlock_Buttons.pets.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.buffs.f], s)
				SetState(_G[Necrosis.Warlock_Buttons.curses.f], s)
			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)
		--frame:SetDisabledTextColor(0.75, 0.75, 0.75)

		-- Cacher les menus sur un click
		-- Hide the spells not learned yet instead of greying them out || Masquer les sorts non appris au lieu de les griser
		if Necrosis.HasHideUnlearned then -- Forever only
			local hideBox = CreateFrame("CheckButton", "NecrosisHideUnlearned", NecrosisMenusConfig1, "UICheckButtonTemplate")
			hideBox:SetSize(24, 24)
			hideBox:SetPoint("LEFT", NecrosisMenusConfig1, "BOTTOMLEFT", 25, 275)
			local hideText = hideBox:CreateFontString(nil, nil, "GameFontNormalSmall")
			hideText:SetPoint("LEFT", hideBox, "RIGHT", 5, 1)
			hideText:SetTextColor(1, 1, 1)
			local hideL = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
			hideText:SetText(hideL["HIDE_UNLEARNED"])
			hideBox:SetScript("OnShow", function(self) self:SetChecked(NecrosisConfig.HideUnlearned) end)
			hideBox:SetScript("OnClick", function(self)
				-- Menus are protected: no rebuild in combat || Menus protégés : pas de reconstruction en combat
				if InCombatLockdown() then
					self:SetChecked(NecrosisConfig.HideUnlearned)
					return
				end
				NecrosisConfig.HideUnlearned = self:GetChecked() and true or false
				Necrosis:CreateMenu()
			end)
			hideBox:SetChecked(NecrosisConfig.HideUnlearned)
		end

		frame = CreateFrame("CheckButton", "NecrosisCloseMenu", NecrosisMenusConfig1, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig1, "BOTTOMLEFT", 25, 300)

		frame:SetScript("OnClick", function(self)
			NecrosisConfig.ClosingMenu = self:GetChecked()
			Necrosis:CreateMenu()
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)
		--frame:SetDisabledTextColor(0.75, 0.75, 0.75)
--------------------------------------------------
		-- BUFF
--------------------------------------------------

		-- Choix de l'orientation du menu
		frame = CreateFrame("Frame", "NecrosisBuffVector", NecrosisMenusConfig2, "UIDropDownMenuTemplate")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig2, "BOTTOMRIGHT", 40, 350)

		local FontString = frame:CreateFontString("NecrosisBuffVectorT", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", NecrosisMenusConfig2, "BOTTOMLEFT", 35, 353)
		FontString:SetTextColor(1, 1, 1)

		UIDropDownMenu_SetWidth(frame, 125)

		-- Choix du sens du menu
		frame = CreateFrame("CheckButton", "NecrosisBuffSens", NecrosisMenusConfig2, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig2, "BOTTOMLEFT", 50, 325)

		frame:SetScript("OnClick", function(self)
			if self:GetChecked() then
				NecrosisConfig.BuffMenuPos.direction = -1
			else
				NecrosisConfig.BuffMenuPos.direction = 1
			end
			Necrosis:CreateMenu()
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

		-- Création du slider de scale du Banish
		frame = CreateFrame("Slider", "NecrosisBanishSize", NecrosisMenusConfig2, "OptionsSliderTemplate")
		frame:SetMinMaxValues(50, 200)
		frame:SetValueStep(5)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(150)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("CENTER", NecrosisMenusConfig2, "BOTTOM", 50, 265)

		local f = _G[Necrosis.Warlock_Buttons.banish.f]
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue().." %")
			if f then
				f:Show();
				f:ClearAllPoints();
				f:SetPoint("CENTER", "UIParent", "CENTER", 0, 0);
			end
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			Necrosis:CreateMenu()
		end)
		frame:SetScript("OnValueChanged", function(self)
			if not (self:GetValue() == NecrosisConfig.BanishScale) then
				GameTooltip:SetText(self:GetValue().." %")
				NecrosisConfig.BanishScale = self:GetValue()
				if f then
					f:ClearAllPoints();
					f:SetScale(NecrosisConfig.BanishScale / 100);
					f:SetPoint("CENTER", "UIParent", "CENTER", 0, 0);
				end
			end
		end)

		NecrosisBanishSizeLow:SetText("50 %")
		NecrosisBanishSizeHigh:SetText("200 %")

		-- Création du slider d'Offset X
		frame = CreateFrame("Slider", "NecrosisBuffOx", NecrosisMenusConfig2, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig2, "BOTTOMLEFT", 35, 200)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.buffs.f], "Bloque")
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.buffs.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.BuffMenuDecalage.x = self:GetValue()
			Necrosis:SetOfxy("Buff")
		end)

		NecrosisBuffOxText:SetText((L and L["OFFSET_X"]) or "Offset X")
		NecrosisBuffOxLow:SetText("")
		NecrosisBuffOxHigh:SetText("")

		-- Création du slider d'Offset Y
		frame = CreateFrame("Slider", "NecrosisBuffOy", NecrosisMenusConfig2, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig2, "BOTTOMRIGHT", 40, 200)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.buffs.f], "Bloque") 
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.buffs.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.BuffMenuDecalage.y = self:GetValue()
			Necrosis:SetOfxy("Buff")
		end)

		NecrosisBuffOyText:SetText((L and L["OFFSET_Y"]) or "Offset Y")
		NecrosisBuffOyLow:SetText("")
		NecrosisBuffOyHigh:SetText("")
		
--------------------------------------------------
		-- DEMON
--------------------------------------------------

		-- Choix de l'orientation du menu
		frame = CreateFrame("Frame", "NecrosisDemonVector", NecrosisMenusConfig3, "UIDropDownMenuTemplate")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig3, "BOTTOMRIGHT", 40, 350)

		local FontString = frame:CreateFontString("NecrosisDemonVectorT", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 35, 353)
		FontString:SetTextColor(1, 1, 1)

		UIDropDownMenu_SetWidth(frame, 125)
		
		-- Choix du démon a sacrifié sur le Shift Clic du boutton
		frame = CreateFrame("Frame", "NecrosisDemonSacrifice", NecrosisMenusConfig3, "UIDropDownMenuTemplate")
		frame:Hide()--Hide for WLTK
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig3, "BOTTOMRIGHT", 40, 320)

		local FontString = frame:CreateFontString("NecrosisDemonSacrificeT", "OVERLAY", "GameFontNormalSmall")
		FontString:Hide()--Hide for WLTK
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 35, 320)
		FontString:SetTextColor(1, 1, 1)

		UIDropDownMenu_SetWidth(frame, 125)		
		for i in ipairs(Necrosis.Translation.DemonName) do
			
			
				UIDropDownMenu_SetSelectedID(NecrosisDemonSacrifice, i)
				UIDropDownMenu_SetText(NecrosisDemonSacrifice, Necrosis.Translation.DemonName[i])
				
			
		end

		-- option Pet visisble dans le menus
		-- Initialize PetShow table if it doesn't exist
		if not NecrosisConfig.PetShow then
			NecrosisConfig.PetShow = {}
		end

		for i in ipairs(Necrosis.Translation.DemonName) do


			frame = CreateFrame("CheckButton", "NecrosisDemonShow"..i, NecrosisMenusConfig3, "UICheckButtonTemplate")
			frame:EnableMouse(true)
			frame:SetWidth(24)
			frame:SetHeight(24)
			frame:Show()
			frame:ClearAllPoints()

			-- Layout: 2 rows, 5 demons per row
			-- Row 1: indices 1-5 (right column)
			-- Row 2: indices 6-10 (left column)
			if i <= 5 then
				-- First row (right column): y decreases from top to bottom
				frame:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 250, (325 - (i-1)*20))
			else
				-- Second row (left column): y decreases from top to bottom
				frame:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 50, (325 - (i-6)*20))
			end
			frame.text = _G["NecrosisDemonShow"..i.."Text"]
			frame.text:SetText(Necrosis.Translation.DemonName[i])

			frame:SetText(Necrosis.Translation.DemonName[i])


			-- Check if spell is known (InSpellBook is now correctly set based on actual spell book)
			local spellKey = Necrosis.NameDemon[i]
			local spellID = Necrosis.Warlock_Spell_Use[spellKey]
			local spellKnown = spellID and Necrosis.Warlock_Spells[spellID] and Necrosis.Warlock_Spells[spellID].InSpellBook

			-- If spell not known: uncheck and disable the checkbox
			if not spellKnown then
				frame:SetChecked(false)
				NecrosisConfig.PetShow[i] = nil -- forgotten until the spell is learned
				frame:Disable()
				frame.text:SetTextColor(0.5, 0.5, 0.5)
			else
				-- If configuration doesn't have this option yet, enable it by default
				if NecrosisConfig.PetShow[i] == nil then
					NecrosisConfig.PetShow[i] = true
				end
				frame:SetChecked(NecrosisConfig.PetShow[i])
				frame:Enable()
				frame.text:SetTextColor(1, 1, 1)
			end

			--print (NecrosisConfig.PetShow[i].show)

			frame:SetScript("OnClick", function(self)
				-- Only allow click if spell is known
				if not spellKnown then
					return
				end
				if self:GetChecked() then
					NecrosisConfig.PetShow[i] = true

				else
					NecrosisConfig.PetShow[i] = false
				end
				Necrosis:CreateMenu()
			end)
	
		end

		-- Choix du sens du menu symétrie
		frame = CreateFrame("CheckButton", "NecrosisDemonSens", NecrosisMenusConfig3, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 50, 385)

		frame:SetScript("OnClick", function(self)
			if self:GetChecked() then
				NecrosisConfig.PetMenuPos.direction = -1
			else
				NecrosisConfig.PetMenuPos.direction = 1
			end
			Necrosis:CreateMenu()
		end)

		

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

		-- Création du slider d'Offset X
		frame = CreateFrame("Slider", "NecrosisDemonOx", NecrosisMenusConfig3, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig3, "BOTTOMLEFT", 35, 160)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.pets.f], "Bloque") 
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.pets.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.PetMenuDecalage.x = self:GetValue()
			Necrosis:SetOfxy("Pet")
		end)

		NecrosisDemonOxText:SetText((L and L["OFFSET_X"]) or "Offset X")
		NecrosisDemonOxLow:SetText("")
		NecrosisDemonOxHigh:SetText("")

		-- Création du slider d'Offset Y
		frame = CreateFrame("Slider", "NecrosisDemonOy", NecrosisMenusConfig3, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig3, "BOTTOMRIGHT", 40, 160)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.pets.f], "Bloque") 
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.pets.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.PetMenuDecalage.y = self:GetValue()
			Necrosis:SetOfxy("Pet")
		end)

		NecrosisDemonOyText:SetText((L and L["OFFSET_Y"]) or "Offset Y")
		NecrosisDemonOyLow:SetText("")
		NecrosisDemonOyHigh:SetText("")

		-- CURSE
		-- Choix de l'orientation du menu
		frame = CreateFrame("Frame", "NecrosisCurseVector", NecrosisMenusConfig4, "UIDropDownMenuTemplate")
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig4, "BOTTOMRIGHT", 40, 350)

		local FontString = frame:CreateFontString("NecrosisCurseVectorT", "OVERLAY", "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 35, 353)
		FontString:SetTextColor(1, 1, 1)

		UIDropDownMenu_SetWidth(frame, 125)

		-- Choix du sens du menu
		frame = CreateFrame("CheckButton", "NecrosisCurseSens", NecrosisMenusConfig4, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 50, 385)

		frame:SetScript("OnClick", function(self)
			if self:GetChecked() then
				NecrosisConfig.CurseMenuPos.direction = -1
			else
				NecrosisConfig.CurseMenuPos.direction = 1
			end
			Necrosis:CreateMenu()
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

		-- Initialize CurseShow table if needed
		if not NecrosisConfig.CurseShow then
			NecrosisConfig.CurseShow = {}
		end

		for  i = 1, #Necrosis.Warlock_Lists.curses, 1 do

				
			frame = CreateFrame("CheckButton", "NecrosisShowCurse"..i, NecrosisMenusConfig4, "UICheckButtonTemplate")
			frame:EnableMouse(true)
			frame:SetWidth(24)
			frame:SetHeight(24)
			frame:Show()
			frame:ClearAllPoints()
			
			if i > 4 then
			frame:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 250, (140 + i*18) )
			else
			frame:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 50, (140 + i*18)+72 )
			end
			frame.text = _G["NecrosisShowCurse"..i.."Text"]
			
					local c = Necrosis.Warlock_Lists.curses[i].f_ptr
					
					frame.text:SetText(c)
					frame:SetText(c)
			
			frame:SetChecked(NecrosisConfig.CurseShow[i])
			
		
		
			frame:SetScript("OnClick", function(self)
				if self:GetChecked() then
					NecrosisConfig.CurseShow[i] = true

				else
					NecrosisConfig.CurseShow[i] = false
				end
				Necrosis:CreateMenu()
			end)
	
		end



		-- Création du slider d'Offset X
		frame = CreateFrame("Slider", "NecrosisCurseOx", NecrosisMenusConfig4, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMenusConfig4, "BOTTOMLEFT", 35, 160)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.curses.f], "Bloque") 
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.curses.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.CurseMenuDecalage.x = self:GetValue()
			Necrosis:SetOfxy("Curse")
		end)

		NecrosisCurseOxText:SetText((L and L["OFFSET_X"]) or "Offset X")
		NecrosisCurseOxLow:SetText("")
		NecrosisCurseOxHigh:SetText("")

		-- Création du slider d'Offset Y
		frame = CreateFrame("Slider", "NecrosisCurseOy", NecrosisMenusConfig4, "OptionsSliderTemplate")
		frame:SetMinMaxValues(-65, 65)
		frame:SetValueStep(1)
		frame:SetObeyStepOnDrag(true)
		frame:SetWidth(140)
		frame:SetHeight(15)

		-- Create slider visual elements with circular dot cursor
		local track = frame:CreateTexture(nil, "BACKGROUND")
		track:SetWidth(150)
		track:SetHeight(4)
		track:SetColorTexture(0.2, 0.2, 0.2, 1)
		track:SetPoint("CENTER", frame, "CENTER", 0, 0)

		local thumb = frame:GetThumbTexture()
		if thumb then
			thumb:SetTexture("Interface\Common\Indicator-Yellow")
			thumb:SetColorTexture(1, 0.8, 0, 1)
			thumb:SetSize(6, 6)
		end
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("RIGHT", NecrosisMenusConfig4, "BOTTOMRIGHT", 40, 160)

		local State = "Ferme"
		if NecrosisConfig.BlockedMenu then
			State = "Bloque"
		end
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue())
			SetState(_G[Necrosis.Warlock_Buttons.curses.f], "Bloque") 
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
			SetState(_G[Necrosis.Warlock_Buttons.curses.f], "Ferme") 
		end)
		frame:SetScript("OnValueChanged", function(self)
			GameTooltip:SetText(self:GetValue())
			NecrosisConfig.CurseMenuDecalage.y = self:GetValue()
			Necrosis:SetOfxy("Curse")
		end)

		NecrosisCurseOyText:SetText((L and L["OFFSET_Y"]) or "Offset Y")
		NecrosisCurseOyLow:SetText("")
		NecrosisCurseOyHigh:SetText("")

		-- A18: spacing between the buttons of each sub menu || Espacement entre les boutons des sous-menus
		if Necrosis.HasMenuSpacing then
			for menu, page in pairs({Buff = NecrosisMenusConfig2, Pet = NecrosisMenusConfig3, Curse = NecrosisMenusConfig4}) do
				local slider = CreateFrame("Slider", "Necrosis"..menu.."Spacing", page, "OptionsSliderTemplate")
				slider:SetMinMaxValues(0, 20)
				slider:SetValueStep(1)
				slider:SetObeyStepOnDrag(true)
				slider:SetWidth(140)
				slider:SetHeight(15)
				slider:SetPoint("CENTER", page, "BOTTOM", 50, 115)
				_G["Necrosis"..menu.."SpacingText"]:SetText((L and L["MENU_SPACING"]) or "Button spacing")
				_G["Necrosis"..menu.."SpacingLow"]:SetText("0")
				_G["Necrosis"..menu.."SpacingHigh"]:SetText("20")
				slider:SetScript("OnValueChanged", function(self)
					NecrosisConfig[menu.."MenuSpacing"] = math.floor(self:GetValue() + 0.5)
					GameTooltip:SetText(NecrosisConfig[menu.."MenuSpacing"])
					Necrosis:SetOfxy(menu)
				end)
				local key = ({Buff = "buffs", Pet = "pets", Curse = "curses"})[menu]
				slider:SetScript("OnEnter", function(self)
					GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					GameTooltip:SetText(self:GetValue())
					SetState(_G[Necrosis.Warlock_Buttons[key].f], "Bloque")
				end)
				slider:SetScript("OnLeave", function()
					GameTooltip:Hide()
					SetState(_G[Necrosis.Warlock_Buttons[key].f], "Ferme")
				end)
			end
		end

	end

	-- Initialize missing config values for backward compatibility
	if not NecrosisConfig.AutomaticMenu then
		NecrosisConfig.AutomaticMenu = false
	end
	if NecrosisConfig.ClosingMenu == nil then -- false is a choice of the player
		NecrosisConfig.ClosingMenu = true
	end
	if not NecrosisConfig.BlockedMenu then
		NecrosisConfig.BlockedMenu = false
	end
	if not NecrosisConfig.BanishScale then
		NecrosisConfig.BanishScale = 100
	end
	if not NecrosisConfig.CountType then
		NecrosisConfig.CountType = 1
	end
	if not NecrosisConfig.BuffMenuPos then
		NecrosisConfig.BuffMenuPos = {x=1, y=0, direction=1}
	end
	if not NecrosisConfig.BuffMenuDecalage then
		NecrosisConfig.BuffMenuDecalage = {x=1, y=26}
	end
	if not NecrosisConfig.PetMenuPos then
		NecrosisConfig.PetMenuPos = {x=1, y=0, direction=1}
	end
	if not NecrosisConfig.PetMenuDecalage then
		NecrosisConfig.PetMenuDecalage = {x=1, y=26}
	end
	if not NecrosisConfig.CurseMenuPos then
		NecrosisConfig.CurseMenuPos = {x=1, y=0, direction=1}
	end
	if not NecrosisConfig.CurseMenuDecalage then
		NecrosisConfig.CurseMenuDecalage = {x=1, y=26}
	end

	-- Safe initialization of dropdowns - they may not exist yet
	if NecrosisBuffVector then UIDropDownMenu_Initialize(NecrosisBuffVector, self.BuffVector_Init) end
	if NecrosisDemonVector then UIDropDownMenu_Initialize(NecrosisDemonVector, self.DemonVector_Init) end
	if NecrosisCurseVector then UIDropDownMenu_Initialize(NecrosisCurseVector, self.CurseVector_Init) end
	if NecrosisDemonSacrifice then UIDropDownMenu_Initialize(NecrosisDemonSacrifice, self.Sacrifice_Init) end

	NecrosisMenusConfig1Text:SetText(self.Config.Menus["Options Generales"])
	NecrosisMenusConfig2Text:SetText(self.Config.Menus["Menu des Buffs"])
	NecrosisMenusConfig3Text:SetText(self.Config.Menus["Menu des Demons"])
	NecrosisMenusConfig4Text:SetText(self.Config.Menus["Menu des Maledictions"])

	NecrosisBlockedMenu:SetText(self.Config.Menus["Afficher les menus en permanence"])
	NecrosisAutoMenu:SetText(self.Config.Menus["Afficher automatiquement les menus en combat"])
	NecrosisCloseMenu:SetText(self.Config.Menus["Fermer le menu apres un clic sur un de ses elements"])

	NecrosisBuffVectorT:SetText(self.Config.Menus["Orientation du menu"])
	NecrosisDemonSacrificeT:SetText(self.Config.Menus["Quick Sacrifice (Summ. & Sacr."])
	
	NecrosisBuffSens:SetText(self.Config.Menus["Changer la symetrie verticale des boutons"])
	NecrosisBanishSizeText:SetText(self.Config.Menus["Taille du bouton Banir"])

	NecrosisDemonVectorT:SetText(self.Config.Menus["Orientation du menu"])
	NecrosisDemonSens:SetText(self.Config.Menus["Changer la symetrie verticale des boutons"])

	NecrosisCurseVectorT:SetText(self.Config.Menus["Orientation du menu"])
	NecrosisCurseSens:SetText(self.Config.Menus["Changer la symetrie verticale des boutons"])

	NecrosisBlockedMenu:SetChecked(NecrosisConfig.BlockedMenu)
	NecrosisAutoMenu:SetChecked(NecrosisConfig.AutomaticMenu)
	NecrosisCloseMenu:SetChecked(NecrosisConfig.ClosingMenu)

	if not (NecrosisConfig.BuffMenuPos.x == 0) then
		UIDropDownMenu_SetSelectedID(NecrosisBuffVector, 1)
		UIDropDownMenu_SetText(NecrosisBuffVector, self.Config.Menus.Orientation[1])
	elseif NecrosisConfig.BuffMenuPos.y > 0 then
		UIDropDownMenu_SetSelectedID(NecrosisBuffVector, 2)
		UIDropDownMenu_SetText(NecrosisBuffVector, self.Config.Menus.Orientation[2])
	else
		UIDropDownMenu_SetSelectedID(NecrosisBuffVector, 3)
		UIDropDownMenu_SetText(NecrosisBuffVector, self.Config.Menus.Orientation[3])
	end
	NecrosisBuffSens:SetChecked(NecrosisConfig.BuffMenuPos.direction < 0)
	NecrosisBanishSize:SetValue(NecrosisConfig.BanishScale)
	NecrosisBuffOx:SetValue(NecrosisConfig.BuffMenuDecalage.x)
	NecrosisBuffOy:SetValue(NecrosisConfig.BuffMenuDecalage.y)
	

	if not (NecrosisConfig.PetMenuPos.x == 0) then
		UIDropDownMenu_SetSelectedID(NecrosisDemonVector, 1)
		UIDropDownMenu_SetText(NecrosisDemonVector, self.Config.Menus.Orientation[1])
	elseif NecrosisConfig.PetMenuPos.y > 0 then
		UIDropDownMenu_SetSelectedID(NecrosisDemonVector, 2)
		UIDropDownMenu_SetText(NecrosisDemonVector, self.Config.Menus.Orientation[2])
	else
		UIDropDownMenu_SetSelectedID(NecrosisDemonVector, 3)
		UIDropDownMenu_SetText(NecrosisDemonVector, self.Config.Menus.Orientation[3])
	end
	NecrosisDemonSens:SetChecked(NecrosisConfig.PetMenuPos.direction < 0)
	NecrosisDemonOx:SetValue(NecrosisConfig.PetMenuDecalage.x)
	NecrosisDemonOy:SetValue(NecrosisConfig.PetMenuDecalage.y)

	if not (NecrosisConfig.CurseMenuPos.x == 0) then
		UIDropDownMenu_SetSelectedID(NecrosisCurseVector, 1)
		UIDropDownMenu_SetText(NecrosisCurseVector, self.Config.Menus.Orientation[1])
	elseif NecrosisConfig.CurseMenuPos.y > 0 then
		UIDropDownMenu_SetSelectedID(NecrosisCurseVector, 2)
		UIDropDownMenu_SetText(NecrosisCurseVector, self.Config.Menus.Orientation[2])
	else
		UIDropDownMenu_SetSelectedID(NecrosisCurseVector, 3)
		UIDropDownMenu_SetText(NecrosisCurseVector, self.Config.Menus.Orientation[3])
	end
	NecrosisCurseSens:SetChecked(NecrosisConfig.CurseMenuPos.direction < 0)
	NecrosisCurseOx:SetValue(NecrosisConfig.CurseMenuDecalage.x)
	NecrosisCurseOy:SetValue(NecrosisConfig.CurseMenuDecalage.y)
	for _, menu in ipairs({"Buff", "Pet", "Curse"}) do
		local slider = _G["Necrosis"..menu.."Spacing"]
		if slider then slider:SetValue(NecrosisConfig[menu.."MenuSpacing"] or 0) end
	end

	

	if NecrosisConfig.BlockedMenu then
		NecrosisAutoMenu:Disable()
		NecrosisCloseMenu:Disable()
	else
		NecrosisAutoMenu:Enable()
		NecrosisCloseMenu:Enable()
	end

	frame:Show()
end



------------------------------------------------------------------------------------------------------
-- FONCTIONS NECESSAIRES AUX DROPDOWNS
------------------------------------------------------------------------------------------------------

-- Fonctions du Dropdown des Buff
function Necrosis.BuffVector_Init()
	local element = {}

	for i in ipairs(Necrosis.Config.Menus.Orientation) do
		element.text = Necrosis.Config.Menus.Orientation[i]
		element.checked = false
		element.func = Necrosis.BuffVector_Click
		UIDropDownMenu_AddButton(element)
	end
end
-- Fonctions du Dropdown des Sacrifice Dem.
function Necrosis.Sacrifice_Init()
	local element = {}
		
	for i in ipairs(Necrosis.Translation.DemonName) do
		if i <6 then	
			element.text = Necrosis.Translation.DemonName[i]
			element.checked = false
			element.func = Necrosis.Sacrifice_Click
			UIDropDownMenu_AddButton(element)
		end
	end
end
function Necrosis.Sacrifice_Click(self)
	local ID = self:GetID()
	UIDropDownMenu_SetSelectedID(NecrosisDemonSacrifice, ID)
	NecrosisConfig.NecrosisDemonSacrifice = ID
	end


function Necrosis.BuffVector_Click(self)
	local ID = self:GetID()

	UIDropDownMenu_SetSelectedID(NecrosisBuffVector, ID)
	if ID == 1 then
		NecrosisConfig.BuffMenuPos.x = 1
		NecrosisConfig.BuffMenuPos.y = 0
	elseif ID == 2 then
		NecrosisConfig.BuffMenuPos.x = 0
		NecrosisConfig.BuffMenuPos.y = 1
	else
		NecrosisConfig.BuffMenuPos.x = 0
		NecrosisConfig.BuffMenuPos.y = -1
	end
	Necrosis:CreateMenu()
end

-- Fonctions du Dropdown des Démons
function Necrosis.DemonVector_Init()
	local element = {}

	for i in ipairs(Necrosis.Config.Menus.Orientation) do
		element.text = Necrosis.Config.Menus.Orientation[i]
		element.checked = false
		element.func = Necrosis.DemonVector_Click
		UIDropDownMenu_AddButton(element)
	end
end

function Necrosis.DemonVector_Click(self)
	local ID = self:GetID()

	UIDropDownMenu_SetSelectedID(NecrosisDemonVector, ID)
	if ID == 1 then
		NecrosisConfig.PetMenuPos.x = 1
		NecrosisConfig.PetMenuPos.y = 0
	elseif ID == 2 then
		NecrosisConfig.PetMenuPos.x = 0
		NecrosisConfig.PetMenuPos.y = 1
	else
		NecrosisConfig.PetMenuPos.x = 0
		NecrosisConfig.PetMenuPos.y = -1
	end
	Necrosis:CreateMenu()
end

-- Fonctions du Dropdown des Malédictions
function Necrosis.CurseVector_Init()
	local element = {}

	for i in ipairs(Necrosis.Config.Menus.Orientation) do
		element.text = Necrosis.Config.Menus.Orientation[i]
		element.checked = false
		element.func = Necrosis.CurseVector_Click
		UIDropDownMenu_AddButton(element)
	end
end

function Necrosis.CurseVector_Click(self)
	local ID = self:GetID()

	UIDropDownMenu_SetSelectedID(NecrosisCurseVector, ID)
	if ID == 1 then
		NecrosisConfig.CurseMenuPos.x = 1
		NecrosisConfig.CurseMenuPos.y = 0
	elseif ID == 2 then
		NecrosisConfig.CurseMenuPos.x = 0
		NecrosisConfig.CurseMenuPos.y = 1
	else
		NecrosisConfig.CurseMenuPos.x = 0
		NecrosisConfig.CurseMenuPos.y = -1
	end
	Necrosis:CreateMenu()
end
