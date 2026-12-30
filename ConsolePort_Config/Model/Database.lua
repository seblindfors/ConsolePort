local _, _, env, db, name = CPAPI.LinkEnv(...);
---------------------------------------------------------------
LibStub('RelaTable')(name, env);
---------------------------------------------------------------
-- Binding helpers
---------------------------------------------------------------

function env:SetBinding(keyChord, bindingID, skipSave)
	if CPAPI.SetBinding(keyChord, bindingID, not skipSave) then
		self:TriggerEvent('OnBindingChanged', keyChord, bindingID)
		return true;
	end
end

-- A single binding changed by the user, as opposed to a preset or import.
function env:EditBinding(keyChord, bindingID)
	if self:SetBinding(keyChord, bindingID) then
		self:TriggerEvent('OnBindingEdited', keyChord, bindingID)
		return true;
	end
end

-- Glyphs rather than prefixes: 'CTRL-SHIFT-' names nothing visible.
-- @param buttons : button IDs to draw
-- @param small   : draw the glyphs at text size
function env:GetButtonGlyphs(buttons, separator, small)
	local device = db('Gamepad/Active');
	local glyphs = {};
	for i, button in ipairs(buttons) do
		glyphs[#glyphs + 1] = device
			and db.Hotkeys:GetButtonSlug(device, button, '', false, not small, '')
			or  button;
	end
	return ( #glyphs > 0 ) and table.concat(glyphs, separator or ' ') or nil;
end

-- @param chord    : canonical chord of the modifiers held
-- @param sequence : modifier prefixes tapped so far
function env:GetModifierGlyphs(chord, sequence)
	local index, buttons = db.Gamepad.Index.Modifier.Prefix, {};
	for token in (chord or ''):gmatch('[^%-]+') do
		buttons[#buttons + 1] = index[token..'-'];
	end
	for i, prefix in ipairs(sequence or {}) do
		buttons[#buttons + 1] = index[prefix];
	end
	return self:GetButtonGlyphs(buttons)
end

-- @param layout : entry of db.Gamepad:GetLayouts, the device preset without one
-- @return applied : false without an active device
function env:ApplyLayout(layout, keepModifiers)
	local device = self:GetActiveDevice()
	if not device then return false end;
	for combination, binding in pairs(device:ApplyLayout(layout, nil, keepModifiers)) do
		self:TriggerEvent('OnBindingChanged', combination, binding)
	end
	return true;
end

function env:PromptLayout(layout)
	CPAPI.Popup('ConsolePort_Apply_Layout', {
		text = env.L('Replace your gamepad bindings and action bar paging with %s?', layout.name);
		button1   = YES;
		button2   = NO;
		timeout   = 0;
		whileDead = 1;
		showAlert = 1;
		OnAccept  = function()
			self:ApplyLayout(layout)
		end;
	})
end

function env:ClearBindingsForID(bindingID, saveAfter)
	return CPAPI.ClearBindingsForID(bindingID, saveAfter)
end

function env:GetActiveDevice()
	return db.Gamepad.Active;
end

function env:GetActiveModifiers()
	return db.Gamepad.Index.Modifier.Active;
end

function env:GetActiveModifier(button)
	return db.Gamepad:GetActiveModifier(button)
end

function env:GetHotkeyData(btnID, modID, styleMain, styleMod)
	return db.Hotkeys:GetHotkeyData(db.Gamepad.Active, btnID, modID, styleMain, styleMod)
end

function env:GetButtonSlug(btnID, modID, split)
	return db.Hotkeys:GetButtonSlug(db.Gamepad.Active, btnID, modID, split)
end

function env:GetTooltipPrompt(btnID, text)
	local device = db.Gamepad.Active;
	if device then
		return device:GetTooltipButtonPrompt(btnID, text)
	end
end

function env:GetTooltipPromptForClick(clickID, text, useMouse)
	if useMouse then
		return ('%s %s'):format(
			CreateAtlasMarkup(('NPE_%s'):format(clickID), 28, 28), text)
	end

	local device = db.Gamepad.Active;
	local btnID = db('UICursor'..clickID)
	if device and btnID then
		return device:GetTooltipButtonPrompt(btnID, text)
	end
end

function env:GetBindings()
	return db.Gamepad:GetBindings()
end

function env:GetBindingName(bindingID)
	return db.Bindings:GetBindingName(bindingID)
end

function env:GetEmulationForButton(buttonID)
	return db.Console:GetEmulationForButton(buttonID);
end

function env:GetEmulationForCursor(buttonID)
	return db.Console:GetEmulationForCursor(buttonID);
end

function env:GetEmulationForModifier(modifier)
	if not modifier then return end;
	local modifierData = db.Gamepad.Index.Modifier.Cvars[modifier];
	if not modifierData then return end;

	local variableData = db.Console:GetEmulationForModifier(modifierData);
	if not variableData then return end;

	return variableData, modifierData;
end

function env:GetBlockedCombination(combination)
	return db.Gamepad.Index.Modifier.Blocked[tostring(combination)];
end

function env:GetCombinationBlockerInfo(combination)
	local blockedModifier = self:GetBlockedCombination(combination);
	if not blockedModifier then return end;
	return self:GetEmulationForModifier(blockedModifier);
end

function env:GetSplashTexture(device)
	if not device then return end;
	local splashID = db('Gamepad/Index/Splash/'..device.Name);
	return splashID and CPAPI.GetAsset('Splash\\Gamepad\\'..splashID);
end

---------------------------------------------------------------
-- Interface
---------------------------------------------------------------
env.Elements = {};

function env:GetSettingInitializer(widgetType, widgetID)
	return env.Settings[widgetID] or env.Settings[widgetType];
end

---------------------------------------------------------------
ConsolePortConfig = {
---------------------------------------------------------------
	GetEnvironment = CPAPI.Static(env);
	CreatePanel    = function(_, ...) return env:CreatePanel(...) end;
	IsLoaded       = CPAPI.Static(false);
	IsShown        = CPAPI.Static(false);
	Show = nop, Hide = nop;
}; -- dummy until loaded.

function ConsolePortConfig:Load()
	env.Frame = CreateFrame('Frame', 'ConsolePortConfig', UIParent, 'CPConfig');
	ConsolePortConfig = env.Frame;
	CPAPI.SpecializeOnce(env.Frame, env.Config, {
		Load           = CPAPI.Static(env.Frame);
		GetEnvironment = self.GetEnvironment;
		CreatePanel    = self.CreatePanel;
		IsLoaded       = CPAPI.Static(true);
	});
	CPAPI.Next(function()
		db:TriggerEvent('OnConfigLoaded', env, env.Frame)
		env.Frame.Nav:Hide() -- Since we may have added new panels,
		env.Frame.Nav:Show() -- force the nav to update on first load.
	end)
	return env.Frame;
end