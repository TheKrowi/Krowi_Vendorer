-- [[ Namespaces ]] --
local _, addon = ...;

KrowiV_ScrollableListMixin = {};

function KrowiV_ScrollableListMixin:OnLoad()
    self.Items = {}; -- Every item of the list; the data provider holds the ones that match the search
    self.DataProvider = CreateDataProvider();
    self.DataProvider:SetSortComparator(function (a, b) return a.Name < b.Name end, true);

    local elementExtent = 30; -- Better performance if hardcoded, must be same height as KrowiV_ScrollableListItem_Template

    self.ScrollView = CreateScrollBoxListLinearView();
    self.ScrollView:SetElementExtent(elementExtent);
    self.ScrollView:SetElementInitializer("KrowiV_ScrollableListItem_Template", function(frame, elementData)
        frame:Init(elementData);
    end);
    self.ScrollView:SetDataProvider(self.DataProvider);

    local paddingT = 0;
    local paddingB = 0;
    local paddingL = 0;
    local paddingR = 0;
    local spacing = 1;

    self.ScrollView:SetPadding(paddingT, paddingB, paddingL, paddingR, spacing);

    ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView);

    local anchorsWithBar = {
        CreateAnchor("TOPLEFT", self, "TOPLEFT", 4, -4),
        CreateAnchor("BOTTOMRIGHT", self.ScrollBar, "BOTTOMLEFT", 0, 4),
    };

    local anchorsWithoutBar = {
        CreateAnchor("TOPLEFT", self, "TOPLEFT", 4, -4),
        CreateAnchor("BOTTOMRIGHT", self, "BOTTOMRIGHT", -4, 4),
    };

    ScrollUtil.AddManagedScrollBarVisibilityBehavior(self.ScrollBox, self.ScrollBar, anchorsWithBar, anchorsWithoutBar);
end

function KrowiV_ScrollableListMixin:AppendListItem(link, icon, color, name, onClick, bag, slot, isSellable, ...)
    local elementData =
    {
        Link = link,
        Icon = icon,
        Color = color,
        Name = name,
        OnClick = onClick and onClick or self.ListItemsOnClick,
        Bag = bag,
        Slot = slot,
        MouseButtons = ... and ... or self.ListItemsMouseButtons,
        IsSellable = isSellable
    };

    table.insert(self.Items, elementData);
    if self:MatchesSearch(elementData) then
        self.DataProvider:Insert(elementData);
        self.DataProvider:Sort();
    end
end

function KrowiV_ScrollableListMixin:RemoveListItem(elementData)
    tDeleteItem(self.Items, elementData);
    local index = self.DataProvider:FindIndex(elementData);
    if not index then
        return;
    end
    self.DataProvider:RemoveIndex(index);
end

-- Every row of the same item, since the ignore and junk lists hold item ids
function KrowiV_ScrollableListMixin:RemoveSameListItems(elementData)
    local itemId = C_Item.GetItemInfoInstant(elementData.Link);
    for i = #self.Items, 1, -1 do
        local item = self.Items[i];
        if C_Item.GetItemInfoInstant(item.Link) == itemId then
            self:RemoveListItem(item);
        end
    end
end

function KrowiV_ScrollableListMixin:SetListItemsOnClick(func)
    self.ListItemsOnClick = func;
end

function KrowiV_ScrollableListMixin:RegisterListItemsForClicks(...)
    self.ListItemsMouseButtons = {...};
end

function KrowiV_ScrollableListMixin:ClearListItems()
    self.Items = {};
    self.DataProvider:Flush();
end

-- The items shown, so only the matches during a search
function KrowiV_ScrollableListMixin:GetItems()
    return self.DataProvider:GetCollection();
end

function KrowiV_ScrollableListMixin:MatchesSearch(elementData)
    return string.find(elementData.Name:lower(), self.SearchBox:GetText():lower(), 1, true) ~= nil;
end

function KrowiV_ScrollableListMixin:ApplySearch()
    local matches = {};
    for _, elementData in ipairs(self.Items) do
        if self:MatchesSearch(elementData) then
            table.insert(matches, elementData);
        end
    end
    self.DataProvider:Flush();
    self.DataProvider:InsertTable(matches);
end

-- These two run on the search box, a child of the list
function KrowiV_ScrollableListMixin:OnSearchTextChanged()
    self:GetParent():ApplySearch();
end

function KrowiV_ScrollableListMixin:ClearSearch()
    self:SetText("");
end