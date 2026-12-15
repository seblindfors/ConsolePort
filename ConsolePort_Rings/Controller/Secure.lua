local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
local Secure = Mixin(env.Frame, CPAPI.AdvancedSecureMixin)
---------------------------------------------------------------
Secure:SetAttribute(CPAPI.ActionPressAndHold, true)
Secure:Execute(([[
	DATA = newtable()
	META = newtable()
	SWAP = newtable()
	TYPE = '%s';
]]):format(CPAPI.ActionTypeRelease))

---------------------------------------------------------------
-- Ring environment
---------------------------------------------------------------
Secure:CreateEnvironment({
	-----------------------------------------------------------
	-- Draw current ring
	-----------------------------------------------------------
	DrawSelectedRing = ([[
		local set = ...;
		self:::DismissNestedPreview()
		RING, INFO = DATA[set], META[set];
		if not RING then
			return
		end

		local numActive = #RING;
		local radius, itemSize = self::SetDynamicRadius(numActive)
		local invertY = self:GetAttribute('axisInversion')

		local trigger
		if LAST ~= '~Communication' and LAST ~= 'ContextEmotes' and set ~= 'Smart' and not self::GetContextAttribute('state', true) then trigger = self::GetButtonsHeld() end
		self:SetAttribute(%q, trigger)
		self:SetAttribute('state', set)

		local itemScale = itemSize / 64;
		for i, action in ipairs(RING) do
			local x, y = radial::GetPointForIndex(i, numActive, radius)
			if set=='Smart' then x,y=x*invertY,y*invertY end
			local widget = self:GetFrameRef(self::GetButtonRef(set, i))

			control:RunFor(widget, widget:GetAttribute('UpdateState'), set)
			widget:::UpdateAction(true)
			widget:::SetRotation(-math.atan2(x, y))
			widget:Show()
			widget:ClearAllPoints()
			widget:SetScale(itemScale)
			widget:SetPoint('CENTER', '$parent', 'CENTER', x / itemScale, invertY * y / itemScale)
		end
		for i=numActive+1, self:GetAttribute('numButtons') do
			self:GetFrameRef(tostring(i)):Hide()
		end
		self:SetAttribute('size', numActive)
		if set:sub(1,5)=='~gear' then
			self:::ShowSetChecks(set,INFO.acceptIndex)
			self:SetAttribute('removeButtonBlocked',true)
		end
		if set=='Addons' then
			local name=self:GetName()
			layers::Claim(name,'MODAL','PAD1','click',name,'AddonPrimary')
			layers::Claim(name,'MODAL','PAD4','click',name,'AddonSecondary')
			layers::Claim(name,'MODAL','PAD2','click',name,'AddonBack')
		end
	]]):format(env.Attributes.TriggerButton);
	SelectionIndex = [[
		local previous=...
		local stick=SWAP.selectionStick or self:GetAttribute('mainStick')
		return radial::GetIndexForStickPosition(stick,self:GetAttribute('size'),true,previous)
	]];
	CommitAction = [[
		local index, explicit = ...;
		if not RING or not index or not RING[index] then
			self:::ClearInstantly()
			return false
		end

		self:::OnSelection(true)
		self:::OnSelectionAttributeAdded('index', index)

		local slot = RING[index];
		if INFO and self:GetAttribute('state')~='Smart' and not (slot.ring and (self:GetAttribute('state'):sub(1,5)=='~toys' or self:GetAttribute('state'):sub(1,5)=='~gear')) then INFO.acceptIndex=index end
		if slot.type=='toy' then self:::ObserveToy(slot.toy) end
		if slot.gearID then
			self:SetAttribute('gearStart',self:GetAttribute('state'))
			self:::EquipSavedSet(slot.gearID)
			self:::OnSelection(false)
			return false
		end
		if slot.outfit then
			self:SetAttribute('wardrobeStart',self:GetAttribute('state'))
			local blocked=SecureCmdOptionParse('[combat] 1')~=nil
			self:::ObserveOutfit(slot.outfit,blocked)
			if not blocked then
				self:SetAttribute('outfit-index',slot.outfitIndex)
				self:SetAttribute('action','change')
				self:SetAttribute(TYPE,'outfit')
			end
			self:::OnSelection(false)
			return false
		end
		if explicit and slot.ring and META[slot.ring] and META[slot.ring].singleAction then
			local child = DATA[slot.ring]
			if child and #child==1 then
				if child[1].type=='spell' then slot=child[1]
				elseif child[1].randomFavorite or child[1].battlePet then
					self:::ActivateSingleCompanion(slot.ring)
					self:::OnSelection(false)
					return false
				end
			end
		end
		if slot.ring then
			local switched = self::SwitchRing(slot.ring)
			self:::OnSelection(false)
			return switched
		elseif slot.func then
			self:::CallCustom(index, slot.func)
			self:::OnSelection(false)
			return false;
		end

		for attribute, value in pairs(slot) do
			local convertedAttribute = self::ConvertAttribute(attribute)
			self:SetAttribute(convertedAttribute, value)
			self:::OnSelectionAttributeAdded(convertedAttribute, value)
		end
		self:::OnSelection(false)
	]];
	-- Attribute conversion wrapper:
	-- If the attribute is 'type', it should be mapped to the press type currently
	-- used by the ring. Otherwise, it should be passed through as is.
	-- E.g. 'type' -> 'typerelease', 'action' -> 'action'
	ConvertAttribute = [[
		local attribute = ...;
		return (attribute == 'type') and TYPE or attribute;
	]];
	GetButtonRef = [[
		local set, idx = ...;
		return set..':'..idx;
	]];
	GetRingSetFromButton = ([[
		local button = ...;
		if button == 'ContextEmotes' then return self:GetAttribute('emoteSet') or '~emoteGeneral' end
		if button == 'LeftButton' then return tostring(%s) end
		if DATA[button] then return button end
	]]):format(CPAPI.DefaultRingSetID);
	-----------------------------------------------------------
	-- Context switching
	-----------------------------------------------------------
	SwitchRing = ([[
		local set = tostring(...)
		if set=='~Wardrobe' then set=self:GetAttribute('wardrobeStart') end
		if set=='~Toys' then set=self:GetAttribute('toyStart') end
		if set=='~Equipment' then set=self:GetAttribute('gearStart') end
		local gear=set and set:sub(1,5)=='~gear'
		local toys=set and set:sub(1,5)=='~toys'
		local wardrobe=set and set:sub(1,9)=='~wardrobe'
		local emotes = set == '~ContextEmotes'
		if emotes then set = self::GetRingSetFromButton('ContextEmotes') end
		if not DATA[set] then return false end
		local fromSmart = SWAP.smart or self:GetAttribute('state') == 'Smart';
		self::ClearContext()
		layers::ReleaseAll(self:GetName())

		local trigger = %q;
		local pressAndHold = %q;

		self::SetContextAttribute('state', set)
		self::SetContextAttribute(pressAndHold, false)
		self:::OnSelectionAttributeAdded('ring', set)

		self::DrawSelectedRing(set)
		self:SetAttribute(trigger, nil)
		if set ~= 'Addons' then
			if not gear and not wardrobe and not toys and not emotes and set ~= '~Consumables' and set ~= '~Communication' then self::SetRemoveBinding(true) end
			self::SetAcceptBinding(true, 'NestedAccept')
		end
		SWAP.smart = fromSmart
		local stick = (set == 'Mounts' or set == 'Travel') and self:GetAttribute('cameraStick')
		if stick then
			SWAP.selectionStick = stick
			self:SetAttribute('stick1', stick)
			self:SetAttribute('stick', stick)
			self:::OnNestedStickChanged(stick)
		end
		self:::OnStickyIndexChanged()
		if not gear or self:IsShown() then self:::PresentSecondary() end
		if wardrobe then self:::ObserveWardrobePage(set) end
		if toys then self:SetAttribute('toyStart',set);self:::ObserveToyPage(set) end
		self:::ShowSmartGuidance((fromSmart or gear) and set)
		return true
	]]):format(env.Attributes.TriggerButton, env.Attributes.PressAndHold);
	GetContextAttribute = [[
		local attribute, preventDefault = ...;
		if ( SWAP[attribute] ~= nil ) then
			return SWAP[attribute];
		end
		if not preventDefault then
			return self:GetAttribute(attribute);
		end
	]];
	SetContextAttribute = [[
		local attribute, value = ...;
		SWAP[attribute] = value;
	]];
	ClearContext = [[
		local nested = SWAP.state or SWAP.selectionStick
		wipe(SWAP)
		if nested then
			self:SetAttribute('stick1', self:GetAttribute('mainStick'))
			self:SetAttribute('stick', self:GetAttribute('mainStick'))
			self:::OnNestedStickChanged(nil)
		end
	]];
	-----------------------------------------------------------
	-- Control bindings
	-----------------------------------------------------------
	IsSmartCloseBinding = [[
		local binding = ...;
		local keys = self:GetAttribute('smartCloseBindings')
		return LAST == 'Smart' and keys and keys:find('|'..binding..'|', 1, true)
	]];
	IsControlBindingInConflict = ([[
		local binding = ...;
		local trigger = self:GetAttribute(%q)
		return trigger and binding and trigger:match(binding)
	]]):format(env.Attributes.TriggerButton);
	SetRemoveBinding = ([[
		local enabled = ...;
		local button = self:GetAttribute(%q)
		local bindings = { self::GetBindingsForButton(button) };
		local isInConflict = self::IsControlBindingInConflict(button)
		self:SetAttribute(%q, isInConflict)

		local name = self:GetName();
		if enabled and not isInConflict then
			local target = self:GetFrameRef('Remove'):GetName();
			for _, binding in ipairs(bindings) do
				if not self::IsSmartCloseBinding(binding) then
					layers::Claim(name, 'MODAL', binding, 'click', target)
				end
			end
		else
			for _, binding in ipairs(bindings) do
				layers::Release(name, binding)
			end
		end
	]]):format(env.Attributes.RemoveButton, env.Attributes.RemoveBlocked);
	SetAcceptBinding = ([[
		local enabled, clickID = ...;
		local button = self:GetAttribute('acceptButton')
		local bindings = { self::GetBindingsForButton(button) };
		local isInConflict = self::IsControlBindingInConflict(button)
		self:SetAttribute('acceptButtonBlocked', isInConflict)

		local name = self:GetName();
		if enabled and not isInConflict then
			for _, binding in ipairs(bindings) do
				if not self::IsSmartCloseBinding(binding) then
					layers::Claim(name, 'MODAL', binding, 'click', name, clickID)
				end
			end
		else
			for _, binding in ipairs(bindings) do
				layers::Release(name, binding)
			end
		end
	]]):format(env.Attributes.AcceptButton, env.Attributes.AcceptBlocked);
	-----------------------------------------------------------
	-- Sticky index
	-----------------------------------------------------------
	ClearStickyIndex = [[
		self::SaveStickyIndex(nil)
		self:::OnStickyIndexChanged()
	]];
	GetStickyIndex = ([[
		if not RING then return end;
		local key = %q;
		local index = INFO[key];
		if index and index > #RING then
			index = #RING;
			self::SaveStickyIndex(index)
		end
		return index;
	]]):format(env.Attributes.Sticky);
	SaveStickyIndex = ([[
		local index = ...;
		local key = %q;
		local set = self:GetAttribute('state')
		INFO[key] = index;
		if not INFO.emotes and set ~= '~Consumables' and set ~= '~Communication' and LAST ~= 'ContextEmotes' then self:::SafeSetMetadata(set, key, index) end
	]]):format(env.Attributes.Sticky);
	InjectStickyIndex = CPAPI.RadialStickySelection;
	-----------------------------------------------------------
	-- Actions
	-----------------------------------------------------------
	Enable = [[
		local button, stickySelect, pressAndHold = ...;
		local set = self::GetRingSetFromButton(button)
		if not set or not DATA[set] then self::Disable();return end
		local switching = self:IsShown()
		self::ResetSession()
		LAST = button;
		if set == 'Mounts' or set == 'Travel' then
			local stick = self:GetAttribute('cameraStick')
			SWAP.selectionStick = stick
			self:SetAttribute('stick1', stick)
			self:SetAttribute('stick', stick)
			self:::OnNestedStickChanged(stick)
		end
		if set ~= '~Consumables' and set ~= '~Communication' and button ~= 'ContextEmotes' then self:::CheckCursorInfo(set)
		else self:SetAttribute('removeButtonBlocked',true) end
		self::DrawSelectedRing(set)
		if set ~= '~Consumables' and set ~= '~Communication' and set ~= 'Addons' and button ~= 'ContextEmotes' then self::SetRemoveBinding(true) end
		if switching then
			self:::PresentSecondary()
			self:::RefreshOpeningHighlight()
		else self:Show() end

		if not pressAndHold and set ~= 'Addons' then
			self::SetAcceptBinding(true, set == 'Smart' and 'SmartAccept' or button)
		end
		self:::ShowSmartGuidance(set=='Smart' and set)
	]];
	ResetSession = [[
		self:::ShowSmartGuidance(nil)
		if SWAP.state and SWAP.state:sub(1,5)=='~gear' then self:::ShowSetChecks(nil) end
		self::ClearContext()
		layers::ReleaseAll(self:GetName())
		LAST, RING, INFO = nil, nil, nil
		self:SetAttribute('state', nil)
		self:SetAttribute('size', 0)
		self:::ResetRingDisplay()
	]];
	Disable = [[
		self::ResetSession()
		self:Hide()
	]];
	Commit = [[
		local button, stickySelect, pressAndHold, explicit = ...;
		if LAST ~= button and not (button == 'NestedAccept' and SWAP.state) then return end;

		local index, boundary = self::SelectionIndex(SWAP.pressIndex)
		SWAP.pressIndex=nil
		if boundary then
			if pressAndHold then self::Disable() end
			return
		end
		local aimed=index
		local smartAccept=explicit and (LAST=='Smart' or SWAP.smart or LAST=='~Equipment')
		if stickySelect and not SWAP.state then
			index = self::InjectStickyIndex(index)
		end
		if smartAccept and SWAP.state and not index then index=INFO.acceptIndex end
		if not self::CommitAction(index, explicit and (aimed or smartAccept and index)) then
			self::Disable()
		end
	]];
	-----------------------------------------------------------
	-- Behavior
	-----------------------------------------------------------
	Hold = [[
		local button, down, stickySelect, pressAndHold = ...;
		if down then
			self::Enable(button, stickySelect, pressAndHold)
		else
			self::Commit(button, stickySelect, pressAndHold)
		end
	]];
	Toggle = [[
		local button, down, stickySelect, pressAndHold = ...;
		if down then return end;
		if self:IsShown() then
			self::Commit(button, stickySelect, pressAndHold)
		else
			self::Enable(button, stickySelect, pressAndHold)
		end
	]];
	-----------------------------------------------------------
	Main = ([[
		local button, down = ...;
		self:SetAttribute(TYPE, nil)
		if self:GetAttribute('discardRelease') then
			if not down then return end
			self:SetAttribute('discardRelease', nil)
		end
		if down and self:IsShown() then SWAP.pressIndex=self::SelectionIndex() end
		if self:GetAttribute('state')=='Addons' and (button=='AddonPrimary' or button=='AddonSecondary' or button=='AddonBack') then
			if down then return end
			if button=='AddonBack' and SWAP.smart then
				self::Enable('Smart',false,false)
			elseif button=='AddonBack' then self::Disable()
			else
				local index,boundary=self::SelectionIndex(SWAP.pressIndex)
				SWAP.pressIndex=nil
				if boundary then return end
				if not index and button=='AddonPrimary' and SWAP.smart then index=INFO.acceptIndex end
				if index and RING and RING[index] then INFO.acceptIndex=index;self:::RememberNested(index); self:::CallCustom(index,button=='AddonSecondary' and 'addonSecondary' or 'addonPrimary') end
				self::Disable()
			end
			return
		end
		if button == 'Smart' and LAST == 'Smart' and self:IsShown() then
			if not down then self::Disable() end
			return
		end
		if button=='~Equipment' then
			if down then return end
			if self:IsShown() and LAST=='~Equipment' then self::Disable();return end
			self::ResetSession()
			LAST=button
			self:::OnSelection(true)
			local switched=self::SwitchRing(button)
			self:::OnSelection(false)
			if switched then self:Show() else self::Disable();self:::EmptyEquipmentRing() end
			return
		end
		if button == 'SmartAccept' then
			if not down and self:IsShown() and LAST == 'Smart' and not SWAP.state then
				self::Commit(LAST, self::GetContextAttribute('stickySelect'), false,true)
			end
			return
		end
		if button == 'NestedAccept' then
			if not down and self:IsShown() and SWAP.state then
				self::Commit(button, self::GetContextAttribute('stickySelect'), false,true)
			end
			return
		end
		local baseHold = button ~= '~Communication' and button ~= 'ContextEmotes' and button ~= 'Smart' and button ~= 'Addons' and self:GetAttribute('pressAndHold')
		if self:IsShown() and (SWAP.state or LAST ~= button) then
			if (baseHold and down) or (not baseHold and not down) then
				self::Enable(button, self:GetAttribute('stickySelect'), baseHold)
			end
			return
		end
		local stickySelect = self::GetContextAttribute(%q)
		local pressAndHold = button ~= '~Communication' and button ~= 'ContextEmotes' and button ~= 'Smart' and button ~= 'Addons' and self::GetContextAttribute(%q)

		if pressAndHold then
			self::Hold(button, down, stickySelect, pressAndHold)
		else
			self::Toggle(button, down, stickySelect, pressAndHold)
		end
	]]):format(env.Attributes.StickySelect, env.Attributes.PressAndHold);
});

