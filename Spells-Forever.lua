--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]
local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

local new, del
do
	local cache = setmetatable({}, {__mode='k'})
	function new(populate, ...)
		local tbl
		local t = next(cache)
		if ( t ) then
			cache[t] = nil
			tbl = t
		else
			tbl = {}
		end
		if ( populate ) then
			local num = select("#", ...)
			if ( populate == "hash" ) then
				assert(math.fmod(num, 2) == 0)
				local key
				for i = 1, num do
					local v = select(i, ...)
					if not ( math.fmod(i, 2) == 0 ) then
						key = v
					else
						tbl[key] = v
						key = nil
					end
				end
			elseif ( populate == "array" ) then
				for i = 1, num do
					local v = select(i, ...)
					table.insert(tbl, i, v)
				end
			end
		end
		return tbl
	end
	function del(t)
		for k in next, t do
			t[k] = nil
		end
		cache[t] = true
	end
end
--[==[ Necrosis tables
Translation items are in Dialog.lua!

This file and Dialog.lua are the two places WoW ids are specified. Then short names, localized names, or passed ids are used.

These include item names and labels set manual and programmatic.
Notes: 
- Translation strings are held via a mix of variables in Dialog and Spells (this file). 
   The rule of thumb is items, labels, and 'dialog' to the player are in Dialog; spell info in Spells
- The code to set them is in Necrosis as part of the initialization code.

There are 4 main tables that form the basis of Necrosis:
- Warlock_Spells
- Warlock_Buttons
- Warlock_Lists
- Warlock_Spell_Use

Note: Spell lists are in this file. This keeps them in one, maintainable place.

::: Warlock_Spells
Specifies all the warlock spells we process (and more).

::: Warlock_Lists
This table hold various lists needed; importantly it specifies the button order and grouping of the Necrosis buttons;
it also holds other lists that are explained in comments inside the table.

::: Warlock_Buttons
Holds the frame information of the Necrosis buttons

::: Warlock_Spell_Use
This table holds ALL the warlock spells listed in Warlock_Spells. Names of some spells are needed even if not known by the warlock.
This table is created on the fly at initialization and rebuilt when spells are learned or changed.
Use IsSpellKnown below to determine if a spell is known / in the spell book.

======
The set of tables allows the highest spells of a type to be gathered and referenced easily using a 'usage' string id, such as "armor".
There is no need to remember spell ids or table indexes.

A group of helper routines are at the bottom of this file to get get spell info, see if a spell is known, and more.
These encapsulates the rather long statements to get data.

Basing the spells on WoW ids and 'usage' allows spell info to be localized automatically without relying on manual translations.
The UsageRank abstracts what highest means and eliminates a lot of hard coding. An example is Demon Skin becoming Demon Armor.

--]==]
--[===[ ::: Add a new spell to existing list
To add a new spell do the following:

Warlock_Spells
- Add the spell by id, including all its levels
- Set the UsageRank and SpellRank manually
- Set Usage to link to lists (Warlock_Lists)
- Set the Type depending on what, if any timer, is needed. 
- Set Length and Cooldown if Timer

Warlock_Buttons
- Create a button entry for the spell
- Set the index (short name) which will be used in Warlock_Lists
- Set Tip for tool tip in Necrosis.lua 
- Set anchor, relative to its
- Set the texture norm; high / push if needed; New files in /UI may need to created

Warlock_Lists
- Determine which list it will be in
- Set f_ptr to the button short name 
- Set high_of the same as Usage in Warlock_Spells

TooltipData (Dialog.lua)
- Add an entry whose index is the same as tip in Warlock_Buttons
- Add a Label entry under index
- Add Text / Text2 / Ritual as needed; these are hard coded into BuildButtonTooltip in Necrosis.lua
   Update localization files for any new strings

Other
- Look at Attributes.lua to see if the right attributes would be set for the new spell.
--]===]

--[===[ ::: Add a new menu
To add a new menu do the following:
- Follow steps to add new spell(s) (above) for the new menu - Warlock_Spells / Warlock_Buttons / TooltipData

Warlock_Buttons
- Create a button entry for the menu
- Set the index (short name) which will be used in Warlok_Lists
- Set f to the frame name to use. This needs to unique across all frames. using Necrosis as a prefix is a good start.
   This is NOT used for any logic, that the names include numbers is a hold over to original coding. 
- Set Tip for tool tip in Necrosis.lua 
- Set anchor, relative to its
- Set the texture norm; high / push if needed; New files in UI may need to be created for graphics
- Set menu so any special logic can be added
   Check other menu values to see where the logic needs to be, especially XML.lua

Warlock_Lists: 
- Add an entry to "on_sphere" for the new menu; set menu to new entry in Warlock_Lists
- Add a entry to hold spells (copy buffs as an example)
- Add an entry for each spell in the menu
- For each spell in the menu - Set f_ptr to the button short name 
- For each spell in the menuSet high_of the same as Usage in Warlock_Spells

Necrosis.TooltipData (Dialog.lua)
- Add an entry whose index is the same as tip for the menu in Warlock_Buttons
- Add a Label entry under index
- Add Text / Text2 / Ritual as needed; these are hard coded into BuildButtonTooltip in Necrosis.lua
   Update localization files for any new strings

Other
- Look at Attributes.lua to see if the right attributes would be set for the new spell buttons and menu button.
   New routines may be needed.
- Look at Local.DefaultConfig- add the new buttons with default positions
- Look at option code in XML folder. Likely new options or check boxes will be needed
--]===]

--========================================================
--[[ Warlock_Spell_Use
Fields
- index is string and are the same values as Usage in Warlock_Spells.

Built on the fly on at initialize / spell change. 
By 'Usage', will contain highest id of each 'Usage' known by the warlock or the 'lowest' if not known
--]]
Necrosis.Warlock_Spell_Use = {} 

