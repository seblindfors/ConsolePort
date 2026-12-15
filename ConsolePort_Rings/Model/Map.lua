local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
---@see GetCursorInfo Secure handler map for ring actions/LAB
---------------------------------------------------------------
env.SecureHandlerMap = CreateFromMixins(db.ActionMap, {
	-- Custom types -----------------------------------------------
	ring = function(setID) return {
		type = 'custom';
		ring = setID;
		link = env.Frame:GetRingLink(setID);
	} end;
	---------------------------------------------------------------
	binding = function(bindingID) return {
		type    = 'custom';
		binding = bindingID;
	} end;
	---------------------------------------------------------------
	house = function(command) return {
		type  = 'custom';
		house = command;
	} end;
	---------------------------------------------------------------
	camp = function(command) return {
		type = 'custom';
		camp = command;
	} end;
});

---------------------------------------------------------------
-- Camp actions
---------------------------------------------------------------
local CAMPFIRE_NEARBY    = 1283391;
local WELCOMING_CAMPFIRE = 1229739;
local COZY_SLEEPING_BAG  = 211527;

env.CampSpells = {
	sit         = CAMPFIRE_NEARBY;
	professions = WELCOMING_CAMPFIRE;
};

env.CampItems = {
	[COZY_SLEEPING_BAG] = CAMPFIRE_NEARBY;
};

local CampActions = {
	sit = {
		text      = env.L'Sit';
		macrotext = '/sit';
	};
	professions = {
		text      = TRADE_SKILLS;
		texture   = [[Interface\Icons\INV_Misc_Wrench_01]];
		macrotext = '/click ProfessionMicroButton';
	};
};

---------------------------------------------------------------
-- Mapping from type to usable LAB attributes
---------------------------------------------------------------
local function GetUsableSpellID(data)
	if data.cpZoneAbility and tonumber(data.spell) then return tonumber(data.spell) end
	return ( data.link and data.link:match('spell:(%d+)') )
		or CPAPI.GetSpellInfo(data.spell).spellID or data.spell;
end

local pingLabels = {attack = PING_TYPE_ATTACK or 'Attack', warning = PING_TYPE_WARNING or 'Warning',
	onmyway = PING_TYPE_ON_MY_WAY or 'On My Way', assist = PING_TYPE_ASSIST or 'Assist'}
-- Custom ring buttons accept a texture renderer and call its cleanup before reuse.
local pingTextures = {}
local function pingTexture(kit)
	return function(icon)
		local coords = {icon:GetTexCoord()}
		icon:SetAtlas('Ping_Marker_Icon_'..kit, false)
		return function(texture) texture:SetTexCoord(unpack(coords)) end
	end
end
for command, kit in pairs(CPAPI.PingTextureKits) do
	pingTextures[command] = pingTexture(kit)
