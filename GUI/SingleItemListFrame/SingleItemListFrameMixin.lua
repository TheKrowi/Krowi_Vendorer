-- [[ Namespaces ]] --
local _, addon = ...;

KrowiV_SingleItemListFrameMixin = {};

function KrowiV_SingleItemListFrameMixin:OnLoad()
    ButtonFrameTemplate_HidePortrait(self);
    ButtonFrameTemplate_ShowButtonBar(self);
    FrameTemplate_SetAtticHeight(self, 82); -- Room for the info text above the search box
end

function KrowiV_SingleItemListFrameMixin:SetIcon(icon)
    ButtonFrameTemplate_ShowPortrait(self);
    self:SetPortraitToAsset(icon)
end

function KrowiV_SingleItemListFrameMixin:AppendListItem(link, icon, color, name, onClick, ...)
    self.EmbeddedItemList:AppendListItem(link, icon, color, name, onClick, ...);
end

function KrowiV_SingleItemListFrameMixin:RemoveListItem(elementData)
    self.EmbeddedItemList:RemoveListItem(elementData);
end

function KrowiV_SingleItemListFrameMixin:SetListItemsOnClick(func)
    self.EmbeddedItemList:SetListItemsOnClick(func);
end

function KrowiV_SingleItemListFrameMixin:RegisterListItemsForClicks(...)
    self.EmbeddedItemList:RegisterListItemsForClicks(...);
end

function KrowiV_SingleItemListFrameMixin:ClearListItems()
    self.EmbeddedItemList:ClearListItems();
end

function KrowiV_SingleItemListFrameMixin:GetItems()
    return self.EmbeddedItemList:GetItems();
end

function KrowiV_SingleItemListFrameMixin:SetListInfo(text)
    self.ItemListInfo:SetText(text);
end