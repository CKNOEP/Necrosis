--[[
	Necrosis - modern options: "Timers" page (classic tab 5, XML/Options-Timers_retail.lua)
	Same NecrosisConfig keys; the actions reuse the classic handlers (Necrosis.Timer_Click, SymetrieTimer,
	UpdateSpellTimer), so both windows behave the same. The list of spells is rebuilt each time the page is shown.
	Page « Timers » : mêmes clés, et les actions appellent les fonctions de la page classique.
]]

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

Modern.Build.timers = function(page)
	local T = Modern.T
	local types = (Necrosis.Config.Timers and Necrosis.Config.Timers.Type) or {}
	-- 0 = no timer, 1 = graphical, 2 = text (TimerType is the dropdown index minus one)
	local function typeNow() return NecrosisConfig.TimerType or 1 end

	page:Section(T("TIMER_SETTINGS", "Timer Settings"))
	local options = {}
	for i, text in ipairs(types) do options[#options + 1] = { i - 1, text } end
	page:Choice(Necrosis.Config.Timers["Type de timers"] or "Type", "TimerType", options, {
		default = 1,
		set = function(v)
			-- Same code path as the classic dropdown: it stores TimerType and refreshes the display
			if Necrosis.Timer_Click then
				Necrosis.Timer_Click({ GetID = function() return v + 1 end })
			else
				NecrosisConfig.TimerType = v
			end
		end,
		after = function() page:Refresh() end,
	})
	page:Check(T("SHOW_SPELL_TIMER", "Show Timer Button"), "ShowSpellTimers", {
		after = function(on)
			local f = Necrosis.Warlock_Buttons and Necrosis.Warlock_Buttons.timer and _G[Necrosis.Warlock_Buttons.timer.f]
			if f then
				if on then f:Show() else f:Hide() end
			end
		end,
	})
	page:Check(T("TIMER_ON_LEFT", "Show Timers on Left"), "SpellTimerPos", {
		get = function() return NecrosisConfig.SpellTimerPos == -1 end,
		set = function(on) if Necrosis.SymetrieTimer then Necrosis:SymetrieTimer(on) end end,
		enabled = function() return typeNow() ~= 0 end,
	})
	page:Check(T("TIMER_UPWARD", "Show Timers Upward"), "SensListe", {
		get = function() return NecrosisConfig.SensListe == -1 end,
		set = function(on) NecrosisConfig.SensListe = on and -1 or 1 end,
		enabled = function() return typeNow() == 1 end,
	})
	page:Range(T("TIMER_ALPHA", "Transparency"), "NecrosisAlphaBar", 1, 100, 1, {
		default = 100,
		fmt = "%d",
		set = function(v) NecrosisConfig.NecrosisAlphaBar = math.floor(v) end,
	})

	-- One switch per spell the client knows || Un interrupteur par sort connu du client
	if not NecrosisConfig.Timers then return end
	page:Section(T("SELECT_TIMERS", "Spell timers"))
	for i, timer in ipairs(NecrosisConfig.Timers) do
		if not timer.usage then break end
		-- A spell the client has no name for does not exist here: no row (same rule as the classic page)
		local name = Necrosis.GetSpellName(timer.usage)
		if name and name ~= "" and name ~= "Unknown" then
			page:Check(name, nil, {
				get = function() return NecrosisConfig.Timers[i] and NecrosisConfig.Timers[i].show end,
				set = function(on) if Necrosis.UpdateSpellTimer then Necrosis.UpdateSpellTimer(i, on) end end,
			})
		end
	end
end
