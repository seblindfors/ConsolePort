local env, db, _, L = CPAPI.GetEnv(...);
local STEP_NAMES = {
	L'Gamepad';
	L'Test';
	L'Layout';
	L'Buttons';
	L'Movement';
	L'Settings';
	L'Features';
	L'Overview';
};

---------------------------------------------------------------
local MenuFlyout = {};
---------------------------------------------------------------

function MenuFlyout:OnLoad()
	self:ToggleInversion(true)
	self:OnLeave()
	self:SetScript('OnMouseDown', nil)
	self:SetFrameLevel(10)
	env:RegisterCallback('OnSearch', self.OnSearch, self)
end

function MenuFlyout:OnSearch(text)
	self:SetShown(not text)
end

function MenuFlyout:OnEnter()
	for _, line in ipairs(self.Hamburger) do
		line:SetAlpha(1)
	end
	self:SetBackgroundAlpha(1)
end

function MenuFlyout:OnLeave()
	for _, line in ipairs(self.Hamburger) do
		line:SetAlpha(0.75)
	end
	self:SetBackgroundAlpha(0.5)
end

function MenuFlyout:OnClick()
	if ConsolePort:IsCursorNode(self) then
		self:OnMouseDown_Intrinsic()
	end
end

function MenuFlyout:Populate(content)
	self:SetupMenu(function(dropdown, rootDescription)
		local listed;
		for _, item in ipairs(content) do
			if item.canShow() then
				for step, index in ipairs(item.steps) do
					if ( index ~= listed ) then
						rootDescription:CreateButton(('%d  %s'):format(index, STEP_NAMES[index]), function()
							dropdown:GetParent():SetContent(item, step)
						end)
					end
					listed = index;
				end
			end
		end
	end)
end

---------------------------------------------------------------
-- Guide Panel
---------------------------------------------------------------
local Guide = env:CreatePanel({
	name    = L'Guide';
	content = {};
	silentMouseEmulation = true;
})

function Guide:OnLoad()
	CPAPI.Start(self)
	self.MenuFlyout = CreateFrame('DropdownButton', nil, self, 'CPGuideMenuFlyout')
	self.MenuFlyout:SetPoint('TOP', self.navButton, 'BOTTOM', 0, -4)
	CPAPI.SpecializeOnce(self.MenuFlyout, MenuFlyout)
end

function Guide:OnShow()
	db:RegisterCallback('OnCursorShow', self.OnCursorShow, self)
	self:Render()
	self.MenuFlyout:Populate(self.content)
	self.MenuFlyout:Show()
end

function Guide:OnHide()
	db:UnregisterCallback('OnCursorShow', self)
	self:ClearContent()
end

function Guide:OnDefaults()
	self.onDefaults(self.canvas)
end

function Guide:InitCanvas(canvas)
	self.canvas = canvas;
	self.canvasGetter = CPAPI.Static(canvas);
end

function Guide:Render()
	local canvas, newObj = self:GetCanvas(true)
	if newObj then
		self:InitCanvas(canvas)
	end
	canvas:Show()
	self:AutoSelectContent()
end

function Guide:AutoSelectContent()
	for _, content in ipairs(self.content) do
		if content.predicate() then
			return self:SetContent(content)
		end
	end
	return false;
end

---------------------------------------------------------------
-- @param step : index into the steps of the content to open on
function Guide:SetContent(content, step)
	self:ClearContent()
	self.current     = content;
	self.contentStep = step;
	self.resetter    = content.resetter;
	self.onDefaults  = content.onDefaults;
	content.initializer(self.canvas, self.canvasGetter);
	return true;
end

