local Clamp, atan2, sqrt, _, db = Clamp, math.atan2, math.sqrt, ...;
local ARROW_SIZE_W_FRACTION, ARROW_SIZE_H_FRACTION, BG_POINT_INSET = 0.1, 0.8, 422/500;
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
	end
end


-- Both the original menu and the other sliced rings render this artwork.
CPMenuRingBackgroundMixin = {}
local Backdrop = CPMenuRingBackgroundMixin
function Backdrop:GetSpecializationVisual(specID) specID = specID or CPAPI.GetSpecialization();
    local visual = self.SpecializationVisuals[specID];
    local atlas = visual and ('talents-background-%s'):format(visual)
    if atlas and C_Texture.GetAtlasInfo(atlas) then
        return atlas, true;
    end
    return CPAPI.GetAsset([[Art\Background\%s]]):format(CPAPI.GetClassFile()), false;
end

Backdrop.SpecializationVisuals = {
	-- DK
	[0250] = 'deathknight-blood';
	[0251] = 'deathknight-frost';
	[0252] = 'deathknight-unholy';

	-- DH
	[0577] = 'demonhunter-havoc';
	[0581] = 'demonhunter-vengeance';

	-- Druid
	[0102] = 'druid-balance';
	[0103] = 'druid-feral';
	[0104] = 'druid-guardian';
	[0105] = 'druid-restoration';

	-- Evoker
	[1467] = 'evoker-devastation';
	[1468] = 'evoker-preservation';
	[1473] = 'evoker-augmentation';

	-- Hunter
	[0253] = 'hunter-beastmastery';
	[0254] = 'hunter-marksmanship';
	[0255] = 'hunter-survival';

	-- Mage
	[0062] = 'mage-arcane';
	[0063] = 'mage-fire';
	[0064] = 'mage-frost';

	-- Monk
	[0268] = 'monk-brewmaster';
	[0269] = 'monk-windwalker';
	[0270] = 'monk-mistweaver';

	-- Paladin
	[0065] = 'paladin-holy';
	[0066] = 'paladin-protection';
	[0070] = 'paladin-retribution';

	-- Priest
	[0256] = 'priest-discipline';
	[0257] = 'priest-holy';
	[0258] = 'priest-shadow';

	-- Rogue
	[0259] = 'rogue-assassination';
	[0260] = 'rogue-outlaw';
	[0261] = 'rogue-subtlety';

	-- Shaman
	[0262] = 'shaman-elemental';
	[0263] = 'shaman-enhancement';
	[0264] = 'shaman-restoration';

	-- Warlock
	[0265] = 'warlock-affliction';
	[0266] = 'warlock-demonology';
	[0267] = 'warlock-destruction';

	-- Warrior
	[0071] = 'warrior-arms';
	[0072] = 'warrior-fury';
	[0073] = 'warrior-protection';
};

function Backdrop:GetTargetOffsets(target)
	local relScale = self:GetEffectiveScale() / target:GetEffectiveScale();
	local targetX, targetY = target:GetCenter();
	if targetX and targetY and relScale > 0 then return targetX / relScale, targetY / relScale end
end

function Backdrop:UpdateSpecializationArt()
	local visual, isAtlas = self:GetSpecializationVisual()
	if isAtlas then
		self.Background:SetTexCoord(0, 1, 0, 1)
		self.Background:SetAtlas(visual, true)
	else
		self.Background:SetTexCoord(0, 1, 0, 0.8)
		self.Background:SetTexture(visual)
	end
end

