local env, db, _, L = CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local SWITCH_SPLASH_TIME = 0.5;
local SPLASH_DEVICE_SIZE  = 380;
local SPLASH_DEVICE_NONE  = 128;
local LAYOUT_FRAME_WIDTH  = 420;
local LAYOUT_COLUMN_WIDTH = 420;
local DEVICE_ROW_HEIGHT   = 42;

local function GetFirstDeviceStyle()
	for _, i in ipairs(C_GamePad.GetAllDeviceIDs()) do
		local state = C_GamePad.GetDeviceMappedState(i)
		if (state and state.labelStyle and state.labelStyle ~= 'Generic') then
			return state.labelStyle, state.name;
		end
	end
end

---------------------------------------------------------------
local DeviceProfile = {};
---------------------------------------------------------------

function DeviceProfile:OnAcquire(new)
	if new then
		Mixin(self, env.Setting, DeviceProfile)
		self:SetScript('OnEnter', self.OnEnter)
		self:SetScript('OnLeave', self.OnLeave)
		self:HookScript('OnEnter', self.LockHighlight)
		self:HookScript('OnLeave', self.UnlockHighlight)
	end
	db:RegisterCallback('Gamepad/Active', self.OnActiveChanged, self)
end

function DeviceProfile:OnEnter()
	local device = self:GetDevice()
	if not device then return end;
	env:TriggerEvent('Graphics.FocusDevice', device)
end

function DeviceProfile:OnLeave()
	env:TriggerEvent('Graphics.FocusDevice', nil)
end

function DeviceProfile:OnActivate()
	env.Elements.DeviceProfile.OnActivate(self)
	if IsModifierKeyDown() or not self:GetDevice() then return end;
	CPAPI.SetTutorialComplete('GamepadGraphics')
	Guide:AutoSelectContent()
end

function DeviceProfile:Update()
	self.isRecommended = nil;
	local device = self:GetDevice()
	if not device then return end;
	self:SetText(device.Name)
	if not device.StyleNameSubStrs then return end;

	local connectedStyle, connectedName = GetFirstDeviceStyle()
	if not connectedStyle or device.LabelStyle ~= connectedStyle then return end;

	local isRecommended = not device.StyleNameSubStrs;
	if not isRecommended then
		for _, subStr in ipairs(device.StyleNameSubStrs) do
			if connectedName:find(subStr) then
				isRecommended = true;
				break
			end
		end
	end
	if not isRecommended then return end;
	self.isRecommended = true;
	self:SetText(('%s |cFF757575(%s)|r'):format(device.Name, RECOMMENDED))
end

---------------------------------------------------------------
local DeviceInfo = {};
---------------------------------------------------------------

function DeviceInfo:OnLoad()
	self.Header = Guide.CreateHeader(self, LAYOUT_FRAME_WIDTH)
	self.Header.layoutIndex = 1;

	self.Body = Guide.CreateText(self, LAYOUT_FRAME_WIDTH)
	self.Body.layoutIndex = 2;
end

function DeviceInfo:SetDevice(device)
	if not device or not device.Description then
		return self:Hide()
	end
	self.Header.Text:SetText(device.Name)
	self.Body:SetText(CPAPI.FormatLongText(device.Description))
	self:Show()
	self:Layout()
end

---------------------------------------------------------------
local Icons = {};
---------------------------------------------------------------

function Icons:OnLoad()
	self.Header = Guide.CreateHeader(self, LAYOUT_FRAME_WIDTH)
	self.Header.Text:SetText(self.text)
	self.Header.layoutIndex = 1;
	self.iconPool = CreateTexturePool(self.Grid, 'ARTWORK')
	self.Grid.stride = self.stride;
end

function Icons:SetDevice(device)
	self.iconPool:ReleaseAll()
	if not device then return self:Hide() end;

	local layoutIndex = CreateCounter()
	for btnID in env.table.spairs(device.Assets) do
		local path, isAtlas = device:GetIconForButton(btnID, self.iconStyle)
		if path then
			local icon = self.iconPool:Acquire()
			if isAtlas then
				icon:SetAtlas(path, true)
			else
				icon:SetTexture(path)
			end
			icon:SetSize(self.iconSize, self.iconSize)
			icon.layoutIndex = layoutIndex();
			icon:Show()
			icon:SetPoint('TOPLEFT', self.Grid, 'TOPLEFT', 0, 0)
		end
	end
	self.Grid:Layout()
	self:Layout()
	self:Show()
end

---------------------------------------------------------------
local Graphics = CreateFromMixins(env.Mixin.UpdateStateTimer)
---------------------------------------------------------------

