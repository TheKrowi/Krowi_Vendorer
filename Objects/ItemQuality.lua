-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.ItemQuality = {};
local itemQuality = objects.ItemQuality;

-- Quality -> the game's name for it
itemQuality.List = {};
for name, quality in next, Enum.ItemQuality do
    itemQuality.List[quality] = _G["ITEM_QUALITY" .. quality .. "_DESC"] or name;
end