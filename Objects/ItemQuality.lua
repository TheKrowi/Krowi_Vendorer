-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.ItemQuality = {};
local itemQuality = objects.ItemQuality;

itemQuality.List = tInvert(Enum.ItemQuality);