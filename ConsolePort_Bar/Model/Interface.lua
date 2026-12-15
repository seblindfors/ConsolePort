local c, _, env, Data = CreateCounter(), ...; Data = env.db.Data;
_ = function(i) i.sort = c() return i end;
---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------

env.Toplevel = {
	Art     = false;
	Cluster = false;
	Divider = false;
	Glyph   = false;
	Group   = false;
	Page    = false;
	Petring = false;
	Texture = false;
	Toolbar = true;
	Watchbar = true;
}; -- k: interface, v: unique

---------------------------------------------------------------
local Type = {}; env.Types = Type;
---------------------------------------------------------------
Type.SimplePoint = Data.Interface {
	name = 'Position';
	desc = 'Position of the element.';
	Data.Point {
		point = _{
			name = 'Anchor';
			desc = 'Anchor point to attach.';
			Data.Select('CENTER', env.Const.ValidPoints());
		};
		relPoint = _{
			name = 'Relative Anchor';
			desc = 'Anchor point of parent to pair with.';
			Data.Select('CENTER', env.Const.ValidPoints());
		};
		x = _{
			name = 'X Offset';
			desc = 'Horizontal offset from anchor point.';
			Data.Number(0, 1, true);
		};
		y = _{
			name = 'Y Offset';
			desc = 'Vertical offset from anchor point.';
			vert = true;
			Data.Number(0, 1, true);
		};
	};
};

Type.ComplexPoint = Data.Interface {
	name = 'Position';
	desc = 'Position of the element.';
	Data.Point {
		point = _{
			name = 'Anchor';
			desc = 'Anchor point to attach.';
			Data.Select('CENTER', env.Const.ValidPoints());
		};
		relPoint = _{
			name = 'Relative Anchor';
			desc = 'Anchor point of parent to pair with.';
			Data.Select('CENTER', env.Const.ValidPoints());
		};
		strata = _{
			name = 'Strata';
			desc = 'Frame strata of the element.';
			Data.Select('MEDIUM', env.Const.ValidStratas());
		};
		level = _{
			name = 'Level';
			desc = 'Frame level of the element.';
			Data.Number(2, 1);
		};
		x = _{
			name = 'X Offset';
			desc = 'Horizontal offset from anchor point.';
			Data.Number(0, 1, true);
		};
		y = _{
			name = 'Y Offset';
			desc = 'Vertical offset from anchor point.';
			vert = true;
			Data.Number(0, 1, true);
		};
		offsetscale = _{
			name = 'Relative Rescale';
			desc = 'Maintain offset relative to scale.';
			Data.Bool(false);
		};
	};
};

Type.Visibility = Data.Interface {
	name = 'Visibility';
	desc = env.MakeMacroDriverDesc(
		'Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.',
		'Shows or hides the element based on the condition.',
		'condition', 'state', true, nil, {
			['show'] = 'Show the element.';
			['hide'] = 'Hide the element.';
		}
	);
	Data.String(env.Const.DefaultVisibility);
};

Type.Opacity = Data.Interface {
	name = 'Opacity';
	desc = env.MakeMacroDriverDesc(
		'Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.',
		'Changes the opacity of the element based on the condition.',
		'condition', 'opacity', true, nil, {
			['100'] = 'Fully opaque.';
			['50']  = 'Half visible.';
			['0']   = 'Fully transparent.';
		}
	);
	note = 'Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.';
	Data.String('100');
};

Type.Scale = Data.Interface {
	name = 'Scale';
	desc = env.MakeMacroDriverDesc(
		'Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.',
		'Scales the element to the applicable scale.',
		'condition', 'scale', true, nil, {
			['100'] = 'Normal scale.';
			['200'] = 'Double scale.';
			['50']  = 'Half scale.';
		}
	);
	Data.String('100');
};

Type.Override = Data.Interface {
	name = 'Override';
	desc = env.MakeMacroDriverDesc(
		'Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.',
		'Sets or unsets applicable bindings to the element.',
		'condition', 'override', true, nil, {
			['true']   = 'Bindings are set to the element.';
			['false']  = 'Bindings are removed from the element.';
			['shown']  = 'Bindings are set to the element when it is shown.';
			['hidden'] = 'Bindings are set to the element when it is hidden.';
		}
	);
	Data.String('shown');
};

