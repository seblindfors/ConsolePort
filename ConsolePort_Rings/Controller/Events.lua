local env, db, _ = CPAPI.GetEnv(...)
_ = function(...) CPAPI.Next(db.RunSafe, db, ...) end;
---------------------------------------------------------------
local Events = CPAPI.EventHandler(env.Frame, {
---------------------------------------------------------------
	'EQUIPMENT_SETS_CHANGED';
	'EQUIPMENT_SWAP_FINISHED';
	'PLAYER_EQUIPMENT_CHANGED';
	'ACTIONBAR_SLOT_CHANGED';
	'BAG_UPDATE_DELAYED';
	'HOUSE_PLOT_ENTERED';
	'HOUSE_PLOT_EXITED';
	'PLAYER_ENTERING_WORLD';
	'QUEST_DATA_LOAD_RESULT';
	'QUEST_WATCH_LIST_CHANGED';
	'QUEST_WATCH_UPDATE';
	'SPELLS_CHANGED';
	'UPDATE_EXTRA_ACTIONBAR';
	'UPDATE_MACROS';
});

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
Events.EQUIPMENT_SETS_CHANGED=Events.EquipmentCatalogueChanged
Events.EQUIPMENT_SWAP_FINISHED=Events.EquipmentSwapFinished
Events.PLAYER_EQUIPMENT_CHANGED=Events.EquipmentChanged
local function reconcileWatchList(self)
	if self:IsAutoEnabled() then self:RefreshQuestWatchItems() end
end
function Events:QUEST_WATCH_LIST_CHANGED(questID, added)
	if InCombatLockdown() then
		return db:RunSafeKey(self,reconcileWatchList,self)
	end
	if self:IsAutoEnabled() then
		if questID then
			_(self.ToggleQuestWatchItem, self, questID, added)
		else
			_(self.RefreshQuestWatchItems, self)
		end
	end
end

function Events:QUEST_WATCH_UPDATE(questID)
	if not self:IsAutoEnabled() then return end;
	self:SetObserveQuestID(questID)
end

function Events:QUEST_DATA_LOAD_RESULT(questID, success)
	if not success or not self:IsAutoEnabled() then return end;
	_(self.ToggleQuestWatchItemInline, self, questID)
end

function Events:UPDATE_BINDINGS()
	_(self.ToggleExtraActionButton,self,self:IsAutoEnabled() and not db.Gamepad:GetBindingKey(db.Bindings.Proxied.ExtraActionButton))
end
db:RegisterCallback('OnNewBindings', Events.UPDATE_BINDINGS, Events)
db:RegisterCallback('Settings/ringAutoExtra',function() CPAPI.Next(Events.UPDATE_BINDINGS,Events) end)

function Events:UPDATE_EXTRA_ACTIONBAR()
	self:UPDATE_BINDINGS()
	if self:IsAutoEnabled() and not db.Gamepad:GetBindingKey(db.Bindings.Proxied.ExtraActionButton) and HasExtraActionBar and HasExtraActionBar() then
		local link = env:GetLinkFromActionInfo(GetActionInfo(ExtraActionButton1 and ExtraActionButton1.action or CPAPI.ExtraActionButtonID))
		self:AnnounceAddition(link or BINDING_NAME_EXTRAACTIONBUTTON1, nil, true)
	end
end

-- NOTE: Register unit event instead of QUEST_LOG_UPDATE
-- to get around spam issue with certain addons.
Events:RegisterUnitEvent('UNIT_QUEST_LOG_CHANGED', 'player')
function Events:UNIT_QUEST_LOG_CHANGED()
	if not self:IsAutoEnabled() then return end;
	_(self.ParseObservedQuestIDs, self)
	_(self.RefreshQuestWatchItems, self)
end

if CPAPI.IsCamelotVersion then
	Events:RegisterUnitEvent('UNIT_AURA', 'player')
	function Events:UNIT_AURA()
		if not self:IsAutoEnabled() then return end;
		_(self.ToggleCampActions, self)
	end
end

local function refreshZoneAbilities(self)
	self.zoneRefreshPending = nil;
	if self:IsAutoEnabled() then self:ToggleZoneAbilities() end
