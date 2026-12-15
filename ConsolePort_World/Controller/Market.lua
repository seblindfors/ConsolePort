if not (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.market)) then return end
local env = CPAPI.GetEnv(...)
local frame = CreateFrame('Frame')
local api = C_AuctionHouse
local open, wanted, active, browseFallback
local retryTimer, syncEvents
local nextReplication = 0
local lastRequest = -math.huge
local status = 'No scan requested.'
local batchSize, maxBatch = 75, 640
local refreshAge = 30 * 60

function env:FormatMarketMoney(copper)
	local formatter = C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString or GetCoinTextureString
	if formatter then return formatter(copper) end
	return ('%dg %ds %dc'):format(math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100)
end

local function region() return tostring(GetCurrentRegion()) end
local function partition() return region() .. '/' .. tostring(GetRealmID()) end

local function browseKey() return 'browse/' .. partition() end

-- A realm ID can differ from the home realm ID embedded in the player GUID.
-- Consult that specific alternate key rather than using arbitrary realm prices.
local function homePartition()
	if not UnitGUID then return end
	local guid = CPAPI.Scrub(UnitGUID('player'))
	local id = type(guid) == 'string' and guid:match('^Player%-(%d+)%-')
	if id then
		local key = region() .. '/' .. id
		if key ~= partition() then return key end
	end
end
local function snapshot()
	return ConsolePortMarketCache and ConsolePortMarketCache[partition()]
end

local function itemString(link)
	return type(link) == 'string' and (link:match('|H(item:[^|]+)|h') or link:match('^(item:[%d:%-]+)$'))
end

-- Exclude link fields describing the viewer, not the auctioned item.
local function variant(link)
	local key = itemString(link)
	if not key then return end
	key = key:gsub('^(([^:]*:)[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:)[^:]*:[^:]*:[^:]*:', '%1:::')
	return key:gsub(':+$', '')
end

local function previousPrice(saved, key, itemID)
	local cache = saved[key]
	local prices = cache and cache.previousPrices
	return prices and (prices[itemID] or prices[tostring(itemID)]), cache and cache.previousTime
end

local function getPartitionPrice(saved, key, itemID, exact)
	local cache = saved[key]
	local price = exact and cache and cache.variants and cache.variants[exact]
	if price then return price, cache.time end
	local sampled = saved['browse/' .. key]
	local entry = sampled and (sampled[itemID] or sampled[tostring(itemID)])
	if entry and (not cache or not cache.time or entry.time >= cache.time) then return entry.price, entry.time, true end
	local indicative = cache and cache.prices and (cache.prices[itemID] or cache.prices[tostring(itemID)])
	if indicative then return indicative, cache.time, true end
	if entry then return entry.price, entry.time, true end
end

local function getPurchase(saved, key, itemID, exact)
	local recent = saved['purchase/' .. key]
	local purchase = recent and (recent[itemID] or recent[tostring(itemID)])
	if purchase and (not purchase.variant or purchase.variant == exact) then return purchase end
end

function env:GetMarketEstimate(itemID, link)
	local saved = ConsolePortMarketCache
	if not saved then return end
	local regional = saved['commodity/' .. region()]
	local commodity = regional and (regional[itemID] or regional[tostring(itemID)])
	if commodity then return commodity.price, commodity.time end
	local current, home = partition(), homePartition()
	local exact = variant(link)
	local price, time, approximate = getPartitionPrice(saved, current, itemID, exact)
	if price then return price, time, approximate end
	if home then
		price, time, approximate = getPartitionPrice(saved, home, itemID, exact)
		if price then return price, time, approximate end
	end
	local purchase = getPurchase(saved, current, itemID, exact) or (home and getPurchase(saved, home, itemID, exact))
	if purchase then return purchase.price, purchase.time, false, true end
	price, time = previousPrice(saved, current, itemID)
	if not price and home then price, time = previousPrice(saved, home, itemID) end
	if price then return price, time, true, false, true end
end

function CPAPI.CleanupMarketPrice(id,link)
	return env:GetMarketEstimate(id,link)
end

local function report(message)
	status = message
	print('ConsolePort VR market: ' .. message)
end