--[[ Warlock_Spells
 This table lists the spells used by Necrosis with rank. To Get Ids Use: https://classicdb.ch and GetItemInfo.

 The API to return spell info does NOT return the rank which sucks BIG time so this table will 
 hard code them.
 This is the overall list, the player spell book will also be parsed.
 
Fields:
- The index is the spell ID. GetSpellInfo is used to pull the localized name. 
- SpellRank: The spell rank was added by hand based on the spell id. NOTE: The rank returned by GetSpellInfo is always nil... 
- UsageRank: allows spells of different names to ranked appropriately. Creating health stones and demon skin / armor 
- Usage: is the link to the other tables.
- Timer: true / false whether a timer is desired
Note: As of 7.2, some timers were made selectable (optional) by users. They are in the config / saved variables
- Length / Cooldown / Group are used to create timers
Added fields by code:
- Name: localized spell name from GetSpellBookItemName
- Rank: localized spell rank from GetSpellBookItemName
- CastName: made from <Name>(<Rank>)
- Mana: Cost from GetSpellPowerCost
- InSpellBook: true if found in the player spell book

Notes:
- Created stones are looked for by localized name. The name does NOT include the rank / quality of the stone.
  The stone ids & links are provided but may not be used in the code

Timers:
Spell timers have different aspects:
- Cool down: Can NOT be canceled
- Duration - Buff: Can be canceled manually or by losing aura
- Duration - Spell: Can be canceled by losing aura or dropping out of combat
- Removal - casting: When cast what needs to be removed?
   - Always remove a timer with same Usage AND same target
- Removal - aura:
   - Always remove a timer with same Usage AND same target
   - This will handle curses (one per target)

Notes:
- Banish could be treated as spell or buff duration. WoW calls it a buff.
- For cross spell interaction such as curses (one per target)
  rely on events to remove the spell by name (SPELL_AURA_REMOVED);
  meaning the addon does not have to code this!


--]]
Necrosis.Warlock_Spells = {
--[[
Notes:
- Ritual of Souls (90429) was removed when Mists of Pandaria released
--]]
	-- ::: Summon something
	[5784]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "mounts"}, -- 40 Felsteed  mount
	[23161]	= {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "mounts"}, -- 60 Dreadsteed mount
	
	[688]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "imp", PetId = 416,}, -- Imp || Diablotin
	[697]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "voidwalker", PetId = 1860, reagent = "soul_shard", }, -- Voidwalker || Marcheur Pet-0-4379-0-47-1860-1700179E68
	[712]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "succubus", PetId = 1863, reagent = "soul_shard", }, -- Succubus || Succube
	[713]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "inccubus", PetId = 185313, reagent = "soul_shard", }, -- Inccubus || Inccube
	[691]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "felhunter", PetId = 417, reagent = "soul_shard", }, -- Felhunter
	[30146]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "felguard", PetId = 17252, reagent = "soul_shard", }, -- Felguard
	[366222] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "sayaad", PetId = 203481, reagent = "soul_shard", }, -- Summon Sayaad || Invocation de sayaad
	[334183] = {UsageRank = 2, SpellRank = 1, Timer = false, Usage = "darkglare", PetId = 184031, reagent = "soul_shard", }, -- Summon Darkglare
	[205180] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "darkglare", PetId = 184031, reagent = "soul_shard", }, -- Summon Darkglare (old)
	[264119] = {UsageRank = 2, SpellRank = 1, Timer = false, Usage = "vilefiend", PetId = 135816, reagent = "soul_shard", }, -- Summon Vilefiend
	[1251778] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "vilefiend", PetId = 135816, reagent = "soul_shard", }, -- Summon Vilefiend (old)
	[265187] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "tyrant", PetId = 135002, reagent = "soul_shard", }, -- Summon Demonic Tyrant
	[111898] = {UsageRank = 2, SpellRank = 1, Timer = false, Usage = "felguard", PetId = 17252, reagent = "soul_shard", }, -- Summon Felguard (Grimoire)
	[1276672] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "doomguard", PetId = 11859, reagent = "soul_shard", }, -- Summon Doomguard (new)

	[1122]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "inferno", Length = 5, Cooldown = 3600, }, -- 5852 Inferno || https://classicdb.ch/?spell=1122 -- Infernals https://classic.wowhead.com/spell=23426 Needs research
	[342601] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "rit_of_doom", Length = 0, Cooldown = 3600, }, -- Ritual of Doom (12.0.1 Midnight ID)
	[18540]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "rit_of_doom", Length = 0, Cooldown = 3600, }, -- 11859 Ritual of Doom (Legacy)
	
	-- ::: Stones
	-- Create Soulstone || Création pierre d'âme (MOP version)
	[20707] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- Soulstone, 30 min duration (also the Minor Soulstone use on Forever)


	-- Forever: the Soulstone is an item (Classic ids), created by ranked spells || Forever : pierre d'âme = objet, créée par des sorts à rangs
	[693]	= {UsageRank = 2, SpellRank = 1, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- minor
	[20752]	= {UsageRank = 3, SpellRank = 2, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- lesser
	[20755]	= {UsageRank = 4, SpellRank = 3, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true},
	[20756]	= {UsageRank = 5, SpellRank = 4, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- greater
	[20757]	= {UsageRank = 6, SpellRank = 5, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- major
	[47884]	= {UsageRank = 7, SpellRank = 6, Timer = true, Usage = "soulstone", Length = 1800, Cooldown = 0, Buff = false, RestoreBuff = true}, -- master

	-- Create Healthstone || Création pierre de soin (MOP version)
	-- Forever: the Healthstone is an item (Classic ids), created by ranked spells || Forever : pierre de soin = objet, créée par des sorts à rangs
	[6201]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "healthstone",}, -- minor
	[6202]	= {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "healthstone",}, -- lesser
	[5699]	= {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "healthstone",},
	[11729]	= {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "healthstone",}, -- greater
	[11730]	= {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "healthstone",}, -- major
	[27230]	= {UsageRank = 6, SpellRank = 6, Timer = false, Usage = "healthstone",},
	[47871]	= {UsageRank = 7, SpellRank = 7, Timer = false, Usage = "healthstone",},
	[47878]	= {UsageRank = 8, SpellRank = 8, Timer = false, Usage = "healthstone",},

	-- Spellstone & Firestone do NOT exist in MOP (removed before Cataclysm)
	-- These spells are commented out for reference only
	-- A1/A3 audit : Spellstone existe sur Forever (Classic) : Create Spellstone
	[2362]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	[17727]	= {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	[17728]	= {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	[28172]	= {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	[47886]	= {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	[47888]	= {UsageRank = 6, SpellRank = 6, Timer = false, Usage = "spellstone", Length = 60, Cooldown = 180,},
	-- fin

	-- A1/A3 audit : Firestone existe sur Forever (Classic) : Create Firestone
	[6366]  = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "firestone",},
	[17951] = {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "firestone",},
	[17952] = {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "firestone",},
	[17953] = {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "firestone",},
	[27250] = {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "firestone",},
	[60219] = {UsageRank = 6, SpellRank = 6, Timer = false, Usage = "firestone",},
	[60220] = {UsageRank = 7, SpellRank = 7, Timer = false, Usage = "firestone",},
	-- fin
	
	-- ::: Buffs
	-- Demon Armor/Skin do NOT exist as castable buffs in MOP (became passive)
	-- Demon Armor (Passive in MOP)
	[687]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, -- Demon Skin || Peau de démon
	[696]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[706]	= {UsageRank = 3, SpellRank = 1, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, -- Demon Armor || Armure démoniaque
	[1086]	= {UsageRank = 4, SpellRank = 2, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[11733] = {UsageRank = 5, SpellRank = 3, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[11734] = {UsageRank = 6, SpellRank = 4, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[11735] = {UsageRank = 7, SpellRank = 5, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[27260] = {UsageRank = 8, SpellRank = 6, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[47793] = {UsageRank = 9, SpellRank = 7, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
	[47889] = {UsageRank = 10, SpellRank = 8, Timer = false, Usage = "armor", Length = 1800, Buff = true, SelfOnly = true, }, --
 	
	-- Fel Armor does NOT exist in MOP (became passive or removed)
	-- Fel Armor (Passive in MOP)
	[403619]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "fel_armor", Length = 1800, Buff = true, SelfOnly = true, }, -- Fel Armor || Gangrarmure
	--
	[5697]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "breath", Length = 600, Buff = true, DefaultSelf = true, }, -- Unending Breath || Respiration interminable
	[126]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "eye", Length = 45, Buff = true, SelfOnly = true, }, -- Eye of Kilrogg
	[698]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "summoning", Length = 600, Buff = true, }, -- Ritual of Summoning || Rituel d'invocation

	-- Create Soulwell in 12.0.1 Midnight (was Ritual of Souls in older versions)
	[29893]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "Ritual_of_Souls", Length = 600, Buff = true, }, -- Create Soulwell (12.0.1 name) || Rituel des âmes

	-- Dark Pact (Sombre pacte) - 20 sec buff, 60 sec cooldown
	[108416] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "dark_pact", Length = 20, Cooldown = 60, Buff = false, }, -- Sombre pacte

	-- Soul Link does NOT exist in Midnight (removed)
	-- A1/A3 audit : Soul Link existe sur Forever (Classic)
	[19028] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "link", Buff = true, SelfOnly = true, }, -- Soul Link || Lien spirituel
	-- fin

	-- Shadow Pact (replaced Shadow Ward in Midnight)
	[108416]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "dark_pact", Length = 30, Buff = true, }, -- Shadow Pact || Sombre Pact

	-- Old Shadow Ward ranks (removed in Midnight)
	-- A1 : Forever est un client Classic, Shadow Ward existe (6229 verifie en jeu, 20/11/2026)
	[6229]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "ward", Length = 30, Buff = true, }, -- Shadow Ward (Old ID)
	[11739] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "ward", Length = 30, Buff = true, }, --
	[11740] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "ward", Length = 30, Buff = true, }, --
	[28610] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "ward", Length = 30, Buff = true, }, --
	--[[ Rangs WotLK : 47890 / 47891 n'existent pas sur ce client
	[47890] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "ward", Length = 30, Buff = true, }, -- WOLTK
	[47891] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "ward", Length = 30, Buff = true, }, --
	]]
		
	[1098] 	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "enslave", Length = 300, Buff = false, }, -- Enslave Demon
	[11725] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "enslave", Length = 300, Buff = false, }, -- 
	[11726] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "enslave", Length = 300, Buff = false, }, --  
	[61191] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "enslave", Length = 300, Buff = false, }, --  
	
	[710]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "banish", Length = 30, Buff = false, }, -- Banish (Retail 12.0: now a single talent)  
	[18647] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "banish", Length = 30, Buff = false, }, -- Banish R2 (verifie en jeu)

	-- Detect Invisibility does NOT exist in Midnight (removed in patch 4.0.1)
	-- A1 : existe sur le client Forever (132, 2970, 11743 verifies en jeu)
	[132]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "invisible", Length = 600, Buff = true, }, -- 26 || Detect Invisibility
	[2970]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "invisible", Length = 600, Buff = true, }, -- 38
	[11743]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "invisible", Length = 600, Buff = true, }, -- 50
	
	-- ::: Curses
	[702]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "weakness", Length = 120, }, -- Curse of Weakness || Malédiction Faiblesse 
	[1108]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "weakness", Length = 120, }, --  
	[6205]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "weakness", Length = 120, }, --  
	[7646]	= {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "weakness", Length = 120, }, --  
	[11707] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "weakness", Length = 120, }, --  
	[11708] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "weakness", Length = 120, }, -- 
	[27224] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "weakness", Length = 120, }, -- TBC
	[30909] = {UsageRank = 8, SpellRank = 8, Timer = true, Usage = "weakness", Length = 120, }, --
	[50511] = {UsageRank = 9, SpellRank = 9, Timer = true, Usage = "weakness", Length = 120, }, -- WOLTK	

	
	[980]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "agony", Length = 24, }, -- Curse of Agony || Malédiction Agonie 
	[1014]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "agony", Length = 24, }, --  
	[6217]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "agony", Length = 24, }, --  
	[11711] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "agony", Length = 24, }, --  
	[11712] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "agony", Length = 24, }, --  
	[11713] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "agony", Length = 24, }, --  
	[27218] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "agony", Length = 24, }, --
	[47863] = {UsageRank = 8, SpellRank = 8, Timer = true, Usage = "agony", Length = 24, }, -- 
	[47864] = {UsageRank = 9, SpellRank = 9, Timer = true, Usage = "agony", Length = 24, }, -- 	
	
	[1714]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "tongues", Length = 30, }, -- Curse of Tongues || Malédiction Langage 
	[11719] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "tongues", Length = 30, }, --

	[334275] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "exhaustion", Length = 12, }, -- Curse of Exhaustion (Midnight 12.0.1 new ID)
	[18223] = {UsageRank = 2, SpellRank = 1, Timer = true, Usage = "exhaustion", Length = 12, }, -- Curse of Exhaustion (Old ID)

	-- A2 : sur Forever, la Malediction des elements a de nouveaux IDs (Wowhead Forever, 20/11/2026)
	[440892]  = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "elements", Length = 300, }, -- Curse of the Elements R1 (niv. 20)
	[1311676] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "elements", Length = 300, }, -- R2 (niv. 30)
	[1311677] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "elements", Length = 300, }, -- R3 (niv. 40)
	[1311680] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "elements", Length = 300, }, -- R4 (niv. 50)
	-- Anciens IDs (1490, 11721, 11722, 27228, 44332, 47865) : inexistants sur ce client
	
	--[17862]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "shadow", Length = 300, }, -- Curse of Shadow 
	--[17937] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "shadow", Length = 300, }, --  

	[603]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "doom", Length = 60, Cooldown = 60,}, -- Curse of Doom || Malédiction funeste (removed in WoW 12.0)
	[30910]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "doom", Length = 60, Cooldown = 60,},
	[47867]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "doom", Length = 60, Cooldown = 60,}, -- r3:  https://www.wowhead.com/wotlk/spell=47867/curse-of-doom


	-- Calvaire (Wrack) : nouveau sort Forever, canalise Ombre 6 s (Wowhead 1316697). Timer seulement, pas de bouton.
	[1316697] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "wrack", Length = 6, },
	[704]	= {UsageRank = 1, SpellRank = 1 , Timer = true, Usage = "recklessness", Length = 120, }, -- Curse of Recklessness - removed in patch 3.1 || Malédiction Témérité || 
	[7658]	= {UsageRank = 2, SpellRank = 2 , Timer = true, Usage = "recklessness", Length = 120, }, --  
	[7659]	= {UsageRank = 3, SpellRank = 3 , Timer = true, Usage = "recklessness", Length = 120, }, -- 
	[11717] = {UsageRank = 4, SpellRank = 4 , Timer = true, Usage = "recklessness", Length = 120, }, -- 
	[27226] = {UsageRank = 5, SpellRank = 5 , Timer = true, Usage = "recklessness", Length = 120, }, --

	[445468] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "wither", Length = 12, }, -- Wither (Retail 12.0 PTR)

	[172]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "corruption", Length = 12, }, -- Corruption (Mainline only) 
	[6222]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "corruption", Length = 15, }, --  
	[6223]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "corruption", Length = 18, }, --  
	[7648]	= {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "corruption", Length = 18, }, --  
	[11671] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "corruption", Length = 18, }, --  
	[11672] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "corruption", Length = 18, }, --  
	[25311] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "corruption", Length = 18, }, --  
	[27216] = {UsageRank = 8, SpellRank = 8, Timer = true, Usage = "corruption", Length = 18, }, --
	[47812] = {UsageRank = 9, SpellRank = 9, Timer = true, Usage = "corruption", Length = 18, }, --
	[47813] = {UsageRank = 10, SpellRank = 10, Timer = true, Usage = "corruption", Length = 18, }, --
	
	[30108]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "unstable_affliction", Length = 18, }, -- Affliction instable 
	[30404]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "unstable_affliction", Length = 15, }, --  
	[30405]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "unstable_affliction", Length = 18, }, --  
	[47841]	= {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "unstable_affliction", Length = 18, }, --  
	[47843]	= {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "unstable_affliction", Length = 18, }, --  	
	
	-- Haunt changed ID in Midnight (was 59161 in MOP, now 48181)
	[48181] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "haunt", Length = 18, }, -- Haunt (Midnight 12.0 - Affliction)

	-- Old Haunt ID (removed in Midnight)
	--[[ Old Haunt ID (no longer exists)
	[59161] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "haunt", Length = 12, }, -- Haunt (Old ID)
	]]
	
	-- ::: Spells
	[348]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "immolate", Length = 15, }, -- Immolate 
	[707]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "immolate", Length = 15, }, --  
	[1094]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "immolate", Length = 15, }, --  
	[2941]	= {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "immolate", Length = 15, }, --  
	[11665] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "immolate", Length = 15, }, --  
	[11667] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "immolate", Length = 15, }, --  
	[11668] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "immolate", Length = 15, }, --  
	[25309] = {UsageRank = 8, SpellRank = 8, Timer = true, Usage = "immolate", Length = 15, }, -- 
	[27215] = {UsageRank = 9, SpellRank = 9, Timer = true, Usage = "immolate", Length = 15, }, -- TBC
	[47810] = {UsageRank = 10, SpellRank = 10, Timer = true, Usage = "immolate", Length = 15, }, -- WOLTK
	[47811] = {UsageRank = 11, SpellRank = 11, Timer = true, Usage = "immolate", Length = 15, }, -- WOLTK	
	
	[5782]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "fear", Length = 10, }, -- Fear 
	[6213]	= {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "fear", Length = 15, }, --  
	[6215]	= {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "fear", Length = 20, }, --
	
	-- Fel Domination does NOT exist in 12.0.1 (replaced by Domination gangrenée which is usage "dark_pact")
	-- A1/A3 audit : Fel Domination existe sur Forever (18708 verifie en jeu)
	[18708] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "domination", Length = 15, Cooldown = 900,}, -- Fel Domination || Domination corrompue
	-- fin
	
	[6353]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "soul_fire", Cooldown = 60,}, -- Soul Fire || Feu de l'âme 
	[17924] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "soul_fire", Cooldown = 60,}, -- 
	[27211] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "soul_fire", Cooldown = 60,}, -- 
	[30545] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "soul_fire", Cooldown = 60,}, --
	[47824] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "soul_fire", Cooldown = 60,}, -- 
	[47825] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "soul_fire", Cooldown = 60,}, --
	
	
	[6789]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "death_coil", Length = 3, Cooldown = 45,}, -- Death Coil (12.0.1)
	[17925] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "death_coil", Length = 3, Cooldown = 180,}, -- R2 (verifie en jeu)
	[17926] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "death_coil", Length = 3, Cooldown = 120,}, -- R3 (verifie en jeu)
	[108396] = {UsageRank = 3, SpellRank = 2, Timer = true, Usage = "death_coil", Length = 3, Cooldown = 180,}, -- Death Coil (alt/legacy)
	
	[17877] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "shadowburn", Cooldown = 15,}, -- Shadowburn || Brûlure de l'ombre 
	[18867] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "shadowburn", Cooldown = 15,}, --  
	[18868] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "shadowburn", Cooldown = 15,}, --  
	[18869] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "shadowburn", Cooldown = 15,}, --  
	[18870] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "shadowburn", Cooldown = 15,}, --  
	[18871] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "shadowburn", Cooldown = 15,}, -- 
	[27263] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "shadowburn", Cooldown = 15,}, -- TBC
	[30546] = {UsageRank = 8, SpellRank = 8, Timer = true, Usage = "shadowburn", Cooldown = 15,}, --
	[47826] = {UsageRank = 9, SpellRank = 9, Timer = true, Usage = "shadowburn", Cooldown = 15,}, -- WLTK
	[47827] = {UsageRank = 10, SpellRank = 10, Timer = true, Usage = "shadowburn", Cooldown = 15,}, -- 	

	
	[17962] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "conflagration"}, -- Conflagration 
	[18930] = {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "conflagration"}, --  
	[18931] = {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "conflagration"}, --  
	[18932] = {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "conflagration"}, -- 
	[27266] = {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "conflagration"}, -- TBC
	
	-- Siphon Life changed ID in Midnight (was 18265 in MOP, now 63106)
	[63106] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "siphon_life", Length = 15, }, -- Siphon Life || Syphon de vie (Midnight 12.0 - Affliction talent)

	-- Old Siphon Life ranks (removed in Midnight)
	-- A1/A3 audit : Siphon Life Classic (18265/18879-18881 verifies en jeu)
	[18265] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "siphon_life", Length = 30, }, -- Siphon Life (Old ID)
	[18879] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "siphon_life", Length = 30, }, --
	[18880] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "siphon_life", Length = 30, }, --
	[18881] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "siphon_life", Length = 30, }, --
	[27264] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "siphon_life", Length = 30, }, --
	[30911] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "siphon_life", Length = 30, }, --
	-- fin

	
	[5484]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "howl", Length = 10, Cooldown = 40}, -- Howl of Terror || Hurlement de terreur 
	[17928] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "howl", Length = 15, Cooldown = 40}, --
	
	[1454]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "life_tap"}, -- Life Tap || Connexion
	[1455]	= {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "life_tap"}, -- 
	[1456]	= {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "life_tap"}, -- 
	[11687] = {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "life_tap"}, -- 
	[11688] = {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "life_tap"}, -- 
	[11689] = {UsageRank = 6, SpellRank = 6, Timer = false, Usage = "life_tap"}, --
	[27222] = {UsageRank = 7, SpellRank = 7, Timer = false, Usage = "life_tap"}, --
	[57946] = {UsageRank = 8, SpellRank = 8, Timer = false, Usage = "life_tap"}, --		
	
	-- Sacrifice Voidwalker does NOT exist in Midnight (removed in Patch 5.0.4)
	-- A1/A3 audit : Sacrifice Voidwalker existe sur Forever (7812, 19438-19443 verifies)
	[7812]	= {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R1- Sacrifice Voidwalker
	[19438] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R2
	[19440] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R3
	[19441] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R4
	[19442] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R5
	[19443] = {UsageRank = 6, SpellRank = 6, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R6
	[27273] = {UsageRank = 7, SpellRank = 7, Timer = true, Usage = "sacrifice_Void", Length = 30,  NeedPet = true,}, -- R7
	-- fin
	
	
	-- Demonic Sacrifice does NOT work in MOP (broken or removed)
	-- A3 : existe sur le client Forever (18788 verifie en jeu)
	[18788] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice", Length = 30,  NeedPet = true,}, -- Demoniac sacrifice

-- buff Demonic Sacrifice

	[18789] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_demonic_Imp", Length = 1800, Buff = true, }, --
	[18790] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_demonic_Voidwalker", Length = 1800, Buff = true, }, -- 
	[18791] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_demonic_Succubus", Length = 1800, Buff = true, }, -- 
	[18792] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_demonic_Felhunter", Length = 1800, Buff = true, }, -- 
	[35701] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "sacrifice_demonic_Felguard", Length = 1800, Buff = true, }, -- 


	
	[686]	= {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "bolt"}, -- Shadow Bolt
	[695]	= {UsageRank = 2, SpellRank = 2, Timer = false, Usage = "bolt"}, -- 
	[705]	= {UsageRank = 3, SpellRank = 3, Timer = false, Usage = "bolt"}, -- 
	[1088]	= {UsageRank = 4, SpellRank = 4, Timer = false, Usage = "bolt"}, -- 
	[1106]	= {UsageRank = 5, SpellRank = 5, Timer = false, Usage = "bolt"}, -- 
	[7641]	= {UsageRank = 6, SpellRank = 6, Timer = false, Usage = "bolt"}, -- 
	[11659] = {UsageRank = 7, SpellRank = 7, Timer = false, Usage = "bolt"}, -- 
	[11660] = {UsageRank = 8, SpellRank = 8, Timer = false, Usage = "bolt"}, -- 
	[11661] = {UsageRank = 9, SpellRank = 9, Timer = false, Usage = "bolt"}, --
	[28307] = {UsageRank = 10, SpellRank = 10, Timer = false, Usage = "bolt"}, --
	[27209] = {UsageRank = 11, SpellRank = 11, Timer = false, Usage = "bolt"}, --
	[47808] = {UsageRank = 12, SpellRank = 12, Timer = false, Usage = "bolt"},
	[47809] = {UsageRank = 13, SpellRank = 13, Timer = false, Usage = "bolt"},
	
	[86121] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "soul_swap"}, -- Soul Swap || Échange d'âme

	[109773] = {UsageRank = 1, SpellRank = 1, Timer = false, Usage = "dark_intent"}, -- Dark Intent || Sombre intention

	-- Drain Soul changed ID in Midnight (was 1120 in MOP, now 198590)
	[198590] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "drain_soul", Length = 5,}, -- Drain Soul (Midnight 12.0 - Affliction)

	-- Old Drain Soul ranks (removed/replaced in Midnight)
	-- A1/A3 audit : Drain Soul Classic (1120, 8288, 8289, 11675 verifies)
	[1120] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "drain_soul", Length = 15,}, -- Ignore Improved Drain Soul (Affliction talent points) - OLD
	[8288] = {UsageRank = 2, SpellRank = 2, Timer = true, Usage = "drain_soul", Length = 15,},
	[8289] = {UsageRank = 3, SpellRank = 3, Timer = true, Usage = "drain_soul", Length = 15,},
	[11675] = {UsageRank = 4, SpellRank = 4, Timer = true, Usage = "drain_soul", Length = 15,},
	[27217] = {UsageRank = 5, SpellRank = 5, Timer = true, Usage = "drain_soul", Length = 15,},
	-- fin
	
	-- ::: Spells from using objects: These are spells we look for to create timers. They are not assigned to buttons.
	-- Blizzard has several ids in the DB for each, not sure which are used for Classic...
	-- However, when capturing the event, only the name will used so pick one of listed ids to get the right localized name
	
	-- Soulstone Resurrection || Résurrection de pierre d'ame
	--[[ When a soul stone is used it could be one of several spells because each gives different health and mana amounts
	The timer is on USING a soul stone, not the stone itself.  
	So use the lowest soul stone 'resurrection' spell the warlock can learn just for the timer.
	Take advantage that the various 'resurrection' spells share the same localized name AND the same cool down time. 
	From the id, WoW knows the health and mana to give if the soul stone is used.
	Note: WoW will only allow one soul stone at a time so we do not have to worry about multiple stones...
	--]]
	-- Soulstone usage results (Cataclysm only - don't exist as castables in MOP)
	-- In MOP there is only one Soulstone spell (20707) for creation - commented out
	--[20707] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "minor_ss_used",   Result = true, Cooldown = 900, Group = 1, }, -- ss_rez
	[20762] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "lesser_ss_used",  Result = true, Cooldown = 1800, Group = 1, }, --
	[20763] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "ss_used",         Result = true, Cooldown = 1800, Group = 1, }, --
	[20764] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "greater_ss_used", Result = true, Cooldown = 1800, Group = 1, }, --
	[20765] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "major_ss_used",   Result = true, Cooldown = 1800, Group = 1, }, --
	--[27239] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "master_ss_used",  Result = true, Cooldown = 900, Group = 1, }, --
	--[47883] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "demonic_ss_used",  Result = true, Cooldown = 900, Group = 1, }, -- 	

	-- Health stone
	-- When a health stone is used it could be one of several spells because each gives different health amounts
	-- These Result spells don't exist as castables in MOP - commented out
	-- A1/A3 audit : Healthstone usage results (Classic)
	[6262] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "minor_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- minor 120
	[6263] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "lesser_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- lesser 250
	[5720] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "hs_used", Result = true, Cooldown = 120, Group = 2, }, -- 500
	[5723] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "greater_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- greater 800
	-- fin
	[11732] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "major_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- major 1200
	--[27235] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "master_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- major 1200
	--[47872] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "demonic_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- major 1200
	--[47875] = {UsageRank = 1, SpellRank = 1, Timer = true, Usage = "fel_hs_used", Result = true, Cooldown = 120, Group = 2, }, -- major 1200

	}

