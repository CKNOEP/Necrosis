--[[
	Necrosis - modern options: page registry. Loaded after the Page_*.lua builders.
	The order below is the order of the sidebar. A page without a builder forwards to the classic tab.
	Registre des pages : l'ordre ci-dessous est celui de la barre latérale ; sans constructeur, la page renvoie
	vers l'onglet classique.
]]

local Modern = Necrosis.Modern
local Build = Modern.Build or {}
local T = Modern.T

-- id, Lucide icon, classic tab number (see Necrosis:SetPanel in XML/Panel-Forever.lua)
local list = {
	{ "sphere",   "circle-dot",          2, volatile = true },
	{ "buttons",  "square-mouse-pointer", 3 },
	{ "mounts",   "user-round",          nil },
	{ "menus",    "book-open",           4, volatile = true },
	{ "timers",   "timer",               5, volatile = true },
	{ "messages", "user-round",          1 },
	{ "queue",    "gem",                 7 },
	{ "reminder", "house",               8 },
	{ "sounds",   "volume-2",            nil },
	{ "overlay",  "search",              nil },
	{ "misc",     "sliders",             6 },
}

local titles = {
	sounds  = function() return T("MODERN_SOUNDS", "Sounds") end,
	mounts  = function() return T("MOUNTS_PAGE_TITLE", "Mounts") end,
	overlay = function() return T("MODERN_OVERLAY_PAGE", "Proc alerts") end,
}

for _, entry in ipairs(list) do
	Modern.RegisterPage({ id = entry[1], icon = entry[2], classic = entry[3], volatile = entry.volatile,
		build = Build[entry[1]],
		title = titles[entry[1]] })
end

Modern.RegisterPage({ id = "look", icon = "check", title = function() return T("MODERN_LOOK", "Appearance") end,
	build = Build.look })
