------------------------------------------------------------------------------------------------------
-- Grimoire tracker (Forever): at the demon trainer, mark the grimoires your demons already know.
-- Idea: "Grimoire Keeper" (Entropy, itself based on GrimoireKeeper by Artur Morozov / Artur91425, MIT).
-- This is a new, lighter implementation written for Necrosis; only the spell -> item ID table is shared.
--
-- 1. The pet spellbook is read when a demon is summoned / its spells change: learned grimoires are stored
--    in NecrosisConfig.Grimoires (per character), so they are remembered when another demon is out.
-- 2. When a vendor sells grimoires, each known one gets a green check and a dimmed icon.
-- The game's own "Already known" tooltip line is also honoured.
------------------------------------------------------------------------------------------------------
-- Pet spells, all ranks: array position = rank. Index = spell family (Imp, Voidwalker, Succubus, Felhunter).
local SPELL_RANKS = {
	{3110, 7799, 7800, 7801, 7802, 11762, 11763},          -- Firebolt
	{6307, 7804, 7805, 11766, 11767},                       -- Blood Pact
	{2947, 8316, 8317, 11770, 11771},                       -- Fire Shield
	{4511},                                                 -- Phase Shift
	{3716, 7809, 7810, 7811, 11774, 11775},                 -- Torment
	{7812, 19438, 19440, 19441, 19442, 19443},              -- Sacrifice
	{17767, 17850, 17851, 17852, 17853, 17854},             -- Consume Shadows
	{17735, 17750, 17751, 17752},                           -- Suffering
	{7814, 7815, 7816, 11778, 11779, 11780},                -- Lash of Pain
	{6360, 7813, 11784, 11785},                             -- Soothing Kiss
	{6358},                                                 -- Seduction
	{7870},                                                 -- Lesser Invisibility
	{19505, 19731, 19734, 19736},                           -- Devour Magic
	{19478, 19655, 19656, 19660},                           -- Tainted Blood
	{19244, 19647},                                         -- Spell Lock
	{19480},                                                -- Paranoia
}
-- spell ID -> grimoire item ID (rank 1 of some spells is trained, not bought: no item)
local SPELL_TO_ITEM = {
	[7799]=16302,[7800]=16316,[7801]=16317,[7802]=16318,[11762]=16319,[11763]=16320,
	[6307]=16321,[7804]=16322,[7805]=16323,[11766]=16324,[11767]=16325,
	[2947]=16326,[8316]=16327,[8317]=16328,[11770]=16329,[11771]=16330,
	[4511]=16331,
	[7809]=16346,[7810]=16347,[7811]=16348,[11774]=16349,[11775]=16350,
	[7812]=16351,[19438]=16352,[19440]=16353,[19441]=16354,[19442]=16355,[19443]=16356,
	[17767]=16357,[17850]=16358,[17851]=16359,[17852]=16360,[17853]=16361,[17854]=16362,
	[17735]=16363,[17750]=16364,[17751]=16365,[17752]=16366,
	[7815]=16368,[7816]=16371,[11778]=16372,[11779]=16373,[11780]=16374,
	[6360]=16375,[7813]=16376,[11784]=16377,[11785]=16378,
	[6358]=16379,
	[7870]=16380,
	[19731]=16381,[19734]=16382,[19736]=16383,
	[19478]=16384,[19655]=16385,[19656]=16386,[19660]=16387,
	[19244]=16388,[19647]=16389,
	[19480]=16390,
}

local GRIMOIRE_ITEMS, SPELL_LOOKUP = {}, {}
for _, itemId in pairs(SPELL_TO_ITEM) do GRIMOIRE_ITEMS[itemId] = true end
for family, ranks in ipairs(SPELL_RANKS) do
	for rank, spellId in ipairs(ranks) do SPELL_LOOKUP[spellId] = { family = family, rank = rank } end
end

local function Safe(v)
	if v ~= nil and issecretvalue and issecretvalue(v) then return nil end
	return v
end

local function Known()
	NecrosisConfig = NecrosisConfig or {}
	NecrosisConfig.Grimoires = NecrosisConfig.Grimoires or {}
	return NecrosisConfig.Grimoires
end

-- A demon knowing rank N of a spell knows every lower rank too (the pet book only keeps the highest).
local function MarkKnown(family, rank)
	local known, ranks = Known(), SPELL_RANKS[family]
	for r = 1, rank do
		local itemId = SPELL_TO_ITEM[ranks[r]]
		if itemId then known[itemId] = true end
	end
end

local function CleanID(id)
	if type(id) ~= "number" then return nil end
	if id > 0xFFFFFF then id = id % 0x1000000 end -- autocast state can sit in the top byte
	return id
