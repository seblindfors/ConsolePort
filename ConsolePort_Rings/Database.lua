local _, Data, env, db, name = CPAPI.LinkEnv(...);
---------------------------------------------------------------
LibStub('RelaTable')(name, env);
---------------------------------------------------------------
-- Add variables to config
---------------------------------------------------------------
env.Variables = {
	_('Rings', INTERFACE_LABEL);
	ringAutoExtra = _{Data.Bool(true);
		name = 'Automatically Bind Extra Items';
		desc = 'Automatically add tracked quest items and extra spells to main utility ring.';
	};
	ringBindCursorItem = _{Data.Bool(true);
		name = 'Bind Cursor Items';
		desc = 'Press a ring binding to place a cursor item into the bound ring.';
	};
	ringPressAndHold = _{Data.Bool(true); hide = true; };
	ringGenerateall = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateall)); name = 'Generate all managed rings'; desc = 'Enable automatic generation for every supported managed ring. Clear to manage them manually.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateall); };
	ringGeneratetravel = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratetravel)); name = 'Generate Travel Ring'; desc = 'Automatically update this ring. Clearing the check makes it manual.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratetravel); };
	ringGeneratemounts = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratemounts)); name = 'Generate Mount Ring'; desc = 'Automatically update this ring. Clearing the check makes it manual.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratemounts); };
	ringMountFavoritesOnly = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringMountFavoritesOnly)); name = 'Only favorite mounts'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringMountFavoritesOnly); };
	ringGenerateprofessions = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateprofessions)); name = 'Generate Profession Ring'; desc = 'Automatically update this ring. Clearing the check makes it manual.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateprofessions); };
	ringGeneratemarkers = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratemarkers)); name = 'Generate Marker Ring'; desc = 'Automatically update this ring. Clearing the check makes it manual.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratemarkers); };
	ringGeneratepings = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratepings)); name = 'Generate Ping Ring'; desc = 'Automatically update the Ping Ring.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratepings); };
	ringPetsEnabled = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetsEnabled)); name = 'Enable Battle Pet Ring'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetsEnabled); };
	ringGeneratepets = _{deps = { ringPetsEnabled = true }; Data.Bool(true); name = 'Automatically generate Battle Pet Ring'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratepets); };
	ringPetLevel = _{deps = { ringPetsEnabled = true }; Data.Bool(true); name = 'Prefer higher-level pets'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetLevel); };
	ringPetFavorites = _{deps = { ringPetsEnabled = true }; Data.Bool(true); name = 'Prefer favorites in ties'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetFavorites); };
	ringPetUnique = _{deps = { ringPetsEnabled = true }; Data.Bool(true); name = 'One pet per species'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetUnique); };
	ringPetFavoritesOnly = _{deps = { ringPetsEnabled = true }; Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetFavoritesOnly)); name = 'Only favorite pets'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringPetFavoritesOnly); };
	smartCommunicationRing = _{Data.Bool(true); name='Communication Ring'; desc='Show contextual chat phrases and favorites in the Smart Ring. Selecting a phrase sends it to the displayed channel.'; };
	ringGenerateaddons = _{Data.Bool(true); name = 'Generate Addon Ring'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGenerateaddons); };
	ringGeneratesmart = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratesmart)); name = 'Generate Smart Ring'; desc = 'Automatically update this ring. Clearing the check makes it manual.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratesmart); };
	ringStickySelect = _{Data.Bool(true);
		name = 'Sticky Selection';
		desc = 'Selecting an item on a ring will stick until another item is chosen.';
	};
	ringPrimaryStick = _{Data.Select(DEFAULT, DEFAULT, 'Movement', 'Camera', 'Gyro');
		name = 'Utility ring stick override';
		desc = 'Choose the stick for utility rings. Default uses the default ring stick. Mount and Travel use the camera stick.';
		advd = true;
	};
	ringPosition = _{Data.Point {
			point    = { Data.Select('CENTER', 'CENTER', 'TOP', 'BOTTOM', 'LEFT', 'RIGHT', 'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT') };
			relPoint = { Data.Select('CENTER', 'CENTER', 'TOP', 'BOTTOM', 'LEFT', 'RIGHT', 'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT') };
			x        = { Data.Number(0, 1, true) };
			y        = { Data.Number(0, 1, true) };
		};
		name  = 'Utility ring position';
		desc  = 'Screen position of the ring.';
		frame = 'ConsolePortUtilityToggle';
	};
	ringAcceptButton = _{Data.Button('PAD1');
		name = 'Accept Button';
		desc = 'Button used to confirm a selected item from a ring.';
	};
	ringRemoveButton = _{Data.Button('PADRSHOULDER');
		name = 'Remove Button';
		desc = 'Button used to remove a selected item from an editable ring.';
	};
};

ConsolePort:AddVariables(env.Variables)

---------------------------------------------------------------
-- The basics
---------------------------------------------------------------
env.ActionButton  = LibStub('ConsolePortActionButton');
env.DisplayButton = CreateFromMixins(CPActionButton);
env.SharedConfig  = {};

env.Attributes = {
	MetadataIndex  = 0;
	Sticky         = 'sticky';
	StickySelect   = 'stickySelect';
	PressAndHold   = 'pressAndHold';
	AcceptButton   = 'acceptButton';
	RemoveButton   = 'removeButton';
	AcceptBlocked  = 'acceptButtonBlocked';
	RemoveBlocked  = 'removeButtonBlocked';
	TriggerButton  = 'trigger';
	NestedRing     = 'nested';
	Function       = 'function';
	DefaultSetBtn  = 'LeftButton';
};

