---------------------------------------------------------------
-- ItemMenu.lua: Popup menu for managing container items
---------------------------------------------------------------
local env, db, _, L = CPAPI.GetEnv(...);
local ItemMenu = db:Register('ItemMenu', CPAPI.EventHandler(ConsolePortItemMenu, {
	'BAG_UPDATE_DELAYED';
	'GET_ITEM_INFO_RECEIVED';
	'MERCHANT_CLOSED';
	'MERCHANT_SHOW';
	'PLAYER_REGEN_DISABLED';
	'PLAYER_TARGET_CHANGED';
	'TRADE_CLOSED';
	'TRADE_SHOW';
}))
---------------------------------------------------------------
local INV_EQ_LOCATIONS = {
	INVTYPE_RANGED         = (CPAPI.IsClassicEraVersion or CPAPI.IsAnniVersion) and {'RANGEDSLOT'};
	INVTYPE_CLOAK          = {'BACKSLOT'};
	INVTYPE_FINGER         = {'FINGER0SLOT',  'FINGER1SLOT'};
	INVTYPE_TRINKET        = {'TRINKET0SLOT', 'TRINKET1SLOT'};
	INVTYPE_WEAPON         = {'MAINHANDSLOT', 'SECONDARYHANDSLOT'};
	INVTYPE_WEAPONMAINHAND = {'MAINHANDSLOT'};
	INVTYPE_2HWEAPON       = {'MAINHANDSLOT'};
	INVTYPE_WEAPONOFFHAND  = {'SECONDARYHANDSLOT'};
	INVTYPE_SHIELD         = {'SECONDARYHANDSLOT'};
	INVTYPE_BAG            = {'BAG0SLOT', 'BAG1SLOT', 'BAG2SLOT', 'BAG3SLOT', CPAPI.IsModernVersion and Enum.BagIndex.ReagentBag};
}; for _, slots in pairs(INV_EQ_LOCATIONS) do
	for i, slot in ipairs(slots) do if slot then
		slots[i] = tonumber(slot) and C_Container.ContainerIDToInventoryID(slot) or CPAPI.GetInventorySlotInfo(slot);
	end end
end
---------------------------------------------------------------
local QUALITY_STANDARD = Enum.ItemQuality.Standard or Enum.ItemQuality.Common;
local QUALITY_GOOD     = Enum.ItemQuality.Uncommon or Enum.ItemQuality.Good;
local BORDER_ATLAS = CPAPI.Proxy({
	[Enum.ItemQuality.Poor]      = 'auctionhouse-itemicon-border-gray';
	[Enum.ItemQuality.Rare]      = 'auctionhouse-itemicon-border-blue';
	[Enum.ItemQuality.Epic]      = 'auctionhouse-itemicon-border-purple';
	[Enum.ItemQuality.Legendary] = 'auctionhouse-itemicon-border-orange';
	[Enum.ItemQuality.Artifact]  = 'auctionhouse-itemicon-border-artifact';
	[Enum.ItemQuality.Heirloom]  = 'auctionhouse-itemicon-border-account';
	[Enum.ItemQuality.WoWToken]  = 'auctionhouse-itemicon-border-account';
	[QUALITY_STANDARD]           = 'auctionhouse-itemicon-border-white';
	[QUALITY_GOOD]               = 'auctionhouse-itemicon-border-green';
}, 'auctionhouse-itemicon-border-gray')
---------------------------------------------------------------
local DEFAULT_BUTTON_INIT = function(self)
	self:SetAttribute(CPAPI.ActionTypeRelease, nil)
	self:SetAttribute(CPAPI.ActionPressAndHold, nil)
	self:SetAttribute('macrotext', nil)
end

local function ReadTarget(target)
	if not target then return end
	local slot = C_Container.GetContainerItemInfo(target.bag, target.slot)
	if not slot or CPAPI.Scrub(slot.itemID) ~= target.id then return end
	if C_Item.GetItemGUID then
		if not target.guid or not CPAPI.Scrub(C_Item.DoesItemExist(target.location))
			or CPAPI.Scrub(C_Item.GetItemGUID(target.location)) ~= target.guid then return end
	elseif target.link and CPAPI.Scrub(slot.hyperlink) ~= target.link then return end
	return slot
end

