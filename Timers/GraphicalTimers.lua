--[[
    Necrosis 
    Copyright (C) - copyright file included in this release
--]]

-- Get a reference to the global env variable containing all the frames || On définit G comme étant le tableau contenant toutes les frames existantes.
local _G = getfenv(0)

-- true when v is a secret value (tainted code can't compare it)
local function IsSecret(v)
	return issecretvalue ~= nil and issecretvalue(v) or false
end

-- Pre-allocate table for timer positioning to avoid repeated allocations
local _lastPoint = {}

local function OutputGroup(SpellGroup, index, msg)
	if Necrosis.Debug.timers then
		_G["DEFAULT_CHAT_FRAME"]:AddMessage("OGroup::"
		.." '"..(tostring(msg) or "nyl").."'"
		.." i'"..(tostring(index) or "nyl").."'"
		.." n'"..(tostring(SpellGroup[index].Name) or "nyl").."'"
		.." sn'"..(tostring(SpellGroup[index].SubName) or "nyl").."'"
		.." tg'"..(tostring(SpellGroup[index].TargetGUID) or "nyl").."'"
		.." v'"..(tostring(SpellGroup[index].Visible) or "nyl").."'"
		.." t'"..(tostring(SpellGroup[index].Text) or "nyl").."'"
		)
	end
end
------------------------------------------------------------------------------------------------------
-- FUNCTIONS FOR CREATION OF FRAMES ||FONCTIONS DE CREATION DES FRAMES
------------------------------------------------------------------------------------------------------

--Creation of headers for timer groups || Création des entêtes des groupes de timers
local function CreateGroup(SpellGroup, index)

	local texte = ""
	if _G["NecrosisSpellTimer"..index] then
		local f = _G["NecrosisSpellTimer"..index]
		local FontString = _G["NecrosisSpellTimer"..index.."Text"]
		if SpellGroup[index] and SpellGroup[index].Name then
			texte = SpellGroup[index].Name
		else
			texte = "?"
		end
		if SpellGroup[index] and SpellGroup[index].SubName then
			texte = texte.." - "..SpellGroup[index].SubName
		else
			texte = texte.." - ?"
		end
		-- a secret text (e.g. a target name) can't be compared by tainted code: show it as is
		if not (issecretvalue and issecretvalue(texte)) and texte == "? - ?" then
			f:Hide()
		else
			FontString:SetText(texte)
			f:Show()
		end
		return f
	end

	local FrameName = "NecrosisSpellTimer"..index
	local frame = CreateFrame("Frame", FrameName, UIParent)

	-- Définition de ses attributs
	frame:SetWidth(150)
	frame:SetHeight(10)
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER", 3000, 3000)
	frame:Show()

	-- Définition de la Frame du texte
	local FontString = frame:CreateFontString(FrameName.."Text", "OVERLAY", "TextStatusBarText")

	FontString:SetWidth(150)
	FontString:SetHeight(10)
	FontString:SetJustifyH("CENTER")
	FontString:SetJustifyV("MIDDLE")
	FontString:SetTextColor(1, 1, 1)
	FontString:ClearAllPoints()
	FontString:SetPoint("LEFT", FrameName, "LEFT", 0, 0)
	FontString:Show()

	-- Définition du texte
	if SpellGroup[index] and SpellGroup[index].Name then
		texte = SpellGroup[index].Name
	else
		texte = "?"
	end
	if SpellGroup[index] and SpellGroup[index].SubName then
		texte = texte.." - "..SpellGroup[index].SubName
	else
		texte = texte.." - ?"
	end

	-- a secret text (e.g. a target name) can't be compared by tainted code: show it as is
	if not (issecretvalue and issecretvalue(texte)) and texte == "? - ?" then
		frame:Hide()
	else
		FontString:SetText(texte)
		frame:Show()
	end

	
	OutputGroup(SpellGroup, index, "create")
	
	return frame
	
end

-- Creation of the timers || Création des timers
function Necrosis:AddFrame(FrameName,spellTexture)

	if _G[FrameName] then
		f = _G[FrameName]
		f:ClearAllPoints()
		f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		f:Show()
		--print("Show",FrameName.."Bar",spellTexture, _G[FrameName.."Icon"]:GetTexture())
		
		if spellTexture ~= _G[FrameName.."Icon"]:GetTexture() then
		--print ("different")
		_G[FrameName.."Icon"]:SetTexture(spellTexture)
		end

		return _G[FrameName.."Text"], _G[FrameName.."Bar"], _G[FrameName.."Icon"]

	end

	-- Création de la frame principale du timer
	local frame = CreateFrame("Frame", FrameName, UIParent)

	-- Définition de ses attributs
	frame:SetWidth(150)
	frame:SetHeight(15)
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER", 3000, 3000)
	frame:Show()

	--Définition de sa texture
	local texture = frame:CreateTexture(FrameName.."Texture", "BACKGROUND")

	texture:SetWidth(150)
	texture:SetHeight(10)
	texture:SetTexture(0, 0, 0, 0.5)
	texture:ClearAllPoints()
	texture:SetPoint(NecrosisConfig.SpellTimerJust, FrameName, NecrosisConfig.SpellTimerJust, 0, 0)
	--	(NecrosisConfig.SpellTimerJust, FrameName, NecrosisConfig.SpellTimerJust,spellTexture)
	texture:Show()

	-- Définition de ses textes
	-- Extérieur
	local FontString = frame:CreateFontString(FrameName.."OutText", "OVERLAY", "TextStatusBarText")

	FontString:SetWidth(150)
	FontString:SetHeight(10)
	FontString:SetTextColor(1, 1, 1)
	FontString:ClearAllPoints()

	if NecrosisConfig.SpellTimerPos == -1 then
		FontString:SetPoint("RIGHT", FrameName, "LEFT", -10, 0)
		FontString:SetJustifyH("RIGHT")
	else
		FontString:SetPoint("LEFT", FrameName, "RIGHT", 10, 0)
		FontString:SetJustifyH("LEFT")
	end
	FontString:Show()


	-- Définition de ses textes
	-- Intérieur
	FontString = frame:CreateFontString(FrameName.."Text", "OVERLAY", "GameFontNormalSmall")

	FontString:SetWidth(150)
	FontString:SetHeight(14)
	FontString:SetJustifyH("LEFT")
	FontString:SetJustifyV("MIDDLE")
	FontString:ClearAllPoints()
	FontString:SetPoint("LEFT", FrameName, "LEFT", 10, 0)
	FontString:Show()

	FontString:SetTextColor(1, 1, 1)

	-- Définition de la barre colorée
	local StatusBar = CreateFrame("StatusBar", FrameName.."Bar", frame)

	StatusBar:SetWidth(150)
	StatusBar:SetHeight(15)
	StatusBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	StatusBar:SetStatusBarColor(1, 1, 1, 1)
	StatusBar:SetAlpha(85/100); 
	StatusBar:SetFrameLevel(StatusBar:GetFrameLevel() - 1)
	StatusBar:ClearAllPoints()
	StatusBar:SetPoint(NecrosisConfig.SpellTimerJust, FrameName, NecrosisConfig.SpellTimerJust, 10, 0)

	StatusBar.bg = StatusBar:CreateTexture(nil, "BACKGROUND")
	StatusBar.bg:SetTexture("Interface\\TARGETINGFRAME\\UI-StatusBar")
	StatusBar.bg:SetAllPoints(true)
	StatusBar.bg:SetVertexColor(0, 0, 0 , 1/2)
	StatusBar:Show()
	StatusBar.bg:Show()
	
	-- Définition de l'icone à gauche de la barre
	local Icon_Spell = StatusBar:CreateTexture(FrameName.."Icon", "OVERLAY")
	
	Icon_Spell:SetWidth(15)
	Icon_Spell:SetHeight(15)
	Icon_Spell:SetTexture(spellTexture)
	Icon_Spell:ClearAllPoints()
	Icon_Spell:SetPoint("TOPLEFT", StatusBar, "TOPLEFT", -17, 0)
	Icon_Spell:SetAlpha(85/100); 
	Icon_Spell:Show()
	--print(FrameName,_G[FrameName.."Icon"]:GetTexture())
	
	-- Définition de l'étincelle en bout de barre
	local texture = StatusBar:CreateTexture(FrameName.."Spark", "OVERLAY")

	texture:SetWidth(32)
	texture:SetHeight(32)
	texture:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
	texture:SetBlendMode("ADD")
	texture:ClearAllPoints()
	texture:SetPoint("CENTER", StatusBar, "LEFT", 0, 0)
	texture:Show()

	return FontString, StatusBar , Icon_Spell
end


------------------------------------------------------------------------------------------------------
-- FUNCTIONS TO UPDATE THE DISPLAY || FONCTION DE MISE À JOUR DE L'AFFICHAGE
------------------------------------------------------------------------------------------------------

-- A16: keep the timers of one mob together. Order: group (mobs keep their order of appearance),
-- then end time. Entries without a graphical frame go last, they stop the display loop.
-- A16 : les timers d'un même monstre restent ensemble (groupe, puis heure de fin).
local function TimerBefore(a, b)
	if (a.Gtimer == nil) ~= (b.Gtimer == nil) then return b.Gtimer == nil end
	if (a.Group or 0) ~= (b.Group or 0) then return (a.Group or 0) < (b.Group or 0) end
	if a.TimeMax ~= b.TimeMax then return a.TimeMax < b.TimeMax end
	return (a.Gtimer or 0) < (b.Gtimer or 0)
end

function NecrosisSortTimers(tableau)
	table.sort(tableau, TimerBefore)
end

function NecrosisUpdateTimer(tableau, Changement)
	if not (NecrosisConfig.TimerType == 1 and tableau[1])
	then
		-- Debug: Check why we're returning
		if Necrosis.Debug.timers then
			_G["DEFAULT_CHAT_FRAME"]:AddMessage("NecrosisUpdateTimer returning: TimerType="..tostring(NecrosisConfig.TimerType).." tableau[1]="..tostring(tableau[1]))
		end
		return
	else

 	NecrosisSortTimers(tableau)
	



	end

	-- Ensure the timer anchor frame exists before trying to get its point
	if not _G["NecrosisTimerFrame0"] then
		return
	end

	_lastPoint[1], _lastPoint[2], _lastPoint[3], _lastPoint[4], _lastPoint[5] = NecrosisTimerFrame0:GetPoint()
	local LastGroup = 0

	local yPosition = - NecrosisConfig.SensListe * 17 --le facteur correspond à l'interligne

	-- smooth timers (if selected) || *Lisse* l'écoulement des timers si option sélectionnée
	local Now
	if NecrosisConfig.Smooth then
		Now = GetTime()
	else
		Now = floor(GetTime())
	end

	for index =  1, #tableau, 1 do
		-- Ca arrive quand on passe des timers textes aux timers graphiques
		if not tableau[index].Gtimer then break end

		-- selection of frames timer that vary with time || Sélection des frames du timer qui varient en fonction du temps
		local Frame = _G["NecrosisTimerFrame"..tableau[index].Gtimer]
		local StatusBar = _G["NecrosisTimerFrame"..tableau[index].Gtimer.."Bar"]
		local Spark = _G["NecrosisTimerFrame"..tableau[index].Gtimer.."Spark"]
		local Text = _G["NecrosisTimerFrame"..tableau[index].Gtimer.."OutText"]

		-- Safety check: if frame doesn't exist, skip this timer
		if not Frame or not StatusBar then
			break
		end

		--print(tableau[index].Name,tableau[index].Time)
		--	todo for index =  1, #tableau, 1 do


		-- move frames to ensure they dont overlap || Déplacement des Frames si besoin pour qu'elles ne se chevauchent pas
		if Changement then
			-- if the frame belongs to a mob group, then move the whole group || Si les Frames appartiennent à un groupe de mob, et qu'on doit changer de groupe
			if not (tableau[index].Group == LastGroup) then
				-- Add extra spacing between general timers (1-3) and target timers (4+)
				if (LastGroup <= 3 and tableau[index].Group >= 4) or (LastGroup >= 4 and tableau[index].Group > LastGroup) then
					_lastPoint[5] = _lastPoint[5] + 1.5 * yPosition
				end

				-- Add group header for target groups
				if tableau[index].Group > 3 then
					local f = CreateGroup(Changement, tableau[index].Group)
					_lastPoint[5] = _lastPoint[5] + 0.8 * yPosition
					f:ClearAllPoints()
					f:SetPoint(_lastPoint[1], _lastPoint[2], _lastPoint[3], _lastPoint[4], _lastPoint[5])
					_lastPoint[5] = _lastPoint[5] + 0.2 * yPosition
				end

				LastGroup = tableau[index].Group

			end
			Frame:ClearAllPoints()
			_lastPoint[5] = _lastPoint[5] + yPosition
			Frame:SetPoint(_lastPoint[1], _lastPoint[2], _lastPoint[3], _lastPoint[4], _lastPoint[5])
		
		end

		-- creation of color timers || Création de la couleur des timers en fonction du temps
		local r, g
		local b = 37/255
		local b_end = tableau[index].TimeMax -- tableau[index].MaxBar tableau[index].TimeMax
		local PercentColor = (b_end - Now) / tableau[index].MaxBar
		--print (b_end - Now ,tableau[index].Time,tableau[index].MaxBar)
		if PercentColor > 0.5 then -- red varient
			r = (207/255) - (1 - PercentColor) * 2 * (207/255)
			g = 1
		else -- green varient
			r = 1
			g = (207/255) - (0.5 - PercentColor) * 2 * (207/255)
		end

		-- calculate the position of the spark on the timer || Calcul de la position de l'étincelle sur la barre de status

		--local sparkPosition = 150 * (b_end - Now) / tableau[index].Time
		local sparkPosition = (150 * PercentColor)
		if sparkPosition < 1 then sparkPosition = 1 end
		if sparkPosition > 150 then sparkPosition = 150 end

		-- set the color and determine the portion to be filled || Définition de la couleur du timer et de la quantitée de jauge remplie
		statusMin, statusMax = StatusBar:GetMinMaxValues()
		StatusBar:SetValue(2 * b_end - (tableau[index].Time + Now))
		StatusBar:SetStatusBarColor(r, g, b)
		StatusBar:SetAlpha(NecrosisConfig.NecrosisAlphaBar/100); 
		Spark:ClearAllPoints()
		Spark:SetPoint("CENTER", StatusBar, "LEFT", sparkPosition, 0)

		-- update the clock value on the timer || Affichage du chrono extérieur
		local minutes, secondes, affichage = 0, 0, nil
		secondes = b_end - floor(GetTime())
		minutes = floor(secondes / 60 )
		secondes = math.fmod(secondes, 60)

		if minutes > 9 then
			affichage = minutes..":"
		elseif minutes > 0 then
			affichage = "0"..minutes..":"
		else
			affichage = "0:"
		end

		if secondes > 9 then
			affichage = affichage..secondes
		else
			affichage = affichage.."0"..secondes
		end

		if (tableau[index].Type == 1 or tableau[index].Type == 3 
		and tableau[index].Target and (IsSecret(tableau[index].Target) or not (tableau[index].Target == ""))) then
			if NecrosisConfig.SpellTimerPos == 1 then
				affichage = affichage.." - "..tableau[index].Target
			else
				affichage = tableau[index].Target.." - "..affichage
			end
		end


		Text:SetText(affichage.." - "..floor(tableau[index].MaxBar / 60 ).."'")
		--print("Update",tableau[index].spell.ID, _G["NecrosisTimerFrame"..tableau[index].Gtimer.."Icon"]:GetTexture())
	end
end
