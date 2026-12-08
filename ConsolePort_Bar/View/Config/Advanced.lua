local env, db = CPAPI.GetEnv(...)
local L = db.Locale;
---------------------------------------------------------------
local Editor = CreateFromMixins(ScrollingEditBoxMixin);
---------------------------------------------------------------

local STATUS_OFFSET, STATUS_HEIGHT = 6, 24;

local function Format(text) return (text or ''):gsub('\t', '  ') end;
local function Prune(text, cmp)  return text ~= cmp and text or nil end;

function Editor:SetData(current, default)
	self:SetDefaultTextEnabled(not current)
	self:SetDefaultText(Format(default))
	self:SetText(Format(current))
end

function Editor:GetData()
	return Prune(self:GetInputText(), ''), self:GetEditBox().defaultText;
end

function Editor:GetStatus()
	if not self.StatusText then
		local status = self:GetParent():CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
		status.ignoreInLayout = true;
		status:SetPoint('TOPLEFT', self, 'BOTTOMLEFT', 0, -STATUS_OFFSET)
		status:SetPoint('TOPRIGHT', self, 'BOTTOMRIGHT', 0, -STATUS_OFFSET)
		status:SetJustifyH('LEFT')
		status:SetWordWrap(false)
		self.StatusText = status;
	end
	return self.StatusText;
end

function Editor:SetStatus(text, color)
	local status = self:GetStatus()
	status:SetText(text or '')
	status:SetTextColor((color or WHITE_FONT_COLOR):GetRGB())
end

function Editor:FocusLine(lineID)
	local editBox, start, current = self:GetEditBox(), 0, 1;
	local text = editBox:GetText()
	for line in ( text .. '\n' ):gmatch('(.-)\n') do
		if ( current == lineID ) then
			editBox:SetFocus()
			editBox:SetCursorPosition(start)
			return editBox:HighlightText(start, start + #line);
		end
		start, current = start + #line + 1, current + 1;
	end
end

---------------------------------------------------------------
local Advanced = Mixin({
---------------------------------------------------------------
	EditorControls = {
		{
			tooltipTitle = RESET;
			icon         = [[Interface\RAIDFRAME\ReadyCheck-NotReady]];
			iconSize     = 16;
			onClickHandler = function(self)
				local info = self.data;
				local _, default = info.get()
				if default then
					info.set(default)
				end
				info.editor:SetData(info.get())
				info.editor:SetStatus(nil)
			end;
		};
		{
			tooltipTitle = SAVE;
			icon         = [[Interface\RAIDFRAME\ReadyCheck-Ready]];
			iconSize     = 16;
			onClickHandler = function(self)
				local info = self.data;
				local text = info.editor:GetData()
				if not text then return end;
				local message, lineID = info.set(text)
				if message then
					info.editor:SetStatus(lineID and L('Line %d: %s', lineID, message) or message, RED_FONT_COLOR)
					return lineID and info.editor:FocusLine(lineID);
				end
				info.editor:SetData(info.get())
				info.editor:SetStatus(info.saved and L(info.saved), GREEN_FONT_COLOR)
			end;
		};
	};
	Headers = {
		Visibility = {
			name   = 'Visibility Condition';
			height = 30;
			get    = function() return env('Layout/visibility'), env.Const.ManagerVisibility end;
			set    = function(value) env('Layout/visibility', value) end;
			text   = env.MakeMacroDriverDesc(
				'Global condition for the visibility of the action bar. This is shared across all action bars.',
				'Sets the visibility of all action bar components based on the result of the condition.',
				'actionbar', 'visibility', true, {
					['vehicleui']   = 'Vehicle UI is active.';
					['overridebar'] = 'An override bar is active, used when the specific scenario does not have a vehicle UI.';
					['petbattle']   = 'Player is in a pet battle.';
				}, {
					['show'] = 'Show the action bar(s).';
					['hide'] = 'Hide the action bar(s).';
				}, WHITE_FONT_COLOR);
		};
		Layout = {
			name   = 'Layout Text';
			height = 420;
			saved  = 'Layout applied.';
			get    = function() return env.LayoutText:Serialize(env('Layout/children')) end;
			set    = function(text)
				if InCombatLockdown() then
					return L'The layout cannot be rebuilt in combat.';
				end
				local children, message, lineID = env.LayoutText:Compile(text)
				if not children then
					return message, lineID;
				end
				local layout = {};
				for key, value in pairs(env.Layout) do
					layout[key] = value;
				end
				layout.children = children;
				env:ApplyPreset(layout)
			end;
			text   = table.concat({
				L'Every element of the layout as text. Edit it, then save to rebuild the action bars from it.',
				L'An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.',
				L'A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.',
				L'A button is one line: its name, x and y, then optional anchors and settings.',
				L'If a line cannot be read, nothing is applied and the line is selected.',
			}, '\n\n');
		};
	};
}, env.SharedConfig.HeaderOwner);

function Advanced:OnLoad(inputHandler, headerPool)
	local sharedConfig = env.SharedConfig;
	sharedConfig.HeaderOwner.OnLoad(self, sharedConfig.Header)

	self.owner = inputHandler;
	self.headerPool = headerPool;
	self.cmdButtonPool = sharedConfig.CreateSquareButtonPool(self, sharedConfig.CmdButton)

	CPAPI.Start(self)
end

function Advanced:OnShow()
	local layoutIndex = CreateCounter()
	self.headerPool:ReleaseAll()
	self.cmdButtonPool:ReleaseAll()
	self:MarkDirty()

	local function DrawEditor(info)
		local header = self:CreateHeader(info.name)
		header.layoutIndex = layoutIndex()
		header:SetTooltipInfo(info.name, info.text)

		local editor = info.editor or Mixin(env.SharedConfig.CreateEditBox(self), Editor);
		editor:SetSize(header:GetWidth() - 8, info.height)
		editor.layoutIndex = layoutIndex()
		editor.leftPadding, editor.topPadding, editor.bottomPadding = 8, 8, STATUS_HEIGHT;
		editor:SetData(info.get())
		editor:SetStatus(nil)
		info.editor = editor;

		local left, right = math.huge, 0;
		for i, control in ipairs(self.EditorControls) do
			local button = self.cmdButtonPool:Acquire()
			button:SetPoint('RIGHT', header, 'RIGHT', -(32 * (i - 1)), 0)
			button:Setup(control, info)
			button:SetFrameLevel(header:GetFrameLevel() + 1)
			button:Show()
			left, right = math.min(left, button:GetLeft()), math.max(right, button:GetRight())
		end
		local indentation = -(right - left);
		if ( indentation == math.huge ) then
			header:SetIndentation(self.lastIndentation)
		else
			header:SetIndentation(indentation)
			self.lastIndentation = indentation;
		end
	end

	DrawEditor(self.Headers.Visibility)
	DrawEditor(self.Headers.Layout)
end

env.SharedConfig.Advanced = Advanced;