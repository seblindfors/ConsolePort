local _, Data, env = CPAPI.LinkEnv(...)

---------------------------------------------------------------
-- Attributes
---------------------------------------------------------------

env.Attributes = {
	HideKeyboard = 'hidekeyboard';    -- The keyboard does not show for this frame.
	ModuleName   = 'Keyboard';        -- The name of the module in the listing (unlocalized).
	HeaderName   = INTERFACE_LABEL;   -- The name of the header in the listing (localized).
};

---------------------------------------------------------------
-- Variables
---------------------------------------------------------------
ConsolePort:AddVariables({
	_(env.Attributes.ModuleName, env.Attributes.HeaderName, 2);
	keyboardAlwaysShow = _{Data.Bool(false);
		name = 'Always Show';
		desc = 'Whether the keyboard should always be shown or only when a gamepad is active.';
	};
	keyboardScale = _{Data.Range(1, 0.05, 0.5, 2);
		name = 'Scale';
		desc = 'Scale of the keyboard.';
	};
	keyboardStyle = _{Data.Select('Radial', 'Radial', 'Grid');
		name = 'Style';
		desc = 'Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.';
	};
	keyboardGridSelectButton = _{Data.Button('PAD1');
		name = 'Type Key';
		desc = 'Button to type the selected key.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridEraseButton = _{Data.Button('PAD2');
		name = 'Erase';
		desc = 'Button to use to erase characters.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridSpaceButton = _{Data.Button('PAD3');
		name = 'Space';
		desc = 'Button to use to trigger the space command.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridLayerButton = _{Data.Button('PAD4');
		name = 'Next Layer';
		desc = 'Button to switch to the next keyboard layer.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridEnterButton = _{Data.Button('PADRTRIGGER');
		name = 'Enter';
		desc = 'Button to use to trigger the enter command.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridEscapeButton = _{Data.Button('PADLTRIGGER');
		name = 'Escape';
		desc = 'Button to use to trigger the escape command.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridMoveLeftButton = _{Data.Button('PADLSHOULDER');
		name = 'Move Left';
		desc = 'Button to use to move the cursor leftwards.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridMoveRightButton = _{Data.Button('PADRSHOULDER');
		name = 'Move Right';
		desc = 'Button to use to move the cursor rightwards.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridPointer = _{Data.Select('Sticks', 'Sticks', 'Gyro');
		name = 'Pointer';
		desc = 'Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.';
		deps = { keyboardStyle = 'Grid' };
	};
	keyboardGridGyroScale = _{Data.Range(1, 0.1, 0.2, 5);
		name = 'Gyro Scale';
		desc = 'How far the gyro pointer travels for a given tilt.';
		deps = { keyboardStyle = 'Grid', keyboardGridPointer = 'Gyro' };
	};
	keyboardGridPosition = _{Data.Point {
			point    = { Data.Select('BOTTOM', 'CENTER', 'TOP', 'BOTTOM', 'LEFT', 'RIGHT', 'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT') };
			relPoint = { Data.Select('BOTTOM', 'CENTER', 'TOP', 'BOTTOM', 'LEFT', 'RIGHT', 'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT') };
			x        = { Data.Number(0, 1, true) };
			y        = { Data.Number(120, 1, true) };
		};
		name  = 'Grid Position';
		desc  = 'Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.';
		deps  = { keyboardStyle = 'Grid' };
		frame = 'ConsolePortKeyboard';
	};
	keyboardSpaceButton = _{Data.Button('PAD1');
		name = 'Space';
		desc = 'Button to use to trigger the space command.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardEnterButton = _{Data.Button('PAD2');
		name = 'Enter';
		desc = 'Button to use to trigger the enter command.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardEraseButton = _{Data.Button('PAD3');
		name = 'Erase';
		desc = 'Button to use to erase characters.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardEscapeButton = _{Data.Button('PAD4');
		name = 'Escape';
		desc = 'Button to use to trigger the escape command.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardMoveLeftButton = _{Data.Button('PADDLEFT');
		name = 'Move Left';
		desc = 'Button to use to move the cursor leftwards.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardMoveRightButton = _{Data.Button('PADDRIGHT');
		name = 'Move Right';
		desc = 'Button to use to move the cursor rightwards.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardNextWordButton = _{Data.Button('PADDDOWN');
		name = 'Next Word';
		desc = 'Button to select next suggested word.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardPrevWordButton = _{Data.Button('PADDUP');
		name = 'Previous Word';
		desc = 'Button to select previous suggested word.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardAutoCorrButton = _{Data.Button('PADRSHOULDER');
		name = 'Insert Suggestion';
		desc = 'Button to insert suggested word.';
		deps = { keyboardStyle = 'Radial' };
	};
	keyboardDictPattern = _{Data.String("[%a][%w']*[%w]+");
		name = 'Dictionary Match Pattern';
		desc = 'Lua pattern to match words for dictionary lookups.';
		advd = true;
	};
	keyboardDictAlphabet = _{Data.String('abcdefghijklmnopqrstuvwxyz');
		name = 'Dictionary Match Alphabet';
		desc = 'Alphabet to use for dictionary suggestions and word processing.';
		advd = true;
	};
})

