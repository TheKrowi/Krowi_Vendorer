-- [[ Namespaces ]] --
local _, addon = ...
local settings = addon.Settings

-- Every setting, account-wide, saved in KrowiV_Settings only where it differs from its default (Krowi_Util, SavedData/Store.lua)
settings.Declare("minimap.showIcon", { Type = "boolean", Default = false })
settings.Declare("minimap.icon", { Kind = "object", Default = { hide = true } }) -- LibDBIcon's own table: its place and whether it hides

settings.Declare("autoSell.printMessages", { Type = "boolean", Default = true })
settings.Declare("autoSell.tooltipDetail", { Type = "number", Default = addon.Objects.TooltipDetail.Basic })
settings.Declare("autoSell.tooltipItemInfo", { Type = "boolean", Default = false })

settings.Declare("autoRepair.enabled", { Type = "boolean", Default = true })
settings.Declare("autoRepair.useGuildFunds", { Type = "boolean", Default = true })
settings.Declare("autoRepair.printMessages", { Type = "boolean", Default = true })

settings.Declare("options.window", { Kind = "object", Default = {} }) -- Krowi_Options': the window's place and this tab's last section