--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

local L = LibStub("AceLocale-3.0"):NewLocale(NECROSIS_ID,"enUS",true)

--[==[
These are language dependent strings for Necrosis speech
--]==]

--[==[
These are language dependent strings for Necrosis
--]==]

L["NECROSIS"] = "Necrosis";
L["NECROSIS_ONLY"] = "Necrosis";
L["NECROSIS_DEBUG"] = "<Necrosis>";
L["NECROSIS_PRINT"] = "Necrosis";

-- General UI
L["OPTIONS"] = "Options"
L["SETTINGS"] = "Settings"

-- Configuration
L["HEALTHSTONE_COOLDOWN"] = "Healthstone Cooldown"
L["USE"] = "Use"
L["TRADE"] = "Trade"
L["NECROSIS_LABEL"] = "|c00FFFFFF".."Necrosis".."|r"
L["YES"] = "Yes"
L["NO"] = "No"
L["ON"] = "On"
L["OFF"] = "Off"
L["SPEECH_API"] = "Reminder: Appears only in an instance, a party, or a raid"
--
L["SOUL_SHARD"] = "Soul Shard"
L["SOUL_SHARD_LABEL"] = "Soul Shard(s): "
L["INFERNAL_STONE"] = "Infernal Stone"
L["INFERNAL_STONE_LABEL"] = "Infernal Stone(s): "
L["DEMONIAC_STONE"] = "Demonic Figurine"
L["DEMONIAC_STONE_LABEL"] = "Demonic Figurine(s): "
L["SOUL_STONE"] = "Soulstone"
L["SOUL_STONE_LABEL"] = "Soulstone: "
L["HEALTH_STONE"] = "Healthstone"
L["HEALTH_STONE_LABEL"] = "Healthstone: "
L["SPELL_STONE"] = "Spellstone"
L["SPELL_STONE_LABEL"] = "Spellstone: "
L["FIRE_STONE"] = "Firestone"
L["FIRE_STONE_LABEL"] = "Firestone: "
L["CURRENT_DEMON"] = "Demon: "
L["ENSLAVED_DEMON"] = "Demon: Enslaved"
L["NO_CURRENT_DEMON"] = "Demon: None"
L["HEARTH_STONE"] = "Hearthstone"
L["DESTROY_SHARD_MENU_LABEL"] = "|c00FF99FF".."Destroy Shard(s)".."|r"
L["DESTROY_SHARD_MENU_TEXT"] = "Right Click to destroy Soul Shards to the limit : "

