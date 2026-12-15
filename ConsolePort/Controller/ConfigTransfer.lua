-- Portable values are validated against the receiving client's registered fields.
local _, db = ...
local transfer = {}
db:Register('ConfigTransfer', transfer)
local categories = {'Bindings','Rings','Camera','HUD','Lighting','Vibration','Targeting','Map','Preferences'}
local mods = {'','ALT-','CTRL-','SHIFT-','ALT-CTRL-','ALT-SHIFT-','CTRL-SHIFT-','ALT-CTRL-SHIFT-'}
local excluded = {useCharacterSettings=true,dc7Defaults=true,vrCenterMap=true,vrInputTest=true}
local function category(key, bar)
	local k = key:lower()
	if excluded[key] or k:find('^syncvr') or k:find('diagnostic') or k:find('reset') or k:find('actionpage') then return end
	if key == 'dynamicControllerLighting' then return 'Lighting' end
	if key == 'dynamicControllerVibration' then return 'Vibration' end
	if k:find('^ring') or k:find('utilityring') then return 'Rings' end
	if k:find('^dc7') or k:find('camera') then return 'Camera' end
	if bar or k:find('hud') then return 'HUD' end
	if k:find('map') then return 'Map' end
	if k:find('^trgt') or k:find('^aim') or k:find('target') or k:find('interact') or k:find('crosshair') then return 'Targeting' end
	return 'Preferences'
