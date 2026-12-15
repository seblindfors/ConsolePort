---------------------------------------------------------------
-- Action pager and extended secure API
---------------------------------------------------------------
-- Unifies action page changing on all secure headers and
-- extends the secure API to get arbitrary action data.
-- The following attributes can be modified to load a different
-- driver, in order to replicate functionality in other addons:
--   Settings/actionPageCondition : macro condition
--   Settings/actionPageResponse  : response to condition

local Pager, _, db = Mixin(CPAPI.EventHandler(ConsolePortPager, {'UPDATE_BONUS_ACTIONBAR'}), CPAPI.SecureEnvironmentMixin), ...;
db:Register('Pager', Pager)
Pager:Execute('headers = newtable()')

local Gamepad = db.Actionbar.Gamepad;
local GAMEPAD_WIDTH  = Gamepad and Gamepad.Width or 0;
local GAMEPAD_FORMS  = Gamepad and Gamepad.Stance.Count or 0;
local GAMEPAD_STANCE = Gamepad and db.Actionbar:GetSlotID(Gamepad.BarOffset + Gamepad.Stance.Bar, 1) or 0;

---------------------------------------------------------------
-- Action page swapper
---------------------------------------------------------------
Pager:RegisterForClicks('AnyUp', 'AnyDown')
Pager:WrapScript(Pager, 'PreClick', (([[
	if down then
		self:SetAttribute('action', tonumber(button) or 1)
		self:SetAttribute('release', nil)
		self:SetAttribute('press', 'actionbar')
	else
		self:SetAttribute('action', 1)
		self:SetAttribute('press', nil)
		self:SetAttribute('release', 'actionbar')
	end
]]):gsub('press', CPAPI.ActionTypePress):gsub('release', CPAPI.ActionTypeRelease)))

---------------------------------------------------------------
-- Action page driver
---------------------------------------------------------------
local TEMPORARY_CONDITIONS = '[vehicleui] 1; [overridebar] 2; [possessbar] 3; [shapeshift] 4; '
function Pager:GetDefaultPageCondition()
	-- NOTE: this macro condition does not assume the correct page from the state driver.
	-- The generic values are used to push an update to the handler, which uses a secure
	-- replica of ActionBarController_UpdateAll to set the actual page attribute.
	local conditionFormat = '[%s] %d; '
	local count, cond = 4, TEMPORARY_CONDITIONS
	for _, macroCondition in ipairs({
		----------------------------------
		'bar:2', 'bar:3', 'bar:4', 'bar:5', 'bar:6',
		'bonusbar:1', 'bonusbar:2', 'bonusbar:3', 'bonusbar:4', 'bonusbar:5'
		----------------------------------
	}) do
		count = count + 1
		cond = cond .. conditionFormat:format(macroCondition, count)
	end
	-- append the list for the default bar (1) when none of the conditions apply.
	cond = cond .. (count + 1)
	----------------------------------
	return cond
end

-- Replica of ActionBarController_UpdateAll (FrameXML\ActionBarController.lua)
local DEFAULT_PAGE_RESPONSE = ([[
	if HasVehicleActionBar and HasVehicleActionBar() then
		newstate = GetVehicleBarIndex()
	elseif HasOverrideActionBar and HasOverrideActionBar() then
		newstate = GetOverrideBarIndex()
	elseif HasTempShapeshiftActionBar and HasTempShapeshiftActionBar() then
		newstate = GetTempShapeshiftBarIndex()
	elseif GetBonusBarOffset() > 0 then
		newstate = GetBonusBarOffset() + %s
	else
		newstate = GetActionBarPage()
	end
]]):format(NUM_ACTIONBAR_PAGES);

-- The secure macro state may settle before the separate Has* queries.
local DEFAULT_DRIVER_RESPONSE = [[
	local token = tonumber(newstate)
	if token == 1 and GetVehicleBarIndex then newstate = GetVehicleBarIndex()
	elseif token == 2 and GetOverrideBarIndex then newstate = GetOverrideBarIndex()
	elseif token == 4 and GetTempShapeshiftBarIndex then newstate = GetTempShapeshiftBarIndex()
	else ]] .. DEFAULT_PAGE_RESPONSE .. ' end'

