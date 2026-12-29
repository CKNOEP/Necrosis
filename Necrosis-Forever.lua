--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]
local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

-- Local variables || Variables locales
local Local = {}
local _G = getfenv(0)
local NU = Necrosis.Utils -- save typing

-- Equality that never touches secret values (tainted code may not compare them):
-- a secret on either side is simply "not equal".
local function SameValue(a, b)
	if issecretvalue and (issecretvalue(a) or issecretvalue(b)) then
		return false
	end
	return a == b
end

-- Item cooldown in a bag slot. The global GetContainerItemCooldown is a stub returning "no cooldown" when the
-- client only has C_Container, so C_Container is always preferred || Cooldown d'un objet en sac
local function ItemCooldown(container, slot)
	if C_Container and C_Container.GetContainerItemCooldown then
		return C_Container.GetContainerItemCooldown(container, slot)
	end
	return GetContainerItemCooldown(container, slot)
end

-- true when v is a secret value (those can't be compared, tested, indexed or used in arithmetic by tainted code)
local function IsSecret(v)
	return issecretvalue ~= nil and issecretvalue(v) or false
end

------------------------------------------------------------------------------------------------------
-- LOCAL FUNCTIONS || FONCTIONS LOCALES
------------------------------------------------------------------------------------------------------

-- Define a metatable which will be applied to any table object that uses it. || Métatable permettant d'utiliser les tableaux qui l'utilisent comme des objets
-- Common functions = :insert, :remove & :sort || Je définis les opérations :insert, :remove et :sort
-- Any table declared as follows "a = setmetatable({}, metatable)" will be able to use the common functions. || Tout tableau qui aura pour déclaration a = setmetatable({}, metatable) pourra utiliser ces opérateurs
local metatable = {
	__index = {
		["insert"] = table.insert,
		["remove"] = table.remove,
		["sort"] = table.sort,
	}
}

-- Create the spell metatable. || Création de la métatable contenant les sorts de nécrosis
Necrosis.Spell = setmetatable({}, metatable)

-- Helper function to get spell ID from spell key/usage
function Necrosis:GetSpellIDFromKey(spellKey)
	if type(spellKey) == "number" then
		return spellKey -- Already a spell ID
	end
	-- Use the SpellIDMap table if available
	if Necrosis.SpellIDMap and Necrosis.SpellIDMap[spellKey] then
		local spellID = Necrosis.SpellIDMap[spellKey]
		return spellID
	end
	return nil
end

------------------------------------------------------------------------------------------------------
-- DECLARATION OF VARIABLES || DÉCLARATION DES VARIABLES
------------------------------------------------------------------------------------------------------

-- Detection of initialisation || Détection des initialisations du mod
Local.LoggedIn = true
Local.InWorld = false -- as addon id loaded / parsed

-- Configuration defaults || Configuration par défaut
-- To be used if the configuration savedvariables is missing, or if the NecrosisConfig.Version number is changed. || Se charge en cas d'absence de configuration ou de changement de version
Local.DefaultConfig = {
	AFK = true,
	SoulshardContainer = 4,
	ShadowTranceAlert = true,
	ShowSpellTimers = true,
	AntiFearAlert = true,
	CreatureAlert = true,
	NecrosisAlphaBar = 85,
	NecrosisLockServ = true,
	NecrosisAngle = 180,
	StonePosition = {1, 2, 3, 4, 5, 6, 7, 8, 9}, -- options to show or hide
		-- 1 = Firestone
		-- 2 = Spellstone
		-- 3 = Healthstone
		-- 4 = Soulstone
		-- 5 = Buff menu
		-- 6 = Mounts
		-- 7 = Demon menu
		-- 8 = Curse menu
		-- 9 = Destroy Shard
	DemonSpellPosition = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}, -- Retail: Sacrifice removed
		-- 1 = Fel Domination || Domination corrompue
		-- 2 = Summon Imp
		-- 3 = Summon Voidwalker || Marcheur
		-- 4 = Summon Succubus
		-- 5 = Summon Felhunter
		-- 6 = Felguard || Gangregarde<<
		-- 7 = Infernal
		-- 8 = Doomguard
		-- 9 = Enslave || Asservissement
		-- 10 = Demonic Empowerment || Renforcement (was 11, Sacrifice removed)
	BuffSpellPosition = {1, 2, 3, 4, 5, 6, 7, 8, 9}, -- Retail: Detect Invisibility and Soul Link removed
		-- 1 = Demon Armor || Armure (Demon Skin Rank 1)
		-- 2 = Fel Armor || Gangrarmure (Demon Armor)
		-- 3 = Unending Breath || Respiration
		-- 4 = Eye of Kilrogg (was 5, Detect Invisibility removed)
		-- 5 = Ritual of Summoning || TP (was 6, Detect Invisibility removed)
		-- 6 = Shadow Ward || Protection contre l'ombre (was 8, Soul Link removed)
		-- 7 = Demonic Empowerment || Renforcement démoniaque (was 9)
		-- 8 = Banish || Bannir (was 10)
		-- 9 = Enslave || Asservissement (was 11)
	NecrosisToolTip = true,

	MainSpell = "death_coil",
	MainSpell2 = "dark_pact",

	PetMenuPos = {x=0, y=1, direction=1},
	PetMenuDecalage = {x=55, y=11},

	BuffMenuPos = {x=1, y=0, direction=-1},
	BuffMenuDecalage = {x=8, y=30},

	CurseMenuPos = {x=1, y=0, direction=1},
	CurseMenuDecalage = {x=1, y=32},

	PetMenuSpacing = 0,
	BuffMenuSpacing = 0,
	CurseMenuSpacing = 0,

	ChatMsg = true,
	ChatType = true,
	Language = GetLocale(),
	ShowCount = false,
	CountType = 3,
	DestroyShardwithsphere = true,
	ShadowTranceScale = 130,
	NecrosisButtonScale = 136,
	NecroisButtonRadius = 1,
	NecrosisButtonRadius = 0.95,
	NecrosisButtonSpacing = 1.1,
	NecrosisColor = "666",
	Sound = true,
	Smooth = false,
	SpellTimerPos = 1,
	SpellTimerJust = "LEFT",
	Circle = 1,
	TimerType = 1,
	SensListe = 1,
	PetName = {},
	DemonSummon = true,
	BanishScale = 100,
	Banish = true,
	NecrosisUIEnabled = true,
	deleteshards = true,
	ItemSwitchCombat = {},
	AutomaticMenu = false,
	ClosingMenu = true,
	BlockedMenu = false,
	PlayerSummons = true,
	PlayerSS = true,
	SteedSummon = true,
	FramePosition = {
		["NecrosisSpellTimerButton"] = {"CENTER", "UIParent", "CENTER", 100, 300},
		["NecrosisButton"] = {"CENTER", "UIParent", "CENTER", 0, -200},
		["NecrosisCreatureAlertButton_elemental"] = {"CENTER", "UIParent", "CENTER", -60, 0},
		["NecrosisCreatureAlertButton_demon"] = {"CENTER", "UIParent", "CENTER", -50, 0},		
		["NecrosisAntiFearButton"] = {"CENTER", "UIParent", "CENTER", -20, 0},
		["NecrosisShadowTranceButton"] = {"CENTER", "UIParent", "CENTER", 20, 0},
		["NecrosisBacklashButton"] = {"CENTER", "UIParent", "CENTER", 60, 0},
		["NecrosisFirestoneButton"] = {"CENTER", "UIParent", "CENTER", -121,-100},
		["NecrosisSpellstoneButton"] = {"CENTER", "UIParent", "CENTER", -87,-100},
		["NecrosisHealthstoneButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", -42.38417434692383, -6.71299409866333, 1.549999952316284},
		["NecrosisSoulstoneButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", -38.23531723022461, 19.48186874389648, 1.549999952316284},
		["NecrosisBuffMenuButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", -19.48186874389648, 38.23531723022461, 1.549999952316284},
		["NecrosisMountButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", 6.71299409866333, 42.38417434692383, 1.549999952316284},
		["NecrosisPetMenuButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", 30.34371948242188, 30.34371948242188, 1.549999952316284},
		["NecrosisCurseMenuButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", 42.38417434692383, 6.71299409866333, 1.549999952316284},
	},
	
	PetShow = {true,true,true,true,true,true,true,true,true,},
	
	CurseShow = {true,true,true,true,true,true,true,true,},

	Timers = { -- Order is for options screen; Active timer spells for Midnight 12.0.1
		-- CURSES (5 working - removed Demon Armor)
		[1] = {usage = "agony", show = true},              -- Curse of Agony (24s)
		[2] = {usage = "weakness", show = true},          -- Curse of Weakness (120s)
		[3] = {usage = "doom", show = true},              -- Curse of Doom (60s)
		[4] = {usage = "tongues", show = false},          -- Curse of Tongues (30s)
		[5] = {usage = "exhaustion", show = false},       -- Curse of Exhaustion (12s) - ID 334725 in 12.0.1

		-- AFFLICTION DoTs (5 total with Timer=true)
		[6] = {usage = "corruption", show = true},        -- Corruption (12-18s)
		[7] = {usage = "unstable_affliction", show = true}, -- Unstable Affliction (15-18s)
		[8] = {usage = "haunt", show = true},            -- Haunt (18s)
		[9] = {usage = "siphon_life", show = true},      -- Siphon Life (15s)
		[10] = {usage = "drain_soul", show = true},       -- Drain Soul (5s)

		-- DESTRUCTION DoTs & Abilities (7 total with Timer=true)
		[11] = {usage = "immolate", show = true},         -- Immolate (15s)
		[12] = {usage = "fear", show = true},             -- Fear (10-20s)
		[13] = {usage = "howl", show = false},            -- Howl of Terror (10-15s)
		[14] = {usage = "soul_fire", show = true},        -- Soul Fire (60s cooldown)
		[15] = {usage = "death_coil", show = true},       -- Death Coil (3s + 180s CD)
		[16] = {usage = "shadowburn", show = true},       -- Shadowburn (15s cooldown)
		[17] = {usage = "domination", show = false},     -- Domination / Domination gangrenée (15s)

		-- CONTROL & DEBUFFS (2 total)
		[18] = {usage = "banish", show = true},           -- Banish (20-30s)
		[19] = {usage = "enslave", show = true},          -- Enslave Demon (300s)

		-- UTILITY BUFFS (1 with Timer=true)
		[20] = {usage = "dark_pact", show = true},        -- Shadow Pact (30s)

		-- SUMMONING & RITUALS (3 total with Timer=true)
		[21] = {usage = "soulstone", show = true},        -- Soulstone (1800s = 30min)
		[22] = {usage = "summoning", show = true},        -- Ritual of Summoning (600s)
		[23] = {usage = "rit_of_doom", show = false},     -- Ritual of Doom (600s)

		-- DETECTION & MOVEMENT
		[24] = {usage = "breath", show = true},           -- Unending Breath (600s)

		-- UTILITY (eye is also here)
		[25] = {usage = "eye", show = false},             -- Eye of Kilrogg (45s)


		-- RITUALS
		[26] = {usage = "Ritual_of_Souls", show = false}, -- Ritual of Souls (600s)

		-- INFERNAL (removed Sacrifice)
		[27] = {usage = "inferno", show = false},         -- Inferno (5s summon)

		-- New entries go last: the saved config is indexed by position
		[28] = {usage = "sacrifice", show = true},        -- Demonic Sacrifice and the 30 min buffs it gives
	},
}

-- Default config is now loaded from Defaults_retail.lua which loads before Initialize_retail.lua

-- Casted spell variables (name, rank, target, target level) || Variables des sorts castés (nom, rang, cible, niveau de la cible)
Local.SpellCasted = {}

-- Timers variables || Variables des timers
Local.TimerManagement = {
	-- Spells to timer || Sorts à timer
	SpellTimer = setmetatable({}, metatable),
	-- Association of timers to Frames || Association des timers aux Frames
	TimerTable = setmetatable({}, metatable),
	-- Groups of timers by mobs || Groupes de timers par mobs
	SpellGroup = setmetatable(
		{
			{Name = "Rez", SubName = " ", Visible = 0},
			{Name = "Main", SubName = " ", Visible = 0},
			{Name = "Cooldown", SubName = " ", Visible = 0}
		},
		metatable
	),
	-- Last cast spell || Dernier sort casté
	LastSpell = {}
}


-- Variables of the invocation messages || Variables des messages d'invocation
Local.SpeechManagement = {
	-- Latest messages selected || Derniers messages sélectionnés
	-- Added 'RoS = 0' by Draven (April 3rd, 2008) || Added 'RoS = 0' by Draven (April 3rd, 2008)
	LastSpeech = {Pet = 0, Steed = 0, Rez = 0, TP = 0, RoS = 0},
	-- Messages to use after the spell succeeds || Messages à utiliser après la réussite du sort
	SpellSucceed = {
		-- Added 'RoS = setmetatable ({}, metatable),' by Draven (April 3rd, 2008) || Added 'RoS = setmetatable({}, metatable),' by Draven (April 3rd, 2008)
		RoS = setmetatable({}, metatable),
		Pet = setmetatable({}, metatable),
		Steed = setmetatable({}, metatable),
		Rez = setmetatable({}, metatable),
		TP = setmetatable({}, metatable),
		Sacrifice = setmetatable({}, metatable)
	},
}

-- Variables used for managing summoning and stone buttons || Variables utilisées pour la gestion des boutons d'invocation et d'utilisation des pierres
Local.Stone = {
	Soul = {Mode = 1, Location = {}},
	Health = {Mode = 1, Location = {}},
	Spell = {Mode = 1, Location = {}},
	Hearth = {Location = {}},
	Fire = {Mode = 1},
}
Local.SomethingOnHand = "Truc"

-- Component count variable || Variable de comptage des composants
Local.Reagent = {Infernal = 0, Demoniac = 0}

-- Variables used in demon management || Variables utilisées dans la gestion des démons
Local.Summon = {}

-- List of buttons available in each menu || Liste des boutons disponibles dans chaque menu
Local.Menu = {
	Pet = setmetatable({}, metatable),
	Buff = setmetatable({}, metatable),
	Curse = setmetatable({}, metatable)
}

-- Active Buffs Variable || Variable des Buffs Actifs
Local.BuffActif = {}

-- Variable of the state of the buttons (grayed or not) || Variable de l'état des boutons (grisés ou non)
Local.Desatured = {}

-- Last image used for the sphere || Dernière image utilisée pour la sphere
Local.LastSphereSkin = "Aucune"

-- Variables of care stone exchanges || Variables des échanges de pierres de soins
Local.Trade = {}

-- Variables used for the management of soul fragments || Variables utilisées pour la gestion des fragments d'âme
Local.Soulshard = {Count = 0, Move = 0}
Local.BagIsSoulPouch = {}

-- Variables used for warnings || Variables utilisées pour les avertissements
-- Antifear and Demonic or Elemental Target || Antifear et Cible démoniaque ou élémentaire
Local.Warning = {
	Antifear = {
		Toggle = 2,
		Icon = {"", "Immu", "Prot"}
	}
}

-- Time elapsed between two OnUpdate events || Temps écoulé entre deux event OnUpdate
Local.LastUpdate = {0, 0}

-- Use these to get buffs via OnUpdate on init
Local.buff_needed = false
Local.buff_attempts = 0

------------------------------------------------------------------------------------------------------
-- NECROSIS helper routines
------------------------------------------------------------------------------------------------------
local function BagNamesKnown()
	local res = true
	for container = 0, NUM_BAG_SLOTS, 1 do
		local name, id = NU.GetBagName(container)
		if name then
			-- bag name is in cache
		else
			res = false
			break
		end
	end
	
	return res
end

-- Function to check the presence of a buff on the unit.
-- Strictly identical to UnitHasEffect, but as WoW distinguishes Buff and DeBuff, so we have to.
-- Check for buff or debuff on unit || Vérifier un buff ou un debuff
-- F(string, string, bool)->bool
local function UnitHasAura(unit, name, isDebuff)
	local func = isDebuff and UnitDebuff or UnitBuff
	for i = 1, 40 do
		local auraName = func(unit, i)
		-- Secret aura names can't be compared by tainted code: nothing can be checked
		if issecretvalue and issecretvalue(auraName) then return false end
		if not auraName then return false end
		if auraName == name then return true end
	end
	return false
end

-- Wrapper functions for backward compatibility
local function UnitHasBuff(unit, effect)
	return UnitHasAura(unit, effect, false)
end

local function UnitHasEffect(unit, effect)
	return UnitHasAura(unit, effect, true)
end

