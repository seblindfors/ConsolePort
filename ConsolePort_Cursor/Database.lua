local _, Data, env = CPAPI.LinkEnv(...)
local MODID_SELECT = { SHIFT = SHIFT_KEY_TEXT, CTRL = CTRL_KEY_TEXT, ALT = ALT_KEY_TEXT, [0] = NONE };

---------------------------------------------------------------
-- Add variables to config
---------------------------------------------------------------
ConsolePort:AddVariables({
	_('Interface Cursor', INTERFACE_LABEL, 2);
	UIenablePopups = _{Data.Bool(true);
		name = 'Enable Popups';
		desc = 'Allow cursor to interact with and show preference for popups and static dialogs.';
		advd = true;
	};
	UIenableGroupLoot = _{Data.Bool(true);
		name = 'Enable Group Loot';
		desc = 'Allow cursor to interact with and show preference for group loot frames.';
		advd = true;
	};
	UIpointerAnimation = _{Data.Bool(true);
		name = 'Enable Animation';
		desc = 'Pointer arrow rotates in the direction of travel.';
		advd = true;
	};
	UIpointerSound = _{Data.Bool(true);
		name = 'Enable Sound';
		desc = 'Play a sound when the pointer arrow reaches its destination.';
		advd = true;
	};
	UIpointerDefaultIcon = _{Data.Bool(true);
		name = 'Show Default Button';
		desc = 'Show the default mouse action button.';
		advd = true;
	};
	UIaccessUnlimited = _{Data.Bool(false); hide = true; personalRetained = true; };
	UIalgoOptimize = _{Data.Bool(true);
		name = 'Optimize Algorithm';
		desc = 'Use optimized pathfinding algorithm for cursor movement.';
		note = 'Disabling this may cause worse performance with many panels open.';
		advd = true;
	};
	UIshowOnDemand = _{Data.Bool(false); hide = true; personalRetained = true; };
	UIholdRepeatDisable = _{Data.Bool(false); hide = true; personalRetained = true; };
	UIholdRepeatDelay = _{Data.Number(.125, 0.025);
		name = 'Repeated Movement Delay';
		desc = 'Delay until a movement is repeated, when holding down a direction, in seconds.';
		deps = { UIholdRepeatDisable = false };
		advd = true;
	};
	UIholdRepeatDelayFirst = _{Data.Number(.125, 0.025);
		name = 'Repeated Movement First Delay';
		desc = 'Delay until the first movement is repeated, when holding down a direction, in seconds.';
		deps = { UIholdRepeatDisable = false };
		advd = true;
	};
	UIleaveCombatDelay = _{Data.Number(0.5, 0.1);
		name = 'Reactivation Delay';
		desc = 'Delay before reactivating interface cursor after leaving combat, in seconds.';
		note = 'Delay is doubled if you are dead.';
		advd = true;
	};
	UIpointerSize = _{Data.Number(22, 2, true);
		name = 'Pointer Size';
		desc = 'Size of pointer arrow, in pixels.';
		advd = true;
	};
	UIpointerOffset = _{Data.Number(-2, 1);
		name = 'Pointer Offset';
		desc = 'Offset of pointer arrow, from the selected node center, in pixels.';
		advd = true;
	};
	UItravelTime = _{Data.Range(4, 1, 1, 10);
		name = 'Travel Time';
		desc = 'How long the cursor should take to transition from one node to another.';
		note = 'Higher is slower.';
		advd = true;
	};
	UICursorLeftClick = _{Data.Button('PAD1');
		name = KEY_BUTTON1;
		desc = 'Button to replicate left click. This is the primary interface action.';
		note = 'While held down, can simulate dragging by clicking on the directional pad.';
	};
	UICursorRightClick = _{Data.Button('PAD3');
		name = KEY_BUTTON2;
		desc = 'Button to replicate right click. This is the secondary interface action.';
		note = 'This button is necessary to use or sell an item directly from your bags.';
	};
	UICursorSpecial = _{Data.Button('PAD4');
		name = 'Context Button';
		desc = 'Button to handle contextual actions, such as adding items to the utility ring.';
	};
	UICursorCancel = _{Data.Button('PAD2');
		name = 'Cancel Button';
		desc = 'Button to handle cancel actions, such as exiting menus.';
	};
	UImodifierCommands = _{Data.Map('SHIFT', MODID_SELECT);
		name = 'Command Modifier';
		desc = 'Which modifier to use for modified commands.';
		note = 'The modifier can be used to scroll together with the directional pad.';
	};
	UImodifierNudge = _{Data.Map('CTRL', MODID_SELECT);
		name = 'Nudge Modifier';
		desc = 'Which modifier to use for nudging the cursor.';
		note = 'The modifier can be used to nudge the cursor position with the directional pad.';
	};
})

