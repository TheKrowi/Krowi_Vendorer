-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-23-review-fixes\repro.lua
-- Loads the real files on small stand-ins for the game; each check failed before its fix. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Env()
    local e = { timers = {}, now = 0 }
    e.C_Timer = { After = function(s, f) table.insert(e.timers, { e.now + s, f }) end }
    function e.Run(untilTime, hook)
        while true do
            table.sort(e.timers, function(a, b) return a[1] < b[1] end)
            local t = e.timers[1]
            if not t or t[1] > untilTime then break end
            table.remove(e.timers, 1)
            e.now = t[1]
            if hook then hook(e.now) end
            t[2]()
        end
    end
    e._G = e
    return setmetatable(e, { __index = _G })
end
local function Load(path, env, addon)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    local chunk = assert(loadstring(s, "@" .. path))
    setfenv(chunk, env)
    chunk("x", addon)
end
local function Nothing() end
local L = setmetatable({}, { __index = function(_, k) return k end })
string.K_ReplaceVars = function(s) return s end
local function Vendor(closeAt, max, clickClosed, latency, sameItem)
    local e = Env()
    e.print = Nothing
    local open, sold, usedClosed, onClick = true, 0, 0, nil
    local bags, items = {}, {}
    for i = 1, 20 do
        local link = "link" .. (sameItem and 1 or i)
        bags[i] = link
        items[i] = { Bag = 0, Slot = i, Link = link, IsSellable = true, Name = "n" }
    end
    e.StaticPopupDialogs, e.StaticPopup_Show, e.FrameTemplate_SetAtticHeight = {}, Nothing, Nothing
    e.CursorHasItem = function() return false end
    e.MerchantFrame = { IsShown = function() return open end }
    local picked, deleted
    e.DeleteCursorItem = function() deleted = picked end
    e.C_Container = {
        GetContainerItemInfo = function(_, s) return bags[s] and { hyperlink = bags[s] } end,
        PickupContainerItem = function(_, s) picked = bags[s] end,
        UseContainerItem = function(_, s)
            if not open then usedClosed = usedClosed + 1 return end
            e.C_Timer.After(latency or 0.1, function() if bags[s] then bags[s] = nil sold = sold + 1 end end)
        end }
    local addon = { Data = { AutoSell = {} }, L = L, Util = { DelayFunction = Nothing },
        Options = { db = { profile = { AutoSell = { PrintChatMessage = false } } } } }
    Load("GUI/AutoSellListFrame/AutoSellListFrameMixin.lua", e, addon)
    local f = setmetatable({}, { __index = function() return Nothing end })
    f.Button1 = setmetatable({}, { __index = function() return Nothing end })
    f.Button2 = f.Button1
    for k, v in pairs(e.KrowiV_AutoSellListFrameMixin) do f[k] = v end
    f.SetListItemsOnClick = function(_, fn) onClick = fn end
    f.GetItems = function() return items end
    f.RemoveListItem = function(_, item)
        for i, v in ipairs(items) do if v == item then table.remove(items, i) return end end
    end
    f:OnLoad()
    f:ShowWithMerchantFrame()
    if clickClosed then
        open = false
        onClick({ ElementData = items[1] }, "LeftButton")
    elseif closeAt ~= "destroy" then
        e.StartEventDrivenSellLoop(max)
        e.Run(30, function(now)
            if closeAt and open and now >= closeAt then open = false f:OnEvent("MERCHANT_CLOSED") end
        end)
    end
    local function Destroy(link)
        picked, deleted = nil, nil
        e.StaticPopupDialogs.CONFIRM_DESTROY_ITEM.OnAccept({ data = { Bag = 0, Slot = 1, Link = link, Name = "n" } })
        return deleted
    end
    return sold, usedClosed, Destroy
end
local sold, used, destroy = Vendor()
Check("sell all sells the 20 items", sold, 20)
sold, used = Vendor(0.35)
Check("vendor closed midway: items used without a vendor", used, 0)
Check("vendor closed midway: items sold", sold, 10)
Check("Sell 12 Items", (Vendor(nil, 12)), 12)
Check("Sell 12 Items, slow server", (Vendor(nil, 12, nil, 0.5)), 12)
Check("Sell 12 Items, equal stacks, slow server", (Vendor(nil, 12, nil, 0.7, true)), 12)
Check("Sell 12 Items, equal stacks, very slow server", (Vendor(nil, 12, nil, 5, true)), 12)
sold, used = Vendor(nil, nil, true)
Check("click in the list without a vendor: items used", used, 0)
sold, used, destroy = Vendor("destroy")
Check("destroy question, the item changed: destroyed", destroy("other"), nil)
Check("destroy question, the same item: destroyed", destroy("link1"), "link1")

local e = Env()
Load("GUI/ScrollableList/ScrollableListMixin.lua", e, { L = L })
local shown = { { Name = "Holiday Cheesewheel" }, { Name = "Linen Cloth" } }
local provider = { GetCollection = function() return shown end, Flush = function() shown = {} end,
    InsertTable = function(_, t) for _, v in ipairs(t) do table.insert(shown, v) end end,
    ReverseForEach = function(_, fn) for i = #shown, 1, -1 do fn(shown[i]) end end,
    Remove = function(_, d) for i, v in ipairs(shown) do if v == d then table.remove(shown, i) return end end end }
local box = { GetText = function() return "HOLIDAY" end }
local list = setmetatable({ DataProvider = provider, Items = { shown[1], shown[2] }, SearchBox = box }, { __index = e.KrowiV_ScrollableListMixin })
box.GetParent = function() return list end
e.KrowiV_ScrollableListMixin.OnSearchTextChanged(box)
Check("search in capitals: items found", #shown, 1)
os.exit(failed == 0 and 0 or 1)