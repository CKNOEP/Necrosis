--[[
    Necrosis - Reminders (Forever)
    Shows a small bar with one icon per important warlock buff or consumable that is missing or about to expire.
    Affiche une petite barre avec une icône par buff ou consommable important absent ou bientôt terminé.

    Out of combat only: this client forbids reading auras and showing clickable buttons in combat.
    Hors combat seulement : le client interdit de lire les auras et d'afficher des boutons cliquables en combat.
--]]

local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

local ICON_SIZE = 36
local ICON_GAP = 6
local MAX_AURAS = 60

-- Order of the icons on the bar and of the check boxes || Ordre des icônes et des cases
-- raid = default of the "In raid / Always" switch || valeur par défaut du choix « En raid / Toujours »
local REMINDERS = {
	{key = "armor",        label = "REM_ARMOR",       default = true},
	{key = "weapon",       label = "REM_WEAPON",      default = true},
	{key = "soullink",     label = "REM_SOULLINK",    default = true},
	{key = "sacrifice",    label = "REM_SACRIFICE",   default = true},
	{key = "healthstone",  label = "REM_HEALTHSTONE", default = true},
	{key = "soulstone",    label = "REM_SOULSTONE",   default = true},
	{key = "food",         label = "REM_FOOD",        default = true},
	{key = "flask",        label = "REM_FLASK",       default = true,  raid = true, items = {13512}},
	{key = "arcane",       label = "REM_ARCANE",      default = true,  raid = true, items = {13454}},
	{key = "shadow",       label = "REM_SHADOW",      default = true,  raid = true, items = {9264}},
	{key = "fire",         label = "REM_FIRE",        default = false, raid = true, items = {6373}},
	{key = "stats",        label = "REM_STATS",       default = false, raid = true, items = {250337}},
	{key = "potion",       label = "REM_POTION",      default = true,  raid = true, items = {250937}},
}

-- Item applied on the weapon, chosen by the player || Objet appliqué sur l'arme, au choix
local WEAPONS = {
	{key = "firestone",  usage = "firestone",  list = "fire_stones"},
	{key = "spellstone", usage = "spellstone", list = "spell_stones"},
	{key = "oil",        items = {20750}},
}

-- Spell ids used to get the localized aura names, whatever the rank
-- Identifiants servant à obtenir le nom localisé des auras, quel que soit le rang
local AURA_SPELLS = {
	armor     = {687, 696, 706, 1086, 11733, 11734, 11735},
	soullink  = {19028, 25228},
	sacrifice = {18789, 18790, 18791, 18792, 35701},
	soulstone = {20707, 20762, 20763, 20764, 20765},
	food      = {19705}, -- "Well Fed"
}

local bar, buttons = nil, {}
local ticker

local function Text(key)
	return (L and L[key]) or key
end

local function Config()
	if not NecrosisConfig then return nil end
	local c = NecrosisConfig.Reminder
	if not c then
		c = {Enabled = false, Minutes = 2, Weapon = "firestone", Items = {}, Raid = {}}
		NecrosisConfig.Reminder = c
	end
	c.Items = c.Items or {}
	c.Raid = c.Raid or {}
	for _, r in ipairs(REMINDERS) do
		if c.Items[r.key] == nil then c.Items[r.key] = r.default end
		if c.Raid[r.key] == nil then c.Raid[r.key] = r.raid or false end
	end
	return c
end

-- Shared with the modern options window (UI/Modern/Page_Reminder.lua) || Partagé avec la fenêtre d'options moderne
Necrosis.ReminderData = {list = REMINDERS, weapons = WEAPONS, config = Config, text = Text}

local function IsSecret(v)
	return issecretvalue ~= nil and issecretvalue(v)
end

local function SpellName(id)
	if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
	return (GetSpellInfo(id))
end

local function SpellIcon(id)
	if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
	return GetSpellTexture(id)
end

local function ItemCount(id)
	if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(id) end
	return GetItemCount(id)
end

local function ItemIcon(id)
	if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
	return GetItemIcon(id)
end

-- Name and spell id of the effect of an item || Nom et identifiant de l'effet d'un objet
local function ItemSpell(id)
	local get = (C_Item and C_Item.GetItemSpell) or GetItemSpell
	local name, spellID = get(id)
	if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
	return name, spellID
end

-- First item of the list that is in the bags || Premier objet de la liste présent dans les sacs
local function OwnedItem(ids)
	for _, id in ipairs(ids) do
		if ItemCount(id) > 0 then return id end
	end
end

