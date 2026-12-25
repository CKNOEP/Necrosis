--[[
	Necrosis - modern options: "Menus" page (classic tab 4, XML/Options-Menus_retail.lua)
	Same NecrosisConfig keys and the same menu refreshes as the classic page. The menus are secure frames, so every
	change that rebuilds or moves them waits for the end of a fight (Kit.AfterCombat).
	Page « Menus » : mêmes clés ; les menus sont sécurisés, donc toute reconstruction attend la fin du combat.
]]

local Modern = Necrosis.Modern
local Kit = Necrosis.ModernKit
Modern.Build = Modern.Build or {}

local function Rebuild()
	Kit.AfterCombat("createmenu", function() Necrosis:CreateMenu() end)
end

local function Move(menu)
	Kit.AfterCombat("ofxy" .. menu, function() Necrosis:SetOfxy(menu) end)
end

-- Hovering a slider opens the menu so the change can be seen, leaving it closes it again (nothing in combat)
-- Le survol d'un curseur ouvre le menu, la sortie le referme
local function PreviewMenu(f, open)
	if not f or InCombatLockdown() then return end
	f.necPreviewWanted = open
	local kids = { f:GetChildren() }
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
	elseif not InCombatLockdown() then
		f:SetAttribute("state", state)
	end
end

local function MenuFrame(key) return _G[Necrosis.Warlock_Buttons[key].f] end

-- Missing tables (old saved variables) get the same defaults as the classic page
local function EnsureDefaults()
	local c = NecrosisConfig
	if not c.AutomaticMenu then c.AutomaticMenu = false end
	if c.ClosingMenu == nil then c.ClosingMenu = true end
	if not c.BlockedMenu then c.BlockedMenu = false end
	if not c.BanishScale then c.BanishScale = 100 end
	c.BuffMenuPos = c.BuffMenuPos or { x = 1, y = 0, direction = 1 }
	c.BuffMenuDecalage = c.BuffMenuDecalage or { x = 1, y = 26 }
	c.PetMenuPos = c.PetMenuPos or { x = 1, y = 0, direction = 1 }
	c.PetMenuDecalage = c.PetMenuDecalage or { x = 1, y = 26 }
	c.CurseMenuPos = c.CurseMenuPos or { x = 1, y = 0, direction = 1 }
	c.CurseMenuDecalage = c.CurseMenuDecalage or { x = 1, y = 26 }
end

-- Options common to the three sub menus (buffs, demons, curses)
local function SubMenu(page, M, title, key, posKey, offsetKey, spacingKey, menu)
	local T = Modern.T
	page:Section(title)
	page:Choice(M["Orientation du menu"], nil, function()
		local list = {}
		for i, text in ipairs(M.Orientation) do list[i] = { i, text } end
		return list
	end, {
		get = function()
			local pos = NecrosisConfig[posKey]
			if pos.x ~= 0 then return 1 end
			return pos.y > 0 and 2 or 3
		end,
		set = function(id)
			local pos = NecrosisConfig[posKey]
			if id == 1 then pos.x, pos.y = 1, 0
			elseif id == 2 then pos.x, pos.y = 0, 1
			else pos.x, pos.y = 0, -1 end
			Rebuild()
		end,
	})
	page:Check(M["Changer la symetrie verticale des boutons"], nil, {
		get = function() return NecrosisConfig[posKey].direction < 0 end,
		set = function(on)
			NecrosisConfig[posKey].direction = on and -1 or 1
			Rebuild()
		end,
	})
	local hover = {
		onEnter = function() SetState(MenuFrame(key), "Bloque") end,
		onLeave = function() SetState(MenuFrame(key), "Ferme") end,
	}
	for _, axis in ipairs({ "x", "y" }) do
		page:Range(T(axis == "x" and "OFFSET_X" or "OFFSET_Y", axis == "x" and "Offset X" or "Offset Y"), nil, -65, 65, 1, {
			get = function() return NecrosisConfig[offsetKey][axis] end,
			set = function(v)
				NecrosisConfig[offsetKey][axis] = v
				Move(menu)
			end,
			fmt = "%d",
			onEnter = hover.onEnter,
			onLeave = hover.onLeave,
		})
	end
	-- Spacing between the buttons of the sub menu (Forever secure menus only)
	if Necrosis.HasMenuSpacing then
		page:Range(T("MENU_SPACING", "Button spacing"), spacingKey, 0, 20, 1, {
			default = 0,
			fmt = "%d",
			set = function(v) NecrosisConfig[spacingKey] = math.floor(v + 0.5) end,
			after = function() Move(menu) end,
			onEnter = hover.onEnter,
			onLeave = hover.onLeave,
		})
	end
