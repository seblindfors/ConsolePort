local env, db, _, L = CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local COLUMN_LEFT      = 48;
local COLUMN_WIDTH     = 455;
local COLUMN_GAP       = 52;
local NOTES_WIDTH      = 540;
local TEXT_SPACING     = 3;
local SECTION_SPACING  = 22;
local WELL_SIZE        = 84;
local ICON_SIZE        = 32;
local ICON_PADDING     = 6;
local ICON_STRIDE      = 11;
local SPLASH_SIZE      = 260;
local HOLD_DURATION    = 1;
local HOLD_BUTTONS     = { PAD1 = 'OnCompleted'; PAD2 = 'OnBack' };
local STICK_THRESHOLD  = 0.5;
local MAX_KEYS_LISTED  = 12;
local CIRCLE_MASK      = [[Interface\Masks\CircleMask]];
local RING_TEXTURE     = [[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Button\Normal2x.png]];

local STATE_PENDING = 'common-icon-forwardarrow';
local STATE_SUCCESS = 'common-icon-checkmark';
local STATE_WARNING = 'common-icon-checkmark-yellow';

local function CreateSection(parent, title)
	local section = CreateFrame('Frame', nil, parent)
	section:SetWidth(COLUMN_WIDTH)

	section.Status = section:CreateTexture(nil, 'ARTWORK')
	section.Status:SetSize(18, 18)
	section.Status:SetPoint('TOPLEFT', 0, 0)
	section.Status:SetAtlas(STATE_PENDING)

	section.Title = section:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	section.Title:SetPoint('LEFT', section.Status, 'RIGHT', 8, 0)
	section.Title:SetText(title)

	section.Value = section:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
	section.Value:SetPoint('RIGHT', section, 'TOPRIGHT', 0, -9)
	section.Value:SetJustifyH('RIGHT')

	section.Line = section:CreateTexture(nil, 'BORDER')
	section.Line:SetPoint('TOPLEFT', 0, -24)
	section.Line:SetPoint('TOPRIGHT', 0, -24)
	section.Line:SetHeight(1)
	section.Line:SetColorTexture(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 0.25)
	return section;
end

---------------------------------------------------------------
local Well = {};
---------------------------------------------------------------

function Well:OnLoad(label)
	self:SetSize(WELL_SIZE, WELL_SIZE)

	self.BG = self:CreateTexture(nil, 'BACKGROUND')
	self.BG:SetAllPoints()
	self.BG:SetTexture(CIRCLE_MASK)
	self.BG:SetVertexColor(0.2, 0.2, 0.2, 0.6)

	self.Ring = self:CreateTexture(nil, 'BORDER')
	self.Ring:SetPoint('TOPLEFT', -1, 1)
	self.Ring:SetPoint('BOTTOMRIGHT', 1, -1)
	self.Ring:SetTexture(RING_TEXTURE)

	self.Dot = self:CreateTexture(nil, 'ARTWORK')
	self.Dot:SetSize(12, 12)
	self.Dot:SetTexture(CIRCLE_MASK)

	self.Label = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
	self.Label:SetPoint('TOPLEFT', self, 'TOPRIGHT', 14, -18)
	self.Label:SetText(label)

	self.Reading = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
	self.Reading:SetPoint('TOPLEFT', self.Label, 'BOTTOMLEFT', 0, -6)

	self.radius = WELL_SIZE / 2 * 0.8;
	self:Reset()
end

function Well:Reset()
	self.seen = false;
	self:SetAxis(0, 0)
	self.Dot:SetVertexColor(0.5, 0.5, 0.5)
	self.Reading:SetText(L'Not moved yet')
	self.Reading:SetTextColor(GRAY_FONT_COLOR:GetRGB())
end

function Well:SetAxis(x, y, len)
	self.Dot:SetPoint('CENTER', x * self.radius, y * self.radius)
	if not len then return end;
	if not self.seen and len > STICK_THRESHOLD then
		self.seen = true;
		self.Dot:SetVertexColor(GREEN_FONT_COLOR:GetRGB())
		self.Reading:SetTextColor(WHITE_FONT_COLOR:GetRGB())
	end
	if self.seen then
		self.Reading:SetFormattedText('%+.2f, %+.2f', x, y)
	end
end

---------------------------------------------------------------
local Test = {}; env.ControlsTest = Test;
---------------------------------------------------------------

