local Clamp, atan2, sqrt, _, db = Clamp, math.atan2, math.sqrt, ...;
local cos, sin, PI = math.cos, math.sin, math.pi;
local ARROW_SIZE_W_FRACTION, ARROW_SIZE_H_FRACTION, BG_POINT_INSET = 0.1, 0.8, 422/500;
local HUB_ICON_SIZE, HUB_ICON_BORDER = 64, 110/64;
---------------------------------------------------------------
-- Theme
---------------------------------------------------------------
local THEME_WHEEL, THEME_ART, THEME_FRACTION = 'Wheel', 540, 540/300;
local THEME_LINE_START, THEME_LINE_ELBOW, THEME_LINE_WIDTH = 232/300, 272/300, 1.6 / 0.875;
local THEME_LINE_STROKE, THEME_LINE_TAIL, THEME_LABEL_GAP = 4.4 / 0.875, 14, 5;
local THEME_FRAME_TONES = { 'Body', 'Lit', 'Groove' };
local THEME_ARC_TONES   = { 'Fill', 'Stroke', 'Gold', 'Rim' };
local THEME_ARC_INSETS  = { 2, 3.6 };
local THEME_CELL_INSET, THEME_CELL_HOLE, THEME_CELL_RIM, THEME_CELL_ALPHA = 10, 75/270, 227/270, 0.7;
local THEME_RIM_LIGHTEN, THEME_FILL_DARKEN = 0.45, 0.85;
local THEME_ITEM_REACH, THEME_ITEM_GUTTER = 218/150, 32/150;
local THEME_STROKE = CreateColor(44 / 255, 34 / 255, 23 / 255, 235 / 255);
local THEME_LABEL  = CreateColor(215 / 255, 200 / 255, 165 / 255);
local THEME_GOLD   = CreateColor(222 / 255, 180 / 255, 123 / 255);
local THEME_FRAME  = {
	Fill   = CreateColor(0, 0, 0);
	Body   = CreateColor(52 / 255, 45 / 255, 36 / 255);
	Lit    = CreateColor(152 / 255, 140 / 255, 112 / 255);
	Groove = CreateColor(5 / 255, 4 / 255, 3 / 255);
};
local THEME_COLORS = {
	Normal = THEME_FRAME.Lit;
	Active = THEME_GOLD;
	Hilite = THEME_FRAME.Lit;
	Sticky = CreateColor(96 / 255, 160 / 255, 222 / 255);
	Accent = THEME_GOLD;
};

local function GetThemeAsset(piece)
	return CPAPI.GetAsset([[Textures\Pie\Wheel\]] .. piece .. '.png')
end

local function IsThemed()
	return db('radialTheme') == THEME_WHEEL;
end
---------------------------------------------------------------
-- Intrinsic mixin
---------------------------------------------------------------
CPPieMenuMixin = CreateFromMixins(CPFocusPoolMixin, CPGradientMixin);

function CPPieMenuMixin:OnPreLoad()
	CPFocusPoolMixin.OnLoad(self)
	CPGradientMixin.OnLoad(self)
	if self.isSlicedPie then
		self.SlicePool = CreateFramePool('PieSlice', self)
		self.BG:SetTexture(nil)
		self:RegisterColorCallbacks()
		if db.Settings then
			self:UpdateTheme()
		end
	end
end

function CPPieMenuMixin:CreateFramePool(template, mixin, resetterFunc)
	CPFocusPoolMixin.CreateFramePool(self, 'CheckButton', template, mixin, resetterFunc)
end

function CPPieMenuMixin:OnPostShow()
	self:UpdatePieSlices(true)
end

function CPPieMenuMixin:OnPostHide()
	CPFocusPoolMixin.OnPostHide(self)
	self.Arrow:SetAlpha(0)
	self.BG:SetVertexColor(1, 1, 1, 0)
	self:UpdatePieSlices(false)
	self:SetHubIcon(nil)
end

function CPPieMenuMixin:OnPostSizeChanged()
	local width, height = self:GetSize()
	local x, y = (BG_POINT_INSET * width) - width, (BG_POINT_INSET * height) - height;
	self.Arrow:SetSize(width * ARROW_SIZE_W_FRACTION, height * ARROW_SIZE_H_FRACTION)
	self.BG:SetPoint('TOPLEFT', -x, y)
	self.BG:SetPoint('BOTTOMRIGHT', x, -y)
	self:UpdatePieSliceSize(width, height)
end

function CPPieMenuMixin:SetFocusByIndex(index, pointerIndex)
	local newObj, oldObj = CPFocusPoolMixin.SetFocusByIndex(self, index)
	if ( oldObj ) then
		oldObj:OnClear()
	end
	if ( newObj ) then
		newObj:OnFocus(oldObj)
	end
	self:UpdateBackgroundFocus(pointerIndex)
	return newObj
