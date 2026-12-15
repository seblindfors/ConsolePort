local env, db, Container = CPAPI.GetEnv(...); Container = env.Frame;
---------------------------------------------------------------
local DEFAULT_SET = CPAPI.DefaultRingSetID;
local DEFAULT_BTN = env.Attributes.DefaultSetBtn;
local BINDING_FMT = ('CLICK %s:%s'):format(Container:GetName(), '%s');
---------------------------------------------------------------
Container.Data, Container.Shared = { [DEFAULT_SET] = env:GetStarterSet() }, {};
env.BindingFormat = BINDING_FMT;
---------------------------------------------------------------
db:Register('Rings', Container)
db:Save('Rings/Data', 'ConsolePortRings')
db:Save('Rings/Shared', 'ConsolePortRingsShared')

function Container:OnDataLoaded()
	env:LoadModules()
	db:Load('Rings/Data', 'ConsolePortRings')
	db:Load('Rings/Shared', 'ConsolePortRingsShared')
	if IsLoggedIn() then
		env.IsDataReady, env.IsSpellValidationReady = true, true;
		if self:IsAutoEnabled() then db:RunSafe(self.ToggleZoneAbilities, self) end
		self:QueueRefresh()
	end
	return CPAPI.BurnAfterReading;
end

---------------------------------------------------------------
-- Set information
---------------------------------------------------------------
function Container:GetBindingForSet(setID)
	return BINDING_FMT:format(self:GetBindingSuffixForSet(setID));
end

function Container:GetBindingSuffixForSet(setID)
	return (tonumber(setID) == DEFAULT_SET and DEFAULT_BTN or tostring(setID));
end

function Container:GetSetForBindingSuffix(suffix)
	return (suffix == DEFAULT_BTN and DEFAULT_SET or tonumber(suffix) or tostring(suffix));
end

function Container:GetButtonSlugForSet(setID)
	return db.Hotkeys:GetButtonSlugForBinding(self:GetBindingForSet(setID));
end

function Container:GetBindingDisplayNameForSet(setID)
	return db.Bindings:ConvertRingBindingToDisplayName(self:GetBindingForSet(setID));
end

function Container:GetBindingDisplayNameForSetID(setID)
	return db.Bindings:ConvertRingSetIDToDisplayName(setID);
end

function Container:GetRingLink(setID)
	return env:GetRingLink(self:GetBindingSuffixForSet(setID), self:GetBindingDisplayNameForSetID(setID));
end

function Container:GetSetIcon(setID)
	return db.Bindings:GetIcon(self:GetBindingForSet(setID));
end

---------------------------------------------------------------
-- Set manager
---------------------------------------------------------------
function Container:GetSetID(rawSetID)
	return tonumber(rawSetID) or rawSetID;
end

function Container:AddSavedVar(setID, idx, info)
	setID = setID or DEFAULT_SET;
	local set = env:GetSet(setID, true)
	local maxIndex = #set + 1;
	idx = Clamp(idx or maxIndex, 1, maxIndex)
	tinsert(set, idx, info)
end

function Container:RemoveSavedVar(setID, idx)
	return tremove(env:GetSet(setID, true), idx)
end

function Container:AddAction(setID, idx, info)
	self:AddSavedVar(setID, idx, info)
	self:RefreshAll()
	return true;
end

function Container:RemoveAction(setID, idx)
	local action = self:RemoveSavedVar(setID, idx)
	self:RefreshAll()
	return action;
end

function Container:SafeAddAction(setID, idx, ...)
	local info = {};
	for i=1, select('#', ...), 2 do
		info[select(i, ...)] = select(i + 1, ...);
	end
	self:AddSavedVar(self:GetSetID(setID), tonumber(idx), info)
end

function Container:SafeRemoveAction(setID, idx)
	if not InCombatLockdown() then
		idx=tonumber(idx)
		if self.folioIndex and idx==self.folioIndex and self:GetSetID(setID)==DEFAULT_SET then return end
		if setID=='Smart' and self.smartOrigins then idx=self.smartOrigins[idx] end
		if idx then self:RemoveAction(self:GetSetID(setID),idx) end
	end
end

function Container:AddUniqueAction(setID, preferredIndex, info)
	if self:IsUniqueAction(setID, info) then
		return self:AddAction(setID, preferredIndex, info)
	end
end

function Container:SetIconForSet(setID, icon)
	db.Bindings:SetIcon(self:GetBindingForSet(setID), icon);
end

---------------------------------------------------------------
-- Metadata
---------------------------------------------------------------
function Container:GetMetadata(setID)
	local set = env:GetSet(self:GetSetID(setID), true)
	return set and set[env.Attributes.MetadataIndex] or nil;
end

function Container:GetMetadataValue(setID, key)
	local data = self:GetMetadata(setID);
	if data then
		return data[key];
	end
end

function Container:SafeSetMetadata(setID, key, value)
	if self.folioIndex and value==self.folioIndex and key==env.Attributes.Sticky and self:GetSetID(setID)==DEFAULT_SET then return end
	local data = self:GetMetadata(setID);
	if data then
		if setID=='Smart' and key==env.Attributes.Sticky and self.smartOrigins then
			self.smartSticky=value
			value=self.smartOrigins[value]
		end
		data[key] = value;
		return true;
	end
	return false;
