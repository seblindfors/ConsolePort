local _, env = ...;
local spairs, L = env.db.table.spairs, env.db.Locale;
local tonumber, tostring, type, pairs, ipairs = tonumber, tostring, type, pairs, ipairs;
---------------------------------------------------------------
local Text = {}; env.LayoutText = Text;
---------------------------------------------------------------
local COMMENT       = '#';
local INDENT        = '  ';
local EPSILON       = 0.0005;
local CHILD_TYPES   = { Cluster = 'ClusterHandle'; Group = 'GroupButton' };
local POINT_KEYS    = { point = true; relPoint = true; x = true; y = true };
local RESERVED_KEYS = { type = true; children = true };
local LEADING_KEYS  = { pos = 1; width = 2; height = 3 };
local BOOLEANS      = {
	on  = true;  yes = true;  ['true']  = true;
	off = false; no  = false; ['false'] = false;
};

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local function trim(text)
	return (text:gsub('^%s+', ''):gsub('%s+$', ''));
end

local function flatten(text)
	return trim(text:gsub('%s+', ' '));
end

local function fail(message, ...)
	error(L(message, ...), 0)
end

local function isPoint(value)
	return type(value) == 'table' and value.point ~= nil;
end

local function formatNumber(value)
	return (('%.3f'):format(value):gsub('%.?0+$', ''):gsub('^%-0$', '0'));
end

local function formatValue(value)
	if ( type(value) == 'number' ) then
		return formatNumber(value);
	elseif ( type(value) == 'boolean' ) then
		return value and 'on' or 'off';
	end
	return flatten(tostring(value));
end

local function isEqual(value, other)
	if ( type(value) ~= type(other) ) then
		return false;
	elseif ( type(value) == 'number' ) then
		return math.abs(value - other) < EPSILON;
	elseif ( type(value) == 'string' ) then
		return flatten(value):lower() == flatten(other):lower();
	end
	return value == other;
end

local function sortKeys(_, a, b)
	local rankA, rankB = LEADING_KEYS[a], LEADING_KEYS[b];
	if ( rankA or rankB ) and ( rankA ~= rankB ) then
		return ( rankA or math.huge ) < ( rankB or math.huge );
	end
	return tostring(a) < tostring(b);
end

local function getDefaults(kind)
	local interface = env.Interface[kind];
	return interface and interface:Render();
end

local function getKinds()
	local kinds = {};
	for kind in pairs(env.Toplevel) do
		kinds[kind:lower()] = kind;
	end
	return kinds;
end

