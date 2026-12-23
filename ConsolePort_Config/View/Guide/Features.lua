local env, db, _, L = CPAPI.GetEnv(...);
local Guide, Modules = env:GetContextPanel(), db.Modules;
local TUTORIAL_ID = 'ModuleSelection';
local PRESET_BUTTON_HEIGHT = 30;
local ROW_WIDTH, ROW_HEIGHT, ROW_SPACING = 455, 50, 8;
local COLUMN_LEFT, TEXT_WIDTH, LIST_OFFSET = 36, 455, -24;
local DETAIL_GAP, DETAIL_WIDTH, DETAIL_SPACING = 52, 679, 14;
local ENTRY_HEAD_WIDTH, ENTRY_IMAGE_SIZE, ENTRY_SPACING, ENTRY_PADDING, ENTRY_GUTTER = 130, 96, 6, 8, 48;
local PICTURE_WIDTH, PICTURE_HEIGHT, PICTURE_GAP, PICTURE_BORDER = 400, 200, 20, 1;
local TIP_HEAD_WIDTH, TIP_NAME_WIDTH, TIP_SPACING, TIP_MIN_HEIGHT = 124, 112, 8, 22;
local PICTURE = [[Interface\AddOns\ConsolePort_Config\Assets\Feature_%s]];
local Custom = db.Bindings.Custom;

local function GetChordSlug(chord)
	return chord and ( db.Hotkeys:GetButtonSlugForChord(chord, false, true) ) or '';
end

local function GetSettingSlug(variable)
	return GetChordSlug(db(variable))
end

local function GetModifierSlug(modifier)
	return GetChordSlug(modifier and db('Gamepad/Index/Modifier/Key/' .. modifier))
end

local function GetPadSlug(variable)
	local modifier = variable and db(variable)
	local prefix   = modifier and ( modifier .. '-' ) or '';
	if variable and not modifier then return '' end;
	return GetChordSlug(prefix .. 'PADDUP') .. GetChordSlug('PADDDOWN')
end

local CONTEXT = GenerateClosure(GetSettingSlug, 'UICursorSpecial');
local FEATURES = {
	Bar = {
		picture = 'BarCluster';
		looks   = { Default = 'BarCluster'; CrossbarMinimal = 'BarCrossbarMinimal'; CrossbarTriple = 'BarCrossbarTriple' };
		tips    = {
			{	name = L'Hold buttons';
				text = L'Hold one and the bar shows the spells of that set.';
				slug = function() return GetModifierSlug('SHIFT') .. GetModifierSlug('CTRL') end;
			};
			{	name = L'Place a spell';
				text = L'Press it with the cursor on a spell or item, then choose Place on action bar.';
				slug = CONTEXT;
			};
		};
	};
	Menu = {
		picture = 'Menu';
		entries = { 'TOGGLEGAMEMENU', Custom.MenuRing };
		tips    = {
			{	name = L'Open a menu';
				text = L'Press it with the cursor on an item or spell to see what you can do with it.';
				slug = CONTEXT;
			};
		};
	};
	Rings = {
		picture = 'Rings';
		entries = { Custom.UtilityRing, Custom.PetRing };
		tips    = {
			{	name = L'Open';
				text = L'Hold the button of a ring to show it.';
				slug = function() return ( db.Hotkeys:GetButtonSlugForBinding(Custom.UtilityRing, false, true) ) or '' end;
			};
			{	name = L'Choose';
				text = L'Tilt the stick toward a slot, then release the button to use it.';
			};
			{	name = L'Add';
				text = L'Press it with the cursor on an item or spell to put it on a ring.';
				slug = CONTEXT;
			};
		};
	};
	Target = {
		entries = { Custom.EasyMotion, Custom.RaidCursorToggle, Custom.TargetRing };
	};
	Cursor = {
		picture = 'Cursor';
		label   = L'Buttons';
		tips    = {
			{	name = L'Move';
				text = L'Steps between the buttons of every open window. The cursor appears when a window opens.';
				slug = function()
					return GetChordSlug('PADDLEFT') .. GetChordSlug('PADDUP') .. GetChordSlug('PADDDOWN') .. GetChordSlug('PADDRIGHT')
				end;
			};
			{	name = L'Click';
				text = L'The main action of what the cursor is on.';
				slug = GenerateClosure(GetSettingSlug, 'UICursorLeftClick');
			};
			{	name = L'Right click';
				text = L'The second action, such as using an item.';
				slug = GenerateClosure(GetSettingSlug, 'UICursorRightClick');
			};
			{	name = L'Context';
				text = L'Opens the menu of an item or spell.';
				slug = CONTEXT;
			};
			{	name = L'Back';
				text = L'Closes the menu or window.';
				slug = GenerateClosure(GetSettingSlug, 'UICursorCancel');
			};
			{	name = L'Scroll';
				text = function() return L('Hold %s and press up or down to scroll a list.', GetModifierSlug(db('UImodifierCommands'))) end;
				slug = GenerateClosure(GetPadSlug, 'UImodifierCommands');
			};
			{	name = L'Nudge';
				text = function() return L('Hold %s and use the d-pad to shift the pointer slightly.', GetModifierSlug(db('UImodifierNudge'))) end;
				slug = GenerateClosure(GetPadSlug, 'UImodifierNudge');
			};
		};
	};
	World = {
		picture = 'World';
		entries = { Custom.QuickMenu };
		tips    = {
			{	name = L'Quick menu';
				text = L'Pings, your buffs, loot rolls and items, on one button.';
			};
			{	name = L'Loot';
				text = L'A loot window you step through with the d-pad.';
			};
			{	name = L'New abilities';
				text = L'A short briefing when you learn an ability.';
			};
		};
	};
	Keyboard = {
		picture = 'Keyboard';
		tips    = {
			{	name = L'Radial';
				text = L'Type with the sticks and the face buttons.';
			};
			{	name = L'Grid';
				text = L'A classic keyboard. The d-pad moves between keys.';
			};
			{	name = L'Suggestions';
				text = L'Words appear as you type. Pick one to finish the word.';
			};
		};
	};
};