end
local function GetCustomAction(data)
	if data.gearID or data.outfit and env.Wardrobe then
		local label=(data.active and '|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t ' or '')..data.name
		return {text=label,tooltip=label,texture=data.icon,func=function(button,context)
			if context=='focus' then
				GameTooltip_SetDefaultAnchor(GameTooltip,button)
				GameTooltip:SetText(label)
				if data.gearID and data.lost and data.lost>0 then GameTooltip:AddLine('Missing items '..data.lost,1,.3,.2) end
				GameTooltip:Show()
			end
		end},{type=env.Attributes.Function,func=data.gearID and 'gear' or 'outfit'}
	end
	if data.omniumFolio then
		local info=env.GetFolioInfo and env.GetFolioInfo()
		if not info then return end
		return {text=info.title,tooltip=info.description or info.title,
			texture=function(icon) icon:SetAtlas(info.normalAtlas,false) end,
			func=function(button,context)
				if context=='folio' then env.OpenFolio()
				elseif context=='focus' then
					GameTooltip_SetDefaultAnchor(GameTooltip,button)
					GameTooltip:SetText(info.title)
					if info.description then GameTooltip:AddLine(info.description,1,1,1,true) end
					GameTooltip:Show()
				end
			end},
			{type=env.Attributes.Function,func='folio'}
	end
	if data.communication then
		local comm=CPAPI.Communication
		local source,kind,index,channel=data.phraseSource,data.communicationContext,data.communication,data.destination
		local phrase=comm.List(source)[index]
		local label=channel..' — '..(phrase or '')
		return {text=label,tooltip=label,texture=comm.PhraseIcon(phrase),func=function(_,context)
			if context=='communication' then comm.SendSelection(kind,channel,source,index,phrase) end
		end},{type=env.Attributes.Function,func='communication'}
	end
	if data.emote then
		local token=data.emote
		local label=token:sub(1,1)..token:sub(2):lower()
		return {text=label,tooltip=label,texture=data.icon,func=function(button,context)
			if context=='emote' then
				local perform=C_ChatInfo and C_ChatInfo.PerformEmote or DoEmote
				if perform then perform(token) end
			elseif context=='focus' then
				GameTooltip_SetDefaultAnchor(GameTooltip,button)
				GameTooltip:SetText(label)
				GameTooltip:Show()
			end
		end},{type=env.Attributes.Function,func='emote'}
	end
	if data.randomFavorite==150544 or data.randomFavorite==243819 then
		local spell=data.randomFavorite
		if CPAPI.IsCamelotVersion and not CPAPI.ForeverFeatures[spell==150544 and 'ringGeneratemounts' or 'ringGeneratepets'] then return end
		local action={type=env.Attributes.Function,func='randomFavorite'}
		local name=C_Spell.GetSpellName(spell)
		return {text=name,texture=C_Spell.GetSpellTexture(spell),tooltip=name,func=function(button,context)
			if context=='focus' then
				GameTooltip_SetDefaultAnchor(GameTooltip,button)
				GameTooltip:SetSpellByID(spell)
				GameTooltip:Show()
			elseif context=='randomFavorite' and not InCombatLockdown() then
				if spell==150544 then C_MountJournal.SummonByID(0)
				elseif not C_PetBattles.IsInBattle() then C_PetJournal.SummonRandomPet(C_PetJournal.HasFavoritePets()) end
			end
		end},action
	end
	if data.addonButton or data.addonOverflow then
		local name=data.addonButton or MORE or 'More'
		local function get(key)
			if env.DiscoverAddonButtons then env.DiscoverAddonButtons() end
			return env.AddonButtons and env.AddonButtons[key]
		end
		local function click(key,button)
			local target=get(key)
			if not target or target:IsForbidden() or target:IsProtected() or InCombatLockdown() or not target:IsEnabled() then
				if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('launcher','rejected','eligible shortcut',target~=nil,InCombatLockdown()) end
				return
			end
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('launcher','requested','shortcut',button) end
			target:Click(button)
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('launcher','receiver outcome unverified','shortcut',button) end
			if key=='BugSack' and BugSackFrame and BugSackFrame:IsShown() then
				ConsolePort:AddInterfaceCursorFrame(BugSackFrame)
				RunNextFrame(function()
					if BugSackFrame:IsVisible() and BugSackNextButton and not InCombatLockdown() then
						local focus=BugSackNextButton:IsEnabled() and BugSackNextButton or BugSackFrame.CloseButton
						if focus then ConsolePort:SetCursorNodeIfActive(focus) end
					end
				end)
			end
		end
		local target=get(name)
		local broker=target and target.dataObject
		return {text=name=='ConsolePortBugJournalButton' and 'ConsolePort VR' or name,texture=data.addonOverflow and 134065 or env.AddonRingIcon(name,get),tooltip=name,func=function(button,context)
			if context=='focus' then
				GameTooltip_SetDefaultAnchor(GameTooltip,button)
				GameTooltip:SetText(name=='ConsolePortBugJournalButton' and 'ConsolePort VR' or name)
				if broker and type(broker.OnTooltipShow)=="function" then broker.OnTooltipShow(GameTooltip) end
				GameTooltip:AddLine('Cross: Open    Triangle: Options    Circle: Back')
				GameTooltip:Show()
			elseif (context=='addonPrimary' or context=='addonSecondary') and not InCombatLockdown() then
				local mouse=context=='addonSecondary' and 'RightButton' or 'LeftButton'
				if data.addonOverflow then
					MenuUtil.CreateContextMenu(UIParent,function(_,menu)
						if env.DiscoverAddonButtons then env.DiscoverAddonButtons() end
						for i=12,#env.AddonNames do
							local key=env.AddonNames[i]
							menu:CreateButton(key,function() click(key,mouse) end)
						end
					end)
				else click(name,mouse) end
			end
		end},{type=env.Attributes.Function,func='addonPrimary'}
	end
	if type(data.battlePet) == 'string' and data.battlePet:match('^BattlePet%-%x+%-%x+$') and (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.ringGeneratepets) then
		local id, api = data.battlePet, C_PetJournal
		local info = api.GetPetInfoTableByPetID(id)
		local name = info and (info.customName or info.name) or TOOLTIP_BATTLE_PET
		local action = {type=env.Attributes.Function, func=id}
		return {battlePet=id, text=name, texture=info and info.icon or 134400, tooltip=name,
			func=function(button, context)
				if not db('ringPetsEnabled') then return end
				local pet = api.GetPetInfoTableByPetID(id)
				if not pet then return end
				local summoned = api.IsCurrentlySummoned(id)
				if context == 'focus' then
					GameTooltip_SetDefaultAnchor(GameTooltip, button)
					GameTooltip:SetText(pet.customName or pet.name)
					local quality = select(5, api.GetPetStats(id))
					if quality then GameTooltip:AddLine(_G['ITEM_QUALITY'..(quality-1)..'_DESC'] or tostring(quality)) end
					if pet.petLevel then GameTooltip:AddLine(LEVEL .. ' ' .. pet.petLevel) end
					local family = pet.petType and _G['BATTLE_PET_NAME_'..pet.petType]
					if family then GameTooltip:AddLine(family) end
					if summoned then GameTooltip:AddLine(PET_DISMISS or 'Dismiss') end
					GameTooltip:Show()
				elseif context == id and not InCombatLockdown() then
					if summoned then api.DismissSummonedPet(id)
					elseif api.PetIsSummonable(id) then api.SummonPetByGUID(id) end
				end
			end}, action
	end
	if pingLabels[data.pingAction] then
		local id = data.pingAction
		local target = id == 'assist' and '[@softfriend,exists][@softenemy,exists]' or '[@softenemy,exists][@softfriend,exists]'
		local action = {type='macro', macro=false, macrotext='/ping ' .. target .. '[@softinteract,exists][@target,exists] ' .. id}
		local name = pingLabels[id]
		return {func=CPAPI.Static(action), text=name, tooltip=name, texture=pingTextures[id]}, action
	end
	if type(data.targetMarker) == 'number' and data.targetMarker >= 1 and data.targetMarker <= 8 and data.targetMarker == math.floor(data.targetMarker) then
		local i = data.targetMarker
		local action = {type='macro',macro=false,macrotext='/tm [@target,exists] '..i}
		local name = _G['RAID_TARGET_'..i] or ('Marker '..i)
		return {func=CPAPI.Static(action),text=name,tooltip=name,texture='Interface\\TargetingFrame\\UI-RaidTargetingIcon_'..i}, action
	end
	if data.ring then
		local _, _, name, texture = env:GetDescriptionFromRingLink(data.link)
		if data.ring=='~ContextEmotes' then name,texture='Emote Ring','Interface\\Icons\\INV_ValentinesCard01' end
		if data.ring=='~Communication' then name='Communication' end
		if data.ring=='~Equipment' then name,texture='Equipment Set Ring',[[Interface\Icons\INV_Helmet_08]] end
		if data.ring=='~Toys' then
			name = 'Toy Ring'
			if CPAPI.IsCamelotVersion then
				texture = [[Interface\ICONS\INV_SideTab_ToyBox_c60.blp]]
			else
				texture = C_Item.GetItemIconByID(44606) or [[Interface\Icons\INV_Misc_EngGizmos_19]]
			end
		end
		if data.ring=='~Wardrobe' or data.page then
			name=data.page and ((data.pageStep==-1 and 'Previous page ' or 'Next page ')..data.page..' / '..#(data.ring:match('^~gear') and env.EquipmentSets or data.ring:match('^~toys') and env.Toys or env.Wardrobe).pages) or 'Wardrobe Ring'
			texture=data.page and (data.pageStep==-1 and [[Interface\Buttons\UI-SpellbookIcon-PrevPage-Up]]
				or [[Interface\Buttons\UI-SpellbookIcon-NextPage-Up]]) or function(icon)
				if not C_Texture or not C_Texture.GetAtlasInfo or C_Texture.GetAtlasInfo('transmog-icon-ui') then
					icon:SetAtlas('transmog-icon-ui',false)
					if icon:GetAtlas()=='transmog-icon-ui' then return end
				end
				local first=env.Wardrobe.pages[1] and env.Wardrobe.pages[1][1]
				icon:SetTexture(first and first.icon or [[Interface\Icons\INV_Chest_Cloth_04]])
			end
		end
		local secureEnvData = {
			type = env.Attributes.NestedRing;
			ring = tostring(data.ring);
		};
		return { -- LAB data
			func = CPAPI.Static(secureEnvData);
			text = name;
			texture = texture;
			tooltip = name;
		}, secureEnvData;
	end
	if data.binding then
		local desc, _, name, texture = db.Bindings:GetDescriptionForBinding(data.binding)
		local secureEnvData = {
			type = 'macro';
			macro = false;
			macrotext = data.binding:gsub('CLICK', '/click'):gsub(':', ' ')
		};
		return { -- LAB data
			func = CPAPI.Static(secureEnvData);
			text = name;
			texture = texture;
			tooltip = name;
		}, secureEnvData;
	end
	if data.house then
		local secureEnvData = {
			type = env.Attributes.Function;
			func = data.house;
		}
		return {
			func = function(_, context)
				if context == 'toggle' then
					return HousingFramesUtil.ToggleHouseEditor();
				end
			end;
			text = BINDING_NAME_HOUSING_TOGGLEEDITOR;
			tooltip = HOUSING_CONTROLS_EDITOR_BUTTON_ENTER;
			texture = function(self)
				self:SetAtlas('decor-controls-decoratemode-pressed', false)
				return function()
					self:SetTexCoord(0, 1, 0, 1)
				end
			end;
		}, secureEnvData;
	end
	if data.camp then
		local action = CampActions[data.camp];
		if not action then return end;
		local secureEnvData = {
			type      = 'macro';
			macro     = false;
			macrotext = action.macrotext;
		};
		return { -- LAB data
			func    = CPAPI.Static(secureEnvData);
			text    = action.text;
			texture = action.texture or C_Spell.GetSpellTexture(env.CampSpells[data.camp]);
			tooltip = action.text;
		}, secureEnvData;
	end
end

env.KindAndActionMap = {
	custom       = function(data) return GetCustomAction(data) end;
	spell        = function(data) return GetUsableSpellID(data) end;
	action       = function(data) return data.action end;
	item         = function(data)
		if data.collectionToy then return data.item,{type='toy',toy=data.collectionToy} end
		if data.travelToy then return data.item, {type = 'toy', toy = data.travelToy} end
		return data.item
	end;
	pet          = function(data) return data.action end;
	macro        = function(data) return data.macro end;
	equipmentset = function(data) return data.equipmentset end;
}

function env:GetKindAndAction(info)
	if info.type=='spell' and info.professionName and info.professionIcon then
		local spell=info.spell
		return 'custom',{text=info.professionName, texture=info.professionIcon, tooltip=info.professionName,
			func=function(button, context)
				if context=='focus' then
					GameTooltip_SetDefaultAnchor(GameTooltip,button)
					GameTooltip:SetSpellByID(spell)
					GameTooltip:Show()
				end
			end}, {type='spell', spell=spell}
	end
	return info.type, self.KindAndActionMap[info.type](info);
end

---------------------------------------------------------------
---@see GetActionInfo Action info link map
---------------------------------------------------------------
env.LinkMap = {
	spell = function(spell, ...)
		local args = select('#', ...)
		if (args > 1) then
			local bookType = ...;
			return CPAPI.GetSpellBookItemLink(spell, bookType)
		end
		return C_Spell.GetSpellLink(spell)
	end;
	item = function(...)
		return select(2, ...)
	end;
}

function env:GetLinkFromActionInfo(type, ...)
	local func = self.LinkMap[type];
	if func then
		return func(...)
	end
end

---------------------------------------------------------------
-- Action data validation
---------------------------------------------------------------
env.ActionValidationMap = {
	macro = function(data)
		local macroID = data.macro;
		local info = CPAPI.GetMacroInfo(macroID)
		data.macrotext = false;
		if not data.body and info then
			return CreateFromMixins(data, info)
		elseif ( not info or ( data.body ~= info.body) ) then
			local bestMatchID, bestMatchScore = nil, math.huge;
			local test = { body = data.body, name = data.name, icon = data.icon }

			for id, other in pairs(CPAPI.GetAllMacroInfo()) do
				local score = 0;
				if other.body and test.body then
					score = score + CPAPI.MinEditDistance(other.body, test.body)
				end
				if other.name and test.name then
					score = score + CPAPI.MinEditDistance(other.name, test.name)
				end
				if other.icon == test.icon then
					score = score - 1 -- Matching icon reduces the score
				end
				if score < bestMatchScore then
					bestMatchScore, bestMatchID = score, id;
				end
			end

			if bestMatchID then
				return CreateFromMixins(data, CPAPI.GetMacroInfo(bestMatchID), {
					macro = bestMatchID;
				})
			end
		end
		return data;
	end;
	item = function(data, setID, idx)
		local item = data.item;
		local link = data.link;
		if not item and not link then
			return CPAPI.Log('Invalid item removed from %s in slot %d.',
				db.Bindings:ConvertRingSetIDToDisplayName(setID),
				idx
			);
		end
		if ( type(item) == 'number' ) then
			local info = CPAPI.GetItemInfo(item)
			link = (info and info.itemLink) or link
			item = link or tostring(item)
		end
		if not item then
			item = link;
		end
		item = tostring(item);
		---@see LibActionButton: Generic:SetStateFromHandlerInsecure/Item.GetCooldown
		if not tonumber(item) and not item:match('^|c[^|]+|H(item[%d:]+)|h%[') then
			return CPAPI.Log('Invalid item removed from %s:\nID: %s\nLink: %s',
				db.Bindings:ConvertRingSetIDToDisplayName(setID),
				item,
				tostring(link)
			);
		end
		return CreateFromMixins(data, { item = item, link = link });
	end;
	spell = function(data, setID, idx)
		if not env.IsSpellValidationReady then
			return data;
		end
		local spell = data.spell;
		local link  = data.link;
		if not spell and not link then
			return CPAPI.Log('Invalid spell removed from %s in slot %d.',
				db.Bindings:ConvertRingSetIDToDisplayName(setID),
				idx
			);
		end
		if not spell then
			spell = link;
		end
		local info = CPAPI.GetSpellInfo(spell)
		if not info.spellID and not C_Spell.GetSpellLink(spell) then
			-- NOTE: if the spellID is not found, the spell is invalid,
			-- at least for the current character.
			return CPAPI.Log('Invalid spell removed from %s:\nID: %s\nLink: %s',
				db.Bindings:ConvertRingSetIDToDisplayName(setID),
				tostring(spell),
				tostring(link)
			);
		end
		-- NOTE: No inline replacement is safe here, since some spells are not
		-- usable by their IDs. Ideally we'd replace all strings with spellIDs here,
		-- but e.g. mounts (which are mapped as spells) do not work unless invoked
		-- by their spell name.
		return data;
	end;
	custom = function(data, setID)
		if data.ring then
			if not env:GetSet(data.ring, true) then
				return CPAPI.Log('Expired ring %s removed from %s.',
					data.link, db.Bindings:ConvertRingSetIDToDisplayName(setID)
				);
			end
		end
		return data;
	end;
};

function env:ValidateAction(action, setID, idx)
	if not action then return end;
	local validator = self.ActionValidationMap[action.type];
	if validator then
		return validator(action, setID, idx);
	end
	return action;
end

---------------------------------------------------------------
-- Meta data validation
---------------------------------------------------------------
env.MetaValidationMap = {
	sticky = function(set, value)
		return Clamp(value, 1, #set);
	end;
};

function env:ValidateMeta(set, meta)
	local validMeta = {};
	for key, value in pairs(meta) do
		local validator = self.MetaValidationMap[key];
		if validator then
			value = validator(set, value);
		end
		validMeta[key] = value;
	end
	return validMeta;
end

---------------------------------------------------------------
-- Validator
---------------------------------------------------------------
function env:ValidateSet(setID, set)
	local validSet = {};
	local meta = set[env.Attributes.MetadataIndex] or {};
	for i = 1, #set do
		local validAction = self:ValidateAction(set[i], setID, i);
		if validAction then
			tinsert(validSet, validAction)
		end
	end
	wipe(set)
	tAppendAll(set, validSet)
	set[env.Attributes.MetadataIndex] = self:ValidateMeta(set, meta)
	return set;
end

function env:ValidateData(data)
	for setID, set in pairs(data) do
		self:ValidateSet(setID, set);
	end
	return data;
end