--[[ Warlock_Buttons
Frames for the various buttons created and used.
Does NOT include timers and config!

Fields
- index is the same string used for Usage in Warlock_Spells.
- f: is the frame name to use. The intent is isolate frame names from usage (such as ...Menu1 through ...Menu9).
- tip: the string reference to the tool tip table.
- menu: The menu 'name', exists only if the frame is used as a menu of buttons.
- anchor: where to anchor the tool tip frame relative to the button.
- norm / high / push: holds the textures to use when creating the frame.

Note: Button name - as a string - are in:
- Initialize.lua to prevent a catch-22 to reference them
- Necrosis.lua config / saved variables for proper referencing
- in config /XML routines as part of anonymous functions

The intention is to use the index to reference the frames rather than coding indexes into the names.
This allows a more flexible scheme and should reduce maintenance and impact if WoW Classic changes over time.
--]]
-- Spell ID mapping for button casting
Necrosis.SpellIDMap = {
	breath = 5697,		-- Unending Breath (Retail 12.0)
	invisible = 132,	-- Detect Invisibility (Classic)
	eye = 126,			-- Eye of Kilrogg
	summoning = 698,	-- Ritual of Summoning
	ward = 6229,		-- Shadow Ward (Classic)
	dark_pact = 47891,	-- Shadow Ward (alias used in menu lists)
	banish = 710,		-- Banish
	enslave = 1098,		-- Enslave Demon
	healthstone = 6201,		-- Create Healthstone (Retail 12.0)
	soulstone = 20707,	-- Create Soulstone (Retail 12.0)
	domination = 18708,	-- Fel Domination || Domination corrompue
	agony = 980,		-- Curse of Agony
	weakness = 702,		-- Curse of Weakness
	tongues = 1108,		-- Curse of Tongues
	wither = 445468,	-- Wither (Retail 12.0 PTR)
	corruption = 172,	-- Corruption (Mainline)
	exhaustion = 4511,	-- Curse of Exhaustion
	doom = 460551,		-- Curse of Doom (optional talent in Retail 12.0)
}

