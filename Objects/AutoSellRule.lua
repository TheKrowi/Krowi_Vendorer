-- [[ Namespaces ]] --
local _, addon = ...
local objects = addon.Objects
objects.AutoSellRule = {}
local autoSellRule = objects.AutoSellRule
local criteriaType = objects.CriteriaType

-- A rule is a plain table, since the player's own are saved as they are (Data/Rules.lua):
--   Id, Name, IsEnabled   IsEnabled is the account's switch
--   ItemTypes             { { Type, SubTypes = { [sub type] = true } } }: any must match; no SubTypes is the whole type
--   Conditions            { { CriteriaType, and per kind Operator and Value, Qualities or InventoryTypes ({ [n] = true }) } }:
--                         all must match
-- Only what the player chose is in it; whether it is finished is worked out when asked.

-- [[ Creation and modification ]] --
function autoSellRule.AddItemType(rule, value)
    local itemType = {Type = value}
    rule.ItemTypes = rule.ItemTypes or {}
    tinsert(rule.ItemTypes, itemType)
    return itemType
end

-- Another type has other sub types
function autoSellRule.SetItemType(itemType, value)
    itemType.Type = value
    itemType.SubTypes = nil
end

-- A condition of another kind keeps nothing of the old one
function autoSellRule.SetCriteriaType(condition, value)
    condition.CriteriaType = value
    condition.Operator, condition.Value = nil, nil
    condition.Qualities = value == criteriaType.Enum.Quality and {} or nil
    condition.InventoryTypes = value == criteriaType.Enum.InventoryType and {} or nil
end

function autoSellRule.AddCondition(rule, value)
    local condition = {}
    autoSellRule.SetCriteriaType(condition, value)
    rule.Conditions = rule.Conditions or {}
    tinsert(rule.Conditions, condition)
    return condition
end

-- list: "ItemTypes" or "Conditions"; the last one takes the list with it
function autoSellRule.RemovePart(rule, list, part)
    addon.Util.TableRemoveByValue(rule[list], part)
    if #rule[list] == 0 then
        rule[list] = nil
    end
end

-- [[ Validation ]] --
-- Without item types and conditions there is nothing to match on; such a rule sells nothing
function autoSellRule.IsEmpty(rule)
    return not (rule.ItemTypes and #rule.ItemTypes > 0) and not (rule.Conditions and #rule.Conditions > 0)
end

-- What is missing in an item type or a condition, nil when it is finished
function autoSellRule.GetItemTypeProblem(itemType)
    if not itemType.Type then
        return addon.L["No item type selected"]
    end
    if itemType.SubTypes and next(itemType.SubTypes) == nil then
        return addon.L["At least one item sub type must be selected"]
    end
end

function autoSellRule.GetConditionProblem(condition)
    local isValid, problem = criteriaType.CheckIfValid(condition)
    return not isValid and problem or nil
end

-- An unfinished part anywhere keeps the whole rule from selling
function autoSellRule.IsInvalid(rule)
    for _, itemType in ipairs(rule.ItemTypes or {}) do
        if autoSellRule.GetItemTypeProblem(itemType) then
            return true
        end
    end
    for _, condition in ipairs(rule.Conditions or {}) do
        if autoSellRule.GetConditionProblem(condition) then
            return true
        end
    end
    return false
end

-- [[ Matching ]] --
-- Whether the item's type is one of the rule's, and whether its sub type is; a rule without item types takes every item
function autoSellRule.MatchItemType(rule, itemTypeId, itemSubTypeId)
    if not rule.ItemTypes then
        return true, true
    end
    local isType = false
    for _, itemType in ipairs(rule.ItemTypes) do
        if itemType.Type == itemTypeId then
            isType = true
            if not itemType.SubTypes or itemType.SubTypes[itemSubTypeId] then
                return true, true
            end
        end
    end
    return isType, false
end