---------------------------------------------------------------
local Row = {};
---------------------------------------------------------------

local function getStateText(entry, installed, enabled)
	return
		(not installed and GRAY_FONT_COLOR:WrapTextInColorCode(L'Not installed')) or
		(enabled and GREEN_FONT_COLOR:WrapTextInColorCode(L'On')) or
		(Modules:IsPendingReload(entry) and ORANGE_FONT_COLOR:WrapTextInColorCode(L'Off after reload')) or
		GRAY_FONT_COLOR:WrapTextInColorCode(L'Off');
end

function Row:OnLoad()
	self.InnerContent.Selected:SwapAtlas('glues-characterselect-card-glow')
	self.InnerContent.SelectedHighlight:SwapAtlas('glues-characterselect-card-glow')
	self:SetScript('OnShow', self.Update)
end

function Row:SetModule(entry)
	self.entry = entry;
	self.Name:SetText((Modules:GetInfo(entry)))
	self:Update()
end

function Row:Update()
	local installed = Modules:IsInstalled(self.entry);
	local enabled   = installed and Modules:IsEnabled(self.entry);
	self:SetEnabled(installed)
	self:SetChecked(enabled)
	self:OnButtonStateChanged()
	self.State:SetText(getStateText(self.entry, installed, enabled))
end

function Row:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	Guide:SetHints('PAD1', L'Turn on or off', 'PAD2', L'Back')
	env:TriggerEvent('Features.OnFocus', self)
end

function Row:OnClick()
	Modules:SetEnabled(self.entry, self:GetChecked(), true)
	self:Update()
	env:TriggerEvent('Features.OnFocus', self)
end

---------------------------------------------------------------
local Detail = {};
---------------------------------------------------------------

