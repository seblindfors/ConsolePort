---------------------------------------------------------------
-- Hooks
---------------------------------------------------------------
-- Hooks for the interface cursor to do magic things.

local env, db, _, L = CPAPI.GetEnv(...)
local Hooks = db:Register('Hooks', {}, true); env.Hooks = Hooks;
local Hooknode = {};

function Hooks:GetCollectionRow(node)
	if not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures) or not node or not node.GetParent then return end
	for i=1,2 do
		if node:IsForbidden() then return end
		if (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures.petOptions and PetJournal_UnwrapPet)) and PetJournal and PetJournal:IsVisible() and PetJournalListItemMixin and node.OnClick==PetJournalListItemMixin.OnClick then
			local id=CPAPI.Scrub(node.petID)
			if id then return node,'pet',id end
		end
		if (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures.mountOptions and MountJournal_Select and MountJournalMountButton_UseMount)) and MountJournal and MountJournal:IsVisible() and node.DragButton then
			local index,id=CPAPI.Scrub(node.index),CPAPI.Scrub(node.mountID)
			if type(index)=='number' and type(id)=='number' then
				local owned,current=select(11,C_MountJournal.GetDisplayedMountInfo(index))
				if owned and current==id then return node,'mount',id end
			end
		end
		node=node:GetParent()
		if not node then break end
	end
end

local watchedBankTabs = setmetatable({}, {__mode='k'})
function Hooks:WatchBankTabTooltip(tab)
	if watchedBankTabs[tab] then return end
	watchedBankTabs[tab] = true
	hooksecurefunc(tab, 'ShowTooltip', function(owner)
		if db.Cursor.hoveredNode ~= owner or not GameTooltip:IsOwned(owner) then return end
		local prompt = Hooks:GetSpecialActionPrompt('Tab settings')
		if prompt then
			GameTooltip:AddLine(prompt)
			GameTooltip:Show()
		end
	end)
end

function Hooks:GetBankSettingsTab(node)
	if not BankPanelTabMixin or not BankFrame or not BankFrame:IsShown() or not node or node:IsForbidden() then return end
	if node.OnClick == BankPanelTabMixin.OnClick and node.tabData and node.GetBankTabSettingsMenu and node.IsPurchaseTab and node:IsVisible() and not node:IsPurchaseTab() then return node end
end

local registeredBankMenu, returnBankTab, returnBankID
local function openBankSettings(tab)
	local menu = tab:GetBankTabSettingsMenu()
	local id = tab.tabData.ID
	tab:OnClick('RightButton')
	if not menu:IsShown() or menu:GetSelectedTabID() ~= id then return end
	returnBankTab, returnBankID = tab, id
	if registeredBankMenu ~= menu then
		ConsolePort:AddInterfaceCursorFrame(menu)
		registeredBankMenu = menu
		menu:HookScript('OnHide',function()
			local previous, previousID = returnBankTab, returnBankID
			returnBankTab, returnBankID = nil, nil
			RunNextFrame(function()
				if previous and not menu:IsShown() and not InCombatLockdown() and Hooks:GetBankSettingsTab(previous)
					and previous.tabData.ID == previousID and not GetCurrentKeyBoardFocus() then
					for _, name in ipairs(env.StaticPopupStack) do
						if _G[name] and _G[name]:IsVisible() then return end
					end
					ConsolePort:SetCursorNodeIfActive(previous)
				end
			end)
		end)
	end
	local edit = menu.BorderBox.IconSelectorEditBox
	if edit:HasFocus() then edit:ClearFocus() end
	ConsolePort:SetCursorNodeIfActive(menu.BorderBox.OkayButton)
end

function Hooks:OnNodeLeave()
	if self.ClearSetHint then self:ClearSetHint() end
	if self.collectionHints then self.collectionHints:ToggleHintFocus(self.collectionOwner,false);self.collectionHints,self.collectionOwner=nil,nil end
	self.dressupItem,
	self.bagLocation,
	self.inventorySlotID, self.inspectOwner,
	self.spellID, self.spellOwner, self.spellTooltip, self.spellBookInfo = nil;