---------------------------------------------------------------
-- Trigger script
---------------------------------------------------------------
function Secure:CancelForDisconnect()
	self:Run([[
		self:SetAttribute('discardRelease', true)
		self::Disable()
	]])
end

Secure:Wrap('PreClick', [[ self::Main(button, down) ]])
Secure:Wrap('OnHide', [[
	if LAST or SWAP.state then self::ResetSession() end
]])

---------------------------------------------------------------
-- Removal
---------------------------------------------------------------
Secure:SetFrameRef('Remove', Secure.Remove)
Secure:Hook(Secure.Remove, 'OnClick', [[
	local index,boundary = control::SelectionIndex()
	if boundary then return end
	local set = control:GetAttribute('state')
	if set and index then
		control:::SafeRemoveAction(set, index)
		control::DrawSelectedRing(set)
		control:::OnPostShow()
		return control:::OnStickyIndexChanged()
	end
	return control::ClearStickyIndex()
]])

---------------------------------------------------------------
-- Widget handling
---------------------------------------------------------------
function Secure:ActivateSingleCompanion(id)
	local set=env:GetSet(id,true)
	if not set or #set~=1 or not (set[1].randomFavorite or set[1].battlePet) then return end
	local _,action,info=env:GetKindAndAction(set[1])
	if action and action.func and info and info.func then action.func(self,info.func) end
