local env, db, _, L = CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local WHITE_FONT_COLOR = WHITE_FONT_COLOR or CreateColor(1, 1, 1)
local ALT_MATCH        = 'ALT%-';
local ANI_DURATION     = 0.15;
local LINE_ALPHA       = 0.25;
local DIM_ALPHA        = 0.35;
local HEADER_WIDTH     = 300;
local MAX_COLUMNS      = 4;
local PAGE_MATCH       = '^bar:(%d+)$';
local RULE_TEST        = '[%s] 1';
local View = EnumUtil.MakeEnum('Hold', 'Layer', 'Shortcuts')
local ButtonLayout = {
	LEFT = {
		textPoint   = {'LEFT', 'LEFT', 40, 0};
		buttonPoint = {'LEFT', 0, 0};
		startAnchor = {'BOTTOMRIGHT', 0, 0};
		endAnchor   = {'BOTTOMLEFT', -160, 0};
		lineCoords  = db.SplineLine.lineBaseCoord.LEFT;
	};
	RIGHT = {
		textPoint   = {'RIGHT', 'RIGHT', -40, 0};
		buttonPoint = {'RIGHT', 0, 0};
		startAnchor = {'BOTTOMLEFT', 0, 0};
		endAnchor   = {'BOTTOMRIGHT', 160, 0};
		lineCoords  = db.SplineLine.lineBaseCoord.RIGHT;
	};
};

local function SetCvarTooltip(tooltip, cvarData, showNote)
	-- Anchor/show separately
	tooltip:SetText(cvarData.name)
	tooltip:AddLine(cvarData.desc, 1, 1, 1, 1)
	if showNote and cvarData.note then
		tooltip:AddLine('\n'..NOTE_COLON)
		tooltip:AddLine(cvarData.note, 1, 1, 1, 1)
	end
end

---------------------------------------------------------------
-- @param prefix : modifier prefixes of a layer, e.g. 'CTRL-SHIFT-'
-- @return glyphs : the buttons standing in for them
local function GetModifierGlyphs(prefix, large)
	local device, index, glyphs = db.Gamepad.Active, db.Gamepad.Index.Modifier, {};
	local inPressOrder = index.Layered[prefix] or db('layersOrdered');
	for token in prefix:gmatch('%u+%-') do
		local button = index.Prefix[token];
		if ( device and button ) then
			tinsert(glyphs, inPressOrder and #glyphs + 1 or 1,
				db.Hotkeys:GetButtonSlug(device, button, '', false, large, ''))
		end
	end
	return table.concat(glyphs, large and ' ' or '')
end

