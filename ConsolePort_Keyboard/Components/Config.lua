local env, db, _, L = CPAPI.GetEnv(...);
---------------------------------------------------------------

local function SaveRadialLayout(data)
	if not env:ValidateLayout(data) then
		return CPAPI.Log('Invalid layout data, ignoring changes.');
	end
	env.Layout, ConsolePort_KeyboardLayout = data, data;
	ConsolePortKeyboard:OnLayoutChanged()
	CPAPI.Log('Keyboard layout has been updated.');
end

local function SaveGridLayout(data)
	env.GridLayout, ConsolePort_KeyboardGridLayout = data, data;
	ConsolePortKeyboard:OnLayoutChanged()
	CPAPI.Log('Keyboard grid layout has been updated.');
end

local function ResetGridLayout()
	CPAPI.Popup('ConsolePort_Keyboard_Grid_Reset', {
		text    = L'Are you sure you want to reset the keyboard grid layout?';
		button1 = YES;
		button2 = NO;
		OnAccept = function()
			SaveGridLayout(env:GetDefaultGridLayout())
		end;
	})
end

local function ResetLayout()
	CPAPI.Popup('ConsolePort_Keyboard_Layout_Reset', {
		text    = L'Are you sure you want to reset the keyboard layout?';
		button1 = YES;
		button2 = NO;
		OnAccept = function()
			SaveRadialLayout(env:GetDefaultLayout())
		end;
	})
end

local function WipeDictionary()
	local count = CountTable(env.Dictionary);
	CPAPI.Popup('ConsolePort_Keyboard_Dictionary_Wipe', {
		text    = L('Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.', count);
		button1 = YES;
		button2 = NO;
		OnAccept = function()
			wipe(env.Dictionary);
			CPAPI.Log('Keyboard dictionary has been wiped.');
		end;
	})
end

local function RegenerateDictionary()
	CPAPI.Popup('ConsolePort_Keyboard_Dictionary_Regen', {
		text    = L'Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.';
		button1 = YES;
		button2 = NO;
		OnAccept = function()
			local newDict = env.DictHandler:Generate()
			env.Dictionary, ConsolePort_KeyboardDictionary = newDict, newDict;
			CPAPI.Log('Keyboard dictionary has been reset to default.');
		end;
	})
end

---------------------------------------------------------------
-- Layout editor
---------------------------------------------------------------
local Data = db.Data;
local EDITOR_WIDTH, EDITOR_HEIGHT, COLUMN_WIDTH, PADDING, BOTTOM = 1100, 760, 300, 4, 26;
local ROW_WIDTH = COLUMN_WIDTH - 6;
local COLUMN_TOP, COLUMN_ART, BUTTON_SIZE, PANE_PAD = 52, 14, 32, 12;
local PANE_LEFT = PADDING + 6 + COLUMN_WIDTH + COLUMN_ART;
local ROW_HEIGHT, HEADER_HEIGHT, MAX_WIDTH, MAX_HEIGHT = 32, 38, 40, 6;
local TEXT_HEIGHT, PANE_INPUT_WIDTH = 192, 400;
local RADIAL_SIZE, RADIAL_RADIUS, RADIAL_RING, RADIAL_HOLE = 300, 99, 6, 100;
local NUM_STATES = 8;
local STYLES = { 'Radial', 'Grid' };
local STATE_MODIFIERS = { {'SHIFT', 0x1}, {'CTRL', 0x2}, {'ALT', 0x4} };
local LayoutEditor, Editor, Row, Action = {}, nil, {}, {};

local Registry = LibStub('RelaTable')('ConsolePort_KeyboardLayoutEditor', {});

local COMMAND_ORDER = { 'none', 'space', 'enter', 'erase', 'escape', 'tab', 'layer' };
local COMMAND_TEXT  = {
	none   = false;
	space  = env.Cmd.Space;
	enter  = env.Cmd.Enter;
	erase  = env.Cmd.Erase;
	escape = env.Cmd.Escape;
	tab    = env.Cmd.Tab;
	layer  = env.Cmd.Layer;
	gap    = '';
};

local function SortCommands(_, a, b)
	local ia, ib = tIndexOf(COMMAND_ORDER, a), tIndexOf(COMMAND_ORDER, b);
	if ( ia and ib ) then return ia < ib end;
	if ia then return true end;
	if ib then return false end;
	return a < b;
end

local TEXT_INSTRUCTIONS = L'Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.';

local Fields = {
	keyWidth = { Data.Range(2, 1, 1, MAX_WIDTH);
		name = L'Width';
		desc = L'Width of the key in column units.';
	};
	keyHeight = { Data.Range(1, 1, 1, MAX_HEIGHT);
		name = L'Height';
		desc = L'Height of the key in rows.';
	};
	keyCommand = { Data.Select('none', 'none');
		name = L'Action';
		desc = L'Command the key runs instead of typing text.';
		optionSort = SortCommands;
	};
	layerName = { Data.String('');
		name = NAME;
		desc = L'Name of the layer, shown on keys that switch to it.';
	};
	marker = { Data.String('');
		name = L'Label';
		desc = L'Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.';
		link = 'https://warcraft.wiki.gg/wiki/UI_escape_sequences';
	};
};

