-- "Force English language" option. Must be loaded right after Localization.lua (enUS) and before the other locales.
-- Saved variables are not available while the files load, so the English texts are kept aside here and put back at ADDON_LOADED.
-- Option "Forcer l'affichage en anglais" : on garde les textes anglais de cote et on les remet une fois les reglages charges.

local addonName = ...

local L = LibStub("AceLocale-3.0"):GetLocale(NECROSIS_ID, true)

local english = {}
for key, value in pairs(L) do
	english[key] = value
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
	if name ~= addonName then return end
	self:UnregisterAllEvents()

	if not (NecrosisConfig and NecrosisConfig.ForceEnglish) then return end

	for key, value in pairs(english) do
		rawset(L, key, value)
	end
	-- Texts already copied into tables while loading || Textes deja recopies dans des tables au chargement
	if Necrosis and Necrosis.BuildLocalizedTexts then
		Necrosis.BuildLocalizedTexts()
	end
end)