function Detail:OnLoad()
	self:SetSize(DETAIL_WIDTH, 1)
	self.Name = Guide.CreateTitle(self)
	self.Name:SetPoint('TOPLEFT')
	self.State = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightLarge')
	self.State:SetPoint('LEFT', self.Name, 'RIGHT', 16, 0)
	self.Top = CreateFrame('Frame', nil, self)
	self.Top:SetPoint('TOPLEFT', self.Name, 'BOTTOMLEFT', 0, -DETAIL_SPACING)
	self.Top:SetWidth(DETAIL_WIDTH)
	self.Desc = Guide.CreateText(self, DETAIL_WIDTH)
	self.Desc:SetPoint('TOPLEFT', self.Top, 'TOPLEFT')
	self.PictureBorder = self:CreateTexture(nil, 'BACKGROUND')
	self.PictureBorder:SetColorTexture(1, 1, 1, 0.25)
	self.PictureBorder:SetSize(PICTURE_WIDTH + PICTURE_BORDER * 2, PICTURE_HEIGHT + PICTURE_BORDER * 2)
	self.PictureBorder:SetPoint('TOPRIGHT', self.Top, 'TOPRIGHT')
	self.Picture = self:CreateTexture(nil, 'ARTWORK')
	self.Picture:SetSize(PICTURE_WIDTH, PICTURE_HEIGHT)
	self.Picture:SetPoint('CENTER', self.PictureBorder)
	self.Caption = self:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightOutline')
	self.Caption:SetPoint('BOTTOMLEFT', self.Picture, 'BOTTOMLEFT', 8, 6)
	self.PresetLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.PresetLabel:SetPoint('TOPLEFT', self.Desc, 'BOTTOMLEFT', 0, -DETAIL_SPACING)
	self.PresetLabel:SetText(L'Look')
	self.TipLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.TipLabel:SetPoint('TOPLEFT', self.Top, 'BOTTOMLEFT', 0, -DETAIL_SPACING * 1.5)
	self.EntryLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.EntryLabel:SetText(L'Bound to')
	self.presets, self.entries, self.tips = {}, {}, {};
end

---------------------------------------------------------------
local Tip = {};
---------------------------------------------------------------

function Tip:OnLoad()
	local textWidth = DETAIL_WIDTH - TIP_HEAD_WIDTH - TIP_NAME_WIDTH;
	self.Head = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableMed2')
	self.Head:SetPoint('TOPLEFT')
	self.Head:SetWidth(TIP_HEAD_WIDTH)
	self.Head:SetJustifyH('LEFT')
	self.Name = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
	self.Name:SetPoint('TOPLEFT', TIP_HEAD_WIDTH, 0)
	self.Name:SetWidth(TIP_NAME_WIDTH)
	self.Name:SetJustifyH('LEFT')
	self.Text = Guide.CreateText(self, textWidth)
	self.Text:SetFontObject(GameFontHighlightMed2)
	self.Text:SetTextColor(LIGHTGRAY_FONT_COLOR:GetRGB())
	self.Text:SetPoint('TOPLEFT', TIP_HEAD_WIDTH + TIP_NAME_WIDTH, 0)
end

-- @param headWidth : width of the glyph column, 0 when no tip of the list has glyphs
function Tip:SetTip(tip, headWidth)
	self.Head:SetText(tip.slug and tip.slug() or '')
	self.Name:SetPoint('TOPLEFT', headWidth, 0)
	self.Text:SetPoint('TOPLEFT', headWidth + TIP_NAME_WIDTH, 0)
	self.Text:SetWidth(DETAIL_WIDTH - headWidth - TIP_NAME_WIDTH)
	self.Name:SetText(tip.name)
	self.Text:SetText(type(tip.text) == 'function' and tip.text() or tip.text)
	self:SetSize(DETAIL_WIDTH, math.max(TIP_MIN_HEIGHT, self.Name:GetStringHeight(), self.Text:GetStringHeight()))
end

function Detail:AcquireTip(index)
	local tip = self.tips[index];
	if not tip then
		tip = CreateFrame('Frame', nil, self)
		CPAPI.Specialize(tip, Tip)
		self.tips[index] = tip;
	end
	return tip;
end