Necrosis.Warlock_Buttons = {
	timer 		= {f = "NecrosisSpellTimerButton", tip = "SpellTimer", menu = "Timer", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\SpellTimerButton-Normal",
					high = "Interface\\AddOns\\Necrosis\\UI\\SpellTimerButton-Highlight",
					push = "Interface\\AddOns\\Necrosis\\UI\\SpellTimerButton-Pushed",
					}, --
	main 		= {f = "NecrosisButton", tip = "Main", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Shard",
					}, --

	fire_stone 	= {f = "NecrosisFirestoneButton", tip = "Firestone", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\FirestoneButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\FirestoneButton-03",
					}, --
	spell_stone = {f = "NecrosisSpellstoneButton", tip = "Spellstone", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\SpellstoneButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\SpellstoneButton-03",
					}, --
	health_stone= {f = "NecrosisHealthstoneButton", tip = "Healthstone", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\HealthstoneButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\HealthstoneButton-03",
					}, --
	hearth_stone= {f = "NecrosisHearthstoneButton", tip = "Hearthstone", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\INV_Misc_Rune_01",
					high = "Interface\\AddOns\\Necrosis\\UI\\INV_Misc_Rune_01",
					}, --
	soul_stone 	= {f = "NecrosisSoulstoneButton", tip = "Soulstone", anchor = "ANCHOR_LEFT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\SoulstoneButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\SoulstoneButton-04",
					}, --
	-- Destroy Shards button (ported from the Anniversary version, issue #46): addons may not delete items
	-- automatically any more, so the player does it with a click: right = destroy the shards above the limit,
	-- left = move the shards to the chosen bag, mouse wheel = change the limit (1..36, the Forever bag holds 36).
	-- Bouton de destruction des fragments (version Anniversary) : clic droit = détruit l'excédent, clic gauche = range
	-- dans le sac choisi, molette = règle la limite.
	destroy_shards = {f = "NecrosisDestroyShardsButton", tip = "DestroyShards", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\ShardDestroy-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\ShardDestroy-02",
					func = function(self, arg1)
						local limit = NecrosisConfig.DestroyCount or 32
						if arg1 == "RightButton" then
							Necrosis:DeleteShards()
							Necrosis:BuildButtonTooltip(self)
						elseif arg1 == "LeftButton" then
							-- legacy code: never let it raise a Lua error on click
							pcall(function()
								for i = 1, GetItemCount(Necrosis.Warlock_Lists.reagents.soul_shard.id) do
									Necrosis:SoulshardSwitch(i)
								end
							end)
						elseif arg1 == 1 then
							if limit < 36 then
								NecrosisConfig.DestroyCount = limit + 1
								Necrosis:BuildButtonTooltip(self)
								Necrosis:BagExplore()
							end
						elseif arg1 == -1 then
							if limit > 1 then
								NecrosisConfig.DestroyCount = limit - 1
								Necrosis:BuildButtonTooltip(self)
								Necrosis:BagExplore()
							end
						end
					end,
					},
	mounts 		= {f = "NecrosisMountButton", tip = "Mount",anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\MountButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\MountButton-02",
					}, --

	buffs 		= {f = "NecrosisBuffMenuButton", tip = "BuffMenu", menu = "Buff",
					norm = "Interface\\AddOns\\Necrosis\\UI\\BuffMenuButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\BuffMenuButton-02",
					}, --
	pets 		= {f = "NecrosisPetMenuButton", tip = "PetMenu", menu = "Pet",
					norm = "Interface\\AddOns\\Necrosis\\UI\\PetMenuButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\PetMenuButton-02",
					}, --
	curses 		= {f = "NecrosisCurseMenuButton", tip = "CurseMenu", menu = "Curse",
					norm = "Interface\\AddOns\\Necrosis\\UI\\CurseMenuButton-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\CurseMenuButton-02",
					}, --

	armor 		= {f = "NecrosisBuffMenu01", tip = "Armor", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Armor-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Armor-01",
				  }, --
	
	fel_armor	= {f = "NecrosisBuffMenu02", tip = "FelArmor", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\FelArmor-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\FelArmor-01",
			      }, --
					
	breath 		= {f = "NecrosisBuffMenu10", tip = "Aqua", anchor = "ANCHOR_RIGHT", can_target = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Aqua-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Aqua-02",
					}, --
	invis 		= {f = "NecrosisBuffMenu03", tip = "Invisible", anchor = "ANCHOR_RIGHT", can_target = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Invisible-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Invisible-02",
					}, --
	eye 		= {f = "NecrosisBuffMenu04", tip = "Kilrogg", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Kilrogg-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Kilrogg-02",
					}, --
	summoning 	= {f = "NecrosisBuffMenu05", tip = "TP", anchor = "ANCHOR_RIGHT", can_target = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\TP-RitualOfSummon",
					high = "Interface\\AddOns\\Necrosis\\UI\\TP-RitualOfSummon",
					}, --
	link 		= {f = "NecrosisBuffMenu06", tip = "SoulLink", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\SoulLink-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\SoulLink-02",
					}, --
	ward 		= {f = "NecrosisBuffMenu07", tip = "ShadowProtection", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\ShadowProtection-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\ShadowProtection-02",
					}, --
	renforcement= {f = "NecrosisBuffMenu08", tip = "Renforcement", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Renforcement-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Renforcement-02",
					}, --
	banish 		= {f = "NecrosisBuffMenu09", tip = "Banish", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Banish-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Banish-02",
					}, --

	domination 	= {f = "NecrosisPetMenu01", tip = "Domination", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Domination-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Domination-02",
					}, --
	imp 		= {f = "NecrosisPetMenu02", tip = "Imp", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Imp-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Imp-02",
					}, --
	voidwalker 	= {f = "NecrosisPetMenu03", tip = "Voidwalker", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Voidwalker-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Voidwalker-02",
					}, --
	succubus 	= {f = "NecrosisPetMenu04", tip = "Succubus", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Sayyad-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Sayyad-01",
					}, --
					
	inccubus 	= {f = "NecrosisPetMenu11", tip = "Inccubus", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Inccubus-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Inccubus-02",
					}, --
	felhunter 	= {f = "NecrosisPetMenu05", tip = "Felhunter", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Felhunter-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Felhunter-02",
					}, --
--TBC
	felguard 	= {f = "NecrosisPetMenu10", tip = "Felguard", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\Felguard-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Felguard-02",
					}, --	
					
	inferno 	= {f = "NecrosisPetMenu06", tip = "Infernal", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Infernal-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Infernal-02",
					}, --
	rit_of_doom	= {f = "NecrosisPetMenu07", tip = "Doomguard", anchor = "ANCHOR_RIGHT", 
					norm = "Interface\\AddOns\\Necrosis\\UI\\Doomguard-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Doomguard-02",
					}, --
	enslave 	= {f = "NecrosisPetMenu08", tip = "Enslave", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Enslave-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Enslave-02",
					}, --
	sacrifice 	= {f = "NecrosisPetMenu09", tip = "Sacrifice", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Sacrifice-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Sacrifice-02",
					}, --
	darkglare 	= {f = "NecrosisPetMenu13", tip = "Darkglare", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\regard_noir_button",
					high = "Interface\\AddOns\\Necrosis\\UI\\regard_noir_button",
					}, --
	vilefiend 	= {f = "NecrosisPetMenu14", tip = "Vilefiend", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\demon_abject_button",
					high = "Interface\\AddOns\\Necrosis\\UI\\demon_abject_button",
					}, --
	tyrant 		= {f = "NecrosisPetMenu15", tip = "Tyrant", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\demon_tyran_button",
					high = "Interface\\AddOns\\Necrosis\\UI\\demon_tyran_button",
					}, --
	doomguard 	= {f = "NecrosisPetMenu16", tip = "Doomguard", anchor = "ANCHOR_RIGHT", pet = true,
					norm = "Interface\\AddOns\\Necrosis\\UI\\doomguard_button",
					high = "Interface\\AddOns\\Necrosis\\UI\\doomguard_button",
					}, --
-- CURSE

	weakness 	= {f = "NecrosisCurseMenu01", tip = "Weakness", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Weakness-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Weakness-02",
					}, --
	agony 		= {f = "NecrosisCurseMenu02", tip = "Agony", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Agony-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Agony-02",
					}, --
	tongues 	= {f = "NecrosisCurseMenu03", tip = "Tongues", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Tongues-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Tongues-02",
					}, --
	exhaustion 	= {f = "NecrosisCurseMenu04", tip = "Exhaust", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Exhaust-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Exhaust-02",
					}, --
	elements 	= {f = "NecrosisCurseMenu05", tip = "Elements", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Elements-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Elements-02",
					}, --
	doom 		= {f = "NecrosisCurseMenu06", tip = "Doom", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Doom-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Doom-02",
					}, --
	wither 		= {f = "NecrosisCurseMenu07", tip = "Wither", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\inv_ability_hellcallerwarlock_wither",
					high = "Interface\\AddOns\\Necrosis\\UI\\inv_ability_hellcallerwarlock_wither",
					}, --
	corruption 	= {f = "NecrosisCurseMenu07", tip = "Corruption", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Corruption-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Corruption-02",
					}, --
	recklessness= {f = "NecrosisCurseMenu08", tip = "Reckless", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Reckless-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Reckless-02",
					}, --
	shadow		= {f = "NecrosisCurseMenu09", tip = "Shadow", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Shadow-01",
					high = "Interface\\AddOns\\Necrosis\\UI\\Shadow-02",
					}, --

	trance 		= {f = "NecrosisShadowTranceButton", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\ShadowTrance-Icon",
					pos = {"CENTER", "UIParent", "CENTER", 20, 0},}, --
	backlash 	= {f = "NecrosisBacklashButton", anchor = "ANCHOR_RIGHT",
					norm = "Interface\\AddOns\\Necrosis\\UI\\Backlash-Icon",
					pos = {"CENTER", "UIParent", "CENTER", 60, 0},}, --
	elemental 	= {f = "NecrosisCreatureAlertButton_elemental",
					norm = "Interface\\AddOns\\Necrosis\\UI\\ElemAlert",
					pos = {"CENTER", "UIParent", "CENTER", 140, 0},}, --
	demon 	    = {f = "NecrosisCreatureAlertButton_demon",
					norm = "Interface\\AddOns\\Necrosis\\UI\\ElemDemon",
					pos = {"CENTER", "UIParent", "CENTER", 100, 0},}, --
	anti_fear 	= {f = "NecrosisAntiFearButton",
					norm = "Interface\\AddOns\\Necrosis\\UI\\AntiFear-01",
					pos = {"CENTER", "UIParent", "CENTER", -20, 0},}, --
}

--[=[
This table contains various lists, some that need to ordered.
We could have created the Necrosis buttons via tables IF the buttons had similar actions and structure.
It seemed better to collect the various lists in one place for ease of change.

: Button lists : on_sphere | buffs | curses | pets
- index is numeric and specifies the order frames should be in.
- f_ptr: The frame to use (index to Warlock_Buttons)
- high_of: Use the highest of the referenced spell(s). Same values as Usage in Warlock_Spells.

--]=]
Necrosis.Warlock_Lists = {
	["on_sphere"] = {
		[1] = {f_ptr = "health_stone", high_of = "healthstone", item = true},
		[2] = {f_ptr = "soul_stone", high_of = "soulstone", item = true},
		[3] = {f_ptr = "buffs",	menu = "buffs", },
		[4] = {f_ptr = "mounts", high_of = "mounts", item = true},
		[5] = {f_ptr = "pets", menu = "pets", },
		[6] = {f_ptr = "curses", menu = "curses", },
		[7] = {f_ptr = "destroy_shards", high_of = "destroy_shards", item = true},
		-- Appended at the end: StonePosition is indexed by this list || Ajoutés en fin : StonePosition suit cet index
		[8] = {f_ptr = "fire_stone", high_of = "firestone", },
		[9] = {f_ptr = "spell_stone", high_of = "spellstone", },
		
--		[9] = {f_ptr = "hearth_stone", item = "Hearthstone",},
	},
-- 31=Demon Armor | 47=Fel Armor | 32=Unending Breath | 33=Detect Invis | 34=Eye of Kilrogg | 37=Ritual of Summoning | 38=Soul Link | 43=Shadow Ward | 35=Enslave Demon | 59=Demonic Empowerment | 9=Banish
--	local buffID = {31, 47, 32, 33, 34, 37, 38, 43, 59, 9}
	["buffs"] = {
		[1] = {f_ptr = "armor", high_of = "armor", },  -- Demon Skin / Demon Armor (rank 1)
		[2] = {f_ptr = "fel_armor", high_of = "fel_armor", },  -- Demon Armor / Fel Armor
		[3] = {f_ptr = "breath", high_of = "breath", },
		[4] = {f_ptr = "invis", high_of = "invisible", },  -- f_ptr="invis" refers to Warlock_Buttons.invis, high_of="invisible" refers to SpellIDMap.invisible
		[5] = {f_ptr = "eye", high_of = "eye", },
		[6] = {f_ptr = "summoning", high_of = "summoning", },
		[7] = {f_ptr = "ward", high_of = "ward", },
		[8] = {f_ptr = "banish", high_of = "banish", },
		[9] = {f_ptr = "enslave", high_of = "enslave", },
		[10] = {f_ptr = "link", high_of = "link", }, -- Soul Link || Lien spirituel
	},
-- 			15, 3, 4, 5, 6, 8, 30, 35, 44, 59
	["pets"] = { -- 2 types: summon pet and (buff or temporary) pet
		-- Must match NameDemon/DemonName order in Dialog_retail.lua
		-- f_ptr = button name in Warlock_Buttons, high_of = spell usage key

		[1]  = {f_ptr = "imp", high_of = "imp", s_type = "summon", },
		[2]  = {f_ptr = "voidwalker", high_of = "voidwalker", },
		[3]  = {f_ptr = "succubus", high_of = "sayaad", },
		[4]  = {f_ptr = "felhunter", high_of = "felhunter", },
		[5]  = {f_ptr = "felguard", high_of = "felguard", },
		[6]  = {f_ptr = "darkglare", high_of = "darkglare", },
		[7]  = {f_ptr = "vilefiend", high_of = "vilefiend", },
		[8]  = {f_ptr = "tyrant", high_of = "tyrant", },
		[9]  = {f_ptr = "inferno", high_of = "inferno", s_type = "summon", },
		[10] = {f_ptr = "doomguard", high_of = "doomguard", },
		-- Legacy/utility spells (not in menu options)
		[11] = {f_ptr = "rit_of_doom", high_of = "rit_of_doom", },
		[12] = {f_ptr = "domination", high_of = "domination", },
		--[13] = {f_ptr = "enslave", high_of = "enslave", }, -- MIGRATED to buffs menu

	},
-- 23, -- Curse of weakness 22, -- Curse of agony 25, -- Curse of tongues 40, -- Curse of exhaustion 26, -- Curse of the elements 16, -- Curse of doom 14 -- Corruption
	["curses"] = {
		[1] = {f_ptr = "weakness", high_of = "weakness", },
		[2] = {f_ptr = "agony", high_of = "agony", },
		[3] = {f_ptr = "tongues", high_of = "tongues", },
		[4] = {f_ptr = "wither", high_of = "wither", },
		[5] = {f_ptr = "exhaustion", high_of = "exhaustion", },
		[6] = {f_ptr = "elements", high_of = "elements", }, -- A2 : Malediction des elements (absente du menu)
	  --[6] = {f_ptr = "corruption", high_of = "corruption", }, -- Replaced by Wither on PTR 12.0
	  --[7] = {f_ptr = "doom", high_of = "doom", }, -- Removed in WoW 12.0
		[7] = {f_ptr = "recklessness", high_of = "recklessness", }, -- Malediction de temerite (existe sur Forever)
--		[9] = {f_ptr = "shadow", high_of = "shadow", },
	},
	-- {19, 31, 37, 41, 43, 44, 55} See GetMainSpellList
	["config_main_spell"] = {
		[1] = {high_of = "armor", },  -- Demon Skin / Demon Armor (Rank 1)
		[2] = {high_of = "fel_armor", },  -- Demon Armor / Fel Armor
		[3] = {high_of = "death_coil", },
		[4] = {high_of = "summoning", },
		[5] = {high_of = "life_tap", },
		[6] = {high_of = "dark_pact", },
		[7] = {high_of = "soul_swap", },
		[8] = {high_of = "dark_intent", },
		[9] = {high_of = "banish", },
	},
	["sacrifice"] = { -- demoniac sacrifice
		[1]  = {f_ptr = "imp", high_of = "sacrifice_demonic_Imp", },
		[2]  = {f_ptr = "voidwalker", high_of = "sacrifice_demonic_Voidwalker", },
		[3]  = {f_ptr = "succubus", high_of = "sacrifice_demonic_Succubus", },
		[4]  = {f_ptr = "felhunter", high_of = "sacrifice_demonic_Felhunter", },
		[5] = {f_ptr = "felguard", high_of = "sacrifice_demonic_Felguard", },--TBC
	},	
	
	
	
	
	-- Only using ids for comparison. Dialog contains localized strings
	["reagents"] = {
		soul_shard			= {id = 6265, count = 0, }, --
		infernal_stone		= {id = 5565, count = 0, }, -- 
		demonic_figurine	= {id = 16583, count = 0, }, --
	},
	["soul_bags"] = {
		soul_pouch			= {id = 21340, }, --
		small_soul_pouch	= {id = 22243, }, -- 
		box_of_souls		= {id = 22244, }, --
		felcloth_bag		= {id = 21341, }, --
	},
	["health_stones"] = { -- these have multiple possible ids, not sure which are used...
		minor_hs_1			= {id = 5511, }, --
		minor_hs_2			= {id = 19004, }, --
		minor_hs_3			= {id = 19005, }, --
		lesser_hs_1			= {id = 5512, }, -- 
		lesser_hs_2			= {id = 19006, }, -- 
		lesser_hs_3			= {id = 19007, }, -- 
		hs_1				= {id = 5509, }, --
		hs_2				= {id = 19008, }, --
		hs_3				= {id = 19009, }, --
		greater_hs_1		= {id = 5510, }, --
		greater_hs_2		= {id = 19010, }, --
		greater_hs_3		= {id = 19011, }, --
		major_hs_1			= {id = 9421, }, --1200
		major_hs_2			= {id = 19012, }, --1320
		major_hs_3			= {id = 19013, }, --1440
		master_hs_1			= {id = 22103, }, --2080
		master_hs_2			= {id = 22104, }, --2288
		master_hs_3			= {id = 22105, }, --2496
		fel_hs_1			= {id = 36892, }, --4280
		fel_hs_2			= {id = 36893, }, --4708
		fel_hs_3			= {id = 36894, }, --5136
		demonic_hs_1		= {id = 36889, }, --3500
		demonic_hs_2		= {id = 36890, }, --3850
		demonic_hs_3		= {id = 36891, }, --4200
	},
	["soul_stones"] = {
		minor_ss			= {id = 5232, }, --
		lesser_ss			= {id = 16892, }, -- 
		ss					= {id = 16893, }, --
		greater_ss			= {id = 16895, }, --
		major_ss			= {id = 16896, }, --
		master_ss			= {id = 22116, }, --
		demonic_ss			= {id = 36895, }, --

	},
	["spell_stones"] = { -- Forever uses the Classic item ids
		spell				= {id = 5522, },
		greater_spell		= {id = 13602, },
		major_spell			= {id = 13603, },
	},
	["fire_stones"] = {
		lesser_fire			= {id = 1254, },
		fire				= {id = 13699, },
		greater_fire		= {id = 13700, },
		major_fire			= {id = 13701, },
	},
	["auras"] = { -- buffs and debuffs
		fear_ward			= {id = 19337, }, -- Dwarf priest racial trait
		forsaken			= {id = 7744, }, -- Forsaken racial trait
		fearless			= {id = 12733, }, -- Trinket
		berserk				= {id = 18499, }, -- Warrior Fury talent
		reckless			= {id = 1719, }, -- Warrior Fury talent
		wish				= {id = 12328, }, -- Warrior Fury talent
		wrath				= {id = 19574, }, -- Hunter Beast Mastery talent
		ice					= {id = 11958, }, -- Mage Ice talent
		protect				= {id = 498, }, -- Paladin Holy buff
		shield				= {id = 642, }, -- Paladin Holy buff
		tremor				= {id = 8143, }, -- Shaman totem
		abolish				= {id = 776, }, -- Majordomo (NPC) spell
		recklessness		= {id = 704, }, -- Warlock spell grants anti-fear
	},
	["recall"] = {
		main				= {f_ptr = "main", x = 0, y = -100, show = true,}, -- 
		timer				= {f_ptr = "timer", x = 0, y = 100, show = true,}, -- 
		anti_fear			= {f_ptr = "anti_fear", x = 20, y = 0,}, -- 
		elemental			= {f_ptr = "elemental", x = 60, y = 0,}, -- 
		backlash			= {f_ptr = "backlash", x = -60, y = 0,}, -- 
		trance				= {f_ptr = "trance", x = -20, y = 0,}, -- 
	},
}






-- helper routines for config screens
--[[
This fills the drop down in config to set the main spell to use on the sphere. 
Only known spells will be selectable. Unknown spells will be shown as gray and not selectable.
--]]
function Necrosis.GetMainSpellList()
	local main_spell =  {} -- {19, 31, 37, 41, 43, 44, 55}

	for i = 1, #Necrosis.Warlock_Lists.config_main_spell, 1 do -- build as needed
		main_spell[i] = Necrosis.Warlock_Lists.config_main_spell[i].high_of
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("Necrosis:GetMainSpellList"
.." i'"..(tostring(i) or "nyl")..'"'
.." u'"..(tostring(Necrosis.Warlock_Lists.config_main_spell[i].high_of) or "nyl")..'"'
)
--]]
	end

	return main_spell
