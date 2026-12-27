-- Runs the addon's real rule and list code on small stand-ins for the game. Exits 1 on a failure.
-- From the repo's root: & "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-27-good-gear-sold\repro.lua
local root = arg[1] and arg[1] .. "/" or ""
local failed, total = 0, 0
local function check(name, got, want)
    total = total + 1
    if got ~= want then failed = failed + 1 end
    print((got == want and "PASS  " or "FAIL  ") .. name .. (got == want and "" or "  (got " .. tostring(got) .. ", want " .. tostring(want) .. ")"))
end

-- [[ The game ]] --
tinsert, UNKNOWN = table.insert, "?"
function tDeleteItem(t, item) for i = #t, 1, -1 do if t[i] == item then table.remove(t, i) end end end
local level, effectiveLevel, difficulty = 90, 90, 0
function UnitLevel() return level end
function UnitEffectiveLevel() return effectiveLevel end
function GetInstanceInfo() return "", "party", difficulty end
local nothing = function() end
local stub = setmetatable({}, { __index = function() return nothing end })
ItemLocation = { CreateEmpty = function() return { SetBagAndSlot = nothing } end }
C_Item = { IsBound = function() return true end, GetItemInfoInstant = function(link) return tonumber(link:match("%d+")) end }
C_Container = { GetContainerItemInfo = function(_, slot) return { hyperlink = "item:" .. slot } end }
ScrollUtil, CreateAnchor, CreateScrollBoxListLinearView = stub, nothing, function() return stub end
function CreateDataProvider()
    local p = { rows = {} }
    function p:SetSortComparator(f) self.sorter = f end
    function p:Sort() table.sort(self.rows, self.sorter) end
    function p:GetCollection() return self.rows end
    function p:Insert(row) tinsert(self.rows, row) end
    function p:InsertTable(rows) for _, row in ipairs(rows) do tinsert(self.rows, row) end self:Sort() end
    function p:FindIndex(row) for i, r in ipairs(self.rows) do if r == row then return i end end end
    function p:RemoveIndex(i) table.remove(self.rows, i) end
    function p:Flush() self.rows = {} end
    return p
end
StaticPopupDialogs = {}

local addon = {
    L = setmetatable({}, { __index = function(_, k) return k end }), Data = {}, Objects = {}, GUI = {},
    Util = { Enum2 = function(l) local r = {} for i, v in ipairs(l) do r[v] = i end return r end }
}
Enum = setmetatable({}, { __index = function(t, k) local v = setmetatable({}, { __index = function() return 0 end }) rawset(t, k, v) return v end })
addon.Objects.ItemQuality, addon.Objects.InventoryType, addon.Objects.ItemType = { List = {} }, { List = {} }, { List = {}, SubTypeList = {} }
local function load(file) assert(loadfile(root .. file .. ".lua"))("Krowi_Vendorer", addon) end
load("Objects/DualItemListSide") load("Objects/EqualityOperator") load("Objects/CriteriaType") load("Objects/AutoSellRule") load("Data/AutoSell")

-- [[ Rules on the item level ]] --
local criteria = addon.Objects.CriteriaType.Enum
local function rule(operator, value)
    return { Name = "R", Conditions = { { CriteriaType = criteria.ItemLevel, Operator = operator, Value = value } } }
end
local function item(itemLevel) return { ItemTypeId = 4, ItemSubTypeId = 4, ItemLevel = itemLevel, Quality = 4, InventoryType = 1, Bag = 0, Slot = 1 } end
local function matches(r, info)
    local list = addon.Data.AutoSell.CheckRule(r, info)
    local tip, lines = addon.Data.AutoSell.CheckRuleWithFeedback(r, info)
    if list ~= tip then return "differs" end
    return list, lines[1][2]
end
local names = { "<", "<=", "==", ">=", ">" }
local function run(where, expected)
    -- a level of 100, against 50, 100 and 300
    for operator = 1, 5 do
        for i, value in ipairs { 50, 100, 300 } do
            check(where .. ": 100 " .. names[operator] .. " " .. value, matches(rule(operator, value), item(100)), expected[operator][i])
        end
    end
end
local plain = { { false, false, true }, { false, true, true }, { false, true, false }, { true, true, false }, { true, false, false } }
local none = { false, false, false }
local scaled = { none, none, none, plain[4], plain[5] }

