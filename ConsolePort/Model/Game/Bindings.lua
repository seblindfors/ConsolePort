local Bindings, _, db, L = CPAPI.EventHandler(ConsolePortBindings), ...; L = db.Locale; db:Register('Bindings', Bindings)
local function client(id) return [[Interface\Icons\]]..id end;
---------------------------------------------------------------
-- Binding handler
---------------------------------------------------------------
do local function click(id, btn) return ('CLICK %s%s:%s'):format(_, id, btn or 'LeftButton') end;

	Bindings.Custom = {
		EasyMotion        = click 'EasyMotionButton';
		Page2             = click('Pager', 2);
		Page3             = click('Pager', 3);
		Page4             = click('Pager', 4);
		Page5             = click('Pager', 5);
		Page6             = click('Pager', 6);
		PetRing           = click 'PetRing';
		RaidCursorFocus   = click 'RaidCursorFocus';
		RaidCursorTarget  = click 'RaidCursorTarget';
		RaidCursorToggle  = click 'RaidCursorToggle';
		TargetRing        = click 'TargetRing';
		UICursorToggle    = click 'Cursor';
		UtilityRing       = click 'UtilityToggle';
		MenuRing          = click 'MenuTrigger';
		UnitMenu          = click 'Unit';
		UnitMenuPlayer    = click ('Unit', 'player');
		UnitMenuTarget    = click ('Unit', 'target');
		QuickMenu         = click 'QuickMenu';
		Toolbar           = click 'ToolbarToggle';
		CustomRing        = click ('UtilityToggle', '(.*)');
		--FocusButton     = click 'FocusButton';
	};

	Bindings.Macroable = { -- enumID, inheritDesc
		MenuRing          = true;
		RaidCursorFocus   = true;
		RaidCursorTarget  = true;
		RaidCursorToggle  = true;
		TargetRing        = true;
		UICursorToggle    = true;
		UnitMenu          = true;
		UnitMenuPlayer    = true;
		UnitMenuTarget    = true;
		QuickMenu         = true;
		Toolbar           = true;
	};
end

---------------------------------------------------------------
-- Special bindings provider
---------------------------------------------------------------
do local function hold(binding) return L.FORMAT_HOLD_BINDING:format(binding) end;

	Bindings.Special = {
		---------------------------------------------------------------
		-- Targeting
		---------------------------------------------------------------
		{	binding = Bindings.Custom.EasyMotion;
			name    = L.NAME_EASY_MOTION;
			desc    = L.DESC_EASY_MOTION;
			image = {
				file  = CPAPI.GetAsset([[Tutorial\UnitHotkey]]);
				width = 256;
				height = 256;
			};
		};
		{	binding = Bindings.Custom.RaidCursorToggle;
			name    = L.NAME_RAID_CURSOR_TOGGLE;
			desc    = L.DESC_RAID_CURSOR;
			image = {
				file  = CPAPI.GetAsset([[Tutorial\RaidCursor]]);
				width = 256;
				height = 256;
			};
		};
		{	binding = Bindings.Custom.RaidCursorFocus;
			name    = L.NAME_RAID_CURSOR_FOCUS;
		};
		{	binding = Bindings.Custom.RaidCursorTarget;
			name    = L.NAME_RAID_CURSOR_TARGET;
		};
		{	binding = Bindings.Custom.TargetRing;
			name    = L.NAME_RING_TARGET;
			desc    = L.DESC_RING_TARGET;
		};
		{	binding = Bindings.Custom.UnitMenu;
			name    = ('%s: %s'):format(PLAYER_OPTIONS_LABEL, DYNAMIC);
			unit    = function()
				local secure = db.UnitMenuSecure;
				return secure and secure:GetPreferredUnit() or 'target';
			end;
			texture = [[Interface\TARGETINGFRAME\targetdead]];
		};
		{	binding = Bindings.Custom.UnitMenuPlayer;
			name    = ('%s: %s'):format(PLAYER_OPTIONS_LABEL, PLAYER);
			unit    = function() return 'player' end;
			texture = [[Interface\TARGETINGFRAME\targetdead]];
		};
		{	binding = Bindings.Custom.UnitMenuTarget;
			name    = ('%s: %s'):format(PLAYER_OPTIONS_LABEL, TARGET);
			unit    = function() return 'target' end;
			texture = [[Interface\TARGETINGFRAME\targetdead]];
		};
		--[[{	name    = hold(FOCUS_CAST_KEY_TEXT);
			binding = Bindings.Custom.FocusButton;
		};]]
		---------------------------------------------------------------
		-- Utility
		---------------------------------------------------------------
		{	binding = Bindings.Custom.UICursorToggle;
			name    = L.NAME_UI_CURSOR_TOGGLE;
		};
		{	binding = Bindings.Custom.UtilityRing;
			name    = L.NAME_RING_UTILITY;
			desc    = L.DESC_RING_UTILITY;
		};
		{	binding = Bindings.Custom.PetRing;
			name    = L.NAME_RING_PET;
			unit    = 'pet';
			desc    = L.DESC_RING_PET;
			texture = [[Interface\ICONS\INV_Box_PetCarrier_01]];
		};
		{	binding = Bindings.Custom.MenuRing;
			name    = L.NAME_RING_MENU;
			desc    = L.DESC_RING_MENU;
		};
		{	binding = Bindings.Custom.QuickMenu;
			name    = L.NAME_QUICK_MENU;
			desc    = L.DESC_QUICK_MENU;
		};
		{	binding = Bindings.Custom.Toolbar;
			name    = L.NAME_TOOLBAR;
			desc    = L.DESC_TOOLBAR;
		};
		---------------------------------------------------------------
		-- Pager
		---------------------------------------------------------------
		{	binding = Bindings.Custom.Page2;
			name    = hold(BINDING_NAME_ACTIONPAGE2);
		};
		{	binding = Bindings.Custom.Page3;
			name    = hold(BINDING_NAME_ACTIONPAGE3);
		};
		{	binding = Bindings.Custom.Page4;
			name    = hold(BINDING_NAME_ACTIONPAGE4);
		};
		{	binding = Bindings.Custom.Page5;
			name    = hold(BINDING_NAME_ACTIONPAGE5);
		};
		{	binding = Bindings.Custom.Page6;
			name    = hold(BINDING_NAME_ACTIONPAGE6);
		};
	};
end

---------------------------------------------------------------
-- Primary bindings provider
---------------------------------------------------------------
Bindings.Proxied = {
	LeftMouseButton   = db.Gamepad.Mouse.Binding.LeftClick;
	RightMouseButton  = db.Gamepad.Mouse.Binding.RightClick;
	ExtraActionButton = 'EXTRAACTIONBUTTON1';
	InteractTarget    = 'INTERACTTARGET';
	Jump              = 'JUMP';
	TargetNearest     = 'TARGETNEARESTENEMY';
	TargetPrevious    = 'TARGETPREVIOUSENEMY';
	TargetScan		  = 'TARGETSCANENEMY';
	ToggleAllBags     = 'OPENALLBAGS';
	ToggleAutoRun     = 'TOGGLEAUTORUN';
	ToggleGameMenu    = 'TOGGLEGAMEMENU';
	ToggleWorldMap    = 'TOGGLEWORLDMAP';
};