---------------------------------------------------------------
-- Standalone frame stack
---------------------------------------------------------------
-- This list aims to contain all the frames, popups, panels
-- that are not caught by frame managers (e.g. UIPanelWindows),
-- and exist within the FrameXML code in some shape or form. 

env.StandaloneFrameStack = {
	'ContainerFrameCombinedBags';
	'CovenantPreviewFrame';
	'EngravingFrame';
	'EquipmentFlyoutFrame';
	'GroupLootHistoryFrame';
	'LFGDungeonReadyPopup';
	'OpenMailFrame';
	'PetBattleFrame';
	'ReadyCheckFrame';
	'SplashFrame';
	'StackSplitFrame';
	'UIWidgetCenterDisplayFrame';
};

env.UnlimitedFrameStack = {
	UIParent;
	DropDownList1;
	DropDownList2;
};

if CPAPI.IsRetailVersion then
	for _, name in ipairs({'PVPQueueFrame', 'LootFrame', 'QuestFrame', 'GossipFrame', 'MerchantFrame', 'MailFrame', 'BankFrame', 'ItemTextFrame', 'AuctionHouseFrame', 'ProfessionsFrame', 'ProfessionsCustomerOrdersFrame',
		'ArchaeologyFrame', 'ItemSocketingFrame', 'TransmogFrame', 'DelvesCompanionConfigurationFrame', 'HouseEditorFrame'}) do
		tinsert(env.StandaloneFrameStack, name)
	end
end

if CPAPI.IsCamelotVersion then
	-- Only existing frames become candidates; never load a Blizzard interface to navigate it.
	env.ForeverPanelRoots = {
		'SettingsPanel', 'GameMenuFrame', 'OpenMailFrame', 'MailFrame', 'BankFrame', 'MerchantFrame', 'AuctionHouseFrame',
		'ProfessionsFrame', 'ProfessionsBookFrame', 'PlayerSpellsFrame', 'CharacterFrame',
		'QuestLogFrame', 'WorldMapFrame', 'LFGParentFrame', 'PVEFrame', 'PVPUIFrame',
		'PVPMatchScoreboard', 'ContainerFrameCombinedBags', 'ArchaeologyFrame', 'ItemSocketingFrame', 'CollectionsJournal',
	};
	for _, name in ipairs(env.ForeverPanelRoots) do
		if name ~= 'OpenMailFrame' and name ~= 'ContainerFrameCombinedBags' then
			tinsert(env.StandaloneFrameStack, name)
		end
	end
end

env.StaticPopupStack = {};
env.GroupLootStack   = {'BonusRollFrame'};

for i=1, (NUM_CONTAINER_FRAMES   or 13) do tinsert(env.StandaloneFrameStack, 'ContainerFrame'..i) end
for i=1, (NUM_GROUP_LOOT_FRAMES  or 4)  do tinsert(env.GroupLootStack,       'GroupLootFrame'..i) end
for i=1, (STATICPOPUP_NUMDIALOGS or 4)  do tinsert(env.StaticPopupStack,     'StaticPopup'..i)    end

