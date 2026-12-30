local L = select(2, ...).Locale;
---------------------------------------------------------------
-- enUS (constants)
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.DESC_CAMERAZOOMIN           = 'Zooms the camera in. Hold for continuous zoom.';
L.DESC_CAMERAZOOMOUT          = 'Zooms the camera out. Hold for continuous zoom.';
L.DESC_OPENALLBAGS            = 'Opens and closes all bags.';
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Toggles the world map.';
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Toggles the combined world map and quest log.';
L.NAME_EASY_MOTION            = 'Target Unit Frames (Hold)';
L.NAME_RAID_CURSOR_FOCUS      = 'Focus Raid Cursor';
L.NAME_RAID_CURSOR_TARGET     = 'Target Raid Cursor';
L.NAME_RAID_CURSOR_TOGGLE     = 'Toggle Raid Cursor';
L.DESC_RING_TARGET            = 'Displays your unit pool in a ring, allowing you to target a unit using the radial stick.';
L.NAME_RING_MENU              = 'Menu Ring';
L.NAME_RING_PET               = 'Pet Ring';
L.NAME_RING_TARGET            = 'Target Ring (Hold)';
L.NAME_RING_UTILITY           = 'Utility Ring';
L.NAME_UI_CURSOR_TOGGLE       = 'Toggle Interface Cursor';
L.NAME_QUICK_MENU             = 'Quick Menu';
L.NAME_TOOLBAR                = 'Toggle Toolbar';
L.NAME_INTERACT               = 'Smart Interact';
L.NAME_INSPECT                = 'Inspect';
L.NAME_TARGET_FRIENDLY        = 'Target Friendly (Hold)';
L.NAME_TARGET_HOSTILE         = 'Target Hostile (Hold)';
L.NAME_TARGET_ANY             = 'Target Any (Hold)';
L.NAME_SHORTCUTS              = 'Shortcuts (Hold)';
L.NAME_PAGE_PREVIOUS          = 'Previous Page';
L.NAME_PAGE_NEXT              = 'Next Page';
---------------------------------------------------------------
-- Formats
---------------------------------------------------------------
L.FORMAT_HOLD_BINDING         = '%s (Hold)';
L.FORMAT_RING_NUMERICAL       = 'Ring |cFF00FFFF%s|r';
---------------------------------------------------------------
-- Long
---------------------------------------------------------------
L.DESC_KEY_BUTTON1 = [[
	Used to toggle free cursor, allowing you to use your camera stick as a mouse pointer.
	A plain button bound here also left clicks the interface while the cursor is active.
]];
L.DESC_KEY_BUTTON2 = [[
	Used to toggle center cursor, allowing you to interact with objects and characters
	in the game world, at a center-fixed mouse position.
	A plain button bound here also right clicks the interface while the cursor is active.
]];
L.PROMPT_MOUSE_BINDING_PLAIN = [[
	%s is bound to %s: it clicks the world, and acts as %s on the interface while the cursor is active.
]];
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s is bound to %s: it clicks the world. Acting as %s on the interface needs a plain button, so that has been turned off.

	To pick a button for the interface, see %s > %s > %s.
]];
L.PROMPT_MOUSE_EMULATION = [[
	%s acts as %s on the interface while the cursor is active, and is now bound to %s to click the world too.
]];
L.DESC_INTERACTTARGET = [[
	Allows you to interact with NPCs and objects in the game world.

	Has the same capability as center cursor, but does not require you to
	aim the cursor or crosshair directly on the target.

	Interactables are highlighted when in range.
]];
L.DESC_TARGETSCANENEMY = [[
	Scans for enemies in a narrow cone in front of you.
	Hold down to highlight targets before making the decision
	to switch targets.

	Especially useful for quickly switching targets
	while in combat with high precision.

	The target priority is aim biased, meaning that the
	target closest to the center of the cone will be
	selected first. This may result in prioritizing a
	distant target over a closer one, if the distant
	target is closer to the center of the cone.

	Recommended as main targeting binding for most players.
]];
L.DESC_TARGETNEARESTENEMY = [[
	Switch between the nearest enemy targets in front of you.
	Without a current target, the centermost enemy will be selected.
	Otherwise it will cycle through the nearest targets.

	Hold down to highlight targets before making the decision
	to switch targets.

	Recommended for use as a secondary targeting binding,
	or as main targeting binding in casual gameplay or if
	target scan requires too much precision to be comfortable.

	Not recommended for dungeons or other high precision scenarios.
]];
L.DESC_TARGETNEARESTFRIEND = [[
	Switch between the friendly players and characters near you.
]];
L.DESC_JUMP = [[
	Can also be used to swim up while under water, ascend with
	flying mounts, and lift off or flap upward while dragonriding.

	Jump is useful to bridge gaps in movement while doing a left-handed
	action that requires your thumb.

	In a regular setup, the left stick controls your movement.
	If you need to press a directional pad combo while on the move,
	jump can be used to maintain your forward momentum, while briefly
	taking your thumb off the stick.
]];
L.DESC_TOGGLEAUTORUN = [[
	Autorun will cause your character to continue moving
	in the direction you're facing without any input from you.

	Autorun is useful to alleviate thumb strain from long
	periods of movement, or to free up your thumb to do other
	things while you're on the move.
]];
L.DESC_TOGGLEGAMEMENU = [[
	The menu binding handles all functionality which occurs by pressing
	the Escape key on a keyboard. It handles different actions based
	on the current state of the game.

	If there are any ongoing actions related to spells or targeting,
	they will be cancelled. Pressing the binding with an active target
	will clear it. Pressing the binding while casting a spell will
	interrupt the spell cast.

	The binding also handles various other cases depending on what
	is currently displayed on the screen. For example, if any panel
	is open, such as the spellbook, the binding will perform the
	necessary action to close or hide it.

	If none of the above cases apply, the game menu will open or
	close when pressed.
]];
L.DESC_EXTRAACTIONBUTTON1 = [[
	The extra action button houses a temporary ability used in
	various quests, scenarios and boss encounters.

	When this binding is unset, the extra action button is always
	available on the utility ring.

	This button appears on your gamepad action bar as a normal
	action button, but you cannot change its content.
]];
L.DESC_EASY_MOTION = [[
	Generates unit hotkeys for your on-screen unit frames,
	allowing you to swap between friendly targets quickly.

	To use, hold the binding down, then tap the prompted
	keys you see on your target of choice, then release
	the binding to change your target.

	This binding is highly recommended for healers in 5-man
	game content, as it provides an extremely fast method of
	targeting in smaller groups.

	In raids, the complexity of necessary input
	to single out your preferred target can be daunting.
	See Toggle Raid Cursor for a different choice.
]];
L.DESC_RAID_CURSOR = [[
	Toggles a cursor that clamps to your on-screen
	unit frames, allowing you to heal friendly players
	while maintaining another target.

	The raid cursor can also be set to target directly,
	where moving the cursor will swap your current target.

	While in use, the raid cursor occupies one set of
	directional pad combinations to control the cursor position.

	When in routing mode, the cursor does not re-route macros or
	ambiguous spells, such as a priest's Penance.

	See Target Unit Frames for a different choice.
]];
L.DESC_RING_CUSTOM = [[
	A ring menu where you can add your items, spells, macros and
	mounts that you do not want to sacrifice action bar space for.

	To use, hold the binding down, tilt your stick in the direction
	of the item you want to select, then release the binding.

	To remove items from the ring, follow the tooltip prompt when you
	have the item in question focused.
]];
L.DESC_RING_UTILITY = [[
	A ring menu where you can add your items, spells, macros and
	mounts that you do not want to sacrifice action bar space for.

	To use, hold the binding down, tilt your stick in the direction
	of the item you want to select, then release the binding.

	To add items to the ring, follow the prompt from the interface
	cursor, or alternatively, pick something up on your mouse cursor,
	and press the binding to drop it in the ring.

	To remove items from the ring, follow the tooltip prompt when you
	have the item in question focused.

	The utility ring automatically adds quest items and temporary
	abilities that you have not placed on your action bar.
]];
L.DESC_RING_PET = [[
	A ring menu that lets you control your current pet.
]];
L.DESC_RING_MENU = [[
	A ring menu that gathers common panels and frequent actions
	in one place for quick access.

	The ring can also be accessed from the game menu without a
	separate binding, by switching page.
]];
L.DESC_SHORTCUTS = [[
	While held, a set of buttons carries other bindings, such as
	previous and next action bar page, and a stick zooms the
	camera. The set is chosen in the settings.
]];
L.DESC_TOOLBAR = [[
	Opens the action bar toolbar, which holds the micro menu,
	bag slots and shortcuts.
]];
L.DESC_INTERACT = [[
	Interacts with the soft target, attacks the enemy target, or
	loots. Hold to toggle auto loot. Uses the game's own Interact
	button.
]];
L.DESC_INSPECT = [[
	Opens the target's unit menu, with raid markers while a
	targeting button is held. Uses the game's own Inspect button.
]];
L.DESC_TARGET_FRIENDLY = [[
	Hold to aim at friendly units with the reticle. A short
	press targets the nearest friend. Held together with Target
	Hostile, it opens the shortcuts.
]];
L.DESC_TARGET_HOSTILE = [[
	Hold to aim at hostile units with the reticle. A short
	press targets the nearest enemy. Held together with Target
	Friendly, it opens the shortcuts.
]];
L.DESC_TARGET_ANY = [[
	Hold to aim at any unit with the reticle, friendly or
	hostile. Releasing targets the unit the reticle picked.
]];
L.DESC_QUICK_MENU = [[
	A quick access menu that gathers common actions performed
	during gameplay, such as rolling on group loot, cancelling
	buffs, or using an item from the bags.
]];
L.SLOT_NO_BINDING = [[
|cFFFFFF00Set Binding|r

%s in %s, does not have a binding assigned to it.

Press a button combination to select a new binding for this slot.

]];
L.SLOT_SET_BINDING = [[
|cFFFFFF00Set Binding|r

Press a button combination to select a new binding for %s.

]];
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Import|r

