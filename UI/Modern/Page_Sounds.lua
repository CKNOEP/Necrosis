--[[
	Necrosis - modern options: "Sounds" page (new, no classic equivalent). Data and functions: Sounds-Forever.lua.
	- Necrosis alerts: one switch per sound + the output channel (the volume of a channel is set in the game's sound options).
	- On-screen proc sound (SpellActivations): switch + output channel.
	- Game spell sounds: mute a family of sound files (Shadow Bolt, Immolate...) or a custom file ID.
	Page « Sons » : alertes de Necrosis, son des procs, coupure de sons de sorts du jeu.
]]

local _, SAO = ...

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

local function ChannelOptions()
	return {
		{ "SFX",      _G.FX_VOLUME or "Sound effects" },
		{ "Master",   _G.MASTER_VOLUME or "Master" },
		{ "Dialog",   _G.DIALOG_VOLUME or "Dialog" },
		{ "Ambience", _G.AMBIENCE_VOLUME or "Ambience" },
		{ "Music",    _G.MUSIC_VOLUME or "Music" },
	}
end

local function SpellLabel(group)
	local name
	if group.spell then
		if C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(group.spell)
		elseif GetSpellInfo then name = GetSpellInfo(group.spell) end
	end
	if group.key == "shadowfire" then return (name or "Searing Pain") .. " / Shadowfire" end
	if group.key == "generic" then return Modern.T("SND_GENERIC", group.name) end
	return name or group.name
end

Modern.Build.sounds = function(page)
	local T = Modern.T
	local cfg = Necrosis.SoundsConfig
	local alertsEnabled = function() return NecrosisConfig.Sound end

	-- 1. Necrosis alerts
	page:Section(T("SND_SECTION_ALERTS", "Necrosis alerts"))
	page:Check(T("SND_ENABLE", "Enable Necrosis sounds"), "Sound", {
		default = true,
		after = function() if Necrosis.UpdateTranceSound then Necrosis.UpdateTranceSound() end end,
	})
	local alerts = {
		{ "Fear",         T("SND_FEAR", "Anti-fear sound"),              Necrosis.Sound and Necrosis.Sound.Fear },
		{ "Backlash",     T("SND_BACKLASH", "Backlash / Molten Core sound"), Necrosis.Sound and Necrosis.Sound.Backlash },
		{ "ShadowTrance", T("SND_TRANCE", "Shadow Trance sound"),        Necrosis.Sound and Necrosis.Sound.ShadowTrance },
		{ "EnslaveEnd",   T("SND_ENSLAVE", "End of Enslave Demon sound"), Necrosis.Sound and Necrosis.Sound.EnslaveEnd },
		{ "SoulstoneEnd", T("SND_SOULSTONE", "End of Soulstone sound"),  Necrosis.Sound and Necrosis.Sound.SoulstoneEnd },
	}
	for _, a in ipairs(alerts) do
		page:Check(a[2], nil, {
			indent = 1,
			enabled = alertsEnabled,
			get = function() return cfg().alerts[a[1]] ~= false end,
			set = function(on) cfg().alerts[a[1]] = on and true or false end,
			after = function() if Necrosis.UpdateTranceSound then Necrosis.UpdateTranceSound() end end,
		})
	end
	page:Choice(T("SND_CHANNEL", "Output channel"), nil, ChannelOptions, {
		get = function() return cfg().channel or "SFX" end,
		set = function(v) cfg().channel = v end,
		hint = T("SND_CHANNEL_HINT", "Its volume is set in the game's sound options. Shadow Trance is played by the game itself."),
	})
	page:Action(T("SND_TEST", "Test"), T("SND_TEST_BUTTON", "Play a sound"), function()
		local s = Necrosis.Sound and Necrosis.Sound.Fear
		if s then PlaySoundFile(s, cfg().channel or "SFX") end
	end)

	-- 2. On-screen proc sound (SpellActivations)
	page:Section(T("SND_SECTION_PROC", "Proc effects (on screen)"))
	local db = SpellActivationOverlayDB
	page:Check(T("SND_PROC_ON", "Play a sound when an effect appears"), nil, {
		get = function() return not (SpellActivationOverlayDB and SpellActivationOverlayDB.alert and SpellActivationOverlayDB.alert.sound == 0) end,
		set = function(on)
			local d = SpellActivationOverlayDB
			if d and d.alert then d.alert.sound = on and 1 or 0 end
			if SAO and SAO.ApplySpellAlertSound then SAO:ApplySpellAlertSound() end
		end,
	})
	page:Choice(T("SND_PROC_CHANNEL", "Proc sound channel"), nil, ChannelOptions, {
		get = function() return cfg().procChannel or "SFX" end,
		set = function(v) cfg().procChannel = v end,
	})
	page:Action(T("SND_TEST", "Test"), T("SND_TEST_BUTTON", "Play a sound"), function()
		if SAO and SAO.PlaySpellAlertSound then SAO:PlaySpellAlertSound() end
	end)

	-- 3. Game spell sounds
	page:Section(T("SND_SECTION_SPELLS", "Spell sounds of the game"))
	page:Note(T("SND_SPELLS_NOTE", "Mutes the game's sound files of a spell, for everyone who plays them. The groups come from the files' names: try them in game. Takes effect at once."))
	for _, g in ipairs(Necrosis.SoundGroups or {}) do
		page:Check(SpellLabel(g), nil, {
			get = function() return cfg().muted[g.key] and true or false end,
			set = function(on) Necrosis:SetGroupMuted(g.key, on) end,
			hint = T("SND_MUTE", "Mute"),
		})
	end

	page:Section(T("SND_SECTION_CUSTOM", "Other sounds (file ID)"))
	local pending
	page:Field(T("SND_CUSTOM_ADD", "Sound file ID to mute"), nil, {
		numeric = true,
		get = function() return pending end,
		set = function(v)
			local id = tonumber(v)
			if id and id > 0 then Necrosis:SetCustomMuted(id, true) end
			pending = nil
		end,
		hint = T("SND_CUSTOM_HINT", "Type an ID then press Enter. IDs are listed on wow.tools or wowhead (Sounds tab of a spell)."),
	})
	page:Action(T("SND_CUSTOM_LIST", "Muted IDs"), T("SND_CUSTOM_CLEAR", "Unmute all"), function()
		Necrosis:ClearCustomMutes()
		print("|cff9482c9Necrosis:|r custom sound IDs unmuted.")
	end, (function()
		local n = 0
		for _ in pairs(cfg().custom) do n = n + 1 end
		return n .. " " .. T("SND_CUSTOM_COUNT", "custom ID(s) muted")
	end)())
end
