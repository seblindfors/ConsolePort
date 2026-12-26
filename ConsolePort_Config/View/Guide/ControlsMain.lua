local DP, env, db, _, L = 1, CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local CONTENT_WIDTH = 460;
local LAYOUT_FRAME_WIDTH = 679;
local VALUE_ROW_HEIGHT, VALUE_HEAD_WIDTH, CURSOR_OFFSET = 40, 130, 18;
local VALUE_WAS_OFFSET = -170;
local SET_SLOT_SIZE, SET_SLOT_SPACING, SET_LABEL_WIDTH, SET_ROW_HEIGHT = 34, 8, 150, 44;
local SET_BUTTONS = { 'PAD1', 'PAD2', 'PAD3', 'PAD4', 'PADDLEFT', 'PADDUP', 'PADDRIGHT', 'PADDDOWN' };
local SET_ROWS = {
	{ color = NORMAL_FONT_COLOR; prefix = '' };
	{ color = BLUE_FONT_COLOR;   prefix = 'SHIFT-';      'GamePadEmulateShift' };
	{ color = RED_FONT_COLOR;    prefix = 'CTRL-';       'GamePadEmulateCtrl' };
	{ color = GREEN_FONT_COLOR;  prefix = 'CTRL-SHIFT-'; 'GamePadEmulateShift', 'GamePadEmulateCtrl' };
};
local SET_SLOT_ALPHA, SET_FREE_ALPHA = 0.25, 0.08;

local function isActionSlot(binding)
	return binding and ( binding:find('BUTTON%d') or binding:find('Slot%d') ) and true or false;
end
local DIAL_RADIUS, DIAL_HOLE, DIAL_SEGMENTS, DIAL_OVERLAP = 105, 0.42, 360, 2.4;
local DIAL_TILT, DIAL_CAMERA, DIAL_FAR_DIM = 0.42, 2.5, 0.4;
local DIAL_WIDTH, DIAL_HEADROOM, DIAL_DROP, DIAL_LABEL, DIAL_LEGEND = 260, 128, 84, 26, 70;
local DIAL_MODEL_WIDTH, DIAL_MODEL_HEIGHT, DIAL_MODEL_OFFSET = 160, 150, -26;
local DIAL_STRAFE, DIAL_TURN = CreateColor(0.25, 0.55, 0.25), CreateColor(0.62, 0.26, 0.22);
local DIAL_PEDAL, DIAL_PEDAL_TEXT, DIAL_PEDAL_ANGLE = CreateColor(0.24, 0.48, 0.80), CreateColor(0.45, 0.72, 1), 135;
local DIAL_PEDAL_VAR = not db.Variables.mvmtBackpedalThreshold.hide and 'mvmtBackpedalThreshold' or nil;
local DIAL_VARS  = { 'mvmtStrafeAngleTravel', 'mvmtStrafeAngleCombat' };
local DIAL_NAMES = { L'Travel', L'Combat' };
local DIAL_CONTROLS = { DIAL_VARS[1], DIAL_VARS[2], DIAL_PEDAL_VAR };
local CONTROL_HEIGHT, PICKER_HEIGHT, PICKER_PREVIEW_WIDTH, PICKER_CAPTION_HEIGHT = 52, 44, 120, 22;
local PICKERS = {
	{ cvar = 'GamePadEmulateShift';     name = L'First hold button' };
	{ cvar = 'GamePadEmulateCtrl';      name = L'Second hold button' };
	{ cvar = 'GamePadCursorLeftClick';  name = L'Left click' };
	{ cvar = 'GamePadCursorRightClick'; name = L'Right click' };
};
local Gamepad = db.Gamepad;

-- @param inset : room kept free on the right of the input
local function ModifyListSetting(self, inset)
	inset = inset or 0;
	self.tooltipAnchor = 'ANCHOR_BOTTOMLEFT';
	self:SetWidth(self:GetParent():GetWidth())
	self.Text:SetPoint('LEFT', 8, 0)
	if self.Input then
		self.Input:SetWidth(min(self.Input:GetWidth(), self:GetWidth() * 0.4))
		local isSlider = self.Input.High;
		self.Input:SetPoint('RIGHT', ( isSlider and -40 or 4 ) - inset, isSlider and -6 or 0)
	end
	if self.Icon then
		self.Icon:ClearAllPoints()
		self.Icon:SetPoint('RIGHT', 4 - inset, 0)
		if self.Slug then
			self.Slug:SetPoint('RIGHT', self.Icon, 'LEFT', -8, 0)
		end
	end

	local normalTexture = self:GetNormalTexture()
	normalTexture:SetPoint('TOPLEFT', -8, 0)
	normalTexture:SetPoint('BOTTOMRIGHT', 8, 0)
	local hiliteTexture = self:GetHighlightTexture()
	hiliteTexture:SetPoint('TOPLEFT', -8, 0)
	hiliteTexture:SetPoint('BOTTOMRIGHT', 8, 0)
end

---------------------------------------------------------------
local SchemeButton = {};
---------------------------------------------------------------

function SchemeButton:OnLoad()
	self.customCursorAnchor = { 'CENTER', self, 'CENTER', 0, CURSOR_OFFSET };
	self.InnerContent.Selected:SwapAtlas('glues-characterselect-card-glow')
	self.InnerContent.SelectedHighlight:SwapAtlas('glues-characterselect-card-glow')
end

function SchemeButton:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	env:TriggerEvent('Controls.ShowInformation', true, self.row, self.col)
end

function SchemeButton:OnLeave()
	CPCardSmallMixin.OnLeave(self)
	env:TriggerEvent('Controls.ShowInformation', false, self.row, self.col)
end

function SchemeButton:SetData(data, row, col)
	Mixin(self, data)
	self.row, self.col = row, col;
	self.Text:SetText(data.text)
end

---------------------------------------------------------------
local SchemeSelect = CreateFromMixins(SchemeButton);
---------------------------------------------------------------

function SchemeSelect:SetData(data, row, col)
	SchemeButton.SetData(self, data, row, col)
	self.init = self.init or nop;
	self:OnShow()
end

function SchemeSelect:OnShow()
	self:init(self:Update())
	if self.subscribe then
		for _, event in ipairs(self.subscribe) do
			db:RegisterCallback(event, self.Update, self)
		end
	end
end

function SchemeSelect:OnHide()
	if self.subscribe then
		for _, event in ipairs(self.subscribe) do
			db:UnregisterCallback(event, self)
		end
	end
	if self.textures then
		for texture in pairs(self.textures) do
			self.txPool:Release(texture);
		end
		self.textures = nil;
	end
end

function SchemeSelect:OnClick()
	local wasChosen = not self.editor and self.predicate();
	if not wasChosen then
		self:execute()
	end
	self:Update()
	env:TriggerEvent('Controls.OnPicked', self, wasChosen)
end

function SchemeSelect:Update()
	local state = self.predicate()
	self:SetChecked(state)
	return state;
end

function SchemeSelect:AcquireTexture()
	self.textures = self.textures or {};
	local texture = self.txPool:Acquire();
	self.textures[texture] = true;
	texture:SetParent(self)
	texture:SetDrawLayer('ARTWORK', 1)
	texture:SetDesaturated(false)
	texture:SetTexCoord(0, 1, 0, 1)
	texture:SetAlpha(1)
	texture:Show()
	return texture;
end

function SchemeSelect:GetDevice()
	return Gamepad.Active;
end

---------------------------------------------------------------
local TrialButton = CreateFromMixins(SchemeSelect);
---------------------------------------------------------------

function TrialButton:OnLoad()
	SchemeSelect.OnLoad(self)
end

function TrialButton:OnHide()
	self:ToggleObserver(false)
	self:ToggleActive(false)
	self:TogglePreview(false)
	SchemeSelect.OnHide(self)
end

function TrialButton:OnEnter()
	self:TogglePreview(true)
	SchemeSelect.OnEnter(self)
	self:ToggleObserver(true)
end

function TrialButton:OnLeave()
	self:ToggleObserver(false)
	self:ToggleActive(false)
	self:TogglePreview(false)
	SchemeSelect.OnLeave(self)
end

function TrialButton:OnEvent()
	self:TogglePreview(false)
end

function TrialButton:TogglePreview(enabled)
	if ( self.isPreview == enabled ) then return end;
	self.isPreview = enabled;
	self:SetScript('OnEvent', enabled and self.OnEvent or nil)
	if enabled then
		self:RegisterEvent('PLAYER_LOGOUT')
		return self.preview(self.style)
	end
	self:UnregisterEvent('PLAYER_LOGOUT')
	self.restore()
