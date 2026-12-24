------------------------------------------------------------------------------------------------------
-- Sounds (Forever): per-alert switches, output channel, proc sound channel, mute of game spell sounds.
-- Config: NecrosisConfig.Sounds = {
--   alerts   = { Fear = true, Backlash = true, ShadowTrance = true, EnslaveEnd = true, SoulstoneEnd = true },
--   channel  = "SFX"   (output channel of Necrosis alert sounds),
--   procChannel = "SFX" (output channel of the on-screen proc sound),
--   muted    = { <group key> = true },   groups of game sound files, see GROUPS
--   custom   = { [fileDataID] = true },  extra sound file IDs muted by the player
-- }
-- WoW cannot give a volume to one played sound: the volume of a channel is set in the game's sound options.
-- Here the player picks the channel (so which slider rules it) and can switch a sound off.
-- MuteSoundFile only mutes whole files, for every source that plays them.
------------------------------------------------------------------------------------------------------
-- Groups of game sound files (FileDataIDs) found by file name in the community listfile (sound/spells/...).
-- The names do not prove which spell plays which file: it is a starting point, to be tested in game.
local GROUPS = {
	{ key = "shadow_bolt", spell = 686, name = "Shadow Bolt", ids = { 1488047, 1488048, 1488049, 1488050, 1488051, 1488052, 1488053, 1488054, 1488055, 1488056, 1488057, 1488058, 1488059, 1488060, 1488061, 1488062, 1488063, 1488065, 1488067, 1488068, 1488069, 1488070, 1488071, 2068311, 2068312, 2068313, 2068314, 2068337, 2068338, 2068339, 2068340, 2068341, 2068342, 2068343, 2068344 } },
	{ key = "shadowfire", spell = 5676, name = "Searing Pain / Shadowfire", ids = { 1494223, 1494224, 1494225, 1494226, 1494227, 1494228, 1494229, 1494230, 1494231, 1494232 } },
	{ key = "immolate", spell = 348, name = "Immolate", ids = { 569153, 2068294, 2068295, 2068296, 2068297, 2068298, 2068299, 2068300, 2068301, 2068302, 2068303, 2068304 } },
	{ key = "corruption", spell = 172, name = "Corruption", ids = { 2101386, 2101387, 2101388, 2101389, 2101390, 2101391 } },
	{ key = "agony", spell = 980, name = "Agony", ids = { 2068247, 2068248, 2068249, 2068250, 2068251, 2068252, 2068253, 2068254, 2068255, 2068256 } },
	{ key = "unstable_affliction", spell = 30108, name = "Unstable Affliction", ids = { 569658, 2068359, 2068360, 2068361, 2068362, 2068363, 2068364, 2068365, 2068366 } },
	{ key = "drain_life", spell = 689, name = "Drain Life", ids = { 2068281, 2068282, 2068283, 2068284, 2068285, 2068286, 2068287 } },
	{ key = "siphon_life", spell = 63106, name = "Siphon Life", ids = { 2068345, 2068346, 2068347, 2068348, 2068349, 2068350 } },
	{ key = "incinerate", spell = 29722, name = "Incinerate", ids = { 569016, 569071, 2125621, 2125622, 2125623, 2125624, 2125625, 2125626, 2125627, 2125628, 2125629, 2125630 } },
	{ key = "conflagrate", spell = 17962, name = "Conflagrate", ids = { 568005, 568763, 568856, 568884, 569038, 593894, 593896, 593898, 593900, 593902, 2068273, 2068274, 2068275, 2068276, 2068277, 2068278, 2068279, 2068280 } },
	{ key = "chaos_bolt", spell = 116858, name = "Chaos Bolt", ids = { 568508, 2068257, 2068258, 2068259, 2068260, 2068261, 2068262, 2068263, 2068264, 2068265, 2068266, 2068267, 2068268, 2068269, 2068270, 2068271, 2068272 } },
	{ key = "soul_fire", spell = 6353, name = "Soul Fire", ids = { 593908, 593910, 593912, 593914, 593916 } },
	{ key = "fear", spell = 5782, name = "Fear", ids = { 567950, 2068288, 2068289, 2068290, 2068291, 2068292, 2068293, 2068324, 2068325, 2068326, 2068327 } },
	{ key = "generic", spell = nil, name = "Generic warlock cast sounds", ids = { 2114932, 2114933, 2114934, 2114935, 2114936, 2114937, 2114938, 2114939, 2114940, 2114941, 2114942, 2114943, 2114944, 2114945, 2114946, 2114947, 2114948, 2114949, 2114950 } },
}

Necrosis.SoundGroups = GROUPS

local CHANNELS = { "SFX", "Master", "Dialog", "Ambience", "Music" }
Necrosis.SoundChannels = CHANNELS

local function Cfg()
	NecrosisConfig = NecrosisConfig or {}
	local s = NecrosisConfig.Sounds
	if not s then
		s = {}
		NecrosisConfig.Sounds = s
	end
	s.alerts = s.alerts or {}
	s.muted = s.muted or {}
	s.custom = s.custom or {}
	return s
end
Necrosis.SoundsConfig = Cfg

local function ValidChannel(c)
	for _, v in ipairs(CHANNELS) do if v == c then return c end end
	return "SFX"
end

-- Necrosis alert sound: honours the general sound switch, the per-alert switch and the output channel.
function Necrosis:PlayAlert(key, sound)
	if not NecrosisConfig.Sound then return end
	if Cfg().alerts[key] == false then return end
	if type(sound) == "number" then
		PlaySound(sound, ValidChannel(Cfg().channel))
	elseif sound then
		PlaySoundFile(sound, ValidChannel(Cfg().channel))
	end
end

-- Output channel of the on-screen proc sound (read by SpellActivations/components/sound.lua)
function Necrosis:GetProcChannel()
	return ValidChannel(Cfg().procChannel)
end

-- Mute / unmute the game sound files of a group, a custom ID, or all of them according to the config.
local function SetFiles(ids, mute)
	local fn = mute and MuteSoundFile or UnmuteSoundFile
	if not fn then return end
	for _, id in ipairs(ids) do pcall(fn, id) end
end

function Necrosis:ApplySoundMutes()
	local cfg = Cfg()
	for _, g in ipairs(GROUPS) do SetFiles(g.ids, cfg.muted[g.key] and true or false) end
	for id, on in pairs(cfg.custom) do
		local fn = on and MuteSoundFile or UnmuteSoundFile
		if fn then pcall(fn, id) end
	end
end

function Necrosis:SetGroupMuted(key, on)
	Cfg().muted[key] = on and true or nil
	for _, g in ipairs(GROUPS) do
		if g.key == key then SetFiles(g.ids, on and true or false) end
	end
end

function Necrosis:SetCustomMuted(id, on)
	id = tonumber(id)
	if not id then return end
	local cfg = Cfg()
	cfg.custom[id] = on and true or nil
	local fn = on and MuteSoundFile or UnmuteSoundFile
	if fn then pcall(fn, id) end
end

function Necrosis:ClearCustomMutes()
	local cfg = Cfg()
	if UnmuteSoundFile then for id in pairs(cfg.custom) do pcall(UnmuteSoundFile, id) end end
	wipe(cfg.custom)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	if select(2, UnitClass("player")) ~= "WARLOCK" then return end
	Necrosis:ApplySoundMutes()
end)
