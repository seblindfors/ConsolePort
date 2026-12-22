---------------------------------------------------------------
-- Shortcuts legend
---------------------------------------------------------------
-- Shown while the shortcuts are held: two crosses laid out like
-- the d-pad and the face buttons, each direction labelled with
-- the binding it carries, and a line for every other button of
-- the set and the zoom stick.

local _, db = ...; local L = db.Locale;
local Shortcuts = db.Shortcuts;
local Legend = CPAPI.CreateEventHandler({'Frame', 'ConsolePortShortcutsLegend', UIParent}, {
	'ACTIONBAR_PAGE_CHANGED';
})

local FADE_TIME     = 0.15;
local GLYPH_SIZE    = 32;
local CROSS_RADIUS  = 42;
local CROSS_OFFSET  = 240;
local CROSS_Y       = 6;
local SHADE_ALPHA   = 0.7;
local SHADE_REACH   = 90;
local OFFSET_BARS   = 190;
local OFFSET_ALONE  = 80;
local LABEL_GAP     = 8;
local PIP_SIZE      = 8;
local PIP_GAP       = 5;
local UNSET_ALPHA   = 0.3;
local EXTRA_SPACING = '      ';

local CROSSES = {
	{ x = -CROSS_OFFSET; up = 'PADDUP'; left = 'PADDLEFT'; right = 'PADDRIGHT'; down = 'PADDDOWN' };
	{ x =  CROSS_OFFSET; up = 'PAD4';   left = 'PAD3';     right = 'PAD2';      down = 'PAD1'     };
};

local DIRECTIONS = {
	up    = { x =  0; y =  1; point = 'BOTTOM'; relPoint = 'TOP';    lx =  0; ly =  LABEL_GAP; justify = 'CENTER' };
	down  = { x =  0; y = -1; point = 'TOP';    relPoint = 'BOTTOM'; lx =  0; ly = -LABEL_GAP; justify = 'CENTER' };
	left  = { x = -1; y =  0; point = 'RIGHT';  relPoint = 'LEFT';   lx = -LABEL_GAP; ly = 0;  justify = 'RIGHT'  };
	right = { x =  1; y =  0; point = 'LEFT';   relPoint = 'RIGHT';  lx =  LABEL_GAP; ly = 0;  justify = 'LEFT'   };
};

local PAGE_BINDINGS = {
	[db.Bindings.Custom.PagePrevious] = true;
	[db.Bindings.Custom.PageNext]     = true;
};

Legend:SetSize(900, 260)
Legend:SetPoint('BOTTOM', 0, OFFSET_ALONE)
Legend:SetFrameStrata('HIGH')
Legend:SetAlpha(0)
Legend:Hide()

---------------------------------------------------------------
-- Layout
---------------------------------------------------------------
local function CreateLabel(parent, template, justify)
	local label = parent:CreateFontString(nil, 'OVERLAY', template)
	label:SetJustifyH(justify)
	label:SetShadowOffset(1, -1)
	label:SetShadowColor(0, 0, 0, 1)
	return label;
end

Legend.Shade = Legend:CreateTexture(nil, 'BACKGROUND')
Legend.Shade:SetColorTexture(1, 1, 1)
Legend.Shade:SetPoint('TOP', 0, SHADE_REACH)
Legend.Shade:SetPoint('BOTTOMLEFT', UIParent, 'BOTTOMLEFT')
Legend.Shade:SetPoint('BOTTOMRIGHT', UIParent, 'BOTTOMRIGHT')
CPAPI.SetGradient(Legend.Shade, 'VERTICAL', 0, 0, 0, SHADE_ALPHA, 0, 0, 0, 0)

Legend.Title = CreateLabel(Legend, 'GameFontNormalLarge', 'CENTER')
Legend.Title:SetPoint('TOP', 0, -4)

Legend.Extras = CreateLabel(Legend, 'GameFontHighlightMedium', 'CENTER')
Legend.Extras:SetPoint('BOTTOM', 0, 4)
Legend.Extras:SetWidth(860)

Legend.Entries, Legend.Pips, Legend.InCross = {}, {}, {};