end

function TrialButton:ToggleObserver(enabled)
	self:SetIgnoreParentAlpha(enabled)
	self:SetPropagateKeyboardInput(enabled)
	self:EnableGamePadStick(enabled)
	self:SetScript('OnGamePadStick', enabled and self.OnGamePadStick or nil)
end

function TrialButton:ToggleActive(active)
	if ( not self.isActive == not active ) then return end;
	self.isActive = active;
	db.Alpha.FadeOut(self, 0.1, self:GetAlpha(), active and 0.5 or 1)
	db.Alpha.FadeOut(env.Frame, 0.1, env.Frame:GetAlpha(), active and 0.05 or 1)
	self.preview(active and self.trial or self.style)
	self:Update()
end

function TrialButton:OnGamePadStick(stick, _, _, len)
	if stick ~= self.stick then return end;
	local isActive = len > 0.1;
	if self.isActive == isActive then return end;
	self:ToggleActive(isActive);
end

---------------------------------------------------------------
local Cvar = CreateFromMixins(env.Elements.Cvar);
---------------------------------------------------------------

function Cvar:OnAcquire(...)
	env.Elements.Cvar.OnAcquire(self, ...);
	CPAPI.Next(ModifyListSetting, self, PICKER_PREVIEW_WIDTH)
end

function Cvar:Data(datapoint)
	local data = env.Elements.Cvar.Data(self, datapoint)
	data.owner = datapoint.owner;
	return data;
end

function Cvar:Init(elementData)
	env.Elements.Cvar.Init(self, elementData)
	local data = elementData:GetData()
	Cvar.SetPreview(self, data.owner.preset and data.owner.preset[data.varID])
end

-- @param button : button a preset would put here, nil for no preview
function Cvar:SetPreview(button)
	local preview = self.Preview;
	if not preview then
		if not button then return end;
		preview = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalMed2')
		preview:SetPoint('RIGHT', -8, 0)
		preview:SetJustifyH('RIGHT')
		self.Preview = preview;
	end
	preview:SetShown(button ~= nil)
	preview:SetText(button and ( button == 'none' and NONE
		or db.Hotkeys:GetButtonSlug(Gamepad.Active, button, '', nil, true) ))
end

---------------------------------------------------------------
local Setting = CreateFromMixins(env.Elements.Setting);
---------------------------------------------------------------

function Setting:OnAcquire(...)
	env.Elements.Setting.OnAcquire(self, ...);
	Cvar.SetPreview(self, nil)
	CPAPI.Next(ModifyListSetting, self)
end

---------------------------------------------------------------
local InfoContainer = {};
---------------------------------------------------------------

function InfoContainer:OnLoad()
	self.Title = Guide.CreateHeader(self, LAYOUT_FRAME_WIDTH);
	self.Label = Guide.CreateText(self, LAYOUT_FRAME_WIDTH);
	self.Title.layoutIndex = 1;
	self.Label.layoutIndex = 2;
end

function InfoContainer:SetTexts(title, label)
	self.Title:SetText(Guide.CreateInfoMarkup(title))
	self.Label:SetText(label and CPAPI.FormatLongText(label) or nil)
end

function InfoContainer:SetData(data, ref)
	self:SetTexts(data and INFO or CONTROLS_LABEL, data and data.desc or L.CONTROLS_GENERAL_INFO)
	self:UpdatePosition(ref)
end

function InfoContainer:UpdatePosition(ref)
	self:ClearAllPoints()
	self:SetPoint(self.pntAnchor, ref, self.relAnchor, self.xOffset, self.yOffset)
	self:Layout()
end

---------------------------------------------------------------
local OptionsContainer = CreateFromMixins(InfoContainer);
---------------------------------------------------------------

function OptionsContainer:OnLoad()
	InfoContainer.OnLoad(self)
	self.Settings:SetWidth(LAYOUT_FRAME_WIDTH)
	CPScrollBoxSettingsTree.InitDefault(self.Settings)
	self.Note = Guide.CreateText(self, LAYOUT_FRAME_WIDTH)
	self.Note:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
	self.Note.layoutIndex = 100;
	self.Note.topPadding  = 8;
	self.valueRows = {};
end

function OptionsContainer:ToggleSettings(enabled)
	self.Settings:SetShown(enabled)
	self.Label:SetShown(not enabled)
	if not enabled then
		self.Settings:GetDataProvider():Flush()
	end
end

function OptionsContainer:AcquireValueRow(index)
	local row = self.valueRows[index];
	if not row then
		row = CreateFrame('Frame', nil, self)
		row:SetSize(LAYOUT_FRAME_WIDTH, VALUE_ROW_HEIGHT)
		row.Head = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		row.Head:SetPoint('LEFT')
		row.Head:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
		row.Name = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		row.Name:SetPoint('LEFT', VALUE_HEAD_WIDTH, 0)
		row.Value = row:CreateFontString(nil, 'ARTWORK', 'GameFontNormalMed2')
		row.Value:SetPoint('RIGHT')
		row.Was = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		row.Was:SetPoint('RIGHT', VALUE_WAS_OFFSET, 0)
		row.Was:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
		row.Line = row:CreateTexture(nil, 'BORDER')
		row.Line:SetPoint('BOTTOMLEFT')
		row.Line:SetPoint('BOTTOMRIGHT')
		row.Line:SetHeight(1)
		row.Line:SetColorTexture(1, 1, 1, 0.1)
		row.layoutIndex = 10 + index;
		self.valueRows[index] = row;
	end
	return row;
end

function OptionsContainer:CreateSets()
	local sets = CreateFrame('Frame', nil, self)
	sets.layoutIndex, sets.topPadding = 110, 12;
	sets.Text = Guide.CreateText(sets, LAYOUT_FRAME_WIDTH)
	sets.Text:SetFontObject(GameFontHighlightMed2)
	sets.Text:SetPoint('TOPLEFT')
	sets.Text:SetText(L'Spells and items go on the other buttons. Each hold button gives you another set.')
	sets.rows = {};
	for i, info in ipairs(SET_ROWS) do
		local row = CreateFrame('Frame', nil, sets)
		row:SetSize(LAYOUT_FRAME_WIDTH, SET_ROW_HEIGHT)
		row:SetPoint('TOPLEFT', sets.Text, 'BOTTOMLEFT', 0, -8 - (i - 1) * SET_ROW_HEIGHT)
		row.Label = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		row.Label:SetPoint('LEFT')
		row.icons, row.slots = {}, {};
		for j in ipairs(SET_BUTTONS) do
			local slot = row:CreateTexture(nil, 'BACKGROUND')
			slot:SetSize(SET_SLOT_SIZE, SET_SLOT_SIZE)
			slot:SetPoint('LEFT', SET_LABEL_WIDTH + (j - 1) * (SET_SLOT_SIZE + SET_SLOT_SPACING), 0)
			slot:SetColorTexture(info.color.r, info.color.g, info.color.b)
			local icon = row:CreateTexture(nil, 'ARTWORK')
			icon:SetSize(SET_SLOT_SIZE - 8, SET_SLOT_SIZE - 8)
			icon:SetPoint('CENTER', slot)
			row.icons[j], row.slots[j] = icon, slot;
		end
		sets.rows[i] = row;
	end
	return sets;
end

