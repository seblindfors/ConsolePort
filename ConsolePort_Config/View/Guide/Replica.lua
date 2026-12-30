local env, db, _, L = CPAPI.GetEnv(...);
local Replica = {}; env.Replica = Replica;
local GetAsset = CPAPI.GetAsset;
local WHITE = CreateColor(1, 1, 1, 1);

local function GetBarAsset(path)
	return ([[Interface\AddOns\ConsolePort_Bar\Assets\%s]]):format(path)
end

local function GetModifierButton(modifier)
	return db('Gamepad/Index/Modifier/Key/' .. modifier)
end

-- @param chord : modifier prefix and button, such as SHIFT-PAD1
-- @return icon : texture of what the chord is bound to, nil when it has none
local function GetChordIcon(chord)
	local binding = GetBindingAction(chord)
	local slot = db.Actionbar.Binding[binding];
	if slot then
		return GetActionTexture(slot)
	end
	return db.Bindings:GetIcon(binding)
end

---------------------------------------------------------------
local Canvas = {};
---------------------------------------------------------------

local function ResetTexture(_, texture)
	for mask in pairs(texture.masks or {}) do
		texture:RemoveMaskTexture(mask)
		mask:Hide()
	end
	if texture.gradient then
		texture:SetGradient('HORIZONTAL', WHITE, WHITE)
	end
	texture.masks, texture.gradient = nil, nil;
	texture:SetTexture(nil)
	texture:SetTexCoord(0, 1, 0, 1)
	texture:SetVertexColor(1, 1, 1, 1)
	texture:SetAlpha(1)
	texture:SetBlendMode('BLEND')
	texture:SetRotation(0)
	texture:SetDesaturated(false)
	texture:ClearAllPoints()
	texture:Hide()
end

local function ResetText(_, text)
	text:SetText('')
	text:SetTextColor(1, 1, 1, 1)
	text:SetAlpha(1)
	text:SetWidth(0)
	text:SetJustifyH('CENTER')
	text:ClearAllPoints()
	text:Hide()
end

function Canvas:OnLoad()
	self:SetClipsChildren(true)
	self.Stage = CreateFrame('Frame', nil, self)
	self.Stage:SetSize(1, 1)
	self.textures = CreateTexturePool(self.Stage, 'ARTWORK', 0, nil, ResetTexture)
	self.texts    = CreateFontStringPool(self.Stage, 'OVERLAY', 0, 'GameFontHighlight', ResetText)
	self.masks, self.lines = {}, {};
end

function Canvas:Clear()
	self.textures:ReleaseAll()
	self.texts:ReleaseAll()
	for line in pairs(self.lines) do
		line:Hide()
	end
end

-- @param scale : size of the stage against the real element
-- @param x, y  : stage origin from the middle of the canvas, in canvas units
function Canvas:SetStage(scale, x, y)
	self.scale = scale;
	self.Stage:SetScale(scale)
	self.Stage:ClearAllPoints()
	self.Stage:SetPoint('CENTER', self, 'CENTER', (x or 0) / scale, (y or 0) / scale)
end

-- @param x, y : middle of the texture from the stage origin
function Canvas:Texture(layer, level, width, height, x, y)
	local texture = self.textures:Acquire()
	texture:SetDrawLayer(layer, level or 0)
	texture:SetSize(width, height)
	texture:SetPoint('CENTER', self.Stage, 'CENTER', x or 0, y or 0)
	texture:Show()
	return texture;
end

-- @param inset : distance of the mask inside the texture on each side
-- @param wrap  : wrap mode outside the mask, black unless given
function Canvas:Mask(texture, file, inset, wrap)
	local mask;
	for candidate in pairs(self.masks) do
		if not candidate:IsShown() then
			mask = candidate;
			break;
		end
	end
	if not mask then
		mask = self.Stage:CreateMaskTexture()
		self.masks[mask] = true;
	end
	mask:SetTexture(file, wrap or 'CLAMPTOBLACKADDITIVE', wrap or 'CLAMPTOBLACKADDITIVE')
	mask:ClearAllPoints()
	mask:SetPoint('TOPLEFT', texture, 'TOPLEFT', inset or 0, -(inset or 0))
	mask:SetPoint('BOTTOMRIGHT', texture, 'BOTTOMRIGHT', -(inset or 0), inset or 0)
	mask:Show()
	texture:AddMaskTexture(mask)
	texture.masks = texture.masks or {};
	texture.masks[mask] = true;
	return mask;
end

-- @param size, atlasSize : edge of the glyph as a texture file and as an atlas
function Canvas:Glyph(button, size, atlasSize, x, y, style)
	local glyph = self:Texture('OVERLAY', 7, size, size, x, y)
	local edge  = db.Gamepad.UseAtlasIcons and atlasSize or size;
	db.Gamepad.SetIconToTexture(glyph, button, style or 32)
	glyph:SetSize(edge, edge)
	return glyph;
end

function Canvas:Text(font, text, point, x, y, width)
	local string = self.texts:Acquire()
	string:SetFontObject(font)
	string:SetPoint(point or 'CENTER', self.Stage, 'CENTER', x or 0, y or 0)
	if width then
		string:SetWidth(width)
	end
	string:SetText(text)
	string:Show()
	return string;
end

function Canvas:Line(fromX, fromY, toX, toY, thickness, r, g, b, a)
	local line;
	for candidate in pairs(self.lines) do
		if not candidate:IsShown() then
			line = candidate;
			break;
		end
	end
	if not line then
		line = self.Stage:CreateLine(nil, 'BORDER')
		self.lines[line] = true;
	end
	line:SetColorTexture(r, g, b, a)
	line:SetThickness(thickness)
	line:SetStartPoint('CENTER', self.Stage, fromX, fromY)
	line:SetEndPoint('CENTER', self.Stage, toX, toY)
	line:Show()
	return line;
