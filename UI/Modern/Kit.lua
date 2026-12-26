--[[
	Necrosis - modern options: widget kit (PROTOTYPE, Forever)

	Flat, themed widgets (switch, slider, dropdown, edit box, button, scroll page) in the spirit of the settings window
	of "Necrosis Reforged" by Crazudemzy (GPL-2.0-or-later). The code is written for Necrosis; only a few textures are
	reused (see the licence files next to this one):
	- Poppins fonts: SIL Open Font License 1.1
	- Lucide icons: ISC
	- Switch track/thumb textures: Necrosis Reforged, GPL-2.0-or-later

	No Blizzard template is used (no UIDropDownMenu, no ShowUIPanel), so nothing here can taint secure code.
	Fenêtre d'options moderne : kit de composants plats et thémés, sans modèle Blizzard (pas de taint).
]]

local addonName = ...
local MEDIA = "Interface\\AddOns\\" .. (addonName or "Necrosis") .. "\\UI\\Modern\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local FONT, FONT_BOLD = MEDIA .. "Poppins-Regular.ttf", MEDIA .. "Poppins-SemiBold.ttf"
-- Poppins is Latin only: Cyrillic / Korean / Chinese clients (spell names come from the client) would show empty boxes,
-- so those locales use the game's own font || Poppins = latin seul : ces clients utilisent la police native du jeu
do
	local loc = GetLocale and GetLocale()
	if loc == "ruRU" or loc == "koKR" or loc == "zhCN" or loc == "zhTW" then
		FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
		FONT_BOLD = FONT
	end
end

local Kit = {}
Necrosis.ModernKit = Kit
Kit.MEDIA = MEDIA

------------------------------------------------------------------------------------------------------
-- THEME || Palette
------------------------------------------------------------------------------------------------------
Kit.themes = {
	violet = { accent = {0.77, 0.62, 0.94}, panel = {0.079, 0.069, 0.096}, side = {0.105, 0.085, 0.132},
		card = {0.115, 0.100, 0.145}, field = {0.060, 0.052, 0.078}, line = {0.27, 0.22, 0.34}, selected = {0.235, 0.159, 0.32} },
	bleu = { accent = {0.43, 0.78, 1.0}, panel = {0.079, 0.087, 0.098}, side = {0.105, 0.117, 0.132},
		card = {0.118, 0.130, 0.146}, field = {0.058, 0.066, 0.078}, line = {0.27, 0.31, 0.36}, selected = {0.12, 0.235, 0.32} },
	gris = { accent = {0.80, 0.84, 0.88}, panel = {0.092, 0.092, 0.098}, side = {0.115, 0.115, 0.124},
		card = {0.130, 0.130, 0.140}, field = {0.067, 0.067, 0.074}, line = {0.24, 0.24, 0.26}, selected = {0.20, 0.20, 0.23} },
}
Kit.text = {0.94, 0.95, 0.97}
Kit.muted = {0.66, 0.68, 0.73}

local themed = setmetatable({}, { __mode = "k" }) -- region -> method -> { role, alpha }
local repaint = setmetatable({}, { __mode = "k" }) -- widgets with a Refresh() to call after a theme change

function Kit.Theme()
	local id = NecrosisConfig and NecrosisConfig.ModernTheme
	return Kit.themes[id] or Kit.themes.violet
end

-- Binds a colour role of the theme to a region, so a theme change repaints it || Lie une région à un rôle de couleur
local function paint(region, method, role, alpha)
	themed[region] = themed[region] or {}
	themed[region][method] = { role, alpha }
	local c = Kit.Theme()[role]
	region[method](region, c[1], c[2], c[3], alpha or 1)
end
Kit.Paint = paint

function Kit.ApplyTheme()
	local theme = Kit.Theme()
	for region, methods in pairs(themed) do
		for method, info in pairs(methods) do
			local c = theme[info[1]]
			if c then region[method](region, c[1], c[2], c[3], info[2] or 1) end
		end
	end
	for widget in pairs(repaint) do widget:Refresh() end
end

------------------------------------------------------------------------------------------------------
-- BASICS || Briques de base
------------------------------------------------------------------------------------------------------
function Kit.Text(parent, size, text, color, bold)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	fs:SetFont(bold and FONT_BOLD or FONT, size, "")
	fs:SetText(text or "")
	local c = color or Kit.text
	fs:SetTextColor(c[1], c[2], c[3])
	fs:SetJustifyH("LEFT")
	return fs