-- @param bindings : chord to binding of the layout, slots it leaves out are dimmed
function OptionsContainer:SetSetsShown(shown, modifiers, bindings)
	local device = Gamepad.Active;
	if not shown or not device then
		return self.Sets and self.Sets:Hide()
	end
	self.Sets = self.Sets or self:CreateSets()
	local sets = self.Sets;
	for i, info in ipairs(SET_ROWS) do
		local row, held = sets.rows[i], {};
		for _, cvar in ipairs(info) do
			held[#held + 1] = db.Hotkeys:GetButtonSlug(device, modifiers and modifiers[cvar] or GetCVar(cvar), '', nil, true)
		end
		row.Label:SetText(#held > 0 and L('%s held', table.concat(held, ' ')) or L'Nothing held')
		for j, button in ipairs(SET_BUTTONS) do
			local isSlot = not bindings or isActionSlot(bindings[info.prefix .. button]);
			Gamepad.SetIconToTexture(row.icons[j], button)
			row.icons[j]:SetDesaturated(not isSlot)
			row.icons[j]:SetAlpha(isSlot and 1 or SET_SLOT_ALPHA)
			row.slots[j]:SetAlpha(isSlot and SET_SLOT_ALPHA or SET_FREE_ALPHA)
		end
	end
	sets:SetSize(LAYOUT_FRAME_WIDTH, sets.Text:GetStringHeight() + 8 + #SET_ROWS * SET_ROW_HEIGHT)
	sets:Show()
end

local function projectDial(gx, gy)
	local depth  = DIAL_CAMERA / (DIAL_CAMERA + gy * math.sqrt(1 - DIAL_TILT ^ 2));
	local radius = DIAL_RADIUS * depth;
	return gx * radius, gy * DIAL_TILT * radius, depth;
end

local function placeDialSegment(dial, line, inner, outer)
	local step  = math.pi * 2 / DIAL_SEGMENTS;
	local angle = (line.index - 0.5) * step;
	local sin, cos, mid = math.sin(angle), math.cos(angle), (inner + outer) / 2;
	local x1, y1, d1 = projectDial(sin * inner, cos * inner)
	local x2, y2, d2 = projectDial(sin * outer, cos * outer)
	local ax, ay = projectDial(math.sin(angle - step / 2) * mid, math.cos(angle - step / 2) * mid)
	local bx, by = projectDial(math.sin(angle + step / 2) * mid, math.cos(angle + step / 2) * mid)
	local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local dx, dy, cx, cy = (x2 - x1) / length, (y2 - y1) / length, bx - ax, by - ay;
	local along  = cx * dx + cy * dy;
	line:SetThickness(math.sqrt((cx - along * dx) ^ 2 + (cy - along * dy) ^ 2) * DIAL_OVERLAP)
	line:SetStartPoint('CENTER', dial.Origin, x1, y1)
	line:SetEndPoint('CENTER', dial.Origin, x2, y2)
	line.shade = 1 - DIAL_FAR_DIM * (1 - (d1 + d2) / 2);
end

local function createDialSegment(dial, index, sublevel)
	local angle = (index - 0.5) * math.pi * 2 / DIAL_SEGMENTS;
	local line  = dial:CreateLine(nil, 'ARTWORK', nil, sublevel)
	line.index = index;
	line.angle = math.deg(math.min(angle, math.pi * 2 - angle))
	return line;
end

local function setDialColor(line, color)
	line:SetColorTexture(color.r * line.shade, color.g * line.shade, color.b * line.shade, 1)
end

local function setDialModel(model)
	model:SetUnit('player')
	model:SetFacing(math.pi)
end

function OptionsContainer:CreateDials()
	local dials = CreateFrame('Frame', nil, self)
	dials.layoutIndex, dials.topPadding = 2.5, 8;
	dials:SetSize(LAYOUT_FRAME_WIDTH, DIAL_HEADROOM + DIAL_DROP + DIAL_LABEL + DIAL_LEGEND)
	for i, name in ipairs(DIAL_NAMES) do
		local dial = CreateFrame('Frame', nil, dials)
		dial:SetSize(DIAL_WIDTH, DIAL_HEADROOM + DIAL_DROP)
		dial:SetPoint('TOP', dials, 'TOPLEFT', (i - 0.5) * LAYOUT_FRAME_WIDTH / 2, 0)
		dial.Origin = CreateFrame('Frame', nil, dial)
		dial.Origin:SetSize(1, 1)
		dial.Origin:SetPoint('CENTER', dial, 'TOP', 0, -DIAL_HEADROOM)
		dial.segments, dial.pedals = {}, {};
		for k = 1, DIAL_SEGMENTS do
			local line = createDialSegment(dial, k, 0)
			placeDialSegment(dial, line, DIAL_HOLE, 1)
			dial.segments[k] = line;
			if ( DIAL_PEDAL_VAR and line.angle > DIAL_PEDAL_ANGLE ) then
				tinsert(dial.pedals, createDialSegment(dial, k, 1))
			end
		end
		dial.Model = CreateFrame('PlayerModel', nil, dial)
		dial.Model:SetSize(DIAL_MODEL_WIDTH, DIAL_MODEL_HEIGHT)
		dial.Model:SetPoint('BOTTOM', dial.Origin, 'CENTER', 0, DIAL_MODEL_OFFSET)
		dial.Model:SetScript('OnShow', setDialModel)
		setDialModel(dial.Model)
		dial.Name = dial:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		dial.Name:SetPoint('TOP', dial, 'BOTTOM', 0, -4)
		dial.name = name;
		dials[i] = dial;
		db:RegisterCallback('Settings/'..DIAL_VARS[i], self.UpdateDials, self)
	end
	local legend = {
		GREEN_FONT_COLOR:WrapTextInColorCode(L'Stick in green: you keep facing ahead and strafe.');
		RED_FONT_COLOR:WrapTextInColorCode(L'Stick in red: you turn and run that way.');
	};
	if DIAL_PEDAL_VAR then
		tinsert(legend, DIAL_PEDAL_TEXT:WrapTextInColorCode(L'Stick pulled back a little, in blue: you back up.'))
		db:RegisterCallback('Settings/'..DIAL_PEDAL_VAR, self.UpdateDials, self)
	end
	dials.Legend = Guide.CreateText(dials, LAYOUT_FRAME_WIDTH)
	dials.Legend:SetFontObject(GameFontHighlightMed2)
	dials.Legend:SetJustifyH('CENTER')
	dials.Legend:SetPoint('BOTTOMLEFT')
	dials.Legend:SetText(table.concat(legend, '\n'))
	return dials;
end

function OptionsContainer:UpdateDials()
	local dials = self.Dials;
	if not dials or not dials:IsShown() then return end;
	local threshold = DIAL_PEDAL_VAR and db(DIAL_PEDAL_VAR) or 0;
	local reach = DIAL_HOLE + (1 - DIAL_HOLE) * threshold;
	for i, dial in ipairs(dials) do
		local value = db(DIAL_VARS[i])
		for _, line in ipairs(dial.segments) do
			setDialColor(line, line.angle <= value and DIAL_STRAFE or DIAL_TURN)
		end
		for _, line in ipairs(dial.pedals) do
			local shown = threshold > 0 and line.angle > value;
			line:SetShown(shown)
			if shown then
				placeDialSegment(dial, line, DIAL_HOLE, reach)
				setDialColor(line, DIAL_PEDAL)
			end
		end
		dial.Name:SetText(('%s  %s'):format(dial.name, NORMAL_FONT_COLOR:WrapTextInColorCode(L('%d degrees', value))))
	end
	env:TriggerEvent('Controls.OnDialsChanged')
end

function OptionsContainer:SetDialsShown(shown)
	if not shown then
		return self.Dials and self.Dials:Hide()
	end
	self.Dials = self.Dials or self:CreateDials()
	self.Dials:Show()
	self:UpdateDials()
end

function OptionsContainer:SetControls(controls, ref)
	if not controls then return end;
	local dataProvider = self.Settings:GetDataProvider()
	self.Settings:SetHeight(#controls * CONTROL_HEIGHT)
	self.Settings:Show()
	self.variableRef = ref;
	for i, varID in ipairs(controls) do
		self:InsertSetting(dataProvider, { db.Variables[varID], varID }, i)
	end
end

function OptionsContainer:CreateColumns()
	local columns = CreateFrame('Frame', nil, self)
	columns.layoutIndex = 2.5;
	columns:SetSize(LAYOUT_FRAME_WIDTH, PICKER_CAPTION_HEIGHT)
	columns.Now = columns:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
	columns.Now:SetPoint('BOTTOMRIGHT', -PICKER_PREVIEW_WIDTH, 2)
	columns.Now:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
	columns.Now:SetText(L'Now')
	columns.With = columns:CreateFontString(nil, 'ARTWORK', 'GameFontNormalMed2')
	columns.With:SetPoint('BOTTOMRIGHT', -8, 2)
	return columns;
end

-- @param preset : cvar to button of the preset in focus, nil for none
-- @param name   : name of that preset
function OptionsContainer:SetPreview(preset, name)
	self.preset = preset;
	if self.Columns then
		self.Columns.With:SetShown(preset ~= nil)
		self.Columns.With:SetText(name and L('With %s', name))
	end
	self.Settings.ScrollBox:ForEachFrame(function(row)
		Cvar.SetPreview(row, preset and preset[row.variableID])
	end)
end

function OptionsContainer:SetPickers(pickers, ref)
	if not pickers then
		return self.Columns and self.Columns:Hide()
	end
	self.Columns = self.Columns or self:CreateColumns()
	self.Columns:Show()
	local dataProvider = self.Settings:GetDataProvider()
	self.Settings:SetHeight(#pickers * PICKER_HEIGHT)
	self.Settings:Show()
	self.variableRef = ref;
	for i, picker in ipairs(pickers) do
		picker.field = picker.field or CreateFromMixins(db.Console:GetMetadata(picker.cvar), { name = picker.name });
		picker.field[DP] = (picker.field[DP] or picker.field.type()):Set(GetCVar(picker.cvar));
		dataProvider:Insert(Cvar:New({
			varID = picker.cvar;
			field = picker.field;
			sort  = i;
			owner = self;
		}))
	end
end

function OptionsContainer:SetWiringShown(shown)
	if not shown then
		return self.Wiring and self.Wiring:Hide()
	end
	if not self.Wiring then
		self.Wiring = Mixin(CreateFrame('Frame', nil, self), env.BarWiringBrief)
		self.Wiring.layoutIndex, self.Wiring.topPadding = 120, 10;
		self.Wiring:SetWidth(LAYOUT_FRAME_WIDTH)
		self.Wiring:OnLoad()
	end
	self.Wiring:Show()
	self.Wiring:Refresh()
end

function OptionsContainer:SetValues(values, note)
	local numValues = values and #values or 0;
	for i = 1, numValues do
		local row, value = self:AcquireValueRow(i), values[i];
		row.Head:SetText(value.head)
		row.Name:SetText(value.name)
		row.Value:SetText(value.value)
		row.Value:SetTextColor((value.caption and GRAY_FONT_COLOR or NORMAL_FONT_COLOR):GetRGBA())
		row.Was:SetText(value.was)
		row:Show()
	end
	for i = numValues + 1, #self.valueRows do
		self.valueRows[i]:Hide()
	end
	self.Note:SetShown(numValues > 0 and note ~= nil)
	self.Note:SetText(note)
end

function OptionsContainer:SetData(data, ref, shouldShow)
	-- This means we triggered the OnLeave when moving from the
	-- scheme button to the list of options, so we want to noop.
	if not shouldShow and self.variableRef then return end;

	self:Reset()
	self:SetShown(not not data)
	if not self:IsShown() then return end;

	self:ToggleSettings(false)
	self:SetHeading(data)
	local values, note;
	if data.values then
		values, note = data.values()
	end
	self:SetValues(values, note or data.note)
	self:SetSetsShown(data.sets, data.modifiers, data.bindings and data.bindings())
	self:SetDialsShown(data.dials)
	self:SetWiringShown(data.wiring)
	self:SetControls(data.controls, ref)
	self:SetPickers(data.pickers, ref)
	self:SetPreview(data.pickers and data.preset, data.text)
	self:UpdatePosition(ref)
end

-- @param data : choice in effect, shown while no card is in focus
function OptionsContainer:SetEffective(data)
	self:SetHeading(data)
	if data.pickers then
		self:SetPreview(nil)
		self:SetSetsShown(data.sets)
	end
	self:Layout()
end

function OptionsContainer:SetHeading(data)
	local desc, title = data.desc, data.title;
	if type(desc) == 'function' then
		desc = desc(self)
	end
	if type(title) == 'function' then
		title = title(self)
	end
	local mark =
		(data.recommend and Guide.CreateCheckmarkMarkup(RECOMMENDED)) or
		(data.advanced and Guide.CreateAdvancedMarkup(ADVANCED_LABEL));
	if mark then
		desc = desc and ('%s\n\n%s'):format(desc, mark) or mark;
	end
	self:SetTexts(title or data.text, desc)
	self.Label:SetShown(desc ~= nil)
end

function OptionsContainer:InsertSetting(dataProvider, variable, layoutIndex)
	dataProvider:Insert(Setting:New({
		varID = variable[2];
		field = variable[DP];
		sort  = layoutIndex;
	}))
end

function OptionsContainer:Reset()
	self.variableRef = nil;
end

---------------------------------------------------------------
local SchemeContent = {}; do
---------------------------------------------------------------
	local function HasCVars(cvars, cmp)
		for i, cvar in ipairs(cvars) do
			if db:GetCVar(cvar, cmp[i]) ~= cmp[i] then
				return false;
			end
		end
		return true;
	end

	local function SetCVars(cvars, values)
		for i, cvar in ipairs(cvars) do
			db:SetCVar(cvar, values[i]);
		end
	end

	local function AddIconTexture(delta, size, offX, offY, self)
		local texture = self:AcquireTexture();
		texture:SetPoint('CENTER', delta * offX, offY)
		texture:SetSize(size, size)
		return texture;
	end

	local AddLeftIcon  = GenerateClosure(AddIconTexture, -1, 40, 24, 18);
	local AddRightIcon = GenerateClosure(AddIconTexture,  1, 40, 24, 18);

	local function GetModifierCVars()
		return { 'GamePadEmulateShift', 'GamePadEmulateCtrl', 'GamePadEmulateAlt', 'GamePadEmulateTapWindowMs' };
	end

	local HasModifiers = GenerateClosure(HasCVars, GetModifierCVars());
	local SetModifiers = GenerateClosure(SetCVars, GetModifierCVars());

	local LeftHandModifiers = { 'PADLSHOULDER', 'PADLTRIGGER',  'none', 350 };
	local TriggerModifiers  = { 'PADLTRIGGER',  'PADRTRIGGER',  'none', 350 };
	local NewUserModifiers  = { 'PADLTRIGGER',  'PADLSHOULDER', 'none', 350 };

	local function GetModifierPreset(modifiers)
		return { GamePadEmulateShift = modifiers[1]; GamePadEmulateCtrl = modifiers[2] };
	end

	tinsert(SchemeContent, {
		-- Row 1: Modifiers
		sets    = true;
		pickers = PICKERS;
		text = L'Hold buttons';
		desc = L.CONTROLS_MODIFIERS_DESC;
		type = SchemeSelect;
		untouched = GenerateClosure(HasModifiers, NewUserModifiers);
		custom = {
			text = CUSTOM;
			desc = L'Your own hold buttons. They match neither preset.';
		};
		{ -- 1.1 Left handed modifiers
			text      = L'Left';
			desc      = L'Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.';
			recommend = true;
			subscribe = GetModifierCVars();
			predicate = GenerateClosure(HasModifiers, LeftHandModifiers);
			execute   = GenerateClosure(SetModifiers, LeftHandModifiers);
			preset    = GetModifierPreset(LeftHandModifiers);
			modifiers = GetModifierPreset(LeftHandModifiers);
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLSHOULDER');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADLTRIGGER');
			end;
		};
		{ -- 1.2 Trigger modifiers
			text      = L'Triggers';
			desc      = L'One hold button under each index finger. Your bumpers stay free for other bindings.';
			subscribe = GetModifierCVars();
			predicate = GenerateClosure(HasModifiers, TriggerModifiers);
			execute   = GenerateClosure(SetModifiers, TriggerModifiers);
			preset    = GetModifierPreset(TriggerModifiers);
			modifiers = GetModifierPreset(TriggerModifiers);
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLTRIGGER');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADRTRIGGER');
			end;
		};
	});

	local function GetMouseButtonCVars()
		return { 'GamePadCursorLeftClick', 'GamePadCursorRightClick' };
	end

	local HasMouseButtons = GenerateClosure(HasCVars, GetMouseButtonCVars());
	local SetMouseButtons = GenerateClosure(SetCVars, GetMouseButtonCVars());

	local RegularMouseSetup  = { 'PADLSTICK',   'PADRSTICK' };
	local InvertedMouseSetup = { 'PADRSTICK',   'PADLSTICK' };
	local NewUserMouseSetup  = { 'PADRTRIGGER', 'PADRSHOULDER' };
	local UnsetMouseSetup    = { 'none',        'none' };

	local function GetMousePreset(buttons)
		return { GamePadCursorLeftClick = buttons[1]; GamePadCursorRightClick = buttons[2] };
	end

	tinsert(SchemeContent, {
		-- Row 2: Mouse buttons
		sets    = true;
		pickers = PICKERS;
		text = L'Click buttons';
		desc = L.CONTROLS_MOUSE_BUTTONS_DESC;
		type = SchemeSelect;
		untouched = function()
			return HasMouseButtons(NewUserMouseSetup) or HasMouseButtons(UnsetMouseSetup)
		end;
		custom = {
			text = CUSTOM;
			desc = L'Your own click buttons. They match neither preset.';
		};
		{ -- 2.1 Inverted mouse setup
			text      = L'Inverted';
			desc      = L'Right stick click is your left click. Left stick click is your right click.';
			subscribe = GetMouseButtonCVars();
			predicate = GenerateClosure(HasMouseButtons, InvertedMouseSetup);
			execute   = GenerateClosure(SetMouseButtons, InvertedMouseSetup);
			preset    = GetMousePreset(InvertedMouseSetup);
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADRSTICK');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADLSTICK');
			end;
		};
		{ -- 2.2 Regular mouse setup
			text      = L'Regular';
			desc      = L'Left stick click is your left click. Right stick click is your right click.';
			subscribe = GetMouseButtonCVars();
			predicate = GenerateClosure(HasMouseButtons, RegularMouseSetup);
			execute   = GenerateClosure(SetMouseButtons, RegularMouseSetup);
			preset    = GetMousePreset(RegularMouseSetup);
			recommend = true;
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLSTICK');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADRSTICK');
			end;
		};
	})

	local function GetMovementVars()
		return { 'mvmtAnalog', DIAL_VARS[1], DIAL_VARS[2], DIAL_PEDAL_VAR };
	end

	local movementInEffect;

	local function ReadMovement()
		local values = GetMovementVars()
		for i, varID in ipairs(values) do
			values[i] = db(varID);
		end
		return values;
	end

	local function WriteMovement(values)
		for i, varID in ipairs(GetMovementVars()) do
			db('Settings/'..varID, values[i]);
		end
	end

	local function HasMovement(style)
		local values = movementInEffect or ReadMovement();
		for i, value in ipairs(values) do
			if ( value ~= style[i] ) then
				return false;
			end
		end
		return true;
	end

	local function PickMovement(style)
		movementInEffect = movementInEffect and CopyTable(style);
		WriteMovement(style)
	end

	local function PreviewMovement(style)
		movementInEffect = movementInEffect or ReadMovement();
		WriteMovement(style)
	end

	local function RestoreMovement()
		local values = movementInEffect;
		if not values then return end;
		movementInEffect = nil;
		WriteMovement(values)
	end

	local function GetMovementSubs()
		local vars = GetMovementVars()
		for i, varID in ipairs(vars) do
			vars[i] = 'Settings/'..varID;
		end
		return vars;
	end

	local TankMvmt   = { true,   0, 180, 0.6 };
	local TankTrial  = { true, 180, 180, 0.6 };
	local BlncMvmt   = { true, 115, 115, 0.6 };
	local FollowMvmt = { true,   0,   0,   0 };

	tinsert(SchemeContent, {
		-- Row 3: Movement
		dials    = true;
		controls = DIAL_CONTROLS;
		text = TUTORIAL_TITLE2 or L'Movement';
		desc = L.CONTROLS_MOVEMENT_DESC;
		type = TrialButton;
		custom = {
			text = CUSTOM;
			desc = L'Your own angles. They match none of the three styles.';
		};
		{ -- 4.1 Tank movement
			text      = TANK or L'Tank';
			desc      = L'In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.';
			stick     = 'Movement';
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, TankMvmt);
			execute   = GenerateClosure(PickMovement, TankMvmt);
			style     = TankMvmt;
			trial     = TankTrial;
			preview   = PreviewMovement;
			restore   = RestoreMovement;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 14)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Tank.png]])
			end;
		};
		{ -- 4.2 Balanced movement
			text      = BALANCE or L'Balance';
			desc      = L'Strafes up to 115 degrees to each side, then turns to run where the stick points.';
			stick     = 'Movement';
			recommend = true;
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, BlncMvmt);
			execute   = GenerateClosure(PickMovement, BlncMvmt);
			style     = BlncMvmt;
			trial     = BlncMvmt;
			preview   = PreviewMovement;
			restore   = RestoreMovement;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 14)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Balanced.png]])
			end;
		};
		{ -- 4.3 Follow stick
			text      = FOLLOW or L'Follow';
			desc      = L'Never strafes or walks backwards. You always run where the stick points.';
			stick     = 'Movement';
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, FollowMvmt);
			execute   = GenerateClosure(PickMovement, FollowMvmt);
			style     = FollowMvmt;
			trial     = FollowMvmt;
			preview   = PreviewMovement;
			restore   = RestoreMovement;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 14)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Follow.png]])
			end;
		};
	})

	local function AddSplash(self)
		local splash = self:AcquireTexture();
		splash:SetPoint('TOPLEFT', 2, -2)
		splash:SetPoint('BOTTOMRIGHT', -2, 2)

		local device = Gamepad.Active;
		splash:SetTexture(CPAPI.GetAsset('Splash\\Gamepad\\'..db('Gamepad/Index/Splash/'..device.Name)))

		local texW, texH = 1024, 1024;
		local cropX, cropY = 700, 250;
		local zoomFactor = 2;
		local cropW, cropH = self:GetWidth() * zoomFactor, self:GetHeight() * zoomFactor;

		local function rotate(x, y, cx, cy)
			local dx, dy = x - cx, y - cy;
			local angle = math.rad(-30)
			local rx = dx * math.cos(angle) - dy * math.sin(angle)
			local ry = dx * math.sin(angle) + dy * math.cos(angle)
			return cx + rx, cy + ry;
		end

		local cx, cy = cropX + cropW/2, cropY + cropH/2;
		local corners = {
			{cropX, cropY}, -- UL
			{cropX, cropY + cropH}, -- LL
			{cropX + cropW, cropY}, -- UR
			{cropX + cropW, cropY + cropH}, -- LR
		}

		local coords = {}
		for i, corner in ipairs(corners) do
			local x, y = rotate(corner[1], corner[2], cx, cy)
			coords[i*2-1] = x / texW;
			coords[i*2]   = y / texH;
		end
		splash:SetTexCoord(unpack(coords))
		splash:SetAlpha(0.05)
	end

	local CARD_WIDTH, CARD_HEIGHT, CARD_PADDING, CARD_ICON_SIZE = 224, 150, 16, 28;
	local function InitWideCard(self)
		self:SetSize(CARD_WIDTH, CARD_HEIGHT)
		AddSplash(self)
		self:SetNormalFontObject(GameFontNormalLarge)
		self:SetHighlightFontObject(GameFontNormalLarge)
		self.Text:ClearAllPoints()
		self.Text:SetPoint('TOPLEFT', CARD_PADDING, -CARD_PADDING)
		if not self.Brief then
			self.Brief = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
			self.Brief:SetJustifyH('LEFT')
			self.Brief:SetJustifyV('TOP')
			self.Brief:SetSpacing(2)
			self.Brief:SetWidth(CARD_WIDTH - CARD_PADDING * 2)
			self.Brief:SetPoint('TOPLEFT', self.Text, 'BOTTOMLEFT', 0, -10)
		end
		self.Brief:SetText(self.brief)
		self.customCursorAnchor = { 'CENTER', self, 'BOTTOMRIGHT', -CARD_PADDING * 3, CARD_PADDING * 2 };
		local icon = self:AcquireTexture();
		icon:SetPoint('TOPRIGHT', -CARD_PADDING / 2, -CARD_PADDING / 2)
		icon:SetSize(CARD_ICON_SIZE, CARD_ICON_SIZE)
		icon:SetDrawLayer('ARTWORK', 3)
		return icon;
	end

	local PADDLE_EMULATION = '^emulatePADPADDLE(%d)$';
	local function GetGamepadEnvironment()
		local device = Gamepad.Active;
		local environment = device and device.Environment;
		if not environment then return device, false end;
		return device, true, environment.Console, environment.Settings;
	end

	local function GetLayoutModifiers(layout)
		local modifiers = layout.modifiers;
		return modifiers and { GamePadEmulateShift = modifiers[1]; GamePadEmulateCtrl = modifiers[2] };
	end

	local CHORD_MODIFIERS = {
		{ prefix = 'SHIFT-'; cvar = 'GamePadEmulateShift' };
		{ prefix = 'CTRL-';  cvar = 'GamePadEmulateCtrl' };
	};
	local function GetChordSlug(chord, modifiers)
		if not modifiers then
			return db.Hotkeys:GetButtonSlugForChord(chord, nil, true)
		end
		local device, slugs = Gamepad.Active, {};
		for _, modifier in ipairs(CHORD_MODIFIERS) do
			if chord:find(modifier.prefix, 1, true) then
				slugs[#slugs + 1] = db.Hotkeys:GetButtonSlug(device, modifiers[modifier.cvar], '', nil, true)
			end
		end
		slugs[#slugs + 1] = db.Hotkeys:GetButtonSlug(device, chord:match('[^-]+$'), '', nil, true)
		return table.concat(slugs)
	end

	local function GetLayoutBindingName(binding)
		local info = db.Bindings:GetCustomBindingInfo(binding)
		return info and info.name or GetBindingName(binding)
	end

	local MAX_SUMMARY_LINES = 5;
	local function GetLayoutSummary(layout)
		local entries, modifiers = {}, GetLayoutModifiers(layout);
		for chord, binding in pairs(Gamepad.Active:GetPresetBindings(layout)) do
			local name = not isActionSlot(binding) and GetLayoutBindingName(binding)
			local slug = name and name ~= binding and GetChordSlug(chord, modifiers)
			if slug then
				local _, numModifiers = chord:gsub('%-', '');
				entries[#entries + 1] = { order = numModifiers .. chord; head = slug; name = name };
			end
		end
		table.sort(entries, function(a, b) return a.order < b.order end)
		local numHidden = #entries - MAX_SUMMARY_LINES;
		for i = #entries, MAX_SUMMARY_LINES + 1, -1 do
			entries[i] = nil;
		end
		return entries, numHidden > 0 and L('and %d more', numHidden) or nil;
	end

	local function ApplyLayout(layout, keepModifiers)
		Gamepad.Active:ApplyLayout(layout, nil, keepModifiers)
		db:TriggerEvent('Config.Controls.OnBindingsImported')
	end

	local BOUND_ICON = [[Interface\AddOns\ConsolePort_Config\Assets\Controls_Bindings.png]];
	local BLANK_ICON = [[Interface\AddOns\ConsolePort_Config\Assets\Controls_Empty.png]];
	local BASIC_PAGING = L'One set of bars. Only the main bar changes, for stances, vehicles and possession.';
	local LAYOUT_CARDS = {
		Native = {
			icon  = BOUND_ICON;
			brief = L"Same buttons as the game's own gamepad mode. LT and RT hold your spell bars.";
			desc  = L'LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.';
		};
		Sets = {
			icon  = BOUND_ICON;
			brief = L'Customizable bindings for your gamepad. Every bar pages as a set.';
			desc  = L'Your bars come in three sets. Changing the bar page swaps every button to the next set.';
		};
		Legacy = {
			icon  = BOUND_ICON;
			brief = L'Customizable bindings for your gamepad. Only the main bar pages.';
			desc  = BASIC_PAGING;
		};
		Blank = {
			icon  = BLANK_ICON;
			brief = L'No buttons bound. Build your own from scratch.';
			desc  = ('%s\n\n%s'):format(L'Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.', BASIC_PAGING);
			advanced = true;
		};
	};

	local layoutRow = {
		-- Row 4: Layout
		text = L'Layout';
		desc = L.DEFAULTS_GENERAL_INFO;
		type = SchemeSelect;
		columns = 2;
	};
	for _, layout in ipairs(Gamepad:GetLayouts()) do
		local card = LAYOUT_CARDS[layout.id];
		tinsert(layoutRow, {
			text      = layout.name;
			brief     = card.brief;
			desc      = card.desc;
			advanced  = card.advanced;
			recommend = layout.recommend;
			sets      = not card.advanced;
			modifiers = GetLayoutModifiers(layout);
			values    = GenerateClosure(GetLayoutSummary, layout);
			bindings  = function() return Gamepad.Active:GetPresetBindings(layout) end;
			subscribe = { 'Config.Controls.OnBindingsImported', 'OnBarWiringChanged' };
			predicate = function()
				return Gamepad.Active:IsLayoutActive(layout)
			end;
			execute = GenerateClosure(ApplyLayout, layout, false);
			reapply = GenerateClosure(ApplyLayout, layout, true);
			init = function(self)
				InitWideCard(self):SetTexture(card.icon)
			end;
		})
	end
	tinsert(SchemeContent, layoutRow)

	local function GetSettingsCount()
		local count = 0;
		for _, field in pairs(db.Variables) do
			if ( type(field) == 'table' and field.name and not field.hide ) then
				count = count + 1;
			end
		end
		for _, cvars in pairs(db.Console) do
			for _, data in ipairs(cvars) do
				if ( data.cvar and GetCVar(data.cvar) ~= nil ) then
					count = count + 1;
				end
			end
		end
		return count;
	end

	local function FormatSettingValue(value)
		if ( value == nil or value == '' or value == 'none' ) then
			return NONE;
		elseif ( type(value) == 'boolean' ) then
			return value and VIDEO_OPTIONS_ENABLED or VIDEO_OPTIONS_DISABLED;
		end
		return value;
	end

	local function FormatConsoleValue(value)
		value = tonumber(value) or value;
		return value == 0 and VIDEO_OPTIONS_DISABLED or value == 1 and VIDEO_OPTIONS_ENABLED or value;
	end

	tinsert(SchemeContent, {
		-- Row 5: Settings
		text = SETTINGS;
		desc = L.DEFAULTS_GENERAL_INFO;
		type = SchemeSelect;
		columns = 2;
		{ -- 6.1 Import settings
			text  = L'Apply all';
			brief = L'Sets every line on the right at once.';
			note  = L'The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.';
			available = function()
				return select(2, GetGamepadEnvironment())
			end;
			title = function()
				local device = GetGamepadEnvironment();
				return device and L('For your %s', device.Name);
			end;
			desc = function()
				local _, hasEnvironment = GetGamepadEnvironment();
				local count = GetSettingsCount();
				return hasEnvironment
					and L('ConsolePort has %d settings. Only these differ from the defaults on your gamepad.', count)
					or  L('ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.', count);
			end;
			values = function()
				local _, hasEnvironment, console, settings = GetGamepadEnvironment();
				if not hasEnvironment then return end;
				local values, paddles = {}, {};
				values[1] = { was = DEFAULT; value = RECOMMENDED; caption = true };
				for varID, value in env.table.spairs(console or {}) do
					local metadata, head = db.Console:GetMetadata(varID);
					if metadata then
						values[#values + 1] = { head = L[head]; name = L[metadata.name];
							was   = FormatConsoleValue(GetCVarDefault(varID));
							value = FormatConsoleValue(value) };
					end
				end
				for varID, value in env.table.spairs(settings or {}) do
					local metadata = db.Variables[varID];
					local paddle = tonumber(varID:match(PADDLE_EMULATION))
					if paddle and metadata then
						paddles[#paddles + 1] = { index = paddle; value = value; head = L[metadata.head];
							was = FormatSettingValue(metadata[DP]:Get()) };
					elseif metadata then
						values[#values + 1] = { head = L[metadata.head]; name = L[metadata.name];
							was   = FormatSettingValue(metadata[DP]:Get());
							value = FormatSettingValue(value) };
					end
				end
				local first, last = paddles[1], paddles[#paddles];
				if first then
					tinsert(values, {
						head  = first.head;
						name  = L('Paddles %d to %d as keys', first.index, last.index);
						was   = first.was;
						value = L('%s to %s', first.value, last.value);
					})
				end
				return values;
			end;
			predicate = function()
				local _, hasEnvironment, console, settings = GetGamepadEnvironment();
				if not hasEnvironment then return false end;
				local matchesSettings = true;
				if console then
					for varID, value in pairs(console) do
						local metadata = db.Console:GetMetadata(varID);
						if metadata and db:GetCVar(varID, value) ~= value then
							matchesSettings = false;
							break;
						end
					end
				end
				if settings then
					for varID, value in pairs(settings) do
						if value ~= db('Settings/'..varID) then
							matchesSettings = false;
							break;
						end
					end
				end
				return matchesSettings;
			end;
			execute = function(self)
				local device = GetGamepadEnvironment();
				if not device:ApplyPresetVars() then
					self:SetChecked(false)
					return CPAPI.Log(L.DEFAULTS_SETTINGS_NOTWEAK:format(device.Name):trim());
				end
				CPAPI.Log(L.DEFAULTS_SETTINGS_APPLIED:format(device.Name):trim());
				self:Update()
			end;
			init = function(self)
				local icon = InitWideCard(self)
				local _, hasEnvironment = GetGamepadEnvironment()
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Controls_Settings.png]])
				icon:SetDesaturated(not hasEnvironment)
			end;
		};
	})
end -- SchemeContent

---------------------------------------------------------------
local Continue = {};
---------------------------------------------------------------

function Continue:OnClick()
	self:SetChecked(false)
	self:GetParent():Advance()
end

function Continue:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	self:GetParent():OnContinueFocus(true)
end

function Continue:OnLeave()
	CPCardSmallMixin.OnLeave(self)
	self:GetParent():OnContinueFocus(false)
end

---------------------------------------------------------------
local Controls = {};
---------------------------------------------------------------
local TutorialIncomplete = env.TutorialPredicate('ControlScheme');
local ROW_HEIGHT, ROW_GAP, ROW_GAP_SINGLE, INFO_OFFSET, INFO_GAP = 166, -20, 8, -57, 28;
local COLUMN_LEFT, CARD_ROW_ADVANCE = 36, 158;
local function isAvailable(data)
	return not data.available or data.available()
end

local PAGING_NOTE   = L'Every cable can be moved later in Settings, under Action Bar Paging.';
local PAGING_LEGEND = {
	stance  = L'The bar shows the spells of that stance or form.';
	special = L'The bar shows the buttons of the vehicle.';
	page    = L'The bar swaps to its buttons on that page.';
	other   = L'The bar shows other buttons while this holds.';
};

local function GetPageTurnHint()
	local custom, hotkeys, device = db.Bindings.Custom, db.Hotkeys, Gamepad.Active;
	local previous = ( hotkeys:GetButtonSlugForBinding(custom.PagePrevious, nil, true) );
	local forward  = ( hotkeys:GetButtonSlugForBinding(custom.PageNext, nil, true) );
	if previous and forward then
		return L('Press %s or %s to change the bar page.', previous, forward);
	end
	local hold = ( hotkeys:GetButtonSlugForBinding(custom.Shortcuts, nil, true) );
	if not hold and custom.TargetFriendly and db('shortcutsChord') then
		local friendly = ( hotkeys:GetButtonSlugForBinding(custom.TargetFriendly, nil, true) );
		local hostile  = ( hotkeys:GetButtonSlugForBinding(custom.TargetHostile, nil, true) );
		hold = friendly and hostile and ( friendly .. hostile );
	end
	previous, forward = nil, nil;
	for button, binding in pairs(device and db.Shortcuts:GetActiveSet() or {}) do
		if ( binding == custom.PagePrevious ) then
			previous = hotkeys:GetButtonSlug(device, button, '', nil, true);
		elseif ( binding == custom.PageNext ) then
			forward = hotkeys:GetButtonSlug(device, button, '', nil, true);
		end
	end
	if hold and previous and forward then
		return L('Hold %s and press %s or %s to change the bar page.', hold, previous, forward);
	end
	return L('No button changes the bar page yet. Bind %s to change it.', L.NAME_SHORTCUTS);
end

local Steps = {
	{ index = 2; rows = {}; test = true };
	{ index = 3; rows = { 4 }; layout = true;
		select = L'Use this layout';
		title  = L'Pick a starting layout';
		body   = L'This binds your buttons. Every button can be changed later.';
	};
	{ index = 3; rows = {}; paging = 4;
		select = CONTINUE;
		title  = L'How your bars change';
		body   = L'Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.';
	};
	{ index = 4; rows = { 1, 2 }; reapply = true;
		select = L'Use this preset';
		title  = L'Hold and click';
		body   = L'Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.';
	};
	{ index = 5; rows = { 3 };
		select = L'Use this style';
		title  = L'Movement';
		body   = L'Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.';
	};
	{ index = 6; rows = { 5 };
		select = L'Apply';
		title  = L'Recommended settings';
		body   = L'Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.';
	};
};

function Controls:OnLoad()
	local canvas = self:GetCanvas();
	self:SetAllPoints(canvas)

	local scrollChild = self.Browser.ScrollChild;
	self.RowInfo    = scrollChild.RowInfo;
	self.ColInfo    = scrollChild.ColInfo;
	self.buttonPool = CreateFramePool('CheckButton', scrollChild, 'CPControlSchemeButton')
	self.txPool     = CreateTexturePool(scrollChild, 'ARTWORK')

	CPAPI.Specialize(self.RowInfo,  InfoContainer)
	CPAPI.Specialize(self.ColInfo,  OptionsContainer)
	CPAPI.Specialize(self.Continue, Continue)
	self.RowInfo:Hide()

	self.Title = Guide.CreateTitle(scrollChild)
	self.Title:SetPoint('TOPLEFT', COLUMN_LEFT, -53)
	self.Body = Guide.CreateText(scrollChild, CONTENT_WIDTH)
	self.Body:SetSpacing(3)
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)
	self.Legend = Guide.CreateText(scrollChild, CONTENT_WIDTH)
	self.Legend:SetFontObject(GameFontHighlightMed2)
	self.Legend:SetJustifyH('LEFT')
	self.Legend:SetSpacing(3)
	self.Legend:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, -20)
	self.InfoAnchor = CreateFrame('Frame', nil, scrollChild)
	self.InfoAnchor:SetSize(CONTENT_WIDTH + INFO_GAP, 1)
	self.InfoAnchor:SetPoint('TOPLEFT', COLUMN_LEFT, INFO_OFFSET)

	self.Test = CreateFrame('Frame', nil, self)
	self.Test:Hide()
	CPAPI.Specialize(self.Test, env.ControlsTest)
	self.Test.OnCompleted = GenerateClosure(self.Advance, self)
	self.Test.OnBack      = GenerateClosure(self.Back, self)

	-- Position scheme buttons
	local function CalculateButtonOffset(index, numColumns)
		local col, line = (index - 1) % numColumns, math.floor((index - 1) / numColumns);
		return col * (CONTENT_WIDTH / numColumns)
			- (CONTENT_WIDTH / 2)
			+ (CONTENT_WIDTH / (2 * numColumns))
			, -10 - line * CARD_ROW_ADVANCE;
	end

	-- Set up scheme content
	self.headers = {};
	for row, dataRows in ipairs(SchemeContent) do
		local header = Guide.CreateHeader(scrollChild, CONTENT_WIDTH)
		header.Text:SetText(dataRows.text)
		self.headers[row] = header;

		local numColumns, custom = dataRows.columns or #dataRows, dataRows.custom;
		if custom then
			custom.dials, custom.controls = dataRows.dials, dataRows.controls;
			custom.pickers, custom.sets   = dataRows.pickers, dataRows.sets;
		end
		for col, data in ipairs(dataRows) do
			local button, newObj;
			if dataRows.acquire then
				button, newObj = dataRows.acquire(self)
			else
				button, newObj = self.buttonPool:Acquire()
			end
			if newObj then
				CPAPI.Specialize(button, dataRows.type)
				button.txPool = self.txPool;
			end
			data.dials, data.controls, data.pickers = dataRows.dials, dataRows.controls, dataRows.pickers;
			if ( data.sets == nil ) then
				data.sets = dataRows.sets;
			end
			button:SetData(data, row, col)
			button:SetPoint('TOP', header, 'BOTTOM', CalculateButtonOffset(col, numColumns))
			data.object = button;
		end
	end

	CPAPI.Next(function()
		scrollChild:SetMinimumWidth(self.Browser:GetWidth())
		scrollChild:SetHeightPadding(16)
		scrollChild:Layout()
	end)
