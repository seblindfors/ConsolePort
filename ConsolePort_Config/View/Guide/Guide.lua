local env, db, _, L = CPAPI.GetEnv(...);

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
		for _, item in ipairs(content) do
			if item.canShow() then
				rootDescription:CreateButton(item.name, function()
					dropdown:GetParent():SetContent(item)
				end)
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
})

function Guide:OnLoad()
	CPAPI.Start(self)
	self.MenuFlyout = CreateFrame('DropdownButton', nil, self, 'CPGuideMenuFlyout')
	self.MenuFlyout:SetPoint('TOP', self.navButton, 'BOTTOM', 0, -4)
	CPAPI.SpecializeOnce(self.MenuFlyout, MenuFlyout)
end

function Guide:OnShow()
	self:Render()
	self.MenuFlyout:Populate(self.content)
	self.MenuFlyout:Show()
end

function Guide:OnHide()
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

function Guide:SetContent(content)
	self:ClearContent()
	self.resetter   = content.resetter;
	self.onDefaults = content.onDefaults;
	content.initializer(self.canvas, self.canvasGetter);
	return true;
end

function Guide:ClearContent()
	if self.Footer then
		self.Footer:Hide()
	end
	if self.resetter then
		self.resetter(self.canvas);
		self.resetter = nil;
	end
end

---------------------------------------------------------------
-- Steps
---------------------------------------------------------------
local STEP_NAMES = {
	L'Gamepad';
	L'Test Device';
	L'Modifiers';
	L'Movement';
	L'Bindings';
	L'Settings';
	L'Features';
	L'Overview';
};

function Guide:SetStep(index)
	local rail = self.StepRail;
	if not rail then
		rail = self.canvas:CreateFontString(nil, 'OVERLAY', 'GameFontNormalMed1')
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
end

function Guide:SetFooter(text)
	local footer = self.Footer;
	if not footer then
		footer = CreateFrame('Frame', nil, self.canvas)
		footer:SetPoint('BOTTOMLEFT', 0, 0)
		footer:SetPoint('BOTTOMRIGHT', 0, 0)
		footer:SetHeight(44)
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
	footer:SetShown(text ~= nil)
	footer.Text:SetText(text)
end

function Guide.FocusNode(node)
	CPAPI.Next(ConsolePort.SetCursorNodeIfActive, ConsolePort, node)
end

function Guide:AddContent(name, predicate, initializer, resetter, canShow, onDefaults)
	tinsert(self.content, {
		name        = L(name);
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

function Guide.CreateText(parent, width)
	local text = parent:CreateFontString(nil, 'ARTWORK', 'GameFontNormalMed1')
	text:SetJustifyH('LEFT')
	text:SetTextColor(WHITE_FONT_COLOR:GetRGBA())
	text:SetWidth(width)
	return text;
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