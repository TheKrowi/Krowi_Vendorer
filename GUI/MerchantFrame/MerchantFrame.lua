-- [[ Namespaces ]] --
local _, addon = ...;
addon.GUI.MerchantFrame = {};
local merchantFrame = addon.GUI.MerchantFrame;

local originalWidth, originalHeight = MerchantFrame:GetSize();

-- Never the list of the open tab: hiding it empties its search boxes
local function HideListsOfOtherTabs()
	if MerchantFrame.selectedTab ~= 3 then
		KrowiV_EmbeddedIgnoreListFrame:Hide();
	end
	if MerchantFrame.selectedTab ~= 4 then
		KrowiV_EmbeddedJunkListFrame:Hide();
	end
end

hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function()
	HideListsOfOtherTabs();
	if not KrowiEVU_MerchantItemsContainer then
		MerchantFrame:SetSize(originalWidth, originalHeight);
	end
	if not KrowiEVU_MerchantItemsContainer then
		for i = 1, 10, 1 do
			_G["MerchantItem" .. i]:Show();
		end
	end
end);

hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function()
	HideListsOfOtherTabs();
	if not KrowiEVU_MerchantItemsContainer then
		MerchantFrame:SetSize(originalWidth, originalHeight);
	end
	if not KrowiEVU_MerchantItemsContainer then
		for i = 1, 12, 1 do
			_G["MerchantItem" .. i]:Show();
		end
	end
end);

hooksecurefunc(MerchantFrame, "Show", function(self)
	KrowiV_AutoSellListFrame:ShowWithMerchantFrame();
end);

function KrowiV_ShowIgnoreList_OnLoad(self)
	self:SetText(addon.L["Ignore List"]);
	PanelTemplates_SetNumTabs(MerchantFrame, MerchantFrame.numTabs + 1);
end

function KrowiV_ShowJunkList_OnLoad(self)
	self:SetText(addon.L["Junk List"]);
	PanelTemplates_SetNumTabs(MerchantFrame, MerchantFrame.numTabs + 1);
end

hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function()
	if MerchantFrame.selectedTab == 3 then
		MerchantFrame_UpdateMerchantInfo();
		merchantFrame.UpdateIgnoreInfo();
	elseif MerchantFrame.selectedTab == 4 then
		MerchantFrame_UpdateMerchantInfo();
		merchantFrame.UpdateJunkInfo();
	end
end);

function merchantFrame.UpdateIgnoreInfo()
	if KrowiEVU_MerchantItemsContainer then
		KrowiEVU_MerchantItemsContainer:HideAll();
	else
		for i = 1, 12, 1 do
			_G["MerchantItem" .. i]:Hide();
		end
	end
	if KrowiEVU_BottomExtensionRightBorder then
		KrowiEVU_BottomExtensionRightBorder:Hide();
	end
	if KrowiEVU_BottomExtensionLeftBorder then
		KrowiEVU_BottomExtensionLeftBorder:Hide();
	end
	if KrowiEVU_BottomExtensionMidBorder then
		KrowiEVU_BottomExtensionMidBorder:Hide();
	end
	MerchantRepairAllButton:Hide();
	MerchantRepairItemButton:Hide();
	MerchantBuyBackItem:Hide();
	MerchantPrevPageButton:Hide();
	MerchantNextPageButton:Hide();
	MerchantFrameBottomLeftBorder:Hide();
	MerchantPageText:Hide();
	MerchantGuildBankRepairButton:Hide();
	MerchantFrame:SetWidth(610);
	KrowiV_EmbeddedJunkListFrame:Hide();
	KrowiV_EmbeddedIgnoreListFrame:ShowWithMerchantFrame();
end

function merchantFrame.UpdateJunkInfo()
	if KrowiEVU_MerchantItemsContainer then
		KrowiEVU_MerchantItemsContainer:HideAll();
	else
		for i = 1, 12, 1 do
			_G["MerchantItem" .. i]:Hide();
		end
	end
	if KrowiEVU_BottomExtensionRightBorder then
		KrowiEVU_BottomExtensionRightBorder:Hide();
	end
	if KrowiEVU_BottomExtensionLeftBorder then
		KrowiEVU_BottomExtensionLeftBorder:Hide();
	end
	if KrowiEVU_BottomExtensionMidBorder then
		KrowiEVU_BottomExtensionMidBorder:Hide();
	end
	MerchantRepairAllButton:Hide();
	MerchantRepairItemButton:Hide();
	MerchantBuyBackItem:Hide();
	MerchantPrevPageButton:Hide();
	MerchantNextPageButton:Hide();
	MerchantFrameBottomLeftBorder:Hide();
	MerchantPageText:Hide();
	MerchantGuildBankRepairButton:Hide();
	MerchantFrame:SetWidth(610);
	KrowiV_EmbeddedIgnoreListFrame:Hide();
	KrowiV_EmbeddedJunkListFrame:ShowWithMerchantFrame(true);
end