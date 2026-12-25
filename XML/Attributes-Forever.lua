--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

-- On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)
local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

------------------------------------------------------------------------------------------------------
-- DEFINITION OF INITIAL MENU ATTRIBUTES || DEFINITION INITIALE DES ATTRIBUTS DES MENUS
------------------------------------------------------------------------------------------------------

local function SetSSAttribs(nostone, reason)
	local f = Necrosis.Warlock_Buttons.soul_stone.f
	f = _G[f]
	if not f then
		return
	end

	-- Soulstone check: try InSpellBook first, then fallback to IsSpellKnownOrOverridesKnown
	-- Soulstone may be automatic/passive and not in spellbook
	local soulstoneID = Necrosis.SpellIDMap and Necrosis.SpellIDMap.soulstone
	local hasSoulstone = Necrosis.IsSpellKnown("soulstone") or (soulstoneID and IsSpellKnownOrOverridesKnown(soulstoneID))
	if hasSoulstone then
		local str = Necrosis.GetSpellCastName("soulstone")
		-- Configure button as spell type to display cooldown properly
		f:SetAttribute("type", "spell")
		f:SetAttribute("spell", str)

		-- Left click: Use item if exists, otherwise cast spell to create
		local itemSwitchCombat = NecrosisConfig and NecrosisConfig.ItemSwitchCombat or {}
		if itemSwitchCombat[4] then
			f:SetAttribute("type1", "item")
			f:SetAttribute("item1", itemSwitchCombat[4])
		else
			f:SetAttribute("type1", "spell")
			f:SetAttribute("spell1", str)
		end

		-- Right click to create new soulstone
		f:SetAttribute("type2", "spell") -- 51
		f:SetAttribute("spell2", str)

		-- Middle click to use
		f:SetAttribute("type3", "macro")
		if itemSwitchCombat[4] then
			f:SetAttribute("macrotext3", "/stopcasting \n/use "..itemSwitchCombat[4])
			f:SetAttribute("item3", itemSwitchCombat[4])
		else
			f:SetAttribute("macrotext3", "/stopcasting \n/cast "..str)
		end

--		if nostone then 
--		else	
--		end
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("SetSSAttribs"
.." a'"..(tostring(nostone) or "nyl").."'"
.." s'"..(tostring(NecrosisConfig.ItemSwitchCombat[4])).."'"
.." f'"..(tostring(Necrosis.Warlock_Buttons.soul_stone.f)).."'"
.." r'"..(tostring(reason))..'"'
)
_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>>"
.." 1'"..(tostring(f:GetAttribute("type1"))).."'"
.." i'"..(tostring(f:GetAttribute("item1"))).."'"
.." m'"..(tostring(f:GetAttribute("macro1"))).."'"
)
_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>>"
.." 2'"..(tostring(f:GetAttribute("type2"))).."'"
.." s'"..(tostring(f:GetAttribute("spell2"))).."'"
.." m'"..(tostring(f:GetAttribute("macro2"))).."'"
)
_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>>"
.." 3'"..(tostring(f:GetAttribute("type3"))).."'"
.." i'"..(tostring(f:GetAttribute("item3"))).."'"
.." m'"..(tostring(f:GetAttribute("macro3"))).."'"
)
--]]

		-- if the 'Ritual of Summoning' spell is known, then associate it to the soulstone icon as shift-click.
		if Necrosis.IsSpellKnown("summoning") then
			f:SetAttribute("shift-type*", "spell")
			f:SetAttribute("shift-spell*", 
				Necrosis.GetSpellCastName("summoning")) 
		end
	end