Type.Modifier = Data.Interface {
	name = 'Modifier';
	desc = env.MakeMacroDriverDesc(
		'Modifier condition of the element. Accepts pairs of a macro condition and a modifier.',
		'Swaps the buttons to show the applicable modifier.',
		'condition', 'modifier', false, {
			['M0']   = 'Shorthand for no modifiers.';
			['M1']   = 'Shorthand for the Shift modifier.';
			['M2']   = 'Shorthand for the Ctrl modifier.';
			['M3']   = 'Shorthand for the Alt modifier.';
			['[mod:...]'] = 'Prefix for matching a modifier being held.';
			['[]']   = 'Empty condition, always true.';
		}, {
			['Mn']   = 'Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.';
			['MnMn'] = 'The same modifier twice is its doubled bar, reached by double tapping it.';
		}
	);
	note = 'Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.';
	Data.String(' ');
};

Type.Page = Data.Interface {
	name = 'Page';
	desc = env.MakeMacroDriverDesc(
		'Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.',
		'Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i',
		'condition', 'page', true, env.Const.PageDescription, {
			['dynamic']  = 'Dynamic page number, matching the global page number.';
			['override'] = 'Resolves to the current override or vehicle page.';
			['n']        = 'Static page number to swap to.';
		}
	);
	Data.String('dynamic');
};

---------------------------------------------------------------
local Interface = {}; env.Interface = Interface;
---------------------------------------------------------------
Interface.ClusterHandle = Data.Interface {
	name = 'Cluster Handle';
	desc = 'A button cluster for all modifiers of a single button.';
	Data.Table {
		type = {hide = true; Data.String('ClusterHandle')};
		pos = _(Type.SimplePoint : Implement {
			desc = 'Position of the button cluster.';
		});
		size = _{
			name = 'Size';
			desc = 'Size of the button cluster.';
			Data.Number(64, 2);
		};
		showFlyouts = _{
			name = 'Show Flyouts';
			desc = 'Show the flyout of small buttons for the button cluster.';
			Data.Bool(true);
		};
		dir = _{
			name = 'Direction';
			desc = 'Direction of the button cluster.';
			Data.Select('DOWN', env.Const.Cluster.Directions());
		};
	};
};

Interface.Cluster = Data.Interface {
	name = 'Cluster Action Bar';
	desc = 'Groups button combinations in circular clusters which switch between different actions when modifiers are used.';
	Data.Table {
		type = {hide = true; Data.String('Cluster')};
		children = _{
			name = 'Buttons';
			desc = 'Buttons in the cluster bar.';
			Data.Mutable(Interface.ClusterHandle):SetKeyOptions(env.Const.ProxyKeyOptions);
		};
		pos = _(Type.SimplePoint : Implement {
			desc = 'Position of the cluster bar.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 16;
			};
		});
		width = _{
			name = 'Width';
			desc = 'Width of the cluster bar.';
			Data.Number(1200, 25);
		};
		height = _{
			name = 'Height';
			desc = 'Height of the cluster bar.';
			Data.Number(140, 25);
		};
		rescale    = _(Type.Scale : Implement {});
		visibility = _(Type.Visibility : Implement {});
		opacity    = _(Type.Opacity : Implement {});
		override   = _(Type.Override : Implement {});
	};
};

Interface.GroupButton = Data.Interface {
	name = 'Action Button';
	desc = 'An action button in a group.';
	Data.Table {
		type = {hide = true; Data.String('GroupButton')};
		pos = Type.SimplePoint : Implement {
			desc = 'Position of the button.';
		};
	};
};

