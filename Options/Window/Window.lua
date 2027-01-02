-- [[ Namespaces ]] --
local _, addon = ...
local options = addon.Options
local window = options.Window

-- The addon's tab in the options window every Krowi addon shares (Krowi_Options)

local sections = {}
for _, section in ipairs(window.Sections) do
    sections[section.Id] = section
end

local function GetElements(section, forDefaults)
    local elements = forDefaults and section.DefaultsElements or section.Elements
    if type(elements) == "function" then
        return elements()
    end
    return elements
end

-- [[ Overview ]] --
local function OverviewElements()
    local elements = {}
    for _, group in ipairs(window.Groups) do
        local cards = {}
        for _, id in ipairs(group.Sections) do
            local section = sections[id]
            tinsert(cards, {Name = section.Name, Text = section.Text, Icon = section.Icon, OnClick = function() window.Tab:Open(id) end})
        end
        tinsert(elements, {Kind = "Header", Text = group.Name})
        tinsert(elements, {Kind = "Cards", Cards = cards})
    end
    return elements
end

-- [[ Defaults ]] --
-- Also the check boxes in a table: the presets' switches. A rule of the player's own has no default, so it is never changed
local function EachChanged(id, func)
    local function Check(option)
        if option and not option:IsHidden() and option:IsChanged() then
            func(option)
        end
    end
    for _, element in ipairs(GetElements(sections[id], true)) do
        Check(element.Option)
        for _, row in ipairs(element.Rows or {}) do
            for i = 1, #element.Columns do
                local cell = row.Cells[i]
                Check(type(cell) == "table" and cell.Option or nil)
            end
        end
    end
end

local function ChangedCount(id)
    local count = 0
    EachChanged(id, function() count = count + 1 end)
    return count
end

local function ResetSection(id)
    EachChanged(id, function(option) -- One that errors is reported, and the others still reset
        xpcall(function() option:Reset() end, CallErrorHandler)
    end)
    return false -- No setting needs a reload
end

-- [[ The tab ]] --
-- Escape closes the window. Krowi_AchievementFilter closes it itself since 105.0, and its enlarged pictures first, so the
-- window is not listed a second time next to that.
local function ClosedByAchievementFilter()
    if not KrowiAF_SpecialFrame then
        return false
    end
    local version = C_AddOns.GetAddOnMetadata("Krowi_AchievementFilter", "Version") or ""
    return (tonumber(version:match("^%d+")) or 0) >= 105
end

local function OnCreated(frame)
    local name = frame:GetName()
    if not ClosedByAchievementFilter() and not tContains(UISpecialFrames, name) then
        tinsert(UISpecialFrames, name)
    end
end

-- What the window saves for this tab; nothing before the settings load
local function GetSaved()
    if addon.Settings.IsLoaded() then
        return addon.Settings.GetObject("options.window")
    end
end

local optionsLib = KROWI_LIBMAN:GetLibrary("Krowi_Options_2")
window.Tab = optionsLib.CreateWindow({
    TabName = "Vendorer",
    Saved = GetSaved,
    Groups = window.Groups,
    SectionName = function(id)
        return sections[id] and sections[id].Name or optionsLib.GetStrings().Overview
    end,
    Landing = function()
        local last = GetSaved().LastSection
        return sections[last] and last or "overview"
    end,
    GetElements = function(id)
        return sections[id] and GetElements(sections[id]) or OverviewElements()
    end,
    GetHelp = function(id)
        local section = sections[id]
        return section and {Title = section.Name, Blocks = section.Help or {{Text = section.Text}}} or nil
    end,
    ResetSection = ResetSection,
    ChangedCount = ChangedCount,
    OnSectionShown = window.OnSectionShown,
    OnCreated = OnCreated
})

-- Called with and without self; a section's id opens that section
function options.Open(_, id)
    window.Tab:Open((sections[id] or id == "overview") and id or nil)
    window.Tab:GetFrame():Raise() -- Already open, it may lie behind the game's Settings
end

-- [[ Following changes made outside a row ]] --
-- The bags, the lists beside the vendor, a rule. On the next frame, once for many changes. The page's rows are read again:
-- the tab's own Refresh keeps the rows it has, and only OnOptionChanged, the window's own, looks for others.
local refreshPending
function window.RequestRefresh()
    if refreshPending or not window.Tab:IsShown() then
        return
    end
    refreshPending = true
    C_Timer.After(0, function()
        refreshPending = nil
        if not window.Tab:IsShown() then
            return
        end
        local frame = window.Tab:GetFrame()
        if frame.OnOptionChanged then
            frame:OnOptionChanged()
        else
            window.Tab:Refresh()
        end
    end)
end

local listPending
addon.Data.Rules.OnChange(function()
    window.RequestRefresh()
    if not listPending then
        listPending = true
        C_Timer.After(0, function()
            listPending = nil
            if KrowiV_AutoSellListFrame:IsVisible() then -- It reads the bags itself when it is shown
                KrowiV_AutoSellListFrame:Update()
            end
        end)
    end
end)
addon.SavedVariables.SavedData.OnItemListChanged = window.RequestRefresh