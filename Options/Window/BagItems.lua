-- [[ Namespaces ]] --
local _, addon = ...
local window = addon.Options.Window
local autoSell = addon.Data.AutoSell
local savedData = addon.SavedVariables.SavedData
local L = addon.L

-- The items in the bags as the rule pages and Sell Preview list them, read once per change of the bags: the window asks
-- for its rows on every change and on every letter typed in its search.
local items
local isStale = true -- to be read again
local asked = {} -- item id -> true: asked to load since the bags last changed, so one the game never has is asked once

-- The game may call back at once, in the middle of the reading, and also for an item it cannot load
local function OnItemLoaded(_, success)
    if success then
        isStale = true
        window.RequestRefresh()
    end
end

local function Read()
    items, isStale = {}, false
    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local item = Item:CreateFromBagAndSlot(bag, slot)
            if not item:IsItemEmpty() then
                if item:IsItemDataCached() then
                    local info = addon.GetItemInfo(bag, slot, item)
                    info.Id, info.Name, info.Icon = item:GetItemID(), item:GetItemName(), item:GetItemIcon()
                    local color = item:GetItemQualityColor()
                    info.Color = color and {color.r, color.g, color.b}
                    info.IsSellable = select(11, C_Item.GetItemInfo(info.Id)) ~= 0
                    tinsert(items, info)
                elseif not asked[item:GetItemID()] then
                    asked[item:GetItemID()] = true
                    item:ContinueOnItemLoad(OnItemLoaded)
                end
            end
        end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:SetScript("OnEvent", function()
    isStale, asked = true, {}
    window.RequestRefresh()
end)

-- A table of the items func gives a row for: func(info) returns whether, the second column's text and a tag behind the
-- name. empty: the line shown when there are none
local function NewTable(columns, empty, func)
    if isStale then
        Read()
    end
    local rows = {}
    for _, info in ipairs(items) do
        local isIn, text, tag = func(info)
        if isIn then
            tinsert(rows, {
                -- What a line shows is in its key, or the page would keep the old one
                Key = strjoin("|", info.Bag, info.Slot, info.Link, text or "", tag or ""),
                Name = info.Name,
                Cells = {{Text = info.Name, Icon = info.Icon, Color = info.Color, Tag = tag}, text and {Text = text} or nil}
            })
        end
    end
    if #rows == 0 then
        return {Kind = "Note", Text = empty}
    end
    return {Kind = "Table", Columns = columns, Rows = rows}
end

local matchColumns = {{Title = L["Item"], Width = 590}}

-- What the rule matches, whether it is on or off
function window.MatchTable(rule)
    return NewTable(matchColumns, L["No Matches in Bags"], function(info)
        return autoSell.CheckRule(rule, info), nil, savedData.Get("IgnoredItems")[info.Id] and L["Ignored"] or nil
    end)
end

local function PreviewColumns(source)
    return {{Title = L["Item"], Width = 330}, {Title = source, Width = 260}}
end

-- What the auto sell list would hold now, and what says so; isSellable: with a vendor price, or without one
local function PreviewTable(isSellable, source, empty)
    return NewTable(PreviewColumns(source), empty, function(info)
        if info.IsSellable ~= isSellable or savedData.Get("IgnoredItems")[info.Id] then
            return false
        end
        if savedData.Get("JunkItems")[info.Id] then
            return true, L["Junk List"]
        end
        local rule = autoSell.CheckRules(info)
        return rule ~= nil, rule and rule.Name
    end)
end

-- What a vendor does not buy is in the auto sell list too, which offers to destroy it, so it is listed apart
function window.PreviewTables()
    local elements = {PreviewTable(true, L["Sold By"], L["Nothing to Sell"])}
    local unsellable = PreviewTable(false, L["Listed By"], "")
    if unsellable.Kind == "Table" then
        tinsert(elements, {Kind = "Header", Text = L["No Vendor Price"]})
        tinsert(elements, {Kind = "Note", Text = L["No Vendor Price Note"]})
        tinsert(elements, unsellable)
    end
    return elements
end