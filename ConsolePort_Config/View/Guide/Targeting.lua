local env, db, _, L = CPAPI.GetEnv(...);
local Guide, Modules = env:GetContextPanel(), db.Modules;
local TUTORIAL_ID = 'ModuleSelection';
local COLUMN_LEFT, TEXT_WIDTH, LIST_OFFSET = 36, 455, -10;
local ROW_WIDTH, ROW_HEIGHT, ROW_SPACING, GROUP_HEIGHT, GROUP_SPACING = 455, 30, 4, 18, 8;
local DETAIL_GAP, DETAIL_WIDTH, DETAIL_SPACING = 52, 679, 14;
local PICTURE_HEIGHT, PICTURE_GAP, PICTURE_BORDER = 160, 20, 1;
local TIP_NAME_WIDTH, TIP_SPACING = 84, 8;
local Custom, Proxied = db.Bindings.Custom, db.Bindings.Proxied;

local HOLD_TO_PICK = {
	name = L'Hold';
	text = L'Highlights the pick. Release to change your target.';
};

local GROUPS = {
	{	name = L'Enemies';
		{	bindings = { Proxied.TargetNearest };
			note = L'A good second targeting button, or the main one in relaxed play.';
			tips = {
				{	name = L'Press';
					text = L'Picks the enemy nearest the middle of your view, then the next one along.';
				};
				HOLD_TO_PICK;
			};
		};
		{	bindings = { Proxied.TargetScan };
			note = L'Recommended as the main targeting button for most players.';
			tips = {
				{	name = L'Aim';
					text = L'Face the enemy you want. The one nearest the middle of the cone is picked.';
				};
				HOLD_TO_PICK;
			};
		};
		{	bindings = { Custom.TargetHostile };
			tips = {
				{	name = L'Hold';
					text = L'Aim at enemies with the reticle. Release to target the one it picked.';
				};
				{	name = L'Tap';
					text = L'A short press targets the nearest enemy.';
				};
				{	name = L'Both';
					text = L'Held together with Target Friendly, it opens the shortcuts.';
				};
			};
		};
	};
	{	name = L'Friends';
		{	bindings = { 'TARGETNEARESTFRIEND' };
			desc = L'Switch between the friendly players and characters near you.';
			tips = {
				{	name = L'Press';
					text = L'Picks a friend near you, then the next one along.';
				};
			};
		};
		{	bindings = { Custom.TargetFriendly };
			tips = {
				{	name = L'Hold';
					text = L'Aim at friends with the reticle. Release to target the one it picked.';
				};
				{	name = L'Tap';
					text = L'A short press targets the nearest friend.';
				};
				{	name = L'Both';
					text = L'Held together with Target Hostile, it opens the shortcuts.';
				};
			};
		};
	};
	{	name = L'Unit frames';
		{	bindings = { Custom.EasyMotion };
			module = 'Target';
			note = L'Suited to healing in a party of five.';
			tips = {
				{	name = L'Hold';
					text = L'A button prompt appears on each unit frame.';
				};
				{	name = L'Tap';
					text = L'Press the buttons shown on your target.';
				};
				{	name = L'Release';
					text = L'Your target changes.';
				};
			};
		};
		{	bindings = { Custom.RaidCursorToggle };
			module = 'Target';
			note = L'Suited to healing in a raid.';
			tips = {
				{	name = L'Toggle';
					text = L'A cursor appears on your unit frames.';
				};
				{	name = L'Move';
					text = L'The d-pad moves it from frame to frame.';
				};
				{	name = L'Cast';
					text = L'Spells go to the unit under the cursor while your target stays.';
				};
			};
		};
		{	bindings = { Custom.TargetRing };
			module = 'Target';
			tips = {
				{	name = L'Hold';
					text = L'Shows the units of your group in a ring.';
				};
				{	name = L'Choose';
					text = L'Tilt the stick toward a unit, then release to target it.';
				};
			};
		};
	};
	{	name = OTHER;
		{	bindings = { Proxied.InteractTarget, Custom.Interact };
			tips = {
				{	name = L'Press';
					text = L'Talks to, loots or uses what you are facing, without aiming at it.';
				};
				{	name = L'Range';
					text = L'What you can interact with is highlighted when in range.';
				};
			};
		};
		{	variable = 'trgtEnemy';
		};
	};
};

