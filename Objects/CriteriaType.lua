-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.CriteriaType = {};
local criteriaType = objects.CriteriaType;
local equalityOperator = addon.Objects.EqualityOperator;
local itemQuality = addon.Objects.ItemQuality;
local inventoryType = addon.Objects.InventoryType;
local itemLocation = ItemLocation:CreateEmpty();

-- Saved in the rules: a new one takes the next number, none changes or comes back
criteriaType.Enum = {
    ItemLevel = 1,
    Soulbound = 2,
    Quality = 3,
    InventoryType = 4
};

local criteriaTypeList
local function GetCriteriaTypeText(_criteriaType)
    if not criteriaTypeList then
        criteriaTypeList = {
            [criteriaType.Enum.ItemLevel] = addon.L["Item Level"],
            [criteriaType.Enum.Soulbound] = addon.L["Soulbound"],
            [criteriaType.Enum.Quality] = addon.L["Quality"],
            [criteriaType.Enum.InventoryType] = addon.L["Item Slot"],
        };
    end
    return criteriaTypeList[_criteriaType];
end

function criteriaType.GetCriteriaTypeList()
    if not criteriaTypeList then
        GetCriteriaTypeText(nil);
    end
    return criteriaTypeList;
end

do --[[ Rule evaluation functions ]]
    local timewalkingDifficulties = { -- Dungeon, raid and raid finder
        [24] = true,
        [33] = true,
        [151] = true
    };

    -- Timewalking and Party Sync lower the level of the player's items too
    local function IsScaledDown()
        local difficultyId = select(3, GetInstanceInfo());
        return timewalkingDifficulties[difficultyId] or UnitEffectiveLevel("player") < UnitLevel("player");
    end

    local function ItemLevel_Func(itemLevel, operator, value)
        local text = "Item level is " .. equalityOperator.List[operator] .. " " .. value;
        if not itemLevel then
            return false, text; -- The game tells nothing about some items, such as Mythic+ keystones
        end
        -- A lowered item level would pass an upper limit, and good gear would be sold
        if operator <= equalityOperator.Enum.EqualTo and IsScaledDown() then
            return false, text .. " (" .. addon.L["Never met while scaled down"] .. ")";
        end
        return equalityOperator.Func[operator](itemLevel, value), text;
    end

    local function Soulbound_Func(bag, slot)
        itemLocation:SetBagAndSlot(bag, slot);
        local result = C_Item.IsBound(itemLocation);
        return result, "Is soulbound";
    end

    local function Quality_Func(quality, qualities)
        local result = qualities[quality];
        return result, "Quality is " .. (itemQuality.List[quality] or UNKNOWN);
    end

    local function InventoryType_Func(_inventoryType, inventoryTypes)
        local result = inventoryTypes[_inventoryType];
        return result, "Inventory type is " .. (inventoryType.List[_inventoryType] or UNKNOWN);
    end

    function criteriaType.Func(condition, itemInfo)
        if condition.CriteriaType == criteriaType.Enum.ItemLevel then
            return ItemLevel_Func(itemInfo.ItemLevel, condition.Operator, condition.Value);
        elseif condition.CriteriaType == criteriaType.Enum.Soulbound then
            return Soulbound_Func(itemInfo.Bag, itemInfo.Slot);
        elseif condition.CriteriaType == criteriaType.Enum.Quality then
            return Quality_Func(itemInfo.Quality, condition.Qualities);
        elseif condition.CriteriaType == criteriaType.Enum.InventoryType then
            return InventoryType_Func(itemInfo.InventoryType, condition.InventoryTypes)
        end
    end
end

do --[[ Rule validity checking ]]
    local function ItemLevel_IsValid(condition)
        if not condition.Operator then
            return false, addon.L["No equality operator selected"];
        end
        if not equalityOperator.List[condition.Operator] then
            return false, addon.L["No valid equality operator selected"];
        end
        if not condition.Value then
            return false, addon.L["No item level value entered"];
        end
        return true, "";
    end

    function criteriaType.CheckIfValid(condition)
        local desc = addon.L["Invalid condition"] .. " - ";
        if not condition.CriteriaType then
            return false, desc .. addon.L["No criteria type selected"];
        end
        if not GetCriteriaTypeText(condition.CriteriaType) then
            return false, desc .. addon.L["No valid criteria type selected"];
        end
        if condition.CriteriaType == criteriaType.Enum.ItemLevel then
            local isValid, text = ItemLevel_IsValid(condition)
            return isValid, desc .. text;
        elseif condition.CriteriaType == criteriaType.Enum.Soulbound then
            return true, "";
        elseif condition.CriteriaType == criteriaType.Enum.Quality then
            if next(condition.Qualities or {}) == nil then
                return false, desc .. addon.L["At least one quality must be selected"];
            end
        elseif condition.CriteriaType == criteriaType.Enum.InventoryType then
            if next(condition.InventoryTypes or {}) == nil then
                return false, desc .. addon.L["At least one inventory type must be selected"];
            end
        end
        return true, "";
    end
end