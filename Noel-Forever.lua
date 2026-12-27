------------------------------------------------------------------------------------------------------
-- Surprise de Noël : la sphère s'habille en Père Noël (chapeau + barbe), uniquement en décembre.
-- Le 1er janvier l'habit disparaît tout seul (vérification à la connexion puis toutes les 2 secondes).
-- Christmas surprise: the sphere dresses up as Santa, December only.
------------------------------------------------------------------------------------------------------
local TEXTURE = "Interface\\AddOns\\Necrosis\\UI\\Noel\\Habit"
local BUTTON_SIZE = 58
local SCALE = 128 / 90          -- the sphere takes 90px of the 128px texture
local Y_OFFSET = 8 / 128        -- sphere centre sits 8px below the texture centre

local ALPHA_FAR  = 1.0       -- mouse away: costume fully visible
local ALPHA_NEAR = 0.15      -- mouse over it: fades so the buttons underneath can be used
local FADE_SPEED = 4         -- alpha units per second

local overlay

local function IsChristmasSeason()
	if NecrosisConfig and NecrosisConfig.NoSanta then return false end
	return date("*t").month == 12
end

local function Update()
	local btn = _G["NecrosisButton"]
	if not btn then return end
	if IsChristmasSeason() then
		if not overlay then
			overlay = CreateFrame("Frame", "NecrosisSantaOverlay", btn)
			overlay:EnableMouse(false)
			overlay:SetFrameLevel(btn:GetFrameLevel() + 3)
			overlay.tex = overlay:CreateTexture(nil, "OVERLAY")
			overlay.tex:SetAllPoints()
			overlay.tex:SetTexture(TEXTURE)
			overlay:SetAlpha(ALPHA_FAR)
			-- Cosmetic only (non-secure frame, no mouse capture): safe in combat
			overlay:SetScript("OnUpdate", function(self, elapsed)
				local target = self:IsMouseOver() and ALPHA_NEAR or ALPHA_FAR
				local a = self:GetAlpha()
				if a == target then return end
				local step = FADE_SPEED * elapsed
				if a < target then a = math.min(target, a + step) else a = math.max(target, a - step) end
				self:SetAlpha(a)
			end)
		end
		-- NecrosisButton may be rebuilt after login: always follow the live one
		if overlay:GetParent() ~= btn then
			overlay:SetParent(btn)
			overlay:SetFrameLevel(btn:GetFrameLevel() + 3)
		end
		local size = (btn:GetWidth() > 0 and btn:GetWidth() or BUTTON_SIZE) * SCALE
		overlay:SetSize(size, size)
		overlay:ClearAllPoints()
		overlay:SetPoint("CENTER", btn, "CENTER", 0, size * Y_OFFSET)
		overlay:Show()
	elseif overlay then
		overlay:Hide()
	end
end

Necrosis.UpdateSanta = Update

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function()
	Update()
	if not f.ticker then f.ticker = C_Timer.NewTicker(2, Update) end
end)

-- /necsanta : turn the costume off (or back on). Saved per character.
SLASH_NECSANTA1 = "/necsanta"
SlashCmdList["NECSANTA"] = function()
	NecrosisConfig = NecrosisConfig or {}
	NecrosisConfig.NoSanta = not NecrosisConfig.NoSanta
	Update()
	print("|cffB96AD9Necrosis|r: " .. (NecrosisConfig.NoSanta
		and "Santa costume off (/necsanta to bring it back)."
		or "Santa costume on (/necsanta to remove it)."))
end