---------------------------------------------------------------
-- Options
---------------------------------------------------------------
local function getSlug(binding)
	local slug = db.Hotkeys:GetButtonSlugForBinding(binding, false, true)
	return slug and slug ~= '' and slug or nil;
end

-- @return binding : the binding of the option that has a button, else its first
-- @return slug    : the button it sits on, nil when none has one
local function getBinding(option)
	for _, binding in ipairs(option.bindings) do
		local slug = getSlug(binding)
		if slug then
			return binding, slug;
		end
	end
	return option.bindings[1];
end

local function getModule(option)
	return option.module and Modules:GetEntry(option.module)
end

local function isAvailable(option)
	local entry = getModule(option)
	return not entry or Modules:IsInstalled(entry);
end

local function isListed(option)
	return option.variable or #option.bindings > 0;
end

local function getName(option)
	if option.variable then
		return L(db.Variables[option.variable].name)
	end
	return env:GetBindingName((getBinding(option)))
end

-- @return text  : what the row shows on its right side
-- @return bound : true for a binding that has a button
local function getState(option)
	if not isAvailable(option) then
		return GRAY_FONT_COLOR:WrapTextInColorCode(L'Not installed'), false;
	elseif option.variable then
		return db(option.variable) ~= 0
			and GREEN_FONT_COLOR:WrapTextInColorCode(L'On')
			or  GRAY_FONT_COLOR:WrapTextInColorCode(L'Off'), false;
	end
	local _, slug = getBinding(option)
	return slug or GRAY_FONT_COLOR:WrapTextInColorCode(L'Not bound'), slug ~= nil;
end

---------------------------------------------------------------
local Row = {};
---------------------------------------------------------------

function Row:OnLoad()
	self.InnerContent.Selected:SwapAtlas('glues-characterselect-card-glow')
	self.InnerContent.SelectedHighlight:SwapAtlas('glues-characterselect-card-glow')
	self.Name:SetFontObject(GameFontHighlightMed2)
	self:SetScript('OnShow', self.Update)
end

function Row:SetOption(option)
	self.option = option;
	self:Update()
end

-- @return bound : true for a binding that has a button
function Row:Update()
	local option = self.option;
	local state, bound = getState(option)
	self.Name:SetText(getName(option))
	self.State:SetText(state)
	self:SetEnabled(isAvailable(option))
	self:SetChecked(bound or option.variable and db(option.variable) ~= 0 or false)
	self:OnButtonStateChanged()
	return bound;
end

function Row:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	Guide:SetHints('PAD1', self.option.variable and L'Turn on or off' or L'Set button', 'PAD2', L'Back')
	env:TriggerEvent('Targeting.OnFocus', self)
end