local function Available(target)
	if InCombatLockdown() or GetCursorInfo() then return end
	local slot = ReadTarget(target)
	if slot and CPAPI.Scrub(slot.isLocked) == false then return slot end
end

local function PickupTarget(target)
	if not Available(target) then return end
	C_Container.PickupContainerItem(target.bag, target.slot)
	local kind, id = GetCursorInfo()
	return kind == 'item' and CPAPI.Scrub(id) == target.id
end

local function collectionCurrent(self)
	local c=self.collection
	if not c or not c.row:IsVisible() then return false end
	if c.kind=='pet' then return c.row.petID==c.id and C_PetJournal.GetPetInfoTableByPetID(c.id)~=nil end
	return c.row.index and select(12,C_MountJournal.GetDisplayedMountInfo(c.row.index))==c.id
end

function ItemMenu:SetCollection(row,kind,id)
	if InCombatLockdown() then return end
	self:ClearUseButton()
	self.collection={row=row,kind=kind,id=id}
	self.target=nil
	self:ReleaseAll()
	local function option(text,enabled,action)
		self:AddCommand(text,'CollectionAction',action,nil,function(button) button:SetEnabled(not not enabled) end)
	end
	local api=C_PetJournal
	local name,icon
	if kind=='pet' then
		local pet=api.GetPetInfoTableByPetID(id)
		if not pet then return self:Hide() end
		name,icon=pet.customName or pet.name,pet.icon
		local unlocked=api.IsJournalUnlocked()
		local available=not api.PetIsRevoked(id) and not api.PetIsLockedForConvert(id)
		if api.PetNeedsFanfare(id) then option(UNWRAP,true,function()PetJournal_UnwrapPet(id)end)
		else
			if available then
				local summoned=api.IsCurrentlySummoned(id)
				option(summoned and PET_DISMISS or BATTLE_PET_SUMMON,summoned or api.PetIsSummonable(id),function()
					if api.IsCurrentlySummoned(id) then api.DismissSummonedPet(id) elseif api.PetIsSummonable(id) then api.SummonPetByGUID(id) end
				end)
				option(BATTLE_PET_RENAME,unlocked,function()
					local dialog=StaticPopup_Show('BATTLE_PET_RENAME',nil,nil,id)
					local editBox=dialog and dialog:GetEditBox()
					if editBox then editBox:SetFocus() end
				end)
			end
			local favorite=api.PetIsFavorite(id)
			if favorite or available then option(favorite and BATTLE_PET_UNFAVORITE or BATTLE_PET_FAVORITE,unlocked,function()
				api.SetFavorite(id,api.PetIsFavorite(id) and 0 or 1)
			end) end
			if api.PetIsTradable(id) then
				option(BATTLE_PET_PUT_IN_CAGE,not api.PetIsSlotted(id) and not api.PetIsHurt(id),function()
					if api.PetIsTradable(id) and not api.PetIsSlotted(id) and not api.PetIsHurt(id) then StaticPopup_Show('BATTLE_PET_PUT_IN_CAGE',nil,nil,id) end
				end)
			end
			if pet.canBattle and available and unlocked and not C_PetBattles.IsInBattle() then
				for slot=1, 3 do -- Retail Pet Journal has three loadout slots.
					local current, _, _, _, locked = api.GetPetLoadOutInfo(slot)
					option(('Team slot %d'):format(slot), not locked and current ~= id, function()
						local _, _, _, _, nowLocked = api.GetPetLoadOutInfo(slot)
						if not nowLocked and api.IsJournalUnlocked() and not C_PetBattles.IsInBattle()
							and not api.PetIsRevoked(id) and not api.PetIsLockedForConvert(id) then
							api.SetPetLoadOutInfo(slot,id)
						end
					end)
				end
			end
		end
	else
		local active,usable,spell
		name,spell,icon,active,usable=C_MountJournal.GetMountInfoByID(id)
		local unwrap=C_MountJournal.NeedsFanfare(id)
		option(unwrap and UNWRAP or active and BINDING_NAME_DISMOUNT or MOUNT,unwrap or active or usable,function()
			if select(12,C_MountJournal.GetDisplayedMountInfo(row.index))~=id then return end
			if unwrap then MountJournal_Select(row.index) end
			MountJournalMountButton_UseMount(id)
		end)
		if not unwrap then
			local fav,can=C_MountJournal.GetIsFavorite(row.index)
			option(fav and BATTLE_PET_UNFAVORITE or BATTLE_PET_FAVORITE,can,function()
				if select(12,C_MountJournal.GetDisplayedMountInfo(row.index))~=id then return end
				local was,allowed=C_MountJournal.GetIsFavorite(row.index)
				if allowed then C_MountJournal.SetIsFavorite(row.index,not was) end
			end)
		end
	end
	self.Name:SetText(name)
	self.Name:SetTextColor(1,1,1)
	self.Portrait.Icon:SetTexture(icon)
	self.Tooltip:SetParent(self)
	self.Tooltip:SetOwner(self,'ANCHOR_NONE')
	self.Tooltip:SetText(name)
	self.Tooltip:ClearAllPoints()
	self.Tooltip:SetPoint('TOPLEFT',self.tooltipOffsetX,-16)
	self.Tooltip:Show()
	self:Show()
	self:FixHeight()
	self:RedirectCursor()
