--[[
	Necrosis - modern options: "Miscellaneous" page (classic tab 6, XML/Options-Misc-Forever.lua)
	Same NecrosisConfig keys and side effects as the classic page.
	Page « Divers » : mêmes clés et mêmes effets de bord que la page classique.
]]

-- SAO is the private table shared by the files of this addon (second load argument), not a global variable
local _, SAO = ...

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

-- Plain Show/Hide, skipped for protected frames in combat (same guard as the classic pages)
local function ShowFrame(f) if f and not (InCombatLockdown() and f:IsProtected()) then f:Show() end end
local function HideFrame(f) if f and not (InCombatLockdown() and f:IsProtected()) then f:Hide() end end

-- The hidden buttons (proc / anti-fear / banish alerts), anchored by the player when "show hidden buttons" is on
local function HiddenButtons()
	return { NecrosisShadowTranceButton, NecrosisBacklashButton, NecrosisAntiFearButton,
		NecrosisCreatureAlertButton_elemental, NecrosisCreatureAlertButton_demon }
end

local hiddenShown = false -- session state, like the classic checkbox (not saved)

local function SetHiddenButtonsShown(on)
	hiddenShown = on and true or false
	local elemental, demon = NecrosisCreatureAlertButton_elemental, NecrosisCreatureAlertButton_demon
	if on then
		ShowFrame(NecrosisShadowTranceButton)
		ShowFrame(NecrosisBacklashButton)
		ShowFrame(NecrosisAntiFearButton)
		ShowFrame(elemental)
		if elemental then elemental:SetAlpha(1) elemental:SetMovable(true) end
		if demon then demon:SetAlpha(1) demon:SetMovable(true) end
	else
		HideFrame(NecrosisShadowTranceButton)
		HideFrame(NecrosisBacklashButton)
		HideFrame(NecrosisAntiFearButton)
		HideFrame(elemental)
		if elemental then elemental:SetAlpha(0) elemental:SetMovable(false) end
		if demon then demon:SetAlpha(0) demon:SetMovable(false) end
	end
	for _, b in ipairs(HiddenButtons()) do
		if b and b.RegisterForDrag then b:RegisterForDrag(on and "LeftButton" or "") end
	end
end

-- Resizes the hidden buttons around their own centre || Redimensionne les boutons cachés autour de leur centre
local function ScaleHiddenButtons(percent)
	local scale = percent / 100
	for _, b in ipairs(HiddenButtons()) do
		if b and not (InCombatLockdown() and b:IsProtected()) then
			local cx, cy = b:GetCenter()
			if cx and cy then
				local old = b:GetScale()
				local x, y = cx * old, cy * old
				b:SetScale(scale)
				b:ClearAllPoints()
				b:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
			else
				b:SetScale(scale)
			end
		end
	end
end

local function SetNecrosisUI(on)
	NecrosisConfig.NecrosisUIEnabled = on and true or false
	if on then
		if NUI and type(NUI.Show) == "function" then pcall(function() NUI:Show() end) end
		if NUI and type(NUI.RestoreNecrosisLayout) == "function" then
			C_Timer.After(0.5, function() pcall(function() NUI:RestoreNecrosisLayout() end) end)
		end
		C_Timer.After(0.1, function()
			local sphere, nui = _G["NecrosisMainSphere"], _G["NecrosisUI"]
			if not (sphere and nui) then return end
			sphere:ClearAllPoints()
			local pos = NecrosisConfig.FramePosition and NecrosisConfig.FramePosition["NecrosisMainSphere"]
			if pos and #pos >= 5 then
				sphere:SetPoint(pos[1], pos[2], pos[3], pos[4], pos[5])
				if pos[6] then sphere:SetScale(pos[6]) end
				return
			end
			local height = 139 * (NecrosisConfig.BottomBannerHeightScale or 1.0)
			sphere:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, height / 2)
		end)
	elseif NUI and type(NUI.Hide) == "function" then
		pcall(function() NUI:Hide() end)
	end
