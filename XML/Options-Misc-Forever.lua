-- Forever (issue #46): ShowUIPanel/HideUIPanel on these plain frames went through Blizzard's panel manager and
-- raised ADDON_ACTION_FORBIDDEN (SetPreferredGamepadInteractTarget). Show/Hide is enough, and is skipped for
-- protected frames in combat.
-- Forever : Show/Hide simples à la place de ShowUIPanel/HideUIPanel (erreur ADDON_ACTION_FORBIDDEN).
local function Necrosis_ShowFrame(f)
	if f and not (InCombatLockdown() and f:IsProtected()) then f:Show() end
end
local function Necrosis_HideFrame(f)
	if f and not (InCombatLockdown() and f:IsProtected()) then f:Hide() end
end

--[[
    Necrosis - RETAIL VERSION
    Copyright (C) - copyright file included in this release

    Retail-specific miscellaneous options panel (Midnight 12.0+)
--]]

-- On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)
local AddonName, SAO = ...
local iamNecrosis = strlower(AddonName):sub(0,8) == "necrosis"
local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

------------------------------------------------------------------------------------------------------
-- CREATION DE LA FRAME DES OPTIONS
------------------------------------------------------------------------------------------------------

function Necrosis:SetMiscConfig()

	local frame = _G["NecrosisMiscConfig"]
	if not frame then
		-- Création de la fenêtre
		frame = CreateFrame("Frame", "NecrosisMiscConfig", NecrosisGeneralFrame)
		frame:SetFrameStrata("DIALOG")
		frame:SetMovable(false)
		frame:EnableMouse(true)
		frame:SetWidth(350)
		frame:SetHeight(452)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT")


		-- Set AFK Module
		frame = CreateFrame("CheckButton", "NecrosisAFK", NecrosisMiscConfig, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 220)

		frame:SetScript("OnClick", function(self)
			NecrosisConfig.AFK = self:GetChecked()
			--print (self:GetChecked(),NecrosisConfig.AFK)
		end)
		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)

		-- Exchange with the other Necrosis users: presence and new version (Presence-Forever.lua)
		local share = CreateFrame("CheckButton", "NecrosisPresenceCheckButton", NecrosisMiscConfig, "UICheckButtonTemplate")
		share:SetSize(24, 24)
		share:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 250)
		local shareText = share:CreateFontString(nil, nil, "GameFontNormalSmall")
		shareText:SetPoint("LEFT", share, "RIGHT", 5, 1)
		shareText:SetTextColor(1, 1, 1)
		shareText:SetText(L["PRESENCE_OPTION"])
		share:SetScript("OnShow", function(self) self:SetChecked(NecrosisConfig.PingReply ~= false) end)
		share:SetScript("OnClick", function(self) NecrosisConfig.PingReply = self:GetChecked() and true or false end)
		share:SetChecked(NecrosisConfig.PingReply ~= false)

		-- Alert options (issue #46): proc alerts (Shadow Trance / Backlash) and Banish/Enslave target alerts
		local alertBoxes = {
			{name = "NecrosisProcAlertCheckButton", key = "ShadowTranceAlert", y = 175,
			 label = (L and L["ALERT_PROC"]) or "Shadow Trance / Backlash alerts",
			 off = function()
				if NecrosisShadowTranceButton then Necrosis_HideFrame(NecrosisShadowTranceButton) end
				if NecrosisBacklashButton then Necrosis_HideFrame(NecrosisBacklashButton) end
			 end},
			{name = "NecrosisCreatureAlertCheckButton", key = "CreatureAlert", y = 120,
			 label = (L and L["ALERT_CREATURE"]) or "Banish / Enslave alerts on target",
			 off = function()
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false)
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, false)
			 end},
		}
		for _, box in ipairs(alertBoxes) do
			frame = CreateFrame("CheckButton", box.name, NecrosisMiscConfig, "UICheckButtonTemplate")
			frame:EnableMouse(true)
			frame:SetWidth(24)
			frame:SetHeight(24)
			frame:Show()
			frame:ClearAllPoints()
			frame:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, box.y)
			frame:SetScript("OnClick", function(self)
				NecrosisConfig[box.key] = self:GetChecked() and true or false
				if not NecrosisConfig[box.key] then box.off() end
				if box.key == "ShadowTranceAlert" then Necrosis.UpdateTranceSound() end
			end)

			FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
			FontString:Show()
			FontString:ClearAllPoints()
			FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
			FontString:SetTextColor(1, 1, 1)
			FontString:SetText(box.label)
			frame:SetFontString(FontString)
		end

		-- Settings of the on-screen proc effects (SpellActivations folder), shown in the game's AddOns options
		-- Réglages des effets à l'écran (dossier SpellActivations), affichés dans les options AddOns du jeu
		local overlayButton = CreateFrame("Button", "NecrosisOverlayOptionsButton", NecrosisMiscConfig, "UIPanelButtonTemplate")
		overlayButton:SetSize(240, 22)
		overlayButton:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 197)
		overlayButton:SetText((L and L["OPEN_OPTIONS_OVERLAY"]) or "Open Spell Overlay Options")
		overlayButton:SetScript("OnClick", function()
			local panel = SAO.OptionsPanel
			if not (panel and panel.category) then return end
			-- The game refuses to open its settings window from an addon during combat
			if InCombatLockdown() then
				UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1, 0.1, 0.1)
				return
			end
			Necrosis_HideFrame(NecrosisGeneralFrame)
			Settings.OpenToCategory(panel.category:GetID())
		end)

		-- Known grimoires window (also /necgrimoire) || Fenêtre des grimoires connus
		local grimoireButton = CreateFrame("Button", "NecrosisGrimoireOptionsButton", NecrosisMiscConfig, "UIPanelButtonTemplate")
		grimoireButton:SetSize(240, 22)
		grimoireButton:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 172)
		grimoireButton:SetText(Necrosis.GrimoireButtonText or "Known grimoires")
		grimoireButton:SetScript("OnClick", function() if Necrosis.ShowGrimoireList then Necrosis:ShowGrimoireList() end end)

		-- Enable/Disable Threat Meter
		frame =CreateFrame("CheckButton", "ThreatMeterEnabledCheckButton", NecrosisMiscConfig, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 150)

		frame:SetScript("OnClick", function(self)
			if (self:GetChecked()) then
				-- Checkbox is checked - ENABLE Threat Meter
				NecrosisConfig.ThreatMeterEnabled = true
			else
				-- Checkbox is unchecked - DISABLE Threat Meter
				NecrosisConfig.ThreatMeterEnabled = false
				-- Hide the threat ring when disabled
				local threatRing = _G["NecrosisThreatRing"]
				if threatRing then
					threatRing:Hide()
				end
			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText((L and L["THREAT_METER_ENABLED"]) or "Enable Threat Meter (circular indicator)")
		frame:SetFontString(FontString)

		-- Prevent hovering from affecting threat ring display
		frame:SetScript("OnEnter", function() end)
		frame:SetScript("OnLeave", function() end)

		-- Enable/Disable NecrosisUI
		frame = CreateFrame("CheckButton", "NecrosisUIEnabledCheckButton", NecrosisMiscConfig, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", NecrosisMiscConfig, "TOPLEFT", 40, -20)

		frame:SetScript("OnClick", function(self)
			if (self:GetChecked()) then
				-- Checkbox is checked - SHOW NecrosisUI
				NecrosisConfig.NecrosisUIEnabled = true
				if NUI and type(NUI.Show) == "function" then
					pcall(function() NUI:Show() end)
				end

				-- Restore the existing NecrosisUI layout when activated
				if NUI and type(NUI.RestoreNecrosisLayout) == "function" then
					C_Timer.After(0.5, function()
						pcall(function() NUI:RestoreNecrosisLayout() end)
					end)
				end

				-- Restore the saved sphere position and scale when NUI is activated
				C_Timer.After(0.1, function()
					local mainSphere = _G["NecrosisMainSphere"]
					local nui = _G["NecrosisUI"]
					if mainSphere and nui then
						mainSphere:ClearAllPoints()

						-- Try to restore saved position first
						if NecrosisConfig.FramePosition and NecrosisConfig.FramePosition["NecrosisMainSphere"] then
							local pos = NecrosisConfig.FramePosition["NecrosisMainSphere"]
							if pos and #pos >= 5 then
								mainSphere:SetPoint(pos[1], pos[2], pos[3], pos[4], pos[5])
								if pos[6] then
									mainSphere:SetScale(pos[6])
								end
								return  -- Use saved position, don't fall back to calculation
							end
						end

						-- Fallback: use calculated position if no saved position exists
						local baseHeight = 139
						local heightScale = NecrosisConfig.BottomBannerHeightScale or 1.0
						local nuiHeight = baseHeight * heightScale
						mainSphere:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, nuiHeight / 2)
					end
				end)
			else
				-- Checkbox is unchecked - HIDE NecrosisUI
				NecrosisConfig.NecrosisUIEnabled = false
				if NUI and type(NUI.Hide) == "function" then
					pcall(function() NUI:Hide() end)
				end
				-- NOTE: Sphere position and scale remain unchanged when NUI is disabled
			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		FontString:SetText((L and L["NECROSISUI_ENABLED"]) or "Enable NecrosisUI (advanced framework)")
		frame:SetFontString(FontString)

		-- Prevent hovering from affecting UI display
		frame:SetScript("OnEnter", function() end)
		frame:SetScript("OnLeave", function() end)

		-- BottomBanner Width Slider
		frame = CreateFrame("Slider", "BottomBannerWidthSlider", NecrosisMiscConfig, "OptionsSliderTemplate")
		frame:SetWidth(200)
		frame:SetHeight(20)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", NecrosisMiscConfig, "TOPLEFT", 40, -100)
		frame:SetMinMaxValues(0.5, 2.0)
		frame:SetValueStep(0.1)
		frame:SetValue(NecrosisConfig.BottomBannerWidthScale or 1.0)

		_G["BottomBannerWidthSliderText"] = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		_G["BottomBannerWidthSliderText"]:SetText("BottomBanner Size: " .. string.format("%.1f", NecrosisConfig.BottomBannerWidthScale or 1.0))
		_G["BottomBannerWidthSliderText"]:SetPoint("BOTTOM", frame, "TOP", 0, 5)
		frame:SetScript("OnValueChanged", function(self, value)
			NecrosisConfig.BottomBannerWidthScale = value
			_G["BottomBannerWidthSliderText"]:SetText("BottomBanner Size: " .. string.format("%.1f", value))
			if NUI and type(NUI.UpdateBottomBannerSize) == "function" then
				NUI:UpdateBottomBannerSize()
			end
		end)

	NecrosisAFK:SetChecked(NecrosisConfig.AFK)

	-- Alert checkboxes (a nil value means "on", see the login defaults in Necrosis-Forever.lua)
	if NecrosisProcAlertCheckButton then NecrosisProcAlertCheckButton:SetChecked(NecrosisConfig.ShadowTranceAlert ~= false) end
	if NecrosisCreatureAlertCheckButton then NecrosisCreatureAlertCheckButton:SetChecked(NecrosisConfig.CreatureAlert ~= false) end

	-- Initialize Threat Meter checkbox state
	if ThreatMeterEnabledCheckButton then
		local desiredState = NecrosisConfig.ThreatMeterEnabled and 1 or nil
		ThreatMeterEnabledCheckButton:SetChecked(desiredState)
	end

	if NecrosisUIEnabledCheckButton then
		-- Set checkbox state from config (GetChecked returns 1 or nil, convert to match that)
		local desiredState = NecrosisConfig.NecrosisUIEnabled and 1 or nil
		NecrosisUIEnabledCheckButton:SetChecked(desiredState)

		-- Apply the saved state to the NecrosisUI frame when opening the Misc panel
		if NecrosisConfig.NecrosisUIEnabled then
			if NUI and type(NUI.Show) == "function" then
				pcall(function() NUI:Show() end)
			end
		else
			if NUI and type(NUI.Hide) == "function" then
				pcall(function() NUI:Hide() end)
			end
		end
	end

	NecrosisAFK:SetText((L and L["AFK_SCREEN"]) or "AFK Screen")

		--------------------------------------------
				-- Affichage des boutons cachés
		-------------------------------------------
		frame = CreateFrame("CheckButton", "NecrosisHiddenButtons", NecrosisMiscConfig, "UICheckButtonTemplate")
		frame:EnableMouse(true)
		frame:SetWidth(24)
		frame:SetHeight(24)
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 40, 90)

		frame:SetScript("OnClick", function(self)
			if (self:GetChecked()) then
				Necrosis_ShowFrame(NecrosisShadowTranceButton)
				Necrosis_ShowFrame(NecrosisBacklashButton)
				Necrosis_ShowFrame(NecrosisAntiFearButton)
				Necrosis_ShowFrame(NecrosisCreatureAlertButton_elemental)

				NecrosisCreatureAlertButton_elemental:SetAlpha(1)
				NecrosisCreatureAlertButton_demon:SetAlpha(1)
				NecrosisCreatureAlertButton_elemental:SetMovable(true)
				NecrosisCreatureAlertButton_demon:SetMovable(true)


				NecrosisShadowTranceButton:RegisterForDrag("LeftButton")
				NecrosisBacklashButton:RegisterForDrag("LeftButton")
				NecrosisAntiFearButton:RegisterForDrag("LeftButton")
				NecrosisCreatureAlertButton_demon:RegisterForDrag("LeftButton")
				NecrosisCreatureAlertButton_elemental:RegisterForDrag("LeftButton")

			else
				Necrosis_HideFrame(NecrosisShadowTranceButton)
				Necrosis_HideFrame(NecrosisBacklashButton)
				Necrosis_HideFrame(NecrosisAntiFearButton)
				Necrosis_HideFrame(NecrosisCreatureAlertButton_elemental)

				NecrosisCreatureAlertButton_elemental:SetAlpha(0)
				NecrosisCreatureAlertButton_demon:SetAlpha(0)
				NecrosisCreatureAlertButton_elemental:SetMovable(false)
				NecrosisCreatureAlertButton_demon:SetMovable(false)

			    NecrosisCreatureAlertButton_elemental:RegisterForDrag("")
				NecrosisCreatureAlertButton_demon:RegisterForDrag("")
				NecrosisShadowTranceButton:RegisterForDrag("")
				NecrosisBacklashButton:RegisterForDrag("")
				NecrosisAntiFearButton:RegisterForDrag("")

			end
		end)

		FontString = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
		FontString:Show()
		FontString:ClearAllPoints()
		FontString:SetPoint("LEFT", frame, "RIGHT", 5, 1)
		FontString:SetTextColor(1, 1, 1)
		frame:SetFontString(FontString)




		-- Tailles boutons cachés
		frame = CreateFrame("Slider", "NecrosisHiddenSize", NecrosisMiscConfig, "OptionsSliderTemplate")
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
		frame:SetPoint("CENTER", NecrosisMiscConfig, "BOTTOMLEFT", 225, 60)

		local STx, STy, BLx, BLy, AFx, AFy, CAx, CAy
		frame:SetScript("OnEnter", function(self)
			STx, STy = NecrosisShadowTranceButton:GetCenter()
			STx = STx * (NecrosisConfig.ShadowTranceScale / 100)
			STy = STy * (NecrosisConfig.ShadowTranceScale / 100)

			BLx, BLy = NecrosisBacklashButton:GetCenter()
			BLx = BLx * (NecrosisConfig.ShadowTranceScale / 100)
			BLy = BLy * (NecrosisConfig.ShadowTranceScale / 100)

			AFx, AFy = NecrosisAntiFearButton:GetCenter()
			AFx = AFx * (NecrosisConfig.ShadowTranceScale / 100)
			AFy = AFy * (NecrosisConfig.ShadowTranceScale / 100)

			CAx, CAy = NecrosisCreatureAlertButton_elemental:GetCenter()
			CAx = CAx * (NecrosisConfig.ShadowTranceScale / 100)
			CAy = CAy * (NecrosisConfig.ShadowTranceScale / 100)

			CDx, CDy = NecrosisCreatureAlertButton_demon:GetCenter()
			CDx = CDx * (NecrosisConfig.ShadowTranceScale / 100)
			CDy = CDy * (NecrosisConfig.ShadowTranceScale / 100)

			Necrosis_ShowFrame(NecrosisShadowTranceButton)
			Necrosis_ShowFrame(NecrosisShadowTranceButton)
			Necrosis_ShowFrame(NecrosisBacklashButton)
			Necrosis_ShowFrame(NecrosisAntiFearButton)
			NecrosisCreatureAlertButton_elemental:SetAlpha(1)
			NecrosisCreatureAlertButton_demon:SetAlpha(1)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetValue().."%")
		end)


		frame:SetScript("OnLeave", function()
			if not NecrosisHiddenButtons:GetChecked() then
				Necrosis_HideFrame(NecrosisShadowTranceButton)
				Necrosis_HideFrame(NecrosisBacklashButton)
				Necrosis_HideFrame(NecrosisAntiFearButton)
				NecrosisCreatureAlertButton_elemental:SetAlpha(0)
				NecrosisCreatureAlertButton_demon:SetAlpha(0)
			end
			GameTooltip:Hide()
		end)

		frame:SetScript("OnValueChanged", function(self)
			if not (self:GetValue() == NecrosisConfig.ShadowTranceScale) then
				GameTooltip:SetText(self:GetValue().."%")
				NecrosisConfig.ShadowTranceScale = self:GetValue()

				NecrosisShadowTranceButton:ClearAllPoints()
				NecrosisShadowTranceButton:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", STx / (NecrosisConfig.ShadowTranceScale / 100), STy / (NecrosisConfig.ShadowTranceScale / 100))
				NecrosisShadowTranceButton:SetScale(NecrosisConfig.ShadowTranceScale / 100)

				NecrosisBacklashButton:ClearAllPoints()
				NecrosisBacklashButton:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", BLx / (NecrosisConfig.ShadowTranceScale / 100), BLy / (NecrosisConfig.ShadowTranceScale / 100))
				NecrosisBacklashButton:SetScale(NecrosisConfig.ShadowTranceScale / 100)

				NecrosisCreatureAlertButton_elemental:ClearAllPoints()
				NecrosisCreatureAlertButton_elemental:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", CAx / (NecrosisConfig.ShadowTranceScale / 100), CAy / (NecrosisConfig.ShadowTranceScale / 100))
				NecrosisCreatureAlertButton_elemental:SetScale(NecrosisConfig.ShadowTranceScale / 100)

				NecrosisCreatureAlertButton_demon:ClearAllPoints()
				NecrosisCreatureAlertButton_demon:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", CDx / (NecrosisConfig.ShadowTranceScale / 100), CDy / (NecrosisConfig.ShadowTranceScale / 100))
				NecrosisCreatureAlertButton_demon:SetScale(NecrosisConfig.ShadowTranceScale / 100)



				NecrosisAntiFearButton:ClearAllPoints()
				NecrosisAntiFearButton:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", AFx / (NecrosisConfig.ShadowTranceScale / 100), AFy / (NecrosisConfig.ShadowTranceScale / 100))
				NecrosisAntiFearButton:SetScale(NecrosisConfig.ShadowTranceScale / 100)
			end
		end)

		NecrosisHiddenSizeLow:SetText("50 %")
		NecrosisHiddenSizeHigh:SetText("200 %")




	-- Test Button SAO


	-- Boutons test oVERLAY - Disabled: SpellActivations not loaded in retail
	--[[ Disabled for retail 12.0.1
	testButton = CreateFrame("Button", nil, NecrosisMiscConfig, "UIPanelButtonTemplate")
	testButton:SetText((L and L["TEST_OVERLAY"]) or "Test Overlay")
	testButton:SetSize(120 ,22) -- width, height
	testButton:EnableMouse(true)
	testButton:Show()
	testButton:ClearAllPoints()
	testButton:SetPoint("LEFT", NecrosisMiscConfig, "BOTTOMLEFT", 250, 200)
	--

    testButton.fakeSpellID = 42;
    testButton.isTesting = false;
    local testTextureLeftRight = SAO.IsEra() and "echo_of_the_elements" or "imp_empowerment";
    local testTextureTop = SAO.IsEra() and "fury_of_stormrage" or "brain_freeze";
    local testPositionTop = SAO.IsCata() and "Top (CW)" or "Top";
	local testButtonStatus = NecrosisSpellActivationOverlayOptionsPanelSpellAlertTestButton;

	testButton:SetScript("OnMouseUp", function(self)

		--print ("test",self,self.isTesting)

		if  self.isTesting == false then
            self.isTesting = true;
            SAO:ActivateOverlay(0, self.fakeSpellID, SAO.TexName[testTextureLeftRight], "Left + Right (Flipped)", 1, 255, 255, 255, false, nil, GetTime()+5, false);
            SAO:ActivateOverlay(0, self.fakeSpellID, SAO.TexName[testTextureTop], testPositionTop, 1, 255, 255, 255, false, nil, GetTime()+5, false);
            self.testTimerTicker = C_Timer.NewTicker(4.9, -- Ticker must be slightly shorter than overlay duration, to refresh it before losing it
            function()
               -- print("timer",self.fakeSpellID, GetTime()+5);
				SAO:RefreshOverlayTimer(self.fakeSpellID, GetTime()+5);
            end);
            -- Hack the frame to force full opacity even when out of combat
            NecrosisSpellActivationOverlayFrame_SetForceAlpha1(true);
		else
            self.isTesting = false;
            self.testTimerTicker:Cancel();
            SAO:DeactivateOverlay(self.fakeSpellID);
            -- Undo hack
            NecrosisSpellActivationOverlayFrame_SetForceAlpha1(false);
        end



	end)

	testButton:SetScript("OnLeave", function(self)
			self.isTesting = false;
            if self.testTimerTicker then
                self.testTimerTicker:Cancel();
            end
            SAO:DeactivateOverlay(self.fakeSpellID);
            -- Undo hack
            NecrosisSpellActivationOverlayFrame_SetForceAlpha1(false);

	end)
	]]

	end

	NecrosisHiddenButtons:SetText(self.Config.Misc["Afficher les boutons caches"])
	NecrosisHiddenSizeText:SetText(self.Config.Misc["Taille des boutons caches"])
	NecrosisHiddenSize:SetValue(NecrosisConfig.ShadowTranceScale)


	frame:Show()
end