end

function CPPieMenuMixin:ReflectStickPosition(x, y, len, isValid)
	local color = isValid and self.VertexColor or self.VertexValid;
	self.Arrow:SetVertexColor(color:GetRGBA())

	local r, g, b = self.VertexColor:GetRGBA()
	CPAPI.SetGradient(self.BG, self:GetMixGradient(r * len, g * len, b * len, len))
	self.Arrow:SetAlpha(self.isThemed and 0 or Clamp(len + len/1.5, 0, 1))

	local rotation = self:GetRotation(x, y)
	self.BG:SetRotation(rotation)
	self.Arrow:SetRotation(rotation)

	self:UpdateBackgroundAssets(len, isValid)

	return rotation;
end

function CPPieMenuMixin:GetRotation(x, y)
	return -atan2(x, y)
end

---------------------------------------------------------------
-- Sliced pie mixin
---------------------------------------------------------------
local SLICE_FRACTION, BG_FRACTION, MASK_FRACTION = 512/300, 480/300, 512/300;
local LINE_MUL, LINE_OFFSET_DIV = 1.25, 2.75;

function CPPieMenuMixin:UpdateBackgroundAssets(len, isValid)
	if not self.isSlicedPie then return end;
	local bgAlpha = Clamp(1 - (len + len/1.5), 0.5, 1)
	local activeAlpha = sqrt(sqrt(len))
	local activeColor = self.SliceColors[ isValid and 'Active' or 'Hilite' ];
	self.ActiveSlice:SetColor(activeColor)
	self.ActiveSlice:SetOpacity(activeAlpha)
	for slice in self.SlicePool:EnumerateActive() do
		slice:SetOpacity(bgAlpha)
	end
end

function CPPieMenuMixin:UpdateBackgroundFocus(index)
	if not self.isSlicedPie then return end;
	self.ActiveSlice:SetIndex(index, self:GetNumVisible())
end

function CPPieMenuMixin:UpdatePieSlices(isShown, numSlices)
	if not self.isSlicedPie then return end;
	if not isShown then
		self.ActiveSlice:SetOpacity(0)
		return;
	end
	self.SlicePool:ReleaseAll()
	local slices = numSlices or self:GetNumVisible()
	if ( slices == 0 ) then
		slices = 1;
		self.ActiveSlice:SetIndex(1, 1)
	end
	local width, height = self:GetSize()
	self:UpdateThemeFrame(slices)
	for i = 1, slices do
		local slice, newObj = self.SlicePool:Acquire()
		slice:SetOpacity(1)
		slice:SetPoint('CENTER')
		slice:SetText(nil)
		slice:UpdateSize(width, height)
		slice:SetTheme(self.isThemed)
		slice:SetColor(self.SliceColors.Normal)
		slice:SetIndex(i, slices)
		slice:SynchronizeAnimation(self.ActiveSlice)
		slice:Show()
		if newObj then
			slice:SetTextSize(self.sliceTextSize)
			slice:SetTextAlpha(self.sliceTextAlpha)
		end
	end
end

function CPPieMenuMixin:UpdatePieSliceSize(width, height)
	if not self.isSlicedPie then return end;
	local maskFraction = self.isThemed and THEME_FRACTION or BG_FRACTION;
	self.InnerMask:SetSize(width * maskFraction, height * maskFraction)
	self:UpdateThemeFrameSize(width, height)
	self.ActiveSlice:UpdateSize(width, height)
	if not self.SlicePool then return end;
	for slice in self.SlicePool:EnumerateActive() do
		slice:UpdateSize(width, height)
	end
end

function CPPieMenuMixin:GetSlice(index)
	for slice in self.SlicePool:EnumerateActive() do
		if ( slice:GetID() == index ) then
			return slice;
		end
	end
end

function CPPieMenuMixin:GetSliceTextSize()
	return self.sliceTextSize or select(2, self.ActiveSlice.Text:GetFont())
end

function CPPieMenuMixin:SetSliceText(index, text)
	local slice = self:GetSlice(index)
	if slice then
		slice:SetText(text)
		return true;
	end
end

function CPPieMenuMixin:SetSliceTextSize(size)
	self.sliceTextSize = size;
	for slice in self.SlicePool:EnumerateActive() do
		slice:SetTextSize(size)
	end
	self.ActiveSlice:SetTextSize(size)
end

function CPPieMenuMixin:SetSliceTextAlpha(a)
	self.sliceTextAlpha = a;
	for slice in self.SlicePool:EnumerateActive() do
		slice:SetTextAlpha(a)
	end
	self.ActiveSlice:SetTextAlpha(a)
end

function CPPieMenuMixin:SetActiveSliceText(text)
	self.ActiveSlice:SetText(text)
end