---------------------------------------------------------------
-- @param delta : 1 for the content after the current, -1 for the one before
function Guide:StepContent(delta)
	local index   = tIndexOf(self.content, self.current);
	local content = index and self.content[index + delta];
	if content and content.canShow() then
		return self:SetContent(content, delta < 0 and #content.steps or 1)
	end
	return self:AutoSelectContent()
end

function Guide:ClearContent()
	if self.resetter then
		self.resetter(self.canvas);
		self.resetter = nil;
	end
	if self.Footer then
		self.Footer:Hide()
	end
	if self.StepRail then
		self.StepRail:SetText(nil)
	end
	self.focusNode = nil;
	self:SetBack(nil)
	self:SetHintDevice(nil)
	ConsolePort:SetCursorModalFrame(env.Frame, false)
end

---------------------------------------------------------------
-- Steps
---------------------------------------------------------------
local FOOTER_HEIGHT   = 52;
local TITLE_FONT_SIZE = 30;
local BACK_BUTTON     = 'PAD2';
local HINT_SPACING    = '        ';

function Guide:SetStep(index)
	local rail = self.StepRail;
	if not rail then
		rail = self.canvas:CreateFontString(nil, 'OVERLAY', 'GameFontNormalMed2')
		rail:SetPoint('TOPRIGHT', -24, -16)
		rail:SetJustifyH('RIGHT')
		self.StepRail = rail;
	end
	local steps = {};
	for i, name in ipairs(STEP_NAMES) do
		steps[i] =
			(i == index) and NORMAL_FONT_COLOR:WrapTextInColorCode(('%d  %s'):format(i, name)) or
			(i <  index) and GREEN_FONT_COLOR:WrapTextInColorCode(i) or
			GRAY_FONT_COLOR:WrapTextInColorCode(i);
	end
	rail:SetText(table.concat(steps, '    '))
	ConsolePort:SetCursorModalFrame(env.Frame, true)
end

function Guide:GetFooter()
	local footer = self.Footer;
	if not footer then
		footer = CreateFrame('Frame', nil, self.canvas)
		footer:SetPoint('BOTTOMLEFT', 0, 0)
		footer:SetPoint('BOTTOMRIGHT', 0, 0)
		footer:SetHeight(FOOTER_HEIGHT)
		footer:SetFrameLevel(self.canvas:GetFrameLevel() + 20)
		footer.Background = footer:CreateTexture(nil, 'BACKGROUND')
		footer.Background:SetAllPoints()
		footer.Background:SetColorTexture(0, 0, 0, 0.5)
		footer.Line = footer:CreateTexture(nil, 'BORDER')
		footer.Line:SetPoint('TOPLEFT')
		footer.Line:SetPoint('TOPRIGHT')
		footer.Line:SetHeight(1)
		footer.Line:SetColorTexture(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 0.35)
		footer.Text = footer:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
		footer.Text:SetPoint('LEFT', 48, 0)
		self.Footer = footer;
	end
	return footer;
end

function Guide:SetFooter(text)
	local footer = self:GetFooter()
	footer:SetShown(text ~= nil)
	footer.Text:SetText(text)
end

---------------------------------------------------------------
-- @param ... : pairs of button ID and hint text
function Guide:SetHints(...)
	local device, hints = self.hintDevice or db.Gamepad.Active, {};
	for i = 1, select('#', ...), 2 do
		local button, text = select(i, ...)
		local slug = device and db.Hotkeys:GetButtonSlug(device, button, '', nil, true)
		hints[#hints + 1] = slug and ('%s  %s'):format(slug, text) or text;
	end
	self:SetFooter(table.concat(hints, HINT_SPACING))
end

function Guide:SetHintDevice(device)
	self.hintDevice = device;
end

function Guide:AnchorToFooter(button)
	local footer = self:GetFooter()
	button:ClearAllPoints()
	button:SetPoint('RIGHT', footer, 'RIGHT', -24, 0)
	button:SetSize(220, FOOTER_HEIGHT - 12)
	button:SetFrameLevel(footer:GetFrameLevel() + 1)
end

function Guide:SetBack(callback, owner)
	local config = env.Frame;
	if self.backClosure then
		config:FreeButton(BACK_BUTTON, self.backClosure)
		self.backClosure = nil;
	end
	if callback then
		self.backClosure = config:CatchButton(BACK_BUTTON, callback, owner)
	end
end

function Guide.FocusNode(node)
	Guide.focusNode = node;
	CPAPI.Next(ConsolePort.SetCursorNodeIfActive, ConsolePort, node, nil, true)
end

function Guide:OnCursorShow()
	local node = self.focusNode;
	if node and node:IsVisible() then
		CPAPI.Next(ConsolePort.SetCursorNodeIfActive, ConsolePort, node, nil, true)
	end
end

---------------------------------------------------------------
-- @param steps : step numbers the content covers, in order
function Guide:AddContent(name, steps, predicate, initializer, resetter, canShow, onDefaults)
	tinsert(self.content, {
		name        = L(name);
		steps       = steps;
		initializer = initializer;
		predicate   = predicate;
		resetter    = resetter or nop;
		canShow     = canShow or CPAPI.Static(true);
		onDefaults  = onDefaults or nop;
	})
end

---------------------------------------------------------------
-- Common
---------------------------------------------------------------
function Guide.CreateHeader(parent, width)
	local header = CreateFrame('Frame', nil, parent, 'CPPopupHeaderTemplate')
	header.Text:SetTextColor(NORMAL_FONT_COLOR:GetRGBA())
	header.SetText = function(self, text) return self.Text:SetText(text) end;
	header:SetWidth(width)
	return header;
end

function Guide.CreateTitle(parent, text)
	local title = parent:CreateFontString(nil, 'ARTWORK', 'GameFontNormalHuge2')
	local font, _, flags = title:GetFont()
	title:SetFont(font, TITLE_FONT_SIZE, flags)
	title:SetText(text)
	return title;
end

function Guide.CreateText(parent, width)
	local text = parent:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightLarge')
	text:SetJustifyH('LEFT')
	text:SetSpacing(3)
	text:SetWidth(width)
	return text;
end

function Guide.GetFirstParagraph(text)
	if not text then return '' end;
	text = strtrim(CPAPI.FormatLongText(text))
	return text:match('^(.-)\n\n') or text;
end

---------------------------------------------------------------
local Tip, TIP_MIN_HEIGHT = {}, 22;
---------------------------------------------------------------

function Tip:OnLoad()
	self.Head = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableMed2')
	self.Head:SetPoint('TOPLEFT')
	self.Head:SetJustifyH('LEFT')
	self.Name = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMed2')
	self.Name:SetJustifyH('LEFT')
	self.Text = Guide.CreateText(self, 1)
	self.Text:SetFontObject(GameFontHighlightMed2)
	self.Text:SetTextColor(LIGHTGRAY_FONT_COLOR:GetRGB())
end

-- @param tip       : { name, text, slug }, where text and slug may be functions
-- @param width     : width of the row
-- @param headWidth : width of the glyph column, 0 when no tip of the list has glyphs
-- @param nameWidth : width of the name column
function Tip:SetTip(tip, width, headWidth, nameWidth)
	self.Head:SetWidth(math.max(headWidth, 1))
	self.Head:SetText(tip.slug and tip.slug() or '')
	self.Name:SetPoint('TOPLEFT', headWidth, 0)
	self.Name:SetWidth(nameWidth)
	self.Name:SetText(tip.name)
	self.Text:SetPoint('TOPLEFT', headWidth + nameWidth, 0)
	self.Text:SetWidth(width - headWidth - nameWidth)
	self.Text:SetText(type(tip.text) == 'function' and tip.text() or tip.text)
	self:SetSize(width, math.max(TIP_MIN_HEIGHT, self.Name:GetStringHeight(), self.Text:GetStringHeight()))
end

function Guide.CreateTip(parent)
	local tip = CreateFrame('Frame', nil, parent)
	CPAPI.Specialize(tip, Tip)
	return tip;
end

function Guide.CreateAtlasMarkup(text, atlas, color, size)
	size = size or 20;
	return ('%s %s'):format(
		CreateAtlasMarkup(atlas, size, size),
		color:WrapTextInColorCode(text))
end

function Guide.CreateInfoMarkup(text, size)
	size = size or 20;
	return ('%s %s'):format(
		CreateTextureMarkup(
		[[Interface\common\help-i]],
		64, 64, size, size, 0.2, 0.8, 0.2, 0.8), text)
end

function Guide.CreateCheckmarkMarkup(text, size)
	return Guide.CreateAtlasMarkup(text, 'common-icon-checkmark', GREEN_FONT_COLOR, size)
end

function Guide.CreateAdvancedMarkup(text, size)
	return Guide.CreateAtlasMarkup(text, 'common-icon-forwardarrow', ORANGE_FONT_COLOR, size)
end