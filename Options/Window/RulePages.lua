-- [[ Namespaces ]] --
local _, addon = ...
local window = addon.Options.Window
local NewOption = window.NewOption
local rules = addon.Data.Rules
local autoSellRule = addon.Objects.AutoSellRule
local criteriaType = addon.Objects.CriteriaType
local equalityOperator = addon.Objects.EqualityOperator.Enum
local inventoryType = addon.Objects.InventoryType
local itemQuality = addon.Objects.ItemQuality
local itemType = addon.Objects.ItemType
local migrations = addon.Settings.Migrations
local L = addon.L

-- The sections Rules and Preset Rules: a list of rules, and the page of the one that is opened in it.
-- The window reads a section's rows again on every change, so the options are made once per rule and part and kept.

local made = setmetatable({}, {__mode = "k"}) -- a rule, item type or condition -> name -> what was made for it
local function Once(owner, name, make)
    local kept = made[owner]
    if not kept then
        kept = {}
        made[owner] = kept
    end
    if not kept[name] then
        kept[name] = make()
    end
    return kept[name]
end

local numParts = 0
local function PartId(part) -- Item types and conditions have no id of their own
    return Once(part, "Id", function()
        numParts = numParts + 1
        return "Part" .. numParts
    end)
end

local function Header(text)
    return {Kind = "Header", Text = text}
end

local function Note(text)
    return {Kind = "Note", Text = text}
end

local function White(text)
    return "|cffffffff" .. text .. "|r"
end

local function Problem(text)
    return Note(text:SetColorLightRed())
end

-- {{value, text}, ...} from {[value] = text}, by text or, with byValue, by value
local function Choices(list, byValue)
    local choices = {}
    for value, text in next, list do
        tinsert(choices, {value, text})
    end
    table.sort(choices, function(a, b)
        if byValue or a[2] == b[2] then
            return a[1] < b[1]
        end
        return a[2] < b[2]
    end)
    return choices
end

-- [[ Which rule is open ]] --
local opened = {} -- section id -> rule
local opening

function window.OpenRule(section, rule)
    opened[section] = rule
    opening = true
    window.Tab:Open(section)
    opening = nil
end

-- A section shown any other way starts at its list. Its rows were read before this runs, so they are read again
function window.OnSectionShown()
    if not opening and next(opened) ~= nil then
        opened = {}
        window.RequestRefresh()
    end
end

local function BackLink(section)
    return {
        Kind = "Link", Text = L["Back to List"], Detail = "",
        OnClick = function() window.OpenRule(section, nil) end
    }
end

-- [[ The two switches ]] --
local function AccountSwitch(rule)
    return Once(rule, "Account", function()
        return NewOption{
            Type = "toggle", Id = rule.Id .. ".Account",
            Label = L["On for Account"], Description = L["On for Account Desc"],
            Get = function() return rules.IsOnForAccount(rule) end,
            Set = function(_, value) rules.SetForAccount(rule, value) end,
            GetDefault = function() return rule.IsPreset or false, rule.Default end
        }
    end)
end

-- As a check box, in the lists: back at the account's, the character follows the account again
local function CharacterCheck(rule)
    return Once(rule, "CharacterCheck", function()
        return NewOption{
            Type = "toggle", Id = rule.Id .. ".CharacterCheck",
            Label = L["On for This Character"], Description = L["On for This Character Desc"],
            Get = function() return rules.IsOnHere(rule) end,
            Set = function(_, value) rules.SetHere(rule, value) end,
            GetDefault = function() return false end,
            IsChanged = function() return rule.IsPreset and rules.GetCharacterSwitch(rule) ~= nil or false end,
            Reset = function() rules.SetCharacterSwitch(rule, nil) end
        }
    end)
end

