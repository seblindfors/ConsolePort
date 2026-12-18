local DP, env, db, _, L = 1, CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local CONTENT_WIDTH = 460;
local LAYOUT_FRAME_WIDTH = 330;
local Gamepad = db.Gamepad;

local function ModifyListSetting(self)
	self:SetWidth(self:GetParent():GetWidth())
	self.Text:SetPoint('LEFT', 8, 0)
	if self.Input then
		self.Input:SetWidth(min(self.Input:GetWidth(), self:GetWidth() * 0.4))
		self.Input:SetPoint('RIGHT', 4, 0)
	end
	if self.Icon then
		self.Icon:ClearAllPoints()
		self.Icon:SetPoint('RIGHT', 4, 0)
		if self.Slug then
			self.Slug:SetPoint('RIGHT', self.Icon, 'LEFT', -8, 0)
		end
	end

	local normalTexture = self:GetNormalTexture()
	normalTexture:SetPoint('TOPLEFT', -8, 0)
	normalTexture:SetPoint('BOTTOMRIGHT', 8, 0)
	local hiliteTexture = self:GetHighlightTexture()
	hiliteTexture:SetPoint('TOPLEFT', -8, 0)
	hiliteTexture:SetPoint('BOTTOMRIGHT', 8, 0)
end

---------------------------------------------------------------
local SchemeButton = {};
---------------------------------------------------------------

function SchemeButton:OnLoad()
	self.InnerContent.Selected:SwapAtlas('glues-characterselect-card-glow')
	self.InnerContent.SelectedHighlight:SwapAtlas('glues-characterselect-card-glow')
end

function SchemeButton:OnEnter()
	CPCardSmallMixin.OnEnter(self)
	env:TriggerEvent('Controls.ShowInformation', true, self.row, self.col)
end

function SchemeButton:OnLeave()
	CPCardSmallMixin.OnLeave(self)
	env:TriggerEvent('Controls.ShowInformation', false, self.row, self.col)
end

function SchemeButton:SetData(data, row, col)
	Mixin(self, data)
	self.row, self.col = row, col;
	self.Text:SetText(data.text)
end

---------------------------------------------------------------
local SchemeSelect = CreateFromMixins(SchemeButton);
---------------------------------------------------------------

function SchemeSelect:SetData(data, row, col)
	SchemeButton.SetData(self, data, row, col)
	self.init = self.init or nop;
	self:OnShow()
end

function SchemeSelect:OnShow()
	self:init(self:Update())
	if self.subscribe then
		for _, event in ipairs(self.subscribe) do
			db:RegisterCallback(event, self.Update, self)
		end
	end
end

function SchemeSelect:OnHide()
	if self.subscribe then
		for _, event in ipairs(self.subscribe) do
			db:UnregisterCallback(event, self)
		end
	end
	if self.textures then
		for texture in pairs(self.textures) do
			self.txPool:Release(texture);
		end
		self.textures = nil;
	end
end

function SchemeSelect:OnClick()
	self:execute()
end

function SchemeSelect:Update()
	local state = self.predicate()
	self:SetChecked(state)
	return state;
end

function SchemeSelect:AcquireTexture()
	self.textures = self.textures or {};
	local texture = self.txPool:Acquire();
	self.textures[texture] = true;
	texture:SetParent(self)
	texture:SetDrawLayer('ARTWORK', 1)
	texture:SetDesaturated(false)
	texture:SetTexCoord(0, 1, 0, 1)
	texture:SetAlpha(1)
	texture:Show()
	return texture;
end

function SchemeSelect:GetDevice()
	return Gamepad.Active;
end

---------------------------------------------------------------
local ControlsReport = {
---------------------------------------------------------------
	State = {
		Default = 'common-icon-forwardarrow';
		Failure = 'common-icon-redx';
		Success = 'common-icon-checkmark';
		Warning = 'common-icon-checkmark-yellow';
	};
};

function ControlsReport:OnLoad()
	self.BG:SetPoint('LEFT', 50, 0)
	for i, label in ipairs({
		L'Sensors';
		L'Buttons';
		L'Interference';
	}) do
		self.Reports[i].Text:SetText(label)
	end
end

function ControlsReport:SetData(reports)
	if not reports then
		return self.Status:SetAtlas(self.State.Default);
	end

	local states, state = self.State;
	local function GetReportState(report)
		if not report.success then
			return states.Failure;
		elseif report.warning then
			return states.Warning;
		end
		return states.Success;
	end

	local function UpdateFinalReportState(rstate)
		if rstate == states.Failure then
			state = states.Failure;
		elseif rstate == states.Warning
		and state ~= states.Failure then
			state = states.Warning;
		elseif rstate == states.Success
		and state ~= states.Failure
		and state ~= states.Warning then
			state = states.Success;
		end
	end

	CPAPI.Log('Device test concluded.')
	local validationState = states.Success;
	for i, report in ipairs(reports) do
		local reportState = GetReportState(report)
		UpdateFinalReportState(reportState)
		self.Reports[i].Status:SetAtlas(reportState)
		if #report.errors > 0 then
			validationState = states.Failure;
		end
		if report.message then
			CPAPI.Log(report.message)
		end
	end

	self.Validation.Status:SetAtlas(validationState);
	self.Status:SetAtlas(state);
