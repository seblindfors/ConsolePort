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
			{ id = 'Default';         name = DEFAULT };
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

function Modules:SetEnabled(entry, enabled)
	if enabled then
		C_AddOns.EnableAddOn(entry.addon, self:GetCharacter())
	else
		C_AddOns.DisableAddOn(entry.addon, self:GetCharacter())
	end
	self:OnEnableChanged(entry, not not enabled)
end

function Modules:Load(entry)
	if self:IsLoaded(entry) then return true end;
	local ok, loaded, reason = pcall(C_AddOns.LoadAddOn, entry.addon)
	if CPAPI.JournalCheckpoint then
		local registered=not not self:IsLoaded(entry)
		CPAPI.JournalCheckpoint('module',not ok and 'rejected' or registered and 'observed' or 'incomplete',true,registered,entry.addon)
	end
	if not ok or not loaded then
		local cause = ok and (_G['ADDON_'..tostring(reason)] or tostring(reason)) or tostring(loaded)
		CPAPI.OptionalFault(entry.addon,cause)
		return false
	end
	return true
end

function Modules:PromptReload(entry)
	CPAPI.Popup('ConsolePort_Module_Reload', {
		text      = L('%s will be disabled the next time the interface is reloaded.', (self:GetInfo(entry)));
		button1   = RELOADUI;
		button2   = CANCEL;
		timeout   = 0;
		showAlert = 1;
		OnAccept  = ReloadUI;
	})
end

function Modules:OnEnableChanged(entry, enabled)
	if enabled then
		db:RunSafeKey(entry, self.LoadIfEnabled, self, entry)
	elseif self:IsLoaded(entry) then
		self:PromptReload(entry)
	end
end

function Modules:LoadIfEnabled(entry)
	if self:IsEnabled(entry) then return self:Load(entry) end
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

-- Missing markers belong to legacy saves. A malformed marker gives us no
-- basis for rewriting the player's AddOns list.
local function migrationRevision(value)
	if value == nil then return 0 end
	local version = tonumber(value)
	if version and version >= 0 and version < math.huge and version == math.floor(version) then
		return version
	end
end

function Modules:MigrateFromSettings()
	if not ConsolePortSettings then return end;
	local account = migrationRevision(ConsolePortSettings.moduleStateVersion)
	local versions = ConsolePortSettings.moduleStateCharacters
	if not account or (versions ~= nil and type(versions) ~= 'table') then
		return CPAPI.Log('Module selection migration skipped: invalid saved migration record.')
	end
	local character = self:GetCharacter()
	local revision = migrationRevision(versions and character and versions[character])
	if not revision then
		return CPAPI.Log('Module selection migration skipped: invalid character migration revision.')
	end
	self:RestoreSavedSelection(account)
	if character and revision < MODULE_STATE_VERSION then
		versions = versions or {};
		ConsolePortSettings.moduleStateCharacters = versions;
		versions[character] = MODULE_STATE_VERSION;
	end
end

-- Once per account: carry the deprecated module variables onto the addon list.
function Modules:RestoreSavedSelection(account)
	if ( account >= 1 ) then return end;

	for id, deprecated in pairs(self.Deprecated) do
		local varID, default = deprecated[1], deprecated[2];
		local saved;
		for _, source in ipairs({ConsolePortSettings, ConsolePortCharacterSettings}) do
			if ( source and source[varID] ~= nil ) then
				saved = source[varID];
				source[varID] = nil;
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
			elseif ( saved ~= nil ) then
				C_AddOns.DisableAddOn(entry.addon)
			end
		end
	end

	ConsolePortSettings.moduleStateVersion = 1;
	CPAPI.Log('Module selection now lives in the AddOns list; your modules were restored there.')
end

function Modules:OnDataLoaded()
	self:MigrateFromSettings()
	for _, entry in self:Enumerate() do
		if self:IsEnabled(entry) then
			self:Load(entry)
		end
	end
	return CPAPI.BurnAfterReading;
end
