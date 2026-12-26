-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-25-overlaps\repro-repair.lua [Blizzard's MerchantFrame.lua]
-- Loads Blizzard's own MerchantFrame.lua (Retail) and the addon's on top of it, and sends the money events to Blizzard's
-- MerchantFrame_OnEvent: the repair buttons must stay hidden on the list tabs. Exits 1 on a failure.
local blizzardPath = arg[1] or "E:/World of Warcraft Addon Development/wow-ui-source/live/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/MerchantFrame.lua"
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'")
end

-- Stands in for anything the game has and this test does not look at
local anything
anything = setmetatable({}, { __index = function() return anything end, __call = function() return anything end, __newindex = function() end })

local frames
local function Frame(name)
    if frames[name] then return frames[name] end
    local f = { name = name, shown = false, shows = 0 }
    function f:Show() self.shown = true self.shows = self.shows + 1 end
    function f:Hide() self.shown = false end
    function f:SetShown(shown) if shown then self:Show() else self:Hide() end end
    function f:IsShown() return self.shown end
    function f:GetSize() return 336, 444 end
    f.ShowWithMerchantFrame = f.Show
    frames[name] = setmetatable(f, { __index = function(_, key) return type(key) == "string" and key:find("^%u") and anything or nil end })
    return frames[name]
end

local function Window(repairs, guild)
    frames = {}
    local env = {
        CanMerchantRepair = function() return repairs end, CanGuildBankRepair = function() return guild end,
        GetRepairAllCost = function() return 100, true end, GetMoney = function() return 1000 end,
        GetMerchantNumItems = function() return 0 end, GetNumBuybackItems = function() return 0 end, GetBuybackItemInfo = function() end,
        InputUtil = { IsGamepadUIEnabled = function() return false end },
        C_GameRules = { IsGameRuleActive = function() return false end },
        C_MerchantFrame = { GetNumJunkItems = function() return 0 end, GetMerchantCurrencies = function() return {} end, IsSellAllJunkEnabled = function() return true end },
        ceil = math.ceil, floor = math.floor, max = math.max, min = math.min, format = string.format, unpack = unpack,
    }
    env._G = env
    env.hooksecurefunc = function(object, name, func)
        if type(object) == "string" then object, name, func = env, object, name end
        local original = object[name]
        object[name] = function(...) original(...) func(...) end
    end
    env.PanelTemplates_SetTab = function(frame, tab) frame.selectedTab = tab end
    env.PanelTemplates_SetNumTabs = function(frame, count) frame.numTabs = count end
    env.KrowiEVU_MerchantItemsContainer = false
    setmetatable(env, { __index = function(_, key)
        if _G[key] ~= nil then return _G[key] end
        if type(key) == "string" and (key:find("^Merchant") or key:find("^KrowiV_Embedded") or key == "KrowiV_AutoSellListFrame") and not key:find("^MerchantFrame_") then return Frame(key) end
        return anything
    end })
    for _, file in ipairs({ { blizzardPath }, { "GUI/MerchantFrame/MerchantFrame.lua", "x", { GUI = {}, L = {} } } }) do
        local f = assert(io.open(file[1], "rb"))
        local chunk = assert(loadstring((f:read("*a"):gsub("^\239\187\191", "")), "@" .. file[1]))
        f:close()
        setfenv(chunk, env)
        chunk(file[2], file[3])
    end
    env.MerchantFrame.page, env.MerchantFrame.selectedTab = 1, 1
    return env, function()
        local t = {}
        for _, name in ipairs({ "MerchantRepairAllButton", "MerchantRepairItemButton", "MerchantGuildBankRepairButton" }) do
            if env[name].shown then t[#t + 1] = (name:gsub("^Merchant", ""):gsub("Button$", "")) end
        end
        return table.concat(t, " ")
    end, function(tab) env.MerchantFrame.selectedTab = tab env.MerchantFrame_Update() end
end

for _, case in ipairs({
    { true, false, "RepairAll RepairItem", "a vendor that repairs" },
    { true, true, "RepairAll RepairItem GuildBankRepair", "a vendor that repairs, with guild repairs" },
    { false, false, "", "a vendor that does not repair" },
}) do
    local env, Shown, Open = Window(case[1], case[2])
    local label = ", " .. case[4]
    Open(1)
    Check("Merchant tab" .. label, Shown(), case[3])
    for tab, name in ipairs({ [1] = false, [2] = false, [3] = "Ignore List", [4] = "Junk List" }) do
        if name then
            Open(tab)
            Check(name .. " tab" .. label, Shown(), "")
            for _, event in ipairs({ "PLAYER_MONEY", "GUILDBANK_UPDATE_MONEY", "GUILDBANK_UPDATE_WITHDRAWMONEY", "BAG_UPDATE", "UNIT_INVENTORY_CHANGED" }) do
                local before = env.MerchantRepairAllButton.shows
                env.MerchantFrame_OnEvent(env.MerchantFrame, event)
                Check(name .. " tab after " .. event .. label, Shown(), "")
                if case[1] then Check("  Blizzard did show the buttons on " .. event, env.MerchantRepairAllButton.shows > before, true) end
            end
        end
    end
    Open(1)
    env.MerchantFrame_OnEvent(env.MerchantFrame, "PLAYER_MONEY")
    Check("Merchant tab again" .. label, Shown(), case[3])
    Open(4)
    env.MerchantFrame_OnShow(env.MerchantFrame) -- the vendor closed on the Junk List tab and opened again
    Check("the next visit" .. label, Shown(), case[3])
end
os.exit(failed == 0 and 0 or 1)