end


function Hooks:ProcessInterfaceCursorEvent(button, down, node)
	if down ~= false then return end;
	if self.ConfirmSetDelete and button==db('Settings/UICursorSpecial') and node and not node:IsForbidden() and node.DeleteButton and self:ConfirmSetDelete(node) then return true end
	if self:IsCancelClick(button) then
		local cancelClickHandler = self:GetCancelClickHandler(node)
		if cancelClickHandler then
			cancelClickHandler(node, button, down)
			return true;
		end
	else
		if (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and (CPAPI.ForeverFeatures.enchantItems or CPAPI.ForeverFeatures.socketItems or CPAPI.ForeverFeatures.petOptions or CPAPI.ForeverFeatures.mountOptions or BankPanelTabMixin) and not CPAPI.IsNativeNavigationActive())) and button == db('Settings/UICursorSpecial') and not InCombatLockdown() then
			local tab = BankFrame and self:GetBankSettingsTab(node)
			if tab then openBankSettings(tab); return true end
			local row,kind,id=self:GetCollectionRow(node)
			if row then
				local menu=db.Modules:Demand('ItemMenu')
				if menu then menu:SetCollection(row,kind,id);return true end
			end
			local e = CPAPI.EnchantActions
			local target = e and e:FromNode(node)
			local equipment = node and node:GetName() and node:GetName():match('^Character[%a%d]+Slot$') and node:GetID()
			local link = equipment and GetInventoryItemLink('player',equipment)
			local socketable = link and (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures.socketItems) and (C_Item.GetItemNumSockets(link) or 0) > 0
			local enchantable = target and (target.trade or target.loc:IsEquipmentSlot()) and e:CanEnchant(target)
			if socketable or enchantable then
				MenuUtil.CreateContextMenu(node,function(_,menu)
					if socketable then
						local loc = ItemLocation:CreateFromEquipmentSlot(equipment)
						local guid = C_Item.GetItemGUID(loc)
						menu:CreateButton(ITEM_SOCKETING,function()
							if guid and not InCombatLockdown() and C_Item.DoesItemExist(loc) and C_Item.GetItemGUID(loc)==guid then
								CPAPI.socketReturnNode = node
								SocketInventoryItem(equipment)
							end
						end)
					end
					if enchantable then menu:CreateButton(CREATE_PROFESSION_ENCHANT or 'Enchant',function() e:Open(target) end) end
					if equipment or (target and target.loc) then menu:CreateButton(INSPECT,function() Hooknode.OnInventoryButtonModifiedClick(node,'LeftButton') end) end
				end)
				return true
			end
			local itemLocation = self:GetOccupiedBagLocation(node)
			if itemLocation then
				local menu = db.Modules:Demand('ItemMenu')
				if menu then menu:SetItem(itemLocation:GetBagAndSlot()); return true end
			end
		end
		local specialClickHandler = self:GetSpecialClickHandler(node)
		if specialClickHandler then
			specialClickHandler(node, button, down)
			return true;
		elseif node and node:IsObjectType('EditBox') then
			if node:HasFocus() then
				node:ClearFocus()
			else
				node:SetFocus()
			end
		end
		local itemLocation = CPAPI.IsCamelotVersion and self:GetOccupiedBagLocation(node) or self:GetItemLocationFromNode(node)
		if itemLocation and not InCombatLockdown() then
			local menu = db.Modules:Demand('ItemMenu')
			if menu then
				menu:SetItem(itemLocation:GetBagAndSlot())
				return true
			end
		end
		if self.inventorySlotID then
			if CPAPI.IsCamelotVersion and (InCombatLockdown() or not node or node:IsForbidden()
				or node ~= self.inspectOwner or not node.GetID or node:GetID() ~= self.inventorySlotID or not node:IsVisible()
				or not PaperDollItemSlotButton_OnModifiedClick or not C_ItemSocketInfo
				or not C_ItemSocketInfo.GetSocketItemInfo) then return end
			Hooknode.OnInventoryButtonModifiedClick(node, 'LeftButton')
			return true;
		elseif self.dressupItem then
			Hooknode.OnDressupButtonModifiedClick(node, 'LeftButton')
			return true;
		elseif self.bagLocation then
			PickupBagFromSlot(self.bagLocation)
		elseif self.spellID and self:IsPendingSpellCurrent(node) then
			local menu = db.Modules:Demand('SpellMenu')
			if menu then
				menu:SetSpell(self.spellID)
			end
		elseif ConsolePort:HasPendingRingAction() then
			return ConsolePort:PostPendingRingAction()
		end
	end