end

---------------------------------------------------------------
local ControlsTest = CreateFromMixins(SchemeButton, env.ControlsTest);
---------------------------------------------------------------

function ControlsTest:OnLoad()
	SchemeButton.OnLoad(self)
	env.ControlsTest.OnLoad(self)
	CPAPI.SpecializeOnce(self.Report, ControlsReport)
	self.InnerContent:SetScale(0.5)
	-- For the interface cursor, set the anchor to the bottom right
	-- so it doesn't get in the way of the test feedback.
	self.customCursorAnchor = { 'CENTER', self, 'BOTTOMRIGHT', -24, 24 };
	self:ToggleReport(true)
	self.Text:Hide()
end

function ControlsTest:OnClick()
	self:SetChecked(false)
	self:ToggleReport(false)
	self:StartOrProgressTest()
end

function ControlsTest:OnSuiteCompleted(reports)
	self:ToggleReport(true, reports)
end

function ControlsTest:ToggleReport(enabled, reports)
	self.Report:SetShown(enabled)
	self.Report:SetData(reports)
end

---------------------------------------------------------------
local TrialButton = CreateFromMixins(SchemeSelect);
---------------------------------------------------------------

function TrialButton:OnLoad()
	SchemeSelect.OnLoad(self)
end

function TrialButton:OnHide()
	SchemeSelect.OnHide(self)
	self:ToggleObserver(false)
	self:ToggleActive(false)
end

function TrialButton:OnEnter()
	SchemeSelect.OnEnter(self)
	self:ToggleObserver(true)
end

function TrialButton:OnLeave()
	SchemeSelect.OnLeave(self)
	self:ToggleObserver(false)
	self:ToggleActive(false)
end

function TrialButton:ToggleObserver(enabled)
	self:SetIgnoreParentAlpha(enabled)
	self:SetPropagateKeyboardInput(enabled)
	self:EnableGamePadStick(enabled)
	self:SetScript('OnGamePadStick', enabled and self.OnGamePadStick or nil)
end

function TrialButton:ToggleActive(active)
	self.isActive = active;
	db.Alpha.FadeOut(self, 0.1, self:GetAlpha(), active and 0.5 or 1)
	db.Alpha.FadeOut(env.Frame, 0.1, env.Frame:GetAlpha(), active and 0.05 or 1)
	if active then
		self.backup = self.enable();
		return self:SetChecked(true)
	elseif self.backup then
		self.disable(self.backup)
		self.backup = nil;
	end
	self:Update()
end

function TrialButton:OnGamePadStick(stick, _, _, len)
	if stick ~= self.stick then return end;
	local isActive = len > 0.1;
	if self.isActive == isActive then return end;
	self:ToggleActive(isActive);
end

function TrialButton:Update()
	if self.isActive then return end;
	return SchemeSelect.Update(self)
end

---------------------------------------------------------------
local Cvar = CreateFromMixins(env.Elements.Cvar);
---------------------------------------------------------------

function Cvar:OnAcquire(...)
	env.Elements.Cvar.OnAcquire(self, ...);
	CPAPI.Next(ModifyListSetting, self)
end

---------------------------------------------------------------
local Setting = CreateFromMixins(env.Elements.Setting);
---------------------------------------------------------------

function Setting:OnAcquire(...)
	env.Elements.Setting.OnAcquire(self, ...);
	CPAPI.Next(ModifyListSetting, self)
end

---------------------------------------------------------------
local Binding = CreateFromMixins(env.Elements.Binding);
---------------------------------------------------------------

function Binding:OnAcquire(...)
	env.Elements.Binding.OnAcquire(self, ...);
	CPAPI.Next(ModifyListSetting, self)
end

---------------------------------------------------------------
local InfoContainer = {};
---------------------------------------------------------------

function InfoContainer:OnLoad()
	self.Title = Guide.CreateHeader(self, LAYOUT_FRAME_WIDTH);
	self.Label = Guide.CreateText(self, LAYOUT_FRAME_WIDTH);
	self.Title.layoutIndex = 1;
	self.Label.layoutIndex = 2;
end

function InfoContainer:SetTexts(title, label)
	self.Title:SetText(Guide.CreateInfoMarkup(title))
	self.Label:SetText(CPAPI.FormatLongText(label))
end

function InfoContainer:SetData(data, ref)
	self:SetTexts(data and INFO or CONTROLS_LABEL, data and data.desc or L.CONTROLS_GENERAL_INFO)
	self:UpdatePosition(ref)
end