end

-- The "sacrifice" option also covers the buffs Demonic Sacrifice gives, one per demon
-- L'option "sacrifice" couvre aussi les buffs du Sacrifice démoniaque, un par démon
function Necrosis.TimerUsageMatches(spellUsage, listUsage)
	if spellUsage == listUsage then return true end
	return listUsage == "sacrifice" and spellUsage ~= nil and spellUsage:find("^sacrifice_demonic_") ~= nil
end

--[[
This updates a spell timer value AND the user config.
--]]
function Necrosis.UpdateSpellTimer(index, show)
	NecrosisConfig.Timers[index].show = show

	for i, v in pairs(Necrosis.Warlock_Spells) do
		if Necrosis.TimerUsageMatches(Necrosis.Warlock_Spells[i].Usage, NecrosisConfig.Timers[index].usage) then
			local t = Necrosis.Warlock_Spells[i].Timer
			Necrosis.Warlock_Spells[i].Timer = show
			end
	end

	if not show and Necrosis.RemoveTimersByUsage then
		Necrosis:RemoveTimersByUsage(NecrosisConfig.Timers[index].usage)
	end
end

--[[
This updates the spell timer value based on the user selection list from options.
--]]
function Necrosis.UpdateSpellTimers(list)
	for j = 1, #list, 1 do 
		for i, v in pairs(Necrosis.Warlock_Spells) do
			if Necrosis.TimerUsageMatches(Necrosis.Warlock_Spells[i].Usage, list[j].usage) then
				local t = Necrosis.Warlock_Spells[i].Timer
				Necrosis.Warlock_Spells[i].Timer = list[j].show
			end
		end
	end