---------------------------------------------------------------
-- Hub icon
---------------------------------------------------------------
function CPPieMenuMixin:GetHubIcon()
	local hub = self.HubIcon;
	if not hub then
		hub = self:CreateTexture(nil, 'ARTWORK')
		hub:SetPoint('CENTER')
		hub:SetSize(HUB_ICON_SIZE, HUB_ICON_SIZE)
		hub.SetTexture = LibStub('ConsolePortActionButton').SkinUtility.SetTexture;

		hub.Mask = self:CreateMaskTexture(nil, 'ARTWORK')
		hub.Mask:SetTexture(CPAPI.GetAsset([[Textures\Button\Mask]]), 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		hub.Mask:SetAllPoints(hub)
		hub:AddMaskTexture(hub.Mask)

		hub.Border = self:CreateTexture(nil, 'OVERLAY')
		hub.Border:SetPoint('CENTER', hub, 'CENTER', -1, 0)
		hub.Border:SetSize(HUB_ICON_SIZE * HUB_ICON_BORDER, HUB_ICON_SIZE * HUB_ICON_BORDER)
		CPAPI.SetAtlas(hub.Border, 'ring-metallight')
		self.HubIcon = hub;
	end
	return hub;
end

-- @param texture : icon to draw in the center of the pie, as an action
--                  button takes it; nil to clear
-- @param color   : border color, the accent color when omitted
function CPPieMenuMixin:SetHubIcon(texture, color)
	local isShown = texture ~= nil;
	local hub = isShown and self:GetHubIcon() or self.HubIcon;
	if not hub then return end;
	hub:SetTexture(texture)
	hub:SetShown(isShown)
	hub.Border:SetShown(isShown)
	hub.Border:SetVertexColor((color or self.SliceColors.Accent):GetRGB())
end

---------------------------------------------------------------
-- Theme frame
---------------------------------------------------------------
function CPPieMenuMixin:CreateThemePiece(piece, sublevel, color)
	local texture = self:CreateTexture(nil, 'BACKGROUND', nil, sublevel)
	texture:SetTexture(GetThemeAsset(piece))
	texture:SetVertexColor(color:GetRGB())
	texture:SetPoint('CENTER')
	texture:SetSize(self:GetWidth() * THEME_FRACTION, self:GetHeight() * THEME_FRACTION)
	return texture;
end

function CPPieMenuMixin:GetThemeFrame()
	local frame = self.ThemeFrame;
	if not frame then
		frame = { Rings = {}; Spokes = {} };
		frame.Rings.Fill = self:CreateThemePiece('FrameFill', -3, THEME_FRAME.Fill)
		for level, tone in ipairs(THEME_FRAME_TONES) do
			frame.Rings[tone] = self:CreateThemePiece('Frame' .. tone, level * 2 - 1, THEME_FRAME[tone])
		end
		self.ThemeFrame = frame;
	end
	return frame;
end

function CPPieMenuMixin:GetThemeSpoke(frame, index)
	local spoke = frame.Spokes[index];
	if not spoke then
		spoke = {};
		for level, tone in ipairs(THEME_FRAME_TONES) do
			spoke[tone] = self:CreateThemePiece('Spoke' .. tone, level * 2, THEME_FRAME[tone])
		end
		frame.Spokes[index] = spoke;
	end
	return spoke;
end

-- @return angle : middle of the slice in radians, counterclockwise from the right
function CPPieMenuMixin:GetThemeAngle(index, slices)
	local x, y = self:GetCoordsForIndex(index, slices, 1)
	return atan2(y, x)
end

function CPPieMenuMixin:IsThemed()
	return not not self.isThemed;
end

-- @return hole, rim : radii of a wheel cell, as fractions of the fill texture
function CPPieMenuMixin:GetThemeCellBounds()
	return THEME_CELL_HOLE, THEME_CELL_RIM;
end

-- @return scale : factor that fits the themed ring and its callouts in the space of the Storm ring
function CPPieMenuMixin:GetThemeFit()
	return ( self.isSlicedPie and IsThemed() ) and SLICE_FRACTION / LINE_OFFSET_DIV * LINE_MUL / THEME_LINE_ELBOW or 1;
end

-- @return reach  : outer edge that items may move out to when crowded
-- @return gutter : width kept free between neighbouring items, for the spoke and the wedge's edges
-- Both as fractions of the ring's radius.
function CPPieMenuMixin:GetItemReach()
	if self.isSlicedPie and IsThemed() then
		return THEME_ITEM_REACH, THEME_ITEM_GUTTER;
	end
	return 1;
end

function CPPieMenuMixin:UpdateTheme()
	self.isThemed = IsThemed()
	if self.StickySlice then
		self.StickySlice:SetTheme(self.isThemed)
	end
	if self.ActiveSlice then
		self.ActiveSlice:SetTheme(self.isThemed)
	end
	for slice in self.SlicePool:EnumerateActive() do
		slice:SetTheme(self.isThemed)
	end
	self:UpdateThemeFrame(math.max(self.SlicePool:GetNumActive(), 1))

	local wrap = 'CLAMPTOBLACKADDITIVE';
	self.InnerMask:SetTexture(self.isThemed and GetThemeAsset('CellFill') or CPAPI.GetAsset([[Textures\Pie\Pie_InnerMask]]), wrap, wrap)
	self:UpdatePieSliceSize(self:GetSize())
end

function CPPieMenuMixin:UpdateThemeFrame(slices)
	if not self.isThemed and not self.ThemeFrame then return end;
	local frame = self:GetThemeFrame()
	for _, ring in pairs(frame.Rings) do
		ring:SetShown(self.isThemed)
	end
	local half = PI / slices;
	for index = 1, math.max(slices, #frame.Spokes) do
		local shown = self.isThemed and slices > 1 and index <= slices;
		local spoke = ( shown or frame.Spokes[index] ) and self:GetThemeSpoke(frame, index)
		for _, texture in pairs(spoke or {}) do
			texture:SetShown(shown)
			if shown then
				texture:SetRotation(self:GetThemeAngle(index, slices) + half - PI / 2)
			end
		end
	end
end

function CPPieMenuMixin:UpdateThemeFrameSize(width, height)
	local frame = self.ThemeFrame;
	if not frame then return end;
	local artWidth, artHeight = width * THEME_FRACTION, height * THEME_FRACTION;
	for _, ring in pairs(frame.Rings) do
		ring:SetSize(artWidth, artHeight)
	end
	for _, spoke in ipairs(frame.Spokes) do
		for _, texture in pairs(spoke) do
			texture:SetSize(artWidth, artHeight)
		end
	end
end

---------------------------------------------------------------
-- Slice color settings
---------------------------------------------------------------
CPPieMenuMixin.SliceColors = {
	Normal = db.Variables('radialNormalColor'):GetObject();
	Active = db.Variables('radialActiveColor'):GetObject();
	Hilite = db.Variables('radialHiliteColor'):GetObject();
	Sticky = db.Variables('radialStickyColor'):GetObject();
	Accent = db.Variables('radialAccentColor'):GetObject();
};

local SharedColorMutex;
function CPPieMenuMixin:UpdateColorSettings()
	local function UpdateLocalColors()
		self:UpdateTheme()
		if self.StickySlice then
			self.StickySlice:SetColor(self.SliceColors.Sticky)
		end
		if self.ActiveSlice then
			self.ActiveSlice:SetColor(self.SliceColors.Active)
			self.ActiveSlice:SetOpacity(0)
			self.ActiveSlice.Separator1:SetTexture(CPAPI.GetAsset([[Textures\Pie\Pie_Separator_Active.png]]))
			self.ActiveSlice.Separator2:SetTexture(CPAPI.GetAsset([[Textures\Pie\Pie_Separator_Active.png]]))
			self.ActiveSlice:SetSeparatorColor(self.SliceColors.Hilite:GetRGBA())
		end
		for slice in self.SlicePool:EnumerateActive() do
			slice:SetColor(self.SliceColors.Normal)
		end
	end

	local function UpdateSharedColors()
		if IsThemed() then
			return Mixin(self.SliceColors, THEME_COLORS)
		end
		self.SliceColors.Normal = CPAPI.CreateColorFromHexString(db('radialNormalColor'))
		self.SliceColors.Active = CPAPI.CreateColorFromHexString(db('radialActiveColor'))
		self.SliceColors.Hilite = CPAPI.CreateColorFromHexString(db('radialHiliteColor'))
		self.SliceColors.Sticky = CPAPI.CreateColorFromHexString(db('radialStickyColor'))
		self.SliceColors.Accent = CPAPI.CreateColorFromHexString(db('radialAccentColor'))
	end

	if not SharedColorMutex then
		SharedColorMutex = true;
		UpdateSharedColors()
		RunNextFrame(function()
			SharedColorMutex = nil;
			UpdateLocalColors()
		end)
	else
		RunNextFrame(UpdateLocalColors)
	end
end

function CPPieMenuMixin:RegisterColorCallbacks()
	db:RegisterCallbacks(self.UpdateColorSettings, self,
		'OnDataLoaded',
		'Settings/radialTheme',
		'Settings/radialNormalColor',
		'Settings/radialActiveColor',
		'Settings/radialHiliteColor',
		'Settings/radialStickyColor',
		'Settings/radialAccentColor'
	);
end

---------------------------------------------------------------
-- Pie slice mixin
---------------------------------------------------------------
CPPieSliceMixin = {};

function CPPieSliceMixin:OnPreLoad()
	self:SetColor(CPPieMenuMixin.SliceColors.Normal)
	self:Lower()
end

function CPPieSliceMixin:SetIndex(index, numActive)
	if not index then return end;
	local startAngle, endAngle, centerAngle = self:GetParent():GetBoundingRadiansForIndex(index, numActive)
	local enableMasking = not numActive or numActive > 1;
	if ( numActive == 0 ) then return end;
	self.index, self.centerAngle, self.numActive = index, centerAngle, numActive;
	self:RotateMasks(enableMasking, startAngle, endAngle)
	self:RotateTheme(enableMasking)
	self:RotateLines(centerAngle)
	self:SetID(index)
end

function CPPieSliceMixin:RotateMasks(enableMasking, startAngle, endAngle)
	self.RectMask1:SetRotation(startAngle)
	self.RectMask2:SetRotation(endAngle)
	self.RectMask1:SetShown(enableMasking)
	self.RectMask2:SetShown(enableMasking)
	self.Separator1:SetRotation(startAngle)
	self.Separator2:SetRotation(endAngle - math.pi)
	self:UpdateSeparators(enableMasking)
end

function CPPieSliceMixin:UpdateSeparators(enableMasking)
	local shown = not self.isThemed and not not enableMasking;
	self.Separator1:SetShown(shown)
	self.Separator2:SetShown(shown)
end

function CPPieSliceMixin:RotateLines(centerAngle)
	if not centerAngle then return end;
	local radius, reach, tail, gap = self:GetWidth() / LINE_OFFSET_DIV, LINE_MUL, 0;
	if self.isThemed then
		local scale = self.themeScale or 1;
		radius, reach = self:GetParent():GetWidth() * THEME_LINE_START, THEME_LINE_ELBOW / THEME_LINE_START;
		tail, gap = THEME_LINE_TAIL * scale, THEME_LABEL_GAP * scale;
	end

	local startX, startY = -(radius * math.cos(centerAngle)), (radius * math.sin(centerAngle));
	local endX, endY = startX * reach, startY * reach;

	-- String metrics are secret when the text is secret.
	local flatDirection = (endX < 1) and -1 or 1;
	local textWidth = CPAPI.Scrub(self.Text:GetStringWidth()) or radius / 4;
	local flatLength = self:GetParent().flatLineLength or ( gap and textWidth + tail * 2 or textWidth * LINE_MUL );
	local textYDelta = (endY < 1) and -1 or 1;
	local textYOffset = CPAPI.Scrub(self.Text:GetStringHeight()) or select(2, self.Text:GetFont());
	if gap then
		textYOffset = textYOffset / 2 + gap;
	end
	local flipLines = startX > endX;
	local textPoint = flipLines and 'RIGHT' or 'LEFT';
	self.labelSide, self.labelOffset = textPoint, textYDelta * textYOffset;

	self.Line1:SetStartPoint('CENTER', startX, startY)
	self.Line1:SetEndPoint('CENTER', endX, endY)
	self.Line2:SetStartPoint('CENTER', endX, endY)
	self.Line2:SetEndPoint('CENTER', endX + flatDirection * flatLength, endY)
	self.Text:ClearAllPoints()
	self.Text:SetPoint(textPoint, self.Line2, textPoint, flatDirection * tail, textYDelta * textYOffset)
	self.Text:SetJustifyH(textPoint)

	self.Line1:SetTexCoord(0, 1, flipLines and 1 or 0, flipLines and 0 or 1)
	self.Line2:SetTexCoord(0, 1, flipLines and 1 or 0, flipLines and 0 or 1)

	local callout = self.ThemeCallout;
	if not callout then return end;
	callout.Stroke1:SetStartPoint('CENTER', startX, startY)
	callout.Stroke1:SetEndPoint('CENTER', endX, endY)
	callout.Stroke2:SetStartPoint('CENTER', endX, endY)
	callout.Stroke2:SetEndPoint('CENTER', endX + flatDirection * flatLength, endY)
	callout.Stroke2:SetTexCoord(0, 1, flipLines and 1 or 0, flipLines and 0 or 1)
	callout.StrokeDot:SetPoint('CENTER', endX, endY)
	callout.Dot:SetPoint('CENTER', endX, endY)
end

function CPPieSliceMixin:SetColor(color)
	self.color = color;
	self:SetVertexColor(color.r, color.g, color.b)
	self:SetOpacity(color.a)
end

function CPPieSliceMixin:SetOpacity(a)
	self:SetAlpha(Clamp(a, 0, self.color.a))
end

function CPPieSliceMixin:SetVertexColor(r, g, b)
	self.Slice:SetVertexColor(r, g, b)
	self:SetThemeColor(r, g, b)
	if self.lineColor then
		self:SetLineColor(self.lineColor:GetRGB())
	else
		self:SetLineColor(r, g, b)
	end
	if not self.isActiveSlice then
		self:SetSeparatorColor(r, g, b, 0.25)
	end
end

function CPPieSliceMixin:SetLineColorOverride(color)
	self.lineColor = color;
	if color then
		self:SetLineColor(color:GetRGB())
	end
end

function CPPieSliceMixin:UpdateSize(width, height)
	if not width or not height then
		width, height = self:GetParent():GetSize()
	end
	local fillFraction = ( self.isThemed and self.CellMask ) and THEME_FRACTION or BG_FRACTION;
	self:SetSize(width * SLICE_FRACTION, height * SLICE_FRACTION)
	self:UpdateThemeSize(width, height)
	self.Slice:SetSize(width * fillFraction, height * fillFraction)
	self.Separator1:SetSize(width * BG_FRACTION, height * BG_FRACTION)
	self.Separator2:SetSize(width * BG_FRACTION, height * BG_FRACTION)
	self.RectMask1:SetSize(width * MASK_FRACTION, height * MASK_FRACTION)
	self.RectMask2:SetSize(width * MASK_FRACTION, height * MASK_FRACTION)
end

---------------------------------------------------------------
-- Pie slice theme
---------------------------------------------------------------
function CPPieSliceMixin:IsWedge()
	return self.isActiveSlice or self:GetParent().StickySlice == self;
end

function CPPieSliceMixin:CreateThemePiece(piece, sublevel)
	local texture = self:CreateTexture(nil, 'BORDER', nil, sublevel)
	texture:SetTexture(GetThemeAsset(piece))
	texture:SetPoint('CENTER')
	return texture;
end

function CPPieSliceMixin:CreateThemeMasks()
	local masks = {};
	for side = 1, 2 do
		local mask = self:CreateMaskTexture()
		mask:SetTexture(GetThemeAsset('HalfMask'), 'CLAMPTOWHITE', 'CLAMPTOWHITE')
		masks[side] = mask;
	end
	return masks;
end

function CPPieSliceMixin:GetThemeWedge()
	local wedge = self.ThemeWedge;
	if not wedge then
		wedge = { Arcs = {}; Start = {}; End = {}; Masks = {}; Pieces = {}; Rim = CreateColor(1, 1, 1) };
		for pair = 1, #THEME_ARC_INSETS do
			wedge.Masks[pair] = self:CreateThemeMasks()
		end
		for level, tone in ipairs(THEME_ARC_TONES) do
			local arc = self:CreateThemePiece('Arc' .. tone, level * 2 - 2)
			for _, mask in ipairs(wedge.Masks[level < 3 and 1 or 2]) do
				arc:AddMaskTexture(mask)
			end
			wedge.Arcs[tone] = arc;
			if ( level > 1 ) then
				wedge.Start[tone] = self:CreateThemePiece('Edge' .. tone .. 'Start', level * 2 - 1)
				wedge.End[tone]   = self:CreateThemePiece('Edge' .. tone .. 'End', level * 2 - 1)
			end
		end
		for _, group in ipairs({ wedge.Arcs, wedge.Start, wedge.End }) do
			for tone, texture in pairs(group) do
				wedge.Pieces[texture] = tone;
				if ( tone == 'Stroke' ) then
					texture:SetVertexColor(THEME_STROKE:GetRGBA())
				end
			end
		end
		self.ThemeWedge = wedge;
	end
	return wedge;
end

local NO_PIECES = {};
function CPPieSliceMixin:EnumerateThemeWedge()
	return pairs(self.ThemeWedge and self.ThemeWedge.Pieces or NO_PIECES)
end

function CPPieSliceMixin:SetTheme(isThemed)
	if ( self.isThemed == isThemed ) then return end;
	self.isThemed = isThemed;
	self.Slice:SetShown(not isThemed or self.CellMask ~= nil)
	self:UpdateSeparators(self.themeMasking)
	self.Line1:SetTexture(isThemed and GetThemeAsset('Line') or CPAPI.GetAsset([[Textures\Pie\Pie_Line1]]))
	self.Line2:SetTexture(isThemed and GetThemeAsset('LineFade') or CPAPI.GetAsset([[Textures\Pie\Pie_Line2]]))
	if ( isThemed and self:IsWedge() and not self.ThemeWedge ) then
		self:GetThemeWedge()
		self:SetThemeColor(self.color.r, self.color.g, self.color.b)
	end
	for texture in self:EnumerateThemeWedge() do
		texture:SetShown(isThemed)
	end
	self:UpdateThemeCell()
	self:UpdateThemeCallout()
	self:UpdateSize()
	self:UpdateThemeText()
end

---------------------------------------------------------------
-- Pie slice theme callout
---------------------------------------------------------------
-- A dark stroke under the label lines and a dot on their joint.
function CPPieSliceMixin:GetThemeCallout()
	local callout = self.ThemeCallout;
	if not callout then
		callout = {
			Stroke1   = self:CreateLine(nil, 'BACKGROUND', nil, -8);
			Stroke2   = self:CreateLine(nil, 'BACKGROUND', nil, -8);
			StrokeDot = self:CreateTexture(nil, 'BACKGROUND', nil, -8);
			Dot       = self:CreateTexture(nil, 'BACKGROUND', nil, -5);
		};
		callout.Stroke1:SetTexture(GetThemeAsset('Line'))
		callout.Stroke2:SetTexture(GetThemeAsset('LineFade'))
		callout.StrokeDot:SetTexture(GetThemeAsset('Dot'))
		callout.Dot:SetTexture(GetThemeAsset('Dot'))
		for _, stroke in ipairs({ callout.Stroke1, callout.Stroke2, callout.StrokeDot }) do
			stroke:SetVertexColor(THEME_STROKE:GetRGB())
		end
		callout.Dot:SetVertexColor(self.Line1:GetVertexColor())
		self.ThemeCallout = callout;
		self:UpdateThemeCalloutSize()
	end
	return callout;
end

function CPPieSliceMixin:UpdateThemeCalloutSize()
	local callout, scale = self.ThemeCallout, self.themeScale or 1;
	if not callout then return end;
	local stroke, width = THEME_LINE_STROKE * scale, THEME_LINE_WIDTH * scale;
	callout.Stroke1:SetThickness(stroke)
	callout.Stroke2:SetThickness(stroke)
	callout.StrokeDot:SetSize(stroke, stroke)
	callout.Dot:SetSize(width, width)
end

function CPPieSliceMixin:UpdateThemeCallout()
	local shown = not not ( self.isThemed and self.textEnabled );
	if not ( shown or self.ThemeCallout ) then return end;
	for _, region in pairs(self:GetThemeCallout()) do
		region:SetShown(shown)
		region:SetAlpha(self.textAlpha or 1)
	end
end

function CPPieSliceMixin:UpdateThemeText()
	local wedge = self.ThemeWedge;
	local color = self.isThemed and ( wedge and wedge.Rim or THEME_LABEL ) or HIGHLIGHT_FONT_COLOR;
	self.Text:SetTextColor(color:GetRGB())
end

function CPPieSliceMixin:UpdateThemeSize(width, height)
	local scale = width * THEME_FRACTION / THEME_ART;
	self.themeScale = scale;
	self.Line1:SetThickness(self.isThemed and THEME_LINE_WIDTH * scale or 10)
	self.Line2:SetThickness(self.isThemed and THEME_LINE_WIDTH * scale or 10)
	self:UpdateThemeCalloutSize()
	local artWidth, artHeight = width * THEME_FRACTION, height * THEME_FRACTION;
	if self.CellMask then
		local fraction = self.isThemed and THEME_FRACTION or self.cellHole;
		self.CellMask:SetSize(width * fraction, height * fraction)
	end
	for _, mask in ipairs(self.ThemeCell or {}) do
		mask:SetSize(artWidth, artHeight)
	end
	for texture in self:EnumerateThemeWedge() do
		texture:SetSize(artWidth, artHeight)
	end
	for _, masks in ipairs(self.ThemeWedge and self.ThemeWedge.Masks or {}) do
		for _, mask in ipairs(masks) do
			mask:SetSize(artWidth, artHeight)
		end
	end
	self:RotateTheme(self.themeMasking)
end

local function PlaceThemeMask(mask, angle, inset, shown)
	mask:SetShown(shown)
	mask:ClearAllPoints()
	mask:SetPoint('CENTER', -sin(angle) * inset, cos(angle) * inset)
	mask:SetRotation(angle)
end

local function PlaceThemeMasks(masks, first, last, inset, shown)
	PlaceThemeMask(masks[1], first, inset, shown)
	PlaceThemeMask(masks[2], last - PI, inset, shown)
end

function CPPieSliceMixin:RotateTheme(enableMasking)
	local wedge, cell = self.ThemeWedge, self.ThemeCell;
	self.themeMasking = enableMasking;
	if not ( wedge or cell ) or not self.index or not self.numActive then return end;
	local scale = self.themeScale or 1;
	local half  = PI / self.numActive;
	local first = self:GetParent():GetThemeAngle(self.index, self.numActive) - half;
	local last  = first + half * 2;
	if cell then
		PlaceThemeMasks(cell, first, last, THEME_CELL_INSET * scale, enableMasking)
	end
	if not wedge then return end;
	for pair, masks in ipairs(wedge.Masks) do
		PlaceThemeMasks(masks, first, last, THEME_ARC_INSETS[pair] * scale, enableMasking)
	end
	for _, edge in pairs(wedge.Start) do
		edge:SetShown(self.isThemed and enableMasking)
		edge:SetRotation(first - PI / 2)
	end
	for _, edge in pairs(wedge.End) do
		edge:SetShown(self.isThemed and enableMasking)
		edge:SetRotation(last - PI / 2)
	end
end

---------------------------------------------------------------
-- Pie slice cell fill
---------------------------------------------------------------
-- Turns the slice into a fill that shrinks toward the hub
-- through the texture coordinates of self.Slice.
-- @param holeFraction : size of the hub in the default look, relative to the pie
function CPPieSliceMixin:SetCellFill(holeFraction)
	if not self.CellMask then
		self.CellMask = self:CreateMaskTexture()
		self.CellMask:SetPoint('CENTER')
		self.Slice:AddMaskTexture(self.CellMask)
	end
	self.cellHole, self.cellThemed = holeFraction, nil;
	self.Slice:Show()
	self:UpdateThemeCell()
	self:UpdateSize()
end

function CPPieSliceMixin:UpdateThemeCell()
	local mask, fill, isThemed = self.CellMask, self.Slice, not not self.isThemed;
	if not mask or ( self.cellThemed == isThemed ) then return end;
	self.cellThemed = isThemed;

	local wrap = isThemed and 'CLAMPTOBLACKADDITIVE' or 'CLAMPTOWHITE';
	mask:SetTexture(isThemed and GetThemeAsset('CellFill') or CPAPI.GetAsset([[Textures\Pie\Pie_RingMask]]), wrap, wrap)
	fill:SetTexture(isThemed and GetThemeAsset('CellFill') or CPAPI.GetAsset([[Textures\Pie\Pie_Background]]))

	if not ( isThemed or self.ThemeCell ) then return end;
	self.ThemeCell = self.ThemeCell or self:CreateThemeMasks()
	local rects, halves = { self.RectMask1, self.RectMask2 }, self.ThemeCell;
	for _, mask in ipairs(isThemed and rects or halves) do
		fill:RemoveMaskTexture(mask)
	end
	for _, mask in ipairs(isThemed and halves or rects) do
		fill:AddMaskTexture(mask)
	end
	fill:SetAlpha(isThemed and THEME_CELL_ALPHA or 1)
end

function CPPieSliceMixin:SetThemeColor(r, g, b)
	local wedge = self.ThemeWedge;
	if not wedge or CPAPI.IsSecret(r) then return end;
	if ( wedge.r == r and wedge.g == g and wedge.b == b ) then return end;
	wedge.r, wedge.g, wedge.b = r, g, b;

	local rim = wedge.Rim;
	rim:SetRGB(
		r + ( 1 - r ) * THEME_RIM_LIGHTEN,
		g + ( 1 - g ) * THEME_RIM_LIGHTEN,
		b + ( 1 - b ) * THEME_RIM_LIGHTEN);
	for texture, tone in pairs(wedge.Pieces) do
		if ( tone == 'Gold' ) then
			texture:SetVertexColor(r, g, b)
		elseif ( tone == 'Rim' ) then
			texture:SetVertexColor(rim:GetRGB())
		elseif ( tone == 'Fill' ) then
			texture:SetVertexColor(r * THEME_FILL_DARKEN, g * THEME_FILL_DARKEN, b * THEME_FILL_DARKEN)
		end
	end
	if self.isThemed then
		self:UpdateThemeText()
	end
end

function CPPieSliceMixin:SynchronizeAnimation(other)
	self.BgAnim:Restart(false, other.BgAnim:GetElapsed())
end

function CPPieSliceMixin:SetLineColor(r, g, b)
	self.Line1:SetVertexColor(r, g, b)
	self.Line2:SetVertexColor(r, g, b)
	if self.ThemeCallout then
		self.ThemeCallout.Dot:SetVertexColor(r, g, b)
	end
end

function CPPieSliceMixin:SetSeparatorColor(r, g, b, a)
	self.Separator1:SetVertexColor(r, g, b, a)
	self.Separator2:SetVertexColor(r, g, b, a)
end

function CPPieSliceMixin:SetText(text)
	local isTextEnabled = text and ( CPAPI.IsSecret(text) or (text:trim()) ~= '' );
	self.Line1:SetShown(isTextEnabled)
	self.Line2:SetShown(isTextEnabled)
	self.Text:SetShown(isTextEnabled)
	self.Text:SetText(text)
	self.textEnabled = isTextEnabled;
	self:UpdateThemeCallout()
	if isTextEnabled then
		self:RotateLines(self.centerAngle)
	end
end

function CPPieSliceMixin:SetTextAlpha(a)
	if not a then return end;
	self.Text:SetAlpha(a)
	self.Line1:SetAlpha(a)
	self.Line2:SetAlpha(a)
	self.textAlpha = a;
	self:UpdateThemeCallout()
end

function CPPieSliceMixin:SetTextSize(size)
	if not size then return end;
	local font, _, flags = self.Text:GetFont()
	self.Text:SetFont(font, size, flags)
end

function CPPieSliceMixin:GetText()
	return self.Text:GetText()
end