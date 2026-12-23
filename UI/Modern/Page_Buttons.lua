--[[
	Necrosis - modern options: "Buttons" page (classic tab 3, XML/Options-Buttons-Forever.lua)
	Which buttons are shown around the sphere, and whether they are attached to it. The mount selection
	(drag a mount from the journal onto a slot) stays on the classic page, reachable with one button.
	Page « Boutons » : affichage des boutons autour de la sphère ; le choix des montures reste sur la page classique.
]]

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

-- Attach / detach the buttons from the sphere (same code as the classic checkbox) || Attache / détache les boutons
local function SetLocked(on)
	if on then
		NecrosisConfig.NecrosisLockServ = true
		Necrosis:ClearAllPoints()
		Necrosis:ButtonSetup()
		Necrosis:NoDrag()
		if not NecrosisConfig.NoDragAll then
			NecrosisButton:RegisterForDrag("LeftButton")
			NecrosisSpellTimerButton:RegisterForDrag("LeftButton")
		end
		return
	end
	NecrosisConfig.NecrosisLockServ = false
	Necrosis:ClearAllPoints()
	local B = Necrosis.Warlock_Buttons
	local names = { B.fire_stone.f, B.spell_stone.f, B.health_stone.f, B.soul_stone.f,
		B.buffs.f, B.mounts.f, B.pets.f, B.curses.f }
	local loc = { -121, -87, -53, -17, 17, 53, 87, 121 }
	NecrosisConfig.FramePosition = NecrosisConfig.FramePosition or {}
	for i, name in ipairs(names) do
		if _G[name] then
			_G[name]:SetPoint("CENTER", "UIParent", "CENTER", loc[i], -100)
			NecrosisConfig.FramePosition[name] = { "CENTER", "UIParent", "CENTER", loc[i], -100 }
		end
	end
	Necrosis:Drag()
	NecrosisConfig.NoDragAll = false
	NecrosisButton:RegisterForDrag("LeftButton")
	NecrosisSpellTimerButton:RegisterForDrag("LeftButton")
end

-- StonePosition[index]: the sign tells whether the button is shown || le signe indique si le bouton est affiché
local function ShownSwitch(page, label, index)
	page:Check(label, nil, {
		get = function() return (NecrosisConfig.StonePosition[index] or index) > 0 end,
		set = function(on)
			local current = NecrosisConfig.StonePosition[index] or index
			NecrosisConfig.StonePosition[index] = on and math.abs(current) or -math.abs(current)
			Necrosis:ButtonSetup()
		end,
	})
end

Modern.Build.buttons = function(page)
	local T = Modern.T
	local B = Necrosis.Config.Buttons

	page:Section()
	page:Check(B["Fixer les boutons autour de la sphere"], "NecrosisLockServ", { set = SetLocked })

	page:Section(B["Boutons Pierres"] or "Stone Buttons")
	-- Forever indices: 1 healthstone, 2 soulstone, 8 firestone, 9 spellstone
	ShownSwitch(page, B.Name[1], 1)
	ShownSwitch(page, B.Name[2], 2)
	ShownSwitch(page, T("SHOW_FIRE_STONE", "Show Firestone button"), 8)
	ShownSwitch(page, T("SHOW_SPELL_STONE", "Show Spellstone button"), 9)

	page:Section(B["Boutons d'Action"] or "Action Buttons")
	-- 3 spell menu, 4 mount, 5 demon menu, 6 curse menu, 7 destroy shards
	ShownSwitch(page, B.Name[3], 3)
	ShownSwitch(page, B.Name[4], 4)
	ShownSwitch(page, B.Name[5], 5)
	ShownSwitch(page, B.Name[6], 6)
	ShownSwitch(page, T("SHOW_DESTROY_SHARDS", "Show Destroy Shards button"), 7)

	page:Section(T("MOUNTS_PAGE_TITLE", "Mounts"))
	page:Action(T("MOUNTS_PAGE_TITLE", "Mounts"), T("MODERN_CLASSIC_BUTTON", "Open classic page"),
		function() Modern.OpenClassic(3) end,
		T("MOUNTS_HELP", "Select your mounts: drag a mount from your collection onto a slot to bind it."))
end
