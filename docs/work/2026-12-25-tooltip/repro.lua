-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-25-tooltip\repro.lua
-- Loads the real ItemTooltip.lua, AutoSell.lua and CriteriaType.lua on small stand-ins for the game. Exits 1 on a failure.
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'")
end
string.SetColorLightGreen = function(s) return s end
string.SetColorLightRed = function(s) return s end

-- classId, subclassId, quality, inventoryType of the hovered item; details 1 None .. 4 Detailed
local function Hover(o)
    local lines, calls, writes = {}, {}, {}
    local callback, onUpdate
    local own = { shown = false, points = {} }
    local location = { IsBagAndSlot = function() return not o.equipped end, GetBagAndSlot = function() return 0, 1 end }
    -- GameTooltip: reading is allowed, anything else is recorded
    local state = { shown = true, data = nil, bottom = o.bottom or 500 }
    local reads = {
        IsShown = function() return state.shown end, GetPrimaryTooltipData = function() return state.data end,
        GetRect = function() return o.left or 500, state.bottom, 200, o.height or 100 end, GetScale = function() return 1 end,
    }
    local tip = setmetatable({}, {
        __index = function(_, key) return reads[key] or function() calls[#calls + 1] = key end end,
        __newindex = function(_, key) writes[#writes + 1] = key end })
    -- The addon's own tooltip
    local ownTip = {
        SetOwner = function() lines = {} own.shown = false own.points = {} end,
        AddLine = function(_, text) lines[#lines + 1] = tostring(text) end,
        AddDoubleLine = function(_, text) lines[#lines + 1] = tostring(text) end,
        Show = function() own.shown = true end, Hide = function() own.shown = false end,
        GetHeight = function() return 60 end, GetEffectiveScale = function() return 1 end, SetScale = function() end,
        ClearAllPoints = function() own.points = {} end, SetPoint = function(_, point) own.points[#own.points + 1] = point end,
        HookScript = function(_, script, f) assert(script == "OnUpdate") onUpdate = f end,
    }
    local enum = setmetatable({}, { __index = function(t, k) local v = setmetatable({}, { __index = function(_, n) return n end }) rawset(t, k, v) return v end })
    local function Enum2(names) local t = {} for i, n in ipairs(names) do t[n] = i end return t end
    local saved = { Rules = o.rules or {}, IgnoredItems = o.ignored or {}, JunkItems = o.junk or {} }
    local env = {
        CreateFrame = function() return ownTip end, UIParent = { GetEffectiveScale = function() return 1 end, GetHeight = function() return 768 end, GetWidth = function() return 1365 end }, issecretvalue = function() return false end,
        Enum = enum, GameTooltip = tip, KrowiV_SavedData = saved, UNKNOWN = "Unknown", tinsert = table.insert,
        GameTooltip_AddBlankLinesToTooltip = function() calls[#calls + 1] = "Blizzard function" end,
        canaccesstable = function() return not o.secretTable end,
        canaccessvalue = function(v) return type(v) == "table" or not o.secretGuid end,
        ItemLocation = { CreateEmpty = function() return { SetBagAndSlot = function() end } end },
        Item = { CreateFromBagAndSlot = function() return { GetItemLink = function() return "link" end } end },
        TooltipDataProcessor = { AddTooltipPostCall = function(_, f) callback = f end },
        C_Item = {
            GetItemLocation = function() calls[#calls + 1] = "GetItemLocation" return not o.nowhere and location or nil end,
            GetItemInfoInstant = function() return 7 end,
            IsBound = function() return true end,
            GetItemInfo = function() if o.noInfo then return end return "n", "link", 1, 10, 1, "t", "s", 1, "e", 1, 5, o.class or 2, o.sub or 0, 1 end,
        },
    }
    local addon = {
        L = setmetatable({ TAB = "" }, { __index = function(_, k) return k end }),
        Data = {}, GUI = {}, Util = { Enum2 = Enum2 }, Metadata = { Title = "Krowi's Vendorer" },
        IsDragonflightRetail = false, -- major version 12
        Options = { db = { profile = { AutoSell = { TooltipDetails = o.details or 2 }, Debug = { TooltipShowItemInfo = o.debug or false } } } },
        Objects = {
            ItemType = { List = { [2] = "Weapon" }, SubTypeList = { [2] = { [0] = "Axe" } } },
            ItemQuality = { List = { [1] = "Common" } }, InventoryType = { List = { [1] = "Head" } },
            EqualityOperator = { List = { "<" }, Func = { function(a, b) return a < b end } },
            AutoSellRule = { IsEmpty = function(rule) return not rule.ItemTypes and not rule.Conditions end, TooltipDetails = { Enum = Enum2({ "None", "Basic", "Rules", "Detailed" }) } },
        },
        GetCurrentCharacter = function() return { Rules = {} } end,
        GetItemInfo = function() return { Bag = 0, Slot = 1, Link = "link", ItemLevel = 10, ItemTypeId = o.class or 2, ItemSubTypeId = o.sub or 0, Quality = o.quality or 1, InventoryType = o.inv or 1 } end,
    }
    for _, path in ipairs({ "Objects/CriteriaType.lua", "Data/AutoSell.lua", "GUI/ItemTooltip/ItemTooltip.lua" }) do
        local f = assert(io.open(path, "rb"))
        local chunk = assert(loadstring(f:read("*a"), "@" .. path))
        f:close()
        setfenv(chunk, setmetatable(env, { __index = _G }))
        chunk("x", addon)
    end
    addon.GUI.ItemTooltip.Load()
    if not callback then return "not registered", "", "" end
    local data = { guid = not o.noGuid and "Item-1" or nil }
    state.data = o.appended and {} or data
    local ok, err = pcall(callback, o.otherTooltip and {} or tip, data)
    if o.after then o.after(state, onUpdate, callback, tip) end
    local other = {}
    for _, c in ipairs(calls) do if c ~= "GetItemLocation" then other[#other + 1] = c end end
    for _, w in ipairs(writes) do other[#other + 1] = "write " .. w end
    return not ok and "error: " .. tostring(err) or own.shown and table.concat(lines, "|") or "", table.concat(other, " "), table.concat(calls, " "), table.concat(own.points, " ")
end
local yes, no = "Krowi's Vendorer||T136814:0|t This item is junk", "Krowi's Vendorer||T136813:0|t This item is not junk"
local rule = { Name = "R", QuickItemTypes = { [2] = { [0] = true } }, Conditions = { { CriteriaType = 3, Qualities = { [1] = true } } } }
Check("a rule matches", Hover({ rules = { rule } }), yes)
Check("no rule matches", Hover({}), no)
Check("junk list, no rule", Hover({ junk = { [7] = true } }), yes)
Check("ignore list wins over a rule", Hover({ rules = { rule }, ignored = { [7] = true } }), no)
Check("ignore list wins over the junk list", Hover({ junk = { [7] = true }, ignored = { [7] = true } }), no)
Check("a disabled rule", Hover({ rules = { { Name = "D", IsDisabled = true } } }), no)
Check("details None", Hover({ rules = { rule }, details = 1 }), "")
Check("details Rules", Hover({ rules = { rule }, details = 3 }), yes .. "||T136814:0|t R")
Check("details Rules, junk list", Hover({ junk = { [7] = true }, details = 3 }), yes .. "||T136814:0|t Junk List")
Check("details Rules, ignore list", Hover({ ignored = { [7] = true }, details = 3 }), no .. "||T136813:0|t Ignore List")
Check("details Detailed", Hover({ rules = { rule }, details = 4 }), yes .. "||T136814:0|t R||T136814:0|t Type is Weapon||T136814:0|t Sub-type is Axe||T136814:0|t Quality is Common")
local unknown = { Name = "U", QuickItemTypes = { [99] = true }, Conditions = { { CriteriaType = 3, Qualities = {} }, { CriteriaType = 4, InventoryTypes = {} } } }
Check("types the game has no name for", Hover({ rules = { unknown }, class = 99, sub = 5, quality = 88, inv = 88, details = 4 }),
    no .. "||T136813:0|t U||T136814:0|t Type is Unknown||T136814:0|t Sub-type is Unknown||T136813:0|t Quality is Unknown||T136813:0|t Inventory type is Unknown")
Check("worn item", Hover({ equipped = true }), "")
Check("item nowhere", Hover({ nowhere = true }), "")
Check("link without a guid", Hover({ noGuid = true }), "")
Check("another tooltip", Hover({ otherTooltip = true }), "")
Check("no item info (keystone)", Hover({ noInfo = true }), "")
Check("secret data: no line, no item call", (select(3, Hover({ secretTable = true }))), "")
Check("secret guid: no line, no item call", (select(3, Hover({ secretGuid = true }))), "")
for details = 1, 4 do
    Check("details " .. details .. ", GameTooltip is only read", (select(2, Hover({ rules = { rule }, details = details, debug = true }))), "")
end
-- The box follows GameTooltip
Check("room below", (select(4, Hover({}))), "TOPLEFT")
Check("no room below", (select(4, Hover({ bottom = 20 }))), "BOTTOMLEFT")
Check("no room below or above, tooltip on the right", (select(4, Hover({ bottom = 20, height = 700, left = 1000 }))), "BOTTOMRIGHT")
Check("no room below or above, tooltip on the left", (select(4, Hover({ bottom = 20, height = 700, left = 100 }))), "BOTTOMLEFT")
Check("holds on to nothing once hidden", (select(4, Hover({ after = function(s, update) s.shown = false update() end }))), "")
Check("an item appended to another tooltip", Hover({ appended = true }), "")
Check("stays while the item shows", Hover({ after = function(_, update) update() update() end }), no)
Check("goes when GameTooltip hides", Hover({ after = function(s, update) s.shown = false update() end }), "")
Check("goes when GameTooltip shows something else", Hover({ after = function(s, update) s.data = {} update() end }), "")
Check("goes when GameTooltip shows plain text", Hover({ after = function(s, update) s.data = nil update() end }), "")
Check("a refresh shows the lines once", Hover({ after = function(s, update, callback, tip) s.data = { guid = "Item-1" } callback(tip, s.data) update() end }), no)
os.exit(failed == 0 and 0 or 1)