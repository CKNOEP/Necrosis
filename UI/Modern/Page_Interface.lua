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
	page:Check(T("MODERN_DEFAULT", "Use this window for /necrosis and the sphere"), "ModernUI", {
		default = false,
		hint = T("MODERN_DEFAULT_HINT", "Turn off to go back to the classic window. /necmodern always opens this one."),
	})
	page:Choice(T("MODERN_THEME", "Window colour"), "ModernTheme", {
		{ "violet", T("MODERN_THEME_VIOLET", "Violet") },
		{ "bleu", T("MODERN_THEME_BLUE", "Blue") },
		{ "gris", T("MODERN_THEME_GRAY", "Gray") },
	}, {
		default = "violet",
		after = function() Kit.ApplyTheme() end,
	})
	page:Action(T("MODERN_CLASSIC_LABEL", "Classic settings"), T("MODERN_CLASSIC_BUTTON", "Open classic page"),
		function() Modern.OpenClassic() end)
end