-- Only the current request owns the listener, timers and temporary prices.
local scan, interrupt
local sending, loadingWorld
local function formatCount(n)
	local s = tostring(n)
	return (s:reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,',''))
end

local function note(key, phase, expected, observed, detail)
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(key,phase,expected,observed,detail) end
end

local function stamp(job, phase, detail)
	note('marketScan',phase,job.count,job.offset,detail)
end

local function progress(job)
	return job.offset and math.floor(100 * job.offset / job.count) or 0
end

local function announce(job)
	local reached = math.floor(progress(job)/10)*10
	if reached <= job.milestone then return end
	local marks = {}
	for n=job.milestone+10,reached,10 do marks[#marks+1]=n..'%' end
	job.milestone=reached
	note('marketProgress','observed',reached,job.offset,job.count)
	local message='Processing '..table.concat(marks,', ')..' ('..formatCount(job.offset)..'/'..formatCount(job.count)..').'
	if reached==100 then
		stamp(job,'pending','validating complete row count')
		message=message..' Validating results...'
	end
	report(message)
end

local function memory()
	if not collectgarbage then return end
	local ok,kb=pcall(collectgarbage,'count')
	if ok and type(kb)=='number' then return math.floor(kb) end
end

local function stopTimer(job,key)
	local t=job[key]
	if t then t:Cancel();job[key]=nil end
end

local function release(job,phase,reason)
	stopTimer(job,'deadline')
	stopTimer(job,'pauseTimer')
	active,loadingWorld=nil,nil
	job.wake,job.resume,job.loading,job.schedule=nil,nil,nil,nil
	syncEvents()
	local now=GetTime()
	local elapsed=math.floor((now-job.sent)*1000)
	note('marketElapsed',phase,elapsed,math.floor((job.work or 0)*1000),'elapsed ms / slice work us')
	if job.slices then
		note('marketIdentity','sample',job.count,job.signature,'resolved row fingerprint / no server ID')
		note('marketBudget','sample',job.slices,job.adjustments,('max %d reads / %d us'):format(job.peak,job.slowest*1000))
		note('marketIO','sample',job.reads,job.links,'row / link reads')
		note('marketMetadata','sample',job.loads,job.hits,'load requests / exact link reuses')
		note('marketRecovery','sample',job.deferred-job.recovered,
			math.floor(1000*(job.waited+(job.since and now-job.since or 0))),'pending / open recovery windows ms')
		note('marketHeap','sample',job.heap,job.high,'Lua heap KiB at start / sampled high')
	end
	local listening=frame.IsEventRegistered and frame:IsEventRegistered('REPLICATE_ITEM_LIST_UPDATE')
	note('marketCleanup',listening and 'mismatch' or listening==false and 'released' or 'unverified',false,listening,reason)
	stamp(job,phase,reason)
end

local function fail(job, message, reason)
	if active ~= job then return end
	local cancelled=reason=='closed' or reason=='logout' or reason=='expired' or reason=='new request'
	release(job,cancelled and 'cancelled' or 'incomplete',reason)
	note('market',cancelled and 'cancelled' or 'incomplete','prices refreshed',false,reason)
	report(message .. ' Previous prices retained.')
end

-- Replication events expose neither the request ID nor the server's total.
local function stage(job,phase,detail)
	if not CPAPI.JournalCheckpoint then return end
	local now=GetTime()
	CPAPI.JournalCheckpoint('marketResponse',phase,job.count,job.offset,detail)
	CPAPI.JournalCheckpoint('marketTimes',phase,math.floor(((job.received or now)-job.sent)*1000),
		job.received and math.floor((now-job.received)*1000),job.late and 'late response window' or 'initial window')
	if job.deferred then
		CPAPI.JournalCheckpoint('marketRows',phase,job.deferred,job.recovered,'extra updates '..job.updates)
		CPAPI.JournalCheckpoint('marketValidation',phase,job.offset,job.rejected or 0,'validated / rejected')
		if phase=='incomplete' then
			CPAPI.JournalCheckpoint('marketStop',phase,job.index,job.deferred-job.recovered,job.field or detail)
			CPAPI.JournalCheckpoint('marketVolume',phase,job.count,job.volume,detail)
		end
	end
end

local function receiveBrowse(results)
	if not open or not api then return end
	results = results or (api.GetBrowseResults and api.GetBrowseResults())
	if type(results) ~= 'table' or #results == 0 then return end
	ConsolePortMarketCache = ConsolePortMarketCache or {}
	local key = browseKey()
	local prices = ConsolePortMarketCache[key] or {}
	local now, observed = GetServerTime(), {}
	for _, result in ipairs(results) do
		local id = result.itemKey and CPAPI.Scrub(result.itemKey.itemID)
		local price = CPAPI.Scrub(result.minPrice)
		if type(id) == 'number' and type(price) == 'number' and price > 0
			and (not observed[id] or price < observed[id]) then observed[id] = price end
	end
	local count = 0
	for id, price in pairs(observed) do prices[id] = {price = price, time = now}; count = count + 1 end
	ConsolePortMarketCache[key] = prices
	if browseFallback and count > 0 then
		browseFallback = nil
		report(('Full scan unavailable. Cached browse prices for %d items.'):format(count))
	end
end

local function receiveItemSearch(itemKey)
	if not open or type(itemKey) ~= 'table' or not api or not api.GetNumItemSearchResults
		or not api.GetItemSearchResultInfo then return end
	local id = CPAPI.Scrub(itemKey.itemID)
	if type(id) ~= 'number' or id < 1 then return end
	local cheapest
	for index = 1, api.GetNumItemSearchResults(itemKey) do
		local row = api.GetItemSearchResultInfo(itemKey, index)
		if row then
			local amount, quantity = CPAPI.Scrub(row.buyoutAmount, row.quantity)
			if type(amount) == 'number' and amount > 0 and type(quantity) == 'number' and quantity > 0 then
				local unit = math.ceil(amount / quantity)
				cheapest = cheapest and math.min(unit, cheapest) or unit
			end
		end
	end
	if cheapest then receiveBrowse({{itemKey = itemKey, minPrice = cheapest}}) end
end

local pendingPurchases = {}
if hooksecurefunc and api and api.PlaceBid and api.GetAuctionInfoByID then
	-- Observe a player-initiated bid. Publish only a matching confirmed buyout.
	hooksecurefunc(api, 'PlaceBid', function(auctionID, amount)
		if not open then return end
		auctionID, amount = CPAPI.Scrub(auctionID, amount)
		if type(auctionID) ~= 'number' or type(amount) ~= 'number' then return end
		local ok, row = pcall(api.GetAuctionInfoByID, auctionID)
		if not ok or not row or not row.itemKey then return end
		local id, buyout, link = CPAPI.Scrub(row.itemKey.itemID, row.buyoutAmount, row.itemLink)
		if type(id) ~= 'number' or type(buyout) ~= 'number' or buyout <= 0 or amount ~= buyout then return end
		local now = GetServerTime()
		for key, purchase in pairs(pendingPurchases) do
			if now - purchase.time > 30 then pendingPurchases[key] = nil end
		end
		pendingPurchases[auctionID] = {itemID = id, price = buyout, variant = variant(link),
			time = now, key = partition()}
	end)
end

local function purchaseCompleted(auctionID)
	local purchase = pendingPurchases[auctionID]
	if not purchase then return end
	pendingPurchases[auctionID] = nil
	if GetServerTime() - purchase.time > 30 then return end
	ConsolePortMarketCache = ConsolePortMarketCache or {}
	local key = 'purchase/' .. purchase.key
	local recent = ConsolePortMarketCache[key] or {}
	recent[purchase.itemID] = {price = purchase.price, time = purchase.time, variant = purchase.variant}
	ConsolePortMarketCache[key] = recent
end

local function requestBrowse()
	local ah = AuctionHouseFrame
	local buy = ah and ah.BuyFrame
	local box = buy and buy.SearchBar and buy.SearchBar.SearchBox
	if not open or browseFallback or not api.SendBrowseQuery or not buy or not buy:IsShown()
		or (box and box:GetText() ~= '') then return end
	local ready, available = pcall(api.IsThrottledMessageSystemReady)
	if not ready or not available then return end
	browseFallback = true
	local order = Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price
	local sorts = order and {{sortOrder = order, reverseSort = false}} or {}
	local ok = pcall(api.SendBrowseQuery, {searchString = '', sorts = sorts})
	if not ok then browseFallback = nil end
end

interrupt=function(job,reason)
	if job~=active then return end
	job.field=reason
	stage(job,'incomplete',reason)
	fail(job,'Scan cancelled ('..reason..').',reason)
end

-- The native list is shared. Any other submission breaks our claim to it,
-- even when the new result happens to contain the same number of rows.
if api and api.ReplicateItems and hooksecurefunc then
	hooksecurefunc(api,'ReplicateItems',function()
		if active and not sending then interrupt(active,'new request') end
	end)
end

local function pause(job,reason)
	if job.paused then return end
	if job.offset then announce(job) end
	job.paused=reason
	job.pauseAt=GetTime()
	stopTimer(job,'deadline')
	job.pauseTimer=C_Timer.NewTimer(120,function()
		if job==active and job.paused then interrupt(job,'expired') end
	end)
	stamp(job,'pending','paused '..reason)
	note('marketPause','paused',job.count,job.offset,reason)
	report(progress(job)==100 and 'Validation paused ('..reason..').' or ('Scan paused at %d%% (%s).'):format(progress(job),reason))
end

local function boundary(job)
	job.changed=true
	job.boundary=true
	if job.paused then job.recheck=true end
	if job.phase=='reading' then
		if not job.paused or open or job.paused=='loading screen' then job.schedule() end
	elseif job.arrival and not loadingWorld and (open or job.paused=='loading screen') then
		scan()
	end
end

local function resumed(job)
	if not job.paused then return end
	stopTimer(job,'pauseTimer')
	local why=job.paused
	job.paused=nil
	stamp(job,'pending','resumed '..why)
	note('marketResume','observed',job.offset,math.floor(1000*(GetTime()-job.pauseAt)),why)
	report(progress(job)==100 and 'Resuming validation.' or ('Resuming scan from %d%%.'):format(progress(job)))
end

local function request()
	if not open or not wanted or active then return end
	if not api or not api.ReplicateItems or not api.IsThrottledMessageSystemReady
		or not api.GetNumReplicateItems or not api.GetReplicateItemInfo or not api.GetReplicateItemLink then
		wanted = false
		return report('Auction replication is unavailable.')
	end
	-- A ready message queue does not bypass the account replication throttle.
	local cooldown = nextReplication - GetServerTime()
	if cooldown > 0 then
		wanted = false
		status = 'Waiting for the auction replication cooldown.'
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('market','cooldown',0,cooldown,'no request') end
		return
	end
	local remaining = 30 - (GetTime() - lastRequest)
	if remaining > 0 then
		if not retryTimer then
			retryTimer = C_Timer.NewTimer(remaining, function()
				retryTimer = nil
				request()
			end)
		end
		status = 'Waiting for the next auction request.'
		return
	end
	local success, ready = pcall(api.IsThrottledMessageSystemReady)
	if not success then
		wanted = false
		return report('Could not check the auction throttle.')
	end
	if not ready then
		status = 'Waiting for the auction throttle.'
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('market','throttled','ready',false) end
		return
	end
	local job = {phase = 'waiting', partition = partition(), sent = GetTime(), milestone=0, heap=memory()}
	active, wanted, lastRequest = job, false, GetTime()
	syncEvents()
	stamp(job,'requested','native replication')
	note('market','requested','auction snapshot')
	report('Requesting auction data...')
	sending=true
	local ok, result = pcall(api.ReplicateItems)
	sending=nil
	if CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('marketRequest',ok and result~=false and 'returned' or 'rejected',
			'list event',nil,not ok and 'native error' or result==false and 'false return' or 'acceptance unverified')
	end
	if not ok or result==false then
		stage(job,'rejected','request')
		fail(job, 'Auction request failed.','request')
		return requestBrowse()
	end
	if active ~= job or job.phase ~= 'waiting' then return end
	stage(job,'request returned','arrival unverified')
	report('Waiting for auction data.')
	job.deadline = C_Timer.NewTimer(30, function()
		job.deadline = nil
		if active == job and job.phase == 'waiting' then
			-- Preserve late responses without a second request or a permanent listener.
			job.late=true
			job.deadline=C_Timer.NewTimer(150,function()
				if active==job and job.phase=='waiting' then interrupt(job,'expired') end
			end)
			stage(job,'delayed','no response at deadline')
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('market','delayed','prices refreshed',false,'timeout') end
			report('Auction data delayed. Previous prices retained while awaiting a response.')
			requestBrowse()
		end
	end)
end

local function minimum(prices, key, value)
	if key and (not prices[key] or value < prices[key]) then prices[key] = value end
end

-- The first event exposes the list. More events can mean individual items
-- finished loading. Keep a bounded window of unresolved rows, never a copy
-- of all auctions. A load notification only wakes validation of the same list.
scan=function()
	local job = active
	if not job then return end
	if job.phase == 'reading' then
		job.updates = job.updates + 1
		-- An unexpected update without cold rows may be an unobserved
		-- same-size replacement. Verify the resolved prefix once per burst.
		if job.deferred==job.recovered and not job.loading then job.inspect=true end
		job.changed = true
		if job.wake then job.wake() end
		return
	end
	if job.phase ~= 'waiting' or (job.paused and not open and job.paused~='loading screen') then return end
	if not job.arrival then
		job.received,job.arrival=GetTime(),true
		nextReplication=GetServerTime()+15*60
		note('marketSignal','observed',math.floor((job.received-job.sent)*1000),open,'event ms / house open')
	end
	stopTimer(job,'deadline')
	if loadingWorld then return pause(job,'loading screen') end
	local ok, count = pcall(api.GetNumReplicateItems)
	if (not ok or count==0 or not count) and not open then return pause(job,'list unavailable while closed') end
	job.count = ok and count or nil
	stage(job,'event received',job.late and 'late' or 'on time')
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('marketArrival','list event',nil,job.count,'server total and request ID unavailable') end
	if not ok or type(count) ~= 'number' or count <= 0 or count%1 ~= 0 then
		local reason = not ok and 'count read' or count == 0 and 'empty' or 'invalid count'
		stage(job,'incomplete',reason)
		fail(job, 'No auction rows were received.',reason)
		return requestBrowse()
	end
	-- No partial rows exist before the first readable list. Never claim
	-- restoration of a snapshot we could not fingerprint.
	if job.paused then
		stopTimer(job,'pauseTimer')
		job.paused=nil
		note('marketContinuity','observed',nil,count,'first readable list')
	end
	job.phase, job.offset, job.updates, job.deferred, job.recovered = 'reading', 0, 0, 0, 0
	stamp(job,'pending','replicated list received')
	report('Received '..formatCount(count)..' auctions.'..(not open and ' Processing in the background.' or ''))
	job.slices,job.work,job.peak,job.slowest,job.adjustments=0,0,0,0,0
	job.reads,job.links,job.loads,job.hits,job.waited=0,0,0,0,0
	local prices, variants, commodities, classified, items = {}, {}, {}, {}, 0
	local cursor, pending, requested, limit = 0, {}, {}, 512
	local retry, rounds, notified, expired, final, before = nil, 0
	local pool, loaded, links, linkIDs, cached = {}, {}, {}, {}, 0
	local first, last = {}, {}
	local check, signature, variantIDs, serial = nil, 0, {}, 0
	-- Exact raw links only. The same item can have many sale variants.
	local function getVariant(index,id)
		job.field = 'GetReplicateItemLink'
		job.links=job.links+1
		local raw=api.GetReplicateItemLink(index)
		if raw and linkIDs[raw]==id then
			job.hits=job.hits+1
			return links[raw]
		end
		local exact=variant(raw)
		if not exact then return end
		if tonumber(exact:match('^item:(%d+)'))~=id then return false end
		if cached<8192 then
			links[raw],linkIDs[raw]=exact,id
			cached=cached+1
		end
		return exact
	end
	-- Compact order-independent check of resolved positions. Recovery can
	-- finish out of order. An interrupted prefix is re-read without adding
	-- prices, counting progress twice or retaining an array of raw auctions.
	local function contribution(i,id,q,b,exact)
		local token=exact and variantIDs[exact] or 0
		local value=((id*65537+q)*251+b+token*8191)%16777213
		return value*((i*7919+71)%16777213)
	end
	local function wake()
		if job.paused then return end
		notified = true
		if job.resume and not job.paused then job.resume() end
	end
	job.wake = wake
	local function defer(index, id, quantity, buyout, reason, row)
		if not row then
			row=pool[#pool] or {}
			if #pool>0 then pool[#pool]=nil end
			row.index,row.id,row.quantity,row.buyout=index,id,quantity,buyout
			job.since=job.since or GetTime()
			pending[#pending+1] = row
			job.deferred = job.deferred + 1
			if job.deferred == 1 then
				job.loading = requested
				syncEvents()
				stage(job,'cache pending',reason)
				if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('marketFirstWait','awaiting data',index,id,reason) end
			end
		end
		row.reason = reason
		if id and not requested[id] then
			requested[id] = true
			if not loaded[id] and C_Item and C_Item.IsItemDataCachedByID and C_Item.RequestLoadItemDataByID then
				if C_Item.IsItemDataCachedByID(id) then loaded[id]=true
				else
					job.loads=job.loads+1
					C_Item.RequestLoadItemDataByID(id)
				end
			end
		end
	end
	local function read(index, row)
		job.index, job.field = index, 'GetReplicateItemInfo'
		job.reads=job.reads+1
		local _, _, quantity, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id, complete = api.GetReplicateItemInfo(index)
		if not open and (not id or id==0) and (not quantity or quantity==0) and not buyout then return 'unavailable' end
		if id ~= nil and (type(id)~='number' or id<0 or id%1~=0) then return 'invalid itemID' end
		if quantity ~= nil and (type(quantity)~='number' or quantity<0 or quantity%1~=0) then return 'invalid quantity' end
		if buyout ~= nil and (type(buyout)~='number' or buyout<0 or buyout%1~=0) then return 'invalid buyout' end
		if id == 0 then id = nil end
		if quantity == 0 then quantity = nil end
		if row then
			if (row.id and id and row.id~=id) or (row.quantity and quantity and row.quantity~=quantity)
				or (row.buyout and buyout and row.buyout~=buyout) then return 'replacement event' end
			row.id, row.quantity, row.buyout = row.id or id, row.quantity or quantity, row.buyout or buyout
		end
		local missing = not id and 'itemID' or not quantity and 'quantity' or not buyout and 'buyout'
			or complete==false and 'hasAllInfo=false'
		if missing then return defer(index,id,quantity,buyout,missing,row) end
		local exact
		if buyout > 0 then
			local price = math.ceil(buyout / quantity)
			if classified[id] == nil then
				local commodity = false
				if api.GetItemKeyInfo and api.MakeItemKey then
					job.field = 'item key'
					local info = api.GetItemKeyInfo(api.MakeItemKey(id))
					if not info or type(info.isCommodity) ~= 'boolean' then
						return defer(index,id,quantity,buyout,'item key',row)
					end
					commodity = info.isCommodity
				end
				classified[id] = commodity
				items = items + 1
			end
			if classified[id] then
				local entry=commodities[id]
				if not entry then commodities[id]={price=price}
				elseif entry.price>price then entry.price=price end
			else
				exact=getVariant(index,id)
				if exact==false then return 'variant mismatch' end
				if not exact then return defer(index,id,quantity,buyout,'missing variant',row) end
				if not variantIDs[exact] then serial=serial+1;variantIDs[exact]=serial end
				minimum(prices, id, price)
				minimum(variants, exact, price)
			end
		end
		signature=(signature+contribution(index,id,quantity,buyout,exact))%2147483647
		local a=first.index and last or first
		a.index,a.id,a.quantity,a.buyout,a.exact=index,id,quantity,buyout,exact
		job.offset = job.offset + 1
		if row then
			pool[#pool+1]=row
			pending[retry] = pending[#pending]
			pending[#pending] = nil
			job.recovered = job.recovered + 1
		end
	end

	local function sameList()
		if partition()~=job.partition then return 'snapshot mismatch' end
		job.field = 'GetNumReplicateItems'
		job.volume = api.GetNumReplicateItems()
		if not job.volume or job.volume==0 then return 'unavailable' end
		if job.volume ~= count then return 'volume changed' end
	end

	local function verify(index,a)
		job.index,job.field=index,'list identity'
		job.reads=job.reads+1
		local _,_,q,_,_,_,_,_,_,b,_,_,_,_,_,_,id,complete=api.GetReplicateItemInfo(index)
		if not q or not id or not b then return 'unavailable' end
		if a and (a.id~=id or a.quantity~=q or a.buyout~=b) then return 'replacement event' end
		local exact
		if b>0 and not classified[id] then
			exact=getVariant(index,id)
			if exact==nil then return 'unavailable' end
			if not variantIDs[exact] then return 'replacement event' end
		end
		if a then
			if exact~=a.exact then return 'replacement event' end
		else
			if complete==false then return 'unavailable' end
			check.sum=(check.sum+contribution(index,id,q,b,exact))%2147483647
		end
	end

	local cap,budget=batchSize,1
	local function readBatch(start)
		local problem=sameList()
		if problem then return problem end
		-- A cache fill also fires a list update. Coalesce each burst, verify
		-- both ends and compare pending fields again at recovery.
		if job.changed or job.boundary then
			if first.index then
				problem=verify(first.index,first)
				if not problem and last.index then problem=verify(last.index,last) end
				if problem then return problem end
			end
			if job.boundary then
				note('marketContinuity','observed',count,job.volume,open and 'reopened' or 'background')
			end
			job.changed,job.boundary=nil,nil
		end
		if job.recheck then check=nil;job.recheck=nil end
		if (job.paused or job.inspect) and not check then
			job.inspect=nil
			if cursor>0 and not first.index and #pending==0 then return 'unidentified list' end
			check={index=0,sum=0,skip={}}
			for i=1,#pending do
				local row=pending[i]
				if not row.id and not row.quantity and not row.buyout then return 'unidentified list' end
				check.skip[row.index]=row
			end
		end
		local used=job.reads-job.priorReads
		while used < cap do
			if check and check.index==cursor then
				if check.sum~=signature then return 'replacement event' end
				check=nil
				job.inspect=nil
				notified=true
				resumed(job)
				break
			elseif check then
				local i=check.index
				local a=check.skip[i]
				if a then
					job.index,job.field=i,'list identity'
					job.reads=job.reads+1
					local _,_,q,_,_,_,_,_,_,b,_,_,_,_,_,_,id=api.GetReplicateItemInfo(i)
					if (a.id and id~=a.id) or (a.quantity and q~=a.quantity) or (a.buyout and b~=a.buyout) then return 'replacement event' end
				else
					problem=verify(i)
				end
				check.index=i+1
			elseif retry then
				if retry == 0 then break end
				local row = pending[retry]
				problem = read(row.index,row)
				if not problem then retry = retry - 1 end
			else
				if cursor == count or #pending >= limit then break end
				problem = read(cursor)
				if not problem then cursor = cursor + 1 end
			end
			if problem then return problem end
			used = used + 1
			if start and used%10==0 and debugprofilestop()-start>=budget then break end
		end
		if cursor == count and #pending == 0 and not check then return sameList() end
	end
	local function abort(reason)
		stage(job,'incomplete',reason)
		return fail(job,'Auction data incomplete ('..reason..').',reason)
	end

	local function step()
		if active~=job or loadingWorld then return end
		if GetTime()-job.received>900 then return interrupt(job,'expired') end
		job.slices=job.slices+1
		if job.slices%30==1 then
			local fps=GetFramerate and GetFramerate()
			budget=math.max(.4,math.min(1.15,60/math.max(fps or 60,1)))
		end
		job.priorReads=job.reads
		local start=debugprofilestop and debugprofilestop()
		local success, problem = pcall(readBatch,start)
		if active~=job then return end
		local used=job.reads-job.priorReads
		job.signature=signature
		job.peak=math.max(job.peak,used)
		if start then
			local elapsed=math.max(0,debugprofilestop()-start)
			job.work=job.work+elapsed
			job.slowest=math.max(job.slowest,elapsed)
			-- Double at most once per slice. Contract immediately on a slow
			-- frame, but do not infer spare capacity from a short final batch.
			if elapsed>=budget or used>=cap then
				local target=math.floor(used*budget*.9/math.max(.001,elapsed))
				local nextCap=math.max(10,math.min(maxBatch,cap*2,target))
				if cap~=nextCap then cap=nextCap;job.adjustments=job.adjustments+1 end
			end
		else cap=batchSize end
		if not success or problem then
			local lost=problem=='unavailable' or not success and
				(job.field=='GetNumReplicateItems' or job.field=='GetReplicateItemInfo' or job.field=='list identity' or job.field=='GetReplicateItemLink')
			if not open and lost then
				check=nil
				job.changed=true
				return pause(job,'native data inaccessible')
			end
			if success then job.field = problem end
			if job.field ~= 'volume changed' and job.field ~= 'GetNumReplicateItems' then job.rejected = 1 end
			return abort(success and problem or 'row read')
		end
		if check then return job.schedule() end
		if job.milestone+10<=progress(job) then
			local kb=memory()
			if kb then job.high=math.max(job.high or job.heap or 0,kb) end
			announce(job)
			if active~=job then return end
		end
		if retry and retry > 0 then return job.schedule() end
		-- Progress across separate item arrivals is not a stale notification.
		if retry and #pending < before then rounds = 1 end
		if #pending > 0 and (retry or cursor == count or #pending >= limit) then
			if final and not open and not job.waitedClosed then
				job.waitedClosed=true
				expired,final,rounds=nil,nil,0
				return pause(job,'metadata unavailable while closed')
			end
			if final then
				job.index, job.field = pending[1].index, pending[1].reason
				job.rejected = #pending
				return abort('incomplete row')
			end
			-- Bound rescans even if the client keeps notifying for the same
			-- cold item. No polling and no second replication request.
			local function resume()
				if active ~= job or job.paused or not job.resume or (not expired and rounds >= 4) then return end
				before = #pending
				job.resume, retry, notified, rounds, final = nil, before, nil, rounds + 1, expired
				job.schedule()
			end
			job.resume = resume
			if not job.deadline then
				job.deadline = C_Timer.NewTimer(30,function()
					expired = true
					if job.resume and not job.paused then job.resume() end
				end)
			end
			if expired or rounds == 0 or notified then resume() end
			return
		end
		if retry then
			if job.since then job.waited=job.waited+GetTime()-job.since;job.since=nil end
			if job.deadline then job.deadline:Cancel(); job.deadline = nil end
			wipe(requested)
			retry, rounds, notified, expired, final = nil, 0, nil, nil, nil
		end
		if cursor < count then return job.schedule() end
		if active~=job then return end
		if job.paused or loadingWorld then return end
		if job.boundary or job.changed or job.inspect then return job.schedule() end
		if job.offset ~= count or job.deferred~=job.recovered or partition() ~= job.partition then
			job.field = 'snapshot mismatch'
			return abort(job.field)
		end
		if items == 0 then
			job.field = 'unpriced'
			stage(job,'incomplete','unpriced')
			fail(job, 'No priced auctions were received.','unpriced')
			return requestBrowse()
		end
		local commitStart=debugprofilestop and debugprofilestop()
		local valid,why=pcall(sameList)
		if not valid or why then
			if not open and (not valid or why=='unavailable') then return pause(job,'validation unavailable') end
			return abort(why or 'validation read')
		end
		ConsolePortMarketCache = ConsolePortMarketCache or {}
		local old = ConsolePortMarketCache[job.partition]
		local previous = old and old.prices
		local replacement = {
			time = GetServerTime(), prices = prices, variants = variants, count = items,
			previousPrices = previous, previousTime = old and old.time,
		}
		if next(commodities) then
			local key = 'commodity/' .. region()
			-- Complete the private replacement before either published write.
			for _,entry in pairs(commodities) do entry.time=replacement.time end
			for id,entry in pairs(ConsolePortMarketCache[key] or {}) do
				if commodities[id] and (type(entry)~='table' or type(entry.time)~='number') then
					job.field='regional cache'
					return abort(job.field)
				end
				if not commodities[id] or entry.time>=replacement.time then commodities[id]=entry end
			end
			ConsolePortMarketCache[key] = commodities
		end
		ConsolePortMarketCache[job.partition] = replacement
		if snapshot() ~= replacement or next(commodities) and ConsolePortMarketCache['commodity/'..region()]~=commodities then
			job.field = 'cache write'; return abort(job.field)
		end
		local commitMS=commitStart and debugprofilestop()-commitStart
		if commitMS then job.work=job.work+commitMS end
		note('marketCommit','confirmed',items,commitMS and math.floor(commitMS*1000),'cache readback / commit us')
		release(job,'confirmed','validated snapshot read back')
		stage(job,'snapshot stored',items)
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('market','rows processed',count,items) end
		report(('Scan complete. %s market prices cached from %s auctions in %ds.'):format(formatCount(items),formatCount(count),GetTime()-job.sent))
	end
	local function nextSlice()
		job.queued=nil
		step()
	end
	function job.schedule()
		if job.queued or active~=job or loadingWorld then return end
		job.queued=true
		RunNextFrame(nextSlice)
	end
	step()
end

-- Capture the client's current regional commodity results without sending
-- competing searches while the player is browsing or posting auctions.
local function commodityUpdated(itemID)
	if not open or type(itemID) ~= 'number' or not api.HasFullCommoditySearchResults
		or not api.GetNumCommoditySearchResults or not api.GetCommoditySearchResultInfo
		or not api.HasFullCommoditySearchResults(itemID)
		or api.GetNumCommoditySearchResults(itemID) < 1 then return end
	local result = api.GetCommoditySearchResultInfo(itemID, 1)
	local price = result and result.unitPrice
	if type(price) ~= 'number' or price <= 0 then return end
	local key = 'commodity/' .. region()
	ConsolePortMarketCache = ConsolePortMarketCache or {}
	ConsolePortMarketCache[key] = ConsolePortMarketCache[key] or {}
	ConsolePortMarketCache[key][itemID] = {price = price, time = GetServerTime()}
end

-- Forever's sell frame updates once per money field, before SetSearchResultPrice.
-- CalculateCommodityDeposit is nullable. Neither the money display nor the
-- native button refresh accepts nil. StartPost also asks the live form again.
local sell,waiting,hiddenMoney,priorPrice
local function saleNote(key,phase,want,seen,detail)
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(key,phase,want,seen,detail) end
end
local function clearWait()
	if hiddenMoney then hiddenMoney:Show();hiddenMoney=nil end
	if waiting then
		waiting=nil
		syncEvents()
	end
end
local function cancelSale()
	if waiting then saleNote('auctionReadiness','cancelled',waiting.id,nil,'sell form closed or replaced') end
	clearWait()
	priorPrice=nil
end
local function refreshSale(event,id)
	if not waiting or not open or not sell:IsShown() or id~=waiting.id then return end
	local item=sell:GetItem()
	if item~=waiting.item or not item:IsValid() or C_Item.GetItemID(item)~=id then return cancelSale() end
	-- Read the live form again. No stored prices, quantities or durations are reapplied.
	waiting.event=event
	sell:UpdatePostState()
end
local function observeSell()
	if not CPAPI.IsCamelotVersion or sell or not AuctionHouseFrame or not hooksecurefunc then return end
	local f=AuctionHouseFrame.CommoditiesSellFrame
	if not (f and f.GetDepositAmount and f.CanPostItem and f.GetItem and f.UpdatePostState and f.UpdatePostButtonState and f.UpdateTotalPrice
		and f.SetSearchResultPrice and f.GetUnitPrice and f.GetQuantity and f.GetDuration
		and f.PostButton and f.Deposit and f.Deposit.GetAmount and f.Deposit.MoneyDisplayFrame and f.HookScript
		and C_Item and C_Item.GetItemID and api and api.CalculateCommodityDeposit)
		or f:IsForbidden() or f:IsProtected() or f.PostButton:IsProtected() then
		if f then saleNote('auctionForm','unverified','native UI refresh','unsupported or protected') end
		return
	end
	sell=f
	local update,button,eligible=f.UpdatePostState,f.UpdatePostButtonState,f.CanPostItem
	local function ready(self)
		local item=self:GetItem()
		if not item or not item:IsValid() then cancelSale();return true end
		local id=C_Item.GetItemID(item)
		if waiting and (item~=waiting.item or id~=waiting.id) then cancelSale() end
		local amount=CPAPI.Scrub(self:GetDepositAmount())
		if type(amount)=='number' and amount>=0 then
			if waiting then
				saleNote('auctionReadiness','deposit available',id,amount,waiting.event or 'form update')
				clearWait()
			end
			return true
		end
		-- Never retain an enabled Post or the previous item's money as a quote.
		self.PostButton:SetEnabled(false)
		self.PostButton:SetTooltip(RETRIEVING_ITEM_INFO)
		local money=self.Deposit.MoneyDisplayFrame
		if money:IsShown() then hiddenMoney=money;money:Hide() end
		if not waiting then
			waiting={id=id,item=item}
			saleNote('auctionReadiness','incomplete',id,'deposit unavailable',tostring(self:GetQuantity())..' / '..tostring(self:GetDuration()))
			if CPAPI.IsEventValid('ITEM_DATA_LOAD_RESULT') then
				syncEvents()
				if C_Item.IsItemDataCachedByID and C_Item.RequestLoadItemDataByID and not C_Item.IsItemDataCachedByID(id) then
					C_Item.RequestLoadItemDataByID(id)
				end
			end
		end
		return false
	end
	function f:UpdatePostState()
		local pending=waiting~=nil
		if not ready(self) then return self:UpdateTotalPrice() end
		update(self)
		if pending and not waiting and self:GetItem() then
			saleNote('auctionForm','refreshed',self:GetUnitPrice(),self.Deposit:GetAmount(),
				self.PostButton:IsEnabled() and 'post enabled' or 'native restrictions')
		end
	end
	-- The native click checks eligibility again, even if the price fields
	-- have not changed. A previously displayed quote can be unavailable now.
	-- Guard the shared form predicate only. Never post, retry, or supply a
	-- deposit here. All native eligibility decisions still run on a quote.
	function f:CanPostItem(...)
		if waiting or not ready(self) then return false,RETRIEVING_ITEM_INFO end
		return eligible(self,...)
	end
	function f:UpdatePostButtonState()
		-- Finish the money display before accepting a newly available quote.
		if waiting then return self:UpdatePostState() end
		return button(self)
	end
	hooksecurefunc(f,'SetSearchResultPrice',function(self,price)
		if not open or not price or not self:IsShown() then return end
		local committed=self:GetUnitPrice()
		local key=priorPrice and 'auctionNextPrice' or 'auctionFirstPrice'
		priorPrice=price
		if committed~=price then return saleNote(key,'mismatch',price,committed,'price fields') end
		-- SetNumber on unchanged fields need not fire OnTextChanged. This is
		-- the one boundary after all three fields have been committed.
		self:UpdatePostState()
		saleNote(key,waiting and 'incomplete' or 'committed',price,committed,
			waiting and 'deposit pending' or self.PostButton:IsEnabled() and 'post enabled' or 'native restrictions')
	end)
	f:HookScript('OnHide',cancelSale)
	f:HookScript('OnShow',function(self)
		if self:GetItem() then self:UpdatePostState() end
	end)
	if f.PostButton.HookScript then
		f.PostButton:HookScript('OnClick',function()
			if waiting then
				saleNote('auctionPostBlocked','blocked',waiting.id,'deposit unavailable',
					tostring(f:GetQuantity())..' / '..tostring(f:GetDuration()))
				return saleNote('auctionSubmit','blocked',waiting.id,'deposit unavailable','manual post required after refresh')
			end
			saleNote('auctionSubmit','handler returned','native listing',f.pendingPost and 'confirmation pending' or 'server outcome unverified')
		end)
	end
end

-- The sell form and the scan may independently need the same item event.
syncEvents = CPAPI.CreateEventSubscription(frame, {
	items = {'ITEM_DATA_LOAD_RESULT'},
	keys = {'ITEM_KEY_ITEM_INFO_RECEIVED'},
	always = {'AUCTION_HOUSE_SHOW'},
	scan = {'REPLICATE_ITEM_LIST_UPDATE','PLAYER_LOGOUT','PLAYER_LEAVING_WORLD','PLAYER_ENTERING_WORLD'},
	open = {
		'AUCTION_HOUSE_CLOSED',
		'COMMODITY_SEARCH_RESULTS_UPDATED',
		'AUCTION_HOUSE_THROTTLED_SYSTEM_READY',
		'AUCTION_HOUSE_BROWSE_RESULTS_UPDATED',
		'AUCTION_HOUSE_BROWSE_RESULTS_ADDED',
		'ITEM_SEARCH_RESULTS_UPDATED',
		'ITEM_SEARCH_RESULTS_ADDED',
		'COMMODITY_SEARCH_RESULTS_ADDED',
		'AUCTION_HOUSE_PURCHASE_COMPLETED',
		'AUCTION_HOUSE_AUCTION_CREATED',
	},
}, function(group)
	if group == 'scan' then return active~=nil end
	if group == 'items' then return open and waiting or active and active.loading end
	if group == 'keys' then return active and active.loading end
	return group == 'always' or open
end)

if CPAPI.IsCamelotVersion and EventUtil and EventUtil.ContinueOnAddOnLoaded then
	EventUtil.ContinueOnAddOnLoaded('Blizzard_AuctionHouseUI',observeSell)
end
local function opened()
	if open then return end
	open = true
	observeSell()
	syncEvents()
	browseFallback = nil
	if active then
		stamp(active,'pending','auction house reopened')
		boundary(active)
		return
	end
	local cache = snapshot()
	local timestamp = cache and tonumber(cache.time)
	wanted = not timestamp or GetServerTime() - timestamp >= refreshAge
	request()
end

local function configure()
	syncEvents()
	if AuctionHouseFrame and AuctionHouseFrame:IsShown() then opened() end
end
frame:SetScript('OnEvent', function(_, event, ...)
	if event == 'AUCTION_HOUSE_SHOW' then opened()
	elseif event == 'AUCTION_HOUSE_CLOSED' then
		if retryTimer then retryTimer:Cancel(); retryTimer = nil end
		cancelSale()
		open, wanted, browseFallback = false, false, nil
		wipe(pendingPurchases)
		syncEvents()
		if active then
			stamp(active,'pending','auction house closed')
			note('marketWindow','closed',active.count,active.offset,active.phase)
			if not active.paused then
				report(active.phase=='waiting' and 'Waiting for auction data in the background.' or
					'Continuing in the background.')
			end
			boundary(active)
		end
	elseif event=='PLAYER_LOGOUT' then
		if active then interrupt(active,'logout') end
	elseif event=='PLAYER_LEAVING_WORLD' then
		if active then
			loadingWorld=true
			if active.phase=='reading' then active.recheck=true;pause(active,'loading screen') end
		end
	elseif event=='PLAYER_ENTERING_WORLD' then
		loadingWorld=nil
		if active then boundary(active) end
	elseif event == 'AUCTION_HOUSE_BROWSE_RESULTS_UPDATED' then pcall(receiveBrowse)
	elseif event == 'AUCTION_HOUSE_BROWSE_RESULTS_ADDED' then pcall(receiveBrowse, ...)
	elseif event == 'ITEM_SEARCH_RESULTS_UPDATED' or event == 'ITEM_SEARCH_RESULTS_ADDED' then pcall(receiveItemSearch, ...)
	elseif event == 'AUCTION_HOUSE_AUCTION_CREATED' then
		-- The event contains no originating press or listing token.
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('auctionCreated','observed','native auction created',true,'input attribution unverified') end
	elseif event == 'AUCTION_HOUSE_PURCHASE_COMPLETED' then purchaseCompleted(...)
	elseif event == 'COMMODITY_SEARCH_RESULTS_ADDED' and api then
		refreshSale(event,...)
		pcall(commodityUpdated, ...)
	elseif event == 'REPLICATE_ITEM_LIST_UPDATE' then scan()
	elseif event == 'ITEM_DATA_LOAD_RESULT' or event == 'ITEM_KEY_ITEM_INFO_RECEIVED' then
		local id = ...
		if active and active.loading and active.loading[id] then active.wake() end
		if event == 'ITEM_DATA_LOAD_RESULT' then refreshSale(event,...) end
	elseif event == 'COMMODITY_SEARCH_RESULTS_UPDATED' and api then
		refreshSale(event,...)
		pcall(commodityUpdated, ...)
	else request() end
end)
configure()

-- Retain the legacy command for reading status. Open the AH to refresh stale data.
SLASH_CPMARKET1 = '/cpmarket'
SlashCmdList.CPMARKET = function(input)
	local id = tonumber(input) or (type(input) == 'string' and tonumber(input:match('item:(%d+)')))
	if id and id > 0 then
		local value = env:GetMarketEstimate(id, input)
		print('ConsolePort VR market: item ' .. id, value and env:FormatMarketMoney(value) or 'No cached price')
		return
	end
	local cache = snapshot()
	local home = homePartition()
	local saved = ConsolePortMarketCache
	local fallback = saved and home and saved[home]
	local message=status
	if active and active.offset then
		message=('%s %d%% (%s/%s).'):format(active.paused and 'Paused at' or (open and 'Processing' or 'Background processing'),
			progress(active),formatCount(active.offset),formatCount(active.count))
	end
	print('ConsolePort VR market: ' .. message, 'Realm key: ' .. partition(),
		home and ('Home: ' .. home) or '', 'Cached items: ' .. tostring(cache and cache.count or fallback and fallback.count or 0))
end

-- SellPrice is processed by Blizzard before this line callback. The
-- tooltip is still being laid out, so the price is included in its height.
local priced = setmetatable({}, {__mode = 'k'})
local function addPrice(tip, id, link, showEmpty)
	if priced[tip] or type(id) ~= 'number' or id <= 0 then return end
	local price, _, approximate, purchase, previous = env:GetMarketEstimate(id, link)
	if type(price) == 'number' and price > 0 then
		tip:AddDoubleLine('AH price', env:FormatMarketMoney(price) .. (purchase and ' (paid total)' or previous and ' (previous scan)' or approximate and ' (base item)' or ''))
	elseif showEmpty then
		tip:AddDoubleLine('AH price', 'No cached price', 1, 1, 1, 0.65, 0.65, 0.65)
	else
		return
	end
	priced[tip] = true
end

local explicitSlots = setmetatable({}, {__mode = 'k'})
local function isBagGetter(name)
	return name == 'GetBagItem' or name == 'GetBagItemChild'
end

local function readBagSlot(tip, info)
	local explicit = explicitSlots[tip]
	if explicit then return explicit[1], explicit[2] end
	if info and isBagGetter(info.getterName) and info.getterArgs then
		local bag, slot = CPAPI.Scrub(info.getterArgs[1], info.getterArgs[2])
		if type(bag) == 'number' and type(slot) == 'number' and slot > 0 then return bag, slot end
	elseif info and info.getterName and info.getterName ~= 'GetHyperlink' then
		return
	end
	local owner = tip:GetOwner()
	if not owner then return end
	if owner.GetSlotAndBagID then
		local slot, bag = CPAPI.Scrub(owner:GetSlotAndBagID())
		if type(bag) == 'number' and type(slot) == 'number' and slot > 0 then return bag, slot end
	end
	if owner.GetBagID and owner.GetID then return CPAPI.Scrub(owner:GetBagID()), CPAPI.Scrub(owner:GetID()) end
	return CPAPI.Scrub(owner.bagID), CPAPI.Scrub(owner.slotIndex)
end

local function itemIDFromLink(link)
	local key = itemString(link)
	return key and tonumber(key:match('^item:(%d+)'))
end

local function priceTooltip(tip, data, phase, bag, slot)
	if priced[tip] or InCombatLockdown() or tip:IsForbidden() then return end
	local info = tip.GetProcessingTooltipInfo and tip:GetProcessingTooltipInfo()
	if not info and tip.GetPrimaryTooltipInfo then info = tip:GetPrimaryTooltipInfo() end
	if info and info.append then return end
	data = data or (info and info.tooltipData)
	if bag == nil then bag, slot = readBagSlot(tip, info) end
	local bagItem = type(bag) == 'number' and type(slot) == 'number' and slot > 0
	if not bagItem and (not data or CPAPI.Scrub(data.type) ~= Enum.TooltipDataType.Item) then return end
	local id, link
	if bagItem then
		-- The native slot APIs are authoritative for an occupied bag slot.
		if C_Container.GetContainerItemID then id = CPAPI.Scrub(C_Container.GetContainerItemID(bag, slot)) end
		if C_Container.GetContainerItemLink then link = CPAPI.Scrub(C_Container.GetContainerItemLink(bag, slot)) end
		if not id and C_Item and C_Item.GetItemID and ItemLocation then
			local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
			if C_Item.DoesItemExist and CPAPI.Scrub(C_Item.DoesItemExist(location)) then
				id = CPAPI.Scrub(C_Item.GetItemID(location))
			end
		end
		if not id or not link then
			local item = C_Container.GetContainerItemInfo(bag, slot)
			if item then
				id = id or CPAPI.Scrub(item.itemID)
				link = link or CPAPI.Scrub(item.hyperlink)
			end
		end
	end
	if not link and type(data) == 'table' then link = CPAPI.Scrub(data.hyperlink) end
	if not link and phase ~= 'sell' and tip.GetItem then
		local _, tooltipLink = tip:GetItem()
		link = CPAPI.Scrub(tooltipLink)
	end
	if not link and info and info.getterName == 'GetHyperlink' and info.getterArgs then
		link = CPAPI.Scrub(info.getterArgs[1])
	end
	id = id or itemIDFromLink(link) or (type(data) == 'table' and CPAPI.Scrub(data.id))
	-- The cursor calls this before adding its controls. The SellPrice callback
	-- handles native money rows and leaves subsequent item lines untouched.
	addPrice(tip, id, link, bagItem)
end

function ConsolePort:AddBagAuctionPrice(tip, data, bag, slot)
	priceTooltip(tip, data, nil, bag, slot)
end

function ConsolePort:SetVRBagTooltip(tip, bag, slot)
	explicitSlots[tip] = {bag, slot}
	tip:SetBagItem(bag, slot)
	explicitSlots[tip] = nil
end

function env:SetPricedLootTooltip(tip, slot)
	tip:SetLootItem(slot)
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and TooltipDataProcessor.AddTooltipPreCall then
	local allTypes = TooltipDataProcessor.AllTypes or Enum.TooltipDataType.Item
	TooltipDataProcessor.AddTooltipPreCall(allTypes, function(tip)
		if tip:IsForbidden() then return end
		local info = tip.GetProcessingTooltipInfo and tip:GetProcessingTooltipInfo()
		if not info or not info.append then priced[tip] = nil end
	end)
	if TooltipDataProcessor.AddLinePostCall and Enum.TooltipDataLineType and Enum.TooltipDataLineType.SellPrice then
		TooltipDataProcessor.AddLinePostCall(Enum.TooltipDataLineType.SellPrice, function(tip)
			priceTooltip(tip, nil, 'sell')
		end)
	end
	TooltipDataProcessor.AddTooltipPostCall(allTypes, function(tip, data)
		priceTooltip(tip, data, 'final')
	end)
end

-- Native bag setters can produce tooltip data with a different classification
-- or omit data callbacks. Use the setter's actual slot for that display path.
if hooksecurefunc and GameTooltip and GameTooltip.SetBagItem then
	hooksecurefunc(GameTooltip, 'SetBagItem', function(tip, bag, slot)
		if tip:IsForbidden() or InCombatLockdown() or not tip:IsShown() then return end
		bag, slot = CPAPI.Scrub(bag, slot)
		if type(bag) ~= 'number' or type(slot) ~= 'number' or slot < 1 then return end
		local hadPrice = priced[tip]
		priceTooltip(tip, nil, 'final', bag, slot)
		if not hadPrice and priced[tip] and tip:IsShown() then tip:Show() end
	end)
end