---------------------------------------------------------------
-- Default data
---------------------------------------------------------------
function _(t) return ([[|TInterface\%s:0|t]]):format(t) end;

local LFG_QUEST = 'LFG <Quest: local t = {} local n = C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetNumQuestLogEntries() or GetNumQuestLogEntries and GetNumQuestLogEntries() or 0 for i = 1, n do local title, isHeader, questID if C_QuestLog and C_QuestLog.GetInfo then local info = C_QuestLog.GetInfo(i) if info then title, isHeader, questID = info.title, info.isHeader, info.questID end elseif GetQuestLogTitle then local name, _, _, header, _, _, _, id = GetQuestLogTitle(i) title, isHeader, questID = name, header, id end if title and not isHeader then local link = questID and GetQuestLink and GetQuestLink(questID) t[#t + 1] = link or title end end return t>';

env.DefaultLayout = {
	{
		{"a", "A", "1", "/s "},
		{"b", "B", "2", "/p "},
		{"c", "C", "3", "/i "},
		{"d", "D", "4", "/g "},
	};
	{
		{"e", "E", "5", "/y "},
		{"f", "F", "6", "/w "},
		{"g", "G", "7", "/e "},
		{"h", "H", "8", "/r "},
	};
	{
		{"i", "I", "9", "/raid "},
		{"j", "J", "<", "/readycheck "},
		{"k", "K", "0", "/rw "},
		{"l", "L", ">", "%T "},
	};
	{
		{"m", "M", "@", "^"},
		{"n", "N", "&", "#"},
		{"o", "O", "$", "€"},
		{"p", "P", "%", "£"},
	};
	{
		{"q", "Q", "/", "½"},
		{"r", "R", "(", "["},
		{"s", "S", "\\", "\|"},
		{"t", "T", ")", "]"},
	};
	{
		{"u", "U", "+", "§"},
		{"v", "V", "*", "{"},
		{"w", "W", "=", "¿"},
		{"x", "X", "/", "}"},
	};
	{
		{"y", "Y", "{rt1}", "{rt1}"},
		{"z", "Z", "{rt2}", "{rt2}"},
		{"\"", "'", "{rt3}", "{rt3}"},
		{"-", "_", "{rt4}", "{rt4}"},
	};
	{
		{"!", "!", "{rt5}", "{rt5}"},
		{".", ":", "{rt6}", "{rt6}"},
		{",", ";", "{rt7}", "{rt7}"},
		{"?", "?", "{rt8}", "{rt8}"},
	};
};

env.Cmd = {
	Space  = '{cmd1}';
	Enter  = '{cmd2}';
	Erase  = '{cmd3}';
	Escape = '{cmd4}';
	Layer  = '{cmd5}';
	Tab    = '{cmd6}';
};

