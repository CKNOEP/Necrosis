--[[
	Necrosis - modern options: "Appearance" page (new, no classic equivalent)
	Window colour and the choice of which options window "/necrosis" opens.
	Page « Apparence » : couleur de la fenêtre et choix de la fenêtre ouverte par /necrosis.
]]

local Modern = Necrosis.Modern
local Kit = Necrosis.ModernKit
Modern.Build = Modern.Build or {}

Modern.Build.look = function(page)
	local T = Modern.T

	page:Section(T("MODERN_SECTION_WINDOW", "Options window"))
	-- Which window /necrosis and the sphere open; changing it switches windows at once
	page:Choice(T("MODERN_UI_CHOICE", "Options window"), nil, {
		{ "classic", T("MODERN_CHOOSE_CLASSIC", "Classic") },
		{ "modern", T("MODERN_CHOOSE_MODERN", "Modern") },
	}, {
		get = function() return NecrosisConfig.ModernUI and "modern" or "classic" end,
		set = function(v) Modern.SetUI(v == "modern") end,
		hint = T("MODERN_UI_CHOICE_HINT", "Used by /necrosis and by a click on the sphere. /necmodern always opens this window."),
	})
	page:Choice(T("MODERN_THEME", "Window colour"), "ModernTheme", {
		{ "violet", T("MODERN_THEME_VIOLET", "Violet") },
		{ "bleu", T("MODERN_THEME_BLUE", "Blue") },
		{ "gris", T("MODERN_THEME_GRAY", "Gray") },
	}, {
		default = "violet",
		after = function() Kit.ApplyTheme() end,
	})

	-- Seasonal costume (December only); /necsanta does the same
	page:Section(T("MODERN_SECTION_SEASON", "Seasonal"))
	page:Check(T("MODERN_SANTA", "Santa costume on the sphere (December)"), nil, {
		get = function() return not NecrosisConfig.NoSanta end,
		set = function(on)
			NecrosisConfig.NoSanta = not on or nil
			if Necrosis.UpdateSanta then Necrosis.UpdateSanta() end
		end,
		hint = T("MODERN_SANTA_HINT", "Only shown in December. Same as /necsanta."),
	})
end