-- Display the antifear button / warning || Affiche ou cache le bouton de détection de la peur suivant la cible.
local function ShowAntiFearWarning()
	local Actif = false -- Must be False, or a number from 1 to Local.Warning.Antifear.Icon[] max element.

	-- Checking if we have a target. Any fear need a target to be casted on
	if UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDead("target") then
		-- Checking if the target has natural immunity (only NPC target)
		-- The creature type can be a secret value (tainted code can't compare it): then skip this check
		local creatureType = UnitCreatureType("target")
		if not (issecretvalue and issecretvalue(creatureType))
		and not UnitIsPlayer("target") and ( Necrosis.IsTargetType(creatureType, "Undead") or creatureType == "Mechanical" ) then
			Actif = 2 -- Immun
		end
		-- We'll start to parse the target buffs, as his class doesn't give him natural permanent immunity
		if not Actif then
			for index=1, #Necrosis.AntiFear.Buff, 1 do
				if UnitHasBuff("target",Necrosis.AntiFear.Buff[index]) then
					Actif = 3 -- Prot
					break
				end
			end

			-- No buff found, let's try the debuffs
			for index=1, #Necrosis.AntiFear.Debuff, 1 do
				if UnitHasEffect("target",Necrosis.AntiFear.Debuff[index]) then
					Actif = 3 -- Prot
					break
				end
			end
		end

		-- An immunity has been detected before, but we still don't know why => show the button anyway
		if Local.Warning.Antifear.Immune and not Actif then
			Actif = 1
		end
	end

	if Actif then
		-- Antifear button is currently not visible, we have to change that
		if not Local.Warning.Antifear.Actif then
			Local.Warning.Antifear.Actif = true
			Necrosis:Msg(Necrosis.ChatMessage.Information.FearProtect, "USER")
			NecrosisAntiFearButton:SetNormalTexture("Interface\\Addons\\Necrosis\\UI\\AntiFear"..Local.Warning.Antifear.Icon[Actif].."-02")
			Necrosis:PlayAlert("Fear", Necrosis.Sound.Fear)
--			ShowUIPanel(NecrosisAntiFearButton)
			NecrosisAntiFearButton:Show()
			Local.Warning.Antifear.Blink = GetTime() + 0.6
			Local.Warning.Antifear.Toggle = 2

		-- Timer to make the button blink
		elseif GetTime() >= Local.Warning.Antifear.Blink then
			if Local.Warning.Antifear.Toggle == 1 then
				Local.Warning.Antifear.Toggle = 2
			else
				Local.Warning.Antifear.Toggle = 1
			end
			Local.Warning.Antifear.Blink = GetTime() + 0.4
			NecrosisAntiFearButton:SetNormalTexture("Interface\\Addons\\Necrosis\\UI\\AntiFear"..Local.Warning.Antifear.Icon[Actif].."-0"..Local.Warning.Antifear.Toggle)
		end

	elseif Local.Warning.Antifear.Actif then	-- No antifear on target, but the button is still visible => gonna hide it
		Local.Warning.Antifear.Actif = false
--		HideUIPanel(NecrosisAntiFearButton)
		NecrosisAntiFearButton:Hide()
	end
end

-- Cooldown swipe of the Healthstone item on its button || Balayage de cooldown de la pierre de soin sur son bouton
local function RefreshHealthstoneCooldown()
	local f = _G[Necrosis.Warlock_Buttons.health_stone.f]
	if not f then return end

	if not f.cooldown then
		f.cooldown = CreateFrame("Cooldown", f:GetName().."Cooldown", f)
		f.cooldown:SetAllPoints(f)
		f.cooldown:SetUseCircularEdge(true)
		f.cooldown:SetDrawSwipe(true)
		-- SetSwipeTexture resets the tint to white, so it comes first (issue #46) || SetSwipeTexture remet la teinte en blanc : on l'appelle avant la couleur
		f.cooldown:SetSwipeTexture("Interface\\AddOns\\Necrosis\\UI\\Mask", 0, 0, 0, 0.7)
		f.cooldown:SetSwipeColor(0, 0, 0, 0.7)
		f.cooldown:SetDrawEdge(true)
		f.cooldown:SetHideCountdownNumbers(true)
	end

	local loc = Local.Stone.Health.Location
	if Local.Stone.Health.OnHand and loc and loc[1] and loc[2] then
		local startTime, duration = ItemCooldown(loc[1], loc[2])
		if IsSecret(startTime) or IsSecret(duration) then
			-- the cooldown frame accepts values the addon cannot read
			pcall(f.cooldown.SetCooldown, f.cooldown, startTime, duration)
			return
		elseif startTime and startTime > 0 and duration and duration > 1.5 then
			f.cooldown:SetCooldown(startTime, duration)
			return
		end
	end
	f.cooldown:SetCooldown(0, 0)
end

-- the cooldown starts without any bag content change || le cooldown démarre sans changement de contenu des sacs
local hsCooldownFrame = CreateFrame("Frame")
hsCooldownFrame:RegisterEvent("BAG_UPDATE_COOLDOWN")
hsCooldownFrame:SetScript("OnEvent", function()
	if Local.InWorld then RefreshHealthstoneCooldown() end
end)

-- Function updating the buttons Necrosis and giving the state of the button of the soul stone || Fonction mettant à jour les boutons Necrosis et donnant l'état du bouton de la pierre d'âme
function UpdateIcons()

	-- Soul Stone || Pierre d'âme
	-----------------------------------------------

	-- We inquire to know if a stone of soul was used -> verification in the timers || On se renseigne pour savoir si une pierre d'âme a été utilisée --> vérification dans les timers
	local SoulstoneInUse = false
	if Local.TimerManagement.SpellTimer then
		for index = 1, #Local.TimerManagement.SpellTimer, 1 do
		--print(Local.TimerManagement.SpellTimer[index].Name)
			if  Necrosis.IsSpellRez(Local.TimerManagement.SpellTimer[index].Name) -- creation or resurrection spell name
			and Local.TimerManagement.SpellTimer[index].TimeMax > 0 then
				SoulstoneInUse = true
				break
			end
		end
	end

	-- RETAIL 12.0+: Soulstone is now a spell, not an item
	-- Mode 2: Soulstone is known but not on cooldown
	-- Mode 3: Soulstone is on cooldown (in use on someone)
	if SoulstoneInUse then
		Local.Stone.Soul.Mode = 3
	else
		Local.Stone.Soul.Mode = 2
	end
	-- RETAIL 12.0+: Soulstone is on cooldown (Mode 3)
	local stone_exists = (Local.Stone.Soul.Mode == 3)
	Necrosis:SoulstoneUpdateAttribute(stone_exists)

	-- Display of the mode icon || Affichage de l'icone liée au mode
	local f = _G[Necrosis.Warlock_Buttons.soul_stone.f]
	if f then
		f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\SoulstoneButton-0"..Local.Stone.Soul.Mode)

		-- Create circular cooldown if it doesn't exist
		if not f.cooldown then
			-- Create circular mask
			if not f.cdMask then
				f.cdMask = f:CreateMaskTexture()
				f.cdMask:SetTexture("Interface\\AddOns\\Necrosis\\UI\\Mask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
				f.cdMask:SetAllPoints(f)

				-- Apply mask to button texture
				local btnTex = f:GetNormalTexture()
				if btnTex then
					btnTex:AddMaskTexture(f.cdMask)
				end
			end

			-- Create cooldown without template (template doesn't exist in Retail 12.0)
			f.cooldown = CreateFrame("Cooldown", f:GetName().."Cooldown", f)
			if f.cooldown then
				f.cooldown:SetAllPoints(f)
				f.cooldown:SetUseCircularEdge(true)
				f.cooldown:SetDrawSwipe(true)
				-- SetSwipeTexture resets the tint to white, so it comes first (issue #46) || SetSwipeTexture remet la teinte en blanc : on l'appelle avant la couleur
				f.cooldown:SetSwipeTexture("Interface\\AddOns\\Necrosis\\UI\\Mask", 0, 0, 0, 0.7)
				f.cooldown:SetSwipeColor(0, 0, 0, 0.7)
				f.cooldown:SetDrawEdge(true)
				f.cooldown:SetHideCountdownNumbers(true)
			end
		end

		-- Update cooldown display - always check spell cooldown
		-- Soulstone spell ID is 20707
		if f.cooldown then
			local startTime, duration, isEnabled = GetSpellCooldown(20707)
			if startTime and startTime > 0 and duration and duration > 0 then
				f.cooldown:SetCooldown(startTime, duration)
			else
				f.cooldown:SetCooldown(0, 0)
			end
		end
	end

	-- Stone of life || Pierre de vie
	-----------------------------------------------

	-- Mode "I have one" (2) / "I have none" (1) || Mode "j'en ai une" (2) / "j'en ai pas" (1)
	if (Local.Stone.Health.OnHand) then
		Local.Stone.Health.Mode = 2
	else
		Local.Stone.Health.Mode = 1
		-- If out of combat and we can create a stone, we associate the left button to create a stone. || Si hors combat et qu'on peut créer une pierre, on associe le bouton gauche à créer une pierre.
		if Necrosis.IsSpellKnown("healthstone") then
			Necrosis:HealthstoneUpdateAttribute("NoStone")
		end
	end

	--Display of the mode icon || Affichage de l'icone liée au mode
	local f = _G[Necrosis.Warlock_Buttons.health_stone.f]
	if f then
		f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\HealthstoneButton-0"..Local.Stone.Health.Mode)
		RefreshHealthstoneCooldown()
	end
	if Necrosis.Debug.bags then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("UpdateIcons HS"
		.." OnHand="..tostring(Local.Stone.Health.OnHand)
		.." Mode="..tostring(Local.Stone.Health.Mode)
		.." Loc="..tostring(Local.Stone.Health.Location and Local.Stone.Health.Location[1])..","..tostring(Local.Stone.Health.Location and Local.Stone.Health.Location[2])
		.." bouton="..tostring(f ~= nil)
		)
	end

	-- Stone of spell || Pierre de sort
	-----------------------------------------------

	-- Stone in the inventory ... || Pierre dans l'inventaire...
	if Local.Stone.Spell.OnHand then
		-- ... and on the weapon = mode 3, otherwise = mode 2 || ... et sur l'arme = mode 3, sinon = mode 2
		if Local.SomethingOnHand == NecrosisConfig.ItemSwitchCombat[1] then
			Local.Stone.Spell.Mode = 3
		else
			Local.Stone.Spell.Mode = 2
		end
	-- Stone nonexistent ... || Pierre inexistante...
	else
		-- ... but on the weapon = mode 4, otherwise = mode 1 || ... mais sur l'arme = mode 4, sinon = mode 1
		if Local.SomethingOnHand == NecrosisConfig.ItemSwitchCombat[1] then
			Local.Stone.Spell.Mode = 4
		else
			Local.Stone.Spell.Mode = 1
		end
		-- If out of combat and we can create a stone, we associate the left button to create a stone. || Si hors combat et qu'on peut créer une pierre, on associe le bouton gauche à créer une pierre.
		if Necrosis.IsSpellKnown("spellstone") then
			Necrosis:SpellstoneUpdateAttribute("NoStone")
		end
	end

	-- Display of the mode icon || Affichage de l'icone liée au mode
	local f = _G[Necrosis.Warlock_Buttons.spell_stone.f]
	if f then
		f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\SpellstoneButton-0"..Local.Stone.Spell.Mode)
	end

	-- Fire stone || Pierre de feu
	-----------------------------------------------

	-- Stone in the inventory ... || Pierre dans l'inventaire...
	if Local.Stone.Fire.OnHand then
		-- ... and on the weapon = mode 3, otherwise = mode 2 || ... et sur l'arme = mode 3, sinon = mode 2
		if Local.SomethingOnHand == NecrosisConfig.ItemSwitchCombat[2] then
			Local.Stone.Fire.Mode = 3
		else
			Local.Stone.Fire.Mode = 2
		end
	-- Stone nonexistent ... || Pierre inexistante...
	else
		-- ... but on the weapon = mode 4, otherwise = mode 1 || ... mais sur l'arme = mode 4, sinon = mode 1
		if Local.SomethingOnHand == NecrosisConfig.ItemSwitchCombat[2] then
			Local.Stone.Fire.Mode = 4
		else
			Local.Stone.Fire.Mode = 1
		end
		-- If out of combat and we can create a stone, we associate the left button to create a stone. || Si hors combat et qu'on peut créer une pierre, on associe le bouton gauche à créer une pierre.
		if Necrosis.IsSpellKnown("firestone") then
			Necrosis:FirestoneUpdateAttribute("NoStone")
		end
	end

	-- Display of the mode icon || Affichage de l'icone liée au mode
	local f = _G[Necrosis.Warlock_Buttons.fire_stone.f]
	if f then
		f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\FirestoneButton-0"..Local.Stone.Fire.Mode)
	end

	-- Display resurrection timer on soulstone button if timers exist || Affichage du minuteur de rez sur le bouton SS s'il existe
	if Local.TimerManagement and Local.TimerManagement.SpellTimer and #Local.TimerManagement.SpellTimer > 0 then
		Necrosis:RezStoneUpdate(Local.TimerManagement.SpellTimer)
	end
end

-- Event : UNIT_SPELLCAST_SUCCEEDED
-- Manages everything related to successful spell casts || Permet de gérer tout ce qui touche aux sorts une fois leur incantation réussie
function SpellManagement(SpellCasted)
	if Necrosis.Debug.timers then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("SpellManagement (debug): spell="..tostring((SpellCasted and SpellCasted.Name) or "nil"))
	end

	local SortActif = false
	local cast_spell = SpellCasted
	
	if (cast_spell.Name) then
	
		
		-- Messages Posts Cast (Démons et TP)
		Local.SpeechManagement.SpellSucceed = Necrosis:Speech_Then(cast_spell, Local.SpeechManagement)

		-- Handle any timers on cast spells
		local spell = Necrosis.GetSpellById(cast_spell.Id)


		if spell and spell.Buff then
			-- Handled by the aura events
		elseif spell and spell.Timer then
			local target = {}
--[[
			if cast_spell.TargetName == UnitName("player") then
				cast_spell.TargetName = ""
				cast_spell.TargetGUID = ""
				target = {
					name = "",
					lvl  = cast_spell.TargetLevel,
					guid = "",
					}
			else
--]]
				target = {
					name = cast_spell.TargetName,
					lvl  = cast_spell.TargetLevel,
					guid = cast_spell.TargetGUID,
					}
--			end

			local cast_info = {}
			local spell = Necrosis.GetSpellById(cast_spell.Id)
			cast_info = {
				usage = spell.Usage,
				spell_id  = cast_spell.Id,
				guid = cast_spell.Guid,
				}
			if Necrosis.Debug.spells_cast then
				_G["DEFAULT_CHAT_FRAME"]:AddMessage("SpellManagement"
				.." s'"..tostring(cast_spell.Name or "nyl").."'"
				.." u'"..tostring(cast_info.usage or "nyl").."'"
				.." tn'"..tostring(target.name or "nyl").."'"
				.." tl'"..tostring(target.lvl or "nyl").."'"
				.." tg'"..tostring(target.guid or "nyl").."'"
				)
			end
		--print (spell.Usage,cast_spell.Id,cast_spell.Guid)
		--print (cast_spell.TargetName,cast_spell.TargetLevel,cast_spell.TargetGUID)
		--print (cast_spell.TargetName,cast_spell.TargetLevel,cast_spell.TargetGUID)
			Local.TimerManagement = Necrosis:TimerInsert(cast_info, target, Local.TimerManagement, "spell cast")
			
			--print (spell.Usage,cast_spell.Id,cast_spell.Guid)
		end
	end

	return
end

function CheckCorruptionRefresh(target, cast_guid, spell_id)

-- On verifie si la corruption doit etre refresh , si le talent(Afflication eternelle) est appris, a la suite de SB ou hanter le timer de la corru est réinitialisé
			local guid = UnitGUID("target")
			if IsSecret(guid) then return nil end -- target is unreadable: nothing can be matched
			local name = select(1, GetSpellInfo(spell_id))
			
			if not target or not guid or target == "Player" or not Necrosis.GetSpellById(spell_id)  then
			
			-- nothing to do
			return nil
			
			elseif Necrosis.Warlock_Spells[spell_id].Usage == "bolt" or Necrosis.Warlock_Spells[spell_id].Usage == "haunt" then-- Trait de l'ombre ou Hanter
			--print (guid, cast_guid, spell_id , name, Necrosis.Warlock_Spells[spell_id].Usage)
			
				for i=1,40 do 
						local NameDebuff, _, _, _, _,expirationTime = UnitAura("target", i, "PLAYER|HARMFUL")
						if IsSecret(NameDebuff) then break end -- unreadable aura: stop looking
						
						--On verifie que sur la cible on a bien corruption
						if NameDebuff == Necrosis.GetSpellName("corruption") then
									
							
								for index = 1, #Local.TimerManagement.SpellTimer, 1 do
							
									-- On recherche dans la table des Timer la corruption correspondante à la cible
									--if Local.TimerManagement.SpellTimer[index] then
									--print(Necrosis.TimerManagement.SpellTimer[index].Name,NameDebuff,Necrosis.TimerManagement.SpellTimer[index].TargetGUID,UnitGUID("target"))
										if Necrosis.TimerManagement.SpellTimer[index].Name == NameDebuff and  SameValue(Necrosis.TimerManagement.SpellTimer[index].TargetGUID, UnitGUID("target")) then
										
									-- On delete le timer actuel pour le remplacer
										Necrosis:RetraitTimerParIndex(index, Local.TimerManagement, "spell expired")
										--print ("spell deleted",index)
									-- On rajoute une Corruption avec un timer refresh
										SpellManagement(Local.SpellCasted[cast_guid])
																			
										Necrosis.GetSpellName("corruption")
										local spell = Necrosis.GetSpellById(Necrosis.GetSpell("corruption").ID)
										local cast_info = {}
										cast_info = {
											usage = "corruption",
											spell_id  = Necrosis.GetSpell("corruption").ID,
											guid = cast_guid,
											}
										target = {
											name = UnitName("Target"),--
											lvl  = UnitLevel("Target"),
											guid = UnitGUID("Target")
											}
										--Local.TimerManagement = Necrosis:TimerInsert(cast_info, target, Necrosis.TimerManagement, "spell cast")
										
										Local.TimerManagement = Necrosis:TimerInsert(cast_info, target, Local.TimerManagement, "spell cast")
										
										
										
										SpellManagement(Local.SpellCasted[cast_guid])
										
										
										end
						
									
									--end
						
								end
						end
				
				end	

			
		end
end
-- Events : CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS, CHAT_MSG_SPELL_AURA_GONE_SELF et CHAT_MSG_SPELL_BREAK_AURA
-- Manage the appearing and disappearing effects on the warlock || Permet de gérer les effets apparaissants et disparaissants sur le démoniste
-- Based on CombatLog || Basé sur le CombatLog
-- Shadow Trance is secret in combat (C_Secrets.GetSpellAuraSecrecy(17941) == 2): the aura scan can't see it then.
-- The game plays the sound itself once it is registered for the spell.
-- La Transe de l'ombre est masquée en combat : on confie le son au jeu, qui le joue lui-même pour ce sort.
function Necrosis.UpdateTranceSound()
	if not (C_UnitAuras and C_UnitAuras.AddAuraSound and Enum.UnitAuraSoundTrigger) then return end
	local wanted = NecrosisConfig.Sound and NecrosisConfig.ShadowTranceAlert ~= false
		and not (NecrosisConfig.Sounds and NecrosisConfig.Sounds.alerts and NecrosisConfig.Sounds.alerts.ShadowTrance == false)
	if wanted and not Necrosis.TranceSoundID then
		local ok, soundID = pcall(C_UnitAuras.AddAuraSound, Enum.UnitAuraSoundTrigger.Added,
			{ unitToken = "player", spellID = 17941, soundFileName = Necrosis.Sound.ShadowTrance })
		if ok then Necrosis.TranceSoundID = soundID end
	elseif not wanted and Necrosis.TranceSoundID then
		pcall(C_UnitAuras.RemoveAuraSound, Necrosis.TranceSoundID)
		Necrosis.TranceSoundID = nil
	end
end

-- Proc aura names come from the game language, the addon table can be in another one (forced English):
-- also compare with the name given by the spell ID || Noms des procs : langue du jeu, pas celle de l'addon
local PROC_SPELLS = { ShadowTrance = 17941, Backlash = 34936 }
function Necrosis.IsProc(nom, key)
	if type(nom) ~= "string" then return false end
	if nom == Necrosis.Translation.Proc[key] then return true end
	local id = PROC_SPELLS[key]
	local name = id and C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
	return name ~= nil and nom == name
end

function SelfEffect(action, nom)
--print (action, nom)
	if NecrosisConfig.LeftMount then
		local NomCheval1 = GetSpellInfo(NecrosisConfig.LeftMount)
	else
		local NomCheval1 = Necrosis.Warlock_Spells[23161].Name  -- Pallefroi 100 %
	end
	if NecrosisConfig.RightMount then
		local NomCheval2 = GetSpellInfo(NecrosisConfig.RightMount)
	else
		local NomCheval2 = Necrosis.Warlock_Spells[5784].Name -- Pallefroi 60%
	end

	local f = _G[Necrosis.Warlock_Buttons.mounts.f]
	if action == "BUFF" then
	--print (nom)
		local fs = _G[Necrosis.Warlock_Buttons.trance.f]
		local fb = _G[Necrosis.Warlock_Buttons.backlash.f]
		-- Changing the mount button when the Warlock is disassembled || Changement du bouton de monture quand le Démoniste est démonté
		if nom == Necrosis.Warlock_Spells[5784].Name or  nom == Necrosis.Warlock_Spells[23161].Name or nom == "NomCheval1" or nom == "NomCheval2" then
			Local.BuffActif.Mount = true
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.mounts.high)
				f:GetNormalTexture():SetDesaturated(nil)
			end
		-- Change Dominated Domination Button if Enabled + Cooldown Timer || Changement du bouton de la domination corrompue si celle-ci est activée + Timer de cooldown
		elseif Necrosis.IsSpellKnown("domination") 
			and (nom == Necrosis.GetSpellName("domination")) 
			then -- 15
			Local.BuffActif.Domination = true
			local f = _G[Necrosis.Warlock_Buttons.domination.f]
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.domination.high)
				f:GetNormalTexture():SetDesaturated(nil)
			end
		-- RETAIL: Soul Link removed in Midnight (no longer exists)
		--[[ Soul Link button change (Removed in Midnight)
		elseif Necrosis.IsSpellKnown("link")
			and (nom == Necrosis.GetSpellName("link"))
			then -- 38
			Local.BuffActif.SoulLink = true
			local f = _G[Necrosis.Warlock_Buttons.link.f]
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.link.high)
				f:GetNormalTexture():SetDesaturated(nil)
			end
		]]
		-- If Backlash or MoltenCore, to display the icon and we proc the sound || si Contrecoup, pouf on affiche l'icone et on proc le son
		-- If By-effect, one-on-one icon and one proc the sound || if By-effect, pouf one posts the icon and one proc the sound
		
		elseif Necrosis.IsProc(nom, "Backlash") or (nom == select(1, GetSpellInfo(47247)) and NecrosisConfig.ShadowTranceAlert) then
			
			
			
			if nom == select(1, GetSpellInfo(47247)) then -- Motencore
				--print (select(1, GetSpellInfo(47247)))
				Necrosis:Msg(Necrosis.ProcText.MoltenCore, "USER")
				Necrosis:PlayAlert("Backlash", 12977)	

			else
				Necrosis:Msg(Necrosis.ProcText.Backlash, "USER")
				Necrosis:PlayAlert("Backlash", Necrosis.Sound.Backlash)	
			
			end
			
			
			fb:Show()
			
		-- If Twilight, to display the icon and sound || si Crépuscule, pouf on affiche l'icone et on proc le son
		-- If Twilight / Nightfall, puff one posts the icon and one proc the sound || if Twilight/Nightfall, pouf one posts the icon and one proc the sound
		elseif Necrosis.IsProc(nom, "ShadowTrance") and NecrosisConfig.ShadowTranceAlert then
			Necrosis:Msg(Necrosis.ProcText.ShadowTrance, "USER")
			if not Necrosis.TranceSoundID then Necrosis:PlayAlert("ShadowTrance", Necrosis.Sound.ShadowTrance) end
			fs:Show()
		end
	else
		-- Changing the mount button when the Warlock is dismount || Changement du bouton de monture quand le Démoniste est démonté
		if nom == Necrosis.Warlock_Spells[5784].Name or  nom == Necrosis.Warlock_Spells[23161].Name or nom == "NomCheval1" or nom == "NomCheval2" then
			Local.BuffActif.Mount = false
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.mounts.norm)
			end
		-- Domination button change when Warlock is no longer under control || Changement du bouton de Domination quand le Démoniste n'est plus sous son emprise
		elseif Necrosis.IsSpellKnown("domination") -- known
			and (nom == Necrosis.GetSpellName("domination")) 
			then -- 15
			Local.BuffActif.Domination = false
			local f = _G[Necrosis.Warlock_Buttons.domination.f]
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.mounts.norm)
			end
		-- RETAIL: Soul Link removed in Midnight (no longer exists)
		--[[ Changing the Spiritual Link button (Removed in Midnight)
		elseif Necrosis.IsSpellKnown("link") -- known
			and (nom == Necrosis.GetSpellName("link"))
			then -- 38
			Local.BuffActif.SoulLink = false
			local f = _G[Necrosis.Warlock_Buttons.link.f]
			if f then
				f:SetNormalTexture(Necrosis.Warlock_Buttons.link.norm)
			end
		]]
		-- Hide the shadowtrance (nightfall) or backlash buttons when the state is ended
		elseif Necrosis.IsProc(nom, "ShadowTrance") or nom == select(1, GetSpellInfo(47247)) or Necrosis.IsProc(nom, "Backlash") then
			local fs = _G[Necrosis.Warlock_Buttons.trance.f]
			local fb = _G[Necrosis.Warlock_Buttons.backlash.f]
			fs:Hide()
			fb:Hide()
		end
	end
	Necrosis:UpdateMana()
	return
end

------------------------------------------------------------------------------------------------------
-- NECROSIS FUNCTIONS || FONCTIONS NECROSIS
------------------------------------------------------------------------------------------------------
local function SatList(list, val)
	for i, v in pairs(list) do
		menuVariable = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
		local tex = menuVariable and menuVariable:GetNormalTexture()
		if tex then
			tex:SetDesaturated(val)
		end
	end
end
-- Event : UNIT_PET
-- Allows the servo to be timed, as well as to prevent for servo breaks || Permet de timer les asservissements, ainsi que de prévenir pour les ruptures d'asservissement
-- Also change the name of the pet to the replacement of it || Change également le nom du pet au remplacement de celui-ci
function Necrosis:ChangeDemon()
	if Necrosis.IsSpellKnown("enslave") then -- can enslave a demon
		-- If the new demon is a slave demon, we put a 5 minute timer || Si le nouveau démon est un démon asservi, on place un timer de 5 minutes
		if UnitHasEffect("pet", Necrosis.GetSpellName("enslave")) then 
			if (not Local.Summon.DemonEnslaved) then
				Local.Summon.DemonEnslaved = true
				--Necrosis:Msg("ENSLAVE", "USER")
--[[ timer should have been put in place on spell cast...
--]]
			end
		else
			-- When the enslaved demon is lost, remove the timer and warn the warlock || Quand le démon asservi est perdu, on retire le Timer et on prévient le Démoniste
			if (Local.Summon.DemonEnslaved) then
				Local.Summon.DemonEnslaved = false
				Local.TimerManagement = Necrosis:RetraitTimerParNom(
					Necrosis.GetSpellName("enslave"), -- 10
					Local.TimerManagement, "enslaved demon lost")
				Necrosis:PlayAlert("EnslaveEnd", Necrosis.Sound.EnslaveEnd)
				Necrosis:Msg(Necrosis.ChatMessage.Information.EnslaveBreak, "USER")
			end
		end
	end

	-- If the demon is not enslaved we define its title, and we update its name in Necrosis || Si le démon n'est pas asservi on définit son titre, et on met à jour son nom dans Necrosis
	Local.Summon.LastDemonType = Local.Summon.DemonType
	Local.Summon.DemonType = UnitCreatureFamily("pet") or nil
	Local.Summon.DemonId = Necrosis.Utils.ParseGUID(UnitGUID("pet")) or nil
	
	local high = nil
	for i = 1, #Necrosis.Warlock_Lists.pets, 1 do -- pets + but we'll only match normal pets
		local fn = Necrosis.Warlock_Buttons[Necrosis.Warlock_Lists.pets[i].f_ptr].f
		local f = _G[fn]
		local spell = Necrosis.GetSpell(Necrosis.Warlock_Lists.pets[i].high_of)
		if f and spell and spell.PetId then
			if tonumber(Local.Summon.DemonId) == spell.PetId then
				NecrosisConfig.PetInfo[Necrosis.Warlock_Lists.pets[i].high_of] = UnitName("pet")
				high = spell.PetId -- only expect one
				f:LockHighlight()
			else
				f:UnlockHighlight(f.norm)
			end
		end
	end
	-- UpdateMana() is called from UNIT_MANA event, no need to call it here
	-- which would cause tainted value errors when called from restricted events

--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("ChangeDemon"
.." ld'"..tostring(Local.Summon.LastDemonType).."'"
.." dt'"..tostring(Local.Summon.DemonType).."'"
.." di'"..tostring(Local.Summon.DemonId).."'"
.." hi'"..tostring(high).."'"
.." up'"..tostring(UnitName("pet")).."'"
)
--]]
	return
end

local function SetupSpells(reason)
	Necrosis:SpellSetup(reason)

	-- associate the mounts to the sphere button || Association du sort de monture correct au bouton
	if GetSpellInfo(5784) or GetSpellInfo(23161) then
		Local.Summon.SteedAvailable = true
	else
		Local.Summon.SteedAvailable = false
	end
    
	



	if not InCombatLockdown() then
		Necrosis:MainButtonAttribute()
		Necrosis:BuffSpellAttribute()
		Necrosis:PetSpellAttribute()
		Necrosis:CurseSpellAttribute()
		Necrosis:StoneAttribute(Local.Summon.SteedAvailable)
	end

	-- One-time reset: until the menus honoured PetShow / CurseShow, a "false" was written for every spell
	-- not detected yet and meant nothing. Now that it hides the button, start from "all shown".
	-- Réinitialisation unique : ces "false" automatiques ne reflétaient aucun choix du joueur.
	if not NecrosisConfig.MenuShowFilterV1 then
		NecrosisConfig.MenuShowFilterV1 = true
		NecrosisConfig.PetShow = {}
		NecrosisConfig.CurseShow = {}
	end
	NecrosisConfig.PetShow = NecrosisConfig.PetShow or {}
	NecrosisConfig.CurseShow = NecrosisConfig.CurseShow or {}

	-- Update demon configuration for newly learned spells (auto-enable them)
	for i = 1, #Necrosis.Warlock_Lists.pets do
		-- same test as the menu itself || même test que le menu
		local spellKnown = Necrosis.IsSpellKnown(Necrosis.Warlock_Lists.pets[i].high_of)

		if spellKnown and NecrosisConfig.PetShow[i] == nil then
			-- Auto-enable newly learned demons
			NecrosisConfig.PetShow[i] = true
		elseif not spellKnown then
			-- Forget the choice of a demon not known: it is switched on again when learned
			NecrosisConfig.PetShow[i] = nil
		end
	end

	-- (re)create the icons around the main sphere after config is updated
	Necrosis:CreateMenu()
	Necrosis:ButtonSetup()

	-- Check for stones - the buttons can be updated as needed
	Necrosis:BagExplore()

	--[[ Determine the pet out, if any, and mark its button.
		Really to clear the buttons in case we 'lose' the pet
		on a reload / crash / other reason.
		The event UNIT_PET is triggered at init / reload IF a pet is out
	--]]
	Necrosis:ChangeDemon()
end

-- SPELLS_CHANGED fires several times in a row (login, zoning, talents) and SetupSpells rebuilds the menus:
-- coalesce a burst into one call, and retry later instead of dropping it when it arrives in combat.
-- SPELLS_CHANGED arrive en rafale : un seul appel regroupé, reporté si on est en combat.