-- The restore button lives outside UIParent so hiding the interface cannot hide its binding.
if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and SetUIVisibility then
	local name = 'ConsolePortImmersiveScreenshot'
	local button = CreateFrame('Button', name, WorldFrame, 'SecureHandlerStateTemplate')
	button:RegisterForClicks('AnyUp')
	button:SetAttribute('_onstate-combat', [[if newstate == 'on' then self:ClearBindings() end]])
	RegisterStateDriver(button, 'combat', '[combat] on; off')
	local hidden
	local function restore()
		if not hidden then return end
		hidden = nil
		SetUIVisibility(true)
		if not InCombatLockdown() then button:Execute([[self:ClearBindings()]]) end
		button:UnregisterAllEvents()
	end
	function button:Toggle(restoreKey)
		if hidden then return restore() end
		if InCombatLockdown() then return end
		if restoreKey then
			button:Execute(('self:SetBindingClick(true, %q, %q, "LeftButton")'):format(restoreKey,name))
		end
		hidden = true
		for _,event in ipairs({'PLAYER_REGEN_DISABLED','GAME_PAD_DISCONNECTED','PLAYER_LEAVING_WORLD','PLAYER_LOGOUT'}) do button:RegisterEvent(event) end
		SetUIVisibility(false)
	end
	button:SetScript('OnClick',function() button:Toggle() end)
	button:SetScript('OnEvent',restore)
	table.insert(Bindings.Special,{binding='CLICK '..name..':LeftButton'; name='Immersive Screenshot Mode';})
end

if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	if C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs and C_EquipmentSet.GetEquipmentSetInfo and C_EquipmentSet.UseEquipmentSet then
		local gear=CreateFrame('Button','ConsolePortEquipmentSetRing',UIParent,'SecureHandlerClickTemplate')
		gear:RegisterForClicks('AnyUp')
		table.insert(Bindings.Special,{binding='CLICK ConsolePortEquipmentSetRing:LeftButton',name='Equipment Set Ring'})
	end
	local communication=CreateFrame('Button','ConsolePortCommunicationRing',UIParent,'SecureHandlerClickTemplate')
	communication:RegisterForClicks('AnyUp')
	table.insert(Bindings.Special,{binding='CLICK ConsolePortCommunicationRing:LeftButton',name='Communication Ring'})
	local button = CreateFrame('Button','ConsolePortContextEmotes',UIParent,'SecureHandlerClickTemplate')
	button:RegisterForClicks('AnyUp')
	table.insert(Bindings.Special,{binding='CLICK ConsolePortContextEmotes:LeftButton',name='Emote Ring'})
end

if CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.smartFishingBinding) then
	local fishing = CreateFrame('Button', 'ConsolePortFishingCast', UIParent, 'SecureActionButtonTemplate')
	fishing:RegisterForClicks('AnyUp', 'AnyDown')
	fishing:SetAttribute('type','spell')
	fishing:SetAttribute('spell',131474)
	table.insert(Bindings.Special, {binding = 'CLICK ConsolePortFishingCast:LeftButton'; name = 'Cast fishing';})
	-- The hardware press still runs the original client interaction.
	-- The same key casts outside a Fishing channel.
	local controller = CreateFrame('Frame')
	local castBinding = 'CLICK ConsolePortFishingCast:LeftButton'
	local pending
	local function synchronizeFishing()
		if InCombatLockdown() then
			pending = true
			return
		end
		pending = nil
		ClearOverrideBindings(controller)
		if not db('smartFishingBinding') then return end
		local fishingSpell = C_Spell.GetSpellName(131474)
		local channelName = CPAPI.Scrub(UnitChannelInfo('player'))
		if not fishingSpell or channelName ~= fishingSpell then return end
		local keys = CPAPI.IsCamelotVersion and db.Gamepad:GetBindingKey(castBinding, true) or {GetBindingKey(castBinding)}
		for _, key in ipairs(keys) do
			SetOverrideBinding(controller, false, key, 'INTERACTTARGET')
		end
	end
	local function configureFishing()
		controller:UnregisterAllEvents()
		controller:RegisterEvent('PLAYER_REGEN_ENABLED')
		if db('smartFishingBinding') then
			for _, event in ipairs({'UNIT_SPELLCAST_CHANNEL_START', 'UNIT_SPELLCAST_CHANNEL_STOP',
				'UNIT_SPELLCAST_CHANNEL_UPDATE', 'UNIT_SPELLCAST_INTERRUPTED'}) do
				controller:RegisterUnitEvent(event, 'player')
			end
			controller:RegisterEvent('UPDATE_BINDINGS')
			controller:RegisterEvent('PLAYER_ENTERING_WORLD')
		end
		synchronizeFishing()
	end
	controller:SetScript('OnEvent', function(_, event)
		if event == 'PLAYER_REGEN_ENABLED' then
			if pending then synchronizeFishing() end
		else
			RunNextFrame(synchronizeFishing)
		end
	end)
	db:RegisterCallback('Settings/smartFishingBinding', configureFishing, controller)
	db:RegisterCallback('OnDataLoaded', configureFishing, controller)
end

if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	if CameraZoomOut then
		local camera = CreateFrame('Button', 'ConsolePortCameraClearance', UIParent)
		camera:RegisterForClicks('LeftButtonUp')
		camera:SetScript('OnClick', function()
			CameraZoomOut(2)
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('cameraBack','requested','zoom out', 'unverified') end
		end)
		table.insert(Bindings.Special, {binding = 'CLICK ConsolePortCameraClearance:LeftButton'; name = 'Move camera back';})
	end
	local friendly = CreateFrame('Button', 'ConsolePortFriendlyTarget', UIParent, 'SecureActionButtonTemplate')
	friendly:RegisterForClicks('AnyUp', 'AnyDown')
	friendly:SetAttribute('type', 'macro')
	friendly:SetAttribute('macrotext', '/targetfriendplayer [nohelp][dead]')
	table.insert(Bindings.Special, {binding = 'CLICK ConsolePortFriendlyTarget:LeftButton'; name = 'Keep friendly target or acquire friendly player';})
end
if CPAPI.IsModernVersion then
	local button = CreateFrame('Button', 'ConsolePortClearTarget', UIParent, 'SecureActionButtonTemplate')
	button:RegisterForClicks('AnyUp', 'AnyDown')
	button:SetAttribute('type', 'macro')
	button:SetAttribute('macrotext', '/cleartarget')
	table.insert(Bindings.Special, { binding = 'CLICK ConsolePortClearTarget:LeftButton'; name = 'Clear target'; })
end