end

-- @param x, y : middle of the panel from the stage origin
function Canvas:Panel(width, height, x, y)
	local line = 3 / self.scale;
	local edge = self:Texture('ARTWORK', 6, width + line, height + line, x, y)
	edge:SetColorTexture(0.5, 0.5, 0.5, 1)
	local fill = self:Texture('ARTWORK', 7, width, height, x, y)
	fill:SetColorTexture(0.03, 0.03, 0.06, 1)
	return fill;
end

---------------------------------------------------------------
-- Shared pieces
---------------------------------------------------------------
-- @param x, y : tip of the interface cursor's pointer
local function DrawPointer(canvas, x, y)
	local arrow = canvas:Texture('OVERLAY', 1, 22, 18, x + 9, y - 7)
	if not CPAPI.SetAtlas(arrow, 'Navigation-Tracked-Arrow') then
		arrow:SetTexture([[Interface\WorldMap\WorldMapArrow]])
	end
	arrow:SetSize(22, 18)
	arrow:SetRotation(rad(45))
end

---------------------------------------------------------------
-- Action bar, cluster look
---------------------------------------------------------------
local CLUSTER_SCALE, CLUSTER_RISE, CLUSTER_PULL = 0.44, -12, 40;
local CLUSTER_MAIN, CLUSTER_SIDE, CLUSTER_MIDDLE, CLUSTER_SHADOW = 64, 58, 52.2, 82;
local CLUSTER_FLYOUT_ICON = 46;
local CLUSTER = {
	{ 'PADDLEFT',     'LEFT',  -404.5, 40 };
	{ 'PADDRIGHT',    'RIGHT', -274.5, 40 };
	{ 'PADDUP',       'UP',    -340.5, 84 };
	{ 'PADDDOWN',     'DOWN',  -340.5, 0  };
	{ 'PADLSHOULDER', 'UP',    -124.5, 40 };
	{ 'PADLTRIGGER',  'DOWN',  -184.5, 0  };
	{ 'PAD2',         'RIGHT',  404.5, 40 };
	{ 'PAD3',         'LEFT',   274.5, 40 };
	{ 'PAD4',         'UP',     340.5, 84 };
	{ 'PAD1',         'DOWN',   340.5, 0  };
	{ 'PADRSHOULDER', 'UP',     124.5, 40 };
	{ 'PADRTRIGGER',  'DOWN',   184.5, 0  };
};
local FLYOUT = {
	DOWN = {
		{ 'SHIFT-',      'M1', -34.81, -30.06, { 0,0, 1,0, 0,1, 1,1 } };
		{ 'CTRL-',       'M2',  34.81, -30.06, { 0,1, 1,1, 0,0, 1,0 } };
		{ 'CTRL-SHIFT-', 'M3',  0,     -48.11, { 0,1, 1,1, 0,0, 1,0 } };
	};
	UP = {
		{ 'SHIFT-',      'M1', -34.81,  30.06, { 1,0, 0,0, 1,1, 0,1 } };
		{ 'CTRL-',       'M2',  34.81,  30.06, { 1,1, 0,1, 1,0, 0,0 } };
		{ 'CTRL-SHIFT-', 'M3',  0,      48.11, { 1,1, 0,1, 1,0, 0,0 } };
	};
	LEFT = {
		{ 'SHIFT-',      'M1', -30.06,  34.81, { 1,0, 1,1, 0,0, 0,1 } };
		{ 'CTRL-',       'M2', -30.06, -34.81, { 1,1, 1,0, 0,1, 0,0 } };
		{ 'CTRL-SHIFT-', 'M3', -48.11,  0,     { 1,0, 1,1, 0,0, 0,1 } };
	};
	RIGHT = {
		{ 'SHIFT-',      'M1',  30.06,  34.81, { 0,0, 0,1, 1,0, 1,1 } };
		{ 'CTRL-',       'M2',  30.06, -34.81, { 0,1, 0,0, 1,1, 1,0 } };
		{ 'CTRL-SHIFT-', 'M3',  48.11,  0,     { 0,0, 0,1, 1,0, 1,1 } };
	};
};

local function DrawRoundIcon(canvas, icon, size, x, y, mask, inset)
	local empty = canvas:Texture('BORDER', -1, size, size, x, y)
	empty:SetTexture(GetAsset([[Textures\Button\EmptyIcon]]))
	empty:SetDesaturated(true)
	empty:SetVertexColor(0.5, 0.5, 0.5, 1)
	canvas:Mask(empty, mask, inset)
	if icon then
		local texture = canvas:Texture('BORDER', 0, size, size, x, y)
		texture:SetTexture(icon)
		canvas:Mask(texture, mask, inset)
	end
end

-- @param id : M1, M2 or M3, the set the flyout belongs to
local function DrawFlyoutButton(canvas, icon, id, dir, x, y, coords, shift, ctrl)
	local middle = id == 'M3';
	DrawRoundIcon(canvas, icon, CLUSTER_FLYOUT_ICON, x, y,
		GetBarAsset(([[Textures\Masks\Cooldowns\%s_%s]]):format(id, dir)), middle and 1 or 0)
	local edge   = middle and CLUSTER_MIDDLE or CLUSTER_SIDE;
	local border = canvas:Texture('ARTWORK', 0, edge, edge, x, y)
	border:SetTexture(GetBarAsset(middle and [[Textures\Cluster\RoundSilver\FlyoutMiddle]] or [[Textures\Cluster\RoundSilver\FlyoutSide]]))
	border:SetTexCoord(unpack(coords))
	if middle then
		canvas:Glyph(shift, 20, 12, x - 4, y):SetAlpha(0.75)
		canvas:Glyph(ctrl,  20, 12, x + 4, y):SetAlpha(0.75)
	else
		canvas:Glyph(id == 'M1' and shift or ctrl, 20, 12, x, y):SetAlpha(0.75)
	end