function InfoContainer:UpdatePosition(ref)
	self:ClearAllPoints()
	self:SetPoint(self.pntAnchor, ref, self.relAnchor, self.xOffset, self.yOffset)
	self:Layout()
end

---------------------------------------------------------------
local OptionsContainer = CreateFromMixins(InfoContainer);
---------------------------------------------------------------

function OptionsContainer:OnLoad()
	InfoContainer.OnLoad(self)
	CPScrollBoxSettingsTree.InitDefault(self.Settings)
end

function OptionsContainer:ToggleSettings(enabled)
	self.Settings:SetShown(enabled)
	self.Label:SetShown(not enabled)
	if not enabled then
		self.Settings:GetDataProvider():Flush()
	end
end

function OptionsContainer:SetData(data, ref, shouldShow)
	-- This means we triggered the OnLeave when moving from the
	-- scheme button to the list of options, so we want to noop.
	if not shouldShow and self.variableRef then return end;

	self:Reset()
	self:SetShown(not not data)
	if not self:IsShown() then return end;

	local desc = data.desc;
	if type(desc) == 'function' then
		desc = desc(self)
	end
	if data.recommend then
		desc = ('%s\n\n%s'):format(desc, Guide.CreateCheckmarkMarkup(RECOMMENDED))
	elseif data.advanced then
		desc = ('%s\n\n%s'):format(desc, Guide.CreateAdvancedMarkup(ADVANCED_LABEL))
	end

	self:ToggleSettings(false)
	self:SetTexts(data.text, desc)
	self:UpdatePosition(ref)
end

function OptionsContainer:SetVariables(variables, ref)
	self:Show()
	self:Reset()
	self:UpdatePosition(ref)
	self:ToggleSettings(true)

	self.variableRef = ref;
	local dataProvider, layoutIndex = self.Settings:GetDataProvider(), 2;
	dataProvider:Flush()

	for i, variable in ipairs(variables) do
		if variable.cvar then
			self:InsertCvar(dataProvider, variable, layoutIndex + i)
		elseif variable.binding then
			self:InsertBinding(dataProvider, variable, layoutIndex + i)
		elseif variable[DP] then
			self:InsertSetting(dataProvider, variable, layoutIndex + i)
		else
			dataProvider:Insert(variable, layoutIndex + i)
		end
	end
	self:Layout()
end

function OptionsContainer:InsertCvar(dataProvider, variable, layoutIndex)
	variable[DP] = (variable[DP] or variable.type()):Set(GetCVar(variable.cvar));
	dataProvider:Insert(Cvar:New({
		varID = variable.cvar;
		field = variable;
		sort  = layoutIndex;
	}))
end

function OptionsContainer:InsertBinding(dataProvider, variable, layoutIndex)
	dataProvider:Insert(Binding:New({
		sort     = layoutIndex;
		binding  = variable.binding;
		readonly = variable.readonly or nop;
		field    = {
			name = variable.name;
			list = KEY_BINDING;
		};
	}))
end

function OptionsContainer:InsertSetting(dataProvider, variable, layoutIndex)
	dataProvider:Insert(Setting:New({
		varID = variable[2];
		field = variable[DP];
		sort  = layoutIndex;
	}))
end

function OptionsContainer:Reset()
	self.variableRef = nil;
end