Interface.Group = Data.Interface {
	name = 'Action Button Group';
	desc = 'Looks like a regular action bar, but shows the button combination rather than the action slot.';
	Data.Table {
		type = {hide = true; Data.String('Group')};
		children = _{
			name = 'Buttons';
			desc = 'Buttons in the group.';
			Data.Mutable(Interface.GroupButton):SetKeyOptions(env.Const.ProxyKeyOptions);
		};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the group.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 16;
			};
		});
		width = _{
			name = 'Width';
			desc = 'Width of the group.';
			Data.Number(400, 10);
		};
		height = _{
			name = 'Height';
			desc = 'Height of the group.';
			Data.Number(120, 10);
		};
		modifier   = _(Type.Modifier : Implement {});
		rescale    = _(Type.Scale : Implement {});
		visibility = _(Type.Visibility : Implement {});
		opacity    = _(Type.Opacity : Implement {});
		override   = _(Type.Override : Implement {});
	};
};

Interface.Page = Data.Interface {
	name = 'Action Page';
	desc = 'Works like a regular action bar, which displays the action slots of a specified action page.';
	Data.Table {
		type = {hide = true; Data.String('Page')};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the page.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 20;
			};
		});
		hotkeys = _{
			name = 'Show Hotkeys';
			desc = 'Show the hotkeys on the buttons.';
			Data.Bool(true);
		};
		showGrid = _{
			name = 'Show Grid';
			desc = 'Show the empty buttons in the page.';
			Data.Bool(true);
		};
		reverse = _{
			name = 'Reverse Order';
			desc = 'Reverse the order of the buttons.';
			Data.Bool(false);
		};
		paddingX = _{
			name = 'Horizontal Padding';
			desc = 'Padding between buttons horizontally.';
			Data.Number(4, 1);
		};
		paddingY = _{
			name = 'Vertical Padding';
			desc = 'Padding between buttons vertically.';
			vert = true;
			Data.Number(4, 1);
		};
		orientation = _{
			name = 'Orientation';
			desc = 'Orientation of the page.';
			Data.Select('HORIZONTAL', 'HORIZONTAL', 'VERTICAL');
		};
		flyoutDirection = _{
			name = 'Flyout Direction';
			desc = 'Direction for flyout buttons, such as portals, poisons, and pet utilities.';
			Data.Select('UP', env.Const.ValidFlyouts());
		};
		stride = _{
			name = 'Stride';
			desc = 'Number of buttons per row or column.';
			Data.Range(NUM_ACTIONBAR_BUTTONS, 1, 1, NUM_ACTIONBAR_BUTTONS);
		};
		slots = _{
			name = 'Slots';
			desc = 'Number of buttons in the page.';
			Data.Range(NUM_ACTIONBAR_BUTTONS, 1, 1, NUM_ACTIONBAR_BUTTONS);
		};
		offset = _{
			name = 'Offset';
			desc = 'Starting point of the page.';
			Data.Range(1, 1, 1, NUM_ACTIONBAR_BUTTONS);
		};
		page       = _(Type.Page : Implement {});
		rescale    = _(Type.Scale : Implement {});
		visibility = _(Type.Visibility : Implement {});
		opacity    = _(Type.Opacity : Implement {});
		override   = _(Type.Override : Implement {});
	};
};

Interface.Petring = Data.Interface {
	name = 'Pet Ring';
	desc = 'A ring of buttons for pet commands.';
	Data.Table {
		type = {hide = true; Data.String('Petring')};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the pet ring.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 90;
			};
		});
		fade = _{
			name = 'Fade Buttons';
			desc = 'Fade out the pet ring when not moused over.';
			Data.Bool(true);
		};
		status = _{
			name = 'Status Bar';
			desc = 'Show the pet power and health status.';
			Data.Bool(true);
		};
		vehicle = _{
			name = 'Enable Vehicle';
			desc = 'Show the pet ring when in a vehicle.';
			Data.Bool(true);
		};
		scale = _{
			name = 'Scale';
			desc = 'Scale of the pet ring.';
			Data.Range(0.75, 0.05, 0.5, 2);
		};
		visibility = _(Type.Visibility : Implement ({
			Data.String('[pet] show; hide');
		}, true));
	};
};

