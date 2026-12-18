--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

local L = LibStub("AceLocale-3.0"):NewLocale(NECROSIS_ID,"deDE")
if not L then return end

L["NECROSIS"] = "Necrosis";
L["NECROSIS_ONLY"] = "Necrosis";
L["NECROSIS_DEBUG"] = "<Necrosis>";
L["NECROSIS_PRINT"] = "Necrosis";

-- Configuration
L["HEALTHSTONE_COOLDOWN"] = "Gesundheitsstein Cooldown"
L["USE"] = "Use"
L["TRADE"] = "Trade"
L["NECROSIS_LABEL"] = "|c00FFFFFF".."Necrosis".."|r"
L["YES"] = "Ja"
L["NO"] = "Nein"
L["ON"] = "An"
L["OFF"] = "Aus"
--
L["SOUL_SHARD"] = "Seelensplitter"
L["SOUL_SHARD_LABEL"] = "Seelensplitter: "
L["INFERNAL_STONE"] = "H\195\182llenstein"
L["INFERNAL_STONE_LABEL"] = "H\195\182llensteine: "
L["DEMONIAC_STONE"] = "D\195\164monenstatuette"
L["DEMONIAC_STONE_LABEL"] = "D\195\164monen-Statuetten: "
L["SOUL_STONE"] = "Seelenstein"
L["SOUL_STONE_LABEL"] = "\nSeelenstein: "
L["HEALTH_STONE"] = "Gesundheitsstein"
L["HEALTH_STONE_LABEL"] = "Gesundheitsstein: "
L["SPELL_STONE"] = "Zauberstein"
L["SPELL_STONE_LABEL"] = "Zauberstein: "
L["FIRE_STONE"] = "Feuerstein"
L["FIRE_STONE_LABEL"] = "Feuerstein: "
L["CURRENT_DEMON"] = "D\195\164mon: "
L["ENSLAVED_DEMON"] = "D\195\164mon: Versklavter"
L["NO_CURRENT_DEMON"] = "D\195\164mon: Keiner"
L["HEARTH_STONE"] = "Ruhestein"
--
L["SOULSTONE_TEXT_1"] = "Rechte Maustaste zum herstellen"
L["SOULSTONE_TEXT_2"] = "Linke Maustaste zum benutzten"
L["SOULSTONE_TEXT_3"] = "Benutzt\nRechte Maustaste zum wiederherstellen"
L["SOULSTONE_TEXT_4"] = "Warten"
L["FORCE_ENGLISH"] = "Erzwinge englische Sprache"
L["SOULSTONE_RITUAL"] = "|c00FFFFFF".."Shift+Click to cast the Ritual of Summoning".."|r"
L["HEALTHSTONE_TEXT_1_1"] = "Rechte Maustaste zum herstellen"
L["HEALTHSTONE_TEXT_1_2"] = "Linke Maustaste zum benutzten"
L["HEALTHSTONE_TEXT_2"] = "Mittlerer Maustaste oder Strg+rechte Maustaste zum handeln"
L["HEALTHSTONE_RITUAL"] = "|c00FFFFFF".."Shift+Klick um das Ritual der Seelen zu zaubern".."|r"
L["SPELLSTONE_TEXT_1"] = "Rechte Maustaste zum herstellen"
L["SPELLSTONE_TEXT_2"] = "Im Inventar\nLinke Maustaste zum benutzten"
L["SPELLSTONE_TEXT_3"] = "Benutzt"
L["SPELLSTONE_TEXT_4"] = "Benutzt\n Maustaste zum herstellen"
L["FIRESTONE_TEXT_1"] = "Rechte Maustaste zum herstellen"
L["FIRESTONE_TEXT_2"] = "Im Inventar\nLinke Maustaste zum benutzten"
L["FIRESTONE_TEXT_3"] = "Benutzt"
L["FIRESTONE_TEXT_4"] = "Benutzt\n Maustaste zum herstellen"
L["SPELLTIMER_LABEL"] = "|c00FFFFFF".."Spruchdauer".."|r"
L["SPELLTIMER_TEXT"] = "Aktive Spr\195\188che auf dem Ziel"
L["SPELLTIMER_RIGHT"] = "Rechtsklick f\195\188r Ruhestein nach "
L["SHADOW_TRANCE_LABEL"] = "|c00FFFFFF".."Schatten Trance".."|r"
L["BACKLASH_LABEL"] = "|c00FFFFFF".."Heimzahlen".."|r"
L["BANISH_TEXT"] = "Rechtsklick f\195\188r Rang 1"
-- Pets
L["IMP_LABEL"] = "|c00FFFFFF".."Wichtel".."|r"
L["IMP"] = "Wichtel"
L["VOIDWALKER_LABEL"] = "|c00FFFFFF".."Leerwandler".."|r"
L["VOIDWALKER"] = "Leerwandler"
L["SUCCUBUS_LABEL"] = "|c00FFFFFF".."Sukkubus".."|r"
L["SUCCUBUS"] = "Sukkubus"
L["INCCUBUS_LABEL"] = "|c00FFFFFF".."Inkkubus".."|r"
L["INCCUBUS"] = "Inkkubus"
L["FELHUNTER_LABEL"] = "|c00FFFFFF".."Teufelsj\195\164ger".."|r"
L["FELHUNTER"] = "Teufelsj\195\164ger"
L["FELGUARD_LABEL"] = "|c00FFFFFF".."Teufelswache".."|r"
L["FELGUARD"] = "Teufelswache"
L["INFERNAL_LABEL"] = "|c00FFFFFF".."H\195\182llenbestie".."|r"
L["INFERNAL"] = "H\195\182llenbestie"
L["DOOMGUARD_LABEL"] = "|c00FFFFFF".."Verdammniswache".."|r"
L["DOOMGUARD"] = "Verdammniswache"
-- 
L["MOUNTS_LABEL"] = "|c00FFFFFF".."Mounts".."|r"
L["MOUNT_TEXT"] = "Left click to summon Dreadsteed\nRight click to summon Felsteed"
L["BUFF_MENU_LABEL"] = "|c00FFFFFF".."Spruch Men\195\188|r".."|r"
L["BUFF_MENU_TEXT_1"] = "Rechtsklick um das Men\195\188 zu \195\182ffnen"
L["BUFF_MENU_TEXT_2"] = "Automatischer Modus: Wird beim verlassen des Kampfes geschlossen"
L["PET_MENU_LABEL"] = "|c00FFFFFF".."D\195\164monen Men\195\188".."|r"
L["PET_MENU_TEXT_1"] = "Rechtsklick um das Men\195\188 zu \195\182ffnen"
L["PET_MENU_TEXT_2"] = "Automatischer Modus: Wird beim verlassen des Kampfes geschlossen"
L["CURSE_MENU_LABEL"] = "|c00FFFFFF".."Fluch Men\195\188".."|r"
L["CURSE_MENU_TEXT_1"] = "Rechtsklick um das Men\195\188 zu \195\182ffnen"
L["CURSE_MENU_TEXT_2"] = "Automatischer Modus: Wird beim verlassen des Kampfes geschlossen"
L["DOMINATION_COOLDOWN"] = "Mit der rechten Taste klicken f\195\188r eine schnelle Beschw\195\182rung"
--
L["SOUND_FEAR"] = "Interface\\AddOns\\Necrosis\\sounds\\Fear-En.mp3"
L["SOUND_SOUL_STONE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\SoulstoneEnd-En.mp3"
L["SOUND_ENSLAVE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\EnslaveDemonEnd-En.mp3"
L["SOUND_SHADOW_TRANCE"] = "Interface\\AddOns\\Necrosis\\sounds\\ShadowTrance-En.mp3"
L["SOUND_BACKLASH"] = "Interface\\AddOns\\Necrosis\\sounds\\Backlash-Fr.mp3"
--
L["PROC_SHADOW_TRANCE"] = "<white>S<lightPurple1>c<lightPurple2>h<purple>a<darkPurple1>tt<darkPurple2>en<darkPurple1>tr<purple>a<lightPurple2>n<lightPurple1>c<white>e"
L["PROC_BACKLASH"] = "<white>H<lightPurple1>e<lightPurple2>i<purple>m<darkPurple1>z<darkPurple2>a<darkPurple1>h<purple>l<lightPurple2>e<lightPurple1>n"
L["PROC_MOLTENCORE"] = "<white>M<lightPurple1>o<lightPurple2>l<purple>t<darkPurple1>e<darkPurple2>n<darkPurple1>c<purple>o<lightPurple2>r<lightPurple1>e"

L["BAG_FULL_PREFIX"] = "Dein "
L["BAG_FULL_SUFFIX"] = " ist voll !"
L["BAG_FULL_DESTROY_PREFIX"] = " ist voll; folgende Seelensplitter werden zerst\195\182rt !"
L["INTERFACE_WELCOME"] = "<white>/necrosis f\195\188r das Einstellungsmen\195\188"
L["RETAIL_ANNOUNCEMENT"] = "|cffff6600🔥 Das Ritual ist vollendet! Necrosis ist zu RETAIL aufgestiegen! 🔥|r\n|cffffffff Eure finsteren Wünsche interessieren uns - teilt eure dämonischen Sehnsüchte!|r"
L["INTERFACE_TOOLTIP_ON"] = "Tooltips an"
L["INTERFACE_TOOLTIP_OFF"] = "Tooltips aus"
L["INTERFACE_MESSAGE_ON"] = "Chat Nachrichten an"
L["INTERFACE_MESSAGE_OFF"] = "Chat Nachrichten aus"
L["INTERFACE_DEFAULT_CONFIG"] = "<lightYellow>Standard-Einstellungen geladen."
L["INTERFACE_USER_CONFIG"] = "<lightYellow>Einstellungen geladen."
L["HELP_1"] = "/necrosis <lightOrange>recall<white> -- <lightBlue>Zentriere Necrosis und alle Buttons in der Mitte des Bildschirms"
L["HELP_2"] = "/necrosis <lightOrange>reset<white> -- <lightBlue>Setzt Necrosis komplett auf Grundeinstellungen zur\195\188ck"
L["INFO_FEAR_PROTECT"] = "Dein Ziel hat Fear-Protection!!!"
L["INFO_ENSLAVE_BREAK"] = "Dein D\195\164mon hat seine Ketten gebrochen..."
L["INFO_SOUL_STONE_END"] = "<lightYellow>Dein Seelenstein ist ausgelaufen."
--
L["CONFIG_MESSAGE"] = "Nachrichten Einstellungen"
L["CONFIG_SPHERE"] = "Sph\195\164re Einstellungen"
L["CONFIG_BUTTON"] = "Buttons Einstellungen"
L["CONFIG_MENU"] = "Men\195\188s Einstellungen"
L["CONFIG_TIMER"] = "Timer Einstellungen"
L["CONFIG_MISC"] = "Sonstiges"
--
L["MSG_POSITION"] = "<- Hier werden Nachrichten von Necrosis erscheinen ->"
L["MSG_SHOW_TIPS"] = "Zeige Tooltips"
L["MSG_SHOW_SYS"] = "Zeige Nachrichten von Necrosis im System Frame"
L["MSG_RANDOM"] = "Zuf\195\164llige Spr\195\188che"
L["MSG_USE_SHORT"] = "Benutzte kurze Nachrichten"
L["MSG_RANDOM_SUMMONS"] = "Aktiviere zufällige Reden für das Ritual der Beschwörung"
L["MSG_RANDOM_SOULSTONE"] = "Aktiviere zufällige Reden, wenn du Seelenstein wirkst"
L["MSG_RANDOM_DEMON"] = "Zuf\195\164llige Spr\195\188che f\195\188r D\195\164monen auch"
L["MSG_RANDOM_STEED"] = "Zuf\195\164llige Spr\195\188che f\195\188r Mount auch"
L["MSG_RANDOM_SOULS"] = "Zuf\195\164llige Spr\195\188che f\195\188r das Ritual der Seelen aktivieren"
L["MSG_SOUNDS"] = "Aktiviere Sounds"
L["MSG_WARN_FEAR"] = "Warnung, wenn Ziel immun gegen\195\188ber Fear ist"
L["MSG_WARN_BANISH"] = "Warnung, wenn ein Ziel verbannt\\versklavt werden kann"
L["MSG_WARN_TRANCE"] = "Warnung, wenn Trance/Backlash/Moltencore eintritt"
--
L["SPHERE_SIZE"] = "Gr\195\182\195\159e der Sph\195\164re"
L["SPHERE_SKIN"] = "Aussehen der Necrosis Sph\195\164re"
L["SPHERE_EVENT"] = "Anzeige in der grafischen Sph\195\164re"
L["SPHERE_SPELL"] = "Zauber der durch Klick auf die\nSph\195\164re gewirkt wird"
L["SPHERE_COUNTER"] = "Zeige die gew\195\164hlte Anzeige in der Sph\195\164re"
L["SPHERE_STONE"] = "Anzeige w\195\164hlen:"
--	Colour
L["PINK"] = "Pink"
L["BLUE"] = "Blau"
L["ORANGE"] = "Orange"
L["TURQUOISE"] = "T\195\188rkis"
L["PURPLE"] = "Lila"
L["666"] = "666"
L["X"] = "X"
-- Count
L["SOUL_SHARDS"] = "Seelensplitter"
L["DEMON_SUMMON_STONES"] = "D\195\164monenen-Beschw\195\182rungs-Stein"
L["REZ_TIMER"] = "Wiederbelebungs-Timer"
L["MANA"] = "Mana"
L["HEALTH"] = "Gesundheit"
-- Buttons
L["BUTTONS_ROTATION"] = "Rotation der Buttons"
L["BUTTONS_STICK"] = "Fixiere die Buttons um die Sph\195\164re"
L["BUTTONS_MOUNT"] = "Use my own mounts"
L["BUTTONS_SELECTION"] = "Selection of buttons to be shown"
L["BOUTONS_PIERRES"] = "Stein-Schaltflaechen"
L["BOUTONS_ACTION"] = "Aktions-Schaltflaechen"
L["MOUNTS_TITLE"] = "Reittiere"
L["BUTTONS_LEFT"] = "Left click"
L["BUTTONS_RIGHT"] = "Right click"
--
L["SHOW_FIRE_STONE"] = "Zeige den Feuerstein Button"
L["SHOW_SPELL_STONE"] = "Zeige den Zauberstein Button"
L["SHOW_HEALTH_STONE"] = "Zeige den Gesundheitsstein Button"
L["SHOW_SOUL_STONE"] = "Zeige den Seelenstein Button"
L["SHOW_SPELL"] = "Zeige den Spruch Men\195\188 Button"
L["SHOW_STEED"] = "Zeige den Mount Button"
L["SHOW_DEMON"] = "Zeige den D\195\164monen Men\195\188 Button"
L["SHOW_CURSE"] = "Zeige den Fluch Men\195\188 Button"
--
L["MENU_GENERAL"] = "Allgemeine Einstellungen"
L["MENU_SPELLS"] = "Spruch Men\195\188"
L["MENU_DEMONS"] = "D\195\164monen Men\195\188"
L["MENU_CURSES"] = "Fluch Men\195\188"
L["MENU_ALWAYS"] = "Zeige die Men\195\188s permanent"
L["MENU_AUTO_COMBAT"] = "Men\195\188s im Kampf automatisch \195\182ffnen"
L["MENU_CLOSE_CLICK"] = "Schließe das Men\195\188, sobald ein Button geklickt wurde"
L["MENU_ORIENTATION"] = "Ausrichtung des Men\195\188s"
L["MENU_VERT"] = "Ver\195\164ndert die Vertikale Symmetrie der Buttons"
L["MENU_BANISH"] = "Gr\195\182\195\159e des Verbannen Button"
--
L["HORIZONTAL"] = "Horizontal"
L["UPWARDS"] = "Aufw\195\164rts"
L["DOWNWARDS"] = "Abw\195\164rts"
--
L["TIMER_TYPE"] = "Timer Typ"
L["TIMER_SPELL"] = "Zeige den Timer Button"
L["TIMER_LEFT"] = "Zeige die Timer auf der linken Seite des Knopfes"
L["TIMER_UP"] = "Neue Timer oberhalb der bestehenden Timer anzeigen"
--
L["NO_TIMER"] = "Kein"
L["GRAPHICAL"] = "Graphische"
L["TEXTUAL"] = "Texttimer"
--
L["MISC_SHARDS_BAG"] = "Lege die Seelensplitter in die ausgew\195\164hlte Tasche."
L["MISC_SHARDS_DESTROY"] = "Zerst\195\182re neue Seelensplitter,\nwenn die Tasche voll ist."
L["MISC_BAG"] = "W\195\164hle die Seelensplitter-Tasche"
L["MISC_SHARDS_MAX"] = "Maximale Anzahl der zu behaltenden Splitter:"
L["MISC_LOCK"] = "Sperre Necrosis"
L["MISC_HIDDEN"] = "Zeige versteckte Buttons um sie zu verschieben"
L["MISC_HIDDEN_SIZE"] = "Gr\195\182\195\159e des versteckten Buttons"
-- Functions
L["UNDEAD"] = "Untoter"
L["DEMON"] = "D\195\164mon"
L["ELEMENTAL"] = "Elementar"
--
L["BACKLASH"] = "Heimzahlen"
L["SHADOW_TRANCE"] = "Schattentrance"
--
L["BAG_SOUL_POUCH"] = "Kleiner Seelenbeutel"
L["BAG_SMALL_SOUL_POUCH"] = "Seelenkasten"
L["BAG_BOX_OF_SOULS"] = "Seelenbeutel"
L["BAG_FELCLOTH_BAG"] = "Teufelsstofftasche"
L["BAG_EBON_SHADOW_BAG"] = "Abgr\195\188ndige Tasche"
L["BAG_CORE_FELCLOTH_BAG"] = "Kernteufelsstofftasche"
L["BAG_ABYSSAL_BAG"] = "Schwarzschattentasche"
--
L["MINOR"] = "schwach"
L["MAJOR"] = "gering"
L["LESSER"] = "gro/195/159"
L["GREATER"] = "erheblich"
--
L["COOLDOWN"] = "Cooldown"
L["RANK"] = "Rang"
L["CREATE"] = "herstellen"
--
L["ANTI_FEAR_BUFF_FEAR_WARD"]	= "Furchtzauberschutz"
L["ANTI_FEAR_BUFF_FORSAKEN"]	= "Wille der Verlassenen"
L["ANTI_FEAR_BUFF_FEARLESS"]	= "Furchtlos"
L["ANTI_FEAR_BUFF_BERSERK"]		= "Berserkerwut"
L["ANTI_FEAR_BUFF_RECKLESS"]	= "Tollk\195\188hnheit"
L["ANTI_FEAR_BUFF_WISH"]		= "Todeswunsch"
L["ANTI_FEAR_BUFF_WRATH"]		= "Zorn des Wildtieres"
L["ANTI_FEAR_BUFF_ICE"]			= "Eisblock"
L["ANTI_FEAR_BUFF_PROTECT"]		= "G\195\182ttlicher Schutz"
L["ANTI_FEAR_BUFF_SHIELD"]		= "Gottesschild"
L["ANTI_FEAR_BUFF_TREMOR"]		= "Totem des Erdsto\195\159es"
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

-- NecrosisUI
L["THREAT_METER_ENABLED"] = "Threat Meter aktivieren (kreisformiger Indikator)"
L["NECROSISUI_ENABLED"] = "NecrosisUI aktivieren (erweiterter Rahmen)"

-- Missing translations (added automatically)
L["SPHERE_SPELL2"] = "Von der Sphäre ausgelöster Zauber (Umschalt+Klick)"
L["SPHERE_SPELL_RIGHTCLICK"] = "Rechtsklick auf Sphäre zum Löschen des Überbestands"
L["SPHERE_SPELL_RIGHTCLICK_L2"] = "Strg+Linksklick zum Öffnen des Konfigurationsmenüs"
L["SPHERE_SPELL+CTRL"] = "Optionsmenü öffnen"
L["BUTTONS_CTRL-LEFT"] = "Begleiter Strg+Linksklick"
L["BUTTONS_CTRL-RIGHT"] = "Begleiter Strg+Rechtsklick"
L["BUTTONS_L"] = "Begleiter Linksklick"
L["BUTTONS_R"] = "Begleiter Rechtsklick"
L["CATA"] = "Kataklysmus"
L["PURPLE2"] = "Purple2"
-- Sphere skins (all 8 colors)
L["ROSE"] = "Pink"
L["BLEU"] = "Blue"
L["VIOLET1"] = "Purple"
L["VIOLET2"] = "Purple2"
L["MENU_QUICK_SACRIFICE"] = "Schnelles Opfer"
L["TIMER_ALPHA"] = "Timer-Transparenz"
L["SPEECH_API"] = "Sprachsyntheseapi"
L["SHOW_DESTROY_SHARDS"] = "Zerstöre Shards-Button anzeigen"

-- Missing UI Labels (from config pages)
L["UNFORTUNATELY_TBC_SHARD_MSG"] = "Leider hat Blizzard mit TBC beschlossen, die Möglichkeit für Add-ons zu entfernen, Shards automatisch zu löschen. Auto-Sorting nach Kampf wird nicht mehr unterstützt. Verwenden Sie jetzt die Shard-Schaltfläche, um Shards zu verwalten"
L["OPEN_OPTIONS_OVERLAY"] = "Optionen SpellOverlay öffnen"
L["AFK_SCREEN"] = "AFK-Bildschirm"
L["MOUNT_DRAG_DROP_INSTRUCTIONS"] = "Wählen Sie Ihre Begleiter: Ziehen Sie den Begleiter in den Rahmen, um ihn zu binden"
L["OFFSET_X"] = "Versatz X"
L["OFFSET_Y"] = "Versatz Y"
L["MENU_SPACING"] = "Abstand der Tasten"
L["SELECT_MOUNTS"] = "Wählen Sie Ihre Begleiter:"
L["OPEN_COLLECTIONS"] = "Sammlungen öffnen"
L["PAGE_OF_N"] = "Seite %d von %d"
L["RESET"] = "Zurücksetzen"
L["TEST_OVERLAY"] = "Overlay testen"

-- Summon Queue Module
L["SUMMON_QUEUE_LABEL"] = "|c00FFFFFF".."Beschwörungs-Warteschlange".."|r"
L["SUMMON_QUEUE_ENABLED"] = "Beschwörungs-Warteschlange aktivieren"
L["SUMMON_QUEUE_TRIGGER"] = "Auslösecodes"
L["SUMMON_QUEUE_TRIGGER_DESC"] = "Chatnachricht(en) zum Beitreten. Mehrere Codes durch Kommas trennen: 123, summon, inv"
L["SUMMON_QUEUE_AUTO_REMOVE"] = "Automatisch entfernen in Reichweite"
L["SUMMON_QUEUE_AUDIO"] = "Audio-Benachrichtigungen"
L["SUMMON_QUEUE_SYNC"] = "Mit anderen Hexenmeistern synchronisieren"
L["SUMMON_QUEUE_SHOW"] = "Warteschlange"
L["SUMMON_QUEUE_WINDOW"] = "Warteschlangen-Fenster anzeigen"
L["SUMMON_QUEUE_ADDED"] = "<player> zur Beschwörungs-Warteschlange hinzugefügt"
L["SUMMON_QUEUE_REMOVED"] = "<player> aus der Warteschlange entfernt"
L["SUMMON_QUEUE_YOUR_TURN"] = "Sie sind an der Reihe, beschworen zu werden!"
L["SUMMON_QUEUE_POSITION"] = "Position in Warteschlange: <pos>/<total>"
L["SUMMON_QUEUE_CLEAR"] = "Warteschlange leeren"
L["SUMMON_QUEUE_MANUAL_ADD"] = "Ziel hinzufügen"
L["SUMMON_QUEUE_EMPTY"] = "Warteschlange ist leer"

-- Version Check Module
L["VERSION_UPDATE_AVAILABLE"] = "Update verfügbar"
L["CURRENT_VERSION"] = "Aktuelle Version"
L["DOWNLOAD"] = "Herunterladen"
L["GITHUB"] = "GitHub"
L["TYPE"] = "Eingeben"
L["VERSION_CHECK_MANUAL"] = "Überprüfen Sie manuell auf Updates"
L["CURSEFORGE"] = "CurseForge"
L["UPDATE_AVAILABLE"] = "Update verfügbar"
L["UP_TO_DATE"] = "Sie haben die aktuelle Version!"
L["VERSION"] = "Version"
L["UPDATE"] = "Aktualisieren"

-- About Panel
L["ABOUT_SUBTITLE"] = "Hexer-UI und Seelensplitter-Verwaltung"
L["ABOUT_DESCRIPTION"] = [[
Necrosis ist das ultimative Hexer-Addon mit umfassender UI-Verwaltung für Seelensplitter, Zauber, Dämonenbefehle, Buffs, Flüche und Timer. Über 20 Jahre kontinuierliche Entwicklung und Community-Unterstützung.

Dieses Addon bietet eine radiale Schaltflächenoberfläche, grafische Seelensplitter-Anzeige, umfangreiche Anpassungsmöglichkeiten und erweiterte Funktionen wie Beschwörungswarteschlangen-Management mit Raid-Synchronisation.

Mit Leidenschaft für die Hexer-Community entwickelt.
]]
L["DOWNLOAD_SUPPORT"] = "Download und Support"
L["CREDITS"] = "Entwicklungsteam und Credits"
L["ABOUT_CREDITS"] = [[
|c00FFD700Originalautor:|r Lomig, lädygaga (Sulfuron EUR)

|c00FFD700Mitwirkende (20+ Jahre):|r
• Tarcalion - Kernentwicklung und Features
• Hexer-Community - Feedback und Tests
• Übersetzer - Lokalisierung in 8 Sprachen
• Bug-Reporter - Qualitätssicherung

|c00FFD700Besonderer Dank An:|r
• WoW API Dokumentationsteam
• Ace3 Framework-Entwickler
• LibStub und Library-Beiträger
• Globale Hexer-Community

|c00FFD700Lizenz:|r GPL v2
|c00FFD700Datenbank:|r github.com/CKNOEP/Necrosis
]]

-- Tooltip Labels (for main sphere)
L["TOOLTIP_LEFT_CLICK"] = "Linksklick"
L["TOOLTIP_SHIFT_LEFT_CLICK"] = "Shift+Linksklick"
L["TOOLTIP_RIGHT_CLICK"] = "Rechtsklick"
L["TOOLTIP_CONFIGURATION"] = "Konfiguration"
L["TOOLTIP_DRAG"] = "Drag"
L["TOOLTIP_MOVE"] = "Verschieben"

-- Stone Labels (for tooltip display)
L["STONE_SOULSTONE_LABEL"] = "Seelenstart: "
L["STONE_HEALTHSTONE_LABEL"] = "Gesundheitsstein: "
L["STONE_SPELLSTONE_LABEL"] = "Zauberstein: "
L["STONE_FIRESTONE_LABEL"] = "Feuerstein: "
L["STONE_INFERNAL_LABEL"] = "Höllenstein: "

-- Soul Shard Management Tooltip
L["SHARD_MOUSEWHEEL_HELP"] = "Verwenden Sie das Mausrad, um die Grenze zu erhöhen oder zu verringern"
L["SHARD_LEFTCLICK_HELP"] = "Verwenden Sie Linksklick, um den Seelenschafts in den bestimmten Beutel zu verschieben"

-- Spellstone Charges
L["SPELLSTONE_CHARGES"] = "Ladungen"

-- Demon Cooldown Display
L["DEMON_COOLDOWN"] = "Abklingzeit : "

-- Summon Queue Config UI
L["ENABLED"] = "Aktiviert"
L["OPTIONS"] = "Optionen"
L["SETTINGS"] = "Einstellungen"
L["SUMMON_QUEUE_SHOW"] = "Warteschlange"

-- Additional Skin Colors (German)
if not L["ROSE"] then
L["ROSE"] = "Rosa"
L["BLEU"] = "Blau"
L["VIOLET1"] = "Violett"
L["VIOLET2"] = "Violett 2"
L["X"] = "Spezial"
end

-- Sphere options sliders (issue #46)
L["SLIDER_BUTTON_SPACING"] = "Buttonabstand"
L["SLIDER_BUTTON_SPACING_TIP"] = "Abstand zwischen den Buttons rund um die Kugel (0.5 = eng, 2.0 = weit)."
L["SLIDER_BUTTON_RADIUS"] = "Entfernung zur Kugel"
L["SLIDER_BUTTON_RADIUS_TIP"] = "Entfernung der Buttons vom Mittelpunkt der Kugel (0.8 = nah, 1.2 = weit entfernt)."

-- Mounts page of the buttons options (issue #46)
L["MOUNTS_PAGE_TITLE"] = "Reittiere"
L["MOUNTS_HELP"] = "Wähle deine Reittiere: Ziehe ein Reittier aus deiner Sammlung auf einen Platz, um es zuzuweisen."
L["MOUNTS_SLOT_TIP"] = "Ziehe ein Reittier hierher."

-- Alert options of the Misc page (issue #46)
L["ALERT_PROC"] = "Schattentrance- / Rückschlag-Warnungen"
L["ALERT_CREATURE"] = "Verbannen-/Versklaven-Warnungen am Ziel"

-- Destroy Shards button tooltip (issue #46)
L["DESTROY_SHARD_MENU_LABEL"] = "|c00FF99FF".."Seelensplitter zerstören".."|r"
L["DESTROY_SHARD_MENU_TEXT"] = "Rechtsklick: Seelensplitter bis zum Limit zerstören : "

-- Soul shards over the limit message (issue #46)
L["SHARD_OVER_LIMIT"] = "Seelensplitter über dem Limit: Rechtsklick auf die Schaltfläche „Seelensplitter zerstören“, um den Überschuss zu entfernen."
