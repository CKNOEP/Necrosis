--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

local L = LibStub("AceLocale-3.0"):NewLocale(NECROSIS_ID,"zhTW")
if not L then return end

L["NECROSIS"] = "Necrosis";
L["NECROSIS_ONLY"] = "Necrosis";
L["NECROSIS_DEBUG"] = "<Necrosis>";
L["NECROSIS_PRINT"] = "Necrosis";

-- Configuration
L["HEALTHSTONE_COOLDOWN"] = "治療石冷卻時間"
L["USE"] = "使用"
L["TRADE"] = "交易"
L["NECROSIS_LABEL"] = "|c00FFFFFF".."Necrosis".."|r"
L["YES"] = "是"
L["NO"] = "否"
L["ON"] = "開"
L["OFF"] = "關"
--
L["SOUL_SHARD"] = "靈魂裂片"
L["SOUL_SHARD_LABEL"] = "靈魂碎片: "
L["INFERNAL_STONE"] = "地獄火石"
L["INFERNAL_STONE_LABEL"] = "地獄火石: "
L["DEMONIAC_STONE"] = "惡魔雕像"
L["DEMONIAC_STONE_LABEL"] = "惡魔雕像: "
L["SOUL_STONE"] = "靈魂石"
L["SOUL_STONE_LABEL"] = "\n靈魂石: "
L["HEALTH_STONE"] = "治療石"
L["HEALTH_STONE_LABEL"] = "治療石: "
L["SPELL_STONE"] = "法術石"
L["SPELL_STONE_LABEL"] = "法術石: "
L["FIRE_STONE"] = "火焰石"
L["FIRE_STONE_LABEL"] = "火焰石: "
L["CURRENT_DEMON"] = "惡魔: "
L["ENSLAVED_DEMON"] = "惡魔: 奴役"
L["NO_CURRENT_DEMON"] = "惡魔: 無"
L["HEARTH_STONE"] = "爐石"
--
L["SOULSTONE_TEXT_1"] = "製造"
L["SOULSTONE_TEXT_2"] = "使用"
L["SOULSTONE_TEXT_3"] = "已使用"
L["SOULSTONE_TEXT_4"] = "等待中"
L["FORCE_ENGLISH"] = "強制英文語言"
L["SOULSTONE_RITUAL"] = "|c00FFFFFF".."Shift+Click to cast the Ritual of Summoning".."|r"
L["HEALTHSTONE_TEXT_1_1"] = "製造"
L["HEALTHSTONE_TEXT_1_2"] = "使用"
L["HEALTHSTONE_TEXT_2"] = "按中鍵或是Ctrl-左鍵交易"
L["HEALTHSTONE_RITUAL"] = "|c00FFFFFF".."Shift+左鍵施放靈魂儀式".."|r"
L["SPELLSTONE_TEXT_1"] = "按右鍵製造"
L["SPELLSTONE_TEXT_2"] = "按左鍵使用"
L["SPELLSTONE_TEXT_3"] = "已使用"
L["SPELLSTONE_TEXT_4"] = "已使用\點擊製造"
L["FIRESTONE_TEXT_1"] = "按右鍵製造"
L["FIRESTONE_TEXT_2"] = "按左鍵使用"
L["FIRESTONE_TEXT_3"] = "已使用"
L["FIRESTONE_TEXT_4"] = "已使用\點擊製造"
L["SPELLTIMER_LABEL"] = "|c00FFFFFF".."法術持續時間".."|r"
L["SPELLTIMER_TEXT"] = "啟用對目標的法術計時"
L["SPELLTIMER_RIGHT"] = "右鍵使用爐石到 "
L["SHADOW_TRANCE_LABEL"] = "|c00FFFFFF".."暗影冥思".."|r"
L["BACKLASH_LABEL"] = "|c00FFFFFF".."反衝".."|r"
L["BANISH_TEXT"] = "按右鍵施放等級1"
-- Pets
L["IMP_LABEL"] = "|c00FFFFFF".."小鬼".."|r"
L["IMP"] = "小鬼"
L["VOIDWALKER_LABEL"] = "|c00FFFFFF".."虛空行者".."|r"
L["VOIDWALKER"] = "虛無行者"
L["SUCCUBUS_LABEL"] = "|c00FFFFFF".."魅魔".."|r"
L["SUCCUBUS"] = "魅魔"
L["INCCUBUS_LABEL"] = "|c00FFFFFF".."男魔".."|r"
L["INCCUBUS"] = "男魔"
L["FELHUNTER_LABEL"] = "|c00FFFFFF".."地獄獵犬".."|r"
L["FELHUNTER"] = "惡魔獵犬"
L["FELGUARD_LABEL"] = "|c00FFFFFF".."地獄守衛".."|r"
L["FELGUARD"] = "惡魔守衛"
L["INFERNAL_LABEL"] = "|c00FFFFFF".."地獄火".."|r"
L["INFERNAL"] = "地獄火"
L["DOOMGUARD_LABEL"] = "|c00FFFFFF".."末日守衛".."|r"
L["DOOMGUARD"] = "末日守衛"
-- 
L["MOUNTS_LABEL"] = "|c00FFFFFF".."坐騎".."|r"
L["MOUNT_TEXT"] = "右鍵施放等級1"
L["BUFF_MENU_LABEL"] = "|c00FFFFFF".."法術選單".."|r"
L["BUFF_MENU_TEXT_1"] = "右鍵保持選單開啟"
L["BUFF_MENU_TEXT_2"] = "自動模式：脫離戰鬥後自動關閉"
L["PET_MENU_LABEL"] = "|c00FFFFFF".."惡魔選單".."|r"
L["PET_MENU_TEXT_1"] = "右鍵保持選單開啟"
L["PET_MENU_TEXT_2"] = "自動模式：脫離戰鬥後自動關閉"
L["CURSE_MENU_LABEL"] = "|c00FFFFFF".."詛咒選單".."|r"
L["CURSE_MENU_TEXT_1"] = "右鍵保持選單開啟"
L["CURSE_MENU_TEXT_2"] = "自動模式：脫離戰鬥後自動關閉"
L["DOMINATION_COOLDOWN"] = "右鍵快速召喚"
--
L["SOUND_FEAR"] = "Interface\\AddOns\\Necrosis\\sounds\\Fear-En.mp3"
L["SOUND_SOUL_STONE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\SoulstoneEnd-En.mp3"
L["SOUND_ENSLAVE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\EnslaveDemonEnd-En.mp3"
L["SOUND_SHADOW_TRANCE"] = "Interface\\AddOns\\Necrosis\\sounds\\ShadowTrance-En.mp3"
L["SOUND_BACKLASH"] = "Interface\\AddOns\\Necrosis\\sounds\\Backlash-Fr.mp3"
--
L["PROC_SHADOW_TRANCE"] = "你沒有任何的暗影箭法術。"
L["PROC_BACKLASH"] = "<white>暗<lightPurple1>影<lightPurple2>冥<purple>思<darkPurple1>！<darkPurple2>暗<darkPurple1>影<purple>冥<lightPurple2>思<lightPurple1>！<white>！"
L["PROC_MOLTENCORE"] = "<white>M<lightPurple1>o<lightPurple2>l<purple>t<darkPurple1>e<darkPurple2>n<darkPurple1>c<purple>o<lightPurple2>r<lightPurple1>e"

L["BAG_FULL_PREFIX"] = "你的 "
L["BAG_FULL_SUFFIX"] = " 滿了!"
L["BAG_FULL_DESTROY_PREFIX"] = " 滿了; 下個碎片將被摧毀!"
L["INTERFACE_WELCOME"] = "<white>/necrosis 顯示設定功能表!"
L["RETAIL_ANNOUNCEMENT"] = "|cffff6600🔥 儀式已完成！死靈術已升華至零售版！🔥|r\n|cffffffff 你的黑暗願望對我們很重要 - 分享你的惡魔夢想吧！|r"
L["INTERFACE_TOOLTIP_ON"] = "打開提示"
L["INTERFACE_TOOLTIP_OFF"] = "關閉提示"
L["INTERFACE_MESSAGE_ON"] = "打開聊天訊息通知"
L["INTERFACE_MESSAGE_OFF"] = "關閉聊天訊息通知"
L["INTERFACE_DEFAULT_CONFIG"] = "<lightYellow>預設配置已載入."
L["INTERFACE_USER_CONFIG"] = "<lightYellow>配置已載入."
L["HELP_1"] = "/necrosis <lightOrange>recall<white> -- <lightBlue>將Necrosis置於螢幕中央"
L["HELP_2"] = "/necrosis <lightOrange>reset<white> -- <lightBlue>重置所有設定"
L["INFO_FEAR_PROTECT"] = "你的目標對恐懼免疫!"
L["INFO_ENSLAVE_BREAK"] = "惡魔擺脫奴役..."
L["INFO_SOUL_STONE_END"] = "<lightYellow>你的靈魂石已失效."
--
L["CONFIG_MESSAGE"] = "資訊設定"
L["CONFIG_SPHERE"] = "球體設定"
L["CONFIG_BUTTON"] = "按鈕設定"
L["CONFIG_MENU"] = "選單設定"
L["CONFIG_TIMER"] = "計時器設定"
L["CONFIG_MISC"] = "雜項設定"
--
L["MSG_POSITION"] = "<- 這裡將顯示Necrosis的系統訊息 ->"
L["MSG_SHOW_TIPS"] = "顯示提示"
L["MSG_SHOW_SYS"] = "宣告Necrosis訊息為系統訊息"
L["MSG_RANDOM"] = "顯示隨機訊息"
L["MSG_USE_SHORT"] = "採用簡短訊息"
L["MSG_RANDOM_SUMMONS"] = "激活隨機講話以召喚儀式"
L["MSG_RANDOM_SOULSTONE"] = "鑄造靈魂石時激活隨機語音"
L["MSG_RANDOM_DEMON"] = "啟用招喚惡魔的隨機訊息"
L["MSG_RANDOM_STEED"] = "啟用招喚坐騎的隨機訊息"
L["MSG_RANDOM_SOULS"] = "啟用靈魂儀式的隨機訊息"
L["MSG_SOUNDS"] = "開啟音效"
L["MSG_WARN_FEAR"] = "提醒目標為免疫恐懼"
L["MSG_WARN_BANISH"] = "提醒目標為可放逐或可奴役"
L["MSG_WARN_TRANCE"] = "提醒獲得暗影冥思效果"
--
L["SPHERE_SIZE"] = "Necrosis按鈕的大小"
L["SPHERE_SKIN"] = "Necrosis球體的外觀"
L["SPHERE_EVENT"] = "球體事件顯示"
L["SPHERE_SPELL"] = "球體施放的法術"
L["SPHERE_COUNTER"] = "顯示碎片數量"
L["SPHERE_STONE"] = "計算石頭類型"
--	Colour
L["PINK"] = "粉紅色"
L["BLUE"] = "藍色"
L["ORANGE"] = "橘色"
L["TURQUOISE"] = "青綠色"
L["PURPLE"] = "紫色"
L["666"] = "666"
L["X"] = "X"
-- Count
L["SOUL_SHARDS"] = "靈魂碎片"
L["DEMON_SUMMON_STONES"] = "惡魔召喚石"
L["REZ_TIMER"] = "靈魂石冷卻計時"
L["MANA"] = "魔力"
L["HEALTH"] = "體力"
-- Buttons
L["BUTTONS_ROTATION"] = "旋轉按鈕"
L["BUTTONS_STICK"] = "將按鈕固定於球體週圍"
L["BUTTONS_MOUNT"] = "使用自己的坐騎"
L["BUTTONS_SELECTION"] = "顯示選擇的按鈕"
L["BOUTONS_PIERRES"] = "石頭按鈕"
L["BOUTONS_ACTION"] = "動作按鈕"
L["MOUNTS_TITLE"] = "坐騎"
L["BUTTONS_LEFT"] = "坐騎 - 左鍵"
L["BUTTONS_RIGHT"] = "坐騎 - 右鍵"
--
L["SHOW_FIRE_STONE"] = "顯示火焰石按鈕"
L["SHOW_SPELL_STONE"] = "顯示法術石按鈕"
L["SHOW_HEALTH_STONE"] = "顯示治療石按鈕"
L["SHOW_SOUL_STONE"] = "顯示靈魂石按鈕"
L["SHOW_SPELL"] = "顯示法術功能表按鈕"
L["SHOW_STEED"] = "顯示戰馬按鈕"
L["SHOW_DEMON"] = "顯示惡魔召喚功能表按鈕"
L["SHOW_CURSE"] = "顯示詛咒功能表按鈕"
--
L["MENU_GENERAL"] = "一般選單"
L["MENU_SPELLS"] = "法術增益選單"
L["MENU_DEMONS"] = "惡魔選單"
L["MENU_CURSES"] = "詛咒選單"
L["MENU_ALWAYS"] = "永遠顯示選單"
L["MENU_AUTO_COMBAT"] = "當戰鬥時自動顯示選單"
L["MENU_CLOSE_CLICK"] = "點擊後關閉選單"
L["MENU_ORIENTATION"] = "選單方向"
L["MENU_VERT"] = "改變按鈕對稱性"
L["MENU_BANISH"] = "放逐按鈕大小"
--
L["HORIZONTAL"] = "水平"
L["UPWARDS"] = "往上"
L["DOWNWARDS"] = "往下"
--
L["TIMER_TYPE"] = "計時器種類"
L["TIMER_SPELL"] = "顯示計時器按鈕"
L["TIMER_LEFT"] = "計時器在按鈕左邊"
L["TIMER_UP"] = "計時器向上增加"
--
L["NO_TIMER"] = "無計時器"
L["GRAPHICAL"] = "圖型"
L["TEXTUAL"] = "文字"
--
L["MISC_SHARDS_BAG"] = "將碎片放入選擇的包包."
L["MISC_SHARDS_DESTROY"] = "如果包包滿了，摧毀所有新的碎片."
L["MISC_BAG"] = "選擇靈魂碎片包包"
L["MISC_SHARDS_MAX"] = "靈魂碎片最大保存量"
L["MISC_LOCK"] = "鎖定Necrosis主體及周圍的按鈕"
L["MISC_HIDDEN"] = "顯示隱藏的按鈕以便能拖曳它"
L["MISC_HIDDEN_SIZE"] = "暗影冥思和反恐按鈕的大小"
-- Functions
L["UNDEAD"] = "不死族"
L["DEMON"] = "惡魔"
L["ELEMENTAL"] = "元素"
--
L["BACKLASH"] = "反衝"
L["SHADOW_TRANCE"] = "暗影冥思"
--
L["BAG_SOUL_POUCH"] = "靈魂袋"
L["BAG_SMALL_SOUL_POUCH"] = "惡魔布包"
L["BAG_BOX_OF_SOULS"] = "熔火惡魔布包"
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
L["COOLDOWN"] = "冷卻時間"
L["RANK"] = "等級"
L["CREATE"] = "製造"
--
L["ANTI_FEAR_BUFF_FEAR_WARD"]	= "防護恐懼結界"
L["ANTI_FEAR_BUFF_FORSAKEN"]	= "亡靈意志"
L["ANTI_FEAR_BUFF_FEARLESS"]	= "無畏"
L["ANTI_FEAR_BUFF_BERSERK"]		= "狂怒"
L["ANTI_FEAR_BUFF_RECKLESS"]	= "魯莽"
L["ANTI_FEAR_BUFF_WISH"]		= "死亡之願"
L["ANTI_FEAR_BUFF_WRATH"]		= "狂野怒火"
L["ANTI_FEAR_BUFF_ICE"]			= "寒冰屏障"
L["ANTI_FEAR_BUFF_PROTECT"]		= "聖佑術"
L["ANTI_FEAR_BUFF_SHIELD"]		= "聖盾術"
L["ANTI_FEAR_BUFF_TREMOR"]		= "戰慄圖騰"
L["ANTI_FEAR_BUFF_ABOLISH"]		= "廢除魔法"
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

-- Threat Meter & NecrosisUI
L["THREAT_METER_ENABLED"] = "啟用 Threat Meter（圓形指示器）"
L["NECROSISUI_ENABLED"] = "啟用 NecrosisUI（進階框架）"

-- Missing translations (added automatically)
L["SPHERE_SPELL2"] = "球體施放的法術（Shift+點擊）"
L["SPHERE_SPELL_RIGHTCLICK"] = "右鍵點擊球體以刪除超額庫存"
L["SPHERE_SPELL_RIGHTCLICK_L2"] = "Ctrl+左鍵點擊以開啟配置菜單"
L["SPHERE_SPELL+CTRL"] = "打開選項菜單"
L["BUTTONS_CTRL-LEFT"] = "坐騎 Ctrl+左鍵點擊"
L["BUTTONS_CTRL-RIGHT"] = "坐騎 Ctrl+右鍵點擊"
L["BUTTONS_L"] = "坐騎左鍵點擊"
L["BUTTONS_R"] = "坐騎右鍵點擊"
L["CATA"] = "大地之裂"
L["PURPLE2"] = "紫色2"
L["MENU_QUICK_SACRIFICE"] = "快速犧牲"
L["TIMER_ALPHA"] = "計時器透明度"
L["SPEECH_API"] = "語音合成API"
L["SHOW_DESTROY_SHARDS"] = "顯示摧毀碎片按鈕"

-- Missing UI Labels (from config pages)
L["UNFORTUNATELY_TBC_SHARD_MSG"] = "不幸的是，在 TBC 中，暴雪決定移除插件自動刪除碎片的能力。戰鬥後的自動分類不再受支持。現在使用碎片按鈕來管理碎片"
L["OPEN_OPTIONS_OVERLAY"] = "打開選項法術疊加層"
L["AFK_SCREEN"] = "AFK 屏幕"
L["MOUNT_DRAG_DROP_INSTRUCTIONS"] = "選擇您的坐騎：將坐騎拖放到框架中以綁定它"
L["OFFSET_X"] = "偏移 X"
L["OFFSET_Y"] = "偏移 Y"
L["MENU_SPACING"] = "按鈕間距"
L["SELECT_MOUNTS"] = "選擇您的坐騎："
L["OPEN_COLLECTIONS"] = "打開蒐藏"
L["PAGE_OF_N"] = "第 %d 頁，共 %d 頁"
L["RESET"] = "重置"
L["TEST_OVERLAY"] = "測試疊加層"

-- Summon Queue Module
L["SUMMON_QUEUE_LABEL"] = "|c00FFFFFF".."召喚隊列".."|r"
L["SUMMON_QUEUE_ENABLED"] = "啟用召喚隊列"
L["SUMMON_QUEUE_TRIGGER"] = "觸發代碼"
L["SUMMON_QUEUE_TRIGGER_DESC"] = "加入隊列的聊天訊息。用逗號分隔多個代碼：123, summon, inv"
L["SUMMON_QUEUE_AUTO_REMOVE"] = "在範圍內自動移除"
L["SUMMON_QUEUE_AUDIO"] = "音頻警報"
L["SUMMON_QUEUE_SYNC"] = "與其他術士同步"
L["SUMMON_QUEUE_SHOW"] = "隊列"
L["SUMMON_QUEUE_WINDOW"] = "顯示隊列視窗"
L["SUMMON_QUEUE_ADDED"] = "<player> 已新增至召喚隊列"
L["SUMMON_QUEUE_REMOVED"] = "<player> 已從隊列移除"
L["SUMMON_QUEUE_YOUR_TURN"] = "輪到你被召喚了！"
L["SUMMON_QUEUE_POSITION"] = "隊列位置：<pos>/<total>"
L["SUMMON_QUEUE_CLEAR"] = "清空隊列"
L["SUMMON_QUEUE_MANUAL_ADD"] = "新增目標"
L["SUMMON_QUEUE_EMPTY"] = "隊列為空"

-- Version Check Module
L["VERSION_UPDATE_AVAILABLE"] = "有可用更新"
L["CURRENT_VERSION"] = "當前版本"
L["DOWNLOAD"] = "下載"
L["GITHUB"] = "GitHub"
L["TYPE"] = "輸入"
L["VERSION_CHECK_MANUAL"] = "手動檢查更新"
L["CURSEFORGE"] = "CurseForge"
L["UPDATE_AVAILABLE"] = "有可用更新"
L["UP_TO_DATE"] = "您已是最新版本！"
L["VERSION"] = "版本"
L["UPDATE"] = "更新"

-- About Panel
L["ABOUT_SUBTITLE"] = "術士介面和靈魂碎片管理"
L["ABOUT_DESCRIPTION"] = [[
Necrosis是終極術士插件,為靈魂碎片、法術、惡魔召喚、增益、詛咒和計時器提供全面的介面管理。20多年持續開發和社區支持。

該插件提供徑向按鈕介面、靈魂碎片圖形顯示、廣泛的自訂選項,以及包括召喚隊列管理和團隊同步等進階功能。

為術士社區而精心開發。
]]
L["DOWNLOAD_SUPPORT"] = "下載和支持"
L["CREDITS"] = "開發團隊和致謝"

-- Tooltip Labels (for main sphere)
L["TOOLTIP_LEFT_CLICK"] = "左鍵點擊"
L["TOOLTIP_SHIFT_LEFT_CLICK"] = "Shift+左鍵點擊"
L["TOOLTIP_RIGHT_CLICK"] = "右鍵點擊"
L["TOOLTIP_CONFIGURATION"] = "配置"
L["TOOLTIP_DRAG"] = "拖動"
L["TOOLTIP_MOVE"] = "移動"

-- Stone Labels (for tooltip display)
L["STONE_SOULSTONE_LABEL"] = "靈魂石: "
L["STONE_HEALTHSTONE_LABEL"] = "生命石: "
L["STONE_SPELLSTONE_LABEL"] = "法術石: "
L["STONE_FIRESTONE_LABEL"] = "火焰石: "
L["STONE_INFERNAL_LABEL"] = "地獄石: "

-- Soul Shard Management Tooltip
L["SHARD_MOUSEWHEEL_HELP"] = "使用滑鼠滾輪增加或減少限制"
L["SHARD_LEFTCLICK_HELP"] = "使用左鍵點擊將靈魂碎片移動到特定的袋子"

-- Spellstone Charges
L["SPELLSTONE_CHARGES"] = "充能"

-- Demon Cooldown Display
L["DEMON_COOLDOWN"] = "冷卻 : "

-- Summon Queue Config UI
L["ENABLED"] = "啟用"
L["OPTIONS"] = "選項"
L["SETTINGS"] = "設定"
L["SUMMON_QUEUE_SHOW"] = "隊列"

-- Additional Skin Colors (Traditional Chinese)
if not L["ROSE"] then
L["ROSE"] = "粉紅色"
L["BLEU"] = "藍色"
L["VIOLET1"] = "紫色"
L["VIOLET2"] = "紫色 2"
L["X"] = "特殊"
end

-- Sphere options sliders (issue #46)
L["SLIDER_BUTTON_SPACING"] = "按鈕間距"
L["SLIDER_BUTTON_SPACING_TIP"] = "球體周圍按鈕之間的間隔（0.5 = 緊湊，2.0 = 寬鬆）。"
L["SLIDER_BUTTON_RADIUS"] = "與球體的距離"
L["SLIDER_BUTTON_RADIUS_TIP"] = "按鈕與球體中心的距離（0.8 = 近，1.2 = 遠）。"

-- Mounts page of the buttons options (issue #46)
L["MOUNTS_PAGE_TITLE"] = "坐騎"
L["MOUNTS_HELP"] = "選擇坐騎：將收藏中的坐騎拖曳到欄位上即可綁定。"
L["MOUNTS_SLOT_TIP"] = "將坐騎拖放到此處。"

-- Alert options of the Misc page (issue #46)
L["ALERT_PROC"] = "顯示暗影冥思 / 反衝提示"
L["ALERT_CREATURE"] = "顯示目標的放逐 / 奴役提示"

-- Destroy Shards button tooltip (issue #46)
L["DESTROY_SHARD_MENU_LABEL"] = "|c00FF99FF".."摧毀靈魂碎片".."|r"
L["DESTROY_SHARD_MENU_TEXT"] = "右鍵點擊可摧毀靈魂碎片至上限："

-- Soul shards over the limit message (issue #46)
L["SHARD_OVER_LIMIT"] = "靈魂碎片超過上限：右鍵點擊「摧毀靈魂碎片」按鈕以清除多餘的碎片。"