local HEADER_RESPONSE = [[
	self:SetAttribute('actionpage', newstate)
	for i = #headers, 1, -1 do
		local header = headers[i];
		header:SetAttribute('actionpage', newstate)
		local snippet = header:GetAttribute('ActionPageChanged')
		if snippet then
			header:Run(snippet, newstate)
		end
	end
	self:CallMethod('OnActionPageChanged', newstate)
]];

function Pager:GetDefaultPageResponse()
	return DEFAULT_PAGE_RESPONSE;
end

function Pager:GetHeaderResponse()
	return HEADER_RESPONSE;
end

function Pager:SetConditionAndResponse(condition, response)
	self:SetAttribute('_onstate-actionpage', response)
	RegisterStateDriver(self, 'actionpage', condition)
end

function Pager:GetPageCondition()
	return db('actionPageCondition') or self:GetDefaultPageCondition()
end

function Pager:GetPageResponse()
	local custom = db('actionPageResponse')
	if custom then return custom end
	if CPAPI.IsModernVersion and not db('actionPageCondition') then return DEFAULT_DRIVER_RESPONSE end
	return self:GetDefaultPageResponse()
end

-- Header setup runs in ordinary Lua. The secure environment supplies these
-- names directly, while current clients expose their public versions on C_ActionBar.
local function temporaryIndex(token)
	local bar = C_ActionBar
	local vehicle = bar and bar.GetVehicleBarIndex or GetVehicleBarIndex
	local override = bar and bar.GetOverrideBarIndex or GetOverrideBarIndex
	local shape = bar and bar.GetTempShapeshiftBarIndex or GetTempShapeshiftBarIndex
	if token == 1 and vehicle then return vehicle() end
	if token == 2 and override then return override() end
	if token == 4 and shape then return shape() end

	local hasVehicle = bar and bar.HasVehicleActionBar or HasVehicleActionBar
	local hasOverride = bar and bar.HasOverrideActionBar or HasOverrideActionBar
	local hasShape = bar and bar.HasTempShapeshiftActionBar or HasTempShapeshiftActionBar
	if vehicle and hasVehicle and hasVehicle() then return vehicle() end
	if override and hasOverride and hasOverride() then return override() end
	if shape and hasShape and hasShape() then return shape() end
end

function Pager:GetTemporaryPage()
	local token
	if CPAPI.IsModernVersion then
		token = tonumber((SecureCmdOptionParse(TEMPORARY_CONDITIONS .. '0')))
	end
	local page = temporaryIndex(token)
	if page then return page end
	if IsPossessBarVisible and IsPossessBarVisible() and C_ActionBar and C_ActionBar.GetBonusBarIndex then
		return C_ActionBar.GetBonusBarIndex()
	end
end

function Pager:GetCurrentPage()
	local token = tonumber(SecureCmdOptionParse(self:GetPageCondition())) or 1
	local response = self:GetPageResponse()
	if response == DEFAULT_DRIVER_RESPONSE then
		local page = temporaryIndex(token)
		if page then return page end
		local bar = C_ActionBar
		local getBonus = bar and bar.GetBonusBarOffset or GetBonusBarOffset
		local getPage = bar and bar.GetActionBarPage or GetActionBarPage
		local bonus = getBonus()
		if bonus > 0 then return bonus + NUM_ACTIONBAR_PAGES end
		return getPage()
	end
	return loadstring(format('local newstate = %d; %s; return newstate;', token, response))()
end

function Pager:OnDataLoaded()
	local driver, response = self:GetPageCondition(), self:GetPageResponse()
	response = response .. self:GetHeaderResponse()
	self:SetConditionAndResponse(driver, response)
	if Gamepad then
		self:SetAttribute('gamepadpagedfirst', db.Actionbar:GetSlotID(db.Actionbar:GetGamepadPagedBar(), 1))
	end
	return CPAPI.KeepMeForLater;
end

