local DP, env, db, _, L = 1, CPAPI.GetEnv(...);
local Settings = env:GetContextPanel();
local Wiring, Actionbar = db.Wiring, db.Actionbar;

---------------------------------------------------------------
-- Bar wiring editor
---------------------------------------------------------------
-- One board per bar family. Left column: bars that carry
-- bindings, one jack per paging rule. Right column: the pool of
-- bars a rule can point at. A cable joins a rule to its page.

local FAMILY_GAMEPAD, FAMILY_QUICK, FAMILY_KEYBOARD = 8, 4, NUM_ACTIONBAR_BUTTONS;
local MAX_SLOT = 600;
local KEYBOARD_POOL = { 7, 8, 9, 10, 11, 2, 3, 4, 5, 6 };
for _, barID in ipairs(Actionbar.PageExt or {}) do
	KEYBOARD_POOL[#KEYBOARD_POOL + 1] = barID;
end

local STATUS_HEIGHT  = 28;
local CARD_HEAD      = 12;
local CARD_TITLE     = 40;
local ICON_ROW_MAX   = 8;
local ICON_ROW_SPLIT = 6;
local ICON_LABEL     = 16;
local FACE_FIRST     = 5;
local RULE_HEIGHT    = 28;
local ROW_HEIGHT     = 54;
local ROW_TEXT_LEFT  = 40;
local ADD_ASPECT     = 95 / 347;
local ADD_PADDING    = 8;
local ADD_HEIGHT     = 158;
local SPACING        = 6;
local COLUMN_SPLIT   = 0.46;
local COLUMN_GAP     = 0.08;
local JACK_SIZE      = 22;
local ICON_SIZE      = 26;
local ROW_ICON_SIZE  = 18;
local ROW_ICON_SHARE = 0.45;
local CABLE_SEGMENTS = 18;
local CABLE_WIDTH    = 3;

local CABLE_COLORS = {
	CreateColor(0.95, 0.64, 0.23);
	CreateColor(0.88, 0.33, 0.60);
	CreateColor(0.35, 0.78, 0.85);
	CreateColor(0.69, 0.55, 1.00);
	CreateColor(0.61, 0.89, 0.42);
	CreateColor(0.96, 0.77, 0.09);
	CreateColor(0.90, 0.35, 0.30);
	CreateColor(0.45, 0.60, 0.95);
};

local CONDITION_NAMES = {
	['vehicleui']   = L'Vehicle';
	['overridebar'] = L'Override bar';
	['possessbar']  = L'Possess bar';
	['shapeshift']  = L'Temporary shapeshift';
	['combat']      = L'In combat';
	['nocombat']    = L'Out of combat';
	['stealth']     = L'Stealthed';
	['mounted']     = L'Mounted';
	['flying']      = L'Flying';
	['swimming']    = L'Swimming';
	['indoors']     = L'Indoors';
	['outdoors']    = L'Outdoors';
	['group']       = L'In a group';
	['harm']        = L'Hostile target';
	['help']        = L'Friendly target';
	['mod:M1']      = L'Shift held';
	['mod:M2']      = L'Ctrl held';
	['mod:M3']      = L'Alt held';
};

local COMMON_CONDITIONS = {
	'combat', 'nocombat', 'stealth', 'mounted', 'flying', 'swimming',
	'indoors', 'outdoors', 'group', 'harm', 'help',
	'mod:M1', 'mod:M2', 'mod:M3', 'bar:2', 'bar:3',
};

local STATE_CONDITIONS = { 'vehicleui', 'overridebar', 'possessbar', 'shapeshift' };

-- hand    : { owner, condition, replace } while a cable is held
-- picking : family while a bar is being picked for a new card
-- shown   : bars promoted to a card this session
local State = { shown = {}; };
local Boards = {};

---------------------------------------------------------------
-- Model helpers
---------------------------------------------------------------
local function GetConditionName(condition)
	local name = CONDITION_NAMES[condition];
	if name then return name end;
	local offset = tonumber(condition:match('^bonusbar:(%d+)$'))
	if offset then
		local stance = Actionbar.Lookup.Stances[NUM_ACTIONBAR_PAGES + offset];
		return stance and stance.name or L('Stance/Form %d', offset);
	end
	local page = tonumber(condition:match('^bar:(%d+)$'))
	if page then
		return Actionbar:GetPageAction(page) or L('Action Page %d', page);
	end
	return ('[%s]'):format(condition);
end

local function GetConditionColor(condition)
	local conditions = Wiring:GetConditions()
	local index = tIndexOf(conditions, condition) or ( #conditions + 1 );
	return CABLE_COLORS[( ( index - 1 ) % #CABLE_COLORS ) + 1];
end

local function IsBarBound(barID)
	for _, slot in ipairs(Actionbar:GetSlots(barID)) do
		if db.Gamepad:GetBindingKey(db('Actionbar/Action/'..slot)) then
			return true;
		end
	end
	return false;
end

local function GetCandidates(family)
	local gp, bars = Actionbar.Gamepad, {};
	if ( family == FAMILY_GAMEPAD ) then
		for bar = 1, gp.Bars do
			if Actionbar:IsGamepadStanceBar(gp.BarOffset + bar) then
				bars[#bars + 1] = gp.BarOffset + bar;
			end
		end
		local perSet = ( gp.Stance.Bar - 1 ) / gp.Sets.Count;
		for index = 1, perSet do
			for set = 1, gp.Sets.Count do
				bars[#bars + 1] = gp.BarOffset + ( set - 1 ) * perSet + index;
			end
		end
		for bar = gp.Stance.Bar + gp.Stance.Count, gp.Bars do
			bars[#bars + 1] = gp.BarOffset + bar;
		end
	elseif ( family == FAMILY_QUICK ) then
		for bar = gp.Quick.Bar, gp.Quick.Bar + gp.Quick.Count - 1 do
			bars[#bars + 1] = gp.BarOffset + bar;
		end
	else
		bars[#bars + 1] = Wiring:GetKeyboardMain();
		for _, barID in ipairs(KEYBOARD_POOL) do
			bars[#bars + 1] = barID;
		end
	end
	for _, barID in ipairs(Wiring:GetRanges()) do
		if ( Actionbar:GetBarWidth(barID) == family ) then
			bars[#bars + 1] = barID;
		end
	end
	return bars;
end

local function IsFirstQuickBar(barID)
	local gp = Actionbar.Gamepad;
	return gp and barID == gp.BarOffset + gp.Quick.Bar;
end

local function IsCard(barID)
	if Wiring:IsPage(barID) then
		return false;
	end
	if ( barID == Wiring:GetKeyboardMain() or IsFirstQuickBar(barID) ) then
		return true;
	end
	if ( Actionbar:GetCustomBar(barID) or Wiring:IsSpecialPage(barID) ) then
		return false;
	end
	return Wiring:HasRules(barID) or State.shown[barID] or false;
end

local function GetBarName(barID)
	local width, start = Actionbar:GetCustomBar(barID)
	if width then
		return L('Custom %d-%d', start, start + width - 1);
	end
	return Actionbar.Names[barID] or barID;
end

local function GetSlotRangeText(barID, limit)
	return Actionbar:GetSlotText(barID, limit);
end

-- @return cards : bars drawn as cards, in order
-- @return pool  : { bar, special, condition } rows, special pages first
local function GetLayout(family)
	local cards, pool = {}, {};
	for _, special in ipairs(Wiring:GetSpecialPages()) do
		pool[#pool + 1] = { bar = special.bar; special = true; condition = special.condition };
	end
	for _, barID in ipairs(GetCandidates(family)) do
		if IsCard(barID) then
			cards[#cards + 1] = barID;
		else
			pool[#pool + 1] = { bar = barID; custom = Actionbar:GetCustomBar(barID) ~= nil };
		end
	end
	return cards, pool;
end

local function GetIconGrid(barID, limit)
	local count = math.min(Actionbar:GetBarWidth(barID), limit or math.huge);
	local perRow = ( count > ICON_ROW_MAX ) and ICON_ROW_SPLIT or count;
	return perRow, math.ceil(count / perRow);
end

local function GetCardHeight(barID)
	local _, iconRows = GetIconGrid(barID)
	local rules = ( #Wiring:GetRules(barID) + 1 ) * RULE_HEIGHT;
	return CARD_HEAD + math.max(CARD_TITLE, rules) + iconRows * ( ICON_SIZE + ICON_LABEL ) + CARD_HEAD;
end

local function HasFaceSlots(barID)
	return Actionbar:GetBarWidth(barID) == FAMILY_GAMEPAD;
end

local function GetExtent(family)
	local cards, pool = GetLayout(family)
	local left = ADD_HEIGHT;
	for _, barID in ipairs(cards) do
		left = left + GetCardHeight(barID) + SPACING;
	end
	local right = #pool * ( ROW_HEIGHT + SPACING );
	return STATUS_HEIGHT + math.max(left, right) + SPACING;
end

local function RefreshBoards()
	for board in pairs(Boards) do
		board:Refresh()
	end
end

local function Rerender()
	db:TriggerEvent('OnBarWiringChanged')
end

---------------------------------------------------------------
-- Widgets
---------------------------------------------------------------
local function SetAtlasOrColor(texture, atlas, r, g, b, a)
	if C_Texture.GetAtlasInfo(atlas) then
		texture:SetAtlas(atlas)
	else
		texture:SetColorTexture(r, g, b, a)
	end
end

local function CreateSlotIcons(parent, count)
	local icons = {};
	for index = 1, count do
		local icon = parent:CreateTexture(nil, 'ARTWORK', nil, 7)
		icon:SetSize(ICON_SIZE, ICON_SIZE)
		icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		icon.Label = parent:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
		icon.Label:SetPoint('TOP', icon, 'BOTTOM', 0, -1)
		icon.Mask = parent:CreateMaskTexture()
		icon.Mask:SetTexture([[Interface\Masks\CircleMaskScalable]], 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		icon.Mask:SetAllPoints(icon)
		icons[index] = icon;
	end
	return icons;
end

local function UpdateSlotIcons(icons, barID, showBindings, limit)
	local slots = barID > 0 and Actionbar:GetSlots(barID) or {};
	local faces = HasFaceSlots(barID)
	for index, icon in ipairs(icons) do
		local slot = ( index <= ( limit or #slots ) ) and slots[index] or nil;
		local round = faces and index >= FACE_FIRST;
		if ( round ~= icon.round ) then
			icon.round = round;
			if round then
				icon:AddMaskTexture(icon.Mask)
			else
				icon:RemoveMaskTexture(icon.Mask)
			end
		end
		icon:SetShown(slot ~= nil)
		icon.Label:SetShown(slot ~= nil and showBindings)
		if slot then
			local texture = GetActionTexture(slot)
			if texture then
				icon:SetTexture(texture)
			else
				icon:SetColorTexture(0.15, 0.15, 0.17, 1)
			end
			if showBindings then
				icon.Label:SetText(db.Hotkeys:GetButtonSlugForBinding(db('Actionbar/Action/'..slot)) or '')
			end
		end
	end
end

local function CreateJackTexture(parent)
	local ring = parent:CreateTexture(nil, 'ARTWORK', nil, 5)
	ring:SetAllPoints()
	SetAtlasOrColor(ring, 'common-radiobutton-circle', 0.1, 0.1, 0.1, 1)
	local plug = parent:CreateTexture(nil, 'ARTWORK', nil, 6)
	plug:SetPoint('CENTER')
	plug:SetSize(JACK_SIZE * 0.5, JACK_SIZE * 0.5)
	SetAtlasOrColor(plug, 'common-radiobutton-dot', 1, 1, 1, 1)
	parent.Ring, parent.Plug = ring, plug;
end

local function SetJackColor(jack, color)
	jack.Plug:SetShown(color ~= nil)
	if color then
		jack.Plug:SetVertexColor(color:GetRGB())
		jack.Ring:SetVertexColor(1, 0.82, 0)
	else
		jack.Ring:SetVertexColor(0.5, 0.5, 0.5)
	end
end

---------------------------------------------------------------
local Board = CPAPI.CreateElement('CPBarWiringBoard', 0, 200);
---------------------------------------------------------------
env.Elements.BarWiring = Board;

function Board:Data(datapoint)
	return {
		family = datapoint.family;
		extent = GetExtent(datapoint.family);
	};
end

function Board:OnAcquire(new)
	if new then
		Mixin(self, Board)
		self.Cards, self.Rows, self.Jacks, self.Lines = {}, {}, {}, {};
		self.Status = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
		self.Status:SetPoint('TOPLEFT', 8, -6)
		self.Status:SetPoint('TOPRIGHT', -8, -6)
		self.Status:SetJustifyH('LEFT')
		self.Cables = CreateFrame('Frame', nil, self)
		self.Cables:SetAllPoints()
		self.Cables:EnableMouse(false)
		self.Reset = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
		self.Reset:SetSize(110, 22)
		self.Reset:SetPoint('TOPRIGHT', -4, -2)
		self.Reset:SetText(RESET_TO_DEFAULT or L'Reset')
		self.Reset:SetScript('OnClick', function() self:OnResetClick() end)
		self.Range = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
		self.Range:SetSize(130, 22)
		self.Range:SetPoint('TOPRIGHT', self.Reset, 'TOPLEFT', -4, 0)
		self.Range:SetText(L'Add slot range')
		self.Range:SetScript('OnClick', function() self:OnRangeClick() end)
		self.Status:SetPoint('TOPRIGHT', self.Range, 'TOPLEFT', -8, -4)
		self.Add = CreateFrame('CheckButton', nil, self, 'CPCardAddTemplate')
		self.Add:SetScript('OnClick', function() self:OnAddClick() end)
		self:SetScript('OnSizeChanged', self.Refresh)
	end
	Boards[self] = true;
end

function Board:OnRelease()
	Boards[self] = nil;
end

function Board:Init(elementData)
	self.family = elementData:GetData().family;
	self:Refresh()
end

---------------------------------------------------------------
-- Pools
---------------------------------------------------------------
function Board:AcquireCard(index)
	local card = self.Cards[index];
	if not card then
		card = CreateFrame('CheckButton', nil, self, 'CPCardBaseTemplate')
		card:OnLoad()
		card:EnableMouse(false)
		card.Name = card:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLarge')
		card.Name:SetPoint('TOPLEFT', 14, -12)
		card.Info = card:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
		card.Info:SetPoint('TOPLEFT', card.Name, 'BOTTOMLEFT', 0, -3)
		card.Icons = CreateSlotIcons(card, NUM_ACTIONBAR_BUTTONS)
		card.Remove = CreateFrame('Button', nil, card, 'UIPanelCloseButton')
		card.Remove:SetSize(20, 20)
		card.Remove:SetPoint('TOPLEFT', card.Name, 'TOPRIGHT', 6, 3)
		card.Remove:SetScript('OnClick', function(button) self:OnRemoveClick(button:GetParent().bar) end)
		self.Cards[index] = card;
	end
	card:Show()
	return card;
end

function Board:AcquireRow(index)
	local row = self.Rows[index];
	if not row then
		row = CreateFrame('CheckButton', nil, self, 'CPCardSmallTemplate')
		row:OnLoad()
		row.Jack = CreateFrame('Frame', nil, row)
		row.Jack:SetSize(JACK_SIZE, JACK_SIZE)
		row.Jack:SetPoint('LEFT', 10, 0)
		CreateJackTexture(row.Jack)
		row.Name = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
		row.Name:SetPoint('TOPLEFT', ROW_TEXT_LEFT, -8)
		row.Name:SetJustifyH('LEFT')
		row.Name:SetWordWrap(false)
		row.Info = row:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
		row.Info:SetPoint('TOPLEFT', row.Name, 'BOTTOMLEFT', 0, -2)
		row.Info:SetJustifyH('LEFT')
		row.Info:SetWordWrap(false)
		row.Role = row:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
		row.Role:SetPoint('TOPLEFT', row.Info, 'BOTTOMLEFT', 0, -2)
		row.Role:SetJustifyH('LEFT')
		row.Role:SetWordWrap(false)
		row.Icons = CreateSlotIcons(row, NUM_ACTIONBAR_BUTTONS)
		row:SetScript('OnClick', function(button) self:OnRowClick(button) end)
		row:HookScript('OnEnter', function(button) self:OnRowEnter(button) end)
		row:HookScript('OnLeave', GameTooltip_Hide)
		row.Remove = CreateFrame('Button', nil, row, 'UIPanelCloseButton')
		row.Remove:SetSize(18, 18)
		row.Remove:SetPoint('TOPRIGHT', -2, -2)
		row.Remove:SetScript('OnClick', function(button) self:OnRangeRemoveClick(button:GetParent().entry.bar) end)
		self.Rows[index] = row;
	end
	row:Show()
	return row;
end

function Board:AcquireJack(index)
	local jack = self.Jacks[index];
	if not jack then
		jack = CreateFrame('Button', nil, self)
		jack:SetSize(JACK_SIZE, JACK_SIZE)
		jack:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
		CreateJackTexture(jack)
		jack.Label = jack:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
		jack.Label:SetPoint('RIGHT', jack, 'LEFT', -8, 0)
		jack:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], 'ADD')
		jack:SetScript('OnClick', function(button, mouseButton) self:OnJackClick(button, mouseButton) end)
		jack:SetScript('OnMouseDown', function(button, mouseButton) self:OnJackMouseDown(button, mouseButton) end)
		jack:SetScript('OnMouseUp', function(button, mouseButton) self:OnJackMouseUp(button, mouseButton) end)
		jack:SetScript('OnEnter', function(button) self:OnJackEnter(button) end)
		jack:SetScript('OnLeave', GameTooltip_Hide)
		jack.Handle = CreateFrame('Button', nil, jack)
		jack.Handle:SetPoint('RIGHT', jack, 'LEFT', -4, 0)
		jack.Handle:SetHeight(RULE_HEIGHT - 4)
		jack.Handle:SetScript('OnMouseDown', function(_, mouseButton) self:OnHandleMouseDown(jack, mouseButton) end)
		jack.Handle:SetScript('OnMouseUp', function(_, mouseButton) self:OnHandleMouseUp(jack, mouseButton) end)
		jack.Handle:SetScript('OnEnter', function() self:OnJackEnter(jack) end)
		jack.Handle:SetScript('OnLeave', GameTooltip_Hide)
		self.Jacks[index] = jack;
	end
	jack:Show()
	return jack;
end

function Board:AcquireLine(index)
	local line = self.Lines[index];
	if not line then
		line = self.Cables:CreateLine(nil, 'OVERLAY')
		line:SetThickness(CABLE_WIDTH)
		self.Lines[index] = line;
	end
	line:Show()
	return line;
end

local function HideFrom(list, index)
	for i = index, #list do
		list[i]:Hide()
	end
end

---------------------------------------------------------------
-- Drawing
---------------------------------------------------------------
function Board:DrawCable(from, to, color, lineIndex)
	local x1, y1, x2, y2 = from.x, from.y, to.x, to.y;
	local reach = ( x2 - x1 ) * 0.5;
	local sag   = 24 + math.abs(y2 - y1) * 0.15;
	local px, py = x1, y1;
	for segment = 1, CABLE_SEGMENTS do
		local t = segment / CABLE_SEGMENTS;
		local u = 1 - t;
		local x = u^3 * x1 + 3 * u^2 * t * ( x1 + reach ) + 3 * u * t^2 * ( x2 - reach ) + t^3 * x2;
		local y = u^3 * y1 + 3 * u^2 * t * ( y1 - sag )   + 3 * u * t^2 * ( y2 - sag )   + t^3 * y2;
		lineIndex = lineIndex + 1;
		local line = self:AcquireLine(lineIndex)
		line:SetColorTexture(color:GetRGB())
		line:SetStartPoint('TOPLEFT', self.Cables, px, py)
		line:SetEndPoint('TOPLEFT', self.Cables, x, y)
		px, py = x, y;
	end
	return lineIndex;
end

function Board:DrawHand()
	local scale = self:GetEffectiveScale()
	local x, y = GetCursorPosition()
	local cursor = { x = x / scale - self:GetLeft(); y = y / scale - self:GetTop() };
	HideFrom(self.Lines, self:DrawCable(self.handFrom, cursor, self.handColor, self.lineCount) + 1)
end

function Board:GetRowUnderCursor()
	for _, row in ipairs(self.Rows) do
		if row:IsShown() and row:IsMouseOver() then
			return row;
		end
	end
end

function Board:GetStatusText()
	local hand = State.hand;
	if hand then
		return L('Cable in hand: %s. Drop it on a bar to plug it in.', GetConditionName(hand.condition));
	end
	if ( State.picking == self.family ) then
		return L'Select a free bar to give it bindings and paging rules.';
	end
	if ( self.family == FAMILY_GAMEPAD ) then
		return L'Designed for the directional pad followed by face buttons.';
	elseif ( self.family == FAMILY_QUICK ) then
		return L'Designed for the directional pad without a modifier.';
	end
	return L'A rule applies to the buttons ConsolePort shows on its action bars.';
end

function Board:Refresh()
	local family = self.family;
	if not family then return end;
	local width = self:GetWidth()
	if ( width <= 0 ) then return end;

	local cards, pool = GetLayout(family)
	local cardWidth = math.floor(width * COLUMN_SPLIT);
	local rowLeft   = math.floor(width * ( COLUMN_SPLIT + COLUMN_GAP ));
	local rowWidth  = width - rowLeft - 4;
	local hand      = State.hand;
	local inFamily  = hand and Wiring:GetFamily(hand.owner) == family;

	self.Status:SetText(self:GetStatusText())

	-- Pool rows
	local rowJack = {};
	for index, entry in ipairs(pool) do
		local row = self:AcquireRow(index)
		local top = -( STATUS_HEIGHT + ( index - 1 ) * ( ROW_HEIGHT + SPACING ) );
		row:ClearAllPoints()
		row:SetPoint('TOPLEFT', rowLeft, top)
		row:SetSize(rowWidth, ROW_HEIGHT)
		row.entry = entry;

		local owners = Wiring:GetPageOwners(entry.bar)
		local owner, condition = owners[1] and owners[1].bar, owners[1] and owners[1].condition;
		row.Remove:SetShown(entry.custom)
		local name = entry.special and GetConditionName(entry.condition) or GetBarName(entry.bar);
		row.Name:SetText(name)
		local role;
		row.rule = nil;
		if entry.special then
			role = L'Filled by the game';
		elseif owner then
			local names, rules = {}, {};
			for _, claim in ipairs(owners) do
				local name = GetBarName(claim.bar)
				if not tContains(names, name) then names[#names + 1] = name end;
				rules[#rules + 1] = ('%s: %s'):format(name, GetConditionName(claim.condition));
			end
			role = L('Page of %s', table.concat(names, ', '));
			row.rule = table.concat(rules, '\n');
		elseif IsBarBound(entry.bar) then
			role = L'Has bindings';
		else
			role = NOT_BOUND;
		end
		row.Info:SetText(entry.bar > 0 and GetSlotRangeText(entry.bar, family) or '')
		row.Role:SetText(role)
		SetJackColor(row.Jack, owner and GetConditionColor(condition) or nil)

		local connectable = hand and inFamily and Wiring:CanConnect(hand.owner, entry.bar);
		local pickable    = State.picking == family and not owner and not entry.special and not entry.custom;
		local idle = not hand and State.picking ~= family;
		row:SetAlpha(( idle or connectable or pickable ) and 1 or 0.35)

		local shown = entry.bar > 0 and math.min(family, Actionbar:GetBarWidth(entry.bar)) or 0;
		local perRow, iconRows = GetIconGrid(entry.bar, family)
		local size  = math.min(ROW_ICON_SIZE, math.floor(rowWidth * ROW_ICON_SHARE / perRow) - 2);
		UpdateSlotIcons(row.Icons, entry.bar, false, family)
		for i, icon in ipairs(row.Icons) do
			local column, line = ( i - 1 ) % perRow, math.floor(( i - 1 ) / perRow);
			icon:ClearAllPoints()
			icon:SetSize(size, size)
			icon:SetPoint('RIGHT', row, 'RIGHT',
				-10 - ( perRow - 1 - column ) * ( size + 2 ),
				( ( iconRows - 1 ) / 2 - line ) * ( size + 2 ))
			icon:SetShown(i <= shown)
		end
		local textWidth = rowWidth - ROW_TEXT_LEFT - perRow * ( size + 2 ) - 18;
		row.Name:SetWidth(textWidth)
		row.Info:SetWidth(textWidth)
		row.Role:SetWidth(textWidth)
		rowJack[entry.bar] = { x = rowLeft + 10 + JACK_SIZE / 2; y = top - ROW_HEIGHT / 2 };
	end
	HideFrom(self.Rows, #pool + 1)

	-- Cards, jacks and cables
	local jackIndex, lineIndex, top = 0, 0, -STATUS_HEIGHT;
	self.handFrom, self.handColor = nil, nil;
	for index, barID in ipairs(cards) do
		local card   = self:AcquireCard(index)
		local rules  = Wiring:GetRules(barID)
		local height = GetCardHeight(barID)
		card:ClearAllPoints()
		card:SetPoint('TOPLEFT', 0, top)
		card:SetSize(cardWidth, height)
		card.bar = barID;
		card.Name:SetText(GetBarName(barID))
		card.Info:SetText(GetSlotRangeText(barID))
		card.Remove:SetShown(#rules > 0 or State.shown[barID])
		local perRow, iconRows = GetIconGrid(barID)
		UpdateSlotIcons(card.Icons, barID, true)
		for i, icon in ipairs(card.Icons) do
			local column, line = ( i - 1 ) % perRow, math.floor(( i - 1 ) / perRow);
			icon:ClearAllPoints()
			icon:SetPoint('BOTTOMLEFT', card, 'BOTTOMLEFT',
				14 + column * ( ICON_SIZE + 4 ),
				CARD_HEAD + ICON_LABEL - 4 + ( iconRows - 1 - line ) * ( ICON_SIZE + ICON_LABEL ))
		end

		for ruleIndex = 1, #rules + 1 do
			local rule = rules[ruleIndex];
			jackIndex = jackIndex + 1;
			local jack = self:AcquireJack(jackIndex)
			local x = cardWidth - 14 - JACK_SIZE / 2;
			local y = top - CARD_HEAD - ( ruleIndex - 0.5 ) * RULE_HEIGHT;
			jack:ClearAllPoints()
			jack:SetPoint('CENTER', self, 'TOPLEFT', x, y)
			jack:SetFrameLevel(card:GetFrameLevel() + 2)
			jack.owner, jack.index, jack.y = barID, rule and ruleIndex or nil, y;
			jack.Handle:SetShown(rule ~= nil and #rules > 1)

			local held = hand and hand.owner == barID and hand.replace == ruleIndex;
			if rule then
				local color = GetConditionColor(rule.condition)
				if held then
					self.handFrom, self.handColor = { x = x; y = y }, color;
				end
				jack.Label:SetText(GetConditionName(rule.condition))
				local sorting = State.sorting;
				if ( sorting and sorting.owner == barID and sorting.index == ruleIndex ) then
					jack.Label:SetTextColor(1, 0.82, 0)
				elseif ( sorting and sorting.owner == barID and sorting.target == ruleIndex ) then
					jack.Label:SetTextColor(0.4, 1, 0.4)
				else
					jack.Label:SetTextColor(1, 1, 1)
				end
				jack.Handle:SetWidth(math.max(40, jack.Label:GetStringWidth()) + 8)
				SetJackColor(jack, color)
				local target = rowJack[rule.bar];
				if target and not held then
					lineIndex = self:DrawCable({ x = x; y = y }, target, color, lineIndex)
				end
			else
				local adding = hand and hand.owner == barID and not hand.replace;
				jack.Label:SetText(adding and GetConditionName(hand.condition) or L'Add condition')
				jack.Label:SetTextColor(0.6, 0.6, 0.6)
				SetJackColor(jack, adding and GetConditionColor(hand.condition) or nil)
				if adding then
					self.handFrom, self.handColor = { x = x; y = y }, GetConditionColor(hand.condition);
				end
			end
		end
		top = top - height - SPACING;
	end
	HideFrom(self.Cards, #cards + 1)
	HideFrom(self.Jacks, jackIndex + 1)
	HideFrom(self.Lines, lineIndex + 1)
	self.lineCount = lineIndex;
	self.Cables:SetScript('OnUpdate', self.handFrom and function() self:DrawHand() end or nil)

	self.Add:ClearAllPoints()
	self.Add:SetPoint('TOPLEFT', 0, top)
	self.Add:SetSize(cardWidth, cardWidth * ADD_ASPECT + ADD_PADDING)
	self.Add:SetChecked(State.picking == family)
	self.Add:OnButtonStateChanged()
	self.Cables:SetFrameLevel(self:GetFrameLevel() + 8)
end

---------------------------------------------------------------
-- Interaction
---------------------------------------------------------------
local CONFIRM_POPUP = 'ConsolePort_BarWiring_Confirm';

local function Confirm(text, onAccept)
	CPAPI.Popup(CONFIRM_POPUP, {
		text     = text;
		button1  = YES;
		button2  = NO;
		OnAccept = onAccept;
	})
end

function Board:OnRowEnter(row)
	GameTooltip:SetOwner(row, 'ANCHOR_RIGHT')
	GameTooltip:SetText(row.Name:GetText())
	GameTooltip:AddLine(row.Info:GetText(), 1, 1, 1)
	GameTooltip:AddLine(row.Role:GetText(), 1, 1, 1)
	if row.rule then
		GameTooltip:AddLine(row.rule, 0.6, 0.6, 0.6)
	end
	GameTooltip:Show()
end

function Board:OnJackEnter(jack)
	GameTooltip:SetOwner(jack, 'ANCHOR_RIGHT')
	if jack.index then
		local rule = Wiring:GetRules(jack.owner)[jack.index];
		GameTooltip:SetText(GetConditionName(rule.condition))
		GameTooltip:AddLine(('[%s]'):format(rule.condition), 1, 1, 1)
		GameTooltip:AddLine(L'Drag the cable to another bar, or left click to pick it up.', 0.6, 0.6, 0.6)
		GameTooltip:AddLine(L'Right click to remove the rule.', 0.6, 0.6, 0.6)
		GameTooltip:AddLine(L'Drag the name to change the order. The first rule that applies wins.', 0.6, 0.6, 0.6, true)
	else
		GameTooltip:SetText(L'Add condition')
		GameTooltip:AddLine(L'Pick when this bar shows another bar, then pick that bar.', 1, 1, 1, true)
	end
	GameTooltip:Show()
end

local function IsHeld(jack)
	local hand = State.hand;
	return hand and jack.index and hand.owner == jack.owner and hand.replace == jack.index;
end

function Board:GetSortTarget(owner)
	local _, y = GetCursorPosition()
	y = y / self:GetEffectiveScale() - self:GetTop()
	local target, nearest = nil, math.huge;
	for _, jack in ipairs(self.Jacks) do
		if ( jack:IsShown() and jack.owner == owner and jack.index ) then
			local distance = math.abs(jack.y - y);
			if ( distance < nearest ) then
				target, nearest = jack.index, distance;
			end
		end
	end
	return target;
end

function Board:OnHandleMouseDown(jack, mouseButton)
	if ( mouseButton ~= 'LeftButton' or not jack.index ) then return end;
	local owner = jack.owner;
	State.hand, State.picking = nil, nil;
	State.sorting = { owner = owner; index = jack.index; target = jack.index };
	jack.Handle:SetScript('OnUpdate', function()
		local sorting = State.sorting;
		local target = sorting and self:GetSortTarget(owner)
		if ( target and target ~= sorting.target ) then
			sorting.target = target;
			RefreshBoards()
		end
	end)
	RefreshBoards()
end

function Board:OnHandleMouseUp(jack, mouseButton)
	local sorting = State.sorting;
	if ( mouseButton ~= 'LeftButton' or not sorting ) then return end;
	jack.Handle:SetScript('OnUpdate', nil)
	State.sorting = nil;
	if ( sorting.target == sorting.index or not Wiring:Move(sorting.owner, sorting.index, sorting.target) ) then
		RefreshBoards()
	end
end

function Board:OnJackMouseDown(jack, mouseButton)
	if ( mouseButton ~= 'LeftButton' or not jack.index ) then return end;
	State.picking = nil;
	if IsHeld(jack) then
		State.hand = nil;
	else
		local rule = Wiring:GetRules(jack.owner)[jack.index];
		State.hand = { owner = jack.owner; condition = rule.condition; replace = jack.index };
	end
	RefreshBoards()
end

function Board:OnJackMouseUp(jack, mouseButton)
	if ( mouseButton ~= 'LeftButton' or not IsHeld(jack) ) then return end;
	local row = self:GetRowUnderCursor()
	if row then
		return self:OnRowClick(row)
	end
	if not jack:IsMouseOver() then
		State.hand = nil;
		RefreshBoards()
	end
end

function Board:OnJackClick(jack, mouseButton)
	local owner, index = jack.owner, jack.index;
	local hand = State.hand;
	if ( index and mouseButton == 'LeftButton' ) then return end;
	State.picking = nil;
	if hand and hand.owner == owner and hand.replace == index then
		State.hand = nil;
		return RefreshBoards()
	end
	State.hand = nil;
	if not index then
		return self:PickCondition(jack, owner)
	end
	if ( mouseButton == 'RightButton' ) then
		local rule = Wiring:GetRules(owner)[index];
		return Confirm(L('Remove the rule %s from %s?', GetConditionName(rule.condition), GetBarName(owner)), function()
			Wiring:Disconnect(owner, index)
		end)
	end
end

function Board:OnRowClick(row)
	local entry, hand = row.entry, State.hand;
	row:SetChecked(false)
	if hand then
		State.hand = nil;
		if hand.replace then
			Wiring:Retarget(hand.owner, hand.replace, entry.bar)
		else
			Wiring:Connect(hand.owner, hand.condition, entry.bar)
		end
		return RefreshBoards()
	end
	if ( State.picking == self.family and not entry.special and not entry.custom and not Wiring:IsPage(entry.bar) ) then
		State.picking = nil;
		State.shown[entry.bar] = true;
		return Rerender()
	end
end

function Board:OnAddClick()
	State.hand = nil;
	State.picking = ( State.picking ~= self.family ) and self.family or nil;
	RefreshBoards()
end

function Board:OnRemoveClick(barID)
	State.hand, State.picking = nil, nil;
	local function Remove()
		State.shown[barID] = nil;
		if not Wiring:ClearRules(barID) then
			Rerender()
		end
	end
	if not Wiring:HasRules(barID) then
		return Remove()
	end
	Confirm(L('Remove every paging rule of %s?', GetBarName(barID)), Remove)
end

function Board:OnResetClick()
	State.hand, State.picking = nil, nil;
	Confirm(L'Reset action bar paging to the defaults? Every paging rule you made is removed.', function()
		wipe(State.shown)
		Wiring:Reset()
	end)
end

local RANGE_POPUP = 'ConsolePort_BarWiring_Range';

function Board:OnRangeClick()
	local family = self.family;
	State.hand, State.picking = nil, nil;
	CPAPI.Popup(RANGE_POPUP, {
		text       = L('First slot of the new target. It covers %d slots from there.', family);
		button1    = OKAY;
		button2    = CANCEL;
		hasEditBox = 1;
		OnAccept   = function(popup)
			local editBox = popup.editBox or popup:GetEditBox();
			local start = tonumber(editBox:GetText())
			if ( start and start >= 1 and start + family - 1 <= MAX_SLOT ) then
				Wiring:AddRange(family, math.floor(start))
			end
		end;
	})
end

function Board:OnRangeRemoveClick(barID)
	State.hand, State.picking = nil, nil;
	Confirm(L('Remove %s and every rule that pages to it?', GetBarName(barID)), function()
		Wiring:RemoveRange(barID)
	end)
end

function Board:HoldCable(owner, condition)
	State.hand = { owner = owner; condition = condition };
	RefreshBoards()
end

---------------------------------------------------------------
-- Condition picker
---------------------------------------------------------------
local CUSTOM_POPUP = 'ConsolePort_BarWiring_Condition';

function Board:PickCustomCondition(owner)
	CPAPI.Popup(CUSTOM_POPUP, {
		text       = L'Macro condition, without brackets. Example: combat,harm';
		button1    = OKAY;
		button2    = CANCEL;
		hasEditBox = 1;
		OnAccept   = function(popup)
			local editBox = popup.editBox or popup:GetEditBox();
			local condition = editBox:GetText():gsub('^%s*%[', ''):gsub('%]%s*$', ''):trim();
			if ( condition ~= '' ) then
				self:HoldCable(owner, condition)
			end
		end;
	})
end

function Board:PickCondition(jack, owner)
	GameTooltip:Hide()
	if not MenuUtil or not MenuUtil.CreateContextMenu then
		return self:PickCustomCondition(owner)
	end
	MenuUtil.CreateContextMenu(jack, function(_, root)
		local function Add(condition, name)
			root:CreateButton(name or GetConditionName(condition), function()
				self:HoldCable(owner, condition)
			end)
		end
		root:CreateTitle(L'This character')
		for form = 1, GetNumShapeshiftForms() do
			local _, _, _, spellID = GetShapeshiftFormInfo(form)
			local spell = spellID and CPAPI.GetSpellInfo(spellID)
			Add(('form:%d'):format(form), spell and spell.name or L('Stance/Form %d', form))
		end
		for _, condition in ipairs(STATE_CONDITIONS) do
			Add(condition)
		end
		root:CreateDivider()
		root:CreateTitle(L'Common')
		for _, condition in ipairs(COMMON_CONDITIONS) do
			Add(condition)
		end
		root:CreateDivider()
		root:CreateButton(L'Custom condition', function()
			self:PickCustomCondition(owner)
		end)
	end)
end

---------------------------------------------------------------
local Help = CPAPI.CreateElement('CPBarWiringHelp', 0, 300);
---------------------------------------------------------------
-- A small wired example, the concept in text, and a code for
-- the list of macro conditions.
local HELP_LINK    = 'https://warcraft.wiki.gg/wiki/Macro_conditionals';
local HELP_PADDING = 12;
local HELP_DIAGRAM = 104;
local HELP_OWNER   = { x = 12; y = -8; width = 0.38; height = 92 };
local HELP_PAGE    = { x = 0.60; width = 0.34; height = 42; gap = 8 };
local HELP_CODE    = 110;
local HELP_RULES   = {
	{ name = L'In combat'; page = L'Combat bar';  color = CABLE_COLORS[1] };
	{ name = L'Stealthed'; page = L'Stealth bar'; color = CABLE_COLORS[3] };
};
local HELP_TEXT = table.concat({
	L'A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.';
	L'While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.';
	L'Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.';
	L'A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.';
}, '\n\n');

function Help:OnAcquire(new)
	if new then
		Mixin(self, Help)
		self.Lines, self.Jacks, self.Pages = {}, {}, {};
		self.AcquireLine, self.DrawCable = Board.AcquireLine, Board.DrawCable;
		self.Owner = CreateFrame('CheckButton', nil, self, 'CPCardSmallTemplate')
		self.Owner:OnLoad()
		self.Owner:EnableMouse(false)
		self.Owner.Name = self.Owner:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
		self.Owner.Name:SetPoint('TOPLEFT', 12, -10)
		self.Owner.Name:SetText(L'Your bar')
		for index, rule in ipairs(HELP_RULES) do
			local jack = CreateFrame('Frame', nil, self.Owner)
			jack:SetSize(JACK_SIZE, JACK_SIZE)
			CreateJackTexture(jack)
			SetJackColor(jack, rule.color)
			jack.Label = jack:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
			jack.Label:SetPoint('RIGHT', jack, 'LEFT', -8, 0)
			jack.Label:SetText(rule.name)
			self.Jacks[index] = jack;

			local page = CreateFrame('CheckButton', nil, self, 'CPCardSmallTemplate')
			page:OnLoad()
			page:EnableMouse(false)
			page.Jack = CreateFrame('Frame', nil, page)
			page.Jack:SetSize(JACK_SIZE, JACK_SIZE)
			page.Jack:SetPoint('LEFT', 10, 0)
			CreateJackTexture(page.Jack)
			SetJackColor(page.Jack, rule.color)
			page.Name = page:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
			page.Name:SetPoint('LEFT', ROW_TEXT_LEFT, 0)
			page.Name:SetText(rule.page)
			self.Pages[index] = page;
		end
		self.Cables = CreateFrame('Frame', nil, self)
		self.Cables:SetAllPoints()
		self.Cables:SetFrameLevel(self:GetFrameLevel() + 10)
		self.Cables:EnableMouse(false)
		self.Text = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
		self.Text:SetJustifyH('LEFT')
		self.Text:SetJustifyV('TOP')
		self.Text:SetSpacing(2)
		self.Text:SetText(HELP_TEXT)
		self:SetScript('OnSizeChanged', self.Refresh)
	end
	self.Code = LibStub('LibWoWQRCode')(HELP_LINK, HELP_CODE, self)
	self.Code:ClearAllPoints()
	self.Code:SetPoint('TOPRIGHT', -HELP_PADDING, -( HELP_DIAGRAM + HELP_PADDING ))
end

function Help:OnRelease()
	if self.Code then
		self.Code = self.Code:Release();
	end
end

function Help:Init()
	self:Refresh()
end

function Help:Refresh()
	local width = self:GetWidth()
	if ( width <= 0 ) then return end;
	local owner, page = HELP_OWNER, HELP_PAGE;
	local ownerWidth, pageLeft = width * owner.width, width * page.x;
	self.Owner:SetSize(ownerWidth, owner.height)
	self.Owner:SetPoint('TOPLEFT', owner.x, owner.y)

	local lineIndex = 0;
	for index, jack in ipairs(self.Jacks) do
		local jackY = -( 38 + ( index - 1 ) * RULE_HEIGHT );
		jack:SetPoint('TOPRIGHT', -10, jackY + JACK_SIZE * 0.5)

		local target = self.Pages[index];
		local pageY = owner.y - ( index - 1 ) * ( page.height + page.gap );
		target:SetSize(width * page.width, page.height)
		target:SetPoint('TOPLEFT', pageLeft, pageY)

		lineIndex = self:DrawCable(
			{ x = owner.x + ownerWidth - 10 - JACK_SIZE * 0.5; y = owner.y + jackY },
			{ x = pageLeft + 10 + JACK_SIZE * 0.5; y = pageY - page.height * 0.5 },
			HELP_RULES[index].color, lineIndex)
	end

	self.Text:SetPoint('TOPLEFT', HELP_PADDING, -( HELP_DIAGRAM + HELP_PADDING ))
	self.Text:SetPoint('BOTTOMRIGHT', -( HELP_CODE + HELP_PADDING * 3 ), HELP_PADDING)
end

---------------------------------------------------------------
local Brief = {}; env.BarWiringBrief = Brief;
---------------------------------------------------------------
-- The wiring at a glance, read only. Left column: the first set
-- of bars. Right column: one row per kind of page they show.
local BRIEF_CARD_WIDTH, BRIEF_PAGE_LEFT  = 0.50, 0.62;
local BRIEF_PAGE_HEIGHT, BRIEF_PAGE_GAP  = 46, 10;
local BRIEF_ICON, BRIEF_LABEL, BRIEF_GAP = 28, 16, 22;
local BRIEF_HEAD, BRIEF_TITLE            = 10, 22;
local BRIEF_RULE, BRIEF_JACK             = 22, 18;
local BRIEF_SOCKETS                      = 130;
local BRIEF_ROW_SPLIT                    = 4;
local BRIEF_KINDS = {
	stance  = { name = L'Stance or form'; page = L'Stance bars'; info = L'One bar for each stance or form'; color = CABLE_COLORS[1] };
	special = { name = L'Vehicle';        page = L'Vehicle bar'; info = L'Filled by the game';              color = CABLE_COLORS[2] };
};

local function GetBriefBars()
	local gp = Actionbar.Gamepad;
	if not gp then
		return { Wiring:GetKeyboardMain() };
	end
	local bars = {};
	for index = 1, ( gp.Stance.Bar - 1 ) / gp.Sets.Count do
		bars[#bars + 1] = gp.BarOffset + index;
	end
	bars[#bars + 1] = gp.BarOffset + gp.Quick.Bar;
	return bars;
end

local function GetBriefGrid(barID)
	local count  = Actionbar:GetBarWidth(barID)
	local perRow = ( count > BRIEF_ROW_SPLIT ) and count / 2 or count;
	return perRow, math.ceil(count / perRow);
end

-- @return kind     : stance, special, page or other
-- @return key      : identity of the rule on its bar
-- @return name     : label of the rule
-- @return color    : cable color
-- @return pageKey  : identity of the row the cable ends on
-- @return pageName : label of that row
-- @return pageInfo : second line of that row, nil for a count of buttons
local function GetBriefRule(rule)
	local condition = rule.condition;
	local kind = ( Wiring:IsSpecialPage(rule.bar) and 'special' )
		or ( condition:match('^bonusbar:%d+$') and 'stance' );
	local preset = BRIEF_KINDS[kind];
	if preset then
		return kind, kind, preset.name, preset.color, kind, preset.page, preset.info;
	end
	local page = tonumber(condition:match('^bar:(%d+)$'))
	local set  = Actionbar:GetBarSet(rule.bar)
	return page and 'page' or 'other', condition,
		page and L('Page %d', page) or GetConditionName(condition),
		page and CABLE_COLORS[( page % #CABLE_COLORS ) + 1] or GetConditionColor(condition),
		set and ('set'..set) or rule.bar,
		set and L('Set %d', set) or GetBarName(rule.bar);
end

function Brief:OnLoad()
	self.Cards, self.Pages, self.Jacks, self.Lines = {}, {}, {}, {};
	self.AcquireLine, self.DrawCable = Board.AcquireLine, Board.DrawCable;
	self.Cables = CreateFrame('Frame', nil, self)
	self.Cables:SetAllPoints()
	self.Cables:EnableMouse(false)
end

function Brief:AcquireCard(index)
	local card = self.Cards[index];
	if not card then
		card = CreateFrame('CheckButton', nil, self, 'CPCardBaseTemplate')
		card:OnLoad()
		card:EnableMouse(false)
		card.Name = card:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
		card.Name:SetPoint('TOPLEFT', 12, -BRIEF_HEAD)
		card.Idle = card:CreateFontString(nil, 'OVERLAY', 'GameFontDisable')
		card.Idle:SetPoint('RIGHT', -14, 0)
		card.Idle:SetText(L'Stays as it is')
		card.Icons = CreateSlotIcons(card, NUM_ACTIONBAR_BUTTONS)
		self.Cards[index] = card;
	end
	card:Show()
	return card;
end

function Brief:AcquirePage(index)
	local page = self.Pages[index];
	if not page then
		page = CreateFrame('CheckButton', nil, self, 'CPCardSmallTemplate')
		page:OnLoad()
		page:EnableMouse(false)
		page.Jack = CreateFrame('Frame', nil, page)
		page.Jack:SetSize(BRIEF_JACK, BRIEF_JACK)
		page.Jack:SetPoint('LEFT', 10, 0)
		CreateJackTexture(page.Jack)
		page.Name = page:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
		page.Name:SetPoint('TOPLEFT', ROW_TEXT_LEFT, -8)
		page.Info = page:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
		page.Info:SetPoint('TOPLEFT', page.Name, 'BOTTOMLEFT', 0, -3)
		self.Pages[index] = page;
	end
	page:Show()
	return page;
end

function Brief:AcquireJack(index)
	local jack = self.Jacks[index];
	if not jack then
		jack = CreateFrame('Frame', nil, self)
		jack:SetSize(BRIEF_JACK, BRIEF_JACK)
		CreateJackTexture(jack)
		jack.Label = jack:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
		jack.Label:SetPoint('RIGHT', jack, 'LEFT', -6, 0)
		self.Jacks[index] = jack;
	end
	jack:Show()
	return jack;
end

-- @return legend : { kind, name, color } of every kind of rule drawn
function Brief:GetLegend()
	return self.legend or {};
end

function Brief:Refresh()
	local width = self:GetWidth()
	if ( width <= 0 ) then return end;
	local cardWidth = math.floor(width * BRIEF_CARD_WIDTH);
	local pageLeft  = math.floor(width * BRIEF_PAGE_LEFT);

	local cards, pages, pageOf, legend, drawn, extent = {}, {}, {}, {}, {}, 0;
	for index, barID in ipairs(GetBriefBars()) do
		local sockets, known = {}, {};
		for _, rule in ipairs(Wiring:GetRules(barID)) do
			local kind, key, name, color, pageKey, pageName, pageInfo = GetBriefRule(rule)
			local page = pageOf[pageKey];
			if not page then
				page = { name = pageName; info = pageInfo; color = color; bars = {}; slots = 0 };
				pageOf[pageKey], pages[#pages + 1] = page, page;
			end
			if not page.bars[rule.bar] then
				page.bars[rule.bar] = true;
				page.slots = page.slots + Actionbar:GetBarWidth(rule.bar);
			end
			if not known[key] then
				known[key] = true;
				sockets[#sockets + 1] = { name = name; color = color; page = page };
			end
			local entry = ( kind == 'other' ) and key or kind;
			if not drawn[entry] then
				drawn[entry] = true;
				legend[#legend + 1] = { kind = kind; name = name; color = color };
			end
		end
		local _, iconRows = GetBriefGrid(barID)
		local height = math.max(
			BRIEF_HEAD + BRIEF_TITLE + iconRows * ( BRIEF_ICON + BRIEF_LABEL ) + 4,
			BRIEF_HEAD + #sockets * BRIEF_RULE + BRIEF_HEAD);
		cards[index] = { bar = barID; sockets = sockets; height = height };
		extent = extent + height + SPACING;
	end
	extent = extent - SPACING;

	local spread = ( extent - #pages * BRIEF_PAGE_HEIGHT ) / math.max(1, #pages - 1);
	local pageGap = Clamp(spread, BRIEF_PAGE_GAP, BRIEF_PAGE_HEIGHT);
	for index, page in ipairs(pages) do
		local row = self:AcquirePage(index)
		local top = -( index - 1 ) * ( BRIEF_PAGE_HEIGHT + pageGap );
		row:ClearAllPoints()
		row:SetPoint('TOPLEFT', pageLeft, top)
		row:SetSize(width - pageLeft, BRIEF_PAGE_HEIGHT)
		row.Name:SetText(page.name)
		row.Info:SetText(page.info or L('%d buttons', page.slots))
		SetJackColor(row.Jack, page.color)
		page.x, page.y = pageLeft + 10 + BRIEF_JACK / 2, top - BRIEF_PAGE_HEIGHT / 2;
	end
	HideFrom(self.Pages, #pages + 1)

	local jackIndex, lineIndex, top = 0, 0, 0;
	for index, data in ipairs(cards) do
		local card = self:AcquireCard(index)
		card:ClearAllPoints()
		card:SetPoint('TOPLEFT', 0, top)
		card:SetSize(cardWidth, data.height)
		card.Name:SetText(GetBarName(data.bar))
		card.Idle:SetShown(#data.sockets == 0)
		local perRow = GetBriefGrid(data.bar)
		local pitch  = math.min(BRIEF_ICON + BRIEF_GAP, math.floor(( cardWidth - BRIEF_SOCKETS ) / perRow));
		UpdateSlotIcons(card.Icons, data.bar, true)
		for i, icon in ipairs(card.Icons) do
			local column, line = ( i - 1 ) % perRow, math.floor(( i - 1 ) / perRow);
			icon:ClearAllPoints()
			icon:SetSize(BRIEF_ICON, BRIEF_ICON)
			icon:SetPoint('TOPLEFT', card, 'TOPLEFT',
				12 + ( pitch - BRIEF_ICON ) / 2 + column * pitch,
				-( BRIEF_HEAD + BRIEF_TITLE + line * ( BRIEF_ICON + BRIEF_LABEL ) ))
		end
		for socketIndex, socket in ipairs(data.sockets) do
			jackIndex = jackIndex + 1;
			local jack = self:AcquireJack(jackIndex)
			local x = cardWidth - 10 - BRIEF_JACK / 2;
			local y = top - BRIEF_HEAD - ( socketIndex - 0.5 ) * BRIEF_RULE;
			jack:ClearAllPoints()
			jack:SetPoint('CENTER', self, 'TOPLEFT', x, y)
			jack:SetFrameLevel(card:GetFrameLevel() + 2)
			jack.Label:SetText(socket.name)
			jack.Label:SetTextColor(socket.color:GetRGB())
			SetJackColor(jack, socket.color)
			lineIndex = self:DrawCable({ x = x; y = y }, socket.page, socket.color, lineIndex)
		end
		top = top - data.height - SPACING;
	end
	HideFrom(self.Cards, #cards + 1)
	HideFrom(self.Jacks, jackIndex + 1)
	HideFrom(self.Lines, lineIndex + 1)
	self.Cables:SetFrameLevel(self:GetFrameLevel() + 8)
	self.legend = legend;
	self:SetHeight(math.max(extent, #pages * BRIEF_PAGE_HEIGHT + ( #pages - 1 ) * pageGap))
end

---------------------------------------------------------------
-- Provider
---------------------------------------------------------------
local HEAD = L'Action Bar Paging';

env.BarWiringProvider = function(main, head, AddSetting)
	local boards = { { family = FAMILY_KEYBOARD; list = L'Keyboard Bars' } };
	if Actionbar.Gamepad then
		tinsert(boards, 1, { family = FAMILY_QUICK;   list = L'Quick Bars'   })
		tinsert(boards, 1, { family = FAMILY_GAMEPAD; list = L'Gamepad Bars' })
	end
	AddSetting(main, head, {
		type  = Help;
		sort  = 0;
		field = { list = L'Help'; clpd = true; excludeSearch = true };
	})
	for index, board in ipairs(boards) do
		AddSetting(main, head, {
			type   = Board;
			sort   = index;
			family = board.family;
			field  = { list = board.list; expd = true; excludeSearch = true };
		})
	end
	return 'OnBarWiringChanged';
end

Settings:AddProvider(GenerateClosure(env.BarWiringProvider, SETTING_GROUP_SYSTEM, HEAD))
db:RegisterCallback('OnBarWiringChanged', RefreshBoards, Boards)
db:RegisterCallback('OnNewBindings', RefreshBoards, Boards)
