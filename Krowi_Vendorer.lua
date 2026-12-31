-- [[ Namespaces ]] --
local addonName, addon = ...;

-- [[ Load addon ]] --
local loadHelper = CreateFrame("Frame");
loadHelper:RegisterEvent("ADDON_LOADED");

function loadHelper:OnEvent(event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 == "Krowi_Vendorer" then -- This always needs to load
            addon.Objects.ItemType.Load();

            addon.Settings.Migrations.Load(); -- The saved variables, before anything reads one

            addon.Icon.LoadFromSettings();

            addon.GUI.ItemTooltip.Load();
        end
    end
end
loadHelper:SetScript("OnEvent", loadHelper.OnEvent);