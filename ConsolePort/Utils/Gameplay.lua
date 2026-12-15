-- Feature-local ownership checks. Never infer "uncollected" from missing data.
local api = CPAPI
function api.UncollectedLoot(link)
	link = api.Scrub(link)
	if type(link) ~= 'string' then return end
	local species = tonumber(link:match('battlepet:(%d+)'))
	local id = tonumber(link:match('item:(%d+)'))
	if not id and not species then return end
	local pet, mount, toy, transmog = C_PetJournal, C_MountJournal, C_ToyBox, C_TransmogCollection
	if id and mount and mount.GetMountFromItem and mount.GetMountInfoByID then
		local mountID = api.Scrub(mount.GetMountFromItem(id))
		if mountID and mountID > 0 then
			local name,_,_,_,_,_,_,_,_,_,owned = mount.GetMountInfoByID(mountID)
			if api.Scrub(name) and api.Scrub(owned) == false then return 'Mount' end
		end
	end
	if id and toy and toy.GetToyInfo and PlayerHasToy and api.Scrub(toy.GetToyInfo(id)) then
		if api.Scrub(PlayerHasToy(id)) == false then return 'Toy' end
	end
	if pet and pet.GetNumCollectedInfo then
		if not species and id and pet.GetPetInfoByItemID then species = api.Scrub(select(13,pet.GetPetInfoByItemID(id))) end
		if species and api.Scrub(pet.GetNumCollectedInfo(species)) == 0 then return 'Battle Pet' end
	end
	if id and transmog and transmog.GetItemInfo and transmog.GetAllAppearanceSources and transmog.PlayerHasTransmogItemModifiedAppearance then
		local appearance = api.Scrub(transmog.GetItemInfo(link))
		local sources = appearance and transmog.GetAllAppearanceSources(appearance)
		if sources and #sources > 0 then
			for _,source in ipairs(sources) do
				if api.Scrub(transmog.PlayerHasTransmogItemModifiedAppearance(source)) ~= false then return end
			end
			return 'Appearance'
		end
	end
end

function api.ProtectCleanupItem(bag, slot, info, marketTotal)
	local id, link = api.Scrub(info.itemID), api.Scrub(info.hyperlink)
	if not id or not link or ConsolePortCleanupKeep and ConsolePortCleanupKeep[id] then return true end
	local questInfo = C_Container.GetContainerItemQuestInfo
	local quest = questInfo and questInfo(bag,slot)
	if quest and (api.Scrub(quest.isQuestItem) or api.Scrub(quest.questID)) then return true end
	local name,_,quality,_,_,_,_,_,equip,_,vendor,class,sub = C_Item.GetItemInfo(link)
	quality,class,sub,equip = api.Scrub(quality,class,sub,equip)
	if not api.Scrub(name) or not quality or not class then return true end
	-- Reserve gear, quest items and collectible item classes even on clients
	-- without a collection journal. Keep expensive stacks at either valuation.
	if quality >= 3 or class == 12 or class == 17 or class == 15 and (sub == 2 or sub == 5)
		or equip and equip ~= '' and equip ~= 'INVTYPE_NON_EQUIP_IGNORE' then return true end
	local count = api.Scrub(info.stackCount) or 1
	if marketTotal == nil and api.CleanupMarketPrice then
		local price,_,_,paid = api.CleanupMarketPrice(id,link)
		marketTotal = price and (paid and price or price * count)
	end
	return (marketTotal or 0) >= 1000000 or (api.Scrub(vendor) or 0)*count >= 1000000 or api.UncollectedLoot(link) ~= nil
end

-- Native observations are shared within a frame. Secure lockdown decisions
-- continue to use the client's live lockdown predicate at the point of use.
api.Gameplay = {}
local epoch = 0
function api.InvalidateGameplay()
	epoch = epoch + 1
end
local function observation(key, query, unit)
	if not query then api.Gameplay[key] = function() return nil end; return end
	local stamp, generation, value
	api.Gameplay[key] = function()
		local now = GetTime()
		if stamp ~= now or generation ~= epoch then
			if unit then value = api.Scrub(query(unit)) else value = api.Scrub(query()) end
			stamp, generation = now, epoch
		end
		return value
	end