Bindings.Primary = {
	---------------------------------------------------------------
	-- Mouse
	---------------------------------------------------------------
	{	binding = Bindings.Proxied.LeftMouseButton;
		name    = KEY_BUTTON1;
		desc    = L.DESC_KEY_BUTTON1;
	};
	{	binding = Bindings.Proxied.RightMouseButton;
		name    = KEY_BUTTON2;
		desc    = L.DESC_KEY_BUTTON2;
	};
	---------------------------------------------------------------
	-- Targeting
	---------------------------------------------------------------
	{	binding = Bindings.Proxied.InteractTarget;
		desc    = L.DESC_INTERACTTARGET;
	};
	{	binding = Bindings.Proxied.TargetScan;
		desc    = L.DESC_TARGETSCANENEMY;
		image = {
			file  = CPAPI.GetAsset([[Tutorial\TargetScan]]);
			width = 512 * 0.65;
			height = 256 * 0.65;
		};
	};
	{	binding = Bindings.Proxied.TargetNearest;
		desc    = L.DESC_TARGETNEARESTENEMY;
		image = {
			file  = CPAPI.GetAsset([[Tutorial\TargetNearest]]);
			width = 512 * 0.65;
			height = 256 * 0.65;
		};
	};
	---------------------------------------------------------------
	-- Movement keys
	---------------------------------------------------------------
	{	binding = Bindings.Proxied.Jump;
		desc    = L.DESC_JUMP;
	};
	{ 	binding = Bindings.Proxied.ToggleAutoRun;
		desc    = L.DESC_TOGGLEAUTORUN;
	};
	---------------------------------------------------------------
	-- Interface
	---------------------------------------------------------------
	{	binding = Bindings.Proxied.ToggleGameMenu;
		desc    = L.DESC_TOGGLEGAMEMENU;
	};
	{	binding = Bindings.Proxied.ToggleAllBags;
		desc    = L.DESC_OPENALLBAGS;
	};
	{	binding = Bindings.Proxied.ToggleWorldMap;
		desc = CPAPI.IsModernVersion and L.DESC_TOGGLEWORLDMAP_RETAIL or L.DESC_TOGGLEWORLDMAP_CLASSIC;
	};
	---------------------------------------------------------------
	-- Camera
	---------------------------------------------------------------
	{	binding = 'CAMERAZOOMIN';
		desc    = L.DESC_CAMERAZOOMIN;
	};
	{	binding = 'CAMERAZOOMOUT';
		desc    = L.DESC_CAMERAZOOMOUT;
	};
	---------------------------------------------------------------
	-- Misc
	---------------------------------------------------------------
	{	binding = Bindings.Proxied.ExtraActionButton;
		name    = BINDING_NAME_EXTRAACTIONBUTTON1:gsub('%d', ''):trim();
		desc    = L.DESC_EXTRAACTIONBUTTON1;
	};
};

for i, set in ipairs(Bindings.Primary) do
	set.name = set.name or GetBindingName(set.binding)
end

if CPAPI.IsCamelotVersion then
	-- Blizzard's gamepad bar keeps Interact and Inspect on reserved
	-- buttons; ConsolePort binds them by clicking those buttons.
	local function reserved(index)
		local frame = GamepadMainActionBarFrame;
		local bars  = frame and frame.PageUnit and frame.PageUnit.actionBars;
		local right = bars and bars.topBar and bars.topBar.Right;
		local button = right and right['ActionButton'..index];
		local name = button and button:GetName()
			or ('GamepadMainActionBarFramePageUnitTopCenteredAnchorTopBarActionButton%d'):format(index + 4);
		return ('CLICK %s:LeftButton'):format(name);
	end

	Bindings.Custom.Interact       = reserved(1);
	Bindings.Custom.Inspect        = reserved(2);
	Bindings.Custom.TargetFriendly = 'GAMEPADLEFTTARGETMODIFIER';
	Bindings.Custom.TargetHostile  = 'GAMEPADRIGHTTARGETMODIFIER';
	Bindings.Custom.TargetAny      = CPAPI.CanTargetAny() and ('CLICK %sTargetAny:LeftButton'):format(_) or nil;
	Bindings.Macroable.Interact    = true;
	Bindings.Macroable.Inspect     = true;

	for _, set in ipairs({
		{	binding = Bindings.Custom.Interact;
			name    = L.NAME_INTERACT;
			desc    = L.DESC_INTERACT;
		};
		{	binding = Bindings.Custom.Inspect;
			name    = L.NAME_INSPECT;
			desc    = L.DESC_INSPECT;
		};
	}) do tinsert(Bindings.Special, set) end

	for index, set in ipairs(Bindings.Primary) do
		if ( set.binding == Bindings.Proxied.TargetNearest ) then
			tinsert(Bindings.Primary, index + 1, {
				binding = Bindings.Custom.TargetFriendly;
				name    = L.NAME_TARGET_FRIENDLY;
				desc    = L.DESC_TARGET_FRIENDLY;
			})
			tinsert(Bindings.Primary, index + 2, {
				binding = Bindings.Custom.TargetHostile;
				name    = L.NAME_TARGET_HOSTILE;
				desc    = L.DESC_TARGET_HOSTILE;
			})
			if Bindings.Custom.TargetAny then
				tinsert(Bindings.Primary, index + 3, {
					binding = Bindings.Custom.TargetAny;
					name    = L.NAME_TARGET_ANY;
					desc    = L.DESC_TARGET_ANY;
				})
			end
			break;
		end
	end
end

Bindings.Dynamic = {
	{	binding = 'TARGETSELF';
		unit    = 'player';
	};
};
for i=1, (MAX_PARTY_MEMBERS or 4) do tinsert(Bindings.Dynamic,
	{	binding = 'TARGETPARTYMEMBER'..i;
		unit    = 'party'..i;
		texture = client('Achievement_PVP_A_0'..i);
	}
) end;

for _, set in ipairs(Bindings.Dynamic) do
	set.name = set.name or GetBindingName(set.binding)
end