end

function Secure:PresentSecondary()
	self.skipRingPresentation=true
	if self.immersionFade then self.immersionFade:Stop() end
	self:OnPostShow()
	self.skipRingPresentation=nil
end

function Secure:QueueRefresh()
	if env.IsDataReady then
		db:RunSafe(self.RefreshAll, self)
	end
end

function Secure:CallCustom(index, func)
	local widget = self:GetObjectByIndex(index)
	if widget and widget.RunCustom then
		widget:RunCustom(func)
	end
end

-- Fixed read-only sets let the open ring keep its original selection if the target changes.
local emotes = {
	General={'WAVE','THANK','YES','NO','CHEER','BYE'},
	Player={'WAVE','GREET','BOW','THANK','CHEER','BYE'},
	Npc={'GREET','BOW','THANK','YES','NO','BYE'},
	Rest={'SIT','DANCE','LAUGH','WAVE','SLEEP','BYE'},
	Group={'NOD','POINT','THANK','CHEER','CLAP','WAVE'},
	Celebrate={'CHEER','CLAP','DANCE','CONGRATULATE','LAUGH','THANK'},
}
local emoteIcons={WAVE=132337,THANK=135928,YES=136116,NO=132298,CHEER=132333,BYE=132219,
	GREET=135955,BOW=132484,SIT=134062,DANCE=133836,LAUGH=132806,SLEEP=136090,
	NOD=132272,POINT=132212,CLAP=132965,CONGRATULATE=135926}