function Row:OnClick()
	local option = self.option;
	if option.variable then
		db('Settings/' .. option.variable, db(option.variable) == 0 and 1 or 0)
	else
		local entry = getModule(option)
		if entry and not Modules:IsEnabled(entry) then
			Modules:SetEnabled(entry, true)
		end
		env:TriggerEvent('OnBindingClicked', (getBinding(option)), false, false, self)
	end
	self:Update()
	env:TriggerEvent('Targeting.OnFocus', self)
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
	self.Body = CreateFrame('Frame', nil, self)
	self.Body:SetPoint('TOPLEFT', self.Desc, 'BOTTOMLEFT', 0, -DETAIL_SPACING * 1.5)
	self.Body:SetSize(DETAIL_WIDTH, 1)
	self.PictureBorder = self:CreateTexture(nil, 'BACKGROUND')
	self.PictureBorder:SetColorTexture(1, 1, 1, 0.25)
	self.PictureBorder:SetPoint('TOPLEFT', self.Body, 'TOPLEFT')
	self.PictureFill = self:CreateTexture(nil, 'BORDER')
	self.PictureFill:SetColorTexture(0.06, 0.05, 0.04, 1)
	self.PictureFill:SetPoint('TOPLEFT', self.PictureBorder, 'TOPLEFT', PICTURE_BORDER, -PICTURE_BORDER)
	self.PictureFill:SetPoint('BOTTOMRIGHT', self.PictureBorder, 'BOTTOMRIGHT', -PICTURE_BORDER, PICTURE_BORDER)
	self.Picture = self:CreateTexture(nil, 'ARTWORK')
	self.Picture:SetAllPoints(self.PictureFill)
	self.TipLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.TipLabel:SetText(L'How it works')
	self.Note = Guide.CreateText(self, 1)
	self.Note:SetFontObject(GameFontHighlightMed2)
	self.Note:SetTextColor(LIGHTGRAY_FONT_COLOR:GetRGB())
	self.tips = {};
end

function Detail:AcquireTip(index)
	local tip = self.tips[index];
	if not tip then
		tip = Guide.CreateTip(self)
		self.tips[index] = tip;
	end
	return tip;
end

-- @param image : { file, width, height } of the binding, nil without a picture
-- @return left : width the picture takes from the body, with its gap
function Detail:SetPicture(image)
	self.Picture:SetShown(image ~= nil)
	self.PictureFill:SetShown(image ~= nil)
	self.PictureBorder:SetShown(image ~= nil)
	if not image then return 0 end;
	local width = math.floor(PICTURE_HEIGHT * image.width / image.height + 0.5) + PICTURE_BORDER * 2;
	self.Picture:SetTexture(image.file)
	self.PictureBorder:SetSize(width, PICTURE_HEIGHT + PICTURE_BORDER * 2)
	return width + PICTURE_GAP;
end

-- @param left  : where the column of tips starts in the body
-- @param width : width of that column
function Detail:SetTips(tips, note, left, width)
	local anchor, offset = self.TipLabel, -TIP_SPACING;
	self.TipLabel:SetShown(#tips > 0)
	self.TipLabel:ClearAllPoints()
	self.TipLabel:SetPoint('TOPLEFT', self.Body, 'TOPLEFT', left, 0)
	for i, data in ipairs(tips) do
		local tip = self:AcquireTip(i)
		tip:SetTip(data, width, 0, TIP_NAME_WIDTH)
		tip:ClearAllPoints()
		tip:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, offset)
		tip:Show()
		anchor = tip;
	end
	for i = #tips + 1, #self.tips do
		self.tips[i]:Hide()
	end
	self.Note:SetWidth(width)
	self.Note:SetText(note or '')
	self.Note:ClearAllPoints()
	if ( #tips > 0 ) then
		self.Note:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, -DETAIL_SPACING)
	else
		self.Note:SetPoint('TOPLEFT', self.Body, 'TOPLEFT', left, 0)
	end
end

function Detail:SetRow(row)
	self.row = row;
	local option  = row.option;
	local binding = option.bindings and getBinding(option)
	local info    = binding and db.Bindings:GetCustomBindingInfo(binding) or {};
	local field   = option.variable and db.Variables[option.variable] or {};
	self.Name:SetText(getName(option))
	self.State:SetText((getState(option)))
	self.Desc:SetText(option.desc or field.desc and L(field.desc) or Guide.GetFirstParagraph(info.desc))

	local left = self:SetPicture(info.image)
	self:SetTips(option.tips or {}, option.note or field.note and L(field.note), left, DETAIL_WIDTH - left)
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
local Targeting = {};
---------------------------------------------------------------

