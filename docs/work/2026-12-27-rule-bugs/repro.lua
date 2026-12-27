-- Runs the addon's real rule, options and start-up code; the game and Ace are stand-ins.
-- From the repo's root: & "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-27-rule-bugs\repro.lua
local root = arg[1] and arg[1] .. "/" or ""
local failed, total = 0, 0
local function check(name, got, want)
    total = total + 1
    if got ~= want then failed = failed + 1 end
    print((got == want and "PASS  " or "FAIL  ") .. name .. (got == want and "" or "  (got " .. tostring(got) .. ", want " .. tostring(want) .. ")"))
end

-- [[ The game ]] --
tinsert, tremove = table.insert, table.remove
strtrim = function(s) return (tostring(s):gsub("^%s+", ""):gsub("%s+$", "")) end
time, UNKNOWN = os.time, "?"
local serial = 0
random = function() serial = serial + 1 return serial end -- every id its own
function tInvert(t) local r = {} for k, v in pairs(t) do r[v] = k end return r end
local counted = { __index = function(t, k)
    local v = setmetatable({}, { __index = function(s, n) local c = (rawget(s, "_n") or 0) + 1 rawset(s, "_n", c) return c end })
    rawset(t, k, v)
    return v
end }
Enum = setmetatable({
    ItemQuality = { Poor = 0, Common = 1, Epic = 4 }, InventoryType = { IndexHeadType = 1, IndexCloakType = 16 },
    ItemClass = { Weapon = 2, Gem = 3, Armor = 4 }, ItemGemSubclass = { Artifactrelic = 11 },
    ItemArmorSubclass = { Generic = 0, Cloth = 1, Leather = 2, Mail = 3, Plate = 4, Cosmetic = 5, Shield = 6 }
}, counted)
ItemLocation = { CreateEmpty = function() return { SetBagAndSlot = function() end } end }
C_Item = {
    GetItemClassInfo = function(i) return i < 20 and "class" .. i or nil end,
    GetItemSubClassInfo = function(_, j) return j < 12 and "sub" .. j or nil end,
    IsBound = function() return true end,
    GetItemInfoInstant = function() return 1 end
}
local guid = "Player-1"
function UnitClass() return "Warrior", "WARRIOR" end
function UnitGUID() return guid end
function UnitFullName() return "A", "B" end
function UnitFactionGroup() return "Horde" end
function string:SetColorLightRed() return self end
function string:KV_AddDefaultValueText() return self end
local onEvent
function CreateFrame() return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end } end

-- [[ A login: every file loaded anew on the saved table ]] --
local addon, reached
local function login(saved)
    KrowiV_SavedData, reached = saved, false
    addon = {
        L = setmetatable({}, { __index = function(_, k) return k end }), Data = {}, Metadata = { Title = "KV" },
        Util = {
            Enum2 = function(l) local r = {} for i, v in ipairs(l) do r[v] = i end return r end,
            TableRemoveByValue = function(t, value) for k, v in pairs(t) do if v == value then tremove(t, k) return true end end return false end
        },
        Options = { OptionsTables = {}, OptionsTable = { args = {} } },
        Icon = { Load = function() end }, GUI = { ItemTooltip = { Load = function() reached = true end } }
    }
    local order = 0
    local function find(path) local t = addon.Options.OptionsTable.args for k in path:gmatch("[^%.]+") do t = t[k] end return t end
    addon.InjectOptions = {
        AutoOrderPlusPlus = function() order = order + 1 return order end, AdjustedWidth = function() return 1 end,
        AddTable = function(_, path, k, v) find(path)[k] = v end, GetTable = function(_, path) return find(path) end
    }
    addon.Options.Load = function(self) for _, t in ipairs(self.OptionsTables) do t.PostLoad() end end
    for _, f in ipairs { "Krowi_Vendorer", "Globals", "Objects/Objects", "Objects/Scope", "Objects/EqualityOperator", "Objects/ItemQuality",
        "Objects/InventoryType", "Objects/ItemType", "Objects/CriteriaType", "Objects/AutoSellRule", "Data/AutoSell", "Options/AutoSell" } do
        assert(loadfile(root .. f .. ".lua"))("Krowi_Vendorer", addon)
    end
    local ok, e = pcall(onEvent, {}, "ADDON_LOADED", "Krowi_Vendorer")
    if not ok then print("      " .. e) end
    return ok and reached
end