end

function Kit.Surface(parent, role, borderRole)
	local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
	paint(f, "SetBackdropColor", role or "card")
	if borderRole then paint(f, "SetBackdropBorderColor", borderRole, 0.9) else f:SetBackdropBorderColor(0, 0, 0, 0) end
	return f
end

-- Tooltip on hover (the game's own tooltip, harmless in combat) || Infobulle
function Kit.Tooltip(owner, title, body)
	if not (title or body) then return end
	owner:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(title or "", 1, 1, 1)
		if body then GameTooltip:AddLine(body, 0.75, 0.77, 0.82, true) end
		GameTooltip:Show()
	end)
	owner:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Runs fn now, or right after the fight if we are in combat (secure frames can't be changed in combat).
-- One pending call per key: a later request replaces the earlier one. || Exécute fn maintenant ou après le combat.
local pendingAfterCombat, combatWaiter = {}, nil
function Kit.AfterCombat(key, fn)
	if not InCombatLockdown() then
		fn()
		return
	end
	pendingAfterCombat[key] = fn
	if not combatWaiter then
		combatWaiter = CreateFrame("Frame")
		combatWaiter:SetScript("OnEvent", function(self)
			self:UnregisterEvent("PLAYER_REGEN_ENABLED")
			local list = pendingAfterCombat
			pendingAfterCombat = {}
			for _, call in pairs(list) do call() end
		end)
	end
	combatWaiter:RegisterEvent("PLAYER_REGEN_ENABLED")
end

local function hoverBackground(row)
	row.hover = row:CreateTexture(nil, "BACKGROUND")
	row.hover:SetAllPoints()
	row.hover:SetColorTexture(1, 1, 1, 0.04)
	row.hover:Hide()
	row:HookScript("OnEnter", function(self) self.hover:Show() end)
	row:HookScript("OnLeave", function(self) self.hover:Hide() end)
end

local function rowLabel(row, label, hint, rightGap)
	row.label = Kit.Text(row, 15, label)
	row.label:SetPoint("LEFT", 14, hint and 7 or 0)
	row.label:SetPoint("RIGHT", row, "RIGHT", -(rightGap or 80), 0)
	row.label:SetWordWrap(false)
	if hint then
		row.hint = Kit.Text(row, 12, hint, Kit.muted)
		row.hint:SetPoint("LEFT", 14, -9)
		row.hint:SetPoint("RIGHT", row, "RIGHT", -(rightGap or 80), 0)
		row.hint:SetWordWrap(false)
	end
end

------------------------------------------------------------------------------------------------------
-- WIDGETS || Composants (chaque ligne de formulaire a Refresh() pour relire la configuration)
------------------------------------------------------------------------------------------------------
function Kit.Switch(parent, label, get, set, hint)
	local row = CreateFrame("Button", nil, parent)
	row:SetHeight(hint and 46 or 40)
	rowLabel(row, label, hint, 80)
	row.track = row:CreateTexture(nil, "ARTWORK")
	row.track:SetTexture(MEDIA .. "SwitchTrack.tga")
	row.track:SetSize(44, 22)
	row.track:SetPoint("RIGHT", -14, 0)
	row.thumb = row:CreateTexture(nil, "OVERLAY")
	row.thumb:SetTexture(MEDIA .. "SwitchThumb.tga")
	row.thumb:SetSize(22, 22)
	hoverBackground(row)

	function row:Refresh()
		local on = get() and true or false
		self.thumb:ClearAllPoints()
		self.thumb:SetPoint(on and "RIGHT" or "LEFT", self.track, on and "RIGHT" or "LEFT", 0, 0)
		if on then
			local a = Kit.Theme().accent
			self.track:SetVertexColor(a[1], a[2], a[3], 1)
			self.thumb:SetVertexColor(1, 1, 1, 1)
		else
			self.track:SetVertexColor(0.27, 0.28, 0.31, 1)
			self.thumb:SetVertexColor(0.72, 0.74, 0.78, 1)
		end
	end
	row:SetScript("OnClick", function(self)
		set(not get())
		self:Refresh()
	end)
	row:HookScript("OnShow", row.Refresh)
	repaint[row] = true
	row:Refresh()
	return row
end

function Kit.Slider(parent, label, minV, maxV, step, get, set, fmt)
	fmt = fmt or "%.1f"
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(54)
	row.label = Kit.Text(row, 15, label)
	row.label:SetPoint("TOPLEFT", 14, -8)
	row.label:SetPoint("RIGHT", row, "RIGHT", -90, 0)
	row.label:SetWordWrap(false)
	row.value = Kit.Text(row, 14, "", Kit.muted)
	row.value:SetPoint("TOPRIGHT", -14, -9)
	row.value:SetJustifyH("RIGHT")

	local s = CreateFrame("Slider", nil, row)
	s:SetOrientation("HORIZONTAL")
	s:SetPoint("TOPLEFT", 14, -36)
	s:SetPoint("TOPRIGHT", -14, -36)
	s:SetHeight(12)
	s:SetMinMaxValues(minV, maxV)
	s:SetValueStep(step)
	s:SetObeyStepOnDrag(true)
	local track = s:CreateTexture(nil, "BACKGROUND")
	track:SetPoint("LEFT")
	track:SetPoint("RIGHT")
	track:SetHeight(4)
	track:SetColorTexture(0.28, 0.28, 0.32, 1)
	local fill = s:CreateTexture(nil, "ARTWORK")
	fill:SetPoint("LEFT", track, "LEFT")
	fill:SetHeight(4)
	paint(fill, "SetColorTexture", "accent")
	local thumb = s:CreateTexture(nil, "OVERLAY")
	thumb:SetTexture(MEDIA .. "SwitchThumb.tga")
	thumb:SetSize(16, 16)
	s:SetThumbTexture(thumb)

	local function update(value)
		row.value:SetText(string.format(fmt, value))
		local width = s:GetWidth()
		if width and width > 0 then
			fill:SetWidth(math.max(width * (value - minV) / math.max(maxV - minV, 0.0001), 1))
		end
	end
	s:SetScript("OnValueChanged", function(_, value, byUser)
		update(value)
		if byUser then set(value) end
	end)
	s:SetScript("OnSizeChanged", function() update(s:GetValue()) end)
	row.slider = s
	function row:Refresh()
		local v = get()
		if type(v) ~= "number" then v = minV end
		s:SetValue(v)
		update(v)
	end
	row:HookScript("OnShow", row.Refresh)
	row:Refresh()
	return row
end

function Kit.Button(parent, width, text, onClick)
	local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
	b:SetSize(width, 30)
	b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
	paint(b, "SetBackdropColor", "field")
	paint(b, "SetBackdropBorderColor", "line", 0.9)
	b.label = Kit.Text(b, 14, text)
	b.label:SetPoint("CENTER")
	b:SetScript("OnEnter", function(self)
		local a = Kit.Theme().accent
		self:SetBackdropBorderColor(a[1], a[2], a[3], 1)
	end)
	b:SetScript("OnLeave", function(self)
		local c = Kit.Theme().line
		self:SetBackdropBorderColor(c[1], c[2], c[3], 0.9)
	end)
	b:SetScript("OnClick", onClick)
	return b
end

-- Row holding a button on the right (action) || Ligne avec bouton d'action
function Kit.ActionRow(parent, label, buttonText, onClick, hint)
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(hint and 50 or 44)
	rowLabel(row, label, hint, 190)
	row.button = Kit.Button(row, 170, buttonText, onClick)
	row.button:SetPoint("RIGHT", -14, 0)
	function row:Refresh() end
	return row
end

-- Dropdown (own popup, no UIDropDownMenu) || Liste déroulante
-- options() -> { {value, text}, ... } ; get() -> value ; set(value)
local activePopup
local function closePopup()
	if activePopup then
		if activePopup.catcher then activePopup.catcher:Hide() end
		activePopup:Hide()
		activePopup = nil
	end
end
Kit.ClosePopup = closePopup

function Kit.Dropdown(parent, label, options, get, set, hint)
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(hint and 50 or 44)
	rowLabel(row, label, hint, 250)

	local button = CreateFrame("Button", nil, row, "BackdropTemplate")
	button:SetSize(220, 28)
	button:SetPoint("RIGHT", -14, 0)
	button:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
	paint(button, "SetBackdropColor", "field")
	paint(button, "SetBackdropBorderColor", "line", 0.9)
	button.text = Kit.Text(button, 14, "")
	button.text:SetPoint("LEFT", 10, 0)
	button.text:SetPoint("RIGHT", -28, 0)
	button.text:SetWordWrap(false)
	local chevron = button:CreateTexture(nil, "ARTWORK")
	chevron:SetTexture(MEDIA .. "chevron-down.tga")
	chevron:SetSize(14, 14)
	chevron:SetPoint("RIGHT", -8, 0)
	chevron:SetVertexColor(Kit.muted[1], Kit.muted[2], Kit.muted[3])
	row.button = button

	function row:Refresh()
		local current, text = get(), ""
		for _, option in ipairs(options()) do
			if option[1] == current then text = option[2] break end
		end
		button.text:SetText(text)
	end

	button:SetScript("OnClick", function(self)
		if activePopup and activePopup.owner == self then closePopup() return end
		closePopup()
		local list = options()
		local visible = math.min(8, #list)
		-- Invisible full-screen layer under the list: a click anywhere else lands on it and closes the list.
		-- No mouse-position test is needed, so a click on an entry can't be mistaken for an outside click.
		-- Plan invisible sous la liste : un clic ailleurs la ferme, un clic sur un élément n'est jamais pris pour un clic extérieur.
		local catcher = CreateFrame("Button", nil, UIParent)
		catcher:SetAllPoints(UIParent)
		catcher:SetFrameStrata("TOOLTIP")
		catcher:SetFrameLevel(1)
		catcher:RegisterForClicks("AnyUp")
		catcher:SetScript("OnClick", closePopup)

		local popup = Kit.Surface(UIParent, "field", "line")
		popup.owner = self
		popup.catcher = catcher
		popup:SetFrameStrata("TOOLTIP")
		popup:SetFrameLevel(20)
		popup:SetSize(self:GetWidth(), visible * 30 + 8)
		popup:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -2)
		popup:SetClampedToScreen(true)
		popup:EnableMouse(true)
		popup:EnableMouseWheel(true)
		local offset, rows = 0, {}
		local function refresh()
			for i, item in ipairs(rows) do
				local entry = list[offset + i]
				item:SetShown(entry ~= nil)
				if entry then
					item.value = entry[1]
					item.text:SetText(entry[2])
					item.mark:SetShown(entry[1] == get())
				end
			end
		end
		for i = 1, visible do
			local item = CreateFrame("Button", nil, popup)
			item:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 30)
			item:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 30)
			item:SetHeight(30)
			item.text = Kit.Text(item, 14, "")
			item.text:SetPoint("LEFT", 8, 0)
			item.text:SetPoint("RIGHT", -24, 0)
			item.text:SetWordWrap(false)
			item.mark = item:CreateTexture(nil, "ARTWORK")
			item.mark:SetTexture(MEDIA .. "check.tga")
			item.mark:SetSize(14, 14)
			item.mark:SetPoint("RIGHT", -6, 0)
			paint(item.mark, "SetVertexColor", "accent")
			hoverBackground(item)
			item:RegisterForClicks("LeftButtonUp")
			item:SetScript("OnClick", function(it)
				set(it.value)
				closePopup()
				row:Refresh()
			end)
			rows[i] = item
		end
		popup:SetScript("OnMouseWheel", function(_, delta)
			offset = math.max(0, math.min(#list - visible, offset - delta))
			refresh()
		end)
		refresh()
		popup:Show()
		activePopup = popup
	end)
	row:HookScript("OnShow", row.Refresh)
	row:HookScript("OnHide", closePopup)
	row:Refresh()
	return row
end

-- Text / number field || Champ de saisie
function Kit.EditBox(parent, label, get, set, numeric, hint)
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(hint and 50 or 44)
	rowLabel(row, label, hint, 190)
	local holder = Kit.Surface(row, "field", "line")
	holder:SetSize(170, 28)
	holder:SetPoint("RIGHT", -14, 0)
	local box = CreateFrame("EditBox", nil, holder)
	box:SetPoint("TOPLEFT", 8, -2)
	box:SetPoint("BOTTOMRIGHT", -8, 2)
	box:SetAutoFocus(false)
	box:SetFont(FONT, 14, "")
	box:SetTextColor(Kit.text[1], Kit.text[2], Kit.text[3])
	box:SetMaxLetters(numeric and 8 or 64)
	row.box = box
	function row:Refresh()
		local v = get()
		box:SetText(v ~= nil and tostring(v) or "")
	end
	local function commit(self)
		local text = self:GetText()
		if numeric then
			local n = tonumber(text)
			if n then set(n) end
		else
			set(text)
		end
		row:Refresh()
		self:ClearFocus()
	end
	box:SetScript("OnEnterPressed", commit)
	box:SetScript("OnEditFocusLost", commit)
	box:SetScript("OnEscapePressed", function(self) row:Refresh() self:ClearFocus() end)
	row:HookScript("OnShow", row.Refresh)
	row:Refresh()
	return row
end

------------------------------------------------------------------------------------------------------
-- PAGE BUILDER || Constructeur de pages
-- A page is a scrollable column of cards; every card holds form rows.
------------------------------------------------------------------------------------------------------
local Page = {}
Page.__index = Page

function Kit.NewPage(parent, title)
	local self = setmetatable({}, Page)
	self.frame = CreateFrame("Frame", nil, parent)
	self.frame:SetAllPoints()
	self.title = Kit.Text(self.frame, 22, title or "", Kit.text, true)
	self.title:SetPoint("TOPLEFT", 4, 0)

	local scroll = CreateFrame("ScrollFrame", nil, self.frame)
	scroll:SetPoint("TOPLEFT", 0, -42)
	scroll:SetPoint("BOTTOMRIGHT", -14, 0)
	scroll:EnableMouseWheel(true)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(10, 10)
	scroll:SetScrollChild(content)
	scroll:SetScript("OnSizeChanged", function(_, w) content:SetWidth(w) end)
	self.scroll, self.content = scroll, content

	-- Thin scrollbar || Barre de défilement fine
	local bar = self.frame:CreateTexture(nil, "ARTWORK")
	bar:SetWidth(4)
	bar:SetPoint("TOPRIGHT", 0, -42)
	bar:SetPoint("BOTTOMRIGHT", 0, 0)
	bar:SetColorTexture(1, 1, 1, 0.05)
	local thumb = self.frame:CreateTexture(nil, "OVERLAY")
	thumb:SetWidth(4)
	paint(thumb, "SetColorTexture", "accent", 0.8)
	local function updateBar()
		local view, total = scroll:GetHeight(), content:GetHeight()
		local range = math.max(total - view, 0)
		bar:SetShown(range > 0)
		thumb:SetShown(range > 0)
		if range > 0 and view > 0 then
			local size = math.max(24, view * view / total)
			thumb:SetHeight(size)
			thumb:ClearAllPoints()
			thumb:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, -(view - size) * scroll:GetVerticalScroll() / range)
		end
	end
	scroll:SetScript("OnMouseWheel", function(s, delta)
		local range = math.max(content:GetHeight() - s:GetHeight(), 0)
		s:SetVerticalScroll(math.max(0, math.min(range, s:GetVerticalScroll() - delta * 48)))
		updateBar()
	end)
	scroll:SetScript("OnVerticalScroll", updateBar)
	self.updateBar = updateBar

	self.rows = {}
	self.y = 0
	return self