end
-- On crée les menus sécurisés pour les différents sorts Buff / Démon / Malédictions
function Necrosis:MenuAttribute(menu)
	if InCombatLockdown() then
		return
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("MenuAttribute"
		.." m'"..(tostring(menu) or "nyl")..'"'
		)
	end

	local menuButton = _G[menu]
	
	if not menuButton:GetAttribute("state") then 
		menuButton:SetAttribute("state", "Ferme")
	end
	
	if not menuButton:GetAttribute("lastClick") then 
		menuButton:SetAttribute("lastClick", "LeftButton")
	end
	
	if not menuButton:GetAttribute("close") then 
		menuButton:SetAttribute("close", 0)
	end
	
	-- Secure menu (A17): open/close is done in the restricted environment, so it also works in combat.
	-- Menu secure : ouverture/fermeture dans l'environnement restreint, donc utilisable en combat.
	-- ClosingMenu defaults to true: nil (config not loaded yet) must count as true || nil = valeur par defaut (vrai)
	local closing = (NecrosisConfig.ClosingMenu ~= false and not NecrosisConfig.BlockedMenu) and 1 or 0
	menuButton:SetAttribute("closeAfter", closing)
	menuButton:SetAttribute("blocked", NecrosisConfig.BlockedMenu and 1 or 0)
	menuButton:SetAttribute("auto", (NecrosisConfig.AutomaticMenu and not NecrosisConfig.BlockedMenu) and 1 or 0)

	-- Left/right click toggles the children || Un clic ouvre ou ferme les boutons enfants
	menuButton:SetAttribute("_onclick", [[
		if self:GetAttribute("blocked") == 1 then return end
		local kids = newtable(self:GetChildren())
		local show = true
		for i, k in ipairs(kids) do
			if k:IsShown() then show = false end
		end
		for i, k in ipairs(kids) do
			if show then k:Show() else k:Hide() end
		end
	]])

	-- Automatic menu: open when entering combat, close when leaving it || Menu automatique en combat
	menuButton:SetAttribute("_onstate-necrocombat", [[
		if self:GetAttribute("auto") ~= 1 then return end
		local kids = newtable(self:GetChildren())
		for i, k in ipairs(kids) do
			if newstate == "1" then k:Show() else k:Hide() end
		end
	]])
	if not menuButton._necCombatDriver then
		RegisterStateDriver(menuButton, "necrocombat", "[combat] 1; 0")
		menuButton._necCombatDriver = true
	end

	-- A click on a child closes the menu (ClosingMenu) || Un clic sur un enfant referme le menu
	local children = {menuButton:GetChildren()}
	for i, child in ipairs(children) do
		if child and child._necWrappedTo ~= menuButton then
			SecureHandlerWrapScript(child, "OnClick", menuButton, [[
				local p = self:GetParent()
				if p and p:GetAttribute("closeAfter") == 1 then
					local kids = newtable(p:GetChildren())
					for i, k in ipairs(kids) do k:Hide() end
				end
			]])
			child._necWrappedTo = menuButton
		end
	end

	-- Initial state: closed unless blocked open || Etat initial : ferme, sauf menu bloque ouvert
	-- Only first time (or when blocked): a rebuild (SPELLS_CHANGED after a summon) must not close an open menu
	-- Seulement a la creation : une reconstruction ne doit pas refermer un menu ouvert
	for i, child in ipairs(children) do
		if child then
			if NecrosisConfig.BlockedMenu then
				child:Show()
			elseif not child._necInit then
				child:Hide()
			end
			child._necInit = true
		end
	end
end

local l_click = 1
local r_click = 2
------------------------------------------------------------------------------------------------------
-- DEFINITION INITIALE DES ATTRIBUTS DES SORTS
------------------------------------------------------------------------------------------------------

-- On associe les malédictions au clic sur le bouton concerné
function Necrosis:SetBuffSpellAttribute(button)
	if InCombatLockdown() then
		return
	end

	local f = _G[button]
	if f then
		if Necrosis.Debug.buttons then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("SetBuffSpellAttribute"
			.." f'"..tostring(button).."'"
			.." h'"..tostring(f.high_of).."'"
			.." c'"..tostring(Necrosis.GetSpellCastName(f.high_of) or "nyl").."'"
			)
		end
		if f.high_of == 'banish' then
			-- Retail 12.0: Banish uses macro with /focus
			-- Spell name of the game language (was hardcoded "Bannir") || Nom du sort dans la langue du jeu
			local banishName = Necrosis.GetSpellCastName(f.high_of) or "Banish"
			f:SetAttribute("helpbutton1", "spell1")
			f:SetAttribute("type1", "macro")
			f:SetAttribute("macrotext1", "/focus\n/cast "..banishName)

			-- Also set right click to same macro for convenience
			f:SetAttribute("type2", "macro")
			f:SetAttribute("macrotext2", "/focus\n/cast "..banishName)
		elseif f.high_of == 'breath' or f.high_of == 'invis' or f.high_of == 'invisible' then
			-- Retail 12.0: Breath/Invis use macro with conditional targeting
			-- @target,help = cast on target if friendly, fail otherwise
			-- Fallback to @player to cast on self if no valid target
			local spellName = Necrosis.GetSpellCastName(f.high_of)
			if spellName then
				f:SetAttribute("helpbutton1", "spell1")
				f:SetAttribute("type1", "macro")
				f:SetAttribute("macrotext1", "/cast [@target,help,nodead] "..spellName.."; [@player] "..spellName)
			end
		else
			-- Retail 12.0 fix: Use numbered attributes (helpbutton1, type1, spell1)
			f:SetAttribute("helpbutton1", "spell1")
			f:SetAttribute("type1", "spell")

			-- Always use spell name (even with spaces) - SetAttribute supports this in Retail
			local spellName = Necrosis.GetSpellCastName(f.high_of)
			if not spellName or spellName == "" then
				local spellID = Necrosis:GetSpellIDFromKey(f.high_of)
				if spellID then
					spellName = GetSpellInfo(spellID)
				end
			end
			if spellName then
				f:SetAttribute("spell1", spellName)
			end

			if f.can_target then
				f:SetAttribute("unit", "target")
			else
			end
		end
	end