-- Grid layers: one line per row, keys separated by spaces. A key is its
-- text, "quoted" when it holds spaces, with an optional :W or :WxH size
-- in column units and rows. Commands and gaps go in braces.
env.DefaultGridLayout = {
	{
		name = 'abc';
		text = table.concat({
			'{escape}:3 ` 1 2 3 4 5 6 7 8 9 0 - = {erase}:4';
			'{tab}:3 q w e r t y u i o p [ ] \\:4';
			'{layer2}:4 a s d f g h j k l ; \' {enter}:7';
			'{layer3}:5 z x c v b n m , . / {layer2}:8';
			'"/s ":4 "/p ":4 {space}:17 "/w ":4 "/g ":4';
		}, '\n');
	};
	{
		name = 'ABC';
		text = table.concat({
			'{escape}:3 ~ ! @ # $ % ^ & * ( ) _ + {erase}:4';
			'{tab}:3 Q W E R T Y U I O P { } |:4';
			'{layer1}:4 A S D F G H J K L : " {enter}:7';
			'{layer3}:5 Z X C V B N M < > ? {layer1}:8';
			'"/y ":4 "/i ":4 {space}:17 "/r ":4 "/raid ":4';
		}, '\n');
	};
	{
		name = 'Chat';
		text = table.concat({
			'Hello:6 Thanks:6 Sorry:6 gg:5 Bye:5 "'..LFG_QUEST..'":8';
			'Group?:6 Help:6 "Inv pls":6 Ready:5 Wait:5 "Need heals":8';
			'"On my way":8 "Follow me":8 Pull:5 Go:4 Stop:5 "Behind you":7';
			'/dance:6 /wave:6 /cheer:6 /bow:5 /thank:5 /lol:4 /sit:4';
			'{layer1}:5 {space}:17 {erase}:4 {enter}:7';
		}, '\n');
	};
};

-- Each key set draws four characters as a diamond, top first and clockwise,
-- matching the face buttons; the button pressed decides which one is typed.
env.StrokeButtons = { 'PAD4', 'PAD2', 'PAD1', 'PAD3' };
env.StrokeIndex   = tInvert(env.StrokeButtons);

