local Keyboard, GetCurrentKeyBoardFocus, bitbor = ConsolePortKeyboard, GetCurrentKeyBoardFocus, bit.bor;
local IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown = IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown;
local Observer, _, env = CreateFrame('Frame'), ...;

-- Blizzard owns all edits in the listing form, its search box and application note.
-- Some disable programmatic Insert/SetText without exposing a corresponding getter.
local function fieldOwner(edit)
	local lfg=LFGListFrame
	if not edit or not lfg or edit:IsForbidden() then return end
	local entry=lfg.EntryCreation
	local search=lfg.SearchPanel
	if search and edit==search.SearchBox then return search end
	local app=LFGListApplicationDialog
	local parent=edit
	while parent do
		if parent==entry or parent==app then return parent end
		if not parent.GetParent or parent:IsForbidden() then return end
		parent=parent:GetParent()
	end
end
function Keyboard:NativeEditOwnsInput()
	return fieldOwner(GetCurrentKeyBoardFocus())~=nil
end

local hooked=setmetatable({},{__mode='k'})
local lastEdit,lastOwner,origin,sawInput
local function record(stage)
	CPAPI.JournalAdventure('nativeGroupText',stage)
end
local function textChanged(edit,userInput)
	if edit==lastEdit and CPAPI.Scrub(userInput) and not sawInput then
		sawInput=true
		record('nativeTextChangeObserved')
	end
end
local function observe(edit,owner)
	if lastEdit then
		record(sawInput and 'editEndedAfterChange' or 'editEndedWithoutObservedChange')
		if not edit and not GetCurrentKeyBoardFocus() and origin and not origin:IsForbidden() and origin:IsVisible()
			and lastOwner:IsVisible() and not InCombatLockdown() then
			if not ConsolePort:GetCursorNode() then ConsolePort:SetCursorNodeIfActive(origin,true) end
			record(ConsolePort:IsCursorNode(origin) and 'controllerFocusRestored' or 'controllerFocusElsewhere')
		end
	end
	lastEdit,lastOwner,origin,sawInput=edit,owner,nil,nil
	if edit then
		local node=ConsolePort:GetCursorNode()
		if node and ConsolePort:IsCursorNode(node) then origin=node end
		if not hooked[edit] then edit:HookScript('OnTextChanged',textChanged);hooked[edit]=true end
		record('nativeFocusAcquired')
	end
end

function Observer:UpdateFocus()
	local focus = self.forceFrame;
	if focus == nil then
		focus = GetCurrentKeyBoardFocus()
	end

	if self.observedFocus~=focus then
		self.observedFocus=focus
		self.nativeOwner=fieldOwner(focus)
		if self.nativeOwner or lastEdit then observe(self.nativeOwner and focus,self.nativeOwner) end
	end
	local valid = not self.nativeOwner and focus
		and not focus:IsForbidden()
		and not focus:IsAnchoringRestricted()
		and not focus:GetAttribute(env.Attributes.HideKeyboard);
	focus = valid and focus or nil;
	local changed = focus ~= self.focusFrame;
	if changed then
		self.focusFrame = focus;
		self.focusText, self.focusPos = nil, nil;
	end

	return focus, changed, valid;
end

function Observer:OnUpdate(elapsed)
	local focus, changed, valid = self:UpdateFocus()
	if changed then
		Keyboard:OnFocusChanged(valid and focus)
	end
	if not valid or not Keyboard:IsShown() then return end
	Keyboard:SetState(1 + bitbor(
		IsShiftKeyDown()   and 0x1 or 0,
		IsControlKeyDown() and 0x2 or 0,
		IsAltKeyDown()     and 0x4 or 0)
	);
	if focus.IsPassword and focus:IsPassword() then
		if self.focusText then Keyboard.WordSuggester:Reset();self.focusText,self.focusPos=nil,nil end
		return
	end
	local text, pos = CPAPI.Scrub(focus:GetText(), focus:GetUTF8CursorPosition())
	if type(text) ~= 'string' or type(pos) ~= 'number' then
		if self.focusText then Keyboard.WordSuggester:Reset() end
		self.focusText, self.focusPos, Keyboard.cachedFocusText = nil, nil, nil;
		return
	end
	if text ~= self.focusText or pos ~= self.focusPos then
		self.focusText, self.focusPos = text, pos;
		Keyboard:OnTextChanged(text, pos, focus)
	end
end

function Keyboard:ForceFocus(frame)
	Observer.forceFrame = frame;
end

function env:ToggleObserver(enabled)
	Observer:SetScript('OnUpdate', enabled and Observer.OnUpdate or nil)
	if not enabled then
		Observer.observedFocus,Observer.nativeOwner,lastEdit,lastOwner,origin,sawInput=nil,nil,nil,nil,nil,nil
		Observer.focusFrame, Observer.focusText, Observer.focusPos = nil, nil, nil;
		Keyboard:OnFocusChanged(nil)
	end
end