end

-- On associe les buffs au clic sur le bouton concerné
function Necrosis:BuffSpellAttribute()
	if InCombatLockdown() then
		return
	end

	for index = 1, #Necrosis.Warlock_Lists.buffs, 1 do
		local v = Necrosis.Warlock_Lists.buffs[index]
		local f = Necrosis.Warlock_Buttons[v.f_ptr].f
		if Necrosis.IsSpellKnown(v.high_of) -- in spell book
--		and NecrosisConfig.BuffSpellPosition[index] > 0 -- and requested
		then
			Necrosis:SetBuffSpellAttribute(f)
		end
	end
end

-- On associe les démons au clic sur le bouton concerné
-- Demons that Demonic Sacrifice accepts, with their creature id || Demons sacrifiables et identifiant de creature
local SacrificeDemons = {imp = 416, voidwalker = 1860, succubus = 1863, felhunter = 417, felguard = 17252}

-- The localized family name used by [pet:...] is read from the game the first time each demon is out
-- Le nom de famille attendu par [pet:...] est lu en jeu la premiere fois que chaque demon est present
local petWatcher = CreateFrame("Frame")
petWatcher:RegisterUnitEvent("UNIT_PET", "player")
petWatcher:SetScript("OnEvent", function()
	C_Timer.After(0.5, function()
		if InCombatLockdown() or not NecrosisConfig then return end
		local guid, family = UnitGUID("pet"), UnitCreatureFamily("pet")
		if not guid or not family then return end
		if issecretvalue and (issecretvalue(guid) or issecretvalue(family)) then return end
		local id = tonumber((select(6, strsplit("-", guid))))
		for demon, creature in pairs(SacrificeDemons) do
			if creature == id then
				NecrosisConfig.PetFamily = NecrosisConfig.PetFamily or {}
				if NecrosisConfig.PetFamily[demon] ~= family then
					NecrosisConfig.PetFamily[demon] = family
					Necrosis:PetSpellAttribute()
				end
			end
		end
	end)
end)

function Necrosis:SetPetSpellAttribute(button)
	if InCombatLockdown() then
		return
	end
	
	local f = _G[button]
	
	if f then
			
		if Necrosis.Debug.buttons then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("SetPetSpellAttribute"
			.." f'"..tostring(button).."'"
			.." h'"..tostring(f.high_of).."'"
			.." p'"..tostring(f.pet).."'"
			.." c'"..tostring(Necrosis.GetSpellCastName(f.high_of) or "nyl").."'"
			)
		end

		if f.pet then
	--print (Necrosis.NameDemon[NecrosisConfig.NecrosisDemonSacrifice],f.high_of )
			-- Retail 12.0: Use numbered attributes (helpbutton1, type1, spell1)
			f:SetAttribute("helpbutton1", "spell1")
			f:SetAttribute("type1", "spell")
			local spellName = Necrosis.GetSpellCastName(f.high_of)
			f:SetAttribute("spell1", spellName) 
						
			-- Clic droit : invocation rapide (Domination si connue), sinon invocation simple.
			-- Fix A3 : le clic droit et le sacrifice ne dependent plus de Domination.
			local domName = Necrosis.IsSpellKnown("domination") and Necrosis.GetSpellCastName("domination")
			if domName and spellName then
				f:SetAttribute("type2", "macro")
				f:SetAttribute("macrotext2",
					"/cast "..domName.."\n/stopcasting\n/cast "..spellName)
			elseif spellName then
				f:SetAttribute("type2", "spell")
				f:SetAttribute("spell2", spellName)
			end

			-- Maj+clic droit : invoquer ce demon puis le sacrifier. Un clic = un sort : le premier invoque, le suivant
			-- sacrifie. Shift+right-click: summon this demon, then sacrifice it (one spell per click).
			local sacName = Necrosis.GetSpellCastName("sacrifice")
			if sacName and spellName and SacrificeDemons[f.high_of] then
				-- Family already seen: if this demon is out, sacrifice at once; else follow the sequence
				-- Famille connue : si ce demon est deja la, sacrifice direct ; sinon on suit la sequence
				local family = NecrosisConfig.PetFamily and NecrosisConfig.PetFamily[f.high_of]
				local macro
				if family then
					macro = "/cast [pet:"..family.."] "..sacName.."; "..spellName
				else
					macro = "/castsequence reset=30 "..spellName..", "..sacName
				end
				f:SetAttribute("shift-type2", "macro")
				f:SetAttribute("shift-macrotext2", macro)
			end
		else
			-- Retail 12.0: Use numbered attributes (helpbutton1, type1, spell1)
			f:SetAttribute("helpbutton1", "spell1")
			f:SetAttribute("type1", "spell")
			f:SetAttribute("spell1", Necrosis.GetSpellCastName(f.high_of))
