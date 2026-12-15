local env,db=CPAPI.GetEnv(...)
local frame,api=env.Frame,C_EquipmentSet
local function note(...)
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
if not (api and api.GetEquipmentSetIDs and api.GetEquipmentSetInfo and api.UseEquipmentSet) then
	note('gearCatalogue','unverified',true,false,'equipment API unavailable')
	return
end

local sets={pages={},byID={},rows={}}
env.EquipmentSets=sets
local function worn(equipped,total,count,bags,lost,ignored)
	return equipped==true and bags==0 and lost==0 and count~=nil and
		(count==total or ignored and total==count+ignored) or false
end

-- Cache display data only. Blizzard owns item locations and slot rules.
function sets:Read()
	local ids=api.GetEquipmentSetIDs()
	if not ids then note('gearCatalogue','unverified',true,false,'list unavailable');return end
	table.sort(ids)
	local rows=self.rows
	local changed=not self.ready or #rows~=#ids
	local detail=not self.ready and 'initial' or #rows<#ids and 'created' or #rows>#ids and 'removed' or 'updated'
	local previous,n,duplicates=nil,0,0
	for _,id in ipairs(ids) do
		local name,icon,actual,equipped,total,count,bags,lost,ignored=api.GetEquipmentSetInfo(id)
		if previous==id then
			duplicates=duplicates+1
		elseif actual==id and name and name~='' then
			n=n+1
			local active=worn(equipped,total,count,bags,lost,ignored)
			local old=rows[n]
			if not old or old.gearID~=id or old.name~=name or old.icon~=icon or old.active~=active or old.lost~=lost then
				rows[n]={type='custom',gearID=id,name=name,icon=icon,active=active,lost=lost}
				changed=true
			end
		end
		previous=id
	end
	if n~=#ids then note('gearIDs','mismatch',#ids,n,duplicates>0 and 'duplicate ID' or 'metadata unavailable') end
	if not changed and n==#rows then return false end
	for i=#rows,n+1,-1 do rows[i]=nil end
	self.ready=true
	self.pages,self.byID={},{}
	for i,row in ipairs(rows) do
		local page=math.ceil(i/8)
		self.byID[row.gearID]=page
		self.pages[page]=self.pages[page] or {}
		table.insert(self.pages[page],row)
	end
	note('gearCatalogue',n==#ids and 'confirmed' or 'partial',#ids,n,detail)
	return true
end

function sets:Install(memory,entries)
	local last=memory and memory.lastGear
	local page=self.byID[last] or 1
	if memory then
		if last and not self.byID[last] then memory.lastGear=nil end
		for key in pairs(memory) do
			if type(key)=='string' and key:match('^~gear%d+$') and not entries[key] then memory[key]=nil end
		end
	end
	local start=self.pages[page] and '~gear'..page
	frame:SetAttribute('gearStart',start)
	local smart=0
	for _,key in ipairs(entries.Smart or {}) do if key=='ring:~Equipment' then smart=smart+1 end end
	local expected=entries.Smart and #self.rows>0 and 1 or 0
	local count=0
	for i,rows in ipairs(self.pages) do
		local ids=entries['~gear'..i]
		for j,row in ipairs(rows) do
			if ids and ids[j]=='gearID:'..row.gearID then count=count+1 end
		end
	end
	local ok=count==#self.rows and smart==expected and frame:GetAttribute('gearStart')==start
	if self.dirty or not ok or not self.installed then
		note('gearRings',ok and 'confirmed' or 'mismatch',#self.rows,count,'Smart '..smart..' / '..expected)
		self.installed,self.dirty=true,nil
	end
end

-- Reuse the ring's pooled buttons. A marker never survives a page or ring switch.
local marked=0
function frame:ShowSetChecks(set,index)
	local page=set and sets.pages[tonumber(set:match('%d+$'))]
	for i=1,math.max(marked,page and #page or 0) do
		local button=self:GetObjectByIndex(i)
		if button then
			local active=page and page[i] and page[i].active or false
			if active and not button.setCheck then
				local mark=button:CreateTexture(nil,'OVERLAY',nil,7)
				mark:SetTexture([[Interface\RaidFrame\ReadyCheck-Ready]])
				mark:SetSize(22,22)
				mark:SetPoint('BOTTOMRIGHT')
				button.setCheck=mark
			end
			if button.setCheck then button.setCheck:SetShown(active) end
		end
	end
	marked=page and #page or 0
	if page then
		local expected=self:NestedHighlight(set)
		local selected=page[index]
		note('gearSelection',selected and expected==index and 'confirmed' or 'mismatch',expected,index,selected and selected.gearID)
	end
end

local pending,queued
local function message(reason)
	UIErrorsFrame:AddMessage(reason,1,.25,.1)
end
local function finish(phase,reason,feedback)
	local op=pending
	if op.timer then op.timer:Cancel() end
	pending=nil
	note('gearEquip',phase,op.id,reason,op.result==nil and 'readback' or op.result and 'swap accepted' or 'swap failed')
	if feedback then message(feedback) end
end
local function verify(final)
	local op=pending
	if not op then return end
	local name,_,id,equipped,total,count,bags,lost,ignored=api.GetEquipmentSetInfo(op.id)
	if id~=op.id or name~=op.name then
		finish('unverified','identity changed','Equipment set no longer available.')
	elseif worn(equipped,total,count,bags,lost,ignored) then
		finish('confirmed','fully equipped')
	elseif final or op.result==false then
		if count and count>0 and (bags and bags>0 or lost and lost>0 or total and count<total) then
			finish('partial',count,'Equipment set only partially equipped.')
		elseif equipped==nil or op.result==nil and not op.rejected and lost==nil then
			finish('unverified','no result','Equipment set change could not be verified.')
		else
			finish('failed','not equipped','Equipment set could not be equipped.')
		end
	end
end
local function update()
	queued=nil
	verify(false)
	if sets:Read() then
		sets.dirty=true
		frame:QueueRefresh()
	end
end
local function safeUpdate()
	if InCombatLockdown() then db:RunSafeKey(sets,update) else update() end
end
local function schedule()
	if queued or not env.IsDataReady then return end
	queued=true
	RunNextFrame(safeUpdate)
end
function frame:EquipmentChanged()
	if #sets.rows>0 or pending then schedule() end
end
function frame:EquipmentCatalogueChanged()
	schedule()
end
function frame:EquipmentSwapFinished(result,id)
	if pending and id==pending.id then pending.result=result end
	schedule()
end
db:RegisterCallback('OnEquipmentSetDeleted',function(id)
	if sets.byID[id] then schedule() end
end)

function frame:EquipSavedSet(id)
	if pending then
		verify(false)
		if pending then return message('An equipment change is still pending.') end
	end
	note('gearEquip','input',id,id,'ring selection')
	if InCombatLockdown() then
		note('gearEquip','restricted',id,false,'combat')
		return message(ERR_NOT_IN_COMBAT or 'Cannot change equipment in combat.')
	end
	local name,_,actual,equipped,total,count,bags,lost,ignored=api.GetEquipmentSetInfo(id)
	local page=sets.pages[sets.byID[id]]
	local match
	for _,row in ipairs(page or {}) do if row.gearID==id and name==row.name then match=true;break end end
	if not match or actual~=id then
		note('gearEquip','mismatch',id,actual,'stale selection')
		schedule()
		return message('Equipment set changed. Select it again.')
	end
	if worn(equipped,total,count,bags,lost,ignored) then
		note('gearEquip','confirmed',id,id,'already equipped')
		return
	end
	pending={id=id,name=name}
	note('gearEquip','requested',id,nil,lost and lost>0 and 'missing items' or 'native swap')
	local ok,accepted=pcall(api.UseEquipmentSet,id)
	if not ok then
		finish('failed',tostring(accepted),'Equipment set request failed.')
		schedule()
		return
	end
	pending.rejected=accepted==false
	note('gearEquip','dispatched',id,accepted,accepted and 'native accepted' or pending.rejected and 'native refused' or 'no return')
	schedule()
	if pending.rejected then verify(true);return end
	pending.timer=C_Timer.NewTimer(2,function()
		verify(true)
		schedule()
	end)
end

function frame:EmptyEquipmentRing()
	note('gearOpen','unverified',nil,0,'no saved sets')
	message('No saved equipment sets available.')
end