-- Shard counter text on the sphere: "07", or "07/32" when the Destroy Shards button is shown (limit), in red above
-- the limit (issue #46)
local function ShardLimitActive()
	local pos = NecrosisConfig.StonePosition
	return pos and (pos[7] or 0) > 0
end

local function ShardCountText()
	local c = Local.Soulshard.Count
	local text = (c < 10) and ("0"..c) or tostring(c)
	if ShardLimitActive() then
		local limit = NecrosisConfig.DestroyCount or 32
		text = text.."/"..limit
		if c > limit then text = "|cffff3333"..text.."|r" end
	end
	return text
end

-- Over the limit: highlight the Destroy Shards button and say it once. The extra shards cannot be destroyed
-- automatically: the game blocks DeleteCursorItem (ADDON_ACTION_BLOCKED) unless it comes from a player click, so the
-- player destroys them with a right-click on the button (tested in game, issue #46).
-- Au-dessus de la limite : bouton mis en évidence et message unique. La destruction automatique est refusée par le jeu.
local function CheckShardLimit()
	local limit = NecrosisConfig.DestroyCount or 32
	local over = ShardLimitActive() and Local.Soulshard.Count > limit

	local b = _G[Necrosis.Warlock_Buttons.destroy_shards.f]
	if b then
		b:SetNormalTexture(over and Necrosis.Warlock_Buttons.destroy_shards.high or Necrosis.Warlock_Buttons.destroy_shards.norm)
	end

	if over then
		if not Local.ShardOverNotified then
			Local.ShardOverNotified = true
			Necrosis:Msg((L and L["SHARD_OVER_LIMIT"]) or "Soul shards over the limit: right-click the Destroy Shards button.", "USER")
		end
	else
		Local.ShardOverNotified = false
	end
end

local spellsChangedPending = false
local function RunSpellsChanged()
	if InCombatLockdown() then
		C_Timer.After(5, RunSpellsChanged)
		return
	end
	spellsChangedPending = false
	SetupSpells("SPELLS_CHANGED")
end

-- A buff timer (Demonic Sacrifice lost on a new summon...) leaves with its buff. Compared with the auras
-- themselves, not with the previous snapshot: the loss may be the very first aura change after a /reload.
-- Le timer d'un buff part avec lui : on compare aux auras présentes, pas au relevé précédent.
local function RemoveFadedBuffTimers(current)
	local timers = Local.TimerManagement
	local player = UnitGUID("player")
	for index = #timers.SpellTimer, 1, -1 do
		local timer = timers.SpellTimer[index]
		local spell = timer and Necrosis.GetSpell(timer.Usage)
		if spell and spell.Buff and timer.TargetGUID == player and not current[timer.Name] then
			Local.TimerManagement = Necrosis:RetraitTimerParIndex(index, timers, "buff faded")
		end
	end
end

-- Self aura changes without the combat log (issue #46): compare the player's auras with the previous snapshot and
-- feed SelfEffect() with what appeared ("BUFF") and what faded ("DEBUFF"), as the combat log branch used to do.
-- The first scan only memorizes the auras (no proc replayed at login); a refused read keeps the old snapshot.
-- Auras du joueur sans journal de combat : apparu -> SelfEffect("BUFF"), disparu -> SelfEffect("DEBUFF").
local playerAuraSnapshot = nil
local auraScanPending = false
local function ScanPlayerAuras()
	auraScanPending = false
	local current = {}
	local unreadable = false
	for i = 1, 40 do
		local aura, restricted = NecrosisCompat.GetPlayerAuraByIndex(i)
		if restricted then return end -- unreadable right now (combat restriction): try again on the next event
		if not aura then break end
		local name = aura.name
		if IsSecret(name) then
			unreadable = true -- it could be the buff of a running timer: remove nothing this time
		elseif name then
			current[name] = true
		end
	end
	local previous = playerAuraSnapshot
	playerAuraSnapshot = current
	if not previous then
		if not unreadable then RemoveFadedBuffTimers(current) end
		return
	end
	for name in pairs(current) do
		if not previous[name] then SelfEffect("BUFF", name) end
	end
	for name in pairs(previous) do
		if not current[name] then SelfEffect("DEBUFF", name) end
	end
	if not unreadable then RemoveFadedBuffTimers(current) end
end

--[[ SetupBuffTimers
This routine is invoked during initialization to get warlock buffs, if any.
However, it seems buffs are not available until after Necrosis initializes on a login. 
Use variables above and OnUpdate to get them, if needed.
--]]
function SetupBuffTimers()
--		print(("%d=%s, %s, %.2f minutes left."):format(i,name,icon,(etime-GetTime())/60))
	if Necrosis.Debug.init_path then
		print("SetupBuffTimers"
			.." bn'"..tostring(Local.buff_needed).."'"
			.." ba'"..tostring(Local.buff_attempts).."'"
			)
	end
	local buffs_found = false
	local res = false
	for i=1,40 do -- hate hard coded numbers! Forums suggest the max buffs is 32 but no one is sure...
	  -- Use C_UnitAuras.GetAuraDataByIndex() in Retail 12.0+
	  local auraData, restricted = NecrosisCompat.GetPlayerAuraByIndex(i)
	  if restricted then break end -- auras unreadable right now: do not retry the other indexes

	  if auraData then
	    buffs_found = true
	    local name = auraData.name
	    local spellId = auraData.spellId
	    local expirationTime = auraData.expirationTime
	    local duration = auraData.duration
	    -- Secret aura values can't be used by tainted code: such an aura is ignored
	    local readable = not (IsSecret(name) or IsSecret(expirationTime) or IsSecret(duration))
	    if readable then
	      expirationTime = expirationTime or 0
	      duration = duration or 0
	    end

	    if readable and Necrosis.Debug.init_path then
	      print("SetupBuffTimers"
	        .." '"..name.."'"
	        .." "..Necrosis.Utils.TimeLeft(expirationTime-GetTime())
	        )
	    end

	    local s_id, s_usage, s_timer, s_buff, s_cool
	    if readable then
	      s_id, s_usage, s_timer, s_buff, s_cool = Necrosis.GetSpellByName(name)
	    end
	    -- Check if spell should be restored: s_buff=true OR special case RestoreBuff for soulstone
	    local spell_config = Necrosis.GetSpell(s_usage)
	    local should_restore = s_timer and (s_buff or (spell_config and spell_config.RestoreBuff))

	    if should_restore then
	      local target = {
	          name = UnitName("player"),
	          lvl  = UnitLevel("player"),
	          guid = UnitGUID("player"),
	          }
	      local cast_info = {
	        usage = s_usage,
	        spell_id  = s_id,
	        guid = "",
	        }
	      Local.TimerManagement = Necrosis:TimerInsert(cast_info, target, Local.TimerManagement, "buff found", expirationTime-duration, duration, s_cool)
	    end
	  else
	    break -- no more
	  end
	end

	if buffs_found or (Local.buff_attempts >= 5) then
		-- we are ok
		Local.buff_needed = false
		Local.buff_attempts = 0
	else
		-- There could be no buffs or they are not ready yet
		-- Check every second up to the max attempts above
		Local.buff_needed = true
		Local.buff_attempts = Local.buff_attempts + 1
	end
end

local function StartInit(fm)
	-- unregister, server can spam unrelated ids  !?
	fm:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
	-- A /reload or reconnection in combat: the secure frames cannot be touched, wait for the end of combat
	-- /reload ou reconnexion en combat : les frames securisees sont verrouillees, on attend la fin du combat
	if InCombatLockdown() then
		local waiter = CreateFrame("Frame")
		waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
		waiter:SetScript("OnEvent", function(self)
			self:UnregisterAllEvents()
			StartInit(fm)
		end)
		return
	end
	-- Initialization of the mod || Initialisation du mod
	Necrosis:Initialize(Local.DefaultConfig)
	-- Set timers if any buffs are on
	SetupBuffTimers()

	--[[ Once the localized strings are known, build the buttons.
	--]]
	Local.InWorld = true
end

-- Removes the running timers of a spell that was just unchecked in the options
-- Retire les timers en cours d'un sort qui vient d'être décoché dans les options
function Necrosis:RemoveTimersByUsage(usage)
	local timers = Local.TimerManagement
	for index = #timers.SpellTimer, 1, -1 do
		if Necrosis.TimerUsageMatches(timers.SpellTimer[index].Usage, usage) then
			Local.TimerManagement = Necrosis:RetraitTimerParIndex(index, timers, "timer unchecked")
		end
	end
	Necrosis:RefreshTimerDisplay()
end

-- Redraws the running timers after a change of timer mode: bars are hidden in the other modes, and timers
-- started there never had one
-- Redessine les timers en cours après un changement de mode : les barres sont masquées dans les autres modes,
-- et les timers lancés dans ces modes n'en ont jamais eu
function Necrosis:RefreshTimerDisplay()
	local timers = Local.TimerManagement

	-- Start from a clean state || On repart d'un affichage vide
	local i = 1
	while _G["NecrosisTimerFrame"..i] do
		_G["NecrosisTimerFrame"..i]:Hide()
		i = i + 1
	end
	for index = 1, #timers.TimerTable do
		timers.TimerTable[index] = false
	end
	for index in pairs(timers.SpellGroup) do
		if _G["NecrosisSpellTimer"..index] then _G["NecrosisSpellTimer"..index]:Hide() end
	end
	if _G["NecrosisListSpells"] then NecrosisListSpells:SetText("") end

	if NecrosisConfig.TimerType ~= 1 then
		return -- text timers are redrawn by OnUpdate || les timers texte sont redessinés par OnUpdate
	end

	for index, timer in ipairs(timers.SpellTimer) do
		timers.TimerTable[index] = true
		timer.Gtimer = index
		local spell = Necrosis.GetSpell(timer.Usage)
		local texture = C_Spell.GetSpellTexture(spell and spell.ID or timer.Name)
		local label, bar = Necrosis:AddFrame("NecrosisTimerFrame"..index, texture)
		if label and bar then
			label:SetText(timer.Name)
			bar:SetMinMaxValues(timer.TimeMax - timer.Time, timer.TimeMax - timer.Time + timer.MaxBar)
		end
	end
	NecrosisUpdateTimer(timers.SpellTimer, timers.SpellGroup)
end

-- Function started when updating the interface (main) - every 0.1 seconds || Fonction lancée à la mise à jour de l'interface (main) -- Toutes les 0,1 secondes environ
function Necrosis:OnUpdate(something, elapsed)
	
	Local.LastUpdate[1] = Local.LastUpdate[1] + elapsed
	Local.LastUpdate[2] = Local.LastUpdate[2] + elapsed

	-- If smooth scroll timers, we update them as soon as possible || Si défilement lisse des timers, on les met à jours le plus vite possible
	if NecrosisConfig.Smooth then
		NecrosisUpdateTimer(Local.TimerManagement.SpellTimer, Local.TimerManagement.SpellGroup)
	end

	-- If timers texts, we update them very quickly also || Si timers textes, on les met à jour très vite également
	if NecrosisConfig.TimerType == 2 then
		Necrosis:TextTimerUpdate(Local.TimerManagement.SpellTimer, Local.TimerManagement.SpellGroup)
	end

	-- Every second || Toutes les secondes
	if Local.LastUpdate[1] > 1 then
	-- If configured, sorting fragments every second || Si configuré, tri des fragments toutes les secondes
		if NecrosisConfig.SoulshardSort and Local.Soulshard.Move > 0  then
			--Necrosis:SoulshardSwitch("MOVE")
		end

		-- Cache spell names to avoid repeated lookups
		local rezSpellName = Necrosis.GetSpellName("ss_rez")
		local banishSpellName = Necrosis.GetSpellName("banish")
		local enslaveSpellName = Necrosis.GetSpellName("enslave")

		-- Timers Table Course || Parcours du tableau des Timers
		if Local.TimerManagement.SpellTimer[1] then
			for index = 1, #Local.TimerManagement.SpellTimer, 1 do

				if Local.TimerManagement.SpellTimer[index] then


					-- We remove the completed timers || On enlève les timers terminés
					local TimeLocal = GetTime()

					if TimeLocal >= (Local.TimerManagement.SpellTimer[index].TimeMax - 0.5) then
						local StoneFade = false
						-- If the timer was that of Soul Stone, warn the Warlock || Si le timer était celui de la Pierre d'âme, on prévient le Démoniste
						if Local.TimerManagement.SpellTimer[index].Name == rezSpellName then
							Necrosis:Msg(Necrosis.ChatMessage.Information.SoulstoneEn, "USER")
							Necrosis:PlayAlert("SoulstoneEnd", Necrosis.Sound.SoulstoneEnd)
							StoneFade = true
						elseif Local.TimerManagement.SpellTimer[index].Name == banishSpellName then --Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["banish"]].Name then -- 9
							Local.TimerManagement.Banish = false
						end
						-- Otherwise we remove the timer silently (but not in case of enslave) || Sinon on enlève le timer silencieusement (mais pas en cas d'enslave)
						if not (Local.TimerManagement.SpellTimer[index].Name == enslaveSpellName) then
							
							Local.TimerManagement = Necrosis:RetraitTimerParIndex(index, Local.TimerManagement, "spell expired")
							index = 0
							if StoneFade then
								-- We update the appearance of the button of the soul stone || On met à jour l'apparence du bouton de la pierre d'âme
								UpdateIcons()
							end
							break
						end
					end
				end
			end
		end
		
		if Local.buff_needed then
			SetupBuffTimers()
		end
		
		Local.LastUpdate[1] = 0
	-- Every half second || Toutes les demies secondes
	elseif Local.LastUpdate[2] > 0.5 then
		-- If normal graphical timers scroll, then we update every 0.5 seconds || Si défilement normal des timers graphiques, alors on met à jour toutes les 0.5 secondes
		if not NecrosisConfig.Smooth then
			NecrosisUpdateTimer(Local.TimerManagement.SpellTimer, Local.TimerManagement.SpellGroup)
		end
		
		
		-- If configured, display warnings from Antifear || Si configuré, affichage des avertissements d'Antifear
		if NecrosisConfig.AntiFearAlert then
			ShowAntiFearWarning()
		end
		-- If configured, the Sphere is transfected into a Ground Chrono || Si configuré, on transfome la Sphere en Chrono de Rez
		if (NecrosisConfig.CountType == 3 or NecrosisConfig.Circle == 2)
			and (Local.Stone.Soul.Mode == 3 or Local.Stone.Soul.Mode == 4)
			then
				Local.LastSphereSkin = Necrosis:RezTimerUpdate(
					Local.TimerManagement.SpellTimer, Local.LastSphereSkin
				)
		end
		-- If soul stone button is shown and timer is active then put timer on the stone
		if _G[Necrosis.Warlock_Buttons.soul_stone.f] then
			Necrosis:RezStoneUpdate(Local.TimerManagement.SpellTimer)
		end
		Local.LastUpdate[2] = 0
	end
end

------------------------------------------------------------------------------------------------------
-- FUNCTIONS NECROSIS "ON EVENT" || FONCTIONS NECROSIS "ON EVENT"
------------------------------------------------------------------------------------------------------
local function ev_out(event, msg, init, events, spells)
	local output = false
	-- What was requested?
	if Necrosis.Debug.init_path and init then
		output = true
	end
	if Necrosis.Debug.events and events then
		output = true
	end
	if Necrosis.Debug.spells_cast and spells then
		output = true
	end

	if not output then
		return
	end
	-- msg may be built from secret values (e.g. UNIT_SPELLCAST_SENT): never compare it
	if issecretvalue and issecretvalue(msg) then
		-- cannot be inspected, print as is
	elseif msg == nil or msg == "" then
		-- no additional message
	else
		msg = " '"..tostring(msg).."'"

	end
	if output then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("Init ::: "..tostring(event)
			..tostring(msg)
		)
	end
end

--[[ Function started according to the intercepted event || Fonction lancée selon l'événement intercepté
NOTE: At entering world AND a warlock, this attempts to get localized strings from WoW.
This may take calls to the server on first session login of a warlock. The init of Necrosis is delayed until those strings are done. 
This *should* happen quickly. Waiting avoids issues by ensuring localized strings are known before used.
--]]
function Necrosis:OnEvent(event,...)
	local arg1,arg2,arg3,arg4,arg5,arg6 = ...

	local fm = _G[Necrosis.Warlock_Buttons.main.f]
	local ev = {} -- debug
	local msg = ""

	if (event == "PLAYER_LOGIN") then
		ev_out(event, "", true, true, false)
		-- Migration (issue #46): StonePosition passe en numérotation compacte 1..6.
		-- Les anciennes cases étaient écrites au mauvais index : on remet tout à visible, une seule fois.
		if NecrosisConfig and NecrosisConfig.StonePositionVersion ~= 2 then
			NecrosisConfig.StonePosition = {1, 2, 3, 4, 5, 6, 7, 8, 9}
			NecrosisConfig.StonePositionVersion = 2
		end
		-- The defaults table actually used (Initialize_retail.lua) has no ShadowTranceAlert / CreatureAlert, so both stayed
		-- nil and the Shadow Trance / Backlash proc and the Enslave/Banish alerts never showed (issue #46).
		-- Fill them in once, keeping any saved value || Comble les clés absentes sans écraser une valeur enregistrée.
		if NecrosisConfig then
			for _, key in ipairs({"ShadowTranceAlert", "CreatureAlert"}) do
				if NecrosisConfig[key] == nil then NecrosisConfig[key] = true end
			end
			-- Destroy Shards button: shard limit and default position next to the sphere (issue #46)
			if NecrosisConfig.DestroyCount == nil then NecrosisConfig.DestroyCount = 32 end
			NecrosisConfig.FramePosition = NecrosisConfig.FramePosition or {}
			if not NecrosisConfig.FramePosition["NecrosisDestroyShardsButton"] then
				NecrosisConfig.FramePosition["NecrosisDestroyShardsButton"] = {"CENTER", "NecrosisMainSphere", "CENTER", 38.235, -19.482, 1.55}
			end
		end
		Necrosis.SyncAlertMouse()
		if NecrosisConfig then Necrosis.UpdateTranceSound() end
		-- Issue #46: BAG_UPDATE was listed but never registered, so bag changes (new stone, shard count) were not seen.
		-- Registered at PLAYER_LOGIN: the Events list of Initialize_retail.lua is never registered, and PLAYER_ENTERING_WORLD is not delivered.
		pcall(function()
			local bagFrame = _G["NecrosisEventFrame"]
			if bagFrame then
				bagFrame:RegisterEvent("BAG_UPDATE")
				-- Counts (shards) are only reliable once the bag update batch is finished || Les compteurs ne sont fiables qu'en fin de lot
				bagFrame:RegisterEvent("BAG_UPDATE_DELAYED")
				-- Same story for the Enslave/Banish alert buttons: they are shown from this event || Idem pour les boutons d'alerte Asservir/Bannir
				bagFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
				-- Rebuild buttons/menus when a spell is learned (no /reload needed) || Reconstruit boutons/menus quand un sort est appris
				bagFrame:RegisterEvent("SPELLS_CHANGED")
				-- Combat transitions (timers cleanup, alert mouse, icons) and demon changes || Transitions de combat et changement de démon
				bagFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
				bagFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
				bagFrame:RegisterUnitEvent("UNIT_PET", "player")
				-- Gray / restore the spell buttons on death and resurrection || Grise / restaure les boutons à la mort et à la résurrection
				bagFrame:RegisterEvent("PLAYER_DEAD")
				bagFrame:RegisterEvent("PLAYER_ALIVE")
				bagFrame:RegisterEvent("PLAYER_UNGHOST")
				-- COMBAT_LOG_EVENT_UNFILTERED cannot be registered by an addon on this client (ADDON_ACTION_FORBIDDEN), so the
				-- self aura changes (Shadow Trance / Backlash procs, mounts...) are read from UNIT_AURA instead.
				-- Le journal de combat est interdit aux addons sur ce client : on lit les changements d'auras via UNIT_AURA.
				bagFrame:RegisterUnitEvent("UNIT_AURA", "player")
			end
		end)
	elseif (event == "PLAYER_LEAVING_WORLD") then
		ev_out(event, "", true, true, false)
	end

	if (event == "PLAYER_ENTERING_WORLD") then
		local _, Class = UnitClass("player")
		msg = " '"..tostring(done).."'"
			.." '"..tostring(Local.InWorld).."'"
		ev_out(event, msg, false, true, false)
		if Class == "WARLOCK" then
			if Local.InWorld then
			else
				ev_out(event, done, true, false, false)
				-- Initialize immediately instead of waiting for items
				Necrosis:Initialize(Local.DefaultConfig)
				Local.InWorld = true

				-- ✅ Register UNIT_HEALTH/UNIT_MANA from secure context (PLAYER_ENTERING_WORLD)
				pcall(function()
					local eventFrame = _G["NecrosisEventFrame"]
					if eventFrame then
						eventFrame:RegisterEvent("UNIT_HEALTH")
						eventFrame:RegisterEvent("UNIT_MANA")
					end
				end)

				-- Also register via UpdateHealth/UpdateMana in case event registration fails
				C_Timer.After(0.3, function()
					Necrosis:UpdateHealth()
					Necrosis:UpdateMana()
				end)

				-- Restore the saved sphere texture color at startup and update counter
				if not NecrosisConfig.NecrosisColor then
					NecrosisConfig.NecrosisColor = "666"
				end
				Local.LastSphereSkin = "Aucune"  -- Force update by resetting cache

				-- Force an update now to show the health counter and apply saved skin
				C_Timer.After(0.2, function()
					-- Apply the saved skin texture
					local fm = _G[Necrosis.Warlock_Buttons.main.f]
					if fm then
						fm:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..NecrosisConfig.NecrosisColor.."\\Shard0")
						Local.LastSphereSkin = NecrosisConfig.NecrosisColor.."\\Shard0"
					end
					-- Show health counter
					Necrosis:UpdateHealth()
				end)

				-- ✅ FALLBACK: Update health counter every 0.5s if events aren't firing
				-- This ensures counter always updates even if UNIT_HEALTH event fails
				C_Timer.NewTicker(0.5, function()
					Necrosis:UpdateHealth()
				end)

				-- Auto-register spell events from player context
				C_Timer.After(0.5, function()
					if SlashCmdList["NECTIMER"] then
						SlashCmdList["NECTIMER"]()
					end
				end)

			end

			-- Detecting the type of demon present at the connection || Détection du Type de démon présent à la connexion
			Local.Summon.DemonType = UnitCreatureFamily("pet")
		end
	elseif event == "GET_ITEM_INFO_RECEIVED" then
		-- Process the server response: arg1 is item id; arg2 is success / fail
		Necrosis.SetItem(arg1, arg2)
		if not Local.InitStarted then
			if Necrosis.WarlockItemsDone() then
				Local.InitStarted = true
				ev_out(event, Necrosis.WarlockItemsDone(), true, true, false)
				StartInit(fm)
			elseif Local.ItemInfoAttempts >= 7 then
				Local.InitStarted = true
				StartInit(fm)
			end
		end
	end

	-- Is the game well loaded? || Le jeu est-il bien chargé ?
	-- Allow a full initialize before other events start being processed
	if not Local.InWorld then
		return
	end

	if (event == "SPELLS_CHANGED") then
		if not spellsChangedPending then
			spellsChangedPending = true
			C_Timer.After(1, RunSpellsChanged)
		end
	end

	-- Rebuild menus when specialization changes
	if (event == "ACTIVE_TALENT_GROUP_CHANGED") then
		if not InCombatLockdown() then
			SetupSpells("ACTIVE_TALENT_GROUP_CHANGED")
		end
	end

	-- If the contents of the bags have changed, we check that Soul Fragments are always in the right bag || Si le contenu des sacs a changé, on vérifie que les Fragments d'âme sont toujours dans le bon sac
	if (event == "BAG_UPDATE_DELAYED") then
		Necrosis:BagExplore()
	elseif (event == "BAG_UPDATE") then
		Necrosis:BagExplore(arg1)
		if (NecrosisConfig.SoulshardSort) then
			--Necrosis:SoulshardSwitch("CHECK")
		end
	-- If the player wins or loses mana || Si le joueur gagne ou perd de la mana
	elseif (event == "UNIT_MANA") and arg1 == "player" then
		Necrosis:UpdateMana()
	-- If the player wins or loses his life || Si le joueur gagneou perd de la vie
	elseif (event == "UNIT_HEALTH") and arg1 == "player" then
		Necrosis:UpdateHealth()
	-- Monitor unit death (curses, corruptions, etc.) || Surveiller la mort des unités
	elseif (event == "UNIT_DIED") then
		-- UNIT_DIED passes the GUID directly as arg1, not a unit token
		local guid = arg1

		-- Remove timers for this dead unit
		if guid then
			Local.TimerManagement = Necrosis:RetraitTimerParGuid(guid, Local.TimerManagement, "UNIT_DIED")
		end
	-- If the player dies || Si le joueur meurt
	elseif (event == "PLAYER_DEAD") then
		-- It may hide the Twilight or Backlit buttons. || On cache éventuellement les boutons de Crépuscule ou Contrecoup.
		Local.Dead = true
		local fs = _G[Necrosis.Warlock_Buttons.trance.f]
		local fb = _G[Necrosis.Warlock_Buttons.backlash.f]
		-- PLAYER_DEAD was never registered before: these buttons or textures may not exist yet (issue #46)
		if fs then fs:Hide() end
		if fb then fb:Hide() end
		-- We gray all the spell buttons || On grise tous les boutons de sort
		local f = _G[Necrosis.Warlock_Buttons.mounts.f]
		local tex = f and f:GetNormalTexture()
		if tex then
			tex:SetDesaturated(1)
		end
		SatList(Necrosis.Warlock_Lists.buffs, 1)
		SatList(Necrosis.Warlock_Lists.pets, 1)
		SatList(Necrosis.Warlock_Lists.curses, 1)
	-- If the player resurrects || Si le joueur ressucite
	elseif 	(event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST") then
		-- We are sobering all the spell buttons || On dégrise tous les boutons de sort
		local f = _G[Necrosis.Warlock_Buttons.mounts.f]
		local tex = f and f:GetNormalTexture()
		if tex then
			tex:SetDesaturated(nil)
		end
		SatList(Necrosis.Warlock_Lists.buffs, nil)
		SatList(Necrosis.Warlock_Lists.pets, nil)
		SatList(Necrosis.Warlock_Lists.curses, nil)
		-- We reset the gray button list || On réinitialise la liste des boutons grisés
		Local.Desatured = {}
		Local.Dead = false
	-- Successful spell casting management || Gestion de l'incantation des sorts réussie
	elseif (event == "UNIT_SPELLCAST_SUCCEEDED") then

		-- UNIT_SPELLCAST_SUCCEEDED: "unitTarget", "castGUID", spellID || https://wow.gamepedia.com/UNIT_SPELLCAST_SUCCEEDED
		-- This can get chatty as other 'casts' are sent such as enchanting / skinning / ...

		if Necrosis.Debug.timers then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("UNIT_SPELLCAST_SUCCEEDED: spellID="..tostring(arg3).." spellName="..tostring(GetSpellInfo(arg3)).." registered="..tostring(Local.SpellCasted[arg2] ~= nil))
		end

		if arg1 == "player" then
			-- Continue normal processing

		local target, cast_guid, spell_id = arg1, arg2, arg3

		msg = " sid'"..tostring(spell_id or "nyl").."'"
			.." t'"..tostring(target or "nyl").."'"
			.." cg'"..tostring(cast_guid or "nyl").."'"
		ev_out(event, msg, false, true, true)

		if Local.SpellCasted[cast_guid] then -- processing this one
			local sc = Local.SpellCasted[cast_guid]

			if (target == nil or target == "")
			then -- some spells only have the target on success
				Local.SpellCasted[cast_guid].TargetName = UnitName("player")
				Local.SpellCasted[cast_guid].TargetGUID = UnitGUID("target")
				Local.SpellCasted[cast_guid].TargetLevel = UnitLevel("target")
			end
			msg = " a1'"..tostring(arg1).."'"
				.." a2'"..tostring(arg2).."'"
				.." a3'"..tostring(arg3).."'"
				.." '"..tostring(GetSpellInfo(arg3)).."'"
			ev_out(event, msg, false, false, true)
			msg = " "..tostring(SameValue(sc.Guid, cast_guid) and "ok" or "!?")..""
				.." g'"..tostring(sc.Guid or "nyl").."'"
				.." i'"..tostring(sc.Id or "nyl").."'"
				.." n'"..tostring(sc.Name or "nyl").."'"
				.." u'"..tostring(sc.Unit or "nyl").."'"
			ev_out(event, msg, false, false, true)
			msg = " tn'"..tostring(sc.TargetName or "nyl").."'"
				.." tl'"..tostring(sc.TargetLevel or "nyl").."'"
				.." g'"..tostring(sc.Guid or "nyl").."'"
				.." tg'"..tostring(sc.TargetGUID or "nyl").."'"
			ev_out(event, msg, false, false, true)
			sc = nil

			SpellManagement(Local.SpellCasted[cast_guid])
			CheckCorruptionRefresh(target, cast_guid, spell_id)
			Local.SpellCasted[cast_guid] = nil -- processed so clear
		end
		target, cast_guid, spell_id = nil, nil, nil
		end -- Close if arg1 == "player"

	-- When the warlock begins to cast a spell, we get the spell name and id
	elseif (event == "UNIT_SPELLCAST_SENT") then
		-- UNIT_SPELLCAST_SENT: "unit", "target", "castGUID", spellID || https://wow.gamepedia.com/UNIT_SPELLCAST_SENT
		-- Example:   player Starving Dire Wolf Cast-3-4379-0-140-6223-0005C729D2 6223
		-- Expect a SUCCESS or FAILED or INTERRUPTED after this
		-- Rely on castGUID to be unique. This allows the exact timer, if any, to added or removed as needed

		if Necrosis.Debug.timers then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("UNIT_SPELLCAST_SENT: spellID="..tostring(arg4).." spellName="..tostring(GetSpellInfo(arg4)))
		end

		local unit, target, cast_guid, spell_id = arg1, arg2, arg3, arg4
		-- Secret values can't be compared or used as table keys by tainted code.
		-- Without a usable cast GUID the cast can't be tracked: skip it.
		if issecretvalue and (issecretvalue(cast_guid) or issecretvalue(spell_id) or issecretvalue(unit)) then
			return
		end
		-- A secret target name is treated as "no target specified" (falls back to UnitName).
		if issecretvalue and issecretvalue(target) then
			target = nil
		end

		msg = " sid'"..tostring(spell_id or "nyl").."'"
			.." sg'"..tostring(cast_guid or "nyl").."'"
			.." u'"..tostring(unit or "nyl").."'"
			.." t'"..tostring(target or "nyl").."'"
		ev_out(event, msg, false, true, true)





		Local.SpellCasted[cast_guid] = {} -- clear any previous entry
		if spell_id and Necrosis.GetSpellById(spell_id) then -- it is a spell to process
			local spell = Necrosis.GetSpellById(spell_id)

			if (target == nil or target == "")
			and (spell.SelfOnly or spell.DefaultSelf)
			then
				-- Not all UNIT_SPELLCAST_SENT events specify the target (player for Demon Armor)...
				Local.SpellCasted[cast_guid].TargetName = UnitName("player")
				Local.SpellCasted[cast_guid].TargetGUID = UnitGUID("player")
				Local.SpellCasted[cast_guid].TargetLevel = UnitLevel("player")
			elseif target == nil or target == "" then

				Local.SpellCasted[cast_guid].TargetName = UnitName("target")
				Local.SpellCasted[cast_guid].TargetGUID = UnitGUID("target")
				Local.SpellCasted[cast_guid].TargetLevel = UnitLevel("target")
			else
				Local.SpellCasted[cast_guid].TargetName = target
				Local.SpellCasted[cast_guid].TargetGUID = UnitGUID("target")
				Local.SpellCasted[cast_guid].TargetLevel = UnitLevel("target")
			end
			Local.SpellCasted[cast_guid].Name = spell.Name
			Local.SpellCasted[cast_guid].Id = spell_id
			Local.SpellCasted[cast_guid].Guid = cast_guid
			Local.SpellCasted[cast_guid].Unit = unit
			
			local sc = Local.SpellCasted[cast_guid]
			msg = " '"..tostring(cast_guid or "nyl").."'"
				.." '"..tostring(sc.Name or "nyl").."'"
				.." '"..tostring(sc.TargetName or "nyl").."'"
			ev_out(event, msg, false, false, true)
			sc = nil
		
			Local.SpeechManagement = Necrosis:Speech_It(Local.SpellCasted[cast_guid], Local.SpeechManagement, metatable)
		end
		
		unit, target, cast_guid, spell_id = nil, nil, nil, nil
		-- Wait for a succeed or miss event. 
		-- If the spell is resisted it will likely come AFTER a success event so the timer needs to be removed.

	-- When the warlock stops his incantation, we release the name of it || Quand le démoniste stoppe son incantation, on relache le nom de celui-ci
	elseif (event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_INTERRUPTED") and arg1 == "player" then
		-- UNIT_SPELLCAST_FAILED: "unitTarget", "castGUID", spellID || https://wow.gamepedia.com/UNIT_SPELLCAST_FAILED
		-- UNIT_SPELLCAST_INTERRUPTED: "unitTarget", "castGUID", spellID || https://wow.gamepedia.com/UNIT_SPELLCAST_INTERRUPTED
		msg = " a1'"..tostring(arg1).."'"
				.." a2'"..tostring(arg2).."'"
				.." a3'"..tostring(arg3).."'"
				.." '"..tostring(GetSpellInfo(arg3)).."'"
		ev_out(event, msg, false, true, true)

		if Local.SpellCasted[arg2] then -- safety to ensure the spell was sent and we are 'tracking' it
			-- Send to delete any timer that exist...
			Local.TimerManagement = Necrosis:RetraitTimerParCast(arg2, Local.TimerManagement, "UNIT_SPELLCAST_FAILED")
		end
		Local.SpellCasted[arg2] = nil
	-- Flag if a Trade window is open, so you can automatically trade the healing stones || Flag si une fenetre de Trade est ouverte, afin de pouvoir trader automatiquement les pierres de soin
	elseif event == "TRADE_REQUEST" or event == "TRADE_SHOW" then
		Local.Trade.Request = true
	elseif event == "TRADE_REQUEST_CANCEL" or event == "TRADE_CLOSED" then
		Local.Trade.Request = false
	elseif event=="TRADE_ACCEPT_UPDATE" then
		if Local.Trade.Request and Local.Trade.Complete then
			AcceptTrade()
			Local.Trade.Request = false
			Local.Trade.Complete = false
		end
	-- AntiFear button hide on target change || AntiFear button hide on target change
	elseif event == "PLAYER_TARGET_CHANGED" then
		--print (event,UnitAffectingCombat("player") )
		--print(NecrosisConfig.AntiFearAlert , Local.Warning.Antifear.Immune)
		if NecrosisConfig.AntiFearAlert and Local.Warning.Antifear.Immune then
			Local.Warning.Antifear.Immune = false
		end
		Necrosis.ApplyAlertMouse()
		if NecrosisConfig.CreatureAlert	and UnitCanAttack("player", "target") and not UnitIsDead("target") then
		
		-- IsUsableSpell was removed in WoW 12.0.1, use alternative check
		local spellName = Necrosis.GetSpellName("enslave")
		local usable = spellName and true or false
		local nomana = false
		-- Only offer a button for a spell the warlock actually knows (Banish 28, Enslave 30) || Pas de bouton pour un sort inconnu
		local knowsEnslave = Necrosis.IsSpellKnown("enslave")
		local knowsBanish = Necrosis.IsSpellKnown("banish")
		--print(usable,nomana,Necrosis.Unit.Demon,Necrosis.Unit.Elemental)
		local targetType = UnitCreatureType("target")
		if IsSecret(targetType) then
			-- Unreadable (instances): deduce the type from which spells accept the target || Illisible (instance) : on deduit le type des sorts qui acceptent la cible
			targetType = Necrosis.GuessTargetType("target", knowsEnslave, knowsBanish)
		end
		
			if Necrosis.IsTargetType(targetType, "Demon")  then 	-- Button Alerte Demon	
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, knowsEnslave)		
			--NecrosisCreatureAlertButton_demon:EnableMouse(true)
			
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, knowsBanish) 
			--NecrosisCreatureAlertButton_elemental:EnableMouse(true)
			NecrosisCreatureAlertButton_elemental:SetMovable(true)
			
			elseif Necrosis.IsTargetType(targetType, "Elemental") then-- Button Alerte Elemental
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, knowsBanish)
			--NecrosisCreatureAlertButton_elemental:EnableMouse(true)
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false)
			--NecrosisCreatureAlertButton_demon:EnableMouse(true)
			NecrosisCreatureAlertButton_elemental:SetMovable(true)
	
			else
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false)
			--NecrosisCreatureAlertButton_demon:EnableMouse(true)
			
			Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, false) 
			--NecrosisCreatureAlertButton_elemental:EnableMouse(true)
	
			end
		else
		Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false) 
		Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, false) 	

		NecrosisCreatureAlertButton_demon:SetMovable(true)		
		NecrosisCreatureAlertButton_elemental:SetMovable(true)			
		--print(UnitCreatureType("target"))

			
	  end
	-- If the Warlock learns a new spell / spell, we get the new spells list || Si le Démoniste apprend un nouveau sort / rang de sort, on récupère la nouvelle liste des sorts
	-- If the Warlock learns a new buff or summon spell, the buttons are recreated || Si le Démoniste apprend un nouveau sort de buff ou d'invocation, on recrée les boutons
	elseif (event == "LEARNED_SPELL_IN_TAB") then
		SetupSpells("LEARNED_SPELL_IN_TAB")

	-- At the end of the fight, we stop reporting Twilight || A la fin du combat, on arrête de signaler le Crépuscule
	-- We remove the spell timers and the names of mobs || On enlève les timers de sorts ainsi que les noms des mobs
	elseif (event == "PLAYER_REGEN_ENABLED") then
		Local.PlayerInCombat = false
		Local.TimerManagement = Necrosis:RetraitTimerCombat(Local.TimerManagement, "PLAYER_REGEN_ENABLED")
		-- The alert buttons' mouse follows their alpha (issue #46): re-apply it now that combat lockdown is over
		-- instead of forcing the mouse on || Le mouse des boutons d'alerte suit leur alpha : on le réapplique hors combat
		Necrosis.ApplyAlertMouse()
		if Local.ButtonSetupPending then
			Local.ButtonSetupPending = false
			Necrosis:ButtonSetup()
		end
		if Necrosis.SphereScalePending then
			Necrosis.SphereScalePending = false
			local sphere = _G[Necrosis.Warlock_Buttons.main.f]
			if sphere and NecrosisConfig.NecrosisButtonScale then
				sphere:SetScale(NecrosisConfig.NecrosisButtonScale / 100)
			end
		end
		if Local.OfxyPending then
			local pending = Local.OfxyPending
			Local.OfxyPending = nil
			for menu in pairs(pending) do Necrosis:SetOfxy(menu) end
		end

		--Necrosis:Msg("regen enabled", "USER")
		-- We are redefining the attributes of spell buttons in a situational way || On redéfinit les attributs des boutons de sorts de manière situationnelle
		-- PLAYER_REGEN_* were never registered before: protect this legacy secure-attribute code (issue #46)
		if not InCombatLockdown() then
			pcall(Necrosis.NoCombatAttribute, Necrosis, Local.Stone.Soul.Mode, Local.Stone.Fire.Mode, Local.Stone.Spell.Mode, Local.Menu.Pet, Local.Menu.Buff, Local.Menu.Curse)
		end
		UpdateIcons()

	-- When the warlock changes demon || Quand le démoniste change de démon
	elseif (event == "UNIT_PET" and arg1 == "player") then
		Necrosis:ChangeDemon()

	-- Player aura changes (procs, mounts): coalesce the burst into one scan || Changements d'auras du joueur
	elseif event == "UNIT_AURA" and arg1 == "player" then
		if not auraScanPending then
			auraScanPending = true
			C_Timer.After(0.1, ScanPlayerAuras)
		end

	-- ============= UNIT_HEALTH (for unit death detection)
	-- Check if unit died and cleanup timers
	elseif event == "UNIT_HEALTH" then
		local unit = arg1  -- arg1 is the unit that changed health

		local isDead = unit and UnitIsDeadOrGhost(unit)
		if not IsSecret(isDead) and isDead then
			local guid = UnitGUID(unit)

			-- Remove timers for this dead unit
			if not IsSecret(guid) and guid then
				Local.TimerManagement = Necrosis:RetraitTimerParGuid(guid, Local.TimerManagement, "UNIT_HEALTH_DIED")
			end
		end

	-- ============= COMBAT_LOG_EVENT_UNFILTERED
	-- Reading the combat log || Lecture du journal de combat
	elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
		-- The parameters differ depending on the event... || https://wow.gamepedia.com/COMBAT_LOG_EVENT
		local a1, a2, a3, a4, a5,
			a6, a7, a8, a9, a10,
			a11, a12, a13, a14, a15
			= CombatLogGetCurrentEventInfo()
		-- Secret combat log values can't be compared by tainted code: ignore such an event
		if IsSecret(a2) or IsSecret(a4) or IsSecret(a5) or IsSecret(a8) or IsSecret(a9)
		or IsSecret(a12) or IsSecret(a13) or IsSecret(a15) then
			return
		end
		local timestamp = a1
		local subevent = a2

		local sourceGUID = a4
		local sourceName = a5
		local sourceFlags = a6
		local sourceRaidFlags = a7 
		local destGUID = a8 
		local destName = a9 
		local destFlags = a10 
		local destRaidFlags = a11 
		local spellId = a12 
		local Effect = a13 
		local spellSchool = a14

		-- Cache UnitName to avoid repeated lookups
		local playerName = UnitName("player")
		if Necrosis.Debug and Necrosis.Debug.events then
			ev={CombatLogGetCurrentEventInfo()}
		end

		-- this will output a lot of spells not processed but it can be informative
		if (playerName == sourceName)
		or (playerName == destName) 
		then
			msg = " e'"..tostring(Effect or "nyl").."'"
					.." se'"..tostring(subevent or "nyl").."'"
					.." s'"..tostring(sourceName or "nyl").."'"
					.." d'"..tostring(destName or "nyl").."'"
					.." sid'"..tostring(spellId or "nyl").."'"
					.." sp'"..tostring(spellSchool or "nyl").."'"
					.." a15'"..tostring(a15 or "nyl").."'"
					.." #'"..tostring(#ev or "nyl").."'"
			ev_out(event, msg, false, true, false)
		end

		-- Detection of Shadow Trance and Contrecoup || Détection de la transe de l'ombre et de  Contrecoup
		if subevent == "SPELL_AURA_APPLIED" then
			-- This is received for every aura with in range so output only what we process
			if SameValue(destGUID, UnitGUID("player")) then
				msg = " e'"..tostring(Effect or "nyl").."'"
						.." se'"..tostring(subevent or "nyl").."'"
						.." s'"..tostring(sourceName or "nyl").."'"
						.." d'"..tostring(destName or "nyl").."'"
						.." sid'"..tostring(spellId or "nyl").."'"
						.." sp'"..tostring(spellSchool or "nyl").."'"
						.." a15'"..tostring(a15 or "nyl").."'"
						.." #'"..tostring(#ev or "nyl").."'"
				ev_out(event, msg, false, false, true)

				SelfEffect("BUFF", Effect)
				SetupBuffTimers()
			end
			
		elseif subevent == "SPELL_AURA_REFRESH" then
			if SameValue(destGUID, UnitGUID("player")) then
				msg = " e'"..tostring(Effect or "nyl").."'"
						.." se'"..tostring(subevent or "nyl").."'"
						.." s'"..tostring(sourceName or "nyl").."'"
						.." d'"..tostring(destName or "nyl").."'"
						.." sid'"..tostring(spellId or "nyl").."'"
						.." sp'"..tostring(spellSchool or "nyl").."'"
						.." a15'"..tostring(a15 or "nyl").."'"
						.." #'"..tostring(#ev or "nyl").."'"
				ev_out(event, msg, false, false, true)

				SelfEffect("BUFF", Effect)
				SetupBuffTimers()
			end
			
		-- Detection of the end of Shadow Trance and Contrecoup || Détection de la fin de la transe de l'ombre et de Contrecoup
		elseif subevent == "SPELL_AURA_REMOVED" then
			-- This is received for every aura with in range so output only what we process
			if SameValue(destGUID, UnitGUID("player")) then
				msg = " e'"..tostring(Effect or "nyl").."'"
						.." se'"..tostring(subevent or "nyl").."'"
						.." s'"..tostring(sourceName or "nyl").."'"
						.." d'"..tostring(destName or "nyl").."'"
						.." sid'"..tostring(spellId or "nyl").."'"
						.." sp'"..tostring(spellSchool or "nyl").."'"
						.." a15'"..tostring(a15 or "nyl").."'"
						.." #'"..tostring(#ev or "nyl").."'"
				ev_out(event, msg, false, false, true)

				SelfEffect("DEBUFF", Effect)
				SetupBuffTimers()
			end
			if SameValue(destGUID, UnitGUID("focus"))
			and Local.TimerManagement.Banish 
			and Effect == Necrosis.GetSpellName("banish") 
			then
				msg = " e'"..tostring(Effect or "nyl").."'"
						.." se'"..tostring(subevent or "nyl").."'"
						.." s'"..tostring(sourceName or "nyl").."'"
						.." d'"..tostring(destName or "nyl").."'"
						.." sid'"..tostring(spellId or "nyl").."'"
						.." sp'"..tostring(spellSchool or "nyl").."'"
						.." a15'"..tostring(a15 or "nyl").."'"
						.." #'"..tostring(#ev or "nyl").."'"
				ev_out(event, msg, false, false, true)
				Necrosis:Msg("BAN ! BAN ! BAN !", "USER")
				Local.TimerManagement = Necrosis:RetraitTimerParNom(Necrosis.GetSpellName("banish"), Local.TimerManagement, "SPELL_AURA_REMOVED banish") -- 9
				Local.TimerManagement.Banish = false
			end
			
			-- Remove any timer with same name on the target
			-- Note: The remove timer is called way more than is needed but this will handle removing timers for mobs that are not current target or focus
			if (UnitName("player") == sourceName) then
				Local.TimerManagement = Necrosis:RemoveTimerByNameAndGuid(Effect, destGUID, Local.TimerManagement, "SPELL_AURA_REMOVED")
			end
		-- Deban Detection || Détection du Déban
		-- Resist / immune detection || Détection des résists / immunes
		elseif subevent == "SPELL_MISSED" and SameValue(sourceGUID, UnitGUID("player")) then
			-- The 1st 8 arguments are always timestamp, event, sourceGUID, sourceName, sourceFlags, destGUID, destName, destFlags
			-- "SPELL_MISSED" spellId, spellName, spellSchool, missType
			-- Will cleanup timers even if not target or focus
			if NecrosisConfig.AntiFearAlert then
				if Effect == Necrosis.GetSpellName("fear") and a15 == "IMMUNE"
				then
					Local.Warning.Antifear.Immune = true
					Local.TimerManagement = Necrosis:RemoveTimerByNameAndGuid(Effect, destGUID, Local.TimerManagement, "anti fear - fear cast")
				end
				if Effect == Necrosis.GetSpellName("death_coil") and a15 == "IMMUNE"
				then
					Local.Warning.Antifear.Immune = true
					Local.TimerManagement = Necrosis:RemoveTimerByNameAndGuid(Effect, destGUID, Local.TimerManagement, "anti fear - death_coil")
				end
			end

			msg = " a1'"..tostring(a1 or "nyl").."'"
					.." a2'"..tostring(a2 or "nyl").."'"
					.." a3'"..tostring(a3 or "nyl").."'"
					.." a4'"..tostring(a4 or "nyl").."'"
					.." a5'"..tostring(a5 or "nyl").."'"
					.." a6'"..tostring(a6 or "nyl").."'"
					.." a7'"..tostring(a7 or "nyl").."'"
					.." a8'"..tostring(a8 or "nyl").."'"
					.." a9'"..tostring(a9 or "nyl").."'"
					.." a10'"..tostring(a10 or "nyl").."'"
					.." a11'"..tostring(a11 or "nyl").."'"
					.." a12'"..tostring(a12 or "nyl").."'"
					.." a13'"..tostring(a13 or "nyl").."'"
					.." a14'"..tostring(a14 or "nyl").."'"
					.." a15'"..tostring(a15 or "nyl").."'"
					.." #'"..tostring(#ev or "nyl").."'"
			ev_out(event, msg, false, false, true)

			if (UnitName("player") == sourceName) then
				Local.TimerManagement = Necrosis:RemoveTimerByNameAndGuid(Effect, destGUID, Local.TimerManagement, "spell missed")
			end
		-- Detection application of a spell / fire stone on a weapon || Détection application d'une pierre de sort/feu sur une arme
		elseif subevent == "ENCHANT_APPLIED"
			and SameValue(destGUID, UnitGUID("player"))
			and (arg9 == NecrosisConfig.ItemSwitchCombat[1] or NecrosisConfig.ItemSwitchCombat[2])
			then
				Local.SomethingOnHand = arg9
				UpdateIcons()
		-- End of enchantment detection || Détection fin d'enchant
		elseif subevent == "ENCHANT_REMOVE"
			and SameValue(destGUID, UnitGUID("player"))
			and (arg9 == NecrosisConfig.ItemSwitchCombat[1] or NecrosisConfig.ItemSwitchCombat[2])
			then
				Local.SomethingOnHand = "Rien"
				UpdateIcons()
		end

	-- If we change weapons, we look at whether a spell / fire enchantment is on the new || Si on change d'arme, on regarde si un enchantement de sort / feu est sur la nouvelle
	elseif event == "SKILL_LINES_CHANGED" then
		local hasMainHandEnchant = GetWeaponEnchantInfo()
		if hasMainHandEnchant then
			Local.SomethingOnHand = "Truc"
		else
			Local.SomethingOnHand = "Rien"
		end
		UpdateIcons()

	-- If we come back into combat || Si on rentre en combat
	elseif event == "PLAYER_REGEN_DISABLED" then
		Local.PlayerInCombat = true
		-- Close the options menu || On ferme le menu des options
		if _G["NecrosisGeneralFrame"] and NecrosisGeneralFrame:IsVisible() then
			NecrosisGeneralFrame:Hide()
		end
		-- Spell button attributes are negated situational || On annule les attributs des boutons de sorts de manière situationnelle
		-- Secure attributes cannot change once the combat lockdown is on: only try while it is not (issue #46)
		if not InCombatLockdown() then
			pcall(Necrosis.InCombatAttribute, Necrosis, Local.Menu.Pet, Local.Menu.Buff, Local.Menu.Curse)
		end
	end 
	return
end

------------------------------------------------------------------------------------------------------
-- INTERFACE FUNCTIONS - XML ​​LINKS || FONCTIONS DE L'INTERFACE -- LIENS XML
------------------------------------------------------------------------------------------------------

-- Function to move Necrosis elements on the screen ||Fonction permettant le déplacement d'éléments de Necrosis sur l'écran
function Necrosis:OnDragStart(button)
	if not InCombatLockdown() then
		button:StartMoving()
	end
end

-- Function stopping the movement of Necrosis elements on the screen ||Fonction arrêtant le déplacement d'éléments de Necrosis sur l'écran
function Necrosis:OnDragStop(button)
	-- We stop the movement effectively ||On arrête le déplacement de manière effective
	if not InCombatLockdown() then
		button:StopMovingOrSizing()
	end
	-- We save the location of the button ||On sauvegarde l'emplacement du bouton
	local NomBouton = button:GetName()
	local AncreBouton, BoutonParent, AncreParent, BoutonX, BoutonY = button:GetPoint()
	if not BoutonParent then
		BoutonParent = "UIParent"
	else
		BoutonParent = BoutonParent:GetName()
	end
	-- Initialize FramePosition table if it doesn't exist
	if not NecrosisConfig.FramePosition then
		NecrosisConfig.FramePosition = {}
	end
	-- Save position with scale (scale is 6th element in array, 1.35 if NUI is enabled and active, 1 otherwise)
	local scale = button:GetScale()
	NecrosisConfig.FramePosition[NomBouton] = {AncreBouton, BoutonParent, AncreParent, BoutonX, BoutonY, scale}
end

-- For some users, GetSpellCooldown returns nil so ensure there are no 'nil errors', may cause odd quirks elsewhere...
local function Cooldown(usage)
	local start
	local dur
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("Cooldown"
.." i'"..tostring(usage or "nyl").."'"
)
--]]
	if Necrosis.IsSpellKnown(usage) then
		start, dur = GetSpellCooldown(Necrosis.Warlock_Spell_Use[usage], BOOKTYPE_SPELL) -- grab the spell id
		if not start then start = 1 end
		if not dur then dur = 1 end
	else
		start = 1
		dur = 1
	end
	
	return start, dur
end
-- helpers to reduce maintenance
local function ManaLocalize(mana)
	if GetLocale() == "ruRU" then
		GameTooltip:AddLine(L["MANA"]..": "..mana)
	else
		GameTooltip:AddLine(mana.." "..L["MANA"])
	end
end
local function AddCastAndCost(usage)
	GameTooltip:AddLine(Necrosis.GetSpellCastName(usage))

	-- Get spell ID for the usage
	local spellID = Necrosis.Warlock_Spell_Use[usage]

	if spellID then
		local manaCost = 0

		-- Get mana cost dynamically using C_Spell API
		local costs = C_Spell.GetSpellPowerCost(spellID)

		if costs and #costs > 0 then
			for _, cost in ipairs(costs) do
				-- Check by name first (more reliable)
				if cost.name == "MANA" and cost.cost > 0 then
					manaCost = cost.cost
					break
				-- Fallback: check by type
				elseif (cost.type == Enum.PowerType.Mana or cost.type == 1) and cost.cost > 0 then
					manaCost = cost.cost
					break
				end
			end
		end

		-- Display the mana cost if found
		if manaCost and manaCost > 0 then
			ManaLocalize(manaCost)
		end
	end
end
local function AddShard()
	if Local.Soulshard.Count == 0 then
		GameTooltip:AddLine("|c00FF4444"..Necrosis.TooltipData.Main.Soulshard..Local.Soulshard.Count.."|r")
	else
		GameTooltip:AddLine(Necrosis.TooltipData.Main.Soulshard..Local.Soulshard.Count)
	end
end

local function AddDominion(start, duration)
	if not (start > 0 and duration > 0) then
		GameTooltip:AddLine(Necrosis.TooltipData.DominationCooldown)
		GameTooltip:AddLine(Necrosis.TooltipData.DominationCooldown2)
	end
end
local function AddMenuTip(Type)
	if Local.PlayerInCombat and NecrosisConfig.AutomaticMenu then
		GameTooltip:AddLine(Necrosis.TooltipData[Type].Text2)
	else
		GameTooltip:AddLine(Necrosis.TooltipData[Type].Text)
	end
end
local function AddDestroyCount()
	-- Shards held / limit, plus the usage hints of the Destroy Shards button (issue #46)
	local limit = NecrosisConfig.DestroyCount or 32
	GameTooltip:AddLine("|c00FF4444"..Necrosis.TooltipData.Main.Soulshard..Local.Soulshard.Count.."|r".."/".."|c00FF4444"..limit.."|r")
	if L then
		if L["SHARD_MOUSEWHEEL_HELP"] then GameTooltip:AddLine("|c00FFFFFF"..L["SHARD_MOUSEWHEEL_HELP"]) end
		if L["SHARD_LEFTCLICK_HELP"] then GameTooltip:AddLine("|c00FFFFFF"..L["SHARD_LEFTCLICK_HELP"]) end
	end
end
local function AddInfernalReagent()
	if Local.Reagent.Infernal == 0 then
		GameTooltip:AddLine("|c00FF4444"..Necrosis.TooltipData.Main.InfernalStone..Local.Reagent.Infernal.."|r")
	else
		GameTooltip:AddLine(Necrosis.TooltipData.Main.InfernalStone..Local.Reagent.Infernal)
	end
end
local function AddDemoniacReagent()
	if Local.Reagent.Demoniac == 0 then
		GameTooltip:AddLine("|c00FF4444"..Necrosis.TooltipData.Main.DemoniacStone..Local.Reagent.Demoniac.."|r")
	else
		GameTooltip:AddLine(Necrosis.TooltipData.Main.DemoniacStone..Local.Reagent.Demoniac)
	end
end

-- Function managing the help bubbles ||Fonction gérant les bulles d'aide
function Necrosis:BuildButtonTooltip(button)
	-- If the display of help bubbles is disabled, Bye bye! ||Si l'affichage des bulles d'aide est désactivé, Bye bye !
	if not NecrosisConfig.NecrosisToolTip then
		return
	end


	
	if button == "ElementalToolTip" then button = NecrosisBuffMenu09 end -- lorsque button provient du bouton spécial elem/demon
	if button == "EnslaveToolTip" then button = NecrosisPetMenu08 end
	
	local f = button:GetName()	
		
	local Type = ""
	local b = nil
	-- look up the button info
	for i, v in pairs (Necrosis.Warlock_Buttons) do
		
	
		if v.f == f then
			Type = Necrosis.Warlock_Buttons[i].tip
			b = v
			break
		else
		end
	end
	
	if b == nil or b.tip == nil then
		return -- a button we are not interested in was given
	end

	-- Check if TooltipData exists for this Type
	if not Necrosis.TooltipData[Type] then
		return -- no tooltip data for this button type
	end

	Type = b.tip

	if Necrosis.Debug.tool_tips then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("BuildButtonTooltip"
		.." b'"..tostring(f).."'"
		.." T'"..tostring(Type).."'"
		.." l'"..tostring(Necrosis.TooltipData[Type].Label).."'"
		)
	end
	
	anchor = b.anchor or "ANCHOR_RIGHT" -- put to right in case not specified...

	-- If the tooltip is associated with a menu button, we change the anchoring of the tooltip according to its meaning ||Si la bulle d'aide est associée à un bouton de menu, on change l'ancrage de la tooltip suivant son sens
	if b.menu then
	
		if (b.menu == "Pet" and NecrosisConfig.PetMenuPos.direction < 0)
			or
				(b.menu == "Buff" and NecrosisConfig.BuffMenuPos.direction < 0)
			or
				(b.menu == "Curse" and NecrosisConfig.CurseMenuPos.direction < 0)
			or
				(b.menu == "Timer" and NecrosisConfig.SpellTimerJust == "RIGHT")
			then
				anchor = "ANCHOR_LEFT"
		end
	else
		-- use the anchor already grabbed
	end

	local start,  duration  = Necrosis.Utils.GetSpellCooldown("domination", "spell")
	local start2, duration2  = Necrosis.Utils.GetSpellCooldown("dark_pact", "spell")

	-- Creating help bubbles .... ||Création des bulles d'aides....
	GameTooltip:SetOwner(button, anchor)
	GameTooltip:SetText(Necrosis.TooltipData[Type].Label)
	-- ..... for the main button ||..... pour le bouton principal
	if (Type == "Main") then
		GameTooltip:AddLine(Necrosis.TooltipData.Main.Soulshard..Local.Soulshard.Count)
		GameTooltip:AddLine("|CFF808080"..L["SPHERE_SPELL_RIGHTCLICK"])
		GameTooltip:AddLine("|CFF808080"..L["SPHERE_SPELL_RIGHTCLICK_L2"])	
		GameTooltip:AddLine(Necrosis.TooltipData.Main.InfernalStone..Local.Reagent.Infernal)
		GameTooltip:AddLine(Necrosis.TooltipData.Main.DemoniacStone..Local.Reagent.Demoniac)
		local SoulOnHand = false
		local HealthOnHand = false
		local SpellOnHand = false
		local FireOnHand = false
		if Local.Stone.Soul.OnHand then SoulOnHand = true end
		if Local.Stone.Health.OnHand then HealthOnHand = true end
		if Local.Stone.Spell.OnHand then SpellOnHand = true end
		if Local.Stone.Fire.OnHand then FireOnHand = true end
		GameTooltip:AddLine("\n")
		GameTooltip:AddLine(Necrosis.TooltipData.Main.Soulstone..Necrosis.TooltipData[Type].Stone[SoulOnHand])

		-- Count and display health stones (safely check if lists exist)
		if Necrosis.Warlock_Lists and Necrosis.Warlock_Lists.health_stones then
			local healthCount = 0
			for i, v in pairs(Necrosis.Warlock_Lists.health_stones) do
				healthCount = healthCount + GetItemCount(v.id)
			end
			local healthColor = healthCount > 0 and "|cFFFFFFFF" or "|cFFFF0000"
			GameTooltip:AddLine(Necrosis.TooltipData.Main.Healthstone..healthColor..healthCount.."|r")
		end

		-- Count and display spell stones
		if Necrosis.Warlock_Lists and Necrosis.Warlock_Lists.spell_stones then
			local spellCount = 0
			for i, v in pairs(Necrosis.Warlock_Lists.spell_stones) do
				spellCount = spellCount + GetItemCount(v.id)
			end
			local spellColor = spellCount > 0 and "|cFFFFFFFF" or "|cFFFF0000"
			GameTooltip:AddLine(Necrosis.TooltipData.Main.Spellstone..spellColor..spellCount.."|r")
		end

		-- Count and display fire stones
		if Necrosis.Warlock_Lists and Necrosis.Warlock_Lists.fire_stones then
			local fireCount = 0
			for i, v in pairs(Necrosis.Warlock_Lists.fire_stones) do
				fireCount = fireCount + GetItemCount(v.id)
			end
			local fireColor = fireCount > 0 and "|cFFFFFFFF" or "|cFFFF0000"
			GameTooltip:AddLine(Necrosis.TooltipData.Main.Firestone..fireColor..fireCount.."|r")
		end
		-- View the name of the daemon, or if it is slave, or "None" if no daemon is present ||Affichage du nom du démon, ou s'il est asservi, ou "Aucun" si aucun démon n'est présent
		if (Local.Summon.DemonType) then
			GameTooltip:AddLine(Necrosis.TooltipData.Main.CurrentDemon..Local.Summon.DemonType)
		elseif Local.Summon.DemonEnslaved then
			GameTooltip:AddLine(Necrosis.TooltipData.Main.EnslavedDemon)
		else
			GameTooltip:AddLine(Necrosis.TooltipData.Main.NoCurrentDemon)
		end
	-- ..... for stone buttons ||..... pour les boutons de pierre
	elseif Type:find("stone") then
		-- Soul Stone ||Pierre d'âme
		if (Type == "Soulstone") then
			-- Calculate cooldown FIRST to include it in the title
			local color = "|CFF808080"
			local coolText = ""
			local coolTextShort = ""
			-- Get spell cooldown (spell ID 20707 for Soulstone in MOP)
			local startTime, duration, isEnabled = GetSpellCooldown(20707)
			if startTime == 0 then
				-- not on cool down
			else
				local timeRemaining = ((startTime - GetTime()) + duration)
				coolTextShort = Necrosis.Utils.TimeLeft(timeRemaining)
				coolText = " (CD: "..coolTextShort..")"
			end

			-- Update tooltip title with cooldown if it exists
			local titleWithCooldown = Necrosis.TooltipData[Type].Label..coolText
			GameTooltip:SetText(titleWithCooldown)

			AddCastAndCost("soulstone")
			-- We display the name of the stone and the action that will produce the click on the button ||On affiche le nom de la pierre et l'action que produira le clic sur le bouton
			-- And also the cooldown ||Et aussi le Temps de recharge

			-- L click - use
			local str = Necrosis.TooltipData[Type].Text[2]
			if coolText == "" then
			else
				str = color..str.."|r" -- must wait for cool down
			end
			GameTooltip:AddLine(str)

			-- R click - create
			str = Necrosis.TooltipData[Type].Text[1]
			if Local.Stone.Soul.OnHand then
				str = color..str.."|r" -- already have one
			else
			end
			GameTooltip:AddLine(str)

			GameTooltip:AddLine(Necrosis.TooltipData[Type].Ritual)
		-- Healthstone | Stone of life ||Healthstone | Pierre de vie
		elseif (Type == "Healthstone") then
			-- Idem ||Idem
			if Local.Stone.Health.Mode == 1 then
				AddCastAndCost("healthstone")
			end
			local healthText = Necrosis.TooltipData[Type].Text[Local.Stone.Health.Mode]

			-- Add charges to the main text if healthstone is in hand
			if Local.Stone.Health.OnHand and Local.Stone.Health.Location and Local.Stone.Health.Location[1] and Local.Stone.Health.Location[2] then
				-- Get the item link to extract the itemID
				local itemLink = C_Container.GetContainerItemLink(Local.Stone.Health.Location[1], Local.Stone.Health.Location[2])
				if itemLink then
					local itemID = Necrosis.Utils.ParseItemLink(itemLink)
					if itemID then
						itemID = tonumber(itemID)
						-- Get charges using C_Item.GetItemCount with the special parameters
						local charges = C_Item.GetItemCount(itemID, false, true, false, false) or 1
						if charges and charges > 1 then
							healthText = healthText .. " |cFFFFFF99("..charges.." charges)|r"
						end
					end
				end
			end

			GameTooltip:AddLine(healthText)
			if Local.Stone.Health.Mode == 2 then
				GameTooltip:AddLine(Necrosis.TooltipData[Type].Text2)
			end
			
			-- cool down or not
			if Necrosis.Debug.tool_tips then
				_G["DEFAULT_CHAT_FRAME"]:AddMessage("BuildButtonTooltip Healthstone"
				.." Location[1]="..tostring((Local.Stone.Health.Location and Local.Stone.Health.Location[1]) or "nil")
				.." Location[2]="..tostring((Local.Stone.Health.Location and Local.Stone.Health.Location[2]) or "nil")
				)
			end
			if Local.Stone.Health.Location and Local.Stone.Health.Location[1] and Local.Stone.Health.Location[2] then
				local startTime, duration, isEnabled = ItemCooldown(Local.Stone.Health.Location[1], Local.Stone.Health.Location[2])
				if Necrosis.Debug.tool_tips then
					_G["DEFAULT_CHAT_FRAME"]:AddMessage("Healthstone CD: startTime="..tostring(startTime).." duration="..tostring(duration).." isEnabled="..tostring(isEnabled))
				end
				if IsSecret(startTime) or IsSecret(duration) then
					-- secret cooldown: cannot be compared or computed
				elseif startTime == 0 then
					-- not on cool down
				else
					local cool = ""
					local color = ""
					local str = Necrosis.Translation.Misc.Cooldown
					color = "|CFF808080"
					cool = " - "..Necrosis.Utils.TimeLeft(((startTime - GetTime()) + duration))
					GameTooltip:AddLine(color..str..cool.."|r")
				end
			end
--[[
			if itemName:find(Necrosis.Translation.Misc.Cooldown) then
				GameTooltip:AddLine(itemName)
			end
--]]
			if  Local.Soulshard.Count > 0 then
				GameTooltip:AddLine(Necrosis.TooltipData[Type].Ritual)
			end
		-- Stone of spell ||Pierre de sort
		elseif (Type == "Spellstone") then
			-- Eadem ||Eadem
			if Local.Stone.Spell.Mode == 1 then
				AddCastAndCost("spellstone")
			end
			GameTooltip:AddLine(Necrosis.TooltipData[Type].Text[Local.Stone.Spell.Mode])
		-- Fire stone ||Pierre de feu
		elseif (Type == "Firestone") then
			-- Idem ||Idem
			if Local.Stone.Fire.Mode == 1 then
				AddCastAndCost("firestone")
			end
			GameTooltip:AddLine(Necrosis.TooltipData[Type].Text[Local.Stone.Fire.Mode])
		end
	-- ..... for the Timers button ||..... pour le bouton des Timers
	elseif (Type == "SpellTimer") then
		GameTooltip:AddLine(Necrosis.TooltipData[Type].Text)
		local cool = ""
		local color = ""
		local str = Necrosis.TooltipData[Type].Right..GetBindLocation()
		local str2 = Necrosis.TooltipData[Type].Left
		if Local.Stone.Hearth.Location[1] and Local.Stone.Hearth.Location[2] then
			local startTime, duration, isEnabled = ItemCooldown(Local.Stone.Hearth.Location[1], Local.Stone.Hearth.Location[2])
			if startTime == 0 then
				color = "|CFFFFFFFF"
			else
				color = "|CFF808080"
				cool = " - "..Necrosis.Utils.TimeLeft(((startTime - GetTime()) + duration))
			end
		end
		GameTooltip:AddLine(color..str..cool.."|r")
		GameTooltip:AddLine(color..str2..cool.."|r")
	-- ..... for the shadow trance button ||..... pour le bouton de la Transe de l'ombre
	elseif (Type == "ShadowTrance") then
		GameTooltip:SetText(Necrosis.TooltipData[Type].Label.."          |CFF808080"..Necrosis.GetSpellCastName("bolt").."|r")
	-- ..... for other buffs and demons, the mana cost ... ||..... pour les autres buffs et démons, le coût en mana...
	elseif (Type == "Enslave") then AddCastAndCost("enslave"); AddShard()
	
	--elseif (Type == "Mount") and Necrosis.Warlock_Spells[23161].InSpellBook then
	elseif (Type == "Mount")  then
-- TTip Left MOUNT			
		if NecrosisConfig.LeftMount then
			local LeftMountName = Necrosis.Utils.GetSpellName(NecrosisConfig.LeftMount)
			
			if LeftMountName then
					local icon_texture = C_Spell.GetSpellTexture(NecrosisConfig.LeftMount)
					GameTooltip:AddDoubleLine(L["BUTTONS_LEFT"]," |T"..icon_texture..":0:0:0:0|t".." "..LeftMountName);
			else
			
			local LeftMountName = Necrosis.Utils.GetItemInfo(NecrosisConfig.LeftMount);
			local icon_texture = GetItemIcon(NecrosisConfig.LeftMount)
			if LeftMountName then
					local wrapText = LeftMountName	
					--print(wrapText)
					GameTooltip:AddDoubleLine(L["BUTTONS_LEFT"]," |T"..icon_texture..":0:0:0:0|t".." "..LeftMountName);	
			end
			end		
							
		else
			
			GameTooltip:AddLine(Necrosis.TooltipData[Type].Text);
		end
-- TTip RIGHT MOUNT		
		if NecrosisConfig.RightMount then
			local RightMountName = Necrosis.Utils.GetSpellName(NecrosisConfig.RightMount)
			
			--if mount is spell
			if RightMountName then 
					local icon_texture = C_Spell.GetSpellTexture(NecrosisConfig.RightMount)
					GameTooltip:AddDoubleLine(L["BUTTONS_RIGHT"]," |T"..icon_texture..":0:0:0:0|t".." "..RightMountName);
			else
			
			--else the the mount is item	
			local RightMountName = Necrosis.Utils.GetItemInfo(NecrosisConfig.RightMount);
			
			local icon_texture = GetItemIcon(NecrosisConfig.RightMount)
			if RightMountName then
					local wrapText = NecrosisConfig.RightMount	
					
					GameTooltip:AddDoubleLine(L["BUTTONS_RIGHT"]," |T"..icon_texture..":0:0:0:0|t".." "..RightMountName);
			end
			end		
							
	else
		-- Display default Steed when no custom right mount configured
		local srank1 = Necrosis.Warlock_Spells[5784].InSpellBook
		local srank2 = Necrosis.Warlock_Spells[23161].InSpellBook
		local Rank1 = srank1 and Necrosis.Warlock_Spells[5784].CastName
		local Rank2 = srank2 and Necrosis.Warlock_Spells[23161].CastName
		local DefaultSteed = Rank2 or Rank1
		if DefaultSteed then
			local spellID = Rank2 and 23161 or 5784
			local icon_texture = C_Spell.GetSpellTexture(spellID)
			GameTooltip:AddDoubleLine(L["BUTTONS_RIGHT"]," |T"..icon_texture..":0:0:0:0|t".." "..DefaultSteed);
		end
	end

	-- TTip CTRL+LEFT MOUNT
	if NecrosisConfig.CtrlLeftMount then
		local CtrlLeftMountName = Necrosis.Utils.GetSpellName(NecrosisConfig.CtrlLeftMount)

		if CtrlLeftMountName then
				local icon_texture = C_Spell.GetSpellTexture(NecrosisConfig.CtrlLeftMount)
				GameTooltip:AddDoubleLine(L["BUTTONS_CTRL-LEFT"]," |T"..icon_texture..":0:0:0:0|t".." "..CtrlLeftMountName);
		else

		local CtrlLeftMountName = Necrosis.Utils.GetItemInfo(NecrosisConfig.CtrlLeftMount);
		local icon_texture = GetItemIcon(NecrosisConfig.CtrlLeftMount)
		if CtrlLeftMountName then
				local wrapText = CtrlLeftMountName
				GameTooltip:AddDoubleLine(L["BUTTONS_CTRL-LEFT"]," |T"..icon_texture..":0:0:0:0|t".." "..CtrlLeftMountName);
		end
		end
	end

	-- TTip CTRL+RIGHT MOUNT
	if NecrosisConfig.CtrlRightMount then
		local CtrlRightMountName = Necrosis.Utils.GetSpellName(NecrosisConfig.CtrlRightMount)

		if CtrlRightMountName then
				local icon_texture = C_Spell.GetSpellTexture(NecrosisConfig.CtrlRightMount)
				GameTooltip:AddDoubleLine(L["BUTTONS_CTRL-RIGHT"]," |T"..icon_texture..":0:0:0:0|t".." "..CtrlRightMountName);
		else

		local CtrlRightMountName = Necrosis.Utils.GetItemInfo(NecrosisConfig.CtrlRightMount);
		local icon_texture = GetItemIcon(NecrosisConfig.CtrlRightMount)
		if CtrlRightMountName then
				local wrapText = CtrlRightMountName
				GameTooltip:AddDoubleLine(L["BUTTONS_CTRL-RIGHT"]," |T"..icon_texture..":0:0:0:0|t".." "..CtrlRightMountName);
		end
		end
	end


	--End ToolTip Mount	
	
		
	elseif (Type == "Armor") 		then AddCastAndCost("armor")
	elseif (Type == "FelArmor") 	then AddCastAndCost("fel_armor")
	-- A1 : Detect Invisibility existe sur le client Forever (Classic)
	elseif (Type == "Invisible")	then AddCastAndCost("invisible")
	elseif (Type == "Aqua")			then AddCastAndCost("breath")
	elseif (Type == "Kilrogg")		then AddCastAndCost("eye")
	elseif (Type == "Banish") 		then AddCastAndCost("banish")
--		if Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["banish"]].SpellRank == 2 then
		if Necrosis.GetSpellRank("banish") == 2 then
			GameTooltip:AddLine(Necrosis.TooltipData[Type].Text) -- R click rank 1
		end
	elseif (Type == "Weakness")		then AddCastAndCost("weakness")
	elseif (Type == "Agony")		then AddCastAndCost("agony")
	elseif (Type == "Tongues")		then AddCastAndCost("tongues")
	elseif (Type == "Exhaust")		then AddCastAndCost("exhaustion")
	elseif (Type == "Elements")		then AddCastAndCost("elements")
	elseif (Type == "Doom")			then AddCastAndCost("doom")
	elseif (Type == "Corruption")	then AddCastAndCost("corruption")
	elseif (Type == "Reckless")		then AddCastAndCost("recklessness")
	elseif (Type == "TP")			then AddCastAndCost("summoning"); AddShard()
	-- RETAIL: Soul Link removed in Midnight
	-- elseif (Type == "SoulLink")		then AddCastAndCost("link")
	elseif (Type == "ShadowProtection") then AddCastAndCost("dark_pact")
		if start2 > 0 and duration2 > 0 then
			local seconde = duration2 - ( GetTime() - start2)
			local affiche
			affiche = tostring(floor(seconde)).." sec"
			GameTooltip:AddLine(L["DEMON_COOLDOWN"]..affiche)
		end
	elseif (Type == "Domination") then
		if start > 0 and duration > 0 then
			local seconde = duration - ( GetTime() - start)
			local affiche, minute, time
			if seconde <= 59 then
				affiche = tostring(floor(seconde)).." sec"
			else
				minute = tostring(floor(seconde/60))
				seconde = mod(seconde, 60)
				if seconde <= 9 then
					time = "0"..tostring(floor(seconde))
				else
					time = tostring(floor(seconde))
				end
				affiche = minute..":"..time
			end
			GameTooltip:AddLine(L["DEMON_COOLDOWN"]..affiche)
		end
	elseif (Type == "Imp")			then AddCastAndCost("imp"); AddDominion(start, duration)
	elseif (Type == "Voidwalker")	then AddCastAndCost("voidwalker"); AddShard(); AddDominion(start, duration)
	elseif (Type == "Succubus")		then AddCastAndCost("succubus"); AddShard(); AddDominion(start, duration)
	elseif (Type == "Inccubus")		then AddCastAndCost("inccubus"); AddShard(); AddDominion(start, duration)
	elseif (Type == "Felhunter")	then AddCastAndCost("felhunter"); AddShard(); AddDominion(start, duration)
	elseif (Type == "felguard")		then AddCastAndCost("felguard"); AddShard(); AddDominion(start, duration)	
	elseif (Type == "Infernal")		then AddCastAndCost("inferno"); AddInfernalReagent()
	elseif (Type == "Doomguard")	then AddCastAndCost("ritual_doom"); AddDemoniacReagent()
	elseif (Type == "BuffMenu")		then AddMenuTip(Type)
	elseif (Type == "CurseMenu")	then AddMenuTip(Type)
	elseif (Type == "PetMenu")		then AddMenuTip(Type)
	elseif (Type == "DestroyShards")	then AddMenuTip(Type); AddDestroyCount()
	end
	-- And hop, posting! || Et hop, affichage !
	GameTooltip:Show()
end

-- Update the sphere according to life || Update de la sphere en fonction de la vie
-- Uses pre-calculated percent from clean context (no Secret Value arithmetic here)
function Necrosis:UpdateHealth()
	local cache = self.UnitCache

	-- Update cache from unit health
	pcall(function()
		cache.health = UnitHealth("player")
		cache.healthmax = UnitHealthMax("player")
	end)

	-- Display health counter (CountType 4)
	if NecrosisConfig.CountType == 4 and NecrosisShardCount then
		NecrosisShardCount:SetText(tostring(cache.health))
	end
end

local function SetTexPerMana(f, spell, mana) -- frame and warlock spell
	if f and f.spellUnknown then return end -- sorts non appris restent grisés
	if f and spell and (spell.Mana and spell.Mana > 0) and mana then
		if spell.Mana > mana then
			if not f:GetNormalTexture():IsDesaturated() then
				f:GetNormalTexture():SetDesaturated(1)
			end
		else
			if f:GetNormalTexture():IsDesaturated() then
				f:GetNormalTexture():SetDesaturated(nil)
			end
		end
	end
end
local function SetSat(f, val) -- frame and desaturate value
	if f then
		if val == 1 then
			if not f:GetNormalTexture():IsDesaturated() then
				f:GetNormalTexture():SetDesaturated(1)
			end
		else
			if f:GetNormalTexture():IsDesaturated() then
				f:GetNormalTexture():SetDesaturated(nil)
			end
		end
	end
end
-- Helper: Decode mana from RGB cache (values are NOT tainted!)
local function DecodeManaFromRGB()
	if not Necrosis.ManaCache then return 0, 0 end
	local r, g, b = Necrosis.ManaCache.texture:GetVertexColor()

	-- ✅ Retrieve from RGB (THESE VALUES ARE NOT TAINTED!)
	local decodedMana = math.floor(r * 30000)
	local decodedMax = math.floor(g * 30000)
	return decodedMana, decodedMax
end

-- Update buttons according to mana || Update des boutons en fonction de la mana
function Necrosis:UpdateMana()
	if Local.Dead then return end
--	if UnitIsDead("player") then return end

	-- ⚠️ RETAIL 12.0+ LIMITATION: UnitPower() returns Secret Values
	-- We cannot do arithmetic on Secret Values in Retail, so we skip mana-dependent features
	-- Valid sphere event options: Soul Shards (1-3), Rez Timer

	-- ⚠️ RETAIL 12.0+ Taint Protection: Wrap mana operations in pcall
	-- If any error occurs, silently skip mana-dependent features
	pcall(function()
		local ptype, ptype_txt = UnitPowerType("player")
		local mana = UnitPower("player", ptype)
		local manaMax = UnitPowerMax("player", ptype)

		-- Display mana counter (CountType 5)
		if NecrosisConfig.CountType == 5 and NecrosisShardCount then
			NecrosisShardCount:SetText(tostring(mana))
		end

		local fm = _G[Necrosis.Warlock_Buttons.main.f]
		-- If the perimeter of the stone shows the mana || Si le pourtour de la pierre affiche la mana
		if NecrosisConfig.Circle == 3 then
			if mana == manaMax then
				if not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor.."\\Shard16") then
					Local.LastSphereSkin = NecrosisConfig.NecrosisColor.."\\Shard16"
					fm:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
				end
			else
				local taux = math.floor(mana / (manaMax / 16))
				if not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor.."\\Shard"..taux) then
					Local.LastSphereSkin = NecrosisConfig.NecrosisColor.."\\Shard"..taux
					fm:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
				end
			end
		end


		-- Menus - mana only
		-----------------------------------------------
		if mana then
			-- curses
			for i, v in ipairs(Necrosis.Warlock_Lists.curses) do
				local f = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
				local spell = Necrosis.GetSpell(v.high_of)
				SetTexPerMana(f, spell, mana)
				-- Update mana text display
				if f and f.manaText and spell and spell.Mana then
					f.manaText:SetText(spell.Mana .. " Mana")
				end
			end
			-- buffs
			for i, v in ipairs(Necrosis.Warlock_Lists.buffs) do
				local f = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
				local spell = Necrosis.GetSpell(v.high_of)
				SetTexPerMana(f, spell, mana)
				-- Update mana text display
				if f and f.manaText and spell and spell.Mana then
					f.manaText:SetText(spell.Mana .. " Mana")
				end
			end
			-- pets
			for i, v in ipairs(Necrosis.Warlock_Lists.pets) do

				--print (Necrosis.Warlock_Buttons[v.f_ptr],i)
				local b = Necrosis.Warlock_Buttons[v.f_ptr]
				local f = _G[b.f]
				local spell = Necrosis.GetSpell(v.high_of)
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("Necrosis:UpdateMana"
.." i'"..(tostring(i or "nyl"))..'"'
.." v'"..(tostring(v.f_ptr or "nyl"))..'"'
.." pi'"..(tostring(spell.PetId or "nyl"))..'"'
.." di'"..(tostring(Local.Summon.DemonId or "nyl"))..'"'
)
--]]
				if spell and f then
					SetTexPerMana(f, spell, mana)

					if spell.reagent then
						if Necrosis.Warlock_Lists.reagents[spell.reagent].count <= 0 then
							SetSat(f, 1)
						end
					end

					if spell.NeedPet and not UnitExists("pet") then
						SetSat(f, 1)
					end
				else
				end
			end
		end
	end)  -- End of pcall for mana operations


	-- Spell interactions
	-----------------------------------------------
	-- Soulstone: never gray (it's a utility spell, not mana-dependent)
	local f_ss = _G[Necrosis.Warlock_Buttons.soul_stone.f]
	if f_ss then
		SetSat(f_ss, nil)
	end

	-- If corrupt domination cooldown is gray || Si cooldown de domination corrompue on grise
	local usage = "domination" -- 15
	if Necrosis.IsSpellKnown(usage) then
		local f = _G[Necrosis.Warlock_Buttons[usage].f]

		local spell = Necrosis.GetSpell(usage)
		if f and not Local.BuffActif.Domination then
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("Necrosis:UpdateMana"
.." i'"..(tostring(spell.ID))..'"'
)
--]]
			local start, duration = Necrosis.Utils.GetSpellCooldown(spell.ID, "spell")
			if start and start > 0 and duration and duration > 0 then
				SetSat(f, 1)
			else
				SetSat(f, nil)
			end
		end
	end

	-- If shadow guardian cooldown we gray || Si cooldown de gardien de l'ombre on grise
	-- removing, no idea what this is!?

	-- Timers button || Bouton des Timers
	-----------------------------------------------
	if Local.Stone.Hearth.Location[1] then
		local start, duration, enable = ItemCooldown(Local.Stone.Hearth.Location[1], Local.Stone.Hearth.Location[2])
		local ft = _G[Necrosis.Warlock_Buttons.timer.f]
		if duration > 20 and start > 0 then
			if not Local.Stone.Hearth.Cooldown then
				ft:GetNormalTexture():SetDesaturated(1)
				Local.Stone.Hearth.Cooldown = true
			end
		else
			if Local.Stone.Hearth.Cooldown then
				ft:GetNormalTexture():SetDesaturated(nil)
				Local.Stone.Hearth.Cooldown = false
			end
		end
	end
end

------------------------------------------------------------------------------------------------------
-- Reschedule timers for spells with active cooldowns on reload
function Necrosis:RescheduleExistingTimers()
	-- This function would reschedule timers after addon reload
	-- For now, disabled to avoid complex timer object setup
	-- TODO: Implement proper timer rescheduling with correct timer object format
	return
end

-- FUNCTIONS MANAGING STONES & SHARDS || FONCTIONS DES PIERRES ET DES FRAGMENTS
------------------------------------------------------------------------------------------------------

-- ondeplace un shard et on relance une recherche.
function Necrosis:MoveShard(nshard)
	
	
	  
		  for n in pairs(Necrosis.ShardToMove) do 

		  C_Container.PickupContainerItem(Necrosis.ShardToMove[n].FromContainer, Necrosis.ShardToMove[n].FromSlot)
	      C_Container.PickupContainerItem(Necrosis.EmptySlot[n].ToContainer, Necrosis.EmptySlot[n].ToSlot)
		  --endS
		  
		  end
		  --print("N",getN)
		--Necrosis:SoulshardSwitch()


end

-- Allows you to find / arrange shards in bags || Fonction qui permet de trouver / ranger les fragments dans les sacs
function Necrosis:SoulshardSwitch(nshard)
	
	Necrosis.ShardToMove = {}
	Necrosis.EmptySlot = {}
	ShardToMoveCount = 0
	ShardOrMoveCount = 0
	
	for container = 0, NUM_BAG_SLOTS, 1 do
		if Local.BagIsSoulPouch[container] then 
		
		end
	
		--if not (container == NecrosisConfig.SoulshardContainer) then
			for slot = 1, C_Container.GetContainerNumSlots(container), 1 do
				local itemLink = C_Container.GetContainerItemLink(container, slot)
				if (itemLink) then
					
					local itemID, itemType, itemSubType, itemEquipLoc, icon, classID, subclassID = GetItemInfoInstant(itemLink)
					
					
					if (itemID == Necrosis.Warlock_Lists.reagents.soul_shard.id) then --Search the Shard in the bags before to search a place for each one 
						ShardOrMoveCount = ShardOrMoveCount + 1
						Necrosis.ShardToMove[ShardOrMoveCount] = {FromContainer = container, FromSlot = slot}
											
					end
				end	
			end
		--else	
		--Search slot empty, 
			for i=1,C_Container.GetContainerNumSlots(NecrosisConfig.SoulshardContainer) do
						icon, itemCount, locked, quality, readable, lootable, itemLink, isFiltered, noValue, itemID, isBound = C_Container.GetContainerItemInfo(NecrosisConfig.SoulshardContainer, i)
						
							
							-- If destination bag is soulbag or not
							if not itemCount or itemID ~= 6265 then -- Search empty Slot empty to put the shard
							ShardToMoveCount = ShardToMoveCount + 1 
							Necrosis.EmptySlot[ShardToMoveCount] = {ToContainer = NecrosisConfig.SoulshardContainer, ToSlot = i}
							
							end
												
			end	
					if Necrosis.Debug.bags then
										_G["DEFAULT_CHAT_FRAME"]:AddMessage("SoulshardSwitch shard found"
										.." t'"..(Type or "nyl")..'"'
										.." m'"..(Local.Soulshard.Move or "nyl")..'"'
										)
					end
			--end
		end

	 
	 Necrosis:MoveShard()

end




-- Explore bags for stones & shards || Fonction qui fait l'inventaire des éléments utilisés en démonologie : Pierres, Fragments, Composants d'invocation
function Necrosis:BagExplore(arg)
	--[[
	This routine will not do well without bag names.
	The bag update event seems to happen a couple times during login / reload so if names are not known they
	should be before the player UI is fully ready.
	--]]
	if Necrosis.Debug.bags then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore START arg="..tostring(arg))
	end

	for container = 0, NUM_BAG_SLOTS, 1 do
		local name, id = NU.GetBagName(container)
		if Necrosis.IsSoulPouch(name) then
			Local.BagIsSoulPouch[container] = true
			if Necrosis.Debug.bags then
				_G["DEFAULT_CHAT_FRAME"]:AddMessage("BagExplore soul bag found"
				.." n'"..(name or "nyl")..'"'
				.." c'"..(container or "nyl")..'"'
				)
			end
		else
			Local.BagIsSoulPouch[container] = false
		end
	end
	local AncienCompte = Local.Soulshard.Count

	local bag_start = 0
	local bag_end = 0
	
	if arg then -- look at this bag only
		if Local.Stone.Soul.OnHand == arg then Local.Stone.Soul.OnHand = nil end
		if Local.Stone.Health.OnHand == arg then Local.Stone.Health.OnHand = nil end
		if Local.Stone.Fire.OnHand == arg then Local.Stone.Fire.OnHand = nil end
		if Local.Stone.Spell.OnHand == arg then Local.Stone.Spell.OnHand = nil end
		if Local.Stone.Hearth.OnHand == arg then Local.Stone.Hearth.OnHand = nil end
		
		bag_start = arg
		bag_end = arg
	else
		Local.Stone.Soul.OnHand = nil
		Local.Stone.Health.OnHand = nil
		Local.Stone.Fire.OnHand = nil
		Local.Stone.Spell.OnHand = nil
		Local.Stone.Hearth.OnHand = nil

		bag_start = 0
		bag_end = NUM_BAG_SLOTS
	end

	-- search bag(s)
	for container = bag_start, bag_end, 1 do
		-- Skip a known soul bag (it can only store shards) but keep scanning the others || Un sac d'âmes est ignoré, pas la fin du scan
		local numSlots = Local.BagIsSoulPouch[container] and 0 or C_Container.GetContainerNumSlots(container)

		for slot=1, numSlots, 1 do
			local item_link = C_Container.GetContainerItemLink(container, slot)
			if not item_link then
				-- Skip empty slots
			else
				local item_id = Necrosis.Utils.ParseItemLink(item_link) --GetContainerItemLink(container, slot))

				item_id = tonumber(item_id)
				local itemName = string.match(item_link, "%[(.-)%]")

					if Necrosis.Debug.bags then
					_G["DEFAULT_CHAT_FRAME"]:AddMessage("DEBUG: link='"..tostring(item_link).."' id="..tostring(item_id).." name='"..tostring(itemName).."'")
				end
