---------------------------------------------------------------
-- Modules
---------------------------------------------------------------
-- Registry of the load-on-demand modules. The addon list is the
-- only record of whether a module is enabled; enabled modules are
-- loaded when the core has finished loading and whenever they are
-- switched on; a loaded module can only be turned off by reloading
-- the interface.
--
-- This file is loaded last in the core so that the handler frame
-- is created after every other core frame; loading a module fires
-- a nested ADDON_LOADED, which must not reach core handlers that
-- are still waiting for their own.

local Modules, _, db = CPAPI.CreateEventHandler({'Frame', '$parentModules', ConsolePort}), ...;
local L = db.Locale;
db:Register('Modules', Modules)

Modules.Registry = {
	{	id       = 'Bar';
		addon    = 'ConsolePort_Bar';
		name     = 'Action Bar';
		desc     = 'Replaces the default action bars with a layout designed for gamepad play.';
		presets  = {
			{ id = 'Default';         name = L('Cluster - %s', L'Round Silver') };
			{ id = 'CrossbarMinimal'; name = 'Crossbar: Minimal' };
			{ id = 'CrossbarTriple';  name = 'Crossbar: Triple' };
		};
	};
	{	id       = 'Menu';
		addon    = 'ConsolePort_Menu';
		name     = 'Menus';
		desc     = 'Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.';
	};
	{	id       = 'Rings';
		addon    = 'ConsolePort_Rings';
		name     = 'Rings';
		desc     = 'Utility rings for spells, items and macros, selected with the radial stick.';
	};
	{	id       = 'Target';
		addon    = CPAPI.TargetAddOn;
		name     = 'Target';
		desc     = 'Targeting tools: raid cursor, unit hotkeys and the target ring.';
		hide     = true;
		bindings = { 'EasyMotion', 'RaidCursorToggle', 'RaidCursorFocus', 'RaidCursorTarget', 'TargetRing' };
	};
	{	id       = 'Cursor';
		addon    = CPAPI.CursorAddOn;
		name     = 'Interface Cursor';
		desc     = 'Navigate the interface with the gamepad using a virtual cursor.';
	};
	{	id       = 'World';
		addon    = 'ConsolePort_World';
		name     = 'World';
		desc     = 'World interaction helpers: quick menu, loot frame and temporary ability prompts.';
	};
	{	id       = 'Keyboard';
		addon    = 'ConsolePort_Keyboard';
		name     = 'Keyboard';
		desc     = 'Radial on-screen keyboard for typing with the gamepad.';
	};
};

---------------------------------------------------------------
-- API
---------------------------------------------------------------
function Modules:Enumerate()
	return ipairs(self.Registry)
end

function Modules:GetInfo(entry)
	return L(entry.name), L(entry.desc);
end

function Modules:GetCharacter()
	return UnitGUID('player');
end

function Modules:IsEnabled(entry)
	local state = C_AddOns.GetAddOnEnableState(entry.addon, self:GetCharacter())
	return state ~= nil and state > 0;
end

function Modules:IsInstalled(entry)
	return (select(4, C_AddOns.GetAddOnInfo(entry.addon))) ~= nil;
end

function Modules:IsLoaded(entry)
	return C_AddOns.IsAddOnLoaded(entry.addon)
end

-- @param deferReload : leave the reload prompt to the caller
function Modules:SetEnabled(entry, enabled, deferReload)
	if enabled then
		C_AddOns.EnableAddOn(entry.addon, self:GetCharacter())
	else
		C_AddOns.DisableAddOn(entry.addon, self:GetCharacter())
	end
	self:OnEnableChanged(entry, not not enabled, deferReload)
end

function Modules:IsPendingReload(entry)
	return self:IsLoaded(entry) and not self:IsEnabled(entry);
end