db:RegisterSafeCallback('Settings/actionPageCondition', Pager.OnDataLoaded, Pager)
db:RegisterSafeCallback('Settings/actionPageResponse', Pager.OnDataLoaded, Pager)

---------------------------------------------------------------
-- Spell headers
---------------------------------------------------------------
-- Headers registered with the pager receive continuous action
-- page updates, and a pager upvalue in their restricted
-- environment to access the extended action API, e.g.
-- pager::IsHelpfulAction(action):
--  GetActionID        : correct ID for an action slot
--  GetActionInfo      : information about an action slot
--  GetSpellID         : spell ID for an action slot
--  GetActionSpellInfo : spell information about an action slot
--  IsHarmfulAction    : check if the action slot is harmful
--  IsHelpfulAction    : check if the action slot is helpful
---------------------------------------------------------------
Pager.Env = {
	GetActionID = ([[
		local id = ...
		if id then
			local page = self:GetAttribute('actionpage') or 1
			local btns = %d
			if id >= 1 and id <= btns then
				return ( ( page - 1 ) * btns ) + id
			end
			local gpFirst = self:GetAttribute('gamepadpagedfirst') or 0
			if gpFirst > 0 and id >= gpFirst and id < gpFirst + %d then
				local bonus = page - %d
				if bonus >= 1 and bonus <= %d then
					return %d + ( ( bonus - 1 ) * %d ) + ( id - gpFirst )
				elseif bonus > %d then
					return ( ( page - 1 ) * btns ) + ( id - gpFirst ) + 1
				end
			end
			return id
		end
	]]):format(NUM_ACTIONBAR_BUTTONS, GAMEPAD_WIDTH, NUM_ACTIONBAR_PAGES, GAMEPAD_FORMS, GAMEPAD_STANCE, GAMEPAD_WIDTH, GAMEPAD_FORMS);
	GetActionInfo = [[
		local id = self::GetActionID(...)
		if id then
			return GetActionInfo(id)
		end
	]];
	GetSpellID = [[
		local actionType, spellID, subType = self::GetActionInfo(...)
		if actionType == 'spell' and subType == 'spell' then
			return spellID
		end
	]];
	GetActionSpellInfo = [[
		local spellID = self::GetSpellID(...)
		if spellID then
			return FindSpellBookSlotBySpellID(spellID)
		end
	]];
	IsHarmfulAction = [[
		local type, id, subType = self::GetActionInfo(...)
		if ( type == 'spell' and subType == 'spell' and id and id ~= 0 ) then
			if FindSpellBookSlotBySpellID(id) then
				return ]]..(function()
					if CPAPI.IsModernVersion then
						return ('IsSpellHarmful(id, %d)'):format(Enum.SpellBookSpellBank.Player)
					end
					return 'IsSpellHarmful(id)'
				end)()..[[;
			end
		elseif ( type == 'item' and id ) then
			return IsHarmfulItem(id)
		end
	]];
	IsHelpfulAction = [[
		local type, id, subType = self::GetActionInfo(...)
		if ( type == 'spell' and subType == 'spell' and id and id ~= 0 ) then
			if FindSpellBookSlotBySpellID(id) then
				return ]]..(function()
					if CPAPI.IsModernVersion then
						return ('IsSpellHelpful(id, %d)'):format(Enum.SpellBookSpellBank.Player)
					end
					return 'IsSpellHelpful(id)'
				end)()..[[;
			end
		elseif ( type == 'item' and id ) then
			return IsHelpfulItem(id)
		end
	]];
}

Pager:CreateEnvironment(Pager.Env)

function Pager:RegisterHeader(header)
	assert(not InCombatLockdown(), 'Header cannot be registered in combat.')
	header:SetAttribute('actionpage', self:GetCurrentPage())
	header:SetFrameRef('pager', self)
	header:Execute('pager = self:GetFrameRef("pager")')
	self:SetFrameRef('header', header)
	self:Execute('headers[#headers + 1] = self:GetFrameRef("header")')
	return header
end