-- @return anchor : the last tip, or the top block without tips
function Detail:SetTips(tips, label)
	local anchor, offset, headWidth = self.TipLabel, -TIP_SPACING, 0;
	for _, data in ipairs(tips) do
		headWidth = data.slug and TIP_HEAD_WIDTH or headWidth;
	end
	for i, data in ipairs(tips) do
		local tip = self:AcquireTip(i)
		tip:SetTip(data, headWidth)
		tip:ClearAllPoints()
		tip:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, offset)
		tip:Show()
		anchor = tip;
	end
	for i = #tips + 1, #self.tips do
		self.tips[i]:Hide()
	end
	self.TipLabel:SetShown(#tips > 0)
	self.TipLabel:SetText(label or L'How it works')
	return #tips > 0 and anchor or self.Top;
end

function Detail:SetPicture(picture, caption)
	self.Picture:SetShown(picture ~= nil)
	self.PictureBorder:SetShown(picture ~= nil)
	self.Picture:SetTexture(picture and PICTURE:format(picture))
	self.Caption:SetText(picture and caption or '')
end

local function getFirstParagraph(text)
	if not text then return '' end;
	text = strtrim(CPAPI.FormatLongText(text))
	return text:match('^(.-)\n\n') or text;
end

---------------------------------------------------------------
local Entry = {};
---------------------------------------------------------------

function Entry:OnLoad()
	self.Hilite = self:CreateTexture(nil, 'BACKGROUND')
	self.Hilite:SetAllPoints()
	self.Hilite:SetColorTexture(1, 1, 1, 0.06)
	self.Hilite:Hide()
	self.Head = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableMed2')
	self.Head:SetPoint('TOPLEFT', ENTRY_PADDING, -ENTRY_PADDING)
	self.Head:SetWidth(ENTRY_HEAD_WIDTH)
	self.Head:SetJustifyH('LEFT')
	self.Name = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightLarge')
	self.Name:SetPoint('TOPLEFT', ENTRY_PADDING + ENTRY_HEAD_WIDTH, -ENTRY_PADDING)
	self.Text = Guide.CreateText(self, 1)
	self.Text:SetFontObject(GameFontHighlightMed2)
	self.Text:SetTextColor(LIGHTGRAY_FONT_COLOR:GetRGB())
	self.Text:SetPoint('TOPLEFT', self.Name, 'BOTTOMLEFT', 0, -6)
	self.Image = self:CreateTexture(nil, 'ARTWORK')
	self.Image:SetSize(ENTRY_IMAGE_SIZE, ENTRY_IMAGE_SIZE)
	self.Image:SetPoint('TOPRIGHT', -ENTRY_PADDING, -ENTRY_PADDING)
	self.customCursorAnchor = { 'CENTER', self, 'TOPRIGHT', -ENTRY_GUTTER / 2, -ENTRY_PADDING * 3 };
end

function Entry:SetBinding(binding)
	local info  = db.Bindings:GetCustomBindingInfo(binding) or {};
	local slug  = db.Hotkeys:GetButtonSlugForBinding(binding, false, true)
	local image = info.image;
	self.binding = binding;
	self.Head:SetText(slug and slug ~= '' and slug or L'Not bound')
	self.Name:SetText(env:GetBindingName(binding))
	self.Text:SetWidth(DETAIL_WIDTH - ENTRY_HEAD_WIDTH - ENTRY_PADDING * 2
		- (image and ENTRY_IMAGE_SIZE + ENTRY_PADDING or ENTRY_GUTTER))
	self.Text:SetText(getFirstParagraph(info.desc))
	self.Image:SetShown(image ~= nil)
	self.Image:SetTexture(image and image.file)
	self:SetSize(DETAIL_WIDTH, ENTRY_PADDING * 2 + math.max(
		self.Name:GetStringHeight() + 6 + self.Text:GetStringHeight(),
		image and ENTRY_IMAGE_SIZE or 0))
end

function Entry:OnEnter()
	self.Hilite:Show()
	Guide:SetHints('PAD1', L'Set button', 'PAD2', L'Back')
end

function Entry:OnLeave()
	self.Hilite:Hide()
end

function Entry:OnClick()
	env:TriggerEvent('OnBindingClicked', self.binding, false, false, self)
end

function Detail:AcquireEntry(index)
	local entry = self.entries[index];
	if not entry then
		entry = CreateFrame('Button', nil, self)
		CPAPI.Specialize(entry, Entry)
		self.entries[index] = entry;
	end
	return entry;
end

-- @return anchor : the last entry, or nil without entries
function Detail:SetEntries(bindings)
	local anchor, offset = self.EntryLabel, -4;
	for i, binding in ipairs(bindings) do
		local entry = self:AcquireEntry(i)
		entry:SetBinding(binding)
		entry:ClearAllPoints()
		entry:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', i == 1 and -ENTRY_PADDING or 0, offset)
		entry:Show()
		anchor, offset = entry, -ENTRY_SPACING;
	end
	for i = #bindings + 1, #self.entries do
		self.entries[i]:Hide()
	end
	self.EntryLabel:SetShown(#bindings > 0)
end

function Detail:SetRow(row)
	self.row = row;
	local entry = row.entry;
	local name, desc = Modules:GetInfo(entry)
	local installed  = Modules:IsInstalled(entry);
	local enabled    = installed and Modules:IsEnabled(entry);
	local feature    = FEATURES[entry.id] or {};
	self.Name:SetText(name)
	self.State:SetText(getStateText(entry, installed, enabled))
	self.Desc:SetWidth(feature.picture and DETAIL_WIDTH - PICTURE_WIDTH - PICTURE_GAP or DETAIL_WIDTH)
	self.Desc:SetText(desc)

	local presets = entry.presets or {};
	local current = entry.presets and self:GetCurrentPresetName()
	self.looks, self.look = feature.looks, nil;
	for i, preset in ipairs(presets) do
		local button = self:AcquirePreset(i)
		button.preset = preset;
		button.Text:SetText(L(preset.name))
		button:SetEnabled(enabled)
		button:SetChecked(preset.name == current)
		button:Show()
		if ( preset.name == current ) then
			self.look = preset;
		end
	end
	for i = #presets + 1, #self.presets do
		self.presets[i]:Hide()
	end
	self.PresetLabel:SetShown(#presets > 0)
	self.picture = feature.picture;
	self:ShowLook(nil)

	local leftHeight = self.Desc:GetStringHeight() + ( #presets > 0 and
		DETAIL_SPACING + self.PresetLabel:GetStringHeight() + 8 + #presets * PRESET_BUTTON_HEIGHT or 0 );
	self.Top:SetHeight(math.max(leftHeight, feature.picture and PICTURE_HEIGHT + PICTURE_BORDER * 2 or 0))

	local anchor = self:SetTips(feature.tips or {}, feature.label)
	self.EntryLabel:ClearAllPoints()
	self.EntryLabel:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, -DETAIL_SPACING * 1.5)
	self:SetEntries(installed and feature.entries or {})
end

-- @param preset : the look in focus, nil for the look in use
function Detail:ShowLook(preset)
	local look = preset or self.look;
	local picture = self.looks and look and self.looks[look.id] or self.picture;
	self:SetPicture(picture, self.looks and look and L(look.name) or nil)
end

function Detail:OnPresetEnter(button)
	self:ShowLook(button.preset)
	Guide:SetHints('PAD1', L'Use this look', 'PAD2', L'Back')
end

function Detail:AcquirePreset(index)
	local button = self.presets[index];
	if not button then
		button = CreateFrame('CheckButton', nil, self, 'CPCheckButtonTemplate')
		button:SetPoint('TOPLEFT', self.PresetLabel, 'BOTTOMLEFT', 0, -8 - (index - 1) * PRESET_BUTTON_HEIGHT)
		button.Text:SetFontObject(GameFontHighlightMed2)
		button:SetScript('OnClick', GenerateClosure(self.OnPresetClicked, self, button))
		button.customCursorAnchor = { 'CENTER', button, 'LEFT', DETAIL_WIDTH - PICTURE_WIDTH - PICTURE_GAP * 4, 0 };
		button:HookScript('OnEnter', GenerateClosure(self.OnPresetEnter, self, button))
		button:HookScript('OnLeave', GenerateClosure(self.ShowLook, self, nil))
		self.presets[index] = button;
	end
	return button;
end

function Detail:Refresh()
	if self.row then
		self.row:Update()
		self:SetRow(self.row)
	end
end

function Detail:GetModuleEnv()
	local entry = self.row.entry;
	if Modules:IsLoaded(entry) then
		return LibStub('RelaTable')(entry.addon)
	end
end

function Detail:GetCurrentPresetName()
	local module = self:GetModuleEnv()
	return module and module('Layout/name')
end

function Detail:OnPresetClicked(button)
	self:Refresh()
	CPAPI.Popup('ConsolePort_Features_Preset', {
		text      = L('Switch the action bar layout to %s? Your current layout will be replaced.', L(button.preset.name));
		button1   = YES;
		button2   = CANCEL;
		timeout   = 0;
		showAlert = 1;
		OnAccept  = function(_, data)
			data.detail:ApplyPreset(data.preset)
		end;
	}, nil, nil, { detail = self, preset = button.preset })
end

function Detail:ApplyPreset(preset)
	local entry = self.row.entry;
	Modules:SetEnabled(entry, true)
	db:RunSafe(function()
		if not Modules:Load(entry) then return end;
		local module = self:GetModuleEnv()
		local layout = module and module.Presets[preset.id];
		if layout then
			module:ApplyPreset(layout)
		end
		self:Refresh()
	end)
end

---------------------------------------------------------------
local Continue = {};
---------------------------------------------------------------

function Continue:OnClick()
	self:SetChecked(false)
	CPAPI.SetTutorialComplete(TUTORIAL_ID)
	Guide:StepContent(1)
	local pending = Modules:GetPendingReload()
	if ( #pending > 0 ) then
		Modules:PromptReload(pending)
	end
end

function Continue:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	Guide:SetHints('PAD1', CONTINUE, 'PAD2', L'Back')
end

---------------------------------------------------------------
local Features = {};
---------------------------------------------------------------

function Features:OnLoad()
	self:SetAllPoints(self:GetCanvas())
	CPAPI.SpecializeOnce(self.Continue, Continue)

	local scrollChild = self.Browser.ScrollChild;
	self.Title = Guide.CreateTitle(scrollChild, L'Choose your features')
	self.Title:SetPoint('TOPLEFT', COLUMN_LEFT, -53)
	self.Body = Guide.CreateText(scrollChild, TEXT_WIDTH)
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)
	self.Body:SetText(L'Turn off the features you do not want. Each one can be changed later in Settings.')

	local index = 0;
	for _, entry in Modules:Enumerate() do
		if not entry.hide then
			local row = CreateFrame('CheckButton', nil, scrollChild, 'CPFeatureRowTemplate')
			row:SetSize(ROW_WIDTH, ROW_HEIGHT)
			row:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, LIST_OFFSET - index * (ROW_HEIGHT + ROW_SPACING))
			CPAPI.Specialize(row, Row)
			row:SetModule(entry)
			self.firstRow = self.firstRow or row;
			index = index + 1;
		end
	end

	self.Detail = CreateFrame('Frame', nil, scrollChild)
	self.Detail:SetPoint('TOPLEFT', self.Title, 'TOPLEFT', ROW_WIDTH + DETAIL_GAP, 0)
	CPAPI.Specialize(self.Detail, Detail)
	CPAPI.Start(self)
end

function Features:OnShow()
	local scrollChild = self.Browser.ScrollChild;
	scrollChild:SetMinimumWidth(self.Browser:GetWidth())
	scrollChild:Layout()
	env:RegisterCallback('Features.OnFocus', self.Detail.SetRow, self.Detail)
	env:RegisterCallback('OnBindingChanged', self.Detail.Refresh, self.Detail)
	self.Detail:SetRow(self.firstRow)
	Guide:SetStep(7)
	Guide:SetHints('PAD1', L'Turn on or off', 'PAD2', L'Back')
	Guide:SetBack(self.Back, self)
	Guide:AnchorToFooter(self.Continue)
	Guide.FocusNode(self.firstRow)
end

function Features:OnHide()
	env:UnregisterCallback('Features.OnFocus', self.Detail)
	env:UnregisterCallback('OnBindingChanged', self.Detail)
end

function Features:Back()
	Guide:StepContent(-1)
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
do local TutorialIncomplete, HasActiveDevice = env.TutorialPredicate(TUTORIAL_ID), env.HasActiveDevice();

	local function ShowFeaturesPredicate()
		return HasActiveDevice() and TutorialIncomplete();
	end

	Guide:AddContent('Features', { 7 }, ShowFeaturesPredicate,
	function(canvas, GetCanvas)
		if not canvas.Features then
			canvas.Features = CreateFrame('Frame', nil, canvas, 'CPFeaturesPanel')
			canvas.Features.GetCanvas = GetCanvas;
			CPAPI.SpecializeOnce(canvas.Features, Features)
		end
		canvas.Features:Show()
	end, function(canvas)
		if not canvas.Features then return end;
		canvas.Features:Hide()
	end, HasActiveDevice)
end
