-- The conversion from 0.33: what sold for a character then sells now, item by item, by both versions' own code.
-- From the repo's root, with 0.33's files (git archive 38e5de7) in <folder>:
--   lua51\lua.exe docs\work\2026-12-31-rules-options\test-conversion.lua <folder>
local oldRoot = assert(arg[1], "the folder with 0.33's files") .. "/"
local failed, total = 0, 0
local function check(name, got, want)
    total = total + 1
    if got ~= want then
        failed = failed + 1
        print("FAIL  " .. name .. "  (got " .. tostring(got) .. ", want " .. tostring(want) .. ")")
    end
end

-- [[ The game ]] --
tinsert, tremove, unpack = table.insert, table.remove, unpack
strtrim = function(s) return (tostring(s):gsub("^%s+", ""):gsub("%s+$", "")) end
time, UNKNOWN = os.time, "?"
debugstack = function() return "" end
local realPrint, printed, reported = print, {}, 0
CallErrorHandler = function() reported = reported + 1 end
IsLoggedIn = function() return true end
local serial = 0
random = function() serial = serial + 1 return serial end
function tInvert(t) local r = {} for k, v in pairs(t) do r[v] = k end return r end
local function names(...) local r = {} for i, name in ipairs({ ... }) do r[name] = i - 1 end return r end
Enum = {
    ItemQuality = names("Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Artifact", "Heirloom", "WoWToken"),
    ItemClass = { Consumable = 0, Container = 1, Weapon = 2, Gem = 3, Armor = 4, Miscellaneous = 15 },
    ItemGemSubclass = { Artifactrelic = 11 },
    ItemArmorSubclass = names("Generic", "Cloth", "Leather", "Mail", "Plate", "Cosmetic", "Shield", "Libram", "Idol", "Totem", "Sigil", "Relic"),
    ItemWeaponSubclass = names("Axe1H", "Axe2H", "Bows", "Guns", "Mace1H", "Mace2H", "Polearm", "Sword1H", "Sword2H", "Warglaive", "Staff",
        "Bearclaw", "Catclaw", "Unarmed", "Generic", "Dagger", "Thrown", "Obsolete3", "Crossbow", "Wand", "Fishingpole"),
    InventoryType = names("IndexNonEquipType", "IndexHeadType", "IndexNeckType", "IndexShoulderType", "IndexBodyType", "IndexChestType",
        "IndexWaistType", "IndexLegsType", "IndexFeetType", "IndexWristType", "IndexHandType", "IndexFingerType", "IndexTrinketType",
        "IndexWeaponType", "IndexShieldType", "IndexRangedType", "IndexCloakType", "Index2HweaponType", "IndexBagType", "IndexTabardType",
        "IndexRobeType")
}
local bound
ItemLocation = { CreateEmpty = function() return { SetBagAndSlot = function() end } end }
C_Item = {
    GetItemClassInfo = function(i) return i < 20 and "class" .. i or nil end,
    GetItemSubClassInfo = function(_, j) return j < 21 and "sub" .. j or nil end,
    GetItemInventorySlotInfo = function(slot) return "slot" .. slot end,
    IsBound = function() return bound end,
    GetItemInfoInstant = function(link) return link end
}
local scaled = false
function GetInstanceInfo() return nil, nil, scaled and 24 or 0 end
function UnitEffectiveLevel() return 80 end
UnitLevel = UnitEffectiveLevel
local me
function UnitClass() return me.Class:lower(), me.Class end
function UnitGUID() return me.Guid end
function UnitName() return me.Name end
function GetRealmName() return me.Realm end
function UnitFullName() return me.Name, me.Realm end
function UnitFactionGroup() return "Horde" end
function string:SetColorLightRed() return self end
function string:KV_AddDefaultValueText() return self end
local onEvent
function CreateFrame() return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end } end