--
		end
	
	else
	end
end

function Necrosis:PetSpellAttribute()
	if InCombatLockdown() then
		return
	end


	for index = 1, #Necrosis.Warlock_Lists.pets, 1 do
		local v = Necrosis.Warlock_Lists.pets[index]
		local f = Necrosis.Warlock_Buttons[v.f_ptr].f

		if v.high_of == 'sacrifice'	then

			Necrosis:SetPetSpellAttribute(f)
		end

		if Necrosis.IsSpellKnown(v.high_of) then

			Necrosis:SetPetSpellAttribute(f)

		end
	end
end

-- On associe les malédictions au clic sur le bouton concerné
function Necrosis:SetCurseSpellAttribute(button)

	if InCombatLockdown() then
		return
	end

	local f = _G[button]
	if f then
		f:SetAttribute("harmbutton", "debuff")
		f:SetAttribute("type-debuff", "spell")
		f:SetAttribute("unit", "target")
		f:SetAttribute("spell-debuff", Necrosis.GetSpellCastName(f.high_of)) 

		if Necrosis.Debug.buttons then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("SetCurseSpellAttribute"
			.." f'"..tostring(f:GetName()).."'"
			.." h'"..tostring(f.high_of).."'"
			.." c'"..tostring(Necrosis.GetSpellCastName(f.high_of)).."'"
			)
		end
	end
end

function Necrosis:CurseSpellAttribute()
	if InCombatLockdown() then
		return
	end

	for i = 1, #Necrosis.Warlock_Lists.curses, 1 do
		local v = Necrosis.Warlock_Lists.curses[i]
		local fr = Necrosis.Warlock_Buttons[v.f_ptr].f
		if Necrosis.IsSpellKnown(v.high_of) -- in spell book
--		and NecrosisConfig.DemonSpellPosition[i] > 0 -- and requested
		
		then
		Necrosis:SetCurseSpellAttribute(fr)	
		end
	end
end

-- Associating the frames to buttons, and creating stones on right-click.
-- Association de la monture au bouton, et de la création des pierres sur un clic droit
function Necrosis:StoneAttribute(Steed)
	
	if InCombatLockdown() then
		return
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("StoneAttribute"
		.." a'"..(tostring(Steed) or "nyl")..'"'
		)
	end

	-- Do the 'stones'
	if Necrosis.IsSpellKnown("firestone") then
		local f = _G[Necrosis.Warlock_Buttons.fire_stone.f]
		if f then
			f:SetAttribute("type2", "spell")
			f:SetAttribute("spell2", Necrosis.GetSpellCastName("firestone")) 
		end
	end
	if Necrosis.IsSpellKnown("spellstone") then
		local f = _G[Necrosis.Warlock_Buttons.spell_stone.f]
		if f then
			f:SetAttribute("type2", "spell")
			f:SetAttribute("spell2", Necrosis.GetSpellCastName("spellstone")) 
		end
	end
	-- Healthstone check: try InSpellBook first, then fallback to IsSpellKnownOrOverridesKnown
	-- Healthstone may be automatic/passive and not in spellbook
	local healthstoneID = Necrosis.SpellIDMap and Necrosis.SpellIDMap.healthstone
	local hasHealthstone = Necrosis.IsSpellKnown("healthstone") or (healthstoneID and IsSpellKnownOrOverridesKnown(healthstoneID))
	if hasHealthstone then
		local f = _G[Necrosis.Warlock_Buttons.health_stone.f]
		if f then
			local spellName = Necrosis.GetSpellCastName("healthstone")
			f:SetAttribute("type1", "spell")
			f:SetAttribute("spell1", spellName)
			f:SetAttribute("type2", "spell")
			f:SetAttribute("spell2", spellName)
			f:SetAttribute("shift-type*", "spell")
			f:SetAttribute("shift-spell*", Necrosis.GetSpellCastName("Ritual_of_Souls"))
		end
	end
	
	
	SetSSAttribs(nil, "Icon update")

	-- mounts || Pour la monture
	local f = Necrosis.Warlock_Buttons.mounts.f
	f = _G[f]

	if f then
		-- A11: never replace OnClick, the secure handler casts the steed
		f:SetScript("PostClick", NecrosisMountButton_OnClick)
		Necrosis:MountAttribute(f)
		f:SetScript("OnEnter", NecrosisMountButton_OnEnter)
		f:SetScript("OnLeave", NecrosisMountButton_OnLeave)
	end

	f = Necrosis.Warlock_Buttons.timer.f
	f = _G[f]
	if f then
		-- hearthstone || Pour la pierre de foyer
		--f:SetAttribute("unit1", "target")
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext", "/necrosis")
		f:SetAttribute("type2", "item")
		f:SetAttribute("item", self.Translation.Item.Hearthstone)
	end