end

local function DrawFlyout(canvas, button, dir, x, y)
	local shift, ctrl = GetModifierButton('SHIFT'), GetModifierButton('CTRL')
	if ( button == shift or button == ctrl ) then return end;
	for _, flyout in ipairs(FLYOUT[dir]) do
		local prefix, id, offsetX, offsetY, coords = unpack(flyout)
		local icon = GetChordIcon(prefix .. button)
		if icon then
			DrawFlyoutButton(canvas, icon, id, dir, x + offsetX, y + offsetY, coords, shift, ctrl)
		end
	end
end

function Replica.BarCluster(canvas)
	canvas:SetStage(CLUSTER_SCALE, 0, CLUSTER_RISE)
	for _, cluster in ipairs(CLUSTER) do
		local button, dir, x, y = unpack(cluster)
		x = x + ( x < 0 and CLUSTER_PULL or -CLUSTER_PULL );
		DrawFlyout(canvas, button, dir, x, y)
		local shadow = canvas:Texture('BACKGROUND', 0, CLUSTER_SHADOW, CLUSTER_SHADOW, x, y - 6)
		shadow:SetTexture(GetAsset([[Textures\Button\Shadow]]))
		shadow:SetAlpha(0.3)
		DrawRoundIcon(canvas, GetChordIcon(button), CLUSTER_MAIN, x, y, GetAsset([[Textures\Button\Mask]]))
		local border = canvas:Texture('ARTWORK', 1, CLUSTER_MAIN, CLUSTER_MAIN, x, y)
		border:SetTexture(GetBarAsset([[Textures\Cluster\RoundSilver\Main]]))
		canvas:Glyph(button, 42, 24, x, y + CLUSTER_MAIN / 2 - 2)
	end
end

---------------------------------------------------------------
-- Action bar, crossbar looks
---------------------------------------------------------------
local SLOT_SIZE, SLOT_FRAME_WIDTH, SLOT_FRAME_HEIGHT = 45, 52, 51;
local CROSSBAR_HAND = {
	{ 'PADDLEFT',  -177.5,   0 }; { 'PAD2',  177.5,   0 };
	{ 'PADDRIGHT',  -77.5,   0 }; { 'PAD3',   77.5,   0 };
	{ 'PADDDOWN',  -127.5, -25 }; { 'PAD1',  127.5, -25 };
	{ 'PADDUP',    -127.5,  25 }; { 'PAD4',  127.5,  25 };
};
local CROSSBAR_TRIGGERS = {
	{ 'PADLSHOULDER', -27.5,  25 }; { 'PADRSHOULDER', 27.5,  25 };
	{ 'PADLTRIGGER',  -27.5, -25 }; { 'PADRTRIGGER',  27.5, -25 };
};
local TRIPLE_HAND_SHIFT = 50;
local TRIPLE = {
	{ prefix = 'SHIFT-'; x = -325; y = 0; scale = 1    };
	{ prefix = '';       x = 0;    y = 0; scale = 1.05 };
	{ prefix = 'CTRL-';  x = 325;  y = 0; scale = 1    };
};
local TRIPLE_DIVIDERS, TRIPLE_TRIGGER_RISE, TRIPLE_LABEL = { -166, 166 }, 100, 1.6;
local TRIPLE_TRIGGERS = {
	{ 'PADLSHOULDER', -82.5, 0 }; { 'PADLTRIGGER', -32.5, 0 };
	{ 'PADRTRIGGER',   32.5, 0 }; { 'PADRSHOULDER', 82.5, 0 };
};

-- @param x, y, scale : middle and scale of the group the slot belongs to
-- @param label       : scale of the button glyph against the slot, 1 when nil
local function DrawSlot(canvas, button, prefix, slotX, slotY, x, y, scale, label)
	local size, centerX, centerY = SLOT_SIZE * scale, x + slotX * scale, y + slotY * scale;
	local icon = GetChordIcon(prefix .. button)
	local art  = canvas:Texture('BACKGROUND', 0, size, size, centerX, centerY)
	CPAPI.SetAtlas(art, icon and 'ui-hud-actionbar-iconframe-slot' or 'UI-HUD-ActionBar-IconFrame-Background')
	art:SetSize(size, size)
	if icon then
		local texture = canvas:Texture('BORDER', 0, size, size, centerX, centerY)
		texture:SetTexture(icon)
		canvas:Mask(texture, GetAsset([[Textures\Button\EmptyIcon]]))
	end
	local frame = canvas:Texture('ARTWORK', 0, SLOT_FRAME_WIDTH * scale, SLOT_FRAME_HEIGHT * scale,
		centerX + ( SLOT_FRAME_WIDTH - SLOT_SIZE ) * scale / 2, centerY - ( SLOT_FRAME_HEIGHT - SLOT_SIZE ) * scale / 2)
	CPAPI.SetAtlas(frame, 'UI-HUD-ActionBar-IconFrame-AddRow')
	frame:SetSize(SLOT_FRAME_WIDTH * scale, SLOT_FRAME_HEIGHT * scale)
	label = scale * ( label or 1 );
	canvas:Glyph(button, 20 * label, 12 * label, centerX, centerY + size / 2 - 2 * scale)
end

local function DrawSlots(canvas, slots, prefix, shift, x, y, scale, label)
	for _, slot in ipairs(slots) do
		local button, slotX, slotY = unpack(slot)
		DrawSlot(canvas, button, prefix, slotX - ( slotX < 0 and -shift or shift ), slotY, x, y, scale, label)
	end
end

function Replica.BarCrossbarMinimal(canvas)
	canvas:SetStage(0.9, 0, -4)
	DrawSlots(canvas, CROSSBAR_HAND, '', 0, 0, 0, 1)
	DrawSlots(canvas, CROSSBAR_TRIGGERS, '', 0, 0, 0, 1)