Paste an exported string below, then load and select the data you want to import. Imported data will overwrite your current data when applicable.

Use %s to copy the string from the source, and %s to paste the string below.
]];
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Export|r

Select which data you want to export. A string will be generated below, which you can then paste into another client, or share with others.

Use %s to copy the string.
]];
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Import|r

Import failed:
]];
L.RING_MENU_DESC = [[Create your own ring menus where you can add your items, spells, macros and mounts that you do not want to sacrifice action bar space for.

To use, hold the selected binding down, tilt your stick in the direction of the item you want to select, then release the binding.

The default ring, or the |CFF00FF00Utility Ring|r, has special properties to alleviate questing and world interaction, and is not static. It will automatically add and remove items as necessary.

If you want to create a ring to use in your rotation and not just for utility, it's highly recommended to use a custom ring for this purpose.]];
L.RING_EMPTY_DESC = [[You do not have any abilities in this ring yet.]];
L.CLEAR_RING_TEXT = [[|cFFFFFF00Clear %s|r
Are you sure you want to clear the ring?]];
L.REMOVE_RING_TEXT = [[|cFFFFFF00Remove %s|r
Are you sure you want to remove the ring?]];
L.ACTIONBAR_MAIN_DESC = [[The main action bar is your primary location for rotation abilities and other frequently used actions.

This bar is dynamic and can automatically change to different pages depending on your current situation.

For example, the main action bar will switch to a special set of abilities when you enter a vehicle, participate in a pet battle, shapeshift into a different form, enter a combat stance, or take control of another unit.

This allows you to access context-specific abilities without needing to manually change your action bar setup.

When you return to your normal state, your regular abilities will reappear on the bar.]]
L.ACTIONBAR_FORM_DESC = [[Activating this form will automatically switch your main action bar to display the abilities associated with this form.

The form shares bindings with your main action bar, allowing you to use your regular combos to access the abilities in this form.

When you exit this form, your main action bar will revert to its previous state, displaying your regular abilities.]];
L.ACTIONBAR_FORM_ACTIVE_DESC = [[This form is currently active, and your main action bar is displaying the abilities associated with it.]];
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[The actual page number of an action bar does not always match the displayed name, due to how the action bar system was originally designed.

This discrepancy can be ignored if you're not using a custom action page solution. Both are shown for reference.]];
L.DEVICE_DESC_PLAYSTATION4 = [[
	PlayStation 4 controller, also known as DualShock 4, is the previous generation gamepad from Sony.

	It is a feature-rich gamepad with a touchpad, motion controls, and support for all its buttons in the game.

	To take advantage of all the features, you may need to install PlayStation Accessories (Windows).
]];
L.DEVICE_DESC_PLAYSTATION5 = [[
	PlayStation 5 controller, also known as DualSense, is currently the best gamepad for World of Warcraft.

	It is the most feature-complete gamepad available, with motion controls, touchpad, and in the case of the Edge variant, native back paddles.
	All buttons on the gamepad can be used in the game.

	To take advantage of all the features, you may need to install PlayStation Accessories (Windows).
]];
L.DEVICE_DESC_STEAMDECK = [[
	Steam Decks typically run World of Warcraft through Proton via the Steam client.

	When playing through Steam, the device should use a game profile that covers at least a standard Xbox layout.

	Gamepad with Mouse Trackpad provides a solid foundation.

	Steam Decks cannot use their paddles natively in World of Warcraft.
	The paddles can be mapped using emulation, or with keyboard keys in the Steam Input settings.

	The in-game Steam Deck preset may also be suitable for other handheld computers, due to the similar control layout.
]];
L.DEVICE_DESC_XBOX = [[
	Xbox variants are the most common gamepads, and are well-supported by World of Warcraft.

	The Xbox Elite controller cannot use its paddles natively in the game, but they can be used to simulate other gamepad buttons,
	using the Xbox Accessories app (Windows).

	With external software, such as Steam or reWASD, the paddles can be mapped to keyboard keys, allowing use in game.

	The center button is reserved for the Xbox Guide, and cannot be used in the game.

	Also recommended for Steam Input, consistent with the Xbox 360 controller it emulates.
]];
L.DEVICE_DESC_SWITCHPRO = [[
	Nintendo Switch Pro controller has a similar layout to the Xbox controller, but with inverted button labels.

	The Pro controller has four center buttons, giving it a slight edge over a standard Xbox controller.

	The Nintendo Switch 2 Pro controller cannot use its paddles or C button natively in the game.
	With external software, such as Steam or reWASD, they can be mapped to keyboard keys, allowing use in game.
]];
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Your gamepad type (%s) does not have any recommended settings to apply.
]];
L.DEFAULTS_SETTINGS_APPLIED = [[
	Recommended settings for your gamepad type (%s) have been applied.
]];
L.LINK_DISCORD_TEXT = [[
	The community where you can find support, discuss gameplay, share ideas, and find like-minded players.

	Click here to join the server.
]];
L.LINK_PATREON_TEXT = [[
	The development and maintenance of this addon takes a lot of time and effort,
	but ConsolePort will always be completely free to use.

	Become a supporter on Patreon to unlock your Discord flair, and in turn support the future of the project.

	Click here to become a patron.
]];
L.LINK_PAYPAL_TEXT = [[
	Donations are invested right back into the development and maintenance of the addon.

	Any contribution, big or small, is highly appreciated.

	Click here to donate via PayPal.
]];
L.LINK_COPY = [[
	Link to %s.

	Ctrl+A to select and Ctrl+C to copy.

	Paste (Ctrl+V) the link in your web browser.
]];