end

function Hooks:ProcessInterfaceClickEvent(script, node)
	if (script == 'OnMouseUp') then
		if GetCursorInfo() then
			local isActionButton = (node:IsProtected() and node:GetAttribute('type') == 'action')
			local actionID = isActionButton and (node.CalculateAction and node:CalculateAction() or node:GetAttribute('action'))
			if actionID then
				PlaceAction(actionID)
				return true;
			end
		elseif self:IsModifiedClick() then
			-- HACK: identify a container slot button
			if (node.UpdateTooltip and node.UpdateTooltip == ContainerFrameItemButton_OnUpdate) then
				Hooknode.OnContainerButtonModifiedClick(node, 'LeftButton')
				return true;
			end
		end
	end
end

function Hooks:IsModifiedClick()
	return db.Gamepad:HasModifierHeld();
end

function Hooks:IsCancelClick(button)
	return button == db('UICursorCancel');
end

function Hooks:GetSpecialClickHandler(node)
	return node and (node.OnSpecialClick or node:GetAttribute(env.Attributes.SpecialClick));
end

function Hooks:GetCancelClickHandler(node)
	local flyout=EquipmentFlyoutFrame
	if flyout and flyout:IsVisible() and EquipmentFlyout_Hide and node then
		local current=node
		while current and current~=UIParent and not current:IsForbidden() do
			if current==flyout then return EquipmentFlyout_Hide end
			current=current:GetParent()
		end
	end
	return node and (node.OnCancelClick or node:GetAttribute(env.Attributes.CancelClick));
end


