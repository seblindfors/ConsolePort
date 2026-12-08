if not CPAPI.IsCamelotVersion then return end;
---------------------------------------------------------------
-- Gamepad action storage provider (Forever)
---------------------------------------------------------------
-- Binding names and click targets for the gamepad slot range,
-- so a gamepad bar slot can be bound like ACTIONBUTTON1.

local an, db = ...;
local ActionBarAPI = db.Actionbar;
local gp = ActionBarAPI.Gamepad;
local BINDING_MATCH = gp.Format:gsub('%%d', '(%%d+)');
local Buttons = {};

-- A page is fired through its owner: its own buttons are off
-- while a rule points at it.
local WIRING_SLOT    = 'wiringslot';
local WIRING_RESOLVE = ([[
	local slot = self:GetAttribute(%q)
	self:SetAttribute('action', control::GetActionID(slot))
]]):format(WIRING_SLOT);

local function UpdatePaging(button, barID)
	button:SetAttribute(CPAPI.ActionTypePress, not db.Wiring:IsPage(barID) and 'action' or nil)
end

local function CreateActionSlotHandler(bar, index)
	local barID  = gp.BarOffset + bar;
	local button = CreateFrame('Button', gp.Widget:format(bar, index), _G[an], 'SecureActionButtonTemplate');
	button:RegisterForClicks('AnyDown')
	button:SetAttribute(WIRING_SLOT, ActionBarAPI:GetSlotID(barID, index))
	db.Pager:Hook(button, 'PreClick', WIRING_RESOLVE)
	UpdatePaging(button, barID)
	return button;
end

db:RegisterSafeCallback('OnNewBindings', function(_, bindings)
	for _, set in pairs(bindings) do
		for _, binding in pairs(set) do
			local bar, index = binding:match(BINDING_MATCH)
			if bar and index then
				bar, index = tonumber(bar), tonumber(index);
				local slot = ActionBarAPI:GetSlotID(gp.BarOffset + bar, index);
				if not Buttons[slot] then
					Buttons[slot] = CreateActionSlotHandler(bar, index);
				end
			end
		end
	end
end, Buttons)

db:RegisterSafeCallback('OnBarWiringChanged', function()
	for slot, button in pairs(Buttons) do
		UpdatePaging(button, ActionBarAPI:GetFormattedIDs(slot))
	end
end, Buttons)

---------------------------------------------------------------
do -- Set up the action bar API to use the gamepad slots
---------------------------------------------------------------
	local bindPrefix = CPAPI.BindingPrefix;
	local bindName   = db.Locale['Gamepad Bar %d Button %d'];
	local quickName  = db.Locale['Quick Bar %d Button %d'];

	for _, bar in ipairs(gp.Order) do
		local barID = gp.BarOffset + bar;
		ActionBarAPI.Action[tostring(barID)] = gp.Format:format(bar, 0):gsub('Slot0', 'Slot%%d');
		ActionBarAPI.Widget[tostring(barID)] = gp.Widget:format(bar, 0):gsub('Slot0', 'Slot%%d');
		for index = 1, ActionBarAPI:GetBarWidth(barID) do
			local binding = gp.Format:format(bar, index);
			ActionBarAPI.Binding[binding] = ActionBarAPI:GetSlotID(barID, index);
			_G[bindPrefix:format(binding)] = ActionBarAPI:IsQuickBar(barID)
				and quickName:format(bar - gp.Quick.Bar + 1, index)
				or  bindName:format(bar, index);
		end
	end
end
