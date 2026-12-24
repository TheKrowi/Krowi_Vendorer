-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.InventoryType = {};
local inventoryType = objects.InventoryType;

inventoryType.List = tInvert(Enum.InventoryType);