---------------------------------------------------------------
-- Special handling for container item buttons
---------------------------------------------------------------
do  local IsWidget, GetID, GetParent, GetScript =
		C_Widget.IsFrameWidget, UIParent.GetID, UIParent.GetParent, UIParent.GetScript;

	local TryIdentifyContainerSlot = CPAPI.IsModernVersion and function(node)
		return node.GetBagID and (node.GetSlotAndBagID or node.UpdateTooltip or node.GetItemLocation);
	end or function(node)
		-- Since the classic container slot buttons are hard to identify by script or inheritance,
		-- we have to rely on some reasonably unique property for identification.
		return not not node.JunkIcon and not not node.SplitStack;
	end

	local function occupiedLocation(bag, slot)
		bag, slot = CPAPI.Scrub(bag, slot)
		if type(bag) ~= 'number' or type(slot) ~= 'number' or slot < 1 then return end
		local id = C_Container.GetContainerItemID and CPAPI.Scrub(C_Container.GetContainerItemID(bag, slot))
		if not id then
			local info = C_Container.GetContainerItemInfo(bag, slot)
			id = info and CPAPI.Scrub(info.itemID)
		end
		local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
		if type(id) == 'number' and id > 0 then return location end
		if C_Item.DoesItemExist and CPAPI.Scrub(C_Item.DoesItemExist(location)) then return location end
	end

	local function readBagPosition(node)
		local location
		if node.GetSlotAndBagID then
			local slot, bag = node:GetSlotAndBagID()
			location = occupiedLocation(bag, slot)
			if location then return location end
		end
		if node.GetBagID and node.GetID then
			location = occupiedLocation(node:GetBagID(), node:GetID())
			if location then return location end
		end
		if node.GetItemLocation then
			location = node:GetItemLocation()
			if location and location.IsBagAndSlot and location:IsBagAndSlot() then
				location = occupiedLocation(location:GetBagAndSlot())
				if location then return location end
			end
		end
		return occupiedLocation(node.bagID, node.slotIndex)
	end

	function Hooks:GetOccupiedBagLocation(node)
		if not node or not IsWidget(node) or node:IsForbidden() then return end
		if node.GetSlotAndBagID then
			local ok, slot, bag = pcall(node.GetSlotAndBagID, node)
			if not ok then return end
			bag, slot = CPAPI.Scrub(bag, slot)
			if type(bag) == 'number' and type(slot) == 'number' then return occupiedLocation(bag, slot) end
			if ContainerFrameItemButtonMixin and node.GetSlotAndBagID == ContainerFrameItemButtonMixin.GetSlotAndBagID then return end
		end
		local tip = GameTooltip
		if tip and not tip:IsForbidden() and tip.GetPrimaryTooltipInfo and tip:IsOwned(node) then
			local info = tip:GetPrimaryTooltipInfo()
			if info and (info.getterName == 'GetBagItem' or info.getterName == 'GetBagItemChild') and info.getterArgs then
				local location = occupiedLocation(info.getterArgs[1], info.getterArgs[2])
				if location then return location end
			end
		end
		local ok, location = pcall(readBagPosition, node)
		if ok then return location end
	end

	local TryIdentifyContainerBag = function(node)
		return GetScript(node, 'OnEnter') == ContainerFramePortraitButton_OnEnter and GetID(node) ~= 0;
	end

	function Hooks:GetItemLocationFromNode(node)
		if not node or not IsWidget(node) or not TryIdentifyContainerSlot(node) then return end
		local bag, slot
		if CPAPI.IsModernVersion then
			bag, slot = CPAPI.Scrub(node:GetBagID(), node:GetID())
		else
			bag, slot = GetID(GetParent(node)), GetID(node)
		end
		if type(bag) == 'number' and type(slot) == 'number' and slot > 0
			and C_Container.GetContainerItemInfo(bag, slot) then
			return ItemLocation:CreateFromBagAndSlot(bag, slot)
		end
	end

	function Hooks:GetBagLocationFromNode(node)
		return IsWidget(node) and TryIdentifyContainerBag(node) and
			C_Container.ContainerIDToInventoryID(node:GetID());
	end
end

---------------------------------------------------------------
-- Prompts
---------------------------------------------------------------
function Hooks:IsPromptProcessingValid(node)
	return node and node.GetAttribute and not InCombatLockdown()
		and db.Cursor:IsCurrentNode(node)
		and not node:GetAttribute(env.Attributes.DisableHooks)
end

function Hooks:GetSpecialActionPrompt(text)
	local device = db('Gamepad/Active')
	return device and device:GetTooltipButtonPrompt(
		db('Settings/UICursorSpecial'),
		L(text), 64
	);
end

function Hooks:GetRightActionPrompt(text)
	local device = db('Gamepad/Active')
	return device and device:GetTooltipButtonPrompt(
		db('Settings/UICursorRightClick'),
		L(text), 64
	);
end

function Hooks:AddItemMenuPrompt(tooltip)
	local prompt = self:GetSpecialActionPrompt(OPTIONS)
	if prompt then
		tooltip:AddLine(prompt)
		tooltip:Show()
	end
end

function Hooks:SetUseItemPrompt(tooltip, text)
	local prompt = self:GetRightActionPrompt(text)
	if prompt then
		tooltip:AddLine(prompt)
		tooltip:Show()
	end
end