end

-- helper routines to get spell info / determine if a spell is usable
function Necrosis.IsSpellKnown(usage)
	if usage and usage =="mounts" then
	--print ("usage "..usage)
	end



	if Necrosis.Warlock_Spell_Use[usage] -- get spell id
	then
		local spellID = Necrosis.Warlock_Spell_Use[usage]
		-- First check InSpellBook flag (catches most spells)
		if Necrosis.Warlock_Spells[spellID] and Necrosis.Warlock_Spells[spellID].InSpellBook then
			-- For optional talents, also check IsSpellKnownOrOverridesKnown to ensure they're selected
			-- If InSpellBook is true but the spell is optional and not selected, this will return false
			if IsSpellKnownOrOverridesKnown(spellID) then
				return true
			else
				-- InSpellBook true but spell not known = optional talent not selected
				return false
			end
		end
		return false
	else
		return false -- safety
	end
end

function Necrosis.IsSpellKnownId(id)
	if Necrosis.Warlock_Spells[id] -- get spell id
	then
		return 
			Necrosis.Warlock_Spells[id].InSpellBook or false
	else
		return false -- safety
	end
end

function Necrosis.GetSpellByName(name)
	local s_id = nil
	local s_usage = ""
	local s_timer = false
	for i, v in pairs(Necrosis.Warlock_Spells) do
		if Necrosis.Warlock_Spells[i].Name == name then
			s_id = Necrosis.Warlock_Spell_Use[Necrosis.Warlock_Spells[i].Usage] -- spell determined by spell setup
			s_usage = Necrosis.Warlock_Spells[i].Usage
			s_timer = (Necrosis.Warlock_Spells[i].Timer) -- if has timer
			s_buff = (Necrosis.Warlock_Spells[i].Buff and true or false)
			s_cool = (Necrosis.Warlock_Spells[i].Buff and true or false)
			break
		end
	end
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("Necrosis.GetSpellByName"
.." n'"..(tostring(name) or "nyl")..'"'
.." i'"..(tostring(s_id) or "nyl")..'"'
.." u'"..(tostring(s_usage) or "nyl")..'"'
.." t'"..(tostring(s_timer) or "nyl")..'"'
)
--]]
	return s_id, s_usage, s_timer, s_buff, s_cool
end

