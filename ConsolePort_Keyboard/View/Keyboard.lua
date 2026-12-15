local Keyboard, env, db = CPAPI.EventHandler(ConsolePortKeyboard, {'PLAYER_LOGOUT'}), CPAPI.GetEnv(...);
Mixin(Keyboard, CPPropagationMixin, db.Radial.CalcMixin)

local function SetCursorControl(enabled)
	if InCombatLockdown() then return end
	if IsGamePadFreelookEnabled() == enabled then SetGamePadFreeLook(not enabled) end
	if IsGamePadCursorControlEnabled() ~= enabled then SetGamePadCursorControl(enabled) end
	SetCursor(enabled and 'Interface/Cursor/UI-Cursor-SizeLeft.crosshair' or nil)
end

---------------------------------------------------------------
-- Hardware events
---------------------------------------------------------------
local VALID_VEC_LEN, VALID_DSP_LEN = 0.5, 0.15;

function Keyboard:Left(x, y, len)
	self:ReflectStickPosition(x, y, len, len > VALID_VEC_LEN)

	local oldFocusSet = self.focusSet;
	self.focusSet = len > VALID_VEC_LEN and
		self.Registry[self:GetIndexForPos(x, y, len, self.numSets)]

	local isNewFocusSet = oldFocusSet ~= self.focusSet;
	local hasFocusset   = not not self.focusSet;

	if oldFocusSet and isNewFocusSet then
		oldFocusSet:OnStickChanged(0, 0, 0, false)
		oldFocusSet:SetHighlight(false)
	end
	if isNewFocusSet and hasFocusset then
		self.focusSet:SetHighlight(true)
		SetCursorControl(false)
	end
	self.Controls:SetHighlight(not hasFocusset)

	return false;
end

function Keyboard:Right(x, y, len)
	if self.focusSet then
		self.focusSet:OnStickChanged(x, y, len, len > VALID_DSP_LEN)
	else
		SetCursorControl(true)
	end
	if not self.inputLock and len > VALID_VEC_LEN then
		self.inputLock = true;
		self:Insert()
	elseif len <= VALID_VEC_LEN then
		self.inputLock = false;
	end

	return false;
end

function Keyboard:Cursor()
	if self.focusSet then return true end;
	self:MoveToCursor()
	return true;
end

function Keyboard:OnGamePadStick(stick, x, y, len)
	if self.NativeEditOwnsInput and self:NativeEditOwnsInput() then return self:SetPropagation(true) end
	local propagate = false;
	if self[stick] then
		propagate = self[stick](self, x, y, len)
	end
	self:SetPropagation(propagate)
end

function Keyboard:OnGamePadButtonDown(button)
	if self.NativeEditOwnsInput and self:NativeEditOwnsInput() then return self:SetPropagation(true) end
	if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and db.Gamepad.IsPointerClickChord and db.Gamepad:IsPointerClickChord(button) then
		return self:SetPropagation(true)
	end
	if self.ChatEnterIsBound and self:ChatEnterIsBound(button) then
		return self:SetPropagation(true)
	end
	if self.SubmitChatInput and self.commands[button] == self.Enter and self:IsChatField(self.focusFrame)
	and not IsModifierKeyDown() then
		self:SetPropagation(false)
		if not self:Stroke(button) then self:SubmitChatInput() end
		return
	end
	local callback = self.commands[button];
	if callback then
		callback(self, button)
		return self:SetPropagation(false)
	end
	self:SetPropagation(true)
end

-- Finish editing first; only a fresh hardware click on Blizzard's Okay
-- button should submit an outfit purchase or rename.
local function GetOutfitOkay(edit)
	local popup = TransmogFrame and TransmogFrame.OutfitPopup
	local border = popup and popup.BorderBox
	if border and border.IconSelectorEditBox == edit and popup:IsVisible() then
		return border.OkayButton
	end
end

-- Retain the edit path for this opening only. Never retain the outfit name.
local editPopup,lastEdit
local function rememberEdit(edit,stage)
	if not GetOutfitOkay(edit) then return end
	local popup=TransmogFrame.OutfitPopup
	if editPopup~=popup then
		editPopup=popup
		popup:HookScript('OnHide',function() lastEdit=nil end)
	end
	lastEdit=stage
	CPAPI.JournalEvent('transmog','controller name edit',stage)
end
function CPAPI.GetOutfitKeyboardEditStage(popup)
	if popup==editPopup and popup:IsVisible() then return lastEdit end
end