function Test:OnLoad()
	self:SetAllPoints()
	self:EnableGamePadButton(true)
	self:EnableGamePadStick(true)
	self:EnableKeyboard(true)

	self.Title = Guide.CreateTitle(self, L'Test your gamepad')
	self.Title:SetPoint('TOPLEFT', COLUMN_LEFT, -56)

	self.Body = Guide.CreateText(self, COLUMN_WIDTH)
	self.Body:SetSpacing(TEXT_SPACING)
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)
	self.Body:SetText(L'Move both sticks and press each button. Everything the game receives lights up here.')

	-- Sticks
	self.Sticks = CreateSection(self, L'Sticks')
	self.Sticks:SetHeight(32 + WELL_SIZE)
	self.Sticks:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, -SECTION_SPACING)
	self.wells = {};
	for i, stick in ipairs({'Left', 'Right'}) do
		local well = Mixin(CreateFrame('Frame', nil, self.Sticks), Well)
		well:OnLoad(i == 1 and L'Left stick' or L'Right stick')
		well:SetPoint('TOPLEFT', (i - 1) * (COLUMN_WIDTH / 2), -32)
		self.wells[stick] = well;
	end

	-- Buttons
	self.Buttons = CreateSection(self, L'Buttons')
	self.Buttons:SetPoint('TOPLEFT', self.Sticks, 'BOTTOMLEFT', 0, -SECTION_SPACING)
	self.iconPool = CreateTexturePool(self.Buttons, 'ARTWORK')
	self.icons = {};

	-- Keyboard keys
	self.Keys = CreateSection(self, L'Keyboard keys')
	self.Keys:SetHeight(64)
	self.Keys:SetPoint('TOPLEFT', self.Buttons, 'BOTTOMLEFT', 0, -SECTION_SPACING)
	self.Keys.Text = Guide.CreateText(self.Keys, COLUMN_WIDTH)
	self.Keys.Text:SetSpacing(TEXT_SPACING)
	self.Keys.Text:SetPoint('TOPLEFT', 0, -32)

	-- Device notes
	self.Splash = self:CreateTexture(nil, 'ARTWORK')
	self.Splash:SetSize(SPLASH_SIZE, SPLASH_SIZE)
	self.Splash:SetPoint('TOP', self, 'TOPLEFT', COLUMN_LEFT + COLUMN_WIDTH + COLUMN_GAP + NOTES_WIDTH / 2, -28)

	self.Notes = CreateFrame('Frame', nil, self, 'CPGuideInfoFrame')
	self.Notes:SetWidth(NOTES_WIDTH)
	self.Notes:SetPoint('TOP', self.Splash, 'BOTTOM', 0, 0)
	self.Notes.Header = Guide.CreateHeader(self.Notes, NOTES_WIDTH)
	self.Notes.Header.layoutIndex = 1;
	self.Notes.Text = Guide.CreateText(self.Notes, NOTES_WIDTH)
	self.Notes.Text:SetSpacing(TEXT_SPACING)
	self.Notes.Text.layoutIndex = 2;

	-- Hold to continue
	self.HoldBar = self:CreateTexture(nil, 'OVERLAY')
	self.HoldBar:SetHeight(3)
	self.HoldBar:SetColorTexture(NORMAL_FONT_COLOR:GetRGB())

	self:SetScript('OnShow', self.OnShow)
	self:SetScript('OnHide', self.OnHide)
	self:SetScript('OnGamePadStick', self.OnGamePadStick)
	self:SetScript('OnGamePadButtonDown', self.OnGamePadButtonDown)
	self:SetScript('OnGamePadButtonUp', self.OnGamePadButtonUp)
	self:SetScript('OnKeyDown', self.OnKeyDown)
end

function Test:OnShow()
	local device = db.Gamepad.Active;
	self.seenButtons, self.seenKeys, self.numSeen = {}, {}, 0;
	for _, well in pairs(self.wells) do
		well:Reset()
	end
	self:SetDevice(device)
	self:UpdateSticks()
	self:UpdateButtons()
	self:UpdateKeys()
	self:SetHold(nil)

	Guide:SetBack(nil)
	Guide:SetHints('PAD1', L'Hold to continue', 'PAD2', L'Hold to go back')
	self.HoldBar:SetPoint('BOTTOMLEFT', Guide.Footer, 'TOPLEFT', 0, 0)
	ConsolePort:SetCursorObstructor(self, true)
end

function Test:OnHide()
	self:SetHold(nil)
	ConsolePort:SetCursorObstructor(self, false)
end

function Test:SetDevice(device)
	self.iconPool:ReleaseAll()
	wipe(self.icons)
	self.Splash:SetShown(device ~= nil)
	self.Notes:SetShown(device ~= nil and device.Description ~= nil)
	if not device then
		return self.Buttons:SetHeight(32)
	end

	self.Splash:SetTexture(env:GetSplashTexture(device))
	self.Notes.Header:SetText(device.Name)
	self.Notes.Text:SetText(CPAPI.FormatLongText(device.Description or ''))
	self.Notes:Layout()

	local index = 0;
	for btnID in env.table.spairs(device.Assets) do
		local path, isAtlas = device:GetIconForButton(btnID, 64)
		if path then
			local icon = self.iconPool:Acquire()
			if isAtlas then
				icon:SetAtlas(path)
			else
				icon:SetTexture(path)
			end
			icon:SetSize(ICON_SIZE, ICON_SIZE)
			icon:SetPoint('TOPLEFT',
				(index % ICON_STRIDE) * (ICON_SIZE + ICON_PADDING),
				-32 - math.floor(index / ICON_STRIDE) * (ICON_SIZE + ICON_PADDING))
			icon:SetDesaturated(true)
			icon:SetAlpha(0.3)
			icon:Show()
			self.icons[btnID] = icon;
			index = index + 1;
		end
	end
	self.numButtons = index;
	self.Buttons:SetHeight(32 + math.ceil(index / ICON_STRIDE) * (ICON_SIZE + ICON_PADDING))
