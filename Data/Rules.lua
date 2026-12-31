-- [[ Namespaces ]] --
local _, addon = ...
addon.Data.Rules = {}
local rules = addon.Data.Rules
local autoSellRule = addon.Objects.AutoSellRule
local criteriaType = addon.Objects.CriteriaType.Enum
local savedData = addon.SavedVariables.SavedData

-- The one list of auto sell rules: the player's own, saved, and the presets, made here, of which only the switches are saved.
-- Every rule has a switch for the account and, where the player set one, a switch of the character that wins over it.
-- The only code that writes SellRules, PresetSwitches and CharacterList.

-- [[ Changes ]] --
local listeners = {}
function rules.OnChange(func)
    tinsert(listeners, func)
end

-- After any change to a rule, also one made in a rule's own table
function rules.Changed()
    for _, func in ipairs(listeners) do
        func()
    end
end

-- [[ The rules ]] --
function rules.GetOwn()
    return savedData.Get("SellRules")
end

local function AddSelected(choices, enum, isSelected)
    for _, value in next, enum do
        if isSelected(value) then
            choices[value] = true
        end
    end
end

local presets
-- Made on the first call, for the class that is logged in. IsForClass: what it sells depends on that class
function rules.GetPresets()
    if presets then
        return presets
    end
    presets = {}
    local function Add(id, name, description, isOn)
        local preset = {Id = id, Name = name, IsPreset = true, Description = description, Default = isOn}
        tinsert(presets, preset)
        return preset
    end

    local junk = Add("Junk", addon.L["Junk"], addon.L["Junk Preset Desc"], false)
    autoSellRule.AddCondition(junk, criteriaType.Quality).Qualities[Enum.ItemQuality.Poor] = true

    local relic = Add("ArtifactRelic", addon.L["Artifact Relic"], addon.L["Artifact Relic Preset Desc"], false)
    autoSellRule.AddItemType(relic, Enum.ItemClass.Gem).SubTypes = {[Enum.ItemGemSubclass.Artifactrelic] = true}

    -- Data taken from https://wowpedia.fandom.com/wiki/Proficiency
    local unusable = Add("UnusableEquipment", addon.L["Unusable Equipment"], addon.L["Unusable Equipment Preset Desc"], true)
    unusable.IsForClass = true
    local usable = addon.Data.AutoSell.ItemClassMatrix[(select(2, UnitClass("player")))]
    local armor = autoSellRule.AddItemType(unusable, Enum.ItemClass.Armor)
    armor.SubTypes = {}
    AddSelected(armor.SubTypes, Enum.ItemArmorSubclass, function(value)
        return not usable[Enum.ItemClass.Armor][value] and value ~= Enum.ItemArmorSubclass.Generic and value ~= Enum.ItemArmorSubclass.Cosmetic
    end)
    local weapon = autoSellRule.AddItemType(unusable, Enum.ItemClass.Weapon)
    weapon.SubTypes = {}
    AddSelected(weapon.SubTypes, Enum.ItemWeaponSubclass, function(value)
        return not usable[Enum.ItemClass.Weapon][value] and value ~= Enum.ItemWeaponSubclass.Fishingpole
    end)
    local slots = autoSellRule.AddCondition(unusable, criteriaType.InventoryType)
    AddSelected(slots.InventoryTypes, Enum.InventoryType, function(value)
        return value ~= Enum.InventoryType.IndexCloakType
    end)
    autoSellRule.AddCondition(unusable, criteriaType.Soulbound)
    local itemLevel = autoSellRule.AddCondition(unusable, criteriaType.ItemLevel)
    itemLevel.Operator = addon.Objects.EqualityOperator.Enum.GreaterThan
    itemLevel.Value = 1
    return presets
end