---------------------------------------------------------------
-- Frame management resources
---------------------------------------------------------------

-- Managers are periodically scanned by the frame stack handler
-- to add new frames to the registry. The table is associative
-- if the value is true, and indexed if the value is false.
env.FrameManagers = { -- table, isAssociative
	[UIPanelWindows]  = true;
	[UISpecialFrames] = false;
	[UIMenus]         = false;
};

-- Pipelines are hooked by the frame stack handler to add new
-- frames to the registry as they pass through the pipeline.
-- Global references are hooked by name, and methods are hooked
-- by name and method name.
env.FramePipelines = { -- global ref, bool or method
	ShowUIPanel             = false;
	StaticPopupSpecial_Show = false;
	HelpTipTemplateMixin    = 'Init';
};

---------------------------------------------------------------
-- Node management resources
---------------------------------------------------------------
-- Deferred Blizzard addon hooks; pcall-wrapped so one bad hook
-- does not take the rest of the load callback with it.
function env.OnAddonLoaded(addOn, script)
	EventUtil.ContinueOnAddOnLoaded(addOn, function(...)
		if not script then return end
		local callback = script
		script = nil
		local ok, err = pcall(callback, ...)
		if not ok then CPAPI.Log('Cursor setup failed for %s: %s', addOn, tostring(err)) end
	end)
end

env.Node = LibStub('ConsolePortNode');

env.IsClickableType = {
	Button      = true;
	CheckButton = true;
	EditBox     = true;
};

env.DropdownReplacementMacro = {
	SET_FOCUS   = '/focus %s';
	CLEAR_FOCUS = '/clearfocus';
	PET_DISMISS = '/petdismiss';
};

env.Attributes = {
	IgnoreNode   = 'nodeignore';       -- Bool, ignore this node completely.
	IgnoreDrag   = 'nodeignoredrag';   -- Bool, ignore dragging simulation.
	IgnoreMime   = 'nodeignoremime';   -- Bool, ignore miming of this node.
	IgnoreScroll = 'nodeignorescroll'; -- Bool, ignore super scrolling.
	PassThrough  = 'nodepass';         -- Bool, pass through the node, consider children.
	Singleton    = 'nodesingleton';    -- Bool, include node, ignore children.
	Priority     = 'nodepriority';     -- Number, priority in arbitrary selection.
	SpecialClick = 'nodespecialclick'; -- Function, special click handler.
	CancelClick  = 'nodecancelclick';  -- Function, cancel click handler.
	DisableHooks = 'nohooks';          -- Bool, disable hooks for this node.
};

---------------------------------------------------------------
-- Unavoidable taint error messages
---------------------------------------------------------------
env.ForbiddenActions = CPAPI.Proxy({
	['FocusUnit()'] = ([[
		While the interface cursor is active, focus cannot reliably be set from unit dropdown menus.

		Please use another method to set focus, such as the %s binding, a /focus macro or the raid cursor.
	]]):format(BLUE_FONT_COLOR:WrapTextInColorCode(BINDING_NAME_FOCUSTARGET));
	['ClearFocus()'] = ([[
		While the interface cursor is active, focus cannot reliably be cleared from unit dropdown menus.

		Please use another method to clear focus, such as the %s binding, a /focus macro or the raid cursor.
	]]):format(BLUE_FONT_COLOR:WrapTextInColorCode(BINDING_NAME_FOCUSTARGET));
	['CastSpellByID()'] = [[
		While the interface cursor is active, a few actions are not possible to perform reliably.
		It appears you tried to cast a spell from a source that has been tainted by the
		interface cursor.

		Please use another method to cast this spell, such as using a macro or your action bars.
	]];
}, function()
	return [[
		While the interface cursor is active, a few actions are not possible to perform reliably.
		It appears you tried to perform an action that has been blocked due to taint from the cursor.

		You can most likely ignore this message, but a reload may be required if your UI is not working properly.
	]];
end);
