-- [[ Namespaces ]] --
local _, addon = ...;
local options = addon.Options;

options.Defaults = {
    profile = {
        ShowMinimapIcon = false,
        Minimap = {
            hide = true -- not ShowMinimapIcon
        },
        AutoSell = {
            PrintChatMessage = true,
            TooltipDetails = 2 -- Basic
        },
        AutoRepair = {
            IsEnabled = true,
            IsGuildEnabled = true,
            PrintChatMessage = true
        },
        Debug = {
            TooltipShowItemInfo = false
        }
    }
};