---[[
	local f = Necrosis.Warlock_Buttons.hearth_stone.f
	f = _G[f]
	if f then
		f:SetAttribute("unit1", "target")
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext", "/necrosis timer2")
		f:SetAttribute("type2", "item")
		f:SetAttribute("item", self.Translation.Item.Hearthstone)
	end
--]]

	-- Destroy Shards button: plain click / mouse wheel scripts, no secure action (issue #46, Anniversary port)
	local destroy_shards_button = _G[Necrosis.Warlock_Buttons.destroy_shards.f]
	if destroy_shards_button then
		destroy_shards_button:EnableMouseWheel(true)
		destroy_shards_button:SetScript("OnClick", Necrosis.Warlock_Buttons.destroy_shards.func)
		destroy_shards_button:SetScript("OnMouseWheel", Necrosis.Warlock_Buttons.destroy_shards.func)
	end
end

-- Connection Association to the central button if the spell is available || Association de la Connexion au bouton central si le sort est disponible
function Necrosis:MainButtonAttribute(self)
	local f = Necrosis.Warlock_Buttons.main.f

	f = _G[f]
	if not f then
		return
	end

	-- Skip if this is the placeholder frame (not a real button yet)
	if f:GetObjectType() ~= "Button" then
		print("MainButtonAttribute: Skipping placeholder, real button not created yet")
		return
	end

	-- RegisterForClicks is already done in Initialize.lua
	-- Use simple, standard method (type1/spell1) for compatibility

	local main_cast = Necrosis.GetSpellCastName(NecrosisConfig.MainSpell)
	local second_cast = Necrosis.GetSpellCastName(NecrosisConfig.MainSpell2)

	if main_cast and main_cast ~= "" then
		f:SetAttribute("type1", "spell")
		f:SetAttribute("spell1", main_cast)
	end

	if second_cast and second_cast ~= "" then
		f:SetAttribute("shift-type1", "spell")
		f:SetAttribute("shift-spell1", second_cast)
	end

	end



------------------------------------------------------------------------------------------------------
-- DEFINITION DES ATTRIBUTS DES SORTS EN FONCTION DU COMBAT / REGEN
------------------------------------------------------------------------------------------------------

function Necrosis:NoCombatAttribute(SoulstoneMode, FirestoneMode, SpellstoneMode, Pet, Buff, Curse)

	local f = Necrosis.Warlock_Buttons.pets.f
	f = _G[f]

	-- Si on veut que le menu s'engage automatiquement en combat
	-- Et se désengage à la fin
	if NecrosisConfig.AutomaticMenu and not NecrosisConfig.BlockedMenu then
		if f then
			if f:GetAttribute("lastClick") == "RightButton" then
				f:SetAttribute("state", "ClicDroit")
			else
				f:SetAttribute("state", "Ferme")
			end
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Pet, 1 do
					f:WrapScript(Pet[i], "OnClick", [[
						if self:GetParent():GetAttribute("state") == "Ouvert" then
							self:GetParent():SetAttribute("state", "Ferme")
						end
					]])
				end
			end
		end
		local f = _G[Necrosis.Warlock_Buttons.buffs.f]
		if f then
			if f:GetAttribute("lastClick") == "RightButton" then
				f:SetAttribute("state", "ClicDroit")
			else
				f:SetAttribute("state", "Ferme")
			end
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Buff, 1 do
					f:WrapScript(Buff[i], "OnClick", [[
						if self:GetParent():GetAttribute("state") == "Ouvert" then
							self:GetParent():SetAttribute("state", "Ferme")
						end
					]])
				end
			end
		end
		local f = _G[Necrosis.Warlock_Buttons.curses.f]
		if f then
			if f:GetAttribute("lastClick") == "RightButton" then
				f:SetAttribute("state", "ClicDroit")
			else
				f:SetAttribute("state", "Ferme")
			end
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Curse, 1 do
					f:WrapScript(Curse[i], "OnClick", [[
						if self:GetParent():GetAttribute("state") == "Ouvert" then
							self:GetParent():SetAttribute("state", "Ferme")
						end
					]])
				end
			end
		end
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("NoCombatAttribute"
		.." sps'"..(tostring(NecrosisConfig.ItemSwitchCombat[1]) or "nyl")..'"'
		.." fs'"..(tostring(NecrosisConfig.ItemSwitchCombat[2]) or "nyl")..'"'
		.." hs'"..(tostring(NecrosisConfig.ItemSwitchCombat[3]) or "nyl")..'"'
		.." ss'"..(tostring(NecrosisConfig.ItemSwitchCombat[4]) or "nyl")..'"'
		)
	end

	-- Si on connait l'emplacement de la pierre de sort,
	-- Alors cliquer sur le bouton de pierre de sort l'équipe.
	local f = _G[Necrosis.Warlock_Buttons.spell_stone.f]
	if NecrosisConfig.ItemSwitchCombat[1] and f then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext*","/cast "..NecrosisConfig.ItemSwitchCombat[1].."\n/use 16")
	end
	-- Si on connait l'emplacement de la pierre de feu,
	-- Alors cliquer sur le bouton de pierre de feu l'équipe.
	local f = _G[Necrosis.Warlock_Buttons.fire_stone.f]
	if NecrosisConfig.ItemSwitchCombat[2] and f then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext*", "/cast "..NecrosisConfig.ItemSwitchCombat[2].."\n/use 16")
	end
end

function Necrosis:InCombatAttribute(Pet, Buff, Curse)
	-- Si on veut que le menu s'engage automatiquement en combat
	if NecrosisConfig.AutomaticMenu and not NecrosisConfig.BlockedMenu then
		local f = Necrosis.Warlock_Buttons.pets.f
		f = _G[f]
		if f and NecrosisConfig.StonePosition[5] then
			f:SetAttribute("state", "Combat")
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Pet, 1 do
					f:UnwrapScript(Pet[i], "OnClick")
				end
			end
		end
		local f = Necrosis.Warlock_Buttons.buffs.f
		f = _G[f]
		if f and NecrosisConfig.StonePosition[3] then
			f:SetAttribute("state", "Combat")
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Buff, 1 do
					f:UnwrapScript(Buff[i], "OnClick")
				end
			end
		end
		local f = Necrosis.Warlock_Buttons.curses.f
		f = _G[f]
		if f and NecrosisConfig.StonePosition[6] then
			f:SetAttribute("state", "Combat")
			if NecrosisConfig.ClosingMenu then
				for i = 1, #Curse, 1 do
					f:UnwrapScript(Curse[i], "OnClick")
				end
			end
		end
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("InCombatAttribute"
		.." sps'"..(tostring(NecrosisConfig.ItemSwitchCombat[1]) or "nyl")..'"'
		.." fs'"..(tostring(NecrosisConfig.ItemSwitchCombat[2]) or "nyl")..'"'
		.." hs'"..(tostring(NecrosisConfig.ItemSwitchCombat[3]) or "nyl")..'"'
		.." ss'"..(tostring(NecrosisConfig.ItemSwitchCombat[4]) or "nyl")..'"'
		)
	end

	-- Si on connait le nom de la pierre de sort,
	-- Alors le clic gauche utiliser la pierre
	local f = Necrosis.Warlock_Buttons.spell_stone.f
	f = _G[f]
	if NecrosisConfig.ItemSwitchCombat[1] and f then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext*", "/cast "..NecrosisConfig.ItemSwitchCombat[1].."\n/use 16")
	end

	-- Si on connait le nom de la pierre de feu,
	-- Alors le clic sur le bouton équipera la pierre
	local f = Necrosis.Warlock_Buttons.fire_stone.f
	f = _G[f]
	if NecrosisConfig.ItemSwitchCombat[2] and f then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext*", "/cast "..NecrosisConfig.ItemSwitchCombat[2].."\n/use 16")
	end

	-- Si on connait le nom de la pierre de soin,
	-- Alors le clic gauche sur le bouton utilisera la pierre
	local f = Necrosis.Warlock_Buttons.health_stone.f
	f = _G[f]
	if NecrosisConfig.ItemSwitchCombat[3] and f then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext1", "/stopcasting \n/use "..NecrosisConfig.ItemSwitchCombat[3])
	end
--[[
	-- If we know the name of the soul stone,
	-- Then the left click on the button will use the stone
	-- Si on connait le nom de la pierre d'âme,
	-- Alors le clic gauche sur le bouton utilisera la pierre
	local f = Necrosis.Warlock_Buttons.soul_stone.f
	f = _G[f]
	if NecrosisConfig.ItemSwitchCombat[4] and f then
		f:SetAttribute("type1", "item")
		f:SetAttribute("unit", "target")
		f:SetAttribute("item1", NecrosisConfig.ItemSwitchCombat[4])
	end
--]]
end

------------------------------------------------------------------------------------------------------
-- DEFINITION SITUATIONNELLE DES ATTRIBUTS DES SORTS
------------------------------------------------------------------------------------------------------

function Necrosis:SoulstoneUpdateAttribute(nostone)
	-- Si le démoniste est en combat, on ne fait rien :)
	if InCombatLockdown() then
		return
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("SoulstoneUpdateAttribute"
		.." a'"..(tostring(nostone) or "nyl")..'"'
		.." s'"..(tostring(NecrosisConfig.ItemSwitchCombat[4]))..'"'
		.." f'"..(tostring(Necrosis.Warlock_Buttons.soul_stone.f))..'"'
		.." '"..(str)..'"'
		)
	end

	SetSSAttribs(nostone, "Soul stone found or used")
