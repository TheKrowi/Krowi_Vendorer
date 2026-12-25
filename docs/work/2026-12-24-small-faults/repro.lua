-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-24-small-faults\repro.lua
-- Loads the real files on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Nothing() end
local function Stub(t) return setmetatable(t or {}, { __index = function() return Nothing end }) end
local L = setmetatable({}, { __index = function(_, k) return k end })
local function Load(path, env, addon)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local chunk = assert(loadstring((f:read("*a"):gsub("^\239\187\191", "")), "@" .. path))
    f:close()
    env._G = env
    setfenv(chunk, setmetatable(env, { __index = _G }))
    chunk("x", addon)
end

-- A click on a row of the auto sell list, made for "link1" in slot 1, with something else in the slot by then
local function Click(inSlot)
    local used, removed, updated, onClick = 0, 0, 0, nil
    local env = {
        StaticPopupDialogs = {},
        FrameTemplate_SetAtticHeight = Nothing,
        MerchantFrame = { IsShown = function() return true end },
        C_Container = {
            GetContainerItemInfo = function() return inSlot and { hyperlink = inSlot } end,
            UseContainerItem = function() used = used + 1 end,
        },
    }
    Load("GUI/AutoSellListFrame/AutoSellListFrameMixin.lua", env, { Data = { AutoSell = {} }, L = L })
    local frame = Stub({ Button1 = Stub(), Button2 = Stub() })
    for k, v in pairs(env.KrowiV_AutoSellListFrameMixin) do frame[k] = v end
    frame.SetListItemsOnClick = function(_, f) onClick = f end
    frame.RemoveListItem = function() removed = removed + 1 end
    frame.Update = function() updated = updated + 1 end
    frame:OnLoad()
    frame:ShowWithMerchantFrame()
    onClick({ ElementData = { Bag = 0, Slot = 1, Link = "link1", IsSellable = true } }, "LeftButton")
    return "sold " .. used .. ", removed " .. removed .. ", refreshed " .. updated
end
Check("click, the item is still there", Click("link1"), "sold 1, removed 1, refreshed 0")
Check("click, another item in the slot", Click("link2"), "sold 0, removed 0, refreshed 1")
Check("click, the slot is empty", Click(nil), "sold 0, removed 0, refreshed 1")

-- The vendor window, as Blizzard's MerchantFrame_Update drives it
local function Window(withVendorUI)
    local function List()
        local l = { shown = false, hides = 0 }
        function l:Hide() if self.shown then self.hides = self.hides + 1 end self.shown = false end
        function l:Show() self.shown = true end
        l.ShowWithMerchantFrame = l.Show
        return l
    end
    local env = Stub()
    local hooks = {}
    env.KrowiV_EmbeddedJunkListFrame, env.KrowiV_EmbeddedIgnoreListFrame = List(), List()
    env.MerchantFrame = Stub({ selectedTab = 1, GetSize = function() return 336, 444 end })
    for _, name in ipairs({ "MerchantRepairAllButton", "MerchantRepairItemButton", "MerchantBuyBackItem", "MerchantPrevPageButton",
        "MerchantNextPageButton", "MerchantFrameBottomLeftBorder", "MerchantPageText", "MerchantGuildBankRepairButton",
        "MerchantSellAllJunkButton" }) do env[name] = Stub() end
    env.MerchantFrame.FilterDropdown = Stub()
    for i = 1, 12 do env["MerchantItem" .. i] = Stub() end
    for _, name in ipairs({ "BottomExtensionRightBorder", "BottomExtensionLeftBorder", "BottomExtensionMidBorder", "OptionsButton", "SearchBox",
        "FilterButton", "MerchantButtonsInset", "MerchantBuybackInset", "MerchantEmptyInset" }) do env["KrowiEVU_" .. name] = false end
    env.KrowiEVU_MerchantItemsContainer = withVendorUI and Stub() or false
    for _, name in ipairs({ "MerchantFrame_UpdateMerchantInfo", "MerchantFrame_UpdateBuybackInfo", "MerchantFrame_UpdateRepairButtons" }) do
        hooks[name] = {}
        env[name] = function() for _, f in ipairs(hooks[name]) do f() end end
    end
    env.hooksecurefunc = function(name, f) if type(name) == "string" then table.insert(hooks[name], f) end end
    Load("GUI/MerchantFrame/MerchantFrame.lua", env, { GUI = {}, L = L })
    return env, function(tab)
        env.MerchantFrame.selectedTab = tab or env.MerchantFrame.selectedTab
        if env.MerchantFrame.selectedTab == 1 then env.MerchantFrame_UpdateMerchantInfo() else env.MerchantFrame_UpdateBuybackInfo() end
        return (env.KrowiV_EmbeddedIgnoreListFrame.shown and "ignore" or "") .. (env.KrowiV_EmbeddedJunkListFrame.shown and "junk" or "")
    end
end
for _, withVendorUI in ipairs({ false, true }) do
    local with = withVendorUI and " (Extended Vendor UI)" or ""
    local env, Update = Window(withVendorUI)
    local ignore, junk = env.KrowiV_EmbeddedIgnoreListFrame, env.KrowiV_EmbeddedJunkListFrame
    Check("the Merchant tab shows no list" .. with, Update(1), "")
    Check("the Ignore List tab shows its list" .. with, Update(3), "ignore")
    Update() Update()
    Check("updates on the Ignore List tab never hide it" .. with, ignore.hides, 0)
    Check("the Junk List tab shows its list only" .. with, Update(4), "junk")
    Check("leaving the Ignore List tab hid it" .. with, ignore.hides, 1)
    Update() Update()
    Check("updates on the Junk List tab never hide it" .. with, junk.hides, 0)
    Check("the Buyback tab shows no list" .. with, Update(2), "")
    Update(4)
    Check("the Merchant tab after the Junk List tab shows no list" .. with, Update(1), "")
    Check("leaving the Junk List tab hid it, twice" .. with, junk.hides, 2)
end
os.exit(failed == 0 and 0 or 1)
