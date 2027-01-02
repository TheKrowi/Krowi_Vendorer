-- [[ Namespaces ]] --
local _, addon = ...

-- KrowiV_SavedData: the player's rules, the switches and the item lists. Format 2 since the rules became one list
-- (docs/work/2026-12-31-rules-options); format 1, up to 0.33, had no Version, and its Rules and Characters go in migration 2.
local savedData = addon.SavedVariables.New({
    Name = "KrowiV_SavedData",
    Label = "saved data",
    FormatVersion = 2,
    Unversioned = 1,
    Converts = "all", -- until migration 2 ran nothing reads or writes the old shape
    Create = true,
    Global = function() return KrowiV_SavedData end,
    Assign = function(t) KrowiV_SavedData = t end,
    Defaults = function(sv)
        for _, key in ipairs({ "SellRules", "PresetSwitches", "CharacterList", "IgnoredItems", "JunkItems" }) do
            sv[key] = sv[key] or {}
        end
    end,
    Keys = {
        -- the player's rules, in the order they were made: { Id, Name, IsEnabled, ItemTypes, Conditions } (Objects/AutoSellRule.lua)
        SellRules = "Data/Rules.lua",
        PresetSwitches = "Data/Rules.lua", -- preset id -> the account's switch, only where it differs from the preset's default
        -- GUID -> { Name, Realm, Class, Faction, RuleSwitches = { [rule or preset id] = on } }, only characters with a switch
        CharacterList = "Data/Rules.lua",
        IgnoredItems = "Settings/SavedData.lua", -- item id -> true
        JunkItems = "Settings/SavedData.lua", -- item id -> true
    },
    Runner = { Rules = true, Characters = true },
})
addon.SavedVariables.SavedData = savedData

-- The options window's: runs after a change of the two lists
savedData.OnItemListChanged = nil
local function ItemListChanged()
    if savedData.OnItemListChanged then
        savedData.OnItemListChanged()
    end
end

-- An item is on one of the two lists at most
savedData.Write("SetIgnored", function() return { { "IgnoredItems" }, { "JunkItems" } } end, function(itemId, isIgnored)
    savedData.Table("IgnoredItems")[itemId] = isIgnored or nil
    if isIgnored then
        savedData.Table("JunkItems")[itemId] = nil
    end
    ItemListChanged()
end)

savedData.Write("SetJunk", function() return { { "IgnoredItems" }, { "JunkItems" } } end, function(itemId, isJunk)
    savedData.Table("JunkItems")[itemId] = isJunk or nil
    if isJunk then
        savedData.Table("IgnoredItems")[itemId] = nil
    end
    ItemListChanged()
end)