if ConsolePortContextEmotes then
	local events=CreateFrame('Frame')
	local celebrateUntil=0
	local function update()
		local friend=CPAPI.Scrub(UnitIsFriend('player','target'))
		local context=celebrateUntil>GetTime() and 'Celebrate'
			or UnitExists('npc') and 'Npc'
			or friend and (CPAPI.Scrub(UnitIsPlayer('target')) and 'Player' or 'Npc')
			or IsInGroup() and 'Group' or IsResting() and 'Rest' or 'General'
		Secure:SetAttribute('emoteSet','~emote'..context)
	end
	local queued
	local function refresh()
		if queued then return end
		queued=true
		db:RunSafe(function() queued=nil; update() end)
	end
	local expiry
	events:SetScript('OnEvent',function(_,event)
		if event=='ACHIEVEMENT_EARNED' or event=='PLAYER_LEVEL_UP' then
			celebrateUntil=GetTime()+20
			if expiry then expiry:Cancel() end
			expiry=C_Timer.NewTimer(20,function() expiry=nil;refresh() end)
		end
		refresh()
	end)
	for _,event in ipairs({'PLAYER_ENTERING_WORLD','PLAYER_TARGET_CHANGED','PLAYER_UPDATE_RESTING','GROUP_ROSTER_UPDATE',
		'GOSSIP_SHOW','GOSSIP_CLOSED','QUEST_DETAIL','QUEST_FINISHED','PLAYER_LEVEL_UP','ACHIEVEMENT_EARNED'}) do
		if not CPAPI.IsEventValid or CPAPI.IsEventValid(event) then events:RegisterEvent(event) end
	end
	Secure:Hook(ConsolePortContextEmotes,'OnClick',[[control::Main('ContextEmotes',false)]])
end

if ConsolePortEquipmentSetRing and env.EquipmentSets then
	Secure:Hook(ConsolePortEquipmentSetRing,'OnClick',[[control::Main('~Equipment',false)]])
end
if ConsolePortCommunicationRing then
	Secure:Hook(ConsolePortCommunicationRing,'OnClick',[[control::Main('~Communication',false)]])
end
local communicationDirty=true
local contextKey,contextChannel
local function refreshCommunication(force)
	local kind,channel=CPAPI.Communication.Context()
	if not force and kind==contextKey and channel==contextChannel then return end
	contextKey,contextChannel=kind,channel
	communicationDirty=true
	if not Secure:IsShown() then Secure:QueueRefresh() end
end
db:RegisterCallback('OnCommunicationListChanged',function() refreshCommunication(true) end)
db:RegisterCallback('Settings/smartCommunicationRing',function() refreshCommunication(true) end)
local groupEvents=CreateFrame('Frame')
groupEvents:RegisterEvent('PLAYER_ENTERING_WORLD')
groupEvents:RegisterEvent('GROUP_ROSTER_UPDATE')
groupEvents:RegisterEvent('ZONE_CHANGED_NEW_AREA')
groupEvents:SetScript('OnEvent',function() refreshCommunication(false) end)
Secure:HookScript('OnHide',function() if communicationDirty then Secure:QueueRefresh() end end)