end

-- Starts a new card with an optional heading || Nouvelle carte avec titre
function Page:Section(heading)
	local card = Kit.Surface(self.content, "card", "line")
	card:SetPoint("TOPLEFT", 0, -self.y)
	card:SetPoint("TOPRIGHT", 0, -self.y)
	self.card, self.cardY = card, 6
	if heading then
		local fs = Kit.Text(card, 12, string.upper(heading), Kit.muted, true)
		fs:SetPoint("TOPLEFT", 14, -12)
		self.cardY = 34
	end
	card:SetHeight(self.cardY + 6)
	self.y = self.y + self.cardY + 6 + 14
	return card
end

function Page:Add(row)
	if not self.card then self:Section() end
	row:SetParent(self.card)
	row:ClearAllPoints()
	row:SetPoint("TOPLEFT", 0, -self.cardY)
	row:SetPoint("TOPRIGHT", 0, -self.cardY)
	local h = row:GetHeight()
	self.cardY = self.cardY + h + 2
	self.card:SetHeight(self.cardY + 6)
	self.y = self.y + h + 2
	self.rows[#self.rows + 1] = row
	self.content:SetHeight(self.y + 10)
	return row
end

function Page:Note(text)
	local row = CreateFrame("Frame", nil, self.content)
	local fs = Kit.Text(row, 13, text, Kit.muted)
	fs:SetPoint("TOPLEFT", 14, -8)
	fs:SetPoint("RIGHT", row, "RIGHT", -14, 0)
	fs:SetWordWrap(true)
	row:SetHeight(40)
	function row:Refresh() end
	return self:Add(row)
end

function Page:Refresh()
	for _, row in ipairs(self.rows) do if row.Refresh then row:Refresh() end end
end

function Page:Finish()
	self.content:SetHeight(self.y + 10)
	self.updateBar()
end

-- opts.indent: sub-option shown further right; opts.enabled(): function telling whether the row can be used
-- (a disabled row is dimmed and ignores the mouse) || sous-option indentée ; ligne grisée quand elle est désactivée
function Page:Decorate(row, opts)
	if opts.indent and row.label then
		row.label:ClearAllPoints()
		row.label:SetPoint("LEFT", 14 + 20 * opts.indent, row.hint and 7 or 0)
		row.label:SetPoint("RIGHT", row, "RIGHT", -80, 0)
	end
	if opts.enabled then
		local base = row.Refresh
		row.Refresh = function(r)
			base(r)
			local on = opts.enabled() and true or false
			r:SetAlpha(on and 1 or 0.4)
			r:EnableMouse(on)
			if r.slider then r.slider:EnableMouse(on) end
		end
		row:Refresh()
	end
end

-- Shortcuts bound to NecrosisConfig || Raccourcis liés à NecrosisConfig
function Page:Check(label, key, opts)
	opts = opts or {}
	local default = opts.default
	local row = Kit.Switch(self.content, label,
		function()
			if opts.get then return opts.get() end
			local v = NecrosisConfig[key]
			if v == nil then return default end
			return v
		end,
		function(on)
			if opts.set then opts.set(on) else NecrosisConfig[key] = on and true or false end
			if on and opts.onOn then opts.onOn() end
			if not on and opts.onOff then opts.onOff() end
			if opts.after then opts.after(on) end
			self:Refresh() -- other rows may depend on this one || d'autres lignes peuvent en dépendre
		end,
		opts.hint)
	if opts.tip then Kit.Tooltip(row, label, opts.tip) end
	self:Decorate(row, opts)
	return self:Add(row)
end

function Page:Range(label, key, minV, maxV, step, opts)
	opts = opts or {}
	local row = Kit.Slider(self.content, label, minV, maxV, step,
		function()
			if opts.get then return opts.get() end
			local v = NecrosisConfig[key]
			if v == nil then return opts.default end
			return v
		end,
		function(v)
			if opts.set then opts.set(v) else NecrosisConfig[key] = v end
			if opts.after then opts.after(v) end
		end,
		opts.fmt)
	if opts.tip then Kit.Tooltip(row, label, opts.tip) end
	if opts.onEnter then row.slider:HookScript("OnEnter", opts.onEnter) end
	if opts.onLeave then row.slider:HookScript("OnLeave", opts.onLeave) end
	self:Decorate(row, opts)
	return self:Add(row)
end

function Page:Choice(label, key, options, opts)
	opts = opts or {}
	local row = Kit.Dropdown(self.content, label,
		type(options) == "function" and options or function() return options end,
		function()
			if opts.get then return opts.get() end
			local v = NecrosisConfig[key]
			if v == nil then return opts.default end
			return v
		end,
		function(v)
			if opts.set then opts.set(v) else NecrosisConfig[key] = v end
			if opts.after then opts.after(v) end
		end,
		opts.hint)
	return self:Add(row)
end

function Page:Action(label, buttonText, onClick, hint)
	return self:Add(Kit.ActionRow(self.content, label, buttonText, onClick, hint))
end

function Page:Field(label, key, opts)
	opts = opts or {}
	local row = Kit.EditBox(self.content, label,
		function()
			if opts.get then return opts.get() end
			return NecrosisConfig[key]
		end,
		function(v)
			if opts.set then opts.set(v) else NecrosisConfig[key] = v end
			if opts.after then opts.after(v) end
		end,
		opts.numeric, opts.hint)
	return self:Add(row)
end