---------------------------------------------------------------
-- Get description for custom bindings
---------------------------------------------------------------
do -- Handle custom rings
	local CUSTOM_RING_ICON = [[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\Ring.png]];

	function Bindings:ConvertRingBindingToDisplayName(binding)
		if ( type(binding) == 'string' ) then
			local name = binding:gsub(self.Custom.CustomRing, '%1')
			return ( name ~= binding ) and
				((tonumber(name) and L.FORMAT_RING_NUMERICAL:format(name) or name == '~Consumables' and 'Consumables' or name == 'BattlePets' and 'Battle Pets' or name == '~ContextEmotes' and 'Emote Ring' or name == 'TargetMarkers' and 'Target Markers' or name)) or nil;
		end
	end

	function Bindings:ConvertRingSetIDToDisplayName(setID)
		return (tonumber(setID) == CPAPI.DefaultRingSetID and L.NAME_RING_UTILITY)
			or (tonumber(setID) and L.FORMAT_RING_NUMERICAL:format(setID))
			or (setID == '~Consumables' and 'Consumables' or setID == 'BattlePets' and 'Battle Pets' or setID == '~ContextEmotes' and 'Emote Ring' or setID == 'TargetMarkers' and 'Target Markers' or tostring(setID));
	end

	local function FindBindingInCollection(binding, collection)
		for i, set in ipairs(collection) do
			if (set.binding == binding) then
				return set;
			end
		end
	end

	function Bindings:GetCustomBindingInfo(binding)
		return FindBindingInCollection(binding, self.Special)
			or FindBindingInCollection(binding, self.Primary)
			or FindBindingInCollection(binding, self.Dynamic)
	end

	function Bindings:IsReadOnlyBinding(binding)
		local set = self:GetCustomBindingInfo(binding)
		if set and set.readonly then
			return set.readonly()
		end
		return false;
	end

	function Bindings:GetDescriptionForBinding(binding, useTooltipFormat, tooltipLineLength)
		local set = self:GetCustomBindingInfo(binding)

		if set then
			local desc, image, texture, unit = set.desc, set.image, set.texture, set.unit;
			if ( desc and useTooltipFormat ) then
				desc = CPAPI.FormatLongText(desc, tooltipLineLength)
			end
			if ( image and useTooltipFormat ) then
				image = CPAPI.CreateSimpleTextureMarkup(image.file, image.width, image.height)
			end
			if ( unit and type(texture) ~= 'function' ) then
				local default = texture;
				texture = function(self)
					local getUnit = type(unit) == 'function' and unit or CPAPI.Static(unit);
					local timer   = C_Timer.NewTicker(0.25, function()
						local unitID = getUnit()
						if UnitExists(unitID) then
							return SetPortraitTexture(self, unitID)
						end
						CPAPI.Index(self).SetTexture(self, default)
					end)
					timer:Invoke()
					return function()
						timer:Cancel()
					end;
				end;
				set.texture = texture;
			end
			return desc, image, set.name, texture or self:GetIcon(binding);
		end

		local customRingName = self:ConvertRingBindingToDisplayName(binding)
		if customRingName then
			local desc = useTooltipFormat and CPAPI.FormatLongText(L.DESC_RING_CUSTOM, tooltipLineLength) or L.DESC_RING_CUSTOM;
			return desc, nil, customRingName, self:GetIcon(binding) or CUSTOM_RING_ICON, customRingName;
		end
	end
end