end

function ItemMenu:CollectionAction(action)
	if not collectionCurrent(self) then return self:Hide() end
	self:Hide()
	action()
end

function ItemMenu:CanExecuteCommand()
	if self.collection then return not InCombatLockdown() and collectionCurrent(self) end
	return self:IsShown() and not InCombatLockdown() and ReadTarget(self.target)
end

function ItemMenu:SetItem(bagID, slotID)
	self.collection=nil
	self:CloseSplit()
	self:SetBagAndSlot(bagID, slotID)
	self:SetItemLocation(self)
	local slot = C_Container.GetContainerItemInfo(bagID, slotID)
	local itemID = slot and CPAPI.Scrub(slot.itemID)
	if not itemID and C_Container.GetContainerItemID then
		itemID = CPAPI.Scrub(C_Container.GetContainerItemID(bagID, slotID))
	end
	if type(itemID) ~= 'number' or itemID <= 0 then return self:Hide() end
	local location = ItemLocation:CreateFromBagAndSlot(bagID, slotID)
	self.target = {sourceNode=(CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and db.Cursor and db.Cursor:GetCurrentNode(),bag=bagID, slot=slotID, id=itemID, location=location,
		link=slot and CPAPI.Scrub(slot.hyperlink),
		guid=C_Item.GetItemGUID and CPAPI.Scrub(C_Item.DoesItemExist(location)) and CPAPI.Scrub(C_Item.GetItemGUID(location))}
	self:DrawItem(slot, itemID, true)
end

function ItemMenu:DrawItem(slot, itemID, opening)
	local quality = (slot and CPAPI.Scrub(slot.quality)) or QUALITY_STANDARD
	local color = ITEM_QUALITY_COLORS[quality]
	local name = C_Item.GetItemNameByID and CPAPI.Scrub(C_Item.GetItemNameByID(itemID))
	self.waitingForData = not name or (C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID))
	self.Name:SetText(name or (slot and CPAPI.Scrub(slot.hyperlink)) or ('Item ' .. itemID))
	if color and color.color then self.Name:SetTextColor(color.color:GetRGB())
	else self.Name:SetTextColor(1, 1, 1) end
	self.Portrait.Icon:SetTexture(slot and CPAPI.Scrub(slot.iconFileID))
	self.Portrait.Border:SetAtlas(BORDER_ATLAS[quality] or BORDER_ATLAS[QUALITY_STANDARD])

	self:SetCommands()
	self:Show()
	if opening then self:RedirectCursor() end
	local ok, failure = pcall(self.SetTooltip, self)
	if not ok then
		self:ClearTooltip()
		if not self.reportedTooltipFailure then
			self.reportedTooltipFailure = true
			print('ConsolePort VR item tooltip: ' .. tostring(failure))
		end
	end
	self:FixHeight()
end

---------------------------------------------------------------
-- Add item commands
---------------------------------------------------------------
function ItemMenu:SetCommands()
	self:ClearUseButton()
	self:ReleaseAll()
	local ok, problem = pcall(self.AddContextCommands, self)
	if not ok and not self.reportedCommandFailure then
		self.reportedCommandFailure = true
		print('ConsolePort VR item options: ' .. tostring(problem))
	end
	self:AddCommand(L'Pick up', 'Pickup')
	self:AddCommand(INSPECT, 'Inspect')
	self:AddCommand(DELETE, 'Delete')
end