-- [[ What a player does on the page ]] --
local function find(rules, id) for _, r in ipairs(rules) do if r.Guid == id then return r end end end
local function page(rule, scope) return addon.Options.OptionsTable.args.AutoSell.args[(scope or "Account") .. "Rules"].args[rule.Guid].args end
local function newRule() return (addon.Options.AutoSell.AddNewRuleFunc(addon.Objects.Scope.Account)) end
local function addType(rule, itemType, ...)
    page(rule).ItemTypes.args.AddNewItemType.func()
    local entry = rule.ItemTypes[#rule.ItemTypes]
    local row = page(rule).ItemTypes.args[entry.Guid].args
    row.Type.set(nil, itemType)
    if ... then row.CheckSubType.set(nil, true) end
    for _, sub in ipairs { ... } do row.SubTypes.set(nil, sub, true) end
    return row
end
local function addQuality(rule, quality)
    page(rule).Conditions.args.AddNewCondition.func()
    local condition = rule.Conditions[#rule.Conditions]
    page(rule).Conditions.args[condition.Guid].args.CriteriaType.set(nil, addon.Objects.CriteriaType.Enum.Quality)
    page(rule).Conditions.args[condition.Guid].args.Value.set(nil, quality, true)
    return page(rule).Conditions.args[condition.Guid].args
end
local CLOTH, PLATE = 1, 4
local function item(itemType, sub, quality) return { ItemTypeId = itemType, ItemSubTypeId = sub, ItemLevel = 700, Quality = quality or 4, InventoryType = 1, Bag = 0, Slot = 1 } end
local plate, cloth, sword = item(4, PLATE), item(4, CLOTH), item(2, 7)
-- the list's answer; "differs" when the tooltip says something else
local function matches(rule, info)
    local ok, list = pcall(addon.Data.AutoSell.CheckRule, rule, info)
    if not ok then return "error" end
    local tip = addon.Data.AutoSell.CheckRuleWithFeedback(rule, info) or false
    if list ~= tip then return "differs" end
    return list
end
local function emptyLine(rule) local line = page(rule).EmptyRule return line ~= nil and not line.hidden() end
local function saysAllItems(rule) return not page(rule).ItemTypes.args.NoItemTypes.hidden() or not page(rule).Conditions.args.NoConditions.hidden() end

check("a first login loads", login(nil), true)

print("-- 1 a sub type unticked")
local rule = newRule()
local row = addType(rule, 4, CLOTH, PLATE)
check("both ticked: plate", matches(rule, plate), true)
row.SubTypes.set(nil, PLATE, false)
check("plate unticked: plate", matches(rule, plate), false)
check("plate unticked: cloth", matches(rule, cloth), true)
row.SubTypes.set(nil, PLATE, true)
check("plate ticked again: plate", matches(rule, plate), true)
row.SubTypes.set(nil, PLATE, false)
row.SubTypes.set(nil, CLOTH, false)
check("none ticked, not valid: cloth", matches(rule, cloth), false)

print("-- 2 the same type twice")
rule = newRule()
addType(rule, 4)
check("whole, then cloth: no error", (pcall(addType, rule, 4, CLOTH)), true)
check("whole, then cloth: plate", matches(rule, plate), true)
check("whole, then cloth: sword", matches(rule, sword), false)
check("whole, then cloth: next login", login(KrowiV_SavedData), true)
rule = newRule()
addType(rule, 4, CLOTH)
addType(rule, 4)
check("cloth, then whole: plate", matches(rule, plate), true)
rule = newRule()
addType(rule, 4, CLOTH)
addType(rule, 4, PLATE)
check("cloth, then plate: both", matches(rule, plate) == true and matches(rule, cloth) == true, true)

print("-- 3 the last item type deleted, a condition left")
rule = newRule()
row = addType(rule, 4)
addQuality(rule, 4)
check("armor and epic: epic sword", matches(rule, sword), false)
row.DeleteItemType.func()
check("epic only: epic sword", matches(rule, sword), true)
check("epic only: common sword", matches(rule, item(2, 7, 1)), false)
check("the page says all items", saysAllItems(rule), true)

print("-- 4, 5 an empty rule")
rule = newRule()
check("just added: matches", matches(rule, plate), false)
check("just added: the line shows", emptyLine(rule), true)
check("just added: not said to apply to all", saysAllItems(rule), false)
check("just added: not called invalid", page(rule).InvalidRule.hidden(), true)
row = addType(rule, 4)
check("with a type: the line is gone", emptyLine(rule), false)
check("with a type: matches", matches(rule, plate), true)
row.DeleteItemType.func()
check("type deleted: matches", matches(rule, plate), false)
check("type deleted: the line is back", emptyLine(rule), true)
row = addQuality(rule, 4)
check("with a condition: the line is gone", emptyLine(rule), false)
row.DeleteCondition.func()
check("condition deleted: matches", matches(rule, plate), false)
check("condition deleted: the line is back", emptyLine(rule), true)
local emptyGuid = rule.Guid
login(KrowiV_SavedData)
check("empty after a login: matches", matches(find(KrowiV_SavedData.Rules, emptyGuid), plate), false)

print("-- 6, 7 Unusable Equipment")
local UNUSABLE = "Rule-UnusableEquipment"
local function preset(rules) return find(rules, UNUSABLE) end
local function isOn(rules) return not preset(rules).IsDisabled end
login(nil)
local function mine() return KrowiV_SavedData.Characters[guid].Rules end
check("new player: account", isOn(KrowiV_SavedData.Rules), true)
check("new player: character", isOn(mine()), true)
check("cloth is unusable for a warrior", matches(preset(KrowiV_SavedData.Rules), cloth), true)
check("plate is not", matches(preset(KrowiV_SavedData.Rules), plate), false)
page(preset(mine()), "Character").Enabled.set(nil, false)
login(KrowiV_SavedData)
check("character off, next login: character", isOn(mine()), false)
check("character off, next login: account", isOn(KrowiV_SavedData.Rules), true)
page(preset(mine()), "Character").Enabled.set(nil, true)
page(preset(KrowiV_SavedData.Rules)).Enabled.set(nil, false)
login(KrowiV_SavedData)
check("account off, next login: account", isOn(KrowiV_SavedData.Rules), false)
check("account off, next login: this character", isOn(mine()), true)
guid = "Player-2"
login(KrowiV_SavedData)
check("account off: a new character", isOn(mine()), false)
page(preset(KrowiV_SavedData.Rules)).Enabled.set(nil, true)
guid = "Player-3"
login(KrowiV_SavedData)
check("account on: a new character", isOn(mine()), true)
page(preset(KrowiV_SavedData.Rules)).Enabled.set(nil, false)
login(KrowiV_SavedData)
page(preset(KrowiV_SavedData.Rules)).Enabled.set(nil, true)
login(KrowiV_SavedData)
check("account off and on again stays on", isOn(KrowiV_SavedData.Rules), true)

print("-- 8 rules 0.32 saved")
guid = "Player-1"
local saved = { Rules = {
    { Guid = "Rule-Twice", Name = "a", ItemTypes = { { Guid = "a1", Type = 4 }, { Guid = "a2", Type = 4, SubTypes = { [CLOTH] = true }, NumSelectedSubTypes = 1 } }, QuickItemTypes = { [4] = true } },
    { Guid = "Rule-Unticked", Name = "b", ItemTypes = { { Guid = "b1", Type = 4, SubTypes = { [CLOTH] = true, [PLATE] = false }, NumSelectedSubTypes = 1 } }, QuickItemTypes = { [4] = { [CLOTH] = true, [PLATE] = true } } },
    { Guid = "Rule-NoTypes", Name = "c", ItemTypes = {}, QuickItemTypes = {}, Conditions = { { Guid = "c1", CriteriaType = 3, Qualities = { [4] = true }, NumSelectedQualities = 1 } } },
    { Guid = "Rule-Empty", Name = "d", ItemTypes = {}, QuickItemTypes = {}, Conditions = {} },
    { Guid = "Rule-New", Name = "e" },
    { Guid = "Rule-Good", Name = "f", ItemTypes = { { Guid = "f1", Type = 2 } }, QuickItemTypes = { [2] = true } }
} }
check("the login", login(saved), true)
local function savedRule(id) return find(KrowiV_SavedData.Rules, id) end
check("same type twice: plate", matches(savedRule("Rule-Twice"), plate), true)
check("unticked plate: plate", matches(savedRule("Rule-Unticked"), plate), false)
check("unticked plate: cloth", matches(savedRule("Rule-Unticked"), cloth), true)
check("no types left, epic: sword", matches(savedRule("Rule-NoTypes"), sword), true)
check("emptied: sword", matches(savedRule("Rule-Empty"), sword), false)
check("never filled: sword", matches(savedRule("Rule-New"), sword), false)
check("a good rule: sword", matches(savedRule("Rule-Good"), sword), true)
check("a good rule: plate", matches(savedRule("Rule-Good"), plate), false)

print(("%d of %d failed"):format(failed, total))
os.exit(failed == 0 and 0 or 1)