do
	local x, y = 4, 5;
	function Backdrop:InterpolatePoints(config, center)
		local pF = { self:GetPoint()            };
		local p1 = { self.Gradient:GetPoint(1)  };
		local p2 = { self.Gradient:GetPoint(2)  };
		local lt = { self.TopLine:GetPoint()    };
		local lb = { self.BottomLine:GetPoint() };
		local duration, elapsed = 1.0, 0.0;

		local targetX, targetY
		if not self.followRing then
			targetX, targetY = self:GetTargetOffsets(center)
			if not targetX then return self:SetScript('OnUpdate', nil) end
			if not pF[1] then pF = { 'CENTER', UIParent, 'BOTTOMLEFT', targetX, targetY } end
		end

		self:SetScript("OnUpdate", function(self, dt)
			elapsed = elapsed + dt;
			local t = math.min(elapsed / duration, 1);
			p1[x], p1[y] = Lerp(p1[x], config.tlX, t), Lerp(p1[y], config.tlY, t)
			p2[x], p2[y] = Lerp(p2[x], config.brX, t), Lerp(p2[y], config.brY, t)
			lt[y], lb[y] = Lerp(lt[y], config.ltY, t), Lerp(lb[y], config.lbY, t)
			if not self.followRing then
				pF[x], pF[y] = Lerp(pF[x], targetX, t), Lerp(pF[y], targetY, t)
				self:SetPoint(unpack(pF))
			end
			self.Gradient:SetPoint(unpack(p1))
			self.Gradient:SetPoint(unpack(p2))
			self.TopLine:SetPoint(unpack(lt))
			self.BottomLine:SetPoint(unpack(lb))
			if t >= 1.0 then
				self:SetScript('OnUpdate', nil)
			end
		end)
	end

	-- Textures can only hold a limited number of masks, so swap
	-- between the ring and line masks instead of stacking them.
	function Backdrop:UpdateMasks(isRing)
		if ( self.isRingMasked == isRing ) then return end;
		local addMask    = isRing and self.InnerMask or self.LineMask;
		local removeMask = isRing and self.LineMask  or self.InnerMask;
		for _, texture in ipairs({self.Gradient, self.Background}) do
			if ( self.isRingMasked ~= nil ) then
				texture:RemoveMaskTexture(removeMask)
			end
			texture:AddMaskTexture(addMask)
		end
		self.isRingMasked = isRing;
	end

end
function Backdrop:NewRingLayout()
	return {
			tlX = -700, tlY =  350, brX =  700, brY = -350;
			ltY =  168, lbY = -184;
			isRing  = true;
			visible = false;
		}
end

function CPPieMenuMixin:MeasureMenuRingExtents(layout, scale)
	if not self:IsVisible() then return end
	local fL, fR = self:GetLeft(), self:GetRight();
	if not fL or not fR then return end
	for slice in self.SlicePool:EnumerateActive() do
		local rect = slice.Line2;
		local sL, sR = rect:GetLeft(), rect:GetRight();
		if sL and sR then fL, fR = math.min(fL, sL), math.max(fR, sR) end
	end
	local extent = (fR - fL) / (2 * (scale or 1));
	layout.tlX = -extent;
	layout.brX =  extent;
end

local function sizeRingBackground(ring, art)
    local width, height = ring:GetSize()
    if width > 0 and height > 0 then art:SetScale(math.min(width, height) / 450) end
end

function CPPieMenuMixin:ShowMenuRingBackground()
    local art = self.menuRingBackground
    if art and art.presented then return end
    if not art then
        art = CreateFrame('Frame', nil, self, 'CPMenuRingBackground')
        self.menuRingBackground = art
        art.followRing = true
        art.layout = art:NewRingLayout()
        art:SetPoint('CENTER', self, 'CENTER')
        art:UpdateMasks(true)
        art:SetScript('OnEvent', art.UpdateSpecializationArt)
    end
    art:SetFrameLevel(math.max(0, self:GetFrameLevel() - 1))
    art.presented = true
    sizeRingBackground(self, art)
    art:UpdateSpecializationArt()
    art:RegisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED')
    art:InterpolatePoints(art.layout, self)
end

function CPPieMenuMixin:CreateFramePool(template, mixin, resetterFunc)
	CPFocusPoolMixin.CreateFramePool(self, 'CheckButton', template, mixin, resetterFunc)
end

