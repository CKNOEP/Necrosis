--[[
	Necrosis - modern options: "Messages" page (classic tab 1, XML/Options-Messages.lua)
	Same NecrosisConfig keys and same labels (Necrosis.Config.Messages) as the classic page.
	Page « Messages » : mêmes clés et mêmes libellés que la page classique.
]]

local Modern = Necrosis.Modern
Modern.Build = Modern.Build or {}

Modern.Build.messages = function(page)
	local M = Necrosis.Config.Messages
	local T = Modern.T
	local function talking() return NecrosisConfig.ChatMsg end

	page:Section()
	page:Check(M["Afficher les bulles d'aide"], "NecrosisToolTip")
	-- The classic checkbox is inverted: ticked = messages in the chat frame, i.e. ChatType == false
	page:Check(M["Afficher les messages dans la zone systeme"], "ChatType", {
		get = function() return not NecrosisConfig.ChatType end,
		set = function(on)
			NecrosisConfig.ChatType = not on
			Necrosis:Msg(M.Position, "USER")
		end,
	})
	page:Check(M["Activer les sons"], "Sound", {
		after = function() if Necrosis.UpdateTranceSound then Necrosis.UpdateTranceSound() end end,
	})

	page:Section(T("SPEECH_API", "Speech API"))
	page:Check(M["Activer les messages aleatoires de TP et de Rez"], "ChatMsg")
	page:Check(T("MSG_GROUP", "Send the messages to the group channel (party / raid / instance) instead of say"), "MsgGroup", {
		indent = 1,
		enabled = talking,
		hint = T("MSG_GROUP_HINT", "Unticked, messages are said out loud (/s), which the game allows inside instances only."),
	})
	page:Check(M["Activate_random_summons_messages"], "PlayerSummons", { indent = 1, enabled = talking })
	page:Check(M["Utiliser des messages courts"], "PlayerSummonsSM", {
		indent = 2,
		enabled = function() return talking() and NecrosisConfig.PlayerSummons end,
	})
	page:Check(M["Activate_random_soulstone_messages"], "PlayerSS", { indent = 1, enabled = talking })
	page:Check(M["Utiliser des messages courts"], "PlayerSSSM", {
		indent = 2,
		enabled = function() return talking() and NecrosisConfig.PlayerSS end,
	})
	page:Check(M["Activer egalement les messages pour les Demons"], "DemonSummon", { indent = 1, enabled = talking })
	page:Check(M["Activer egalement les messages pour les Montures"], "SteedSummon", { indent = 1, enabled = talking })

	page:Section()
	page:Check(M["Alerter quand la cible est insensible a la peur"], "AntiFearAlert")
	page:Check(M["Alerter quand la cible peut etre banie ou asservie"], "Banish")
	page:Check(T("FORCE_ENGLISH", "Force English language"), "ForceEnglish", {
		after = function(on)
			if on then
				print("|cFF00FF00Necrosis:|r Language set to English. Reload UI with /reload to apply changes.")
			else
				print("|cFF00FF00Necrosis:|r Language reset to client default. Reload UI with /reload to apply changes.")
			end
		end,
	})
end
