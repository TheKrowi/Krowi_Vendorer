-- [[ Namespaces ]] --
local addonName, addon = ...
local window = addon.Options.Window
local tooltipDetail = addon.Objects.TooltipDetail
local L = addon.L

-- The sections of the options window. Each has an Id, a Name, a Text (its card on the overview, and its help without a Help
-- of its own), the Icon of its card and its Elements: a list, or a function where they can change.

-- [[ Rows ]] --
local function Setting(fields)
    return {Kind = "Option", Option = window.NewOption(fields)}
end

local function Header(text)
    return {Kind = "Header", Text = text}
end

-- [[ Messages and tooltip ]] --
local messages = {
    Header(L["Chat"]),
    Setting{
        Type = "toggle", Key = "autoSell.printMessages",
        Label = L["Show Auto Sell Messages"], Description = L["Show Auto Sell Messages Desc"]
    },
    Header(L["Tooltip"]),
    Setting{
        Type = "select", Key = "autoSell.tooltipDetail",
        Label = L["Detail in Tooltips"], Description = L["Detail in Tooltips Desc"],
        Values = {
            {tooltipDetail.None, L["None"]},
            {tooltipDetail.Basic, L["Basic"]},
            {tooltipDetail.Rules, L["Rules"]},
            {tooltipDetail.Detailed, L["Detailed"]}
        }
    },
    Setting{
        Type = "toggle", Key = "autoSell.tooltipItemInfo",
        Label = L["Show Item Data in Tooltips"], Description = L["Show Item Data in Tooltips Desc"],
        Disabled = function() return addon.Settings.Get("autoSell.tooltipDetail") < tooltipDetail.Rules end
    }
}

-- [[ Auto repair ]] --
local repairEnabled = Setting{
    Type = "toggle", Key = "autoRepair.enabled",
    Label = L["Repair Automatically"], Description = L["Repair Automatically Desc"]
}

local repair = {
    Header(L["Auto Repair"]),
    repairEnabled,
    Setting{
        Type = "toggle", Key = "autoRepair.useGuildFunds", Parent = repairEnabled.Option,
        Label = L["Use Guild Funds First"], Description = L["Use Guild Funds First Desc"]
    },
    Setting{
        Type = "toggle", Key = "autoRepair.printMessages", Parent = repairEnabled.Option,
        Label = L["Show Repair Messages"], Description = L["Show Repair Messages Desc"]
    }
}

-- [[ Minimap icon ]] --
addon.Settings.OnChange("minimap.showIcon", function()
    if addon.Settings.Get("minimap.showIcon") then
        addon.Icon:Show(addonName .. "LDB")
    else
        addon.Icon:Hide(addonName .. "LDB")
    end
end)

local minimap = {
    Header(L["Minimap Icon"]),
    Setting{
        Type = "toggle", Key = "minimap.showIcon",
        Label = L["Show Minimap Icon"], Description = L["Show Minimap Icon Desc"]
    }
}

-- [[ About ]] --
local function Link(name, url)
    return {
        Kind = "Link", Text = name, Detail = url,
        OnClick = function() LibStub("Krowi_PopupDialog_2").ShowExternalLink(url) end
    }
end

local function About()
    local credits = addon.Util.Credits
    local elements = {
        Header(addon.Util.L["Info"]),
        {Kind = "Note", Text = addon.Util.L["Version"] .. ": " .. addon.Metadata.Version},
        {Kind = "Note", Text = addon.Util.L["Author"] .. ": " .. addon.Metadata.Author},
        Link(addon.Util.L["CurseForge"], addon.Metadata.CurseForge),
        Link(addon.Util.L["Wago"], addon.Metadata.Wago),
        Link(addon.Util.L["Discord"], addon.Util.Constants.DiscordInviteLink)
    }
    for _, part in ipairs({
        {addon.Util.L["Special thanks"], credits.GetSpecialThanksAsTable()},
        {addon.Util.L["Donations"], credits.GetDonationsAsTable()},
        {addon.Util.L["Localizations"], credits.GetLocalizationsAsTable()}
    }) do
        tinsert(elements, Header(part[1]))
        for _, line in ipairs(part[2]) do
            tinsert(elements, {Kind = "Note", Text = line})
        end
    end
    return elements
end

-- [[ The sections ]] --
local icons = "Interface\\Icons\\"
window.Sections = {
    {
        Id = "rules", Name = L["Rules"], Text = L["Section Rules"], Icon = icons .. "INV_Misc_Coin_01", Elements = window.RuleElements,
        Help = {
            {Text = L["Section Rules"]},
            {Term = L["Account"], Text = L["On for Account Desc"]},
            {Term = L["This Character"], Text = L["On for This Character Desc"]},
            {Text = L["Section Rules Help"]}
        }
    },
    {Id = "presets", Name = L["Preset Rules"], Text = L["Section Presets"], Icon = icons .. "INV_Misc_Book_09", Elements = window.PresetElements},
    {Id = "preview", Name = L["Sell Preview"], Text = L["Section Preview"], Icon = icons .. "INV_Misc_Bag_08", Elements = window.PreviewElements},
    {Id = "messages", Name = L["Messages and Tooltip"], Text = L["Section Messages"], Icon = icons .. "INV_Misc_Note_01", Elements = messages},
    {Id = "repair", Name = L["Auto Repair"], Text = L["Section Repair"], Icon = icons .. "Trade_BlackSmithing", Elements = repair},
    {Id = "minimap", Name = L["Minimap Icon"], Text = L["Section Minimap"], Icon = icons .. "INV_Misc_Map_01", Elements = minimap},
    {Id = "about", Name = L["About"], Text = L["Section About"], Icon = icons .. "INV_Misc_Note_02", Elements = About}
}

window.Groups = {
    {Name = L["Auto Sell"], Sections = {"rules", "presets", "preview", "messages"}},
    {Name = addon.Util.L["General"], Sections = {"repair", "minimap", "about"}}
}