function ItemMenu:AddContextCommands()
	if self:IsEquippableItem() then
		self:AddEquipCommands()
	end

	if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and self:IsUsableItem() and not CPAPI.IsMerchantAvailable and not (BankFrame and BankFrame:IsShown()) then
		self:AddCommand(USE, 'UseBagItem', nil, nil, function(row)
			if not self.useButton then
				local button=CreateFrame('Button','ConsolePortBagMenuUse',row,'SecureActionButtonTemplate,SecureHandlerStateTemplate')
				self.useButton=button
				button.nativeActionTarget=true
				button:RegisterForClicks('AnyDown','AnyUp')
				button:SetAttribute('useOnKeyDown',false)
				button:SetAttribute('_onstate-combat',[[ if newstate=='1' then self:SetAttribute('type',nil) end ]])
				RegisterStateDriver(button,'combat','[combat] 1; 0')
				local pressed,serial
				button:SetScript('PreClick',function(b,mouse,down)
					if InCombatLockdown() then return end
					b:SetAttribute('type',nil)
					local target=self.target
					if down then
						pressed=mouse=='LeftButton' and Available(target) and target
						serial=CPAPI.ControllerDisconnectSerial
					elseif pressed and pressed==target and mouse=='LeftButton' and serial==CPAPI.ControllerDisconnectSerial
						and self:IsVisible() and Available(target) then
						b:SetAttribute('item',('%d %d'):format(target.bag,target.slot))
						b:SetAttribute('type','item')
					end
				end)
				button:SetScript('PostClick',function(b,_,down)
					if not down then
						pressed=nil
						if not InCombatLockdown() and b:GetAttribute('type') then b:SetAttribute('type',nil);self:Hide() end
					end
				end)
				button:SetScript('OnHide',function() pressed=nil end)
				button.OnCancelClick=function() self:Hide() end
			end
			row:SetAttribute('nodepass',true)
			local b=self.useButton
			b:SetParent(row)
			b:ClearAllPoints()
			b:SetAllPoints(row)
			b:Show()
		end)
	end
	if self:IsUsableItem() or self:IsEquippableItem() then
		self:AddCommand(L'Place on action bar', 'MapActionBar')
		self:AddUtilityRingCommand()
	end

	if self:IsSellableItem() then
		self:AddCommand(L'Sell', 'Sell')
	end

	if self:IsTradeInitAvailable() then
		self:AddCommand(TRADE, 'Trade', { timer = 0, throttle = 0.2 }, {
			OnUpdate = function(self, elapsed)
				self.data.timer = self.data.timer + elapsed;
				if self.data.timer > self.data.throttle then
					self.data.timer = 0;
					local canTrade = CheckInteractDistance('target', 2)
					self:SetEnabled(canTrade)
					if canTrade then
						self:SetText(TRADE_WITH_QUESTION:format(UnitName('target')))
					end
				end
			end;
		})
	end

	if self:IsSplittableItem() then
		local count, stackCount = self:GetCount(), self:GetStackCount();
		local color = count == stackCount and GREEN_FONT_COLOR or ORANGE_FONT_COLOR;
		local countText = color:WrapTextInColorCode((' (%d / %d)'):format(count, stackCount))
		self:AddCommand(L'Split stack' .. countText, 'Split')
	end

	local e = CPAPI.EnchantActions
	if e and not InCombatLockdown() and e:Learned() then
		local target = e:Bag(ItemLocation:CreateFromBagAndSlot(self:GetBagAndSlot()))
		if e:CanEnchant(target) then self:AddCommand(CREATE_PROFESSION_ENCHANT or 'Enchant','Enchant',target) end
		if e:CanDisenchant(target) then
			self:AddCommand(ROLL_DISENCHANT or C_Spell.GetSpellName(13262),'DisenchantItem',target,nil,function(row)
				if not row.disenchantButton then
					local button=e:CreateDisenchantButton(nil,row,function()
						if row.command=='DisenchantItem' then return row.data end
					end,function() self:Hide() end)
					button:SetAllPoints(row)
					button.OnCancelClick=function() self:Hide() end
					button:SetScript('OnEnter',function() row:LockHighlight() end)
					button:SetScript('OnLeave',function() row:UnlockHighlight() end)
					row.disenchantButton=button
				end
				row:SetAttribute('nodepass',true)
				row:SetAttribute(CPAPI.ActionTypeRelease,nil)
				row.disenchantButton:Show()
			end)
		end
	end
	if not CPAPI.IsRetailVersion and self:IsDisenchantableItem() then
		self:AddCommand(ROLL_DISENCHANT or L'Disenchant', 'Disenchant', {self:GetBagAndSlot()}, nil, function(self)
			local bagID, slotID = unpack(self.data)
			self:SetAttribute(CPAPI.ActionTypeRelease, 'macro')
			self:SetAttribute(CPAPI.ActionPressAndHold, true)
			self:SetAttribute('macrotext', '/cast Disenchant\n/use '..bagID..' '..slotID)
		end)
	end

	if (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.socketItems))
		and ItemSocketingFrame and ItemSocketingFrame:IsVisible() and ItemSocketingFrame.SocketingContainer
		and ItemSocketingFrame.SocketingContainer.SocketFrames
		and select(6,C_Item.GetItemInfoInstant(self:GetItemID())) == Enum.ItemClass.Gem then
		for i, button in ipairs(ItemSocketingFrame.SocketingContainer.SocketFrames) do
			if button.ClickSocketButton and button:IsVisible() and button:IsEnabled() then
				self:AddCommand(('Place in socket %d'):format(i),'PlaceGem',{button=button,session=CPAPI.socketSession})
			end
		end
	end
	if self:HasSockets() then
		self:AddCommand(ITEM_SOCKETING, 'ShowSocket')
	end

	if ConsolePort.ToggleVRCleanupKeep then
		self:AddCommand(ConsolePortCleanupKeep and ConsolePortCleanupKeep[self:GetItemID()]
			and 'Remove cleanup protection' or 'Protect from loot cleanup', 'ToggleCleanupKeep')
	end