env.DefaultMarkers = {
	['{rt1}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_1]];
	['{rt2}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_2]];
	['{rt3}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_3]];
	['{rt4}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_4]];
	['{rt5}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_5]];
	['{rt6}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_6]];
	['{rt7}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_7]];
	['{rt8}']          = _ [[TARGETINGFRAME\UI-RaidTargetingIcon_8]];

	[env.Cmd.Space]    = _ [[AddOns\ConsolePort_Keyboard\Assets\IconSpace.tga]];
	[env.Cmd.Erase]    = _ [[AddOns\ConsolePort_Keyboard\Assets\IconEraser.tga]];
	[env.Cmd.Enter]    = _ [[RAIDFRAME\ReadyCheck-Ready]];
	[env.Cmd.Escape]   = _ [[RAIDFRAME\ReadyCheck-NotReady]];
	[env.Cmd.Tab]      = KEY_TAB;

	['/rw ']           = _ [[DialogFrame\UI-Dialog-Icon-AlertNew]];
	['/raid ']         = _ [[Scenarios\ScenarioIcon-Boss]];
	['/readycheck ']   = _ [[RAIDFRAME\ReadyCheck-Waiting]];
	['/attacktarget '] = _ [[CURSOR\Attack]];

	['%T ']            = _ [[MINIMAP\TRACKING\Target]];
	['%T']             = _ [[MINIMAP\TRACKING\Target]];
	['%F ']            = _ [[MINIMAP\TRACKING\Focus]];
	['%F']             = _ [[MINIMAP\TRACKING\Focus]];

	['/s ']            = '/s';
	['/p ']            = '/p';
	['/i ']            = '/i';
	['/g ']            = '/g';
	['/y ']            = '/y';
	['/w ']            = '/w';
	['/e ']            = '/e';
	['/r ']            = '/r';
};

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local NUM_STATES = 8;

function env:GetDefaultLayout()
	local layout = {};
	for i, set in ipairs(self.DefaultLayout) do
		layout[i] = {};
		for j, keys in ipairs(set) do
			layout[i][j] = {};
			for k = 1, NUM_STATES do
				layout[i][j][k] = keys[k] or '';
			end
		end
	end
	return layout;
end

function env:ValidateLayout(layout, default)
	default = default or self:GetDefaultLayout();
	-- Dynamically composed sets are not supported anymore,
	-- so if a user has customized their layout to have more
	-- sets (8+) or variable keys (not 4) then reset the layout.
	if #layout > #default then
		return false;
	end
	for i, set in ipairs(layout) do
		if #set ~= #default[i] then
			return false;
		end
		for j, keys in ipairs(set) do
			if #keys ~= #default[i][j] then
				return false;
			end
		end
	end
	return true;
end

function env:GetDefaultGridLayout()
	return CopyTable(self.DefaultGridLayout);
end

---------------------------------------------------------------
-- Grid layer text
---------------------------------------------------------------
local GRID_DEFAULT_WIDTH, GRID_DEFAULT_HEIGHT = 2, 1;

local GridCommands = {
	space  = env.Cmd.Space;
	enter  = env.Cmd.Enter;
	erase  = env.Cmd.Erase;
	escape = env.Cmd.Escape;
	tab    = env.Cmd.Tab;
	layer  = env.Cmd.Layer;
	gap    = '';
};

local function FindClosingQuote(text, start)
	local i = start;
	while i <= #text do
		local char = text:sub(i, i);
		if ( char == '\\' ) then
			i = i + 2;
		elseif ( char == '"' ) then
			return i;
		else
			i = i + 1;
		end
	end
end

local function NextGridToken(line, pos)
	pos = line:find('%S', pos)
	if not pos then return end;
	local stop;
	if ( line:sub(pos, pos) == '"' ) then
		local close = FindClosingQuote(line, pos + 1)
		if close then
			stop = ( line:find('%s', close) or #line + 1 ) - 1;
		end
	end
	if not stop then
		stop = ( line:find('%s', pos) or #line + 1 ) - 1;
	end
	return line:sub(pos, stop), stop + 1;
end

local function ParseGridSize(suffix)
	local w, h = suffix:match('^:(%d+%.?%d*)x(%d+%.?%d*)$')
	if not w then
		w = suffix:match('^:(%d+%.?%d*)$')
	end
	return tonumber(w), tonumber(h);
end

local function ParseGridKey(token)
	local body, w, h;
	local close = token:sub(1, 1) == '"' and FindClosingQuote(token, 2);
	if close then
		local suffix = token:sub(close + 1);
		w, h = ParseGridSize(suffix)
		if ( suffix == '' or w ) then
			body = token:sub(2, close - 1):gsub('\\(.)', '%1');
		end
	end
	if not body then
		body, w, h = token, nil, nil;
		for stop = #token, 1, -1 do
			if ( token:sub(stop, stop) == ':' ) then
				w, h = ParseGridSize(token:sub(stop))
				if w then
					body = token:sub(1, stop - 1);
					break;
				end
			end
		end
	end
	local command, index = body:match('^{(%a+)(%d*)}$')
	if command then
		local text = GridCommands[command:lower()];
		if ( text == env.Cmd.Layer and index ~= '' ) then
			body = ('{layer%d}'):format(tonumber(index));
		elseif text then
			body = text;
		end
	end
	return {
		text = body;
		w    = tonumber(w) or GRID_DEFAULT_WIDTH;
		h    = tonumber(h) or GRID_DEFAULT_HEIGHT;
	};
end

function env:ParseGridLayer(text)
	local rows, count = {}, 0;
	for line in tostring(text):gmatch('[^\r\n]+') do
		local row, pos = {}, 1;
		while true do
			local token, nextPos = NextGridToken(line, pos)
			if not token then break end;
			local key = ParseGridKey(token)
			row[#row + 1], pos = key, nextPos;
			if ( key.text ~= '' ) then
				count = count + 1;
			end
		end
		if ( #row > 0 ) then
			rows[#rows + 1] = row;
		end
	end
	return rows, count;
end

local GridCommandNames = tInvert(GridCommands);
GridCommandNames[env.Cmd.Layer] = 'layer';

local function SerializeGridKey(key)
	local text = key.text;
	local name = GridCommandNames[text];
	if name then
		text = ('{%s}'):format(name);
	elseif ( text:find('[%s"\\]') or text:find(':%d') or text:find('^{.*}$') ) then
		text = ('"%s"'):format(text:gsub('[\\"]', '\\%0'));
	end
	if ( key.h ~= GRID_DEFAULT_HEIGHT ) then
		return ('%s:%sx%s'):format(text, key.w, key.h);
	elseif ( key.w ~= GRID_DEFAULT_WIDTH ) then
		return ('%s:%s'):format(text, key.w);
	end
	return text;
end

function env:SerializeGridLayer(rows)
	local lines = {};
	for i, row in ipairs(rows) do
		local tokens = {};
		for j, key in ipairs(row) do
			tokens[j] = SerializeGridKey(key);
		end
		lines[i] = table.concat(tokens, ' ');
	end
	return table.concat(lines, '\n');
end

function env:SerializeGridLayout(layers)
	local layout = {};
	for i, layer in ipairs(layers) do
		layout[i] = { name = layer.name, text = self:SerializeGridLayer(layer.rows) };
	end
	return layout;
end

function env:CompileGridLayout(layout)
	local layers = {};
	for i, layer in ipairs(layout) do
		layers[i] = { name = layer.name, rows = self:ParseGridLayer(layer.text) };
	end
	return layers;
end

function env:ValidateGridLayout(layout)
	if ( type(layout) ~= 'table' or #layout == 0 ) then
		return false;
	end
	for _, layer in ipairs(layout) do
		if ( type(layer) ~= 'table' or type(layer.name) ~= 'string' or type(layer.text) ~= 'string' ) then
			return false;
		end
		local _, count = self:ParseGridLayer(layer.text)
		if ( count == 0 ) then
			return false;
		end
	end
	return true;
end

function env:GetText(text)
	return self.Markers[text] or text;
end

---------------------------------------------------------------
-- Custom commands: text with a <Name: lua> part runs the lua,
-- which returns a list of strings; the chosen one replaces it.
---------------------------------------------------------------
local CUSTOM_PATTERN = '^(.-)<([^<>:]+):(.*)>(.-)$';

function env:ParseCustomCommand(text)
	local prefix, name, code, suffix = text:match(CUSTOM_PATTERN)
	if not prefix then return end;
	return prefix, strtrim(name), code, suffix;
end

function env:GetMarkerKey(text)
	local prefix, name, _, suffix = self:ParseCustomCommand(text)
	if prefix then
		return ('%s<%s>%s'):format(prefix, name, suffix);
	end
	return text;
end

function env:GetKeyLabel(text)
	local key = self:GetMarkerKey(text);
	return self.Markers[key] or key;
end

function env:GetMarker(text)
	return ConsolePort_KeyboardMarkers[self:GetMarkerKey(text)];
end

function env:SetMarker(text, marker)
	ConsolePort_KeyboardMarkers[self:GetMarkerKey(text)] = marker;
end

function env:RunCustomCommand(code, name)
	local chunk, err = loadstring(code, name)
	if not chunk then return nil, err end;
	local ok, result = pcall(chunk)
	if not ok then return nil, result end;
	if ( type(result) == 'string' ) then
		return { result };
	elseif ( type(result) ~= 'table' ) then
		return {};
	end
	local options = {};
	for _, option in ipairs(result) do
		options[#options + 1] = tostring(option);
	end
	return options;
end