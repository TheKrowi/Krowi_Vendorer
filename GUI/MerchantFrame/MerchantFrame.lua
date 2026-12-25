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

local function HideRepairButtons()
	MerchantRepairAllButton:Hide();
	MerchantRepairItemButton:Hide();
	MerchantGuildBankRepairButton:Hide();
end

-- Blizzard shows the repair buttons again when the player's money changes, on any tab
hooksecurefunc("MerchantFrame_UpdateRepairButtons", function()
	if MerchantFrame.selectedTab == 3 or MerchantFrame.selectedTab == 4 then
		HideRepairButtons();
	end
end);

-- What the Extended Vendor UI puts around its own grid: its Buyback tab hides the same and shows it again on the Merchant tab
local function HideExtendedVendorUI()
	KrowiEVU_MerchantItemsContainer:HideAll();
	for _, name in ipairs({
		"KrowiEVU_BottomExtensionRightBorder", "KrowiEVU_BottomExtensionLeftBorder", "KrowiEVU_BottomExtensionMidBorder",
		"KrowiEVU_OptionsButton", "KrowiEVU_SearchBox", "KrowiEVU_FilterButton",
		"KrowiEVU_MerchantButtonsInset", "KrowiEVU_MerchantBuybackInset", "KrowiEVU_MerchantEmptyInset"
	}) do
		if _G[name] then
			_G[name]:Hide();
		end
	end
	if KrowiEVU_MerchantButtonsInset then
		MerchantFrameInset:SetPoint("BOTTOM", MerchantMoneyInset, "TOP", 0, 3);
	end
end

-- The lists fill the vendor window, so nothing of the Merchant tab may stay visible over them
local function HideMerchantInfo()
	if KrowiEVU_MerchantItemsContainer then
		HideExtendedVendorUI();
	else
		for i = 1, 12, 1 do
			_G["MerchantItem" .. i]:Hide();
		end
	end
	HideRepairButtons();
	MerchantFrame.FilterDropdown:Hide();
	MerchantSellAllJunkButton:Hide();
	MerchantBuyBackItem:Hide();
	MerchantPrevPageButton:Hide();
	MerchantNextPageButton:Hide();
	MerchantFrameBottomLeftBorder:Hide();
	MerchantPageText:Hide();
	MerchantFrame:SetWidth(610);
end

function merchantFrame.UpdateIgnoreInfo()
	HideMerchantInfo();
	KrowiV_EmbeddedJunkListFrame:Hide();
	KrowiV_EmbeddedIgnoreListFrame:ShowWithMerchantFrame();
end

function merchantFrame.UpdateJunkInfo()
	HideMerchantInfo();
	KrowiV_EmbeddedIgnoreListFrame:Hide();
	KrowiV_EmbeddedJunkListFrame:ShowWithMerchantFrame(true);
end