end

function Replica.BarCrossbarTriple(canvas)
	canvas:SetStage(0.4, 0, -10)
	for _, group in ipairs(TRIPLE) do
		DrawSlots(canvas, CROSSBAR_HAND, group.prefix, TRIPLE_HAND_SHIFT, group.x, group.y, group.scale, TRIPLE_LABEL)
	end
	for _, x in ipairs(TRIPLE_DIVIDERS) do
		canvas:Texture('ARTWORK', 0, 3, 110, x, 0):SetColorTexture(0.6, 0.5, 0.35, 0.5)
	end
	DrawSlots(canvas, TRIPLE_TRIGGERS, '', 0, 0, TRIPLE_TRIGGER_RISE, 0.75, TRIPLE_LABEL)
end

---------------------------------------------------------------
-- Game menu
---------------------------------------------------------------
local MENU_SCALE, MENU_WIDTH, MENU_TOP = 0.44, 300, 241;
local MENU_BUTTON_WIDTH, MENU_BUTTON_HEIGHT, MENU_SECTION = 200, 36, 20;
local MENU_BUTTONS = {
	{ GAMEMENU_OPTIONS };
	{ ADDONS, true };
	{ HUD_EDIT_MODE_MENU };
	{ GAMEMENU_SUPPORT or GAMEMENU_HELP };
	{ MACROS };
	{ LOG_OUT or LOGOUT, true };
	{ EXIT_GAME };
	{ RETURN_TO_GAME, true };
};

local function DrawRedButton(canvas, text, y)
	local info = C_Texture.GetAtlasInfo('128-RedButton-Left')
	if info then
		local cap = info.width * MENU_BUTTON_HEIGHT / info.height;
		local left = canvas:Texture('ARTWORK', 0, cap, MENU_BUTTON_HEIGHT, ( cap - MENU_BUTTON_WIDTH ) / 2, y)
		left:SetAtlas('128-RedButton-Left')
		local right = canvas:Texture('ARTWORK', 0, cap, MENU_BUTTON_HEIGHT, ( MENU_BUTTON_WIDTH - cap ) / 2, y)
		right:SetAtlas('128-RedButton-Right')
		local center = canvas:Texture('ARTWORK', 0, MENU_BUTTON_WIDTH - cap * 2, MENU_BUTTON_HEIGHT, 0, y)
		center:SetAtlas('_128-RedButton-Center')
	else
		local button = canvas:Texture('ARTWORK', 0, MENU_BUTTON_WIDTH, MENU_BUTTON_HEIGHT, 0, y)
		button:SetTexture([[Interface\Buttons\UI-Panel-Button-Up]])
		button:SetTexCoord(0, 0.625, 0, 0.6875)
	end
	canvas:Text(info and GameFontHighlightLarge or GameFontNormal, text, 'CENTER', 0, y)
end

function Replica.Menu(canvas)
	canvas:SetStage(MENU_SCALE, 0, 100 - MENU_TOP * MENU_SCALE - 4)
	local column = canvas:Texture('BACKGROUND', 0, MENU_WIDTH, 620, 0, 0)
	column:SetTexture(GetAsset([[Textures\Menu\Gradient.jpg]]))
	column:SetTexCoord(0.27, 0.73, 0.2, 0.8)
	column:SetAlpha(0.85)
	local emblem = canvas:Texture('ARTWORK', 1, 58, 58, 0, MENU_TOP - 35)
	emblem:SetTexture(GetAsset([[Textures\Logo\CP_Thumb]]))
	canvas:Glyph(db('UICursorLeftClick') or 'PAD1', 24, 24, 26, MENU_TOP - 61, 64)
	local y = MENU_TOP - 26 - 48;
	for _, button in ipairs(MENU_BUTTONS) do
		local text, section = unpack(button)
		if text then
			y = y - ( section and MENU_SECTION or 0 );
			DrawRedButton(canvas, text, y - MENU_BUTTON_HEIGHT / 2)
			y = y - MENU_BUTTON_HEIGHT;
		end
	end
end

---------------------------------------------------------------
-- Quick menu
---------------------------------------------------------------
local QUICK_BUTTON, QUICK_STRIDE = 48, 52;
local QUICK_ITEMS = { 134414, 134939, 132624, 133971 };
local PING_KITS = { 'Attack', 'Warning', 'OnMyWay', 'Assist', 'NonThreat', 'Threat' };
local PING_HINTS = {
	{ 'PAD1', BINDING_NAME_TARGETFOCUS };
	{ 'PAD3', BINDING_NAME_TARGETMOUSEOVER };
	{ 'PAD4', BINDING_NAME_TARGETSELF };
	{ 'PAD2', CLOSE };
};

local function DrawQuickRow(canvas, title, x, y, count, draw)
	canvas:Text(GameFontNormalSmall, title, 'BOTTOMLEFT', x, y + 4)
	for index = 1, count do
		draw(index, x + ( index - 1 ) * QUICK_STRIDE + QUICK_BUTTON / 2, y - QUICK_BUTTON / 2)
	end
end

local function DrawHints(canvas, title, hints, x, y, width)
	local height = 26 + #hints * 26;
	canvas:Panel(width, height, x + width / 2, y - height / 2)
	canvas:Text(GameTooltipHeaderText, title, 'TOPLEFT', x + 10, y - 8)
	for index, hint in ipairs(hints) do
		canvas:Text(GameTooltipText, env:GetTooltipPrompt(unpack(hint)), 'TOPLEFT', x + 10, y - 4 - index * 26)
	end
end