local function ListIds(listName)
	local ids = {}
	for _, v in pairs(Necrosis.Warlock_Lists[listName] or {}) do ids[#ids + 1] = v.id end
	-- best rank first || meilleur rang d'abord
	table.sort(ids, function(a, b) return a > b end)
	return ids
end

local function Known(usage)
	return Necrosis.IsSpellKnown(usage)
end

local function CastName(usage)
	return Necrosis.GetSpellCastName(usage)
end

------------------------------------------------------------------------------------------------------
-- AURAS
------------------------------------------------------------------------------------------------------
-- Returns the player's auras indexed by name and spell id, or nil when the client restricts them
-- Renvoie les auras du joueur par nom et identifiant, ou nil quand le client les interdit
local function ReadPlayerAuras()
	local found = {}
	for i = 1, MAX_AURAS do
		local aura, restricted = NecrosisCompat.GetPlayerAuraByIndex(i)
		if restricted then return nil end
		if not aura then break end
		local name, id, expires = aura.name, aura.spellId, aura.expirationTime
		local left = math.huge
		if not IsSecret(expires) and expires and expires > 0 then left = expires - GetTime() end
		if not IsSecret(name) and name then found[name] = left end
		if not IsSecret(id) and id then found[id] = left end
	end
	return found
end

-- Time left of the first aura that matches one of the spell ids || Temps restant de la première aura correspondante
local function TimeLeft(auras, ids)
	for _, id in ipairs(ids) do
		local name = SpellName(id)
		local left = auras[id] or (name and auras[name])
		if left then return left end
	end
end

-- Is there a soulstone from the player on someone in the group? || Une pierre d'âme du joueur est-elle active ?
local function SoulstoneLeft()
	local names = {}
	for _, id in ipairs(AURA_SPELLS.soulstone) do
		local n = SpellName(id)
		if n then names[n] = true end
	end

	local units = {"player"}
	if IsInRaid() then
		for i = 1, GetNumGroupMembers() do units[#units + 1] = "raid"..i end
	elseif IsInGroup() then
		for i = 1, GetNumSubgroupMembers() do units[#units + 1] = "party"..i end
	end

	for _, unit in ipairs(units) do
		for i = 1, MAX_AURAS do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i)
			if not ok or not aura then break end
			local name, source, expires = aura.name, aura.sourceUnit, aura.expirationTime
			if not IsSecret(name) and names[name]
				and not IsSecret(source) and source and UnitIsUnit(source, "player") then
				if not IsSecret(expires) and expires and expires > 0 then return expires - GetTime() end
				return math.huge
			end
		end
	end
end

------------------------------------------------------------------------------------------------------
-- WHAT IS MISSING || CE QUI MANQUE
------------------------------------------------------------------------------------------------------
-- Each check returns nil when nothing is to be said, otherwise {icon, left, macro, hint}
local checks = {}

local function Missing(left, limit)
	return not left or left <= limit
end

checks.armor = function(auras, limit)
	local usage = (Known("fel_armor") and "fel_armor") or (Known("armor") and "armor")
	if not usage then return end
	local left = TimeLeft(auras, AURA_SPELLS.armor)
	if not left and Known("fel_armor") then left = TimeLeft(auras, {403619}) end
	if not Missing(left, limit) then return end
	local id = Necrosis.Warlock_Spell_Use[usage]
	return {icon = SpellIcon(id), left = left, macro = "/cast "..CastName(usage)}
end

checks.weapon = function(_, limit, config)
	local choice = WEAPONS[1]
	for _, w in ipairs(WEAPONS) do
		if w.key == config.Weapon then choice = w end
	end
	if choice.usage and not Known(choice.usage) then return end

	local enchanted, ms = GetWeaponEnchantInfo()
	local left = enchanted and ((ms or 0) / 1000) or nil
	if not Missing(left, limit) then return end

	local item = OwnedItem(choice.items or ListIds(choice.list))
	if item then
		return {icon = ItemIcon(item), left = left, macro = "/use item:"..item.."\n/use 16", hint = "REM_CLICK_APPLY"}
	elseif choice.usage then
		local id = Necrosis.Warlock_Spell_Use[choice.usage]
		return {icon = SpellIcon(id), left = left, macro = "/cast "..CastName(choice.usage), hint = "REM_CLICK_CREATE"}
	end
	return {icon = ItemIcon(choice.items[1]), left = left, hint = "REM_NOT_IN_BAGS"}
end

checks.soullink = function(auras, limit)
	if not Known("link") or not UnitExists("pet") then return end
	local left = TimeLeft(auras, AURA_SPELLS.soullink)
	if not Missing(left, limit) then return end
	return {icon = SpellIcon(19028), left = left, macro = "/cast "..CastName("link")}
end

checks.sacrifice = function(auras, limit)
	if not Known("sacrifice") then return end
	-- Forever: the sacrifice buff stays with another demon out, so it is checked apart from Soul Link
	-- Forever : le buff reste avec un autre démon, il se vérifie indépendamment du Lien spirituel
	local left = TimeLeft(auras, AURA_SPELLS.sacrifice)
	if not Missing(left, limit) then return end
	local result = {icon = SpellIcon(18788), left = left, hint = "REM_SUMMON_FIRST"}
	if UnitExists("pet") then
		result.macro = "/cast "..CastName("sacrifice")
		result.hint = "REM_CLICK_SACRIFICE"
	end
	return result
end

checks.healthstone = function()
	if not Known("healthstone") or OwnedItem(ListIds("health_stones")) then return end
	local id = Necrosis.Warlock_Spell_Use["healthstone"]
	return {icon = SpellIcon(id), macro = "/cast "..CastName("healthstone"), hint = "REM_CLICK_CREATE"}
end

checks.soulstone = function(_, limit)
	if not Known("soulstone") then return end
	local item = OwnedItem(ListIds("soul_stones"))
	-- Stone still on cooldown: nothing can be done || Pierre en recharge : rien à faire
	if item then
		local get = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
		local start, duration = get(item)
		if start and not IsSecret(start) and start > 0 and duration > 2 and start + duration - GetTime() > limit then return end
	end
	local left = SoulstoneLeft()
	if not Missing(left, limit) then return end
	if item then
		return {icon = ItemIcon(item), left = left, macro = "/use [@target,help,nodead][@player] item:"..item, hint = "REM_CLICK_SOULSTONE"}
	end
	local id = Necrosis.Warlock_Spell_Use["soulstone"]
	return {icon = SpellIcon(id), left = left, macro = "/cast "..CastName("soulstone"), hint = "REM_CLICK_CREATE"}
end

checks.food = function(auras, limit)
	local left = TimeLeft(auras, AURA_SPELLS.food)
	if not Missing(left, limit) then return end
	local item = OwnedItem({13935})
	if item then
		return {icon = ItemIcon(item), left = left, macro = "/use item:"..item, hint = "REM_CLICK_USE"}
	end
	return {icon = ItemIcon(13935), left = left, hint = "REM_NOT_IN_BAGS"}
end

-- Flask and elixirs: the buff is the effect of the item || Flacon et élixirs : le buff est l'effet de l'objet
local function CheckConsumable(reminder, auras, limit)
	local left
	for _, item in ipairs(reminder.items) do
		local name, spellID = ItemSpell(item)
		-- Item data not loaded yet: say nothing rather than a false alarm || Objet pas encore chargé : rien
		if not name then return end
		left = left or auras[spellID] or auras[name]
	end
	if not Missing(left, limit) then return end
	local item = OwnedItem(reminder.items)
	if item then
		return {icon = ItemIcon(item), left = left, macro = "/use item:"..item, hint = "REM_CLICK_USE"}
	end
	return {icon = ItemIcon(reminder.items[1]), left = left, hint = "REM_NOT_IN_BAGS"}
end

checks.potion = function(reminder)
	if OwnedItem(reminder.items) then return end
	return {icon = ItemIcon(reminder.items[1]), hint = "REM_NOT_IN_BAGS"}
end

------------------------------------------------------------------------------------------------------
-- THE BAR || LA BARRE
------------------------------------------------------------------------------------------------------
local function SavePosition()
	local c = Config()
	local point, _, relative, x, y = bar:GetPoint()
	c.Pos = {point, relative, x, y}
end

local function CreateBar()
	bar = CreateFrame("Frame", "NecrosisReminderBar", UIParent)
	bar:SetSize(ICON_SIZE, ICON_SIZE)
	bar:SetMovable(true)
	bar:SetClampedToScreen(true)
	local pos = Config().Pos
	if pos then
		bar:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		bar:SetPoint("CENTER", UIParent, "CENTER", 0, 160)
	end
	-- Secure visibility: the bar disappears by itself in combat || La barre disparaît seule en combat
	RegisterStateDriver(bar, "visibility", "[combat] hide; show")

	for i = 1, #REMINDERS do
		local b = CreateFrame("Button", "NecrosisReminderButton"..i, bar, "SecureUnitButtonTemplate")
		b:SetSize(ICON_SIZE, ICON_SIZE)
		b:RegisterForClicks("AnyUp")
		b:RegisterForDrag("LeftButton")
		b:SetScript("OnDragStart", function()
			if IsShiftKeyDown() and not InCombatLockdown() then bar:StartMoving() end
		end)
		b:SetScript("OnDragStop", function()
			bar:StopMovingOrSizing()
			SavePosition()
		end)

		b.icon = b:CreateTexture(nil, "ARTWORK")
		b.icon:SetAllPoints()
		b.time = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
		b.time:SetPoint("BOTTOM", 0, 2)
		b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:SetText(self.title or "")
			if self.hint then GameTooltip:AddLine(Text(self.hint), 1, 1, 1) end
			GameTooltip:AddLine(Text("REM_MOVE"), 0.6, 0.6, 0.6)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:Hide()
		buttons[i] = b
	end
end

local function HideFrom(index)
	for i = index, #buttons do buttons[i]:Hide() end
end

function Necrosis:ReminderUpdate()
	if InCombatLockdown() then return end
	local config = Config()
	if not config then return end
	if not (config.Enabled or self.ReminderPreview) then
		if bar then HideFrom(1) end
		return
	end
	if not bar then CreateBar() end
	if UnitIsDeadOrGhost("player") or UnitOnTaxi("player") then return HideFrom(1) end

	local auras = ReadPlayerAuras()
	if not auras then return HideFrom(1) end

	local limit = (config.Minutes or 2) * 60
	local shown = 0
	for _, r in ipairs(REMINDERS) do
		local result
		if config.Items[r.key] then
			if self.ReminderPreview then
				result = {icon = "Interface\\Icons\\INV_Misc_QuestionMark"}
				if r.items then result.icon = ItemIcon(r.items[1]) or result.icon end
			elseif not config.Raid[r.key] or IsInRaid() then
				local check = checks[r.key]
				if check == checks.potion then
					result = check(r)
				elseif check then
					result = check(auras, limit, config)
				else
					result = CheckConsumable(r, auras, limit)
				end
			end
		end

		if result then
			shown = shown + 1
			local b = buttons[shown]
			b:ClearAllPoints()
			b:SetPoint("LEFT", bar, "LEFT", (shown - 1) * (ICON_SIZE + ICON_GAP), 0)
			b.icon:SetTexture(result.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
			-- Grey when a click cannot do anything || Grisé quand le clic ne peut rien faire
			b.icon:SetDesaturated(not result.macro and not self.ReminderPreview)
			if result.left and result.left < math.huge then
				b.time:SetText(result.left >= 60 and math.ceil(result.left / 60).."m" or math.ceil(result.left).."s")
			else
				b.time:SetText("")
			end
			b.title = Text(r.label)
			b.hint = result.hint
			b:SetAttribute("type1", result.macro and "macro" or nil)
			b:SetAttribute("macrotext1", result.macro)
			b:Show()
		end
	end
	HideFrom(shown + 1)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
	ticker = ticker or C_Timer.NewTicker(1, function() Necrosis:ReminderUpdate() end)
end)

------------------------------------------------------------------------------------------------------
-- OPTIONS PAGE || PAGE D'OPTIONS
------------------------------------------------------------------------------------------------------
local function CheckBox(name, parent, x, y, label, checked, onClick)
	local box = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
	box:SetSize(24, 24)
	box:SetPoint("LEFT", parent, "BOTTOMLEFT", x, y)
	local text = box:CreateFontString(nil, nil, "GameFontNormalSmall")
	text:SetPoint("LEFT", box, "RIGHT", 2, 1)
	text:SetTextColor(1, 1, 1)
	text:SetText(label)
	box:SetScript("OnClick", function(self)
		onClick(self:GetChecked() and true or false)
		Necrosis:ReminderUpdate()
	end)
	box:SetChecked(checked)
	return box
end

local function WeaponLabel(config)
	return Text("REM_WEAPON_CHOICE")..": "..Text("REM_WEAPON_"..string.upper(config.Weapon))
end

function Necrosis:SetReminderConfig()
	local config = Config()
	local page = _G["NecrosisReminderConfig"]
	if page then
		page:Show()
		return
	end

	page = CreateFrame("Frame", "NecrosisReminderConfig", NecrosisGeneralFrame)
	page:SetFrameStrata("DIALOG")
	page:EnableMouse(true)
	page:SetSize(350, 452)
	page:SetPoint("BOTTOMLEFT")
	page:SetScript("OnHide", function()
		Necrosis.ReminderPreview = false
		if _G["NecrosisReminderPreview"] then NecrosisReminderPreview:SetChecked(false) end
		Necrosis:ReminderUpdate()
	end)

	CheckBox("NecrosisReminderEnable", page, 40, 370, Text("REM_ENABLE"), config.Enabled,
		function(v) config.Enabled = v end)

	local slider = CreateFrame("Slider", "NecrosisReminderMinutes", page, "OptionsSliderTemplate")
	slider:SetMinMaxValues(1, 5)
	slider:SetValueStep(1)
	slider:SetObeyStepOnDrag(true)
	slider:SetSize(200, 15)
	slider:SetPoint("CENTER", page, "BOTTOMLEFT", 175, 335)
	local function SliderText(v)
		NecrosisReminderMinutesText:SetText(string.format(Text("REM_MINUTES"), v))
	end
	NecrosisReminderMinutesLow:SetText("1")
	NecrosisReminderMinutesHigh:SetText("5")
	slider:SetValue(config.Minutes)
	SliderText(config.Minutes)
	slider:SetScript("OnValueChanged", function(_, value)
		config.Minutes = math.floor(value + 0.5)
		SliderText(config.Minutes)
		Necrosis:ReminderUpdate()
	end)

	-- One row per reminder: show it or not, always or only in raid
	-- Une ligne par rappel : affiché ou non, toujours ou seulement en raid
	local function When(key)
		return Text(config.Raid[key] and "REM_HEADER_RAID" or "REM_HEADER_ALWAYS")
	end
	for i, r in ipairs(REMINDERS) do
		local y = 298 - 18 * (i - 1)
		local box = CheckBox("NecrosisReminder_"..r.key, page, 45, y, Text(r.label),
			config.Items[r.key], function(v) config.Items[r.key] = v end)
		box:SetSize(20, 20)

		local when = CreateFrame("Button", "NecrosisReminderWhen_"..r.key, page, "UIPanelButtonTemplate")
		when:SetSize(80, 17)
		when:SetPoint("LEFT", page, "BOTTOMLEFT", 225, y)
		when:SetNormalFontObject("GameFontNormalSmall")
		when:SetHighlightFontObject("GameFontHighlightSmall")
		when:SetText(When(r.key))
		when:SetScript("OnClick", function(self)
			config.Raid[r.key] = not config.Raid[r.key]
			self:SetText(When(r.key))
			Necrosis:ReminderUpdate()
		end)
	end

	local weapon = CreateFrame("Button", "NecrosisReminderWeapon", page, "UIPanelButtonTemplate")
	weapon:SetSize(240, 22)
	weapon:SetPoint("LEFT", page, "BOTTOMLEFT", 45, 58)
	weapon:SetText(WeaponLabel(config))
	weapon:SetScript("OnClick", function(self)
		for i, w in ipairs(WEAPONS) do
			if w.key == config.Weapon then
				config.Weapon = WEAPONS[i % #WEAPONS + 1].key
				break
			end
		end
		self:SetText(WeaponLabel(config))
		Necrosis:ReminderUpdate()
	end)

	CheckBox("NecrosisReminderPreview", page, 250, 370, Text("REM_PREVIEW"), false,
		function(v) Necrosis.ReminderPreview = v end)
end

------------------------------------------------------------------------------------------------------
-- DIAGNOSTIC: /necbuffs lists the active buffs, the weapon enchant and the effect of the tracked items
-- /necbuffs liste les buffs actifs, l'enchantement de l'arme et l'effet des objets suivis
------------------------------------------------------------------------------------------------------
SLASH_NECBUFFS1 = "/necbuffs"
SlashCmdList["NECBUFFS"] = function()
	local say = function(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff9482c9Necrosis|r "..msg) end
	if InCombatLockdown() then return say("not in combat") end
	for i = 1, MAX_AURAS do
		local aura = NecrosisCompat.GetPlayerAuraByIndex(i)
		if not aura then break end
		if not IsSecret(aura.name) then say("buff "..tostring(aura.spellId).." "..tostring(aura.name)) end
	end
	local enchanted, ms, _, id = GetWeaponEnchantInfo()
	say("weapon "..tostring(enchanted).." time="..tostring(ms).." enchant="..tostring(id))
	for _, r in ipairs(REMINDERS) do
		for _, item in ipairs(r.items or {}) do
			local name, spellID = ItemSpell(item)
			say("item "..item.." -> "..tostring(spellID).." "..tostring(name))
		end
	end
	local name, spellID = ItemSpell(13935)
	say("item 13935 -> "..tostring(spellID).." "..tostring(name))
end
