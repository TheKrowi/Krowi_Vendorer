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
local frame, shownData, isAbove;

local function Place()
    local bottom = GameTooltip:GetBottom();
    local above = not issecretvalue(bottom) and bottom ~= nil and bottom < frame:GetHeight();
    if above == isAbove then
        return;
    end
    isAbove = above;
    frame:ClearAllPoints();
    if above then
        frame:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT");
    else
        frame:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT");
    end
end

local function IsShowingData(data)
    local primaryData = GameTooltip:GetPrimaryTooltipData();
    return canaccessvalue(primaryData) and primaryData == data;
end

local function OnUpdate()
    if GameTooltip:IsShown() and IsShowingData(shownData) then
        Place();
    else
        shownData = nil;
        frame:Hide();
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
    shownData, isAbove = data, nil;
    frame:SetScale(GameTooltip:GetScale());
    frame:Show();
    Place();
end

function tooltip.Load()
    frame = CreateFrame("GameTooltip", "KrowiV_ItemTooltip", UIParent, "SharedTooltipTemplate");
    frame:HookScript("OnUpdate", OnUpdate);
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ProcessTooltipData);
end