end

function ItemMenu:Enchant(target)
	if CPAPI.EnchantActions:Open(target) then self:Hide() end
end
-- The secure child covers the Disenchant row and handles its activation.
function ItemMenu:DisenchantItem() end

function ItemMenu:ToggleCleanupKeep()
	ConsolePort:ToggleVRCleanupKeep(self:GetItemID())
	self:Hide()
end

function ItemMenu:GetEquipCommand(invSlot, i, numSlots)
	local item = GetInventoryItemID('player', invSlot)
	local link = item and CPAPI.GetItemInfo(item).itemLink;
	return {
		text =  link and (REPLACE..' '..link)
				or numSlots > 1 and EQUIPSET_EQUIP .. (' (%s/%s %s)'):format(i, numSlots, SLOT_ABBR)
				or EQUIPSET_EQUIP;
		data = invSlot;
		free = not item;
		handlers = {
			OnEnter = function(self)
				GameTooltip:SetOwner(self, 'ANCHOR_BOTTOMRIGHT')
				GameTooltip:SetInventoryItem('player', invSlot)
				GameTooltip:Show()
				self:LockHighlight()
			end;
			OnLeave = function(self)
				GameTooltip:Hide()
				self:UnlockHighlight()
			end;
		};
	}
end

function ItemMenu:AddEquipCommands()
	local slots = INV_EQ_LOCATIONS[self:GetInventoryLocation()] or {self:GetInventoryType()}
	local commands = {}
	local foundFree = false

	for i, slot in ipairs(slots) do
		local command = self:GetEquipCommand(slot, i, #slots)
		if ( command.free and not foundFree ) then
			foundFree = true
			tinsert(commands, 1, command)
		else
			tinsert(commands, command)
		end
	end
	-- add in order (make sure 'Equip' comes first)
	for i, command in ipairs(commands) do
		self:AddCommand(command.text, 'Equip', command.data, command.handlers)
	end
end

local managedDestinations = {Addons=true,BattlePets=true,Mounts=true,Pings=true,Professions=true,Smart=true,TargetMarkers=true,Travel=true}
function ItemMenu:AddUtilityRingCommand()
	local link = self:GetLink()
	if not link then return end
	local action = {
		type = 'item';
		item = link;
		link = link;
	};

	for key in db.table.spairs(ConsolePort:GetRingsData()) do
		local isUniqueAction, existingIndex = ConsolePort:IsUniqueRingAction(key, action)
		if not managedDestinations[key] and isUniqueAction then
			self:AddCommand(L('Add to %s', db.Bindings:ConvertRingSetIDToDisplayName(key)), 'RingBind', {key, action})
		elseif not managedDestinations[key] and existingIndex then
			self:AddCommand(L('Remove from %s', db.Bindings:ConvertRingSetIDToDisplayName(key)), 'RingClear', {key, action})
		end
	end
end

-- All command rows form a chain below the tooltip. Measure that chain in
-- local units, including its one-pixel overlaps, even before the first draw.
function ItemMenu:FixHeight()
	local count = self:GetNumActive()
	if count == 0 then return end
	local height = 32 + self.Tooltip:GetHeight() + self.bottomPadding
	for i = 1, count do
		height = height + self:GetObjectByIndex(i):GetHeight()
	end
	height=height-(count-1)
	self:SetHeight(height)
	self.normalMenuScale=self.normalMenuScale or self:GetScale()
	local parent=self:GetParent()
	self:SetScale(math.min(self.normalMenuScale,(UIParent:GetHeight()-24)*UIParent:GetEffectiveScale()/(parent:GetEffectiveScale()*height)))
	self:SetClampedToScreen(true)
end

function ItemMenu:AddCommand(text, command, data, handlers, init)
	local widget, newObj = self:Acquire(self:GetNumActive() + 1)
	local anchor = self:GetObjectByIndex(self:GetNumActive() - 1)

	if newObj then
		widget:OnLoad()
	end

	if widget.disenchantButton then
		widget.disenchantButton:Hide()
		widget:SetAttribute('nodepass',nil)
	end
	DEFAULT_BUTTON_INIT(widget)
	widget:SetCommand(text, command, data, handlers, init)
	widget:ClearAllPoints()
	widget:SetPoint('TOPLEFT', anchor or self.Tooltip, 'BOTTOMLEFT', anchor and 0 or self.buttonOffsetX, anchor and 1 or -16)
	widget:Show()
end

---------------------------------------------------------------
-- Tooltip
---------------------------------------------------------------
ItemMenu.Tooltip = db.Alpha.AttachTooltip(ConsolePortPopupMenuTooltip);

function ItemMenu:SetTooltip()
	local tooltip = self.Tooltip
	tooltip:SetParent(self)
	tooltip:SetOwner(self, 'ANCHOR_NONE')
	local bag, slot = self:GetBagAndSlot()
	if ConsolePort.SetVRBagTooltip then ConsolePort:SetVRBagTooltip(tooltip, bag, slot)
	else tooltip:SetBagItem(bag, slot) end
	tooltip:Show()
	if tooltip.Readjust then tooltip:Readjust() end
	tooltip:ClearAllPoints()
	tooltip:SetPoint('TOPLEFT', self.tooltipOffsetX, -16)
	if tooltip.TopOverlay and tooltip.TopOverlay:IsShown() then
		tooltip.TopOverlay:ClearAllPoints()
		tooltip.TopOverlay:SetPoint('BOTTOM', self, 'TOP', 0, -16)
	end
	if tooltip.BottomOverlay and tooltip.BottomOverlay:IsShown() then
		tooltip.BottomOverlay:ClearAllPoints()
		tooltip.BottomOverlay:SetPoint('TOP', self, 'BOTTOM', 0, 30)
	end
end

function ItemMenu:ClearTooltip()
	self.Tooltip:Hide()
end

---------------------------------------------------------------
-- API
---------------------------------------------------------------
function ItemMenu:GetSpellID()
	return C_Item.GetItemSpell(self:GetItemID())
end

function ItemMenu:GetLink()
	local slot = ReadTarget(self.target)
	return slot and CPAPI.Scrub(slot.hyperlink) or CPAPI.GetItemInfo(self:GetItemID()).itemLink
end

function ItemMenu:GetQuality()
	return CPAPI.GetItemInfo(self:GetItemID()).itemQuality;
end

function ItemMenu:GetCount()
	return CPAPI.GetContainerItemInfo(self:GetBagAndSlot()).stackCount;
end

function ItemMenu:GetStackCount()
	return CPAPI.GetItemInfo(self:GetItemID()).itemStackCount;
end

function ItemMenu:GetInventoryLocation()
	return CPAPI.GetItemInfo(self:GetItemID()).itemEquipLoc;
end

function ItemMenu:HasNoValue()
	return CPAPI.GetContainerItemInfo(self:GetBagAndSlot()).hasNoValue;
end

function ItemMenu:HasSockets()
	return C_Item.GetItemNumSockets and (C_Item.GetItemNumSockets(self.target and self.target.link or self:GetItemID()) or 0) > 0;
end

function ItemMenu:IsSplittableItem()
	return (self:GetStackCount() or 0) > 1 and (self:GetCount() or 0) > 1
end

function ItemMenu:IsEquippableItem()
	return C_Item.IsEquippableItem(self:GetItemID())
end

function ItemMenu:IsUsableItem()
	return CPAPI.HasInventoryUse(self:GetItemID(),self:GetBagAndSlot())
end

function ItemMenu:IsSellableItem()
	return CPAPI.IsMerchantAvailable and not self:HasNoValue()
end

function ItemMenu:IsTradeInitAvailable()
	local contextData = { unit = 'target' };
	return UnitPopupSharedUtil and UnitExists('target') and UnitPopupSharedUtil.CanCooperate(contextData)
		and UnitPopupSharedUtil.IsPlayer(contextData)
		and not CPAPI.IsTradeAvailable; -- trade window is not open
end

function ItemMenu:IsDisenchantableItem()
	return CPAPI.CanPlayerDisenchantItem(self:GetItemID())
end

---------------------------------------------------------------
-- Commands
---------------------------------------------------------------
function ItemMenu:Pickup()
	PickupTarget(self.target)
	self:Hide()
end

function ItemMenu:MapActionBar()
	local target = self.target
	self:Hide()
	env.ShowActionPlacer('item', nil, target.id, target.bag, target.slot, function() return Available(target) end)
end

function ItemMenu:Inspect()
	local link = self:GetLink()
	if CPAPI.IsModernVersion then
		if DressUpItemLocation(self) or DressUpLink(link) then
			return self:Hide()
		end
	else
		if DressUpItemLink(link) or DressUpBattlePetLink(link) or DressUpMountLink(link) then
			return self:Hide()
		end
	end
end

function ItemMenu:Disenchant()
	-- Execution handled by macro
	self:Hide()
end

local function DeleteStack(target, count)
	local slot = Available(target)
	if slot and count and CPAPI.Scrub(slot.stackCount) == count and PickupTarget(target) then
		DeleteCursorItem()
	end
end

StaticPopupDialogs.CONSOLEPORT_DELETE_BAG_STACK = {
	text = DELETE_ITEM; button1 = YES; button2 = NO;
	timeout = 0; whileDead = true; hideOnEscape = true; exclusive = true; showAlert = true;
	OnAccept = function(_, data) DeleteStack(data.target, data.count) end;
}

function ItemMenu:Delete()
	local target = self.target
	local slot = Available(target)
	if not slot then return end
	local count, quality = CPAPI.Scrub(slot.stackCount), CPAPI.Scrub(slot.quality)
	local link = CPAPI.Scrub(slot.hyperlink)
	local confirm = not quality or quality > QUALITY_STANDARD or self:IsUsableItem()
		or (C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(target.id))
	local returnToNode = self.returnToNode
	self:Hide()
	if confirm then
		ConsolePort:SetCursorNode(returnToNode, false, true)
		local popup = StaticPopup_Show('CONSOLEPORT_DELETE_BAG_STACK', link or ('item:'..target.id), nil, {target=target, count=count})
		if popup then ConsolePort:SetCursorNode(popup.button1 or popup:GetButton1(), false, true) end
	else
		DeleteStack(target, count)
	end
end

function ItemMenu:Equip(slot)
	if self:IsEquippableItem() and PickupTarget(self.target) then
		EquipCursorItem(slot or self:GetInventoryType())
	end
	self:Hide()
end

function ItemMenu:ClearUseButton()
	if self.useButton then
		self.useButton:Hide()
		self.useButton:GetParent():SetAttribute('nodepass',nil)
	end
end

-- The protected child owns activation for this row.
ItemMenu.UseBagItem = nop

function ItemMenu:Sell()
	-- confirm to ensure item isn't used
	if Available(self.target) and self:IsSellableItem() then
		C_Container.UseContainerItem(self:GetBagAndSlot())
	end
	self:Hide()
end

function ItemMenu:Trade()
	if self:IsTradeInitAvailable() and PickupTarget(self.target) then InitiateTrade('target') end
	self:Hide()
end

function ItemMenu:Split()
	if not Available(self.target) then return end
	self.splitTarget = self.target
	CPAPI.OpenStackSplitFrame(self:GetCount(), self, 'TOP', 'BOTTOM')
end

function ItemMenu:SplitStack(count)
	local target = self.splitTarget
	self.splitTarget = nil
	local slot = target == self.target and Available(target)
	local size = slot and CPAPI.Scrub(slot.stackCount)
	if not self:IsShown() or not size or type(count) ~= 'number' or count < 1 or count > size or count % 1 ~= 0 then return end
	C_Container.SplitContainerItem(target.bag, target.slot, count)
	self:Hide()
end

function ItemMenu:PlaceGem(choice)
	local button = choice.button
	if CPAPI.socketSession ~= choice.session or not button:IsVisible() or not button:IsEnabled() then return end
	if PickupTarget(self.target) then
		button:ClickSocketButton()
		if GetCursorInfo() then ClearCursor() end
		self:Hide()
		if db.Cursor then db.Cursor:SetCurrentNodeIfActive(button) end
	end
end

function ItemMenu:ShowSocket()
	if not Available(self.target) then return end
	if CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.socketItems) then
		CPAPI.socketReturnNode = self.target.sourceNode
	end
	C_Container.SocketContainerItem(self:GetBagAndSlot())
	self:Hide()