end

local function queueZoneAbilities(self)
	if not self.zoneRefreshPending and self:IsAutoEnabled() then
		self.zoneRefreshPending = true;
		_(refreshZoneAbilities, self)
	end
end

function Events:SPELLS_CHANGED()
	env.IsSpellValidationReady = true;
	queueZoneAbilities(self)
	self:QueueRefresh()
end

function Events:ACTIONBAR_SLOT_CHANGED(slot)
	if slot==0 or slot==(ExtraActionButton1 and ExtraActionButton1.action or CPAPI.ExtraActionButtonID) then self:UPDATE_BINDINGS() end
	queueZoneAbilities(self)
end

local function utilityItemID(entry)
	if entry.type ~= 'item' or entry.questID then return end
	local item = entry.item or entry.link
	return tonumber(item) or (type(item) == 'string' and tonumber(item:match('item:(%d+)')))
end
local function reconcileUtilityItems(self, loaded)
	self.utilityCloseQueued = nil
	if IsAnyBagOpen() then return end
	local set = self.Data[CPAPI.DefaultRingSetID]
	if not set then return end
	local carried = {}
	for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local id = C_Container.GetContainerItemID(bag,slot)
			if id then carried[id] = true end
		end
	end
	if not loaded then
		local pending = 1
		local function ready()
			pending = pending - 1
			if pending == 0 then _(reconcileUtilityItems, self, true) end
		end
		local requested = {}
		for _, entry in ipairs(set) do
			local id = utilityItemID(entry)
			if id and not carried[id] and not requested[id] and C_Item.DoesItemExistByID(id)
				and not C_Item.IsItemDataCachedByID(id) then
				requested[id] = true
				pending = pending + 1
				Item:CreateFromItemID(id):ContinueOnItemLoad(ready)
			end
		end
		if next(requested) then
			self.utilityCloseQueued = true
			ready()
			return
		end
	end
	local changed
	for i = #set, 1, -1 do
		local entry = set[i]
		local id = utilityItemID(entry)
		if id and not carried[id] and not CPAPI.PlayerHasToy(id) and C_Item.GetItemSpell(id) then
			self:RemoveSavedVar(CPAPI.DefaultRingSetID, i)
			changed = true
		end
	end
	if changed then self:RefreshAll() end
	if self:IsAutoEnabled() then self:AddAllQuestWatchItems() end
end

if (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratetravel) then
	EventRegistry:RegisterCallback('ContainerFrame.CloseBag', function(self)
		if self.utilityCloseQueued then return end
		self.utilityCloseQueued = true
		_(reconcileUtilityItems,self)
	end, Events)
end

function Events:BAG_UPDATE_DELAYED()
	if CPAPI.IsRetailVersion then return end
	if not self:IsAutoEnabled() then return end;
	_(self.ToggleInventoryQuestItems, self, not self.announcedBagAdditions)
	_(self.AddAllQuestWatchItems, self)
	if CPAPI.IsCamelotVersion then
		_(self.ToggleCampActions, self)
	end
	self.announcedBagAdditions = true; -- Only announce once per session
end

function Events:UPDATE_MACROS()
	for button in self:EnumerateActive() do
		button:UpdateAction(true)
	end
	self:QueueRefresh()
end

function Events:PLAYER_ENTERING_WORLD(isInitialLogin, isReloadingUi)
	self:UPDATE_BINDINGS()
	queueZoneAbilities(self)
	if isInitialLogin or isReloadingUi then
		env.IsDataReady = true;
		self:QueueRefresh()
		if CPAPI.IsCamelotVersion and self:IsAutoEnabled() then
			_(self.ToggleCampActions, self)
		end
	end
end

function Events:HOUSE_PLOT_ENTERED()
	if self:IsAutoEnabled() and not db.Gamepad:GetBindingKey('HOUSING_TOGGLEEDITOR') then
		_(self.ToggleHouseEditorButton, self, true)
	end
end

function Events:HOUSE_PLOT_EXITED()
	_(self.ToggleHouseEditorButton, self, false)
end