end

local function ScanPet()
	if not UnitExists("pet") then return end
	local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
	local count = 0
	if C_SpellBook and C_SpellBook.HasPetSpells then count = C_SpellBook.HasPetSpells() or 0
	elseif HasPetSpells then count = HasPetSpells() or 0 end
	if count == 0 then return end
	for i = 1, count do
		local id
		if C_SpellBook and C_SpellBook.GetSpellBookItemInfo and bank then
			local ok, info = pcall(C_SpellBook.GetSpellBookItemInfo, i, bank)
			if ok and type(info) == "table" then id = Safe(info.spellID) or Safe(info.actionID) end
		end
		id = CleanID(id)
		local entry = id and SPELL_LOOKUP[id]
		if entry then MarkKnown(entry.family, entry.rank) end
	end
end

local function TooltipSaysKnown(index)
	local word = _G.ITEM_SPELL_KNOWN or "Already known"
	if C_TooltipInfo and C_TooltipInfo.GetMerchantItem then
		local ok, data = pcall(C_TooltipInfo.GetMerchantItem, index)
		if ok and type(data) == "table" and type(data.lines) == "table" then
			for _, line in ipairs(data.lines) do
				if Safe(line.leftText) == word then return true end
			end
		end
	end
	return false
end

local function ItemIDFromLink(link)
	link = Safe(link)
	return link and tonumber(link:match("item:(%d+)"))
end

local function Decorate(slot, known)
	local btn = _G["MerchantItem"..slot.."ItemButton"]
	if not btn then return end
	if not btn.necroGrimoire then
		local t = btn:CreateTexture(nil, "OVERLAY", nil, 7)
		t:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
		t:SetSize(22, 22)
		t:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 4, -4)
		btn.necroGrimoire = t
	end
	local icon = btn.icon or _G["MerchantItem"..slot.."ItemButtonIconTexture"]
	btn.necroGrimoire:SetShown(known)
	if icon and icon.SetDesaturated then icon:SetDesaturated(known and true or false) end
end

local function UpdateMerchant()
	if not (MerchantFrame and MerchantFrame:IsShown()) then return end
	local perPage = MERCHANT_ITEMS_PER_PAGE or 10
	local page = MerchantFrame.page or 1
	local known = Known()
	for slot = 1, perPage do
		local index = (page - 1) * perPage + slot
		local itemId = ItemIDFromLink(GetMerchantItemLink(index))
		local isKnown = itemId and GRIMOIRE_ITEMS[itemId] and (known[itemId] or TooltipSaysKnown(index))
		if itemId and GRIMOIRE_ITEMS[itemId] and isKnown and not known[itemId] then known[itemId] = true end
		Decorate(slot, isKnown and true or false)
	end
end

local hooked
local function HookMerchant()
	if hooked or not MerchantFrame then return end
	hooked = true
	if _G.MerchantFrame_UpdateMerchantInfo then
		hooksecurefunc("MerchantFrame_UpdateMerchantInfo", UpdateMerchant)
	elseif MerchantFrame.Update then
		hooksecurefunc(MerchantFrame, "Update", UpdateMerchant)
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("UNIT_PET")
f:RegisterEvent("PET_BAR_UPDATE")
f:RegisterEvent("MERCHANT_SHOW")
f:RegisterEvent("MERCHANT_UPDATE")
f:SetScript("OnEvent", function(_, event, unit)
	if select(2, UnitClass("player")) ~= "WARLOCK" then return end
	if event == "UNIT_PET" and unit ~= "player" then return end
	if event == "MERCHANT_SHOW" or event == "MERCHANT_UPDATE" then
		HookMerchant()
		ScanPet() -- the demon may have learned something since
		UpdateMerchant()
	else
		C_Timer.After(1, ScanPet) -- the pet book is not ready right at the event
	end
end)

------------------------------------------------------------------------------------------------------
-- Grimoire list window: /necgrimoire, or the button of the Misc options (classic and modern windows).
-- Per demon, every grimoire rank: green = known, grey = not known yet. A demon is only recorded once it
-- has been summoned (its pet book is read), so summon each one once.
------------------------------------------------------------------------------------------------------
local FR = GetLocale() == "frFR"
local S = {
	title   = FR and "Grimoires connus" or "Known grimoires",
	button  = FR and "Grimoires connus" or "Known grimoires",
	hint    = FR and "|cff33ff33Vert|r : connu   |cff808080Gris|r : pas encore\nInvoquez chaque démon une fois pour l'enregistrer."
	              or "|cff33ff33Green|r: known   |cff808080Grey|r: not yet\nSummon each demon once to record it.",
	rank    = FR and "R" or "R",
	total   = FR and "Total" or "Total",
}
-- Demons -> the spell families (SPELL_RANKS indexes) they teach, and the summon spell used for the name/icon
local DEMONS = {
	{ summon = 688, fallback = "Imp",        families = { 1, 2, 3, 4 } },
	{ summon = 697, fallback = "Voidwalker", families = { 5, 6, 7, 8 } },
	{ summon = 712, fallback = "Succubus / Incubus", families = { 9, 10, 11, 12 } },
	{ summon = 691, fallback = "Felhunter",  families = { 13, 14, 15, 16 } },
}

