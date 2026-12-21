local env, db, _, L = CPAPI.GetEnv(...);
local Guide, Modules = env:GetContextPanel(), db.Modules;
local TUTORIAL_ID = 'ModuleSelection';
local PRESET_BUTTON_HEIGHT = 30;
local ROW_WIDTH, ROW_HEIGHT, ROW_SPACING = 320, 50, 8;
local COLUMN_LEFT, TEXT_WIDTH, LIST_OFFSET = 36, 700, -24;
local DETAIL_GAP, DETAIL_WIDTH, DETAIL_SPACING = 48, 620, 14;

---------------------------------------------------------------
local Row = {};
---------------------------------------------------------------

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
	self.State:SetText(
		(not installed and GRAY_FONT_COLOR:WrapTextInColorCode(L'Not installed')) or
		(enabled and GREEN_FONT_COLOR:WrapTextInColorCode(L'On')) or
		GRAY_FONT_COLOR:WrapTextInColorCode(L'Off'))
end

function Row:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	env:TriggerEvent('Features.OnFocus', self)
end

function Row:OnClick()
	Modules:SetEnabled(self.entry, self:GetChecked())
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
	self.Desc = Guide.CreateText(self, DETAIL_WIDTH)
	self.Desc:SetPoint('TOPLEFT', self.Name, 'BOTTOMLEFT', 0, -DETAIL_SPACING)
	self.PresetLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.PresetLabel:SetPoint('TOPLEFT', self.Desc, 'BOTTOMLEFT', 0, -DETAIL_SPACING * 2)
	self.PresetLabel:SetText(L'Look')
	self.presets = {};
end

function Detail:SetRow(row)
	self.row = row;
	local entry = row.entry;
	local name, desc = Modules:GetInfo(entry)
	local installed  = Modules:IsInstalled(entry);
	local enabled    = installed and Modules:IsEnabled(entry);
	self.Name:SetText(name)
	self.Desc:SetText(desc)
	self.State:SetText(
		(not installed and GRAY_FONT_COLOR:WrapTextInColorCode(L'Not installed')) or
		(enabled and GREEN_FONT_COLOR:WrapTextInColorCode(L'On')) or
		GRAY_FONT_COLOR:WrapTextInColorCode(L'Off'))

	local presets = entry.presets or {};
	local current = entry.presets and self:GetCurrentPresetName()
	for i, preset in ipairs(presets) do
		local button = self:AcquirePreset(i)
		button.preset = preset;
		button.Text:SetText(L(preset.name))
		button:SetEnabled(enabled)
		button:SetChecked(preset.name == current)
		button:Show()
	end
	for i = #presets + 1, #self.presets do
		self.presets[i]:Hide()
	end
	self.PresetLabel:SetShown(#presets > 0)
end

function Detail:AcquirePreset(index)
	local button = self.presets[index];
	if not button then
		button = CreateFrame('CheckButton', nil, self, 'CPCheckButtonTemplate')
		button:SetPoint('TOPLEFT', self.PresetLabel, 'BOTTOMLEFT', 0, -8 - (index - 1) * PRESET_BUTTON_HEIGHT)
		button.Text:SetFontObject(GameFontHighlightMed2)
		button:SetScript('OnClick', GenerateClosure(self.OnPresetClicked, self, button))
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
	Guide:AutoSelectContent()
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
	self.Body:SetText(L'Everything you can use is on. Turn off what you do not want. Each one can be changed later in Settings.')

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
	self.Detail:SetPoint('TOPLEFT', self.firstRow, 'TOPRIGHT', DETAIL_GAP, 0)
	CPAPI.Specialize(self.Detail, Detail)
	CPAPI.Start(self)
end

function Features:OnShow()
	local scrollChild = self.Browser.ScrollChild;
	scrollChild:SetMinimumWidth(self.Browser:GetWidth())
	scrollChild:Layout()
	env:RegisterCallback('Features.OnFocus', self.Detail.SetRow, self.Detail)
	self.Detail:SetRow(self.firstRow)
	Guide:SetStep(7)
	Guide:SetHints('PAD1', L'Turn on or off', 'PAD2', L'Back')
	Guide:SetBack(self.Back, self)
	Guide:AnchorToFooter(self.Continue)
	Guide.FocusNode(self.firstRow)
end

function Features:OnHide()
	env:UnregisterCallback('Features.OnFocus', self.Detail)
end

function Features:Back()
	Guide.resumeLastStep = true;
	CPAPI.SetTutorialComplete('ControlScheme', false)
	Guide:AutoSelectContent()
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
do local TutorialIncomplete, HasActiveDevice = env.TutorialPredicate(TUTORIAL_ID), env.HasActiveDevice();

	local function ShowFeaturesPredicate()
		return HasActiveDevice() and TutorialIncomplete();
	end

	Guide:AddContent('Features', ShowFeaturesPredicate,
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
