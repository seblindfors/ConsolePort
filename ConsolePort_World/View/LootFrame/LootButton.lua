local env, db = CPAPI.GetEnv(...);
env.LootButtonMixin = CreateFromMixins(CPActionButtonMixin);
---------------------------------------------------------------
local LOOT_SLOT_ITEM = LOOT_SLOT_ITEM or Enum.LootSlotType and Enum.LootSlotType.Item;
local LOOT_SLOT_CURRENCY = LOOT_SLOT_CURRENCY or Enum.LootSlotType and Enum.LootSlotType.Currency;

local sharedBackdrop, focusedRow;
local function RestoreSharedBackdrop()
	if sharedBackdrop then
		local backdrop = sharedBackdrop;
		sharedBackdrop = nil;
		backdrop:Show()
	end
end

local function ReleaseSharedTooltip()
	RestoreSharedBackdrop()
	if focusedRow and focusedRow.lootTooltip == GameTooltip then
		-- Blizzard may reanchor the same frame to the same button for different content.
		focusedRow.lootTooltip = nil
		focusedRow:OnLeave()
	end
end

-- The shared tooltip can be reused without the loot button losing focus first.
if GameTooltip:HasScript('OnTooltipCleared') then
	GameTooltip:HookScript('OnTooltipCleared', RestoreSharedBackdrop)
end
GameTooltip:HookScript('OnHide', ReleaseSharedTooltip)
hooksecurefunc(GameTooltip, 'SetOwner', ReleaseSharedTooltip)

local function GetTooltip()
	if db('useGlobalLootTooltip') then
		return GameTooltip;
	end
	return ConsolePortLootButtonTooltip or
		db.Alpha.AttachTooltip(CreateFrame('GameTooltip', 'ConsolePortLootButtonTooltip', ConsolePortLootFrame, 'GameTooltipTemplate'))
end

---------------------------------------------------------------
-- Loot button scripts
---------------------------------------------------------------
local LootButton = env.LootButtonMixin;

function LootButton:OnLoad()
	CPAPI.Start(self)
	self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
	self:RegisterForDrag('LeftButton')
	self:SetScript('OnUpdate', nil)
end

function LootButton:OnDragStart()
	self:GetParent():StartMoving()
end

function LootButton:OnDragStop()
	self:GetParent():StopMovingOrSizing()
end

function LootButton:OnClick()
	if not env.nativeLootFallback then
		local slot=self:GetID()
		if env.ObserveLootClick and CPAPI.JournalStage then
			if not pcall(env.ObserveLootClick,env,slot) then CPAPI.JournalStage('lootVisit','unverified','manual read unavailable') end
		end
		LootSlot(slot)
	end
end

function LootButton:OnEnter()
	if env.cleanupHasFocus then return end
	if self.listIndex and ConsolePort:IsCursorActive() then
		local frame=self:GetParent()
		frame:SetFocusByIndex(self.listIndex)
		frame:LayoutRows(self.listIndex,true)
	end
	local slot = self:GetID()
	local slotType = GetLootSlotType(slot)

	if focusedRow then focusedRow:OnLeave() end
	focusedRow = self

	if ( slotType == LOOT_SLOT_ITEM or slotType == LOOT_SLOT_CURRENCY ) then
		local tooltip = GetTooltip()
		tooltip:SetOwner(self, 'ANCHOR_BOTTOMRIGHT', 0, 50)
		if ( slotType == LOOT_SLOT_ITEM ) then
			if env.SetPricedLootTooltip then env:SetPricedLootTooltip(tooltip, slot)
			else tooltip:SetLootItem(slot) end
		else
			tooltip:SetLootCurrency(slot)
		end

		if CPAPI.Scrub(tooltip:IsOwned(self)) then
			if self.collection and slotType == LOOT_SLOT_ITEM then
				tooltip:AddLine('Uncollected '..self.collection, .5, .9, 1)
				tooltip:Show()
			end
			self.lootTooltip = tooltip;
			self.Text:SetAlpha(0)
			self:SetScript('OnUpdate', self.OnUpdate)
		end
	elseif ( slotType == LOOT_SLOT_MONEY ) then
		self:SetClampedSize(330, 50)
	end

	self:LockHighlight()
	self.QuestTexture:SetDrawLayer('HIGHLIGHT', 7)