function Graphics:OnLoad()
	local canvas = self:GetCanvas();

	self:SetAllPoints(canvas)
	self:SetUpdateStateDuration(SWITCH_SPLASH_TIME)

	self.Settings:Show()
	self.Settings:InitDefault()
	DeviceProfile = CreateFromMixins(env.Elements.DeviceProfile, DeviceProfile);

	env:RegisterCallback('Graphics.FocusDevice', self.OnFocusDevice, self)

	CPAPI.SpecializeOnce(self.DeviceInfo, DeviceInfo)
	CPAPI.Specialize(self.Icons, Icons)
	self.Icons.Header.Text:SetText(L'Your buttons will look like this')

	self.Title:SetText(L'Pick your gamepad')
	self.Body = Guide.CreateText(self, LAYOUT_COLUMN_WIDTH)
	self.Body:SetText(L'This sets the button icons on screen. It does not change how your gamepad works.')
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)

	self.Settings:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, -16)
	self.DeviceInfo:SetPoint('TOPLEFT', self.Settings, 'BOTTOMLEFT', 0, -16)
	self.Icons:SetPoint('TOP', self.Splash, 'BOTTOM', 0, -8)
end

function Graphics:OnShow()
	self:OnFocusDevice(nil)
	Guide:SetStep(1)
	Guide:SetFooter(L'Select the gamepad that looks like yours to continue.')

	local dataProvider = self.Settings:GetDataProvider()
	dataProvider:Flush()

	local numAddedDevices = 0;
	for name, device in db.Gamepad:EnumerateDevices() do
		if device.Layout then
			numAddedDevices = numAddedDevices + 1;
			dataProvider:Insert(DeviceProfile:New({
				device = device;
				varID  = ('Gamepad/Template/Gamepads/%s'):format(name);
			}));
		end
	end
	self.Settings:SetHeight(numAddedDevices * DEVICE_ROW_HEIGHT + 8)
	CPAPI.Next(self.FocusDefaultDevice, self)
end

function Graphics:FocusDefaultDevice()
	local first, recommended, active;
	self.Settings:ForEachFrame(function(frame)
		local device = frame.GetDevice and frame:GetDevice()
		if not device then return end;
		first       = first or frame;
		recommended = recommended or frame.isRecommended and frame;
		active      = active or device.Active and frame;
	end)
	local node = active or recommended or first;
	self.Settings:ForEachFrame(function(frame)
		frame:SetAttribute('nodepriority', frame == node and 1 or nil)
	end)
	if node then
		ConsolePort:SetCursorNodeIfActive(node)
	end
end

function Graphics:OnFocusDevice(device)
	device = device or db.Gamepad.Active;
	if self.currentDevice == device and self.hasDrawnDevice then return end;
	self.hasDrawnDevice = true;

	db.Alpha.FadeOut(self.Splash, SWITCH_SPLASH_TIME, self.Splash:GetAlpha(), 0)
	self:SetUpdateStateTimer(function()
		db.Alpha.FadeIn(self.Splash, SWITCH_SPLASH_TIME, self.Splash:GetAlpha(), 1)

		self.DeviceInfo:SetDevice(device)
		self.Icons:SetDevice(device)

		if not device then
			self.Splash:SetSize(SPLASH_DEVICE_NONE, SPLASH_DEVICE_NONE)
			return self.Splash:SetTexture(CPAPI.GetAsset([[Textures\Logo\CP]]))
		end
		self.Splash:SetSize(SPLASH_DEVICE_SIZE, SPLASH_DEVICE_SIZE)
		self.Splash:SetTexture(env:GetSplashTexture(device))
	end)
	self.currentDevice = device;
end

---------------------------------------------------------------
-- Add graphics to guide content
---------------------------------------------------------------
do local TutorialIncomplete, HasActiveDevice = env.TutorialPredicate('GamepadGraphics'), env.HasActiveDevice();

	local function ShowGraphicsPredicate()
		return not HasActiveDevice() or TutorialIncomplete();
	end

	Guide:AddContent('Graphics', ShowGraphicsPredicate,
	function(canvas, GetCanvas)
		if not canvas.Graphics then
			canvas.Graphics = CreateFrame('Frame', nil, canvas, 'CPGraphicsPanel')
			canvas.Graphics.GetCanvas = GetCanvas;
			CPAPI.SpecializeOnce(canvas.Graphics, Graphics)
		end
		canvas.Graphics:Show()
	end, function(canvas)
		if not canvas.Graphics then return end;
		canvas.Graphics:Hide()
	end)
end