end

function Controls:SetStep(step)
	self.step, self.infoRow = step, nil;
	local info = Steps[step];
	local isSingleRow = ( #info.rows == 1 );
	local shown, topOffset = {}, isSingleRow and ROW_GAP_SINGLE or ROW_GAP;
	for _, row in ipairs(info.rows) do
		shown[row] = topOffset;
		topOffset = topOffset - ROW_HEIGHT;
	end
	for row, dataRows in ipairs(SchemeContent) do
		local header, offset = self.headers[row], shown[row];
		header:SetShown(offset ~= nil)
		header:SetAlpha(isSingleRow and 0 or 1)
		if offset then
			header:ClearAllPoints()
			header:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, offset)
		end
		for _, data in ipairs(dataRows) do
			data.object:SetShown(offset ~= nil and isAvailable(data))
		end
	end
	local isTest = info.test or false;
	Guide:SetStep(info.index)
	self.Browser:SetShown(not isTest)
	self.Test:SetShown(isTest)
	self.Continue:SetShown(not isTest)
	if isTest then return end;

	self.Title:SetText(info.title)
	self.Body:SetText(info.body)
	self.Legend:SetShown(info.paging ~= nil)
	Guide:SetHints('PAD1', info.select or L'Select', 'PAD2', L'Back')
	Guide:SetBack(self.Back, self)
	Guide:AnchorToFooter(self.Continue)
	self.ColInfo:Hide()
	self.Browser.ScrollChild:Layout()
	if info.paging then
		return self:ShowPaging(info)
	end
	Guide.FocusNode(self:GetRowFocus(info.rows[1]))
	for _, data in ipairs(SchemeContent[info.rows[1]]) do
		if not isAvailable(data) then
			self.ColInfo:SetData(data, self.InfoAnchor, true)
		end
	end
