local env, db = CPAPI.GetEnv(...);
local Key, Grid = {}, CreateFromMixins(CPFocusPoolMixin);
env.GridMixin = Grid;

local UNIT, ROW_HEIGHT, GAP, STRIP_HEIGHT = 18, 36, 4, 28;
local MAX_SUGGESTIONS, SUGGESTION_PADDING = 6, 20;
local KEY_COLOR        = CreateColor(0.32, 0.32, 0.32, 1);
local KEY_FOCUS_COLOR  = CreateColor(0.10, 0.55, 0.20, 1);
local KEY_PRESS_COLOR  = CreateColor(0.60, 0.60, 0.60, 1);
local WORD_COLOR       = CreateColor(0.18, 0.22, 0.32, 1);
local OPTION_COLOR     = CreateColor(0.22, 0.22, 0.26, 1);
local GAP_COLOR        = CreateColor(0.20, 0.20, 0.20, 0.5);
local LAYER_PATTERN    = '^{layer(%d+)}$';

---------------------------------------------------------------
-- Layers of keys
---------------------------------------------------------------

function Grid:OnLoad()
	CPFocusPoolMixin.OnLoad(self)
	self:SetFrameLevel(self:GetParent():GetFrameLevel() + 2)
	self:CreateFramePool('CheckButton', 'CPKeyboardGridKey', Key)
	self.wordPool   = CreateFramePool('CheckButton', self, 'CPKeyboardGridKey')
	self.optionPool = CreateFramePool('CheckButton', self, 'CPKeyboardGridKey')
	self.words   = {};
	self.options = {};
	self.layers  = {};
	self.layer   = 1;
	if self.Fill then
		self.Fill:SetVertexColor(0.12, 0.12, 0.12, 0.85)
	end
	self.pointers = {};
end

function Grid:AcquireKey(pool, ...)
	local widget, newObj = pool:Acquire(...)
	if newObj then
		Mixin(widget, Key)
		widget.grid = self;
		widget:OnLoad()
	end
	return widget;
end