---------------------------------------------------------------
-- Layout to text
---------------------------------------------------------------
local function pointToText(pos, defaults)
	local point    = pos.point or defaults.point;
	local relPoint = pos.relPoint or defaults.relPoint;
	local parts    = { point };
	if ( relPoint ~= point ) then
		parts[#parts + 1] = relPoint;
	end
	parts[#parts + 1] = formatNumber(pos.x or defaults.x or 0);
	parts[#parts + 1] = formatNumber(pos.y or defaults.y or 0);
	return table.concat(parts, ' ');
end

local function isPointChanged(pos, defaults)
	for key in pairs(POINT_KEYS) do
		if ( pos[key] ~= nil and not isEqual(pos[key], defaults[key]) ) then
			return true;
		end
	end
end

local function collect(entries, props, defaults, prefix, skipPoint)
	for key, default in spairs(defaults, sortKeys) do
		local value, path = props[key], prefix .. key;
		local skip = ( value == nil ) or ( prefix == '' and RESERVED_KEYS[key] );
		if skip then
			path = nil;
		elseif isPoint(default) and type(value) == 'table' then
			if not skipPoint and isPointChanged(value, default) then
				entries[#entries + 1] = { path, pointToText(value, default) };
			end
			for subKey, subDefault in spairs(default, sortKeys) do
				if not POINT_KEYS[subKey] and value[subKey] ~= nil and not isEqual(value[subKey], subDefault) then
					entries[#entries + 1] = { path .. '.' .. subKey, formatValue(value[subKey]) };
				end
			end
		elseif ( type(default) == 'table' ) then
			if ( type(value) == 'table' ) then
				collect(entries, value, default, path .. '.')
			end
		elseif not isEqual(value, default) then
			entries[#entries + 1] = { path, formatValue(value) };
		end
	end
	return entries;
end

local function pad(text, width)
	return text .. (' '):rep(width - #text);
end

local function padLeft(text, width)
	return (' '):rep(width - #text) .. text;
end

local function writeProps(lines, props, defaults)
	local entries, width = collect({}, props, defaults, ''), 0;
	for _, entry in ipairs(entries) do
		width = math.max(width, #entry[1]);
	end
	for _, entry in ipairs(entries) do
		lines[#lines + 1] = ('%s%s = %s'):format(INDENT, pad(entry[1], width), entry[2]);
	end
	return #entries;
end

local function writeChildren(lines, children, defaults)
	local rows, keyWidth, xWidth, yWidth = {}, 0, 0, 0;
	for key, child in spairs(children) do
		local pos, defaultPos = child.pos or {}, defaults.pos;
		local point    = pos.point or defaultPos.point;
		local relPoint = pos.relPoint or defaultPos.relPoint;
		local row = {
			key = key;
			x   = formatNumber(pos.x or defaultPos.x or 0);
			y   = formatNumber(pos.y or defaultPos.y or 0);
		};
		if ( point ~= defaultPos.point or relPoint ~= defaultPos.relPoint ) then
			row[#row + 1] = point;
			if ( relPoint ~= point ) then
				row[#row + 1] = relPoint;
			end
		end
		for _, entry in ipairs(collect({}, child, defaults, '', true)) do
			row[#row + 1] = ('%s=%s'):format(entry[1], (entry[2]:gsub('%s+', '')));
		end
		rows[#rows + 1] = row;
		keyWidth, xWidth, yWidth = math.max(keyWidth, #key), math.max(xWidth, #row.x), math.max(yWidth, #row.y);
	end
	for _, row in ipairs(rows) do
		local line = ('%s%s  %s  %s'):format(INDENT, pad(row.key, keyWidth), padLeft(row.x, xWidth), padLeft(row.y, yWidth));
		if row[1] then
			line = line .. '  ' .. table.concat(row, ' ');
		end
		lines[#lines + 1] = line;
	end
end

---------------------------------------------------------------
-- @brief Write the elements of a layout as editable text
-- @param children: layout elements by name (table)
-- @return text: one block per element (string)
function Text:Serialize(children)
	local lines = {};
	for name, props in spairs(children or {}) do
		local defaults = type(props) == 'table' and getDefaults(props.type);
		if defaults then
			if lines[1] then
				lines[#lines + 1] = '';
			end
			lines[#lines + 1] = ('%s "%s"'):format(props.type, (tostring(name):gsub('"', '')));
			local numProps = writeProps(lines, props, defaults)
			local childType = CHILD_TYPES[props.type];
			if childType and props.children and next(props.children) then
				if ( numProps > 0 ) then
					lines[#lines + 1] = '';
				end
				writeChildren(lines, props.children, getDefaults(childType))
			end
		end
	end
	return table.concat(lines, '\n');
end

---------------------------------------------------------------
-- Text to layout
---------------------------------------------------------------
local function parseValue(text, default, path)
	if ( type(default) == 'number' ) then
		local number = tonumber(text);
		if not number then
			fail('%s takes a number, got "%s".', path, text)
		end
		return number;
	elseif ( type(default) == 'boolean' ) then
		local bool = BOOLEANS[text:lower()];
		if ( bool == nil ) then
			fail('%s takes on or off, got "%s".', path, text)
		end
		return bool;
	end
	return text;
end

local function parsePoint(text, path)
	local anchors, numbers = {}, {};
	for token in text:gmatch('%S+') do
		local number = tonumber(token);
		if number then
			numbers[#numbers + 1] = number;
		elseif numbers[1] then
			fail('%s takes anchors first, then x and y.', path)
		else
			anchors[#anchors + 1] = token:upper();
		end
	end
	if ( #anchors > 2 or #numbers > 2 or #anchors + #numbers == 0 ) then
		fail('%s takes up to two anchors, then x and y.', path)
	end
	return {
		point    = anchors[1];
		relPoint = anchors[2] or anchors[1];
		x        = numbers[1];
		y        = numbers[2];
	};
end

local function mark(state, target, key)
	local lines = state.lines[target];
	if not lines then
		lines = {};
		state.lines[target] = lines;
	end
	lines[key] = state.lineID;
end

local function assign(state, target, defaults, path, text, owner)
	local key;
	for segment in path:gmatch('[^%.]+') do
		if key then
			defaults = defaults[key];
			if ( type(target[key]) ~= 'table' ) then
				target[key] = {};
			end
			target = target[key];
		end
		key = segment;
		if ( type(defaults) ~= 'table' or defaults[key] == nil or ( defaults == owner.defaults and RESERVED_KEYS[key] ) ) then
			fail('%s has no setting "%s".', owner.kind, path)
		end
	end
	local default = defaults[key];
	if isPoint(default) then
		if ( type(target[key]) ~= 'table' ) then
			target[key] = {};
		end
		for pointKey, value in pairs(parsePoint(text, path)) do
			target[key][pointKey] = value;
			mark(state, target[key], pointKey)
		end
	elseif ( type(default) == 'table' ) then
		fail('"%s" is a group. Set its fields, for example %s.%s.', path, path, tostring((next(default))))
	else
		target[key] = parseValue(text, default, path);
		mark(state, target, key)
	end
end

local function parseHeader(state, kindText, name)
	local kind = state.kinds[kindText:lower()];
	if not kind then
		fail('Unknown element type "%s".', kindText)
	elseif ( name == '' ) then
		fail('%s needs a name in quotes.', kind)
	elseif state.elements[name] then
		fail('The name "%s" is used twice.', name)
	elseif env.Toplevel[kind] and state.unique[kind] then
		fail('Only one %s is allowed.', kind)
	end
	state.unique[kind] = true;
	state.current = {
		kind     = kind;
		data     = { type = kind };
		defaults = getDefaults(kind);
	};
	state.elements[name] = state.current;
end

local function parseChild(state, line)
	local current = state.current;
	local childType = CHILD_TYPES[current.kind];
	if not childType then
		fail('%s has no buttons. Write a setting as "name = value".', current.kind)
	end
	local tokens = {};
	for token in line:gmatch('%S+') do
		tokens[#tokens + 1] = token;
	end
	local key, x, y = tokens[1]:upper(), tonumber(tokens[2]), tonumber(tokens[3]);
	if not state.keys[key] then
		fail('Unknown button "%s".', tokens[1])
	elseif not ( x and y ) then
		fail('Button %s needs x and y after its name.', key)
	end
	local children = current.data.children or {};
	if children[key] then
		fail('Button %s is listed twice.', key)
	end
	current.data.children = children;

	local owner = { kind = childType; defaults = getDefaults(childType) };
	local child, anchors = { pos = { x = x; y = y } }, {};
	children[key] = child;
	mark(state, child.pos, 'x')
	mark(state, child.pos, 'y')
	for i = 4, #tokens do
		local path, value = tokens[i]:match('^([%a_][%w_%.]*)=(.*)$');
		if path then
			assign(state, child, owner.defaults, path, value, owner)
		else
			anchors[#anchors + 1] = tokens[i]:upper();
		end
	end
	if ( #anchors > 2 ) then
		fail('Button %s takes up to two anchors.', key)
	elseif anchors[1] then
		child.pos.point, child.pos.relPoint = anchors[1], anchors[2] or anchors[1];
		mark(state, child.pos, 'point')
		mark(state, child.pos, 'relPoint')
	end
end

local function parseLine(state, line)
	local kindText, name = line:match('^(%a+)%s+"(.*)"$');
	if kindText then
		return parseHeader(state, kindText, trim(name));
	end
	if not state.current then
		fail('Start with an element, for example Group "Name".')
	end
	local path, value = line:match('^([%a_][%w_%.]*)%s*=%s*(.*)$');
	if path then
		local current = state.current;
		return assign(state, current.data, current.defaults, path, value, current);
	end
	return parseChild(state, line);
end

local function verify(state, written, applied, path)
	for key, value in pairs(written) do
		local result, keyPath = applied[key], path .. tostring(key);
		if ( type(value) == 'table' ) then
			verify(state, value, type(result) == 'table' and result or {}, keyPath .. '.')
		elseif not isEqual(value, result) then
			state.lineID = state.lines[written] and state.lines[written][key] or state.lineID;
			fail('%s does not accept "%s".', keyPath, formatValue(value))
		end
	end
end

local function compile(state, text)
	for line in ( text .. '\n' ):gmatch('(.-)\r?\n') do
		state.lineID = state.lineID + 1;
		line = trim(line);
		if ( line ~= '' and line:sub(1, 1) ~= COMMENT ) then
			parseLine(state, line)
		end
	end
	local children = {};
	for name, element in pairs(state.elements) do
		children[name] = env.Interface[element.kind]():Warp(element.data);
		verify(state, element.data, children[name], '')
	end
	return children;
end

---------------------------------------------------------------
-- @brief Compile layout text into layout elements
-- @param text: layout text (string)
-- @return children: layout elements by name (table), nil on error
-- @return message: error message (string)
-- @return lineID: line the error is on (number)
function Text:Compile(text)
	local state = {
		elements = {};
		unique   = {};
		lines    = {};
		lineID   = 0;
		kinds    = getKinds();
		keys     = env.Const.ProxyKeyOptions();
	};
	local ok, result = pcall(compile, state, text or '')
	if ok then
		return result;
	end
	return nil, tostring(result), state.lineID;
end
