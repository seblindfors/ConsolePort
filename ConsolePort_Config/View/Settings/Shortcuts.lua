local env, db, _, L = CPAPI.GetEnv(...);
---------------------------------------------------------------
-- Shortcuts
---------------------------------------------------------------
-- One row per button of the active gamepad, showing the binding
-- the button carries while the shortcuts binding is held. A row
-- opens the list of every binding to choose another.

local Settings  = env:GetContextPanel();
local Shortcuts = db.Shortcuts;
local EMPTY_ICON  = CPAPI.GetAsset([[Textures\Button\EmptyIcon]]);
local HEAD, LIST  = L'Shortcuts', L'Buttons';
local PICK_HEAD   = L'Choose Binding';
local PICK_EVENT  = 'Shortcuts.OnBindingPicked';
local picking;

---------------------------------------------------------------
-- Picking
---------------------------------------------------------------
local function SetCategory(head)
	for _, group in pairs(Settings:GetIndex()) do
		if group[head] then
			return Settings:OnSubcatClicked(head, group[head])
		end
	end
end

local function FocusRow(key, value)
	RunNextFrame(function()
		local _, right = Settings:GetLists()
		right.ScrollBox:ForEachFrame(function(frame)
			if ( frame:GetElementData():GetData()[key] == value ) then
				ConsolePort:SetCursorNodeIfActive(frame)
			end
		end)
	end)
end

local function SetPicking(button)
	local edited = picking;
	picking = button;
	db:TriggerEvent('OnShortcutsChanged')
	SetCategory(button and PICK_HEAD or HEAD)
	if button then
		return FocusRow('command', 'Cancel')
	end
	FocusRow('button', edited)
end

local function Pick(binding)
	local button = picking;
	if not button then return end;
	Shortcuts:SetBinding(button, binding)
	SetPicking(nil)
end

local Commands = {
	Clear  = function() Pick(nil) end;
	Cancel = function() SetPicking(nil) end;
	Reset  = function() Shortcuts:Reset() end;
};

env:RegisterCallback(PICK_EVENT, function(_, binding) Pick(binding) end, Commands)
env:RegisterCallback('Settings.OnSubcatClicked', function(_, head)
	if ( picking and head ~= PICK_HEAD ) then
		picking = nil;
		RunNextFrame(GenerateClosure(db.TriggerEvent, db, 'OnShortcutsChanged'))
	end
end, Commands)
Settings:HookScript('OnHide', function()
	if picking then
		SetPicking(nil)
	end
end)

---------------------------------------------------------------
local Row = CPAPI.CreateElement('CPShortcut', 0, 32);
---------------------------------------------------------------

function Row:OnClick(click)
	local data = self:GetElementData():GetData()
	self:SetChecked(false)
	if data.command then
		return Commands[data.command]()
	end
	if ( click == 'RightButton' ) then
		return Shortcuts:SetBinding(data.button, nil)
	end
	SetPicking(data.button)
end

function Row:SetIcon(icon)
	self.Icon.NormalTexture:SetTexture(icon or EMPTY_ICON)
	self.Icon.NormalTexture:SetAlpha(icon and 1 or 0.25)
end

function Row:Init(elementData)
	local data = elementData:GetData()
	if data.command then
		self:SetIcon(nil)
		return self:SetText(data.text)
	end
	local binding = Shortcuts:GetBinding(data.button)
	local color   = binding and WHITE_FONT_COLOR or DISABLED_FONT_COLOR;
	self:SetIcon(binding and db.Bindings:GetIcon(binding))
	self:SetText(('%s   %s'):format(env:GetButtonSlug(data.button, '') or data.button,
		color:WrapTextInColorCode(binding and env:GetBindingName(binding) or NOT_BOUND)))
end

function Row:OnAcquire(new)
	if new then
		env.Elements.InitializeSetting(self, Row)
		self:SetScript('OnClick', self.OnClick)
		self:HookScript('OnEnter', self.UpdateInfo)
		self.Icon:EnableMouse(false)

		local base = env.Settings.Base;
		self:HookScript('OnEnter', base.OnEnter)
		self:HookScript('OnLeave', base.OnLeave)
		self.UpdateTooltip = base.UpdateTooltip;
	end
