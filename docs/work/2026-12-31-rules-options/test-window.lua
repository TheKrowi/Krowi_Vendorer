-- The options window's rows on the addon's real files and the real libraries; the game is a stand-in. How it draws is
-- looked at in the game. From the repo's root: lua51\lua.exe docs\work\2026-12-31-rules-options\test-window.lua
local failed, passed = 0, 0
local function Check(name, got, want)
    if got == want then passed = passed + 1 return end
    failed = failed + 1
    print(("FAIL  %s: got %s, want %s"):format(name, tostring(got), tostring(want)))
end
local function Nothing() end
local function ReadFile(path)
    local f = assert(io.open(path, "rb"), path)
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    return s
end
local function Manifest(path, files)
    files = files or {}
    local folder = path:match("^(.*/)") or ""
    for tag, _, file in ReadFile(path):gsub("<!%-%-.-%-%->", ""):gmatch("<(%a+)%s+file=([\"'])(.-)%2") do
        file = folder .. file:gsub("\\", "/")
        if tag == "Script" then files[#files + 1] = file elseif tag == "Include" then Manifest(file, files) end
    end
    return files
end
local function Stub()
    return setmetatable({}, { __index = function(t, k)
        if type(k) == "string" and k:match("^[A-Z]") then return function() return t end end
    end, __call = function(t) return t end })
end
local function names(...) local r = {} for i, name in ipairs({ ... }) do r[name] = i - 1 end return r end

-- bag: { { Id, Name, Type, SubType, Quality, Level, Slot, Bound, Price } }
local function Client(locale, saved, bag)
    local e = { Errors = {}, Opened = {}, Pending = {}, Said = {}, Events = {}, Bag = bag or {}, List = 0 }
    e._G = e
    setmetatable(e, { __index = function(_, k)
        if rawget(_G, k) ~= nil then return _G[k] end
        if type(k) == "string" and k:match("^[A-Z][A-Z0-9_]+$") and not k:match("^SLASH") and not k:match("^KROWI") and not k:match("^WOW_") and not k:match("^LE_") then return "<" .. k .. ">" end
    end })
    e.strmatch, e.strfind, e.format, e.strlower, e.gsub, e.strsub = string.match, string.find, string.format, string.lower, string.gsub, string.sub
    e.floor, e.ceil, e.min, e.max, e.sort, e.tinsert, e.tremove = math.floor, math.ceil, math.min, math.max, table.sort, table.insert, table.remove
    e.strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
    e.strjoin = function(sep, ...) local r = {} for i = 1, select("#", ...) do r[i] = tostring((select(i, ...))) end return table.concat(r, sep) end
    e.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
    e.tContains = function(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
    e.tInvert = function(t) local r = {} for k, v in pairs(t) do r[v] = k end return r end
    e.Mixin = function(o, ...) for i = 1, select("#", ...) do for k, v in pairs((select(i, ...))) do o[k] = v end end return o end
    e.time, e.random, e.debugstack, e.print = os.time, math.random, function() return "" end, function(s) e.Said[#e.Said + 1] = s end
    e.CreateFrame = function()
        local f = Stub()
        rawset(f, "RegisterEvent", function(_, event) e.Events[event] = f end)
        rawset(f, "SetScript", function(_, name, fn) rawset(f, "On" .. name, fn) end)
        return f
    end
    e.GetLocale = function() return locale end
    e.GetBuildInfo = function() return "12.1.7", "1", "", 120107 end
    e.NAME, e.STAT_AVERAGE_ITEM_LEVEL, e.DELETE = "Name", "Item Level", "Delete"
    e.WOW_PROJECT_MAINLINE, e.WOW_PROJECT_ID, e.WOW_PROJECT_CLASSIC, e.WOW_PROJECT_BURNING_CRUSADE_CLASSIC, e.WOW_PROJECT_MISTS_CLASSIC = 1, 1, 2, 5, 19
    e.GetRealmName, e.UnitName, e.UnitGUID = function() return "Realm" end, function() return "Name" end, function() return "Player-1" end
    e.UnitFullName, e.UnitClass, e.UnitFactionGroup, e.IsLoggedIn = function() return "Name", "Realm" end, function() return "Mage", "MAGE" end, function() return "Alliance" end, function() return true end
    e.UnitRace, e.GetCurrentRegion = function() return "Human", "Human" end, function() return 3 end
    e.UnitLevel = function() return 80 end
    e.UnitEffectiveLevel, e.GetInstanceInfo = e.UnitLevel, function() return nil, nil, 0 end
    e.C_AddOns = { IsAddOnLoaded = function() return false end, GetAddOnMetadata = function(_, field)
        return ({ ["X-Prefix"] = "KrowiV", ["X-Acronym"] = "KV", Title = "Vendorer", Version = "0.34", Author = "Krowi" })[field] or field end }
    e.Enum = setmetatable({
        ItemQuality = names("Poor", "Common", "Uncommon", "Rare", "Epic"), BagIndex = { Backpack = 0, ReagentBag = 0 },
        ItemClass = { Weapon = 2, Gem = 3, Armor = 4 }, ItemGemSubclass = { Artifactrelic = 11 },
        ItemArmorSubclass = names("Generic", "Cloth", "Leather", "Mail", "Plate", "Cosmetic", "Shield"),
        ItemWeaponSubclass = names("Axe1H", "Axe2H", "Bows", "Guns", "Mace1H", "Mace2H", "Polearm", "Sword1H", "Sword2H", "Warglaive", "Staff",
            "Bearclaw", "Catclaw", "Unarmed", "Generic", "Dagger", "Thrown", "Obsolete3", "Crossbow", "Wand", "Fishingpole"),
        InventoryType = { IndexNonEquipType = 0, IndexHeadType = 1, IndexNeckType = 2, IndexChestType = 5, IndexHandType = 10, IndexFingerType = 11,
            IndexCloakType = 16, IndexTabardType = 19, IndexRobeType = 20 }
    }, { __index = function() return setmetatable({}, { __index = function() return 0 end }) end })
    local classes = { [0] = "Consumable", [2] = "Weapon", [3] = "Gem", [4] = "Armor" }
    local slots = { [0] = "", [1] = "Head", [2] = "Neck", [5] = "Chest", [10] = "Hands", [11] = "Finger", [16] = "Back", [19] = "Tabard", [20] = "Chest" }
    local current
    e.ItemLocation = { CreateEmpty = function() return { SetBagAndSlot = function(_, _, slot) current = slot end } end }
    e.C_Item = {
        GetItemClassInfo = function(i) return i < 20 and (classes[i] or "Class" .. i) or nil end,
        GetItemSubClassInfo = function(i, j) return i > 1 and j < 7 and "Sub" .. i .. "-" .. j or nil end,
        GetItemInventorySlotInfo = function(slot) return slots[slot] end,
        IsBound = function() return e.Bag[current].Bound end, IsCosmeticItem = function() return false end,
        GetItemInfo = function(link)
            for _, item in ipairs(e.Bag) do
                if (item.Id == link or "link" .. item.Id == link) and not item.NoInfo then return item.Name, "", item.Quality, item.Level, 0, "", "", 1, "", 1, item.Price, item.Type, item.SubType, 0 end
            end
        end
    }
    e.C_Container = { GetContainerNumSlots = function() return #e.Bag + 1 end }
    e.Item = { CreateFromBagAndSlot = function(_, _, slot)
        local item = e.Bag[slot]
        return { IsItemEmpty = function() return not item end, IsItemDataCached = function() return not item.Loading end,
            ContinueOnItemLoad = function(_, f) item.Asked = (item.Asked or 0) + 1 item.Loaded = f if item.AtOnce then item.Loading = nil f(item.Id, true) end end,
            GetItemLink = function() return "link" .. item.Id end, GetItemID = function() return item.Id end, GetItemName = function() return item.Name end,
            GetItemIcon = function() return 1 end, GetItemQuality = function() return item.Quality end, GetInventoryType = function() return item.Slot end,
            GetItemQualityColor = function() return { r = 1, g = 1, b = 1 } end }
    end }
    e.C_Timer = { After = function(_, f) e.Pending[#e.Pending + 1] = f end }
    e.geterrorhandler = function() return function(m) e.Errors[#e.Errors + 1] = m end end
    e.CallErrorHandler = function(m) e.Errors[#e.Errors + 1] = m end
    e.UISpecialFrames, e.SlashCmdList, e.StaticPopupDialogs = {}, {}, {}
    e.Settings = { RegisterCanvasLayoutCategory = function(_, name) e.Category = name return {} end, RegisterAddOnCategory = Nothing }
    e.UIParent, e.GameTooltip, e.hooksecurefunc = Stub(), Stub(), Nothing
    e.KrowiV_AutoSellListFrame = { IsVisible = function() return true end, Update = function() e.List = e.List + 1 end }
    e.securecallfunction = function(f, ...) return f(...) end
    local anyColor = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1, colorStr = "ffffffff", hex = "|cffffffff", GenerateHexColor = function() return "ffffffff" end } end })
    e.QuestDifficultyColors, e.ITEM_QUALITY_COLORS, e.RAID_CLASS_COLORS, e.QuestDifficultyHighlightColors = anyColor, anyColor, anyColor, anyColor
    e.GetClassColor = function() return 1, 1, 1, "ffffffff" end
    e.GetFontInfo = function() return { color = anyColor[1] } end
    for name, value in pairs(saved or {}) do e[name] = value end

    local addonName, addon = "Krowi_Vendorer", {}
    local function Load(path)
        local chunk = assert(loadstring(ReadFile(path), "@" .. path))
        setfenv(chunk, e)
        chunk(addonName, addon)
    end
    for _, path in ipairs(Manifest("Libs/Files.xml")) do
        if not path:find("LibDBIcon") and not path:find("Krowi_Menu/") then
            if path:find("Libs/Libs.lua", 1, true) then
                -- The shared window: the library's own checks of the config, and a stand-in for what it draws
                local lib = e.KROWI_LIBMAN:GetLibrary("Krowi_Options_2")
                local create = lib.CreateWindow
                e.Lib = lib
                lib.CreateWindow = function(config)
                    e.Config = config
                    create(config)
                    return { Open = function(_, id)
                            e.Section = id
                            e.Opened[#e.Opened + 1] = id or "nil"
                            config.GetElements(id or "overview")
                            config.OnSectionShown(id or "overview")
                        end, IsShown = function() return e.Shown end, Refresh = Nothing,
                        GetFrame = function() return { Raise = Nothing, OnOptionChanged = function() e.Read = (e.Read or 0) + 1 end } end }
                end
            end
            Load(path)
        end
    end
    local real = e.LibStub
    e.LibStub = setmetatable({}, { __index = real, __call = function(_, name, silent)
        if name == "Krowi_PopupDialog_2" then return { ShowExternalLink = function(url) e.Link = url end } end
        return real(name, silent)
    end })
    for _, path in ipairs(Manifest("Localization/Files.xml")) do Load(path) end
    addon.GUI = {}
    Load("Globals.lua")
    for _, list in ipairs({ "Objects", "Settings", "Data", "Options" }) do
        for _, path in ipairs(Manifest(list .. "/Files.xml")) do
            if not path:find("AutoRepair") then Load(path) end
        end
    end
    addon.Icon = { Show = function() e.Icon = true end, Hide = function() e.Icon = false end }
    addon.Objects.ItemType.Load()
    addon.Settings.Migrations.Load()
    e.Addon = addon
    -- The page's rows and options now, as the window reads them
    function e.Rows(section) return e.Lib.Internal.Flatten(e.Config.GetElements(section)) end
    function e.Options(section)
        local options = {}
        for _, row in ipairs(e.Rows(section)) do
            if row.Option then options[#options + 1] = row.Option end
            if row.Remove then options[#options + 1] = row.Remove end
            if row.Kind == "TableRow" then
                for i = 1, #row.Columns do local cell = row.Cells[i] if type(cell) == "table" and cell.Option then options[#options + 1] = cell.Option end end
            end
        end
        return options
    end
    function e.Option(section, label, last)
        local found
        for _, option in ipairs(e.Options(section)) do if option:GetLabel() == label then found = option if not last then break end end end
        return found or error("no " .. label .. " in " .. section, 2)
    end
    function e.Text(section)
        local parts = {}
        for _, row in ipairs(e.Rows(section)) do
            parts[#parts + 1] = row.Text
            if row.Kind == "TableRow" then
                for i = 1, #row.Columns do
                    local cell = row.Cells[i]
                    if type(cell) == "string" then error("a text cell is a table, the window draws no plain text", 2) elseif cell and cell.Text then parts[#parts + 1] = cell.Text .. (cell.Tag and " [" .. cell.Tag .. "]" or "") .. (cell.Sub and " (" .. cell.Sub .. ")" or "") end
                end
            end
        end
        return table.concat(parts, "\n")
    end
    function e.Sub(section, text)
        for _, row in ipairs(e.Rows(section)) do if row.Kind == "Sub" and row.Text == text then return row end end
    end
    function e.Flush() local pending = e.Pending e.Pending = {} for _, f in ipairs(pending) do f() end end
    return e
end
local function Has(c, section, text) return c.Text(section):find(text, 1, true) ~= nil end
local function Copy(v) if type(v) ~= "table" then return v end local r = {} for k, x in pairs(v) do r[k] = Copy(x) end return r end

local bag = {
    { Id = 1, Name = "Broken Tooth", Type = 15, SubType = 0, Quality = 0, Level = 1, Slot = 0, Price = 5 },
    { Id = 2, Name = "Plate Helm", Type = 4, SubType = 4, Quality = 2, Level = 50, Slot = 1, Bound = true, Price = 5 },
    { Id = 3, Name = "Cloth Robe", Type = 4, SubType = 1, Quality = 3, Level = 90, Slot = 20, Bound = true, Price = 5 },
    { Id = 4, Name = "Keepsake", Type = 15, SubType = 0, Quality = 1, Level = 1, Slot = 0, Price = 0 },
}

-- [[ Every row, in each language ]] --
-- The German file has every English text, with the same {placeholders}
do
    local function Texts(language)
        local texts = {}
        for key, text in ReadFile("Localization/" .. language .. ".lua"):gmatch('\nL%["(.-)"%] = "(.-)"[\r\n]') do
            local names = {}
            for name in text:gmatch("{%a+}") do names[#names + 1] = name end
            table.sort(names)
            texts[key] = table.concat(names)
        end
        return texts
    end
    local english, german = Texts("enUS"), Texts("deDE")
    for key, placeholders in pairs(english) do Check("German text " .. key, german[key], placeholders) end
    for key in pairs(german) do Check("English text " .. key, english[key] ~= nil, true) end
end

for _, locale in ipairs({ "enUS", "deDE", "frFR" }) do
    local c = Client(locale, nil, bag)
    local a = c.Addon
    local mine = a.Data.Rules.Add()
    local function Every(where, id)
        local ids = {}
        for _, option in ipairs(c.Options(id)) do
            local label, description = option:GetLabel(), option:GetDescription()
            Check(where .. " " .. tostring(option.Id) .. " id, once", type(option.Id) == "string" and not ids[option.Id], true)
            ids[option.Id] = true
            Check(where .. " " .. option.Id .. " name", type(label) == "string" and label ~= "" and not label:find(" Desc$"), true)
            Check(where .. " " .. option.Id .. " explanation", type(description) == "string" and (description ~= "" or option.Id:find("^Part") ~= nil) and not description:find(" Desc$"), true)
            option:IsHidden() option:IsDisabled() option:GetNeedsReload() option:GetButtonText()
            Check(where .. " " .. option.Id .. " at its default", option:IsChanged(), false)
            if option.Type == "select" then
                local found = option.Placeholder ~= nil and option:Get() == nil
                for _, pair in ipairs(option:GetValues()) do
                    Check(where .. " " .. option.Id .. " choice text", type(pair[2]), "string")
                    found = found or pair[1] == option:Get()
                end
                Check(where .. " " .. option.Id .. " value is a choice", found, true)
            end
        end
        for _, row in ipairs(c.Rows(id)) do
            if row.Kind == "TableHeader" then
                local width = 0
                for _, column in ipairs(row.Columns) do width = width + column.Width end
                Check(where .. " table fits", width <= 611, true)
            end
        end
    end
    for _, group in ipairs(c.Config.Groups) do
        Check(locale .. " group", type(group.Name), "string")
        for _, id in ipairs(group.Sections) do
            Every(locale .. " " .. id, id)
            Check(locale .. " " .. id .. " help", (c.Config.GetHelp(id).Blocks[1].Text or ""):find("^Section") == nil, true)
            Check(locale .. " " .. id .. " nothing changed", c.Config.ChangedCount(id), 0)
        end
    end
    a.Objects.AutoSellRule.AddItemType(mine, 4).SubTypes = {}
    for kind = 1, 4 do a.Objects.AutoSellRule.AddCondition(mine, kind) end
    a.Options.Window.OpenRule("rules", mine)
    Every(locale .. " a rule", "rules")
    for _, preset in ipairs(a.Data.Rules.GetPresets()) do
        a.Options.Window.OpenRule("presets", preset)
        Every(locale .. " " .. preset.Id, "presets")
    end
    c.Config.GetElements("overview")
    Check(locale .. " errors", table.concat(c.Errors, "\n"), "") -- Also a text that is not in enUS.lua
    Check(locale .. " Settings page", c.Category, "Vendorer")
end

-- [[ A rule from start to end ]] --
local c = Client("enUS", nil, bag)
local rules, sv = c.Addon.Data.Rules, function() return c.KrowiV_SavedData end
Check("no rules yet", Has(c, "rules", "no rules of your own"), true)
c.Option("rules", "Add New Rule"):Set()
local rule = sv().SellRules[1]
Check("a new rule opens", tostring(rule.IsEnabled) .. c.Section .. tostring(Has(c, "rules", "« Back")), "truerulestrue")
Check("empty, said so", Has(c, "rules", "This rule is empty"), true)
c.Option("rules", "Name"):Set("  ")
Check("an empty name is refused", rule.Name, "New Rule")
c.Option("rules", "Name"):Set(" Plate ")
Check("its name", rule.Name, "Plate")
c.Option("rules", "Add Item Type"):Set()
Check("no type: a problem", Has(c, "rules", "No item type selected"), true)
c.Option("rules", "Item Type"):Set(4)
Check("the whole type", Has(c, "rules", "Plate Helm") and Has(c, "rules", "Cloth Robe") and not Has(c, "rules", "Broken Tooth"), true)
c.Option("rules", "Only Some Sub Types"):Set(true)
Check("no sub type: a problem, nothing matches", Has(c, "rules", "At least one item sub type") and Has(c, "rules", "Nothing in your bags matches"), true)
c.Option("rules", "Sub4-4"):Set(true)
Check("in words", Has(c, "rules", "Sells any Armor (Sub4-4).|r"), true)
Check("one sub type", Has(c, "rules", "Plate Helm") and not Has(c, "rules", "Cloth Robe"), true)
for _, member in ipairs(c.Sub("rules", "Sub Types").Members) do member:Set(true) end
Check("All", Has(c, "rules", "Cloth Robe"), true)
c.Option("rules", "Item Type"):Set(2)
Check("another type drops the sub types", rule.ItemTypes[1].SubTypes, nil)
c.Option("rules", "Only Some Sub Types"):Set(true)
Check("and has its own", c.Sub("rules", "Sub Types").Members[1]:GetLabel(), "Sub2-0")
c.Option("rules", "Item Type"):Set(4)
Check("back at the first type its sub types are back", rule.ItemTypes[1].SubTypes[4] and rule.ItemTypes[1].SubTypes[1], true)
c.Option("rules", "Item Type"):Set(2)
Check("those of the second too", next(rule.ItemTypes[1].SubTypes), nil)
c.Option("rules", "Item Type"):Set(4)
c.Option("rules", "Add Condition"):Set()
c.Option("rules", "Condition"):Set(1)
c.Option("rules", "Comparison"):Set(1)
Check("no number: a problem", Has(c, "rules", "No item level value"), true)
c.Option("rules", "Item Level"):Set("abc")
Check("text is no item level", rule.Conditions[1].Value, nil)
c.Option("rules", "Item Level"):Set("80")
Check("with a condition", Has(c, "rules", "Sells any Armor ") and Has(c, "rules", " or Sub4-6) that is below item level 80.|r"), true)
Check("below 80", Has(c, "rules", "Plate Helm") and not Has(c, "rules", "Cloth Robe"), true)
c.Option("rules", "Condition"):Set(4)
Check("another kind keeps nothing", tostring(rule.Conditions[1].Value) .. tostring(rule.Conditions[1].Operator), "nilnil")
c.Option("rules", "Condition"):Set(1)
Check("back at item level, its number is back", rule.Conditions[1].Operator .. " " .. rule.Conditions[1].Value, "1 80")
c.Option("rules", "Condition"):Set(4)
local named = true
for _, member in ipairs(c.Sub("rules", "Item Slots").Members) do named = named and not member:GetLabel():find("^Index") end
Check("a slot the game has no name for is no choice", named, true)
c.Option("rules", "Chest"):Set(true)
Check("both chest slots at once", tostring(rule.Conditions[1].InventoryTypes[5]) .. tostring(rule.Conditions[1].InventoryTypes[20]), "truetrue")
c.Option("rules", "Chest"):Set(false)
Check("only what is chosen is saved", next(rule.Conditions[1].InventoryTypes), nil)
c.Option("rules", "Remove This Condition"):Set()
Check("no condition left", rule.Conditions, nil)
c.Option("rules", "Remove This Item Type"):Set()
Check("no item type left", rule.ItemTypes, nil)
c.Flush()
Check("the sell list follows, once", c.List, 1)

-- [[ A keystone, which the game tells nothing about ]] --
c.Bag[#c.Bag + 1] = { Id = 11, Name = "Keystone", Quality = 4, Slot = 0, NoInfo = true }
c.Events.BAG_UPDATE_DELAYED.OnOnEvent()
c.Option("rules", "Add Condition"):Set()
c.Option("rules", "Condition"):Set(1)
c.Option("rules", "Comparison"):Set(1)
c.Option("rules", "Item Level"):Set("80")
Check("a keystone has no item level, the page opens", Has(c, "rules", "Plate Helm") and not Has(c, "rules", "Keystone"), true)
Check("the preview too", Has(c, "preview", "Plate Helm") and not Has(c, "preview", "Keystone"), true)
c.Bag[#c.Bag] = nil
c.Events.BAG_UPDATE_DELAYED.OnOnEvent()

-- [[ A converted rule with one of the two slots named Chest ]] --
c.Option("rules", "Condition"):Set(4)
rule.Conditions[1].InventoryTypes[20] = true
Check("one slot of two with a name", Has(c, "rules", "that has item slot Chest.|r"), true)
for _, slot in ipairs({ 0, 1, 2, 10, 11, 19 }) do rule.Conditions[1].InventoryTypes[slot] = true end
Check("it is no exception", Has(c, "rules", "any except Back"), true)
c.Option("rules", "Remove This Condition"):Set()
c.Option("rules", "Add Condition"):Set()
c.Option("rules", "Condition"):Set(4)
rule.Conditions[1].InventoryTypes[0] = true
Check("one chosen before still shows", Has(c, "rules", "IndexNonEquipType"), true)
c.Option("rules", "Remove This Condition"):Set()
c.Flush()

-- [[ The switches, the list and back ]] --
local choice = c.Option("rules", "On for This Character")
choice:Set("Off")
Check("off here", tostring(rules.IsOnHere(rule)) .. choice:Get(), "falseOff")
choice:Set("On")
Check("On stays a choice of its own", choice:Get() .. tostring(rules.GetCharacterSwitch(rule)), "Ontrue")
choice:Set("Account")
Check("the account's again", tostring(rules.GetCharacterSwitch(rule)) .. choice:Get(), "nilAccount")
c.Shown = true
c.Config.OnSectionShown("rules")
Check("the section picked again shows the list", Has(c, "rules", "My Rules"), true)
c.Flush()
Check("and the window reads it", c.Read, 1)
Check("red in the list", Has(c, "rules", "Plate (Empty)"), true)
local check = c.Option("rules", "On for This Character")
check:Set(false)
Check("the check box", tostring(rules.GetCharacterSwitch(rule)), "false")
check:Set(true)
Check("back at the account's", tostring(rules.GetCharacterSwitch(rule)), "nil")
Check("Defaults leaves own rules alone", c.Config.ChangedCount("rules"), 0)
local delete = c.Option("rules", "Delete Rule")
Check("asks first", delete:Confirm(), "Delete the rule Plate?")
delete:Set()
Check("deleted", #sv().SellRules, 0)

-- [[ Presets ]] --
Check("the presets", Has(c, "presets", "Junk\nArtifact Relic\nUnusable Equipment"), true)
c.Option("presets", "On for the Account"):Set(true)
Check("a preset on: one changed", c.Config.ChangedCount("presets") .. tostring(sv().PresetSwitches.Junk), "1true")
c.Option("presets", "On for This Character"):Set(false)
Check("two changed", c.Config.ChangedCount("presets"), 2)
c.Addon.Options.Window.OpenRule("presets", rules.Get("UnusableEquipment"))
Check("still two changed, on the page of another", c.Config.ChangedCount("presets"), 2)
c.Config.ResetSection("presets")
c.Addon.Options.Window.OpenRule("presets", nil)
Check("Defaults", c.Config.ChangedCount("presets") .. tostring(next(sv().PresetSwitches)) .. tostring(next(sv().CharacterList)), "0nilnil")
c.Option("presets", "Open Rule", true):Set()
Check("Unusable Equipment in words", c.Text("presets"):match("Item Slot: ([^\n]+)"), "any except Back")
Check("its matches", Has(c, "presets", "Plate Helm") and not Has(c, "presets", "Cloth Robe"), true)
c.Option("presets", "Copy to My Rules"):Set()
Check("the copy opens", c.Section .. sv().SellRules[1].Name, "rulesUnusable Equipment (Mage)")
Check("and matches the same", Has(c, "rules", "Plate Helm") and not Has(c, "rules", "Cloth Robe"), true)

-- [[ Sell preview ]] --
rules.Remove(sv().SellRules[1])
Check("the preview", Has(c, "preview", "Plate Helm\nUnusable Equipment") and not Has(c, "preview", "Broken"), true)
c.Read = 0
c.Addon.SavedVariables.SavedData.SetJunk(4, true)
c.Flush()
Check("the junk list, no price, followed", tostring(Has(c, "preview", "Keepsake\nJunk List")) .. c.Read, "true1")
Check("no price stands apart, below", c.Text("preview"):find("Plate Helm.*No Vendor Price.*Keepsake") ~= nil, true)
c.Addon.SavedVariables.SavedData.SetIgnored(2, true)
Check("an ignored item is not in it", Has(c, "preview", "Plate Helm"), false)
c.Addon.Options.Window.OpenRule("presets", rules.Get("UnusableEquipment"))
Check("but marked at the rule", Has(c, "presets", "Plate Helm [Ignored]"), true)
c.Bag[#c.Bag + 1] = { Id = 9, Name = "Plate Boots", Type = 4, SubType = 4, Quality = 2, Level = 50, Slot = 1, Bound = true, Price = 5, Loading = true }
c.Events.BAG_UPDATE_DELAYED.OnOnEvent()
Check("an item still loading waits", Has(c, "preview", "Boots"), false)
c.Bag[#c.Bag].Loaded(9, false)
Check("one that cannot load is not asked for again", tostring(Has(c, "preview", "Boots")) .. c.Bag[#c.Bag].Asked, "false1")
c.Bag[#c.Bag].Loading = nil
c.Bag[#c.Bag].Loaded(9, true)
Check("and comes", Has(c, "preview", "Plate Boots"), true)
table.insert(c.Bag, 1, { Id = 10, Name = "Plate Belt", Type = 4, SubType = 4, Quality = 2, Level = 50, Slot = 1, Bound = true, Price = 5, Loading = true, AtOnce = true })
c.Events.BAG_UPDATE_DELAYED.OnOnEvent()
Check("one that loads at once keeps the others", Has(c, "preview", "Plate Boots"), true)
Check("and is there at the next look", Has(c, "preview", "Plate Belt"), true)
table.remove(c.Bag, 1)
c.Bag[#c.Bag] = nil

-- [[ The other settings ]] --
c.Option("minimap", "Show Minimap Icon"):Set(true)
Check("the icon shows", c.Icon, true)
Check("the item data waits for more detail", c.Option("messages", "Show Item Data in Tooltips"):IsDisabled(), true)
c.Option("messages", "Detail in Tooltips"):Set(4)
Check("saved", c.KrowiV_Settings.Account["autoSell.tooltipDetail"], 4)
Check("no longer", c.Option("messages", "Show Item Data in Tooltips"):IsDisabled(), false)
c.Option("repair", "Repair Automatically"):Set(false)
Check("what hangs under it is off", c.Option("repair", "Use Guild Funds First"):IsDisabled(), true)
for _, id in ipairs({ "messages", "repair", "minimap" }) do c.Config.ResetSection(id) end
Check("all back", tostring(next(c.KrowiV_Settings.Account)) .. tostring(c.Icon), "nilfalse")
c.Addon.Options:Open()
Check("opens where it was", c.Opened[#c.Opened], "nil")
Check("errors", table.concat(c.Errors, "\n"), "")

-- [[ On hold ]] --
c = Client("enUS", { KrowiV_SavedData = { Version = 9 }, KrowiV_Settings = { Version = 2 } }, bag)
for _, id in ipairs({ "rules", "presets", "preview" }) do Check(id .. " says why", Has(c, id, "saved by a newer version") and #c.Options(id) == 0, true) end
Check("in the chat too", #c.Said, 1)

print(passed .. " of " .. passed + failed .. " passed")
os.exit(failed == 0 and 0 or 1)