end

---------------------------------------------------------------
-- Results
---------------------------------------------------------------
function Test:UpdateSticks()
	local numSeen = 0;
	for _, well in pairs(self.wells) do
		numSeen = numSeen + (well.seen and 1 or 0);
	end
	self.Sticks.Status:SetAtlas(numSeen == 2 and STATE_SUCCESS or STATE_PENDING)
	self.Sticks.Value:SetFormattedText('%d / %d', numSeen, 2)
end

function Test:UpdateButtons()
	local numButtons = self.numButtons or 0;
	self.Buttons.Status:SetAtlas(self.numSeen > 0 and STATE_SUCCESS or STATE_PENDING)
	self.Buttons.Value:SetFormattedText('%d / %d', self.numSeen, numButtons)
end

function Test:UpdateKeys()
	local keys = self.seenKeys;
	if not keys[1] then
		self.Keys.Status:SetAtlas(STATE_PENDING)
		self.Keys.Value:SetText(NONE)
		return self.Keys.Text:SetText(GRAY_FONT_COLOR:WrapTextInColorCode(
			L'Keys sent by paddles or remapping software show up here.'))
	end
	self.Keys.Status:SetAtlas(STATE_WARNING)
	self.Keys.Value:SetText(#keys)
	self.Keys.Text:SetText(('%s\n%s'):format(
		ORANGE_FONT_COLOR:WrapTextInColorCode(table.concat(keys, '  ', 1, math.min(#keys, MAX_KEYS_LISTED))),
		L'These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'))
end

function Test:AddButton(button)
	if self.seenButtons[button] then return end;
	self.seenButtons[button] = true;
	local icon = self.icons[button];
	if icon then
		icon:SetDesaturated(false)
		icon:SetAlpha(1)
		self.numSeen = self.numSeen + 1;
	end
	self:UpdateButtons()
end

function Test:AddKey(key)
	if tContains(self.seenKeys, key) then return end;
	tinsert(self.seenKeys, key)
	self:UpdateKeys()
end

---------------------------------------------------------------
-- Input
---------------------------------------------------------------
function Test:GetEmulatedButton(key)
	local cvar = db.Gamepad.Index.Modifier.Cvars[(key:gsub('^[LR]', ''))];
	local emulation = cvar and db:GetCVar(cvar)
	if emulation and emulation:match('PAD') then
		return emulation;
	end
	return db.Bindings:GetEmulatedButton(key)
end

function Test:OnGamePadStick(stick, x, y, len)
	local well = self.wells[stick];
	if not well then return end;
	local wasSeen = well.seen;
	well:SetAxis(x, y, len)
	if well.seen ~= wasSeen then
		self:UpdateSticks()
	end
end

function Test:OnGamePadButtonDown(button)
	self:AddButton(button)
	if HOLD_BUTTONS[button] then
		self:SetHold(GetTime(), button)
	end
end

function Test:OnGamePadButtonUp(button)
	if ( button == self.holdButton ) then
		self:SetHold(nil)
	end
end

function Test:OnKeyDown(key)
	local button = self:GetEmulatedButton(key)
	if not InCombatLockdown() then
		self:SetPropagateKeyboardInput(not button)
	end
	if button then
		return self:AddButton(button)
	end
	if ( key ~= 'ESCAPE' and key ~= 'ENTER' and not IsModifierKeyDown() ) then
		self:AddKey(key)
	end
end

---------------------------------------------------------------
-- Hold to continue
---------------------------------------------------------------
function Test:SetHold(startTime, button)
	self.holdStart, self.holdButton = startTime, button;
	self.HoldBar:SetShown(startTime ~= nil)
	self:SetScript('OnUpdate', startTime and self.OnUpdate or nil)
end

function Test:OnUpdate()
	local fraction = (GetTime() - self.holdStart) / HOLD_DURATION;
	if ( fraction >= 1 ) then
		local callback = HOLD_BUTTONS[self.holdButton];
		self:SetHold(nil)
		return self[callback](self)
	end
	self.HoldBar:SetWidth(math.max(Guide.Footer:GetWidth() * fraction, 1))
end