---------------------------------------------------------------
local SchemeContent = {}; do
---------------------------------------------------------------
	local function HasCVars(cvars, cmp)
		for i, cvar in ipairs(cvars) do
			if db:GetCVar(cvar, cmp[i]) ~= cmp[i] then
				return false;
			end
		end
		return true;
	end

	local function HasVars(vars, cmp)
		for i, varID in ipairs(vars) do
			if db(varID) ~= cmp[i] then
				return false;
			end
		end
		return true;
	end

	local function SetCVars(cvars, values)
		for i, cvar in ipairs(cvars) do
			db:SetCVar(cvar, values[i]);
		end
	end

	local function SetVars(vars, values)
		for i, varID in ipairs(vars) do
			db('Settings/'..varID, values[i]);
		end
	end

	local function AddIconTexture(delta, size, offX, offY, self)
		local texture = self:AcquireTexture();
		texture:SetPoint('CENTER', delta * offX, offY)
		texture:SetSize(size, size)
		return texture;
	end

	local AddLeftIcon  = GenerateClosure(AddIconTexture, -1, 40, 24, 8);
	local AddRightIcon = GenerateClosure(AddIconTexture,  1, 40, 24, 8);

	local function GetModifierCVars()
		return { 'GamePadEmulateShift', 'GamePadEmulateCtrl', 'GamePadEmulateAlt', 'GamePadEmulateTapWindowMs' };
	end

	local HasModifiers = GenerateClosure(HasCVars, GetModifierCVars());
	local SetModifiers = GenerateClosure(SetCVars, GetModifierCVars());

	local LeftHandModifiers = { 'PADLSHOULDER', 'PADLTRIGGER',  'none', 350 };
	local TriggerModifiers  = { 'PADLTRIGGER',  'PADRTRIGGER',  'none', 350 };
	local NewUserModifiers  = { 'PADLTRIGGER',  'PADLSHOULDER', 'none', 350 };

	tinsert(SchemeContent, {
		-- Row 1: Modifiers
		text = L'Modifiers';
		desc = L.CONTROLS_MODIFIERS_DESC;
		type = SchemeSelect;
		{ -- 1.1 Left handed modifiers
			text      = L'Left';
			desc      = L.CONTROLS_MODIFIERS_LEFT;
			recommend = true;
			subscribe = GetModifierCVars();
			predicate = GenerateClosure(HasModifiers, LeftHandModifiers);
			execute   = GenerateClosure(SetModifiers, LeftHandModifiers);
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLSHOULDER');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADLTRIGGER');
			end;
		};
		{ -- 1.2 Trigger modifiers
			text      = L'Triggers';
			desc      = L.CONTROLS_MODIFIERS_TRIGGERS;
			subscribe = GetModifierCVars();
			predicate = GenerateClosure(HasModifiers, TriggerModifiers);
			execute   = GenerateClosure(SetModifiers, TriggerModifiers);
			init = function(self)
				local LT = AddLeftIcon(self);
				Gamepad.SetIconToTexture(LT, 'PADLTRIGGER');

				local RT = AddRightIcon(self);
				Gamepad.SetIconToTexture(RT, 'PADRTRIGGER');
			end;
		};
		{ -- 1.3 Custom modifiers
			text      = CUSTOM;
			desc      = L.CONTROLS_MODIFIERS_CUSTOM;
			advanced  = true;
			subscribe = GetModifierCVars();
			predicate = function()
				return  not HasModifiers(LeftHandModifiers)
					and not HasModifiers(TriggerModifiers)
					and not HasModifiers(NewUserModifiers);
			end;
			execute = function(self)
				self:SetChecked(self.predicate())
				local variables = GetModifierCVars()
				for i, cvar in ipairs(variables) do
					variables[i] = db.Console:GetMetadata(cvar);
				end
				tAppendAll(variables, {
					env.Elements.Title:New(SETTINGS);
					{ db.Variables.emulatePADPADDLE1, 'emulatePADPADDLE1' };
					{ db.Variables.emulatePADPADDLE2, 'emulatePADPADDLE2' };
					{ db.Variables.emulatePADPADDLE3, 'emulatePADPADDLE3' };
					{ db.Variables.emulatePADPADDLE4, 'emulatePADPADDLE4' };
				})
				env:TriggerEvent('Controls.ShowVariables', variables, self.row);
			end;
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLTRIGGER');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADRTRIGGER');

				local LB = self:AcquireTexture();
				LB:SetPoint('CENTER', 0, 20)
				LB:SetSize(40, 40)
				LB:SetDrawLayer('ARTWORK', -1)
				Gamepad.SetIconToTexture(LB, 'PADLSHOULDER');

				local PC = self:AcquireTexture();
				PC:SetPoint('CENTER', 0, -4)
				PC:SetSize(60, 30)
				PC:SetDrawLayer('ARTWORK', 2)
				PC:SetDesaturated(true)
				PC:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\master]])
			end;
		}
	});

	local function GetMouseButtonCVars()
		return { 'GamePadCursorLeftClick', 'GamePadCursorRightClick' };
	end

	local HasMouseButtons = GenerateClosure(HasCVars, GetMouseButtonCVars());
	local SetMouseButtons = GenerateClosure(SetCVars, GetMouseButtonCVars());

	local RegularMouseSetup  = { 'PADLSTICK',   'PADRSTICK' };
	local InvertedMouseSetup = { 'PADRSTICK',   'PADLSTICK' };
	local NewUserMouseSetup  = { 'PADRTRIGGER', 'PADRSHOULDER' };

	tinsert(SchemeContent, {
		-- Row 2: Mouse buttons
		text = MOUSE_LABEL;
		desc = L.CONTROLS_MOUSE_BUTTONS_DESC;
		type = SchemeSelect;
		{ -- 2.1 Inverted mouse setup
			text      = L'Inverted';
			desc      = L.CONTROLS_MOUSE_INVERTED;
			subscribe = GetMouseButtonCVars();
			predicate = GenerateClosure(HasMouseButtons, InvertedMouseSetup);
			execute   = GenerateClosure(SetMouseButtons, InvertedMouseSetup);
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADRSTICK');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADLSTICK');
			end;
		};
		{ -- 2.2 Regular mouse setup
			text      = L'Regular';
			desc      = L.CONTROLS_MOUSE_REGULAR;
			subscribe = GetMouseButtonCVars();
			predicate = GenerateClosure(HasMouseButtons, RegularMouseSetup);
			execute   = GenerateClosure(SetMouseButtons, RegularMouseSetup);
			recommend = true;
			init = function(self)
				Gamepad.SetIconToTexture(AddLeftIcon(self),  'PADLSTICK');
				Gamepad.SetIconToTexture(AddRightIcon(self), 'PADRSTICK');
			end;
		};
		{ -- 2.3 Custom mouse setup
			text      = CUSTOM;
			desc      = L.CONTROLS_MOUSE_CUSTOM;
			advanced  = true;
			subscribe = GetMouseButtonCVars();
			predicate = function()
				return  not HasMouseButtons(RegularMouseSetup)
					and not HasMouseButtons(InvertedMouseSetup)
					and not HasMouseButtons(NewUserMouseSetup);
			end;
			execute = function(self)
				self:SetChecked(self.predicate())

				local variables = GetMouseButtonCVars()
				for i, cvar in ipairs(variables) do
					variables[i] = db.Console:GetMetadata(cvar);
				end

				local bindings = db.Bindings;
				tAppendAll(variables, {
					env.Elements.Title:New(KEY_BINDINGS_MAC);
					bindings:GetCustomBindingInfo(bindings.Proxied.LeftMouseButton);
					bindings:GetCustomBindingInfo(bindings.Proxied.RightMouseButton);
				})

				env:TriggerEvent('Controls.ShowVariables', variables, self.row);
			end;
			init = function(self)
				local M1 = AddLeftIcon(self)
				M1:SetTexture([[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\LMB]])

				local M2 = AddRightIcon(self)
				M2:SetTexture([[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\RMB]])

				local PC = self:AcquireTexture();
				PC:SetPoint('CENTER', 0, -4)
				PC:SetSize(60, 30)
				PC:SetDrawLayer('ARTWORK', 2)
				PC:SetDesaturated(true)
				PC:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\master]])
			end;
		};
	})

	local function MakeBulletPoint(color, text)
		return '\n\n • ' .. color:WrapTextInColorCode(text);
	end

	tinsert(SchemeContent, {
		-- Row 3: Gamepad tester
		text = L'Test Device';
		desc = L.CONTROLS_GAMEPAD_TESTER_DESC;
		type = ControlsTest;
		acquire = function(self)
			if not self.GamepadTester then
				self.GamepadTester = CreateFrame('CheckButton', nil, self.Browser.ScrollChild, 'CPControlsGamepadTester')
				return self.GamepadTester, true;
			end
			return self.GamepadTester, false;
		end;
		{
			text = L'Run Tests';
			desc = function()
				local desc = L.CONTROLS_GAMEPAD_TESTER_ACTION;
				local connected = db.Gamepad:GetConnectedDevices()
				if not next(connected) then
					return desc;
				end

				desc = desc .. '\n\n' .. L'Connected device(s):'
				local uniques = {};
				for _, device in ipairs(connected) do
					uniques[device.name] = (uniques[device.name] or 0) + 1;
				end
				for name, count in env.table.spairs(uniques) do
					local label = name;
					if count > 1 then
						label = label .. ORANGE_FONT_COLOR:WrapTextInColorCode((' (%dx)'):format(count))
					end
					desc = desc .. MakeBulletPoint(YELLOW_FONT_COLOR, label);
				end
				return desc;
			end;
			recommend = true;
		};
	});

	local function GetMovementVars()
		return { 'mvmtAnalog', 'mvmtStrafeAngleTravel', 'mvmtStrafeAngleCombat' };
	end

	local HasMovement = GenerateClosure(HasVars, GetMovementVars());
	local SetMovement = GenerateClosure(SetVars, GetMovementVars());

	local function EnableMovementTrial(data)
		local values = GetMovementVars()
		for i, varID in ipairs(values) do
			values[i] = db(varID);
			db('Settings/'..varID, data[i]);
		end
		return values;
	end

	local function DisableMovementTrial(values)
		local vars = GetMovementVars()
		for i, value in ipairs(values) do
			db('Settings/'..vars[i], value);
		end
	end

	local function GetMovementSubs()
		local vars = GetMovementVars()
		for i, varID in ipairs(vars) do
			vars[i] = 'Settings/'..varID;
		end
		return vars;
	end

	local TankMvmt   = { true,   0, 180 };
	local TankTrial  = { true, 180, 180 };
	local BlncMvmt   = { true, 115, 115 };
	local FollowMvmt = { true,   0,   0 };

	tinsert(SchemeContent, {
		-- Row 4: Movement
		text = TUTORIAL_TITLE2 or L'Movement';
		desc = L.CONTROLS_MOVEMENT_DESC;
		type = TrialButton;
		{ -- 4.1 Tank movement
			text      = TANK or L'Tank';
			desc      = L.CONTROLS_MOVEMENT_TANK_DESC;
			stick     = 'Movement';
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, TankMvmt);
			execute   = GenerateClosure(SetMovement, TankMvmt);
			enable    = GenerateClosure(EnableMovementTrial, TankTrial);
			disable   = DisableMovementTrial;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 4)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Tank.png]])
			end;
		};
		{ -- 4.2 Balanced movement
			text      = BALANCE or L'Balance';
			desc      = L.CONTROLS_MOVEMENT_BALANCED_DESC;
			stick     = 'Movement';
			recommend = true;
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, BlncMvmt);
			execute   = GenerateClosure(SetMovement, BlncMvmt);
			enable    = GenerateClosure(EnableMovementTrial, BlncMvmt);
			disable   = DisableMovementTrial;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 4)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Balanced.png]])
			end;
		};
		{ -- 4.3 Follow stick
			text      = FOLLOW or L'Follow';
			desc      = L.CONTROLS_MOVEMENT_FOLLOW_DESC;
			stick     = 'Movement';
			subscribe = GetMovementSubs();
			predicate = GenerateClosure(HasMovement, FollowMvmt);
			execute   = GenerateClosure(SetMovement, FollowMvmt);
			enable    = GenerateClosure(EnableMovementTrial, FollowMvmt);
			disable   = DisableMovementTrial;
			init      = function(self)
				local icon = self:AcquireTexture();
				icon:SetPoint('CENTER', 0, 4)
				icon:SetSize(60, 60)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Movement_Follow.png]])
			end;
		};
	})

	local function MakeValuePoint(color, head, text, value)
		return MakeBulletPoint(color, head .. ' | ' .. text) .. ' > ' .. tostring(value);
	end

	local function AddSplash(self)
		local splash = self:AcquireTexture();
		splash:SetPoint('TOPLEFT', 2, -2)
		splash:SetPoint('BOTTOMRIGHT', -2, 2)

		local device = Gamepad.Active;
		splash:SetTexture(CPAPI.GetAsset('Splash\\Gamepad\\'..db('Gamepad/Index/Splash/'..device.Name)))

		local texW, texH = 1024, 1024;
		local cropX, cropY = 700, 250;
		local zoomFactor = 2;
		local cropW, cropH = self:GetWidth() * zoomFactor, self:GetHeight() * zoomFactor;

		local function rotate(x, y, cx, cy)
			local dx, dy = x - cx, y - cy;
			local angle = math.rad(-30)
			local rx = dx * math.cos(angle) - dy * math.sin(angle)
			local ry = dx * math.sin(angle) + dy * math.cos(angle)
			return cx + rx, cy + ry;
		end

		local cx, cy = cropX + cropW/2, cropY + cropH/2;
		local corners = {
			{cropX, cropY}, -- UL
			{cropX, cropY + cropH}, -- LL
			{cropX + cropW, cropY}, -- UR
			{cropX + cropW, cropY + cropH}, -- LR
		}

		local coords = {}
		for i, corner in ipairs(corners) do
			local x, y = rotate(corner[1], corner[2], cx, cy)
			coords[i*2-1] = x / texW;
			coords[i*2]   = y / texH;
		end
		splash:SetTexCoord(unpack(coords))
		splash:SetAlpha(0.05)
	end

	local function FinalButtonInit(self)
		self:SetHeight(300)
		AddSplash(self)
		local icon = self:AcquireTexture();
		icon:SetPoint('CENTER')
		icon:SetSize(64, 64)
		icon:SetDrawLayer('ARTWORK', 3)
		return icon;
	end

	local function GetGamepadEnvironment()
		local device = Gamepad.Active;
		local environment = device and device.Environment;
		if not environment then return device, false end;
		return device, true, environment.Console, environment.Settings;
	end

	local function GetBindingsTemplate()
		return Gamepad:FlattenBindings(Gamepad:GetBindingsTemplate())
	end

	local function GetCurrentBindings()
		return Gamepad:FlattenBindings(Gamepad:GetBindings(true))
	end

	local function GetPresetBindings()
		return Gamepad.Active:GetPresetBindings() -- already flattened
	end

	local cmp = env.table.compare;
	tinsert(SchemeContent, {
		-- Row 5: Bindings
		text = KEY_BINDINGS_MAC;
		desc = L.DEFAULTS_GENERAL_INFO;
		type = SchemeSelect;
		{ -- 5.1 Import bindings
			text = KEY_BINDINGS_MAC;
			desc = L.DEFAULTS_BINDINGS_PRESET_DESC;
			recommend = true;
			subscribe = { 'Config.Controls.OnBindingsImported' };
			predicate = function()
				return cmp(GetCurrentBindings(), GetPresetBindings())
			end;
			execute = function()
				for combination, binding in pairs(GetPresetBindings()) do
					env:SetBinding(combination, binding)
				end
				db:TriggerEvent('Config.Controls.OnBindingsImported')
			end;
			init = function(self)
				local icon = FinalButtonInit(self)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Controls_Bindings.png]])
			end;
		};
		{ -- 5.2 Empty bindings
			text = EMPTY;
			desc = L.DEFAULTS_BINDINGS_EMPTY_DESC;
			advanced = true;
			subscribe = { 'Config.Controls.OnBindingsImported' };
			predicate = function()
				return cmp(GetCurrentBindings(), GetBindingsTemplate())
			end;
			execute = function(self)
				for combination, binding in pairs(GetBindingsTemplate()) do
					env:SetBinding(combination, binding)
				end
				db:TriggerEvent('Config.Controls.OnBindingsImported')
			end;
			init = function(self)
				local icon = FinalButtonInit(self)
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Controls_Empty.png]])
			end;
		}
	})

	tinsert(SchemeContent, {
		-- Row 6: Settings
		text = SETTINGS;
		desc = L.DEFAULTS_GENERAL_INFO;
		type = SchemeSelect;
		{ -- 6.1 Import settings
			text = SETTINGS;
			desc = function()
				local device, hasEnvironment, console, settings = GetGamepadEnvironment();
				if not hasEnvironment then
					return L.DEFAULTS_SETTINGS_NOTWEAK:format(device.Name);
				end
				local desc = L.DEFAULTS_SETTINGS_DESC:format(device.Name):trim();
				if console then
					for varID, value in env.table.spairs(console) do
						local metadata, head = db.Console:GetMetadata(varID);
						if metadata then
							desc = desc .. MakeValuePoint(YELLOW_FONT_COLOR,
								L[head], L[metadata.name], value == 0 and OFF or value == 1 and ENABLE or value);
						end
					end
				end
				if settings then
					for varID, value in env.table.spairs(settings) do
						local metadata = db.Variables[varID];
						if metadata then
							desc = desc .. MakeValuePoint(YELLOW_FONT_COLOR,
								L[metadata.head], L[metadata.name], value);
						end
					end
				end
				return desc;
			end;
			predicate = function()
				local _, hasEnvironment, console, settings = GetGamepadEnvironment();
				if not hasEnvironment then return false end;
				local matchesSettings = true;
				if console then
					for varID, value in pairs(console) do
						local metadata = db.Console:GetMetadata(varID);
						if metadata and db:GetCVar(varID, value) ~= value then
							matchesSettings = false;
							break;
						end
					end
				end
				if settings then
					for varID, value in pairs(settings) do
						if value ~= db('Settings/'..varID) then
							matchesSettings = false;
							break;
						end
					end
				end
				return matchesSettings;
			end;
			execute = function(self)
				local device = GetGamepadEnvironment();
				if not device:ApplyPresetVars() then
					self:SetChecked(false)
					return CPAPI.Log(L.DEFAULTS_SETTINGS_NOTWEAK:format(device.Name):trim());
				end
				CPAPI.Log(L.DEFAULTS_SETTINGS_APPLIED:format(device.Name):trim());
				self:Update()
			end;
			init = function(self)
				local icon = FinalButtonInit(self)
				local _, hasEnvironment = GetGamepadEnvironment()
				icon:SetTexture([[Interface\AddOns\ConsolePort_Config\Assets\Controls_Settings.png]])
				icon:SetDesaturated(not hasEnvironment)
			end;
		};
	})