-- By name, on the rule's page
local function CharacterChoice(rule)
    return Once(rule, "CharacterChoice", function()
        return NewOption{
            Type = "select", Id = rule.Id .. ".CharacterChoice",
            Label = L["On for This Character"], Description = L["Character Choice Desc"],
            Values = {{"Account", L["Same as Account"]}, {"On", L["On"]}, {"Off", L["Off"]}},
            Get = function()
                local isOn = rules.GetCharacterSwitch(rule)
                if isOn == nil then
                    return "Account"
                end
                return isOn and "On" or "Off"
            end,
            Set = function(_, value)
                local isOn = value == "On"
                if value == "Account" then
                    isOn = nil
                end
                rules.SetCharacterSwitch(rule, isOn)
            end,
            GetDefault = function() return rule.IsPreset or false, "Account" end
        }
    end)
end

-- [[ The lists ]] --
local function GetProblem(rule)
    if autoSellRule.IsEmpty(rule) then
        return L["Empty"], L["Empty Rule"]
    end
    if autoSellRule.IsInvalid(rule) then
        return L["Unfinished"], L["Invalid Rule"]
    end
end

local function OpenButton(section, rule)
    return Once(rule, "Open", function()
        return NewOption{
            Type = "execute", Id = rule.Id .. ".Open",
            Label = L["Open Rule"], Description = rule.IsPreset and L["Open Preset Desc"] or L["Open Rule Desc"],
            Set = function() window.OpenRule(section, rule) end
        }
    end)
end

local function DeleteButton(rule)
    return Once(rule, "Delete", function()
        return NewOption{
            Type = "execute", Id = rule.Id .. ".Delete",
            Label = L["Delete Rule"], Description = L["Delete Rule Desc"], ButtonText = L["Delete"],
            Confirm = function() return L["Delete Rule Question"]:K_ReplaceVars{rule = rule.Name} end,
            Set = function()
                opened.rules = nil
                rules.Remove(rule)
            end
        }
    end)
end

local function HelpText(label, description)
    return {
        GetLabel = function() return label end,
        GetDescription = function() return description end
    }
end

local columns = {
    {Title = L["Name"], Width = 306, Help = HelpText(L["Name"], L["Rule Name Column Desc"])},
    {Title = L["Account"], Width = 90, Align = "CENTER", Help = HelpText(L["On for Account"], L["On for Account Desc"])},
    {Title = L["This Character"]:gsub(" ", "\n", 1), Width = 100, Align = "CENTER", Help = HelpText(L["On for This Character"], L["On for This Character Desc"])},
    {Title = "", Width = 50, Align = "CENTER"},
    {Title = "", Width = 50, Align = "CENTER"}
}
local presetColumns = {columns[1], columns[2], columns[3], columns[4]}

local function RuleRow(section, rule)
    local problem = GetProblem(rule)
    return {
        Key = strjoin("|", rule.Id, rule.Name, problem or ""), -- What a line shows is in its key, or the page would keep the old one
        Name = rule.Name,
        Cells = {
            {Text = rule.Name, Color = problem and {1, 0.5, 0.5} or nil, Sub = problem},
            {Option = AccountSwitch(rule)},
            {Option = CharacterCheck(rule)},
            {Option = OpenButton(section, rule), Atlas = "common-icon-forwardarrow", IconSize = 18},
            not rule.IsPreset and {Option = DeleteButton(rule), Atlas = "communities-icon-redx", IconSize = 16} or nil
        }
    }
end

local addRule = NewOption{
    Type = "execute", Id = "Rules.Add",
    Label = L["Add New Rule"], Description = L["Add New Rule Desc"], ButtonText = L["Add"],
    Set = function() window.OpenRule("rules", rules.Add()) end
}

local function RuleList()
    local elements = {Header(L["My Rules"]), {Kind = "Option", Option = addRule}}
    local rows = {}
    for _, rule in ipairs(rules.GetOwn()) do
        tinsert(rows, RuleRow("rules", rule))
    end
    if #rows == 0 then
        tinsert(elements, Note(L["No Rules"]))
        return elements
    end
    table.sort(rows, function(a, b)
        if a.Name == b.Name then
            return a.Key < b.Key
        end
        return a.Name < b.Name
    end)
    tinsert(elements, {Kind = "Table", Columns = columns, Rows = rows})
    return elements
end