-- A shared, mouse-transparent band can finish closing after secure input is released.
local ringArt, lastRing
local makeTransition=db.Alpha.Transform
local function presentRing(ring,opening)
	local set = ring==ConsolePortUtilityToggle and ring:GetAttribute('state')
	if ring.skipRingPresentation or opening and set and set~='Smart' and tostring(set)~=tostring(CPAPI.DefaultRingSetID) then
		if lastRing==ring and ringArt then
			ringArt.open:Stop();ringArt.close:Stop();ringArt:Hide()
			lastRing=nil
		end
		return
	end
	if not (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) then return end
	if opening then
		if ring.immersionOpen or not ring:IsVisible() then return end
		ring.immersionOpen=true
		if not ring.immersionFade then
			ring.immersionFade,ring.immersionAlpha=makeTransition(ring,1,1,.72,1,.13)
		end
		local alpha=ring:GetAlpha()
		ring.immersionAlpha:SetFromAlpha(alpha*.72); ring.immersionAlpha:SetToAlpha(alpha)
		ring.immersionFade:Play()
		lastRing=ring
		if not ringArt then
			ringArt=CreateFrame('Frame',nil,UIParent)
			ringArt:EnableMouse(false)
			local band=ringArt:CreateTexture(nil,'ARTWORK')
			band:SetAllPoints(); band:SetTexture([[Interface\AddOns\ConsolePort\Assets\Textures\Pie\Pie_Band.blp]])
			ringArt.open=makeTransition(ringArt,.965,1,.25,0,.13)
			ringArt.close=makeTransition(ringArt,1,.955,.36,0,.12)
			local function finish() ringArt:Hide() end
			ringArt.open:SetScript('OnFinished',finish); ringArt.close:SetScript('OnFinished',finish)
		end
	else
		ring.immersionOpen=nil
		if ring.immersionFade then ring.immersionFade:Stop() end
		if not ringArt or lastRing~=ring then return end
		lastRing=nil
	end
	local x,y=ring:GetCenter()
	ringArt.open:Stop(); ringArt.close:Stop()
	if x and y then
		local scale=ring:GetEffectiveScale()/UIParent:GetEffectiveScale()
		ringArt:SetFrameStrata(ring:GetFrameStrata())
		ringArt:SetFrameLevel(ring:GetFrameLevel()+1)
		ringArt:SetSize(ring:GetWidth()*scale,ring:GetHeight()*scale)
		ringArt:ClearAllPoints(); ringArt:SetPoint('CENTER',UIParent,'BOTTOMLEFT',x*scale,y*scale)
	elseif opening then ringArt:Hide(); return end
	ringArt:Show()
	if opening then ringArt.open:Play() else ringArt.close:Play() end
end