env.LABConfig = {
	showGrid = true;
	hideElements = {
		macro = true;
	};
};

---------------------------------------------------------------
-- States
---------------------------------------------------------------
---@brief
--- 'IsDataReady' is set to true when rings are ready to
--- be loaded. This is usually after PLAYER_ENTERING_WORLD.
env.IsDataReady = false;
---@brief
--- 'IsSpellValidationReady' is set to true when the spells
--- are ready to be validated. This is after SPELLS_CHANGED,
--- which can fire after PLAYER_ENTERING_WORLD on login.
env.IsSpellValidationReady = false;

---------------------------------------------------------------
-- Ring data
---------------------------------------------------------------
function env:GetData(skipValidation)
	if skipValidation then
		return self.Frame.Data;
	end
	return self:ValidateData(self.Frame.Data);
end

function env:GetShared(skipValidation)
	if skipValidation then
		return self.Frame.Shared;
	end
	return self:ValidateData(self.Frame.Shared);
end

function env:GetAvailableSets(skipValidation)
	local data = self:GetData(skipValidation);
	local shared = self:GetShared(skipValidation);
	local sets = {};

	-- Add shared sets first, because they have lower priority.
	for setID, set in pairs(shared) do
		sets[setID] = set;
	end
	for setID, set in pairs(data) do
		sets[setID] = set;
	end
	local addons=sets.Addons
	if addons and env.DiscoverAddonButtons then
		env.DiscoverAddonButtons()
		local visible={}
		for i,entry in ipairs(addons) do
			if entry.addonButton and env.AddonButtons[entry.addonButton]
				or entry.addonOverflow and #env.AddonNames>12
				or not entry.addonButton and not entry.addonOverflow then visible[#visible+1]=entry end
		end
		if #visible==0 then sets.Addons=nil
		elseif #visible~=#addons then visible[0]=addons[0];sets.Addons=visible end
	end
	if not sets.Addons and sets.Smart then
		local smart=sets.Smart
		for _,entry in ipairs(smart) do
			if entry.ring=='Addons' then
				local visible={[0]=smart[0]}
				for _,action in ipairs(smart) do if action.ring~='Addons' then visible[#visible+1]=action end end
				sets.Smart=visible
				break
			end
		end
	end
	local pets = sets.BattlePets
	if pets and pets[0] and pets[0].battlePetRing and not db('ringPetsEnabled') then sets.BattlePets = nil end
	return sets;
end

function env:GetSet(setID, skipValidation)
	return self:GetData(skipValidation)[setID] or self:GetShared(skipValidation)[setID];
end

function env:IsSharedSet(setID)
	return (self:GetShared(true)[setID] and not self:GetData(true)[setID]);
end

function env:GetSetContainers(setID)
	return self:GetSet(setID, true), self:IsSharedSet(setID) and self:GetShared(true) or self:GetData(true);
end

function env:EnumerateAvailableSets(skipValidation)
	return db.table.spairs(self:GetAvailableSets(skipValidation))
end

function env:CreateSet(rawName, container)
	local setID = self:ValidateSetID(rawName);
	if not setID then return end;
	container[setID] = env:ValidateSet(setID, {});
	return setID;
end

function env:ValidateSetID(rawName)
	local purifiedName  = tostring(rawName):gsub('[^A-Za-z0-9]', '');
	local processedName = tonumber(purifiedName) or purifiedName;
	if processedName ~= DEFAULT and not self:GetSet(processedName, true) then
		return processedName;
	end
end

function env:GetStarterSet()
	return {
		env.SecureHandlerMap.binding(db.Bindings.Custom.UnitMenu);
		env.SecureHandlerMap.binding(db.Bindings.Custom.MenuRing);
	}
end

---------------------------------------------------------------
-- Display data
---------------------------------------------------------------
function env:GetSetIcon(setID)
	if setID then
		local icon = self.Frame:GetSetIcon(setID)
		if icon then return icon end;
	end
	return [[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\Ring.png]];
end

function env:SetIconForSet(setID, icon)
	self.Frame:SetIconForSet(setID, icon);
end

function env:GetRingNameSuggestion()
	local data = self:GetData(true)
	local shared = self:GetShared(true)

	local suggestion = max(1, #data, #shared) + 1; -- atleast 2
	while rawget(data, suggestion) or rawget(shared, suggestion) do
		suggestion = suggestion + 1;
	end

	return tostring(suggestion);
end

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local HYPERLINK_FORMAT = ('|c%s|Haddon:%s:%s|h[%s]|h|r')

function env:AddLoader(loader)
	if not self.Loaders then
		self.Loaders = {};
	end
	tinsert(self.Loaders, loader);
end

function env:LoadModules()
	if self.Loaders then
		for _, loader in ipairs(self.Loaders) do
			loader(self.Frame, ConsolePortRings, ConsolePortRingsShared);
		end
	end
	self.Loaders, self.LoadModules, self.AddLoader = nil;
end

function env:GetTooltipPrompt(text, button)
	if not button then return end;
	local device = self.db.Gamepad.Active;
	if device then
		return device:GetTooltipButtonPrompt(button, text, 64);
	end
end

function env:GetRingLink(binding, text)
	return HYPERLINK_FORMAT:format(BLUE_FONT_COLOR:GenerateHexColor(), name, binding, text);
end

function env:GetRingBindingFromLink(link)
	local binding = link:match('.*:(.-)|h')
	return env.BindingFormat:format(binding);
end

function env:GetDescriptionFromRingLink(link)
	local binding = env:GetRingBindingFromLink(link);
	return db.Bindings:GetDescriptionForBinding(binding, true, 80);
end