end

function ItemMenu:RingBind(data)
	local setID, action = unpack(data)
	if ConsolePort:SetPendingRingAction(setID, action) then
		ConsolePort:PostPendingRingAction()
	end
	self:Hide()
end

function ItemMenu:RingClear(data)
	local setID, action = unpack(data)
	if ConsolePort:SetPendingRingRemove(setID, action) then
		ConsolePort:PostPendingRingAction()
	end
	self:Hide()
end

---------------------------------------------------------------
-- Handlers and init
---------------------------------------------------------------
function ItemMenu:Refresh()
	if self.collection then return end
	local slot = ReadTarget(self.target)
	if not slot then return self:Hide() end
	if self.splitTarget and StackSplitFrame and StackSplitFrame.owner == self and StackSplitFrame:IsShown()
		and StackSplitFrame.UpdateStackSplitFrame then
		local count = CPAPI.Scrub(slot.stackCount)
		if count then StackSplitFrame:UpdateStackSplitFrame(count) end
	end
	self:DrawItem(slot, self.target.id)
end

function ItemMenu:GET_ITEM_INFO_RECEIVED(id, success)
	if success and self.target and self.target.id == id and self.waitingForData then
		self:Refresh()
	end
end

function ItemMenu:OnShow()
	CPAPI.RegisterFrameForEvents(self, self.Events)
