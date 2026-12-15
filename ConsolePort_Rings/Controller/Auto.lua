local env, db, Auto = CPAPI.GetEnv(...); Auto = env.Frame;
---------------------------------------------------------------
local DEFAULT_SET, EXTRA_ACTION_ID = CPAPI.DefaultRingSetID, CPAPI.ExtraActionButtonID;
local SecureHandlerMap = env.SecureHandlerMap;
---------------------------------------------------------------

-- All auto-assigned actions are stored in the DEFAULT_SET,
-- which is the 'Utility Ring', and the action contains a flag
-- to indicate that it was auto-assigned. This is used to
-- automatically remove the action when it is no longer needed.
function Auto:AssignAction(info, preferredIndex)
	info.autoassigned = true;
	return self:AddUniqueAction(DEFAULT_SET, preferredIndex, info)
end

function Auto:IsAutoEnabled()
	return self.autoAssignExtras;
end

function Auto:HasExtraActionButton()
	return self.hasExtraActionButton;
end

function Auto:OnAutoAssignedChanged()
	self.autoAssignExtras = db('ringAutoExtra')
end

db:RegisterCallback('Settings/ringAutoExtra', Auto.OnAutoAssignedChanged, Auto)
env:AddLoader(Auto.OnAutoAssignedChanged)

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local function GetItemForQuestID(questID)
	local logIndex = CPAPI.GetQuestLogIndexForQuestID(questID)
	return logIndex and GetQuestLogSpecialItemInfo(logIndex)
end

local function IsActionAutoAssigned(action)
	return action and action.autoassigned;
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
function Auto:AddQuestWatchItem(questID)
	local item = GetItemForQuestID(questID)
	if item then
		local info = SecureHandlerMap.item(item)
		info.questID = questID;

		local wasAdded = self:AssignAction(info)
		if wasAdded then
			self:AnnounceAddition(item)
		end
		return wasAdded;
	end
end

function Auto:RemoveQuestWatchItem(questID)
	local wasRemoved = self:ClearActionByAttribute(DEFAULT_SET, 'questID', questID)
	if wasRemoved then
		self:RefreshAll()
	end
end

function Auto:ToggleQuestWatchItem(questID, added)
	if added then
		self:AddQuestWatchItem(questID)
	else
		self:RemoveQuestWatchItem(questID)
	end
end

function Auto:ToggleQuestWatchItemInline(questID)
	local item = GetItemForQuestID(questID)
	if item then
		local info = SecureHandlerMap.item(item)
		info.questID = questID;

		local wasAdded = self:AssignAction(info)
		if wasAdded then
			self:AnnounceAddition(item)
		end
	else
		self:RemoveQuestWatchItem(questID)
	end
end

function Auto:SetObserveQuestID(questID)
	self.observedQuestIDs = self.observedQuestIDs or {};
	self.observedQuestIDs[questID] = true;
end

function Auto:ParseObservedQuestIDs()
	local observedQuestIDs = self.observedQuestIDs;
	if observedQuestIDs then
		self.observedQuestIDs = nil;
		for questID in pairs(observedQuestIDs) do
			self:ToggleQuestWatchItemInline(questID)
		end
	end
end

function Auto:AddAllQuestWatchItems()
	for i=1, CPAPI.GetNumQuestWatches() do
		local questID = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
		self:ToggleQuestWatchItem(questID, true)
	end
end

function Auto:RefreshQuestWatchItems()
	self:ClearActionByKey(DEFAULT_SET, 'questID')
	self:AddAllQuestWatchItems()
end

function Auto:ToggleExtraActionButton(enabled)
	if not CPAPI.IsModernVersion then return end
	local set=self.Data and self.Data[DEFAULT_SET]
	if not set then return end
	local slot=ExtraActionButton1 and ExtraActionButton1.action or EXTRA_ACTION_ID
	local hasAction=C_ActionBar and C_ActionBar.HasAction or HasAction
	local active=enabled and CPAPI.IsRetailVersion and HasExtraActionBar and HasExtraActionBar()
		and hasAction and hasAction(slot)
	local kept,changed
	local meta=set[0]
	local sticky=meta and set[meta.sticky]
	for i=#set,1,-1 do
		local e=set[i]
		-- The extra-action generator is the sole producer of automatic raw action slots.
		if e.type=='action' and e.autoassigned then
			if active and e.action==slot and not kept then kept=true
			else self:RemoveSavedVar(DEFAULT_SET,i);changed=true end
		end
	end
	if active and not self:SearchActionByAttribute(DEFAULT_SET,'action',slot) then
		local entry=SecureHandlerMap.action(slot)
		entry.autoassigned=true
		self:AddSavedVar(DEFAULT_SET,1,entry);changed=true
	end
	if changed then
		if sticky then
			meta.sticky=nil
			for i,e in ipairs(set) do if e==sticky then meta.sticky=i;break end end
		end
		self:RefreshAll()
		local index=self:SearchActionByAttribute(DEFAULT_SET,'action',slot)
		CPAPI.JournalAdventure('utility','extraSlotReconciled',index and slot or 'absent')
		if CPAPI.JournalCheckpoint then
			local visible=not not index
			CPAPI.JournalCheckpoint('extraSlot',active and not visible and 'mismatch' or 'observed',not not active,visible,
				visible and set[index] and set[index].autoassigned and 'automatic' or visible and 'manual' or 'absent')
		end
	end
	self.hasExtraActionButton=not not active