--[[
				if Necrosis.Debug.bags then
					_G["DEFAULT_CHAT_FRAME"]:AddMessage("Necrosis:BagExplore"
					.." a'"..(tostring(arg) or "nyl").."'"
					.." bs'"..(tostring(bag_start) or "nyl").."'"
					.." be'"..(tostring(bag_end) or "nyl").."'"
					)
				end
--]]

				-- If there is an item located in that bag slot || Dans le cas d'un emplacement non vide
				if item_id then
				--print (item_id,item_link)
				-- Check if its a soulstone || Si c'est une pierre d'âme, on note son existence et son emplacement
				if Necrosis.IsSoulStone(item_id) then
					if Necrosis.Debug.bags then
						_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore"
						.." i'"..(tostring(item_id) or "nyl").."'"
						.." c'"..(tostring(container) or "nyl").."'"
						.." s'"..(tostring(slot) or "nyl").."'"
						.." name'"..(tostring(itemName) or "nyl").."'"
						)
					end
					Local.Stone.Soul.OnHand = container
					Local.Stone.Soul.Location = {container,slot}
					NecrosisConfig.ItemSwitchCombat[4] = itemName
					
					-- Update its button attributes on the sphere || On attache des actions au bouton de la pierre
					
					Necrosis:SoulstoneUpdateAttribute() -- done in UpdateIcons
				-- Check if its a healthstone || Même chose pour une pierre de soin
				elseif Necrosis.IsHealthStone(item_id) then
					if Necrosis.Debug.bags then
						_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore"
						.." i'"..(tostring(item_id) or "nyl").."'"
						.." c'"..(tostring(container) or "nyl").."'"
						.." s'"..(tostring(slot) or "nyl").."'"
						.." n'"..(tostring(itemName) or "nyl").."'"
						)
					end
					Local.Stone.Health.OnHand = container
					Local.Stone.Health.Location = {container,slot}
					NecrosisConfig.ItemSwitchCombat[3] = itemName
					-- Update its button attributes on the sphere || On attache des actions au bouton de la pierre
					Necrosis:HealthstoneUpdateAttribute()
				-- Check if its a spellstone || Et encore pour la pierre de sort
				elseif Necrosis.IsSpellStone(item_id) then
					if Necrosis.Debug.bags then
						_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore"
						.." i'"..(tostring(item_id) or "nyl").."'"
						.." c'"..(tostring(container) or "nyl").."'"
						.." s'"..(tostring(slot) or "nyl").."'"
						.." n'"..(tostring(itemName) or "nyl").."'"
						)
					end
					Local.Stone.Spell.OnHand = container
					Local.Stone.Spell.Location = {container,slot}
					NecrosisConfig.ItemSwitchCombat[1] = itemName
					-- Update its button attributes on the sphere || On attache des actions au bouton de la pierre
					Necrosis:SpellstoneUpdateAttribute()
				-- Check if its a firestone || La pierre de feu maintenant
				elseif Necrosis.IsFireStone(item_id) then
					if Necrosis.Debug.bags then
						_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore"
						.." i'"..(tostring(item_id) or "nyl").."'"
						.." c'"..(tostring(container) or "nyl").."'"
						.." s'"..(tostring(slot) or "nyl").."'"
						.." n'"..(tostring(itemName) or "nyl").."'"
						)
					end
					Local.Stone.Fire.OnHand = container
					NecrosisConfig.ItemSwitchCombat[2] = itemName
					-- Update its button attributes on the sphere || On attache des actions au bouton de la pierre
					Necrosis:FirestoneUpdateAttribute()
				-- Check if its a hearthstone || et enfin la pierre de foyer
				elseif Necrosis.IsHearthStone(item_id) then
					if Necrosis.Debug.bags then
						_G["DEFAULT_CHAT_FRAME"]:AddMessage(">>BagExplore"
						.." i'"..(tostring(item_id) or "nyl").."'"
						.." c'"..(tostring(container) or "nyl").."'"
						.." s'"..(tostring(slot) or "nyl").."'"
						.." n'"..(tostring(itemName) or "nyl").."'"
						)
					end
					Local.Stone.Hearth.OnHand = container
					Local.Stone.Hearth.Location = {container,slot}
				end
			end
			end -- close else block for item_link check
		end
	end

	-- Update stone / reagent counters


	--if version est cata then
	-- Forever: shards are real items (id 6265), whatever the interface number (160001) || Forever : fragments = objets, pas UnitPower
	if Necrosis.Warlock_Lists.reagents.soul_shard.id or select(4, GetBuildInfo()) < 40400 then
		if Necrosis.Warlock_Lists.reagents.soul_shard.id then
			Local.Soulshard.Count = GetItemCount(Necrosis.Warlock_Lists.reagents.soul_shard.id) or 0
		end
	--sinon
	else
		if UnitPower then
			local shards = UnitPower("player", Enum.PowerType.SoulShards)
			if IsSecret(shards) then
				shards = Local.Soulshard.Count -- unreadable: keep the last known count
			end
			Local.Soulshard.Count = shards or 0
		end

	--fin
	end

	if Necrosis.Warlock_Lists.reagents.soul_shard.id then
		Necrosis.Warlock_Lists.reagents.soul_shard.count = GetItemCount(Necrosis.Warlock_Lists.reagents.soul_shard.id) or 0
	end
	


				Local.Reagent.Infernal = GetItemCount(Necrosis.Warlock_Lists.reagents.infernal_stone.id)
				Necrosis.Warlock_Lists.reagents.infernal_stone.count = GetItemCount(Necrosis.Warlock_Lists.reagents.infernal_stone.id)
	Local.Reagent.Demoniac = GetItemCount(Necrosis.Warlock_Lists.reagents.demonic_figurine.id)
				Necrosis.Warlock_Lists.reagents.demonic_figurine.count = GetItemCount(Necrosis.Warlock_Lists.reagents.demonic_figurine.id)
	-- Destroy extra shards (if enabled) || Si il y a un nombre maximum de fragments à conserver, on enlève les supplémentaires

	CheckShardLimit()

	local f = _G[Necrosis.Warlock_Buttons.main.f]
	-- Update the main (sphere) button display || Affichage du bouton principal de Necrosis
	if NecrosisConfig.Circle == 1 then
		if (Local.Soulshard.Count <= 32) then
			if not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor.."\\Shard"..Local.Soulshard.Count) then
				Local.LastSphereSkin = NecrosisConfig.NecrosisColor.."\\Shard"..Local.Soulshard.Count
				f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
			end
		elseif not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor.."\\Shard32") then
			Local.LastSphereSkin = NecrosisConfig.NecrosisColor.."\\Shard32"
			f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
		end
	elseif NecrosisConfig.Circle == 2 and (Local.Stone.Soul.Mode == 1 or Local.Stone.Soul.Mode == 2) then
		if (Local.Soulshard.Count <= 32) then
			if not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor:gsub("Turquoise", "Bleu"):gsub("Rose", "Bleu"):gsub("Orange", "Bleu").."\\Shard"..Local.Soulshard.Count) then
				Local.LastSphereSkin = NecrosisConfig.NecrosisColor:gsub("Turquoise", "Bleu"):gsub("Rose", "Bleu"):gsub("Orange", "Bleu").."\\Shard"..Local.Soulshard.Count
				f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
			end
		elseif not (Local.LastSphereSkin == NecrosisConfig.NecrosisColor:gsub("Turquoise", "Bleu"):gsub("Rose", "Bleu"):gsub("Orange", "Bleu").."\\Shard32") then
			Local.LastSphereSkin = NecrosisConfig.NecrosisColor:gsub("Turquoise", "Bleu"):gsub("Rose", "Bleu"):gsub("Orange", "Bleu").."\\Shard32"
			f:SetNormalTexture("Interface\\AddOns\\Necrosis\\UI\\"..Local.LastSphereSkin)
		end
	end
	if NecrosisConfig.ShowCount then
		if NecrosisConfig.CountType == 2 then
			NecrosisShardCount:SetText(Local.Reagent.Infernal.." / "..Local.Reagent.Demoniac)
		elseif NecrosisConfig.CountType == 1 then
			NecrosisShardCount:SetText(ShardCountText())
		elseif NecrosisConfig.CountType == 3 then
			-- Display Soulstone resurrection timer
			-- RETAIL 12.0+: Use C_UnitAuras.GetAuraDataByIndex (modern API)
			local Time, TimeMax
			if Local.TimerManagement and Local.TimerManagement.SpellTimer then
				for index, valeur in ipairs(Local.TimerManagement.SpellTimer) do
					if Necrosis.IsSpellRez(Necrosis.GetSpellName(valeur.Usage)) then
						Time = valeur.Time
						TimeMax = valeur.TimeMax
						break
					end
				end
			end

			-- If not found in SpellTimer, search for Soulstone aura by spell ID 20707
			if not Time and C_UnitAuras then
				for i = 1, 40 do
					local auraData = NecrosisCompat.GetPlayerAuraByIndex(i)
					if not auraData then break end
					if not IsSecret(auraData.spellId) and not IsSecret(auraData.expirationTime)
					and tonumber(auraData.spellId) == 20707 then  -- Soulstone spell ID
						if auraData.expirationTime and auraData.expirationTime > 0 then
							Time = GetTime()
							TimeMax = auraData.expirationTime
							break
						end
					end
				end
			end

			if Time and TimeMax then
				local Secondes = TimeMax - floor(GetTime())
				local Minutes = floor(Secondes / 60)
				Secondes = mod(Secondes, 60)

				if Secondes >= 0 then
					if Minutes > 0 then
						NecrosisShardCount:SetText(Minutes .. " m")
					else
						NecrosisShardCount:SetText(Secondes)
					end
				else
					NecrosisShardCount:SetText("--")
				end
			else
				NecrosisShardCount:SetText("--")
			end
		end
		-- CountType 4 (Mana) and 5 (Health) are updated by UpdateMana() and UpdateHealth()
		-- Don't clear them here, let the event handlers manage the display
	else
		NecrosisShardCount:SetText("")
	end
	-- Update icons and we're done || Et on met le tout à jour !
	UpdateIcons()

	-- If bags are full (or if we have reached the limit) then display a notification message || S'il y a plus de fragment que d'emplacements dans le sac défini, on affiche un message d'avertissement
	if NecrosisConfig.SoulshardSort then
		local CompteMax = C_Container.GetContainerNumSlots(NecrosisConfig.SoulshardContainer)
		if Necrosis.Debug.bags then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("BagExplore shard sort"
			.." c'"..(NecrosisConfig.SoulshardContainer or "nyl")..'"'
			.." #'"..(CompteMax or "nyl")..'"'
			)
		end
		if Local.Soulshard.Count > AncienCompte and Local.Soulshard.Count == CompteMax then
			if (NecrosisConfig.SoulshardDestroy) then
				Necrosis:Msg(Necrosis.ChatMessage.Bag.FullPrefix
					..NU.GetBagName(NecrosisConfig.SoulshardContainer)
					..Necrosis.ChatMessage.Bag.FullDestroySuffix
					, "USER")
			else
				Necrosis:Msg(Necrosis.ChatMessage.Bag.FullPrefix
					..NU.GetBagName(NecrosisConfig.SoulshardContainer)
					..Necrosis.ChatMessage.Bag.FullSuffix
					, "USER")
			end
		end
	end