end

function Container:GetCurrentMetadata()
	local set = self:GetAttribute('state')
	return self:GetMetadata(set)
end

-- Keep a logical identity for each nested ring. Display indices can change on every refresh.
function Container:GetSelectionIdentity(info,action)
	if info.communication then return 'phrase:'..tostring(action.text) end
	for _,field in ipairs({'collectionToy','outfit','gearID','ring','battlePet','emote','targetMarker','pingAction','binding','spell','item','mount','macrotext','macro','action','equipmentset','house','camp','randomFavorite','omniumFolio','addonButton','addonOverflow'}) do
		if info[field]~=nil then return field..':'..tostring(info[field]) end
	end
	return type(action)=='table' and action.text and ('label:'..action.text) or nil
end
function Container:RememberNested(index)
	local set=self:GetAttribute('state')
	local entries=self.selectionEntries and self.selectionEntries[set]
	if not entries or set=='Smart' or not entries[index] then return end
	self.nestedSelections=self.nestedSelections or {}
	if set:match('^~gear') then
		local id=tonumber(entries[index]:match('^gearID:(%d+)$'))
		if not id then return end
		self.nestedSelections.lastGear=id
	end
	if set:match('^~toys') then
		local id=tonumber(entries[index]:match('^collectionToy:(%d+)$'))
		if not id then return end
		self.nestedSelections.lastToy=id
		self.nestedSelections.toyPickedPage=tonumber(set:match('%d+$'))
	end
	self.nestedSelections[set]=entries[index]
	local id=entries[index]:match('^outfit:(%d+)$')
	if id and env.Wardrobe then env.Wardrobe.lastOutfit=tonumber(id);self.nestedSelections.lastOutfit=tonumber(id) end
end
function Container:NestedHighlight(set)
	set=set or self:GetAttribute('state')
	local entries=self.selectionEntries and self.selectionEntries[set]
	if not entries or set=='Smart' or not next(entries) then return end
	local wanted=self.nestedSelections and self.nestedSelections[set]
	if env.Wardrobe and set:match('^~wardrobe') and env.Wardrobe.byID[env.Wardrobe.lastOutfit]==tonumber(set:match('%d+$')) then
		wanted='outfit:'..env.Wardrobe.lastOutfit
	end
	if env.Toys and set:match('^~toys') and self.nestedSelections then
		local id=self.nestedSelections.lastToy
		if env.Toys.byID[id]==tonumber(set:match('%d+$')) then wanted='collectionToy:'..id end
	end
	if env.EquipmentSets and set:match('^~gear') and self.nestedSelections then
		local id=self.nestedSelections.lastGear
		if env.EquipmentSets.byID[id]==tonumber(set:match('%d+$')) then wanted='gearID:'..id end
		if wanted then
			for i,key in ipairs(entries) do if key==wanted then return i end end
			self.nestedSelections[set]=nil
		end
		return 1
	end
	if wanted then
		for i,id in pairs(entries) do if id==wanted then return i end end
		CPAPI.JournalAdventure('subRing','selectionUnavailable',set)
		self.nestedSelections[set]=nil
	end
	local sticky=self:GetMetadataValue(set,env.Attributes.Sticky)
	return sticky and entries[sticky] and sticky or entries[1] and 1
end

function Container:GetCurrentMetadataValue(key)
	if self:GetAttribute('state')=='Smart' and key==env.Attributes.Sticky then return self.smartSticky end
	local data = self:GetCurrentMetadata();
	if data then
		return data[key];
	end
end

---------------------------------------------------------------
-- Search
---------------------------------------------------------------
function Container:GetKindAndAction(info)
	return env:GetKindAndAction(info);
end

function Container:ClearActionByAttribute(setID, key, value)
	local index = self:SearchActionByAttribute(setID, key, value)
	if index then
		return self:RemoveAction(setID, index)
	end
end

function Container:ClearActionByKey(setID, key)
	local index = self:SearchActionByKey(setID, key)
	if index then
		return self:RemoveAction(setID, index)
	end
end

function Container:ClearActionByCompare(setID, info)
	local index = self:SearchActionByCompare(setID, info)
	if index then
		return self:RemoveAction(setID, index)
	end
end

function Container:SearchActionByAttribute(setID, key, value)
	local set = env:GetSet(setID, true)
	for i, action in ipairs(set) do
		for attribute, content in pairs(action) do
			if (attribute == key and content == value) then
				return i, set;
			end
		end
	end
end

function Container:SearchActionByKey(setID, key)
	local set = env:GetSet(setID, true)
	for i, action in ipairs(set) do
		for attribute in pairs(action) do
			if (attribute == key) then
				return i, set;
			end
		end
	end
end

function Container:SearchActionByCompare(setID, info)
	local set = env:GetSet(setID, true)
	local cmp = db.table.compare;
	for i, action in ipairs(set) do
		if cmp(action, info) then
			return i, set;
		end
	end
end

function Container:IsUniqueAction(setID, info)
	local i, set = self:SearchActionByCompare(setID, info)
	return not i, i, set;
end