end

function Row:UpdateInfo()
	local data = self:GetElementData():GetData()
	local useMouseHints = not ConsolePort:IsCursorNode(self);
	if data.command then
		self.tooltipText  = data.desc;
		self.tooltipHints = { env:GetTooltipPromptForClick('LeftClick', CHOOSE, useMouseHints) };
		return;
	end
	local binding = Shortcuts:GetBinding(data.button)
	local desc = binding and db.Bindings:GetDescriptionForBinding(binding, true)
	self.tooltipText  = desc or L'Binding this button carries while the shortcuts binding is held.';
	self.tooltipHints = {
		env:GetTooltipPromptForClick('LeftClick', EDIT, useMouseHints),
		binding and env:GetTooltipPromptForClick('RightClick', REMOVE, useMouseHints) or nil,
	};
end

function Row:Data(datapoint)
	return {
		button  = datapoint.button;
		command = datapoint.command;
		text    = datapoint.text;
		desc    = datapoint.desc;
	};
end

---------------------------------------------------------------
-- Provider
---------------------------------------------------------------
local function GetButtons()
	local device, buttons = db.Gamepad.Active, {};
	if not device then return buttons end;
	local triggers = Shortcuts:GetTriggerButtons()
	for button, index in db:For('Gamepad/Index/Button/Binding') do
		if ( not button:match('^PAD.STICK%w+')
		and not triggers[button]
		and not db.Gamepad:GetActiveModifier(button)
		and device:IsButtonValidForBinding(button) ) then
			buttons[#buttons + 1] = { button = button; index = index };
		end
	end
	table.sort(buttons, function(a, b) return a.index < b.index end)
	return buttons;
end

local function AddButtons(AddSetting, main, sort)
	if not Shortcuts:IsDefault() then
		AddSetting(main, HEAD, {
			type    = Row;
			sort    = sort;
			command = 'Reset';
			text    = RESET_TO_DEFAULT;
			desc    = L'Give every button the binding it carries by default.';
			field   = { list = LIST; expd = true; excludeSearch = true };
		})
	end
	for i, info in ipairs(GetButtons()) do
		AddSetting(main, HEAD, {
			type   = Row;
			sort   = sort + i;
			button = info.button;
			field  = { list = LIST; expd = true; excludeSearch = true };
		})
	end
end

local function AddBindings(AddSetting, main, sort)
	local slug = env:GetButtonSlug(picking, '') or picking;
	local list = L('Shortcut on %s', slug);
	local current = Shortcuts:GetBinding(picking)
	for i, command in ipairs({
		{ command = 'Cancel'; text = CANCEL; desc = L'Keep the binding this button carries now.' };
		{ command = 'Clear';  text = NONE;   desc = L'This button keeps its own binding while shortcuts are held.' };
	}) do
		sort = sort + 1;
		AddSetting(main, PICK_HEAD, {
			type    = Row;
			sort    = sort;
			command = command.command;
			text    = command.text;
			desc    = command.desc;
			field   = { list = list; expd = true; excludeSearch = true };
		})
	end
	local bindings = env.BindingInfo:RefreshDictionary()
	for category, set in env.table.spairs(bindings) do
		local group = category:trim();
		for _, info in ipairs(set) do
			sort = sort + 1;
			if info.name:match('^PREFACE') then
				AddSetting(main, PICK_HEAD, {
					sort  = sort;
					type  = env.Elements.Subtitle;
					text  = _G[info.name] or info.name;
					field = { list = group; xtra = true };
				})
			else
				AddSetting(main, PICK_HEAD, {
					sort    = sort;
					type    = env.Elements.Binding;
					binding = info.binding;
					pair    = true;
					event   = PICK_EVENT;
					field   = {
						name = ( info.binding == current ) and GREEN_FONT_COLOR:WrapTextInColorCode(info.name) or info.name;
						list = group;
						xtra = true;
					};
				})
			end
		end
	end
end

Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main = SETTING_GROUP_GAMEPLAY;
	AddButtons(AddSetting, main, GetSortIndex(main, HEAD))
	if picking then
		AddBindings(AddSetting, main, 0)
	end
	return 'OnShortcutsChanged', 'Gamepad/Active', 'OnModifierChanged';
end)
