--[[
	Necrosis - modern options: "Summon Queue" page (classic tab 7, XML/Options-SummonQueue.lua)
	Same settings (NecrosisConfig.SummonQueue.*) and same actions as the classic page.
	Page « File d'invocation » : mêmes réglages et mêmes actions que la page classique.
]]

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

-- The queue settings live in a sub-table, created with the same defaults as the classic page
local function Queue()
	NecrosisConfig.SummonQueue = NecrosisConfig.SummonQueue or {
		Enabled = true,
		TriggerCode = "123, summon, inv, +1",
		AutoRemoveInRange = true,
		AudioAlert = true,
		ShowGUI = false,
		MaxQueueSize = 50,
		SyncEnabled = true,
	}
	return NecrosisConfig.SummonQueue
end

Modern.Build.queue = function(page)
	local T = Modern.T
	local function field(key, default)
		return function()
			local v = Queue()[key]
			if v == nil then return default end
			return v
		end
	end
	local function store(key, after)
		return function(v)
			Queue()[key] = v
			if after then after(v) end
		end
	end

	page:Section(T("SUMMON_QUEUE_LABEL", "Summon Queue"))
	page:Check(T("ENABLED", "Enabled"), nil, {
		get = field("Enabled", true),
		set = store("Enabled", function(v) if SummonQueue then SummonQueue.Enabled = v end end),
	})
	page:Field(T("SUMMON_QUEUE_TRIGGER", "Trigger code"), nil, {
		get = field("TriggerCode", "123, summon, inv, +1"),
		set = store("TriggerCode"),
		hint = T("SUMMON_QUEUE_TRIGGER_DESC", "Separate codes with commas: 123, inv, summon"),
	})

	page:Section(T("OPTIONS", "Options"))
	page:Check(T("SUMMON_QUEUE_AUTO_REMOVE", "Auto-remove in range"), nil,
		{ get = field("AutoRemoveInRange", true), set = store("AutoRemoveInRange") })
	page:Check(T("SUMMON_QUEUE_AUDIO", "Audio alert on new summon"), nil,
		{ get = field("AudioAlert", true), set = store("AudioAlert") })
	page:Check(T("SUMMON_QUEUE_SYNC", "Sync with raid"), nil,
		{ get = field("SyncEnabled", true), set = store("SyncEnabled") })

	page:Section(T("SETTINGS", "Settings"))
	page:Range(T("SUMMON_QUEUE_MAX_SIZE", "Max queue size"), nil, 5, 50, 1,
		{ get = field("MaxQueueSize", 20), set = store("MaxQueueSize"), fmt = "%d" })
	page:Range(T("SUMMON_QUEUE_RANGE_CHECK", "Range check interval (s)"), nil, 1, 10, 1,
		{ get = field("RangeCheckInterval", 2), set = store("RangeCheckInterval"), fmt = "%d" })

	page:Section()
	page:Action(T("SUMMON_QUEUE_LABEL", "Summon Queue"), T("SUMMON_QUEUE_SHOW", "Show Queue"), function()
		-- The queue window is a plain frame: it can't be created while in combat
		if InCombatLockdown() or not SummonQueue then return end
		if not SummonQueue.Window then
			SummonQueue:CreateQueueWindow()
			SummonQueue.Window:Show()
		elseif SummonQueue.Window:IsVisible() then
			SummonQueue.Window:Hide()
		else
			SummonQueue.Window:Show()
		end
	end)
	page:Action(T("SUMMON_QUEUE_CLEAR", "Clear"), T("SUMMON_QUEUE_CLEAR", "Clear"), function()
		if not SummonQueue then return end
		SummonQueue:ClearQueue()
		print("|cFF00FF00" .. T("SQ_QUEUE_CLEARED", "Queue cleared") .. "|r")
	end)
end
