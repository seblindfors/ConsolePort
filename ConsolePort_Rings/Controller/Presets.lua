if not CPAPI.IsRetailVersion and not CPAPI.IsCamelotVersion then return end
local env, db = CPAPI.GetEnv(...)
local function supported(key)
	return CPAPI.IsRetailVersion or CPAPI.ForeverFeatures['ringGenerate' .. key]
end
local map = env.SecureHandlerMap

local function addSpell(list,id)
	local name = C_Spell.GetSpellName(id)
	if name then table.insert(list,map.spellID(id)) end
end
-- Factual item IDs cross-checked with TeleportMenu and Tome of Teleportation.
-- Keep a stable order independent of Toy Box filters and physical bag slots.
local otherTravelItems = {
	-- Wormhole generators
	18984, 18986, 30542, 30544, 48933, 87215, 112059, 151652, 168807, 168808,
	172924, 198156, 221966, 248485,
	-- Destination items, equipment and consumables
	17690, 17691, 17900, 17901, 17902, 17903, 17904, 17905, 17906, 17907,
	17908, 17909, 18149, 18150, 21711, 22589, 22630, 22631, 22632, 28585,
	32757, 37863, 40585, 40586, 43824, 44934, 44935, 45688, 45689, 45690,
	45691, 46874, 48954, 48955, 48956, 48957, 50287, 51557, 51558, 51559,
	51560, 52251, 58487, 61379, 63206, 63207, 63352, 63353, 63378, 63379,
	64457, 65274, 65360, 68808, 68809, 87548, 92510, 95050, 95051, 95567,
	95568, 103678, 116413, 117389, 118662, 118663, 118907, 118908, 119183, 128353,
	128502, 128503, 129276, 129929, 132119, 132120, 132517, 132523, 136849, 138448,
	139590, 139599, 140324, 140493, 141013, 141014, 141015, 141016, 141017, 141324,
	141605, 142469, 144341, 144391, 144392, 150733, 151016, 153004, 153226, 157542,
	159224, 160218, 160219, 162515, 163073, 163694, 165581, 166559, 166560, 167075,
	168862, 169064, 169114, 169297, 172203, 173373, 173430, 173523, 173528, 173532,
	173537, 173716, 180817, 181163, 184500, 184501, 184502, 184503, 184504, 189827,
	191029, 192443, 193000, 200613, 201957, 202046, 204481, 204802, 205255, 205456,
	205458, 211788, 217930, 219222, 230850, 234389, 234390, 234391, 234392, 234393,
	234394, 238379, 238727, 243056, 249699, 253629, 258736, 266370, 276371, 279550,
	286643,
}
local travelItemIDs = {}
for _,id in ipairs(CPAPI.HearthTravelItems) do travelItemIDs[#travelItemIDs+1]=id end
for _,id in ipairs(otherTravelItems) do travelItemIDs[#travelItemIDs+1]=id end
local travelToys
local function addTravelItems(list)
	if not travelToys then
		travelToys = {}
		for _, id in ipairs(travelItemIDs) do
			if CPAPI.PlayerHasToy(id) then travelToys[id] = true end
		end
	end
	local carried = {}
	for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local id = C_Container.GetContainerItemID(bag, slot)
			if id then carried[id] = true end
		end
	end
	for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
		local id = GetInventoryItemID('player', slot)
		if id then carried[id] = true end
	end
	for _, id in ipairs(travelItemIDs) do
		if travelToys[id] or carried[id] then
			local action = map.item(id)
			if travelToys[id] then action.travelToy = id end
			list[#list+1] = action
		end
	end
end
local function travel(list)
	local function known(id)
		if IsPlayerSpell and IsPlayerSpell(id) then return true end
		local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
		return bank and C_SpellBook and C_SpellBook.IsSpellInSpellBook and C_SpellBook.IsSpellInSpellBook(id, bank)
	end
	addTravelItems(list)
	for _,id in ipairs(CPAPI.TravelSpells) do
		if known and known(id) then addSpell(list,id) end
	end
end
local flyingTypes = { [229]=true, [238]=true, [248]=true, [263]=true, [402]=true, [407]=true, [424]=true, [436]=true, [437]=true, [444]=true, [445]=true }
local groundTypes = { [225]=true, [230]=true, [231]=true, [284]=true, [408]=true, [412]=true }
local collectionCapacity = 12
local outdoorFlight, lastInstance
local function flightAllowed()
	if not IsFlyableArea then return true end
	local instance = GetInstanceInfo and select(8, GetInstanceInfo())
	if instance ~= lastInstance then outdoorFlight, lastInstance = nil, instance end
	if IsIndoors and IsIndoors() and not (IsInInstance and IsInInstance()) then
		return outdoorFlight ~= false
	end
	local skyriding = IsAdvancedFlyableArea and IsAdvancedFlyableArea() and C_MountJournal.IsDragonridingUnlocked
		and C_MountJournal.IsDragonridingUnlocked()
	local steady = IsFlyableArea() and (not IsPlayerSpell or IsPlayerSpell(90265) or IsPlayerSpell(34090)
		or IsPlayerSpell(34091) or IsPlayerSpell(54197))
	outdoorFlight = not not (skyriding or steady)
	return outdoorFlight
end
local function inVashjir()
	local id = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit('player')
	return id == 203 or id == 201 or id == 204 or id == 205
end
local lastVashjir, lastFlight
local function mounts(list)
	local journal = C_MountJournal
	if not journal then return false end
	list[1] = {type='custom',randomFavorite=150544}
	lastVashjir = inVashjir()
	local seahorse = 75207
	if lastVashjir and IsPlayerSpell and IsPlayerSpell(seahorse) then addSpell(list, seahorse) end
	local capacity = collectionCapacity - #list
	local rarity = LibStub('MountsRarity-2.0', true)
	local onlyFavorites = db('ringMountFavoritesOnly')
	lastFlight = flightAllowed()
	local candidates = {}
	for _, id in ipairs(journal.GetMountIDs() or {}) do
		local _, spell, _, _, _, _, favorite, _, _, hidden, collected = journal.GetMountInfoByID(id)
		if lastVashjir and collected and spell == seahorse then
			if not list[2] then list[2] = map.mount(id); capacity = collectionCapacity - #list end
		elseif collected and not hidden and spell and (not onlyFavorites or favorite) and journal.GetMountUsabilityByID(id, false) then
			local kind = select(5, journal.GetMountInfoExtraByID(id))
			if (lastFlight and flyingTypes[kind]) or groundTypes[kind] then
				candidates[#candidates+1] = {id=id, spell=spell, flies=flyingTypes[kind],
					ownership=rarity and rarity:GetRarityByID(id) or math.huge}
			end
		end
	end
	table.sort(candidates, function(a, b)
		if a.ownership == b.ownership then return a.id < b.id end
		return a.ownership < b.ownership
	end)
	local flying, ground, seen = {}, {}, {}
	for _, mount in ipairs(candidates) do
		local group = mount.flies and flying or ground
		if #group < collectionCapacity and not seen[mount.spell] then
			local action = map.mount(mount.id)
			if action then
				group[#group+1] = action
				seen[mount.spell] = true
			end
		end
		if #flying >= collectionCapacity and #ground >= collectionCapacity then break end
	end
	local airCount = math.min(#flying, math.max(math.ceil(capacity / 2), capacity - #ground))
	for i = 1, airCount do list[#list+1] = flying[i] end
	for i = 1, math.min(#ground, capacity-airCount) do list[#list+1] = ground[i] end
end

local function foreverProfessions(list, ...)
	local book, bank = C_SpellBook, Enum.SpellBookSpellBank.Player
	local seen, missing = {}, 0
	local function collect(slot, profession, icon, field)
		local info = book.GetSpellBookItemInfo(slot, bank)
		if not info then
			if field then missing = missing + 1 end
			return
		end
		local id = info.spellID
		if not id or info.itemType ~= Enum.SpellBookItemType.Spell or info.isOffSpec or seen[id]
			or info.isPassive then return end
		local opener = C_TradeSkillUI.CanTradeSkillShowCraftingUI(id)
		if field or opener then
			local entry = map.spellID(id)
			if opener and profession and icon then
				entry.professionName, entry.professionIcon = profession, icon
			end
			list[#list+1], seen[id] = entry, true
		end
	end
	for i = 1, select('#', ...) do
		local index = select(i, ...)
		if index then
			local name, icon, _, _, count, offset = GetProfessionInfo(index)
			if offset and count then
				for j = 1, count do collect(offset+j, j==1 and name, icon, true) end
			end
		end
	end
	for i = 1, book.GetNumSpellBookSkillLines() do
		local line = book.GetSpellBookSkillLineInfo(i)
		if line and not line.shouldHide and not line.offSpecID then
			for j = 1, line.numSpellBookItems do collect(line.itemIndexOffset+j) end
		end
	end
	if not seen[80451] and IsPlayerSpell and IsPlayerSpell(80451) then addSpell(list,80451) end
	if missing > 0 then
		CPAPI.JournalFinding('rings','PROFESSION_BOOK_INCOMPLETE','Populated learned profession slots',
			missing,'insufficient evidence','Professions','warning')
		return false
	end
	CPAPI.JournalEvent('rings','PROFESSION_BOOK_READ',#list,select('#',...))
end

local function professions(list)
	if not GetProfessions then return end
	if CPAPI.IsCamelotVersion then return foreverProfessions(list, GetProfessions()) end
	local profs={GetProfessions()}
	-- Survey is a learned field ability, separate from the profession journal.
	if IsPlayerSpell and IsPlayerSpell(80451) then addSpell(list,80451) end
	for i=1,6 do
		if profs[i] then
			local name=GetProfessionInfo(profs[i])
			local spell=name and C_Spell.GetSpellInfo(name)
			if spell then addSpell(list,spell.spellID) end
		end
	end
end
local function markers(list)
	for i=1,8 do list[i]={type='custom',targetMarker=i} end
end
local function pings(list)
	for _, command in ipairs({'attack','warning','onmyway','assist'}) do
		list[#list+1] = {type='custom', pingAction=command}
	end
end
local function battlePets(list)
	local api = C_PetJournal
	if CPAPI.IsCamelotVersion and api and api.IsJournalUnlocked and not api.IsJournalUnlocked() then return false end
	local ids = api and api.GetOwnedPetIDs and api.GetOwnedPetIDs()
	if not ids then return false end
	list[1] = {type='custom',randomFavorite=243819}
	local levels, favorites = db('ringPetLevel'), db('ringPetFavorites')
	local unique, onlyFavorites = db('ringPetUnique'), db('ringPetFavoritesOnly')
	local best = {}
	local function better(a,b)
		if a.quality ~= b.quality then return a.quality > b.quality end
		if levels and a.level ~= b.level then return a.level > b.level end
		if favorites and a.favorite ~= b.favorite then return a.favorite end
		return a.id < b.id
	end
	for _, id in ipairs(ids) do
		local info = api.GetPetInfoTableByPetID(id)
		if info and info.canBattle and (not onlyFavorites or info.isFavorite)
			and (api.IsCurrentlySummoned(id) or api.PetIsSummonable(id)) then
			local quality = select(5, api.GetPetStats(id))
			if quality then
				local row = {id=id, species=info.speciesID, quality=quality, level=info.petLevel or 0, favorite=not not info.isFavorite}
				local position, duplicate
				for i, other in ipairs(best) do
					if not position and better(row, other) then position = i end
					if unique and other.species == row.species then duplicate = i end
				end
				if not duplicate or (position and position <= duplicate) then
					if duplicate then table.remove(best, duplicate) end
					position = position or #best + 1
					if position < collectionCapacity then
						table.insert(best, position, row)
						best[collectionCapacity] = nil
					end
				end
			end
		end
	end
	for i, row in ipairs(best) do list[i+1] = {type='custom', battlePet=row.id} end
end

local addonButtons, addonNames = {}, {}
env.AddonButtons, env.AddonNames = addonButtons, addonNames
local registryReady, childCount
local function discoverAddonButtons()
	local count=Minimap and Minimap.GetNumChildren and Minimap:GetNumChildren()
	if registryReady and childCount==count then return end
	childCount,registryReady=count,true
	wipe(addonButtons)
	wipe(addonNames)
	local seen = {}
	local pins=LibStub('HereBeDragons-Pins-2.0',true)
	local excluded=0
	local function isPin(frame)
		-- DBIcon registration is explicit. Raw minimap children may be pooled map pins.
		return pins and (pins.minimapPins and pins.minimapPins[frame] or pins.worldmapPins and pins.worldmapPins[frame])
			or frame.GetMap and frame.GetPosition and frame.SetPosition
			or frame.frameId and frame.overlayTexture and (frame.data or frame.glowTexture)
	end
	local function add(name,button)
		if type(name)~='string' or not button or button==ConsolePortBugJournalButton or name=='ConsolePortBugJournalButton' or seen[button] or addonButtons[name] or button:IsForbidden()
			or button:IsProtected() or not button:IsObjectType('Button') or not button:GetScript('OnClick') then return end
		seen[button]=true
		addonButtons[name]=button
		addonNames[#addonNames+1]=name
	end
	local lib=LibStub('LibDBIcon-1.0',true)
	if lib then
		for _,name in ipairs(lib:GetButtonList()) do add(name,lib:GetMinimapButton(name)) end
	end
	if Minimap then
		for _,button in ipairs({Minimap:GetChildren()}) do
			local name=not button:IsForbidden() and button:GetName()
			if name and not seen[button] and not issecurevariable(_G,name) then
				if isPin(button) then excluded=excluded+1 else add(name,button) end
			end
		end
	end
	table.sort(addonNames)
	if CPAPI and CPAPI.JournalState then
		CPAPI.JournalState('rings','addonLaunchers',#addonNames)
		CPAPI.JournalState('rings','mapPinsExcluded',excluded)
	end
end
env.DiscoverAddonButtons = discoverAddonButtons
local function addons(list)
	discoverAddonButtons()
	local count=#addonNames
	for i=1,math.min(count, count>collectionCapacity and collectionCapacity-1 or collectionCapacity) do
		list[i]={type='custom',addonButton=addonNames[i]}
	end
	if count>collectionCapacity then list[collectionCapacity]={type='custom',addonOverflow=true} end
end

local function contextual(list)
	table.insert(list, map.ring(CPAPI.DefaultRingSetID))
	if supported('pings') then table.insert(list, map.ring('Pings')) end
	local utility = env:GetSet(CPAPI.DefaultRingSetID, true)
	for _, action in ipairs(utility or {}) do
		if action.autoassigned and (not action.cpZoneAbility or
			(C_Spell.GetSpellTexture(action.spell) and C_Spell.GetSpellName(action.spell))) and
			(action.type~='action' or not HasAction or HasAction(action.action)) then
			table.insert(list, CopyTable(action))
			if #list == 4 then break end
		end
	end
	for _, setID in ipairs({'Travel','Mounts','Professions','TargetMarkers'}) do
		local key = setID == 'TargetMarkers' and 'markers' or setID:lower()
		local set = supported(key) and env:GetSet(setID, true)
		if set and #set > 0 then table.insert(list, map.ring(setID)) end
	end
	local addonSet = supported('addons') and env:GetSet('Addons', true)
	if addonSet and #addonSet>0 then table.insert(list,map.ring('Addons')) end
	local pets = supported('pets') and db('ringPetsEnabled') and env:GetSet('BattlePets', true)
	if pets and #pets > 0 then table.insert(list, map.ring('BattlePets')) end
end

local presets = {
	travel = {name = 'Travel', build = travel},
	mounts = {name = 'Mounts', build = mounts},
	professions = {name = 'Professions', build = professions},
	markers = {name = 'TargetMarkers', build = markers},
	pings = {name = 'Pings', build = pings},
	pets = {name = 'BattlePets', build = battlePets},
	addons = {name='Addons',build=addons},
	smart = {name = 'Smart', build = contextual},
}
local order = {'travel','mounts','professions','markers','pings','pets','addons','smart'}
for i = #order, 1, -1 do
	if not supported(order[i]) then table.remove(order, i) end
end

local function signature(value)
	local parts = {}
	for key, field in pairs(value) do
		-- The ring validator normalizes numeric item IDs to strings.
		if key == 'item' and tonumber(field) then field = tostring(field) end
		local kind = type(field)
		if kind == 'string' or kind == 'number' or kind == 'boolean' then
			parts[#parts+1] = tostring(key) .. '=' .. kind .. ':' .. tostring(field)
		end
	end
	table.sort(parts)
	return table.concat(parts, '\031')
end

-- Travel items are generated from IDs. Validation can attach the localized
-- item hyperlink on login, even when the generated action had no link.
local function travelIdentity(key, encoded)
	if key ~= 'travel' or type(encoded) ~= 'string' then return encoded end
	local fields, itemID, isItem = {}, nil, false
	for field in encoded:gmatch('[^\031]+') do
		if field == 'type=string:item' then isItem = true end
		local value = field:match('^item=%a+:(.*)$')
		if value then
			itemID = tonumber(value) or value:match('|Hitem:(%d+)')
		elseif not field:match('^link=') then
			fields[#fields+1] = field
		end
	end
	if not isItem or not itemID then return encoded end
	fields[#fields+1] = 'item=string:' .. itemID
	table.sort(fields)
	return table.concat(fields, '\031')
end

local changing, configurePetEvents
local function setCheck(key, value)
	local setting = 'ringGenerate' .. key
	if db(setting) == value then return end
	local inherited = changing
	changing = true
	db('Settings/' .. setting, value)
	changing = inherited
end

local function detach(key)
	ConsolePortManagedRings[key] = nil
	setCheck(key, false)
	setCheck('all', false)
	if key == 'pets' then configurePetEvents() end
end

-- Choose membership with the existing ranking, then keep surviving entries in
-- their previous slots. Fill holes with new entries in generator order.
local function positionEntries(key, content, previous)
	local function identity(a)
		if a.ring then return 'ring:'..a.ring end
		if a.spell then return 'spell:'..a.spell end
		if a.item then return 'item:'..(tostring(a.item):match('item:(%d+)') or a.item) end
		if a.action then
			if key=='smart' and a.type=='action' and GetActionInfo then
				local kind,id=CPAPI.Scrub(GetActionInfo(a.action))
				if kind=='spell' and id then return 'spell:'..id end
			end
			return a.type..':'..a.action
		end
		return signature(a)
	end
	local available,ordered,result = {},{},{}
	for _,a in ipairs(content) do
		local id=identity(a)
		if not available[id] then available[id]=a; ordered[#ordered+1]=id end
	end
	local function place(slot,id)
		if available[id] then result[slot]=available[id];available[id]=nil end
	end
	-- Keep the random-favorite entry, local seahorse, default Utility entry
	-- and overflow affordance at their prescribed positions.
	for i,id in ipairs(ordered) do
		local a=available[id]
		if a and (a.randomFavorite or a.addonOverflow or key=='smart' and i==1
			or key=='mounts' and i==2 and lastVashjir and tonumber(a.spell)==75207) then place(i,id) end
	end
	for i,a in ipairs(previous or {}) do
		if i>#ordered then break end
		if not result[i] then place(i,identity(a)) end
	end
	local hole=1
	for _,id in ipairs(ordered) do
		if available[id] then
			while result[hole] do hole=hole+1 end
			place(hole,id)
		end
	end
	return result
end

-- The generated set belongs to the current bag contents, never SavedVariables.
local frame = CreateFrame('Frame')
local pendingItems = {}
local function refreshConsumables()
	if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemID
		and C_Item and C_Item.GetItemInfoInstant and C_Item.GetItemInfo and C_Item.GetItemSpell) then return end
	local seen, groups, result = {}, {}, {}
	local level = UnitLevel('player')
	wipe(pendingItems)
	for bag=0,NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS do
		for slot=1,C_Container.GetContainerNumSlots(bag) do
			local id = C_Container.GetContainerItemID(bag,slot)
			if id and not seen[id] then
				seen[id]=true
				local _,_,_,_,_,class,sub = C_Item.GetItemInfoInstant(id)
				if class==0 and sub then
					local name,_,_,_,required = C_Item.GetItemInfo(id)
					if not name then pendingItems[id]=true
					elseif (required or 0)<=level and C_Item.GetItemSpell(id) then
						groups[sub]=groups[sub] or {}
						table.insert(groups[sub],{id=id,level=required or 0})
					end
				end
			end
		end
	end
	for _,group in pairs(groups) do
		table.sort(group,function(a,b)
			if a.level~=b.level then return a.level>b.level end
			return a.id<b.id
		end)
	end
	-- Reserve room for different uses before filling with variants.
	local priority={1,5,7,2,3,8,0,6,9,4}
	for rank=1,12 do
		local before=#result
		for _,sub in ipairs(priority) do
			local entry=groups[sub] and groups[sub][rank]
			if entry then result[#result+1]=map.item("item:"..entry.id) end
			if #result==12 then break end
		end
		if #result==12 or #result==before then break end
	end
	if CPAPI.IsEventValid('GET_ITEM_INFO_RECEIVED') then
		if next(pendingItems) then frame:RegisterEvent('GET_ITEM_INFO_RECEIVED') else frame:UnregisterEvent('GET_ITEM_INFO_RECEIVED') end
	end
	local previous=env.Consumables or {}
	result=positionEntries('consumables',result,previous)
	local same=#result==#previous
	if same then for i,a in ipairs(result) do if a.item~=previous[i].item then same=false;break end end end
	if same then return false end
	env.Consumables=result
	return true
end

local function refresh(key, create)
	local preset = presets[key]
	local rings = env:GetData(true)
	local set = rings[preset.name]
	local expected = ConsolePortManagedRings[key]
	if set and not create then
		if not expected then
			if CPAPI.JournalStage then CPAPI.JournalStage('generate.'..key,'cancelled','manual owner') end
			return false
		end
		if #set ~= #expected then
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('generate.'..key,'cancelled',#expected,#set,'edited length') end
			detach(key); return false
		end
		for i, action in ipairs(set) do
			if travelIdentity(key, signature(action)) ~= travelIdentity(key, expected[i]) then
				if CPAPI.JournalStage then CPAPI.JournalStage('generate.'..key,'cancelled','edited entry') end
				detach(key); return false
			end
		end
	end
	if not set and env:GetSet(preset.name, true) then return false end
	local content, state = {}, {}
	if preset.build(content) == false then
		if CPAPI.JournalStage then CPAPI.JournalStage('generate.'..key,'unverified','provider unavailable') end
		return false
	end
	local discovered=#content
	content = positionEntries(key,content,expected and set)
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('generate.'..key,'observed',discovered,#content,#content==0 and 'empty' or 'positioned') end
	if #content == 0 and not set and key ~= 'addons' and not (key == 'mounts' and db('ringMountFavoritesOnly')) then return false end
	if not set then
		local id = env:CreateSet(preset.name, rings)
		if not id then
			CPAPI.JournalFinding('rings','CREATE_REJECTED','Set identifier after managed creation',key,
				'suspected anomaly','Presets.refresh','warning')
			return false
		end
		set = rings[id]
	end
	if key == 'pets' then
		local index = env.Attributes.MetadataIndex
		set[index] = set[index] or {}
		set[index].battlePetRing = true
	end
	for i, action in ipairs(content) do state[i] = signature(action) end
	local same = not create and expected and #state == #expected
	if same then for i = 1, #state do if state[i] ~= expected[i] then same = false; break end end end
	if same then return false end
	for i = #set, 1, -1 do set[i] = nil end
	for i, action in ipairs(content) do set[i] = action end
	ConsolePortManagedRings[key] = state
	if CPAPI.JournalHealth then CPAPI.JournalHealth.Ring(key,set,state) end
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('commit.'..key,#set==#state and 'confirmed' or 'mismatch',#state,#set,'assigned length') end
	CPAPI.JournalEvent('rings','generated',key,#state)
	return true
end

local loading, pendingChanges, pendingAddons
local queued, petVisibilityChanged
local requested, dirty = {}, {}
local function update()
	queued = nil
	if loading or InCombatLockdown() or not env.IsDataReady then return end
	if env.Frame:IsShown() then return end
	ConsolePortManagedRings = ConsolePortManagedRings or {}
	local addonsChanged = pendingAddons
	local changed = pendingChanges or petVisibilityChanged
	local worked = false
	if dirty.consumables and (env:GetSet('Smart',true) or db('ringGeneratesmart')) then
		worked=true
		dirty.consumables=nil
		local ok,result=pcall(refreshConsumables)
		if ok then changed=changed or result else CPAPI.OptionalFault('Consumables',result) end
	end
	dirty.consumables=nil
	petVisibilityChanged = nil
	for _, key in ipairs(order) do
		local enabled = db('ringGenerate' .. key)
		if key == 'pets' then enabled = enabled and db('ringPetsEnabled') end
		if key == 'pings' and db('ringGeneratesmart') and not env:GetSet('Pings', true) then
			enabled = true
		end
		local recreate = requested[key] or not ConsolePortManagedRings[key]
		if enabled and recreate and not requested[key] and env:GetSet(presets[key].name, true) then recreate = false end
		if enabled and dirty[key] then
			if worked then
				pendingChanges,pendingAddons=changed,addonsChanged
				queued=true
				C_Timer.After(0,update)
				return
			end
			worked=true
			local ok, modified = pcall(refresh, key, recreate)
			if ok and modified then
				changed = true
				if key=="addons" then addonsChanged=true end
			end
			if not ok then CPAPI.OptionalFault('Ring '..key,modified) end
		end
		requested[key], dirty[key] = nil, nil
	end
	pendingChanges,pendingAddons=nil,nil
	if changed then
		env.Frame:QueueRefresh()
		env:TriggerEvent('OnManagedRingsChanged',addonsChanged)
	end
end

local function schedule()
	if queued or loading or InCombatLockdown() then return end
	queued = true
	C_Timer.After(0.25, update)
end

local function mountFilterChanged()
	if not db('ringGeneratemounts') then return end
	dirty.mounts = true
	if db('ringGeneratesmart') then dirty.smart = true end
	schedule()
end
db:RegisterCallback('Settings/ringMountFavoritesOnly', mountFilterChanged, frame)
if C_MountJournal and C_MountJournal.SetIsFavorite then
	hooksecurefunc(C_MountJournal, 'SetIsFavorite', function()
		if db('ringMountFavoritesOnly') then mountFilterChanged() end
	end)
end

local watchedLibrary
local function addonRegistered()
	registryReady = nil
	if db('ringGenerateaddons') then dirty.addons,dirty.smart=true,true;schedule() end
end
local function watchRegistration()
	local lib=LibStub('LibDBIcon-1.0',true)
	if lib and lib~=watchedLibrary and lib.RegisterCallback then
		watchedLibrary=lib
		lib.RegisterCallback(frame,'LibDBIcon_IconCreated',addonRegistered)
	end
end
local eventRings = {
	ADDON_LOADED={'addons'},
	ZONE_CHANGED = {}, ZONE_CHANGED_INDOORS = {}, ZONE_CHANGED_NEW_AREA = {'pets'},
	BAG_UPDATE_DELAYED = {'travel'},
	PLAYER_LEVEL_UP = {}, PLAYER_LEAVING_WORLD={},
	NEW_TOY_ADDED = {'travel'},
	TOYS_UPDATED = {'travel'},
	PLAYER_EQUIPMENT_CHANGED = {'travel'},
	SPELLS_CHANGED = {'travel','professions','smart'},
	NEW_MOUNT_ADDED = {'mounts'},
	MOUNT_JOURNAL_USABILITY_CHANGED = {'mounts'},
	MOUNT_JOURNAL_SEARCH_UPDATED = {'mounts'},
	QUEST_LOG_UPDATE = {'smart'},
	UPDATE_EXTRA_ACTIONBAR = {'smart'},
}
if env.Toys then eventRings.UPDATE_MACROS={};eventRings.ACTIONBAR_SLOT_CHANGED={} end
if CPAPI.IsCamelotVersion and CPAPI.IsEventValid('SKILL_LINES_CHANGED') then
	eventRings.SKILL_LINES_CHANGED={'professions','smart'}
end
frame:SetScript('OnEvent', function(_, event, id, success)
	if env.Toys and (event=='UPDATE_MACROS' or event=='ACTIONBAR_SLOT_CHANGED') then
		if ((event=='UPDATE_MACROS' and env.Toys.watchesMacros) or (event=='ACTIONBAR_SLOT_CHANGED' and env.Toys.watchesSlots)) and not env.Toys.assignmentQueued then
			env.Toys.assignmentQueued=true
			RunNextFrame(function() env.Toys.assignmentQueued=nil;env.Frame:QueueRefresh() end)
		end
		return
	end
	if event=='PLAYER_LEAVING_WORLD' then
		loading=true
		wipe(pendingItems)
		if CPAPI.IsEventValid('GET_ITEM_INFO_RECEIVED') then frame:UnregisterEvent('GET_ITEM_INFO_RECEIVED') end
		return
	elseif event=='PLAYER_ENTERING_WORLD' then loading=nil end
	if event=='GET_ITEM_INFO_RECEIVED' then
		if not pendingItems[id] then return end
		pendingItems[id]=nil
		if not next(pendingItems) then frame:UnregisterEvent(event) end
		if not success then return end
		dirty.consumables=true
		return schedule()
	end
	if event=='BAG_UPDATE_DELAYED' or event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_LEVEL_UP' then dirty.consumables=true end
	if event == 'PLAYER_REGEN_ENABLED' then
		-- Requests that arrived in combat keep their dirty flags.
		if next(dirty) or pendingChanges then schedule() end
		return
	end
	if event == 'ADDON_LOADED' then registryReady = nil; watchRegistration() end
	if event == 'NEW_TOY_ADDED' or event == 'TOYS_UPDATED' or event == 'PLAYER_ENTERING_WORLD' then
		travelToys=nil
		if env.Toys then env.Toys:CollectionEvent(event,id) end
	end
	if supported('mounts') and db('ringGeneratemounts') and (event == 'ZONE_CHANGED' or event == 'ZONE_CHANGED_INDOORS' or event == 'ZONE_CHANGED_NEW_AREA' or event == 'SPELLS_CHANGED') then
		if flightAllowed() ~= lastFlight or inVashjir() ~= lastVashjir then dirty.mounts = true end
		if (event == 'ZONE_CHANGED' or event == 'ZONE_CHANGED_INDOORS') and not dirty.mounts then return end
	end
	local keys = eventRings[event] or order
	for _, key in ipairs(keys) do
		if supported(key) and db('ringGenerate' .. key) and (key ~= 'pets' or db('ringPetsEnabled')) then dirty[key] = true end
	end
	if db('ringGeneratesmart') then dirty.smart = true end
	if next(dirty) then schedule() end
end)
for event in pairs(eventRings) do if CPAPI.IsEventValid(event) then frame:RegisterEvent(event) end end
local petEvents = {'PET_JOURNAL_LIST_UPDATE','NEW_PET_ADDED','PET_JOURNAL_PET_DELETED',
	'PET_JOURNAL_PET_RESTORED','PET_JOURNAL_PET_REVOKED','PET_BATTLE_LEVEL_CHANGED',
	'PET_BATTLE_CLOSE','COMPANION_UPDATE'}
local petEventsActive
configurePetEvents = function()
	local active = supported('pets') and db('ringPetsEnabled') and db('ringGeneratepets')
	if petEventsActive == active then return end
	petEventsActive = active
	for _, event in ipairs(petEvents) do
		if CPAPI.IsEventValid(event) then
			eventRings[event] = {'pets'}
			if active then frame:RegisterEvent(event) else frame:UnregisterEvent(event) end
		end
	end
end
local function petSettingsChanged()
	configurePetEvents()
	dirty.pets, dirty.smart = true, true
	schedule()
end
db:RegisterCallback('Settings/ringPetsEnabled', function()
	petVisibilityChanged = true
	petSettingsChanged()
end, frame)
for _, key in ipairs({'ringPetLevel',
	'ringPetFavorites','ringPetUnique','ringPetFavoritesOnly'}) do
	db:RegisterCallback('Settings/' .. key, petSettingsChanged, frame)
end
for _, event in ipairs({'PLAYER_ENTERING_WORLD','PLAYER_REGEN_ENABLED'}) do frame:RegisterEvent(event) end

local function change(key, enabled)
	if not supported(key) then return end
	if enabled and (key=='addons' or key=='all') then watchRegistration() end
	ConsolePortManagedRings = ConsolePortManagedRings or {}
	if enabled and (key=='smart' or key=='all') then dirty.consumables=true end
	if key == 'all' then
		for _, member in ipairs(order) do
			setCheck(member, enabled)
			requested[member], dirty[member] = enabled or nil, enabled or nil
			if not enabled then ConsolePortManagedRings[member] = nil end
		end
	else
		requested[key], dirty[key] = enabled or nil, enabled or nil
		dirty.smart = db('ringGeneratesmart') or nil
		if not enabled then
			ConsolePortManagedRings[key] = nil
			setCheck('all', false)
		elseif key == 'smart' and supported('pings') then
			setCheck('pings', true)
		end
	end
	configurePetEvents()
	schedule()
end

SLASH_CPRINGPRESET1 = '/cpring'
SlashCmdList.CPRINGPRESET = function(input)
	local key = strtrim(input or ''):lower()
	if not supported(key) or (key ~= 'all' and not presets[key]) then return print('ConsolePort VR: choose a Generate Ring checkbox in settings.') end
	setCheck(key, true)
	change(key, true)
end
for _, key in ipairs({'all','travel','mounts','professions','markers','pings','pets','addons','smart'}) do
	local option = 'ringGenerate' .. key
	db:RegisterCallback('Settings/' .. option, function()
		if not changing then change(key, db(option) == true) end
	end, frame)
end

-- Keep existing managed sets opted in after upgrading from one-shot controls.
env:AddLoader(function()
	dirty.consumables=true
	watchRegistration()
	configurePetEvents()
	if Minimap and Minimap.HookScript then
		local function checkRegistrations()
			if db('ringGenerateaddons') and Minimap:GetNumChildren()~=childCount then addonRegistered() end
		end
		Minimap:HookScript('OnEnter',checkRegistrations)
		env.Frame:HookScript('OnShow',checkRegistrations)
	end
	env.Frame:HookScript('OnHide', function() if next(dirty) or pendingChanges then schedule() end end)
	for _, key in ipairs(order) do
		if ConsolePortManagedRings and ConsolePortManagedRings[key] then setCheck(key, true) end
		dirty[key] = true
	end
	schedule()
end)


db:RegisterCallback('OnRingContentChanged', function(_, setID)
	for _, key in ipairs(order) do
		if presets[key].name == setID and db('ringGenerate' .. key) then dirty[key] = true end
	end
	if next(dirty) then schedule() end
end, frame)


env:RegisterCallback('OnSetChanged', function(_, setID)
	for _, key in ipairs(order) do
		if presets[key].name == setID and db('ringGenerate' .. key) then dirty[key] = true end
	end
	if next(dirty) then schedule() end
end, frame)
