-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-25-overlaps\repro.lua
-- Loads the real MerchantFrame.lua on small stand-ins for the game. Exits 1 on a failure.
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'")
end
local function Nothing() end
local function Frame()
    local f = { shown = false }
    function f:Show() self.shown = true end
    function f:Hide() self.shown = false end
    f.ShowWithMerchantFrame = f.Show
    return setmetatable(f, { __index = function() return Nothing end })
end
local repair = { "MerchantRepairAllButton", "MerchantRepairItemButton", "MerchantGuildBankRepairButton" }
local merchant = { "MerchantSellAllJunkButton", "MerchantBuyBackItem", "MerchantPrevPageButton", "MerchantNextPageButton",
    "MerchantFrameBottomLeftBorder", "MerchantPageText" }
local extended = { "OptionsButton", "SearchBox", "FilterButton", "MerchantButtonsInset", "MerchantBuybackInset", "MerchantEmptyInset" }

-- withExtended: false, true, or "old" for an Extended Vendor UI without the later parts
local function Window(withExtended)
    local env, hooks = {}, {}
    env._G = env
    env.MerchantFrame = Frame()
    env.MerchantFrame.GetSize = function() return 336, 444 end
    env.MerchantFrame.FilterDropdown = Frame()
    env.MerchantFrameInset, env.MerchantMoneyInset = Frame(), Frame()
    for _, name in ipairs({ "KrowiV_EmbeddedJunkListFrame", "KrowiV_EmbeddedIgnoreListFrame" }) do env[name] = Frame() end
    for _, name in ipairs(repair) do env[name] = Frame() end
    for _, name in ipairs(merchant) do env[name] = Frame() end
    for i = 1, 12 do env["MerchantItem" .. i] = Frame() end
    if withExtended then
        env.KrowiEVU_MerchantItemsContainer = Frame()
        env.KrowiEVU_MerchantItemsContainer.HideAll = function() for i = 1, 12 do env["MerchantItem" .. i]:Hide() end end
        if withExtended ~= "old" then for _, name in ipairs(extended) do env["KrowiEVU_" .. name] = Frame() end end
    end
    local function Hookable(name, blizzard)
        hooks[name] = {}
        env[name] = function() blizzard() for _, f in ipairs(hooks[name]) do f() end end
    end
    env.hooksecurefunc = function(name, f) if type(name) == "string" then table.insert(hooks[name], f) end end
    local function All(names, method, prefix) for _, name in ipairs(names) do local f = env[(prefix or "") .. name] if f then f[method](f) end end end
    Hookable("MerchantFrame_UpdateRepairButtons", function() All(repair, "Show") end)
    Hookable("MerchantFrame_UpdateMerchantInfo", function()
        env.MerchantFrame_UpdateRepairButtons()
        All(merchant, "Show")
        for i = 1, 10 do env["MerchantItem" .. i]:Show() end
    end)
    Hookable("MerchantFrame_UpdateBuybackInfo", function()
        All(merchant, "Hide") All(repair, "Hide")
        for i = 1, 12 do env["MerchantItem" .. i]:Show() end
    end)
    if withExtended then -- its own hooks, loaded before Vendorer's
        table.insert(hooks.MerchantFrame_UpdateMerchantInfo, function() env.MerchantFrame.FilterDropdown:Hide() All(extended, "Show", "KrowiEVU_") end)
        table.insert(hooks.MerchantFrame_UpdateBuybackInfo, function() env.MerchantFrame.FilterDropdown:Hide() All(extended, "Hide", "KrowiEVU_") end)
    end
    local f = assert(io.open("GUI/MerchantFrame/MerchantFrame.lua", "rb"))
    local chunk = assert(loadstring(f:read("*a"), "@MerchantFrame.lua"))
    f:close()
    setfenv(chunk, setmetatable(env, { __index = _G }))
    chunk("x", { GUI = {}, L = {} })
    local function Shown()
        local t = {}
        local function Add(names, prefix) for _, name in ipairs(names) do local g = rawget(env, (prefix or "") .. name) if g and g.shown then t[#t + 1] = name end end end
        if env.MerchantFrame.FilterDropdown.shown then t[1] = "FilterDropdown" end
        Add(repair) Add(merchant) Add(extended, "KrowiEVU_")
        for i = 1, 12 do Add({ "MerchantItem" .. i }) end
        return table.concat(t, " ")
    end
    return env, Shown, function(tab)
        env.MerchantFrame.selectedTab = tab
        env.MerchantFrame.FilterDropdown:Show()
        if tab == 1 then env.MerchantFrame_UpdateMerchantInfo() else env.MerchantFrame_UpdateBuybackInfo() end
        return Shown()
    end
end
for _, with in ipairs({ false, true, "old" }) do
    local label = with == "old" and " (older Extended Vendor UI)" or with and " (Extended Vendor UI)" or ""
    local env, Shown, Open = Window(with)
    local merchantTab, buybackTab = Open(1), Open(2)
    for tab, name in pairs({ [3] = "Ignore List", [4] = "Junk List" }) do
        Check(name .. " tab shows nothing of the vendor" .. label, Open(tab), "")
        env.MerchantFrame_UpdateRepairButtons()
        Check(name .. " tab after a money change" .. label, Shown(), "")
        Check("Merchant tab after it is as before" .. label, Open(1), merchantTab)
        Open(tab)
        Check("Buyback tab after it is as before" .. label, Open(2), buybackTab)
    end
    Check("the repair buttons still show on the Merchant tab" .. label, Open(1):find("MerchantRepairAllButton", 1, true) ~= nil, true)
end
os.exit(failed == 0 and 0 or 1)