function Hooks:SetSellItemPrompt(tooltip, itemLocation)
	local bagID, slotID = itemLocation:GetBagAndSlot()
	if bagID and slotID then
		local item = CPAPI.GetContainerItemInfo(bagID, slotID)
		if item and CPAPI.Scrub(item.hasNoValue) == false then
			local prompt = self:GetRightActionPrompt(L'Sell')
			if prompt then
				tooltip:AddLine(prompt)
				tooltip:Show()
			end
		end
	end
end

function Hooks:IsPendingSpellCurrent(node)
	if InCombatLockdown() or node ~= self.spellOwner or not node or not self.spellTooltip:IsShown()
		or self.spellTooltip:GetOwner() ~= node then return false end
	if self.spellBookInfo then
		local parent = node:GetParent()
		return parent and parent.spellBookItemInfo == self.spellBookInfo
			and CPAPI.Scrub(self.spellBookInfo.spellID) == self.spellBookID
	end
	return true
end

function Hooks:SetPendingSpellMenu(tooltip, spellID)
	self.spellOwner, self.spellTooltip = tooltip:GetOwner(), tooltip
	local parent = self.spellOwner and self.spellOwner:GetParent()
	self.spellBookInfo = parent and parent.spellBookItemInfo
	self.spellBookID = self.spellBookInfo and CPAPI.Scrub(self.spellBookInfo.spellID)
	self.spellID = spellID;
	local prompt = self:GetSpecialActionPrompt(OPTIONS)
	if prompt then
		tooltip:AddLine(prompt)
		tooltip:Show()
	end
end

function Hooks:SetPendingBagPickup(tooltip, bagLocation)
	self.bagLocation = bagLocation;
	local prompt = self:GetSpecialActionPrompt(L'Pickup')
	if prompt then
		tooltip:AddLine(prompt)
		tooltip:Show()
	end
end

function Hooks:SetPendingActionToUtilityRing(tooltip, owner, action)
	if owner.ignoreUtilityRing then
		return
	end

	self.pendingAction = action;
	if ConsolePort:SetPendingRingAction(1, action) then
		if tooltip then
			local prompt = self:GetSpecialActionPrompt('Add to Utility Ring')
			if prompt then
				tooltip:AddLine(prompt)
				tooltip:Show()
			end
		end
	else
		local _, existingIndex = ConsolePort:IsUniqueRingAction(1, action)
		if existingIndex then
			ConsolePort:SetPendingRingRemove(1, action)
			if tooltip then
				local prompt = self:GetSpecialActionPrompt('Remove from Utility Ring')
				if prompt then
					tooltip:AddLine(prompt)
					tooltip:Show()
				end
			end
		end
	end
end

function Hooks:SetPendingDressupItem(tooltip, item)
	self.dressupItem = item;
	if tooltip then
		local prompt = self:GetSpecialActionPrompt(INSPECT)
		if prompt then
			tooltip:AddLine(prompt)
			tooltip:Show()
		end
	end
end

function Hooks:SetPendingInspectItem(tooltip, item)
	if tonumber(item) then
		self.inventorySlotID = item;
		if CPAPI.IsCamelotVersion then self.inspectOwner = tooltip and tooltip:GetOwner() end
		if tooltip then
			local prompt = self:GetSpecialActionPrompt(('%s / %s'):format(INSPECT, ARTIFACTS_PERK_TAB or SOCKET_GEMS))
			if prompt then
				tooltip:AddLine(prompt)
				tooltip:Show()
			end
		end
		return
	end
end


