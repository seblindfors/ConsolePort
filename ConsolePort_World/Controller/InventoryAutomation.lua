-- Retired per-character container and vendor automation. Preserve unrelated saved fields.
if not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.bagCapacity) then return end
local env,db = CPAPI.GetEnv(...)
local function migrate()
	if type(ConsolePortInventoryRules)=='table' then
		ConsolePortInventoryRules.containers=nil
		ConsolePortInventoryRules.restock=nil
	end
end
if CPAPI.IsRetailVersion then migrate() end
if CPAPI.IsRetailVersion then db:RegisterCallback('OnDataLoaded',migrate) end
-- One snapshot per collection pass. Reserve capacity only after the entire stack fits.
function env:BagReservation()
	local started=debugprofilestop and debugprofilestop()
	local space, partial = {}, {}
	local reagentBag = Enum.BagIndex.ReagentBag
	local function key(link) return link:match('|H(item:[^|]+)|h') or link end
	for bag=0,NUM_TOTAL_EQUIPPED_BAG_SLOTS or reagentBag or NUM_BAG_SLOTS do
		local free,family = C_Container.GetContainerNumFreeSlots(bag)
		if free and free > 0 then space[#space+1]={free=free,family=family, reagent=bag==reagentBag} end
		for slot=1,C_Container.GetContainerNumSlots(bag) do
			local item=C_Container.GetContainerItemInfo(bag,slot)
			if item and item.hyperlink and not item.isLocked then
				local k=key(item.hyperlink)
				local entry=partial[k] or {slots=0,count=0}
				entry.slots=entry.slots+1
				entry.count=entry.count+item.stackCount
				partial[k]=entry
			end
		end
	end
	CPAPI.JournalSpan('inventory','InventoryAutomation.BagReservation',started)
	return function(link,count,probe)
		if not link or not count or count<1 then return end
		local _,_,_,_,_,_,_,maximum,_,_,_,_,_,_,_,_,reagent=C_Item.GetItemInfo(link)
		if not maximum or maximum<1 then return end
		local family=C_Item.GetItemFamily(link) or 0
		local k=key(link)
		local entry=partial[k] or {slots=0,count=0}
		local needed=math.max(0,math.ceil((count+entry.count)/maximum)-entry.slots)
		local available=0
		local function specialty(b)
			return b.reagent and reagent or not b.reagent and b.family and bit.band(family,b.family)~=0
		end
		for _,b in ipairs(space) do
			if specialty(b) or not b.reagent and b.family==0 then available=available+b.free end
		end
		if needed>available then CPAPI.JournalEvent('inventory','capacity rejected',needed,available); return false end
		if probe then return true end
		entry.slots=entry.slots+needed
		entry.count=entry.count+count
		partial[k]=entry
		for pass=1,2 do
			for _,b in ipairs(space) do
				if needed==0 then return true end
				if pass==1 and specialty(b) or pass==2 and not b.reagent and b.family==0 then
					local take=math.min(b.free,needed)
					b.free,needed=b.free-take,needed-take
				end
			end
		end
		return true
	end
end
