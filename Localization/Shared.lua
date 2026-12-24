-- [[ https://legacy.curseforge.com/wow/addons/krowi-vendorer/localization ]] --

local _, addon = ...
local L = addon.L

local tab = '|T:1:8|t'
L['TAB'] = tab

L['Item Level'] = STAT_AVERAGE_ITEM_LEVEL
L['Soulbound'] = ITEM_SOULBOUND
L['Quality'] = QUALITY
L['Name'] = NAME
L['Delete'] = DELETE
L['Enabled'] = VIDEO_OPTIONS_ENABLED

addon.L = addon.Localization.GetLocale(addon)