end -- SchemeContent

---------------------------------------------------------------
local Continue = {};
---------------------------------------------------------------

function Continue:OnClick()
	self:SetChecked(false)
	self:GetParent():Advance()
end

---------------------------------------------------------------
local Controls = {};
---------------------------------------------------------------
local TutorialIncomplete = env.TutorialPredicate('ControlScheme');
local ROW_HEIGHT, ROW_HEIGHT_TALL, ROW_OFFSET = 160, 360, -80;
local Steps = {
	{ index = 2; rows = { 3 }       };
	{ index = 3; rows = { 1, 2 }    };
	{ index = 4; rows = { 4 }       };
	{ index = 5; rows = { 5 }; tall = true };
	{ index = 6; rows = { 6 }; tall = true };
};

function Controls:OnLoad()
	local canvas = self:GetCanvas();
	self:SetAllPoints(canvas)

	local scrollChild = self.Browser.ScrollChild;
	self.RowInfo    = scrollChild.RowInfo;
	self.ColInfo    = scrollChild.ColInfo;
	self.buttonPool = CreateFramePool('CheckButton', scrollChild, 'CPControlSchemeButton')
	self.txPool     = CreateTexturePool(scrollChild, 'ARTWORK')

	CPAPI.Specialize(self.RowInfo,  InfoContainer)
	CPAPI.Specialize(self.ColInfo,  OptionsContainer)
	CPAPI.Specialize(self.Continue, Continue)

	-- Position scheme buttons
	local function CalculateButtonOffset(col, numColumns)
		return (col - 1) * (CONTENT_WIDTH / numColumns)
			- (CONTENT_WIDTH / 2)
			+ (CONTENT_WIDTH / (2 * numColumns))
			, -10;
	end

	-- Set up scheme content
	self.headers = {};
	for row, dataRows in ipairs(SchemeContent) do
		local header = Guide.CreateHeader(scrollChild, CONTENT_WIDTH)
		header.Text:SetText(dataRows.text)
		self.headers[row] = header;

		local numColumns = #dataRows;
		for col, data in ipairs(dataRows) do
			local button, newObj;
			if dataRows.acquire then
				button, newObj = dataRows.acquire(self)
			else
				button, newObj = self.buttonPool:Acquire()
			end
			if newObj then
				CPAPI.Specialize(button, dataRows.type)
				button.txPool = self.txPool;
			end
			button:SetData(data, row, col)
			button:SetPoint('TOP', header, 'BOTTOM', CalculateButtonOffset(col, numColumns))
			data.object = button;
		end
	end

	CPAPI.Next(function()
		scrollChild:SetMinimumWidth(self.Browser:GetWidth())
		scrollChild:SetHeightPadding(100)
		scrollChild:Layout()
	end)