run("own level", plain)
for _, id in ipairs { 24, 33, 151 } do difficulty = id run("Timewalking " .. id, scaled) end
difficulty = 1 run("a normal dungeon", plain)
difficulty, effectiveLevel = 0, 60 run("Party Sync", scaled)
local _, text = matches(rule(1, 300), item(100))
check("the tooltip says why", text:find("Never met while scaled down", 1, true) ~= nil, true)
_, text = matches(rule(5, 50), item(100))
check("not for a lower limit", text:find("Never met while scaled down", 1, true) == nil, true)
check("a rule without an item level", matches({ Name = "S", Conditions = { { CriteriaType = criteria.Soulbound } } }, item(100)), true)
effectiveLevel = 90
_, text = matches(rule(1, 300), item(100))
check("not at the own level", text:find("Never met while scaled down", 1, true) == nil, true)

-- [[ Two of an item on a list ]] --
load("GUI/ScrollableList/ScrollableListMixin") load("GUI/ItemList/ItemListFrame")
local function wrapper(file, mixin) load(file) return _G[mixin] end
local single = wrapper("GUI/SingleItemListFrame/SingleItemListFrameMixin", "KrowiV_SingleItemListFrameMixin")
local dual = wrapper("GUI/DualItemListFrame/DualItemListFrameMixin", "KrowiV_DualItemListFrameMixin")
local embeddedDual = wrapper("GUI/DualItemList/DualItemListMixin", "KrowiV_DualItemListMixin")
load("GUI/AutoSellListFrame/AutoSellListFrameMixin")
local function mix(...) local t = {} for _, m in ipairs { ... } do for k, v in pairs(m) do t[k] = v end end return t end
local function newList()
    local list, text = mix(KrowiV_ScrollableListMixin), ""
    list.SearchBox = { GetText = function() return text end }
    list.Search = function(_, s) text = s list:ApplySearch() end
    list:OnLoad()
    return list
end
local function fill(list) for _, r in ipairs { { 1, "Sword" }, { 2, "Shield" }, { 1, "Sword" }, { 1, "Sword" } } do list:AppendListItem("item:" .. r[1], nil, nil, r[2], nil, 0, r[1], true) end end
local function names_(list) local t = {} for _, r in ipairs(list:GetItems()) do t[#t + 1] = r.Name end return table.concat(t, ",") end
local function rowOf(list, name) for _, r in ipairs(list.Items) do if r.Name == name then return { ElementData = r } end end end

local list = newList()
local sell = mix(single, KrowiV_AutoSellListFrameMixin)
sell.EmbeddedItemList = list
for _, k in ipairs { "SetScript", "RegisterEvent", "SetTitle", "SetIcon", "SetListInfo", "ClearAllPoints", "SetParent", "SetPoint", "Show", "IsShown" } do sell[k] = nothing end
local button = { SetText = nothing, SetScript = nothing, Show = nothing }
sell.Button1, sell.Button2, FrameTemplate_SetAtticHeight = button, button, nothing
sell:OnLoad()
sell:ShowWithMerchantFrame()
KrowiV_EmbeddedIgnoreListFrame, KrowiV_EmbeddedJunkListFrame = { Update = nothing }, { Update = nothing }
KrowiV_SavedData = { IgnoredItems = {}, JunkItems = {} }
fill(list)
list.ListItemsOnClick(rowOf(list, "Sword"), "RightButton")
check("ignoring takes every row of the item off the sell list", names_(list), "Shield")
check("and it is on the ignore list", KrowiV_SavedData.IgnoredItems[1], true)
list:ClearListItems() fill(list)
list:Search("shield")
list.ListItemsOnClick(rowOf(list, "Shield"), "RightButton")
list:Search("")
check("the other items stay, also after a search", names_(list), "Sword,Sword,Sword")

for name, make in pairs {
    embedded = function(l, r) return mix(embeddedDual, { LeftList = l, RightList = r }) end,
    window = function(l, r) return mix(dual, { EmbeddedItemList = { LeftList = l, RightList = r } }) end
} do
    local left, right = newList(), newList()
    fill(left)
    addon.GUI.ItemListFrame.LeftItemOnClick(rowOf(left, "Sword"), make(left, right))
    check(name .. " list: every row goes from the left", names_(left), "Shield")
    check(name .. " list: one row comes on the right", names_(right), "Sword")
end

print(failed .. " of " .. total .. " failed")
os.exit(failed == 0 and 0 or 1)