do -- Tooltip hooking
	local bagPrompted = setmetatable({}, {__mode = 'k'})
	-- Some appearance tokens also pass IsEquippableItem. An on-use spell
	-- alone is insufficient: actual equipment (such as a trinket) can have one.
	local function LearnsAppearance(itemID)
		if not (C_Item.GetItemLearnTransmogSet and C_Item.IsCosmeticItem and C_Item.IsConsumableItem
			and C_Item.GetItemSpell and C_Item.GetItemInfoInstant) then return false end
		local setID = CPAPI.Scrub(C_Item.GetItemLearnTransmogSet(itemID))
		if setID and setID > 0 then return true end
		return CPAPI.Scrub(C_Item.IsCosmeticItem(itemID))
			and CPAPI.Scrub(C_Item.GetItemSpell(itemID))
			and (CPAPI.Scrub(C_Item.IsConsumableItem(itemID))
				or CPAPI.Scrub(select(4, C_Item.GetItemInfoInstant(itemID))) == '')
	end
	local function AddBagPrompts(tip, location)
		if bagPrompted[tip] or not location then return end
		bagPrompted[tip] = true
		local bag, slot = location:GetBagAndSlot()
		local itemID = C_Container.GetContainerItemID and CPAPI.Scrub(C_Container.GetContainerItemID(bag, slot))
		if not itemID then
			local item = C_Container.GetContainerItemInfo(bag, slot)
			itemID = item and CPAPI.Scrub(item.itemID)
		end
		if BankFrame and BankFrame:IsShown() and BankFrame.GetActiveBankType and C_Bank and C_Bank.CanUseBank then
			local bankType = BankFrame:GetActiveBankType()
			if bankType and C_Bank.CanUseBank(bankType) and
				(bag < 0 or bag > (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or math.huge) or C_Bank.IsItemAllowedInBankType and C_Bank.IsItemAllowedInBankType(bankType, location)) then
				Hooks:SetUseItemPrompt(tip, MOVE or 'Move')
			end
		elseif CPAPI.IsMerchantAvailable then
			Hooks:SetSellItemPrompt(tip, location)
		elseif itemID and C_Item.IsEquippableItem(itemID) then
			Hooks:SetUseItemPrompt(tip, LearnsAppearance(itemID) and USE or EQUIPSET_EQUIP or USE)
		elseif itemID and CPAPI.HasInventoryUse(itemID,bag,slot) then
			Hooks:SetUseItemPrompt(tip, USE)
		end
		local e = CPAPI.EnchantActions
		if e then e:Prompts(tip,e:Bag(location)) end
		Hooks:AddItemMenuPrompt(tip)
	end

	local function OnAnyBagTooltip(tip, focusedNode)
		if tip:IsForbidden() or InCombatLockdown() then return end
		local info = tip.GetProcessingTooltipInfo and tip:GetProcessingTooltipInfo()
		if info and info.append then return end
		local owner = tip:GetOwner()
		if focusedNode and focusedNode ~= owner then return end
		if not Hooks:IsPromptProcessingValid(owner) then return end
		local location = Hooks:GetOccupiedBagLocation(owner)
		if not location then return end
		if ConsolePort.AddBagAuctionPrice then
			local bag, slot = location:GetBagAndSlot()
			ConsolePort:AddBagAuctionPrice(tip, nil, bag, slot)
		end
		AddBagPrompts(tip, location)
	end

	function Hooks:RefreshFocusedBagTooltip(node)
		local tip = GameTooltip
		if not tip or not tip:IsShown() or bagPrompted[tip] then return end
		OnAnyBagTooltip(tip, node)
		if bagPrompted[tip] then tip:Show() end
	end

	local function OnTooltipSetItem(self, data)
		if self:IsForbidden() then return end
		if ConsolePort.AddBagAuctionPrice then ConsolePort:AddBagAuctionPrice(self, data) end
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) then
			local itemLocation = (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and Hooks:GetOccupiedBagLocation(owner) or Hooks:GetItemLocationFromNode(owner)
			if itemLocation then return AddBagPrompts(self, itemLocation) end
			local e = CPAPI.EnchantActions
			local target = e and e:FromNode(owner)
			if e and e:CanEnchant(target) then
				e:Prompts(self,target); Hooks:AddItemMenuPrompt(self)
			elseif (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.socketItems)
				and owner:GetName() and owner:GetName():match('^Character[%a%d]+Slot$') then
				local equipmentLink = GetInventoryItemLink('player',owner:GetID())
				if equipmentLink and (C_Item.GetItemNumSockets(equipmentLink) or 0)>0 then Hooks:AddItemMenuPrompt(self) end
			end
			if Hooks:GetSpecialClickHandler(owner) then return end
			local _, link, itemID = CPAPI.Scrub(self:GetItem())

			local bagLocation = Hooks:GetBagLocationFromNode(owner)
			if bagLocation then
				return Hooks:SetPendingBagPickup(self, bagLocation)
			end

			if not link then return end;
			local numOwned     = C_Item.GetItemCount(link)
			local isEquipped   = C_Item.IsEquippedItem(link)
			local isEquippable = C_Item.IsEquippableItem(link)
			local isDressable  = CPAPI.IsDressableItemByID(link)
			local isMount      = itemID and C_MountJournal.GetMountFromItem(itemID)

			if ( C_Item.GetItemSpell(link) and numOwned > 0 ) then
				Hooks:SetPendingActionToUtilityRing(self, owner, {
					type = 'item';
					item = link;
					link = link;
				});
			elseif isEquippable and isEquipped then
				Hooks:SetPendingInspectItem(self, owner:GetID())
			elseif ( isEquippable and not isEquipped ) or isDressable or isMount then
				Hooks:SetPendingDressupItem(self, link);
			end
		end
	end

	local function OnTooltipSetSpell(self)
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) then
			if Hooks:GetSpecialClickHandler(owner) then return end;

			local _, spellID = CPAPI.Scrub(self:GetSpell())
			Hooks.spellID = nil
			if spellID and not C_Spell.IsSpellPassive(spellID) then
				local isKnown = IsSpellKnownOrOverridesKnown(spellID) or IsPlayerSpell(spellID)
				if not isKnown then
					local mountID = C_MountJournal.GetMountFromSpell(spellID)
					if mountID then
						isKnown = (select(11, C_MountJournal.GetMountInfoByID(mountID)))
					end
				end
				if isKnown then
					Hooks:SetPendingSpellMenu(self, spellID)
				end
			end
		end
	end

	local function OnTooltipSetMount(self, info)
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) then
			local _, spellID, _, _, _, _, _, _, _, _, isKnown = C_MountJournal.GetMountInfoByID(info.id)
			Hooks.spellID = nil
			if isKnown and spellID then
				Hooks:SetPendingSpellMenu(self, spellID)
			end
		end
	end

	local function OnTooltipSetToy(self, info)
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) then
			local itemID = type(info) == 'table' and info.id;
			if itemID and CPAPI.PlayerHasToy(itemID) then
				local itemInfo = CPAPI.GetItemInfo(itemID)
				Hooks:SetPendingActionToUtilityRing(self, owner, {
					type = 'item';
					item = itemInfo.itemLink;
					link = itemInfo.itemLink;
				});
			end
		end
	end

	local function OnTooltipSetItemLine(self, line)
		if self:IsForbidden() then return end;
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) and Hooks:GetBagLocationFromNode(owner) then
			local text = CPAPI.Scrub(line.leftText)
			if type(text) == 'string' and text:match('^<') then
				line.leftText = Hooks:GetRightActionPrompt(text) or text;
			end
		end
	end

	if GameTooltip and GameTooltip.HookScript then
		GameTooltip:HookScript('OnTooltipCleared', function(tip)
			bagPrompted[tip] = nil
			if tip == Hooks.spellTooltip then Hooks.spellID, Hooks.spellTooltip, Hooks.spellOwner, Hooks.spellBookInfo = nil end
		end)
	end
	if CPAPI.IsModernVersion and hooksecurefunc and GameTooltip and GameTooltip.SetBagItem then
		hooksecurefunc(GameTooltip, 'SetBagItem', function(tip)
			if tip:IsForbidden() or not tip:IsShown() then return end
			local hadPrompt = bagPrompted[tip]
			OnAnyBagTooltip(tip)
			if not hadPrompt and bagPrompted[tip] and tip:IsShown() then tip:Show() end
		end)
	end

	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
		if CPAPI.IsModernVersion and TooltipDataProcessor.AllTypes then
			if TooltipDataProcessor.AddTooltipPreCall then
				TooltipDataProcessor.AddTooltipPreCall(TooltipDataProcessor.AllTypes, function(tip)
					if tip:IsForbidden() then return end
					local info = tip.GetProcessingTooltipInfo and tip:GetProcessingTooltipInfo()
					if not info or not info.append then bagPrompted[tip] = nil end
				end)
			end
			TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, function(tip) OnAnyBagTooltip(tip) end)
		end
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnTooltipSetItem)
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Mount, OnTooltipSetMount)
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, OnTooltipSetSpell)
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Toy, OnTooltipSetToy)
		TooltipDataProcessor.AddLinePreCall(Enum.TooltipDataType.Item, OnTooltipSetItemLine)
	end
	if not CPAPI.IsModernVersion then -- TooltipDataProcessor exists on Cata but is not used
		GameTooltip:HookScript('OnTooltipSetItem', OnTooltipSetItem)
		GameTooltip:HookScript('OnTooltipSetSpell', OnTooltipSetSpell)
	end

	GameTooltip:HookScript('OnShow', function(self)
		local owner = self:GetOwner()
		if Hooks:IsPromptProcessingValid(owner) then
			RunNextFrame(function()
				if not InCombatLockdown() and CPAPI.Scrub(self:IsOwned(owner)) and
					(not owner:IsVisible() or not db.Cursor:IsCurrentNode(owner)) then self:Hide() end
			end)
			-- Prevent tooltip from following mouse cursor if UI cursor triggered the tooltip
			if (self:GetAnchorType() == 'ANCHOR_CURSOR') then
				self:SetAnchorType('ANCHOR_TOPLEFT')
				self:Show()
			end
		end
	end)

	GameTooltip:HookScript('OnHide', function()
		if Hooks.pendingAction then
			ConsolePort:ClearPendingRingAction()
			Hooks.pendingAction = nil;
		end
	end)