end

------------------------------------------------------------------------------------------------------
-- VARIOUS FUNCTIONS || FONCTIONS DES SORTS
------------------------------------------------------------------------------------------------------

-- Display or Hide buttons depending on spell availability || Affiche ou masque les boutons de sort à chaque nouveau sort appris
function Necrosis:ButtonSetup()
	-- Show/Hide/SetPoint on the secure sphere buttons are forbidden in combat (e.g. options panel opened or a slider
	-- moved during a fight): remember the request and replay it when combat ends (issue #46)
	-- Interdit en combat sur les boutons sécurisés : on mémorise et on rejoue à la sortie de combat.
	if InCombatLockdown() then
		Local.ButtonSetupPending = true
		return
	end
	local NBRScale, rayondebase ,rayon , dist
	
-- (Min)50 to 100 
if  NecrosisConfig.NecrosisButtonScale <= 100 then

		NBRScale = 1.1
		dist = 40 * NBRScale
end	
--  100 to 150
if NecrosisConfig.NecrosisButtonScale < 150 and NecrosisConfig.NecrosisButtonScale > 100 then
		 NBRScale = (100 + (NecrosisConfig.NecrosisButtonScale - 85)) / 100
		 rayondebase = 8
		 rayon = rayondebase * (NecrosisConfig.NecrosisButtonScale/100)
		 dist = 35 * NBRScale * 0.85
		dist = dist - ((rayon-rayondebase)) 
end

-- 160 to 200 (max)
if NecrosisConfig.NecrosisButtonScale >= 150 then
		 NBRScale = (100 + (NecrosisConfig.NecrosisButtonScale - 85)) / 100
		 rayondebase = 13
		 rayon = rayondebase * (NecrosisConfig.NecrosisButtonScale/100)
		 dist = 35 * NBRScale * 0.85
		dist = dist - ((rayon-rayondebase))
end

-- Button spacing multiplier - affects angular spacing between buttons
local spacingMultiplier = NecrosisConfig.NecrosisButtonSpacing or 1.0
local buttonAngleSpacing = 36 * spacingMultiplier
--print("[Necrosis] ButtonSetup - button angle spacing: " .. buttonAngleSpacing .. " degrees")

-- Button radius multiplier - affects distance of buttons from center sphere
local radiusMultiplier = NecrosisConfig.NecrosisButtonRadius or 1.0
dist = dist * radiusMultiplier
--print("[Necrosis] ButtonSetup - button radius multiplier: " .. radiusMultiplier)

	--print (dist,NBRScale,NecrosisConfig.NecrosisButtonScale)

---[==[
	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("ButtonSetup === Begin"
		)
	end
	
	local fm = Necrosis.Warlock_Buttons.main.f
	local indexScale = - 36

	-- Same condition for the count and the display || Même condition pour compter et pour afficher
	local function IsOnSphere(index, v)
		local sp = NecrosisConfig.StonePosition[index]
		return (Necrosis.IsSpellKnown(v.high_of) 	-- in spell book
			or v.menu                           	-- or on menu of spells
			or v.item)                           	-- or item to use
			and (sp and sp > 0) 					-- and requested
	end

	-- The buttons must not go around the sphere more than once || Les boutons ne doivent pas dépasser un tour
	local shown = 0
	for index, v in ipairs(Necrosis.Warlock_Lists.on_sphere) do
		if IsOnSphere(index, v) then shown = shown + 1 end
	end
	if shown > 0 then
		buttonAngleSpacing = math.min(buttonAngleSpacing, 360 / shown)
	end
	
	for index=1, #Necrosis.Warlock_Lists.on_sphere, 1 do
		local v = Necrosis.Warlock_Lists.on_sphere[index]
		local fr = Necrosis.Warlock_Buttons[v.f_ptr].f
		
		
		if Necrosis.Debug.buttons then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("ButtonSetup"
			.." '"..tostring(fr)
			)
		end
		local f = _G[fr]

		if IsOnSphere(index, v) then
		
			if not f then
				f = Necrosis:CreateSphereButtons(Necrosis.Warlock_Buttons[v.f_ptr])

				Necrosis:StoneAttribute(Local.Summon.SteedAvailable)
			end

			if not InCombatLockdown() then
				f:ClearAllPoints()
---[[
				if NecrosisConfig.NecrosisLockServ then
					f:SetPoint(
						"CENTER", fm, "CENTER",
						((dist) * cos(NecrosisConfig.NecrosisAngle - indexScale)),-- Offset X
						((dist) * sin(NecrosisConfig.NecrosisAngle - indexScale)) -- Offset Y
					)
					indexScale = indexScale + buttonAngleSpacing
				else
--]]
					-- Safe access to FramePosition with fallback
					local pos = (NecrosisConfig and NecrosisConfig.FramePosition and NecrosisConfig.FramePosition[fr]) or {"CENTER", "UIParent", "CENTER", 0, 0}
					f:SetPoint(pos[1], pos[2], pos[3], pos[4], pos[5])
				end
			end
			f:Show()
			f:SetScale(NBRScale)
		else
			if f then
				f:Hide()
			end
		end
	end
	if Necrosis.Debug.buttons then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("ButtonSetup === Done"
		)
	end
--]==]
end

------------------------------------------------------------------------------------------------------
-- MISCELLANEOUS FUNCTIONS || FONCTIONS DIVERSES
------------------------------------------------------------------------------------------------------

-- Trade healthstone (out of combat) || Fonction pour gérer l'échange de pierre (hors combat)
function Necrosis:TradeStone()
		-- If a friendly target is selected then trade the stone || Dans ce cas si un pj allié est sélectionné, on lui donne la pierre
		-- Else use it || Sinon, on l'utilise
		if Local.Trade.Request and Local.Stone.Health.OnHand and not Local.Trade.Complete then
			C_Container.PickupContainerItem(Local.Stone.Health.Location[1], Local.Stone.Health.Location[2])
			ClickTradeButton(1)
			Local.Trade.Complete = true
			return
		elseif UnitExists("target") and UnitIsPlayer("target")
		and not (UnitCanAttack("player", "target") or SameValue(UnitName("target"), UnitName("player"))) then
				C_Container.PickupContainerItem(Local.Stone.Health.Location[1], Local.Stone.Health.Location[2])
				if CursorHasItem() then
					local DropItem = DropItemOnUnit or C_Item.DropItemOnUnit
					DropItem("target")
					Local.Trade.Complete = true
				end
				return
		end
end

local function ClearAll(f)
	if f then f:ClearAllPoints() end
end
-- Function (XML) to restore the default attachment points of the buttons || Fonction (XML) pour rétablir les points d'attache par défaut des boutons
function Necrosis:ClearAllPoints()
	ClearAll(_G[Necrosis.Warlock_Buttons.fire_stone.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.spell_stone.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.health_stone.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.soul_stone.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.mounts.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.pets.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.buffs.f])
	ClearAll(_G[Necrosis.Warlock_Buttons.curses.f])
end

local function SetDrag(f, val)
	if f then f:RegisterForDrag(val) end
end
-- Disable drag functionality || Fonction (XML) pour étendre la propriété NoDrag() du bouton principal de Necrosis sur tout ses boutons
function Necrosis:NoDrag()
	local val = ""

	SetDrag(_G[Necrosis.Warlock_Buttons.fire_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.spell_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.health_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.soul_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.mounts.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.pets.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.buffs.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.curses.f], val)
end

-- Enable drag functionality || Fonction (XML) inverse de celle du dessus
function Necrosis:Drag()
	local val = "LeftButton"

	SetDrag(_G[Necrosis.Warlock_Buttons.fire_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.spell_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.health_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.soul_stone.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.mounts.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.pets.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.buffs.f], val)
	SetDrag(_G[Necrosis.Warlock_Buttons.curses.f], val)
end

local function SetState(f, state)
	if f then f:SetAttribute("state", state) end
end
local function HideList(list, parent)
	for i, v in pairs(list) do
		local menuVariable = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
		if menuVariable then
			menuVariable:Hide()
			-- Detach from the menu button: the secure toggle shows all its children (report by urgarth)
			-- Détaché du bouton de menu : l'ouverture sécurisée affiche tous ses enfants
			menuVariable:SetParent(UIParent)
			menuVariable:ClearAllPoints()
			menuVariable:SetPoint("CENTER", parent, "CENTER", 3000, 3000)
		end
	end
end
-- Rebuild the menus at mod startup or when the spellbook changes || A chaque changement du livre des sorts, au démarrage du mod, ainsi qu'au changement de sens du menu on reconstruit les menus des sorts
------------------------------------------------------------------------------------------------------
-- CREATE MENU ITEM BUTTON || CRÉER UN BOUTON DE MENU
------------------------------------------------------------------------------------------------------
function Necrosis:CreateMenuItem(spellListItem)
	-- The buttons are pre-created with names from Warlock_Buttons config
	-- e.g., spellListItem.f_ptr = "agony" -> button name is "NecrosisCurseMenu02"
	-- Just return the existing button from the Warlock_Buttons config

	if spellListItem and Necrosis.Warlock_Buttons[spellListItem.f_ptr] then
		local buttonName = Necrosis.Warlock_Buttons[spellListItem.f_ptr].f
		local btn = _G[buttonName]

		-- If button doesn't exist yet, create it
		if not btn then
			-- Retail 12.0: Use SecureUnitButtonTemplate for proper spell casting
			btn = CreateFrame("Button", buttonName, UIParent, "SecureUnitButtonTemplate")
			btn:SetSize(60, 60)
			btn:EnableMouse(true)
		end

		-- Store spell info and button config on the frame
		btn.high_of = spellListItem.high_of
		btn.can_target = Necrosis.Warlock_Buttons[spellListItem.f_ptr].can_target

		-- Get spell name and set it
		local spellName = Necrosis.GetSpellCastName(spellListItem.high_of)
		if not spellName or spellName == "" then
			local spellID = Necrosis:GetSpellIDFromKey(spellListItem.high_of)
			if spellID then
				spellName = GetSpellInfo(spellID)
			end
		end

		-- Set base spell attributes for Retail 12.0 (SecureUnitButtonTemplate)
		btn:SetAttribute("helpbutton1", "spell1")
		btn:SetAttribute("type1", "spell")

		if spellName then
			btn:SetAttribute("spell1", spellName)
		end

		-- Set unit targeting
		if btn.can_target then
			btn:SetAttribute("unit", "target")
		end

		return btn
	end

	return nil
end

-- A18: distance between two buttons of a sub menu (32 = historical value, plus the user spacing)
-- A18 : distance entre deux boutons d'un sous-menu
local function MenuStep(menu)
	return 32 + (NecrosisConfig[menu.."MenuSpacing"] or 0)
end
Necrosis.HasMenuSpacing = true -- the options panel shows the spacing sliders

-- This version reads NecrosisConfig.HideUnlearned (option of the Menus page)
Necrosis.HasHideUnlearned = true

function Necrosis:CreateMenu()
	Local.Menu.Pet = setmetatable({}, metatable)
	Local.Menu.Curse = setmetatable({}, metatable)
	Local.Menu.Buff = setmetatable({}, metatable)
	local menuVariable = nil
	local PetButtonPosition = "Button"
	local BuffButtonPosition = "Button"
	local CurseButtonPosition = "Button"

	local f = Necrosis.Warlock_Buttons.main.f
	HideList(Necrosis.Warlock_Lists.pets, f) -- Hide all the pet demon buttons || On cache toutes les icones des démons
	HideList(Necrosis.Warlock_Lists.buffs, f) -- Hide the general buff spell buttons || On cache toutes les icones des sorts
	HideList(Necrosis.Warlock_Lists.curses, f) -- Hide the curse buttons || On cache toutes les icones des curses

	-- Create mounts button if not already created
	if not _G[Necrosis.Warlock_Buttons.mounts.f] then
		_ = Necrosis:CreateSphereButtons(Necrosis.Warlock_Buttons.mounts)
		-- Set position for mounts button (CreateStoneButton doesn't set it if NecrosisLockServ is true)
		local mountBtn = _G[Necrosis.Warlock_Buttons.mounts.f]
		if mountBtn then
			mountBtn:ClearAllPoints()
			-- Always use default position for mounts button
			mountBtn:SetPoint("CENTER", UIParent, "CENTER", 53, -100)
		end
	end
	-- Show/hide stone buttons based on config
	if NecrosisConfig.StonePosition[1] > 0 then
		local h = _G[Necrosis.Warlock_Buttons.health_stone.f]
		if h then h:Show() end
	else
		local h = _G[Necrosis.Warlock_Buttons.health_stone.f]
		if h then h:Hide() end
	end

	if NecrosisConfig.StonePosition[2] > 0 then
		local s = _G[Necrosis.Warlock_Buttons.soul_stone.f]
		if s then s:Show() end
	else
		local s = _G[Necrosis.Warlock_Buttons.soul_stone.f]
		if s then s:Hide() end
	end

	-- Show/hide based on config (StonePosition[4] controls mounts visibility)
	if NecrosisConfig.StonePosition[4] > 0 then
		local m = _G[Necrosis.Warlock_Buttons.mounts.f]
		if m then m:Show() end
	else
		local m = _G[Necrosis.Warlock_Buttons.mounts.f]
		if m then m:Hide() end
	end

	if NecrosisConfig.StonePosition[5] > 0 then -- pets
		-- Setup the buttons available on the pets menu
		local prior_button = Necrosis.Warlock_Buttons.pets.f -- menu button on sphere
		-- Create on demand
		if not _G[prior_button] then
			_ = Necrosis:CreateSphereButtons(Necrosis.Warlock_Buttons.pets)
		end

		-- Create ALL pet spell buttons (grayed if not learned)
		for index = 1, #Necrosis.Warlock_Lists.pets, 1 do
			local v = Necrosis.Warlock_Lists.pets[index]
			local f = Necrosis.Warlock_Buttons[v.f_ptr].f
			local spellKnown = Necrosis.IsSpellKnown(v.high_of)

			if Necrosis.Debug.buttons then
				_G["DEFAULT_CHAT_FRAME"]:AddMessage("CreateMenu pets"
				.." f'"..(v.f_ptr or "nyl")..'"'
				.." known'"..tostring(spellKnown)..'"'
				.." pr'"..(prior_button or "nyl")..'"'
				)
			end
			menuVariable = Necrosis:CreateMenuItem(v)
			-- A learned demon the player switched off in the Menus options stays out of the menu || Démon décoché dans les options : absent du menu
			local hiddenByUser = spellKnown and NecrosisConfig.PetShow and NecrosisConfig.PetShow[index] == false
			if menuVariable and not hiddenByUser and (spellKnown or not NecrosisConfig.HideUnlearned) then
				if not spellKnown then
					-- Griser et désactiver pour sort non appris
					menuVariable:SetAttribute("type1", nil)
					menuVariable:SetAttribute("spell1", nil)
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(true)
					end
					-- Create a blocking texture to hide highlight on hover
					if not menuVariable._blockTexture then
						menuVariable._blockTexture = menuVariable:CreateTexture(nil, "HIGHLIGHT")
						menuVariable._blockTexture:SetAllPoints(menuVariable)
						menuVariable._blockTexture:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background")
						menuVariable._blockTexture:SetColorTexture(0.08, 0.08, 0.08, 0.3)
					end
					menuVariable:EnableMouse(false)  -- Disable mouse interaction for grayed buttons
					menuVariable.spellUnknown = true
				else
					-- Restaurer si le sort a été appris depuis le dernier rebuild
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(false)
					end
					-- Remove blocking texture
					if menuVariable._blockTexture then
						menuVariable._blockTexture:Hide()
					end
					menuVariable:EnableMouse(true)  -- Re-enable mouse for learned spells
					menuVariable.spellUnknown = false
				end
				menuVariable:ClearAllPoints()
				menuVariable:SetPoint(
					"CENTER", prior_button, "CENTER",
					NecrosisConfig.PetMenuPos.direction * NecrosisConfig.PetMenuPos.x * MenuStep("Pet"),
					NecrosisConfig.PetMenuPos.y * MenuStep("Pet")
				)
				prior_button = f -- anchor the next button
				Local.Menu.Pet:insert(menuVariable)
			end
		end
		-- Display the pets menu button || Maintenant que tous les boutons de pet sont placés les uns à côté des autres, on affiche les disponibles
		if Local.Menu.Pet and Local.Menu.Pet[1] then
			local f = _G[Necrosis.Warlock_Buttons.pets.f]
			local fs = Necrosis.Warlock_Buttons.pets.f
			Local.Menu.Pet[1]:ClearAllPoints()
			Local.Menu.Pet[1]:SetPoint(
				"CENTER", f, "CENTER",
				NecrosisConfig.PetMenuPos.direction * NecrosisConfig.PetMenuPos.x * 32 + NecrosisConfig.PetMenuDecalage.x,
				NecrosisConfig.PetMenuPos.y * 32 + NecrosisConfig.PetMenuDecalage.y
			)
			-- Secure the menu || Maintenant on sécurise le menu, et on y associe nos nouveaux boutons
			for i = 1, #Local.Menu.Pet, 1 do
				Local.Menu.Pet[i]:SetParent(f)
				-- Close the menu when a child button is clicked || Si le menu se ferme à l'appui d'un bouton, alors il se ferme à l'appui d'un bouton !
				-- Simplified for Forever Beta 160001 - menu stays open for user to click
				-- No complex state management needed
				if NecrosisConfig.BlockedMenu or not NecrosisConfig.ClosingMenu then
					f:UnwrapScript(Local.Menu.Pet[i], "OnClick")
				end
--				Necrosis:SetPetSpellAttribute(Local.Menu.Pet[i])
			end
			Necrosis:MenuAttribute(fs)
			Necrosis:PetSpellAttribute()
		end
	end

	if NecrosisConfig.StonePosition[3] > 0 then -- buffs
		-- Setup the buttons available on the buffs menu || On ordonne et on affiche les boutons dans le menu des buffs
		local prior_button = Necrosis.Warlock_Buttons.buffs.f -- menu button on sphere
		-- Create on demand || Création à la demande du bouton du menu des Buffs
		if not _G[prior_button] then
			_ = Necrosis:CreateSphereButtons(Necrosis.Warlock_Buttons.buffs)
		end

		for index = 1, #Necrosis.Warlock_Lists.buffs, 1 do
			local v = Necrosis.Warlock_Lists.buffs[index]
			local f = Necrosis.Warlock_Buttons[v.f_ptr].f
			local spellKnown = Necrosis.IsSpellKnown(v.high_of) -- in spell book

			menuVariable = Necrosis:CreateMenuItem(v) -- Necrosis:CreateMenuBuff(v.f_ptr)

			if menuVariable and (spellKnown or not NecrosisConfig.HideUnlearned) then
				if not spellKnown then
					-- Griser et désactiver pour sort non appris
					menuVariable:SetAttribute("type1", nil)
					menuVariable:SetAttribute("spell1", nil)
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(true)
					end
					menuVariable:EnableMouse(false)  -- Disable mouse interaction for grayed buttons
					menuVariable.spellUnknown = true
				else
					-- Restaurer si le sort a été appris depuis le dernier rebuild
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(false)
					end
					menuVariable:EnableMouse(true)  -- Re-enable mouse for learned spells
					menuVariable.spellUnknown = false
				end
				menuVariable:ClearAllPoints()
				menuVariable:SetPoint(
					"CENTER", prior_button, "CENTER",
					NecrosisConfig.BuffMenuPos.direction * NecrosisConfig.BuffMenuPos.x * MenuStep("Buff"),
					NecrosisConfig.BuffMenuPos.y * MenuStep("Buff")
				)
				prior_button = f -- anchor the next button
				Local.Menu.Buff:insert(menuVariable)
			end
		end

		-- Display the buffs menu button on the sphere || Maintenant que tous les boutons de buff sont placés les uns à côté des autres, on affiche les disponibles
		if Local.Menu.Buff and Local.Menu.Buff[1] then
			local fs = Necrosis.Warlock_Buttons.buffs.f
			local f = _G[fs]
			Local.Menu.Buff[1]:ClearAllPoints()
			Local.Menu.Buff[1]:SetPoint(
				"CENTER", f, "CENTER",
				NecrosisConfig.BuffMenuPos.direction * NecrosisConfig.BuffMenuPos.x * 32 + NecrosisConfig.BuffMenuDecalage.x,
				NecrosisConfig.BuffMenuPos.y * 32 + NecrosisConfig.BuffMenuDecalage.y
			)
			-- Secure the menu || Maintenant on sécurise le menu, et on y associe nos nouveaux boutons
			for i = 1, #Local.Menu.Buff, 1 do
				Local.Menu.Buff[i]:SetParent(f)
				-- Close the menu upon button Click || Si le menu se ferme à l'appui d'un bouton, alors il se ferme à l'appui d'un bouton !
				-- Simplified for Forever Beta 160001 - menu stays open for user to click
				-- No complex state management needed
				if NecrosisConfig.BlockedMenu or not NecrosisConfig.ClosingMenu then
					f:UnwrapScript(Local.Menu.Buff[i], "OnClick")
				end
			end
			Necrosis:MenuAttribute(fs)
			Necrosis:BuffSpellAttribute()
		end
	end

	if NecrosisConfig.StonePosition[6] > 0 then -- curses
		-- Setup the buttons available on the curses menu
		local prior_button = Necrosis.Warlock_Buttons.curses.f -- menu button on sphere
		-- Create on demand
		if not _G[prior_button] then
			_ = Necrosis:CreateSphereButtons(Necrosis.Warlock_Buttons.curses)
		end

		-- Create ALL curse spell buttons (grayed if not learned)
		for index = 1, #Necrosis.Warlock_Lists.curses, 1 do
			local v = Necrosis.Warlock_Lists.curses[index]
			local f = Necrosis.Warlock_Buttons[v.f_ptr].f
			local spellKnown = Necrosis.IsSpellKnown(v.high_of) -- in spell book

			menuVariable = Necrosis:CreateMenuItem(v)
			local hiddenByUser = spellKnown and NecrosisConfig.CurseShow and NecrosisConfig.CurseShow[index] == false
			if menuVariable and not hiddenByUser and (spellKnown or not NecrosisConfig.HideUnlearned) then
				if not spellKnown then
					-- Griser et désactiver pour sort non appris
					menuVariable:SetAttribute("type1", nil)
					menuVariable:SetAttribute("spell1", nil)
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(true)
					end
					-- Create a blocking texture to hide highlight on hover
					if not menuVariable._blockTexture then
						menuVariable._blockTexture = menuVariable:CreateTexture(nil, "HIGHLIGHT")
						menuVariable._blockTexture:SetAllPoints(menuVariable)
						menuVariable._blockTexture:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background")
						menuVariable._blockTexture:SetColorTexture(0.08, 0.08, 0.08, 0.3)
					end
					menuVariable:EnableMouse(false)  -- Disable mouse interaction for grayed buttons
					menuVariable.spellUnknown = true
				else
					-- Restaurer si le sort a été appris depuis le dernier rebuild
					if menuVariable:GetNormalTexture() then
						menuVariable:GetNormalTexture():SetDesaturated(false)
					end
					-- Remove blocking texture
					if menuVariable._blockTexture then
						menuVariable._blockTexture:Hide()
					end
					menuVariable:EnableMouse(true)  -- Re-enable mouse for learned spells
					menuVariable.spellUnknown = false
				end
				menuVariable:ClearAllPoints()
				menuVariable:SetPoint(
					"CENTER", prior_button, "CENTER",
					NecrosisConfig.CurseMenuPos.direction * NecrosisConfig.CurseMenuPos.x * MenuStep("Curse"),
					NecrosisConfig.CurseMenuPos.y * MenuStep("Curse")
				)
				prior_button = f -- anchor the next button
				Local.Menu.Curse:insert(menuVariable)
			end
		end
		-- Display the curse menu button on the sphere || Maintenant que tous les boutons de curse sont placés les uns à côté des autres, on affiche les disponibles
		if Local.Menu.Curse and Local.Menu.Curse[1] then
			local f = _G[Necrosis.Warlock_Buttons.curses.f]
			local fs = Necrosis.Warlock_Buttons.curses.f
			Local.Menu.Curse[1]:ClearAllPoints()
			Local.Menu.Curse[1]:SetPoint(
				"CENTER", f, "CENTER",
				NecrosisConfig.CurseMenuPos.direction * NecrosisConfig.CurseMenuPos.x * 32 + NecrosisConfig.CurseMenuDecalage.x,
				NecrosisConfig.CurseMenuPos.y * 32 + NecrosisConfig.CurseMenuDecalage.y
			)
			-- Secure the menu || Maintenant on sécurise le menu, et on y associe nos nouveaux boutons
			for i = 1, #Local.Menu.Curse, 1 do
				Local.Menu.Curse[i]:SetParent(f)
				-- Simplified for Forever Beta 160001 - menu stays open for user to click
				-- No complex state management needed
				if NecrosisConfig.BlockedMenu or not NecrosisConfig.ClosingMenu then
					f:UnwrapScript(Local.Menu.Curse[i], "OnClick")
				end
			end
			Necrosis:MenuAttribute(fs)
			Necrosis:CurseSpellAttribute()
		end
	end

	-- Always keep menus Open (if enabled) || On bloque le menu en position ouverte si configuré
	if NecrosisConfig.BlockedMenu then
		local s = "Bloque"
		SetState(_G[Necrosis.Warlock_Buttons.buffs.f], s)
		SetState(_G[Necrosis.Warlock_Buttons.pets.f], s)
		SetState(_G[Necrosis.Warlock_Buttons.curses.f], s)
	end
end

-- Update grayed state of menu buttons based on current spell knowledge
-- Called when spells change (SPELLS_CHANGED, LEARNED_SPELL_IN_TAB events)
function Necrosis:UpdateMenuSaturation()
	-- Update buffs menu
	if Local.Menu.Buff then
		for i = 1, #Local.Menu.Buff do
			local btn = Local.Menu.Buff[i]
			if btn then
				local spellList = Necrosis.Warlock_Lists.buffs[i]
				if btn.high_of then spellList = {high_of = btn.high_of} end
				if spellList then
					local spellKnown = Necrosis.IsSpellKnown(spellList.high_of)
					if not spellKnown then
						btn:SetAttribute("type1", nil)
						btn:SetAttribute("spell1", nil)
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(true)
						end
						btn:EnableMouse(false)
						btn.spellUnknown = true
					else
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(false)
						end
						btn:EnableMouse(true)
						btn.spellUnknown = false
						-- Re-establish spell attributes for learned spells
						Necrosis:SetBuffSpellAttribute()
					end
				end
			end
		end
	end

	-- Update pets menu
	if Local.Menu.Pet then
		for i = 1, #Local.Menu.Pet do
			local btn = Local.Menu.Pet[i]
			if btn then
				local spellList = Necrosis.Warlock_Lists.pets[i]
				if btn.high_of then spellList = {high_of = btn.high_of} end
				if spellList then
					local spellKnown = Necrosis.IsSpellKnown(spellList.high_of)
					if not spellKnown then
						btn:SetAttribute("type1", nil)
						btn:SetAttribute("spell1", nil)
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(true)
						end
						btn:EnableMouse(false)
						btn.spellUnknown = true
					else
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(false)
						end
						btn:EnableMouse(true)
						btn.spellUnknown = false
						-- Re-establish spell attributes for learned spells
						Necrosis:PetSpellAttribute()
					end
				end
			end
		end
	end

	-- Update curses menu
	if Local.Menu.Curse then
		for i = 1, #Local.Menu.Curse do
			local btn = Local.Menu.Curse[i]
			if btn then
				local spellList = Necrosis.Warlock_Lists.curses[i]
				if btn.high_of then spellList = {high_of = btn.high_of} end
				if spellList then
					local spellKnown = Necrosis.IsSpellKnown(spellList.high_of)
					if not spellKnown then
						btn:SetAttribute("type1", nil)
						btn:SetAttribute("spell1", nil)
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(true)
						end
						btn:EnableMouse(false)
						btn.spellUnknown = true
					else
						if btn:GetNormalTexture() then
							btn:GetNormalTexture():SetDesaturated(false)
						end
						btn:EnableMouse(true)
						btn.spellUnknown = false
						-- Re-establish spell attributes for learned spells
						Necrosis:CurseSpellAttribute()
					end
				end
			end
		end
	end
end

-- Reset Necrosis to default position || Fonction pour ramener tout au centre de l'écran
function Necrosis:Recall()
	for i,v in pairs(Necrosis.Warlock_Lists.recall) do
		local f = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
		f:ClearAllPoints()
		f:SetPoint("CENTER", "UIParent", "CENTER", v.x, v.y)
		if v.show then
			f:Show()
		else
			f:Hide()
		end
		Necrosis:OnDragStop(f)
	end
end
function Necrosis:Redraw()
	for i,v in pairs(Necrosis.Warlock_Lists.recall) do
		local f = _G[Necrosis.Warlock_Buttons[v.f_ptr].f]
		
		if v.show then
			f:Show()
		else
			f:Hide()
		end
		Necrosis:OnDragStop(f)
	end
end


function Necrosis:SetOfxy(menu)
	-- ClearAllPoints/SetPoint on the secure menu buttons are forbidden in combat (options page opened or a slider
	-- moved during a fight): remember which menu and replay when combat ends (issue #46)
	-- Interdit en combat sur les boutons de menu sécurisés : on mémorise et on rejoue à la sortie de combat.
	if InCombatLockdown() then
		Local.OfxyPending = Local.OfxyPending or {}
		Local.OfxyPending[menu] = true
		return
	end
	local fb = _G[Necrosis.Warlock_Buttons.buffs.f]
	local fp = _G[Necrosis.Warlock_Buttons.pets.f]
	local fc = _G[Necrosis.Warlock_Buttons.curses.f]
	if menu == "Buff" and Local.Menu.Buff and Local.Menu.Buff[1] and fb and NecrosisConfig.BuffMenuPos and NecrosisConfig.BuffMenuDecalage then
		Local.Menu.Buff[1]:ClearAllPoints()
		Local.Menu.Buff[1]:SetPoint(
			"CENTER", fb, "CENTER",
			NecrosisConfig.BuffMenuPos.direction * NecrosisConfig.BuffMenuPos.x * 32 + NecrosisConfig.BuffMenuDecalage.x,
			NecrosisConfig.BuffMenuPos.y * 32 + NecrosisConfig.BuffMenuDecalage.y
		)
	elseif menu == "Pet" and fp and Local.Menu.Pet and Local.Menu.Pet[1] and NecrosisConfig.PetMenuPos and NecrosisConfig.PetMenuDecalage then
		Local.Menu.Pet[1]:ClearAllPoints()
		Local.Menu.Pet[1]:SetPoint(
			"CENTER", fp, "CENTER",
			NecrosisConfig.PetMenuPos.direction * NecrosisConfig.PetMenuPos.x * 32 + NecrosisConfig.PetMenuDecalage.x,
			NecrosisConfig.PetMenuPos.y * 32 + NecrosisConfig.PetMenuDecalage.y
		)
	elseif menu == "Curse" and Local.Menu.Curse and Local.Menu.Curse[1] and fc and NecrosisConfig.CurseMenuPos and NecrosisConfig.CurseMenuDecalage then
		Local.Menu.Curse[1]:ClearAllPoints()
		Local.Menu.Curse[1]:SetPoint(
			"CENTER", fc, "CENTER",
			NecrosisConfig.CurseMenuPos.direction * NecrosisConfig.CurseMenuPos.x * 32 + NecrosisConfig.CurseMenuDecalage.x,
			NecrosisConfig.CurseMenuPos.y * 32 + NecrosisConfig.CurseMenuDecalage.y
		)
	end

	local list, pos = Local.Menu[menu], NecrosisConfig[menu.."MenuPos"]
	if list and pos then
		local step = MenuStep(menu)
		for index = 2, #list do
			list[index]:ClearAllPoints()
			list[index]:SetPoint("CENTER", list[index - 1], "CENTER", pos.direction * pos.x * step, pos.y * step)
		end
	end
end

-- This function fixes a problem with the Blizzard API "GetCompanionInfo", which will return a different name for some mounts in the game.
-- Example: the bronze drake (spell 59569)
--      -> GetCompanionInfo will return this as "Bronze Drake Mount" (wrong)
--      -> GetSpellInfo will return this as "Bronze Drake" (correct)
function Necrosis:GetCompanionInfo(type, id)
	local creatureID, creatureName, creatureSpellID, icon, issummoned = GetCompanionInfo(type, id)

	if creatureSpellID then
		-- Get the correct (localised) name
		creatureName = GetSpellInfo(creatureSpellID)
	end

	--print (creatureID, creatureName, creatureSpellID, icon, issummoned)
	return creatureID, creatureName, creatureSpellID, icon, issummoned
end

-- Display the timers on the left or right || Fonction permettant le renversement des timers sur la gauche / la droite
function Necrosis:SymetrieTimer(bool)
	local num
	if bool then
		NecrosisConfig.SpellTimerPos = -1
		NecrosisConfig.SpellTimerJust = "RIGHT"
		num = 1
		while _G["NecrosisTimerFrame"..num.."OutText"] do
			_G["NecrosisTimerFrame"..num.."OutText"]:ClearAllPoints()
			_G["NecrosisTimerFrame"..num.."OutText"]:SetPoint(
				"RIGHT",
				_G["NecrosisTimerFrame"..num],
				"LEFT",
				-5, 1
			)
			_G["NecrosisTimerFrame"..num.."OutText"]:SetJustifyH("RIGHT")
			num = num + 1
		end
	else
		NecrosisConfig.SpellTimerPos = 1
		NecrosisConfig.SpellTimerJust = "LEFT"
		num = 1
		while _G["NecrosisTimerFrame"..num.."OutText"] do
			_G["NecrosisTimerFrame"..num.."OutText"]:ClearAllPoints()
			_G["NecrosisTimerFrame"..num.."OutText"]:SetPoint(
				"LEFT",
				_G["NecrosisTimerFrame"..num],
				"RIGHT",
				5, 1
			)
			_G["NecrosisTimerFrame"..num.."OutText"]:SetJustifyH("LEFT")
			num = num + 1
		end
	end

	local ft = _G[Necrosis.Warlock_Buttons.timer.f]
	if _G["NecrosisTimerFrame0"] then
		NecrosisTimerFrame0:ClearAllPoints()
		NecrosisTimerFrame0:SetPoint(
			NecrosisConfig.SpellTimerJust,
			ft,
			"CENTER",
			NecrosisConfig.SpellTimerPos * 20, 0
		)
	end
	if _G["NecrosisListSpells"] then
		NecrosisListSpells:ClearAllPoints()
		NecrosisListSpells:SetJustifyH(NecrosisConfig.SpellTimerJust)
		NecrosisListSpells:SetPoint(
			"TOP"..NecrosisConfig.SpellTimerJust,
			ft,
			"CENTER",
			NecrosisConfig.SpellTimerPos * 23, 10
		)
	end
end
--TBC Add : Delete shards out of stock
function Necrosis:DeleteShards()
	-- Destroys the shards above NecrosisConfig.DestroyCount (default 32). It only works from a player click
	-- (DeleteCursorItem needs a hardware event), see the Destroy Shards button. Issue #46.
	-- Détruit les fragments au-delà de DestroyCount ; ne fonctionne que depuis un clic du joueur.
	local limit = math.floor(NecrosisConfig.DestroyCount or 32)
	local shardID = Necrosis.Warlock_Lists.reagents.soul_shard.id
	Local.Soulshard.Count = GetItemCount(shardID)
	local remaining = Local.Soulshard.Count - limit
	if remaining <= 0 then return end

	for container = 0, NUM_BAG_SLOTS, 1 do
		-- a soul bag only holds shards: skip it, the shards in it are kept || un sac d'âmes est ignoré
		local numSlots = Local.BagIsSoulPouch[container] and 0 or C_Container.GetContainerNumSlots(container)
		for slot = 1, numSlots, 1 do
			if remaining <= 0 then return end
			local itemLink = C_Container.GetContainerItemLink(container, slot)
			-- ParseItemLink returns two values: keep the first only, tonumber would take the 2nd as a base
			if itemLink and tonumber((Necrosis.Utils.ParseItemLink(itemLink))) == shardID then
				C_Container.PickupContainerItem(container, slot)
				local infoType, info1 = GetCursorInfo()
				if CursorHasItem() and infoType == "item" and tonumber(info1) == shardID then
					DeleteCursorItem()
					remaining = remaining - 1
				end
				ClearCursor()
			end
		end
	end
	Local.Soulshard.Count = GetItemCount(shardID)
end

-- Function to get Soulstone item cooldown info || Fonction pour obtenir les infos de cooldown de la pierre d'âme
function Necrosis:GetSoulstoneItemCooldown()
	if Local.Stone.Soul.Location[1] and Local.Stone.Soul.Location[2] then
		local startTime, duration, isEnabled = ItemCooldown(Local.Stone.Soul.Location[1], Local.Stone.Soul.Location[2])
		return startTime, duration, isEnabled
	end
	return 0, 0, false
end

-- Function to get Healthstone item cooldown info || Fonction pour obtenir les infos de cooldown de la pierre de soin
function Necrosis:GetHealthstoneItemCooldown()
	if Local.Stone.Health.Location[1] and Local.Stone.Health.Location[2] then
		local startTime, duration, isEnabled = ItemCooldown(Local.Stone.Health.Location[1], Local.Stone.Health.Location[2])
		return startTime, duration, isEnabled
	end
	return 0, 0, false
end

-- CRITICAL: Mark addon as ready to process events
-- This is called from Initialize_retail.lua hook
function Necrosis:EnableEventProcessing()
	Local.InWorld = true
end

-- Issue #46: after a skin change, redraw the sphere texture and the center text from the current state
-- (shard count / timer). Skin_Click (shared Options-Sphere_retail.lua) only paints Shard0 and leaves the cache stale.
-- Forever : après un changement de skin, on redessine texture + texte central depuis l'état courant.
function Necrosis:RefreshSphereSkin()
	Local.LastSphereSkin = "Aucune" -- invalidate the cached skin so the next draw is not skipped
	Necrosis:BagExplore()
end

if Necrosis.Skin_Click then
	hooksecurefunc(Necrosis, "Skin_Click", function()
		Necrosis:RefreshSphereSkin()
	end)
end

-- Issue #46: the Enslave/Banish alert buttons were "hidden" with SetAlpha(0) only, so their invisible
-- 40x40 areas still caught hover/clicks. The mouse now follows the alpha (alpha 0 = no mouse), whoever sets it:
-- this file or the options page that shows the buttons so they can be dragged. These are secure frames:
-- EnableMouse is not allowed in combat, so the change is applied at the next target change out of combat.
-- Forever : zones invisibles Asservir/Bannir -> la souris suit l'alpha (report si en combat).
local function AlertButtons()
	return _G["NecrosisCreatureAlertButton_demon"], _G["NecrosisCreatureAlertButton_elemental"]
end

local function ApplyMouse(btn)
	if btn and not InCombatLockdown() then
		btn:EnableMouse(btn:GetAlpha() > 0)
	end
end

-- Accent/case-insensitive creature type comparison (Elementaire / Elémentaire / Élémentaire) || Comparaison sans accents ni casse
local ACCENTS = {["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",["É"]="e",["È"]="e",["Ê"]="e",["à"]="a",["â"]="a",["ä"]="a",["ô"]="o",["ö"]="o",["î"]="i",["ï"]="i",["û"]="u",["ü"]="u",["ù"]="u",["ç"]="c",["ñ"]="n",["ó"]="o",["á"]="a",["í"]="i",["ú"]="u",["Ö"]="o",["Ü"]="u",["Ä"]="a"}
local function NormType(t)
	if type(t) ~= "string" then return nil end
	return (t:gsub("[\195][\128-\191]", ACCENTS):lower())
end
function Necrosis.SameCreatureType(a, b)
	local na, nb = NormType(a), NormType(b)
	return na ~= nil and na == nb
end

-- Creature types as the CLIENT returns them (UnitCreatureType follows the game language, not the addon language,
-- which can be forced to English) || Types de creature dans la langue du client (independante de la langue forcee de l'addon)
local CLIENT_TYPES = {
	enUS = {Demon="Demon", Elemental="Elemental", Undead="Undead"},
	frFR = {Demon="Démon", Elemental="Élémentaire", Undead="Mort-vivant"},
	deDE = {Demon="Dämon", Elemental="Elementar", Undead="Untoter"},
	esES = {Demon="Demonio", Elemental="Elemental", Undead="No-muerto"},
	esMX = {Demon="Demonio", Elemental="Elemental", Undead="No-muerto"},
	itIT = {Demon="Demone", Elemental="Elementale", Undead="Non Morto"},
	ptBR = {Demon="Demônio", Elemental="Elemental", Undead="Morto-vivo"},
	ruRU = {Demon="Демон", Elemental="Элементаль", Undead="Нежить"},
	koKR = {Demon="악마", Elemental="정령", Undead="언데드"},
	zhCN = {Demon="恶魔", Elemental="元素生物", Undead="亡灵"},
	zhTW = {Demon="惡魔", Elemental="元素生物", Undead="不死族"},
}
function Necrosis.IsTargetType(targetType, key)
	if Necrosis.SameCreatureType(targetType, Necrosis.Unit and Necrosis.Unit[key]) then return true end
	-- GetLocale() is overridden when English is forced (PreLocales.lua): try every language instead || GetLocale() est surcharge si l'anglais est force : on essaie toutes les langues
	for _, set in pairs(CLIENT_TYPES) do
		if Necrosis.SameCreatureType(targetType, set[key]) then return true end
	end
	return false
end

-- Creature type is a secret value in instances: guess it from spell target validity.
-- A targeted spell reports nil range when the target is not a valid one (Enslave = demons only, Banish = demons + elementals).
-- Returns a localized type string (matching Necrosis.Unit) or nil.
function Necrosis.GuessTargetType(unit, knowsEnslave, knowsBanish)
	local function valid(usage)
		local name = Necrosis.GetSpellName(usage)
		if not name then return false end
		local ok, r
		if C_Spell and C_Spell.IsSpellInRange then
			ok, r = pcall(C_Spell.IsSpellInRange, name, unit)
		elseif IsSpellInRange then
			ok, r = pcall(IsSpellInRange, name, unit)
		end
		if not ok or r == nil or IsSecret(r) then return false end
		return true
	end
	if knowsEnslave and valid("enslave") then return Necrosis.Unit and Necrosis.Unit.Demon end
	if knowsBanish and valid("banish") then return Necrosis.Unit and Necrosis.Unit.Elemental end
	return nil
end

-- /necalert : diagnostic of the Banish/Enslave alert buttons || diagnostic des boutons d'alerte
SLASH_NECALERT1 = "/necalert"
SlashCmdList["NECALERT"] = function()
	local t = UnitCreatureType("target")
	if IsSecret(t) then t = "<secret>" end
	local d, e = AlertButtons()
	print("|cffff8800Necrosis alert|r CreatureAlert=", tostring(NecrosisConfig.CreatureAlert),
		"canAttack=", tostring(UnitCanAttack("player","target")), "type=", tostring(t),
		"unit.Elemental=", tostring(Necrosis.Unit.Elemental),
		"same=", tostring(Necrosis.IsTargetType(t, "Elemental")),
		"knowsBanish=", tostring(Necrosis.IsSpellKnown("banish")),
			"guess=", tostring(Necrosis.GuessTargetType("target", Necrosis.IsSpellKnown("enslave"), Necrosis.IsSpellKnown("banish"))),
		"alpha=", e and e:GetAlpha() or "nil", "shown=", e and tostring(e:IsShown()) or "nil",
		"mouse=", e and tostring(e:IsMouseEnabled()) or "nil")
end

function Necrosis.SetAlertShown(btn, shown)
	if not btn then return end
	btn:SetAlpha(shown and 1 or 0) -- the SetAlpha hook below updates the mouse
end

function Necrosis.ApplyAlertMouse()
	local demon, elemental = AlertButtons()
	ApplyMouse(demon)
	ApplyMouse(elemental)
end

-- Called from PLAYER_LOGIN: hook SetAlpha on both buttons, then sync their initial mouse state
function Necrosis.SyncAlertMouse()
	C_Timer.After(2, function()
		for _, btn in ipairs({AlertButtons()}) do
			if not btn.necrosisAlphaHooked then
				btn.necrosisAlphaHooked = true
				hooksecurefunc(btn, "SetAlpha", function(self) ApplyMouse(self) end)
			end
			ApplyMouse(btn)
		end
	end)
end