function Keyboard:OnGamePadButtonUp(button)
	if button ~= self.outfitEnterButton then return end
	self.outfitEnterButton = nil
	self:SetPropagation(false)
	local edit = self.focusFrame
	local okay = GetOutfitOkay(edit)
	if not okay or InCombatLockdown() or not okay:IsEnabled() then return end
	edit:ClearFocus()
	self:OnFocusChanged(nil)
	if CPAPI.BeginOutfitConfirmation(okay) then
		CPAPI.JournalEvent('transmog','native confirmation pointer prepared');return
	end
	RunNextFrame(function()
		if not InCombatLockdown() and GetOutfitOkay(edit) == okay and okay:IsVisible()
			and not GetCurrentKeyBoardFocus() then
			ConsolePort:SetCursorNode(okay, true, true)
		end
	end)
end

function Keyboard:OnFocusChanged(frame)
	if self.focusFrame ~= frame then self.outfitEnterButton = nil end
	if self.focusFrame ~= frame then
		env:ClearChatTools()
		if self.focusFrame then CPAPI.Communication.Note('keyboard focus released') end
		if frame then CPAPI.Communication.Note('keyboard focus acquired') end
		self.WordSuggester:Reset()
		self.cachedFocusText = nil;
	end
	self.focusFrame = frame;
	self:SetShown(frame)
	self:UpdateSpline()
end

function Keyboard:SetState(state)
	if not self:IsShown() then return end
	if self.state == state then return end

	self.state = state;
	for widget in self:EnumerateActive() do
		widget:SetState(state)
	end
	self:UpdateModifierGlyphs()
end

local MODIFIER_GLYPHS = { {'SHIFT', 0x1}, {'CTRL', 0x2}, {'ALT', 0x4} };
local MODIFIER_GLYPH_SIZE, MODIFIER_GLYPH_GAP = 20, 4;

