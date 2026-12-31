-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.InventoryType = {};
local inventoryType = objects.InventoryType;

-- Slot -> the game's name for it; several slots can have one name (the two chest slots)
inventoryType.List = {};
for name, slot in next, Enum.InventoryType do
    local text = C_Item.GetItemInventorySlotInfo(slot);
    inventoryType.List[slot] = text and text ~= "" and text or name;
end