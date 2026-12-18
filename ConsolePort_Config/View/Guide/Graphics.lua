local env, db, _, L = CPAPI.GetEnv(...);
local Guide = env:GetContextPanel();

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local SWITCH_SPLASH_TIME = 0.5;
local SPLASH_DEVICE_SIZE  = 440;
local SPLASH_DEVICE_NONE  = 128;
local LAYOUT_FRAME_WIDTH  = 420;
local LAYOUT_COLUMN_WIDTH = 420;
local DEVICE_ROW_HEIGHT   = 42;
local TEXT_LINE_SPACING   = 3;
local TITLE_FONT_SIZE     = 30;

local function GetFirstDeviceStyle()
	for _, i in ipairs(C_GamePad.GetAllDeviceIDs()) do
		local state = C_GamePad.GetDeviceMappedState(i)
		if (state and state.labelStyle and state.labelStyle ~= 'Generic') then
			return state.labelStyle, state.name;
		end
	end
end

local function IsRecommendedDevice(device)
	local connectedStyle, connectedName = GetFirstDeviceStyle()
	if not connectedStyle or device.LabelStyle ~= connectedStyle then return false end;
	if not device.StyleNameSubStrs then return false end;
	for _, subStr in ipairs(device.StyleNameSubStrs) do
		if connectedName:find(subStr) then
			return true;
		end
	end
	return false;
end

local defaultDevice;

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
	local device = self:GetDevice()
	if not device then return end;
	self.tooltipText   = nil;
	self.UpdateTooltip = nop;
	self.isRecommended = IsRecommendedDevice(device) or nil;
	self:SetAttribute('nodepriority', device == defaultDevice and 1 or nil)
	if self.isRecommended then
		return self:SetText(('%s |cFF757575(%s)|r'):format(device.Name, RECOMMENDED))
	end
	self:SetText(device.Name)
end

---------------------------------------------------------------
local DeviceInfo = {};
---------------------------------------------------------------

function DeviceInfo:OnLoad()
	self.Header = Guide.CreateHeader(self, LAYOUT_FRAME_WIDTH)
	self.Header.layoutIndex = 1;

	self.Body = Guide.CreateText(self, LAYOUT_FRAME_WIDTH)
	self.Body:SetSpacing(TEXT_LINE_SPACING)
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
	self.Header:SetWidth(math.max(self.Grid:GetWidth(), 1))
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

	local font, _, flags = self.Title:GetFont()
	self.Title:SetFont(font, TITLE_FONT_SIZE, flags)
	self.Title:SetText(L'Pick your gamepad')
	self.Body = Guide.CreateText(self, LAYOUT_COLUMN_WIDTH)
	self.Body:SetSpacing(TEXT_LINE_SPACING)
	self.Body:SetText(L'This sets the button icons on screen. It does not change how your gamepad works.')
	self.Body:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -12)

	self.Settings:SetPoint('TOPLEFT', self.Body, 'BOTTOMLEFT', 0, -16)
	self.DeviceInfo:SetPoint('TOPLEFT', self.Settings, 'BOTTOMLEFT', 0, -16)
	self.Icons:SetPoint('TOP', self.Splash, 'BOTTOM', 0, -8)
end

function Graphics:OnShow()
	Guide:SetStep(1)
	Guide:SetFooter(L'Select the gamepad that looks like yours to continue.')

	local dataProvider = self.Settings:GetDataProvider()
	dataProvider:Flush()

	local devices, recommended = {};
	for name, device in db.Gamepad:EnumerateDevices() do
		if device.Layout then
			devices[#devices + 1] = { name = name; device = device };
			recommended = recommended or IsRecommendedDevice(device) and device;
		end
	end
	defaultDevice = db.Gamepad.Active or recommended or devices[1] and devices[1].device;

	local numAddedDevices = #devices;
	for _, entry in ipairs(devices) do
		dataProvider:Insert(DeviceProfile:New({
			device = entry.device;
			varID  = ('Gamepad/Template/Gamepads/%s'):format(entry.name);
		}));
	end
	self:OnFocusDevice(nil)
	self.Settings:SetHeight(numAddedDevices * DEVICE_ROW_HEIGHT + 8)
	CPAPI.Next(self.FocusDefaultDevice, self)
end

function Graphics:FocusDefaultDevice()
	self.Settings:ForEachFrame(function(frame)
		if frame.GetDevice and frame:GetDevice() == defaultDevice then
			ConsolePort:SetCursorNodeIfActive(frame)
		end
	end)
end

function Graphics:OnFocusDevice(device)
	device = device or db.Gamepad.Active or defaultDevice;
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