---------------------------------------------------------------
-- Cache information dispatch
---------------------------------------------------------------
function Pager:UPDATE_BONUS_ACTIONBAR()
	for i = 1, GetNumShapeshiftForms() do
		local _, isActive, _, spellID = GetShapeshiftFormInfo(i);
		if isActive then
			return db:TriggerEvent('OnUpdateShapeshiftForm', spellID, GetBonusBarIndex(), i)
		end
	end
	return db:TriggerEvent('OnUpdateShapeshiftForm', nil)
end

function Pager:OnActionPageChanged(newstate)
	db:TriggerEvent('OnActionPageChanged', newstate)
end
-- Vehicle-only chords must choose from the current page at the input edge.
-- Slot occupancy can change while the trigger is held, including in combat.
local vehicleAimButtons = {}
local aimSlotPreClick = [[
	local page
	if HasVehicleActionBar() or SecureCmdOptionParse('[vehicleui] 1') then page = GetVehicleBarIndex()
	elseif HasOverrideActionBar() or SecureCmdOptionParse('[@vehicle,exists,overridebar] 1') then page = GetOverrideBarIndex() end
	local action = page and page > 0 and ((page - 1) * 12 + self:GetAttribute('vehicleSlot'))
	if down then
		local occupied = action and HasAction(action)
		self:SetAttribute('action', occupied and action or nil)
		self:SetAttribute('type', occupied and 'action' or nil)
		self:SetAttribute('aimEmpty', action and not occupied)
	elseif self:GetAttribute('action') ~= action then
		self:SetAttribute('type', nil)
	end
]]
local function vehicleAimPostClick(self, _, down)
	if down and self:GetAttribute('aimEmpty') then
		-- Exactly the operation used by Blizzard's native aim-step binding.
		self.aimStep(0.1)
		CPAPI.JournalEvent('vehicle', 'aim step requested', self:GetAttribute('vehicleSlot'))
	end
end

local function configureVehicleAim()
	if not (VehicleAimIncrement and VehicleAimDecrement) then return end
	local modifier = db.Gamepad:GetActiveModifier('PADLTRIGGER')
	for slot = 11, 12 do
		local button = vehicleAimButtons[slot]
		if not button then
			button = CreateFrame('Button', 'ConsolePortVehicleAimSlot'..slot, UIParent, 'SecureActionButtonTemplate,SecureHandlerStateTemplate')
			vehicleAimButtons[slot] = button
			button.aimStep = slot == 11 and VehicleAimIncrement or VehicleAimDecrement
			button:EnableMouse(false)
			button:RegisterForClicks('AnyDown', 'AnyUp')
			button:SetAttribute('vehicleSlot', slot)
			button:SetFrameRef('layers', db.Layers)
			button:WrapScript(button, 'PreClick', aimSlotPreClick)
			button:SetScript('PostClick', vehicleAimPostClick)
			button:SetAttribute('RefreshAimChord', [[
				local layers = self:GetFrameRef('layers')
				local previous = self:GetAttribute('claimed')
				local key = self:GetAttribute('state-vehicleaim') == 'active' and self:GetAttribute('chord')
				if previous ~= key then
					if previous then
						layers:RunAttribute('Release', self:GetName(), previous)
						self:SetAttribute('type', nil)
						self:SetAttribute('aimEmpty', nil)
					end
					if key then layers:RunAttribute('Claim', self:GetName(), 'OVERRIDE', key, 'click', self:GetName(), 'LeftButton') end
					self:SetAttribute('claimed', key or nil)
				end
			]])
			button:SetAttribute('_onstate-vehicleaim', [[self:RunAttribute('RefreshAimChord')]])
			RegisterStateDriver(button,'vehicleaim','[vehicleui][@vehicle,exists,overridebar] active; inactive')
		end
		local key = modifier and modifier:upper()..(slot == 11 and '-PAD3' or '-PAD4')
		if button:GetAttribute('chord') ~= key then
			button:SetAttribute('chord', key)
			button:Execute([[self:RunAttribute('RefreshAimChord')]])
		end
	end
end
db:RegisterSafeCallback('OnDataLoaded', configureVehicleAim)
db:RegisterSafeCallback('OnNewBindings', configureVehicleAim)