---------------------------------------------------------------
-- Binding icon management
---------------------------------------------------------------
do local function custom(id) return ([[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\%s]]):format(id) end;

	local CustomIcons = {
		Bags      = custom 'Bags.png';
		Chat      = custom 'Chat.blp';
		Group     = custom 'Group.png';
		Jump      = custom 'Jump.png';
		Map       = custom 'Map.png';
		MBLeft    = custom 'LMB.blp';
		MBRight   = custom 'RMB.blp';
		Menu      = custom 'Menu.png';
		Ring      = custom 'Ring.png';
		Run       = custom 'Run.png';
		Target    = custom 'Target';
		TNEnemy   = custom 'Target_Narrow_Enemy.png';
		TNFriend  = custom 'Target_Narrow_Friend.png';
		TWEnemy   = custom 'Target_Wide_Enemy.png';
		TWFriend  = custom 'Target_Wide_Friend.png';
		TWNeutral = custom 'Target_Wide_Neutral.png';
		TWNScan   = custom 'Target_Narrow_Enemy_Wide_Friend.png';
		ZoomIn    = custom 'ZoomIn.blp';
		ZoomOut   = custom 'ZoomOut.blp';
		SHIFT     = custom 'M1.blp';
		CTRL      = custom 'M2.blp';
		ALT       = custom 'M3.blp';
	}; Bindings.CustomIcons = CustomIcons;

	Bindings.DefaultIcons = {
		---------------------------------------------------------------
		CAMERAORSELECTORMOVE               = CustomIcons.MBLeft;
		TURNORACTION                       = CustomIcons.MBRight;
		---------------------------------------------------------------
		CAMERAZOOMIN                       = CustomIcons.ZoomIn;
		CAMERAZOOMOUT                      = CustomIcons.ZoomOut;
		MINIMAPZOOMIN                      = CustomIcons.ZoomIn;
		MINIMAPZOOMOUT                     = CustomIcons.ZoomOut;
		OPENCHAT                           = CustomIcons.Chat;
		---------------------------------------------------------------
		JUMP                               = CustomIcons.Jump;
		TOGGLERUN                          = CustomIcons.Run;
		OPENALLBAGS                        = CustomIcons.Bags;
		TOGGLEGAMEMENU                     = CustomIcons.Menu;
		TOGGLEWORLDMAP                     = CustomIcons.Map;
		---------------------------------------------------------------
		INTERACTTARGET                     = CustomIcons.TWNeutral;
		---------------------------------------------------------------
		TARGETNEARESTENEMY                 = CustomIcons.TWEnemy;
		TARGETPREVIOUSENEMY                = CustomIcons.TWEnemy;
		TARGETSCANENEMY                    = CustomIcons.TNEnemy;
		TARGETNEARESTFRIEND                = CustomIcons.TWFriend;
		TARGETPREVIOUSFRIEND               = CustomIcons.TWFriend;
		TARGETNEARESTENEMYPLAYER           = CustomIcons.TNEnemy;
		TARGETPREVIOUSENEMYPLAYER          = CustomIcons.TNEnemy;
		TARGETNEARESTFRIENDPLAYER          = CustomIcons.TNFriend;
		TARGETPREVIOUSFRIENDPLAYER         = CustomIcons.TNFriend;
		---------------------------------------------------------------
		TARGETPARTYMEMBER1                 = CPAPI.IsModernVersion and client 'Achievement_PVP_A_01';
		TARGETPARTYMEMBER2                 = CPAPI.IsModernVersion and client 'Achievement_PVP_A_02';
		TARGETPARTYMEMBER3                 = CPAPI.IsModernVersion and client 'Achievement_PVP_A_03';
		TARGETPARTYMEMBER4                 = CPAPI.IsModernVersion and client 'Achievement_PVP_A_04';
		TARGETSELF                         = CPAPI.IsModernVersion and client 'Achievement_PVP_A_05';
		TARGETPET                          = client 'Spell_Hunter_AspectOfTheHawk';
		---------------------------------------------------------------
		ATTACKTARGET                       = client 'Ability_SteelMelee';
		STARTATTACK                        = client 'Ability_SteelMelee';
		PETATTACK                          = client 'ABILITY_HUNTER_INVIGERATION';
		FOCUSTARGET                        = client 'Ability_Hunter_MasterMarksman';
		TOGGLECHARACTER0                   = client 'Ability_Warrior_DefensiveStance';
		TOGGLETALENTS                      = client 'INV_Misc_Book_07';
		TOGGLESPELLBOOK                    = [[Interface\SPELLBOOK\Spellbook-Icon]];
		---------------------------------------------------------------
		[Bindings.Custom.EasyMotion]       = CustomIcons.TWNScan;
		[Bindings.Custom.RaidCursorToggle] = CustomIcons.Group;
		[Bindings.Custom.RaidCursorFocus]  = CustomIcons.Group;
		[Bindings.Custom.RaidCursorTarget] = CustomIcons.Group;
		[Bindings.Custom.TargetRing]       = CustomIcons.TNEnemy;
		[Bindings.Custom.UtilityRing]      = client 'INV_Misc_Bag_08';
		[Bindings.Custom.PetRing]          = client 'INV_Box_PetCarrier_01';
		[Bindings.Custom.MenuRing]         = CustomIcons.Menu;
		[Bindings.Custom.UICursorToggle]   = CustomIcons.Menu;
		[Bindings.Custom.QuickMenu]        = CustomIcons.Menu;
		[Bindings.Custom.Toolbar]          = CustomIcons.Menu;
		--[Bindings.Custom.FocusButton]    = client 'VAS_RaceChange';
		---------------------------------------------------------------
	};
	-- Static Retail commands. Spell, item, macro and paged slots supply live textures.
	if CPAPI.IsModernVersion then
		local icons = Bindings.DefaultIcons
		icons.ACTIONPAGE1 = client 'INV_Misc_Book_07'
		icons.ACTIONPAGE2 = client 'INV_Misc_Book_07'
		icons.ACTIONPAGE3 = client 'INV_Misc_Book_07'
		icons.ACTIONPAGE4 = client 'INV_Misc_Book_07'
		icons.ACTIONPAGE5 = client 'INV_Misc_Book_07'
		icons.ACTIONPAGE6 = client 'INV_Misc_Book_07'
		icons.ALLNAMEPLATES = CustomIcons.TWNeutral
		icons.ASSISTTARGET = CustomIcons.TWNeutral
		icons.CENTERCAMERA = client 'INV_Misc_Spyglass_03'
		icons.CHATBOTTOM = CustomIcons.Chat
		icons.CHATPAGEDOWN = CustomIcons.Chat
		icons.CHATPAGEUP = CustomIcons.Chat
		icons.CHECK_FOR_SCOREBOARD = CustomIcons.Group
		icons['CLICK ConsolePortCameraClearance:LeftButton'] = CustomIcons.ZoomOut
		icons['CLICK ConsolePortClearTarget:LeftButton'] = CustomIcons.Target
		icons['CLICK ConsolePortFishingCast:LeftButton'] = client 'Trade_Fishing'
		icons['CLICK ConsolePortFriendlyTarget:LeftButton'] = CustomIcons.TWFriend
		icons['CLICK ConsolePortPager:2'] = client 'INV_Misc_Book_07'
		icons['CLICK ConsolePortPager:3'] = client 'INV_Misc_Book_07'
		icons['CLICK ConsolePortPager:4'] = client 'INV_Misc_Book_07'
		icons['CLICK ConsolePortPager:5'] = client 'INV_Misc_Book_07'
		icons['CLICK ConsolePortPager:6'] = client 'INV_Misc_Book_07'
		icons.COMBATLOGBOTTOM = CustomIcons.Chat
		icons.COMBATLOGPAGEDOWN = CustomIcons.Chat
		icons.COMBATLOGPAGEUP = CustomIcons.Chat
		icons.COMMENTATORFOLLOW1 = CustomIcons.Group
		icons.COMMENTATORFOLLOW10 = CustomIcons.Group
		icons.COMMENTATORFOLLOW10SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW11 = CustomIcons.Group
		icons.COMMENTATORFOLLOW11SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW12 = CustomIcons.Group
		icons.COMMENTATORFOLLOW12SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW1SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW2 = CustomIcons.Group
		icons.COMMENTATORFOLLOW2SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW3 = CustomIcons.Group
		icons.COMMENTATORFOLLOW3SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW4 = CustomIcons.Group
		icons.COMMENTATORFOLLOW4SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW5 = CustomIcons.Group
		icons.COMMENTATORFOLLOW5SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW6 = CustomIcons.Group
		icons.COMMENTATORFOLLOW6SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW7 = CustomIcons.Group
		icons.COMMENTATORFOLLOW7SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW8 = CustomIcons.Group
		icons.COMMENTATORFOLLOW8SNAP = CustomIcons.Group
		icons.COMMENTATORFOLLOW9 = CustomIcons.Group
		icons.COMMENTATORFOLLOW9SNAP = CustomIcons.Group
		icons.COMMENTATORLOOKAT1 = CustomIcons.Group
		icons.COMMENTATORLOOKAT10 = CustomIcons.Group
		icons.COMMENTATORLOOKAT11 = CustomIcons.Group
		icons.COMMENTATORLOOKAT12 = CustomIcons.Group
		icons.COMMENTATORLOOKAT2 = CustomIcons.Group
		icons.COMMENTATORLOOKAT3 = CustomIcons.Group
		icons.COMMENTATORLOOKAT4 = CustomIcons.Group
		icons.COMMENTATORLOOKAT5 = CustomIcons.Group
		icons.COMMENTATORLOOKAT6 = CustomIcons.Group
		icons.COMMENTATORLOOKAT7 = CustomIcons.Group
		icons.COMMENTATORLOOKAT8 = CustomIcons.Group
		icons.COMMENTATORLOOKAT9 = CustomIcons.Group
		icons.COMMENTATORLOOKATNONE = CustomIcons.Group
		icons.COMMENTATORMOVESPEEDDECREASE = CustomIcons.Group
		icons.COMMENTATORMOVESPEEDINCREASE = CustomIcons.Group
		icons.COMMENTATORRESET = CustomIcons.Group
		icons.COMMENTATORRESETZOOM = CustomIcons.Group
		icons.COMMENTATORZOOMIN = CustomIcons.Group
		icons.COMMENTATORZOOMOUT = CustomIcons.Group
		icons.COPYTOOLTIP = client 'INV_Misc_Wrench_01'
		icons.CYCLEFOLLOWTRANSITONSPEED = CustomIcons.Group
		icons.DISMOUNT = client 'INV_Misc_Wrench_01'
		icons.DUMPMOVEMENTCAPTURE = client 'INV_Misc_Wrench_01'
		icons.FLIPCAMERAYAW = client 'INV_Misc_Spyglass_03'
		icons.FOCUSARENA1 = CustomIcons.TWNeutral
		icons.FOCUSARENA2 = CustomIcons.TWNeutral
		icons.FOCUSARENA3 = CustomIcons.TWNeutral
		icons.FOCUSARENA4 = CustomIcons.TWNeutral
		icons.FOCUSARENA5 = CustomIcons.TWNeutral
		icons.FOLLOWTARGET = CustomIcons.TNFriend
		icons.FORCEFOLLOWTRANSITON = CustomIcons.Group
		icons.FRIENDNAMEPLATES = CustomIcons.Group
		icons.FSTACK = client 'INV_Misc_Wrench_01'
		icons.HOUSING_BASICDECOR_ROTATELEFT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_BASICDECOR_ROTATERIGHT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_BACK = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_DOWN = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_FORWARD = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_LEFT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_RIGHT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_ROTATELEFT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_ROTATERIGHT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_SCALEDOWN = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_SCALEUP = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORINCREMENT_UP = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORROTATESUBMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORROTATION_NEXTAXIS = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORSCALESUBMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_EXPERTDECORTRANSLATESUBMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_DOWN = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_LEFT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_RIGHT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_UP = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_ZOOM_IN = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTCAMERA_ZOOM_OUT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTFLOOR_DOWN = client 'INV_Misc_Wrench_01'
		icons.HOUSING_LAYOUTFLOOR_UP = client 'INV_Misc_Wrench_01'
		icons.HOUSING_REMOVEDECOR = client 'INV_Misc_Wrench_01'
		icons.HOUSING_ROTATEROOMLEFT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_ROTATEROOMRIGHT = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEBASICDECORMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLECLEANUPMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLECUSTOMIZEMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEDECORGRIDVISIBILITY = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEDECORNUDGEMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEDECORSNAPMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEEDITOR = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEEXPERTDECORMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLEEXTERIORCUSTOMIZEMODE = client 'INV_Misc_Wrench_01'
		icons.HOUSING_TOGGLELAYOUTMODE = client 'INV_Misc_Wrench_01'
		icons.INTERACTMOUSEOVER = CustomIcons.TWNeutral
		icons.ITEMCOMPARISONCYCLING = client 'INV_Misc_Wrench_01'
		icons.MASTERVOLUMEDOWN = client 'INV_Misc_Wrench_01'
		icons.MASTERVOLUMEUP = client 'INV_Misc_Wrench_01'
		icons.MOVEANDSTEER = CustomIcons.Run
		icons.MOVEBACKWARD = CustomIcons.Run
		icons.MOVEFORWARD = CustomIcons.Run
		icons.NAMEPLATES = CustomIcons.TWNeutral
		icons.NEXTACTIONPAGE = client 'INV_Misc_Book_07'
		icons.NEXTVIEW = client 'INV_Misc_Spyglass_03'
		icons.OPENCHATSLASH = CustomIcons.Chat
		icons.PINGASSIST = client 'INV_Misc_Horn_03'
		icons.PINGATTACK = client 'Ability_SteelMelee'
		icons.PINGONMYWAY = client 'INV_Misc_Horn_03'
		icons.PINGWARNING = client 'INV_Misc_Horn_03'
		icons.PITCHDOWN = CustomIcons.Run
		icons.PITCHUP = CustomIcons.Run
		icons.PREVIOUSACTIONPAGE = client 'INV_Misc_Book_07'
		icons.PREVVIEW = client 'INV_Misc_Spyglass_03'
		icons.RAIDTARGET1 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_1]]
		icons.RAIDTARGET2 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_2]]
		icons.RAIDTARGET3 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_3]]
		icons.RAIDTARGET4 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_4]]
		icons.RAIDTARGET5 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_5]]
		icons.RAIDTARGET6 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_6]]
		icons.RAIDTARGET7 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_7]]
		icons.RAIDTARGET8 = [[Interface\TargetingFrame\UI-RaidTargetingIcon_8]]
		icons.RAIDTARGETNONE = CustomIcons.Target
		icons.RELOADUI = client 'INV_Misc_Wrench_01'
		icons.REPEATCONSOLECOMMAND = client 'INV_Misc_Wrench_01'
		icons.REPLY = CustomIcons.Chat
		icons.REPLY2 = CustomIcons.Chat
		icons.RESETVIEW1 = client 'INV_Misc_Spyglass_03'
		icons.RESETVIEW2 = client 'INV_Misc_Spyglass_03'
		icons.RESETVIEW3 = client 'INV_Misc_Spyglass_03'
		icons.RESETVIEW4 = client 'INV_Misc_Spyglass_03'
		icons.RESETVIEW5 = client 'INV_Misc_Spyglass_03'
		icons.RESET_SCORE_COUNT = CustomIcons.Group
		icons.SAVEVIEW1 = client 'INV_Misc_Spyglass_03'
		icons.SAVEVIEW2 = client 'INV_Misc_Spyglass_03'
		icons.SAVEVIEW3 = client 'INV_Misc_Spyglass_03'
		icons.SAVEVIEW4 = client 'INV_Misc_Spyglass_03'
		icons.SAVEVIEW5 = client 'INV_Misc_Spyglass_03'
		icons.SCREENSHOT = client 'INV_Misc_Wrench_01'
		icons.SETVIEW1 = client 'INV_Misc_Spyglass_03'
		icons.SETVIEW2 = client 'INV_Misc_Spyglass_03'
		icons.SETVIEW3 = client 'INV_Misc_Spyglass_03'
		icons.SETVIEW4 = client 'INV_Misc_Spyglass_03'
		icons.SETVIEW5 = client 'INV_Misc_Spyglass_03'
		icons.SITORSTAND = CustomIcons.Run
		icons.STARTAUTORUN = CustomIcons.Run
		icons.STOPATTACK = client 'Ability_SteelMelee'
		icons.STOPAUTORUN = CustomIcons.Run
		icons.STOPCASTING = client 'INV_Misc_Wrench_01'
		icons.STRAFELEFT = CustomIcons.Run
		icons.STRAFERIGHT = CustomIcons.Run
		icons.SWAPUNITFRAMES = CustomIcons.Group
		icons.TARGETARENA1 = CustomIcons.TWNeutral
		icons.TARGETARENA2 = CustomIcons.TWNeutral
		icons.TARGETARENA3 = CustomIcons.TWNeutral
		icons.TARGETARENA4 = CustomIcons.TWNeutral
		icons.TARGETARENA5 = CustomIcons.TWNeutral
		icons.TARGETFOCUS = CustomIcons.TWNeutral
		icons.TARGETLASTHOSTILE = CustomIcons.TWNeutral
		icons.TARGETLASTTARGET = CustomIcons.TWNeutral
		icons.TARGETMOUSEOVER = CustomIcons.TWNeutral
		icons.TARGETPARTYPET1 = client 'INV_Box_PetCarrier_01'
		icons.TARGETPARTYPET2 = client 'INV_Box_PetCarrier_01'
		icons.TARGETPARTYPET3 = client 'INV_Box_PetCarrier_01'
		icons.TARGETPARTYPET4 = client 'INV_Box_PetCarrier_01'
		icons.TARGETTALKER = CustomIcons.TWNeutral
		icons.TEAM_1_ADD_SCORE = CustomIcons.Group
		icons.TEAM_1_REMOVE_SCORE = CustomIcons.Group
		icons.TEAM_2_ADD_SCORE = CustomIcons.Group
		icons.TEAM_2_REMOVE_SCORE = CustomIcons.Group
		icons.TEXT_TO_SPEECH_STOP = CustomIcons.Chat
		icons.TOGGLEACHIEVEMENT = CustomIcons.Menu
		icons.TOGGLEACTIONBARLOCK = client 'INV_Misc_Book_07'
		icons.TOGGLEANIMKITDISPLAY = client 'INV_Misc_Wrench_01'
		icons.TOGGLEAUTORUN = CustomIcons.Run
		icons.TOGGLEAUTOSELFCAST = client 'INV_Misc_Book_07'
		icons.TOGGLEBACKPACK = CustomIcons.Bags
		icons.TOGGLEBAG1 = CustomIcons.Bags
		icons.TOGGLEBAG2 = CustomIcons.Bags
		icons.TOGGLEBAG3 = CustomIcons.Bags
		icons.TOGGLEBAG4 = CustomIcons.Bags
		icons.TOGGLEBATTLEFIELDMINIMAP = CustomIcons.Map
		icons.TOGGLECAMERACOLLISION = CustomIcons.Group
		icons.TOGGLECHARACTER2 = CustomIcons.Menu
		icons.TOGGLECHARACTER4 = CustomIcons.Menu
		icons.TOGGLECHATTAB = CustomIcons.Menu
		icons.TOGGLECOLLECTIONS = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLECTIONSHEIRLOOM = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLECTIONSMOUNTJOURNAL = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLECTIONSPETJOURNAL = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLECTIONSTOYBOX = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLECTIONSWARDROBE = client 'inv_misc_enggizmos_19'
		icons.TOGGLECOLLISION = client 'INV_Misc_Wrench_01'
		icons.TOGGLECOLLISIONDISPLAY = client 'INV_Misc_Wrench_01'
		icons.TOGGLECOMMENTATOR = client 'INV_Misc_Wrench_01'
		icons.TOGGLECOOLDOWNVIEWERSETTINGS = CustomIcons.Menu
		icons.TOGGLECURRENCY = CustomIcons.Menu
		icons.TOGGLECUSTOMIZATIONDEBUGINFO = client 'INV_Misc_Wrench_01'
		icons.TOGGLEDEBUGAIDISPLAY = client 'INV_Misc_Wrench_01'
		icons.TOGGLEDUNGEONSANDRAIDS = [[Interface\LFGFRAME\UI-LFG-PORTRAIT]]
		icons.TOGGLEENCOUNTERJOURNAL = client 'INV_Misc_Book_07'
		icons.TOGGLEFPS = client 'INV_Misc_Wrench_01'
		icons.TOGGLEFRIENDSTAB = CustomIcons.Group
		icons.TOGGLEGARRISONLANDINGPAGE = CustomIcons.Menu
		icons.TOGGLEGRAPHICSSETTINGS = client 'INV_Misc_Wrench_01'
		icons.TOGGLEGROUPFINDER = [[Interface\LFGFRAME\UI-LFG-PORTRAIT]]
		icons.TOGGLEGUILDTAB = CustomIcons.Group
		icons.TOGGLEHOUSINGDASHBOARD = CustomIcons.Menu
		icons.TOGGLEMINIMAP = CustomIcons.Map
		icons.TOGGLEMUSIC = client 'INV_Misc_Wrench_01'
		icons.TOGGLEPERFORMANCEVALUES = client 'INV_Misc_Wrench_01'
		icons.TOGGLEPERFORMANCEVALUES_OLD = client 'INV_Misc_Wrench_01'
		icons.TOGGLEPETBOOK = client 'INV_Box_PetCarrier_01'
		icons.TOGGLEPINGLISTENER = client 'INV_Misc_Horn_03'
		icons.TOGGLEPINGTARGET = client 'INV_Misc_Horn_03'
		icons.TOGGLEPLAYERBOUNDS = client 'INV_Misc_Wrench_01'
		icons.TOGGLEPORTALS = client 'INV_Misc_Wrench_01'
		icons.TOGGLEPROFESSIONBOOK = client 'INV_Misc_Book_07'
		icons.TOGGLEQUESTLOG = client 'INV_Misc_Note_01'
		icons.TOGGLEQUICKJOINTAB = CustomIcons.Menu
		icons.TOGGLERAIDTAB = CustomIcons.Group
		icons.TOGGLEREAGENTBAG1 = CustomIcons.Bags
		icons.TOGGLESELFHIGHLIGHT = client 'INV_Misc_Wrench_01'
		icons.TOGGLESHEATH = CustomIcons.Run
		icons.TOGGLESMOOTHFOLLOWTRANSITIONS = CustomIcons.Group
		icons.TOGGLESOCIAL = CustomIcons.Group
		icons.TOGGLESOUND = client 'INV_Misc_Wrench_01'
		icons.TOGGLESTATISTICS = CustomIcons.Menu
		icons.TOGGLESTATS = client 'INV_Misc_Wrench_01'
		icons.TOGGLETEXTTOSPEECH = CustomIcons.Menu
		icons.TOGGLETRIS = client 'INV_Misc_Wrench_01'
		icons.TOGGLEUI = client 'INV_Misc_Wrench_01'
		icons.TOGGLEWHOTAB = CustomIcons.Menu
		icons.TOGGLEWINDDEBUGMENU = client 'INV_Misc_Wrench_01'
		icons.TOGGLEWINDOWED = client 'INV_Misc_Wrench_01'
		icons.TOGGLEWORLDMAPSIZE = CustomIcons.Map
		icons.TOGGLEWORLDSTATESCORES = CustomIcons.Menu
		icons.TOGGLE_FRAME_LOCK = CustomIcons.Group
		icons.TOGGLE_SMART_CAMERA = CustomIcons.Group
		icons.TOGGLE_SMART_CAMERA_LOCK = CustomIcons.Group
		icons.TOGGLE_VOICE_PUSH_TO_TALK = CustomIcons.Chat
		icons.TOGGLE_VOICE_SELF_DEAFEN = CustomIcons.Chat
		icons.TOGGLE_VOICE_SELF_MUTE = CustomIcons.Chat
		icons.TURNLEFT = CustomIcons.Run
		icons.TURNRIGHT = CustomIcons.Run
		icons.VEHICLEAIMDECREMENT = client 'Ability_Mount_RidingHorse'
		icons.VEHICLEAIMDOWN = client 'Ability_Mount_RidingHorse'
		icons.VEHICLEAIMINCREMENT = client 'Ability_Mount_RidingHorse'
		icons.VEHICLEAIMUP = client 'Ability_Mount_RidingHorse'
		icons.VEHICLEEXIT = client 'Ability_Mount_RidingHorse'
		icons.VEHICLENEXTSEAT = client 'Ability_Mount_RidingHorse'
		icons.VEHICLEPREVSEAT = client 'Ability_Mount_RidingHorse'
	end
	Bindings.DefaultIcons['CLICK ConsolePortCommunicationRing:LeftButton'] = Bindings.CustomIcons.Chat
	-- Named ring shortcuts share these defaults with nested slices and the editor.
	-- The saved binding icon table takes precedence over every default.
	local gearIcon=client 'INV_Helmet_08'
	Bindings.DefaultIcons['CLICK ConsolePortEquipmentSetRing:LeftButton'] = gearIcon
	for setID, icon in pairs({
		['~Equipment'] = gearIcon;
		['~Communication'] = Bindings.CustomIcons.Chat;
		['~Consumables'] = client 'INV_Potion_51';
		Smart         = client 'INV_Misc_Spyglass_03';
		Travel        = client 'INV_Misc_Rune_01';
		Mounts        = client 'Ability_Mount_RidingHorse';
		Addons        = (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateaddons) and client 'inv_gizmo_03' or nil;
		BattlePets    = (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratepets) and client 'PetJournalPortrait' or nil;
		Professions   = client 'INV_Misc_Wrench_01';
		Pings         = client 'INV_Misc_Horn_03';
		TargetMarkers = [[Interface\TargetingFrame\UI-RaidTargetingIcon_8]];
	}) do
		local binding = Bindings.Custom.UtilityRing:gsub('LeftButton$', setID)
		Bindings.DefaultIcons[binding] = icon
	end
