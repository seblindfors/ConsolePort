local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
local PAGE, SLOT = 'Page', 'Slot';
---------------------------------------------------------------

local GetBindingKey, GetBindingText = GetBindingKey, GetBindingText;

---------------------------------------------------------------
local Slot = CreateFromMixins(env.SlotButton)
---------------------------------------------------------------

function Slot:OnLoad()
	env.SlotButton.OnLoad(self)
	self.HotKey:SetWidth(self:GetWidth())
	self:SetAttribute(CPAPI.SkipHotkeyRender, true)
end

function Slot:OnRelease()
	env:UndockContext(self)
	self:ClearStates()
	env.Manager:ReleaseSlotOverrides(self:GetParent(), self:GetName())
end

function Slot:SetProps(id, states)
	self.id     = id;
	self.states = states;
	self.overrideKey = nil
end

function Slot:OnNewBindings()
	for state in pairs(self.states) do
		local page = tonumber(state) or 1;
		local actionID = db.Actionbar:GetSlotID(page, self.id);
		self:SetState(state, self:SetActionBinding(state, actionID))
	end
end

function Slot:ShouldOverrideActionBarBinding(_, actionID)
	return true;
end

function Slot:GetOverrideBinding(state, actionID)
	local binding = db('Actionbar/Action/'..actionID)
	-- TODO: this isn't perfect, as the custom flyout only works for one binding.
	local context = binding and C_KeyBindings and C_KeyBindings.GetBindingContextForAction(binding)
	local keys = binding and {GetBindingKey(binding, false, context)} or {}
	local controllerKey
	for _, key in ipairs(keys) do
		if IsBindingForGamePad(key) then controllerKey = key; break end
	end
	self:SetAttribute(CPAPI.UseCustomFlyout, controllerKey)
	if state == 'override' and CPAPI.IsRetailVersion then
		local direct = CPAPI.VehicleAbilityKeys[self.id]
		if direct then
			local retained = {direct}
			for _, key in ipairs(keys) do
				if not IsBindingForGamePad(key) then retained[#retained+1] = key
				elseif key:find('-',1,true) then
					local reserved = false
					for _, chord in ipairs(CPAPI.VehicleAbilityKeys) do
						if chord == key then reserved = true; break end
					end
					if not reserved then retained[#retained+1] = key end
				end
			end
			keys, controllerKey = retained, direct
			self:SetAttribute(CPAPI.UseCustomFlyout, direct)
		end
	end
	if state == 'override' then self.overrideKey = controllerKey or keys[1] end
	return unpack(keys)
end

function Slot:GetHotkey()
	if self:GetAttribute('state') == 'override' then
		return self.overrideKey and ((db.Hotkeys and db.Hotkeys:GetButtonSlugForChord(self.overrideKey)) or GetBindingText(self.overrideKey, 1))
	end
	local actionID = self:GetAttribute('action')
	if not actionID then return end;
	local binding = db('Actionbar/Action/'..actionID)
	local key = binding and (db.Gamepad:GetBindingKey(binding) or GetBindingKey(binding))
	local text = key and GetBindingText(key, 1)
	return text;
end

---------------------------------------------------------------
CPActionPage = CreateFromMixins(CPActionBar, ResizeLayoutMixin, GridLayoutFrameMixin, env.MovableWidgetMixin);
---------------------------------------------------------------

function CPActionPage:OnLoad()
	CPActionBar.OnLoad(self)
	self.buttons = {};
	self.states  = {};

	env:RegisterCallback('OnNewBindings', self.OnNewBindings, self)
	env:RegisterCallback('OnConfigChanged', self.OnConfigChanged, self)
	env:RegisterCallback('OnMasqueLoaded', self.OnMasqueLoaded, self)

	self:RegisterPageResponse([[
		local page = ...;
		local state = self:GetAttribute('state');
		if ( state ~= 'dynamic' ) then
			if ( state == 'override' ) then
				if HasVehicleActionBar and HasVehicleActionBar() then
					page = GetVehicleBarIndex()
				elseif HasOverrideActionBar and HasOverrideActionBar() then
					page = GetOverrideBarIndex()
				elseif HasTempShapeshiftActionBar and HasTempShapeshiftActionBar() then
					page = GetTempShapeshiftBarIndex()
				end
			elseif ( tonumber(state) ) then
				page = tonumber(state)
			end
		end
		self:ChildUpdate('actionpage', page)
	]])

	if env.MSQ then
		self:OnMasqueLoaded(env.MSQ)
	end
end

function CPActionPage:UpdateSlots()
	self:OnRelease()

	local props = self.props;
	for i = 1, props.slots do
		local id = props.offset + (i-1);
		local slot = env:Acquire(SLOT, env.MakeID('%s_Slot%s', self:GetName(), i), i, self)
		slot:Show()
		slot:ClearAllPoints()
		slot:SetProps(id, self.states)
		slot.layoutIndex = i;
		self.buttons[i] = slot;
		if self.msqGroup then
			slot:AddToMasque(self.msqGroup)
		end
	end

	local isHorizontal, reverse = props.orientation == 'HORIZONTAL', props.reverse;

	self.stride                 = props.stride;
	self.isHorizontal           = isHorizontal;
	self.childXPadding          = props.paddingX;
	self.childYPadding          = props.paddingY;
	self.layoutFramesGoingUp    = reverse;
	self.layoutFramesGoingRight = not reverse;

	self:Layout()
end

function CPActionPage:ShouldUpdateLayout()
	-- :Layout() is manually invoked when updating slots instead of OnShow,
	-- so we don't insecurely update the layout in combat. Since we may update
	-- the layout while hidden, return true to force a layout update.
	return true;
end

function CPActionPage:OnRelease()
	self:UnregisterVisibilityDriver()
	env.Manager:UnregisterOverrides(self)
	wipe(self.buttons)
	env:Map(SLOT, nil, function(slot)
		if ( slot:GetParent() == self ) then
			env:Release(slot)
		end
	end)
end

local exitIndicator
local function anchorVehicleExit(page, props)
	if not CPAPI.IsModernVersion or props and props.page ~= 'override' then return end
	if not (CanExitVehicle and VehicleExit or CPAPI.RequestTaxiStop) then
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('transport','unsupported','exit APIs') end
		return
	end
	if not exitIndicator then
		local frame = CreateFrame('Button', 'ConsolePortVehicleExitIndicator', UIParent, 'SecureActionButtonTemplate,SecureHandlerStateTemplate')
		exitIndicator = frame
		frame:SetSize(34,34)
		frame:SetClampedToScreen(true)
		local icon = frame:CreateTexture(nil,'ARTWORK')
		icon:SetAllPoints()
		icon:SetTexture([[Interface\Vehicles\UI-Vehicles-Button-Exit-Up]])
		local key = frame:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
		key:SetPoint('BOTTOM',frame,'BOTTOM',0,-3)
		key:SetText(db.Hotkeys:GetButtonSlugForChord('PADDDOWN') or GetBindingText('PADDDOWN',1))
		frame:SetFrameRef('layers',db.Layers)
		frame:RegisterForClicks('LeftButtonDown','LeftButtonUp')
		frame:SetScript('PostClick',function(self,button,down)
			if not down and self:GetAttribute('taxi') and CPAPI.RequestTaxiStop then CPAPI.RequestTaxiStop() end
		end)
		frame:EnableMouse(true)
		frame:SetScript('OnEnter',function(self)
			GameTooltip:SetOwner(self,'ANCHOR_RIGHT')
			local taxi=self:GetAttribute('taxi')
			GameTooltip:SetText(taxi and TAXI_CANCEL or LEAVE_VEHICLE)
			if taxi and TAXI_CANCEL_DESCRIPTION then GameTooltip:AddLine(TAXI_CANCEL_DESCRIPTION,1,.82,0,true) end
			GameTooltip:Show()
		end)
		frame:SetScript('OnLeave',GameTooltip_Hide)
		frame:SetAttribute('RefreshExit', [[
			local layers = self:GetFrameRef('layers')
			local taxi=self:GetAttribute('taxi')
			local vehicle=not taxi and self:GetAttribute('state-exit') == 'active'
			self:SetAttribute('type1',vehicle and 'leavevehicle' or nil)
			if taxi then
				layers:RunAttribute('Claim',self:GetName(),'NAV','PADDDOWN','click',self:GetName(),'LeftButton')
				self:Show()
			elseif vehicle then
				layers:RunAttribute('Claim', self:GetName(), 'OVERRIDE', 'PADDDOWN', 'binding', 'VEHICLEEXIT')
				self:Show()
			else
				layers:RunAttribute('Release', self:GetName(), 'PADDDOWN')
				self:Hide()
			end
		]])
		frame:SetAttribute('_onstate-exit', [[self:RunAttribute('RefreshExit')]])
		frame:Hide()
		if CanExitVehicle and VehicleExit then RegisterStateDriver(frame,'exit','[canexitvehicle] active; inactive') end
		local function readExit()
			local expected=CPAPI.RequestTaxiStop and UnitOnTaxi('player') and 'taxi' or CanExitVehicle and CanExitVehicle() and 'vehicle' or 'idle'
			local actual=frame:IsShown() and (frame:GetAttribute('taxi') and 'taxi' or 'vehicle') or 'idle'
			local binding=CPAPI.Scrub(GetBindingAction('PADDDOWN',true))
			local route=binding=='VEHICLEEXIT' and 'vehicle' or binding=='CLICK ConsolePortVehicleExitIndicator:LeftButton' and 'taxi' or 'other'
			return expected,actual,route
		end
		local function refreshTaxi(_,event,unit)
			if (event=='UNIT_ENTERED_VEHICLE' or event=='UNIT_EXITED_VEHICLE') and unit~='player' then return end
			local taxi=CPAPI.RequestTaxiStop and UnitOnTaxi('player') and true or nil
			if not taxi and CPAPI.ObserveTaxiEnd then CPAPI.ObserveTaxiEnd() end
			if not InCombatLockdown() and frame:GetAttribute('taxi')~=taxi then
				frame:SetAttribute('taxi',taxi)
				frame:Execute([[self:RunAttribute('RefreshExit')]])
			end
			if not frame.checkQueued and CPAPI.JournalCheckpoint then
				frame.checkQueued=true
				RunNextFrame(function()
					frame.checkQueued=nil
					local expected,actual,route=readExit()
					local phase=expected~=actual and 'mismatch' or expected=='idle' and 'inactive' or route==expected and 'binding observed' or 'other owner'
					if phase=='mismatch' and not frame.exitReadback and C_Timer and C_Timer.After then
						frame.exitReadback=true
						C_Timer.After(.25,function()
							frame.exitReadback=nil
							local desired,shown,owner=readExit()
							local current=desired==expected and (shown~=desired and 'mismatch' or 'visibility observed') or 'state changed'
							CPAPI.JournalCheckpoint('transportReadback',current,desired,shown,owner..' / '..(frame:GetAttribute('state-exit') or 'unset'))
						end)
					end
					if expected~=frame.lastExpected or actual~=frame.lastActual or route~=frame.lastRoute then
						if expected~='idle' or frame.lastExpected~='idle' then CPAPI.JournalCheckpoint('transport',phase,expected,actual,route) end
						if frame.lastExpected=='vehicle' and expected=='idle' and UnitInVehicle then
							local seated=CPAPI.Scrub(UnitInVehicle('player'))
							CPAPI.JournalCheckpoint('vehicleExit',seated==false and 'exit observed' or 'exit unverified','vehicle left',seated,route)
						end
						frame.lastExpected,frame.lastActual,frame.lastRoute=expected,actual,route
					end
				end)
			end
		end
		-- State snippets receive newstate from the driver; use the stored state for a taxi-only refresh.
		frame:SetScript('OnEvent',refreshTaxi)
		CPAPI.RegisterFrameForEvents(frame,{'PLAYER_CONTROL_LOST','PLAYER_CONTROL_GAINED','PLAYER_ENTERING_WORLD','PLAYER_REGEN_ENABLED',
			'PLAYER_MOUNT_DISPLAY_CHANGED','UNIT_ENTERED_VEHICLE','UNIT_EXITED_VEHICLE','VEHICLE_UPDATE','UPDATE_BONUS_ACTIONBAR'})
		refreshTaxi()
	end
	env:DockContext(exitIndicator, 1)
end

if CPAPI.IsModernVersion then
	env:RegisterSafeCallback('OnDataLoaded',function() anchorVehicleExit() end)
end

function CPActionPage:SetProps(props)
	self:SetDynamicProps(props)
	anchorVehicleExit(self, props)
	self:OnDriverChanged()
	self:UpdateSlots()
	self:OnConfigChanged(env.Button:GetConfig())
	CPActionBar.OnDriverChanged(self)
	CPActionBar.OnHierarchyChanged(self)
	if props.page == 'override' then
		for _, slot in ipairs(self.buttons) do env:DockContext(slot, 10+slot.id) end
	end
end

function CPActionPage:OnPropsUpdated()
	self:SetProps(self.props)
	self:OnNewBindings()
	env.Manager:UpdateOverrides()
end

function CPActionPage:OnDriverChanged()
	local driver = env.ConvertDriver(self.props.page);
	wipe(self.states)
	for response, condition in env.MapDriver(driver) do
		self.states[response] = condition or false;
	end
	self:RegisterModifierDriver(driver, [[
		self:SetAttribute('state', newstate)
		control:ChildUpdate('state', newstate)
	]])
end

function CPActionPage:OnNewBindings()
	if not self.buttons[1] then return end
	for _, slot in ipairs(self.buttons) do
		slot:OnNewBindings()
	end
	self:RunDriver('modifier')
	self:RunAttribute(env.Attributes.OnPage, self:GetAttribute('actionpage'))
	self:OnConfigChanged(env.Button:GetConfig())
end

function CPActionPage:OnConfigChanged(generic)
	local config = CopyTable(generic)
	config.showGrid = self.props.showGrid;
	config.flyoutDirection = self.props.flyoutDirection;
	config.hideElements.hotkey = not self.props.hotkeys and not ((CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and self.props.page=='override');
	for _, slot in ipairs(self.buttons) do
		slot:UpdateConfig(config)
		slot:SetAttribute('checkmouseovercast', config.mouseoverCast)
	end
end

function CPActionPage:OnMasqueLoaded(msq)
	local groupID = ('%s: %s'):format(YELLOW_FONT_COLOR:WrapTextInColorCode(PAGE), self.id)
	self.msqGroup = msq:Group('ConsolePort', groupID)
	for _, button in pairs(self.buttons) do
		button:AddToMasque(self.msqGroup)
	end
end

---------------------------------------------------------------
-- Action page factory
---------------------------------------------------------------
env:AddFactory(PAGE, function(id)
	local frame = CreateFrame('Frame', env.MakeID('ConsolePortPage%s', id), env.Manager, 'CPActionPage')
	frame.id = id;
	frame:OnLoad()
	return frame;
end, env.Interface.Page)

env:AddFactory(SLOT, function(id, slotID, parent)
	local slot = Mixin(env.LAB:CreateButton(slotID, id, parent), Slot)
	slot:OnLoad()
	return slot;
end)
