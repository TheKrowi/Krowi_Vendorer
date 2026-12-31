-- [[ Namespaces ]] --
local _, addon = ...
local migrations = addon.Settings.Migrations

-- The one move from the format of 0.33 and before (docs/work/2026-12-31-rules-options): AceDB's profiles into the settings
-- store, and the rule lists of the account and of each character into one list with switches. Both steps name their keys and
-- defaults themselves and never read the addon's current ones: a released step is never changed.

-- [[ 1: the settings ]] --
-- From the profile of the character that logs in first; a value the player set after a failed try is left alone (Touched)
local function FindProfile(old, character)
    if type(old) ~= "table" or type(old.profiles) ~= "table" then
        return nil
    end
    local name = type(old.profileKeys) == "table" and old.profileKeys[character] or "Default"
    return type(old.profiles[name]) == "table" and old.profiles[name] or nil
end

local function MoveSettings(sv, context)
    local profile = FindProfile(sv.OldOptions, context.Character)
    local count = 0
    if profile then
        local failed = sv.Settings.MigrationFailed
        local touched = type(failed) == "table" and failed.Touched or {}
        local account = type(sv.Settings.Account) == "table" and sv.Settings.Account or {}
        local function Section(name)
            return type(profile[name]) == "table" and profile[name] or {}
        end
        local function Put(key, value, default)
            if type(value) == type(default) and value ~= default and not touched["account:" .. key] then
                account[key] = value
                count = count + 1
            end
        end
        Put("minimap.showIcon", profile.ShowMinimapIcon, false)
        Put("autoSell.printMessages", Section("AutoSell").PrintChatMessage, true)
        Put("autoSell.tooltipDetail", Section("AutoSell").TooltipDetails, 2)
        Put("autoSell.tooltipItemInfo", Section("Debug").TooltipShowItemInfo, false)
        Put("autoRepair.enabled", Section("AutoRepair").IsEnabled, true)
        Put("autoRepair.useGuildFunds", Section("AutoRepair").IsGuildEnabled, true)
        Put("autoRepair.printMessages", Section("AutoRepair").PrintChatMessage, true)
        local icon = {}
        for key, value in next, Section("Minimap") do
            if not (key == "hide" and value == true) then
                icon[key] = value
            end
        end
        if next(icon) ~= nil and not touched["account:minimap.icon"] then
            account["minimap.icon"] = icon
            count = count + 1
        end
        sv.Settings.Account = account
    end
    sv.OldOptions = nil -- Last, so an error above leaves it for the next try
    return count
end

-- [[ 2: the rules ]] --
local presets = { -- The old Guid -> the id, and the switch a preset has where none was saved
    ["Rule-PresetJunk"] = { Id = "Junk", Default = false },
    ["Rule-PresetArtifactRelic"] = { Id = "ArtifactRelic", Default = false },
    ["Rule-UnusableEquipment"] = { Id = "UnusableEquipment", Default = true },
}
local itemLevel, quality, inventoryType = 1, 3, 4 -- 2, soulbound, has nothing but its kind

