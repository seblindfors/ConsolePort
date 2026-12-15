local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
local Ring = ConsolePortUtilityToggle; env.Frame = Ring;
---------------------------------------------------------------

-- Use the same bottom bar and pooled glyphs as the Menu Ring. Only advertise
-- keys whose effective binding still reaches the indicated action.
function Ring:ShowSmartGuidance(set)
	local handle=db.UIHandle
	if not handle then return end
	if not set then
		if not self.smartHintSet then return end
		self.smartHintSet=nil
		if handle:IsHintFocus(self) then
			handle:HideHintBar()
			local prior=self.previousHintOwner
			if prior and not prior:IsVisible() then prior=nil end
			handle:SetHintFocus(prior,true)
			if prior and self.previousHintsVisible then handle:RestoreHints() else handle:HideHintBar() end
		end
		handle:ClearHintsForFrame(self)
		self.smartHintSet,self.previousHintOwner,self.previousHintsVisible=nil,nil,nil
		CPAPI.JournalAdventure('smartRing',handle:IsHintFocus(self) and 'hintReleaseUnverified' or 'hintsReleased')
		return
	end
	if not self.smartHintSet then
		self.previousHintOwner=handle:GetHintFocus()
		self.previousHintsVisible=handle.HintBar.presentationRequested
	end
	self.smartHintSet=set
	handle:ResetHintBar()
	handle:ClearHintsForFrame(self)
	handle:SetHintFocus(self,true)
	local shown={}
	local function hint(key,binding,label)
		if not key or CPAPI.GetBindingAction(key,true)~=binding then return end
		local base=key:match('(PAD[%w]+)$')
		if not base then return end
		local text=label
		if key~=base then
			local mods=db.Hotkeys:GetButtonSlugForChord(key,true)
			text=(mods and #mods>0 and table.concat(mods,'+') or key:sub(1,#key-#base-1))..'  '..label
		end
		local widget=handle:AddHint(key,text,base)
		if widget and widget:IsShown() then shown[#shown+1]=key end
	end
	local prefix='CLICK '..self:GetName()..':'
	local stick=self:GetAttribute('stick1')
	local aim=stick=='Left' and 'Left stick' or stick=='Right' and 'Right stick' or stick=='Gyro' and 'Gyro'
	local selectText=aim and (aim..' aim / '..(SELECT or 'Select')) or SELECT or 'Select'
	if set=='Addons' then
		hint('PAD1',prefix..'AddonPrimary',USE)
		hint('PAD4',prefix..'AddonSecondary',SECONDARY or 'Secondary')
		hint('PAD2',prefix..'AddonBack',BACK)
	else
		hint(self:GetAttribute('acceptButton'),prefix..(set=='Smart' and 'SmartAccept' or 'NestedAccept'),selectText)
		local remove=self:GetAttribute(env.Attributes.RemoveButton)
		if remove and not self:GetAttribute(env.Attributes.RemoveBlocked) then
			hint(remove,'CLICK '..self.Remove:GetName()..':LeftButton',REMOVE)
		end
	end
	for key in (self:GetAttribute('smartCloseBindings') or ''):gmatch('[^|]+') do hint(key,prefix..'Smart',CLOSE) end
	if #shown==0 then handle:HideHintBar() end
	CPAPI.JournalAdventure('smartRing',#shown==0 and 'noResolvedHints' or handle.HintBar:IsVisible() and 'hintsDisplayed' or 'hintsSuppressed',tostring(set)..' '..table.concat(shown,','))
end

function Ring:OnSizeChanged()
	local width, height = self:GetSize()
	if not CPAPI.IsModernVersion then self.BgRunes:SetSize(width * 0.8, height * 0.8) end
	self.StickySlice:UpdateSize(width, height)
end

-- Retain the current wedge for a small angular margin. Inside that margin
-- an explicit commit requires an unambiguous hardware direction.
function Ring:GetAim(x,y,len,size)
	if not size or size<1 or len<math.max(.18,self:GetValidThreshold()) then return end
	local index=self:GetIndexForPos(x,y,len,size)
	local previous=self:GetFocusIndex()
	if index and previous and previous<=size and previous~=index then
		local angle=db.Radial:GetNormalizedAngle(x,y)
		local distance=db.Radial:GetAngleDistance(angle,db.Radial:GetAngleForIndex(previous,size))
		if distance<=180/size+math.min(4,24/size) then return previous end
	end
	return index
end

function Ring:RefreshOpeningHighlight()
	local size = self:GetAttribute('size') or 0
	local state = db.Gamepad:GetState()
	local best
	if size > 0 and state and state.sticks and self.sticks then
		for id, name in db:For('Gamepad/Index/Stick/ID') do
			local stick = self.sticks[name] and state.sticks[id]
			if stick and stick.len > 0 and (not best or stick.len > best.len) then best = stick end
		end
	end
	local index=best and self:GetAim(best.x,best.y,best.len,size)
	if index then
		self.ActiveSlice:SetIndex(index, size)
		local axis=self:GetAttribute("state")=="Smart" and 1 or self.axisInversion
		self:ReflectStickPosition(axis * best.x, axis * best.y, best.len, self:IsValidThreshold(best.len))
	else
		self.ActiveSlice:SetOpacity(0)
		self.Arrow:SetAlpha(0)
	end
end

function Ring:OnDisplay()
	self:OnStickyIndexChanged()
	self:RefreshOpeningHighlight()
	if CPAPI.JournalReadback then CPAPI.JournalReadback('ringOpen',self,self.stickyIndex) end
end

function Ring:OnStickyIndexChanged()
	self.stickyIndex = self:GetCurrentMetadataValue(env.Attributes.Sticky)
	local nested=self.NestedHighlight and self:NestedHighlight()
	if nested then self.stickyIndex=nested end
	local enableStickySlice = (nested or self.stickySelect) and self.stickyIndex;
	self.StickySlice:SetShown(enableStickySlice)
	if enableStickySlice then
		self.StickySlice:SetAlpha(1)
		self.StickySlice:SetIndex(self.stickyIndex, self:GetAttribute('size'))
	end
end

Ring:SetScript('OnSizeChanged', Ring.OnSizeChanged)
Ring:HookScript('OnShow', Ring.OnDisplay)
env:AddLoader(function(self)
	self.StickySlice:Hide()
	self:RegisterColorCallbacks()
	self:UpdateColorSettings()
	if CPAPI.IsModernVersion then
		self.BgRunes:Hide()
		self.PulseAnim:Stop()
		self.PulseRotateAnim:Stop()

	else
		self.BgRunes:SetAtlas('ChallengeMode-RuneBG')
	end
end)

---------------------------------------------------------------
-- Frontend
---------------------------------------------------------------
local Clamp = Clamp;

function Ring:OnInput(x, y, len)
	local size  = self:GetAttribute('size')
	local index = self:GetAim(x,y,len,size)
	local obj = self:SetFocusByIndex(index,index)
	local valid = index ~= nil
	local axis=self:GetAttribute('state')=='Smart' and 1 or self.axisInversion
	local rot = self:ReflectStickPosition(axis*x,axis*y, len, valid)
	self:SetAnimations(obj, rot, len)

	if self.stickyIndex then
		self.StickySlice:SetAlpha(Clamp(1 - len, 0, 1))
	end
end

function Ring:GetTooltipRemovePrompt()
	if self:GetAttribute(env.Attributes.RemoveBlocked) then return end;
	return env:GetTooltipPrompt(REMOVE, self:GetAttribute(env.Attributes.RemoveButton));
end

function Ring:GetTooltipUsePrompt()
	return env:GetTooltipPrompt(USE, self:GetValidAcceptButton());
end

function Ring:GetValidAcceptButton()
	return   self:GetAttribute(env.Attributes.TriggerButton)
	or ( not self:GetAttribute(env.Attributes.AcceptBlocked)
	     and self:GetAttribute(env.Attributes.AcceptButton) );
end

function Ring:ResetRingDisplay()
	self:DismissNestedPreview()
	self:SetFocusByIndex(nil)
	self.ReportData = nil
end

function Ring:DismissNestedPreview()
	local preview = env.NestedRing
	if preview and preview:IsShown() then preview:Hide() end
end

function Ring:OnSelection(running)
	if running then
		self.ReportData = {};
	else
		local selected = self.ReportData
		if CPAPI.JournalCheckpoint then
			CPAPI.JournalCheckpoint('ring',selected and selected.index and 'selection observed' or 'no selection','selection',selected and (selected.type or selected.typerelease or selected.typepress),selected and selected.index)
		end
		self.ReportData = nil;
		if selected and selected.ring then
			if self.smartHintSet then
				CPAPI.JournalAdventure('smartRing','ringOpened',self:GetAttribute('state'))
			end
			self:SetFocusByIndex(nil)
			db.Radial:ToggleFocusFrame(self, true)
			self:RefreshOpeningHighlight()
		end
		if selected and selected.autoassigned and type(selected.action)=='number' then
			local has=C_ActionBar and C_ActionBar.HasAction or HasAction
			local populated=has and CPAPI.Scrub(has(selected.action))
			CPAPI.JournalAdventure('utility',populated==nil and 'slotUnobservable' or populated and 'populatedSlotSelected' or 'emptySlotSelected',selected.action)
		end
		env:TriggerEvent('OnSelectionChanged', selected)
	end
end

function Ring:OnSelectionAttributeAdded(attribute, value)
	if attribute=='index' then
		if CPAPI.JournalReadback then CPAPI.JournalReadback('ringIndex',self,value) end
		self:RememberNested(value)
		if self.smartHintSet then CPAPI.JournalAdventure('smartRing','entrySelected',value) end
	end
	self.ReportData[attribute] = value;
end

---------------------------------------------------------------
-- Animations
---------------------------------------------------------------
function Ring:SetAnimations(obj, rot, len)
	if CPAPI.IsModernVersion then return end
	local pulse = Clamp(len, 0.05, 0.25)

	self.PulseAnim.PulseIn:SetFromAlpha(pulse / 2)
	self.PulseAnim.PulseIn:SetToAlpha(pulse)
	self.PulseAnim.PulseOut:SetToAlpha(pulse / 2)
	self.PulseAnim.PulseOut:SetFromAlpha(pulse)
end

Ring:HookScript('OnHide', function(self)
	self:DismissNestedPreview()
	self:SetAnimations(nil, 0, 0)
	self:SetSliceTextAlpha(1)
end)

---------------------------------------------------------------
-- Announcements
---------------------------------------------------------------
local Messages, MessageCount = {}, 0;

function Ring:AnnounceAddition(link, set, force)
	local slug = self:GetButtonSlugForSet(set or 'LeftButton')
	if MessageCount > 10 then
		wipe(Messages)
		MessageCount = 0;
	end
	local messageID = self:GetBindingSuffixForSet(set) .. link;
	local messageIsNew = not Messages[messageID];
	if force or messageIsNew then
		CPAPI.Log('%s was added to your utility ring. Use: %s', link, slug or NOT_BOUND)
		Messages[messageID] = true;
		if messageIsNew then
			MessageCount = MessageCount + 1;
		end
	end
end

function Ring:AnnounceRemoval(link, set)
	CPAPI.Log('%s was removed from your utility ring.', link)
	local messageID = self:GetBindingSuffixForSet(set) .. link;
	if Messages[messageID] then
		Messages[messageID] = nil;
		MessageCount = MessageCount - 1;
	end
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
env:RegisterCallback('OnButtonFocus', function(self, button, focused)
	if not button:IsOwned(self) then return end;
	if focused then
		if button:IsCustomType() then
			self:SetSliceTextAlpha(0)
		else
			self:SetActiveSliceText(button:GetActiveText())
		end
	else
		self:SetActiveSliceText(nil)
		self:SetSliceTextAlpha(1)
	end
end, Ring)

env:RegisterCallback('OnButtonUpdated', function(self, button)
	if not button:IsOwned(self) then return end;
	self:SetSliceText(button:GetID(), button:GetActiveText())
end, Ring)