end

function ItemMenu:OnHide()
	local c=self.collection
	if c and collectionCurrent(self) then ConsolePort:SetCursorNodeIfActive(c.row) end
	self.collection=nil
	self.target = nil
	self:CloseSplit()
	self:UnregisterAllEvents()
end

function ItemMenu:CloseSplit()
	self.splitTarget = nil
	if StackSplitFrame and StackSplitFrame.owner == self and StackSplitFrame:IsShown() then
		StackSplitFrame:Hide()
	end
end

function ItemMenu:PLAYER_REGEN_DISABLED()
	self:Hide()
end

ItemMenu.BAG_UPDATE_DELAYED    = ItemMenu.Refresh;
ItemMenu.MERCHANT_CLOSED       = ItemMenu.Refresh;
ItemMenu.MERCHANT_SHOW         = ItemMenu.Refresh;
ItemMenu.PLAYER_TARGET_CHANGED = ItemMenu.Refresh;
ItemMenu.TRADE_CLOSED          = ItemMenu.Refresh;
ItemMenu.TRADE_SHOW            = ItemMenu.Refresh;

---------------------------------------------------------------
ItemMenu:UnregisterAllEvents()
ItemMenu:HookScript('OnHide', ItemMenu.OnHide)
ItemMenu:HookScript('OnShow', ItemMenu.OnShow)
ItemMenu:SetAttribute('nodepass', true)
ItemMenu:CreateFramePool('Button', 'CPPopupButtonTemplate', db.PopupMenuButton)
---------------------------------------------------------------
GameMenuFrame:HookScript('OnShow', GenerateClosure(ItemMenu.Hide, ItemMenu))