Interface.Watchbar = Data.Interface {
	name = 'Watch Bar';
	desc = 'XP and reputation bars with a color tint, and the class specific bars.';
	Data.Table {
		type = {hide = true; Data.String('Watchbar')};
		pos = _(Type.SimplePoint : Implement {
			desc = 'Position of the watch bar.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
			};
		});
		castbar = _{
			name = 'Casting Bar';
			desc = 'Configure the casting bar.';
			note = 'This feature is only available in Classic.';
			hide = CPAPI.IsModernVersion;
			Data.Table {
				enabled = _{
					name = 'Enable';
					desc = 'Enable casting bar ownership.';
					note = 'Requires /reload to fully unhook when disabled.';
					Data.Bool(true);
				};
			};
		};
		totem = _{
			name = 'Class Bar';
			desc = 'Configure the class related bar.';
			note = CPAPI.IsModernVersion and 'This feature is only available in Classic.';
			hide = CPAPI.IsModernVersion;
			Data.Table {
				enabled = _{
					name = 'Enable';
					desc = 'Enable class bar ownership.';
					note = 'Requires /reload to fully unhook when disabled.';
					Data.Bool(true);
				};
				hidden = _{
					name = 'Hide';
					desc = 'Hide the class bar.';
					Data.Bool(false);
				};
				pos = _(Type.SimplePoint : Implement {
					desc = 'Position of the class bar.';
					{
						point    = 'BOTTOM';
						relPoint = 'BOTTOM';
						y        = 190;
					};
				});
			};
		};
		width = _{
			name = 'Width';
			desc = 'Width of the watch bar.';
			Data.Range(900, 25, 300, 1200);
		};
	};
};

Interface.Toolbar = Data.Interface {
	name = 'Toolbar';
	desc = 'The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.';
	Data.Table {
		type = {hide = true; Data.String('Toolbar')};
		pos = _(Type.SimplePoint : Implement {
			desc = 'Position of the toolbar.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 16;
			};
		});
		open = _{
			name = 'Open';
			desc = 'Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.';
			Data.Select('Hover', 'Hover', 'Notch');
		};
		notch = _{
			name = 'Notch';
			desc = 'The notch that opens the toolbar.';
			Data.Table {
				show = _{
					name = 'Always Show';
					desc = 'Show the notch at all times instead of on mouse over.';
					Data.Bool(false);
				};
			};
		};
		menu = _{
			name = 'Menu';
			desc = 'Menu buttons to display on the toolbar.';
			Data.Table {
				eye = _{
					name = 'Cluster Modifier Toggle';
					desc = 'Toggle visibility of all modifier flyouts for cluster action bars.';
					Data.Bool(true);
				};
				micromenu = _{
					name = 'Micro Menu';
					desc = 'Take ownership of, and move the micro menu buttons to the toolbar.';
					note = 'Requires /reload to fully unhook when disabled.';
					Data.Bool(true);
				};
				scale = _{
					name = 'Scale';
					desc = 'Scale of the toolbar menu when opened by the notch.';
					Data.Range(1.5, 0.25, 1, 3);
				};
			};
		};
		bags = _{
			name = 'Bags';
			desc = 'Bag controls on the toolbar.';
			Data.Table {
				enabled = _{
					name = 'Enable';
					desc = 'Take ownership of, and move the bag slots to the toolbar.';
					note = 'Requires /reload to fully unhook when disabled.';
					Data.Bool(true);
				};
			};
		};
	};
};

Interface.Glyph = Data.Interface {
	name = 'Glyph';
	desc = 'Shows the buttons that make up a modifier combination.';
	Data.Table {
		type = {hide = true; Data.String('Glyph')};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the glyph.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 200;
			};
		});
		dynamic = _{
			name = 'Follow Layer';
			desc = 'Show whichever layer is currently active, instead of a fixed combination.';
			Data.Bool(false);
		};
		modifier = _{
			name = 'Modifiers';
			desc = 'Combination to show, written with the same shorthand as a modifier driver.';
			note = 'M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.';
			deps = { dynamic = false };
			Data.String('M1');
		};
		size = _{
			name = 'Size';
			desc = 'Size of each button icon.';
			Data.Number(32, 4);
		};
		spacing = _{
			name = 'Spacing';
			desc = 'Space between icons.';
			Data.Number(4, 1);
		};
		opacity = _(Type.Opacity : Implement {});
		rescale = _(Type.Scale : Implement {});
	};
};