local function NewKey()
	return { text = '', w = 2, h = 1 };
end

local function GetStateLabel(state)
	local bits, parts = state - 1, {};
	for _, modifier in ipairs(STATE_MODIFIERS) do
		if ( bit.band(bits, modifier[2]) > 0 ) then
			local button = db.Gamepad.Index.Modifier.Key[modifier[1]];
			local slug = button and db.Hotkeys:GetButtonSlugForChord(button);
			parts[#parts + 1] = slug or GRAY_FONT_COLOR:WrapTextInColorCode(_G[modifier[1]..'_KEY_TEXT'] or modifier[1]);
		end
	end
	return #parts > 0 and table.concat(parts, ' ') or NONE;
end

---------------------------------------------------------------
-- Rows and buttons
---------------------------------------------------------------

function Row:PostMount()
	self:SetWidth(ROW_WIDTH)
	self.Text:SetPoint('LEFT', 8, 0)
	if self.Input then
		self.Input:SetWidth(min(self.Input:GetWidth(), COLUMN_WIDTH * 0.5))
	end
	self:HookScript('OnEnter', self.LockHighlight)
	self:HookScript('OnLeave', self.UnlockHighlight)
end

function Row:OnChecked(checked)
end

function Row:Check()
	self:SetChecked(true)
	self:OnChecked(true)
end

function Row:Uncheck()
	self:SetChecked(false)
	self:OnChecked(false)
end

function Row:Refresh()
	if self:IsShown() then
		self:Hide()
		self:Show()
	end
	if self.Popout then
		local enabled = self:IsEnabled()
		self.Popout.SelectionPopoutButton:SetEnabled(enabled)
		if not enabled then
			self.Popout.IncrementButton:SetEnabled(false)
			self.Popout.DecrementButton:SetEnabled(false)
		end
	end
end

function Action:OnLoad()
	self:SetWidth(ROW_WIDTH)
	self.Text:ClearAllPoints()
	self.Text:SetPoint('LEFT', 16, 0)
	self:SetNormalFontObject(GameFontHighlightMed2)
	self:SetHighlightFontObject(GameFontNormalMed2)
	self:SetDisabledFontObject(CPGameFontDisableMed2)
	self:HookScript('OnEnter', self.LockHighlight)
	self:HookScript('OnLeave', function(button)
		if not button.selected then button:UnlockHighlight() end;
	end)
end

function Action:SetIcon(file)
	self.Icon = self.Icon or self:CreateTexture(nil, 'ARTWORK')
	self.Icon:SetTexture(file)
	self.Icon:SetSize(18, 18)
	self.Icon:SetPoint('LEFT', 16, 0)
	self.Text:SetPoint('LEFT', 44, 0)
end

function Action:SetSelected(selected)
	self.selected = selected;
	self:SetNormalFontObject(selected and GameFontNormalMed2 or GameFontHighlightMed2)
	if selected then self:LockHighlight() else self:UnlockHighlight() end;
end

local function IconButton(parent, config)
	local button = CreateFrame('Button', nil, parent, 'CPSquareButtonTemplate')
	button:SetSize(config.size or BUTTON_SIZE, config.size or BUTTON_SIZE)
	Mixin(button, config)
	SquareIconButtonMixin.OnLoad(button)
	return button;
end

local Icons = {
	Add    = [[Interface\PaperDollInfoFrame\Character-Plus]];
	Delete = [[Interface\RAIDFRAME\ReadyCheck-NotReady]];
	Left   = [[Interface\Buttons\UI-SpellbookIcon-PrevPage-Up]];
	Right  = [[Interface\Buttons\UI-SpellbookIcon-NextPage-Up]];
	Main   = [[Interface\AddOns\ConsolePort\Assets\Textures\Logo\CP_Thumb]];
	Move   = [[Interface\CURSOR\UI-Cursor-Move]];
	Save   = [[Interface\Buttons\UI-CheckBox-Check]];
	Undo   = [[Interface\Buttons\UI-RefreshButton]];
	Up     = [[Interface\Buttons\Arrow-Up-Up]];
	Down   = [[Interface\Buttons\Arrow-Down-Up]];
};

local function Confirm(id, text, onAccept)
	CPAPI.Popup('ConsolePort_Keyboard_Editor_'..id, {
		text     = text;
		button1  = YES;
		button2  = NO;
		OnAccept = onAccept;
	})
end

local function EscapeMarkerInput(row)
	local input = row.Input;
	local function ShowEscaped(value)
		input:SetText((( value or '' ):gsub('|', '||')))
	end
	local OnValueChanged = row.OnValueChanged;
	row.OnValueChanged = function(self, value, ...)
		OnValueChanged(self, value, ...)
		ShowEscaped(value)
	end;
	input:SetScript('OnEscapePressed', function()
		ShowEscaped(row:Get())
		input:ClearFocus()
	end)
	input:SetScript('OnEnterPressed', function()
		local text = input:GetText():gsub('||', '|');
		row:Set(text:len() > 0 and text or nil)
		input:ClearFocus()
	end)
end

---------------------------------------------------------------
-- Key text area
---------------------------------------------------------------
local TextArea = {};

function TextArea:OnLoad(editor)
	local header = CreateFrame('Frame', nil, self, 'CPPopupHeaderTemplate')
	header:SetPoint('TOPLEFT')
	header:SetPoint('TOPRIGHT')
	header:SetHeight(HEADER_HEIGHT)
	header.Text:SetText(L'Text')

	local scroll = CreateFrame('ScrollFrame', nil, self, 'BackdropTemplate')
	scroll:SetPoint('TOPLEFT', header, 'BOTTOMLEFT', 0, -2)
	scroll:SetPoint('BOTTOMRIGHT')
	scroll:SetBackdrop(CPAPI.Backdrops.Opaque)
	scroll:SetBackdropColor(0.15, 0.15, 0.15, 1)
	scroll:EnableMouse(true)
	scroll:EnableMouseWheel(true)
	scroll:SetScript('OnMouseWheel', function(frame, delta)
		frame:SetVerticalScroll(Clamp(frame:GetVerticalScroll() - delta * 20, 0, frame:GetVerticalScrollRange()))
	end)
	scroll:SetScript('OnMouseDown', function() self.Input:SetFocus() end)
	scroll:SetScript('OnSizeChanged', function(frame, width) self.Input:SetWidth(width) end)

	local input = CreateFrame('EditBox', nil, scroll)
	input:SetMultiLine(true)
	input:SetAutoFocus(false)
	input:SetFontObject(ChatFontNormal)
	input:SetTextInsets(8, 8, 8, 8)
	input:SetWidth(scroll:GetWidth())
	input:SetScript('OnCursorChanged', ScrollingEdit_OnCursorChanged)
	input:SetScript('OnUpdate', ScrollingEdit_OnUpdate)
	input:SetScript('OnTextChanged', function(frame, userInput)
		ScrollingEdit_OnTextChanged(frame, scroll)
		self.Instructions:SetShown(frame:GetText() == '')
	end)
	input:SetScript('OnEscapePressed', function(frame)
		frame:SetText(Registry.keyText or '')
		frame:ClearFocus()
	end)
	input:SetScript('OnEnterPressed', function(frame) frame:ClearFocus() end)
	input:SetScript('OnEditFocusLost', function(frame) self:Commit() end)
	scroll:SetScrollChild(input)

	self.Instructions = scroll:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
	self.Instructions:SetPoint('TOPLEFT', 8, -8)
	self.Instructions:SetPoint('TOPRIGHT', -8, -8)
	self.Instructions:SetJustifyH('LEFT')
	self.Instructions:SetText(TEXT_INSTRUCTIONS)

	self.Scroll, self.Input, self.editor = scroll, input, editor;
end

function TextArea:Commit()
	local text = self.Input:GetText():gsub('%s*\n%s*', ' ');
	if ( Registry.keyText == nil or Registry.keyText == text ) then return end;
	Registry('keyText', text)
end

function TextArea:Refresh()
	local text = Registry.keyText;
	self.Input:SetText(text or '')
	self.Input:ClearFocus()
	self.Input:SetEnabled(text ~= nil)
	self.Scroll:SetAlpha(text ~= nil and 1 or 0.5)
end

---------------------------------------------------------------
-- Radial preview
---------------------------------------------------------------
local function Ring(frame, inset, maskInset, subLevel, r, g, b)
	local texture = frame:CreateTexture(nil, 'BACKGROUND', 'CPKeyboardFill', subLevel)
	texture:SetPoint('TOPLEFT', inset, -inset)
	texture:SetPoint('BOTTOMRIGHT', -inset, inset)
	texture:SetVertexColor(r, g, b, 0.75)
	texture:SetAlpha(0.5)
	local mask = frame:CreateMaskTexture(nil, 'BACKGROUND', 'CPKeyboardRingMask', subLevel)
	mask:SetPoint('TOPLEFT', maskInset, -maskInset)
	mask:SetPoint('BOTTOMRIGHT', -maskInset, maskInset)
	texture:AddMaskTexture(mask)
	return texture;
end

local function CreateRadialPreview(parent)
	local radial = CreateFrame('Frame', nil, parent)
	radial:SetSize(RADIAL_SIZE, RADIAL_SIZE)
	Ring(radial, RADIAL_RING, RADIAL_HOLE, 1, 0.12, 0.12, 0.12)
	Ring(radial, RADIAL_RING, RADIAL_RING + 1, 2, 0.35, 0.35, 0.35)
	Ring(radial, RADIAL_HOLE, RADIAL_HOLE + 1, 2, 0.35, 0.35, 0.35)
	Mixin(radial, CPFocusPoolMixin)
	radial:OnLoad()
	radial:CreateFramePool('PieMenu', 'CPKeyboardSet', env.CharsetMixin)
	return radial;
end

---------------------------------------------------------------
-- Editor frame
---------------------------------------------------------------

function LayoutEditor:OnLoad(configEnv)
	CPButtonCatcherMixin.OnLoad(self)
	self:SetScript('OnGamePadButtonDown', self.OnGamePadButtonDown)
	self:SetSize(EDITOR_WIDTH, EDITOR_HEIGHT)
	self:SetPoint('CENTER')
	self:SetFrameStrata('HIGH')
	self:SetMovable(true)
	self:SetClampedToScreen(true)
	self:EnableMouse(true)
	self:RegisterForDrag('LeftButton')
	self:SetScript('OnDragStart', self.StartMoving)
	self:SetScript('OnDragStop', self.StopMovingOrSizing)
	tinsert(UISpecialFrames, self:GetName())

	self.Name:SetText(L'Keyboard Layout')
	self.Portrait.Icon:SetTexture([[Interface\MacroFrame\MacroFrame-Icon]])

	self.Main = IconButton(self, {
		size = 48, icon = Icons.Main, iconSize = 24;
		tooltipTitle = L'Open Main Config';
		tooltipText  = L'Open the main configuration window.';
		onClickHandler = function()
			self:Hide()
			ConsolePort()
		end;
	})
	self.Main:SetPoint('TOPRIGHT', self.CloseButton, 'TOPLEFT', 0, 6)
	self.Mover = IconButton(self, {
		size = 48, icon = Icons.Move, iconSize = 24;
		tooltipTitle = L'Move';
		tooltipText  = L'Start moving the configuration window.';
		onClickHandler = function()
			configEnv:GetMover():MoveFrame(self, nil, 10)
		end;
	})
	self.Mover:SetPoint('RIGHT', self.Main, 'LEFT', 6, 0)
	self.Save = IconButton(self, {
		size = 48, icon = Icons.Save, iconSize = 28;
		tooltipTitle = SAVE;
		tooltipText  = L'Save the layouts and close the editor.';
		onClickHandler = function() self:SaveLayouts() end;
	})
	self.Save:SetPoint('RIGHT', self.Mover, 'LEFT', 6, 0)
	self.Reset = IconButton(self, {
		size = 48, icon = Icons.Undo, iconSize = 20;
		tooltipTitle = L'Restore Default';
		tooltipText  = L'Reset the keyboard to the default layout. Nothing is written until you save.';
		onClickHandler = function()
			Confirm('Restore', L'Reset the keyboard to the default layout?', function()
				self:SetLayout(self:GetDefaultLayout(self.style))
			end)
		end;
	})
	self.Reset:SetPoint('RIGHT', self.Save, 'LEFT', 6, 0)

	local select = CreateFrame('Frame', nil, self, 'CPSelectionPopoutWithButtonsAndLabelTemplate')
	select:SetPoint('RIGHT', self.Reset, 'LEFT', -12, 0)
	select.Label:SetText(L'Style')
	select.OnEntryClick = function(popout, entryData)
		popout:HidePopout()
		db('Settings/keyboardStyle', entryData.value)
	end;
	self.StyleSelect = select;

	self.Grid = CreateFrame('Frame', nil, self)
	self.Grid.showGaps = true;
	self.Grid.noHover  = true;
	CPAPI.Specialize(self.Grid, env.GridMixin)
	self.Grid.OnKeyClick = function(_, key) self:SelectKey(key.data) end;
	self.Radial = CreateRadialPreview(self)

	local scroll = CreateFrame('ScrollFrame', nil, self, 'CPScrollFrameTemplate')
	scroll:SetPoint('TOPLEFT', PADDING + 6, -COLUMN_TOP)
	scroll:SetPoint('BOTTOMLEFT', PADDING + 6, BOTTOM + 8)

	local pane = CreateFrame('Frame', nil, self, 'CPInnerFrameTemplate')
	pane:SetFrameLevel(self:GetFrameLevel() + 1)
	self.Grid:SetFrameLevel(self:GetFrameLevel() + 2)
	self.Radial:SetFrameLevel(self:GetFrameLevel() + 2)
	pane:SetPoint('TOPLEFT', PANE_LEFT, -( COLUMN_TOP - 4 ))
	pane:SetPoint('BOTTOMRIGHT', -PADDING, BOTTOM)
	self.Pane = pane;
	scroll:SetWidth(COLUMN_WIDTH)
	scroll.ScrollBar:SetPoint('TOPLEFT', scroll, 'TOPRIGHT', -4, -8)
	scroll.ScrollBar:SetPoint('BOTTOMLEFT', scroll, 'BOTTOMRIGHT', -4, 8)
	local column = CreateFrame('Frame', nil, scroll)
	column:SetWidth(COLUMN_WIDTH)
	column:SetHeight(1)
	scroll:SetScrollChild(column)
	self.Scroll, self.Column = scroll, column;
	self.sections = { Radial = {}, Grid = {} };

	local function Add(style, frame, stride)
		frame.stride = stride;
		tinsert(self.sections[style], frame)
		return frame;
	end
	local function Header(style, text, buttons)
		local header = CreateFrame('Frame', nil, column, 'CPPopupHeaderTemplate')
		header:SetSize(ROW_WIDTH, HEADER_HEIGHT)
		header.Text:SetText(text)
		local anchor;
		for _, config in ipairs(buttons or {}) do
			local button = IconButton(header, config)
			if anchor then
				button:SetPoint('RIGHT', anchor, 'LEFT', 2, 0)
			else
				button:SetPoint('RIGHT', -2, 0)
			end
			header[config.key] = button;
			anchor = button;
		end
		return Add(style, header, HEADER_HEIGHT + 2);
	end
	local function CreateSetting(parent, varID)
		local field = Fields[varID];
		local row = CreateFrame('CheckButton', nil, parent, 'CPPopupButtonBaseTemplate')
		Mixin(row, configEnv.Setting, Row)
		row:Mount({
			name       = field.name;
			varID      = varID;
			field      = field;
			newObj     = true;
			owner      = self;
			registry   = Registry;
			callbackID = varID;
		})
		row:PostMount()
		return row;
	end
	local function Setting(style, varID)
		return Add(style, CreateSetting(column, varID), ROW_HEIGHT);
	end
	local function Button(style, text, icon, onClick)
		local button = CreateFrame('Button', nil, column, 'CPPopupButtonBaseTemplate')
		Mixin(button, Action)
		button:OnLoad()
		if icon then button:SetIcon(icon) end;
		button:SetText(text)
		button:SetScript('OnClick', onClick)
		return Add(style, button, ROW_HEIGHT);
	end

	self.KeyHeader = Header('Grid', L'Key', {
		{ key = 'Right', icon = Icons.Right, iconSize = 16, tooltipTitle = L'Move Right', onClickHandler = function() self:MoveKey(1) end };
		{ key = 'Left',  icon = Icons.Left,  iconSize = 16, tooltipTitle = L'Move Left',  onClickHandler = function() self:MoveKey(-1) end };
	})
	self.Width   = Setting('Grid', 'keyWidth')
	self.Height  = Setting('Grid', 'keyHeight')
	self.Command = Setting('Grid', 'keyCommand')

	Header('Grid', L'Layout')
	self.AddKey    = Button('Grid', L'Add Key',    Icons.Add,    function() self:InsertKey() end)
	self.DeleteKey = Button('Grid', L'Delete Key', Icons.Delete, function()
		Confirm('Key', L'Delete the selected key?', function() self:RemoveKey() end)
	end)
	self.AddRow    = Button('Grid', L'Add Row',    Icons.Add,    function() self:InsertRow() end)
	self.DeleteRow = Button('Grid', L'Delete Row', Icons.Delete, function()
		Confirm('Row', L'Delete the row holding the selected key?', function() self:RemoveRow() end)
	end)

	self.LayerHeader = Header('Grid', L'Layers', {
		{ key = 'Add', icon = Icons.Add, iconSize = 16, tooltipTitle = L'Add Layer', onClickHandler = function() self:AddLayer() end };
	})
	self.LayerName = Setting('Grid', 'layerName')
	self.tabs = {};

	Header('Radial', L'Modifier States')
	self.states = {};
	for state = 1, NUM_STATES do
		self.states[state] = Button('Radial', '', nil, function() self:SelectLayer(state) end)
	end

	local text = CreateFrame('Frame', nil, self)
	text:SetPoint('BOTTOMLEFT', pane, 'BOTTOMLEFT', PANE_PAD, PANE_PAD)
	text:SetPoint('BOTTOMRIGHT', pane, 'BOTTOMRIGHT', -PANE_PAD, PANE_PAD)
	text:SetHeight(TEXT_HEIGHT)
	text:SetFrameLevel(self:GetFrameLevel() + 2)
	Mixin(text, TextArea)
	text:OnLoad(self)
	self.Text = text;

	self.Marker = CreateSetting(text, 'marker')
	self.Marker:SetPoint('BOTTOMLEFT')
	self.Marker:SetPoint('BOTTOMRIGHT')
	self.Marker.Input:SetWidth(PANE_INPUT_WIDTH)
	self.Marker.disableTooltipHints = true;
	EscapeMarkerInput(self.Marker)
	text.Scroll:SetPoint('BOTTOMRIGHT', self.Marker, 'TOPRIGHT', 0, 2)

	Registry:RegisterCallback('keyText',    self.OnTextChanged,    self)
	Registry:RegisterCallback('keyWidth',   self.OnWidthChanged,   self)
	Registry:RegisterCallback('keyHeight',  self.OnHeightChanged,  self)
	Registry:RegisterCallback('keyCommand', self.OnCommandChanged, self)
	Registry:RegisterCallback('layerName',  self.OnNameChanged,    self)
	Registry:RegisterCallback('marker',     self.OnMarkerChanged,     self)
	db:RegisterCallback('Settings/keyboardStyle', self.OnStyleChanged, self)
end

function LayoutEditor:OnShow()
	CPPopupFrameMixin.OnShow(self)
	ConsolePortConfig:Hide()
end

function LayoutEditor:OnHide()
	CPPopupFrameMixin.OnHide(self)
	CPButtonCatcherMixin.OnHide(self)
	self.selected = nil;
end

function LayoutEditor:SetValue(row, varID, value)
	if ( Registry[varID] == value ) then return end;
	Registry[varID] = value;
	row:Refresh()
end

function LayoutEditor:GetView()
	return self.style == 'Grid' and self.Grid or self.Radial;
end

function LayoutEditor:Layout()
	local view, pane = self:GetView(), self.Pane;
	local areaWidth  = pane:GetWidth() - PANE_PAD * 2;
	local areaHeight = pane:GetHeight() - PANE_PAD * 3 - TEXT_HEIGHT;
	local maxScale = self.style == 'Grid' and 1 or 1.5;
	local scale = min(maxScale, areaWidth / max(1, view:GetWidth()), areaHeight / max(1, view:GetHeight()));
	view:SetScale(scale)
	view:ClearAllPoints()
	view:SetPoint('CENTER', pane, 'TOPLEFT', ( PANE_PAD + areaWidth * 0.5 ) / scale, -( PANE_PAD + areaHeight * 0.5 ) / scale)
end

function LayoutEditor:LayoutColumn()
	local y = 0;
	for _, frames in pairs(self.sections) do
		for _, frame in ipairs(frames) do
			frame:Hide()
		end
	end
	for _, frame in ipairs(self.sections[self.style]) do
		frame:Show()
		frame:ClearAllPoints()
		frame:SetPoint('TOPLEFT', 0, y)
		y = y - frame.stride;
	end
	self.layerY = y;
	self.Column:SetHeight(-y)
end

---------------------------------------------------------------
-- Styles
---------------------------------------------------------------

function LayoutEditor:LoadLayout(style)
	if ( style == 'Grid' ) then
		return env:CompileGridLayout(env.GridLayout);
	end
	return CopyTable(env.Layout);
end

function LayoutEditor:GetDefaultLayout(style)
	if ( style == 'Grid' ) then
		return env:CompileGridLayout(env:GetDefaultGridLayout());
	end
	return env:GetDefaultLayout();
end

function LayoutEditor:SetStyle(style)
	self.Text.Input:ClearFocus()
	self.style = style;
	self.Grid:SetShown(style == 'Grid')
	self.Radial:SetShown(style == 'Radial')
	for _, tab in ipairs(self.tabs) do
		tab:Hide()
	end
	local options = {};
	for i, name in ipairs(STYLES) do
		options[i] = { name = L(name), value = name };
	end
	self.StyleSelect:SetupSelections(options, tIndexOf(STYLES, style) or 1)
	self:LayoutColumn()
	if not self.layouts[style] then
		self.layouts[style] = self:LoadLayout(style);
	end
	self:SetLayout(self.layouts[style])
end

function LayoutEditor:OnStyleChanged(style)
	if ( self:IsShown() and style ~= self.style ) then
		self:SetStyle(style)
	end
end

function LayoutEditor:SetLayout(layout)
	self.layouts[self.style], self.layout, self.selected = layout, layout, nil;
	self:SelectLayer(1)
end

---------------------------------------------------------------
-- Layers and states
---------------------------------------------------------------

function LayoutEditor:SelectLayer(index)
	self.selected = nil;
	if ( self.style == 'Grid' ) then
		self.current = Clamp(index, 1, #self.layout);
		self:SetValue(self.LayerName, 'layerName', self.layout[self.current].name)
		self:UpdateTabs()
	else
		self.current = Clamp(index, 1, NUM_STATES);
		self:UpdateStates()
	end
	self:Render()
end

function LayoutEditor:UpdateStates()
	for state, row in ipairs(self.states) do
		row:SetText(GetStateLabel(state))
		row:SetSelected(state == self.current)
	end
end

function LayoutEditor:AddLayer()
	tinsert(self.layout, { name = L'New', rows = { { NewKey() } } })
	self:SelectLayer(#self.layout)
end

function LayoutEditor:RemoveLayer(index)
	if ( #self.layout < 2 ) then return end;
	tremove(self.layout, index or self.current)
	self:SelectLayer(1)
end

function LayoutEditor:MoveLayer(index, delta)
	local target = index + delta;
	if ( target < 1 or target > #self.layout ) then return end;
	self.layout[index], self.layout[target] = self.layout[target], self.layout[index];
	local from, to = ('{layer%d}'):format(index), ('{layer%d}'):format(target);
	for _, layer in ipairs(self.layout) do
		for _, row in ipairs(layer.rows) do
			for _, key in ipairs(row) do
				if ( key.text == from ) then
					key.text = to;
				elseif ( key.text == to ) then
					key.text = from;
				end
			end
		end
	end
	self:SelectLayer(self.current == index and target or self.current == target and index or self.current)
end

function LayoutEditor:OnNameChanged(name)
	local layer = self.layout[self.current];
	if layer then
		layer.name = name;
		self:UpdateTabs()
		self:Render()
	end
end

function LayoutEditor:UpdateTabs()
	local y = self.layerY;
	for i, layer in ipairs(self.layout) do
		local tab = self.tabs[i];
		if not tab then
			tab = CreateFrame('Button', nil, self.Column, 'CPPopupButtonBaseTemplate')
			Mixin(tab, Action)
			tab:OnLoad()
			tab:SetScript('OnClick', function() self:SelectLayer(i) end)
			tab.Delete = IconButton(tab, {
				icon = Icons.Delete, iconSize = 16;
				tooltipTitle = L'Delete Layer';
				onClickHandler = function()
					Confirm('Layer', L('Delete layer %s?', self.layout[i].name), function() self:RemoveLayer(i) end)
				end;
			})
			tab.Delete:SetPoint('RIGHT', -2, 0)
			tab.Down = IconButton(tab, {
				icon = Icons.Down, iconSize = 16;
				tooltipTitle = L'Move Down';
				onClickHandler = function() self:MoveLayer(i, 1) end;
			})
			tab.Down:SetPoint('RIGHT', tab.Delete, 'LEFT', 2, 0)
			tab.Up = IconButton(tab, {
				icon = Icons.Up, iconSize = 16;
				tooltipTitle = L'Move Up';
				onClickHandler = function() self:MoveLayer(i, -1) end;
			})
			tab.Up:SetPoint('RIGHT', tab.Down, 'LEFT', 2, 0)
			self.tabs[i] = tab;
		end
		tab:SetText(layer.name)
		tab:SetSelected(i == self.current)
		tab.Delete:SetEnabled(#self.layout > 1)
		tab.Up:SetEnabled(i > 1)
		tab.Down:SetEnabled(i < #self.layout)
		tab:ClearAllPoints()
		tab:SetPoint('TOPLEFT', 0, y)
		tab:Show()
		y = y - ROW_HEIGHT;
	end
	for i = #self.layout + 1, #self.tabs do
		self.tabs[i]:Hide()
	end
	self.Column:SetHeight(-y)
end

---------------------------------------------------------------
-- Keys
---------------------------------------------------------------

function LayoutEditor:FindKey(data)
	for r, row in ipairs(self.layout[self.current].rows) do
		for k, key in ipairs(row) do
			if ( key == data ) then
				return row, r, k;
			end
		end
	end
end

function LayoutEditor:GetCommandOptions()
	local options = {
		none   = NONE;
		space  = L'Space';
		enter  = L'Enter';
		erase  = L'Erase';
		escape = L'Escape';
		tab    = L'Tab';
		layer  = L'Next Layer';
		gap    = L'Gap';
	};
	for i, layer in ipairs(self.layout) do
		options[('layer%d'):format(i)] = L('Layer: %s', layer.name);
	end
	return options;
end

function LayoutEditor:GetCommandForText(text)
	if ( text == '' ) then return 'gap' end;
	for command, value in pairs(COMMAND_TEXT) do
		if ( value == text ) then
			return command;
		end
	end
	local layer = text:match('^{layer(%d+)}$');
	if layer then
		return 'layer' .. layer;
	end
	return 'none';
end

function LayoutEditor:GetTextForCommand(command)
	local value = COMMAND_TEXT[command];
	if ( value ~= nil ) then
		return value or self.plainText or '';
	end
	local layer = command:match('^layer(%d+)$');
	return layer and ('{layer%d}'):format(layer) or '';
end

function LayoutEditor:SelectKey(data)
	self.Text.Input:ClearFocus()
	self.selected = data;
	if ( data and self.style == 'Grid' and self:GetCommandForText(data.text) == 'none' ) then
		self.plainText = data.text;
	end
	self:Render()
end

function LayoutEditor:Render()
	if ( self.style == 'Grid' ) then
		local grid = self.Grid;
		grid:SetData(self.layout)
		grid:ShowLayer(self.current)
		grid:SetFocus(self.selected and grid:GetWidgetForData(self.selected))
	else
		self:RenderRadial()
	end
	self:UpdateProperties()
	self:Layout()
end

function LayoutEditor:RenderRadial()
	local radial, numSets = self.Radial, #self.layout;
	radial:ReleaseAll()
	for i, set in ipairs(self.layout) do
		local widget, newObj = radial:Acquire(i)
		if newObj then
			widget:OnLoad()
			widget:SetFrameStrata(self:GetFrameStrata())
			widget:SetFrameLevel(radial:GetFrameLevel() + 2)
		end
		local x, y = db.Radial:GetPointForIndex(i, numSets, RADIAL_RADIUS)
		widget:SetPoint('CENTER', radial, 'CENTER', x, y)
		widget:SetData(set)
		widget:SetState(self.current)
		for j, keys in ipairs(set) do
			local key = widget:GetKeyByIndex(j)
			key:SetScript('OnClick', function() self:SelectKey(keys) end)
			key:SetFocus(keys == self.selected and 1 or false, true)
		end
		widget:Show()
	end
end

function LayoutEditor:GetSelectedText()
	local data = self.selected;
	if not data then return end;
	return self.style == 'Radial' and data[self.current] or data.text;
end

function LayoutEditor:UpdateMarker()
	local text = self:GetSelectedText()
	self:SetValue(self.Marker, 'marker', text and ( env:GetMarker(text) or '' ) or nil)
end

function LayoutEditor:OnMarkerChanged(marker)
	local text = self:GetSelectedText()
	if not text then return end;
	env:SetMarker(text, marker ~= '' and marker or nil)
	self:Render()
end

function LayoutEditor:UpdateProperties()
	local data = self.selected;
	self:UpdateMarker()
	if ( self.style == 'Radial' ) then
		return self:SetValue(self.Text, 'keyText', data and data[self.current] or nil)
	end
	Fields.keyCommand[1]:SetRawOptions(self:GetCommandOptions())
	local command = data and self:GetCommandForText(data.text) or 'none';
	self:SetValue(self.Text,    'keyText',    data and command == 'none' and data.text or nil)
	self:SetValue(self.Width,   'keyWidth',   data and data.w or nil)
	self:SetValue(self.Height,  'keyHeight',  data and data.h or nil)
	self:SetValue(self.Command, 'keyCommand', data and command or nil)
	local key = self.KeyHeader;
	for _, button in ipairs({ key.Left, key.Right, self.DeleteKey, self.DeleteRow }) do
		button:SetEnabled(data ~= nil)
	end
end

function LayoutEditor:OnTextChanged(text)
	local data = self.selected;
	if not data then return end;
	text = text or '';
	if ( self.style == 'Radial' ) then
		data[self.current] = text;
	else
		data.text, self.plainText = text, text;
	end
	self:Render()
end

function LayoutEditor:OnWidthChanged(width)
	if not self.selected then return end;
	self.selected.w = Clamp(tonumber(width) or 2, 1, MAX_WIDTH);
	self:Render()
end

function LayoutEditor:OnHeightChanged(height)
	if not self.selected then return end;
	self.selected.h = Clamp(tonumber(height) or 1, 1, MAX_HEIGHT);
	self:Render()
end

function LayoutEditor:OnCommandChanged(command)
	local data = self.selected;
	if not data then return end;
	data.text = self:GetTextForCommand(command);
	self:Render()
end

function LayoutEditor:InsertKey()
	local key = NewKey()
	local row, _, k = self:FindKey(self.selected)
	if row then
		key.w, key.h = self.selected.w, self.selected.h;
		tinsert(row, k + 1, key)
	else
		local rows = self.layout[self.current].rows;
		if ( #rows == 0 ) then
			rows[1] = {};
		end
		tinsert(rows[#rows], key)
	end
	self:SelectKey(key)
end

function LayoutEditor:RemoveKey()
	local row, r, k = self:FindKey(self.selected)
	if not row then return end;
	tremove(row, k)
	if ( #row == 0 ) then
		tremove(self.layout[self.current].rows, r)
	end
	self:SelectKey(nil)
end

function LayoutEditor:MoveKey(delta)
	local row, _, k = self:FindKey(self.selected)
	if not row then return end;
	local target = k + delta;
	if ( target < 1 or target > #row ) then return end;
	row[k], row[target] = row[target], row[k];
	self:Render()
end

function LayoutEditor:InsertRow()
	local rows = self.layout[self.current].rows;
	local _, r = self:FindKey(self.selected)
	local key = NewKey()
	tinsert(rows, ( r or #rows ) + 1, { key })
	self:SelectKey(key)
end

function LayoutEditor:RemoveRow()
	local rows = self.layout[self.current].rows;
	local _, r = self:FindKey(self.selected)
	if not r then return end;
	tremove(rows, r)
	self:SelectKey(nil)
end

function LayoutEditor:SaveLayouts()
	self.Text.Input:ClearFocus()
	local grid = self.layouts.Grid and env:SerializeGridLayout(self.layouts.Grid);
	if ( grid and not env:ValidateGridLayout(grid) ) then
		return CPAPI.Log('Every layer needs at least one key.')
	end
	if grid then
		SaveGridLayout(grid)
	end
	if self.layouts.Radial then
		SaveRadialLayout(CopyTable(self.layouts.Radial))
	end
	self:Hide()
end

local function ShowEditor()
	if not Editor then
		local configEnv;
		Editor, configEnv = CPAPI.CreateConfigFrame(CreateFromMixins(CPButtonCatcherMixin, LayoutEditor),
			'Frame', 'ConsolePortKeyboardLayoutEditor', UIParent, 'CPPopupPanelTemplate')
		Editor:OnLoad(configEnv)
		Editor:Hide()
		Editor:SetScript('OnShow', Editor.OnShow)
		Editor:SetScript('OnHide', Editor.OnHide)
	end
	Editor.layouts = {};
	Editor:SetStyle(db('keyboardStyle'))
	Editor:Show()
end

---------------------------------------------------------------
local ConfigButtons = {
---------------------------------------------------------------
	{
		text     = EDIT;
		atlas    = 'RedButton-Expand';
		callback = ShowEditor;
	};
	{
		text     = RESET;
		atlas    = 'common-icon-undo';
		callback = function()
			if ( db('keyboardStyle') == 'Grid' ) then
				return ResetGridLayout()
			end
			ResetLayout()
		end;
	};
	{
		text     = L'Regenerate Dictionary';
		atlas    = 'common-icon-undo';
		advd     = true;
		callback = RegenerateDictionary;
	};
	{
		text     = L'Wipe Dictionary';
		atlas    = 'common-icon-redx';
		advd     = true;
		callback = WipeDictionary;
	};
};

ConsolePort:RegisterConfigCallback(function(self, configEnv)
	local settingsPanelID = 2;
	local Settings = configEnv:GetPanelByID(settingsPanelID)

	local main, head = env.Attributes.HeaderName, env.Attributes.ModuleName;
	local button = configEnv.Elements.Button;

	Settings:AddProvider(function(AddSetting)
		for i, setup in ipairs(ConfigButtons) do
			AddSetting(main, head, CreateFromMixins(setup, {
				sort  = i;
				type  = button;
				field = {
					before = not setup.advd;
					advd   = setup.advd;
				};
			}))
		end
	end)

	Settings:OnIndexChanged()
end, env)
