-- [[ Namespaces ]] --
local addonName, addon = ...;

-- [[ Version data ]] --
local version = (GetBuildInfo());
local major = string.match(version, "(%d+)%.(%d+)%.(%d+)(%w?)");
addon.IsDragonflightRetail = major == "10";

-- [[ Load addon ]] --
local loadHelper = CreateFrame("Frame");
loadHelper:RegisterEvent("ADDON_LOADED");

function loadHelper:OnEvent(event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 == "Krowi_Vendorer" then -- This always needs to load
            addon.Objects.ItemType.Load();

            addon.Options:Load(); -- Needs ItemType

            KrowiV_SavedData = KrowiV_SavedData or {};
            KrowiV_SavedData.IgnoredItems = KrowiV_SavedData.IgnoredItems or {};
            KrowiV_SavedData.JunkItems = KrowiV_SavedData.JunkItems or {};

            addon.Icon:Load();

            addon.GUI.ItemTooltip.Load();
        end
    end
end
loadHelper:SetScript("OnEvent", loadHelper.OnEvent);