end

---------------------------------------------------------------
-- Node
---------------------------------------------------------------
local function WrappedExecute(func, execEnv, ...)
	local fenv = getfenv(func)
	-- Protected functions no longer accept environment changes.
	if not pcall(setfenv, func, setmetatable(execEnv, {__index = fenv})) then
		return false, func(...);
	end
	local ok, failure = pcall(func, ...)
	setfenv(func, fenv)
	if not ok then error(failure, 0) end
	return true;
end

function Hooknode:OnContainerButtonModifiedClick(...)
	WrappedExecute(ContainerFrameItemButton_OnModifiedClick, {
		IsModifiedClick = function(action)
			return db.Gamepad:GetModifierHeld(GetModifiedClick(action))
		end;
	}, self, ...)
end

function Hooknode:OnDressupButtonModifiedClick()
	local item = Hooks.dressupItem;
	Hooks.dressupItem = nil;
	if not WrappedExecute(HandleModifiedItemClick, {
		IsModifiedClick = function(action)
			if (action == 'CHATLINK') then
				return false;
			elseif (action == 'DRESSUP') then
				return true;
			end
		end;
	}, item) then
		DressUpItemLink(item)
	end
end

function Hooknode:OnInventoryButtonModifiedClick()
	WrappedExecute(PaperDollItemSlotButton_OnModifiedClick, {
		IsModifiedClick = function(action)
			if (action == 'EXPANDITEM') then
				return true;
			end
		end;
	}, self)

	local isArtifact = GetInventoryItemQuality('player', self:GetID()) == Enum.ItemQuality.Artifact;
	local isSocketUI = C_ItemSocketInfo.GetSocketItemInfo();

	if not isSocketUI and not isArtifact then
		WrappedExecute(HandleModifiedItemClick, {
			IsModifiedClick = function(action)
				if (action == 'CHATLINK') then
					return false;
				elseif (action == 'DRESSUP') then
					return true;
				end
			end;
		}, GetInventoryItemLink('player', self:GetID()))
	end
end