end

function Necrosis:HealthstoneUpdateAttribute(nostone)
	local f = Necrosis.Warlock_Buttons.health_stone.f
	f = _G[f]

	-- Si le démoniste est en combat, on ne fait rien :)
	if InCombatLockdown() or not f then
		return
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("HealthstoneUpdateAttribute"
		.." a'"..(tostring(nostone) or "nyl")..'"'
		.." s'"..(NecrosisConfig.ItemSwitchCombat[3] or "nyl")..'"'
		)
	end

	-- Si le démoniste n'a pas de pierre dans son inventaire,
	-- Un clic gauche crée la pierre (strongest available)
	if nostone then
		f:SetAttribute("type1", "spell") -- 52

		-- Forever: the Healthstone is an item, create the highest known rank || Forever : pierre = objet, on crée le meilleur rang connu
		if Necrosis.IsSpellKnown("healthstone") then
			f:SetAttribute("spell1", Necrosis.GetSpellCastName("healthstone"))
		end
		-- No stone to trade, drop the Trade bindings left by a previous stone || Plus de pierre à échanger
		f:SetAttribute("type3", nil)
		f:SetAttribute("ctrl-type1", nil)
		return
	end

	if NecrosisConfig.ItemSwitchCombat[3] then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext1", "/use "..NecrosisConfig.ItemSwitchCombat[3])

		-- Classic healthstones are all tradeable || Les pierres Classic sont toutes échangeables
		f:SetAttribute("type3", "Trade")
		f:SetAttribute("ctrl-type1", "Trade")
		f.Trade = function () self:TradeStone() end

		f:SetAttribute("shift-type*", "spell")
		f:SetAttribute("shift-spell*", Necrosis.GetSpellCastName("Ritual_of_Souls"))
	end