-- for rule in Each(): the player's own rules, then the presets
function rules.Each()
    local own, i = rules.GetOwn(), 0
    return function()
        i = i + 1
        return own[i] or rules.GetPresets()[i - #own]
    end
end

function rules.Get(id)
    for rule in rules.Each() do
        if rule.Id == id then
            return rule
        end
    end
end

-- [[ The switches ]] --
function rules.IsOnForAccount(rule)
    if rule.IsPreset then
        local isOn = savedData.Get("PresetSwitches")[rule.Id]
        if isOn == nil then
            return rule.Default
        end
        return isOn
    end
    return rule.IsEnabled
end

function rules.SetForAccount(rule, isOn)
    isOn = isOn and true or false
    if rule.IsPreset then
        local saved = isOn
        if isOn == rule.Default then
            saved = nil
        end
        savedData.Table("PresetSwitches")[rule.Id] = saved
    else
        rule.IsEnabled = isOn
    end
    rules.Changed()
end

-- The logged-in character's own switch: true, false, or nil when it follows the account
function rules.GetCharacterSwitch(rule)
    local character = savedData.Get("CharacterList")[UnitGUID("player")]
    if character then
        return character.RuleSwitches[rule.Id]
    end
end

-- A character's record is there only while it has a switch
function rules.SetCharacterSwitch(rule, isOn)
    local characters, guid = savedData.Table("CharacterList"), UnitGUID("player")
    local character = characters[guid] or {RuleSwitches = {}}
    character.Name, character.Realm = UnitFullName("player")
    character.Class = select(2, UnitClass("player"))
    character.Faction = UnitFactionGroup("player")
    character.RuleSwitches[rule.Id] = isOn
    characters[guid] = next(character.RuleSwitches) ~= nil and character or nil
    rules.Changed()
end

-- Whether the rule is on for the logged-in character
function rules.IsOnHere(rule)
    local isOn = rules.GetCharacterSwitch(rule)
    if isOn == nil then
        return rules.IsOnForAccount(rule)
    end
    return isOn
end

-- As the account's: the character follows it again; otherwise the character gets a switch of its own
function rules.SetHere(rule, isOn)
    isOn = isOn and true or false
    local switch = isOn
    if isOn == rules.IsOnForAccount(rule) then
        switch = nil
    end
    rules.SetCharacterSwitch(rule, switch)
end

-- [[ Adding and removing ]] --
local function IsTaken(key, value)
    for rule in rules.Each() do
        if rule[key] == value then
            return true
        end
    end
end

local function GetFreeName(name)
    local free, number = name, 1
    while IsTaken("Name", free) do
        number = number + 1
        free = name .. " " .. number
    end
    return free
end

-- On for the whole account, and empty, so it sells nothing yet
function rules.Add(name)
    local id
    repeat
        id = "Rule-" .. time() .. "-" .. random(1000000)
    until not IsTaken("Id", id)
    local rule = {Id = id, Name = GetFreeName(name or addon.L["New Rule"]), IsEnabled = true}
    tinsert(savedData.Table("SellRules"), rule)
    rules.Changed()
    return rule
end

local function Copy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, entry in next, value do
        copy[key] = Copy(entry)
    end
    return copy
end

-- A preset as a rule of the player's own, with the same switches. What one made for the class sells would be good gear for
-- another class, so that copy is on for this character only
function rules.CopyPreset(preset)
    local name = preset.Name
    if preset.IsForClass then
        name = name .. " (" .. UnitClass("player") .. ")"
    end
    local rule = rules.Add(name)
    rule.ItemTypes, rule.Conditions = Copy(preset.ItemTypes), Copy(preset.Conditions)
    if preset.IsForClass then
        rule.IsEnabled = false
        rules.SetHere(rule, rules.IsOnHere(preset))
    else
        rule.IsEnabled = rules.IsOnForAccount(preset)
        rules.SetCharacterSwitch(rule, rules.GetCharacterSwitch(preset))
    end
    return rule
end

function rules.Remove(rule)
    addon.Util.TableRemoveByValue(savedData.Table("SellRules"), rule)
    local characters = savedData.Table("CharacterList")
    for guid, character in next, characters do
        character.RuleSwitches[rule.Id] = nil
        if next(character.RuleSwitches) == nil then
            characters[guid] = nil -- Clearing an entry during next is allowed
        end
    end
    rules.Changed()
end