-- Only the native Midnight outfit system can supply switchable account outfits.
local outfitAPI=CPAPI.IsRetailVersion and C_TransmogOutfitInfo
if outfitAPI and outfitAPI.GetOutfitInfo and outfitAPI.GetOutfitsInfo and outfitAPI.ChangeToOutfit and outfitAPI.GetActiveOutfitID then
	local wardrobe={pages={},byID={},dirty=true}
	env.Wardrobe=wardrobe
	local pending,queued
	local events=CreateFrame('Frame')
	local function note(stage,detail) CPAPI.JournalAdventure('wardrobe',stage,detail) end
	function wardrobe:Read()
		self.dirty=false
		-- Native list contains purchased slots. The native outfit lock controls Situations, not slot ownership.
		local rows={}
		for _,row in ipairs(outfitAPI.GetOutfitsInfo() or {}) do
			if row.playerFacingOutfitIndex and row.playerFacingOutfitIndex>0 and not row.isDisabled then
				rows[#rows+1]=row
			end
		end
		table.sort(rows,function(a,b)return a.playerFacingOutfitIndex<b.playerFacingOutfitIndex end)
		self.pages,self.byID={},{}
		local active=outfitAPI.GetActiveOutfitID()
		for i,row in ipairs(rows) do
			local page=math.ceil(i/8)
			self.pages[page]=self.pages[page] or {}
			self.byID[row.outfitID]=page
			table.insert(self.pages[page],{type='custom',outfit=row.outfitID,outfitIndex=row.playerFacingOutfitIndex,name=row.name,icon=row.icon,active=row.outfitID==active})
		end
		CPAPI.JournalInterfaceState('wardrobe','unlocked',#rows)
		CPAPI.JournalInterfaceState('wardrobe','pages',#self.pages)
	end
	local function observe(final)
		if not pending then return end
		local active=outfitAPI.GetActiveOutfitID()
		if active==pending or final then
			note(active==pending and 'activeObserved' or 'activeMismatch',tostring(pending)..'/'..tostring(active))
			pending=nil
			events:UnregisterEvent('UI_ERROR_MESSAGE')
		end
	end
	function wardrobe:ObserveSelection(id,blocked)
		if pending then observe(true) end
		if blocked then note('combatRestricted',id);return end
		if outfitAPI.GetActiveOutfitID()==id then note('alreadyActive',id);return end
		pending=id
		events:RegisterEvent('UI_ERROR_MESSAGE')
		note('requested',id)
		self.requestSerial=(self.requestSerial or 0)+1
		local serial=self.requestSerial
		C_Timer.After(1,function() if serial==self.requestSerial then observe(true) end end)
	end
	function Secure:ObserveWardrobePage(set)
		note('pageOpened',set)
		CPAPI.JournalInterfaceState('wardrobe','highlightedIndex',self.stickyIndex)
	end
	function Secure:ObserveOutfit(id,blocked) wardrobe:ObserveSelection(id,blocked) end
	
	events:RegisterEvent('TRANSMOG_OUTFITS_CHANGED')
	events:RegisterEvent('TRANSMOG_DISPLAYED_OUTFIT_CHANGED')
	events:SetScript('OnEvent',function(_,event,...)
		if event=='UI_ERROR_MESSAGE' then
			if pending then note('concurrentNativeError',CPAPI.Scrub((...))) end
			return
		end
		wardrobe.dirty=true
		if event=='TRANSMOG_DISPLAYED_OUTFIT_CHANGED' then
			observe(false)
			CPAPI.JournalInterfaceState('wardrobe','active',outfitAPI.GetActiveOutfitID())
			if outfitAPI.GetOutfitSituationsEnabled then CPAPI.JournalInterfaceState('wardrobe','situations',outfitAPI.GetOutfitSituationsEnabled()) end
		end
		if queued then return end
		queued=true
		RunNextFrame(function() queued=nil;Secure:QueueRefresh() end)
	end)
end

-- Sort a runtime view, keeping the owner's saved indices for edits and sticky selection.
local smartOrder={CPAPI.DefaultRingSetID,'Pings','TargetMarkers','Professions','BattlePets','~Wardrobe','~Toys','Travel','Mounts','~Consumables','~ContextEmotes','~Communication'}
local lastDisplayOrder = {}
local orderRank={}
for i,id in ipairs(smartOrder) do orderRank[tostring(id)]=i end
local function smartView(set,communication)
	local entries,origins,display={},{},{}
	local function add(action,original)
		entries[#entries+1]={action=action,original=original,rank=orderRank[tostring(action.ring)] or 13,sequence=#entries+1}
	end
	for i,action in ipairs(set) do if action.ring~='~Equipment' then add(action,i) end end
	local function generated(id) add(env.SecureHandlerMap.ring(id)) end
	if env.Wardrobe and #env.Wardrobe.pages>0 then generated('~Wardrobe') end
	if env.Toys and #env.Toys.pages>0 then generated('~Toys') end
	if env.Consumables and #env.Consumables>0 then generated('~Consumables') end
	if ConsolePortContextEmotes then generated('~ContextEmotes') end
	if #communication>0 then generated('~Communication') end
	if env.EquipmentSets and #env.EquipmentSets.pages>0 then generated('~Equipment') end
	table.sort(entries,function(a,b)
		if a.rank==b.rank then return a.sequence<b.sequence end
		return a.rank<b.rank
	end)
	local changed = #entries ~= #lastDisplayOrder
	for i,entry in ipairs(entries) do
		origins[i]=entry.original
		if entry.original then display[entry.original]=i end
		local id=entry.action.ring and tostring(entry.action.ring) or 'action'
		if lastDisplayOrder[i]~=id then changed=true; lastDisplayOrder[i]=id end
		entries[i]=entry.action
	end
	if changed then
		for i=#lastDisplayOrder,#entries+1,-1 do lastDisplayOrder[i]=nil end
		CPAPI.JournalAdventure('smartRing','displayOrder',table.concat(lastDisplayOrder,','))
	end
	return entries,origins,display
end
local singletonKeys={Professions='professions',Mounts='mounts',Travel='travel',BattlePets='pets'}
function Secure:RefreshAll()
	if InCombatLockdown() then return db:RunSafeKey(self,self.RefreshAll,self) end
	if not env.IsDataReady then return end
	local sets=env:GetAvailableSets()
	local toys=env.Toys
	local keep=toys and not toys:Prepare(sets) and toys.secureSize
	self:ClearAllActions(keep)
	self.selectionEntries={}
	if keep then for set,ids in pairs(toys.identities) do self.selectionEntries[set]=ids end end
	if ConsolePortManagedRings then
		self.nestedSelections=ConsolePortManagedRings.selectionMemory or self.nestedSelections or {}
		ConsolePortManagedRings.selectionMemory=self.nestedSelections
		if env.Wardrobe then env.Wardrobe.lastOutfit=tonumber(self.nestedSelections.lastOutfit) end
	end
	if env.Wardrobe and env.Wardrobe.dirty then env.Wardrobe:Read() end
	local gear=env.EquipmentSets
	if gear and not gear.ready then gear:Read() end
	communicationDirty=false
	local comm=CPAPI.Communication
	local kind,channel=comm.Context()
	local entries={}
	if db('smartCommunicationRing') then
		for _,source in ipairs({kind,'favorites'}) do
			for i in ipairs(comm.List(source)) do
				entries[#entries+1]={type='custom',communication=i,phraseSource=source,communicationContext=kind,destination=channel}
			end
		end
	end
	env.CommunicationEntries=entries
	self.folioIndex=nil
	local numButtons = 0;
	for setID, set in db.table.spairs(sets) do
		local metadata = set[env.Attributes.MetadataIndex]
		local key=singletonKeys[setID]
		if key and #set==1 and db('ringGenerate'..key) and ConsolePortManagedRings and ConsolePortManagedRings[key] then
			local only=set[1]
			if only.type=='spell' or only.randomFavorite or only.battlePet then
				metadata=CopyTable(metadata);metadata.singleAction=true
			end
		end
		if setID=='Smart' then
			set,self.smartOrigins,self.smartDisplay=smartView(set,entries)
			metadata=CopyTable(metadata)
			local key=env.Attributes.Sticky
			metadata[key]=self.smartDisplay[metadata[key]]
			self.smartSticky=metadata[key]
		end
		self:AddSecureMetadata(setID, metadata)
		for i,action in ipairs(set) do self:AddSecureAction(setID,i,action) end
		local count=#set
		if setID==CPAPI.DefaultRingSetID and env.GetFolioInfo and env.GetFolioInfo() then
			count=count+1
			self:AddSecureAction(setID,count,{type='custom',omniumFolio=true})
			self.folioIndex=count
		end
		numButtons=math.max(numButtons,count)
	end
	if #entries>0 then
		self:AddSecureMetadata('~Communication',{})
		for i,entry in ipairs(entries) do self:AddSecureAction('~Communication',i,entry) end
		numButtons=math.max(numButtons,#entries)
		comm.Note('ring context prepared',kind)
	end
	if env.Consumables and #env.Consumables>0 then
		self:AddSecureMetadata('~Consumables',{})
		for index,action in ipairs(env.Consumables) do self:AddSecureAction('~Consumables',index,action) end
		numButtons=math.max(numButtons,#env.Consumables)
	end
	if ConsolePortContextEmotes then
		env.EmoteEntries={}
		for context,tokens in pairs(emotes) do
			local set='~emote'..context
			local entries={}
			env.EmoteEntries[set]=entries
			self:AddSecureMetadata(set,{emotes=true})
			for index,token in ipairs(tokens) do
				entries[index]={type='custom',emote=token,icon=emoteIcons[token]}
				self:AddSecureAction(set,index,entries[index])
			end
			numButtons=math.max(numButtons,#tokens)
		end
	end
	local function installPages(w,prefix)
		local size=0
		for i,rows in ipairs(w.pages) do
			local set=prefix..i
			self:AddSecureMetadata(set,{})
			for j,action in ipairs(rows) do self:AddSecureAction(set,j,action) end
			local n=#rows
			for _,step in ipairs({-1,1}) do
				if w.pages[i+step] then
					n=n+1
					local action=env.SecureHandlerMap.ring(prefix..(i+step))
					action.page=i+step
					action.pageStep=step
					self:AddSecureAction(set,n,action)
				end
			end
			size=math.max(size,n)
		end
		numButtons=math.max(numButtons,size)
		return size
	end
	if toys then
		if keep then
			for i=1,keep do self:TryAcquireRegistered(i) end
			numButtons=math.max(numButtons,keep)
		else
			toys.secureSize=installPages(toys,'~toys')
			toys.identities={}
			for i=1,#toys.pages do local k='~toys'..i;toys.identities[k]=self.selectionEntries[k] end
		end
		local memory=self.nestedSelections or {}
		local page=toys.byID[memory.lastToy]
		if memory.toyPage and memory.toyPage~=memory.toyPickedPage then page=memory.toyPage end
		self:SetAttribute('toyStart','~toys'..math.max(1,math.min(page or 1,#toys.pages)))
	end
	if gear then
		installPages(gear,'~gear')
		gear:Install(self.nestedSelections,self.selectionEntries)
	end
	if env.Wardrobe then
		local w=env.Wardrobe
		installPages(w,'~wardrobe')
		self:SetAttribute('wardrobeStart','~wardrobe'..(w.byID[w.lastOutfit] or 1))
	end
	if self.nestedSelections then
		for id in pairs(self.nestedSelections) do
			if id~='lastGear' and id~='lastOutfit' and id~='lastToy' and id~='toyPage' and id~='toyPickedPage' and not self.selectionEntries[id] and not tostring(id):match('^~') and not env:GetSet(self:GetSetID(id),true) then self.nestedSelections[id]=nil end
		end
	end
	-- Resolve saved identities against the newly built view before entering secure input.
	for set in pairs(self.selectionEntries) do
		local index=not (keep and toys.identities[set]) and self:NestedHighlight(set)
		if index then self:AddSecureMetadata(set,{acceptIndex=index}) end
	end
	self:SetAttribute('numButtons', numButtons)
	if self:IsShown() then
		self:Run([[
			local set = self:GetAttribute('state')
			if set and not DATA[set] and set:sub(1,5)=='~gear' and self:GetAttribute('gearStart') then
				self:::OnSelection(true)
				self::SwitchRing('~Equipment')
				self:::OnSelection(false)
			elseif set and not DATA[set] then self::Disable()
			elseif set then
				self::DrawSelectedRing(set)
				self:::OnPostShow()
				self:::ShowSmartGuidance((LAST=='Smart' or SWAP.smart or LAST=='~Equipment') and set)
			end
		]])
	end
end

function Secure:ClearAllActions(keepToys)
	if keepToys then
		self:Execute([[for k in pairs(DATA) do if k:sub(1,5)~='~toys' then DATA[k]=nil end end
			for k in pairs(META) do if k:sub(1,5)~='~toys' then META[k]=nil end end]])
	else self:Execute('wipe(DATA); wipe(META)') end
	for button in self:EnumerateActive() do
		button:ClearStates(keepToys and '~toys')
	end
	self:ReleaseAll()
end

function Secure:AddSecureMetadata(set, data)
	local args, body = { ring = tostring(set) }, [[
		local meta = META[{ring}];
		if not meta then
			META[{ring}] = newtable();
			meta = META[{ring}];
		end
	]];
	for key, value in pairs(data) do
		body = ('%s\n meta.%s = {%s}'):format(body, key, key)
		args[key] = value;
	end
	return self:Parse(body, args)
end

function Secure:AddSecureAction(set, idx, info)
	local button, newObj = self:TryAcquireRegistered(idx)
	if newObj then
		button:SetFrameLevel(idx + 2)
		button:SetID(idx)
		button:OnLoad()
		button:DisableDragNDrop(true)
		button:SetSize(64, 64)
		self:SetFrameRef(tostring(idx), button)
	end

	self:SetFrameRef(set..':'..idx, button)
	local kind, action, extraInfo = env:GetKindAndAction(info)
	if not kind or not action then
		return -- TODO: not good, we end up with missing indices.
	end
	button:SetState(set, kind, action)
	if self.selectionEntries then
		local id=self:GetSelectionIdentity(info,action)
		local key=tostring(set)
		self.selectionEntries[key]=self.selectionEntries[key] or {}
		self.selectionEntries[key][idx]=id
	end

	local args, body = { container = tostring(set), slot = idx }, [[
		local ring = DATA[{container}];
		if not ring then
			DATA[{container}] = newtable();
			ring = DATA[{container}];
		end

		local slot = ring[{slot}];
		if not slot then
			ring[{slot}] = newtable();
			slot = ring[{slot}];
		end
	]];

	local parseInfo = info.collectionToy and {type='toy',toy=info.collectionToy} or info.gearID and {gearID=info.gearID} or info.outfit and {outfit=info.outfit,outfitIndex=info.outfitIndex} or extraInfo and CreateFromMixins(info, extraInfo) or info;
	for key, value in pairs(parseInfo) do
		body = ('%s\n slot.%s = {%s}'):format(body, key, key)
		args[key] = value;
	end
	return self:Parse(body, args)
end

db:RegisterSafeCallback('OnRingCleared', Secure.RefreshAll, Secure)
db:RegisterSafeCallback('OnRingRemoved', Secure.RefreshAll, Secure)

---------------------------------------------------------------
-- Data handling
---------------------------------------------------------------
function Secure:OnAxisInversionChanged()
	self.axisInversion = db('radialCosineDelta')
	self:SetAttribute('axisInversion', self.axisInversion)
end

function Secure:OnNestedStickChanged(stick)
	if stick then
		self.primaryStickOrder, self.primarySticks = self.stickOrder, self.sticks
		self.stickOrder, self.sticks = {stick}, {[stick] = true}
	elseif self.primaryStickOrder then
		self.stickOrder, self.sticks = self.primaryStickOrder, self.primarySticks
		self.primaryStickOrder, self.primarySticks = nil, nil
	end
end

function Secure:OnPrimaryStickChanged()
	local sticks = db.Radial:GetStickStruct(db('ringPrimaryStick'))
	self:SetSticks(sticks)
	local main = self.stickOrder[1]
	self:SetAttribute('mainStick', main)
	self:SetAttribute('cameraStick', db.Radial:GetStickStruct('Camera')[1])
end

function Secure:OnPositionChanged()
	local pos = db('ringPosition')
	self:ClearAllPoints()
	self:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
end

function Secure:OnSmartBindingsChanged()
	local keys = db.Gamepad:GetBindingKey(self:GetBindingForSet('Smart'), true)
	self:SetAttribute('smartCloseBindings', '|'..table.concat(keys, '|')..'|')
	if self.smartHintSet then self:ShowSmartGuidance(self.smartHintSet) end
end

db:RegisterSafeCallback('OnNewBindings', Secure.OnSmartBindingsChanged, Secure)

function Secure:OnAcceptButtonChanged()
	self:SetAttribute(env.Attributes.AcceptButton, db('ringAcceptButton'))
end

function Secure:OnRemoveButtonChanged()
	self:SetAttribute(env.Attributes.RemoveButton, db('ringRemoveButton'))
end

function Secure:OnPressAndHoldChanged()
	self.pressAndHold = db('ringPressAndHold')
	self:SetAttribute(env.Attributes.PressAndHold, self.pressAndHold)
end

function Secure:OnStickySelectChanged()
	self.stickySelect = db('ringStickySelect')
	self:SetAttribute(env.Attributes.StickySelect, self.stickySelect)
end

db:RegisterSafeCallback('Settings/radialCosineDelta',  Secure.OnAxisInversionChanged, Secure)
db:RegisterSafeCallbacks(Secure.OnPrimaryStickChanged, Secure,
	'Settings/radialPrimaryStick',
	'Settings/ringPrimaryStick'
);
db:RegisterSafeCallback('Settings/ringPosition', Secure.OnPositionChanged, Secure)
db:RegisterSafeCallback('Settings/ringRemoveButton',   Secure.OnRemoveButtonChanged,  Secure)
db:RegisterSafeCallback('Settings/ringAcceptButton',   Secure.OnAcceptButtonChanged,  Secure)
db:RegisterSafeCallback('Settings/ringPressAndHold',   Secure.OnPressAndHoldChanged,  Secure)
db:RegisterSafeCallback('Settings/ringStickySelect',   Secure.OnStickySelectChanged,  Secure)

function Secure:IsSticky() return self.stickySelect end;
function Secure:IsPressAndHold() return self.pressAndHold end;

---------------------------------------------------------------
-- Load the secure environment
---------------------------------------------------------------
env:AddLoader(function(self)
	self:SetAttribute('size', 0)
	self:CreateObjectPool(env.ActionButton:NewPool({
		name   = self:GetName()..'Button';
		header = self;
		mixin  = env.DisplayButton;
		config = env.LABConfig;
	}))

	local sticks = db.Radial:GetStickStruct(db('ringPrimaryStick'))
	db.Radial:Register(self, 'UtilityRing', {
		sticks = sticks;
		sizer  = [[
			local size = self:GetAttribute('size');
		]];
	});

	self:OnPrimaryStickChanged()
	self:OnSmartBindingsChanged()
	self:OnAcceptButtonChanged()
	self:OnPositionChanged()
	self:OnRemoveButtonChanged()
	self:OnAxisInversionChanged()
	self:OnStickySelectChanged()
	self:OnPressAndHoldChanged()
end)
-- The Midnight landing page owns its unlock, rune purchases and confirmations.
if CPAPI.IsRetailVersion then
	local function info()
		local page=ExpansionLandingPage
		local overlay=page and page.overlayFrame
		if not overlay or not overlay.RunesOfPowerFrame or not page.GetOverlayMinimapDisplayInfo
			or not MidnightLandingOverlayMixin or not MidnightLandingOverlayMixin.IsOverlayUnlocked()
			or type(ToggleExpansionLandingPage)~='function' then return end
		local display=page:GetOverlayMinimapDisplayInfo()
		if display and display.title and display.normalAtlas then return display,overlay end
	end
	env.GetFolioInfo=info
	local function journal(stage,detail) CPAPI.JournalAdventure('folio',stage,detail) end
	function env.OpenFolio()
		local display,overlay=info()
		if not display or InCombatLockdown() then journal('unavailableAtSelection');return end
		journal('openRequested')
		if not ExpansionLandingPage:IsShown() then ToggleExpansionLandingPage() end
		journal(overlay:IsVisible() and 'openObserved' or 'openUnverified')
	end
	EventUtil.ContinueOnAddOnLoaded('Blizzard_ExpansionLandingPage',function()
		local page=ExpansionLandingPage
		if not page then return end
		ConsolePort:AddInterfaceCursorFrame(page)
		local hooked=setmetatable({},{__mode='k'})
		local prior,pending
		local function rank(button)
			local data=button.GetNodeInfo and button:GetNodeInfo()
			return data and CPAPI.Scrub(data.activeRank)
		end
		local function observeRank()
			if not pending then return end
			local button=pending.button
			local current=rank(button)
			if button:GetNodeID()==pending.id and current and current~=pending.rank then
				journal('runeRankChanged',pending.id)
				pending=nil
			end
		end
		local function belongs(node)
			while node and not node:IsForbidden() do
				if node==page then return true end
				node=node:GetParent()
			end
			return false
		end
		local function focus()
			local _,overlay=info()
			if not overlay or not overlay:IsVisible() then return end
			local tree=overlay.RunesOfPowerFrame
			local first
			if ConsolePortCursor and ConsolePortCursor.RegisterFolioChoiceTree then ConsolePortCursor:RegisterFolioChoiceTree(tree) end
			if tree.talentButtonCollection and tree.EnumerateAllTalentButtons then
				for button in tree:EnumerateAllTalentButtons() do
					if not button:IsForbidden() and button:IsVisible() then
						if not hooked[button] and button:HasScript('OnClick') then
							if button.GetNodeID and button.GetNodeInfo and button:HasScript('PreClick') then
								button:HookScript('PreClick',function(self)
									if pending then journal('runeOutcomeUnverified',pending.id) end
									local before=rank(self)
									pending=before and {button=self,id=self:GetNodeID(),rank=before}
								end)
								hooksecurefunc(button,'UpdateNodeInfo',observeRank)
							end
							button:HookScript('OnEnter',function(self)
								if ConsolePortCursor and ConsolePortCursor:GetCurrentNode()==self then journal('runeFocusObserved',self.nodeID) end
							end)
							button:HookScript('OnClick',function(self)
								journal('runeClickObserved',self.nodeID)
							end)
							hooked[button]=true
						end
						-- Candidate order comes from the native tree below.
					end
				end
			end
			if tree.GetButtonsInDefaultOrder and tree.talentButtonCollection then
				for _,candidate in ipairs(tree:GetButtonsInDefaultOrder()) do
					if not candidate:IsForbidden() and candidate:IsVisible() then
						local expanded=candidate.SelectionFrame
						if expanded and expanded:IsVisible() then
							for _,option in ipairs(expanded.selectionFrameArray or {}) do
								if not option:IsForbidden() and option:IsVisible() and (not option.IsEnabled or option:IsEnabled()) then first=option;break end
							end
						elseif candidate:IsVisibleAndSelectable() then first=candidate end
						if first then break end
					end
				end
			end
			local cursor=ConsolePortCursor
			if cursor and not InCombatLockdown() then
				if not belongs(cursor:GetCurrentNode()) then cursor:SetCurrentNode(first or overlay.CloseButton,true) end
				journal(belongs(cursor:GetCurrentNode()) and 'focusObserved' or 'focusUnverified')
			end
		end
		local queued
		local function queueFocus()
			if queued or not page:IsVisible() then return end
			queued=true
			RunNextFrame(function() queued=nil;focus() end)
		end
		page:HookScript('OnShow',function()
			prior=ConsolePortCursor and ConsolePortCursor:GetCurrentNode()
			queueFocus()
		end)
		EventRegistry:RegisterCallback('TalentFrameBase.ButtonsUpdated',function(id)
			if not page:IsVisible() then return end
			local _,overlay=info()
			local tree=overlay and overlay.RunesOfPowerFrame
			if tree and tree:GetTalentTreeID()==id then queueFocus() end
		end)
		page:HookScript('OnHide',function() RunNextFrame(function()
			if not page:IsShown() then
				local restore=prior;prior=nil
				local cursor=ConsolePortCursor
				local current=cursor and cursor:GetCurrentNode()
				if cursor and restore and not restore:IsForbidden() and restore:IsVisible() and not belongs(restore)
					and (not current or belongs(current)) and not InCombatLockdown() then
					cursor:SetCurrentNodeIfActive(restore,true)
					journal(cursor:GetCurrentNode()==restore and 'focusRestored' or 'restoreUnverified')
				elseif current and belongs(current) and cursor:IsShown() and not InCombatLockdown() then
					cursor:Refresh()
				end
				if pending then journal('runeOutcomeUnverified',pending.id);pending=nil end
				journal('closedObserved')
				if ConsolePortCursor then journal(belongs(ConsolePortCursor.cancelTarget) and 'hiddenCancelTargetRetained' or 'cancelTargetReleased') end
				journal(ConsolePortCursor and belongs(ConsolePortCursor:GetCurrentNode()) and 'hiddenFocusRetained' or 'focusReleased')
			end
		end) end)
		local available
		local function changed()
			local enabled=not not info()
			if enabled~=available then
				available=enabled
				journal(enabled and 'entryEligible' or 'entryUnavailable')
				Secure:QueueRefresh()
			end
		end
		EventRegistry:RegisterCallback('ExpansionLandingPage.OverlayChanged',changed)
		changed()
		if page:IsShown() then RunNextFrame(focus) end
	end)
end