local function copy(v) if type(v) ~= "table" then return v end local r = {} for k, e in pairs(v) do r[k] = copy(e) end return r end
local function text(v)
    if type(v) ~= "table" then return tostring(v) end
    local parts = {}
    for k, e in pairs(v) do parts[#parts + 1] = tostring(k) .. "=" .. text(e) end
    table.sort(parts)
    return "{" .. table.concat(parts, " ") .. "}"
end
local function newAddon()
    return {
        L = setmetatable({}, { __index = function(_, k) return k end }), Data = {}, Metadata = { Title = "KV", Version = "0.34" },
        Util = {
            Enum2 = function(l) local r = {} for i, v in ipairs(l) do r[v] = i end return r end,
            TableRemoveByValue = function(t, value) for k, v in pairs(t) do if v == value then tremove(t, k) return true end end return false end
        }
    }
end

-- [[ A login in each version ]] --
local function login033(saved, character)
    KrowiV_SavedData, me = saved, character
    local addon = newAddon()
    addon.Options = { OptionsTables = {}, OptionsTable = { args = {} } }
    addon.Icon, addon.GUI = { Load = function() end }, { ItemTooltip = { Load = function() end } }
    local order = 0
    local function find(path) local t = addon.Options.OptionsTable.args for k in path:gmatch("[^%.]+") do t = t[k] end return t end
    addon.InjectOptions = {
        AutoOrderPlusPlus = function() order = order + 1 return order end, AdjustedWidth = function() return 1 end,
        AddTable = function(_, path, k, v) find(path)[k] = v end, GetTable = function(_, path) return find(path) end
    }
    addon.Options.Load = function(self) for _, t in ipairs(self.OptionsTables) do t.PostLoad() end end
    for _, f in ipairs { "Krowi_Vendorer", "Globals", "Objects/Objects", "Objects/Scope", "Objects/EqualityOperator", "Objects/ItemQuality",
        "Objects/InventoryType", "Objects/ItemType", "Objects/CriteriaType", "Objects/AutoSellRule", "Data/AutoSell", "Options/AutoSell" } do
        assert(loadfile(oldRoot .. f .. ".lua"))("Krowi_Vendorer", addon)
    end
    onEvent({}, "ADDON_LOADED", "Krowi_Vendorer")
    return addon
end

local breakAt -- makes a step fail
local function login(vars, character)
    me, printed = character, {}
    KrowiV_SavedData, KrowiV_Options, KrowiV_Settings = vars.SavedData, vars.Options, vars.Settings
    local addon = newAddon()
    for _, f in ipairs { "Objects/Objects", "Objects/EqualityOperator", "Objects/ItemQuality", "Objects/InventoryType", "Objects/ItemType",
        "Objects/CriteriaType", "Objects/AutoSellRule", "Objects/TooltipDetail", "Libs/Krowi_Util/SavedData/Store",
        "Libs/Krowi_Util/SavedData/Migrations", "Libs/Krowi_Util/SavedData/Owner", "Settings/Declarations", "Settings/SavedData",
        "Settings/Migrations", "Data/Data", "Data/Rules", "Data/AutoSell" } do
        assert(loadfile(f .. ".lua"))("Krowi_Vendorer", addon)
    end
    addon.Objects.ItemType.Load()
    if breakAt then
        local step = addon.Settings.Migrations.Steps[breakAt]
        local run = step.Run
        step.Run = function(sv, context) run({ Settings = copy(sv.Settings), SavedData = copy(sv.SavedData), OldOptions = copy(sv.OldOptions) }, context) error("broken") end
    end
    print = function(s) printed[#printed + 1] = s end
    addon.Settings.Migrations.Load()
    print = realPrint
    return addon, { SavedData = KrowiV_SavedData, Options = KrowiV_Options, Settings = KrowiV_Settings }
end

-- [[ Made-up files ]] --
math.randomseed(33)
local rnd = math.random
local function chance(p) return rnd() < p end
local classes = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER" }
local id = 0
local function guid(kind) id = id + 1 return kind .. "-" .. id end
local function choices(max, wanted)
    local list, count = {}, 0
    for _ = 1, wanted do
        local i = rnd(0, max)
        if not list[i] then list[i], count = true, count + 1 end
    end
    if chance(0.3) then local i = rnd(0, max) if not list[i] then list[i] = false end end -- clicked on and off again
    return list, count
end
local function rule(name)
    local r = { Guid = guid("Rule"), Name = name, IsDisabled = chance(0.4) and true or nil }
    for _ = 1, chance(0.3) and 0 or rnd(1, 3) do
        local t = { Guid = guid("ItemType"), Type = not chance(0.05) and rnd(0, 5) or nil }
        if chance(0.6) then t.SubTypes, t.NumSelectedSubTypes = choices(12, chance(0.1) and 0 or rnd(1, 6)) end
        r.ItemTypes = r.ItemTypes or {}
        tinsert(r.ItemTypes, t)
    end
    for _ = 1, rnd(0, 2) do
        local c = { Guid = guid("Condition"), CriteriaType = not chance(0.05) and rnd(1, 4) or nil }
        if c.CriteriaType == 1 then c.Operator, c.Value = not chance(0.05) and rnd(1, 5) or nil, rnd(0, 3) * 50
        elseif c.CriteriaType == 3 then c.Qualities, c.NumSelectedQualities = choices(4, chance(0.1) and 0 or rnd(1, 3))
        elseif c.CriteriaType == 4 then c.InventoryTypes, c.NumSelectedInventoryTypes = choices(16, chance(0.1) and 0 or rnd(1, 9)) end
        r.Conditions = r.Conditions or {}
        tinsert(r.Conditions, c)
    end
    if chance(0.2) then r.ItemTypes = r.ItemTypes or {} end
    if chance(0.3) then r.QuickItemTypes = { [rnd(0, 5)] = true } end -- wrong ones an older version saved
    if chance(0.1) then r.IsInvalid = true end
    return r
end
local function rules(shared)
    local list = {}
    for _ = 1, rnd(0, 4) do
        local r = chance(0.3) and #shared > 0 and copy(shared[rnd(#shared)]) or rule(({ "Greens", "Old", "Cloth" })[rnd(3)])
        if chance(0.5) then r.Guid = guid("Rule") end
        r.IsDisabled = chance(0.4) and true or nil
        shared[#shared + 1] = r
        local taken
        for _, other in ipairs(list) do taken = taken or other.Guid == r.Guid end
        if not taken then list[#list + 1] = r end
    end
    return list
end

-- [[ Every item sells exactly when it did ]] --
local sold, compared = 0, 0
for file = 1, 400 do
    local characters = {}
    for i = 1, rnd(1, 4) do characters[i] = { Guid = "Player-" .. file .. "-" .. i, Name = "Name" .. rnd(2), Realm = "R" .. rnd(2), Class = classes[rnd(#classes)] } end
    local alt = { Guid = "Player-new", Name = "Alt", Realm = "R1", Class = classes[(file - 1) % #classes + 1] } -- not in the file
    local saved, shared = { IgnoredItems = { [1] = true }, JunkItems = { [2] = true } }, {}
    saved.Rules, saved.Characters = rules(shared), {}
    for _, c in ipairs(characters) do
        saved.Characters[c.Guid] = { Name = c.Name, Realm = c.Realm, Class = c.Class, Faction = "Horde", Rules = rules(shared) }
        login033(saved, c) -- its presets, made by 0.33 itself
        for _, list in ipairs { saved.Rules, saved.Characters[c.Guid].Rules } do
            for _, r in ipairs(list) do if r.IsPreset and chance(0.4) then r.IsDisabled = not r.IsDisabled or nil end end
        end
    end
    characters[#characters + 1] = alt
    local _, new = login({ SavedData = copy(saved) }, characters[rnd(#characters)])
    check("file " .. file .. ": converted", new.SavedData.Version, 2)
    for _, c in ipairs(characters) do
        local items = {}
        for i = 1, 150 do
            items[i] = { ItemTypeId = rnd(0, 5), ItemSubTypeId = rnd(0, 20), Quality = rnd(0, 4), ItemLevel = rnd(0, 6) * 25, InventoryType = rnd(0, 20), Bound = chance(0.7) }
            items[i].Bag, items[i].Slot = 0, i
        end
        scaled = chance(0.1)
        local before, old = {}, login033(copy(saved), c)
        for i, item in ipairs(items) do bound = item.Bound before[i] = old.Data.AutoSell.CheckRules(item) and true or false end
        local addon = login(copy(new), c)
        for i, item in ipairs(items) do
            bound = item.Bound
            local after = addon.Data.AutoSell.CheckRules(item) and true or false
            local feedback = addon.Data.AutoSell.CheckRulesWithFeedback(item)
            compared, sold = compared + 1, sold + (after and 1 or 0)
            if after ~= before[i] or feedback ~= after then
                check("file " .. file .. ", " .. c.Guid .. ", item " .. text(item), after, before[i])
                check("file " .. file .. ", feedback", feedback, after)
            end
        end
    end
    local _, again = login(copy(new), characters[1])
    check("file " .. file .. ": a second load changes nothing", text(again), text(new))
end
check("items compared", compared > 100000 and sold > 10000 and sold < compared - 10000, true)

-- [[ The saved shape, whole ]] --
local a = { Guid = "Player-1", Name = "Aa", Realm = "Frost", Class = "WARLOCK" }
local b = { Guid = "Player-2", Name = "Bb", Realm = "Frost", Class = "MAGE" }
local function level(ruleGuid, name, value, off)
    return { Guid = ruleGuid, Name = name, IsDisabled = off, QuickItemTypes = { 1 }, Conditions = { { Guid = "c", CriteriaType = 1, Operator = 1, Value = value } } }
end
local function made() return {
    IgnoredItems = { [5] = true }, JunkItems = { [6] = true }, AutoJunk = {},
    Rules = { level("r1", "Low", 10, true), level("r2", "Mine", 20) },
    Characters = {
        ["Player-1"] = { Name = "Aa", Realm = "Frost", Class = "WARLOCK", Faction = "Horde", Rules = {
            level("r3", "Low", 10), level("r4", "Mine", 30), { Guid = "Rule-PresetJunk", Name = "Junk (Preset)", IsPreset = true } } },
        ["Player-2"] = { Name = "Bb", Realm = "Frost", Class = "MAGE", Faction = "Horde", Rules = { level("r2", "Mine", 40, true) } } } }
end
local function options() return {
    profileKeys = { ["Aa - Frost"] = "Default", ["Bb - Frost"] = "Bb" },
    profiles = {
        Default = { ShowMinimapIcon = true, Minimap = { minimapPos = 12 }, AutoSell = { TooltipDetails = 4, PrintChatMessage = false }, AutoRepair = { IsGuildEnabled = false } },
        Bb = { AutoRepair = { IsEnabled = false } } } }
end
local addon, new = login({ SavedData = made(), Options = options() }, a)
local function want(id, name, value, on) return { Id = id, Name = name, IsEnabled = on, Conditions = { { CriteriaType = 1, Operator = 1, Value = value } } } end
check("the rules", text(new.SavedData), text({ Version = 2, IgnoredItems = { [5] = true }, JunkItems = { [6] = true }, PresetSwitches = {},
    SellRules = { want("r1", "Low", 10, false), want("r2", "Mine", 20, true), want("r4", "Mine (Aa)", 30, false), want("r2-2", "Mine (Bb)", 40, false) },
    CharacterList = { ["Player-1"] = { Name = "Aa", Realm = "Frost", Class = "WARLOCK", Faction = "Horde", RuleSwitches = { r1 = true, r4 = true, Junk = true } } } }))
check("the settings", text(new.Settings), text({ Version = 2, Account = { ["minimap.showIcon"] = true, ["minimap.icon"] = { minimapPos = 12 },
    ["autoSell.printMessages"] = false, ["autoSell.tooltipDetail"] = 4, ["autoRepair.useGuildFunds"] = false } }))
check("the old settings are gone", new.Options, nil)
check("nothing said", #printed, 0)
local _, other = login({ SavedData = made(), Options = options() }, b)
check("the settings of the other profile", text(other.Settings.Account), text({ ["autoRepair.enabled"] = false }))
local _, alt = login({ Options = options() }, { Guid = "Player-9", Name = "Zz", Realm = "Frost", Class = "MAGE" })
check("a character without a profile: Default's", alt.Settings.Account["autoSell.tooltipDetail"], 4)

-- [[ A new install ]] --
addon, new = login({}, a)
check("new install", text(new.SavedData), text({ Version = 2, SellRules = {}, PresetSwitches = {}, CharacterList = {}, IgnoredItems = {}, JunkItems = {} }))
check("new install, on hold", addon.Settings.Migrations.OnHold, nil)
for _, class in ipairs(classes) do
    addon = login({}, { Guid = "x", Name = "x", Realm = "x", Class = class })
    local on = {}
    for _, preset in ipairs(addon.Data.Rules.GetPresets()) do on[#on + 1] = tostring(addon.Data.Rules.IsOnHere(preset)) end
    check(class .. ": the presets' start", table.concat(on, " "), "false false true")
end

-- [[ A conversion that fails, and a newer file ]] --
for step = 1, 2 do
    breakAt = step
    local file = { SavedData = made(), Options = options() }
    bound, reported = true, 0
    addon, new = login(copy(file), a)
    breakAt = nil
    local item = { ItemTypeId = 4, ItemSubTypeId = 4, Quality = 0, ItemLevel = 5, InventoryType = 5, Bag = 0, Slot = 1, Link = 6 }
    check("step " .. step .. " fails: nothing sells", addon.Data.AutoSell.CheckRules(item), nil)
    check("step " .. step .. " fails: nor by the junk list", (addon.Data.AutoSell.CheckItemWithFeedback(item)), false)
    check("step " .. step .. " fails: the rules stay", text(new.SavedData), text(file.SavedData))
    check("step " .. step .. " fails: said once", #printed .. " " .. reported, "1 1")
    addon.SavedVariables.SavedData.SetIgnored(77, true)
    addon.Data.Rules.Add("Lost")
    addon.Settings.Set("autoRepair.enabled", false)
    addon.Settings.Set("autoSell.tooltipDetail", 1)
    local _, retried = login(copy({ SavedData = KrowiV_SavedData, Options = KrowiV_Options, Settings = KrowiV_Settings }), a)
    check("step " .. step .. ": the next load converts", #retried.SavedData.SellRules .. " " .. tostring(retried.SavedData.IgnoredItems[77]), "4 nil")
    check("step " .. step .. ": a setting made meanwhile stays", retried.Settings.Account["autoSell.tooltipDetail"] .. tostring(retried.Settings.Account["autoRepair.enabled"]), "1false")
end
local newer = { SavedData = { Version = 3, Later = 1 }, Settings = { Version = 2, Account = {} } }
addon, new = login(copy(newer), a)
check("a newer file: on hold, kept, said", tostring(addon.Settings.Migrations.OnHold) .. text(new.SavedData) .. #printed, "newer" .. text(newer.SavedData) .. "1")
newer = { SavedData = { Version = 2 }, Settings = { Version = 3, Account = {} } }
addon = login(copy(newer), a)
check("newer settings: on hold", addon.Settings.Migrations.OnHold, "newer")
addon.SavedVariables.SavedData.SetJunk(5, true)
check("newer settings: nothing sells, not the junk list either", addon.Data.AutoSell.CheckItemWithFeedback({ Link = 5 }), false)
check("newer settings: nor on the sell list", addon.Data.AutoSell.IsOnHold(), true)

-- [[ The switches ]] --
addon, new = login({}, a)
local r = addon.Data.Rules
local mine = r.Add()
check("a new rule: on, and no switch of a character", tostring(r.IsOnHere(mine)) .. text(KrowiV_SavedData.CharacterList), "true{}")
r.SetHere(mine, false)
check("off here", tostring(r.IsOnHere(mine)) .. tostring(r.IsOnForAccount(mine)), "falsetrue")
r.SetForAccount(mine, false)
r.SetForAccount(mine, true)
check("the account's switch leaves the character's", r.IsOnHere(mine), false)
r.SetHere(mine, true)
check("as the account again: no record", text(KrowiV_SavedData.CharacterList), "{}")
r.SetCharacterSwitch(mine, true)
check("On by name stays when it equals the account's", r.GetCharacterSwitch(mine), true)
local unusable = r.Get("UnusableEquipment")
r.SetForAccount(unusable, false)
addon = login(copy({ SavedData = KrowiV_SavedData, Settings = KrowiV_Settings }), b)
r = addon.Data.Rules
check("Unusable Equipment stays off", r.IsOnHere(r.Get("UnusableEquipment")), false)
r.SetForAccount(r.Get("UnusableEquipment"), true)
check("a preset at its default saves nothing", text(KrowiV_SavedData.PresetSwitches), "{}")
local copied = r.CopyPreset(r.Get("UnusableEquipment"))
check("the copy for a class: this character only", tostring(copied.IsEnabled) .. tostring(r.IsOnHere(copied)) .. copied.Name, "falsetrueUnusable Equipment (mage)")
check("the copy is its own", copied.ItemTypes[1].SubTypes ~= r.Get("UnusableEquipment").ItemTypes[1].SubTypes and not addon.Objects.AutoSellRule.IsInvalid(copied), true)
check("a second copy gets a free name", r.CopyPreset(r.Get("UnusableEquipment")).Name, "Unusable Equipment (mage) 2")
check("a copy of a preset that is off is off", r.IsOnHere(r.CopyPreset(r.Get("Junk"))), false)
r.SetCharacterSwitch(copied, true)
r.Remove(r.Get(r.GetOwn()[1].Id))
r.Remove(copied)
local left = 0
for _, c in pairs(KrowiV_SavedData.CharacterList) do for _ in pairs(c.RuleSwitches) do left = left + 1 end end
check("a deleted rule takes its switches along", left .. text(KrowiV_SavedData.CharacterList["Player-1"]), "1nil")

print(total - failed .. " of " .. total .. " passed, " .. compared .. " items compared, " .. sold .. " sold")
os.exit(failed == 0 and 0 or 1)