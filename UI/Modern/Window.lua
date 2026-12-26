--[[
	Necrosis - modern options: window shell (PROTOTYPE, Forever)

	Sidebar + scrollable pages built with UI/Modern/Kit.lua. A page that is not migrated yet shows a button that
	opens the classic window on the matching tab, so both windows can live side by side until every page is done.
	"/necmodern" opens this window; "/necmodern on|off" decides which window "/necrosis" and the sphere open.
	Fenêtre d'options moderne : barre latérale + pages ; les pages non migrées renvoient vers la fenêtre classique.
]]

local Kit = Necrosis.ModernKit
local MEDIA = Kit.MEDIA

local Modern = { pages = {}, order = {} }
Necrosis.Modern = Modern

local function T(key, fallback)
	local ok, L = pcall(function() return LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true) end)
	return (ok and L and L[key]) or fallback
end
Modern.T = T

-- Title of a classic tab (same labels as the classic window) || Titre d'un onglet classique
local function ClassicTitle(id, fallback)
	if id == 8 then return T("CONFIG_REMINDER", fallback) end
	local panel = Necrosis.Config and Necrosis.Config.Panel
	return (panel and panel[id]) or fallback
end

-- Opens the classic window on a tab || Ouvre la fenêtre classique sur un onglet
function Modern.OpenClassic(tab)
	local classic = _G["NecrosisGeneralFrame"]
	if not classic then
		-- First opening creates (and shows) the window || La première ouverture crée la fenêtre
		if Modern.classicOpen then Modern.classicOpen(Necrosis) end
		classic = _G["NecrosisGeneralFrame"]
	elseif not classic:IsShown() then
		classic:Show()
	end
	if classic and tab and Necrosis.SetPanel then Necrosis:SetPanel(tab) end
	if Necrosis.ModernFrame then Necrosis.ModernFrame:Hide() end
end

--[[ Register a page.
	def = { id, icon, classic = <old tab number>, title = function|string, build = function(page) | nil }
	`build` fills a Kit page; without it the page just forwards to the classic tab. ]]
function Modern.RegisterPage(def)
	Modern.pages[def.id] = def
	if not def.noNav then table.insert(Modern.order, def.id) end
end

local function PageTitle(def)
	local title = type(def.title) == "function" and def.title() or def.title
	if def.classic then title = ClassicTitle(def.classic, title) end
	return title or def.id
end