end

if CPAPI.IsCamelotVersion then
	Bindings.DefaultIcons[Bindings.Custom.Interact]       = client 'INV_Misc_Note_01';
	Bindings.DefaultIcons[Bindings.Custom.Inspect]        = client 'INV_Misc_Spyglass_03';
	Bindings.DefaultIcons[Bindings.Custom.TargetFriendly] = Bindings.CustomIcons.TWNScan;
	Bindings.DefaultIcons[Bindings.Custom.TargetHostile]  = Bindings.CustomIcons.TWNScan;
	if Bindings.Custom.TargetAny then
		Bindings.DefaultIcons[Bindings.Custom.TargetAny] = Bindings.CustomIcons.TWNScan;
	end
end

function Bindings:OnDataLoaded()
	if CPAPI.IsCamelotVersion then
		local specialIcons={['Primary Special']=client 'Ability_Warrior_HeroicStrike', ['Secondary Special']=client 'Ability_Warrior_ShieldBash'}
		for i=1,GetNumBindings() do
			local command=GetBinding(i)
			if command and not self.DefaultIcons[command] then
				local icon=specialIcons[GetBindingName(command)]
				if icon then self.DefaultIcons[command]=icon end
			end
		end
	end
	self.Icons = CPAPI.Proxy(ConsolePortBindingIcons or {}, self.DefaultIcons)
	db:Save('Bindings/Icons', 'ConsolePortBindingIcons')
	return CPAPI.BurnAfterReading;