for _, cross in ipairs(CROSSES) do
	for direction, info in pairs(DIRECTIONS) do
		local button = cross[direction];
		local entry  = { button = button; cross = cross };
		entry.Glyph = Legend:CreateTexture(nil, 'ARTWORK')
		entry.Glyph:SetSize(GLYPH_SIZE, GLYPH_SIZE)
		entry.Glyph:SetPoint('CENTER', cross.x + info.x * CROSS_RADIUS, CROSS_Y + info.y * CROSS_RADIUS)
		entry.Label = CreateLabel(Legend, 'GameFontHighlightMedium', info.justify)
		entry.Label:SetPoint(info.point, entry.Glyph, info.relPoint, info.lx, info.ly)
		Legend.Entries[#Legend.Entries + 1] = entry;
		Legend.InCross[button] = true;
	end
end

---------------------------------------------------------------
-- Content
---------------------------------------------------------------
local function GetName(binding)
	local info = db.Bindings:GetCustomBindingInfo(binding)
	return info and info.name
		or db.Bindings:ConvertRingBindingToDisplayName(binding)
		or GetBindingName(binding)
end

local function GetSlug(button)
	return db.Hotkeys:GetButtonSlugForChord(button) or button;
end

function Legend:GetTitleSlug()
	local custom = db.Bindings.Custom;
	local slug = db.Hotkeys:GetButtonSlugForBinding(custom.Shortcuts)
	if slug or not db('shortcutsChord') then
		return slug or '';
	end
	local friendly = db.Hotkeys:GetButtonSlugForBinding(custom.TargetFriendly)
	local hostile  = db.Hotkeys:GetButtonSlugForBinding(custom.TargetHostile)
	return ( friendly and hostile ) and ( friendly .. hostile ) or '';
end

function Legend:GetExtras(set)
	local extras, order = {}, db('Gamepad/Index/Button/Binding') or {};
	for button in db.table.spairs(set, function(t, a, b)
		return ( order[a] or math.huge ) < ( order[b] or math.huge )
	end) do
		if not self.InCross[button] then
			extras[#extras + 1] = ('%s %s'):format(GetSlug(button), GetName(set[button]))
		end
	end
	local stick = db('shortcutsZoomStick')
	if ( stick ~= OFF ) then
		local name = db.Radial:GetStickStruct(stick)[1];
		local id   = ( name == 'Left' ) and 'PADLSTICK' or 'PADRSTICK';
		extras[#extras + 1] = ('%s%s %s'):format(GetSlug(id .. 'UP'), GetSlug(id .. 'DOWN'), L'Zoom')
	end
	return table.concat(extras, EXTRA_SPACING)
end

function Legend:UpdatePips()
	local cross, count = self.pageCross, db('pageSwapCount')
	local page = GetActionBarPage()
	local width = count * PIP_SIZE + ( count - 1 ) * PIP_GAP;
	for index = 1, math.max(count, #self.Pips) do
		local pip = self.Pips[index];
		if not pip then
			pip = self:CreateTexture(nil, 'ARTWORK')
			pip:SetSize(PIP_SIZE, PIP_SIZE)
			pip:SetRotation(math.rad(45))
			self.Pips[index] = pip;
		end
		pip:SetShown(cross and index <= count)
		if cross then
			local active = ( index == page );
			pip:SetPoint('CENTER', cross.x - width * 0.5 + PIP_SIZE * 0.5 + ( index - 1 ) * ( PIP_SIZE + PIP_GAP ), CROSS_Y)
			pip:SetColorTexture(NORMAL_FONT_COLOR:GetRGB())
			pip:SetAlpha(active and 1 or 0.3)
		end
	end
end

function Legend:Update()
	local set = Shortcuts:GetSet()
	self.pageCross = nil;
	for _, entry in ipairs(self.Entries) do
		local binding = set[entry.button];
		db.Gamepad.SetIconToTexture(entry.Glyph, entry.button, 64, {GLYPH_SIZE, GLYPH_SIZE}, {GLYPH_SIZE, GLYPH_SIZE})
		entry.Glyph:SetAlpha(binding and 1 or UNSET_ALPHA)
		entry.Label:SetText(binding and GetName(binding) or '')
		if PAGE_BINDINGS[binding] then
			self.pageCross = entry.cross;
		end
	end
	self.Title:SetText(('%s  %s'):format(self:GetTitleSlug(), L'Shortcuts'):trim())
	self.Extras:SetText(self:GetExtras(set))
	self:UpdatePips()
	self.dirty = false;
end

---------------------------------------------------------------
-- Display
---------------------------------------------------------------
function Legend:Present()
	if ( self.dirty ~= false ) then
		self:Update()
	end
	local hideBars = db('shortcutsLegendHideBars')
	self:UpdatePips()
	self:SetPoint('BOTTOM', 0, hideBars and OFFSET_ALONE or OFFSET_BARS)
	self:Show()
	db.Alpha.FadeIn(self, FADE_TIME, self:GetAlpha(), 1)
	if ( hideBars and not db.UIHandle.HintBar:IsShown() ) then
		self.barsHidden = true;
		db:TriggerEvent('OnHintsFocus', self, true)
	end
end

function Legend:Dismiss()
	if self.barsHidden then
		self.barsHidden = nil;
		db:TriggerEvent('OnHintsClear', self)
	end
	if not self:IsShown() then return end;
	db.Alpha.FadeOut(self, FADE_TIME, self:GetAlpha(), 0, {
		finishedFunc = self.Hide;
		finishedArg1 = self;
	})
end

function Legend:OnShortcutsHeld(held)
	if self.timer then
		self.timer = self.timer:Cancel()
	end
	if not ( held and db('shortcutsLegend') ) then
		return self:Dismiss()
	end
	self.timer = C_Timer.NewTimer(db('shortcutsLegendDelay'), function()
		self.timer = nil;
		self:Present()
	end)
end

function Legend:OnContentChanged()
	self.dirty = true;
	if self:IsShown() then
		self:Update()
	end
end

function Legend:ACTIONBAR_PAGE_CHANGED()
	if self:IsShown() then
		self:UpdatePips()
	end
end

db:RegisterCallback('OnShortcutsHeld', Legend.OnShortcutsHeld, Legend)
db:RegisterCallbacks(Legend.OnContentChanged, Legend,
	'OnShortcutsChanged',
	'OnNewBindings',
	'OnIconsChanged',
	'Gamepad/Active',
	'Settings/shortcutsZoomStick',
	'Settings/shortcutsChord',
	'Settings/pageSwapCount'
);
