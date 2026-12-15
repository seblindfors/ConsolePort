if not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.smartBagCleanup) then return end
local env, db = CPAPI.GetEnv(...)
local loot = ConsolePortLootFrame
local startVisit, refreshVisible
local function createCleanup()
local pane = CreateFrame('Frame',nil,loot)
local visibleRows = 7
pane:SetClampedToScreen(true)
pane:SetSize(382,431)
pane:SetPoint('TOPRIGHT',loot,'TOPLEFT',-8,0)
pane:Hide()
local header = pane:CreateFontString(nil,'OVERLAY','GameFontNormal')
header:SetPoint('TOP',0,-9)
local rows, offset, selected, direct = {}, 0, nil, false
local function button(text,w,h,x,y)
	local b = CreateFrame('Button',nil,pane,'UIPanelButtonTemplate')
	b:SetSize(w,h)
	b:SetPoint('TOPLEFT',x,y)
	b:SetText(text)
	return b
end
local destroy = button('Destroy selected stack', 230, 25, 76, -268)
local browse = button('Choose bag item to remove', 290, 30, 14, -35)
local browsing
local buttons = {}
for index = 1, visibleRows do
	local row = Mixin(CreateFrame('Button', nil, pane, 'CPWorldButtonTemplate'), CPActionButtonMixin)
	CPAPI.Start(row)
	row:SetSize(42, 42)
	row:SetHitRectInsets(0, -264, 0, 0)
	row.QuestTexture:Hide()
	row:SetPoint('TOPLEFT', 14, -30 - (index - 1) * 43)
	row.Text:SetWidth(305)
	row.Text:SetHeight(20)
	row.Text:ClearAllPoints()
	row.Text:SetPoint('TOPLEFT',row,'TOPRIGHT',8,-1)
	row.price = row:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
	row.price:SetPoint('TOPLEFT',row.Text,'BOTTOMLEFT',0,0)
	row:RegisterForClicks('LeftButtonUp')
	buttons[index] = row
end
local detail = pane:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
detail:SetPoint('BOTTOMLEFT',12,9)
detail:SetPoint('BOTTOMRIGHT',-12,9)
detail:SetHeight(38)

local pending, activeCleanup, waitingForData, collecting
local bagFullError, capacityChanged
local pendingRefresh = false
local visit = 0
local function candidate(bag, slot)
	local info = C_Container.GetContainerItemInfo(bag,slot)
	if not info or info.isLocked or not info.itemID then return end
	local guid = C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(bag,slot))
	if not guid then return end
	local name,_,quality,_,_,_,_,_,_,_,price = C_Item.GetItemInfo(info.hyperlink or info.itemID)
	local count = info.stackCount or 1
	local ah, paid
	if env.GetMarketEstimate then
		local price, _, _, purchase = env:GetMarketEstimate(info.itemID, info.hyperlink)
		ah, paid = price, purchase
	end
	local total = price and price * count
	local auction = ah and (paid and ah or ah * count)
	if CPAPI.ProtectCleanupItem(bag,slot,info,auction or 0) then return end
	local comparable = auction
	if paid and count > 1 then comparable = nil end
	return {bag=bag,slot=slot,id=info.itemID,guid=guid,name=name or info.hyperlink or ('Item '..info.itemID),
		quality=CPAPI.Scrub(info.quality) or CPAPI.Scrub(quality),icon=info.iconFileID,count=count,total=total,ah=auction,paid=paid, value=math.min(total or math.huge, comparable or math.huge)}
end

local function money(value)
	if env.FormatMarketMoney then return env:FormatMarketMoney(value) end
	return GetCoinTextureString and GetCoinTextureString(value) or tostring(value)