function Necrosis.GetSpellMana(usage)
	if Necrosis.Warlock_Spell_Use[usage] -- 
	then
		return 
			Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]].Mana
	else
		return ""
	end
end

function Necrosis.GetSpellRank(usage)
	if Necrosis.Warlock_Spell_Use[usage] -- 
	then
		return 
			Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]].SpellRank
	else
		return ""
	end
end

function Necrosis.GetSpellName(usage)
	if Necrosis.Warlock_Spell_Use[usage] then
		local spell = Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]]
		if spell and spell.Name then
			return spell.Name
		end
	end

	-- Fallback: search for any spell with this usage in Warlock_Spells
	-- Try to get the name for any spell with this usage
	local bestSpellId = nil
	local bestRank = 0

	for spellId, spellData in pairs(Necrosis.Warlock_Spells) do
		if spellData.Usage == usage then
			-- Prefer spells with Timer=true and higher UsageRank
			local rank = (spellData.Timer and 1000 or 0) + (spellData.UsageRank or 0)
			if rank > bestRank then
				bestRank = rank
				bestSpellId = spellId
			end
		end
	end

	if bestSpellId then
		local spellName = GetSpellInfo(bestSpellId)
		if spellName then
			return spellName
		end
	end

	return ""
end

function Necrosis.GetSpell(usage) -- return the Warlock_Spells table (pointer)
	if Necrosis.Warlock_Spell_Use[usage] then
		return Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]]
	else
		return nil
	end
end

function Necrosis.GetSpellById(id) -- return the Warlock_Spells table (pointer)
	return Necrosis.Warlock_Spells[id] or nil
end

function Necrosis.GetSpellCastName(usage)

	if Necrosis.Warlock_Spell_Use[usage] --
	then

		if usage == "soulstone" then
		--print("SS",Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]].CastName)
		end

		local fullName = Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]].CastName

		-- Remove rank from spell name: "Spell Name(Rank X)" -> "Spell Name"
		-- This is needed for SecureActionButton macros to work
		if fullName then
			local nameOnly = fullName:match("^(.-)%(") or fullName
			return nameOnly
		end

		return fullName
	else
		return ""
	end
end

function Necrosis.GetDemonSpeechIdByName(name)
	local id, usage, timer = Necrosis.GetSpellByName(name)
	local res = ""

	res = NecrosisConfig.PetInfo[usage] or ""

--[[
	if Necrosis.IsSpellDemon(name) -- safety...
	then
		if usage == "imp" then res = 1 
		elseif usage == "voidwalker" then res = 2 
		elseif usage == "succubus" then res = 3 
		elseif usage == "felhunter" then res = 4 
		else -- should never happen...
		end
	else
		-- should never happen...
	end
--]]
	if Necrosis.Debug.speech then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("GetDemonSpeechIdByName"
		.." n'"..(tostring(name)).."'"
		.." u'"..(tostring(usage)).."'"
		.." r'"..(tostring(res)).."'"
		)
	end
	return res
end

-- helper routines to determine if a spell is within a list
function Necrosis.IsSpellDemon(name)
	if name == Necrosis.GetSpellName("imp") -- 3 
	or name == Necrosis.GetSpellName("voidwalker") -- 4 
	or name == Necrosis.GetSpellName("succubus") -- 5 
	or name == Necrosis.GetSpellName("inccubus") -- 5 
	or name == Necrosis.GetSpellName("felhunter") -- 6 
	or name == Necrosis.GetSpellName("felguard") -- 10 -TBC
	
	then
		return true
	else
		return false
	end
end