end

Modern.Build.menus = function(page)
	local T = Modern.T
	local M = Necrosis.Config.Menus
	EnsureDefaults()
	local function free() return not NecrosisConfig.BlockedMenu end

	page:Section(M["Options Generales"])
	page:Check(M["Afficher les menus en permanence"], "BlockedMenu", {
		after = function(on)
			local state = on and "Bloque" or "Ferme"
			SetState(MenuFrame("pets"), state)
			SetState(MenuFrame("buffs"), state)
			SetState(MenuFrame("curses"), state)
		end,
	})
	page:Check(M["Afficher automatiquement les menus en combat"], "AutomaticMenu", {
		enabled = free,
		after = function(on)
			if not on then
				SetState(MenuFrame("pets"), "Ferme")
				SetState(MenuFrame("buffs"), "Ferme")
				SetState(MenuFrame("curses"), "Ferme")
			end
		end,
	})
	if Necrosis.HasHideUnlearned then -- Forever only
		page:Check(T("HIDE_UNLEARNED", "Hide spells not learned yet"), "HideUnlearned", {
			after = function() Rebuild() end,
		})
	end
	page:Check(M["Fermer le menu apres un clic sur un de ses elements"], "ClosingMenu", {
		enabled = free,
		after = function() Rebuild() end,
	})
	page:Range(M["Taille du bouton Banir"], "BanishScale", 50, 200, 5, {
		default = 100,
		fmt = "%d %%",
		after = function(v)
			local f = MenuFrame("banish")
			if f and not InCombatLockdown() then f:SetScale(v / 100) end
		end,
	})

	SubMenu(page, M, M["Menu des Buffs"], "buffs", "BuffMenuPos", "BuffMenuDecalage", "BuffMenuSpacing", "Buff")

	SubMenu(page, M, M["Menu des Demons"], "pets", "PetMenuPos", "PetMenuDecalage", "PetMenuSpacing", "Pet")
	-- Which demons appear in the menu; a demon whose spell is not known can't be shown || Démons affichés dans le menu
	NecrosisConfig.PetShow = NecrosisConfig.PetShow or {}
	for i, name in ipairs(Necrosis.Translation.DemonName) do
		-- same test as the menu itself (Warlock_Lists.pets), not the display names
		local entry = Necrosis.Warlock_Lists.pets[i]
		local known = entry and Necrosis.IsSpellKnown(entry.high_of)
		if not known then
			NecrosisConfig.PetShow[i] = nil -- forgotten until the spell is learned
		elseif NecrosisConfig.PetShow[i] == nil then
			NecrosisConfig.PetShow[i] = true
		end
		page:Check(name, nil, {
			get = function() return NecrosisConfig.PetShow[i] ~= false end,
			set = function(on)
				if not known then return end
				NecrosisConfig.PetShow[i] = on and true or false
				Rebuild()
			end,
			enabled = function() return known end,
		})
	end

	SubMenu(page, M, M["Menu des Maledictions"], "curses", "CurseMenuPos", "CurseMenuDecalage", "CurseMenuSpacing", "Curse")
	NecrosisConfig.CurseShow = NecrosisConfig.CurseShow or {}
	for i, curse in ipairs(Necrosis.Warlock_Lists.curses) do
		local label = curse.f_ptr
		local name = Necrosis.GetSpellName and Necrosis.GetSpellName(label)
		if name and name ~= "" and name ~= "Unknown" then label = name end
		page:Check(label, nil, {
			get = function() return NecrosisConfig.CurseShow[i] ~= false end,
			set = function(on)
				NecrosisConfig.CurseShow[i] = on and true or false
				Rebuild()
			end,
		})
	end
end