end
local function valid(field, value)
	local kind = field:GetType()
	if kind == 'Bool' then return type(value)=='boolean' end
	if kind=='Color' then return type(value)=='string' and value:match('^%x%x%x%x%x%x%x%x$') end
	if kind=='Button' or kind=='Pseudokey' then
		if type(value)~='string' then return false end
		for _,prefix in ipairs(mods) do
			if value:sub(1,#prefix)==prefix and db.Gamepad.Index.Button.Binding[value:sub(#prefix+1)] then return true end
		end
		return false
	end
	if kind == 'Select' or kind=='Delta' or kind=='IO' then return (type(value)=='string' or type(value)=='number') and field:IsOption(value) end
	if kind == 'Number' or kind == 'Range' then
		if type(value)~='number' or value~=value or math.abs(value)==math.huge then return false end
		if kind=='Range' then local lo,hi=field:GetMinMax(); return value>=lo and value<=hi end
		return field:GetSigned() or value>=0
	end
	return false
end
local function section(data,name)
	if not data then return _G[name] end
	local row=data.settings[name]
	if row then return row.value end
end
local function store(data,name)
	if not data then return _G[name] end
	local row=assert(data.settings[name])
	row.value=row.value or {}
	return row.value
end
local function barKey(data)
	local scope=section(data,'ConsolePort_BarScope')
	local shared=scope and scope.shared
	if shared==nil then shared=section(data,'ConsolePort_BarSharedLayout') and
		(section(data,'ConsolePort_BarShareAll') or not section(data,'ConsolePort_BarLayout')) end
	return shared and 'ConsolePort_BarSharedDB' or 'ConsolePort_BarDB'
end
local function catalog()
	local actions={}
	for i=1,GetNumBindings() do
		local name=GetBinding(i)
		if type(name)=='string' and not name:find('%s') then actions[name]=true end
	end
	for _,entry in ipairs(db.Bindings and db.Bindings.Special or {}) do
		local name=entry.binding
		if type(name)=='string' and name:match('^CLICK ConsolePort[%w_]+:[%w_]+$') then actions[name]=true end
	end
	return actions
end
local function portable(action,actions)
	return type(action)=='string' and (action=='' or actions[action])
end
-- Only unambiguous native shortcuts can replace a ring. A mixed or generated
-- destination remains owned by its character, including its ordering and metadata.
local function ringValue(rows,actions)
	if type(rows)~='table' then return end
	local keys={}
	for i,row in pairs(rows) do
		if type(i)~='number' or i<1 or i>#rows or i%1~=0 or type(row)~='table'
			or row.type~='custom' or not portable(row.binding,actions) or row.binding=='' then return end
		for k in pairs(row) do if k~='type' and k~='binding' then return end end
		keys[i]=row.binding
	end
	return table.concat(keys,'\031')
end
local reserved={Smart=true,Mounts=true,Travel=true,Pings=true,TargetMarkers=true,Professions=true,Addons=true,BattlePets=true,Pets=true}
local function scan(data, wanted, emit, migration)
	for index,owner in ipairs({db,transfer.bar}) do
		local bar=index==2
		local name=bar and barKey(data) or (section(data,'ConsolePortCharacterSettings') and 'ConsolePortCharacterSettings' or 'ConsolePortSettings')
		local settings=section(data,name) or {}
		for key,meta in pairs(owner.Variables or {}) do
			local cat=category(key,bar)
			if cat and wanted[cat] and (not meta.hide or meta.personalRetained) then
				local value=rawget(settings,key)
				if value==nil and name=='ConsolePortCharacterSettings' then value=rawget(section(data,'ConsolePortSettings') or {},key) end
				if value==nil and not migration then value=owner(key) end
				if valid(meta[1],value) then emit(cat,(bar and 'h:' or 's:')..key,value) end
			end
		end
	end
	if not wanted.Bindings and not wanted.Rings then return end
	local actions=catalog()
	if wanted.Bindings then
		local ctx=CPAPI.GamepadBindingContext
		local keys=data and data.bindings[ctx or 0]
		if data and not keys then keys=data.bindings[0] end
		for btn in pairs(db.Gamepad.Index.Button.Binding) do
			for _,mod in ipairs(mods) do
				local key=mod..btn
				local v
				if data then v=keys and keys[key] else v=GetBindingAction(key,false,ctx) or '' end
				if portable(v,actions) and (not migration or v~='') then emit('Bindings','b:'..key,v) end
			end
		end
	end
	if wanted.Rings then
		for _,name in ipairs({'ConsolePortRings','ConsolePortRingsShared'}) do
			for id,rows in pairs(section(data,name) or {}) do
				if type(id)=='string' and not reserved[id] then
					local value=ringValue(rows,actions)
					if value then emit('Rings',(name=='ConsolePortRings' and 'r:' or 'a:')..id,value) end
				end
			end
		end
	end
end
local function writer(data)
	local actions
	local saved=false
	local function write(path,value)
		local kind,key=path:match('^(%a):(.*)$')
		if kind=='b' then
			actions=actions or catalog()
			local ctx=CPAPI.GamepadBindingContext
			if data and ctx and value~='' and C_KeyBindings and C_KeyBindings.GetBindingContextForAction then
				local native=C_KeyBindings.GetBindingContextForAction(value)
				if native~=nil and native~=ctx and native~=0 then return end
				ctx=native~=0 and native or nil
			end
			local keys=data and data.bindings[ctx or 0]
			local button=key:match('(PAD[%w]+)$')
			if not button or not db.Gamepad.Index.Button.Binding[button] then return end
			local old=keys and keys[key] or GetBindingAction(key,false,ctx) or ''
			if not portable(value,actions) or (old~='NONE' and not portable(old,actions)) then return end
			if data then
				local other=CPAPI.GamepadBindingContext and data.bindings[ctx and 0 or CPAPI.GamepadBindingContext]
				-- Preserve nonportable destination commands shadowing this chord.
				if other and other[key] and other[key]~='' and other[key]~='NONE' and not portable(other[key],actions) then return end
				keys[key]=value
				if CPAPI.GamepadBindingContext and not ctx then
					data.baseImports=data.baseImports or {}
					data.baseImports[key]=value
				end
			elseif old~=value then
				if not SetBinding(key,value~='' and value or nil,ctx) then
					CPAPI.JournalFinding('bindings','SET_REJECTED','Native binding write accepted',key,
						'insufficient evidence','ConfigTransfer.writer','warning')
					return
				end
				saved=true
			end
		elseif kind=='a' or kind=='r' then
			actions=actions or catalog()
			local name=kind=='r' and 'ConsolePortRings' or 'ConsolePortRingsShared'
			local sets=section(data,name)
			if data and not sets then sets=store(data,name) end
			if not sets or reserved[key] or sets[key] and not ringValue(sets[key],actions) then return end
			local rows={}
			for action in value:gmatch('[^\031]+') do
				if not portable(action,actions) then return end
				rows[#rows+1]={type='custom',binding=action}
			end
			sets[key]=rows
			if not data and db.Rings then db.Rings:QueueRefresh() end
		else
			local owner=kind=='s' and db or kind=='h' and transfer.bar
			local meta=owner and owner.Variables[key]
			if not meta or (meta.hide and not meta.personalRetained) then return end
			if not valid(meta[1],value) then
				CPAPI.JournalEvent('configuration','incompatible value skipped',key)
				return
			end
			if key:match('^ringGenerate') and value then
				local member=key:sub(12)
				local sets=section(data,'ConsolePortRings') or {}
				local shared=section(data,'ConsolePortRingsShared') or {}
				local owned=section(data,'ConsolePortManagedRings') or {}
				for id in pairs(reserved) do
					if (member=='all' or id:lower()==member or member=='markers' and id=='TargetMarkers' or member=='pets' and id=='BattlePets')
						and (sets[id] or shared[id]) and not owned[member] then return end
				end
			end
			if data then
				local name=kind=='h' and barKey(data) or (section(data,'ConsolePortCharacterSettings') and 'ConsolePortCharacterSettings' or 'ConsolePortSettings')
				store(data,name)[key]=value
			else owner('Settings/'..key,value) end
		end
		return true
	end
	return write,function() if saved then assert(CPAPI.SaveBindings(),'Could not save synchronized bindings') end end
end
function transfer.Defaults()
	local wanted,defaults={},{}
	for _,cat in ipairs(categories) do if cat~='Bindings' then wanted[cat]=true end end
	scan(nil,wanted,function(_,path,value)
		local kind,key=path:match('^(%a):(.*)$')
		if kind=='h' or kind=='s' then
			local personal=kind=='h' and _G[barKey()] or ConsolePortCharacterSettings
			local account=kind=='s' and ConsolePortSettings
			if (not personal or rawget(personal,key)==nil) and (not account or rawget(account,key)==nil) then defaults[path]=value end
		end
	end)
	return defaults
end
function transfer.Migrate(source,destination)
	local wanted={}
	for _,cat in ipairs(categories) do wanted[cat]=true end
	local write=writer(destination)
	local imported,translated,total=0,0,0
	for _,row in pairs(source.settings) do
		if type(row.value)=='table' then for _ in pairs(row.value) do total=total+1 end
		elseif row.value~=nil then total=total+1 end
	end
	for _,keys in pairs(source.bindings) do for _,a in pairs(keys) do if a~='' then total=total+1 end end end
	for k in pairs(source.modules) do total=total+1 end
	for k in pairs(source.cvars) do total=total+1 end
	total=total+#source.devices
	for _,profile in ipairs(source.devices) do
		local id=profile.configID
		if id and id.vendorID==0x054C and id.productID==0x0CE6 then
			local target
			for _,other in ipairs(destination.devices) do
				if other.configID.vendorID==id.vendorID and other.configID.productID==id.productID then target=other;break end
			end
			local mappings=target and target.rawButtonMappings or {}
			local additions={}
			local conflict=false
			for _,row in ipairs(profile.rawButtonMappings or {}) do
				if (row.rawIndex==15 and row.comment=='ConsolePort DualSense mic raw 15' and type(row.button)=='string' and row.button:upper():match('^PADPADDLE[1-4]$'))
					or (row.rawIndex==20 and row.comment=='ConsolePort center raw 20' and row.button=='PAD5') then
					local present=false
					for _,existing in ipairs(mappings) do
						if existing.rawIndex==row.rawIndex or existing.button==row.button then
							if existing.rawIndex==row.rawIndex and existing.button==row.button then present=true else conflict=true end
						end
					end
					if not present then additions[#additions+1]={rawIndex=row.rawIndex,button=row.button,comment=row.comment} end
				end
			end
			if not conflict and #additions>0 then
				if not target then
					target={configID={vendorID=id.vendorID,productID=id.productID},name='ConsolePort DualSense',rawAxisMappings={},axisConfigs={},stickConfigs={}}
					destination.devices[#destination.devices+1]=target
				end
				target.rawButtonMappings=mappings
				for _,row in ipairs(additions) do mappings[#mappings+1]=row end
				imported=imported+1
			end
		end
	end
	for path,v in pairs(source.portableDefaults or {}) do
		total=total+1
		local kind,key=type(path)=='string' and path:sub(1,1),type(path)=='string' and path:sub(3)
		if (kind=='s' or kind=='h') and path:sub(2,2)==':' and category(key,kind=='h') and write(path,v) then imported=imported+1 end
	end
	-- Forever's active gamepad binding layer takes precedence over its base layer.
	if source.projectID==18 and not CPAPI.GamepadBindingContext then
		local core=source.gamepadContext
		if not core then for ctx in pairs(source.bindings) do if ctx~=0 then core=ctx;break end end end
		if core and source.bindings[core] then
			local merged={}
			for k,a in pairs(source.bindings[0] or {}) do merged[k]=a end
			for k,a in pairs(source.bindings[core]) do if a~='' then merged[k]=a end end
			source.bindings[0]=merged
		end
	end
	scan(source,wanted,function(cat,path,value)
		if write(path,value) then
			if cat=='Bindings' then translated=translated+1 else imported=imported+1 end
		end
	end,true)
	CPAPI.JournalEvent('configuration','Migrate',imported,translated)
	return ('Migration: %d imported, %d translated, %d skipped.'):format(imported,translated,math.max(0,total-imported-translated))
end
local sessions,ready={},false
local function init(cat)
	if not ready then return end
	local marks=ConsolePortVRTransferState.marks
	if not db('syncVR'..cat) then sessions[cat],marks[cat]=nil,nil;return end
	if sessions[cat] then return end
	local journal=ConsolePortVRSync[cat] or {rev=0,entries={}}
	local last=marks[cat]
	if last and last<journal.rev then
		local write,finish=writer()
		for key,entry in pairs(journal.entries) do
			if entry[1]>last then write(key,entry[2]) end
		end
		finish()
	end
	marks[cat]=journal.rev
	local baseline={}
	scan(nil,{[cat]=true},function(_,key,v) baseline[key]=v end)
	sessions[cat]=baseline
end
local frame=CreateFrame('Frame')
frame:RegisterEvent('PLAYER_ENTERING_WORLD')
frame:RegisterEvent('PLAYER_LOGOUT')
frame:SetScript('OnEvent',function(_,event)
	if event=='PLAYER_ENTERING_WORLD' then
		frame:UnregisterEvent(event)
		ConsolePortVRSync=ConsolePortVRSync or {}
		ConsolePortVRTransferState=ConsolePortVRTransferState or {}
		ConsolePortVRTransferState.marks=ConsolePortVRTransferState.marks or {}
		db:RunSafe(function()
			ready=true
			local check=ConsolePortVRTransferState.restoreCheck
			if check then
				local mismatch
				for _,row in ipairs(check.bindings) do
					if (GetBindingAction(row[1],false,row[2]~=0 and row[2] or nil) or '')~=row[3] then mismatch=row;break end
				end
				if CPAPI.JournalCheckpoint then
					CPAPI.JournalCheckpoint('restoreBindings',mismatch and 'mismatch' or #check.bindings==0 and 'unverified' or 'confirmed',
						#check.bindings,not mismatch,'changed binding readback only')
				end
				if mismatch then
					CPAPI.JournalFinding('configuration','RESTORE_BINDING_LOST','Binding retained after reload',mismatch[1]..' context '..mismatch[2],'confirmed failure','ConfigTransfer.login','warning')
				else
					CPAPI.JournalState('configuration','restoreNativeStage',#check.bindings==0 and (check.partial and 'partial; no changed bindings' or 'no changed bindings') or check.partial and 'partial; applied bindings verified after reload' or 'applied bindings verified after reload')
				end
				ConsolePortVRTransferState.restoreCheck=nil
			end
			for _,cat in ipairs(categories) do init(cat) end
			if ConsolePortVRTransferState.summary then print(ConsolePortVRTransferState.summary); ConsolePortVRTransferState.summary=nil end
		end)
	elseif ready and not transfer.restoring then
		for cat,baseline in pairs(sessions) do
			local journal=ConsolePortVRSync[cat] or {rev=0,entries={}}
			local revision=journal.rev+1
			scan(nil,{[cat]=true},function(_,key,v)
				if baseline[key]~=v then journal.entries[key]={revision,v}; journal.rev=revision end
			end)
			ConsolePortVRSync[cat]=journal
			ConsolePortVRTransferState.marks[cat]=journal.rev
		end
	end
end)
for _,cat in ipairs(categories) do
	local categoryName=cat
	db:RegisterCallback('Settings/syncVR'..cat,function() db:RunSafe(init,categoryName) end)
end
