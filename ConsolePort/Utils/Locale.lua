local INNER_LOCALE_CAPTURE = 'L%b[]';
local InnerLocaleLookup;

local Locale = select(2, ...):Register('Locale', setmetatable({}, {
	__index = function(_, k)
		return k;
	end;
	__call = function(self, str, ...)
		if not str then return str end
		local text = self[str]
		if select('#', ...) > 0 then text = text:format(...) end
		return (text:gsub(INNER_LOCALE_CAPTURE, InnerLocaleLookup))
	end;
}))

InnerLocaleLookup = GenerateClosure(function(self, str)
	return self(str:sub(3, -2))
end, Locale)