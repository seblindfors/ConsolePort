local env,db=CPAPI.GetEnv(...)
local A={}
env.Adventure=A
local log=CPAPI.JournalAdventure
local slots={HEAD={1},NECK={2},SHOULDER={3},CHEST={5},ROBE={5},WAIST={6},LEGS={7},FEET={8},WRIST={9},HAND={10},FINGER={11,12},TRINKET={13,14},CLOAK={15},WEAPON={16,17},WEAPONMAINHAND={16},WEAPONOFFHAND={17},['2HWEAPON']={16},SHIELD={17},HOLDABLE={17},RANGED={16},RANGEDRIGHT={16}}
local function upgrade(link,loc)
	local compare=slots[loc:gsub('^INVTYPE_','')]
	if not compare or not C_Item.GetDetailedItemLevelInfo or not C_Item.IsEquippableItem(link) then return end
	local id=C_Item.GetItemInfoInstant(link)
	if not id or C_PlayerInfo and C_PlayerInfo.CanUseItem and not C_PlayerInfo.CanUseItem(id) then return end
	local specs=C_Item.GetItemSpecInfo and C_Item.GetItemSpecInfo(link)
	local index=GetSpecialization and GetSpecialization()
	local spec=index and GetSpecializationInfo and GetSpecializationInfo(index)
	if spec and specs and #specs>0 and not tContains(specs,spec) then return end
	local level=C_Item.GetDetailedItemLevelInfo(link)
	if not level or level<=0 then return end
	local low,comparison
	for _,slot in ipairs(compare) do
		local equipped=GetInventoryItemLink('player',slot)
		local ilvl=0
		if equipped then ilvl=C_Item.GetDetailedItemLevelInfo(equipped) end
		if not ilvl then return end
		if not low or ilvl<low then low,comparison=ilvl,equipped end
	end
	if level<=low then return end
	local set=select(16,C_Item.GetItemInfo(link))
	local oldSet=comparison and select(16,C_Item.GetItemInfo(comparison))
	local complex=#compare>1 or compare[1]>=16 or (set or 0)>0 or (oldSet or 0)>0
	if not complex and comparison and C_Item.GetItemStats then
		local old,new=C_Item.GetItemStats(comparison),C_Item.GetItemStats(link)
		if type(old)=='table' and type(new)=='table' then
			for stat,value in pairs(old) do
				if type(value)=='number' and value>0 and (new[stat] or 0)<value then complex=true;break end
			end
		end
	end
	return complex and 'Potential upgrade • compare effects' or 'Higher item level • compare stats'
end
A.Upgrade=upgrade
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType then
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(tip)
		if tip~=GameTooltip or tip:IsForbidden() or InCombatLockdown() or not tip.GetItem then return end
		local _,link=tip:GetItem()
		link=CPAPI.Scrub(link)
		if not link then return end
		local _,_,_,loc=C_Item.GetItemInfoInstant(link)
		local hint=loc and upgrade(link,loc)
		if hint then
			local before=CPAPI.JournalReadback and CPAPI.JournalReadback('upgradeBefore',tip)
			tip:AddLine(hint,.45,.9,.65)
			local track=C_Item.GetItemUpgradeInfo and C_Item.GetItemUpgradeInfo(link)
			if track and track.trackString then tip:AddLine(track.trackString..' '..track.currentLevel..'/'..track.maxLevel) end
			log('upgrades','comparisonDisplayed')
			if CPAPI.JournalReadback then CPAPI.JournalReadback('upgradeLine',tip,before) end
		end
	end)
end
-- Each accessible storage type commits a complete snapshot. Never clear a tab
-- because the client has yet to supply its size or its occupied slots' data.
local live={}
local function snapshot(kind,bags)
	if not bags or #bags==0 then return end
	local rows={}
	for _,bag in ipairs(bags) do
		local size=C_Container.GetContainerNumSlots(bag)
		if not size or size<=0 then log('bank','dataUnavailable',kind);return end
		for slot=1,size do
			local info=C_Container.GetContainerItemInfo(bag,slot)
			if info then
				if not info.hyperlink or not info.itemID or not info.stackCount then log('bank','dataUnavailable',kind);return end
				rows[#rows+1]={link=info.hyperlink,count=info.stackCount,bag=bag,slot=slot}
			elseif C_Container.GetContainerItemID and C_Container.GetContainerItemID(bag,slot) then log('bank','dataUnavailable',kind);return end
		end
	end
	local data={time=time(),rows=rows}
	if kind=='Warband' then ConsolePortWarbankIndex=data
	else ConsolePortPersonalBankIndex=ConsolePortPersonalBankIndex or {};ConsolePortPersonalBankIndex[kind]=data end
	live[kind]=true
	log('bank','snapshot',#rows)
end
function A.BankData(kind)
	return kind=='Warband' and ConsolePortWarbankIndex or (ConsolePortPersonalBankIndex or {})[kind],live[kind]
end
local visiting,queued,hookedPanel=false,false,nil
local function syncBank()
	if not visiting or not BankFrame or not BankFrame:IsShown() then return end
	wipe(live)
	if not C_Container then return end
	if C_Bank and C_Bank.FetchPurchasedBankTabIDs and C_Bank.CanViewBank then
		for kind,id in pairs({Personal=Enum.BankType.Character,Warband=Enum.BankType.Account}) do
			if C_Bank.CanViewBank(id) and (not BankFrame.GetActiveBankType or BankFrame:GetActiveBankType()==id) then
				snapshot(kind,C_Bank.FetchPurchasedBankTabIDs(id))
			end
		end
	elseif BANK_CONTAINER then
		local bags={BANK_CONTAINER}
		for index=1,(NUM_BANKBAGSLOTS or 7) do
			local bag=(NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4)+index
			if C_Container.GetContainerNumSlots(bag)>0 then bags[#bags+1]=bag end
		end
		snapshot('Personal',bags)
	end
	if REAGENTBANK_CONTAINER and IsReagentBankUnlocked and IsReagentBankUnlocked() then snapshot('Reagents',{REAGENTBANK_CONTAINER}) end
end
local bank=CreateFrame('Frame')
bank:RegisterEvent('BANKFRAME_OPENED');bank:RegisterEvent('BANKFRAME_CLOSED')
local changes={'BAG_UPDATE_DELAYED','BANK_TABS_CHANGED','PLAYERBANKSLOTS_CHANGED','PLAYERREAGENTBANKSLOTS_CHANGED'}
bank:SetScript('OnEvent',function(self,event)
	if event=='BANKFRAME_CLOSED' then
		visiting=false;wipe(live)
		if A.Changed then A.Changed('Bank') end
		for _,e in ipairs(changes) do if CPAPI.IsEventValid(e) then self:UnregisterEvent(e) end end
		return
	elseif event=='BANKFRAME_OPENED' then
		visiting=true
		local panel=BankFrame and BankFrame.BankPanel
		if panel and panel~=hookedPanel and panel.SetBankType then
			hookedPanel=panel
			hooksecurefunc(panel,'SetBankType',function()
				if visiting then self:GetScript('OnEvent')(self,'BANK_TABS_CHANGED') end
			end)
		end
		for _,e in ipairs(changes) do if CPAPI.IsEventValid(e) then self:RegisterEvent(e) end end
	end
	if not queued then
		queued=true;C_Timer.After(0,function() queued=false;syncBank();if A.Changed then A.Changed('Bank') end end)
	end
end)
