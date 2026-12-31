-- [[ Namespaces ]] --
local _, addon = ...;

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