end

function Necrosis:SpellstoneUpdateAttribute(nostone)
	
	local f = Necrosis.Warlock_Buttons.spell_stone.f
	f = _G[f]

	-- Si le démoniste est en combat, on ne fait rien :)
	if InCombatLockdown() or not f then
		return
	end
 --Necrosis.Debug.buttons = true
	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("SpellstoneUpdateAttribute"
		.." a'"..(tostring(nostone) or "nyl")..'"'
		.." s'"..(NecrosisConfig.ItemSwitchCombat[1] or "nyl")..'"'
		)
	end

	-- Si le démoniste n'a pas de pierre dans son inventaire,
	-- Un clic gauche crée la pierre
	if nostone then
		f:SetAttribute("type1", "spell") -- 53
		f:SetAttribute("spell*", Necrosis.GetSpellCastName("spellstone")) 
		return
	end

	if NecrosisConfig.ItemSwitchCombat[1] then
--	f:SetAttribute("type1", "item")
--	f:SetAttribute("item1", NecrosisConfig.ItemSwitchCombat[1])
	f:SetAttribute("type1", "macro")
	f:SetAttribute("macrotext*", "/cast "..NecrosisConfig.ItemSwitchCombat[1].."\n/use 16")
	end

end

function Necrosis:FirestoneUpdateAttribute(nostone)
	local f = Necrosis.Warlock_Buttons.fire_stone.f
	f = _G[f]

	-- Si le démoniste est en combat, on ne fait rien :)
	if InCombatLockdown() or not f then
		return
	end

	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("FirestoneUpdateAttribute"
		.." a'"..(tostring(nostone) or "nyl")..'"'
		.." s'"..(NecrosisConfig.ItemSwitchCombat[2] or "nyl")..'"'
		)
	end

	-- Si le démoniste n'a pas de pierre dans son inventaire,
	-- Un clic gauche crée la pierre
	if nostone then
		f:SetAttribute("type1", "spell") -- 54
		f:SetAttribute("spell*", Necrosis.GetSpellCastName("firestone")) 
		return
	end

	-- Forever: the stone imbues the main hand weapon || la pierre enchante l'arme principale
	if NecrosisConfig.ItemSwitchCombat[2] then
		f:SetAttribute("type1", "macro")
		f:SetAttribute("macrotext*", "/cast "..NecrosisConfig.ItemSwitchCombat[2].."\n/use 16")
	end
end