end

function LootButton:OnLeave()
	if focusedRow == self then focusedRow = nil end
	local tooltip = self.lootTooltip;
	self.lootTooltip = nil;
	self:SetScript('OnUpdate', nil)
	if tooltip and CPAPI.Scrub(tooltip:IsOwned(self)) then
		if tooltip == GameTooltip then
			RestoreSharedBackdrop()
		end
		if tooltip==GameTooltip or not self:GetParent():IsVisible() then tooltip:Hide()
		else tooltip:FadeOut() end
	end
	self.NameFrame:SetSize(300, 50)
	self.Text:SetAlpha(1)
	self:UnlockHighlight()
	self.QuestTexture:SetDrawLayer('OVERLAY')
end

function LootButton:OnUpdate()
	local tooltip = self.lootTooltip;
	if not tooltip or not tooltip:IsShown() or not CPAPI.Scrub(tooltip:IsOwned(self)) then
		return self:OnLeave()
	end

	local width = ( CPAPI.Scrub(tooltip:GetWidth()) or 330 ) + 50;
	local height = CPAPI.Scrub(tooltip:GetHeight()) or 50;
	self:SetClampedSize(width, height)

	local backdrop = tooltip.NineSlice;
	if backdrop and backdrop:IsShown() then
		if tooltip == GameTooltip then
			sharedBackdrop = backdrop;
		end
		backdrop:Hide()
	end

end

function LootButton:SetClampedSize(width, height)
	local w, h = math.max(width, 330), math.max(height, 50)
	local oldW, oldH = self.NameFrame:GetSize()
	if math.abs(oldW - w) > 1 or math.abs(oldH - h) > 1 then self.NameFrame:SetSize(w, h) end
end

function LootButton:OnHide()
	self:OnLeave()
end

db:RegisterCallback('Settings/useGlobalLootTooltip', function()
	if focusedRow and not env.cleanupHasFocus then focusedRow:OnEnter() end
end)

---------------------------------------------------------------
-- Content handling
---------------------------------------------------------------
local ParseMoney;
do local MoneyFormatters = {};
	for matchString, textureString in pairs({
		[GOLD_AMOUNT]   = GOLD_AMOUNT_TEXTURE;
		[SILVER_AMOUNT] = SILVER_AMOUNT_TEXTURE;
		[COPPER_AMOUNT] = COPPER_AMOUNT_TEXTURE;
	}) do
		local amountString = matchString:format(0):gsub('0', '(%%d+)')
		local resultString = textureString:format(0, 0, 0):gsub('0', '%%1', 1)
		MoneyFormatters[amountString] = resultString;
	end

	function ParseMoney(str)
		if not str then return '' end
		local new = str;
		for pattern, texture in pairs(MoneyFormatters) do
			new = new:gsub(pattern, texture);
		end
		if (new ~= str) then
			new = new:gsub('\n', ' ');
		end
		return new;
	end
end

function LootButton:SetQuality(itemQuality)
	local colors = ITEM_QUALITY_COLORS[itemQuality];
	if colors then
		self.Text:SetTextColor(colors.r, colors.g, colors.b)
	else
		self.Text:SetTextColor(1, 1, 1)
	end
end

function LootButton:SetText(text)
	self.Text:SetText(text)
end

function LootButton:SetQuestItem(isQuestItem)
	self.QuestTexture:SetShown(isQuestItem)
end

function LootButton:Update()
	local texture, name, quantity, currencyID, quality, locked, isQuestItem, questId, isActive = GetLootSlotInfo(self:GetID())
	self:SetIcon(texture)
	self:SetCount(quantity)
	self:SetQuality(quality)
	local link = GetLootSlotType(self:GetID()) == LOOT_SLOT_ITEM and GetLootSlotLink(self:GetID())
	self.collection = CPAPI.UncollectedLoot(link)
	local label = self.collection and (' |cff80e8ff[New '..self.collection..']|r') or ''
	self:SetText(ParseMoney(name)..label)
	if CPAPI.JournalReadback then CPAPI.JournalReadback('lootLabel',self.Text,self.collection) end
	self:SetQuestItem(isQuestItem)
end
