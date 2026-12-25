--[[
	Necrosis - modern options: "Sphere" page (classic tab 2, XML/Options-Sphere-Forever.lua)
	Same NecrosisConfig keys and the same refresh calls as the classic page.
	Page « Sphère » : mêmes clés et mêmes appels de rafraîchissement que la page classique.
]]

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

-- Skin names stored in NecrosisConfig.NecrosisColor, in the order of Necrosis.Config.Sphere.Colour
local SKINS = { "Rose", "Bleu", "Orange", "Turquoise", "Violet1", "Violet2", "666", "X" }
local SKIN_LABELS = { "ROSE", "BLEU", "ORANGE", "TURQUOISE", "VIOLET1", "VIOLET2", "666", "X" }

local function MainFrame() return _G[Necrosis.Warlock_Buttons.main.f] end

local function RefreshCounters()
	Necrosis:UpdateHealth()
	Necrosis:UpdateMana()
	Necrosis:BagExplore()
end

-- The main button is a secure frame: its attributes can't change in combat, so the change waits for the end of the fight
-- Le bouton principal est sécurisé : le changement attend la fin du combat
local function ApplyMainSpells()
	Necrosis.ModernKit.AfterCombat("mainspells", function() Necrosis:MainButtonAttribute() end)
end

-- Lock / unlock the dragging of all the Necrosis frames (same code as the classic checkbox)
local function SetNoDrag(on)
	local B = Necrosis.Warlock_Buttons
	local others = { _G[B.trance.f], _G[B.backlash.f], _G[B.anti_fear.f], _G[B.elemental.f], _G[B.demon.f] }
	local mode = on and "" or "LeftButton"
	if on then
		Necrosis:NoDrag()
	elseif not NecrosisConfig.NecrosisLockServ then
		Necrosis:Drag()
	end
	NecrosisButton:RegisterForDrag(mode)
	NecrosisSpellTimerButton:RegisterForDrag(mode)
	for _, f in pairs(others) do f:RegisterForDrag(mode) end
	NecrosisConfig.NoDragAll = on and true or false
end

Modern.Build.sphere = function(page)
	local T = Modern.T
	local S = Necrosis.Config.Sphere
	local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

	page:Section()
	page:Check(Necrosis.Config.Misc["Verrouiller Necrosis sur l'interface"], "NoDragAll", { set = SetNoDrag })
	page:Range(S["Taille de la sphere"], "NecrosisButtonScale", 50, 200, 1, {
		default = 100,
		fmt = "%d %%",
		after = function(v)
			local f = MainFrame()
			-- SetScale on the secure sphere is forbidden in combat: replayed at PLAYER_REGEN_ENABLED
			if InCombatLockdown() then
				Necrosis.SphereScalePending = true
			elseif f then
				f:SetScale(v / 100)
			end
			Necrosis:ButtonSetup()
		end,
	})

	page:Section(Necrosis.Config.Buttons["Rotation des boutons"])
	page:Range(Necrosis.Config.Buttons["Rotation des boutons"], "NecrosisAngle", 0, 360, 9, {
		default = 180,
		fmt = "%d°",
		after = function() Necrosis:ButtonSetup() end,
	})
	page:Range((L and L["SLIDER_BUTTON_SPACING"]) or "Spacing", "NecrosisButtonSpacing", 0.5, 2.0, 0.1, {
		default = 1.0,
		fmt = "%.1f x",
		tip = L and L["SLIDER_BUTTON_SPACING_TIP"],
		after = function() Necrosis:ButtonSetup() end,
	})
	page:Range((L and L["SLIDER_BUTTON_RADIUS"]) or "Radius", "NecrosisButtonRadius", 0.8, 1.2, 0.05, {
		default = 1.0,
		fmt = "%.2f x",
		tip = L and L["SLIDER_BUTTON_RADIUS_TIP"],
		after = function() Necrosis:ButtonSetup() end,
	})

	page:Section(S["Skin de la pierre Necrosis"])
	local skins = {}
	for i, key in ipairs(SKINS) do skins[i] = { key, (L and L[SKIN_LABELS[i]]) or key } end
	page:Choice(S["Skin de la pierre Necrosis"], "NecrosisColor", skins, {
		set = function(v)
			NecrosisConfig.NecrosisColor = v
			local f = MainFrame()
			if f then
				pcall(function() f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\" .. v .. "\\Shard0") end)
			end
		end,
	})
	-- The classic dropdown skips the second entry (demon stones) of the "event" list
	page:Choice(S["Evenement montre par la sphere"], "Circle", {
		{ 1, S.Count[1] }, { 2, S.Count[3] },
	}, {
		default = 1,
		set = function(v)
			NecrosisConfig.Circle = v
			RefreshCounters()
			if Necrosis.UpdatePower then Necrosis:UpdatePower() end
		end,
	})

	page:Section(S["Afficher le compteur numerique"])
	page:Check(S["Afficher le compteur numerique"], "ShowCount", { default = false })
	local counts = {}
	for i, text in ipairs(S.CountType) do counts[i] = { i, text } end
	page:Choice(S["Type de compteur numerique"], "CountType", counts, {
		default = 1,
		set = function(v)
			NecrosisConfig.CountType = v
			if NecrosisShardCount then NecrosisShardCount:SetText("") end
			RefreshCounters()
		end,
	})

	-- Spells cast by a click and by shift+click on the sphere; unknown spells are not offered
	local function spellChoices(current)
		local list = {}
		for _, id in ipairs(Necrosis.GetMainSpellList()) do
			if id == current or Necrosis.IsSpellKnown(id) then
				list[#list + 1] = { id, Necrosis.GetSpellName(id) }
			end
		end
		return list
	end
	page:Section(S["Sort caste par la sphere"])
	page:Choice(S["Sort caste par la sphere"], "MainSpell", function() return spellChoices(NecrosisConfig.MainSpell) end, {
		set = function(v) NecrosisConfig.MainSpell = v ApplyMainSpells() end,
	})
	page:Choice(S["Sort caste par la sphere2"], "MainSpell2", function() return spellChoices(NecrosisConfig.MainSpell2) end, {
		set = function(v) NecrosisConfig.MainSpell2 = v ApplyMainSpells() end,
	})
end
