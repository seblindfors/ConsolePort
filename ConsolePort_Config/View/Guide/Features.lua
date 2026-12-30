local env, db, _, L = CPAPI.GetEnv(...);
local Guide, Modules = env:GetContextPanel(), db.Modules;
local PRESET_BUTTON_HEIGHT = 30;
local ROW_WIDTH, ROW_HEIGHT, ROW_SPACING = 455, 50, 8;
local LIST_OFFSET, DETAIL_WIDTH, DETAIL_SPACING = -24, 679, 14;
local ENTRY_HEAD_WIDTH, ENTRY_IMAGE_SIZE, ENTRY_SPACING, ENTRY_PADDING, ENTRY_GUTTER = 130, 96, 6, 8, 48;
local PICTURE_WIDTH, PICTURE_HEIGHT, PICTURE_GAP, PICTURE_BORDER = 400, 200, 20, 1;
local TIP_HEAD_WIDTH, TIP_NAME_WIDTH, TIP_SPACING = 124, 112, 8;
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
	if variable and GetModifierSlug(modifier) == '' then return '' end;
	return GetChordSlug(prefix .. 'PADDUP') .. GetChordSlug('PADDDOWN')
end

-- @return shown : the tips whose button exists
local function GetShownTips(tips)
	local shown = {};
	for _, tip in ipairs(tips) do
		if ( not tip.slug or tip.slug() ~= '' ) then
			shown[#shown + 1] = tip;
		end
	end
	return shown;
end

local CONTEXT = GenerateClosure(GetSettingSlug, 'UICursorSpecial');
local FEATURES = {
	Bar = {
		scene   = 'BarCluster';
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
		scene   = 'Menu';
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
	Cursor = {
		scene   = 'Cursor';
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
		scene   = 'World';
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
		scene   = 'Keyboard';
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
	Guide:SetHints(Guide:GetClickButton(), L'Turn on or off', 'PAD2', L'Back')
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
	self.Scene = env.Replica.CreateCanvas(self, PICTURE_WIDTH, PICTURE_HEIGHT)
	self.Scene:SetPoint('CENTER', self.PictureBorder)
	self.SceneFill = self:CreateTexture(nil, 'BORDER')
	self.SceneFill:SetAllPoints(self.Scene)
	self.SceneFill:SetColorTexture(0.06, 0.05, 0.04, 1)
	self.Caption = self.Scene:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightOutline')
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

Detail.AcquireTip = Guide.AcquireTip;

-- @return anchor : the last tip, or the top block without tips
function Detail:SetTips(tips, label)
	local anchor, offset, headWidth = self.TipLabel, -TIP_SPACING, 0;
	for _, data in ipairs(tips) do
		headWidth = data.slug and TIP_HEAD_WIDTH or headWidth;
	end
	for i, data in ipairs(tips) do
		local tip = self:AcquireTip(i)
		tip:SetTip(data, DETAIL_WIDTH, headWidth, TIP_NAME_WIDTH)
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

-- @param scene   : replica to draw, nil for none
-- @param picture : capture to show when the feature has no replica
function Detail:SetPicture(scene, picture, caption)
	local shown = scene ~= nil or picture ~= nil;
	self.Picture:SetShown(picture ~= nil)
	self.PictureBorder:SetShown(shown)
	self.SceneFill:SetShown(scene ~= nil)
	self.Picture:SetTexture(picture and PICTURE:format(picture))
	env.Replica.Draw(self.Scene, scene)
	self.Caption:SetText(scene and caption or '')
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
	self.Text:SetText(Guide.GetFirstParagraph(info.desc))
	self.Image:SetShown(image ~= nil)
	self.Image:SetTexture(image and image.file)
	self:SetSize(DETAIL_WIDTH, ENTRY_PADDING * 2 + math.max(
		self.Name:GetStringHeight() + 6 + self.Text:GetStringHeight(),
		image and ENTRY_IMAGE_SIZE or 0))
end

function Entry:OnEnter()
	self.Hilite:Show()
	Guide:SetHints(Guide:GetClickButton(), L'Set button', 'PAD2', L'Back')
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
	return #bindings > 0 and anchor or nil;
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
	local hasPicture = feature.scene or feature.picture;
	self.Desc:SetWidth(hasPicture and DETAIL_WIDTH - PICTURE_WIDTH - PICTURE_GAP or DETAIL_WIDTH)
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
	self.scene, self.picture = feature.scene, feature.picture;
	self:ShowLook(nil)

	local leftHeight = self.Desc:GetStringHeight() + ( #presets > 0 and
		DETAIL_SPACING + self.PresetLabel:GetStringHeight() + 8 + #presets * PRESET_BUTTON_HEIGHT or 0 );
	self.Top:SetHeight(math.max(leftHeight, hasPicture and PICTURE_HEIGHT + PICTURE_BORDER * 2 or 0))

	local anchor = self:SetTips(GetShownTips(feature.tips or {}), feature.label)
	self.EntryLabel:ClearAllPoints()
	self.EntryLabel:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, -DETAIL_SPACING * 1.5)
	local entry = self:SetEntries(installed and feature.entries or {})
	Guide.FitToContent(self, entry or anchor)
end

-- @param preset : the look in focus, nil for the look in use
function Detail:ShowLook(preset)
	local look = preset or self.look;
	local scene = self.looks and look and self.looks[look.id] or self.scene;
	self:SetPicture(scene, self.picture, self.looks and look and L(look.name) or nil)
end

function Detail:OnPresetEnter(button)
	self:ShowLook(button.preset)
	Guide:SetHints(Guide:GetClickButton(), L'Use this look', 'PAD2', L'Back')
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
local Features = CreateFromMixins(Guide.ListPage);
---------------------------------------------------------------

function Features:OnLoad()
	local scrollChild = self:CreatePage(L'Choose your features', Detail)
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

	CPAPI.Start(self)
end

function Features:OnShow()
	local scrollChild = self.Browser.ScrollChild;
	scrollChild:SetMinimumWidth(self.Browser:GetWidth())
	scrollChild:Layout()
	env:RegisterCallback('Features.OnFocus', self.Detail.SetRow, self.Detail)
	env:RegisterCallback('OnBindingChanged', self.Detail.Refresh, self.Detail)
	self.Detail:SetRow(self.firstRow)
	self:ShowPage(L'Turn on or off', self.firstRow)
end

function Features:OnHide()
	env:UnregisterCallback('Features.OnFocus', self.Detail)
	env:UnregisterCallback('OnBindingChanged', self.Detail)
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
do local TutorialIncomplete, HasActiveDevice = env.TutorialPredicate('ModuleSelection'), env.HasActiveDevice();

	local function ShowFeaturesPredicate()
		return HasActiveDevice() and TutorialIncomplete();
	end

	Guide:AddPanel('Features', { 7 }, 'CPFeaturesPanel', Features, ShowFeaturesPredicate, HasActiveDevice)
end