Interface.Divider = Data.Interface {
	name = 'Divider';
	desc = 'A divider to separate elements.';
	Data.Table {
		type = {hide = true; Data.String('Divider')};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the divider.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 100;
			};
		});
		color = _{
			name = 'Color';
			desc = 'Color of the divider.';
			note = 'Uses global tint color when transparent.';
			Data.Color('00ffffff');
		};
		breadth = _{
			name = 'Breadth';
			desc = 'Breadth of the divider.';
			Data.Number(400, 25);
		};
		depth = _{
			name = 'Depth';
			desc = 'Depth of the divider.';
			vert = true;
			Data.Number(50, 10);
		};
		thickness = _{
			name = 'Thickness';
			desc = 'Thickness of the divider.';
			Data.Range(1, 1, 1, 10)
		};
		intensity = _{
			name = 'Intensity';
			desc = 'Intensity of the gradient.';
			Data.Range(25, 5, 0, 100);
		};
		rotation = _{
			name = 'Rotation';
			desc = 'Rotation of the divider.';
			Data.Range(0, 5, 0, 360);
		};
		transition = _{
			name = 'Transition';
			desc = 'Transition time for opacity changes.';
			note = 'Time in milliseconds for the opacity to change from one state to another.';
			Data.Range(50, 25, 0, 500);
		};
		opacity = _(Type.Opacity : Implement {});
		rescale = _(Type.Scale : Implement {});
	};
};

Interface.Art = Data.Interface {
	name = 'Art';
	desc = 'Artwork for the interface.';
	Data.Table {
		type = {hide = true; Data.String('Art')};
		pos = _(Type.ComplexPoint : Implement {
			desc = 'Position of the artwork.';
			{
				point    = 'BOTTOM';
				relPoint = 'BOTTOM';
				y        = 16;
				level    = 1;
			};
		});
		width = _{
			name = 'Width';
			desc = 'Width of the artwork.';
			Data.Number(768, 16);
		};
		height = _{
			name = 'Height';
			desc = 'Height of the artwork.';
			Data.Number(192, 16);
		};
		style = _{
			name = 'Style';
			desc = 'Artwork style.';
			Data.Select('Collage', env.Const.Art.Types());
		};
		flavor = _{
			name = 'Flavor';
			desc = 'Artwork flavor.';
			Data.Select('Class', 'Class', unpack(env.Const.Art.Selection));
		};
		blend = _{
			name = 'Blend Mode';
			desc = 'Blend mode of the artwork.';
			Data.Select('BLEND', env.Const.Art.Blend());
		};
		opacity = _(Type.Opacity : Implement {});
		rescale = _(Type.Scale : Implement {});
	};
};

Interface.Texture = Data.Interface {
	name = 'Texture';
	desc = 'A texture or atlas with conditional file, size, color and scale.';
	Data.Table {
		type = {hide = true; Data.String('Texture')};
		pos = _(Type.SimplePoint : Implement {
			desc = 'Position of the texture.';
			{
				point    = 'CENTER';
				relPoint = 'CENTER';
			};
		});
		file = _{
			name = 'File';
			desc = env.MakeMacroDriverDesc(
				'File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.',
				'Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.',
				'condition', 'file', true
			);
			Data.String('UI-HUD-ActionBar-Frame');
		};
		size = _{
			name = 'Size';
			desc = 'Size of the texture.';
			Data.Table {
				width = _{
					name = 'Width';
					desc = env.MakeMacroDriverDesc(
						'Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.',
						'Sets the width of the texture to the applicable value.',
						'condition', 'width', true
					);
					Data.String('256');
				};
				height = _{
					name = 'Height';
					desc = env.MakeMacroDriverDesc(
						'Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.',
						'Sets the height of the texture to the applicable value.',
						'condition', 'height', true
					);
					Data.String('64');
				};
			};
		};
		color = _{
			name = 'Color';
			desc = env.MakeMacroDriverDesc(
				'Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.',
				'Tints the texture with the applicable color.',
				'condition', 'color', true
			);
			note = 'Colors are written as AARRGGBB in hexadecimal.';
			Data.String('ffffffff');
		};
		opacity = _(Type.Opacity : Implement {});
		rescale = _(Type.Scale : Implement {});
	};
};