local function SpellName(id)
	if C_Spell and C_Spell.GetSpellName then local n = C_Spell.GetSpellName(id); if n then return n end end
	if GetSpellInfo then local n = GetSpellInfo(id); if n then return n end end
end

local function BuildText()
	local known = Known()
	local lines, grandKnown, grandTotal = {}, 0, 0
	for _, demon in ipairs(DEMONS) do
		local dKnown, dTotal, body = 0, 0, {}
		for _, fam in ipairs(demon.families) do
			local ranks, parts = SPELL_RANKS[fam], {}
			for r, spellId in ipairs(ranks) do
				local itemId = SPELL_TO_ITEM[spellId]
				if itemId then
					dTotal = dTotal + 1
					if known[itemId] then
						dKnown = dKnown + 1
						parts[#parts + 1] = "|cff33ff33" .. S.rank .. r .. "|r"
					else
						parts[#parts + 1] = "|cff808080" .. S.rank .. r .. "|r"
					end
				end
			end
			if #parts > 0 then
				body[#body + 1] = "   " .. (SpellName(ranks[#ranks]) or ("#" .. ranks[1])) .. "   " .. table.concat(parts, " ")
			end
		end
		grandKnown, grandTotal = grandKnown + dKnown, grandTotal + dTotal
		local name = SpellName(demon.summon) or demon.fallback
		lines[#lines + 1] = "|cffffd100" .. name .. "|r  (" .. dKnown .. "/" .. dTotal .. ")"
		for _, l in ipairs(body) do lines[#lines + 1] = l end
		lines[#lines + 1] = ""
	end
	lines[#lines + 1] = "|cffffd100" .. S.total .. "|r  " .. grandKnown .. "/" .. grandTotal
	return table.concat(lines, "\n")
end

local listFrame
function Necrosis:ShowGrimoireList()
	if not listFrame then
		local fr = CreateFrame("Frame", "NecrosisGrimoireFrame", UIParent, "BackdropTemplate")
		fr:SetSize(400, 520)
		fr:SetPoint("CENTER")
		fr:SetFrameStrata("DIALOG")
		fr:SetMovable(true)
		fr:EnableMouse(true)
		fr:RegisterForDrag("LeftButton")
		fr:SetScript("OnDragStart", fr.StartMoving)
		fr:SetScript("OnDragStop", fr.StopMovingOrSizing)
		fr:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32, insets = { left = 8, right = 8, top = 8, bottom = 8 },
		})
		local title = fr:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		title:SetPoint("TOP", 0, -16)
		title:SetText(S.title)
		local hint = fr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		hint:SetPoint("TOP", title, "BOTTOM", 0, -6)
		hint:SetText(S.hint)
		local close = CreateFrame("Button", nil, fr, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -4, -4)
		local scroll = CreateFrame("ScrollFrame", nil, fr, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 22, -70)
		scroll:SetPoint("BOTTOMRIGHT", -40, 18)
		local content = CreateFrame("Frame", nil, scroll) -- a scroll child must be a frame, not a font string
		content:SetSize(320, 1)
		scroll:SetScrollChild(content)
		local text = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		text:SetPoint("TOPLEFT")
		text:SetWidth(320)
		text:SetJustifyH("LEFT")
		text:SetJustifyV("TOP")
		fr.text = text
		fr.content = content
		fr:SetScript("OnShow", function(self)
			self.text:SetText(BuildText())
			self.content:SetHeight(self.text:GetStringHeight() + 10)
		end)
		tinsert(UISpecialFrames, "NecrosisGrimoireFrame") -- Escape closes it
		listFrame = fr
	end
	if listFrame:IsShown() then listFrame:Hide() else listFrame:Show() end
end
Necrosis.GrimoireButtonText = S.button

SLASH_NECGRIMOIRE1 = "/necgrimoire"
SlashCmdList["NECGRIMOIRE"] = function() Necrosis:ShowGrimoireList() end