function Replica.World(canvas)
	canvas:SetStage(0.7, -168, 46)
	local slug = db.Hotkeys:GetButtonSlugForBinding(db.Bindings.Custom.QuickMenu, false, true)
	local back = canvas:Texture('BACKGROUND', 0, 500, 190, 250, -91)
	back:SetTexture(GetAsset([[Textures\Menu\Gradient.jpg]]))
	back:SetGradient('HORIZONTAL', CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 0))
	back.gradient = true;
	local side = canvas:Texture('ARTWORK', 0, 2, 190, 0, -91)
	side:SetColorTexture(0.5, 0.5, 0.5, 1)
	local top = canvas:Texture('ARTWORK', 0, 500, 2, 250, 4)
	top:SetColorTexture(0.5, 0.5, 0.5, 1)
	top:SetGradient('HORIZONTAL', CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 0))
	top.gradient = true;
	local arrow = canvas:Texture('OVERLAY', 0, 20, 20, 1, 4)
	CPAPI.SetAtlas(arrow, 'UI-HUD-ActionBar-PageDownArrow-Mouseover')
	arrow:SetSize(20, 20)
	canvas:Text(GameFontNormalLarge, slug or '', 'BOTTOM', 0, 16)

	local hasPings = C_Texture.GetAtlasInfo('Ping_Marker_Icon_Attack') ~= nil;
	DrawQuickRow(canvas, hasPings and PING_SYSTEM_LABEL or BUFFOPTIONS_LABEL, 12, -20, #PING_KITS, function(index, x, y)
		if hasPings then
			local kit  = PING_KITS[index];
			local base = canvas:Texture('BORDER', 0, QUICK_BUTTON, QUICK_BUTTON, x, y)
			base:SetAtlas('Ping_UnitMarker_BG_' .. kit)
			local icon = canvas:Texture('ARTWORK', 0, QUICK_BUTTON - 19, QUICK_BUTTON - 18, x + 0.5, y)
			icon:SetAtlas('Ping_Marker_Icon_' .. kit)
			if ( index == #PING_KITS ) then
				local focus = canvas:Texture('OVERLAY', 0, QUICK_BUTTON + 13, QUICK_BUTTON + 4, x + 1.5, y - 2)
				focus:SetAtlas('Ping_OVMarker_Pointer_' .. kit)
				DrawPointer(canvas, x + 8, y - 8)
			end
		else
			local frame = canvas:Texture('ARTWORK', 0, QUICK_BUTTON + 4, QUICK_BUTTON + 3, x + 1, y - 0.5)
			CPAPI.SetAtlas(frame, 'UI-HUD-ActionBar-IconFrame')
			frame:SetSize(QUICK_BUTTON + 4, QUICK_BUTTON + 3)
		end
	end)
	DrawQuickRow(canvas, ITEMS, 12, -100, #QUICK_ITEMS, function(index, x, y)
		local icon = canvas:Texture('BORDER', 0, QUICK_BUTTON, QUICK_BUTTON, x, y)
		icon:SetTexture(QUICK_ITEMS[index])
		canvas:Mask(icon, GetAsset([[Textures\Button\EmptyIcon]]))
		local frame = canvas:Texture('ARTWORK', 0, QUICK_BUTTON + 4, QUICK_BUTTON + 3, x + 1, y - 0.5)
		CPAPI.SetAtlas(frame, 'UI-HUD-ActionBar-IconFrame')
		frame:SetSize(QUICK_BUTTON + 4, QUICK_BUTTON + 3)
	end)
	DrawHints(canvas, hasPings and PING_TYPE_THREAT or CLOSE, PING_HINTS,
		12 + ( #PING_KITS - 1 ) * QUICK_STRIDE + QUICK_BUTTON, -68, 190)
end

---------------------------------------------------------------
-- Interface cursor
---------------------------------------------------------------
local BAG_SLOT, BAG_STRIDE, BAG_COLUMNS, BAG_ROWS = 37, 41, 4, 2;
local TIP_WIDTH, TIP_GAP = 168, 4;
local BAG_PAD, BAG_HEADER = 8, 22;
local BAG_ITEMS = { [1] = 132624; [2] = 134414; [4] = 134939 };
local BAG_FOCUS, BAG_FOCUS_ITEM = 2, 6948;
local GetItemName = C_Item and C_Item.GetItemNameByID or GetItemInfo;

function Replica.Cursor(canvas)
	canvas:SetStage(1.1, -2, -21)
	local left, right = -BAG_SLOT / 2 - BAG_PAD, ( BAG_COLUMNS - 1 ) * BAG_STRIDE + BAG_SLOT / 2 + BAG_PAD;
	local top, bottom = BAG_SLOT / 2 + BAG_HEADER, -( BAG_ROWS - 1 ) * BAG_STRIDE - BAG_SLOT / 2 - BAG_PAD;
	local width, height, middleX, middleY = right - left, top - bottom, ( left + right ) / 2, ( top + bottom ) / 2;
	canvas:Texture('BACKGROUND', -3, width + 3, height + 3, middleX, middleY):SetColorTexture(0.4, 0.33, 0.2, 1)
	canvas:Texture('BACKGROUND', -2, width, height, middleX, middleY):SetColorTexture(0.1, 0.08, 0.06, 1)
	canvas:Text(GameFontNormalSmall, BACKPACK_TOOLTIP, 'CENTER', middleX + 20, top - BAG_HEADER / 2)
	local focusX, focusY;
	for index = 1, BAG_COLUMNS * BAG_ROWS do
		local column, row = ( index - 1 ) % BAG_COLUMNS, math.floor(( index - 1 ) / BAG_COLUMNS)
		local x, y = column * BAG_STRIDE, -row * BAG_STRIDE;
		local slot = canvas:Texture('BACKGROUND', 0, BAG_SLOT, BAG_SLOT, x, y)
		slot:SetTexture([[Interface\PaperDoll\UI-Backpack-EmptySlot]])
		if BAG_ITEMS[index] then
			canvas:Texture('BORDER', 0, BAG_SLOT, BAG_SLOT, x, y):SetTexture(BAG_ITEMS[index])
		end
		local frame = canvas:Texture('ARTWORK', 0, BAG_SLOT * 64 / 37, BAG_SLOT * 64 / 37, x, y)
		frame:SetTexture([[Interface\Buttons\UI-Quickslot2]])
		if ( index == BAG_FOCUS ) then
			focusX, focusY = x, y;
			local glow = canvas:Texture('ARTWORK', 1, BAG_SLOT, BAG_SLOT, x, y)
			glow:SetTexture([[Interface\Buttons\ButtonHilight-Square]])
			glow:SetBlendMode('ADD')
		end
	end
	DrawPointer(canvas, focusX, focusY)
	canvas:Glyph(db('UICursorLeftClick'), 24, 24, focusX + 26, focusY - 26, 64)

	local name = GetItemName(BAG_FOCUS_ITEM) or L'Item';
	DrawHints(canvas, name, {
		{ db('UICursorRightClick'), USE };
		{ db('UICursorSpecial'), OPTIONS };
	}, focusX - BAG_SLOT / 2 - TIP_WIDTH, focusY + BAG_SLOT / 2 + TIP_GAP + 78, TIP_WIDTH)
end

---------------------------------------------------------------
-- Keyboard
---------------------------------------------------------------
local KEYS_RADIUS, KEYS_HOLE, KEYS_PALETTE, KEYS_KEY, KEYS_KEY_ART = 144, 50, 99.2, 24, 32;
local KEYS_LIST_WIDTH, KEYS_LIST_HEIGHT, KEYS_ROW = 150, 216, 20;
local KEYS = { 'abcd', 'efgh', 'ijkl', 'mnop', 'qrst', 'uvwx', 'yz"-', '!.,?' };
local KEYS_CENTER = {
	[[Interface\RAIDFRAME\ReadyCheck-NotReady]];
	[[Interface\RAIDFRAME\ReadyCheck-Ready]];
	[[Interface\AddOns\ConsolePort_Keyboard\Assets\IconSpace]];
	[[Interface\AddOns\ConsolePort_Keyboard\Assets\IconEraser]];
};
local KEYS_WORDS = { 'to', 'of', 'in', 'is', 'be', 'the', 'you', 'on' };
local KEYS_MODIFIERS = { 'SHIFT', 'CTRL', 'ALT' };
local KEYS_HINTS = {
	keyboardPrevWordButton = 'PADDUP';
	keyboardNextWordButton = 'PADDDOWN';
	keyboardAutoCorrButton = 'PADRSHOULDER';
};

local function GetKeyboardHints()
	local device = db('Gamepad/Active')
	if not device then return '' end;
	local function slug(varID)
		return device:GetHotkeyStringForButton(db(varID) or KEYS_HINTS[varID]) or '';
	end
	return ('%s%s %s   %s %s'):format(
		slug('keyboardPrevWordButton'), slug('keyboardNextWordButton'), L'Choose',
		slug('keyboardAutoCorrButton'), L'Insert')
end

local function GetKeyboardAsset(name)
	return ([[Interface\AddOns\ConsolePort_Keyboard\Assets\%s]]):format(name)
end

local function DrawDisc(canvas, level, radius, hole, r, g, b)
	local disc = canvas:Texture('BACKGROUND', level, radius * 2, radius * 2, 0, 0)
	disc:SetTexture(GetKeyboardAsset('Palette'))
	disc:SetVertexColor(r, g, b, 0.75)
	canvas:Mask(disc, GetKeyboardAsset('PaletteMask'), radius - hole, 'CLAMPTOWHITE')
end

-- @param draw  : function(index, x, y) for the top, right, bottom and left key
-- @param shade : grey of the keys, black when nil
local function DrawPalette(canvas, x, y, draw, shade)
	for index = 1, 4 do
		local angle = 90 - ( index - 1 ) * 90;
		local keyX, keyY = x + KEYS_KEY * cos(angle), y + KEYS_KEY * sin(angle);
		local key = canvas:Texture('BORDER', 0, KEYS_KEY_ART, KEYS_KEY_ART, keyX, keyY)
		key:SetTexture(GetKeyboardAsset('Char'))
		key:SetVertexColor(shade or 0, shade or 0, shade or 0, shade and 1 or 0.75)
		key:SetRotation(-rad(angle - 45))
		draw(index, keyX, keyY)
	end
end

function Replica.Keyboard(canvas)
	canvas:SetStage(0.58, -48, -8)
	DrawDisc(canvas, 1, KEYS_RADIUS, KEYS_HOLE, 0.12, 0.12, 0.12)
	DrawDisc(canvas, 2, KEYS_RADIUS, KEYS_RADIUS - 1, 0.35, 0.35, 0.35)
	DrawDisc(canvas, 3, KEYS_HOLE, KEYS_HOLE - 1, 0.35, 0.35, 0.35)
	for index, keys in ipairs(KEYS) do
		local angle = 90 - ( index - 1 ) * 360 / #KEYS;
		DrawPalette(canvas, KEYS_PALETTE * cos(angle), KEYS_PALETTE * sin(angle), function(key, x, y)
			canvas:Text(GameFontHighlightLarge, keys:sub(key, key), 'CENTER', x, y)
		end)
	end
	DrawPalette(canvas, 0, 0, function(key, x, y)
		canvas:Texture('ARTWORK', 0, 16, 16, x, y):SetTexture(KEYS_CENTER[key])
	end, 0.25)

	local listX = KEYS_RADIUS + 16 + KEYS_LIST_WIDTH / 2;
	local list = canvas:Texture('BACKGROUND', 0, KEYS_LIST_WIDTH, KEYS_LIST_HEIGHT, listX, 0)
	list:SetColorTexture(0.12, 0.12, 0.12, 0.75)
	local box = canvas:Texture('BORDER', 0, KEYS_LIST_WIDTH - 24, KEYS_ROW + 4, listX, KEYS_LIST_HEIGHT / 2 - 18)
	box:SetColorTexture(0, 0, 0, 0.6)
	canvas:Texture('ARTWORK', 0, 2, 14, listX, KEYS_LIST_HEIGHT / 2 - 18):SetColorTexture(1, 1, 1, 1)
	for index, word in ipairs(KEYS_WORDS) do
		local y = KEYS_LIST_HEIGHT / 2 - 28 - index * KEYS_ROW;
		if ( index == 1 ) then
			local focus = canvas:Texture('BORDER', 1, KEYS_LIST_WIDTH - 32, KEYS_ROW, listX, y)
			focus:SetTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]])
			focus:SetBlendMode('ADD')
		end
		canvas:Text(ChatFontNormal, word, 'CENTER', listX, y)
	end
	canvas:Text(GameFontNormalSmall, GetKeyboardHints(), 'TOP', listX, -KEYS_LIST_HEIGHT / 2 - 8)

	local held = {};
	for _, modifier in ipairs(KEYS_MODIFIERS) do
		held[#held + 1] = GetModifierButton(modifier);
	end
	for index, button in ipairs(held) do
		canvas:Glyph(button, 32, 20, ( index - ( #held + 1 ) / 2 ) * 26, KEYS_RADIUS + 16):SetAlpha(0.3)
	end
end

---------------------------------------------------------------
-- Targeting
---------------------------------------------------------------
local PLATE_WIDTH, PLATE_HEIGHT, PLATE_FOCUS, PLATE_IDLE = 76, 9, 1.3, 0.55;
local FIELD, FIELD_Y, PLAYER_Y, PLAYER_SIZE = { -100, 0, 100 }, 36, -40, 34;
local HOSTILE, FRIENDLY, GOLD = { 0.9, 0.2, 0.1 }, { 0.1, 0.8, 0.1 }, { 1, 0.82, 0 };
local VIEW_WIDE, VIEW_NARROW = 140, 50;
local FRAME_WIDTH, FRAME_HEIGHT, FRAME_STRIDE, FRAME_POWER = 170, 26, 29, 4;
local FRAMES = { UnitName('player'), TANK, HEALER, DAMAGER, DAMAGER };
local PROMPTS = { { 'PAD1' }, { 'PAD2' }, { 'PAD3' }, { 'PAD4' }, { 'PAD1', 'PAD2' } };
local CIRCLE_MASK = [[Interface\Masks\CircleMaskScalable]];

local function DrawPlate(canvas, name, x, y, color, focus)
	local scale = focus and PLATE_FOCUS or 1;
	local width, height = PLATE_WIDTH * scale, PLATE_HEIGHT * scale;
	local edge = canvas:Texture('BORDER', 0, width + 2, height + 2, x, y)
	edge:SetColorTexture(0, 0, 0, 1)
	local bar = canvas:Texture('ARTWORK', 0, width, height, x, y)
	bar:SetTexture([[Interface\TargetingFrame\UI-TargetingFrame-BarFill]])
	bar:SetVertexColor(unpack(color))
	local text = canvas:Text(focus and GameFontHighlight or GameFontHighlightSmall, name, 'BOTTOM', x, y + height / 2 + 3)
	if not focus then
		bar:SetAlpha(PLATE_IDLE)
		edge:SetAlpha(PLATE_IDLE)
		text:SetAlpha(PLATE_IDLE)
	end
end

-- @param focus : index of the unit picked, nil for none
local function DrawField(canvas, name, color, focus)
	for index, x in ipairs(FIELD) do
		DrawPlate(canvas, name, x, FIELD_Y, color, index == focus)
	end
end

local function DrawPortrait(canvas, size, x, y, level)
	local file, coords = CPAPI.GetClassIcon()
	local portrait = canvas:Texture('ARTWORK', level or 2, size, size, x, y)
	portrait:SetTexture(file)
	portrait:SetTexCoord(unpack(coords))
	canvas:Mask(portrait, CIRCLE_MASK)
	local border = canvas:Texture('ARTWORK', ( level or 2 ) + 1, size * 54 / 46, size * 54 / 46, x, y)
	border:SetTexture(GetAsset([[Textures\Cursor\RoundBorder]]))
end

-- @param slug : glyphs of the button the option is on, drawn under the player
local function DrawPlayer(canvas, slug)
	DrawPortrait(canvas, PLAYER_SIZE, 0, PLAYER_Y)
	canvas:Text(GameFontNormal, slug or '', 'LEFT', PLAYER_SIZE / 2 + 10, PLAYER_Y)
end

local function DrawSteps(canvas, focus)
	for index = focus, #FIELD - 1 do
		local arrow = canvas:Texture('ARTWORK', 0, 14, 14, ( FIELD[index] + FIELD[index + 1] ) / 2 + 6, FIELD_Y)
		arrow:SetTexture([[Interface\ChatFrame\ChatFrameExpandArrow]])
	end
end

-- @param reach : how far to each side the view takes in units, at the plates
local function DrawView(canvas, reach, alpha)
	local r, g, b = unpack(GOLD)
	canvas:Line(0, PLAYER_Y, -reach, FIELD_Y - 14, 2, r, g, b, alpha)
	canvas:Line(0, PLAYER_Y,  reach, FIELD_Y - 14, 2, r, g, b, alpha)
end

function Replica.TargetNearest(canvas, slug)
	canvas:SetStage(1, 0, 0)
	DrawField(canvas, ENEMY, HOSTILE, 2)
	DrawView(canvas, VIEW_WIDE, 0.3)
	DrawSteps(canvas, 2)
	DrawPlayer(canvas, slug)
end

function Replica.TargetNearestFriend(canvas, slug)
	canvas:SetStage(1, 0, 0)
	DrawField(canvas, FRIEND, FRIENDLY, 2)
	DrawView(canvas, VIEW_WIDE, 0.3)
	DrawSteps(canvas, 2)
	DrawPlayer(canvas, slug)
end

function Replica.TargetScan(canvas, slug)
	canvas:SetStage(1, 0, 0)
	DrawField(canvas, ENEMY, HOSTILE, 2)
	DrawView(canvas, VIEW_NARROW, 0.6)
	DrawPlayer(canvas, slug)
end

local function DrawReticle(canvas, x, y, color)
	local r, g, b = unpack(color)
	for _, arm in ipairs({ { 0, 9, 2, 10 }, { 0, -9, 2, 10 }, { 9, 0, 10, 2 }, { -9, 0, 10, 2 } }) do
		local offsetX, offsetY, width, height = unpack(arm)
		canvas:Texture('OVERLAY', 0, width, height, x + offsetX, y + offsetY):SetColorTexture(r, g, b, 1)
	end
	canvas:Texture('OVERLAY', 0, 3, 3, x, y):SetColorTexture(r, g, b, 1)
end

local function DrawHold(canvas, slug, name, color)
	canvas:SetStage(1, 0, 0)
	DrawField(canvas, name, color, 3)
	DrawReticle(canvas, FIELD[3], FIELD_Y - 22, GOLD)
	local ring = canvas:Texture('ARTWORK', 0, PLAYER_SIZE * 2, PLAYER_SIZE * 0.8, 0, PLAYER_Y - PLAYER_SIZE / 2 + 2)
	ring:SetTexture(GetAsset([[Textures\Cursor\Ring]]))
	ring:SetVertexColor(unpack(GOLD))
	DrawPlayer(canvas, slug)
end

function Replica.TargetHostile(canvas, slug)
	DrawHold(canvas, slug, ENEMY, HOSTILE)
end

function Replica.TargetFriendly(canvas, slug)
	DrawHold(canvas, slug, FRIEND, FRIENDLY)
end

function Replica.SoftTarget(canvas)
	canvas:SetStage(1, 0, 0)
	DrawField(canvas, ENEMY, HOSTILE, 2)
	canvas:Line(0, PLAYER_Y + PLAYER_SIZE / 2 + 4, 0, FIELD_Y - 12, 2, 1, 1, 1, 0.35)
	DrawPlayer(canvas)
end

function Replica.Interact(canvas, slug)
	canvas:SetStage(1, 0, 0)
	local icon = canvas:Texture('ARTWORK', 0, 22, 22, 0, FIELD_Y + 26)
	icon:SetTexture([[Interface\GossipFrame\GossipGossipIcon]])
	local name = canvas:Text(GameFontHighlight, MINIMAP_TRACKING_INNKEEPER or FRIEND, 'CENTER', 0, FIELD_Y + 4)
	name:SetTextColor(unpack(FRIENDLY))
	canvas:Line(0, PLAYER_Y + PLAYER_SIZE / 2 + 4, 0, FIELD_Y - 10, 2, 1, 1, 1, 0.35)
	DrawPlayer(canvas, slug)
end

-- @param draw : function(index, right, y) for what each frame carries
local function DrawFrames(canvas, draw)
	canvas:SetStage(1, 0, 0)
	for index, name in ipairs(FRAMES) do
		local y = ( ( #FRAMES + 1 ) / 2 - index ) * FRAME_STRIDE;
		local health = FRAME_HEIGHT - FRAME_POWER - 1;
		local back = canvas:Texture('BACKGROUND', 0, FRAME_WIDTH + 2, FRAME_HEIGHT + 2, 0, y)
		back:SetColorTexture(0, 0, 0, 1)
		local bar = canvas:Texture('BORDER', 0, FRAME_WIDTH, health, 0, y + ( FRAME_HEIGHT - health ) / 2)
		bar:SetTexture([[Interface\RaidFrame\Raid-Bar-Hp-Fill]])
		bar:SetVertexColor(0, 0.7, 0, 1)
		local power = canvas:Texture('BORDER', 0, FRAME_WIDTH, FRAME_POWER, 0, y - ( FRAME_HEIGHT - FRAME_POWER ) / 2)
		power:SetTexture([[Interface\RaidFrame\Raid-Bar-Resource-Fill]])
		power:SetVertexColor(0.2, 0.4, 0.9, 1)
		local text = canvas:Text(GameFontHighlightSmall, name, 'LEFT', 8 - FRAME_WIDTH / 2, y + FRAME_POWER / 2)
		text:SetJustifyH('LEFT')
		draw(index, FRAME_WIDTH / 2, y + FRAME_POWER / 2)
	end
end

function Replica.UnitHotkey(canvas)
	DrawFrames(canvas, function(index, right, y)
		local prompts = PROMPTS[index];
		for slot, button in ipairs(prompts) do
			canvas:Glyph(button, 20, 20, right - 14 - ( #prompts - slot ) * 20, y, 64)
		end
	end)
end

function Replica.RaidCursor(canvas)
	DrawFrames(canvas, function(index, right, y)
		if ( index == 2 ) then
			DrawPortrait(canvas, 42, right - 8, y - 12, 4)
			DrawPointer(canvas, right - 50, y + 14)
		end
	end)
end

---------------------------------------------------------------
-- Canvas factory
---------------------------------------------------------------
function Replica.CreateCanvas(parent, width, height)
	local canvas = Mixin(CreateFrame('Frame', nil, parent), Canvas)
	canvas:SetSize(width, height)
	canvas:OnLoad()
	return canvas;
end

-- @param scene : name of the element to draw, nil for an empty canvas
function Replica.Draw(canvas, scene, ...)
	canvas:Clear()
	canvas:SetShown(scene ~= nil)
	if scene then
		Replica[scene](canvas, ...)
	end
end
