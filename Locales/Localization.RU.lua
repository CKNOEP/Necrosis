--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

local L = LibStub("AceLocale-3.0"):NewLocale(NECROSIS_ID,"ruRU")
if not L then return end

L["NECROSIS"] = "Necrosis";
L["NECROSIS_ONLY"] = "Necrosis";
L["NECROSIS_DEBUG"] = "<Necrosis>";
L["NECROSIS_PRINT"] = "Necrosis";

-- Configuration
L["HEALTHSTONE_COOLDOWN"] = "Перезарядки Hearthstone"
L["USE"] = "использование"
L["TRADE"] = "Торговля"
L["NECROSIS_LABEL"] = "|c00FFFFFF".."Necrosis".."|r"
L["YES"] = "Есть"
L["NO"] = "Нет"
L["ON"] = "Вкл"
L["OFF"] = "Выкл"
L["SPEECH_API"] = "Напоминание: Появляется только в инстансе, партии или рейде"
--
L["SOUL_SHARD"] = "Осколок души"
L["SOUL_SHARD_LABEL"] = "Осколки душ: "
L["INFERNAL_STONE"] = "Камень инфернала"
L["INFERNAL_STONE_LABEL"] = "Камни инфернала: "
L["DEMONIAC_STONE"] = "Демоническая статуэтка"
L["DEMONIAC_STONE_LABEL"] = "Демоническая фигурка(и): "
L["SOUL_STONE"] = "[Кк]амень души"
L["SOUL_STONE_LABEL"] = "Камень души: "
L["HEALTH_STONE"] = "[Кк]амень здоровья"
L["HEALTH_STONE_LABEL"] = "Камень здоровья: "
L["SPELL_STONE"] = "[Кк]амень чар"
L["SPELL_STONE_LABEL"] = "Камень чар: "
L["FIRE_STONE"] = "[Кк]амень огня"
L["FIRE_STONE_LABEL"] = "Камень огня: "
L["CURRENT_DEMON"] = "Демон: "
L["ENSLAVED_DEMON"] = "Демон: Порабощенный"
L["NO_CURRENT_DEMON"] = "Демон: Отсутствует"
L["HEARTH_STONE"] = "Камень возвращения"
L["DESTROY_SHARD_MENU_LABEL"] = "|c00FF99FF".."Уничтожить осколок(и)".."|r"
L["DESTROY_SHARD_MENU_TEXT"] = "Щелкните правой кнопкой мыши, чтобы уничтожить осколки души до предела : "
--
L["SOULSTONE_TEXT_1"] = "[Правый Клик] Создать"
L["SOULSTONE_TEXT_2"] = "[Левый Клик] Использовать"
L["SOULSTONE_TEXT_3"] = "[Правый Клик] Повторное создание"
L["SOULSTONE_TEXT_4"] = "Ожидание"
L["FORCE_ENGLISH"] = "Принять английский язык"
L["SOULSTONE_RITUAL"] = "|c00FFFFFF".."[Shift]+[Клик] начало выполнения Ритуала призыва".."|r"
L["HEALTHSTONE_TEXT_1_1"] = "Правый Клик] Создать"
L["HEALTHSTONE_TEXT_1_2"] = "[Левый Клик] Использовать"
L["HEALTHSTONE_TEXT_2"] = "[Средний Клик] или [Ctrl]+[Левый Клик] для передачи"
L["HEALTHSTONE_RITUAL"] = "|c00FFFFFF".."[Shift]+[Клик] Начать Ритуал Душ".."|r"
L["SPELLSTONE_TEXT_1"] = "[Правый Клик] Создать камень"
L["SPELLSTONE_TEXT_2"] = "Камень у Вас в сумке\n[Левый Клик] Нанести на оружие"
L["SPELLSTONE_TEXT_3"] = "Нанесено на оружие\n[Клик] Для замены/обновления"
L["SPELLSTONE_TEXT_4"] = "Созданный ранее камень полностью использован\n[Клик] Создать новый камень"
L["FIRESTONE_TEXT_1"] = "[Правый Клик] Создать камень"
L["FIRESTONE_TEXT_2"] = "Камень у Вас в сумке\n[Левый Клик] Нанести на оружие"
L["FIRESTONE_TEXT_3"] = "Нанесено на оружие\n[Клик] Для замены/обновления"
L["FIRESTONE_TEXT_4"] = "Созданный ранее камень полностью использован\n[Клик] Создать новый камень"
L["SPELLTIMER_LABEL"] = "|c00FFFFFF".."Таймер заклинаний".."|r"
L["SPELLTIMER_TEXT"] = "Активное заклинание на цели"
L["SPELLTIMER_RIGHT"] = "[Правый Клик] Использовать Камень Возвращения в "
L["SPELLTIMER_LEFT"] = "[Левый Клик] для открытия конфигурации "
L["SHADOW_TRANCE_LABEL"] = "|c00FFFFFF".."Теневой транс".."|r"
L["BACKLASH_LABEL"] = "|c00FFFFFF".."Ответный Удар".."|r"
L["BANISH_TEXT"] = "[Правый Клик] для применения Уровня 1"
-- Pets
L["IMP_LABEL"] = "|c00FFFFFF".."Бес".."|r"
L["IMP"] = "Бес"
L["VOIDWALKER_LABEL"] = "|c00FFFFFF".."Демон Бездны".."|r"
L["VOIDWALKER"] = "Демон Бездны"
L["SUCCUBUS_LABEL"] = "|c00FFFFFF".."Суккуба".."|r"
L["SUCCUBUS"] = "Суккуба"
L["INCCUBUS_LABEL"] = "|c00FFFFFF".."Инккуб".."|r"
L["INCCUBUS"] = "Инккуб"
L["SAYAAD_LABEL"] = "|c00FFFFFF".."Инккуб".."|r"
L["SAYAAD"] = "Инккуб"
L["FELHUNTER_LABEL"] = "|c00FFFFFF".."Охотник Скверны".."|r"
L["FELHUNTER"] = "Охотник Скверны"
L["FELGUARD_LABEL"] = "|c00FFFFFF".."Страж Скверны".."|r"
L["FELGUARD"] = "Страж Скверны"
L["INFERNAL_LABEL"] = "|c00FFFFFF".."Инфернал".."|r"
L["INFERNAL"] = "Инферно"
L["DOOMGUARD_LABEL"] = "|c00FFFFFF".."Стражник Ужаса".."|r"
L["DOOMGUARD"] = "Привратник Скверны"
-- 
L["MOUNTS_LABEL"] = "|c00FFFFFF".."Конь".."|r"
L["MOUNT_TEXT"] = "[Левый Клик] Призыв коня погибели\n[Правый Клик] Призыв коня Скверны"
L["BUFF_MENU_LABEL"] = "|c00FFFFFF".."Меню заклинаний".."|r"
L["BUFF_MENU_TEXT_1"] = "[Правый Клик] Для удержания меню открытым"
L["BUFF_MENU_TEXT_2"] = "Авто-Режим: Закрытие при выходе из боя"
L["PET_MENU_LABEL"] = "|c00FFFFFF".."Меню демонов".."|r"
L["PET_MENU_TEXT_1"] = "[Правый Клик] Для удержания меню открытым"
L["PET_MENU_TEXT_2"] = "Авто-Режим: Закрытие при выходе из боя"
L["CURSE_MENU_LABEL"] = "|c00FFFFFF".."Меню проклятий".."|r"
L["CURSE_MENU_TEXT_1"] = "[Правый Клик] Для удержания меню открытым"
L["CURSE_MENU_TEXT_2"] = "Авто-Режим: Закрытие при выходе из боя"
L["DOMINATION_COOLDOWN"] = "[Правый Клик] Быстрый вызов"
--
L["SOUND_FEAR"] = "Interface\\AddOns\\Necrosis\\sounds\\Fear-Ru.mp3"
L["SOUND_SOUL_STONE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\SoulstoneEnd-Ru.mp3"
L["SOUND_ENSLAVE_END"] = "Interface\\AddOns\\Necrosis\\sounds\\EnslaveDemonEnd-Ru.mp3"
L["SOUND_SHADOW_TRANCE"] = "Interface\\AddOns\\Necrosis\\sounds\\ShadowTrance-Ru.mp3"
L["SOUND_BACKLASH"] = "Interface\\AddOns\\Necrosis\\sounds\\Backlash-Ru.mp3"
--
L["PROC_SHADOW_TRANCE"] = "<white>Т<lightPurple1>е<lightPurple2>н<purple>е<darkPurple1>в<darkPurple2>о<darkPurple1>й Т<purple>р<lightPurple2>а<lightPurple1>н<white>с"
L["PROC_BACKLASH"] = "<white>О<lightPurple1>т<lightPurple2>в<purple>е<darkPurple1>т<darkPurple2>н<darkPurple1>ы<darkPurple2>й У<purple>д<lightPurple2>а<lightPurple1>р"
L["PROC_MOLTENCORE"] = "<white>О<lightPurple1>г<lightPurple2>н<purple>е<darkPurple1>н<darkPurple2>н<purple>ы<darkPurple1>е Н<purple>е<lightPurple2>д<lightPurple1>р<white>а"

L["BAG_FULL_PREFIX"] = "Ваша "
L["BAG_FULL_SUFFIX"] = " полна!"
L["BAG_FULL_DESTROY_PREFIX"] = " полна. Следующий осколок души будет уничтожен!"
L["INTERFACE_WELCOME"] = "<white>Введите /necrosis для отображения окна настроек!"
L["RETAIL_ANNOUNCEMENT"] = "|cffff6600🔥 Ритуал завершён! Некроз возвысился на RETAIL! 🔥|r\n|cffffffff Ваши тёмные желания важны для нас - поделитесь своими демоническими мечтами!|r"
L["INTERFACE_TOOLTIP_ON"] = "[+] Всплывающие подсказки включены"
L["INTERFACE_TOOLTIP_OFF"] = "[-] Всплывающие подскажки выключены"
L["INTERFACE_MESSAGE_ON"] = "[+] Оповещения в окне чата - включены"
L["INTERFACE_MESSAGE_OFF"] = "[-] Оповещения в окне чата - выключены"
L["INTERFACE_DEFAULT_CONFIG"] = "<lightYellow>Загружена стандартная конфигурация."
L["INTERFACE_USER_CONFIG"] = "<lightYellow>Конфигурация успешно загружена."
L["HELP_1"] = "/necrosis <lightOrange>recall<white> -- <lightBlue>Команда для размещение окна Necrosis и его кнопок в центре экрана"
L["HELP_2"] = "/necrosis <lightOrange>reset<white> -- <lightBlue>Команда полностью сбрасывает все настройки Necrosis до настроек по умолчанию"
L["INFO_FEAR_PROTECT"] = "Ваша цель не поддается страху!"
L["INFO_ENSLAVE_BREAK"] = "Ваш демон разорвал цепи!"
L["INFO_SOUL_STONE_END"] = "<lightYellow>Ваш Камень Души выдохся!"
--
L["CONFIG_MESSAGE"] = "Настройки Сообщений"
L["CONFIG_SPHERE"] = "Настройки Сферы"
L["CONFIG_BUTTON"] = "Настройки Кнопок"
L["CONFIG_MENU"] = "Настройки Меню"
L["CONFIG_TIMER"] = "Настройки Таймера"
L["CONFIG_MISC"] = "Разное"
L["CONFIG_OVERLAY"] = "Overlay On Proc (Under Construction) "
--
L["MSG_POSITION"] = "<- Сообщения Necrosis будут расположены здесь ->"
L["MSG_SHOW_TIPS"] = "Показывать подсказки"
L["MSG_SHOW_SYS"] = "Показывать сообщения Necrosis в системном окне"
L["MSG_RANDOM"] = "Включить различные оповещения"
L["MSG_USE_SHORT"] = "Использовать только 'короткие' сообщения"
L["MSG_RANDOM_SUMMONS"] = "Активируйте случайные речи для Ритуала призыва"
L["MSG_RANDOM_SOULSTONE"] = "Активируйте случайные речи при использовании Soulstone"
L["MSG_RANDOM_DEMON"] = "Показывать сообщения для демонов"
L["MSG_RANDOM_STEED"] = "Показывать сообщения для коней"
L["MSG_RANDOM_SOULS"] = "Показывать сообщения для Ритуала Душ"
L["MSG_SOUNDS"] = "Воспроизводить звуковые эффекты"
L["MSG_WARN_FEAR"] = "Предупреждать, если цель не поддается страху"
L["MSG_WARN_BANISH"] = "Предупреждать, если цель изгнана или порабощена"
L["MSG_WARN_TRANCE"] = "Предупреждать о наступлении Теневого Транса"
--
L["SPHERE_SIZE"] = "Размер кнопок Necrosis"
L["SPHERE_SKIN"] = "Вид Сферы"
L["SPHERE_EVENT"] = "На Сфере отображать"
L["SPHERE_SPELL"] = "Заклинание Сферы"
L["SPHERE_SPELL2"] = "Заклинание Сферы (Shift+клик)"
L["SPHERE_SPELL_RIGHTCLICK"] = "Щелкните правой кнопкой мыши на Сфере, чтобы удалить избыток запасов"
L["SPHERE_SPELL_RIGHTCLICK_L2"] = "Ctrl+Левый щелчок для открытия меню конфигурации"

L["SPHERE_SPELL+CTRL"] = "Открыть меню опций"
L["SPHERE_COUNTER"] = "Показывать отсчет цифрами"
L["SPHERE_STONE"] = "Показывать количество камней"
--	Colour
L["PINK"] = "Розовый"
L["BLUE"] = "Синий"
L["ORANGE"] = "Оранжевый"
L["TURQUOISE"] = "Бирюзовый"
L["PURPLE"] = "Пурпурный"
L["PURPLE2"] = "Пурпурный2"
L["666"] = "666"
L["X"] = "X"
-- Count
L["SOUL_SHARDS"] = "Осколки душ"
L["DEMON_SUMMON_STONES"] = "Камни призыва демонов"
L["REZ_TIMER"] = "Таймер оживления"
L["MANA"] = "Мана"
L["HEALTH"] = "Здоровье"
-- Buttons
L["BUTTONS_ROTATION"] = "Вращение кнопок"
L["BUTTONS_STICK"] = "Закрепить кнопки вокруг Сферы"
L["BUTTONS_MOUNT"] = "Использовать мой транспорт"
L["BUTTONS_SELECTION"] = "Выбор кнопок, которые будут показаны"
L["BOUTONS_PIERRES"] = "Knopki Kamnej"
L["BOUTONS_ACTION"] = "Knopki Dejstvij"
L["MOUNTS_TITLE"] = "Верховые животные"
L["BUTTONS_LEFT"] = "Прикреплено - [Левый Клик]"
L["BUTTONS_RIGHT"] = "Прикреплено - [Правый Клик]"
L["BUTTONS_L"] = "[Левый Клик]"
L["BUTTONS_R"] = "[Правый Клик]"
L["BUTTONS_CTRL-LEFT"] = "Прикреплено - Ctrl + Левый Клик"
L["BUTTONS_CTRL-RIGHT"] = "Прикреплено - Ctrl + Правый Клик"
--
L["SHOW_FIRE_STONE"] = "Показывать кнопку Камня огня"
L["SHOW_SPELL_STONE"] = "Показывать кнопку Камня чар"
L["SHOW_HEALTH_STONE"] = "Показывать кнопку Камня здоровья"
L["SHOW_SOUL_STONE"] = "Показывать кнопку Камня Души"
L["SHOW_SPELL"] = "Показывать кнопку Заклинаний"
L["SHOW_STEED"] = "Показывать кнопку вызова Коня"
L["SHOW_DEMON"] = "Показывать кнопку Демонов"
L["SHOW_CURSE"] = "Показывать кнопку Проклятий"
L["SHOW_DESTROY_SHARDS"]= "Показывать кнопку Уничтожения осколков"
--
L["MENU_GENERAL"] = "Основные настройки"
L["MENU_SPELLS"] = "Меню заклинаний"
L["MENU_DEMONS"] = "Меню Демонов"
L["MENU_CURSES"] = "Меню Проклятий"
L["MENU_ALWAYS"] = "Всегда показывать меню"
L["MENU_AUTO_COMBAT"] = "Показывать меню автоматически во время боя"
L["MENU_CLOSE_CLICK"] = "Закрывать меню тогда, когда Вы нажали на его элемент"
L["MENU_ORIENTATION"] = "Размещение меню"
L["MENU_QUICK_SACRIFICE"] = "Быстрое жертвоприношение : Призыв + Жертвоприношение"
L["MENU_VERT"] = "Изменить вертикальную симметрию кнопок (зеркальное\nотражение при выбранном размещении меню: Горизонтально)"
L["MENU_BANISH"] = "Размер кнопки Изгнания"
--
L["HORIZONTAL"] = "Горизонтально"
L["UPWARDS"] = "Вверх"
L["DOWNWARDS"] = "Вниз"
--
L["TIMER_TYPE"] = "Тип таймера"
L["TIMER_ALPHA"]  = "Прозрачность полос таймера"
L["TIMER_SPELL"] = "Показывать кнопку таймера заклинаний"
L["TIMER_LEFT"] = "Показывать строки таймера слева от кнопки таймера"
L["TIMER_UP"] = "Таймер растёт вверх"
--
L["NO_TIMER"] = "Нет таймера"
L["GRAPHICAL"] = "Графический"
L["TEXTUAL"] = "Текстовый"
--
L["MISC_SHARDS_BAG"] = "Размещать осколки душ в выбранной сумке"
L["MISC_SHARDS_DESTROY"] = "Разрушать все новые осколки, если сумка полна"
L["MISC_BAG"] = "Выбор контейнера для осколков душ"
L["MISC_SHARDS_MAX"] = "Максимальное кол-во хранимых осколков душ"
L["MISC_LOCK"] = "Заблокировать Necrosis"
L["MISC_HIDDEN"] = "Показать скрытые кнопки для их перемещения"
L["MISC_HIDDEN_SIZE"] = "Размер скрытых кнопок"
-- Functions
L["UNDEAD"] = "Нежить"
L["DEMON"] = "Демон"
L["ELEMENTAL"] = "Дух стихии"
--
L["BACKLASH"] = "Ответный удар"
L["SHADOW_TRANCE"] = "Теневой транс"
--
L["BAG_SOUL_POUCH"] = "Мешок душ"
L["BAG_SMALL_SOUL_POUCH"] = "Сума душ"
L["BAG_BOX_OF_SOULS"] = "Коробка душ"
L["BAG_FELCLOTH_BAG"] = "Сумка из ткани Скверны"
L["BAG_EBON_SHADOW_BAG"] = "Черная сумка теней"
L["BAG_CORE_FELCLOTH_BAG"] = "Сумка Бездны"
L["BAG_ABYSSAL_BAG"] = "Черная сумка теней"
--
L["MINOR"] = "Minor"
L["MAJOR"] = "Major"
L["LESSER"] = "Lesser"
L["GREATER"] = "Greater"
--
L["COOLDOWN"] = "Восстановление"
L["RANK"] = "Уровень"
L["CREATE"] = "Создание"
--
L["ANTI_FEAR_BUFF_FEAR_WARD"]	= "Защита от страха"
L["ANTI_FEAR_BUFF_FORSAKEN"]	= "Воля отрекшихся"
L["ANTI_FEAR_BUFF_FEARLESS"]	= "Бесстрашие"
L["ANTI_FEAR_BUFF_BERSERK"]		= "Ярость берсерка"
L["ANTI_FEAR_BUFF_RECKLESS"]	= "Безрассудство"
L["ANTI_FEAR_BUFF_WISH"]		= "Жажда смерти"
L["ANTI_FEAR_BUFF_WRATH"]		= "Звериный гнев"
L["ANTI_FEAR_BUFF_ICE"]			= "Ледяная преграда"
L["ANTI_FEAR_BUFF_PROTECT"]		= "Божественная защита"
L["ANTI_FEAR_BUFF_SHIELD"]		= "Божественный щит"
L["ANTI_FEAR_BUFF_TREMOR"]		= "Тотем трепета"
L["ANTI_FEAR_BUFF_ABOLISH"]		= "Рассеяние чар"
L["ANTI_FEAR_DEBUFF_RECKLESS"]	= "Проклятие безрассудства"

-- NecrosisUI
L["NECROSISUI_ENABLED"] = "Включить NecrosisUI (расширенный интерфейс)"
L["THREAT_METER_ENABLED"] = "Включить Threat Meter (круглый индикатор)"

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
AFKS_CAMPON = "\124cFFFFEA00ОТДЫХ ВКЛ\124r"
AFKS_CAMPOFF = "\124cFFFFEA00ОТДЫХ ВыКЛ\124r"

AFKS_NOGUILD = "Нет Гильдии"
AFKS_DATEFORMAT = "%d-%d-%d\n%s\n\n%s"


-- Missing translations (added automatically)
L["SPHERE_SPELL2"] = "Заклинание, накладываемое Сферой (Shift+клик)"
L["SPHERE_SPELL_RIGHTCLICK"] = "Правый клик на Сфере для удаления излишков"
L["SPHERE_SPELL_RIGHTCLICK_L2"] = "Ctrl+Левый клик для открытия меню конфигурации"
L["SPHERE_SPELL+CTRL"] = "Открыть меню опций"
L["CATA"] = "Катаклизм"
L["PURPLE2"] = "Фиолетовый2"
L["SPEECH_API"] = "API синтеза речи"

-- Missing UI Labels (from config pages)
L["UNFORTUNATELY_TBC_SHARD_MSG"] = "К сожалению, в TBC Blizzard решила удалить возможность аддонов автоматически удалять осколки. Автоматическая сортировка после боя больше не поддерживается. Теперь используйте кнопку осколка для управления осколками"
L["OPEN_OPTIONS_OVERLAY"] = "Открыть параметры SpellOverlay"
L["AFK_SCREEN"] = "Экран AFK"
L["MOUNT_DRAG_DROP_INSTRUCTIONS"] = "Выберите ваши ездовых животных: перетащите ездовое животное в рамку, чтобы связать его"
L["OFFSET_X"] = "Смещение X"
L["OFFSET_Y"] = "Смещение Y"
L["MENU_SPACING"] = "Расстояние между кнопками"
L["SELECT_MOUNTS"] = "Выберите ваших ездовых животных:"
L["OPEN_COLLECTIONS"] = "Открыть коллекцию"
L["PAGE_OF_N"] = "Страница %d из %d"
L["RESET"] = "Сброс"
L["TEST_OVERLAY"] = "Тестовый оверлей"

-- Summon Queue Module
L["SUMMON_QUEUE_LABEL"] = "|c00FFFFFF".."Очередь Призыва".."|r"
L["SUMMON_QUEUE_ENABLED"] = "Включить очередь призыва"
L["SUMMON_QUEUE_TRIGGER"] = "Коды активации"
L["SUMMON_QUEUE_TRIGGER_DESC"] = "Сообщение(я) в чате для присоединения. Разделите несколько кодов запятыми: 123, summon, inv"
L["SUMMON_QUEUE_AUTO_REMOVE"] = "Автоматически удалять в пределах досягаемости"
L["SUMMON_QUEUE_AUDIO"] = "Звуковые оповещения"
L["SUMMON_QUEUE_SYNC"] = "Синхронизация с другими чернокнижниками"
L["SUMMON_QUEUE_SHOW"] = "Очередь"
L["SUMMON_QUEUE_WINDOW"] = "Показать окно очереди"
L["SUMMON_QUEUE_ADDED"] = "<player> добавлен в очередь призыва"
L["SUMMON_QUEUE_REMOVED"] = "<player> удален из очереди"
L["SUMMON_QUEUE_YOUR_TURN"] = "Ваша очередь быть призванным!"
L["SUMMON_QUEUE_POSITION"] = "Позиция в очереди: <pos>/<total>"
L["SUMMON_QUEUE_CLEAR"] = "Очистить очередь"
L["SUMMON_QUEUE_MANUAL_ADD"] = "Добавить цель"
L["SUMMON_QUEUE_EMPTY"] = "Очередь пуста"

-- Version Check Module
L["VERSION_UPDATE_AVAILABLE"] = "Доступно обновление"
L["CURRENT_VERSION"] = "Текущая версия"
L["DOWNLOAD"] = "Скачать"
L["GITHUB"] = "GitHub"
L["TYPE"] = "Введите"
L["VERSION_CHECK_MANUAL"] = "Проверьте обновления вручную"
L["CURSEFORGE"] = "CurseForge"
L["UPDATE_AVAILABLE"] = "Доступно обновление"
L["UP_TO_DATE"] = "У вас последняя версия!"
L["VERSION"] = "Версия"
L["UPDATE"] = "Обновить"

-- About Panel
L["ABOUT_SUBTITLE"] = "Интерфейс Чернокнижника и управление осколками души"
L["ABOUT_DESCRIPTION"] = [[
Necrosis - это лучший аддон для Чернокнижников, предоставляющий полное управление интерфейсом для осколков души, заклинаний, вызова демонов, баффов, проклятий и таймеров. Более 20 лет непрерывной разработки и поддержки сообщества.

Этот аддон предлагает интерфейс радиальных кнопок, графическое отображение осколков души, обширные возможности настройки и продвинутые функции, такие как управление очередью вызова с синхронизацией группы.

Разработан с любовью для сообщества Чернокнижников.
]]
L["DOWNLOAD_SUPPORT"] = "Загрузить и поддержка"
L["CREDITS"] = "Команда разработчиков и благодарности"

-- Tooltip Labels (for main sphere)
L["TOOLTIP_LEFT_CLICK"] = "Левый клик"
L["TOOLTIP_SHIFT_LEFT_CLICK"] = "Shift+Левый клик"
L["TOOLTIP_RIGHT_CLICK"] = "Правый клик"
L["TOOLTIP_CONFIGURATION"] = "Конфигурация"
L["TOOLTIP_DRAG"] = "Drag"
L["TOOLTIP_MOVE"] = "Переместить"

-- Stone Labels (for tooltip display)
L["STONE_SOULSTONE_LABEL"] = "Камень душ: "
L["STONE_HEALTHSTONE_LABEL"] = "Камень здоровья: "
L["STONE_SPELLSTONE_LABEL"] = "Камень заклинаний: "
L["STONE_FIRESTONE_LABEL"] = "Огненный камень: "
L["STONE_INFERNAL_LABEL"] = "Адский камень: "

-- Soul Shard Management Tooltip
L["SHARD_MOUSEWHEEL_HELP"] = "Используйте колесо мыши, чтобы увеличить или уменьшить лимит"
L["SHARD_LEFTCLICK_HELP"] = "Используйте левый клик, чтобы переместить осколок в конкретный мешок"

-- Spellstone Charges
L["SPELLSTONE_CHARGES"] = "Заряды"

-- Summon Queue Config UI
L["ENABLED"] = "Включено"
L["OPTIONS"] = "Опции"
L["SETTINGS"] = "Настройки"
L["SUMMON_QUEUE_SHOW"] = "Очередь"

-- Demon Cooldown Display
L["DEMON_COOLDOWN"] = "Перезарядка : "

-- Additional Skin Colors (Russian)
if not L["ROSE"] then
L["ROSE"] = "Розовый"
L["BLEU"] = "Синий"
L["VIOLET1"] = "Фиолетовый"
L["VIOLET2"] = "Фиолетовый 2"
L["X"] = "Специальный"
end

-- Sphere options sliders (issue #46)
L["SLIDER_BUTTON_SPACING"] = "Расстояние между кнопками"
L["SLIDER_BUTTON_SPACING_TIP"] = "Промежуток между кнопками вокруг сферы (0.5 — плотно, 2.0 — широко)."
L["SLIDER_BUTTON_RADIUS"] = "Удалённость от сферы"
L["SLIDER_BUTTON_RADIUS_TIP"] = "Расстояние от кнопок до центра сферы (0.8 — ближе, 1.2 — дальше)."

-- Mounts page of the buttons options (issue #46)
L["MOUNTS_PAGE_TITLE"] = "Верховые животные"
L["MOUNTS_HELP"] = "Выберите транспорт: перетащите средство передвижения из коллекции в ячейку, чтобы назначить его."
L["MOUNTS_SLOT_TIP"] = "Перетащите сюда средство передвижения."

-- Alert options of the Misc page (issue #46)
L["ALERT_PROC"] = "Оповещения: Транс тьмы / Откат"
L["ALERT_CREATURE"] = "Оповещения: Изгнание / Порабощение цели"

-- Soul shards over the limit message (issue #46)
L["SHARD_OVER_LIMIT"] = "Осколков душ больше лимита: щёлкните правой кнопкой по кнопке уничтожения осколков, чтобы удалить лишние."
