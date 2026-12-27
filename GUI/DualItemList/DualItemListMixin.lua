-- [[ Namespaces ]] --
local _, addon = ...;

KrowiV_DualItemListMixin = {};

function KrowiV_DualItemListMixin:OnLoad()
    self.LeftList = self.LeftFrame.ListFrame;
    self.RightList = self.RightFrame.ListFrame;
end

function KrowiV_DualItemListMixin:AppendListItem(side, link, icon, color, name, onClick, ...)
    if side == addon.Objects.DualItemListSide.Left then
        self.LeftList:AppendListItem(link, icon, color, name, onClick, ...);
    elseif side == addon.Objects.DualItemListSide.Right then
        self.RightList:AppendListItem(link, icon, color, name, onClick, ...);
    end
end

function KrowiV_DualItemListMixin:RemoveListItem(side, elementData)
    if side == addon.Objects.DualItemListSide.Left then
        self.LeftList:RemoveListItem(elementData);
    elseif side == addon.Objects.DualItemListSide.Right then
        self.RightList:RemoveListItem(elementData);
    end
end

function KrowiV_DualItemListMixin:RemoveSameListItems(side, elementData)
    if side == addon.Objects.DualItemListSide.Left then
        self.LeftList:RemoveSameListItems(elementData);
    elseif side == addon.Objects.DualItemListSide.Right then
        self.RightList:RemoveSameListItems(elementData);
    end
end

function KrowiV_DualItemListMixin:SetListItemsOnClick(side, func)
    if side == addon.Objects.DualItemListSide.Left then
        self.LeftList:SetListItemsOnClick(func);
    elseif side == addon.Objects.DualItemListSide.Right then
        self.RightList:SetListItemsOnClick(func);
    end
end

function KrowiV_DualItemListMixin:RegisterListItemsForClicks(side, ...)
    if side == addon.Objects.DualItemListSide.Left then
        self.LeftList:RegisterListItemsForClicks(...);
    elseif side == addon.Objects.DualItemListSide.Right then
        self.RightList:RegisterListItemsForClicks(...);
    end
end

function KrowiV_DualItemListMixin:ClearListItems(side)
    if side == nil or side == addon.Objects.DualItemListSide.Left then
        self.LeftList:ClearListItems();
    end
    if side == nil or side == addon.Objects.DualItemListSide.Right then
        self.RightList:ClearListItems();
    end
end