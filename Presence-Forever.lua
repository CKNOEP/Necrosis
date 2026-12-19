--[[
    Necrosis - Presence (Forever)
    Hidden addon messages between Necrosis users:
      - answers "yes, I use Necrosis" when another addon asks;
      - tells the player when someone in the guild or group runs a newer version.
    Nothing is shown to others and nothing is collected. NecrosisConfig.PingReply = false turns it all off.

    Messages d'addon invisibles entre utilisateurs de Necrosis : répondre « j'utilise Necrosis » quand on le demande,
    et prévenir le joueur quand quelqu'un de la guilde ou du groupe a une version plus récente.
--]]

local PREFIX = "NecPing"
local REPLY_DELAY = 10      -- seconds between two answers to the same player || entre deux réponses
local BROADCAST_DELAY = 60  -- seconds between two announces in a group || entre deux annonces au groupe

if not (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) then return end
C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)

local answered = {}   -- ping answers || réponses aux demandes
local told = {}       -- players already told that they are outdated || déjà prévenus
local warned = false  -- this player already warned this session || joueur déjà prévenu cette session
local lastBroadcast, groupSize = 0, 0

local function IsSecret(v)
	return issecretvalue ~= nil and issecretvalue(v)
end

local function Enabled()
	return not (NecrosisConfig and NecrosisConfig.PingReply == false)
end

local function MyVersion()
	return (Necrosis and Necrosis.Data and Necrosis.Data.Version) or "0.0.0"
end

-- "8.10.0" -> a number that can be compared || nombre comparable
local function Number(version)
	local major, minor, patch = string.match(version or "", "^(%d+)%.(%d+)%.(%d+)$")
	if not major then return nil end
	return tonumber(major) * 1000000 + tonumber(minor) * 1000 + tonumber(patch)
end

local function Send(message, channel, target)
	C_ChatInfo.SendAddonMessage(PREFIX, message, channel, target)
end

local function GroupChannel()
	if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
	if IsInRaid() then return "RAID" end
	if IsInGroup() then return "PARTY" end
end

local function OnVersion(version, sender)
	local theirs, mine = Number(version), Number(MyVersion())
	if not theirs or not mine then return end

	if theirs > mine then
		-- A far too high number is a forged message || un numéro aberrant est un message falsifié
		if warned or theirs - mine > 5000000 then return end
		warned = true
		local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)
		DEFAULT_CHAT_FRAME:AddMessage("|cff9482c9Necrosis|r "..string.format(L["PRESENCE_UPDATE"], version, MyVersion()))
	elseif theirs < mine and not told[sender] then
		-- Tell the older one, once and only to them || prévenir le plus ancien, une fois, lui seul
		told[sender] = true
		Send("VER|"..MyVersion(), "WHISPER", sender)
	end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent", function(_, event, prefix, message, _, sender)
	if event == "PLAYER_LOGIN" then
		C_Timer.After(10, function()
			if Enabled() and IsInGuild() then Send("VER|"..MyVersion(), "GUILD") end
		end)
		return
	end

	if event == "GROUP_ROSTER_UPDATE" then
		local size = GetNumGroupMembers()
		local grew = size > groupSize
		groupSize = size
		if grew and Enabled() and GetTime() - lastBroadcast > BROADCAST_DELAY then
			local channel = GroupChannel()
			if channel then
				lastBroadcast = GetTime()
				Send("VER|"..MyVersion(), channel)
			end
		end
		return
	end

	if IsSecret(prefix) or IsSecret(message) or IsSecret(sender) then return end
	if prefix ~= PREFIX or not sender or not Enabled() then return end

	local version = string.match(message, "^VER|(.+)$")
	if version then return OnVersion(version, sender) end

	if message ~= "PING" then return end
	local now = GetTime()
	if answered[sender] and now - answered[sender] < REPLY_DELAY then return end
	answered[sender] = now
	Send("PONG|"..MyVersion().."|"..GetLocale(), "WHISPER", sender)
end)
