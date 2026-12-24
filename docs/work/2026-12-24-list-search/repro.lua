-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-24-list-search\repro.lua
-- Loads the real list on small stand-ins for the game, wired as ScrollableList.xml does. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end

-- Blizzard_SharedXML/DataProvider.lua: Flush makes a new table, the rest changes the table in place
local function CreateDataProvider()
    local p = { collection = {} }
    function p:SetSortComparator(f) self.comparator = f end
    function p:Sort() table.sort(self.collection, self.comparator) end
    function p:GetCollection() return self.collection end
    function p:Insert(d) table.insert(self.collection, d) self:Sort() end
    function p:InsertTable(t) for i = 1, #t do table.insert(self.collection, t[i]) end self:Sort() end
    function p:FindIndex(d) for i, v in ipairs(self.collection) do if v == d then return i, v end end end
    function p:RemoveIndex(i) table.remove(self.collection, i) end
    function p:Remove(d) local i = self:FindIndex(d) if i then table.remove(self.collection, i) end end
    function p:ReverseForEach(f) for i = #self.collection, 1, -1 do f(self.collection[i]) end end
    function p:Flush() self.collection = {} end
    return p
end
local function Nothing() end
local stub = setmetatable({}, { __index = function() return Nothing end })
local env = setmetatable({
    CreateDataProvider = CreateDataProvider,
    CreateScrollBoxListLinearView = function() return stub end,
    ScrollUtil = stub,
    CreateAnchor = Nothing,
    tDeleteItem = function(t, item) for i = #t, 1, -1 do if t[i] == item then table.remove(t, i) end end end,
}, { __index = _G })
local file = assert(io.open(root .. "/GUI/ScrollableList/ScrollableListMixin.lua", "rb"))
local chunk = assert(loadstring((file:read("*a"):gsub("^\239\187\191", ""))))
file:close()
setfenv(chunk, env)
chunk("x", {})
local mixin = env.KrowiV_ScrollableListMixin

-- The game calls OnTextChanged after a changed SetText; a real one comes a frame later, also for a box just hidden
local function NewList()
    local list, box, text = {}, {}, ""
    for k, v in pairs(mixin) do list[k], box[k] = v, v end
    function box:GetParent() return list end
    function box:GetText() return text end
    function box:SetText(t)
        if t == text then return end
        text = t
        self:OnSearchTextChanged()
    end
    list.SearchBox = box
    list:OnLoad()
    return list, box
end
local function Fill(list, ...)
    list:ClearListItems()
    for _, name in ipairs({ ... }) do list:AppendListItem(name, nil, nil, name, nil, 0, 1, true) end
end
local function Shown(list)
    local t = {}
    for _, e in ipairs(list:GetItems()) do t[#t + 1] = e.Name end
    return table.concat(t, ", ")
end

local list, box = NewList()
box:OnSearchTextChanged() -- the game's first call, on the still empty list
Fill(list, "Snowball", "Blue Ribboned Wrapping Paper")
box:SetText("SNOW")
Check("items added after the list opened are found", Shown(list), "Snowball")
box:SetText("snowb")
Check("small letters", Shown(list), "Snowball")
box:SetText("zzqx")
Check("no match", Shown(list), "")
box:SetText("")
Check("emptied search shows all", Shown(list), "Blue Ribboned Wrapping Paper, Snowball")

box:SetText("o")
list:RemoveListItem(list:GetItems()[2])
Check("a sold row is gone", Shown(list), "Blue Ribboned Wrapping Paper")
box:SetText("")
Check("a sold row stays gone when the search changes", Shown(list), "Blue Ribboned Wrapping Paper")

box:SetText("snow")
Fill(list, "Snowball", "Linen Cloth")
Check("a refresh keeps the search", Shown(list), "Snowball")
box:SetText("")
Check("and all of the refreshed list after it", Shown(list), "Linen Cloth, Snowball")

box:SetText("snow")
box:ClearSearch()
Fill(list, "Silk Cloth", "Snowball")
Check("closed during a search: all rows at the next opening", Shown(list), "Silk Cloth, Snowball")
box:SetText("silk")
Check("and the search works there", Shown(list), "Silk Cloth")

box:SetText("(%")
Check("signs are plain text", Shown(list), "")
os.exit(failed == 0 and 0 or 1)
