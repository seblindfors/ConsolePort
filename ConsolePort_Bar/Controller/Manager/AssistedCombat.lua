local _, env = ...
-- Native held casting is attached to Blizzard's ACTIONBUTTON bindings.
-- Let the selected gameplay controller use that binding for assisted slots.
-- The independent Companion reads its device directly and never binds a key.
if CPAPI.IsModernVersion and GetCVar('ActionButtonUseKeyHeldSpell')~=nil and C_ActionBar then
	local published={}
	local function refreshNativeSlots()
		local nextSlots={}
		local pad=C_GamePad
		local deviceCount=0
		local combined=pad and pad.GetCombinedDeviceID and pad.GetCombinedDeviceID()
		for _,id in ipairs(pad and pad.GetAllDeviceIDs and pad.GetAllDeviceIDs() or {}) do
			if id~=combined then deviceCount=deviceCount+1 end
		end
		local first,second
		if CPAPI.GetCompanionControllerIDs then first,second=CPAPI.GetCompanionControllerIDs() end
		local output=CPAPI.FeedbackDevices
		local isolated=deviceCount==1 or (first and second and (tonumber(GetCVar('GamePadSingleActiveID'))==first
			or output and output.transaction and output.first==first))
		isolated=isolated and GetCVarBool('ActionButtonUseKeyHeldSpell') and not (CPAPI.IsTemporaryGameplayController and CPAPI.IsTemporaryGameplayController())
		local slots=isolated and CPAPI.IsRetailVersion and C_ActionBar.FindAssistedCombatActionButtons and C_ActionBar.FindAssistedCombatActionButtons() or {}
		if isolated and CPAPI.IsCamelotVersion then
			local info=GetActionInfo or C_ActionBar.GetActionInfo
			for binding,slot in pairs(env.db.Actionbar.Binding) do
				if info and (binding:match('^ACTIONBUTTON%d+$') or binding:match('^MULTIACTIONBAR%d+BUTTON%d+$')) then
					local kind=info(slot)
					if type(kind)=='table' then kind=kind.actionType end
					if kind=='spell' or Enum.ActionType and Enum.ActionType.Spell and kind==Enum.ActionType.Spell then slots[#slots+1]=slot end
				end
			end
		end
		for _,slot in ipairs(slots) do
			local binding=env.db.Actionbar.Action[slot]
			local widget=env.db.Actionbar.Widget[slot]
			if not widget or widget.action~=slot then binding=nil end
			if binding and (binding:match('^ACTIONBUTTON%d+$') or binding:match('^MULTIACTIONBAR%d+BUTTON%d+$')) then
				nextSlots[binding]=true
			end
		end
		local layers=env.db.Layers
		local changed=false
		for binding in pairs(published) do
			if not nextSlots[binding] then layers:SetAttribute('native-assist-'..binding,nil);changed=true end
		end
		for binding in pairs(nextSlots) do
			if not published[binding] then layers:SetAttribute('native-assist-'..binding,true);changed=true end
		end
		published=nextSlots
		CPAPI.NativeHeldSlots=next(nextSlots) and nextSlots or nil
		if changed then
			layers:Execute([[self:RunAttribute('ReapplyRow')]])
			CPAPI.JournalState('bindings','nativeAssistantAvailable',next(nextSlots)~=nil)
		end
	end
	local observer=CreateFrame('Frame')
	local queued
	local function refresh()
		queued=nil
		if InCombatLockdown() then observer:RegisterEvent('PLAYER_REGEN_ENABLED');return end
		observer:UnregisterEvent('PLAYER_REGEN_ENABLED')
		local observe=CPAPI.ObserveNativeActionBoundary
  if observe then observe('before held binding refresh') end
  refreshNativeSlots()
  if observe then observe('after held binding refresh') end
 end
	local function schedule()
		if InCombatLockdown() then observer:RegisterEvent('PLAYER_REGEN_ENABLED');return end
		if not queued then queued=true;RunNextFrame(refresh) end
	end
	observer:SetScript('OnEvent',schedule)
	EventRegistry:RegisterCallback('ConsolePort.GamepadRolesChanged',schedule,observer)
	CVarCallbackRegistry:RegisterCallback('ActionButtonUseKeyHeldSpell',schedule,observer)
	if IsLoggedIn() then schedule() end
	observer:RegisterEvent('PLAYER_ENTERING_WORLD')
	observer:RegisterEvent('ACTIONBAR_SLOT_CHANGED')
	observer:RegisterEvent('GAME_PAD_CONNECTED')
	observer:RegisterEvent('GAME_PAD_DISCONNECTED')
	observer:RegisterEvent('ACTIONBAR_PAGE_CHANGED')
	observer:RegisterEvent('UPDATE_BONUS_ACTIONBAR')
end

if not AssistedCombatManager then
	return;
end

local AssistedCombatManager, _, env = tFilter(AssistedCombatManager, function(v) return type(v) == 'function' end), ...;
-- These should not be shared with the original.
AssistedCombatManager.rotationSpells = {};
local nextRotation = {};
AssistedCombatManager.autoRotationActionButtons = {};
AssistedCombatManager.assistedHighlightCandidateActionButtons = {};
AssistedCombatManager.spellDataLoadedCancelCallback = nil;
AssistedCombatManager.actionSlots = setmetatable({}, {__mode = 'k'});

function AssistedCombatManager:Init()
	CVarCallbackRegistry:RegisterCallback('assistedCombatIconUpdateRate', self.ProcessCVars, self);
	CVarCallbackRegistry:RegisterCallback('assistedCombatHighlight', self.ProcessCVars, self);

	env:RegisterCallback('ActionButton.OnActionChanged', self.OnActionButtonActionChanged, self);
	env:RegisterCallback('ActionButton.OnTypeChanged', self.OnActionButtonTypeChanged, self);
	EventRegistry:RegisterFrameEventAndCallback('ACTIONBAR_SLOT_CHANGED', self.OnActionSlotChanged, self);

	for button in pairs(env.LAB:GetAllButtons()) do
		if button:GetAttribute(env.Attributes.GUID) and button:GetAttribute('type') == 'action' then
			self:OnActionButtonActionChanged(button)
		end
	end
	self:ProcessCVars();
	self.Init = nil;
end

function AssistedCombatManager:OnSpellsChanged()
	-- update the rotation spells before anything else
	local changed = false
	local rotationSpells = CPAPI.Scrub(C_AssistedCombat.GetRotationSpells());
	if rotationSpells then
		for _, value in ipairs(rotationSpells) do
			local spellID = CPAPI.Scrub(value)
			if spellID then
				nextRotation[spellID] = true
				if not self.rotationSpells[spellID] then changed = true end
			end
		end
	end
	if not changed then
		for id in pairs(self.rotationSpells) do
			if not nextRotation[id] then changed = true; break end
		end
	end
	self.rotationSpells, nextRotation = nextRotation, self.rotationSpells
	wipe(nextRotation)

	local actionSpellID = CPAPI.Scrub(C_AssistedCombat.GetActionSpell());
	self:SetActionSpell(actionSpellID);

	self.hasShapeshiftForms = GetNumShapeshiftForms() > 0;

	-- OnSpellsChanged will fire after VARIABLES_LOADED and PLAYER_ENTERING_WORLD
	if self.Init then
		self:Init();
	elseif changed and self:IsAssistedHighlightActive() then
		self:UpdateAssistedHighlightCandidateActionButtonsList()
	end

	-- Because SPELLS_CHANGED fires at the end of frame, systems responding to synchronous events
	-- would get the wrong info if they rely on AssistedCombatManager:IsRotationSpell or anything that calls it.
	env:TriggerEvent('AssistedCombat.RotationSpellsUpdated');
end

function AssistedCombatManager:SetActionSpell(actionSpellID)
	if self.actionSpellID == actionSpellID then
		return;
	end

	self.actionSpellID = actionSpellID
	self.spellDescription = nil;

	if self.spellDataLoadedCancelCallback then
		self.spellDataLoadedCancelCallback();
		self.spellDataLoadedCancelCallback = nil;
	end

	if actionSpellID then
		-- store the spell description now so there are no sparse headaches later
		local spell = Spell:CreateFromSpellID(actionSpellID);
		self.descriptionRequest = spell
		local cancel = spell:ContinueWithCancelOnSpellLoad(function()
			if self.descriptionRequest ~= spell or self.actionSpellID ~= actionSpellID then return end
			self.descriptionRequest = nil
			self.spellDescription = spell:GetSpellDescription();
			self.spellDataLoadedCancelCallback = nil;
		end);
		if self.descriptionRequest == spell then self.spellDataLoadedCancelCallback = cancel end
	else
		self.descriptionRequest = nil
	end

	env:TriggerEvent('AssistedCombat.OnSetActionSpell', actionSpellID);
end

function AssistedCombatManager:SetCanHighlightSpellbookSpells(on)
	self.canHighlightSpellbookSpells = on;
	env:TriggerEvent('AssistedCombat.OnSetCanHighlightSpellbookSpells');
end

function AssistedCombatManager:ShouldHighlightSpellbookSpell(spellID)
	if not self.canHighlightSpellbookSpells and not self:IsAssistedHighlightActive() then
		return false;
	end

	return self:IsHighlightableSpellbookSpell(spellID);
end

function AssistedCombatManager:ShouldDowngradeSpellAlertForButton(actionButton)
	local action = CPAPI.Scrub(actionButton:GetAttribute('action'));
	if type(action) ~= 'number' or action <= 0 then
		return false;
	end

	local usingAssistedCombat = self:IsAssistedHighlightActive() or
		(CVarCallbackRegistry:GetCVarValueBool('assistedCombatReduceHighlights') and C_ActionBar.HasAssistedCombatActionButtons());
	if not usingAssistedCombat then
		return false;
	end

	-- Only spells that are part of the rotation should have downgrade spell alerts
	local type, id, subType = GetActionInfo(action);
	if CPAPI.IsSecret(type) or CPAPI.IsSecret(id) or CPAPI.IsSecret(subType) then return false end
	if type == 'spell' or (type == 'macro' and subType == 'spell') then
		return self:IsRotationSpell(id);
	end

	return false;
end

-- This will be called when a conditional macro changes which spell will be cast,
-- or when an action changes, like dragging a spell on/off or swapping the main action bar.
function AssistedCombatManager:OnActionButtonActionChanged(actionButton)
	local action = actionButton:GetAttribute('action')
	local actionID = CPAPI.Scrub(action);
	if type(actionID) ~= 'number' or actionID <= 0 then
		self:OnActionButtonTypeChanged(actionButton)
		if CPAPI.IsSecret(action) then self.actionSlots[actionButton] = 0 end
		return
	end
	self.actionSlots[actionButton] = actionID
	self:RefreshCandidate(actionButton)
	local isAssistedCombatAction = CPAPI.Scrub(C_ActionBar.IsAssistedCombatAction(actionID));
	self:ToggleAutoRotationTracking(actionButton, isAssistedCombatAction);

	if self.hasShapeshiftForms then
		self:ForceUpdateAtEndOfFrame();
	end
end

function AssistedCombatManager:OnActionSlotChanged(slot)
 local observe=CPAPI.ObserveNativeActionBoundary
 if observe then observe('slot notification before addon button updates') end
	for button, action in pairs(self.actionSlots) do
		if slot == 0 or action == 0 or slot == action then self:OnActionButtonActionChanged(button) end
	end
 if observe then observe('slot notification after addon button updates') end
end

function AssistedCombatManager:ToggleAutoRotationTracking(actionButton, on)
	if self.autoRotationActionButtons[actionButton] == (on or nil) then return end
	self.autoRotationActionButtons[actionButton] = on or nil; -- remove if falsy
	self:ToggleNextSpellCastTracking(nil, next(self.autoRotationActionButtons) ~= nil);
end

function AssistedCombatManager:OnActionButtonTypeChanged(actionButton)
	self.actionSlots[actionButton] = nil
	if self.assistedHighlightCandidateActionButtons[actionButton] then
		self:SetAssistedHighlightFrameShown(actionButton, false)
		self.assistedHighlightCandidateActionButtons[actionButton] = nil;
	end
	self:ToggleAutoRotationTracking(actionButton, false)
end

-- Will return a spellID for an actionButton that holds a rotation spell (ignoring AssistedRotation button)
-- or any macro (since a macro can contain multiple spells or include non-spells), nil otherwise
function AssistedCombatManager:GetActionButtonSpellForAssistedHighlight(actionButton)
	local action = self.actionSlots[actionButton];
	if action and action > 0 then
		local type, id, subType = GetActionInfo(action);
		if CPAPI.IsSecret(type) or CPAPI.IsSecret(id) or CPAPI.IsSecret(subType) then return end
		if type == 'macro' then
			if subType == 'spell' then
				return id;
			else
				-- This macro doesn't display a spell right now, but it could contain one.
				-- 0 won't match a spell but will keep this button as a candidate.
				return 0;
			end
		elseif type == 'spell' and subType ~= 'assistedcombat' then
			if self:IsRotationSpell(id) then
				return id;
			end
		end
	end
	return nil;
end

-- This is to counteract LAB messing with our highlight frame.
do local key = CPAPI.ActionButtonGUID;
	local function HighlightFrameShow(self, token) if token == key then
		return CPAPI.Index(self).Show(self);
	end end

	local function HighlightFrameHide(self, token) if token == key then
		return CPAPI.Index(self).Hide(self);
	end end

	local function FlipBookAnimPlay(self, token) if token == key then
		return CPAPI.Index(self).Play(self);
	end end

	local function FlipBookAnimStop(self, token) if token == key then
		return CPAPI.Index(self).Stop(self);
	end end

	function AssistedCombatManager:SetAssistedHighlightFrameShown(actionButton, shown)
		-- If the button supports overlay glows (e.g. cluster bars), they will not look
		-- good with the assisted combat glow, so use the button highlight texture instead.
		if actionButton.ShowOverlayGlow and shown then
			return actionButton:LockHighlight()
		elseif actionButton.HideOverlayGlow then
			return actionButton:UnlockHighlight()
		end

		local highlightFrame = actionButton.AssistedCombatHighlightFrame;
		if shown then
			if not highlightFrame then
				highlightFrame = CreateFrame('FRAME', nil, actionButton, 'ActionBarButtonAssistedCombatHighlightTemplate');
				actionButton.AssistedCombatHighlightFrame = highlightFrame;
				highlightFrame:SetPoint('CENTER');
				highlightFrame:SetUsingParentLevel(true);
				highlightFrame.Flipbook:SetDrawLayer('OVERLAY', 7);
				highlightFrame.Hide = HighlightFrameHide;
				highlightFrame.Show = HighlightFrameShow;

				highlightFrame.Flipbook.Anim.Play = FlipBookAnimPlay;
				highlightFrame.Flipbook.Anim.Stop = FlipBookAnimStop;
				highlightFrame.Flipbook.Anim:Play(key);
				highlightFrame.Flipbook.Anim:Stop(key);
				-- stance buttons are smaller
				if not actionButton:GetAttribute('action') then
					highlightFrame.Flipbook:SetSize(48, 48);
				end
			end
			highlightFrame:Show(key);
			if self.affectingCombat then
				highlightFrame.Flipbook.Anim:Play(key);
			else
				highlightFrame.Flipbook.Anim:Stop(key);
			end
		elseif highlightFrame then
			highlightFrame:Hide(key);
		end
	end
end

function AssistedCombatManager:UpdateAllAssistedHighlightFramesForSpell(spellID)
	for actionButton, actionSpellID in pairs(self.assistedHighlightCandidateActionButtons) do
		local show = actionSpellID == spellID;
		self:SetAssistedHighlightFrameShown(actionButton, show);
	end
end

function AssistedCombatManager:BuildAssistedHighlightCandidateActionButtonsList()
	self:UpdateAssistedHighlightCandidateActionButtonsList()
end

function AssistedCombatManager:UpdateAssistedHighlightCandidateActionButtonsList()
	for actionButton in pairs(self.actionSlots) do
		self:RefreshCandidate(actionButton)
	end
end

function AssistedCombatManager:RefreshCandidate(actionButton)
	local spellID = self:IsAssistedHighlightActive() and self:GetActionButtonSpellForAssistedHighlight(actionButton) or nil
	if self.assistedHighlightCandidateActionButtons[actionButton] == spellID then return end
	self.assistedHighlightCandidateActionButtons[actionButton] = spellID
	self:SetAssistedHighlightFrameShown(actionButton, spellID and spellID == self.lastNextCastSpellID)
end

function AssistedCombatManager:UpdateAssistedHighlightState(wasActive)
	local isActive = self:IsAssistedHighlightActive();
	if isActive then
		if not wasActive then
			self:BuildAssistedHighlightCandidateActionButtonsList();

			self.lastNextCastSpellID = nil;
			self:ToggleNextSpellCastTracking(true, nil);

			EventRegistry:RegisterFrameEventAndCallback('PLAYER_REGEN_ENABLED', self.OnPlayerRegenChanged, self);
			EventRegistry:RegisterFrameEventAndCallback('PLAYER_REGEN_DISABLED', self.OnPlayerRegenChanged, self);
		end
	elseif wasActive then
		local spellID = nil;  -- hide all
		self:UpdateAllAssistedHighlightFramesForSpell(spellID);
		-- this must be after UpdateAllAssistedHighlightFramesForSpell
		wipe(self.assistedHighlightCandidateActionButtons);

		self.lastNextCastSpellID = nil;
		self:ToggleNextSpellCastTracking(false, nil);

		EventRegistry:UnregisterFrameEventAndCallback('PLAYER_REGEN_ENABLED', self);
		EventRegistry:UnregisterFrameEventAndCallback('PLAYER_REGEN_DISABLED', self);
	end

	if isActive ~= wasActive then
		env:TriggerEvent('AssistedCombat.OnSetUseAssistedHighlight', isActive);
	end
end

function AssistedCombatManager:ForceUpdateAtEndOfFrame()
	self.updateTimeLeft = 0;
	self.refreshHighlights = true;
end

function AssistedCombatManager:ToggleNextSpellCastTracking(assistedCombat, autoRotation)
	if assistedCombat ~= nil then self.trackAssistedCombat = assistedCombat end;
	if autoRotation   ~= nil then self.trackAutoRotation   = autoRotation end;

	local trackNextSpellCast = self.trackAssistedCombat or self.trackAutoRotation;
	if ( trackNextSpellCast == self.trackNextSpellCast ) then
		return;  -- no change
	end
	self.trackNextSpellCast = trackNextSpellCast;

	if trackNextSpellCast then
		if not self.updateFrame then
			self.updateFrame = CreateFrame('FRAME');
		end
		self.updateTimeLeft = 0;
		self.updateFrame:SetScript('OnUpdate', function(_, elapsed) self:OnUpdate(elapsed); end);
	elseif self.updateFrame then
		self.updateFrame:SetScript('OnUpdate', nil);
	end
end

function AssistedCombatManager:OnUpdate(elapsed)
	self.updateTimeLeft = self.updateTimeLeft - elapsed;
	if self.updateTimeLeft <= 0 then
		self.updateTimeLeft = self:GetUpdateRate();

		local checkForVisibleButton = false;
		local spellID = C_AssistedCombat.GetNextCastSpell(checkForVisibleButton);
		if CPAPI.IsSecret(spellID) then return end
		local changed = spellID ~= self.lastNextCastSpellID
		if changed or self.refreshHighlights then
			if changed and not spellID and self.trackAssistedCombat and not self.loggedClear then
				self.loggedClear = true
				if CPAPI.JournalAdventure then CPAPI.JournalAdventure('assistedCombat','recommendationCleared',self.lastNextCastSpellID) end
			end
			self.refreshHighlights = nil
			self.lastNextCastSpellID = spellID;
			if self.trackAssistedCombat then
				self:UpdateAllAssistedHighlightFramesForSpell(spellID);
			end
			if changed then
				for actionButton in pairs(self.autoRotationActionButtons) do
					actionButton:UpdateAction(true)
					if CPAPI.JournalAssistedVisual then CPAPI.JournalAssistedVisual(actionButton,spellID) end
				end
			end
		end
	end
end

EventRegistry:RegisterFrameEventAndCallback('SPELLS_CHANGED', AssistedCombatManager.OnSpellsChanged, AssistedCombatManager);
if IsLoggedIn() then
	AssistedCombatManager:OnSpellsChanged()
end
