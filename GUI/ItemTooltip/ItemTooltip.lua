-- [[ Namespaces ]] --
local _, addon = ...;
addon.GUI.ItemTooltip = {};
local tooltip = addon.GUI.ItemTooltip;
local autoSell = addon.Data.AutoSell;
local tooltipDetails = addon.Objects.AutoSellRule.TooltipDetails.Enum;

-- Returns whether there is anything to show
local function AddItemLines(_tooltip, bag, slot, item)
    if addon.Options.db.profile.AutoSell.TooltipDetails == tooltipDetails.None then
        return false;
    end

    local link = item:GetItemLink();
    local classID, subclassID, bindType = select(12, C_Item.GetItemInfo(link));
    if classID == nil then
        return false; -- Temporary solution to handle items that return nothing from GetItemInfo like M+ Keystones
    end
    local itemInfo = addon.GetItemInfo(bag, slot, item);

    local doSell, feedback = autoSell.CheckItemWithFeedback(itemInfo);

    _tooltip:AddLine(addon.Metadata.Title);
    _tooltip:AddLine(doSell and ("|T136814:0|t " .. addon.L["This item is junk"]:SetColorLightGreen()) or ("|T136813:0|t " .. addon.L["This item is not junk"]:SetColorLightRed()));
    if addon.Options.db.profile.AutoSell.TooltipDetails == tooltipDetails.Basic then
        return true;
    end

    for _, result in next, feedback do
        local ruleName, doSellRule, ruleResults = unpack(result);
        local ruleText = addon.L["TAB"] .. "|T13681" .. (doSellRule and "4" or "3") .. ":0|t " .. ruleName;
        _tooltip:AddLine(doSellRule and ruleText:SetColorLightGreen() or ruleText:SetColorLightRed());
        if addon.Options.db.profile.AutoSell.TooltipDetails == tooltipDetails.Detailed then
            for _, _result in next, ruleResults do
                local conditionResult, text = unpack(_result);
                local conditionText = addon.L["TAB"] .. addon.L["TAB"] .. "|T13681" .. (conditionResult and "4" or "3") .. ":0|t " .. text;
                _tooltip:AddLine(conditionResult and conditionText:SetColorLightGreen() or conditionText:SetColorLightRed());
            end
        end
    end

    if not addon.Options.db.profile.Debug.TooltipShowItemInfo then
        return true;
    end

    local itemName, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType,
    itemStackCount, itemEquipLoc, itemTexture, sellPrice, _, _, _,
    expacID, setID, isCraftingReagent = C_Item.GetItemInfo(link);
    _tooltip:AddLine(" ");
    _tooltip:AddDoubleLine("itemName", itemName);
    _tooltip:AddDoubleLine("itemLink", link);
    _tooltip:AddDoubleLine("itemQuality", itemQuality);
    _tooltip:AddDoubleLine("itemLevel", itemLevel);
    _tooltip:AddDoubleLine("itemMinLevel", itemMinLevel);
    _tooltip:AddDoubleLine("itemType", itemType);
    _tooltip:AddDoubleLine("itemSubType", itemSubType);
    _tooltip:AddDoubleLine("itemStackCount", itemStackCount);
    _tooltip:AddDoubleLine("itemEquipLoc", itemEquipLoc);
    _tooltip:AddDoubleLine("itemTexture", itemTexture);
    _tooltip:AddDoubleLine("sellPrice", sellPrice);
    _tooltip:AddDoubleLine("classID", classID);
    _tooltip:AddDoubleLine("subclassID", subclassID);
    _tooltip:AddDoubleLine("bindType", bindType);
    _tooltip:AddDoubleLine("expacID", expacID);
    _tooltip:AddDoubleLine("setID", setID);
    _tooltip:AddDoubleLine("isCraftingReagent", isCraftingReagent);
    _tooltip:AddDoubleLine("IsCosmetic", itemInfo.IsCosmetic and "YES" or "NO");
    return true;
end

-- The lines have a tooltip of their own, under Blizzard's. A line first made by AddLine on GameTooltip itself stays marked
-- as this addon's for the rest of the session (measured, docs/work/2026-12-25-tooltip), so GameTooltip is only read here:
-- no line, field, script or hook on it, and no Show or Hide.
local frame, shownData, shownSide;

local sides = {
    Below = {"TOPLEFT", "BOTTOMLEFT"},
    Above = {"BOTTOMLEFT", "TOPLEFT"},
    Left = {"BOTTOMRIGHT", "BOTTOMLEFT"},
    Right = {"BOTTOMLEFT", "BOTTOMRIGHT"}
};

-- Below GameTooltip, or above it where there is no room, or on its roomier side where neither fits
local function GetSide()
    local left, bottom, width, height = GameTooltip:GetRect();
    if issecretvalue(left) or issecretvalue(bottom) or issecretvalue(width) or issecretvalue(height) or not left then
        return "Below";
    end
    if bottom >= frame:GetHeight() then
        return "Below";
    end
    local toFrameScale = UIParent:GetEffectiveScale() / frame:GetEffectiveScale();
    if UIParent:GetHeight() * toFrameScale - bottom - height >= frame:GetHeight() then
        return "Above";
    end
    return left > UIParent:GetWidth() * toFrameScale - left - width and "Left" or "Right";
end

local function Place()
    local side = GetSide();
    if side == shownSide then
        return;
    end
    shownSide = side;
    frame:ClearAllPoints();
    frame:SetPoint(sides[side][1], GameTooltip, sides[side][2]);
end
local function IsShowingData(data)
    local primaryData = GameTooltip:GetPrimaryTooltipData();
    return canaccessvalue(primaryData) and primaryData == data;
end

local function OnUpdate()
    if GameTooltip:IsShown() and IsShowingData(shownData) then
        Place();
    else
        shownData, shownSide = nil, nil;
        frame:Hide();
        frame:ClearAllPoints();
    end
end

local function ProcessTooltipData(_tooltip, data)
    if _tooltip ~= GameTooltip or not canaccesstable(data) or not canaccessvalue(data.guid) or not data.guid or not IsShowingData(data) then
        return;
    end
    local itemLocation = C_Item.GetItemLocation(data.guid);
    if not itemLocation or not itemLocation:IsBagAndSlot() then
        return;
    end
    local bag, slot = itemLocation:GetBagAndSlot();
    frame:SetOwner(UIParent, "ANCHOR_NONE");
    if not AddItemLines(frame, bag, slot, Item:CreateFromBagAndSlot(bag, slot)) then
        return;
    end
    shownData, shownSide = data, nil;
    frame:SetScale(GameTooltip:GetScale());
    frame:Show();
    Place();
end

function tooltip.Load()
    frame = CreateFrame("GameTooltip", "KrowiV_ItemTooltip", UIParent, "SharedTooltipTemplate");
    frame:HookScript("OnUpdate", OnUpdate);
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ProcessTooltipData);
end