local function Tables(list)
    local tables = {}
    for _, entry in ipairs(type(list) == "table" and list or {}) do
        if type(entry) == "table" then
            tables[#tables + 1] = entry
        end
    end
    return tables
end

-- The choices that were on. 0.33 took a rule with a count of 0 for unfinished, whatever its choices said, and it sold nothing
local function Selected(choices, count)
    local selected = {}
    if type(choices) == "table" and count ~= 0 then
        for index, isSelected in next, choices do
            if isSelected then
                selected[index] = true
            end
        end
    end
    return selected
end

local function ConvertItemType(old)
    return {
        Type = type(old.Type) == "number" and old.Type or nil,
        SubTypes = old.SubTypes and Selected(old.SubTypes, old.NumSelectedSubTypes) or nil,
    }
end

local function ConvertCondition(old)
    local kind = old.CriteriaType
    local condition = { CriteriaType = kind }
    if kind == itemLevel then
        condition.Operator = old.Operator
        condition.Value = type(old.Value) == "number" and old.Value or nil
    elseif kind == quality then
        condition.Qualities = Selected(old.Qualities, old.NumSelectedQualities or 0)
    elseif kind == inventoryType then
        condition.InventoryTypes = Selected(old.InventoryTypes, old.NumSelectedInventoryTypes or 0)
    end
    return condition
end

local function ConvertRule(old)
    local rule = { Id = tostring(old.Guid), Name = type(old.Name) == "string" and old.Name or tostring(old.Guid) }
    for _, oldItemType in ipairs(Tables(old.ItemTypes)) do
        rule.ItemTypes = rule.ItemTypes or {}
        rule.ItemTypes[#rule.ItemTypes + 1] = ConvertItemType(oldItemType)
    end
    for _, oldCondition in ipairs(Tables(old.Conditions)) do
        rule.Conditions = rule.Conditions or {}
        rule.Conditions[#rule.Conditions + 1] = ConvertCondition(oldCondition)
    end
    return rule
end

-- A value as text, the same for two equal tables
local function Text(value)
    if type(value) ~= "table" then
        return type(value) .. ":" .. tostring(value)
    end
    local parts = {}
    for key, entry in next, value do
        parts[#parts + 1] = "[" .. Text(key) .. "]=" .. Text(entry)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
end

local function MoveRules(sv)
    local old = sv.SavedData
    if type(old) ~= "table" or (type(old.Version) == "number" and old.Version or 1) >= 2 then
        return 0
    end
    local new = {
        Version = 2, SellRules = {}, PresetSwitches = {}, CharacterList = {},
        IgnoredItems = type(old.IgnoredItems) == "table" and old.IgnoredItems or {},
        JunkItems = type(old.JunkItems) == "table" and old.JunkItems or {},
    }
    local byContent, ids, names = {}, {}, {}

    -- The new rule for an old one, made unless an equal one is there. owner: the character it came from, nil for the account
    local function Convert(oldRule, owner)
        local rule = ConvertRule(oldRule)
        local content = Text({ rule.Name, rule.ItemTypes or 0, rule.Conditions or 0 })
        if byContent[content] then
            return byContent[content]
        end
        byContent[content] = rule
        local id, number = rule.Id, 1
        while ids[rule.Id] do
            number = number + 1
            rule.Id = id .. "-" .. number
        end
        ids[rule.Id] = true
        if owner and names[rule.Name] then
            local name = rule.Name .. " (" .. tostring(owner.Name) .. ")"
            rule.Name, number = name, 1
            while names[rule.Name] do
                number = number + 1
                rule.Name = name .. " " .. number
            end
        end
        names[rule.Name] = true
        rule.IsEnabled = false
        new.SellRules[#new.SellRules + 1] = rule
        return rule
    end

    local presetOn = {}
    for _, preset in next, presets do
        presetOn[preset.Id] = preset.Default
    end
    for _, oldRule in ipairs(Tables(old.Rules)) do
        local preset = presets[oldRule.Guid]
        if preset then
            presetOn[preset.Id] = not oldRule.IsDisabled
        else
            local rule = Convert(oldRule)
            rule.IsEnabled = rule.IsEnabled or not oldRule.IsDisabled
        end
    end
    for _, preset in next, presets do
        if presetOn[preset.Id] ~= preset.Default then
            new.PresetSwitches[preset.Id] = presetOn[preset.Id]
        end
    end

    -- An item sold when a rule of the account or of the character said so, so "off" on a character never held an account
    -- rule back: only what is on for a character and off for the account needs a switch
    local guids = {}
    for guid, character in next, type(old.Characters) == "table" and old.Characters or {} do
        if type(character) == "table" then
            guids[#guids + 1] = guid
        end
    end
    table.sort(guids)
    for _, guid in ipairs(guids) do
        local character = old.Characters[guid]
        local switches = {}
        for _, oldRule in ipairs(Tables(character.Rules)) do
            local preset = presets[oldRule.Guid]
            local id, isOn
            if preset then
                id, isOn = preset.Id, presetOn[preset.Id]
            else
                local rule = Convert(oldRule, character)
                id, isOn = rule.Id, rule.IsEnabled
            end
            if not oldRule.IsDisabled and not isOn then
                switches[id] = true
            end
        end
        if next(switches) ~= nil then
            new.CharacterList[guid] = {
                Name = character.Name, Realm = character.Realm, Class = character.Class, Faction = character.Faction,
                RuleSwitches = switches,
            }
        end
    end
    sv.SavedData = new -- Last, so an error above leaves the old one whole
    return #new.SellRules
end

migrations.Steps = {
    { Name = "settings moved out of the profiles", Run = MoveSettings },
    { Name = "rules moved into one list", Run = MoveRules },
}

-- [[ Loading ]] --
-- Nothing sells by itself while this is set: a conversion that failed ("error"), or a file from a newer version ("newer").
-- The defaults would not be safe instead, since Unusable Equipment is on in them
migrations.OnHold = nil

function migrations.GetHoldText()
    return addon.L[migrations.OnHold == "newer" and "Saved Data Newer" or "Saved Data Not Converted"]
end

local function Report()
    print(addon.Metadata.Title .. ": " .. migrations.GetHoldText())
    if migrations.Failed then
        CallErrorHandler("Krowi's Vendorer: converting the saved data failed: " .. tostring(migrations.Failed.Error))
    end
end

-- At ADDON_LOADED, before anything reads a setting or a rule
function migrations.Load()
    local sv = { Settings = KrowiV_Settings, OldOptions = KrowiV_Options, SavedData = KrowiV_SavedData }
    local result = migrations.Run(sv, { AddonVersion = addon.Metadata.Version, Character = UnitName("player") .. " - " .. GetRealmName() })
    KrowiV_Settings, KrowiV_Options, KrowiV_SavedData = sv.Settings, sv.OldOptions, sv.SavedData
    addon.Settings.Load(KrowiV_Settings)
    local savedData = addon.SavedVariables.SavedData
    savedData.Load(KrowiV_SavedData)

    if result == "newer" or (savedData.Detached and not savedData.Unconverted) then
        migrations.OnHold = "newer"
    elseif result == "error" or savedData.Detached then
        migrations.OnHold = "error"
    end
    if not migrations.OnHold then
        return
    end
    if IsLoggedIn() then
        Report()
        return
    end
    local frame = CreateFrame("Frame") -- Before the login the chat shows nothing
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent", Report)
end