function Targeting:OnLoad()
	self:SetAllPoints(self:GetCanvas())
	CPAPI.SpecializeOnce(self.Continue, Continue)

	local scrollChild = self.Browser.ScrollChild;
	self.Title = Guide.CreateTitle(scrollChild, L'How you target')
	self.Title:SetPoint('TOPLEFT', COLUMN_LEFT, -53)
	self.Body = Guide.CreateText(scrollChild, TEXT_WIDTH)
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)
	self.List = CreateFrame('Frame', nil, scrollChild)
	self.List:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, LIST_OFFSET)

	local offset, rows = 0, {};
	for _, group in ipairs(GROUPS) do
		local label;
		for _, option in ipairs(group) do
			if isListed(option) then
				if not label then
					label = self.List:CreateFontString(nil, 'ARTWORK', 'GameFontNormalMed2')
					label:SetPoint('TOPLEFT', 0, offset - GROUP_SPACING)
					label:SetText(group.name)
					offset = offset - GROUP_SPACING - GROUP_HEIGHT - ROW_SPACING;
				end
				local row = CreateFrame('CheckButton', nil, self.List, 'CPFeatureRowTemplate')
				row:SetSize(ROW_WIDTH, ROW_HEIGHT)
				row:SetPoint('TOPLEFT', 0, offset)
				CPAPI.Specialize(row, Row)
				row:SetOption(option)
				rows[#rows + 1] = row;
				offset = offset - ROW_HEIGHT - ROW_SPACING;
			end
		end
	end
	self.List:SetSize(ROW_WIDTH, -offset)
	self.rows = rows;

	self.Detail = CreateFrame('Frame', nil, scrollChild)
	self.Detail:SetPoint('TOPLEFT', self.Title, 'TOPLEFT', ROW_WIDTH + DETAIL_GAP, 0)
	CPAPI.Specialize(self.Detail, Detail)
	CPAPI.Start(self)
end

function Targeting:Refresh()
	local count = 0;
	for _, row in ipairs(self.rows) do
		count = count + ( row:Update() and 1 or 0 );
	end
	self.Body:SetText(count > 0
		and L('Your layout put %d of these on a button. Pick one to see how it works and to give it a button.', count)
		or  L'None of these has a button yet. Pick one to see how it works and to give it a button.')
	self.Detail:SetRow(self.Detail.row or self.rows[1])
end

function Targeting:OnShow()
	local scrollChild = self.Browser.ScrollChild;
	scrollChild:SetMinimumWidth(self.Browser:GetWidth())
	env:RegisterCallback('Targeting.OnFocus', self.Detail.SetRow, self.Detail)
	env:RegisterCallback('OnBindingChanged', self.Refresh, self)
	db:RegisterCallback('OnNewBindings', self.Refresh, self)
	self.Detail.row = nil;
	self:Refresh()
	scrollChild:Layout()
	Guide:SetStep(7)
	Guide:SetHints('PAD1', L'Set button', 'PAD2', L'Back')
	Guide:SetBack(self.Back, self)
	Guide:AnchorToFooter(self.Continue)
	Guide.FocusNode(self.rows[1])
end

function Targeting:OnHide()
	env:UnregisterCallback('Targeting.OnFocus', self.Detail)
	env:UnregisterCallback('OnBindingChanged', self)
	db:UnregisterCallback('OnNewBindings', self)
end

function Targeting:Back()
	Guide:StepContent(-1)
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
Guide:AddContent('Targeting', { 7 }, CPAPI.Static(false),
function(canvas, GetCanvas)
	if not canvas.Targeting then
		canvas.Targeting = CreateFrame('Frame', nil, canvas, 'CPFeaturesPanel')
		canvas.Targeting.GetCanvas = GetCanvas;
		CPAPI.SpecializeOnce(canvas.Targeting, Targeting)
	end
	canvas.Targeting:Show()
end, function(canvas)
	if not canvas.Targeting then return end;
	canvas.Targeting:Hide()
end, env.HasActiveDevice())