function Keyboard:UpdateModifierGlyphs()
	local device = db('Gamepad/Active')
	local glyphs = self.ModifierGlyphs;
	if not glyphs then
		local holder = CreateFrame('Frame', nil, self)
		holder:SetPoint('BOTTOM', self, 'TOP', 0, 72)
		holder:SetSize(1, MODIFIER_GLYPH_SIZE)
		holder:SetFrameLevel(self:GetFrameLevel() + 20)
		glyphs = { holder = holder };
		self.ModifierGlyphs = glyphs;
	end
	local holder = glyphs.holder;
	local bits, shown = (self.state or 1) - 1, {};
	for i, modifier in ipairs(MODIFIER_GLYPHS) do
		local glyph = glyphs[i];
		if not glyph then
			glyph = holder:CreateTexture(nil, 'OVERLAY')
			glyph:SetSize(MODIFIER_GLYPH_SIZE, MODIFIER_GLYPH_SIZE)
			glyphs[i] = glyph;
		end
		local button = device and db.Gamepad.Index.Modifier.Key[modifier[1]];
		if button then
			local icon, isAtlas = device:GetIconForButton(button, 32)
			CPAPI.SetTextureOrAtlas(glyph, {icon, isAtlas})
			glyph:SetAlpha(bit.band(bits, modifier[2]) > 0 and 1 or 0.3)
			glyph:Show()
			shown[#shown + 1] = glyph;
		else
			glyph:Hide()
		end
	end
	local stride = MODIFIER_GLYPH_SIZE + MODIFIER_GLYPH_GAP;
	for i, glyph in ipairs(shown) do
		glyph:ClearAllPoints()
		glyph:SetPoint('CENTER', holder, 'CENTER', (i - (#shown + 1) / 2) * stride, 0)
	end
end

db:RegisterCallbacks(Keyboard.UpdateModifierGlyphs, Keyboard,
	'Gamepad/Active',
	'OnIconsChanged',
	'OnModifierChanged'
);

---------------------------------------------------------------
-- Input scripts
---------------------------------------------------------------
local utf8 = env.utf8;

function Keyboard:GetFocusKey(index)
	if not self.focusSet then return end;
	return self.focusSet:GetKeyByIndex(index);
end

function Keyboard:Stroke(button)
	local index = env.StrokeIndex[button];
	if not index then return false end;
	local key = self:GetFocusKey(index);
	if not key then
		self.Controls:GetKeyByIndex(index):Flash()
		return false;
	end
	key:Flash()
	self:Insert(key)
	return true;
end

function Keyboard:Insert(key)
	key = key or self.focusSet and self.focusSet.focusKey;
	if key then
		self.focusFrame:Insert(env:PrepareChatKey(self.focusFrame,key:GetText()))
		rememberEdit(self.focusFrame,'insert')
	end
end

function Keyboard:Escape(button)
	if self:Stroke(button) then return end;
	ExecuteFrameScript(self.focusFrame, 'OnEscapePressed')
	self:OnFocusChanged(nil)
end

function Keyboard:Enter(button)
	if self:Stroke(button) then return end;
	if self.IsChatField and self:IsChatField(self.focusFrame) then
		-- In combat the Send message button remains available to the pointer.
		-- Keep the draft and focus until a real click or native Enter submits it.
		return
	end
	self.cachedFocusText = nil;
	if GetOutfitOkay(self.focusFrame) then
		self.outfitEnterButton = button
	else
		ExecuteFrameScript(self.focusFrame, 'OnEnterPressed')
	end
end

function Keyboard:Space(button)
	if self:Stroke(button) then return end;
	ExecuteFrameScript(self.focusFrame, 'OnSpacePressed')
	self.focusFrame:Insert(' ')
	rememberEdit(self.focusFrame,'space')
end

function Keyboard:Erase(button)
	if self:Stroke(button) then return end;
	if IsControlKeyDown() then
		self.focusFrame:SetText('')
		rememberEdit(self.focusFrame,'clear')
		return
	end
	local pos = self.focusFrame:GetUTF8CursorPosition()
	if pos ~= 0 then
		local text, offset = (self.focusFrame:GetText())
		-- TODO: handle markers

		local newText =
			utf8.sub(text, 0, offset and pos - offset or pos - 1) .. -- prefix
			utf8.sub(text, pos + 1, utf8.len(text) - pos);           -- suffix
		self.focusFrame:SetText(newText)
		rememberEdit(self.focusFrame,'erase')
		self.focusFrame:SetCursorPosition(utf8.pos(newText, offset and pos - offset or pos - 1))
	end
end

function Keyboard:MoveLeft()
	local text, pos = self.focusFrame:GetText(), self.focusFrame:GetUTF8CursorPosition()
	local marker = text:sub(pos - 4, pos):find('{rt%d}')
	self.focusFrame:SetCursorPosition(utf8.pos(text, marker and pos - 5 or pos - 1))
end

function Keyboard:MoveRight()
	local text, pos = self.focusFrame:GetText(), self.focusFrame:GetUTF8CursorPosition()
	local marker = text:sub(pos, pos + 5):find('{rt%d}')
	self.focusFrame:SetCursorPosition(utf8.pos(text, marker and pos + 5 or pos + 1))
end

function Keyboard:PrevWord()
	self.WordSuggester:SetDelta(-1)
end

function Keyboard:NextWord()
	self.WordSuggester:SetDelta(1)
end

function Keyboard:AutoCorrect()
	if self.WordSuggester:ApplyChatChoice() then return end
	local word = self.WordSuggester:GetSuggestion()
	if word and env:InsertChatWord(self.focusFrame,word) then return end
	if word then
		local text = self.focusFrame:GetText()
		local _, startPos, endPos = utf8.getword(text, self.focusFrame:GetUTF8CursorPosition())
		if text and word and startPos and endPos then
			self.focusFrame:SetText(text:sub(0, startPos - 1) .. word .. text:sub(endPos + 1))
			rememberEdit(self.focusFrame,'suggestion')
			-- SetText already updates the native outfit dialog's Okay button.
			if not GetOutfitOkay(self.focusFrame) then
				CPAPI.Next(ExecuteFrameScript, self.focusFrame, 'OnTextChanged', true)
			end
		end
	end
end

function Keyboard:MoveToCursor()
	local x, y = CPAPI.GetScaledCursorPositionForFrame(self)
	self:ClearAllPoints()
	self:SetPoint('BOTTOMLEFT', UIParent, 'BOTTOMLEFT',
		x - self:GetWidth() * 0.5, y - self:GetHeight() * 0.5)
	self:OnMoveComplete(x, y)
end

function Keyboard:StopMoving()
	self:StopMovingOrSizing()
	self:OnMoveComplete(GetScaledCursorPosition())
end

function Keyboard:OnMoveComplete(x)
	-- Move the WordSuggester to the side of the keyboard based
	-- on whether the keyboard is to the left or right of UIParent
	self.WordSuggester:ClearAllPoints()
	if x < UIParent:GetWidth() * 0.5 then
		self.WordSuggester:SetPoint('LEFT', self, 'RIGHT', 40, 0)
	else
		self.WordSuggester:SetPoint('RIGHT', self, 'LEFT', -40, 0)
	end
	self:UpdateSpline()
end

---------------------------------------------------------------
-- Spline line effects
---------------------------------------------------------------
Mixin(Keyboard, db.SplineLine)
db.SplineLine.OnLoad(Keyboard)
Keyboard:SetLineOrigin('BOTTOMLEFT', UIParent)
Keyboard:SetLineDrawLayer('BACKGROUND', 0)
Keyboard:SetLineSegments(100)
Keyboard:SetLineOwner(Keyboard)

function Keyboard:UpdateSpline()
    self:ClearLinePoints()
    if not self.focusFrame then return end;

    local kX, kY = self:GetCenter()
    local tX, tY = self.focusFrame:GetCenter()
    local midY = Lerp(kY, tY, 0.5)
    self:AddLinePoint(kX, kY)
    self:AddLinePoint(Lerp(kX, tX, 1/3), midY)
    self:AddLinePoint(Lerp(kX, tX, 2/3), midY)
    self:AddLinePoint(tX, tY)
    self:DrawLine(function(bit, _, i, numSegments)
		local t = (i - 1) / (numSegments - 1)
    	local alpha = EasingUtil.InQuadratic(0 + 0.5 * math.sin(math.pi * t))
    	bit:SetAlpha(alpha)
	end)
end

---------------------------------------------------------------
-- Data handling
---------------------------------------------------------------

function Keyboard:OnTextChanged(text, pos, focus)
	local word = utf8.getword(text, pos);
	self.WordSuggester:OnWordChanged(word, focus, text)

end

---------------------------------------------------------------
-- Button convention migration
---------------------------------------------------------------
-- Version 1 rotated saved command buttons; strokes now follow the
-- button pressed, so that rotation is undone and saved values stand.
local BUTTON_CONVENTION_VERSION = 2;

local BUTTON_RESTORES = {
	keyboardEscapeButton = 'keyboardEraseButton';
	keyboardEnterButton  = 'keyboardEscapeButton';
	keyboardEraseButton  = 'keyboardEnterButton';
};

function Keyboard:MigrateButtonConvention()
	if not ConsolePortSettings then return end;
	local version = ConsolePortSettings.keyboardButtonVersion;
	if ( version == BUTTON_CONVENTION_VERSION ) then return end;
	ConsolePortSettings.keyboardButtonVersion = BUTTON_CONVENTION_VERSION;
	if ( version ~= 1 ) then return end;

	for _, source in ipairs({ConsolePortSettings, ConsolePortCharacterSettings}) do
		if source then
			local before, changed = {}, false;
			for varID in pairs(BUTTON_RESTORES) do
				before[varID] = source[varID];
				changed = changed or ( source[varID] ~= nil );
			end
			if changed then
				for varID, restoreFrom in pairs(BUTTON_RESTORES) do
					source[varID] = before[restoreFrom];
				end
				CPAPI.Log('Keyboard command buttons were restored to your saved choices.')
			end
		end
	end
end

function Keyboard:OnDataLoaded(...)
	self:MigrateButtonConvention()

	-- Keyboard layout
	local defaultLayout = env:GetDefaultLayout()
	if not ConsolePort_KeyboardLayout
	or not env:ValidateLayout(ConsolePort_KeyboardLayout, defaultLayout) then
		ConsolePort_KeyboardLayout = defaultLayout;
	end
	env.Layout = ConsolePort_KeyboardLayout;
	self:OnLayoutChanged()

	-- Replacement markers
	if not ConsolePort_KeyboardMarkers then
		ConsolePort_KeyboardMarkers = {};
	end
	env.Markers = CPAPI.Proxy(ConsolePort_KeyboardMarkers, env.DefaultMarkers);

	-- Load variables early to use them in dictionary generation
	self:OnVariableChanged()

	-- Dictionary
	if not ConsolePort_KeyboardDictionary then
		ConsolePort_KeyboardDictionary = env.DictHandler:Generate()
	end
	env.Dictionary = ConsolePort_KeyboardDictionary;
	CPAPI.Communication.Note('dictionary initialized')

	self:SetScript('OnDragStart', self.StartMoving)
	self:SetScript('OnDragStop', self.StopMoving)

	return CPAPI.BurnAfterReading;
end

function Keyboard:OnShow()
	if not IsGamePadFreelookEnabled() and not db('keyboardAlwaysShow') then
		return self:OnFocusChanged(nil)
	end
	SetCursorControl(true)  -- to snapshot the cursor position,
	self:MoveToCursor()     -- move to the cursor position,
	SetCursorControl(false) -- now we can disable it.
	self.Controls:SetHighlight(true)
end

function Keyboard:OnClick()
	self:OnFocusChanged(nil)
end

function Keyboard:OnLayoutChanged()
	self:ReleaseAll()
	self.numSets = #env.Layout;
	for i, set in ipairs(env.Layout) do
		local widget, newObj = self:Acquire(i)
		if newObj then
			widget:OnLoad()
			widget:SetFrameStrata(self:GetFrameStrata())
		end
		widget:SetPoint(self:GetPointForIndex(i, self.numSets, self:GetSize() * 0.62))
		widget:SetData(set)
		widget:Show()
	end
end

function Keyboard:OnVariableChanged()
	env:ToggleObserver(true)
	self:SetScale(db('keyboardScale'))
	self.commands = {
		[db('keyboardEnterButton')]     = self.Enter;
		[db('keyboardEraseButton')]     = self.Erase;
		[db('keyboardSpaceButton')]     = self.Space;
		[db('keyboardEscapeButton')]    = self.Escape;
		[db('keyboardMoveLeftButton')]  = self.MoveLeft;
		[db('keyboardMoveRightButton')] = self.MoveRight;
		[db('keyboardNextWordButton')]  = self.NextWord;
		[db('keyboardPrevWordButton')]  = self.PrevWord;
		[db('keyboardAutoCorrButton')]  = self.AutoCorrect;
	};
	local controls = { {''}, {''}, {''}, {''} };
	for varID, cmd in pairs({
		keyboardEraseButton  = env.Cmd.Erase;
		keyboardEscapeButton = env.Cmd.Escape;
		keyboardSpaceButton  = env.Cmd.Space;
		keyboardEnterButton  = env.Cmd.Enter;
	}) do
		local index = env.StrokeIndex[db(varID)];
		if index then
			controls[index] = { cmd };
		end
	end
	self.Controls:SetData(controls)
	self.Controls:SetState(1)
	self.WordSuggester:UpdateHints()
	self:UpdateModifierGlyphs()
	-- update dictionary settings
	env.DictMatchPattern  = db('keyboardDictPattern');
	env.DictMatchAlphabet = db('keyboardDictAlphabet');
end

db:RegisterCallbacks(Keyboard.OnVariableChanged, Keyboard,
	'Settings/keyboardScale',
	'Settings/keyboardEraseButton',
	'Settings/keyboardEnterButton',
	'Settings/keyboardSpaceButton',
	'Settings/keyboardEscapeButton',
	'Settings/keyboardDictPattern',
	'Settings/keyboardDictAlphabet'
);

function Keyboard:PLAYER_LOGOUT()
	env.DictHandler:Normalize(env.Dictionary)
end

---------------------------------------------------------------
-- Init
---------------------------------------------------------------
Keyboard.Fill:SetVertexColor(0.12, 0.12, 0.12, .75)
Keyboard.Edge:SetVertexColor(0.35, 0.35, 0.35, .75)
Keyboard.Donut:SetVertexColor(0.35, 0.35, 0.35, .75)

Keyboard:EnableGamePadStick(true)
Keyboard:SetClampRectInsets(-70, 70, 70, -70)
CPAPI.Start(Keyboard)
CPAPI.Specialize(Keyboard.Controls, env.CharsetMixin)
CPFocusPoolMixin.CreateFramePool(Keyboard, 'PieMenu', 'CPKeyboardSet', env.CharsetMixin)
-- Retain the first client-reported block per keyboard session for diagnosis.
local blockMonitor = CreateFrame('Frame')
local reported
Keyboard:HookScript('OnShow', function()
	reported = nil
	blockMonitor:RegisterEvent('ADDON_ACTION_BLOCKED')
	blockMonitor:RegisterEvent('ADDON_ACTION_FORBIDDEN')
end)
Keyboard:HookScript('OnHide', function() Keyboard.outfitEnterButton = nil; env:ClearChatTools(); Keyboard.WordSuggester:Reset(); blockMonitor:UnregisterAllEvents() end)
blockMonitor:SetScript('OnEvent', function(_, _, addon, action)
	addon, action = CPAPI.Scrub(addon, action)
	if reported or not InCombatLockdown() or type(addon) ~= 'string' or not addon:match('^ConsolePort') then return end
	reported = true
	print(('ConsolePort VR keyboard: WoW blocked %s in %s.'):format(tostring(action), addon))
end)
