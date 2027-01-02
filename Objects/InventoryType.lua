-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.InventoryType = {};
local inventoryType = objects.InventoryType;

-- Slot -> the game's name for it; several slots can have one name (the two chest slots)
inventoryType.List = {};
local unnamed = {}; -- Slots of the game's own (IndexEquipablespellWeaponType), no choice for a player
for name, slot in next, Enum.InventoryType do
    local text = C_Item.GetItemInventorySlotInfo(slot);
    text = text ~= "" and text or nil;
    inventoryType.List[slot] = text or name;
    unnamed[slot] = not text or nil;
end

-- The slots to choose from: those with a name, and one without that a rule from before already chose
function inventoryType.GetChoices(chosen)
    local choices = {};
    for slot, name in next, inventoryType.List do
        if not unnamed[slot] or chosen and chosen[slot] then
            choices[slot] = name;
        end
    end
    return choices;
end