function Necrosis:OpenModernOptions(pageId)
	local frame = Necrosis.ModernFrame
	if frame then
		if pageId then
			frame:SelectPage(pageId)
			frame:Show()
		else
			frame:SetShown(not frame:IsShown())
		end
		return
	end

	frame = Kit.Surface(UIParent, "panel", "line")
	Necrosis.ModernFrame = frame
	_G["NecrosisModernFrame"] = frame
	frame:SetSize(780, 620)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetScript("OnHide", Kit.ClosePopup)
	tinsert(UISpecialFrames, "NecrosisModernFrame")

	-- Sidebar || Barre latérale
	local side = Kit.Surface(frame, "side")
	side:SetPoint("TOPLEFT", 1, -1)
	side:SetPoint("BOTTOMLEFT", 1, 1)
	side:SetWidth(214)
	-- Round logo (128x128 TGA, transparent corners) || Logo rond
	local emblem = side:CreateTexture(nil, "ARTWORK")
	emblem:SetTexture(MEDIA .. "Logo.tga")
	emblem:SetSize(64, 64) -- texture is 128: exact 2:1, no shimmering
	emblem:SetPoint("TOPLEFT", 12, -8)
	local logo = Kit.Text(side, 20, "Necrosis", Kit.text, true)
	logo:SetPoint("TOPLEFT", emblem, "TOPRIGHT", 8, -14)
	local sub = Kit.Text(side, 12, "Forever", Kit.muted)
	sub:SetPoint("TOPLEFT", logo, "BOTTOMLEFT", 0, -2)
	local version = Kit.Text(side, 11, "v" .. tostring(Necrosis.Data and Necrosis.Data.Version or "?"), Kit.muted)
	version:SetPoint("BOTTOMLEFT", 18, 14)

	-- Content area || Zone de contenu
	local content = CreateFrame("Frame", nil, frame)
	content:SetPoint("TOPLEFT", side, "TOPRIGHT", 24, -24)
	content:SetPoint("BOTTOMRIGHT", -24, 20)

	local navButtons, pageFrames, built = {}, {}, {}

	local function build(id)
		local def = Modern.pages[id]
		if built[id] then
			-- A volatile page (content depends on learned spells...) is rebuilt every time it is shown
			if not def.volatile then return end
			local old = pageFrames[id]
			if old then
				old.frame:Hide()
				old.frame:SetParent(nil)
			end
		end
		built[id] = true
		local page = Kit.NewPage(content, PageTitle(def))
		pageFrames[id] = page
		if def.build then
			local ok, err = pcall(def.build, page)
			if not ok then
				page:Section()
				page:Note("|cffff6060Error:|r " .. tostring(err))
			end
		else
			page:Section()
			page:Note(T("MODERN_CLASSIC_NOTE", "This page is not available in the new window yet."))
			page:Action(T("MODERN_CLASSIC_LABEL", "Classic settings"), T("MODERN_CLASSIC_BUTTON", "Open classic page"),
				function() Modern.OpenClassic(def.classic) end)
		end
		page:Finish()
	end

	function frame:SelectPage(id)
		if not Modern.pages[id] then return end
		Kit.ClosePopup()
		build(id)
		self.current = id
		for pid, page in pairs(pageFrames) do page.frame:SetShown(pid == id) end
		for _, b in ipairs(navButtons) do
			b.selected:SetShown(b.id == id)
			b.marker:SetShown(b.id == id)
		end
		pageFrames[id]:Refresh()
	end

	for i, id in ipairs(Modern.order) do
		local def = Modern.pages[id]
		local b = CreateFrame("Button", nil, side)
		b:SetSize(194, 36)
		b:SetPoint("TOPLEFT", 10, -84 - (i - 1) * 40)
		b.id = id
		b.selected = b:CreateTexture(nil, "BACKGROUND")
		b.selected:SetAllPoints()
		Kit.Paint(b.selected, "SetColorTexture", "selected")
		b.marker = b:CreateTexture(nil, "ARTWORK")
		b.marker:SetSize(3, 20)
		b.marker:SetPoint("LEFT", 0, 0)
		Kit.Paint(b.marker, "SetColorTexture", "accent")
		local icon = b:CreateTexture(nil, "ARTWORK")
		icon:SetTexture(MEDIA .. (def.icon or "circle-dot") .. ".tga")
		icon:SetSize(18, 18)
		icon:SetPoint("LEFT", 14, 0)
		icon:SetVertexColor(Kit.muted[1], Kit.muted[2], Kit.muted[3])
		local text = Kit.Text(b, 15, PageTitle(def))
		text:SetPoint("LEFT", icon, "RIGHT", 10, 0)
		text:SetPoint("RIGHT", -6, 0)
		text:SetWordWrap(false)
		b.hover = b:CreateTexture(nil, "BACKGROUND")
		b.hover:SetAllPoints()
		b.hover:SetColorTexture(1, 1, 1, 0.05)
		b.hover:Hide()
		b:SetScript("OnEnter", function(self) self.hover:Show() end)
		b:SetScript("OnLeave", function(self) self.hover:Hide() end)
		b:SetScript("OnClick", function() frame:SelectPage(id) end)
		navButtons[#navButtons + 1] = b
	end

	-- Close button || Bouton de fermeture
	local close = CreateFrame("Button", nil, frame)
	close:SetSize(26, 26)
	close:SetPoint("TOPRIGHT", -10, -10)
	close:SetFrameLevel(frame:GetFrameLevel() + 10)
	local x = close:CreateTexture(nil, "ARTWORK")
	x:SetTexture(MEDIA .. "x.tga")
	x:SetAllPoints()
	x:SetVertexColor(Kit.muted[1], Kit.muted[2], Kit.muted[3])
	close:SetScript("OnEnter", function() x:SetVertexColor(1, 1, 1) end)
	close:SetScript("OnLeave", function() x:SetVertexColor(Kit.muted[1], Kit.muted[2], Kit.muted[3]) end)
	close:SetScript("OnClick", function() frame:Hide() end)

	frame:SelectPage(pageId or Modern.order[1])
	frame:Show()
end

------------------------------------------------------------------------------------------------------
-- ENTRY POINTS || Points d'entrée
------------------------------------------------------------------------------------------------------
-- Which window "/necrosis" and the sphere open: NecrosisConfig.ModernUI = true (modern) / false (classic) /
-- nil (not chosen yet: a small window asks) || Fenêtre ouverte par /necrosis et la sphère ; nil = on demande
Modern.classicOpen = Necrosis.OpenConfigPanel
Necrosis.OpenClassicConfigPanel = Necrosis.OpenConfigPanel

-- Button of the classic window to go to the modern one (created with the classic window)
local function AddSwitchToModern()
	local classic = _G["NecrosisGeneralFrame"]
	if not classic or classic.necrosisModernSwitch then return end
	local b = CreateFrame("Button", nil, classic, "UIPanelButtonTemplate")
	classic.necrosisModernSwitch = b
	b:SetSize(140, 22)
	b:SetPoint("TOPRIGHT", classic, "TOPRIGHT", -62, -26)
	b:SetText(T("MODERN_SWITCH_TO_MODERN", "Modern interface"))
	b:SetScript("OnClick", function() Modern.SetUI(true) end)
end
local classicCreate = Modern.classicOpen
Modern.classicOpen = function(...)
	local r = classicCreate(...)
	AddSwitchToModern()
	return r
end

-- Remembers the choice and shows the matching window || Mémorise le choix et ouvre la fenêtre correspondante
function Modern.SetUI(modern)
	NecrosisConfig.ModernUI = modern and true or false
	if modern then
		local classic = _G["NecrosisGeneralFrame"]
		if classic then classic:Hide() end
		local window = Necrosis.ModernFrame
		if not (window and window:IsShown()) then Necrosis:OpenModernOptions() end
	else
		Modern.OpenClassic()
	end
end

-- First-use window: classic or modern? || Fenêtre de choix au premier usage
local chooser
function Modern.ShowChooser()
	if chooser then
		chooser:SetShown(not chooser:IsShown())
		return
	end
	chooser = Kit.Surface(UIParent, "panel", "line")
	_G["NecrosisUIChooser"] = chooser
	chooser:SetSize(560, 360)
	chooser:SetPoint("CENTER")
	chooser:SetFrameStrata("FULLSCREEN_DIALOG")
	chooser:EnableMouse(true)
	chooser:SetMovable(true)
	chooser:RegisterForDrag("LeftButton")
	chooser:SetScript("OnDragStart", chooser.StartMoving)
	chooser:SetScript("OnDragStop", chooser.StopMovingOrSizing)
	tinsert(UISpecialFrames, "NecrosisUIChooser")

	local logo = chooser:CreateTexture(nil, "ARTWORK")
	logo:SetTexture(MEDIA .. "Logo.tga")
	logo:SetSize(72, 72)
	logo:SetPoint("TOP", 0, -16)
	local title = Kit.Text(chooser, 20, T("MODERN_CHOOSE_TITLE", "Choose your options window"), Kit.text, true)
	title:SetPoint("TOP", logo, "BOTTOM", 0, -8)
	local sub = Kit.Text(chooser, 13, T("MODERN_CHOOSE_SUB", "You can change this whenever you want."), Kit.muted)
	sub:SetPoint("TOP", title, "BOTTOM", 0, -4)

	local function Card(x, heading, text, button, modern)
		local card = Kit.Surface(chooser, "card", "line")
		card:SetSize(240, 150)
		card:SetPoint("TOPLEFT", x, -150)
		local h = Kit.Text(card, 16, heading, Kit.text, true)
		h:SetPoint("TOPLEFT", 14, -14)
		local d = Kit.Text(card, 12, text, Kit.muted)
		d:SetPoint("TOPLEFT", 14, -40)
		d:SetWidth(212)
		d:SetWordWrap(true)
		local btn = Kit.Button(card, 212, button, function()
			chooser:Hide()
			Modern.SetUI(modern)
		end)
		btn:SetPoint("BOTTOM", 0, 14)
	end
	Card(26, T("MODERN_CHOOSE_CLASSIC", "Classic"),
		T("MODERN_CHOOSE_CLASSIC_TEXT", "The window you know: tabs on the side of the original Necrosis panel."),
		T("MODERN_CHOOSE_CLASSIC_BUTTON", "Use the classic window"), false)
	Card(294, T("MODERN_CHOOSE_MODERN", "Modern"),
		T("MODERN_CHOOSE_MODERN_TEXT", "Sidebar, switches and sliders, clearer pages, mounts and proc alerts included."),
		T("MODERN_CHOOSE_MODERN_BUTTON", "Use the modern window"), true)

	local note = Kit.Text(chooser, 12, T("MODERN_CHOOSE_NOTE",
		"Later: Appearance page (modern), the button at the top of the classic window, or /necmodern on|off."), Kit.muted)
	note:SetPoint("BOTTOM", 0, 16)
	note:SetWidth(500)
	note:SetJustifyH("CENTER")
	note:SetWordWrap(true)
	chooser:Show()
end

function Necrosis:OpenConfigPanel(...)
	local ui = NecrosisConfig and NecrosisConfig.ModernUI
	if NecrosisConfig and ui == nil then return Modern.ShowChooser() end
	if ui then return Necrosis:OpenModernOptions() end
	return Modern.classicOpen(self, ...)
end

SLASH_NECMODERN1 = "/necmodern"
SlashCmdList["NECMODERN"] = function(msg)
	msg = strlower(strtrim(msg or ""))
	if msg == "choose" or msg == "reset" then
		-- Forget the choice and ask again (also handy to test the first-use window)
		NecrosisConfig.ModernUI = nil
		if Necrosis.ModernFrame then Necrosis.ModernFrame:Hide() end
		local classic = _G["NecrosisGeneralFrame"]
		if classic then classic:Hide() end
		Modern.ShowChooser()
		return
	end
	if msg == "on" or msg == "off" then
		NecrosisConfig.ModernUI = (msg == "on")
		Necrosis:Msg("Necrosis: modern options " .. msg, "USER")
		return
	end
	Necrosis:OpenModernOptions()
end