end
local function label()
	selected = rows[offset]
	if pending and (not selected or pending.guid ~= selected.guid or pending.count ~= selected.count) then pending=nil end
	destroy:SetText(pending and 'Confirm destroy stack' or 'Destroy selected stack')
	detail:SetText('')
	if not selected then
		header:SetText('Bags full')
		detail:SetText('No eligible stacks to remove.  D-pad Right: return to loot')
		for _, row in ipairs(buttons) do row:Hide() end
		destroy:Hide();pane:Show()
		return
	end
	destroy:Show()
	header:SetText(('Bag full   %d / %d'):format(offset,#rows))
	local first = math.min(math.max(1, offset - visibleRows + 1), math.max(1, #rows - visibleRows + 1))
	for index, row in ipairs(buttons) do
		local entry = index<=visibleRows and rows[first + index - 1] or nil
		row:SetShown(entry ~= nil)
		if entry then
			row:SetIcon(entry.icon)
			row:SetCount(entry.count)
			local color = ITEM_QUALITY_COLORS[entry.quality]
			row.Text:SetTextColor(color and color.r or 1, color and color.g or 1, color and color.b or 1)
			row.Text:SetText(entry.name)
			row.price:SetText('Vendor: '..(entry.total and money(entry.total) or '?')
				..(entry.paid and '     AH paid: ' or '     AH: ')..(entry.ah and money(entry.ah) or 'No cached price'))
			row:SetID(first + index - 1)
			if direct and entry == selected then row:LockHighlight() else row:UnlockHighlight() end
		end
	end
	detail:SetText(direct and ('D-pad Up/Down: choose stack     D-pad Right: return to loot\n'
		..(pending and 'A / Cross: confirm destruction' or 'A / Cross: review destruction'))
		or 'D-pad Left: choose a bag stack')
	pane:Show()
end
-- Plan against the remaining item slots; money and currency do not take bag space.
-- nil means that a loot link or item record is still loading.
local function stackKey(link)
	return link:match('|H(item:[^|]+)|h') or link
end
local function lootFits()
	local needs, byKey = {}, {}
	for slot = 1, GetNumLootItems() do
		local _,_,count,_,_,locked = GetLootSlotInfo(slot)
		if not locked and LootSlotHasItem(slot) and GetLootSlotType(slot) == (LOOT_SLOT_ITEM or Enum.LootSlotType.Item) then
			local link = GetLootSlotLink(slot)
			if not link or not count or count < 1 then return nil end
			local key = stackKey(link)
			local need = byKey[key]
			if not need then
				local _, _, _, _, _, _, _, maxStack, _, _, _, _, _, _, _, _, reagent = C_Item.GetItemInfo(link)
				if not maxStack then return nil end
				need = {count=0, maxStack=math.max(maxStack, 1), family=C_Item.GetItemFamily(link) or 0, reagent=reagent}
				byKey[key] = need
				needs[#needs+1] = need
			end
			need.count = need.count + count
		end
	end
	if #needs == 0 then return true end
	local freeGeneral, available = 0, {}
	local reagentBag = Enum.BagIndex.ReagentBag
	for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or reagentBag or NUM_BAG_SLOTS do
		local free, family = C_Container.GetContainerNumFreeSlots(bag)
		if free and free > 0 then
			if bag ~= reagentBag and family == 0 then
				freeGeneral = freeGeneral + free
			else
				available[#available+1] = {free=free, family=family or 0, reagent=bag==reagentBag}
			end
		end
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local item = C_Container.GetContainerItemInfo(bag, slot)
			if item and not item.isLocked and item.hyperlink then
				local key = stackKey(item.hyperlink)
				local need = byKey[key]
				if need then need.count = math.max(0, need.count - math.max(0, need.maxStack - item.stackCount)) end
			end
		end
	end
	local required = 0
	for _, need in ipairs(needs) do
		need.slots = math.ceil(need.count / need.maxStack)
		required = required + need.slots
	end
	if required <= freeGeneral then return true end
	-- Match specialty slots first. Reassignment handles items that fit multiple bag families.
	local occupants = {}
	local function assign(need, visited)
		for i, bag in ipairs(available) do
			if not visited[i] and (bag.reagent and need.reagent or not bag.reagent and bit.band(need.family,bag.family) ~= 0) then
				visited[i] = true
				local list = occupants[i] or {}
				occupants[i] = list
				if #list < bag.free then list[#list+1] = need; return true end
				for j, prior in ipairs(list) do
					if assign(prior, visited) then list[j] = need; return true end
				end
			end
		end
	end
	for _, need in ipairs(needs) do
		for slot = 1, need.slots do
			if assign(need, {}) then
				required = required - 1
				if required <= freeGeneral then return true end
			end
		end
	end
	return false
end

local function setDirect(enabled)
	if direct == enabled then return end
	direct = enabled
	ConsolePort:SetCursorObstructor(pane, enabled)
	env.cleanupHasFocus = enabled or nil
	if enabled then
		for row in loot:EnumerateActive() do row:OnLeave() end
	elseif loot:IsShown() and not InCombatLockdown() then
		local row = loot:GetFocusWidget()
		if row then row:OnEnter() end
	end
end
local function refresh()
	if InCombatLockdown() or not loot:IsShown() or GetNumLootItems()==0 then pane:Hide(); return end
	if GetCursorInfo() then pending=nil; destroy:Disable(); return end
	if collecting or env.nativeLootFallback then pane:Hide(); return end
	local fits = lootFits()
	if fits==false and loot.manualVisit~=true and env.BagReservation and (activeCleanup or loot.fastLootAttempted or db('smartBagCleanup')) then
		local sent=loot:LootAllItems()
		if (sent or 0)>0 or not loot:IsShown() then return end
	end
	waitingForData = fits == nil
	if fits then
		-- A rejected LootSlot is still present and has no LOOT_SLOT_CLEARED.
		-- Reconsider it only after inventory changes, once per slot identity.
		if bagFullError and capacityChanged and loot.requests then
			loot.capacityRetries = loot.capacityRetries or {}
			for slot, identity in pairs(loot.requests) do
				if loot.capacityRetries[slot] ~= identity then
					loot.capacityRetries[slot] = identity
					loot.requests[slot] = nil
				end
			end
			bagFullError, capacityChanged = nil, nil
		end
		local collect = activeCleanup or loot.fastLootAttempted == true or db('smartBagCleanup')
		activeCleanup = false
		pane:Hide()
		if collect and loot.manualVisit~=true then
			collecting = true
			local ok, err = pcall(loot.LootAllItems, loot, true)
			collecting = false
			if not ok then error(err, 0) end
		end
		return
	end
	if waitingForData then
		pending = nil
		detail:SetText('Waiting for item details...')
		destroy:Disable()
		return
	end
	destroy:Enable()
	if not browsing and not db('smartBagCleanup') then
		pane:SetHeight(85)
		header:SetText('Bags full  -  D-pad Left to choose')
		for _, row in ipairs(buttons) do row:Hide() end
		detail:SetText('');destroy:Hide()
		browse:Show();pane:Show()
		return
	end
	if not browsing then
		browsing, activeCleanup = true, true
		setDirect(true)
	end
	visibleRows=math.max(1,math.min(7,math.floor((UIParent:GetHeight()-160)/43)))
	pane:SetHeight(130+visibleRows*43)
	destroy:ClearAllPoints()
	destroy:SetPoint('TOPLEFT',76,-40-visibleRows*43)
	browse:Hide()
	local guid = selected and selected.guid
	wipe(rows)
	for bag=0,NUM_BAG_SLOTS do
		local _, family = C_Container.GetContainerNumFreeSlots(bag)
		if family == 0 then
			for slot=1,C_Container.GetContainerNumSlots(bag) do
				local entry=candidate(bag,slot)
				if entry then rows[#rows+1]=entry end
			end
		end
	end
	table.sort(rows,function(a,b)
		if a.value ~= b.value then return a.value < b.value end
		return a.guid<b.guid
	end)
	offset=math.max(1,math.min(offset,#rows))
	for i,e in ipairs(rows) do if e.guid==guid then offset=i;break end end
	label()
end
local function openBrowser()
	browsing, activeCleanup = true, true
	setDirect(true)
	refresh()
end
browse:SetScript('OnClick',openBrowser)
local function selectRow(index)
	offset = math.max(1, math.min(#rows, index))
	label()
end
for _, row in ipairs(buttons) do
	row:SetScript('OnClick', function(self) browsing, activeCleanup = true, true; setDirect(true); selectRow(self:GetID()) end)
end
destroy:SetScript('OnClick',function()
	if waitingForData or not selected or InCombatLockdown() or GetCursorInfo() then return end
	local current=candidate(selected.bag,selected.slot)
	if not current or current.guid~=selected.guid or current.count~=selected.count then pending=nil; return refresh() end
	if not pending or pending.guid~=current.guid or pending.count~=current.count then
		activeCleanup, browsing = true, true
		setDirect(true)
		pending=current
		label()
		return
	end
	-- Bag and loot updates can arrive between review and the confirmation press.
	if env.nativeLootFallback or not pane:IsVisible() or lootFits() ~= false then
		pending = nil
		return refresh()
	end
	pending=nil
	C_Container.PickupContainerItem(current.bag,current.slot)
	local kind,id=GetCursorInfo()
	if kind == 'item' and id == current.id then
		DeleteCursorItem()
	elseif kind then
		ClearCursor()
	end
	refresh()
end)
pane:HookScript('OnHide',function() selected,browsing,pending,activeCleanup=nil,false,nil,false; if direct then setDirect(false) end end)
function env:HandleCleanupButton(key)
	if not pane:IsVisible() then return false end
	if key=='PADDLEFT' then openBrowser();return true end
	if not direct then return false end
	if key=='PADDRIGHT' or key=='PAD2' then pending=nil;activeCleanup=false;setDirect(false);label()
	elseif key=='PADDUP' then selectRow(offset-1)
	elseif key=='PADDDOWN' then selectRow(offset+1)
	elseif key=='PAD1' then destroy:Click() end
	return true
end
local function start()
	visit = visit + 1
	pendingRefresh = false
	pane:UnregisterAllEvents()
	if loot:IsShown() then
		for _,event in ipairs({'BAG_UPDATE_DELAYED','UI_ERROR_MESSAGE','ITEM_DATA_LOAD_RESULT','CURSOR_CHANGED','LOOT_SLOT_CLEARED','LOOT_SLOT_CHANGED','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED'}) do pane:RegisterEvent(event) end
	end
	refresh()
end
pane:SetScript('OnEvent',function(_, event, _, message)
	if event == 'UI_ERROR_MESSAGE' then
		if ERR_INV_FULL and CPAPI.Scrub(message) == ERR_INV_FULL and loot.requests and next(loot.requests) then
			bagFullError, capacityChanged = true, nil
		end
		return
	elseif event == 'BAG_UPDATE_DELAYED' and bagFullError then
		capacityChanged = true
	end
	if event == 'PLAYER_REGEN_DISABLED' then
		local closeLoot = pane:IsVisible() and loot:IsShown()
		pane:Hide()
		if closeLoot then
			loot.cleanupInterrupted=true
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('lootInterrupt','requested','combat close',nil,'cleanup visible') end
			loot:Close()
		end
		return
	end
	if pendingRefresh or (event == 'ITEM_DATA_LOAD_RESULT' and not loot.awaitLootData and not waitingForData and not browsing) then return end
	pendingRefresh = true
	local scheduledVisit = visit
	RunNextFrame(function()
		if visit ~= scheduledVisit then return end
		pendingRefresh = false
		if loot:IsShown() then refresh() end
	end)
end)
loot:HookScript('OnHide',function()
	visit = visit + 1
	offset = 1
	bagFullError, capacityChanged = nil, nil
	pendingRefresh, waitingForData = false, false
	pane:UnregisterAllEvents()
	pane:Hide()
	wipe(rows)
end)
db:RegisterCallback('Settings/smartBagCleanup',start,pane)
	return start,refresh
end

local function beginVisit()
	if not loot:IsShown() then return end
	if not startVisit then startVisit,refreshVisible=createCleanup() end
	startVisit()
end
loot:HookScript('OnShow',function()
	if InCombatLockdown() and not startVisit then return db:RunSafeKey(loot,beginVisit) end
	beginVisit()
end)
if loot:IsShown() then db:RunSafeKey(loot,beginVisit) end

function ConsolePort:ToggleVRCleanupKeep(id)
	if type(id) ~= 'number' or id < 1 then return end
	ConsolePortCleanupKeep = ConsolePortCleanupKeep or {}
	ConsolePortCleanupKeep[id] = not ConsolePortCleanupKeep[id] or nil
	if refreshVisible and loot:IsShown() then refreshVisible() end
end

SLASH_CPCLEANUPKEEP1 = '/cpkeep'
SlashCmdList.CPCLEANUPKEEP = function(input)
	local remove, value = (input or ''):match('^(remove)%s+(%d+)$')
	local id = tonumber(value or input)
	if not id or id < 1 or id ~= math.floor(id) then return print('ConsolePort VR: /cpkeep ITEMID or /cpkeep remove ITEMID') end
	ConsolePortCleanupKeep = ConsolePortCleanupKeep or {}
	if remove then ConsolePortCleanupKeep[id] = nil else ConsolePortCleanupKeep[id] = true end
	if refreshVisible and loot:IsShown() then refreshVisible() end
	print('ConsolePort VR: cleanup exclusion updated for item '..id)
end