local function PresetList()
    local rows = {}
    for _, preset in ipairs(rules.GetPresets()) do
        tinsert(rows, RuleRow("presets", preset))
    end
    return {{Kind = "Table", Columns = presetColumns, Rows = rows}}
end

-- [[ Choices with many answers ]] --
-- Check boxes in three columns under a line with All and None. list: {[value] = text}, several values with one text get
-- one check box; selected: the table with the chosen values
local function AddChoices(elements, part, name, title, list, selected)
    local element = Once(part, name, function()
        local entries, byText = {}, {}
        for _, choice in ipairs(Choices(list, name == "Qualities")) do
            local entry = byText[choice[2]]
            if not entry then
                entry = {Text = choice[2], Values = {}}
                byText[choice[2]] = entry
                tinsert(entries, entry)
            end
            tinsert(entry.Values, choice[1])
        end
        local members, rows, cells = {}, {}, nil
        for i, entry in ipairs(entries) do
            local option = NewOption{
                Type = "toggle", Id = PartId(part) .. "." .. name .. "." .. entry.Values[1],
                Label = entry.Text,
                Get = function()
                    local chosen = part[name] or {}
                    for _, value in ipairs(entry.Values) do
                        if chosen[value] then
                            return true
                        end
                    end
                    return false
                end,
                Set = function(_, isOn)
                    part[name] = part[name] or {}
                    for _, value in ipairs(entry.Values) do
                        part[name][value] = isOn or nil
                    end
                    rules.Changed()
                end
            }
            tinsert(members, option)
            if i % 3 == 1 then
                cells = {}
                tinsert(rows, {Key = option.Id, Cells = cells})
            end
            tinsert(cells, {Option = option})
            tinsert(cells, {Text = entry.Text})
            rows[#rows].Name = (rows[#rows].Name and rows[#rows].Name .. ", " or "") .. entry.Text
        end
        local boxes = {}
        for _ = 1, 3 do
            tinsert(boxes, {Title = "", Width = 30})
            tinsert(boxes, {Title = "", Width = 170})
        end
        return {Sub = {Kind = "Sub", Text = title, Members = members}, Table = {Kind = "Table", Columns = boxes, Rows = rows}}
    end)
    tinsert(elements, element.Sub)
    tinsert(elements, element.Table)
end

-- [[ The parts of a rule of the player's own ]] --
-- Each in a block of its own, with a red cross that takes it out of the rule
local function RemoveButton(rule, list, part, label, description)
    return Once(part, "Remove", function()
        return NewOption{
            Type = "execute", Id = PartId(part) .. ".Remove",
            Label = label, Description = description,
            Set = function()
                autoSellRule.RemovePart(rule, list, part)
                rules.Changed()
            end
        }
    end)
end

-- Another type or kind drops what was chosen for the last one. One click on an arrow beside the dropdown does that, so
-- what is dropped is kept until the next reload and comes back with its type or kind
local function SwitchTo(part, kind, field, fields, set)
    local dropped = Once(part, "Dropped", function() return {} end)
    if part[field] then
        local kept = {}
        for _, name in ipairs(fields) do
            kept[name] = part[name]
        end
        dropped[part[field]] = kept
    end
    set(part, kind)
    for name, value in next, dropped[kind] or {} do
        part[name] = value
    end
    rules.Changed()
end

local function ItemTypeBlock(rule, part)
    local elements = {}
    local kind = Once(part, "Kind", function()
        return NewOption{
            Type = "select", Id = PartId(part) .. ".Type",
            Label = L["Item Type"], Description = L["Item Type Desc"], Placeholder = L["Choose an Item Type"],
            Values = function() return Choices(itemType.List) end,
            Get = function() return part.Type end,
            Set = function(_, value)
                if value ~= part.Type then
                    SwitchTo(part, value, "Type", {"SubTypes"}, autoSellRule.SetItemType)
                end
            end
        }
    end)
    tinsert(elements, {Kind = "Option", Option = kind})
    local subTypes = part.Type and itemType.SubTypeList[part.Type]
    if subTypes then
        tinsert(elements, {Kind = "Option", Option = Once(part, "Some", function()
            return NewOption{
                Type = "toggle", Id = PartId(part) .. ".Some",
                Label = L["Only Some Sub Types"], Description = L["Only Some Sub Types Desc"],
                Get = function() return part.SubTypes ~= nil end,
                Set = function(_, value)
                    part.SubTypes = value and {} or nil
                    rules.Changed()
                end
            }
        end)})
        if part.SubTypes then
            if made[part].ForType ~= part.Type then -- Another type has other sub types
                made[part].ForType, made[part].SubTypes = part.Type, nil
            end
            AddChoices(elements, part, "SubTypes", L["Sub Types"], subTypes)
        end
    end
    local problem = autoSellRule.GetItemTypeProblem(part)
    if problem then
        tinsert(elements, Problem(problem))
    end
    return {Kind = "Block", Elements = elements, Remove = RemoveButton(rule, "ItemTypes", part, L["Remove Item Type"], L["Remove Item Type Desc"])}
end

local comparisons = {
    {equalityOperator.LessThan, L["Below"]},
    {equalityOperator.LessThanOrEqualTo, L["At Most"]},
    {equalityOperator.EqualTo, L["Exactly"]},
    {equalityOperator.GreaterThanOrEqualTo, L["At Least"]},
    {equalityOperator.GreaterThan, L["Above"]}
}

local function ConditionBlock(rule, part)
    local elements = {}
    local kind = Once(part, "Kind", function()
        return NewOption{
            Type = "select", Id = PartId(part) .. ".Kind",
            Label = L["Condition"], Description = L["Condition Desc"], Placeholder = L["Choose a Condition"],
            Values = function() return Choices(criteriaType.GetCriteriaTypeList(), true) end,
            Get = function() return part.CriteriaType end,
            Set = function(_, value)
                if value ~= part.CriteriaType then
                    SwitchTo(part, value, "CriteriaType", {"Operator", "Value", "Qualities", "InventoryTypes"}, autoSellRule.SetCriteriaType)
                end
            end
        }
    end)
    tinsert(elements, {Kind = "Option", Option = kind})
    if part.CriteriaType == criteriaType.Enum.ItemLevel then
        tinsert(elements, {Kind = "Option", Option = Once(part, "Comparison", function()
            return NewOption{
                Type = "select", Id = PartId(part) .. ".Comparison",
                Label = L["Comparison"], Description = L["Comparison Desc"], Placeholder = L["Choose a Comparison"],
                Values = comparisons,
                Get = function() return part.Operator end,
                Set = function(_, value)
                    part.Operator = value
                    rules.Changed()
                end
            }
        end)})
        tinsert(elements, {Kind = "Option", Option = Once(part, "Value", function()
            return NewOption{
                Type = "input", Id = PartId(part) .. ".Value",
                Label = L["Item Level"], Description = L["Item Level Desc"],
                Get = function() return part.Value end,
                Set = function(_, value)
                    value = tonumber(value)
                    if value and value >= 0 and value < math.huge then -- Anything else leaves it as it is
                        part.Value = value
                        rules.Changed()
                    end
                end
            }
        end)})
    elseif part.CriteriaType == criteriaType.Enum.Quality then
        AddChoices(elements, part, "Qualities", L["Qualities"], itemQuality.List)
    elseif part.CriteriaType == criteriaType.Enum.InventoryType then
        AddChoices(elements, part, "InventoryTypes", L["Item Slots"], inventoryType.GetChoices(part.InventoryTypes))
    end
    local problem = autoSellRule.GetConditionProblem(part)
    if problem then
        tinsert(elements, Problem(problem))
    end
    return {Kind = "Block", Elements = elements, Remove = RemoveButton(rule, "Conditions", part, L["Remove Condition"], L["Remove Condition Desc"])}
end

-- [[ A rule in words ]] --
-- "Cloth, Leather", or "any except Back" when that is much shorter. lastWord: the text that joins the last two
local function ListText(names, lastWord)
    if #names < 2 or not lastWord then
        return table.concat(names, ", ")
    end
    return lastWord:K_ReplaceVars{list = table.concat(names, ", ", 1, #names - 1), last = names[#names]}
end

local function ChosenText(chosen, list, lastWord)
    local choices, isChosen = Choices(list, list == itemQuality.List), {}
    for _, choice in ipairs(choices) do -- Two slots share a name: either one is enough, as in the check boxes
        isChosen[choice[2]] = isChosen[choice[2]] or chosen[choice[1]] or false
    end
    local names, others, seen = {}, {}, {}
    for _, choice in ipairs(choices) do
        if not seen[choice[2]] then
            seen[choice[2]] = true
            tinsert(isChosen[choice[2]] and names or others, choice[2])
        end
    end
    if #others > 0 and #others <= 3 and #names > 6 then
        return L["Any Except"]:K_ReplaceVars{list = ListText(others, lastWord)}
    end
    return ListText(names, lastWord)
end

local levelTexts = {
    [equalityOperator.LessThan] = L["Is Below Level"],
    [equalityOperator.LessThanOrEqualTo] = L["Is At Most Level"],
    [equalityOperator.EqualTo] = L["Is Level"],
    [equalityOperator.GreaterThanOrEqualTo] = L["Is At Least Level"],
    [equalityOperator.GreaterThan] = L["Is Above Level"]
}

-- "Sells any Armor (Plate or Shields) or Weapon that is soulbound and is item level 300 or lower." Of a finished rule only
local function Summary(rule)
    local types, conditions = {}, {}
    for _, part in ipairs(rule.ItemTypes or {}) do
        local text = itemType.List[part.Type] or UNKNOWN
        if part.SubTypes then
            text = text .. " (" .. ChosenText(part.SubTypes, itemType.SubTypeList[part.Type] or {}, L["Or List"]) .. ")"
        end
        tinsert(types, text)
    end
    for _, part in ipairs(rule.Conditions or {}) do
        if part.CriteriaType == criteriaType.Enum.ItemLevel then
            tinsert(conditions, levelTexts[part.Operator]:K_ReplaceVars{level = part.Value})
        elseif part.CriteriaType == criteriaType.Enum.Soulbound then
            tinsert(conditions, L["Is Soulbound"])
        elseif part.CriteriaType == criteriaType.Enum.Quality then
            tinsert(conditions, L["Is of Quality"]:K_ReplaceVars{list = ChosenText(part.Qualities, itemQuality.List, L["Or List"])})
        elseif part.CriteriaType == criteriaType.Enum.InventoryType then
            tinsert(conditions, L["Has Slot"]:K_ReplaceVars{list = ChosenText(part.InventoryTypes, inventoryType.GetChoices(part.InventoryTypes), L["Or List"])})
        end
    end
    local items = #types > 0 and ListText(types, L["Or List"]) or L["Summary Item"]
    if #conditions == 0 then
        return L["Summary"]:K_ReplaceVars{items = items}
    end
    return L["Summary With Conditions"]:K_ReplaceVars{items = items, conditions = ListText(conditions, L["And List"])}
end
-- [[ The page of a rule of the player's own ]] --
local function AddSwitches(elements, rule)
    tinsert(elements, {Kind = "Option", Option = AccountSwitch(rule)})
    tinsert(elements, {Kind = "Option", Option = CharacterChoice(rule)})
end

local function AddMatches(elements, rule)
    tinsert(elements, Header(L["Matches in Bags"]))
    tinsert(elements, window.MatchTable(rule))
end

local function AddButton(rule, name, label, description, func)
    return {Kind = "Option", Option = Once(rule, name, function()
        return NewOption{
            Type = "execute", Id = rule.Id .. "." .. name,
            Label = label, Description = description, ButtonText = L["Add"],
            Set = function()
                func(rule)
                rules.Changed()
            end
        }
    end)}
end

local function RulePage(rule)
    local elements = {BackLink("rules"), Header(rule.Name)}
    local _, problem = GetProblem(rule)
    tinsert(elements, problem and Problem(problem) or Note(White(Summary(rule))))
    tinsert(elements, {Kind = "Option", Option = Once(rule, "Name", function()
        return NewOption{
            Type = "input", Id = rule.Id .. ".Name",
            Label = L["Name"], Description = L["Rule Name Desc"],
            Get = function() return rule.Name end,
            Set = function(_, value)
                value = strtrim(value)
                if value ~= "" then
                    rule.Name = value
                    rules.Changed()
                end
            end
        }
    end)})
    AddSwitches(elements, rule)

    tinsert(elements, Header(L["Item Types"]))
    tinsert(elements, Note(rule.ItemTypes and L["Item Types Note"] or L["No Item Types Note"]))
    for _, part in ipairs(rule.ItemTypes or {}) do
        tinsert(elements, ItemTypeBlock(rule, part))
    end
    tinsert(elements, AddButton(rule, "AddItemType", L["Add Item Type"], L["Add Item Type Desc"], autoSellRule.AddItemType))

    tinsert(elements, Header(L["Conditions"]))
    tinsert(elements, Note(rule.Conditions and L["Conditions Note"] or L["No Conditions Note"]))
    for _, part in ipairs(rule.Conditions or {}) do
        tinsert(elements, ConditionBlock(rule, part))
    end
    tinsert(elements, AddButton(rule, "AddCondition", L["Add Condition"], L["Add Condition Desc"], autoSellRule.AddCondition))

    AddMatches(elements, rule)
    tinsert(elements, Header(L["Delete Rule"]))
    tinsert(elements, {Kind = "Option", Option = DeleteButton(rule)})
    return elements
end

-- [[ The page of a preset, in words ]] --

local function ItemTypeText(part)
    local text = itemType.List[part.Type] or UNKNOWN
    if part.SubTypes then
        text = text .. ": " .. ChosenText(part.SubTypes, itemType.SubTypeList[part.Type] or {})
    end
    return text
end

local function ConditionText(part)
    local text = criteriaType.GetCriteriaTypeList()[part.CriteriaType]
    if part.CriteriaType == criteriaType.Enum.ItemLevel then
        return text .. ": " .. comparisons[part.Operator][2] .. " " .. part.Value
    elseif part.CriteriaType == criteriaType.Enum.Quality then
        return text .. ": " .. ChosenText(part.Qualities, itemQuality.List)
    elseif part.CriteriaType == criteriaType.Enum.InventoryType then
        return text .. ": " .. ChosenText(part.InventoryTypes, inventoryType.GetChoices(part.InventoryTypes))
    end
    return text
end

local function PresetPage(preset)
    local elements = {BackLink("presets"), Header(preset.Name), Note(preset.Description)}
    AddSwitches(elements, preset)
    if preset.ItemTypes then
        tinsert(elements, Header(L["Item Types"]))
        for _, part in ipairs(preset.ItemTypes) do
            tinsert(elements, Note(ItemTypeText(part)))
        end
    end
    if preset.Conditions then
        tinsert(elements, Header(L["Conditions"]))
        for _, part in ipairs(preset.Conditions) do
            tinsert(elements, Note(ConditionText(part)))
        end
    end
    tinsert(elements, Header(L["Make It Your Own"]))
    tinsert(elements, {Kind = "Option", Option = Once(preset, "Copy", function()
        return NewOption{
            Type = "execute", Id = preset.Id .. ".Copy",
            Label = L["Copy to My Rules"], Description = L["Copy to My Rules Desc"], ButtonText = L["Copy"],
            Set = function() window.OpenRule("rules", rules.CopyPreset(preset)) end
        }
    end)})
    AddMatches(elements, preset)
    return elements
end

-- [[ The sections ]] --
-- While the saved data could not be read there is nothing to show or change
local function UnlessOnHold(func)
    return function()
        if migrations.OnHold then
            return {Problem(migrations.GetHoldText())}
        end
        return func()
    end
end

window.RuleElements = UnlessOnHold(function()
    return opened.rules and RulePage(opened.rules) or RuleList()
end)

window.PresetElements = UnlessOnHold(function()
    return opened.presets and PresetPage(opened.presets) or PresetList()
end)

window.PresetListElements = UnlessOnHold(PresetList) -- For Defaults, also while one preset is open

window.PreviewElements = UnlessOnHold(window.PreviewTables)