function Grid:SetData(layers)
	self:ReleaseAll()
	self:SetFocus(nil)
	self.layers = {};
	for l, layer in ipairs(layers) do
		self.layers[l] = { name = layer.name, keys = {} };
	end
	local width, height, index = 0, 0, 0;
	for l, layer in ipairs(layers) do
		local keys, y = self.layers[l].keys, STRIP_HEIGHT + GAP;
		for _, row in ipairs(layer.rows) do
			local x = 0;
			for _, data in ipairs(row) do
				local w = data.w * UNIT;
				local h = data.h * ROW_HEIGHT + ( data.h - 1 ) * GAP;
				if ( data.text ~= '' or self.showGaps ) then
					index = index + 1;
					local widget = self:AcquireKey(self, index)
					widget:SetCell(x, y, w, h)
					widget:SetData(data, l)
					widget:Hide()
					keys[#keys + 1] = widget;
					height = max(height, y + h);
				end
				x = x + w + GAP;
			end
			width = max(width, x - GAP);
			y = y + ROW_HEIGHT + GAP;
		end
	end
	self:SetSize(width, height)
	self.layer = Clamp(self.layer, 1, #self.layers);
	self:ShowLayer(self.layer)
end

function Grid:GetLayerName(index)
	local layer = self.layers[index];
	return layer and layer.name or '';
end

function Grid:GetNextLayer()
	return self.layer % #self.layers + 1;
end

function Grid:SetLayer(index)
	self.layer = Clamp(index, 1, #self.layers);
	self:ShowLayer(self.layer)
end

function Grid:SetState(state)
	local held = state > 1 and min(state, #self.layers);
	self:ShowLayer(held or self.layer)
end

function Grid:ShowLayer(index)
	local layer = self.layers[index];
	if not layer then return end;
	for l, other in ipairs(self.layers) do
		for _, widget in ipairs(other.keys) do
			widget:SetShown(l == index)
		end
	end
	self.shown = index;
	local focus = self.focusKey;
	if ( focus and focus.layer == index ) then return end;
	local x, y = self:GetWidth() * 0.5, self:GetHeight() * 0.5;
	if focus then
		x, y = focus:GetCellCenter()
	end
	self:SetFocus(self:GetNearestKey(layer.keys, x, y))
end

function Grid:GetWidgetForData(data)
	for widget in self:EnumerateActive() do
		if ( widget.data == data ) then
			return widget;
		end
	end
end

function Grid:OnKeyClick(key)
	ConsolePortKeyboard:OnGridKey(key)
end

function Grid:GetNearestKey(keys, x, y)
	local best, bestDistance;
	for _, widget in ipairs(keys) do
		local cx, cy = widget:GetCellCenter()
		local distance = ( cx - x ) ^ 2 + ( cy - y ) ^ 2;
		if ( not bestDistance or distance < bestDistance ) then
			best, bestDistance = widget, distance;
		end
	end
	return best;
end

function Grid:GetKeyAt(keys, x, y)
	for _, widget in ipairs(keys) do
		local kx, ky, kw, kh = widget:GetCell()
		if ( x >= kx and x <= kx + kw and y >= ky and y <= ky + kh ) then
			return widget;
		end
	end
end

function Grid:GetNavigableKeys()
	if self.chooser then
		return self.options;
	end
	local keys = {};
	for _, widget in ipairs(self.layers[self.shown] and self.layers[self.shown].keys or {}) do
		keys[#keys + 1] = widget;
	end
	for _, widget in ipairs(self.words) do
		keys[#keys + 1] = widget;
	end
	return keys;
end

---------------------------------------------------------------
-- Focus and movement
---------------------------------------------------------------

function Grid:SetFocus(widget)
	if self.focusKey then
		self.focusKey:SetFocus(false)
	end
	self.focusKey = widget;
	if widget then
		widget:SetFocus(true)
	end
end

function Grid:GetFocus()
	return self.focusKey;
end

local function GetGap(point, start, stop)
	return max(0, point - stop, start - point);
end

function Grid:Move(direction)
	if self:ScrollChooser(direction) then return true end;
	local focus, keys = self.focusKey, self:GetNavigableKeys();
	if not focus then
		return self:SetFocus(self:GetNearestKey(keys, self:GetWidth() * 0.5, self:GetHeight() * 0.5))
	end
	local fx, fy, fw, fh = focus:GetCell()
	local fcx, fcy = fx + fw * 0.5, fy + fh * 0.5;
	local best, bestScore;
	for _, widget in ipairs(keys) do
		if ( widget ~= focus and widget:IsShown() ) then
			local x, y, w, h = widget:GetCell()
			local gap, offset;
			if ( direction == 'UP' and y + h <= fy ) then
				gap, offset = fy - ( y + h ), GetGap(fcx, x, x + w);
			elseif ( direction == 'DOWN' and y >= fy + fh ) then
				gap, offset = y - ( fy + fh ), GetGap(fcx, x, x + w);
			elseif ( direction == 'LEFT' and x + w <= fx ) then
				gap, offset = fx - ( x + w ), GetGap(fcy, y, y + h);
			elseif ( direction == 'RIGHT' and x >= fx + fw ) then
				gap, offset = x - ( fx + fw ), GetGap(fcy, y, y + h);
			end
			if gap then
				local score = gap + offset * 3;
				if ( not bestScore or score < bestScore ) then
					best, bestScore = widget, score;
				end
			end
		end
	end
	if not best then
		best = self:GetWrapKey(direction, keys, focus, fcx, fcy)
	end
	if best then
		self:SetFocus(best)
	end
	return not not best;
end

function Grid:GetWrapKey(direction, keys, focus, fcx, fcy)
	local width, height = self:GetSize()
	local best, bestScore;
	for _, widget in ipairs(keys) do
		if ( widget ~= focus and widget:IsShown() ) then
			local x, y, w, h = widget:GetCell()
			local distance, offset;
			if ( direction == 'UP' ) then
				distance, offset = height - ( y + h ), GetGap(fcx, x, x + w);
			elseif ( direction == 'DOWN' ) then
				distance, offset = y, GetGap(fcx, x, x + w);
			elseif ( direction == 'LEFT' ) then
				distance, offset = width - ( x + w ), GetGap(fcy, y, y + h);
			else
				distance, offset = x, GetGap(fcy, y, y + h);
			end
			local score = distance + offset * 3;
			if ( not bestScore or score < bestScore ) then
				best, bestScore = widget, score;
			end
		end
	end
	return best;
end

---------------------------------------------------------------
-- Pointers (one per stick, or the gyro)
---------------------------------------------------------------
local POINTER_COLORS = {
	Left  = CreateColor(0.4, 0.7, 1.0, 1);
	Right = CreateColor(1.0, 0.8, 0.3, 1);
	Gyro  = CreateColor(0.5, 1.0, 0.5, 1);
};
local POINTER_RING  = CPAPI.GetAsset([[Textures\Cursor\Ring]]);
local POINTER_SIZE  = ROW_HEIGHT + GAP * 2;
local POINTER_HOLD, POINTER_FADE = 0.5, 1.0;

local function PointerOnUpdate(self)
	local idle = GetTime() - self.touched;
	if ( idle < POINTER_HOLD ) then return end;
	local alpha = 1 - ( idle - POINTER_HOLD ) / POINTER_FADE;
	if ( alpha <= 0 ) then
		return self:Hide()
	end
	self:SetAlpha(alpha)
end

function Grid:GetPointer(stick)
	local pointer = self.pointers[stick];
	if not pointer then
		local layer = self.PointerLayer;
		if not layer then
			layer = CreateFrame('Frame', nil, self)
			layer:SetAllPoints()
			layer:SetFrameLevel(self:GetFrameLevel() + 10)
			self.PointerLayer = layer;
		end
		local ring = CreateFrame('Frame', nil, layer)
		ring:SetSize(POINTER_SIZE, POINTER_SIZE)
		ring:SetScript('OnUpdate', PointerOnUpdate)
		ring.Texture = ring:CreateTexture(nil, 'OVERLAY')
		ring.Texture:SetAllPoints()
		ring.Texture:SetTexture(POINTER_RING)
		ring.Texture:SetVertexColor((POINTER_COLORS[stick] or WHITE_FONT_COLOR):GetRGBA())
		pointer = { ring = ring };
		self.pointers[stick] = pointer;
	end
	if not pointer.x then
		local focus = self.focusKey;
		pointer.x, pointer.y = self:GetWidth() * 0.5, self:GetHeight() * 0.5;
		if focus then
			pointer.x, pointer.y = focus:GetCellCenter()
		end
	end
	return pointer;
end

function Grid:SetPointer(stick, x, y)
	local pointer = self:GetPointer(stick)
	pointer.x = Clamp(x, 0, self:GetWidth());
	pointer.y = Clamp(y, 0, self:GetHeight());
	pointer.ring:ClearAllPoints()
	pointer.ring:SetPoint('CENTER', self, 'TOPLEFT', pointer.x, -pointer.y)
	pointer.ring.touched = GetTime();
	pointer.ring:SetAlpha(1)
	pointer.ring:Show()
	local keys = self:GetNavigableKeys()
	local widget = self:GetKeyAt(keys, pointer.x, pointer.y) or self:GetNearestKey(keys, pointer.x, pointer.y);
	if ( widget and widget ~= self.focusKey ) then
		self:SetFocus(widget)
	end
	return widget;
end

function Grid:MovePointer(stick, dx, dy)
	local pointer = self:GetPointer(stick)
	return self:SetPointer(stick, pointer.x + dx, pointer.y + dy)
end

function Grid:ReleasePointer(stick)
	local pointer = self.pointers[stick];
	if not ( pointer and pointer.x ) then return end;
	local keys = self:GetNavigableKeys()
	local widget = self:GetKeyAt(keys, pointer.x, pointer.y) or self:GetNearestKey(keys, pointer.x, pointer.y);
	if widget then
		self:SetPointer(stick, widget:GetCellCenter())
	end
end

function Grid:HidePointers()
	for _, pointer in pairs(self.pointers) do
		pointer.x, pointer.y = nil, nil;
		pointer.ring:Hide()
	end
end

---------------------------------------------------------------
-- Word suggestions
---------------------------------------------------------------

local function OnSuggestionsUpdated(result, iterator)
	local self = ConsolePortKeyboard.Grid;
	self.wordPool:ReleaseAll()
	wipe(self.words)
	local focusWasWord = self.focusKey and self.focusKey.word and self.focusKey;
	local x, limit = 0, self:GetWidth();
	for word in iterator(result) do
		local widget = self:AcquireKey(self.wordPool)
		widget.Text:SetText(word)
		local w = widget.Text:GetStringWidth() + SUGGESTION_PADDING;
		if ( x + w > limit or #self.words >= MAX_SUGGESTIONS ) then
			self.wordPool:Release(widget)
			break;
		end
		widget:SetCell(x, 0, w, STRIP_HEIGHT)
		widget:SetWord(word)
		widget:Show()
		self.words[#self.words + 1] = widget;
		x = x + w + GAP;
	end
	if focusWasWord then
		local layer = self.layers[self.shown];
		self:SetFocus(layer and self:GetNearestKey(layer.keys, focusWasWord:GetCellCenter()))
	end
end

function Grid:OnWordChanged(word)
	env:GetAutoCorrectSuggestions(word, OnSuggestionsUpdated, MAX_SUGGESTIONS)
end

function Grid:GetSuggestion()
	local focus = self.focusKey;
	return focus and focus.word or self.words[1] and self.words[1].word;
end

---------------------------------------------------------------
-- Option chooser for custom commands
---------------------------------------------------------------

function Grid:ShowChooser(options, callback)
	self:HideChooser()
	self.chooser = { options = options, callback = callback, focus = self.focusKey, offset = 0 };
	self:RenderChooser(1)
end

function Grid:RenderChooser(focusIndex)
	local chooser = self.chooser;
	self.optionPool:ReleaseAll()
	wipe(self.options)
	local y, width = STRIP_HEIGHT + GAP, self:GetWidth();
	local maxOptions = max(1, floor(( self:GetHeight() - STRIP_HEIGHT ) / ( ROW_HEIGHT + GAP )));
	for i = 1, maxOptions do
		local option = chooser.options[chooser.offset + i];
		if ( option == nil ) then break end;
		local widget = self:AcquireKey(self.optionPool)
		widget:SetCell(0, y, width, ROW_HEIGHT)
		widget:SetOption(option)
		widget:SetFrameLevel(self:GetFrameLevel() + 5)
		widget:Show()
		self.options[i] = widget;
		y = y + ROW_HEIGHT + GAP;
	end
	self:SetFocus(self.options[Clamp(focusIndex, 1, #self.options)])
end

function Grid:ScrollChooser(direction)
	local chooser = self.chooser;
	if not chooser then return false end;
	local index = tIndexOf(self.options, self.focusKey)
	if ( direction == 'DOWN' and index == #self.options and chooser.offset + index < #chooser.options ) then
		chooser.offset = chooser.offset + 1;
		self:RenderChooser(index)
		return true;
	elseif ( direction == 'UP' and index == 1 and chooser.offset > 0 ) then
		chooser.offset = chooser.offset - 1;
		self:RenderChooser(1)
		return true;
	end
	return false;
end

function Grid:HideChooser()
	if not self.chooser then return false end;
	local restore = self.chooser.focus;
	self.chooser = nil;
	self.optionPool:ReleaseAll()
	wipe(self.options)
	self:SetFocus(restore)
	return true;
end

function Grid:ChooseOption(option)
	local chooser = self.chooser;
	self:HideChooser()
	if chooser then
		chooser.callback(option)
	end
end

---------------------------------------------------------------
-- Individual keys
---------------------------------------------------------------

function Key:OnLoad()
	CPAPI.Start(self, true)
	self.Text:SetTextColor(1, 1, 1)
end

function Key:SetCell(x, y, w, h)
	self.x, self.y, self.w, self.h = x, y, w, h;
	self:SetSize(w, h)
	self:ClearAllPoints()
	self:SetPoint('TOPLEFT', self.grid, 'TOPLEFT', x, -y)
end

function Key:GetCell()
	return self.x, self.y, self.w, self.h;
end

function Key:GetCellCenter()
	return self.x + self.w * 0.5, self.y + self.h * 0.5;
end

function Key:Reset()
	self.data, self.content, self.layer, self.word, self.option = nil, nil, nil, nil, nil;
end

function Key:SetData(data, layer)
	local text = data.text;
	self:Reset()
	self.data, self.content, self.layer = data, text, layer;
	self.color = text == '' and GAP_COLOR or KEY_COLOR;
	local target = text:match(LAYER_PATTERN);
	if target then
		self.Text:SetText(self.grid:GetLayerName(tonumber(target)))
	elseif ( text == env.Cmd.Layer ) then
		self.Text:SetText(self.grid:GetLayerName(self.grid:GetNextLayer()))
	else
		self.Text:SetText(env:GetKeyLabel(text))
	end
	self:SetFocus(false)
end

function Key:SetWord(word)
	self:Reset()
	self.content, self.word = word, word;
	self.color = WORD_COLOR;
	self:SetFocus(false)
end

function Key:SetOption(option)
	self:Reset()
	self.content, self.option = option, option;
	self.color = OPTION_COLOR;
	self.Text:SetText(option)
	self:SetFocus(false)
end

function Key:GetText()
	return self.content;
end

function Key:SetFocus(enabled)
	self.focused = enabled;
	self.Background:SetVertexColor((enabled and KEY_FOCUS_COLOR or self.color):GetRGBA())
end

function Key:Flash()
	self.Background:SetVertexColor(KEY_PRESS_COLOR:GetRGBA())
	C_Timer.After(0.1, function() self:SetFocus(self.focused) end)
end

function Key:OnEnter()
	if self.grid.noHover then return end;
	self.grid:SetFocus(self)
end

function Key:OnClick()
	self.grid:SetFocus(self)
	self.grid:OnKeyClick(self)
end