--[[ https://wowwiki.fandom.com/wiki/SecureActionButtonTemplate
"type"					Any clicks.
"*type1"				Any left click.
"type1"					Unmodified left click.
"shift-type2"			Shift+right click. (But not Alt+Shift+right click)
"shift-type*"			Shift+any button click.
"alt-ctrl-shift-type*"	Alt+Control+Shift+any button click.
"ctrl-alt-shift-type*"	Invalid, as modifiers are in the wrong order.
===
For example, suppose we wanted to create a button that would alter behavior based on whether you can attack your target. 
Setting the following attributes has the desired effect:
"unit"				"target"				Make all actions target the player's target.
"*harmbutton1"		"nuke1"					Remap any left clicks to "nuke1" clicks when target is hostile.
"*harmbutton2"		"nuke2"					Remap any right clicks to "nuke2" clicks when target is hostile.
"helpbutton1"		"heal1"					Remap unmodified left clicks to "heal1" clicks when target is friendly.
"type"				"spell"					Make all clicks cast a spell.
"spell-nuke1"		"Mind Flay"				Cast Mind Flay on "hostile" left click.
"spell-nuke2"		"Shadow Word: Death"	Cast Shadow Word: Death on "hostile" right click.
"alt-spell-nuke2"	"Mind Blast"			Cast Mind Blast on "hostile" alt-right click.
"spell-heal1"		"Flash Heal"			Cast Flash Heal on "friendly" left click.

:::SecureActionButtonTemplate "type" attributes:::
Type			Used attributes		Behavior
"actionbar"		"action"			Switches the current action bar depending on the value of the "action" attribute:
									A number: switches to a the bar specified by the number.
									"increment" or "decrement": move one bar up/down.
									"a, b", where a, and b are numeric, switches between bars a and b.
"action"		"unit", "action"
				["actionpage"]		Performs an action specified by the "action" attribute (a number).
									If the button:GetID() > 0, paging behavior is supported; 
									see the ActionButton_CalculateAction FrameXML function.
"pet"			"unit", "action"	Calls CastPetAction(action, unit);
"spell"			"unit", "spell"		Calls CastSpellByName(spell, unit);
"item"			"unit"
				"item" OR
				["bag", "slot"]		Equips or uses the specified item, as resolved by SecureCmdItemParse.
									"item" attribute value may be a macro conditioned string, item name, or "bag slot" string (i.e. "1 3").
									If "item" is nil, the "bag" and "slot" attributes are used; those are deprecated -- use a "bag slot" item string.
"macro"			"macro" OR
				"macrotext"			If "macro" attribute is specified, calls RunMacro(macro, button); otherwise, RunMacroText(macrotext, button);
"cancelaura"	"unit"
				"index" OR
				"spell"[, "rank"]	Calls either CancelUnitBuff(unit, index) or CancelUnitBuff(unit, spell, rank). The first version
									Note: the value of the "index" attribute must resolve to nil/false for the "spell", "rank" attributes to be considered.

"stop"	 							Calls SpellStopTargeting().
"target"		"unit"				Changes target, targets a unit for a spell, or trades unit an item on the cursor.
									If "unit" attribute value is "none", your target is cleared.
"focus"			"unit"				Calls FocusUnit(unit).
"assist"		"unit"				Calls AssistUnit(unit).
"mainassist"	"action", "unit"	Performs a main assist status on the unit based on the value of the "action" attribute:
									nil or "set": the unit is assigned main assist status. (SetPartyAssignment)
									"clear": the unit is stripped main assist status. (ClearPartyAssignment)
									"toggle": the main assist status of the unit is inverted.
"maintank"		"action", "unit"	As "mainassist", but for main tank status.
"click"			"clickbutton"		Calls clickbutton:Click(button)
"attribute"		["attribute-frame",]
				"attribute-name"
				"attribute-value"	Calls frame:SetAttribute(attributeName, attributeValue). 
									If "attribute-frame" is not specified, the button itself is assumed.
									Any other value	"_type"	Action depends on the value of the modified ("_" .. type) attribute, or rawget(button, type), in that order.
									If the value is a function, it is called with (self, unit, button, actionType) arguments
									If the value is a string, a restricted snippet stored in the attribute specified by the value on the button is executed as if it was OnClick.
--]]


-- Diagnostic A17 : /necmenu affiche l'etat des menus (ouvert/ferme, attributs, enfants)
SLASH_NECMENU1 = "/necmenu"
SlashCmdList["NECMENU"] = function()
	for _, key in ipairs({"pets", "buffs", "curses"}) do
		local name = Necrosis.Warlock_Buttons[key] and Necrosis.Warlock_Buttons[key].f
		local f = name and _G[name]
		if not f then
			print("necmenu", key, "bouton absent")
		else
			local kids = {f:GetChildren()}
			local shown, onscreen = 0, 0
			for _, c in ipairs(kids) do
				if c:IsShown() then shown = shown + 1 end
				local _, _, _, x, y = c:GetPoint()
				if x and math.abs(x) < 2000 and math.abs(y) < 2000 then onscreen = onscreen + 1 end
			end
			print("necmenu", key, name, "visible="..tostring(f:IsVisible()),
				"onclick="..tostring(f:GetAttribute("_onclick") ~= nil),
				"closeAfter="..tostring(f:GetAttribute("closeAfter")),
				"enfants="..#kids, "affiches="..shown, "positionnes="..onscreen)
		end
	end
end
