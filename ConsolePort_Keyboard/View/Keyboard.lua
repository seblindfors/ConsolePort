local Keyboard, env, db, _, L = CPAPI.EventHandler(ConsolePortKeyboard, {
	'PLAYER_LOGOUT';
	'ADDON_ACTION_BLOCKED';
	'ADDON_ACTION_FORBIDDEN';
}), CPAPI.GetEnv(...);
Mixin(Keyboard, CPPropagationMixin, db.Radial.CalcMixin)

local function SetCursorControl(enabled)
	SetGamePadFreeLook(not enabled)
	SetGamePadCursorControl(enabled)
	SetCursor(enabled and 'Interface/Cursor/UI-Cursor-SizeLeft.crosshair' or nil)
end

---------------------------------------------------------------
-- Chat under messaging lockdown
---------------------------------------------------------------
-- The chat edit box sends through a protected call that addon code
-- cannot make. A macro button the engine clicks through a binding can,
-- so the Enter button is claimed on the proxy while a locked chat box
-- has focus and the press propagates past the keyboard.
local ChatProxy = CreateFrame('Button', '$parentChatProxy', Keyboard, 'InsecureActionButtonTemplate')
ChatProxy:RegisterForClicks('AnyDown', 'AnyUp')
ChatProxy:SetAttribute(CPAPI.ActionTypePress, 'macro')
ChatProxy:SetAttribute(CPAPI.ActionUseOnKeyDown, true)

Keyboard.IsChatLocked = nop;
if ( C_ChatInfo.InChatMessagingLockdown and ChatFrameUtil and ChatFrameUtil.GetActiveWindow ) then
	function Keyboard:IsChatLocked(focus)
		return C_ChatInfo.InChatMessagingLockdown()
			and focus == ChatFrameUtil.GetActiveWindow();
	end
end

local function GetChatMacro(focus, text)
	if ( text == '' ) then return end;
	if ( text:sub(1, 1) == '/' ) then return text end;
	local chatType = focus:GetAttribute('chatType');
	if ( chatType == 'WHISPER' or chatType == 'BN_WHISPER' ) then
		return ('%s %s %s'):format(SLASH_SMART_WHISPER1, focus:GetTellTarget(), text);
	elseif ( chatType == 'CHANNEL' ) then
		return ('/%d %s'):format(focus:GetChannelTarget(), text);
	end
	local slash = _G['SLASH_'..tostring(chatType)..'1'];
	return slash and ('%s %s'):format(slash, text);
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
	local propagate = false;
	if self[stick] then
		propagate = self[stick](self, x, y, len)
	end
	self:SetPropagation(propagate)
end

function Keyboard:OnGamePadButtonDown(button)
	local callback = self.commands[button];
	if callback then
		return self:SetPropagation(callback(self, button) == true)
	end
	self:SetPropagation(true)
end

function Keyboard:OnFocusChanged(frame)
	self:SetShown(frame)
	self.focusFrame = frame;
	self:UpdateSpline()
	self:UpdateChatClaim(frame)
end

function Keyboard:UpdateChatClaim(frame)
	if ( frame and self:IsChatLocked(frame) ) then
		local key = db('keyboardEnterButton');
		if db.Layers:Claim(self, 'MODAL', key, 'click', ChatProxy, 'LeftButton') then
			self.chatClaim = key;
		end
	elseif self.chatClaim then
		ChatProxy:SetAttribute('macrotext', nil)
		if db.Layers:Release(self, self.chatClaim) then
			self.chatClaim = nil;
		end
	end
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
		self.focusFrame:Insert(key:GetText())
	end
end

function Keyboard:Escape(button)
	if self:Stroke(button) then return end;
	ExecuteFrameScript(self.focusFrame, 'OnEscapePressed')
	self:OnFocusChanged(nil)
end

function Keyboard:Enter(button)
	if self:Stroke(button) then return end;
	local focus, text = self.focusFrame, self.focusFrame:GetText();
	local macro = self.chatClaim and self:IsChatLocked(focus) and GetChatMacro(focus, text);
	if macro then
		ChatProxy:SetAttribute('macrotext', macro)
		focus:SetText('')
	end
	self.blocked = nil;
	ExecuteFrameScript(focus, 'OnEnterPressed')
	if self.blocked then
		focus:SetText(text)
		return CPAPI.Log(L'The game blocked that input here. Your text was kept.')
	end
	if self.cachedFocusText then
		env.DictHandler:Update(env.Dictionary, self.cachedFocusText)
		self.cachedFocusText = nil;
	end
	return not not macro;
end

function Keyboard:Space(button)
	if self:Stroke(button) then return end;
	ExecuteFrameScript(self.focusFrame, 'OnSpacePressed')
	self.focusFrame:Insert(' ')
end

function Keyboard:Erase(button)
	if self:Stroke(button) then return end;
	if IsControlKeyDown() then
		return self.focusFrame:SetText('')
	end
	local pos = self.focusFrame:GetUTF8CursorPosition()
	if pos ~= 0 then
		local text, offset = (self.focusFrame:GetText())
		-- TODO: handle markers

		local newText =
			utf8.sub(text, 0, offset and pos - offset or pos - 1) .. -- prefix
			utf8.sub(text, pos + 1, utf8.len(text) - pos);           -- suffix
		self.focusFrame:SetText(newText)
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
	local word = self.WordSuggester:GetSuggestion()
	if word then
		local text = self.focusFrame:GetText()
		local _, startPos, endPos = utf8.getword(text, self.focusFrame:GetUTF8CursorPosition())
		if text and word and startPos and endPos then
			self.focusFrame:SetText(text:sub(0, startPos - 1) .. word .. text:sub(endPos + 1))
			CPAPI.Next(ExecuteFrameScript, self.focusFrame, 'OnTextChanged', true)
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
	self.WordSuggester:OnWordChanged(word, focus)
	self.cachedFocusText = text; -- cache for dictionary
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

function Keyboard:ADDON_ACTION_BLOCKED()
	self.blocked = true;
end

Keyboard.ADDON_ACTION_FORBIDDEN = Keyboard.ADDON_ACTION_BLOCKED;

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