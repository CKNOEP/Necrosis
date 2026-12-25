--[[
	Necrosis - modern options: "Reminders" page (classic tab 8, Reminder-Forever.lua)
	Same settings (NecrosisConfig.Reminder.*). Each reminder gets one dropdown: Off / Always / In raid, which replaces
	the classic checkbox + "when" button pair (Items[key] and Raid[key] are still stored the same way).
	Page « Rappels » : une liste Désactivé / Toujours / En raid remplace la case + le bouton de la page classique.
]]

local Modern = Necrosis.Modern
local Kit = Necrosis.ModernKit
Modern.Build = Modern.Build or {}

Modern.Build.reminder = function(page)
	local data = Necrosis.ReminderData
	if not data then
		page:Section()
		page:Note("Reminder-Forever.lua is not loaded.")
		return
	end
	local Text, config = data.text, data.config
	local function update() Necrosis:ReminderUpdate() end

	page:Section()
	page:Check(Text("REM_ENABLE"), nil, {
		get = function() return config().Enabled end,
		set = function(on) config().Enabled = on and true or false end,
		after = update,
	})
	-- Preview is a session toggle (not saved) that switches off when the page is hidden
	page:Check(Text("REM_PREVIEW"), nil, {
		get = function() return Necrosis.ReminderPreview end,
		set = function(on) Necrosis.ReminderPreview = on and true or false end,
		after = update,
	})
	page.frame:HookScript("OnHide", function()
		Necrosis.ReminderPreview = false
		update()
	end)
	-- The label carries the value ("Warn 2 min before the end"), so the readout on the right stays empty
	local function minutesLabel() return string.format(Text("REM_MINUTES"), config().Minutes) end
	local minutes
	minutes = page:Range(minutesLabel(), nil, 1, 5, 1, {
		get = function() return config().Minutes end,
		set = function(v) config().Minutes = math.floor(v + 0.5) end,
		after = function()
			minutes.label:SetText(minutesLabel())
			update()
		end,
		fmt = "",
	})

	page:Section(Text("REM_HEADER_ALWAYS") .. " / " .. Text("REM_HEADER_RAID"))
	local states = {
		{ "off", OFF or "Off" },
		{ "always", Text("REM_HEADER_ALWAYS") },
		{ "raid", Text("REM_HEADER_RAID") },
	}
	for _, r in ipairs(data.list) do
		page:Choice(Text(r.label), nil, states, {
			get = function()
				local c = config()
				if not c.Items[r.key] then return "off" end
				return c.Raid[r.key] and "raid" or "always"
			end,
			set = function(v)
				local c = config()
				c.Items[r.key] = (v ~= "off")
				if v ~= "off" then c.Raid[r.key] = (v == "raid") end
			end,
			after = update,
		})
	end

	page:Section(Text("REM_WEAPON"))
	local weapons = {}
	for _, w in ipairs(data.weapons) do
		weapons[#weapons + 1] = { w.key, Text("REM_WEAPON_" .. string.upper(w.key)) }
	end
	page:Choice(Text("REM_WEAPON_CHOICE"), nil, weapons, {
		get = function() return config().Weapon end,
		set = function(v) config().Weapon = v end,
		after = update,
	})
end