--
L["SOULSTONE_TEXT_1"] = "Right click to create"
L["SOULSTONE_TEXT_2"] = "Left click to use"
L["SOULSTONE_TEXT_3"] = "Used\nRight click to recreate"
L["SOULSTONE_TEXT_4"] = "Waiting"
L["SOULSTONE_RITUAL"] = "|c00FFFFFF".."Shift+Click to cast the Ritual of Summoning".."|r"
L["HEALTHSTONE_TEXT_1_1"] = "Right click to create"
L["HEALTHSTONE_TEXT_1_2"] = "Left click to create"
L["HEALTHSTONE_TEXT_2"] = "Middle click or Ctrl+left click to trade"
L["HEALTHSTONE_RITUAL"] = "|c00FFFFFF".."Shift+Click to cast the Ritual of Souls".."|r"
L["SPELLSTONE_TEXT_1"] = "Right click to create"
L["SPELLSTONE_TEXT_2"] = "In Inventory\nLeft click to use"
L["SPELLSTONE_TEXT_3"] = "Used"
L["SPELLSTONE_TEXT_4"] = "Used\nClick to create"
L["FIRESTONE_TEXT_1"] = "Right click to create"
L["FIRESTONE_TEXT_2"] = "In Inventory\nLeft click to use"
L["FIRESTONE_TEXT_3"] = "Used"
L["FIRESTONE_TEXT_4"] = "Used\nClick to create"
L["FORCE_ENGLISH"] = "Force English language"
L["SPELLTIMER_LABEL"] = "|c00FFFFFF".."Spell Durations".."|r"
L["SPELLTIMER_TEXT"] = "Active Spells on the target"
L["SPELLTIMER_RIGHT"] = "Right click for Hearthstone to "
L["SPELLTIMER_LEFT"] = "Left Clic to Open configuration "
L["SHADOW_TRANCE_LABEL"] = "|c00FFFFFF".."Shadow Trance".."|r"
L["BACKLASH_LABEL"] = "|c00FFFFFF".."Backlash".."|r"
L["BANISH_TEXT"] = "Right click to cast Rank 1"
-- Pets
L["IMP_LABEL"] = "|c00FFFFFF".."Imp".."|r"
L["IMP"] = "Imp"
L["VOIDWALKER_LABEL"] = "|c00FFFFFF".."Voidwalker".."|r"
L["VOIDWALKER"] = "Voidwalker"
L["SUCCUBUS_LABEL"] = "|c00FFFFFF".."Succubus".."|r"
L["SUCCUBUS"] = "Succubus"
L["INCUBUS"] = "Incubus"
L["INCCUBUS_LABEL"] = "|c00FFFFFF".."Incubus".."|r"
L["INCCUBUS"] = "Incubus"
L["SAYAAD_LABEL"] = "|c00FFFFFF".."Sayaad".."|r"
L["SAYAAD"] = "Sayaad"
L["FELHUNTER_LABEL"] = "|c00FFFFFF".."Felhunter".."|r"
L["FELHUNTER"] = "Felhunter"
L["FELGUARD_LABEL"] = "|c00FFFFFF".."Felguard".."|r"
L["FELGUARD"] = "Felguard"
L["DARKGLARE_LABEL"] = "|c00FFFFFF".."Darkglare".."|r"
L["DARKGLARE"] = "Darkglare"
L["VILEFIEND_LABEL"] = "|c00FFFFFF".."Vilefiend".."|r"
L["VILEFIEND"] = "Vilefiend"
L["TYRANT_LABEL"] = "|c00FFFFFF".."Demonic Tyrant".."|r"
L["TYRANT"] = "Demonic Tyrant"
L["INFERNAL_LABEL"] = "|c00FFFFFF".."Infernal".."|r"
L["INFERNAL"] = "Infernal"
L["DOOMGUARD_LABEL"] = "|c00FFFFFF".."Doomguard".."|r"
L["DOOMGUARD"] = "Doomguard"
-- 
L["MOUNTS_LABEL"] = "|c00FFFFFF".."Mounts".."|r"
L["MOUNT_TEXT"] = "Left click to summon Dreadsteed\nRight click to summon Felsteed"
L["BUFF_MENU_LABEL"] = "|c00FFFFFF".."Spell Menu".."|r"
L["BUFF_MENU_TEXT_1"] = "Right click to keep the menu open"
L["BUFF_MENU_TEXT_2"] = "Automatic Mode : Closing when leave combat"
L["PET_MENU_LABEL"] = "|c00FFFFFF".."Demon Menu".."|r"
L["PET_MENU_TEXT_1"] = "Right click to keep the menu open"
L["PET_MENU_TEXT_2"] = "Automatic Mode : Closing when leave combat"
L["CURSE_MENU_LABEL"] = "|c00FFFFFF".."Curse Menu".."|r"
L["CURSE_MENU_TEXT_1"] = "Right click to keep the menu open"
L["CURSE_MENU_TEXT_2"] = "Automatic Mode : Closing when leave combat"
L["DOMINATION_COOLDOWN"] = "Right click for fast summon"
--
L["SOUND_FEAR"] = "Interface\\AddOns\\Necrosis\\sounds\\Fear-En.mp3"
L["SOUND_SOUL_STONE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\SoulstoneEnd-En.mp3"
L["SOUND_ENSLAVE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\EnslaveDemonEnd-En.mp3"
L["SOUND_SHADOW_TRANCE"] = "Interface\\AddOns\\Necrosis\\sounds\\ShadowTrance-En.mp3"
L["SOUND_BACKLASH"] = "Interface\\AddOns\\Necrosis\\sounds\\Backlash-Fr.mp3"
--
L["PROC_SHADOW_TRANCE"] = "<white>S<lightPurple1>h<lightPurple2>a<purple>d<darkPurple1>o<darkPurple2>w T<darkPurple1>r<purple>a<lightPurple2>n<lightPurple1>c<white>e"
L["PROC_BACKLASH"] = "<white>B<lightPurple1>a<lightPurple2>c<purple>k<darkPurple1>l<darkPurple2>a<darkPurple1>s<purple>h"
L["PROC_MOLTENCORE"] = "<white>M<lightPurple1>o<lightPurple2>l<purple>t<darkPurple1>e<darkPurple2>n<darkPurple1>c<purple>o<lightPurple2>r<lightPurple1>e"


L["BAG_FULL_PREFIX"] = "Your "
L["BAG_FULL_SUFFIX"] = " is full!"
L["BAG_FULL_DESTROY_PREFIX"] = " is full; New shards will be destroyed!"
L["INTERFACE_WELCOME"] = "<white>/necrosis to show the setting menu!"
L["RETAIL_ANNOUNCEMENT"] = "|cffff6600🔥 The ritual is complete! Necrosis has ascended to RETAIL! 🔥|r\n|cffffffff Your dark wishes matter to us - share your demonic desires!|r"
L["INTERFACE_TOOLTIP_ON"] = "Tooltips turned on"
L["INTERFACE_TOOLTIP_OFF"] = "Tooltips turned off"
L["INTERFACE_MESSAGE_ON"] = "Chat messaging turned on"
L["INTERFACE_MESSAGE_OFF"] = "Chat messaging turned off"
L["INTERFACE_DEFAULT_CONFIG"] = "<lightYellow>Default configuration loaded."
L["INTERFACE_USER_CONFIG"] = "<lightYellow>Configuration loaded."
L["HELP_1"] = "/necrosis <lightOrange>recall<white> -- <lightBlue>Center Necrosis and all buttons in the middle of the screen"
L["HELP_2"] = "/necrosis <lightOrange>reset<white> -- <lightBlue>Reset Necrosis entirely"
L["INFO_FEAR_PROTECT"] = "Your target has got fear protection!"
L["INFO_ENSLAVE_BREAK"] = "Your demon broke his chains..."
L["INFO_SOUL_STONE_END"] = "<lightYellow>Your Soulstone has faded."
--
L["CONFIG_MESSAGE"] = "Message Settings"
L["CONFIG_SPHERE"] = "Sphere Settings"
L["CONFIG_BUTTON"] = "Button Settings"
L["CONFIG_MENU"] = "Menu Settings"
L["CONFIG_TIMER"] = "Timer Settings"
L["CONFIG_MISC"] = "Miscellaneous"
L["CONFIG_SUMMONQUEUE"] = "Summon Queue"
--
L["MSG_POSITION"] = "<- Necrosis system messages will appear here ->"
L["MSG_SHOW_TIPS"] = "Show tooltips"
L["MSG_SHOW_SYS"] = "Show Necrosis messages in the system frame"
L["MSG_RANDOM"] = "Activate random speeches"
L["MSG_USE_SHORT"] = "Use short messages"
L["MSG_RANDOM_SUMMONS"] = "Activate random speeches for Ritual of Summoning"
L["MSG_RANDOM_SOULSTONE"] = "Activate random speeches when casting Soulstone"
L["MSG_RANDOM_DEMON"] = "Activate random speeches for demons"
L["MSG_RANDOM_STEED"] = "Activate random speeches for steeds"
L["MSG_RANDOM_SOULS"] = "Activate random speeches for Ritual of Souls"
L["MSG_SOUNDS"] = "Activate sounds"
L["THREAT_METER_ENABLED"] = "Enable Threat Meter (circular indicator)"
L["NECROSISUI_ENABLED"] = "Enable NecrosisUI (advanced frame)"
L["MSG_WARN_FEAR"] = "Warn when the target cannot be feared"
L["MSG_WARN_BANISH"] = "Warn when the target is banishable or enslavable"
L["MSG_WARN_TRANCE"] = "Warn me when I enter a Trance/Backlash/Moltencore State"
--
L["SPHERE_SIZE"] = "Size of the Necrosis button"
L["SPHERE_SKIN"] = "Skin of the Sphere"
L["SPHERE_EVENT"] = "Event shown by the Sphere"
L["SPHERE_SPELL"] = "Spell casted by the Sphere"
L["SPHERE_SPELL2"] = "Spell casted by the Sphere (Shift+clic)"
L["SPHERE_SPELL_RIGHTCLICK"] = "Right click on Sphere to del. the stock overage"
L["SPHERE_SPELL_RIGHTCLICK_L2"] = "Ctrl+Left click to open config menu"

L["SPHERE_SPELL+CTRL"] = "Open options menu"
L["SPHERE_COUNTER"] = "Show the digital counter"
L["SPHERE_STONE"] = "Stone type counted"
--	Colour
L["CATA"] = "Cataclysme"
L["PINK"] = "Pink"
L["BLUE"] = "Blue"
L["ORANGE"] = "Orange"
L["TURQUOISE"] = "Turquoise"
L["PURPLE"] = "Purple"
L["PURPLE2"] = "Purple2"
L["666"] = "666"
L["X"] = "X"
-- Sphere skins (all 8 colors)
L["ROSE"] = "Pink"
L["BLEU"] = "Blue"
L["VIOLET1"] = "Purple"
L["VIOLET2"] = "Purple2"
-- Count
L["SOUL_SHARDS"] = "Soulshards"
L["DEMON_SUMMON_STONES"] = "Demon summoning stones"
L["REZ_TIMER"] = "Resurrection Timer"
L["MANA"] = "Mana"
L["HEALTH"] = "Health"
-- Buttons
L["BUTTONS_ROTATION"] = "Buttons rotation"
L["BUTTONS_STICK"] = "Stick buttons around the Sphere"
L["BUTTONS_MOUNT"] = "Use my own mounts"
L["BUTTONS_SELECTION"] = "Selection of buttons to be shown"
L["BOUTONS_PIERRES"] = "Stone Buttons"
L["BOUTONS_ACTION"] = "Action Buttons"
L["MOUNTS_TITLE"] = "Mounts"
L["BUTTONS_LEFT"] = "Mount - Left click"
L["BUTTONS_RIGHT"] = "Mount - Right click"
L["BUTTONS_L"] = "Left click"
L["BUTTONS_R"] = "Right click"
L["BUTTONS_CTRL-LEFT"] = "Mount - Ctrl + Left click"
L["BUTTONS_CTRL-RIGHT"] = "Mount - Ctrl + Right click"

--
L["SHOW_FIRE_STONE"] = "Show Firestone button"
L["SHOW_SPELL_STONE"] = "Show Spellstone button"
L["SHOW_HEALTH_STONE"] = "Show Healthstone button"
L["SHOW_SOUL_STONE"] = "Show Soulstone button"
L["SHOW_SPELL"] = "Show Spell menu button"
L["SHOW_STEED"] = "Show Steed button"
L["SHOW_DEMON"] = "Show Demon menu button"
L["SHOW_CURSE"] = "Show Curse menu button"
L["SHOW_DESTROY_SHARDS"]= "Show Destroy Shards button"
--
L["MENU_GENERAL"] = "General Options"
L["MENU_SPELLS"] = "Spell Menu"
L["MENU_DEMONS"] = "Demons Menu"
L["MENU_CURSES"] = "Curses Menu"
L["MENU_ALWAYS"] = "Always show menus"
L["MENU_AUTO_COMBAT"] = "Automatically display menus while in combat"
L["MENU_CLOSE_CLICK"] = "Close a menu whenever you click on one of its items"
L["MENU_ORIENTATION"] = "Menu orientation"
L["MENU_QUICK_SACRIFICE"] = "Quick Sacrifice : Summon+Sacrifice"
L["MENU_VERT"] = "Change the vertical symmetry of buttons"
L["MENU_BANISH"] = "Size of the Banish button"
--
L["HORIZONTAL"] = "Horizontal"
L["UPWARDS"] = "Upwards"
L["DOWNWARDS"] = "Downwards"
--
L["TIMER_TYPE"] = "Timer type"
L["TIMER_ALPHA"]  = "Transparency of timer bars"
L["TIMER_SPELL"] = "Show the Spell Timer Button"
L["TIMER_LEFT"] = "Show timers on the left side of the button"
L["TIMER_UP"] = "Timers grow upwards"
L["TIMER_REMINDER_TITLE"] = "Reminders"
L["TIMER_REMINDER_HEALTHSTONE"] = "Healthstone reminder (no stone in bags)"
L["TIMER_REMINDER_SOULSTONE"] = "Soulstone reminder (no stone placed)"
L["TIMER_REMINDER_ARMOR"] = "Armor buff reminder"
L["TIMER_REMINDER_SACRIFICE"] = "Demonic Sacrifice reminder (Destruction only)"
L["TIMER_REMINDER_GROUP_RAID_ONLY"] = "Only remind when in group or raid"
--
L["NO_TIMER"] = "No Timer"
L["GRAPHICAL"] = "Graphical"
L["TEXTUAL"] = "Textual"
--
L["MISC_SHARDS_BAG"] = "Put shards in the selected bag."
L["MISC_SHARDS_DESTROY"] = "Destroy all new shards if the bag is full."
L["MISC_BAG"] = "Selection of Soul Shard Container"
L["MISC_SHARDS_MAX"] = "Maximum number of shards to keep"
L["MISC_LOCK"] = "Lock Necrosis"
L["MISC_HIDDEN"] = "Let me see hidden buttons to drag them"
L["MISC_HIDDEN_SIZE"] = "Size of hidden buttons"
-- Functions
L["UNDEAD"] = "Undead"
L["DEMON"] = "Demon"
L["ELEMENTAL"] = "Elemental"
--
L["BACKLASH"] = "Backlash"
L["SHADOW_TRANCE"] = "Shadow Trance"
--L["MOLTENCORE"] = select(1, GetSpellInfo(47247))
--
L["BAG_SOUL_POUCH"] = "Soul Pouch"
L["BAG_SMALL_SOUL_POUCH"] = "Small Soul Pouch"
L["BAG_BOX_OF_SOULS"] = "Box of Souls"
L["BAG_FELCLOTH_BAG"] = "Felcloth Bag"
L["BAG_EBON_SHADOW_BAG"] = "Ebon Shadowbag"
L["BAG_CORE_FELCLOTH_BAG"] = "Core Felcloth Bag"
L["BAG_ABYSSAL_BAG"] = "Abyssal Bag"
--
L["MINOR"] = "Minor"
L["MAJOR"] = "Major"
L["LESSER"] = "Lesser"
L["GREATER"] = "Greater"
--
L["COOLDOWN"] = "Cooldown"
L["RANK"] = "Rank"
L["CREATE"] = "Create"
--
L["ANTI_FEAR_BUFF_FEAR_WARD"]	= "Fear Ward"
L["ANTI_FEAR_BUFF_FORSAKEN"]	= "Will of the Forsaken"
L["ANTI_FEAR_BUFF_FEARLESS"]	= "Fearless"
L["ANTI_FEAR_BUFF_BERSERK"]		= "Berserker Rage"
L["ANTI_FEAR_BUFF_RECKLESS"]	= "Recklessness"
L["ANTI_FEAR_BUFF_WISH"]		= "Death Wish"
L["ANTI_FEAR_BUFF_WRATH"]		= "Bestial Wrath"
L["ANTI_FEAR_BUFF_ICE"]			= "Ice Block"
L["ANTI_FEAR_BUFF_PROTECT"]		= "Divine Protection"
L["ANTI_FEAR_BUFF_SHIELD"]		= "Divine Shield"
L["ANTI_FEAR_BUFF_TREMOR"]		= "Tremor Totem"
L["ANTI_FEAR_BUFF_ABOLISH"]		= "Abolish Magic"
L["ANTI_FEAR_DEBUFF_RECKLESS"]	= "Curse of Recklessness"

-- Speech

--
L["ABOUT_VERSION"] = "Version";
L["ABOUT_AUTHOR"] = "Author";
L["ABOUT_CREDITS"] = "Credits";
L["ABOUT_CATEGORY"] = "Category";
L["ABOUT_EMAIL"] = "E-mail";
L["ABOUT_WEB"] = "Website";
L["ABOUT_LICENSE"] = "License";

---AFK Stand Alone
AFKS_CAMPON = "\124cFFFFEA00CAMPING ON\124r"
AFKS_CAMPOFF = "\124cFFFFEA00CAMPING OFF\124r"

AFKS_NOGUILD = "No Guild"
AFKS_DATEFORMAT = "%d-%d-%d\n%s\n\n%s"


-- Missing UI Labels (from config pages)
L["UNFORTUNATELY_TBC_SHARD_MSG"] = "Unfortunately with TBC, Blizzard has decided to remove the ability for addons to automatically delete shards. Auto-sorting after combat is no longer supported. Now use shard button to manage Shards"
L["OPEN_OPTIONS_OVERLAY"] = "Open Options SpellOverlay"
L["AFK_SCREEN"] = "AFK Screen"
L["MOUNT_DRAG_DROP_INSTRUCTIONS"] = "Select your mounts: drag and drop the Mount into the frame to bind it"
L["OFFSET_X"] = "Offset X"
L["OFFSET_Y"] = "Offset Y"
L["MENU_SPACING"] = "Button spacing"
L["SELECT_MOUNTS"] = "Select your mounts:"
L["OPEN_COLLECTIONS"] = "Open Collections"
L["PAGE_OF_N"] = "Page %d of %d"
L["RESET"] = "Reset"
L["TEST_OVERLAY"] = "Test Overlay"

-- Summon Queue Module
L["SUMMON_QUEUE_LABEL"] = "|c00FFFFFF".."Summon Queue".."|r"
L["SUMMON_QUEUE_ENABLED"] = "Enable Summon Queue"
L["SUMMON_QUEUE_TRIGGER"] = "Trigger Code(s)"
L["SUMMON_QUEUE_TRIGGER_DESC"] = "Chat message(s) to join queue. Separate multiple codes with commas: 123, summon, inv"
L["SUMMON_QUEUE_AUTO_REMOVE"] = "Auto-remove when in range"
L["SUMMON_QUEUE_AUDIO"] = "Audio alerts"
L["SUMMON_QUEUE_SYNC"] = "Sync with other warlocks"
L["SUMMON_QUEUE_WINDOW"] = "Show queue window"
L["SUMMON_QUEUE_ADDED"] = "<player> added to summon queue"
L["SUMMON_QUEUE_REMOVED"] = "<player> removed from queue"
L["SUMMON_QUEUE_YOUR_TURN"] = "Your turn to be summoned!"
L["SUMMON_QUEUE_POSITION"] = "Queue position: <pos>/<total>"
L["SUMMON_QUEUE_CLEAR"] = "Clear queue"
L["SUMMON_QUEUE_MANUAL_ADD"] = "Add target to queue"
L["SUMMON_QUEUE_EMPTY"] = "Queue is empty"
L["SUMMON_QUEUE_MAX_SIZE"] = "Max queue size"
L["SUMMON_QUEUE_RANGE_CHECK"] = "Range check interval (seconds)"
L["SUMMON_QUEUE_SHOW"] = "Summon Queue"
L["ENABLED"] = "Enabled"

-- Version Check Module
L["VERSION_UPDATE_AVAILABLE"] = "Update available"
L["CURRENT_VERSION"] = "Current Version"
L["DOWNLOAD"] = "Download"
L["GITHUB"] = "GitHub"
L["TYPE"] = "Type"
L["VERSION_CHECK_MANUAL"] = "Check for updates manually"
L["CURSEFORGE"] = "CurseForge"
L["UPDATE_AVAILABLE"] = "Update Available"
L["UP_TO_DATE"] = "You are up to date!"
L["VERSION"] = "Version"
L["UPDATE"] = "Update"

-- About Panel
L["ABOUT_SUBTITLE"] = "Warlock UI & Shard Management for World of Warcraft"
L["ABOUT_DESCRIPTION"] = [[
A Word About Necrosis Warlock

Necrosis is much more than just an addon: it's a true gem of the Warlock community, kept alive for years thanks to you, Demonology players. Whether you use it to optimize your spells, manage your demons, or simply make your gameplay smoother, Necrosis has been there for every incantation, every contract… and every victory.

What you see today didn't appear out of thin air: behind every bugfix and every update there are hours of work, passion, and listening. Developers, testers, and contributors who tweak the code, read your feedback, and keep coming back. Without them, Necrosis would just be a memory.

A Big Thank You to the Warlock Community

Thank you to all the Warlocks who play, experiment, test, give feedback, and share your ideas.
Thank you to everyone who opens tickets, reports bugs, suggests new features, or who simply takes the time to say "Thanks, it works!"
And thank you to those who have contributed in the past, even if they're no longer here: your work laid the foundation for what you're using today.

None of this would be possible without you—your presence, your feedback, and your support. You are the real strength of the Warlock community, and it's thanks to you that Necrosis keeps evolving.

Join the Maintenance Effort

If you use Necrosis and enjoy it, feel free to share your feedback, report bugs, suggest improvements, and recommend the addon to new Warlocks.

Together—players, Warlocks, developers, and contributors—we can keep making Necrosis a reliable, efficient, and modern addon for WoW Classic.
]]
L["DOWNLOAD_SUPPORT"] = "Download & Support"
L["CREDITS"] = "Development Team & Credits"
L["ABOUT_CREDITS"] = [[
|c00FFD700Original Author:|r Lomig, lädygaga (Sulfuron EUR)

|c00FFD700Contributors (20+ years):|r
• Tarcalion - Core development & features
• Community Warlocks - Feedback & testing
• Translators - Localization in 8 languages
• Bug Reporters - Quality assurance

|c00FFD700Special Thanks To:|r
• WoW API Documentation Team
• Ace3 Framework Developers
• LibStub & Library Contributors
• The Global Warlock Community

|c00FFD700License:|r GPL v2
|c00FFD700Repository:|r github.com/CKNOEP/Necrosis
]]

-- Summon Queue Messages
L["SQ_MODULE_DISABLED"] = "[SummonQueue] Module disabled"
L["SQ_CHAT_RECEIVED"] = "[SummonQueue] Chat message received:"
L["SQ_QUEUE_FULL"] = "[SummonQueue] Queue is full!"
L["SQ_ADDED_TO_QUEUE"] = "[SummonQueue] Added %s to queue"
L["SQ_INVOKING"] = "[SummonQueue] Invoking: %s"
L["SQ_SPELL_NOT_FOUND"] = "[SummonQueue] Ritual of Summoning (spell 698) not found"
L["SQ_MACRO_CREATED"] = "[SummonQueue] Created macro: %s"
L["SQ_MACRO_INFO"] = "Macro: /target %s + /cast %s"
L["SQ_MACRO_CLICK"] = "Click the macro to invoke, or use: /click %s"
L["SQ_MACRO_FULL"] = "[SummonQueue] Could not create macro - you may have too many macros"
L["SQ_TEST_FILLED"] = "[SummonQueue] Test queue filled with 30 players"
L["SQ_QUEUE_CLEARED"] = "[SummonQueue] Queue cleared"
L["SQ_COMMANDS_HEADER"] = "[SummonQueue] Commands:"
L["SQ_COMMAND_FILL"] = "/sqtest fill - Fill queue with test players"
L["SQ_COMMAND_CLEAR"] = "/sqtest clear - Clear the queue"
L["SQ_LEFT_CLICK"] = "Left Click: /target %s"
L["SQ_RIGHT_CLICK"] = "Right Click: Invoke with %s"

-- Tooltip Labels (for main sphere)
L["TOOLTIP_LEFT_CLICK"] = "Left Click"
L["TOOLTIP_SHIFT_LEFT_CLICK"] = "Shift+Left Click"
L["TOOLTIP_RIGHT_CLICK"] = "Right Click"
L["TOOLTIP_CONFIGURATION"] = "Configuration"
L["TOOLTIP_DRAG"] = "Drag"
L["TOOLTIP_MOVE"] = "Move"
L["TOOLTIP_MIDDLE_CLICK"] = "Middle Click"
L["TOOLTIP_OPEN_BAGS"] = "Open Bags"

-- Stone Labels (for tooltip display)
L["STONE_SOULSTONE_LABEL"] = "Soulstone: "
L["STONE_HEALTHSTONE_LABEL"] = "Healthstone: "
L["STONE_SPELLSTONE_LABEL"] = "Spellstone: "
L["STONE_FIRESTONE_LABEL"] = "Firestone: "
L["STONE_INFERNAL_LABEL"] = "Infernal Stone: "

-- Soul Shard Management Tooltip
L["SHARD_MOUSEWHEEL_HELP"] = "Use MouseWheel to increase or decrease the limit"
L["SHARD_LEFTCLICK_HELP"] = "Use LeftClick to move shard to the specific bag"

-- Spellstone Charges
L["SPELLSTONE_CHARGES"] = "Charges"

-- Demon Cooldown Display
L["DEMON_COOLDOWN"] = "Cooldown : "

-- Timers Options
L["TIMER_SETTINGS"] = "Timer Settings"
L["TIMER_TYPE"] = "Timer Type"
L["SHOW_SPELL_TIMER"] = "Show Timer Button"
L["TIMER_ON_LEFT"] = "Show Timers on Left"
L["TIMER_UPWARD"] = "Show Timers Upward"
L["TIMER_ALPHA"] = "Timer Transparency"
L["SELECT_TIMERS"] = "Select Spell Timers"
L["AFK_SCREEN"] = "AFK Screen"
L["THREAT_METER_ENABLED"] = "Enable Threat Meter (circular indicator)"
L["NECROSISUI_ENABLED"] = "Enable NecrosisUI (advanced framework)"
L["OPEN_OPTIONS_OVERLAY"] = "Open Spell Overlay Options"

-- Sphere options sliders (issue #46)
L["SLIDER_BUTTON_SPACING"] = "Button spacing"
L["SLIDER_BUTTON_SPACING_TIP"] = "Gap between the buttons around the sphere (0.5 = tight, 2.0 = wide)."
L["SLIDER_BUTTON_RADIUS"] = "Distance to sphere"
L["SLIDER_BUTTON_RADIUS_TIP"] = "Distance of the buttons from the sphere center (0.8 = close, 1.2 = far)."

-- Mounts page of the buttons options (issue #46)
L["MOUNTS_PAGE_TITLE"] = "Mounts"
L["MOUNTS_HELP"] = "Select your mounts: drag a mount from your collection onto a slot to bind it."
L["MOUNTS_SLOT_TIP"] = "Drag and drop a mount here."

-- Alert options of the Misc page (issue #46)
L["ALERT_PROC"] = "Shadow Trance / Backlash alerts"
L["ALERT_CREATURE"] = "Banish / Enslave alerts on target"

-- Soul shards over the limit message (issue #46)
L["SHARD_OVER_LIMIT"] = "Soul shards over the limit: right-click the Destroy Shards button to remove the extra ones."

-- Reminders page
L["CONFIG_REMINDER"] = "Reminders"
L["REM_ENABLE"] = "Show the reminder bar"
L["REM_MINUTES"] = "Warn %d min before the end"
L["REM_HEADER_ALWAYS"] = "Always"
L["REM_HEADER_RAID"] = "In raid"
L["REM_PREVIEW"] = "Preview"
L["REM_MOVE"] = "Shift + drag to move"
L["REM_ARMOR"] = "Demon armor"
L["REM_WEAPON"] = "Weapon imbue"
L["REM_SOULLINK"] = "Soul Link"
L["REM_SACRIFICE"] = "Demonic Sacrifice"
L["REM_HEALTHSTONE"] = "Healthstone"
L["REM_SOULSTONE"] = "Soulstone"
L["REM_FOOD"] = "Food"
L["REM_FLASK"] = "Flask"
L["REM_ARCANE"] = "Arcane elixir"
L["REM_SHADOW"] = "Shadow elixir"
L["REM_FIRE"] = "Fire elixir"
L["REM_STATS"] = "Stat elixir"
L["REM_POTION"] = "Spell blast potion"
L["REM_WEAPON_CHOICE"] = "On the weapon"
L["REM_WEAPON_FIRESTONE"] = "Firestone"
L["REM_WEAPON_SPELLSTONE"] = "Spellstone"
L["REM_WEAPON_OIL"] = "Wizard oil"
L["REM_CLICK_APPLY"] = "Click to apply"
L["REM_CLICK_CREATE"] = "Click to create"
L["REM_CLICK_USE"] = "Click to use"
L["REM_CLICK_SACRIFICE"] = "Click to sacrifice your demon"
L["REM_CLICK_SOULSTONE"] = "Click: friendly target, or yourself"
L["REM_SUMMON_FIRST"] = "Summon a demon first"
L["REM_NOT_IN_BAGS"] = "Not in your bags"
L["HIDE_UNLEARNED"] = "Hide spells not learned yet"
L["PRESENCE_UPDATE"] = "Version %s is available (you have %s). Please update."
L["PRESENCE_OPTION"] = "Talk to other Necrosis users (new version notice)"
L["MODERN_LOOK"] = "Appearance"
L["MODERN_THEME"] = "Window colour"
L["MODERN_THEME_VIOLET"] = "Violet"
L["MODERN_THEME_BLUE"] = "Blue"
L["MODERN_THEME_GRAY"] = "Gray"
L["MODERN_SECTION_SEASON"] = "Seasonal"
L["MODERN_SANTA"] = "Santa costume on the sphere (December)"
L["MODERN_SANTA_HINT"] = "Only shown in December. Same as /necsanta."
L["MSG_GROUP"] = "Send the messages to the group channel (party / raid / instance) instead of say"
L["MSG_GROUP_HINT"] = "Unticked, messages are said out loud (/s), which the game allows inside instances only."
L["MODERN_DEFAULT"] = "Use this window for /necrosis and the sphere"
L["MODERN_DEFAULT_HINT"] = "Turn off to go back to the classic window. /necmodern always opens this one."
L["MODERN_SECTION_WINDOW"] = "Options window"
L["MODERN_SECTION_DISPLAY"] = "Display"
L["MODERN_SECTION_ALERTS"] = "Alerts"
L["MODERN_SECTION_HIDDEN"] = "Hidden buttons"
L["MODERN_SECTION_NETWORK"] = "Community"
L["MODERN_OVERLAY_LABEL"] = "On-screen proc effects"
L["MODERN_SOUNDS"] = "Sounds"
L["SND_SECTION_ALERTS"] = "Necrosis alerts"
L["SND_ENABLE"] = "Enable Necrosis sounds"
L["SND_FEAR"] = "Anti-fear sound"
L["SND_BACKLASH"] = "Backlash / Molten Core sound"
L["SND_TRANCE"] = "Shadow Trance sound"
L["SND_ENSLAVE"] = "End of Enslave Demon sound"
L["SND_SOULSTONE"] = "End of Soulstone sound"
L["SND_CHANNEL"] = "Output channel"
L["SND_CHANNEL_HINT"] = "Its volume is set in the game's sound options. Shadow Trance is played by the game itself."
L["SND_TEST"] = "Test"
L["SND_TEST_BUTTON"] = "Play a sound"
L["SND_SECTION_PROC"] = "Proc effects (on screen)"
L["SND_PROC_ON"] = "Play a sound when an effect appears"
L["SND_PROC_CHANNEL"] = "Proc sound channel"
L["SND_SECTION_SPELLS"] = "Spell sounds of the game"
L["SND_SPELLS_NOTE"] = "Mutes the game's sound files of a spell, for everyone who plays them. The groups come from the files' names: try them in game. Takes effect at once."
L["SND_MUTE"] = "Mute"
L["SND_GENERIC"] = "Generic warlock cast sounds"
L["SND_SECTION_CUSTOM"] = "Other sounds (file ID)"
L["SND_CUSTOM_ADD"] = "Sound file ID to mute"
L["SND_CUSTOM_HINT"] = "Type an ID then press Enter. IDs are listed on wow.tools or wowhead (Sounds tab of a spell)."
L["SND_CUSTOM_LIST"] = "Muted IDs"
L["SND_CUSTOM_CLEAR"] = "Unmute all"
L["SND_CUSTOM_COUNT"] = "custom ID(s) muted"
L["MODERN_GRIMOIRE_LABEL"] = "Demon grimoires"
L["MODERN_CLASSIC_NOTE"] = "This page is not available in the new window yet."
L["MODERN_CLASSIC_LABEL"] = "Classic settings"
L["MODERN_CLASSIC_BUTTON"] = "Open classic page"
L["MODERN_SWITCH_TO_MODERN"] = "Modern interface"
L["MODERN_UI_CHOICE"] = "Options window"
L["MODERN_UI_CHOICE_HINT"] = "Used by /necrosis and by a click on the sphere. /necmodern always opens this window."
L["MODERN_CHOOSE_TITLE"] = "Choose your options window"
L["MODERN_CHOOSE_SUB"] = "You can change this whenever you want."
L["MODERN_CHOOSE_CLASSIC"] = "Classic"
L["MODERN_CHOOSE_CLASSIC_TEXT"] = "The window you know: tabs on the side of the original Necrosis panel."
L["MODERN_CHOOSE_CLASSIC_BUTTON"] = "Use the classic window"
L["MODERN_CHOOSE_MODERN"] = "Modern"
L["MODERN_CHOOSE_MODERN_TEXT"] = "Sidebar, switches and sliders, clearer pages, mounts and proc alerts included."
L["MODERN_CHOOSE_MODERN_BUTTON"] = "Use the modern window"
L["MODERN_CHOOSE_NOTE"] = "Later: Appearance page (modern), the button at the top of the classic window, or /necmodern on|off."
L["MODERN_RESET"] = "Reset"
L["MODERN_OVERLAY_PAGE"] = "Proc alerts"
L["MODERN_OVERLAY_MISSING"] = "The on-screen proc effects are not available."
L["OVERLAY_OPACITY"] = "Opacity (0 = off)"
L["OVERLAY_SCALE"] = "Size"
L["OVERLAY_OFFSET"] = "Distance from the character"
L["OVERLAY_X"] = "Horizontal position"
L["OVERLAY_Y"] = "Vertical position"
L["OVERLAY_SECTION_TIMER"] = "Countdown"
L["OVERLAY_COUNTDOWN_VISUAL"] = "Visual countdown"
L["OVERLAY_COUNTDOWN_TEXT"] = "Countdown text size (0 = off)"
L["OVERLAY_SECTION_GLOW"] = "Action bars and test"
L["OVERLAY_GLOW"] = "Glowing buttons"
L["OVERLAY_GLOW_HINT"] = "Highlight the action buttons of the spells that proc."
L["OVERLAY_TEST"] = "Preview the effects"
L["OVERLAY_TEST_BUTTON"] = "Start / stop"
L["OVERLAY_TEST_HINT"] = "Shows sample effects until you stop them or close the window."
L["OVERLAY_ADVANCED_HINT"] = "Advanced: choices for each spell."