function Necrosis.IsSpellRez(name)

	--print (name)
	if name == (Necrosis.Warlock_Spell_Use["soulstone"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["soulstone"]].Name or "") -- MOP: Soulstone
	or name == (Necrosis.Warlock_Spell_Use["minor_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["minor_ss_used"]].Name or "")
	or name == (Necrosis.Warlock_Spell_Use["lesser_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["lesser_ss_used"]].Name or "")
	or name == (Necrosis.Warlock_Spell_Use["ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["ss_used"]].Name or "")
	or name == (Necrosis.Warlock_Spell_Use["greater_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["greater_ss_used"]].Name or "")
	or name == (Necrosis.Warlock_Spell_Use["major_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["major_ss_used"]].Name or "")
	or name == (Necrosis.Warlock_Spell_Use["master_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["master_ss_used"]].Name or "") -- TBC
	or name == (Necrosis.Warlock_Spell_Use["demonic_ss_used"] and Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use["demonic_ss_used"]].Name or "") -- TBC

	then
		return true
	else
		return false
	end
end

-- A13: soulstone USE only (no creation spell): used for the chat announcement, so that creating a stone
-- does not announce "<target> is soulstoned". IsSpellRez stays as is (timers rely on the creation spell).
-- A13 : utilisation de la pierre seulement (pas la creation), pour l'annonce.
function Necrosis.IsSpellRezUse(name)
	for _, key in ipairs({"minor_ss_used", "lesser_ss_used", "ss_used", "greater_ss_used", "major_ss_used", "master_ss_used", "demonic_ss_used"}) do
		local id = Necrosis.Warlock_Spell_Use[key]
		if id and Necrosis.Warlock_Spells[id] and name == Necrosis.Warlock_Spells[id].Name then
			return true
		end
	end
	return false
end

function Necrosis.IsSpellMount(name)
	if name == Necrosis.Warlock_Spells[5784].Name
	or name == Necrosis.Warlock_Spells[23161].Name
	then
		return true
	else
		return false
	end
end

function Necrosis.UpdatePouches()
	-- Fill pouch data with WoW localized names from Dialog over hard-coded localized names
	for i, v in pairs (Necrosis.Warlock_Lists.soul_bags) do
		Necrosis.Warlock_Lists.soul_bags[i].name = Necrosis.GetItem(i)
		if Necrosis.Debug.init_path then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("UpdatePouches"
			.." n'"..(Necrosis.Warlock_Lists.soul_bags[i].name or "nyl")..'"'
			)
		end
	end
end

function Necrosis.IsSoulPouch(name)
	local res = false -- assume not
	for i, v in pairs (Necrosis.Warlock_Lists.soul_bags) do
--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("IsSoulPouch"
.." i'"..(v.id or "nyl")..'"'
.." n'"..(v.name or "nyl")..'"'
.." n'"..(name or "nyl")..'"'
)
--]]
		if name == v.name then
			res = true
			break
		else
			-- nothing
		end
	end
	
	return res
end

function Necrosis.IsHealthStone(id)
	local res = false -- assume not
	for i, v in pairs (Necrosis.Warlock_Lists.health_stones) do
		if id == v.id then
			res = true
			break
		else
			-- nothing
		end
	end
	
	return res
end

function Necrosis.IsSoulStone(id)
	local res = false -- assume not
	for i, v in pairs (Necrosis.Warlock_Lists.soul_stones) do
		if id == v.id then
			--print(id,v.id)
			res = true
			break
		else
			-- nothing
		end
	end
	
	return res
end

function Necrosis.IsFireStone(id)
	local res = false -- assume not
	for i, v in pairs (Necrosis.Warlock_Lists.fire_stones) do
		if id == v.id then
			res = true
			break
		else
			-- nothing
		end
	end
	
	return res
end

function Necrosis.IsSpellStone(id)
	local res = false -- assume not
	for i, v in pairs (Necrosis.Warlock_Lists.spell_stones) do
		if id == v.id then
			res = true
			break
		else
			-- nothing
		end
	end
	
	return res
end

function Necrosis.IsHearthStone(id)
	if (id == 6948) then
		return true
	else
		return false
	end
end

--[[
Create a cast name to use on buttons.
There are two types of names - those with {} and those without. 
The ones with, such as create stones, include the 'rank'.
--]]
local function CreateNames(spell, rank)
	local cast = ""
	local name = ""
	local s = spell
	local r = rank or ""
	if string.find(s, "%(") then -- literal paren
		-- make the names match across the 'ranks' for spells that have () in the name
		s = string.match(s, "(.+)%(")           -- grab everything up to the "("
--		s,r = string.match(s, "(.+)(%(.*%))")   -- grab everything up to the "(" & from ( to )
		s = string.gsub(s, "^s*(.-)%s*$", "%1") -- trim white space on either side
		cast = spell -- ok for cast by name
		name = s -- stripped for the lookups
	else
		if r == "" then -- safety
			cast = s
		else
			cast = s.."("..r..")"
		end
		name = spell -- unchanged for the lookups
	end
	return name, cast -- should now be the full spell to cast!
end

local function getManaCost(spellID) -- assume only the first mana cost found is needed for now
    if not spellID then return 0 end

	-- Use C_Spell.GetSpellPowerCost (Midnight 12.0.1 API)
	if C_Spell and C_Spell.GetSpellPowerCost then
		local costTable = C_Spell.GetSpellPowerCost(spellID)
		if costTable then
			for k, v in ipairs(costTable) do
				if v.name == "MANA" then
					return v.cost
				end
			end
		end
	end

	return 0
end

-- My favourite feature! Create a list of spells known by the warlock sorted by name & rank || Ma fonction préférée ! Elle fait la liste des sorts connus par le démo, et les classe par rang.
-- Select the highest available spell in the case of stones. || Pour les pierres, elle sélectionne le plus haut rang connu
function Necrosis:SpellSetup(reason)
--    print("SpellSetup")
	
	Necrosis.Warlock_Spell_Use = {}

	local spellID = 1
	local Invisible = 0
	local InvisibleID = 0
	-- local totalSpellTabs = GetNumSpellTabs();

	if Necrosis.Debug.spells_init then
		DEFAULT_CHAT_FRAME:AddMessage(""
		.."::: SpellSetup :::"
		.." "..tostring(reason or "nyl")
		)
	end

	-- helper routine to fill Warlock_Spell_Use fields
	-- we need access to the local variables in SpellSetup
	local function Update(id, sub_name, spell)
		str = ""
		
		-- update usage rank, if needed
		local str1 = "exists"
		if not Necrosis.Warlock_Spell_Use[self.Warlock_Spells[id].Usage] then
			Necrosis.Warlock_Spell_Use[self.Warlock_Spells[id].Usage] = id
			str1 = "new"
		else
			if self.Warlock_Spells[id].UsageRank 
				> self.Warlock_Spells[Necrosis.Warlock_Spell_Use[self.Warlock_Spells[id].Usage]].UsageRank then
				--print(self.Warlock_Spells[id].UsageRank + 1 ,self.Warlock_Spells[Necrosis.Warlock_Spell_Use[self.Warlock_Spells[id].Usage]].UsageRank + 1 )
				Necrosis.Warlock_Spell_Use[self.Warlock_Spells[id].Usage] = id
				str1 = "update"
			else
				-- nothing to do
			end
		end
		if Necrosis.Debug.spells_init then
		--	if self.Warlock_Spells[id].Usage == "soulstone" then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage(">> rank "..str1
			.." '"..id.."'"
			.." N:'"..tostring(self.Warlock_Spells[id].Name or "nyl").."'"
			.." r:'"..self.Warlock_Spells[id].SpellRank.."'"
			.." u:'"..self.Warlock_Spells[id].Usage.."'"
			)
		--	end
		end
	end

	--[=[ Step 1
	Go through the warlock spells we are interested: add the localized name, rank, and mana cost
	--]=]
--	Necrosis:CreateSpellList()
	for id, v in pairs(Necrosis.Warlock_Spells) do
		local spellInfo = C_Spell.GetSpellInfo(id)
		local spell_name = spellInfo and spellInfo.name or nil -- localized name in WOW 12.0.1
		local usage = Necrosis.Warlock_Spells[id].Usage
		
		if Necrosis.Debug.spells_init then
		--	if usage == "soulstone" then
				_G["DEFAULT_CHAT_FRAME"]:AddMessage("SpellSetup "
				.." i"..tostring(id).."'"
				.." s'"..(tostring(spell_name) or "nyl").."'"
				--.." n'"..(tostring(spell_name) or "nyl").."'"
				)
			
		--	end
		end
		Necrosis.Warlock_Spells[id].Name = spell_name
		Necrosis.Warlock_Spells[id].ID = id -- redundant to the 'id' but allows the spell to be self contained if returned as a table

		-- Add the name by usage even if the warlock does not know the spell. 
		-- Use the 'lowest' usage. Will be updated to highest if known by warlock
		local usage = Necrosis.Warlock_Spells[id].Usage
		if Necrosis.Warlock_Spell_Use[usage] then
			if Necrosis.Warlock_Spells[id].UsageRank 
			< Necrosis.Warlock_Spells[Necrosis.Warlock_Spell_Use[usage]].UsageRank then
				Necrosis.Warlock_Spell_Use[usage] = id
			else
			end
		else
			Necrosis.Warlock_Spell_Use[usage] = id
		end
		
--		local start, duration, enabled = GetSpellCooldown(id)
		-- For timers, the API appears to return 'valid' values once cast
--		Necrosis.Warlock_Spells[id].Length = 0 -- For timers, although the API appears to return values once cast
		
		local cost = getManaCost(id) or 0 -- populate the warlock spells we are interested in
		Necrosis.Warlock_Spells[id].Mana = cost
		
		Necrosis.Warlock_Spells[id].InSpellBook = false -- later routine will fill this
		
		if Necrosis.Warlock_Spells[id].Result then
			-- This spell is the result of another spell and will NOT be in spell book
			if Necrosis.Warlock_Spells[id].Name then
				Update(id, Necrosis.Warlock_Spells[id].SpellRank, Necrosis.Warlock_Spells[id].Name)
			end
		end
	end
	if Necrosis.Debug.spells_init then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage(">> Search Spell Book")
	end

	--[=[ Step 2
	Go through the spell book for spells we are interested (using Retail 12.0 API):
	- add to temp array; set 'in spell book'
	--]=]
	local str = ""
	-- Search through the spell book using C_SpellBook API (Retail 12.0+)
	-- This API returns spell IDs directly, independent of game language
	for i = 1, C_SpellBook.GetNumSpellBookSkillLines() do
	    local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(i)

	    if skillLineInfo then
	        local skillName = skillLineInfo.name
	        local offset = skillLineInfo.itemIndexOffset
	        local numSlots = skillLineInfo.numSpellBookItems

	        for j = offset + 1, offset + numSlots do
	            -- Get spell name and type (which includes spell ID)
	            local spellName, spellSubtext = C_SpellBook.GetSpellBookItemName(j, Enum.SpellBookSpellBank.Player)
	            local spellType, spellID = C_SpellBook.GetSpellBookItemType(j, Enum.SpellBookSpellBank.Player)

	            if spellID and self.Warlock_Spells[spellID] then -- a warlock spell we care about
	                local n, c = CreateNames(spellName, spellSubtext)
	                self.Warlock_Spells[spellID].CastName = c
	                spellName = n

	                if Necrosis.Debug.spells_init then
	                    _G["DEFAULT_CHAT_FRAME"]:AddMessage(tostring(skillName)..":"
	                    .." id "..tostring(spellID)..""
	                    .." s'"..(spellName or "nyl").."'"
	                    .." r'"..(spellSubtext or "nyl").."'"
	                    .." m'"..tostring(self.Warlock_Spells[spellID].Mana).."'"
	                    .."' c'"..tostring(self.Warlock_Spells[spellID].CastName)
	                    .."' n'"..tostring(self.Warlock_Spells[spellID].Name)
	                    )
	                end

	                if spellSubtext == nil then
	                    spellSubtext = "" -- ensure not nil for later checks
	                end

	                self.Warlock_Spells[spellID].Name = spellName -- localized name without rank
	                self.Warlock_Spells[spellID].InSpellBook = true
	                self.Warlock_Spells[spellID].Rank = spellSubtext -- localized

	                Update(spellID, spellSubtext, spellName)
	            end
	        end
	    end
	end

	-- Search Pet spell book for demon spells
	-- Demons (imp, voidwalker, etc.) are in Pet spell book, not Player
	for i = 1, C_SpellBook.GetNumSpellBookSkillLines(Enum.SpellBookSpellBank.Pet) do
	    local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(i, Enum.SpellBookSpellBank.Pet)

	    if skillLineInfo then
	        local skillName = skillLineInfo.name
	        local offset = skillLineInfo.itemIndexOffset
	        local numSlots = skillLineInfo.numSpellBookItems

	        for j = offset + 1, offset + numSlots do
	            -- Get spell name and type from Pet spell book
	            local spellName, spellSubtext = C_SpellBook.GetSpellBookItemName(j, Enum.SpellBookSpellBank.Pet)
	            local spellType, spellID = C_SpellBook.GetSpellBookItemType(j, Enum.SpellBookSpellBank.Pet)

	            if spellID and self.Warlock_Spells[spellID] then -- a warlock pet spell we care about
	                local n, c = CreateNames(spellName, spellSubtext)
	                self.Warlock_Spells[spellID].CastName = c
	                spellName = n

	                if Necrosis.Debug.spells_init then
	                    _G["DEFAULT_CHAT_FRAME"]:AddMessage("[Pet Book] "..tostring(skillName)..":"
	                    .." id "..tostring(spellID)..""
	                    .." s'"..(spellName or "nyl").."'"
	                    )
	                end

	                if spellSubtext == nil then
	                    spellSubtext = "" -- ensure not nil for later checks
	                end

	                self.Warlock_Spells[spellID].Name = spellName -- localized name without rank
	                self.Warlock_Spells[spellID].InSpellBook = true
	                self.Warlock_Spells[spellID].Rank = spellSubtext -- localized

	                Update(spellID, spellSubtext, spellName)
	            end
	        end
	    end
	end

	-- Retail 12.0: Fallback for spells not found in spell book
	-- Some spells (pets, utility) don't appear in C_SpellBook enumeration
	-- Use C_Spell.GetSpellInfo to get their localized names (language-independent approach)
	local fallback_spells = {
		5697,    -- Unending Breath (Respiration interminable)
		20707,   -- Soulstone
		6201,    -- Healthstone
		445468,  -- Wither (Retail 12.0 PTR)
		688,     -- Imp (Diablotin)
		697,     -- Voidwalker (Marcheur du Vide)
		712,     -- Succubus (Succube)
		713,     -- Incubus (Incube)
		691,     -- Felhunter
		30146,   -- Felguard
		1122,    -- Inferno (Ritual of Infernal)
		342601,  -- Ritual of Doom
		30283,   -- Summon Enslave Demon
		366222,  -- Random demon summon (Succubus/Incubus)
		334183,  -- Darkglare
		205180,  -- Darkglare variant
		264119,  -- Vilefiend
		1251778, -- Vilefiend variant
		265187,  -- Tyrant
		111898,  -- Felguard variant
		1276672, -- Doomguard variant
	}

	for _, spell_id in ipairs(fallback_spells) do
		if self.Warlock_Spells[spell_id] then
			-- Get localized spell name using C_Spell.GetSpellInfo (language-independent)
			local spellInfo = C_Spell.GetSpellInfo(spell_id)
			local spell_name = spellInfo and spellInfo.name or nil

			-- Check if spell is actually in player's spell book (more reliable than IsUsable)
			local isInSpellBook = C_SpellBook.IsSpellInSpellBook(spell_id)

			-- Always set InSpellBook based on actual spell book presence
			self.Warlock_Spells[spell_id].InSpellBook = isInSpellBook

			if spell_name and not self.Warlock_Spells[spell_id].CastName then
				self.Warlock_Spells[spell_id].Name = spell_name
				self.Warlock_Spells[spell_id].CastName = spell_name
				self.Warlock_Spells[spell_id].Rank = ""

				if Necrosis.Debug.spells_init then
					_G["DEFAULT_CHAT_FRAME"]:AddMessage("Fallback (not in spell book):"
					.." id"..tostring(spell_id).."'"
					.." s'"..(spell_name or "nyl").."'"
					.." u'"..(self.Warlock_Spells[spell_id].Usage or "nyl").."'"
					)
				end

				-- Register in Warlock_Spell_Use
				Update(spell_id, "", spell_name)
			end
		end
	end

	if Necrosis.Debug.spells_init then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage(">> Other localized strings")
	end
	--[=[ Step 3
	Fill other items that we can get localized names for.
	--]=]
	for i,v in pairs(Necrosis.Warlock_Lists.reagents) do
		v.name = GetItemInfo(v.id) -- just the name
	end

	if Necrosis.Debug.spells_init then
		DEFAULT_CHAT_FRAME:AddMessage(""
		.."::: SpellSetup ::: end"
		)
	end
end

--[[
_G["DEFAULT_CHAT_FRAME"]:AddMessage("IsHearthStone"
.." i'"..(tostring(id) or "nyl").."'"
)
--]]
