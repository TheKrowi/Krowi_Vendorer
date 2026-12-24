-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.ItemType = {};
local itemType = objects.ItemType;

local obsoleteIds = {6, 10, 11, 14};

function itemType.Load()
    itemType.List = {};
    itemType.SubTypeList = {};
    local type, subType;
    local i = 0;
    repeat
        type = C_Item.GetItemClassInfo(i);
        if type then
            itemType.List[i] = type;
        end
        local j = 0;
        repeat
            subType = C_Item.GetItemSubClassInfo(i, j);
            if subType == "" then
                subType = nil;
            end
            if subType then
                itemType.SubTypeList[i] = itemType.SubTypeList[i] or {};
                itemType.SubTypeList[i][j] = subType;
            end
            j = j + 1;
        until subType == nil or j > 100;
        i = i + 1;
        for _, value in pairs(obsoleteIds) do
            if i == value then
                i = i + 1;
            end
        end
    until type == nil or i > 100;
end