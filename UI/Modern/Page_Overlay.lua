--[[
	Necrosis - modern options: "Proc alerts" page (SpellActivations, replaces the game's AddOns options panel)
	- Necrosis alerts: Shadow Trance / Backlash buttons, Banish / Enslave buttons (same keys as the Misc page).
	- On-screen proc effects (SpellActivationOverlayDB.alert / .glow): opacity, size, distance, position, countdowns,
	  glowing buttons, test. Same database and same SAO:ApplySpellAlert* calls as the game's panel.
	Page « Alertes » : alertes de Necrosis + effets à l'écran des procs (mêmes données que le panneau du jeu).
]]

local _, SAO = ...

local Modern = Necrosis.Modern
local Kit = Necrosis.ModernKit
Modern.Build = Modern.Build or {}

local function HideFrame(f) if f and not InCombatLockdown() then f:Hide() end end

local function Alert()
	local db = SpellActivationOverlayDB
	if not db then return nil end
	db.alert = db.alert or {}
	db.alert.center = db.alert.center or { x = 0, y = 0 }
	db.alert.countdown = db.alert.countdown or { visual = 1, text = 0 }
	return db.alert
end

-- Overlay test: same fake overlays as the game's panel, shown for 5 s and refreshed until switched off
local test = { on = false }
local function StopTest()
	if not test.on then return end
	test.on = false
	if test.ticker then test.ticker:Cancel() test.ticker = nil end
	for _, id in ipairs({ 42, 43, 44 }) do SAO:DeactivateOverlay(id) end
	if SpellActivationOverlayFrame_SetForceAlpha1 then SpellActivationOverlayFrame_SetForceAlpha1(false) end
end
local function StartTest()
	if test.on then return end
	test.on = true
	local left = SAO.IsEra and SAO.IsEra() and "echo_of_the_elements" or "imp_empowerment"
	local top = SAO.IsEra and SAO.IsEra() and "fury_of_stormrage" or "brain_freeze"
	local topPos = SAO.IsCata and SAO.IsCata() and "Top (CW)" or "Top"
	local function show()
		local extra = { strata = "DIALOG", level = 8999 }
		SAO:ActivateOverlay(0, 42, SAO.TexName[left], "Left + Right (Flipped)", 1, 255, 255, 255, 255, false, nil, GetTime() + 5, false, extra)
		SAO:ActivateOverlay(0, 43, SAO.TexName["genericarc_02"], "Left + Right (Flipped)", 1, 255, 255, 255, 255, false, nil, GetTime() + 5, false,
			{ strata = "DIALOG", level = 8999, outer = 1 })
		SAO:ActivateOverlay(0, 44, SAO.TexName[top], topPos, 1, 255, 255, 255, 255, false, nil, GetTime() + 5, false, extra)
	end
	if not pcall(show) then test.on = false return end
	test.ticker = C_Timer.NewTicker(4.9, function()
		for _, id in ipairs({ 42, 43, 44 }) do SAO:RefreshOverlayTimer(id, GetTime() + 5) end
	end)
	-- Full opacity even out of combat
	if SpellActivationOverlayFrame_SetForceAlpha1 then SpellActivationOverlayFrame_SetForceAlpha1(true) end
end

Modern.Build.overlay = function(page)
	local T = Modern.T

	local alert = SAO and Alert()
	if not alert then
		page:Section(T("MODERN_OVERLAY_LABEL", "On-screen proc effects"))
		page:Note(T("MODERN_OVERLAY_MISSING", "The on-screen proc effects are not available."))
		return
	end

	page:Section(T("OVERLAY_SECTION_GLOW", "Action bars and test"))
	local glow = SpellActivationOverlayDB.glow
	if glow then
		page:Check(T("OVERLAY_GLOW", "Glowing buttons"), nil, {
			get = function() return glow.enabled end,
			set = function(on) glow.enabled = on and true or false SAO:ApplyGlowingButtonsToggle() end,
			hint = T("OVERLAY_GLOW_HINT", "Highlight the action buttons of the spells that proc."),
		})
	end
	page:Action(T("OVERLAY_TEST", "Preview the effects"),
		T("OVERLAY_TEST_BUTTON", "Start / stop"), function()
			if test.on then StopTest() else StartTest() end
		end, T("OVERLAY_TEST_HINT", "Shows sample effects until you stop them or close the window."))
	local window = Necrosis.ModernFrame
	if window and not window.necrosisOverlayHook then
		window.necrosisOverlayHook = true
		window:HookScript("OnHide", StopTest)
	end

	-- 1. Necrosis alert buttons || Boutons d'alerte de Necrosis
	page:Section(T("MODERN_SECTION_ALERTS", "Alerts"))
	page:Check(T("ALERT_PROC", "Shadow Trance / Backlash alerts"), "ShadowTranceAlert", {
		default = true,
		onOff = function()
			HideFrame(NecrosisShadowTranceButton)
			HideFrame(NecrosisBacklashButton)
		end,
		after = function() if Necrosis.UpdateTranceSound then Necrosis.UpdateTranceSound() end end,
	})
	page:Check(T("ALERT_CREATURE", "Banish / Enslave alerts on target"), "CreatureAlert", {
		default = true,
		onOff = function()
			if Necrosis.SetAlertShown then
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_demon, false)
				Necrosis.SetAlertShown(NecrosisCreatureAlertButton_elemental, false)
			end
		end,
	})

	-- 2. On-screen effects || Effets à l'écran
	page:Section(T("MODERN_OVERLAY_LABEL", "On-screen proc effects"))
	page:Range(T("OVERLAY_OPACITY", "Opacity (0 = off)"), nil, 0, 1, 0.05, {
		fmt = "%.2f",
		get = function() return alert.opacity or 1 end,
		set = function(v)
			local was = alert.enabled
			alert.opacity = v
			alert.enabled = v > 0
			SAO:ApplySpellAlertOpacity(alert.enabled ~= was)
		end,
	})
	page:Range(T("OVERLAY_SCALE", "Size"), nil, 0.25, 2.5, 0.05, {
		fmt = "%.2f",
		get = function() return alert.scale or 1 end,
		set = function(v) alert.scale = v SAO:ApplySpellAlertGeometry() end,
	})
	page:Range(T("OVERLAY_OFFSET", "Distance from the character"), nil, -200, 400, 20, {
		fmt = "%d",
		get = function() return alert.offset or 0 end,
		set = function(v) alert.offset = v SAO:ApplySpellAlertGeometry() end,
	})
	page:Range(T("OVERLAY_X", "Horizontal position"), nil, -512, 512, 1, {
		fmt = "%d",
		get = function() return alert.center.x or 0 end,
		set = function(v) alert.center.x = v SAO:ApplySpellAlertGeometry() end,
	})
	page:Range(T("OVERLAY_Y", "Vertical position"), nil, -384, 384, 1, {
		fmt = "%d",
		get = function() return alert.center.y or 0 end,
		set = function(v) alert.center.y = v SAO:ApplySpellAlertGeometry() end,
	})

	page:Section(T("OVERLAY_SECTION_TIMER", "Countdown"))
	page:Check(T("OVERLAY_COUNTDOWN_VISUAL", "Visual countdown"), nil, {
		get = function() return (alert.countdown.visual or 0) > 0 end,
		set = function(on) alert.countdown.visual = on and 1 or 0 SAO:ApplySpellAlertTimer() end,
	})
	page:Range(T("OVERLAY_COUNTDOWN_TEXT", "Countdown text size (0 = off)"), nil, 0, 7, 0.1, {
		fmt = "%.1f",
		get = function() return alert.countdown.text or 0 end,
		set = function(v) alert.countdown.text = v SAO:ApplySpellAlertTimer() end,
	})

	-- Per-spell choices (variants, glowing per spell) stay in the game's AddOns panel
	page:Section()
	page:Action(T("MODERN_OVERLAY_LABEL", "On-screen proc effects"), T("OPEN_OPTIONS_OVERLAY", "Open Spell Overlay Options"),
		function()
			local panel = SAO and SAO.OptionsPanel
			if not (panel and panel.category) then
				UIErrorsFrame:AddMessage("Spell overlay options are not available", 1, 0.1, 0.1)
				return
			end
			-- The game refuses to open its settings window from an addon during combat
			if InCombatLockdown() then
				UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1, 0.1, 0.1)
				return
			end
			StopTest()
			if Necrosis.ModernFrame then Necrosis.ModernFrame:Hide() end
			Settings.OpenToCategory(panel.category:GetID())
		end,
		T("OVERLAY_ADVANCED_HINT", "Advanced: choices for each spell."))
end
