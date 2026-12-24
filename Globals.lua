-- [[ Namespaces ]] --
local _, addon = ...;

local function AddCharToSavedData(playerGUID)
    if not KrowiV_SavedData.Characters then
        KrowiV_SavedData.Characters = {};
    end

    local character = KrowiV_SavedData.Characters[playerGUID];
    local rules;
    if character then
        rules = character.Rules;
    end

    KrowiV_SavedData.Characters[playerGUID] = {
        Name = (UnitFullName("player")),
        Realm = (select(2, UnitFullName("player"))),
        Class = (select(2, UnitClass("player"))),
        Faction = (UnitFactionGroup("player")),
        Rules = rules or {}
    };
end

function addon.GetCurrentCharacter()
    local playerGUID = UnitGUID("player");
    if not KrowiV_SavedData.Characters or not KrowiV_SavedData.Characters[playerGUID] then
        AddCharToSavedData(playerGUID);
    end
    return KrowiV_SavedData.Characters[playerGUID], playerGUID;
end

function addon.GetItemInfo(bag, slot, item)
    local link = item:GetItemLink();
    local _, _, _, itemLevel, _, _, _, _, _, _, _, classID, subclassID, bindType, _, _, _ = C_Item.GetItemInfo(link);

    return {
        Bag = bag,
        Slot = slot,
        Link = link,
        ItemLevel = itemLevel,
        ItemTypeId = classID,
        ItemSubTypeId = subclassID,
        BindType = bindType,
        Quality = item:GetItemQuality(),
        InventoryType = item:GetInventoryType(),
        IsCosmetic = C_Item.IsCosmeticItem(link)
    };
end