-- @return names : display names of the modules a reload switches off
function Modules:GetPendingReload()
	local names = {};
	for _, entry in self:Enumerate() do
		if self:IsPendingReload(entry) then
			names[#names + 1] = (self:GetInfo(entry));
		end
	end
	return names;
end

function Modules:Load(entry)
	if self:IsLoaded(entry) then return true end;
	local loaded, reason = C_AddOns.LoadAddOn(entry.addon)
	if not loaded then
		CPAPI.Log('Failed to load %s. Reason: %s\nPlease check your installation.',
			(entry.addon:gsub('_', ' ')), _G['ADDON_'..tostring(reason)])
	end
	return loaded;
end

-- @return needed : false for a module whose bindings are all without a key
function Modules:IsNeeded(entry)
	if not entry.bindings then return true end;
	for _, id in ipairs(entry.bindings) do
		if GetBindingKey(db.Bindings.Custom[id]) then
			return true;
		end
	end
	return false;
end

function Modules:LoadNeeded()
	for _, entry in self:Enumerate() do
		if ( self:IsEnabled(entry) and self:IsNeeded(entry) ) then
			self:Load(entry)
		end
	end
end

function Modules:PromptReload(names)
	CPAPI.Popup('ConsolePort_Module_Reload', {
		text      = L('%s will be disabled the next time the interface is reloaded.', table.concat(names, ', '));
		button1   = RELOADUI;
		button2   = CANCEL;
		timeout   = 0;
		showAlert = 1;
		OnAccept  = ReloadUI;
	})
end

function Modules:OnEnableChanged(entry, enabled, deferReload)
	if enabled then
		db:RunSafe(self.Load, self, entry)
	elseif self:IsLoaded(entry) and not deferReload then
		self:PromptReload({ (self:GetInfo(entry)) })
	end
end

---------------------------------------------------------------
-- Demand
---------------------------------------------------------------
-- Registrations that live inside a module. A call site that needs
-- one asks for it by name; if the owning module is enabled but not
-- yet loaded, it is loaded on the spot. Returns nil when the module
-- is disabled, missing, or when combat forbids loading secure code.
Modules.Providers = {
	ItemMenu       = 'Menu';
	SpellMenu      = 'Menu';
	UnitMenu       = 'Menu';
	UnitMenuSecure = 'Menu';
};

function Modules:GetEntry(id)
	for _, entry in self:Enumerate() do
		if ( entry.id == id ) then
			return entry;
		end
	end
end

function Modules:Demand(registration)
	local existing = db[registration];
	if existing then return existing end;
	local entry = self.Providers[registration];
	entry = entry and self:GetEntry(entry);
	if not entry or not self:IsEnabled(entry) or InCombatLockdown() then return end;
	self:Load(entry)
	return db[registration];
end

---------------------------------------------------------------
-- Migration
---------------------------------------------------------------
-- Module enablement used to live in settings while Modules:Load
-- re-enabled the addon on every login, so a user who switched a
-- module off has it saved as false against an enabled addon.
-- Carry that choice onto the addon list once, then drop the keys.
-- id -> { old variable, what it defaulted to before the move }
Modules.Deprecated = {
	Bar      = { 'moduleActionBar',  true  };
	Menu     = { 'moduleMenus',      true  };
	Rings    = { 'moduleRings',      true  };
	Target   = { 'moduleTarget',     true  };
	World    = { 'moduleWorld',      true  };
	Cursor   = { 'UIenableCursor',   true  };
	Keyboard = { 'keyboardEnable',   false };
};

-- Bumped when the stored shape changes, so the repair runs once per user.
local MODULE_STATE_VERSION = 2;

function Modules:MigrateFromSettings()
	if not ConsolePortSettings then return end;
	local restored = self:RestoreSavedSelection()
	self:DisableDefaultOffModules(restored)
end

-- Once per account: carry the deprecated module variables onto the addon list.
-- @return restored : set of module ids switched on from a saved variable
function Modules:RestoreSavedSelection()
	local restored = {};
	if ( (ConsolePortSettings.moduleStateVersion or 0) >= 1 ) then return restored end;

	local hasSavedSelection;
	for id, deprecated in pairs(self.Deprecated) do
		local varID, default = deprecated[1], deprecated[2];
		local saved;
		for _, source in ipairs({ConsolePortSettings, ConsolePortCharacterSettings}) do
			if ( source and source[varID] ~= nil ) then
				saved = source[varID];
				source[varID] = nil;
				hasSavedSelection = true;
			end
		end
		local entry = self:GetEntry(id);
		if entry then
			-- Load used to enable the addon on every login, so whatever the user
			-- had on must be written to the addon list once. 3.3.3 wrote only the
			-- off case, which dropped the module for anyone who had ever unticked
			-- it in the addon list, and cleared the variable that said otherwise.
			if ( ( saved == nil ) and default or not not saved ) then
				C_AddOns.EnableAddOn(entry.addon)
				restored[id] = true;
			elseif ( saved ~= nil ) then
				C_AddOns.DisableAddOn(entry.addon)
			end
		end
	end

	ConsolePortSettings.moduleStateVersion = 1;
	if hasSavedSelection then
		CPAPI.Log('Module selection now lives in the AddOns list; your modules were restored there.')
	end
	return restored;
end

-- Once per character: modules that defaulted off were never ticked by the
-- user, yet the addon list inherited them as enabled from before the move.
-- @param restored : set of module ids just switched on from a saved variable
function Modules:DisableDefaultOffModules(restored)
	local character = self:GetCharacter();
	if not character then return end;

	local versions = ConsolePortSettings.moduleStateCharacters or {};
	ConsolePortSettings.moduleStateCharacters = versions;
	if ( (versions[character] or 0) >= MODULE_STATE_VERSION ) then return end;
	versions[character] = MODULE_STATE_VERSION;

	for id, deprecated in pairs(self.Deprecated) do
		local entry, default = self:GetEntry(id), deprecated[2];
		if ( entry and not default and not restored[id] and self:IsEnabled(entry) ) then
			C_AddOns.DisableAddOn(entry.addon, character)
			CPAPI.Log('%s is off by default and has been switched off. Turn it on under Settings > Modules.', (self:GetInfo(entry)))
		end
	end
end

function Modules:OnDataLoaded()
	self:MigrateFromSettings()
	self:LoadNeeded()
	db:RegisterSafeCallback('OnNewBindings', self.LoadNeeded, self)
	return CPAPI.BurnAfterReading;
end
