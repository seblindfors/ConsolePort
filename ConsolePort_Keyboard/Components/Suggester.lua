local Suggester, _, env = ConsolePortKeyboard.WordSuggester, ...;
local widgetPool, suggestions = CreateFramePool('Frame', Suggester, 'CPKeyboardWordButton'), {};
---------------------------------------------------------------
local MAX_DISPLAY_ENTRIES, WIDGET_HEIGHT, HINT_HEIGHT = 8, 20, 16;
local LIST_WIDTH, LIST_MAX_WIDTH, LIST_PAD, ROW_PAD = 150, 280, 16, 24;
local L, db = env.L, env.db;
---------------------------------------------------------------
-- Auto correct handling
---------------------------------------------------------------

local function OnSuggestionsUpdatedCallback(result, iterator)
	local self = Suggester;

	local widgets, i = wipe(suggestions), 1;
	for word in iterator(result) do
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

	self:SetListWidth(self.chooser ~= nil)
	self:OnSuggestionsChanged()
end

function Suggester:OnWordChanged(word, focus)
	self.lastWord, self.lastFocus = word, focus;
	if self.chooser then return end;
	widgetPool:ReleaseAll()
	env:GetAutoCorrectSuggestions(word, OnSuggestionsUpdatedCallback, MAX_DISPLAY_ENTRIES)
	self.Mime:SetFocus(focus)
end

---------------------------------------------------------------
-- Option chooser for custom keys
---------------------------------------------------------------
local function OptionIterator(options)
	local i = 0;
	return function()
		i = i + 1;
		return options[i];
	end
end

local function GetOptionLabel(option)
	return (option:gsub('|H.-|h%[(.-)%]|h', '%1'));
end

function Suggester:SetOptions(options, callback, name)
	self.chooser = { options = options, callback = callback, offset = 0 };
	self.Mime:Hide()
	self.Title:SetText(name)
	self.Title:Show()
	self:RenderOptions(1)
end

function Suggester:RenderOptions(index)
	local chooser, page = self.chooser, {};
	for i = 1, MAX_DISPLAY_ENTRIES do
		local option = chooser.options[chooser.offset + i];
		page[i] = option and GetOptionLabel(option);
	end
	widgetPool:ReleaseAll()
	OnSuggestionsUpdatedCallback(page, OptionIterator)
	self:SetIndex(index)
end

function Suggester:SetListWidth(chooser)
	local width = LIST_WIDTH;
	if chooser then
		for _, widget in ipairs(suggestions) do
			width = math.max(width, widget.Text:GetStringWidth() + ( LIST_PAD + ROW_PAD ) * 2);
		end
		width = math.min(width, LIST_MAX_WIDTH);
	end
	self:SetWidth(width)
	for _, widget in ipairs(suggestions) do
		widget:SetWidth(width - LIST_PAD * 2)
		widget.Text:ClearAllPoints()
		widget.Text:SetPoint('TOPLEFT', chooser and ROW_PAD or 0, 0)
		widget.Text:SetPoint('BOTTOMRIGHT', chooser and -ROW_PAD or 0, 0)
		widget.Text:SetJustifyH(chooser and 'LEFT' or 'CENTER')
		widget.Text:SetWordWrap(false)
	end
end

function Suggester:ScrollOptions(delta)
	local chooser, index = self.chooser, self.curIndex + delta;
	local shown, total = self.maxIndex, #chooser.options;
	if ( index > shown ) then
		if ( chooser.offset + shown < total ) then
			chooser.offset = chooser.offset + 1;
			return self:RenderOptions(shown)
		end
		chooser.offset = 0;
		return self:RenderOptions(1)
	elseif ( index < 1 ) then
		if ( chooser.offset > 0 ) then
			chooser.offset = chooser.offset - 1;
			return self:RenderOptions(1)
		end
		chooser.offset = math.max(0, total - shown);
		return self:RenderOptions(shown)
	end
	self:SetIndex(index)
end

function Suggester:ClearOptions()
	if not self.chooser then return false end;
	self.chooser = nil;
	self.Title:Hide()
	self.Mime:Show()
	self:UpdateHints()
	self:OnWordChanged(self.lastWord, self.lastFocus)
	return true;
end

function Suggester:PickOption()
	local chooser = self.chooser;
	if not chooser then return false end;
	local option = chooser.options[chooser.offset + (self.curIndex or 1)];
	self:ClearOptions()
	if option then
		chooser.callback(option)
	end
	return true;
end

function Suggester:OnSuggestionsChanged()
	self.curIndex, self.maxIndex = 1, #suggestions;
	self:SetIndex(self.curIndex)
end

function Suggester:SetDelta(delta)
	if self.chooser then
		return self:ScrollOptions(delta)
	end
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
	if self.chooser then
		self:UpdateHints()
	end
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
	local chooser, page = self.chooser, '';
	if ( chooser and #chooser.options > MAX_DISPLAY_ENTRIES ) then
		page = ('   %d/%d'):format(chooser.offset + ( self.curIndex or 1 ), #chooser.options);
	end
	self.Hints:SetText(('%s%s %s   %s %s%s'):format(
		slug('keyboardPrevWordButton'), slug('keyboardNextWordButton'), L'Choose',
		slug('keyboardAutoCorrButton'), L'Insert', page))
end

db:RegisterCallback('OnIconsChanged', Suggester.UpdateHints, Suggester)

function Suggester:OnUpdate()
	self.Caret:Show()
end

Suggester.Title = Suggester:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
Suggester.Title:SetPoint('TOPLEFT', Suggester.Mime, 'TOPLEFT')
Suggester.Title:SetPoint('BOTTOMRIGHT', Suggester.Mime, 'BOTTOMRIGHT')
Suggester.Title:Hide()

---------------------------------------------------------------
local Mime = Suggester.Mime;
---------------------------------------------------------------
local function ExtractCaretAndVisibleText(editBox)
	local regions, text, cursor = { editBox:GetRegions() };
	for i = 1, 2 do -- text and cursor should be the first two.
		local region = regions[i];
		if region:IsObjectType('FontString') then
			text = region;
		elseif region:IsObjectType('Texture') then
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
	if not focus or not isNewFocus then return end;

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
	local tx, ty = self.focusText:GetCenter()
	local cx, cy = self.focusCursor:GetCenter()

	if tx and cx then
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