-- @param prefix : modifier prefixes of a layer
-- @return sequence : the prefixes one by one, in order
local function GetModifierSequence(prefix)
	local sequence = {};
	for token in prefix:gmatch('%u+%-') do
		sequence[#sequence + 1] = token;
	end
	return sequence;
end

---------------------------------------------------------------
-- @param binding : binding of an action button
-- @param page    : bar page to read it on
-- @return slot   : action slot the binding uses on that page
local function GetPagedSlot(binding, page)
	local slot = env.BindingInfo:GetActionButtonID(binding)
	if not slot then return end;
	local barID, index = db.Actionbar:GetFormattedIDs(slot)
	for _, rule in ipairs(db.Wiring:GetRules(barID)) do
		local rulePage = tonumber(rule.condition:match(PAGE_MATCH))
		local applies  = ( rulePage == page );
		if not ( rulePage or applies ) then
			applies = SecureCmdOptionParse(CPAPI.ConvertDriver(RULE_TEST:format(rule.condition)))
			if ( applies and db.Wiring:IsSpecialPage(rule.bar) ) then return end;
		end
		if applies then
			return db.Actionbar:GetSlotID(rule.bar, index)
		end
	end
	if ( page > 1 and barID == db.Wiring:GetKeyboardMain() ) then
		return db.Actionbar:GetSlotID(page, index)
	end
	return slot;
end

---------------------------------------------------------------
local Base    = env.BindingInfoMixin;
local Binding = CreateFromMixins(Base);
local previewPage;
---------------------------------------------------------------
function Binding:GetChordBinding(mod)
	return CPAPI.GetBindingAction(mod..self.baseBinding)
end

function Binding:GetBinding()
	if self.lent then
		return db.Shortcuts:GetBinding(self:GetBaseBinding())
	end
	return CPAPI.GetBindingAction(self:GetKeyChord());
end

function Binding:SetBinding(bindingID)
	if self.lent then
		db.Shortcuts:SetBinding(self:GetBaseBinding(), bindingID)
		return true;
	end
	return env:EditBinding(self:GetKeyChord(), bindingID)
end

function Binding:SetLent(lent)
	self.lent = lent;
end

function Binding:GetModifier()
	return self.mod or '';
end

function Binding:GetKeyChord()
	return self:GetModifier() .. self:GetBaseBinding();
end

function Binding:GetBaseBinding()
	return self.baseBinding;
end

function Binding:SetBaseBinding(binding)
	self.baseBinding = binding;
end

function Binding:SetModifier(modifier)
	self.mod = modifier or '';
end

function Binding:GetModifierSlug(modifier)
	return db.Gamepad.Index.Modifier.Active[modifier or self.mod];
end

function Binding:GetButtonSequence()
	local slug = self:GetModifierSlug()
	local combo = { self:GetBaseBinding() };
	if type(slug) == 'string' then
		tinsert(combo, 1, slug)
	end
	return table.concat(combo, '-'), self:GetModifier()
end

function Binding:SetReserved(reservedData)
	self.reservedData = reservedData;
end

function Binding:IsClickReserved(override)
	local reserved = override or self.reservedData;
	return reserved and reserved.cvar:match('Cursor');
end

function Binding:GetBindingInfo(skipActionInfo, skipTranspose, overrideActionID)
	local binding = self:GetBinding()
	if ( previewPage and binding and not overrideActionID ) then
		overrideActionID = GetPagedSlot(binding, previewPage)
		skipTranspose    = skipTranspose or overrideActionID ~= nil;
	end
	return Base.GetBindingInfo(self,
		binding,
		skipActionInfo,
		skipTranspose,
		overrideActionID
	);
end

---------------------------------------------------------------
local Button = CreateFromMixins(Binding)
---------------------------------------------------------------
function Button:OnLoad()
	self:SetFontString(self.Label)
end

function Button:SetupRegions(anchor)
	local set = ButtonLayout[anchor];

	local point, relativePoint, xOffset, yOffset = unpack(set.textPoint);
	self.Label:SetJustifyH(anchor)
	self.Label:ClearAllPoints()
	self.Label:SetPoint(point, self, relativePoint, xOffset, yOffset)

	point, xOffset, yOffset = unpack(set.buttonPoint)
	self.Icon:ClearAllPoints()
	self.Icon:SetPoint(point, xOffset, yOffset)

	self.Bottom:SetStartPoint(unpack(set.startAnchor))
	self.Bottom:SetEndPoint(unpack(set.endAnchor))
	self.Bottom:SetTexCoord(unpack(set.lineCoords))

	self.lineCoords = set.lineCoords;
end

function Button:SetBaseBinding(binding)
	local data = env:GetHotkeyData(binding, '', 64, 32)
	Binding.SetBaseBinding(self, binding)
	CPAPI.SetTextureOrAtlas(self.Icon, data.button)
end

function Button:UpdateState(currentModifier)
	self:SetModifier(currentModifier)
	if self.lent then
		return self:SetText(self:GetBindingInfo())
	end

	local reserved = env:GetCombinationBlockerInfo(self:GetKeyChord())
		          or env:GetEmulationForCursor(self:GetBaseBinding())
	self:SetReserved(reserved)

	local isClickOverride = (self:IsClickReserved(reserved) and currentModifier ~= '')
	if not isClickOverride and reserved then
		return self:SetText(WHITE_FONT_COLOR:WrapTextInColorCode(L(reserved.name)))
	end

	self:SetText(self:GetBindingInfo())
end

---------------------------------------------------------------
local Chord, ChordHitRects = CreateFromMixins(Binding, CPAPI.EventMixin)
---------------------------------------------------------------

function Chord:OnLoad()
	self:SetMovable(true)
	self:RegisterForDrag('LeftButton')
	self:SetScript('OnDragStop', self.OnDragStop)
end

function Chord:OnShow()
	env:RegisterCallback('Overview.OnDragBinding', self.OnDragBinding, self)
	env:RegisterCallback('OnBindingChanged', self.OnBindingChanged, self)
	db:RegisterCallback('OnBindingIconChanged', self.OnIconChanged, self)
end

function Chord:OnHide()
	env:UnregisterCallback('Overview.OnDragBinding', self)
	env:UnregisterCallback('OnBindingChanged', self)
	db:UnregisterCallback('OnBindingIconChanged', self)
	self:CommitHitRect()
end

function Chord:OnEnter()
	self.isMouseOver = true;
	env:TriggerEvent('Overview.HighlightButtons', self:GetButtonSequence())

	GameTooltip_SetDefaultAnchor(GameTooltip, self)

	local name, _, actionID, bindingID = self:GetBindingInfo(true, true, self.actionID)
	local reserved = env:GetCombinationBlockerInfo(self:GetKeyChord())
	local lineColor = (function(font)
		local r, g, b = font:GetTextColor()
		return { r, g, b, 1, 1, 1 };
	end)(GameFontGreen)

	local function AddDoubleLine(name, value)
		GameTooltip:AddDoubleLine(name, value, unpack(lineColor))
	end

	if reserved then
		SetCvarTooltip(GameTooltip, reserved, true)
	elseif ( actionID and GameTooltip:SetAction(actionID) ) then
		local binding, header = ('\n'):split(name)
		GameTooltip:AddLine('\n')
		AddDoubleLine(NAME, binding:trim())
		if header then
			AddDoubleLine(CATEGORY, header:gsub('75', 'ff'):trim())
		end
	else
		-- SetAction failed, so re-anchoring is required.
		if actionID then
			GameTooltip_SetDefaultAnchor(GameTooltip, self)
		end
		GameTooltip:SetText(name)
	end

	local desc, image = db.Bindings:GetDescriptionForBinding(bindingID, true, 50)
	if desc then
		GameTooltip:AddLine('\n'..desc, 1, 1, 1)
	end
	if image then
		GameTooltip:AddLine('\n'..image)
	end

	if actionID then
		local barID, buttonID = db.Actionbar:GetFormattedIDs(actionID, true)
		AddDoubleLine(BINDING_NAME_ACTIONBUTTON1:gsub('%d', ''):trim(), ('%s | %s'):format(buttonID, barID))
	end

	local slug = not reserved and db.Hotkeys:GetButtonSlugForChord(self:GetKeyChord(), false, true)
	if slug then
		GameTooltip:AddLine('\n')
		AddDoubleLine(KEY_BINDING, slug)
	end
	GameTooltip:Show()
end

function Chord:OnLeave()
	self.isMouseOver = false;
	env:TriggerEvent('Overview.HighlightButtons', nil)
	if GameTooltip:IsOwned(self) then
		GameTooltip:Hide()
	end
end

function Chord:OnClick()
	if self.cvar then return end;

	local readOnlyText = db.Bindings:IsReadOnlyBinding(self.bindingID)
	if readOnlyText then
		return UIErrorsFrame:AddMessage(readOnlyText:trim(), 1.0, 0.1, 0.1, 1.0);
	end

	if GetCursorInfo() and self.actionID then
		return PlaceAction(self.actionID);
	end

	env:TriggerEvent('Overview.OnChordClick', self)
end

function Chord:OnReceiveDrag()
	if not self.actionID or not GetCursorInfo() then
		return;
	end
	PlaceAction(self.actionID)
	self:UpdateCurrentInfo()
end

---------------------------------------------------------------
-- Drag and drop types
---------------------------------------------------------------
function Chord:OnDragBinding(isDragging, action, data)
	if action == self then return end;
	if isDragging then
		if self.cvar then return end;
		self:EnableDragTarget(action, data)
	else
		local isMouseOver, targetChord, targetData = self:CommitDragTarget()
		if not isMouseOver then return end;
		local targetBinding = targetChord:GetBinding()
		targetChord:SetBinding(self:GetBinding())
		targetChord:UpdateCurrentInfo()
		self:SetBinding(targetBinding)
		self:UpdateCurrentInfo()
	end
end

---------------------------------------------------------------
-- Drag and drop tracking
---------------------------------------------------------------
local function ChordUpdateMouseOver(chord, hitRect)
	local isMouseOver = hitRect:IsMouseOver();
	local isUpdated = chord.isDragOverRect == isMouseOver;
	chord.isDragOverRect = isMouseOver;
	chord:UpdateDragAction(isMouseOver, isUpdated)
end

function Chord:OnDragStart()
	if self.cvar then return end; -- Do not allow dragging if this is a reserved action.
	if self.actionID and IsShiftKeyDown() then
		self.nullifyDrag = true;
		return PickupAction(self.actionID);
	end

	local data = self:GetData()
	data.origin = self:AcquireOrigin()

	self:StartMoving()
	self:SetFrameLevel(self:GetFrameLevel() + 10)
	env:TriggerEvent('Overview.OnDragBinding', true, self, data)
end

function Chord:OnDragStop()
	if self.nullifyDrag then
		self.nullifyDrag = nil;
		return;
	end

	local data = self:GetData()
	data.origin = self:ReleaseOrigin()

	self:StopMovingOrSizing()
	self:SetFrameLevel(self:GetFrameLevel() - 10)
	env:TriggerEvent('Overview.OnDragBinding', false, self, data)
end

function Chord:UpdateDragAction(isMouseOver, isUpdated)
	if not isUpdated then return end;
	self:ClearAllPoints()
	self:SetPoint(unpack(isMouseOver and self:GetTargetOrigin() or self:AcquireOrigin()))
end

function Chord:EnableDragTarget(action, data)
	self.targetAction, self.targetData = action, data;
	self:AcquireOrigin()
	self:AcquireHitRect()
end

function Chord:CommitDragTarget()
	local isMouseOver = self:CommitHitRect()
	local targetAction, targetData = self.targetAction, self.targetData;
	self:ReleaseOrigin()
	self.targetAction, self.targetData = nil, nil;
	return isMouseOver, targetAction, targetData;
end

function Chord:GetTargetOrigin()
	return self.targetData and self.targetData.origin or nil;
end

function Chord:AcquireHitRect()
	if self.hitRect then
		return self.hitRect;
	end
	if not ChordHitRects then
		ChordHitRects = CreateFramePool('Frame', nil, nil, function(_, hitRect)
			hitRect:Hide()
			hitRect:ClearAllPoints()
			if hitRect.ticker then
				hitRect.ticker:Cancel()
				hitRect.ticker = nil;
			end
		end)
	end
	local hitRect, newObj = ChordHitRects:Acquire()
	if newObj then
		hitRect:SetSize(self:GetSize())
		hitRect:SetFrameLevel(self:GetFrameLevel() + 1)
	end
	hitRect:SetParent(self)
	hitRect:SetPoint(self:GetPoint())
	hitRect:Show()
	hitRect.ticker = C_Timer.NewTicker(0.1, GenerateClosure(ChordUpdateMouseOver, self, hitRect))
	self.hitRect = hitRect;
	return hitRect;
end

function Chord:CommitHitRect()
	if not self.hitRect then return end;
	local isDragOverRect = self.isDragOverRect;
	ChordHitRects:Release(self.hitRect)
	self.hitRect, self.isDragOverRect = nil, nil;
	return isDragOverRect;
end

function Chord:AcquireOrigin()
	if not self.origin then
		self.origin = { self:GetPoint() };
	end
	return self.origin;
end

function Chord:ReleaseOrigin()
	local origin = self.origin;
	if origin then
		self:ClearAllPoints()
		self:SetPoint(unpack(origin))
		self.origin = nil;
	end
	return origin;
end

---------------------------------------------------------------
-- Chord information
---------------------------------------------------------------
function Chord:DetermineIcon(texture, actionID, bindingID)
	return texture
		or actionID and CPAPI.GetAsset([[Textures\Button\EmptyIcon]])
		or bindingID and [[Interface\MacroFrame\MacroFrame-Icon]]
		or CPAPI.GetAsset([[Textures\Button\NotBound]])
end

function Chord:UpdateInfo(name, texture, actionID, bindingID)
	self.name = name or '';
	self.cvar = nil;

	self.actionID  = actionID;
	self.bindingID = bindingID;

	if ( not texture and not actionID and not bindingID ) then
		local blocker = env:GetBlockedCombination(self:GetKeyChord())
		if blocker then
			texture = db.Bindings.CustomIcons[blocker];
			self.cvar = db.Gamepad.Index.Modifier.Cvars[blocker];
		end
	end

	CPAPI.ToggleEvent(self, 'UPDATE_BONUS_ACTIONBAR', actionID)
	CPAPI.ToggleEvent(self, 'ACTIONBAR_SLOT_CHANGED', actionID)

	local c = (texture or (not actionID and bindingID)) and 1 or 0.5;
	local a = (texture or actionID or bindingID) and 1 or 0.25;
	self.Border:SetAlpha(a * 0.5)
	self.Icon:SetVertexColor(c, c, c, a);
	self.Icon:SetTexture(self:DetermineIcon(texture, actionID, bindingID));
end

function Chord:SetChord(modifierID, buttonID, isAlt)
	if isAlt then
		self.altModifier = modifierID;
		return;
	end
	self.baseModifier, self.altModifier = modifierID, nil;
	self:SetBaseBinding(buttonID)
	self:UpdateModifier(modifierID)
end

function Chord:UpdateModifier(modifier)
	self:SetModifier(modifier)
	self:UpdateCurrentInfo()
	self:UpdateNote()
end

function Chord:UpdateNote()
	local modifier = self:GetModifier()
	local crowded  = select(2, modifier:gsub('%-', '')) > 2;
	local visible  = self.showNote and ( self.isActive or not crowded );
	self.Note:SetText(visible and GetModifierGlyphs(modifier) or nil)
end

function Chord:UpdateCurrentInfo()
	self:UpdateInfo(self:GetBindingInfo())
end

function Chord:SetCurrentModifier(modifier, isAlt)
	local modifierID = isAlt and self.altModifier or self.baseModifier;
	self.isActive = modifier == modifierID;
	if ( self.mod ~= modifierID ) then
		self:UpdateModifier(modifierID)
		if self.isMouseOver then
			self:OnEnter()
		end
	end
	self.Border:SetShown(self.isActive);
	self:UpdateNote()
end

function Chord:IsActive()
	return self.isActive;
end

function Chord:GetData()
	local name, texture, actionID, bindingID = self:GetBindingInfo()
	return {
		name      = name;
		texture   = self:DetermineIcon(texture, actionID, bindingID);
		actionID  = actionID;
		bindingID = bindingID;
		cvar      = self.cvar;
		chord     = self:GetKeyChord();
		modifier  = self:GetModifier();
		button    = self:GetBaseBinding();
	};
end

function Chord:RefreshActionSlot()
	local parent = self:GetParent()
	self:UpdateCurrentInfo()
	parent:UpdateState(parent:GetModifier())
end

function Chord:UPDATE_BONUS_ACTIONBAR()
	self:RefreshActionSlot()
end

function Chord:ACTIONBAR_SLOT_CHANGED(actionID)
	if actionID == self.actionID then
		self:RefreshActionSlot()
	end
end

function Chord:OnIconChanged(bindingID)
	if bindingID == self.bindingID then
		self:UpdateCurrentInfo()
	end
end

function Chord:OnBindingChanged(keyChord)
	if keyChord == self:GetKeyChord() then
		self:UpdateCurrentInfo()
		if self.isMouseOver then
			self:OnEnter()
		end
	end
end

---------------------------------------------------------------
local ComboButton = CreateFromMixins(Button, db.SplineLine, ColorMixin)
---------------------------------------------------------------

function ComboButton:OnLoad()
	Button.OnLoad(self)
	db.SplineLine.OnLoad(self)
	self:SetLineOrigin('CENTER', self.Container)

	-- Actions based on the active modifiers.
	self.actions = CreateFramePool('Button', self, 'CPOverviewActionDisplay')
	self.lineState = {};

	-- Proxy object to update both lines at once.
	self.Bottom = CPAPI.Proxy({
		FadeIn = function(_, ...)
			db.Alpha.FadeIn(self.Bottom1, ...)
			db.Alpha.FadeIn(self.Bottom2, ...)
		end;
	}, function(_, key)
		return function(_, ...)
			self.Bottom2[key](self.Bottom2, ...)
			return self.Bottom1[key](self.Bottom1, ...)
		end
	end)
end

function ComboButton:AcquireChord(anchor)
	local button, newObj = self.actions:Acquire()
	if newObj then
		CPAPI.Specialize(button, Chord)
	end
	button.BorderHilite:SetVertexColor(self:GetRGB())
	button.Note:ClearAllPoints()
	button.Note:SetPoint('BOTTOM', button, 'TOP', 0, 6)
	return button;
end

function ComboButton:ClearActions()
	self.actions:ReleaseAll()
end

function ComboButton:EnumerateActions()
	return self.actions:EnumerateActive()
end

function ComboButton:GetActiveChord()
	for chord in self:EnumerateActions() do
		if chord:IsActive() then
			return chord;
		end
	end
	return nil;
end

function ComboButton:ReleaseAll()
	self:ClearActions()
	self:ClearLinePoints()
end

function ComboButton:OnEnter()
	self.isMouseOver = true;
	local active = self:GetActiveChord()
	if active then
		active:OnEnter()
	end
end

function ComboButton:OnLeave()
	self.isMouseOver = false;
	local active = self:GetActiveChord()
	if active then
		active:OnLeave()
	end
end

function ComboButton:OnHide()
	self:ReleaseAll()
end

function ComboButton:OnClick(...)
	local active = self:GetActiveChord()
	if active then
		return active:OnClick(...)
	end
end

function ComboButton:SetLineAlpha(alpha, reverse, duration) duration = duration or ANI_DURATION;
	local delta    = alpha or LINE_ALPHA;
	local isOpaque = alpha and alpha >= 1.0;
	local bitAlpha = isOpaque and 1.0 or nil;
	local cutoff   = self:GetLineSegments();
	if not self:IsLineUpdateRequired(delta, isOpaque, bitAlpha, cutoff) then
		return; -- No need to update the line.
	end
	self:UpdateLineState(delta, isOpaque, bitAlpha, cutoff, duration)
	self:PlayLineEffect(duration, function(bit, i)
		bit:SetAlpha(Saturate(bitAlpha or delta * bit.finalAlpha))
		if i == cutoff then
			self.Bottom:FadeIn(duration, self.Bottom:GetAlpha(), Saturate(delta * 1.0))
		end
	end, reverse)
end

function ComboButton:IsLineUpdateRequired(d, o, b, c, t)
	local s = self.lineState;
	if s[1] ~= d or s[2] ~= o or s[3] ~= b or s[4] ~= c or s[5] ~= t then
		return true;
	end
	return false;
end

function ComboButton:UpdateLineState(d, o, b, c, t)
	local s = self.lineState;
	s[1] = d; -- delta
	s[2] = o; -- isOpaque
	s[3] = b; -- bitAlpha
	s[4] = c; -- cutoff
	s[5] = t; -- duration
end

function ComboButton:SetData(index, numButtons, data, isLeft, columns)
	self.index = index;
	self.data  = data;
	self.lends   = columns.lent;
	self.canLend = columns.lent and not ( columns.excluded[data.button] or env:GetActiveModifier(data.button) );
	self:ReleaseAll()
	if ( self.canLend or not columns.lent ) then
		self:RenderChords(data, isLeft, columns, index == numButtons)
	end
	self:RenderPositionAndLines(numButtons, isLeft)
	self:SetBaseBinding(data.button)
end

function ComboButton:SetColor(r, g, b)
	self:SetRGB(r, g, b)
	self.Bottom:SetVertexColor(r, g, b)
	self.h, self.s, self.v = CPAPI.RGB2HSV(r, g, b)
end

function ComboButton:GetHSV()
	return self.h, self.s, self.v;
end

function ComboButton:RenderChords(data, isLeft, columns, showNotes)
	local anchor    = isLeft and 'RIGHT' or 'LEFT';
	local relAnchor = isLeft and 'LEFT' or 'RIGHT';
	local delta     = isLeft and -1 or 1;

	for index, column in ipairs(columns) do
		local chord = self:AcquireChord(relAnchor)
		chord.showNote = showNotes;
		chord:SetLent(columns.lent)
		chord:SetChord(column.mod, data.button)
		if column.alt then
			chord:SetChord(column.alt, data.button, true)
		end
		chord:SetPoint(anchor, self, relAnchor, ((index - 1) * 40 * delta) + (delta * 12), 0)
		chord:Show()
	end
end

function ComboButton:RenderPositionAndLines(numButtons, isLeft)
    -- Calculate position and constraints
    local w, h = self.Container:GetSize()
    local entryHeight = 54; -- Height required for each entry
    local totalHeight = entryHeight * numButtons;
    local startY = -totalHeight / 2 + entryHeight / 2;

    local y = PixelUtil.ConvertPixelsToUIForRegion(startY + (self.index - 1) * entryHeight, self)
    local x = PixelUtil.ConvertPixelsToUIForRegion(isLeft and -w * 0.36 or w * 0.36, self)

	w, h = self:GetSize()
	self:SetPoint(isLeft and 'LEFT' or 'RIGHT', self.Container, 'CENTER', x, y)

	-- Calculate the connecting points for the spline line.
	local lastX = x + (isLeft and w or -w) + (isLeft and -3 or 3);
	local lastY = y - (h / 2);

	-- Add points, join the spline points with the edge of the button.
	for _, point in ipairs(self.data.points) do
		self:AddLinePoint(unpack(point))
	end
	self:AddLinePoint(lastX, lastY)

	self:SetLineDrawLayer('ARTWORK', self.data.level)
	self:SetupRegions(isLeft and 'LEFT' or 'RIGHT')
	self:UpdateLines()
end

function ComboButton:UpdateLines()
	local h, s, v = self:GetHSV()
	local alpha = LINE_ALPHA;
	self.Bottom:SetAlpha(alpha)
	local e = (h + 180) % 360;
	self:DrawLine(function(bit, section, i, numSegments)
		local hue = Lerp(e, h, section);
		 -- Hide the last bit so that alpha merges correctly with the bottom lines.
		bit.finalAlpha = i == numSegments and 0.0 or EasingUtil.InCubic(Lerp(0, 1.0, section));
		bit:SetVertexColor(CPAPI.HSV2RGB(hue, s, v))
		bit:SetAlpha(bit.finalAlpha * alpha)
	end)

	-- Connect the bottom lines to the spline line, with perfect overlap.
	local numSegments, relTo, point = self:GetLineSegments(), self:GetLineOrigin();
	self.Bottom1:SetStartPoint(point, relTo, self:CalculatePoint((numSegments - 1) / numSegments))
	self.Bottom2:SetStartPoint(point, relTo, self:CalculatePoint((numSegments - 2) / numSegments))
end

function ComboButton:UpdateState(currentModifier)
	local isAlt = currentModifier:match(ALT_MATCH);
	self:SetLent(self.canLend and db.Shortcuts:GetBinding(self:GetBaseBinding()) ~= nil)
	self:SetAlpha(( self.lends and not self.lent ) and DIM_ALPHA or 1)
	Button.UpdateState(self, currentModifier)
	for action in self:EnumerateActions() do
		action:SetCurrentModifier(currentModifier, isAlt)
	end
	if self.isMouseOver then
		self:OnEnter()
	end
end

function ComboButton:ForceUpdateState(currentModifier)
	local wasMouseOver = self.isMouseOver;
	self.isMouseOver = nil;
	self:UpdateState(currentModifier)
	self.isMouseOver = wasMouseOver;
end

function ComboButton:SetGuidesVisible(visible)
	self:SetWidth(visible and 200 or 32)
	self.Bottom:SetShown(visible)
	self.Label:SetShown(visible)
	if not visible then
		if self:IsLineDrawn() then
			self:UpdateLineState(nil)
			self:ReleaseLine()
		end
	else
		if not self:IsLineDrawn() and self:IsVisible() then
			self:UpdateLines()
		end
	end
end

---------------------------------------------------------------
local StripButton = {};
---------------------------------------------------------------

function StripButton:Init(entry, controlCallback)
	Mixin(self, StripButton)
	self.entry = entry;
	self.leftPadding = entry.gap;
	self:ToggleInversion(false)
	self:SetScript('OnClick', controlCallback)
	self:SetScript('OnEnter', self.OnEnter)
	self:SetScript('OnLeave', self.OnLeave)
	self.Label:SetText(entry.text)
	self:SetWidth(math.max(48, self.Label:GetStringWidth() + 28))
	self:SetSelected(false)
end

function StripButton:SetSelected(selected)
	self:SetHeight(selected and 50 or 40)
	self.Label:SetTextColor(( selected and NORMAL_FONT_COLOR or WHITE_FONT_COLOR ):GetRGB())
end

function StripButton:OnEnter()
	local entry = self.entry;
	GameTooltip:SetOwner(self, 'ANCHOR_TOP', 0, 10)
	GameTooltip:SetText(entry.title)
	GameTooltip:AddLine(entry.desc, 1, 1, 1, true)
	GameTooltip:Show()
end

function StripButton:OnLeave()
	if GameTooltip:IsOwned(self) then
		GameTooltip:Hide()
	end
end

---------------------------------------------------------------
local Overview = CreateFromMixins(env.Mixin.UpdateStateTimer)
---------------------------------------------------------------
function Overview:OnLoad()
	local canvas = self:GetCanvas()
	self:SetSize(canvas:GetSize())
	self:SetPoint('CENTER', 0, 0)
	self:SetUpdateStateDuration(ANI_DURATION)

	self.Splash = self:CreateTexture(nil, 'ARTWORK')
	self.Splash:SetSize(450, 450)
	self.Splash:SetPoint('CENTER', 0, 0)

	self.Title = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	self.Title:SetPoint('TOP', 0, -4)
	self.Text = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
	self.Text:SetPoint('TOP', self.Title, 'BOTTOM', 0, -6)
	self.Text:SetWidth(HEADER_WIDTH)
	self.Text:SetSpacing(2)

	self.Strip = CreateFrame('Frame', nil, self, 'CPOverviewStateStrip')
	self.Strip:SetPoint('BOTTOM', 0, 0)
	self.Strip:SetFrameLevel(self:GetFrameLevel() + 2)
	self.Strip.ReleaseAll = GenerateClosure(self.Strip.buttonPool.ReleaseAll, self.Strip.buttonPool)
	self.Strip:SetButtonSetup(StripButton.Init)

	self.buttonPool = CreateFramePool('Button', self, 'CPOverviewBindingSplashDisplay')

	env:RegisterCallback('Overview.HighlightButtons', self.HighlightButtons, self)
	env:RegisterCallback('Overview.OnChordClick', self.OnChordClick, self)
	env:RegisterCallback('Overview.EditorClosed', self.OnEditorClosed, self)
end

function Overview:AcquireComboButton()
	local button, newObj = self.buttonPool:Acquire()
	if newObj then
		button.Container = self;
		CPAPI.Specialize(button, ComboButton)
	end
	return button, newObj;
end

function Overview:EnumerateComboButtons()
	return self.buttonPool:EnumerateActive()
end

function Overview:GetColor()
	if not self.baseColor then
		self.baseColor = CPAPI.GetClassColorObject()
	end
	return self.baseColor:GetRGB()
end

---------------------------------------------------------------
-- Handlers
---------------------------------------------------------------
function Overview:OnShow()
	env:RegisterCallback('Settings.OnCharacterBindingsChanged', self.RefreshBindings, self)
	env:RegisterCallback('OnBindingChanged', self.OnBindingChanged, self)
	db:RegisterCallback('OnShortcutsChanged', self.OnShortcutsChanged, self)
	self:CatchModifiers()
	self:SetDevice(env:GetActiveDevice())
	self.layerStates = {};
	self:UpdateStrip()
	self:SetState(self:GetLayerState(''))
	ConsolePort:SetCursorNodeIfActive(Guide.MenuFlyout)
end

function Overview:OnHide()
	env:UnregisterCallback('Settings.OnCharacterBindingsChanged', self)
	env:UnregisterCallback('OnBindingChanged', self)
	db:UnregisterCallback('OnShortcutsChanged', self)
	self.buttonPool:ReleaseAll()
	self.Splash:SetTexture(nil)
	self.Device = nil;
	self.baseColor = nil;
	self.state, self.sequence, self.columnsKey = nil, nil, nil;
	self.layerStates, self.shortcutsState = nil, nil;
	previewPage = nil;
	if self.modClosures then
		for buttonID, closure in pairs(self.modClosures) do
			env.Frame:FreeButton(buttonID, closure)
		end
		self.modClosures = nil;
	end
	env:TriggerEvent('Overview.OnHide')
end

function Overview:HighlightButtons(sequence, overrideModifiers)
	self:SetUpdateStateTimer(function()
		if self.splashHidden then return end;

		if not sequence then
			for button in self:EnumerateComboButtons() do
				button:SetGuidesVisible(not self.splashHidden)
				button:ForceUpdateState(self.mod)
				button:SetLineAlpha(nil, false, 1.0)
			end
			return self.Splash:SetShown(not self.splashHidden)
		end

		sequence = { ('-'):split(sequence) };
		local numButtons, matches = #sequence, {};
		for i, buttonID in ipairs(sequence) do
			for button in self:EnumerateComboButtons() do
				if not matches[button] then
					if button:GetBaseBinding() == buttonID then
						button:SetGuidesVisible(true)
						button:ForceUpdateState(overrideModifiers or self.mod)
						button:SetLineAlpha(1.0, true, ANI_DURATION * (numButtons - i + 1))
						matches[button] = true;
					else
						matches[button] = false;
					end
				end
			end
		end
		for button, isMatched in pairs(matches) do
			if not isMatched then
				button:SetGuidesVisible(true)
				button:ForceUpdateState(self.mod)
				button:SetLineAlpha(0.1, false, ANI_DURATION)
			end
		end
		self.Splash:Show()
	end)
end

function Overview:SetSplashHidden(hidden)
	self.splashHidden = hidden;
	self.Splash:SetShown(not hidden)
	self.Strip:SetShown(not hidden)
	self.Title:SetShown(not hidden)
	self.Text:SetShown(not hidden)
	for button in self:EnumerateComboButtons() do
		button:SetGuidesVisible(not hidden)
	end
end

function Overview:OnChordClick(chord)
	self:SetSplashHidden(true)
	env:TriggerEvent('Overview.EditInput', chord, self)
end

function Overview:OnEditorClosed()
	self:SetSplashHidden(false)
end

function Overview:RefreshBindings()
	for button in self:EnumerateComboButtons() do
		button:ForceUpdateState(button:GetModifier())
		for action in button:EnumerateActions() do
			action:UpdateCurrentInfo()
		end
	end
end

function Overview:OnShortcutsChanged()
	self:UpdateStrip()
	self:RefreshBindings()
end

function Overview:OnBindingChanged(_, bindingID)
	local custom = db.Bindings.Custom;
	if ( bindingID == nil or bindingID == custom.Shortcuts
	or bindingID == custom.TargetFriendly or bindingID == custom.TargetHostile ) then
		self:UpdateStrip()
	end
end

---------------------------------------------------------------
-- Device and modifiers
---------------------------------------------------------------
function Overview:CatchModifiers()
	self.modClosures = {};
	for prefix, buttonID in pairs(db.Gamepad.Index.Modifier.Prefix) do
		self.modClosures[buttonID] = env.Frame:CatchButton(buttonID, self.OnModifierPressed, self, prefix);
	end
end

function Overview:OnModifierPressed(prefix)
	local state = self.state;
	local sequence = ( state.view == View.Shortcuts or state.doubled ) and {} or self.sequence;
	local index = tIndexOf(sequence, prefix)
	if index then
		tremove(sequence, index)
	else
		sequence[#sequence + 1] = prefix;
	end
	local layer = db.Layers:ComposeLayer(sequence)
	if layer then
		return self:SetState(self:GetLayerState(layer), sequence)
	end
	self:SetState(self:GetLayerState(''))
end

---------------------------------------------------------------
-- States
---------------------------------------------------------------
-- @param layer : resolved prefix, '' for nothing held
function Overview:GetLayerState(layer)
	local state = self.layerStates[layer];
	if state then return state end;

	local sequence = GetModifierSequence(layer)
	local glyphs   = GetModifierGlyphs(layer, true)
	local layered  = db.Gamepad.Index.Modifier.Layered[layer];
	local doubled  = ( #sequence == 2 and sequence[1] == sequence[2] );
	local ordered  = not doubled and #sequence > 1 and ( layered or db('layersOrdered') );
	state = {
		mod     = layer;
		view    = layered and View.Layer or View.Hold;
		doubled = doubled;
		text    = glyphs;
	};
	if ( layer == '' ) then
		state.text  = L'Nothing held';
		state.title = state.text;
		state.desc  = L'What each button does on its own.';
	elseif doubled then
		state.title = L('Doubled bar of %s', GetModifierGlyphs(sequence[1], true))
		state.desc  = L'The bar this modifier has to itself. It combines with nothing else.';
	elseif ordered then
		state.title = L('%s in that order', glyphs)
		state.desc  = L'What each button does when the modifiers are pressed in this order.';
	else
		state.title = L('Holding %s', glyphs)
		state.desc  = L'What each button does while this is held.';
	end
	self.layerStates[layer] = state;
	return state;
end

function Overview:GetShortcutsState()
	local trigger = db.Shortcuts:GetTriggerSlug(true, ' ')
	if not trigger then return end;
	local zoom = db('shortcutsZoomStick')
	local desc = db('shortcutsToggle')
		and L('After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.', trigger)
		or  L('While %s is held, the bright buttons do something else. The rest keep their binding.', trigger);
	return {
		mod   = '';
		view  = View.Shortcuts;
		text  = ('%s %s'):format(trigger, L'Shortcuts');
		title = L'Shortcuts';
		desc  = ( zoom ~= OFF ) and ('%s %s'):format(desc, L('The %s stick zooms.', L(zoom))) or desc;
	};
end

-- @return columns : the chord slots each button shows for the state
function Overview:GetColumns(state)
	local columns, layered = {}, db.Gamepad.Index.Modifier.Layered;
	if ( state.view == View.Shortcuts ) then
		columns.lent     = true;
		columns.excluded = db.Shortcuts:GetTriggerButtons()
		columns[1] = { mod = '' };
	elseif ( state.view == View.Layer ) then
		local function GetGroup(layer)
			local sequence = GetModifierSequence(layer)
			if ( #sequence == 2 and sequence[1] == sequence[2] ) then return 'doubled' end;
			table.sort(sequence)
			return table.concat(sequence);
		end
		local group, selected = GetGroup(state.mod), 1;
		for mod in db.table.spairs(layered) do
			if ( GetGroup(mod) == group ) then
				columns[#columns + 1] = { mod = mod };
				selected = ( mod == state.mod ) and #columns or selected;
			end
		end
		local first = math.min(selected - 1, math.max(0, #columns - MAX_COLUMNS));
		for index = 1, #columns do
			columns[index] = ( index <= MAX_COLUMNS ) and columns[first + index] or nil;
		end
	else
		local bases = {};
		for mod in db.table.mpairs(env:GetActiveModifiers()) do
			local base = mod:gsub(ALT_MATCH, '');
			if not layered[mod] then
				if ( base ~= mod and bases[base] ) then
					bases[base].alt = mod;
				else
					bases[mod] = { mod = mod };
					columns[#columns + 1] = bases[mod];
				end
			end
		end
	end
	local key = { tostring(columns.lent) };
	for index, column in ipairs(columns) do
		key[index + 1] = column.mod;
	end
	if columns.excluded then
		for button in db.table.spairs(columns.excluded) do
			key[#key + 1] = button;
		end
	end
	columns.key = table.concat(key, '|');
	return columns;
end

function Overview:UpdateStrip()
	local index  = db.Gamepad.Index.Modifier;
	local strip  = self.Strip;
	local wasShortcuts = self.state and self.state == self.shortcutsState;

	strip:ReleaseAll()
	local none = self:GetLayerState('')
	strip:AddControl({
		state = none;
		text  = none.text;
		title = none.title;
		desc  = none.desc;
	}, GenerateClosure(self.SetState, self, none, nil))

	for prefix in db.table.mpairs(index.Prefix) do
		local glyphs = GetModifierGlyphs(prefix, true)
		strip:AddControl({
			toggle = prefix;
			text   = glyphs;
			title  = glyphs;
			desc   = L'Add this modifier to the ones held, or take it away.';
		}, GenerateClosure(self.OnModifierPressed, self, prefix))
	end
	for prefix in db.table.mpairs(index.Prefix) do
		if index.Layered[prefix..prefix] then
			local state = self:GetLayerState(prefix..prefix)
			strip:AddControl({
				state = state;
				text  = state.text;
				title = state.title;
				desc  = state.desc;
			}, GenerateClosure(self.SetState, self, state, nil))
		end
	end

	local shortcuts = self:GetShortcutsState()
	self.shortcutsState = shortcuts;
	if shortcuts then
		strip:AddControl({
			state = shortcuts;
			text  = shortcuts.text;
			title = shortcuts.title;
			desc  = shortcuts.desc;
		}, GenerateClosure(self.SetState, self, shortcuts, nil))
	end

	for page = 1, db('pageSwapCount') do
		local name = PAGE_NUMBER:format(page)
		strip:AddControl({
			page  = page;
			gap   = ( page == 1 ) and 24 or nil;
			text  = name;
			title = name;
			desc  = L'Show what the action buttons hold on this bar page. The bars stay on the page they are on.';
		}, GenerateClosure(self.SetPage, self, page))
	end

	strip:SetScale(1)
	strip:Layout()
	strip:SetScale(math.min(1, ( self:GetWidth() - 16 ) / strip:GetWidth()))

	if wasShortcuts then
		return self:SetState(shortcuts or none)
	end
	self:UpdateSelection()
end

function Overview:UpdateSelection()
	local state, page = self.state, previewPage or GetActionBarPage();
	if not state then return end;
	local held = ( state.view ~= View.Shortcuts and not state.doubled ) and self.sequence;
	for button in self.Strip:EnumerateControls() do
		local entry = button.entry;
		button:SetSelected(( entry.state == state ) or ( entry.page == page )
			or ( held and entry.toggle and tContains(held, entry.toggle) ))
	end
	self.Title:SetText(state.title)
	self.Text:SetText(state.desc)
end

-- @param sequence : modifier presses that led to the state, if any
function Overview:SetState(state, sequence)
	local columns = self:GetColumns(state)
	self.state, self.mod = state, state.mod;
	self.sequence = sequence or GetModifierSequence(state.mod);
	if ( columns.key ~= self.columnsKey ) then
		self.columnsKey = columns.key;
		self:DrawDevice(columns)
	end
	self:UpdateModifier(state.mod)
end

function Overview:SetPage(page)
	previewPage = ( page ~= GetActionBarPage() ) and page or nil;
	self:RefreshBindings()
	self:UpdateSelection()
end

function Overview:UpdateModifier(currentModifier)
	for button in self.buttonPool:EnumerateActive() do
		button:UpdateState(currentModifier)
	end
	self:UpdateSelection()
end

function Overview:SetDevice(device)
	self.Splash:SetTexture(env:GetSplashTexture(device))
	self.Device = device;

	if not device.Layout then
		return error('Device theme or layout not found for: ' .. (device.Name or 'Unknown Device'))
	end

	-- Position format:
	-- delta (-1 or 1), drawLayer, x1, y1, ..., xN, yN
	local left, right = {}, {};

	local function ExtractTargetAndLevel(position)
		return position[1] < 0 and left or right, position[2];
	end

	local function ExtractPoints(position)
		local delta, points = position[1], {};
		for i = 3, #position, 2 do
			tinsert(points, { delta * position[i], position[i + 1] });
		end
		return points;
	end

	local function SortEntriesByLastY(a, b)
		return a.points[#a.points][2] < b.points[#b.points][2];
	end

	for button, position in pairs(device.Layout) do
		assert(#position % 2 == 0, 'Invalid position format for button: ' .. button)
		local target, level = ExtractTargetAndLevel(position)
		tinsert(target, {
			button   = button;
			level    = level;
			points   = ExtractPoints(position);
		})
	end

	table.sort(left, SortEntriesByLastY)
	table.sort(right, SortEntriesByLastY)
	self.left, self.right = left, right;
end

function Overview:DrawDevice(columns)
	self.buttonPool:ReleaseAll()
	self:DrawButtons(self.left, true, columns)
	self:DrawButtons(self.right, false, columns)
end

function Overview:DrawButtons(buttons, isLeft, columns)
	local numButtons = #buttons;
	for i, data in ipairs(buttons) do
		local button = self:AcquireComboButton(data.button)
		button:SetColor(self:GetColor())
		button:SetData(i, numButtons, data, isLeft, columns)
		button:Show()
	end
end

---------------------------------------------------------------
do -- Add overview to guide content
---------------------------------------------------------------
	local function Initialize(canvas, GetCanvas)
		if not canvas.Overview then
			canvas.Overview = CreateFrame('Frame', nil, canvas)
			canvas.Overview.GetCanvas = GetCanvas;
			CPAPI.SpecializeOnce(canvas.Overview, Overview)
		end
		canvas.Overview:Show()
		Guide:SetStep(8)
	end

	local function Reset(canvas)
		if not canvas.Overview then return end;
		canvas.Overview:Hide()
	end

	local function OnDefaults()
		local activeDevice = env:GetActiveDevice()
		if not activeDevice then return end;
		for combination, binding in pairs(activeDevice:GetPresetBindings()) do
			env:SetBinding(combination, binding)
		end
		CPAPI.Log('Preset %s has been applied.', activeDevice.Name)
	end

	local Predicate = env.HasActiveDevice();

	Guide:AddContent('Overview', { 8 },
		Predicate, Initialize, Reset, Predicate, OnDefaults)
end