end
observation('mounted', IsMounted)
observation('flying', IsFlying)
observation('swimming', IsSwimming)
observation('underwater', IsSubmerged)
observation('vehicle', UnitInVehicle, 'player')
observation('afk', UnitIsAFK, 'player')
observation('dead', UnitIsDeadOrGhost, 'player')
observation('combat', UnitAffectingCombat, 'player')

-- Sample activity and velocity together using the same clock and invalidation
-- generation as the single-value observations above.
do
	local stamp, generation, active, speed
	function api.Gameplay.gliding()
		local now = GetTime()
		if stamp ~= now or generation ~= epoch then
			active, speed = nil, nil
			if C_PlayerInfo and C_PlayerInfo.GetGlidingInfo then
				local gliding, _, velocity = C_PlayerInfo.GetGlidingInfo()
				active, speed = api.Scrub(gliding, velocity)
			end
			stamp, generation = now, epoch
		end
		return active, speed
	end
end

-- Use the native normalized mana value where it is readable. A zero-capacity
-- resource is never low mana. Secondary mana pools matter in other forms.
function api.IsLowMana()
	local maximum=api.Scrub(UnitPowerMax('player',0))
	if maximum and maximum<=0 then return false,'empty pool' end
	if maximum then
		local value=api.Scrub(UnitPower('player',0))
		if value then return value<=maximum*.20,'points' end
	end
	-- Power type describes the active bar, not every available pool.
	local hasMana=UnitHasPowerType and api.Scrub(UnitHasPowerType('player',0))
	local primary=api.Scrub(UnitPowerType('player'))
	local fraction=UnitPowerPercent and api.Scrub(UnitPowerPercent('player',0,false))
	if fraction and (maximum or hasMana or primary==0 or fraction>0) then
		return fraction<=.20,'fraction'
	end
	-- The optional deficit is useful only when the client exposes BOTH values.
	-- Never read a curve result back from a UI region or retain a stale warning.
	if maximum and UnitPowerMissing then
		local missing=api.Scrub(UnitPowerMissing('player',0))
		if missing then return maximum-missing<=maximum*.20,'deficit' end
	end
	return nil,(maximum or hasMana or primary==0) and 'restricted' or 'unknown pool'
end

-- This is a display sink only. Never read back a restricted alpha or use it for decisions.
local manaCurve
function api.SetManaWarningAlpha(region)
	if not (C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType and Enum.LuaCurveType.Step and UnitPowerPercent) then return end
	if not manaCurve then
		manaCurve=C_CurveUtil.CreateCurve()
		manaCurve:SetType(Enum.LuaCurveType.Step)
		manaCurve:AddPoint(0,1)
		manaCurve:AddPoint(.2000001,0)
		manaCurve:AddPoint(1,0)
	end
	local alpha=UnitPowerPercent('player',0,false,manaCurve)
	region:SetAlpha(alpha)
	-- The animation loops even when the native gate is transparent. Only a
	-- public curve result can tell other consumers which side is visible.
	local public=api.Scrub(alpha)
	if type(public)=='number' then return true,public>0 end
	-- Describe access only. The actual alpha never leaves the display path.
	return true,nil,issecretvalue and issecretvalue(alpha) and 'secret curve' or 'no public alpha'
end

local active, priority, expires = nil, 0, 0
local channels = {}
function api.AllowFeedback(event, rank, channel, duration)
	local now = GetTime()
	if now < expires and event ~= active and rank < priority then return false end
	if now >= expires or active ~= event then
		wipe(channels)
		active, priority, expires = event, rank, now + duration
	end
	if channels[channel] then return false end
	channels[channel] = true
	return true
end

local faults = {}
function api.OptionalFault(owner, message)
	message = tostring(message)
	if faults[owner] == message then return end
	faults[owner] = message
	geterrorhandler()('ConsolePort VR ['..owner..'] '..message)
end