end

function Bindings:GetIcon(bindingID)
	return self.Icons[bindingID];
end

function Bindings:SetIcon(bindingID, icon)
	self.Icons[bindingID] = icon;
	db:TriggerEvent('OnBindingIconChanged', bindingID, self.Icons[bindingID])
end

function Bindings:GetIconProvider()
	if not self.IconProvider then
		self.IconProvider = self:CreateIconDataProvider()
	end
	return self.IconProvider;
end

function Bindings:ReleaseIconProvider()
	if self.IconProvider then
		self.IconProvider:Release();
		self.IconProvider = nil;
		collectgarbage()
	end
end

---------------------------------------------------------------
do -- Icon provider (see FrameXML\IconDataProvider.lua)
---------------------------------------------------------------
	local IconDataProvider = CreateFromMixins(IconDataProviderMixin);

	local function FillOutExtraIconsWithCustomIcons(extraIcons)
		for _, customTexture in db.table.spairs(Bindings.CustomIcons) do
			tinsert(extraIcons, customTexture)
		end
		return extraIcons;
	end

	function IconDataProvider:Init(type, extraIconsOnly, requestedIconTypes)
		type = type or IconDataProviderExtraType.None;

		local extraAll, extraSpells, extraItems = FillOutExtraIconsWithCustomIcons({}), {}, {};
		if IconDataProviderMixin.FillOutExtraIconsMapWithSpells then
			Mixin(extraSpells, IconDataProviderMixin);
			extraSpells:Init(IconDataProviderExtraType.Spellbook, true, true)
		else
			IconDataProviderMixin.Init(extraSpells, IconDataProviderExtraType.Spellbook, true, true)
		end
		if IconDataProviderMixin.FillOutExtraIconsMapWithEquipment then
			Mixin(extraItems, IconDataProviderMixin);
			extraItems:Init(IconDataProviderExtraType.Equipment, true, true)
		else
			IconDataProviderMixin.Init(extraItems, IconDataProviderExtraType.Equipment, true, true)
		end
		tAppendAll(extraAll, extraSpells.extraIcons)
		tAppendAll(extraAll, extraItems.extraIcons)

		self.extraIconsExt = {
			[IconDataProviderIconType.Spell] = extraSpells.extraIcons;
			[IconDataProviderIconType.Item]  = extraItems.extraIcons;
			[IconDataProviderIconType.Spell + IconDataProviderIconType.Item] = extraAll;
		};

		IconDataProviderMixin.Init(self, type, extraIconsOnly, requestedIconTypes)
		self:SetIconTypes(self.requestedIconTypes)
	end

	function IconDataProvider:ShouldShowExtraIcons()
		return self.extraIconType == IconDataProviderExtraType.None
			or IconDataProviderMixin.ShouldShowExtraIcons(self)
	end

	function IconDataProvider:SetIconTypes(iconTypes)
		IconDataProviderMixin.SetIconTypes(self, iconTypes)
		self.extraIcons = self.extraIconsExt[Accumulate(self.requestedIconTypes)]
	end

	function IconDataProvider:SetSearchQuery(query)
		self.searchQuery = query and tostring(query):lower() or nil;
		self.searchCache = {};
	end

	function IconDataProvider:GetNumIcons()
		local numIcons = IconDataProviderMixin.GetNumIcons(self)
		if not self.searchQuery then
			return numIcons;
		end
		return #self:GetSearchCache(numIcons);
	end

	function IconDataProvider:GetSearchCache(numIcons)
		if not next(self.searchCache) then
			for i = 1, numIcons do
				local icon = tostring(IconDataProviderMixin.GetIconByIndex(self, i))
				if icon:lower():find(self.searchQuery, 1, true) then
					tinsert(self.searchCache, icon)
				end
			end
		end
		return self.searchCache;
	end

	function IconDataProvider:GetIconByIndex(index)
		if self.searchQuery then
			return self:GetSearchCache(self:GetNumIcons())[index];
		end
		return IconDataProviderMixin.GetIconByIndex(self, index);
	end

	function Bindings:CreateIconDataProvider(...)
		return CreateAndInitFromMixin(IconDataProvider, ...);
	end
end