function CPPieMenuMixin:OnPostShow()
	presentRing(self,true)
	if self.isSlicedPie and (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and self ~= ConsolePortMenuRing then self:ShowMenuRingBackground() end
	self:UpdatePieSlices(true)
end

function CPPieMenuMixin:OnPostHide()
	presentRing(self,false)
	if self.menuRingBackground then
		self.menuRingBackground.presented = nil
		self.menuRingBackground:SetScript('OnUpdate', nil)
		self.menuRingBackground:UnregisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED')
	end
	CPFocusPoolMixin.OnPostHide(self)
	self.Arrow:SetAlpha(0)
	self.BG:SetVertexColor(1, 1, 1, 0)
	self:UpdatePieSlices(false)
end

function CPPieMenuMixin:OnPostSizeChanged()
	if self.menuRingBackground then sizeRingBackground(self, self.menuRingBackground) end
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
	self.Arrow:SetAlpha(Clamp(len + len/1.5, 0, 1))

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
	for i = 1, slices do
		local slice, newObj = self.SlicePool:Acquire()
		slice:SetOpacity(1)
		slice:SetPoint('CENTER')
		slice:SetText(nil)
		slice:UpdateSize(width, height)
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
	self.InnerMask:SetSize(width * BG_FRACTION, height * BG_FRACTION)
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
		local art = self.menuRingBackground
		if art and art.presented and not art.extentsPending then
			art.extentsPending = true
			RunNextFrame(function()
				art.extentsPending = nil
				if art.presented then
					self:MeasureMenuRingExtents(art.layout, art:GetScale())
					if not art:GetScript('OnUpdate') then
						art.Gradient:SetPoint('TOPLEFT', art.layout.tlX, art.layout.tlY)
						art.Gradient:SetPoint('BOTTOMRIGHT', art.layout.brX, art.layout.brY)
					end
				end
			end)
		end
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
	self.index, self.centerAngle = index, centerAngle;
	self:RotateMasks(enableMasking, startAngle, endAngle)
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
	self.Separator1:SetShown(enableMasking)
	self.Separator2:SetShown(enableMasking)
end

function CPPieSliceMixin:RotateLines(centerAngle)
	if not centerAngle then return end;
	local radius = self:GetWidth() / LINE_OFFSET_DIV;

	local startX, startY = -(radius * math.cos(centerAngle)), (radius * math.sin(centerAngle));
	local endX, endY = startX * LINE_MUL, startY * LINE_MUL;

	-- String metrics are secret when the text is secret.
	local flatDirection = (endX < 1) and -1 or 1;
	local flatLength = self:GetParent().flatLineLength or (CPAPI.Scrub(self.Text:GetStringWidth()) or radius / 4) * LINE_MUL;
	local textYDelta = (endY < 1) and -1 or 1;
	local textYOffset = CPAPI.Scrub(self.Text:GetStringHeight()) or select(2, self.Text:GetFont());
	local flipLines = startX > endX;
	local textPoint = flipLines and 'RIGHT' or 'LEFT';
	self.labelSide, self.labelOffset = textPoint, textYDelta * textYOffset;

	self.Line1:SetStartPoint('CENTER', startX, startY)
	self.Line1:SetEndPoint('CENTER', endX, endY)
	self.Line2:SetStartPoint('CENTER', endX, endY)
	self.Line2:SetEndPoint('CENTER', endX + flatDirection * flatLength, endY)
	self.Text:ClearAllPoints()
	self.Text:SetPoint(textPoint, self.Line2, textPoint, 0, textYDelta * textYOffset)
	self.Text:SetJustifyH(textPoint)

	self.Line1:SetTexCoord(0, 1, flipLines and 1 or 0, flipLines and 0 or 1)
	self.Line2:SetTexCoord(0, 1, flipLines and 1 or 0, flipLines and 0 or 1)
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
	self:SetSize(width * SLICE_FRACTION, height * SLICE_FRACTION)
	self.Slice:SetSize(width * BG_FRACTION, height * BG_FRACTION)
	self.Separator1:SetSize(width * BG_FRACTION, height * BG_FRACTION)
	self.Separator2:SetSize(width * BG_FRACTION, height * BG_FRACTION)
	self.RectMask1:SetSize(width * MASK_FRACTION, height * MASK_FRACTION)
	self.RectMask2:SetSize(width * MASK_FRACTION, height * MASK_FRACTION)
end

function CPPieSliceMixin:SynchronizeAnimation(other)
	self.BgAnim:Restart(false, other.BgAnim:GetElapsed())
end

function CPPieSliceMixin:SetLineColor(r, g, b)
	self.Line1:SetVertexColor(r, g, b)
	self.Line2:SetVertexColor(r, g, b)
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
	if isTextEnabled then
		self:RotateLines(self.centerAngle)
	end
end

function CPPieSliceMixin:SetTextAlpha(a)
	if not a then return end;
	self.Text:SetAlpha(a)
	self.Line1:SetAlpha(a)
	self.Line2:SetAlpha(a)
end

function CPPieSliceMixin:SetTextSize(size)
	if not size then return end;
	local font, _, flags = self.Text:GetFont()
	self.Text:SetFont(font, size, flags)
end

function CPPieSliceMixin:GetText()
	return self.Text:GetText()
end