end

function Auto:ToggleZoneAbilities()
	if not (C_ZoneAbility and C_ZoneAbility.GetActiveAbilities and C_ActionBar and C_ActionBar.FindSpellActionButtons and C_Spell and C_Spell.GetSpellTexture) then return end
	local zoneAbilities = CPAPI.GetActiveZoneAbilities()
	if not zoneAbilities then zoneAbilities={} end
	local wanted = {};
	table.sort(zoneAbilities, function(lhs, rhs)
		return lhs.uiPriority < rhs.uiPriority;
	end)

	for i, zoneAbility in ipairs(zoneAbilities) do
		local spellID = zoneAbility.spellID;
		local slots = C_ActionBar.FindSpellActionButtons(spellID)
		if (not slots or not next(slots)) and C_Spell.GetSpellTexture(spellID) then
			local info = SecureHandlerMap.spellID(spellID)
			wanted[info.spell] = true;
			info.cpZoneAbility = true;
			if not self:SearchActionByAttribute(DEFAULT_SET, 'spell', spellID) and self:AssignAction(info) then
				self:AnnounceAddition((C_Spell.GetSpellLink(spellID)))
			end
		end
	end
	local set = self.Data[DEFAULT_SET] or {};
	for index = #set, 1, -1 do
		local entry = set[index];
		if entry.cpZoneAbility and not wanted[entry.spell] then
			self:RemoveAction(DEFAULT_SET, index)
		end
	end
end

function Auto:ToggleInventoryQuestItems(hideAnnouncement)
	if CPAPI.IsModernVersion then return end
	local function getItemID(input) return input:match('item:(%d+)') end;

	local set, exists = self.Data[DEFAULT_SET], {};
	for i = #set, 1, -1 do
		local info = set[i];
		if info.autoqitem then
			local itemID = getItemID(info.item);
			if C_Item.GetItemCount(info.item) < 1 or exists[itemID] then
				self:RemoveAction(DEFAULT_SET, i)
			else
				exists[itemID] = true;
			end
		end
	end

	local LE_ITEM_CLASS_QUESTITEM = LE_ITEM_CLASS_QUESTITEM or Enum.ItemClass.Questitem;
	CPAPI.IteratePlayerInventory(function(item)
		local link = CPAPI.GetContainerItemInfo(item:GetBagAndSlot()).hyperlink;
		local isQuestItem = link and select(6, C_Item.GetItemInfoInstant(link)) == LE_ITEM_CLASS_QUESTITEM;
		if isQuestItem and C_Item.IsUsableItem(link) and not exists[getItemID(link)] then
			local info = SecureHandlerMap.item(link)
			info.autoqitem = true;

			local wasAdded = self:AssignAction(info)
			if wasAdded and not hideAnnouncement then
				self:AnnounceAddition(link)
			end
		end
	end)
end

function Auto:ToggleHouseEditorButton(enabled)
	if enabled then
		self:AssignAction(SecureHandlerMap.house('toggle'), 1)
		self:AnnounceAddition(BINDING_NAME_HOUSING_TOGGLEEDITOR)
	else
		self:ClearActionByAttribute(DEFAULT_SET, 'house', 'toggle')
	end
end

function Auto:ToggleCampAction(command, enabled)
	if enabled then
		local info = SecureHandlerMap.camp(command)
		local wasAdded = self:AssignAction(info)
		if wasAdded then
			local _, action = env:GetKindAndAction(info)
			self:AnnounceAddition(action.text)
		end
	else
		self:ClearActionByAttribute(DEFAULT_SET, 'camp', command)
	end
end

function Auto:ToggleCampItem(itemID, enabled)
	local index = self:SearchActionByAttribute(DEFAULT_SET, 'campItem', itemID)
	if not enabled then
		return index and self:RemoveAction(DEFAULT_SET, index)
	end
	if index then return end;

	local link = CPAPI.GetItemInfo(itemID).itemLink;
	if not link then return end;

	local info = SecureHandlerMap.item(link)
	info.campItem = itemID;
	if self:AssignAction(info) then
		self:AnnounceAddition(link)
	end
end

function Auto:ToggleCampActions()
	local function HasAura(spellID)
		return C_UnitAuras.GetPlayerAuraBySpellID(spellID) ~= nil;
	end
	for command, spellID in pairs(env.CampSpells) do
		self:ToggleCampAction(command, HasAura(spellID))
	end
	for itemID, spellID in pairs(env.CampItems) do
		self:ToggleCampItem(itemID, HasAura(spellID) and C_Item.GetItemCount(itemID) > 0)
	end
end