end

---------------------------------------------------------------
-- @param info : step that draws the wiring of the layout in effect
function Controls:ShowPaging(info)
	local chosen = self:GetChosen(info.paging)
	self.ColInfo:SetData({
		wiring = true;
		text   = chosen and chosen.text or CUSTOM;
		desc   = L'Your bars on the left, what they change to on the right.';
	}, self.InfoAnchor, true)
	local lines = {};
	for _, entry in ipairs(self.ColInfo.Wiring:GetLegend()) do
		local isPage = ( entry.kind == 'page' );
		lines[#lines + 1] = ('%s  %s'):format(
			entry.color:WrapTextInColorCode(isPage and L'Bar page' or entry.name),
			isPage and ('%s %s'):format(PAGING_LEGEND.page, GetPageTurnHint()) or PAGING_LEGEND[entry.kind]);
	end
	lines[#lines + 1] = GRAY_FONT_COLOR:WrapTextInColorCode(PAGING_NOTE);
	self.Legend:SetText(table.concat(lines, '\n\n'))
	Guide.FocusNode(self.Continue)
end

function Controls:GetRowFocus(row)
	local recommended, first;
	for _, data in ipairs(SchemeContent[row]) do
		if isAvailable(data) then
			if data.predicate and data.predicate() then
				return data.object;
			end
			recommended = recommended or data.recommend and data.object;
			first = first or data.object;
		end
	end
	return recommended or first or self.Continue;
end

---------------------------------------------------------------
-- @return chosen : card of the row whose choice is in effect
-- @return custom : data of the row for settings that match no card
function Controls:GetChosen(row)
	local dataRows = SchemeContent[row];
	for _, data in ipairs(dataRows) do
		if isAvailable(data) and data.predicate and data.predicate() then
			return data.object, dataRows.custom;
		end
	end
	return nil, dataRows.custom;
end

---------------------------------------------------------------
-- @param data : card in focus, nil for the continue button
function Controls:UpdateHints(data)
	local info = Steps[self.step];
	local isChosen = data and not data.editor and data.predicate and data.predicate();
	Guide:SetHints('PAD1', ( not data or isChosen ) and CONTINUE or info.select or L'Select', 'PAD2', L'Back')
end

function Controls:OnPicked(button, wasChosen)
	if not wasChosen then
		self:UpdateHints(button)
		return self.ColInfo:SetData(button, self.InfoAnchor, true)
	end
	local rows = Steps[self.step].rows;
	local nextRow = rows[tIndexOf(rows, button.row) + 1];
	if nextRow then
		return Guide.FocusNode(self:GetRowFocus(nextRow))
	end
	self:Advance()
end

function Controls:OnContinueFocus(hasFocus)
	local info = Steps[self.step];
	if info.test then return end;
	if not hasFocus then
		return Guide:SetHints('PAD1', info.select or L'Select', 'PAD2', L'Back')
	end
	self:UpdateHints(nil)
	local row = info.rows[1];
	if not row then return end;
	local chosen, custom = self:GetChosen(row)
	local data = chosen or custom or self:GetRowFocus(row);
	if ( data ~= self.Continue ) then
		self.ColInfo:SetData(data, self.InfoAnchor, true)
	end
end

function Controls:ShowEffective()
	local rows = Steps[self.step].rows;
	local row  = tContains(rows, self.infoRow) and self.infoRow or rows[1];
	if self.focusCard or not row then return end;
	local chosen, custom = self:GetChosen(row)
	if custom then
		self.ColInfo:SetEffective(chosen or custom)
	end
end

function Controls:Back()
	if ( self.step > 1 ) then
		return self:SetStep(self.step - 1)
	end
	Guide:StepContent(-1)
end

function Controls:ApplyUntouched()
	if not TutorialIncomplete() then return end;
	for _, row in ipairs(Steps[self.step].rows) do
		local dataRows = SchemeContent[row];
		local touched, recommended = dataRows.untouched and not dataRows.untouched() or false;
		for _, data in ipairs(dataRows) do
			touched = touched or data.predicate and data.predicate();
			recommended = recommended or data.recommend and data.execute and isAvailable(data) and data;
		end
		if recommended and not touched then
			recommended.execute(recommended.object)
		end
	end
end

function Controls:TrackLayout()
	local info = Steps[self.step];
	if info.layout then
		self.layout = nil;
		for _, data in ipairs(SchemeContent[info.rows[1]]) do
			if data.predicate() then
				self.layout = data;
			end
		end
	elseif info.reapply and self.layout and not self.layout.predicate() then
		(self.layout.reapply or self.layout.execute)(self.layout.object)
	end
end

function Controls:Advance()
	self:ApplyUntouched()
	self:TrackLayout()
	if Steps[self.step + 1] then
		return self:SetStep(self.step + 1)
	end
	CPAPI.SetTutorialComplete('ControlScheme')
	Guide:StepContent(1)
end

function Controls:OnShow()
	env:RegisterCallback('Controls.ShowInformation', self.ShowInformation, self)
	env:RegisterCallback('Controls.OnPicked', self.OnPicked, self)
	env:RegisterCallback('Controls.OnDialsChanged', self.ShowEffective, self)
	for _, picker in ipairs(PICKERS) do
		db:RegisterCallback(picker.cvar, self.ShowEffective, self)
	end
	self:SetStep(Guide.contentStep or 1)
end

function Controls:OnHide()
	env:UnregisterCallback('Controls.ShowInformation', self)
	env:UnregisterCallback('Controls.OnPicked', self)
	env:UnregisterCallback('Controls.OnDialsChanged', self)
	for _, picker in ipairs(PICKERS) do
		db:UnregisterCallback(picker.cvar, self)
	end
end

function Controls:ShowInformation(shouldShow, row, col)
	if not tContains(Steps[self.step].rows, row) then return end;
	local rowInfo = SchemeContent[row];
	local colInfo = rowInfo and rowInfo[col];
	self.focusCard = shouldShow and colInfo or nil;
	if shouldShow then
		self.infoRow = row;
		self:UpdateHints(colInfo)
	end
	self.ColInfo:SetData(colInfo, self.InfoAnchor, shouldShow)
	if not shouldShow then
		Guide:SetHints('PAD1', L'Select', 'PAD2', L'Back')
		self:ShowEffective()
	end
end

---------------------------------------------------------------
do -- Add controls to guide content
---------------------------------------------------------------
	local HasActiveDevice = env.HasActiveDevice();

	local function ShowControlsPredicate()
		return not HasActiveDevice() or TutorialIncomplete();
	end

	local function Initialize(canvas, GetCanvas)
		if not canvas.Controls then
			canvas.Controls = CreateFrame('Frame', nil, canvas, 'CPControlsPanel')
			canvas.Controls.GetCanvas = GetCanvas;
			CPAPI.SpecializeOnce(canvas.Controls, Controls)
		end
		canvas.Controls:Show()
	end

	local function Reset(canvas)
		if not canvas.Controls then return end;
		canvas.Controls:Hide()
	end

	local function OnDefaults()
		for _, dataRows in ipairs(SchemeContent) do
			for _, data in ipairs(dataRows) do
				if data.recommend and data.execute then
					data.execute(data.object)
				end
			end
		end
	end

	local steps = {};
	for i, info in ipairs(Steps) do
		steps[i] = info.index;
	end

	Guide:AddContent('Controls', steps,
		ShowControlsPredicate, Initialize, Reset, HasActiveDevice, OnDefaults)
end