end

function Controls:SetStep(step)
	self.step = step;
	local shown, topOffset = {}, ROW_OFFSET;
	for _, row in ipairs(Steps[step].rows) do
		shown[row] = topOffset;
		topOffset = topOffset - (Steps[step].tall and ROW_HEIGHT_TALL or ROW_HEIGHT);
	end
	for row, dataRows in ipairs(SchemeContent) do
		local header, offset = self.headers[row], shown[row];
		header:SetShown(offset ~= nil)
		if offset then
			header:SetPoint('TOP', 0, offset)
		end
		for _, data in ipairs(dataRows) do
			data.object:SetShown(offset ~= nil)
		end
	end
	self.ColInfo:Hide()
	self.Browser.ScrollChild:Layout()
	self:ShowInformation(false, Steps[step].rows[1])
	Guide:SetStep(Steps[step].index)
	Guide.FocusNode(self:GetStepFocus())
end

function Controls:GetStepFocus()
	for _, row in ipairs(Steps[self.step].rows) do
		for _, data in ipairs(SchemeContent[row]) do
			if data.recommend and not (data.predicate and data.predicate()) then
				return data.object;
			end
		end
	end
	return self.Continue;
end

function Controls:ApplyUntouched()
	if not TutorialIncomplete() then return end;
	for _, row in ipairs(Steps[self.step].rows) do
		local touched, recommended;
		for _, data in ipairs(SchemeContent[row]) do
			touched = touched or data.predicate and data.predicate();
			recommended = recommended or data.recommend and data.execute and data;
		end
		if recommended and not touched then
			recommended.execute(recommended.object)
		end
	end
