local Suggester, _, env = ConsolePortKeyboard.WordSuggester, ...;
local widgetPool, suggestions = CreateFramePool('Frame', Suggester, 'CPKeyboardWordButton'), {};
---------------------------------------------------------------
local MAX_DISPLAY_ENTRIES, WIDGET_HEIGHT, HINT_HEIGHT = 8, 20, 16;
local L, db = env.L, env.db;
---------------------------------------------------------------
-- Auto correct handling
---------------------------------------------------------------

local function OnSuggestionsUpdatedCallback(result, iterator, choices, actions)
	local self = Suggester;

	local chosen=self.curIndex and self.selectedWord
	widgetPool:ReleaseAll()
	local widgets, i = wipe(suggestions), 1;
	local seen={}
	self.choiceActions={}
	local function words()
		local tools
		for index,label in ipairs(choices or {}) do
			seen[label]=true
			if label=='Chat tools' then tools=actions[index] else coroutine.yield(label,actions[index]) end
		end
		for value in iterator(result) do
			if tools and i>=MAX_DISPLAY_ENTRIES then break end
			if not seen[value] then coroutine.yield(value) end
		end
		if tools then coroutine.yield('Chat tools',tools) end
	end
	for word,apply in coroutine.wrap(words) do
		self.choiceActions[i]=apply
		local widget, newObj = widgetPool:Acquire()
		if newObj then
			widget.Hilite:AddMaskTexture(self.Background.FillMask)
		end
		widget.Text:SetText(word)
		widget:Show()
		widgets[i], i = widget, i + 1;
		if i > MAX_DISPLAY_ENTRIES then
			break
		end
	end

	local mimeHeight = self.Mime:GetHeight();
	self:SetHeight(Clamp((#widgets + 1) * WIDGET_HEIGHT + mimeHeight + HINT_HEIGHT, 100, 220))
	self.Hints:SetShown(#widgets > 0)
	local prev = self.Mime;
	for row, widget in ipairs(widgets) do
		widget:SetPoint('TOP', prev, 'BOTTOM', 0, row == 1 and -8 or 0)
		prev = widget;
	end

	self:OnSuggestionsChanged()
	if chosen and chosen~='Chat tools' then for index,w in ipairs(widgets) do if chosen==w.Text:GetText() then self:SetIndex(index);break end end end
end

function Suggester:Reset()
	self.choiceActions=nil
	env:CancelSuggestions()
	widgetPool:ReleaseAll()
	wipe(suggestions)
	self.selectedWord, self.curIndex, self.maxIndex = nil, nil, nil;
	self.Hints:Hide()
	self.Mime:SetFocus(nil)
end

function Suggester:OnWordChanged(word, focus, text)
	widgetPool:ReleaseAll()
	wipe(suggestions)
	self.selectedWord, self.curIndex, self.maxIndex = nil, nil, nil;
	env:CancelSuggestions()
	local choices,actions,menu=env:ChatChoices(focus,text)
	local function display(result,iterator) OnSuggestionsUpdatedCallback(result,iterator,choices,actions) end
	if choices then display({},function() return function() end end);CPAPI.Communication.Note('choices available',#choices) end
	if not menu and word~='' and (not choices or db('smartPredict')) then
		env:GetAutoCorrectSuggestions(word, display, MAX_DISPLAY_ENTRIES)
	elseif not choices then display({},function() return function() end end) end
	self.Mime:SetFocus(focus)
end

function Suggester:OnSuggestionsChanged()
	self.curIndex, self.maxIndex = 1, #suggestions;
	self:SetIndex(self.curIndex)
end

function Suggester:SetDelta(delta)
	if self.curIndex and self.maxIndex then
		local newIndex = self.curIndex + delta;
		if newIndex < 1 then return self:SetIndex(self.maxIndex) end;
		if newIndex > self.maxIndex then return self:SetIndex(1) end;
		self:SetIndex(Clamp(newIndex, 1, self.maxIndex))
	end
end

function Suggester:SetIndex(index)
	self.selectedWord, self.curIndex = nil, index;
	for i, widget in ipairs(suggestions) do
		widget.Hilite:Hide()
	end
	local widget = suggestions[index];
	if widget then
		widget.Hilite:Show()
		self.selectedWord = widget.Text:GetText()
	end
end

function Suggester:ApplyChatChoice()
	local callback=self.choiceActions and self.choiceActions[self.curIndex]
	if callback then callback();return true end
end

function Suggester:GetSuggestion()
	return self.selectedWord;
end

function Suggester:UpdateHints()
	local device = db('Gamepad/Active')
	if not device then return self.Hints:SetText('') end;
	local function slug(varID)
		return device:GetHotkeyStringForButton(db(varID)) or '';
	end
	self.Hints:SetText(('%s%s %s   %s %s'):format(
		slug('keyboardPrevWordButton'), slug('keyboardNextWordButton'), L'Choose',
		slug('keyboardAutoCorrButton'), L'Insert'))
end

db:RegisterCallback('OnIconsChanged', Suggester.UpdateHints, Suggester)

function Suggester:OnUpdate()
	self.Caret:Show()
end

---------------------------------------------------------------
local Mime = Suggester.Mime;
---------------------------------------------------------------
local function ExtractCaretAndVisibleText(editBox)
	local regions, text, cursor = { editBox:GetRegions() };
	for i = 1, 2 do -- text and cursor should be the first two.
		local region = regions[i];
		if region and region:IsObjectType('FontString') then
			text = region;
		elseif region and region:IsObjectType('Texture') then
			cursor = region;
		end
		if text and cursor then
			return text, cursor;
		end
	end
end

function Mime:SetFocus(focus)
	local isNewFocus = self.focus ~= focus;
	self.focus = focus;
	if not focus then
		self.focusText, self.focusCursor = nil, nil;
		self.Text:SetText('')
		return self:SetScript('OnUpdate', nil)
	end
	if not isNewFocus then return end;

	self.focusText, self.focusCursor = ExtractCaretAndVisibleText(focus)

	local isValid = not not (self.focusText and self.focusCursor);
	if not isValid then return self:SetScript('OnUpdate', nil) end;

	self.Text:SetFontObject(self.focusText:GetFontObject())
	self.Cursor:SetSize(self.focusCursor:GetSize())
	self:SetHeight(Clamp(select(2, self.Text:GetFont()) + 4, 20, 40))

	self.throttle = 0;
	self:SetScript('OnUpdate', self.OnUpdate)
end

function Mime:OnUpdate(elapsed)
	self.throttle = self.throttle + elapsed;
	if self.throttle < 0.05 then return end;
	self.throttle = 0;

	if not (self.focusText and self.focusCursor) then return end
	self.Text:SetText(self.focusText:GetText())
	self.Text:SetSize(self.focusText:GetSize())

	-- Get the center positions of the focus text and cursor
	local tx, ty = CPAPI.Scrub(self.focusText:GetCenter())
	local cx, cy = CPAPI.Scrub(self.focusCursor:GetCenter())

	if tx and ty and cx and cy then
		-- Calculate the offset
		local dx, dy = cx - tx, cy - ty;

		-- Move the mimed text so its center matches the cursor's center
		self.Text:ClearAllPoints()
		self.Text:SetPoint("CENTER", self.Cursor, "CENTER", -dx, -dy)
	end
end

---------------------------------------------------------------
-- Init
---------------------------------------------------------------
Suggester.Fill:SetVertexColor(0.12, 0.12, 0.12, .75)