end

Modern.Build.misc = function(page)
	local T = Modern.T
	local C = Necrosis.Config.Misc

	page:Section(T("MODERN_SECTION_DISPLAY", "Display"))
	page:Check(T("NECROSISUI_ENABLED", "Enable NecrosisUI (advanced framework)"), "NecrosisUIEnabled", { set = SetNecrosisUI })
	page:Range("BottomBanner", "BottomBannerWidthScale", 0.5, 2.0, 0.1, {
		default = 1.0,
		after = function()
			if NUI and type(NUI.UpdateBottomBannerSize) == "function" then NUI:UpdateBottomBannerSize() end
		end,
	})
	page:Check(T("THREAT_METER_ENABLED", "Enable Threat Meter (circular indicator)"), "ThreatMeterEnabled", {
		onOff = function()
			local ring = _G["NecrosisThreatRing"]
			if ring then ring:Hide() end
		end,
	})
	page:Check(T("AFK_SCREEN", "AFK Screen"), "AFK")

	page:Section(T("MODERN_SECTION_ALERTS", "Alerts"))
	-- A nil value means "on" (login defaults in Necrosis-Forever.lua)
	page:Check(T("ALERT_PROC", "Shadow Trance / Backlash alerts"), "ShadowTranceAlert", {
		default = true,
		onOff = function()
			HideFrame(NecrosisShadowTranceButton)
			HideFrame(NecrosisBacklashButton)
		end,
		after = function() if Necrosis.UpdateTranceSound then Necrosis.UpdateTranceSound() end end,
	})
	page:Check(T("ALERT_CREATURE", "Banish / Enslave alerts on target"), "CreatureAlert", {
		default = true,
		onOff = function()
			if Necrosis.SetAlertShown then
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false)
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, false)
			end
		end,
	})
	page:Action(T("MODERN_OVERLAY_LABEL", "On-screen proc effects"), T("OPEN_OPTIONS_OVERLAY", "Open Spell Overlay Options"),
		function()
			local panel = SAO and SAO.OptionsPanel
			if not (panel and panel.category) then
				UIErrorsFrame:AddMessage("Spell overlay options are not available", 1, 0.1, 0.1)
				return
			end
			-- The game refuses to open its settings window from an addon during combat
			if InCombatLockdown() then
				UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1, 0.1, 0.1)
				return
			end
			if Necrosis.ModernFrame then Necrosis.ModernFrame:Hide() end
			Settings.OpenToCategory(panel.category:GetID())
		end)

	page:Action(T("MODERN_GRIMOIRE_LABEL", "Demon grimoires"), Necrosis.GrimoireButtonText or "Known grimoires",
		function()
			if Necrosis.ShowGrimoireList then
				if Necrosis.ModernFrame then Necrosis.ModernFrame:Hide() end
				Necrosis:ShowGrimoireList()
			end
		end)

	page:Section(T("MODERN_SECTION_HIDDEN", "Hidden buttons"))
	page:Check(C["Afficher les boutons caches"], "_hidden", {
		get = function() return hiddenShown end,
		set = SetHiddenButtonsShown,
	})
	page:Range(C["Taille des boutons caches"], "ShadowTranceScale", 50, 200, 5, {
		default = 130,
		fmt = "%d %%",
		after = function(v)
			ScaleHiddenButtons(v)
			if not hiddenShown then
				-- Show them a few seconds so the new size can be seen
				for _, b in ipairs(HiddenButtons()) do ShowFrame(b) if b then b:SetAlpha(1) end end
				C_Timer.After(4, function()
					if not hiddenShown then SetHiddenButtonsShown(false) end
				end)
			end
		end,
	})

	page:Section(T("MODERN_SECTION_NETWORK", "Community"))
	page:Check(T("PRESENCE_OPTION", "Talk to other Necrosis users (new version notice)"), "PingReply", { default = true })
end