end

function Controls:Advance()
	self:ApplyUntouched()
	if Steps[self.step + 1] then
		return self:SetStep(self.step + 1)
	end
	CPAPI.SetTutorialComplete('ControlScheme')
	Guide:AutoSelectContent()
end

function Controls:OnShow()
	env:RegisterCallback('Controls.ShowInformation', self.ShowInformation, self)
	env:RegisterCallback('Controls.ShowVariables', self.ShowVariables, self)
	self:SetStep(1)
end

function Controls:OnHide()
	env:UnregisterCallback('Controls.ShowInformation', self)
	env:UnregisterCallback('Controls.ShowVariables', self)
end

function Controls:ShowInformation(shouldShow, row, col)
	local rowInfo = SchemeContent[row];
	local colInfo = rowInfo and rowInfo[col];
	row = row or 1;

	local ref = self.headers[row];
	self.RowInfo:SetData(rowInfo, ref, shouldShow)
	self.ColInfo:SetData(colInfo, ref, shouldShow)
end

function Controls:ShowVariables(variables, row)
	self.ColInfo:SetVariables(variables, self.headers[row])
end

---------------------------------------------------------------
do -- Add controls to guide content
---------------------------------------------------------------
	local HasActiveDevice = env.HasActiveDevice();

	local function ShowControlsPredicate()
		return not HasActiveDevice() or TutorialIncomplete();
	end

	local function Initialize(canvas, GetCanvas)
		if not canvas.Controls then
			canvas.Controls = CreateFrame('Frame', nil, canvas, 'CPControlsPanel')
			canvas.Controls.GetCanvas = GetCanvas;
			CPAPI.SpecializeOnce(canvas.Controls, Controls)
		end
		canvas.Controls:Show()
	end

	local function Reset(canvas)
		if not canvas.Controls then return end;
		canvas.Controls:Hide()
	end

	local function OnDefaults()
		for _, dataRows in ipairs(SchemeContent) do
			for _, data in ipairs(dataRows) do
				if data.recommend and data.execute then
					data.execute(data.object)
				end
			end
		end
	end

	Guide:AddContent('Controls',
		ShowControlsPredicate, Initialize, Reset, HasActiveDevice, OnDefaults)
end