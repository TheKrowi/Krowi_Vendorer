local _, addon = ...;
local icon = addon.Icon;

function icon.SetMoreTooltipContent(tooltip)
    tooltip:AddLine(addon.L["Right click"] .. " "  .. addon.L["Icon Right click"]:SetColorAddonBlue());
end

-- Krowi_Util's Load reads its two settings from addon.Options.db: it gets them for that call only, the live table LibDBIcon
-- keeps and writes into among them
function icon.LoadFromSettings()
    addon.Options.db = {profile = {Minimap = addon.Settings.GetObject("minimap.icon"), ShowMinimapIcon = addon.Settings.Get("minimap.showIcon")}};
    icon:Load();
    addon.Options.db = nil;
end

function icon.OnRightClick()
    addon.Options:Open();
end