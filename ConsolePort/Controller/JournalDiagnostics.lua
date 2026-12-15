-- VR Journal's bounded flight recorder. No input ownership or protected frame hooks.
local _, diagnosticDB = ...
local journal, session, version, build, icon
local ring, head, used = {}, 0, 0
local active, deadline, timer, badge, finishedTimer
local latest, pending = {}, {}
local busy, sequence = false, 0
local calls=0
local eventFrame = CreateFrame('Frame')
local audit={}
function audit.bump(key)
	local t=journal and journal.monitor
	if type(t)=='table' then t[key]=(tonumber(t[key]) or 0)+1 end
end
function audit.timing(stamp)
	local ms=debugprofilestop()-stamp
	if ms<0 or ms~=ms or ms>=math.huge then audit.bump('timerErrors');return end
	local totals=journal.observerTiming
	if type(totals)~='table' or totals.session~=session then
		totals={session=session,version=version,samples=0,peakMs=0,slow=0};journal.observerTiming=totals
	end
	totals.samples=(tonumber(totals.samples) or 0)+1
	totals.peakMs=math.max(ms,tonumber(totals.peakMs) or 0)
	if audit.expire then audit.expire(GetTime()) end
	do
		totals.sumMs=(tonumber(totals.sumMs) or 0)+ms
		totals.calls=calls
		if journal.monitor and journal.monitor.incidents and CPAPI.JournalWatchCount then
			totals.peakIncidentCount=math.max(tonumber(totals.peakIncidentCount) or 0,#journal.monitor.incidents)
		end
	end
	if journal.monitor and (journal.monitor.activeWatches or 0)>0 then
		totals.followupSamples=(tonumber(totals.followupSamples) or 0)+1
		totals.followupPeakMs=math.max(tonumber(totals.followupPeakMs) or 0,ms)
	end
	if ms>10 then totals.slow=(tonumber(totals.slow) or 0)+1 end
end
local function guard(fn,...)
	if busy then audit.bump('reentrant');return end
	busy=true
	calls=calls+1
	local stamp
	if calls%128==0 and not debugprofilestop and audit.expire then pcall(audit.expire,GetTime()) end
	if calls%128==0 and debugprofilestop then
		local ok,t=pcall(debugprofilestop)
		if ok and type(t)=='number' and not (issecretvalue and issecretvalue(t)) and t==t and t<math.huge and t>=0 then stamp=t else audit.bump('timerErrors') end
	end
	local ok,result=pcall(fn,...)
	if stamp and journal and not pcall(audit.timing,stamp) then audit.bump('timerErrors') end
	busy=false
	if not ok and journal then
		audit.bump("errors")
		CPAPI.JournalInternalFailure('observer',result)
		journal.observerErrors=(tonumber(journal.observerErrors) or 0)+1
		if type(journal.lastObserverFailure)~='table' or journal.lastObserverFailure.session~=session then
			local reason=not (issecretvalue and issecretvalue(result)) and type(result)=='string' and result:match('([%w_]+%.lua:%d+):')
			journal.lastObserverFailure={session=session,version=version,build=build,reason=reason or 'unreadable'}
		end
	end
	if ok then return result end
end
-- A failure in a collector must not call that same collector to report itself.
-- Keep a small, independent health trail of stage and source location only.
function audit.health(stage,reason)
	local m=journal and journal.monitor
	if type(m)~='table' then return end
	local site=not (issecretvalue and issecretvalue(reason)) and type(reason)=='string'
		and (reason:match('([%w_]+%.lua:%d+)') or reason:match('^Missing ([A-Z_]+)$')) or 'unreadable'
	local log=m.healthIssues
	if type(log)~='table' then log={};m.healthIssues=log end
	for _,r in ipairs(log) do
		if r.stage==stage and r.site==site and r.version==version and r.build==build then
			r.count=(tonumber(r.count) or 1)+1;r.lastSession=session;return
		end
	end
	if #log>=12 then
		local old=table.remove(log,1)
		audit.loss('health',old,'pressure')
	end
	log[#log+1]={stage=stage,site=site,version=version,build=build,session=session,lastSession=session,count=1}
end
function CPAPI.JournalInternalFailure(stage,reason)
	pcall(audit.health,stage,reason)
end
-- Keep losses separate from the 32-entry routine transition window. A summary
-- is a locator, never a replacement for the original evidence.
function audit.loss(kind,row,why)
	local m=journal and journal.monitor
	if type(m)~='table' then return end
	local log=m.losses
	if type(log)~='table' then log={};m.losses=log end
	if #log>=32 then table.remove(log,1);audit.bump('expiredSummaries') end
	audit.bump('evidenceLoss')
	local r=type(row)=='table' and row or {}
	log[#log+1]={kind=kind,reason=why,session=session,origin=r.session or r.firstSession,
		id=r.id,key=r.key or r.code or r.stage,source=r.source or r.site,version=r.version,build=r.build,
		phase=r.phase,priority=r.priority or r.severity,count=r.count,signature=r.signature,
		last=r.last,detail=type(r.detail)=='string' and r.detail:sub(1,96) or type(r.message)=='string' and r.message:sub(1,96) or nil,
		outcome=r.outcome,partial=true}
end
function CPAPI.JournalEvidenceLoss(...) pcall(audit.loss,...) end
-- Bound retained field size, disclose the cut on the sample and distinguish
-- long values even if their visible prefixes match. Never inspect a secret.
local function digest(s)
	local n=0
	for i=1,#s do n=(n*131+s:byte(i))%4294967291 end
	return #s..'/'..n
end
local function part(v)
	if type(v)=='string' then return #v>96 and 'h'..digest(v) or #v..':'..v end
	if v==nil then return '-' end
	return type(v):sub(1,1)..tostring(v)
end
local function clipped(label,s,limit,owner)
	audit.bump('truncated')
	local mark=label..' '..#s..' to '..limit..' bytes (partial)'
	if journal and journal.monitor then journal.monitor.lastCut=mark end
	if owner then
		owner.omitted=owner.omitted and (owner.omitted..', '..mark):sub(1,384) or mark
		owner.partial=true
	end
	-- Keep both the failing site and the initiating end of a long stack.
	local tail=math.floor(limit/4)
	local left,right=limit-tail-5,#s-tail+1
	while left>0 and s:byte(left+1)>=128 and s:byte(left+1)<192 do left=left-1 end
	while right<=#s and s:byte(right)>=128 and s:byte(right)<192 do right=right+1 end
	return s:sub(1,left)..'[...]'..s:sub(right)
end
function CPAPI.JournalClip(label,s,limit,owner)
	if issecretvalue and issecretvalue(s) then audit.bump('restricted');return '<restricted>' end
	if type(s)~='string' then return '' end
	if #s<=limit then return s end
	return clipped(label,s,limit,owner)
end
function CPAPI.JournalSignature(s)
	if issecretvalue and issecretvalue(s) then return 'restricted' end
	return type(s)=='string' and digest(s) or '-'
end
local function scalar(v,owner,field,limit)
	if issecretvalue and issecretvalue(v) then
		audit.bump('restricted')
		if owner then owner.restricted=field or true end
		return nil
	end
	local t=type(v)
	if t=='string' then
		if #v>(limit or 96) then return clipped(field or 'value',v,limit or 96,owner) end
		return v
	end
	if t=='number' and (v~=v or v==math.huge or v==-math.huge) then
		audit.bump('serializationRisk')
		if owner then owner.invalid=field or true end
		return nil
	end
	if t=='number' or t=='boolean' then return v end
	if t~='nil' then
		audit.bump('unsupported')
		if owner then owner.unsupported=field or true end
	end
	return nil
end
local function read(fn,...)
	if type(fn)=='function' then
		local ok,v=pcall(fn,...)
		if ok then return scalar(v) end
	end
end
local function snapshot()
	local d=CPAPI.FeedbackDevices or {}
	local a,b
	if CPAPI.GetCompanionControllerIDs then a,b=CPAPI.GetCompanionControllerIDs() end
	local frames=GetMouseFoci and GetMouseFoci()
	local focus=frames and frames[1] or GetMouseFocus and GetMouseFocus()
	local s={primary=scalar(a) or scalar(d.first),secondary=scalar(b) or scalar(d.second),activeDevice=scalar(d.active),
		pinned=scalar(d.pin),outputAvailable=scalar(d.output),combat=read(InCombatLockdown),vehicle=read(UnitInVehicle,'player'),
		mounted=read(IsMounted),flying=read(IsFlying),swimming=read(IsSwimming),submerged=read(IsSubmerged),
		target=read(UnitExists,'target'),zoom=read(GetCameraZoom),shift=read(IsShiftKeyDown),
		ctrl=read(IsControlKeyDown),alt=read(IsAltKeyDown), focus=focus and not focus:IsForbidden() and read(focus.GetName,focus) or nil}
	local panels={}
	for _,name in ipairs({'ConsolePortConfig','ConsolePortBugReader','WorldMapFrame','CharacterFrame','PetBattleFrame','BankFrame','PVEFrame','MerchantFrame'}) do
		local panel=_G[name]
		if panel and read(panel.IsShown,panel) then panels[#panels+1]=name end
	end
	s.panels=panels
	local tracker=ObjectiveTrackerFrame
	if tracker and not tracker:IsForbidden() then
		s.trackerShown=read(tracker.IsShown,tracker)
		s.trackerAlpha=read(tracker.GetAlpha,tracker)
	end
	s.afk=read(UnitIsAFK,'player');s.lowMana=read(CPAPI.IsLowMana)
	s.heldCasting=read(GetCVar,'ActionButtonUseKeyHeldSpell')
	local settings=ConsolePortCharacterSettings or ConsolePortSettings
	if type(settings)=='table' then
		s.config={}
		for _,k in ipairs({'companionMode','dynamicControllerLighting','dynamicControllerVibration','unitHotkeySet','lazyLoadingEnable','autoSellJunk'}) do s.config[k]=scalar(rawget(settings,k)) end
	end
	s.primaryPower=d.Power and read(d.Power,d,s.primary)
	s.secondaryPower=d.Power and read(d.Power,d,s.secondary)
	for k,v in pairs(latest) do s[k]=v end
	return s
end
local function safeState()
	local ok,s=pcall(snapshot)
	if ok then return s end
	journal.observerErrors=(tonumber(journal.observerErrors) or 0)+1
	audit.bump('snapshotErrors');CPAPI.JournalInternalFailure('snapshot',s)
	return {partial=true}
end
-- Successful checks are detailed only during reproduction; anomalies remain automatic.
local function focusState(frame)
	if frame and not frame:IsForbidden() then
		local name=read(frame.GetName,frame) or read(frame.GetObjectType,frame)
		return name
	end
end
local function history(limit)
	local out,now={},GetTime()
	for i=math.min(used,limit),1,-1 do
		local e=ring[(head-i)%500+1]
		if now-e[1]<=30 then out[#out+1]={unpack(e,1,7)} end
	end
	return out
end
-- Per-session ledger of transitions. Never snapshot text, frame objects or arbitrary action payloads.
-- An ID identifies the local observation window, not a transaction ID from Blizzard.
do
	local ledger, watch, serial, watching
	local fault={anomaly=true,failed=true,rejected=true,mismatch=true,incomplete=true,stalled=true,timeout=true}
	local terminal={cancelled=true,interrupted=true,unverified=true,restricted=true,superseded=true,partial=true}
	-- A transition to a later stage belongs to the same operation. A new
	-- request after dispatch or a repeat at the same stage supersedes it.
	local opening={input=1,started=2,eligible=3,requested=4,attempt=5}
	local order={dispatched=6,settling=7,pending=7}
	-- One retained row per condition and execution path. The observation
	-- window is transient. Its first sample, escalation and outcome are not.
	local limit=96
	local lookup,lastFault,nextSweep
	local function endWatch(k,why)
		local x=watch[k]
		if not x then return end
		x.follow=why or 'ended'
		watch[k]=nil;watching=watching-1;ledger.activeWatches=watching
	end
	local function expire(now)
		if watching and watching>0 then
			for key,sample in pairs(watch) do
				if now>=sample.untilTime then endWatch(key,'expired') end
			end
		end
		return watching or 0
	end
	local function closeOperation(k,r,now,why)
		r.phase=why;r.open=nil;r.last=now;ledger.open=ledger.open-1
		audit.bump('interrupted')
		local x=lastFault[k]
		if x and not x.recovered then
			x.interruption={id=r.id,session=session,at=now,phase=why,trigger=r.trigger,route=r.route}
		end
		local t=ledger.interruptions
		if #t>=16 then audit.loss('operation',table.remove(t,1),'interruption summary replaced') end
		t[#t+1]={key=k,id=r.id,session=session,phase=why,trigger=r.trigger,route=r.route,dispatch=r.dispatch,at=now}
	end
	-- A dormant observer window is uncertain, not evidence that the game failed.
	-- The market owner has its own long-running asynchronous lifetime.
	function audit.expire(now)
		expire(now)
		if ledger and ledger.open>0 and now>=nextSweep then
			nextSweep=now+10
			for k,r in pairs(ledger.flows) do
				if r.open and now-r.last>=180 and k:sub(1,6)~='market' then closeOperation(k,r,now,'observation expired') end
			end
		end
		for k,p in pairs(pending) do if now>=p.untilTime then pending[k]=nil end end
		return watching or 0
	end
	function CPAPI.JournalWatchCount()
		return guard(function()return audit.expire(GetTime())end)
	end
	local function priority(r)
		return r.recovered and 0 or r.priority==3 and 3 or 2
	end
	local function retain(x)
		local log=ledger.incidents
		if #log>=limit then
			local i,rank,oldest
			for j,r in ipairs(log) do
				local weight=priority(r)
				local at=tonumber(r.lastSerial) or 0
				if not i or weight<rank or weight==rank and at<oldest then i,rank,oldest=j,weight,at end
			end
			if rank>priority(x) then
				audit.bump('incidentSkips');audit.loss('incident',x,'more urgent unresolved evidence retained')
				return false
			end
			local old=table.remove(log,i)
			if old.signature and lookup[old.signature]==old then lookup[old.signature]=nil end
			if watch[old.key]==old then endWatch(old.key,'evicted');audit.bump('interruptedWatches') end
			if lastFault[old.key]==old then lastFault[old.key]=nil end
			audit.bump('evicted')
			if not old.recovered then audit.bump('unresolvedEvictions') end
			audit.loss('incident',old,old.recovered and 'recovered' or 'unresolved')
		end
		log[#log+1]=x
		if not x.legacy and x.signature then lookup[x.signature]=x end
		return true
	end
	local function epoch()
		ledger.serial=ledger.serial+1
		return ledger.serial
	end
	local function migrated(old)
		for _,key in ipairs({'healthIssues','losses','interruptions'}) do
			local t=old[key]
			if type(t)=='table' then
				local target=ledger[key]
				local max=key=='healthIssues' and 12 or key=='losses' and 32 or 16
				for i=math.max(1,#t-max+1),#t do
					if type(t[i])=='table' then target[#target+1]=t[i] else audit.bump('invalid') end
				end
				if #t>max then audit.bump('migrationOverflow') end
			end
		end
		local log=old.incidents
		if log~=nil and type(log)~='table' then audit.bump('invalid');audit.loss('incident',{},'invalid list');return end
		for i,x in ipairs(audit.dense(log or {},'incident')) do
			if type(x)=='table' and type(x.key)=='string' and type(x.phase)=='string' then
				x.session=tonumber(x.session) or tonumber(old.session)
				x.version=x.version or old.version;x.build=x.build or old.build
				x.client=x.client or ledger.client
				x.count=tonumber(x.count) or 1
				x.priority=(x.priority==3 or x.phase=='failed' or x.phase=='rejected') and 3 or 2
				if old.schema~=5 then x.outcome='historical outcome unverified' end
				x.after=type(x.after)=='table' and x.after or {}
				x.before=type(x.before)=='table' and x.before or {}
				x.untilTime=nil
				if x.follow=='active' then x.follow='session ended' end
				if type(x.signature)~='string' or x.version~=version or x.build~=build or x.client~=ledger.client then
					x.legacy=true
				end
				x.lastAt=tonumber(x.lastAt) or -100
				x.lastSession=tonumber(x.lastSession)
				x.recentAt=nil;x.expandedAt=tonumber(x.expandedAt)
				for _,key in ipairs({'attempts','changes','expansions','recurrences','recoveries','failedRetries'}) do x[key]=tonumber(x[key]) end
				if type(x.retry)~='table' then x.retry=nil end
				x.lastSerial=tonumber(x.lastSerial) or epoch()
				ledger.serial=math.max(ledger.serial,x.lastSerial)
				retain(x)
			else audit.bump('invalid');audit.loss('incident',{},'invalid row') end
		end
	end
	-- Saved arrays can have holes after an interrupted migration. Preserve
	-- every valid numeric row in order, even when Lua's length stops early.
	function audit.dense(rows,kind)
		local keys={}
		for i in pairs(rows) do
			if type(i)=='number' and i>=1 and i==math.floor(i) then keys[#keys+1]=i
			else audit.bump('invalid');audit.loss(kind,{},'invalid saved index') end
		end
		if #keys==0 then return {} end
		table.sort(keys)
		local clean={}
		for j,i in ipairs(keys) do clean[j]=rows[i] end
		return clean
	end
	function audit.begin(s)
		local old=s.monitor
		if type(old)=='table' then
			s.previousMonitor={session=scalar(old.session),version=scalar(old.version),build=scalar(old.build),
				termination=old.ended and 'logout recorded' or 'end unobserved',pending=scalar(old.open),
				errors=scalar(old.errors),failures=scalar(old.failures),registrations=scalar(old.failedEvents),
				rotations=scalar(old.rotations),evicted=scalar(old.evicted),truncated=scalar(old.truncated),
				escalations=scalar(old.escalations),recoveries=scalar(old.recoveries),loss=scalar(old.evidenceLoss)}
		end
		watch,serial,watching,lookup,lastFault,nextSweep={},0,0,{},{},0
		ledger={session=session,version=version,build=build,schema=5,previousSchema=scalar(s.schema),
			changed=type(old)=='table' and (old.version~=version or old.build~=build) or false,
			client=CPAPI.IsCamelotVersion and 'Forever' or 'Retail',serial=0,activeWatches=0,
			flows={},recent={},incidents={},losses={},interruptions={},healthIssues={},missing={},workflows=0,keys=0,open=0,started=time(),events=0,failedEvents=0}
		s.monitor=ledger
		if type(old)=='table' then
			local ok,reason=pcall(migrated,old)
			if not ok then
				audit.bump('initializationErrors');audit.loss('incident',{},'incomplete migration')
				CPAPI.JournalInternalFailure('migration',reason)
			end
		elseif old~=nil then audit.bump('invalid');audit.loss('monitor',{},'invalid saved ledger') end
		if s.schema and s.schema~=3 and s.schema~=4 and s.schema~=5 then
			audit.bump('schemaMismatch');CPAPI.JournalInternalFailure('unknown schema')
		end
	end
	function audit.close(logout)
		if not ledger then return end
		for k,r in pairs(ledger.flows) do
			if r.open then closeOperation(k,r,GetTime(),'interrupted') end
			endWatch(k,'interrupted')
		end
		for k in pairs(watch) do endWatch(k,'interrupted') end
		wipe(pending);wipe(lastFault)
		ledger.open=0
		if logout then ledger.ended=time() end
	end
	local function follow(x,now,expanded)
		local k=x.key
		if watch[k] then endWatch(k,'replaced') end
		if watching>=4 then expire(now) end
		if watching>=4 and x.priority==3 then
			local oldest
			for _,r in pairs(watch) do
				if r.priority<3 and (not oldest or r.lastSerial<oldest.lastSerial) then oldest=r end
			end
			if oldest then endWatch(oldest.key,'preempted');audit.bump('interruptedWatches') end
		end
		if watching>=4 then
			x.follow='capacity';x.skips=(tonumber(x.skips) or 0)+1;audit.bump('budgetHits')
			return false
		end
		if #x.after>=8 then x.previousAfter=x.after;x.after={} end
		x.untilTime=now+(expanded and 10 or 3)
		watch[k]=x;watching=watching+1;ledger.activeWatches=watching;x.follow='active'
		return true
	end
	local function precedingSteps()
		local steps={}
		for i=math.max(1,#ledger.recent-5),#ledger.recent do
			local r=ledger.recent[i]
			steps[#steps+1]={r[1],r[2],r[3],r[4]}
		end
		return steps
	end
	local function sample(row,k,phase,detail,expected,observed,now,prior,signature,critical,marks)
		local x=lookup[signature]
		local repeated=x and x.lastSession==session and now-x.lastAt<=30 and not x.recovered
		local expanded=repeated and (not x.expandedAt or x.expansionSession~=session or now-x.expandedAt>=30)
		if not x then
			x={key=k,id=row.id,at=now,phase=phase,detail=detail,trigger=row.trigger,start=row.start,prior=prior,
				initial=row.initial,intent=row.intent,route=row.route,attemptPath=row.attemptPath,dispatchedBy=row.dispatchedBy,request=row.request,attempt=row.attempt,dispatch=row.dispatch,
				expected=expected,observed=observed,version=version,build=build,client=ledger.client,session=session,
				priority=critical and 3 or 2,signature=signature,count=0,first=time(),pathCut=row.pathCut,attemptCut=row.attemptCut,dispatchCut=row.dispatchCut,before=history(6),steps=precedingSteps(),after={},
				omitted=marks and marks.omitted,restriction=marks and marks.restricted}
			if not retain(x) then lastFault[k]=nil;return end
		else
			audit.bump('merged')
			if x.recovered then x.recurrences=(x.recurrences or 0)+1 end
			if x.lastObserved~=observed or x.lastExpected~=expected then x.changes=(x.changes or 0)+1 end
			if x.retry and x.retry.id==row.id and x.retry.session==session then
				x.retry.result=phase;x.failedRetries=(x.failedRetries or 0)+1
			end
		end
		local fresh=x.lastSession~=session or now-x.lastAt>=30
		x.lastSerial=epoch()
		x.count=x.count+1;x.lastSession=session;x.last=time();x.lastAt=now;x.lastID=row.id
		x.lastExpected,x.lastObserved,x.lastDetail=expected,observed,detail
		x.recovered=nil;x.outcome='unresolved'
		if expanded then
			x.expandedAt=now;x.expansionSession=session
			if follow(x,now,true) then
				x.expansions=(x.expansions or 0)+1
				local context=safeState();audit.bump('escalations')
				if context.partial then
					x.failedSnapshot={session=session,id=row.id,at=now}
					x.context=x.context or context
					audit.bump('escalationErrors')
					endWatch(k,'snapshot failed')
				else
					x.expandedBefore=history(16);x.expansionID=row.id;x.capturedSession=session
					x.context=context
				end
			end
		elseif fresh then follow(x,now,false) end
		if x.count>1 and (fresh or expanded or not x.recentAt or now-x.recentAt>=5 or x.recentObserved~=observed) then
			x.recentAt=now;x.recentObserved=observed
			x.latest={session=session,id=row.id,trigger=row.trigger,initial=row.initial,intent=row.intent,route=row.route,attemptPath=row.attemptPath,dispatchedBy=row.dispatchedBy,
				request=row.request,attempt=row.attempt,dispatch=row.dispatch,detail=detail,expected=expected,observed=observed,
				before=history(4),omitted=marks and marks.omitted,restriction=marks and marks.restricted}
		end
		lastFault[k]=x
	end
	function audit.transition(k,phase,detail,expected,observed,identity,critical,marks)
		if not ledger or (issecretvalue and (issecretvalue(k) or issecretvalue(phase))) or type(k)~='string' or type(phase)~='string' or #k>64 or #phase>96
			or k:sub(1,6)=='finder' or k:sub(1,4)=='mana' then return end
		local now=GetTime()
		local row=ledger.flows[k]
		if not marks then
			local raw=detail
			detail=scalar(detail)
			if type(detail)=='string' and #raw>96 then
				marks={omitted='detail '..#raw..' to 96 bytes (partial)'}
				identity=digest(raw)
			end
		end
		local bad=fault[phase]
		if not row then
			if ledger.keys>=128 then
				audit.bump('droppedKeys')
				if not bad then return end
				row={runs=0}
			else
				ledger.keys=ledger.keys+1;row={runs=0};ledger.flows[k]=row
			end
		end
		local w=watch[k]
		if w and now>=w.untilTime then endWatch(k,'expired');w=nil end
		local complete=phase=='confirmed' or phase=='restored'
		local rank=opening[phase] or order[phase]
		local ongoing=rank~=nil
		if row.open and (opening[phase] and rank<=(row.rank or 0) or phase=='settling' and row.phase=='settling') then
			row.previous=row.id;row.previousEnd='superseded'
			row.open=nil;ledger.open=ledger.open-1;audit.bump('unresolved')
		end
		if not row.open then
			serial=serial+1;row.id=serial;row.runs=row.runs+1;row.start=now
			row.trigger=phase;row.dispatch=nil;row.request=nil;row.attempt=nil
			row.pathCut=nil;row.attemptPath=nil;row.dispatchedBy=nil;row.dispatchCut=nil;row.attemptCut=nil;row.rank=nil;row.initial=nil;row.intent=nil;row.route=nil
			if ongoing then row.initial=observed;row.intent=expected;row.route=detail;row.pathCut=marks and marks.omitted;row.open=true;ledger.open=ledger.open+1 end
		else
			if phase=='attempt' then row.attemptPath=detail;row.attemptCut=marks and marks.omitted end
			if not ongoing then row.open=nil;ledger.open=ledger.open-1 end
		end
		if rank then row.rank=rank end
		if phase=='requested' then row.request=now;if expected~=nil then row.intent=expected end
		elseif phase=='attempt' then row.attempt=now
		elseif phase=='dispatched' then row.dispatch=now;row.dispatchedBy=detail;row.dispatchCut=marks and marks.omitted end
		local preceding=row.phase
		row.last,row.phase,row.detail=now,phase,detail
		if phase=='observed' then row.observations=(row.observations or 0)+1 end
		local recent=ledger.recent
		local n=#recent
		if n>0 and recent[n][2]==k and recent[n][3]==phase and not bad then
			recent[n][1],recent[n][4]=now,row.id
		else
			if n==32 then table.remove(recent,1);audit.bump('rotations') end
			recent[#recent+1]={now,k,phase,row.id}
		end
		local x=lastFault[k]
		local signature
		if bad then
			local path=row.route or detail
			signature=k..'|'..phase..'|'..part(path)..part(row.trigger~=phase and row.trigger~='settling' and row.trigger or nil)..part(row.attemptPath)..part(row.dispatchedBy)..part(detail)
				..part(type(expected)=='string' and expected or nil)..part(type(observed)=='string' and observed or nil)..(identity or '')
			if w and w.signature~=signature then endWatch(k,'changed path');w=nil end
		end
		if w then
			local a=w.after
			if #a<8 then a[#a+1]={now,phase,row.id,detail,expected,observed,session,marks and marks.omitted} end
			if complete or terminal[phase] or #a>=8 then endWatch(k,(complete or terminal[phase]) and phase or 'sample limit') end
		end
		if x and bad and x.signature~=signature and x.retry and x.retry.id==row.id then
			x.retry.result=phase;x.failedRetries=(x.failedRetries or 0)+1
		end
		if x and not x.recovered and ongoing then
			if not x.retry or x.retry.id~=row.id then
				x.attempts=(x.attempts or 0)+1;x.retry={session=session,id=row.id,at=now,route=row.route}
			end
			x.retry.stage=phase
		end
		if bad then
			audit.bump('failures')
			row.failureExpected,row.failureObserved=expected,observed
			row.failureAt,row.failureID,row.recovered=now,row.id,nil
			row.recoveryID,row.recoveryPhase=nil,nil
			sample(row,k,phase,detail,expected,observed,now,preceding,signature,
				critical or phase=='failed' or phase=='rejected',marks)
		elseif complete and row.failureID and not row.recovered then
			row.recovered=now;row.recoveryID=row.id;row.recoveryPhase=phase;audit.bump('recoveries')
			if x then
				-- A later valid state verifies recovery of this flow only. It
				-- cannot turn the original failed operation into a success.
				x.recovery={id=row.id,at=now,session=session,phase=phase,observed=observed,detail=detail}
				x.recovered=now;x.outcome='flow recovered';x.recoveries=(x.recoveries or 0)+1
				if x.retry and x.retry.id==row.id then x.retry.result=phase end
			end
		elseif complete then
			row.confirmedAt=now
		elseif x and x.retry and terminal[phase] and x.retry.id==row.id then x.retry.result=phase end
		return row.id
	end
	function audit.register(name)
		if not CPAPI.IsEventValid(name) then audit.bump('unsupportedEvents');return end
		local res=eventFrame:RegisterEvent(name)
		if res==false or eventFrame.IsEventRegistered and not eventFrame:IsEventRegistered(name) then return false end
		ledger.events=ledger.events+1
	end
	function audit.missing(name)
		ledger.failedEvents=ledger.failedEvents+1
		CPAPI.JournalInternalFailure('registration','Missing '..name)
		if #ledger.missing<16 then ledger.missing[#ledger.missing+1]=name end
	end
end
function CPAPI.JournalStage(key,phase,detail) return guard(audit.transition,key,phase,detail) end
-- Compact, fixed workflow keys. A request never implies that the receiver acted.
-- Keep last observed state separately from samples that need the preceding input trail.
local function checkpoint(key,phase,expected,observed,detail,path)
	if not journal then return end
	if issecretvalue and (issecretvalue(key) or issecretvalue(phase)) then if audit then audit.bump('restricted') end;return end
	if type(key)~='string' or type(phase)~='string' or #key>64 or #phase>96 then if audit then audit.bump('invalid') end;return end
	local slots=journal.workflow114
	if not slots then slots={};journal.workflow114=slots end
	local row=slots[key]
	if type(row)~='table' then
		if audit and journal.monitor then
			if journal.monitor.workflows>=192 then
				audit.bump('droppedKeys')
				audit.transition(key,phase,scalar(detail),scalar(expected),scalar(observed))
				return
			end
			audit.bump('workflows')
		end
		row={};slots[key]=row
	end
	row.version,row.session,row.at=version,session,time()
	row.omitted,row.partial,row.restricted,row.invalid,row.unsupported=nil,nil,nil,nil,nil
	row.phase,row.expected,row.observed,row.detail=phase,scalar(expected,row,'expected'),scalar(observed,row,'observed'),scalar(detail,row,'detail')
	row.count=math.min((tonumber(row.count) or 0)+1,65535)
	if audit then
		local state=phase
		if phase=='observed' and (key=='camera' or key=='focus' or key=='lootResult' or key=='transportReadback' or key=='chargeSkin' or key=='micMapping'
			or key=='bindingHeader' or key=='hintRelease' or key=='keyboardLabel'
			or key=='quickPool' or key=='quickRelease' or key=='raidOwner' or key=='targetPlate'
			or key=='combatFilter' or key=='layoutCount' or key=='lootLabel' or key=='fxPlan' or key=='effectEnd' or key=='upgradeLine' or key=='adventureTabs') then state='confirmed' end
		local identity=scalar(path)
		if row.omitted then
			identity=part(identity)..part(row.expected and expected)..part(row.observed and observed)..part(row.detail and detail)
		end
		if (row.restricted or row.invalid or row.unsupported) and (state=='confirmed' or state=='restored') then
			state='unverified';row.phase='unverified'
		end
		row.operation=audit.transition(key,state,row.detail,row.expected,row.observed,identity,nil,row)
		-- Related scan summaries keep their own failure history and point to
		-- the one open scan, including across AH window changes.
		if key:sub(1,6)=='market' then
			local parent=slots.marketScan
			row.scanOperation=parent and parent.session==session and parent.operation or nil
		end
	end
	if phase=='mismatch' or phase=='rejected' or phase=='incomplete' or phase=='stalled' then
		local prior=row.failure
		if type(prior)~='table' or prior.session~=session or GetTime()-(tonumber(prior.tick) or -4)>3 then
			row.failure={session=session,tick=GetTime(),at=time(),version=version,expected=row.expected,
				observed=row.observed,phase=phase,detail=row.detail,before=history(12),operation=row.operation,omitted=row.omitted,restriction=row.restricted}
		end
	end
end
function CPAPI.JournalCheckpoint(...) guard(checkpoint,...) end
function CPAPI.JournalSettings(fresh,character,ready)
	guard(function()
		audit.settings={fresh=fresh,kind=character and 'character' or 'account',ready=ready}
		checkpoint('settingsLoad',ready and 'observed' or 'incomplete',fresh,ready,audit.settings.kind)
	end)
end
-- Only read existing owners on their own transitions. Do not retain widget references.
function CPAPI.JournalReadback(kind,widget,value,other)
	return guard(function()
		if not widget or kind~='settingsScope' and not journal or widget.IsForbidden and widget:IsForbidden() then return end
		if kind=='settingsScope' then
			local account=type(ConsolePortSettings)=='table'
			local character=type(ConsolePortCharacterSettings)=='table'
			local ok=account and character==value
			audit.scope={account=account,character=character,expected=value,marker=scalar(ConsolePortVRDefaultsVersion)}
			if journal then
				journal.settingsScope=audit.scope
				checkpoint(kind,ok and 'observed' or 'mismatch',value,character,audit.scope.marker)
			end
		elseif kind=='importFocus' then
			local focused=read(widget.HasFocus,widget)
			checkpoint(kind,focused and 'observed' or 'unverified',true,focused,'prompt only')
		elseif kind=='settingsPanel' then
			local shown=read(widget.IsShown,widget)
			local match=shown and value==other
			checkpoint(kind,match and 'confirmed' or shown==nil and 'unverified' or 'mismatch',value,other,shown)
		elseif kind=='tabRelease' then
			local owner=read(widget.HasOwner,widget,value)
			checkpoint(kind,owner==nil and 'unverified' or owner and 'mismatch' or 'restored',false,owner,other)
		elseif kind=='fxPlan' then
			local mask,n=0,0
			for i=3,5 do
				local fx=widget[i]
				if fx and fx.style and fx.animation and fx.variant then
					n=n+1
					if fx.id then mask=mask+2^(i-3) end
				end
			end
			checkpoint(kind,n==3 and 'observed' or 'incomplete',3,n,'native role mask '..mask)
			checkpoint('fxFamily','observed',value,other,'family/species')
		elseif kind=='effectEnd' then
			local active,missing=0,false
			for _,pt in ipairs(widget) do
				local shown=read(pt.IsShown,pt)
				if shown then active=active+1 elseif shown==nil then missing=true end
			end
			checkpoint(kind,active>0 and 'incomplete' or missing and 'unverified' or 'observed',0,active,value)
		elseif kind=='lootLabel' then
			-- Never retain the item label. A long label can exceed scalar's cap.
			if not widget.GetText then checkpoint(kind,'unverified',not not value,nil,'no text accessor');return end
			local ok,label=pcall(widget.GetText,widget)
			local visible=ok and not (issecretvalue and issecretvalue(label)) and type(label)=='string'
			local found=visible and label:find('[New ',1,true)~=nil
			local expected=not not value
			checkpoint(kind,not visible and 'unverified' or found==expected and 'observed' or 'mismatch',expected,found,'collection suffix')
		elseif kind=='upgradeBefore' then
			return read(widget.NumLines,widget)
		elseif kind=='upgradeLine' then
			local count=read(widget.NumLines,widget)
			local enough=type(value)=='number' and type(count)=='number'
			checkpoint(kind,not enough and 'unverified' or count>value and 'observed' or 'incomplete',value,count,'visible tooltip lines')
		elseif kind=='adventureTabs' then
			local selected=widget[other]
			local match=#widget==2 and widget[1].label=='Adventure' and widget[2].label=='Bank' and selected and selected.label==value
			checkpoint(kind,match and 'observed' or 'mismatch',2,#widget,other)
		elseif kind=='zoomPath' then
			local m=widget
			local left=m.direction*(m.target-value)
			local ahead=math.max(0,m.sent-m.direction*(value-m.start))
			local budget=math.abs(m.target-m.start)-m.sent
			local reason=other and (ahead>=.65 and 'cap' or .65-ahead<.05 and 'step floor' or 'progress timeout')
				or left<=.035 and 'within tolerance' or 'budget submitted'
			journal.zoomPath={session=session,time=time(),start=m.start,target=m.target,actual=value,sent=m.sent,
				budget=budget,ahead=ahead,idle=m.elapsed-m.lastProgress,elapsed=m.elapsed,queued=not not m.queuedOrigin,reason=reason}
			if other then journal.lastStalledZoom=journal.zoomPath end
		elseif kind=='hintRelease' then
			local bar=widget.HintBar
			if not bar or not bar.GetActiveHintForKey then
				checkpoint(kind,'unverified',false,nil,'no active hint lookup')
				return
			end
			local active=not not bar:GetActiveHintForKey(value)
			checkpoint(kind,active and 'mismatch' or 'observed',false,active,'active hint')
		elseif kind=='bindingHeader' then
			local header=widget.Headers and widget.Headers[value]
			local matches=header==other and widget:GetCategoryName(header)==other
			checkpoint(kind,matches and 'observed' or 'mismatch',true,matches,'primary')
		elseif kind=='chargeSkin' then
			local ok,fn=pcall(widget.GetScript,widget,'OnCooldownDone')
			local readable=ok and not (issecretvalue and issecretvalue(fn))
			local attached=readable and fn==value
			local expected=other=='attach'
			checkpoint(kind,not readable and 'unverified' or attached==expected and 'observed' or 'mismatch',expected,attached,other)
		elseif kind=='mapFloor' then
			local id=read(widget.GetMapID,widget)
			local visible=read(widget.IsVisible,widget)
			checkpoint(kind,id==value and visible and 'confirmed' or 'unverified',value,id,visible)
		elseif kind=='mapZoom' then
			local scale=read(widget.GetCanvasScale,widget)
			checkpoint(kind,type(scale)=='number' and math.abs(scale-value)<.001 and 'observed' or 'unverified',value,scale,other)
		elseif kind=='dropdown' then
			local open=read(widget.IsMenuOpen,widget)
			value=scalar(value)
			checkpoint('dropdown',open==value and open~=nil and 'observed' or 'unverified',value,open,other)
		elseif kind=='selection' then
			-- Never execute an arbitrary menu selection predicate. A check mark is
			-- presentation evidence only, even when it follows the dispatched press.
			local mark=read(widget.GetChecked,widget)
			checkpoint('menuChoice',mark==nil and 'unverified' or 'observed','checked state',mark,other)
		elseif kind=='targetPlate' then
			local visible=read(widget.IsShown,widget)
			local expected=value~=false
			checkpoint(kind,visible==nil and 'unverified' or visible==expected and 'observed' or 'mismatch',expected,visible,'unit frame')
		elseif kind=='ringOpen' or kind=='ringIndex' then
			local size=read(widget.GetAttribute,widget,'size')
			local index=scalar(value)
			local observable=type(index)=='number' and type(size)=='number'
			local match=observable and index>=1 and index<=size
			checkpoint(kind,match and 'observed' or observable and 'mismatch' or 'unverified',size,index,
				read(widget.GetAttribute,widget,'state')=='Smart' and 'Smart' or 'secondary')
		elseif kind=='raidOwner' then
			local active=read(widget.IsEventRegistered,widget,'UNIT_HEALTH')
			checkpoint(kind,active==nil and 'unverified' or active==value and 'observed' or 'mismatch',value,active,'health listener')
		elseif kind=='quickPool' or kind=='quickRelease' then
			local n=read(widget.GetNumActive,widget)
			checkpoint(kind,n==nil and 'unverified' or n==value and 'observed' or 'mismatch',value,n,'active buttons')
		elseif kind=='talkingHead' then
			local alpha=read(widget.GetAlpha,widget)
			value=scalar(value)
			local phase=not value or not alpha
			checkpoint(kind,phase and 'unverified' or math.abs(value-alpha)>.002 and 'mismatch'
				or other and 'restored' or 'observed',value,alpha,other and 'restore' or 'suppress')
		elseif kind=='bindingRelease' then
			local key=read(widget.GetAttribute,widget,"id")
			if type(key)~='string' then return end
			local owner=read(GetBindingAction,key,true)
			local normal=read(GetBindingAction,key,false)
			local name=read(widget.GetName,widget)
			local stale=name and owner and owner~=normal and owner:sub(1,#name+7)=='CLICK '..name..':'
			checkpoint(kind,owner and normal and owner==normal and 'restored' or stale and 'mismatch' or 'unverified',
				'owner released',owner and normal and owner==normal,stale and 'widget still resolves' or 'alternate owners possible')
		end
	end)
end
local function id()
	journal.serial=journal.serial+1
	return session..'-'..journal.serial
end
local function releaseCapture()
	for _,name in ipairs({'GLOBAL_MOUSE_DOWN','GLOBAL_MOUSE_UP'}) do
		if not pcall(eventFrame.UnregisterEvent,eventFrame,name) then audit.bump('cleanupErrors');CPAPI.JournalInternalFailure('capture listener cleanup') end
	end
	local t=timer;timer=nil
	if t and not pcall(t.Cancel,t) then audit.bump('cleanupErrors');CPAPI.JournalInternalFailure('capture timer cleanup') end
end
local function finish(reason)
	if not active then return end
	active.reason=reason
	active.ended=time();active.endTick=math.min(GetTime(),deadline)
	active.final=safeState()
	active=nil
	releaseCapture()
	if badge then
		badge:SetText(reason=='complete' and 'Saved' or '')
		if reason=='complete' then finishedTimer=C_Timer.NewTimer(2,function()
			finishedTimer=nil
			if not active then guard(badge.SetText,badge,'') end
		end) end
	end
end
local function correlate(row)
	if not active then return end
	row.repro=active.id
	local ids=active.findings
	if ids[#ids]~=row.id then
		if #ids<80 then ids[#ids+1]=row.id
		else active.omittedFindings=(active.omittedFindings or 0)+1;audit.bump('omittedLinks') end
	end
end
local function importance(r)
	if r.priority==3 or r.severity=='critical' or r.severity=='error' or r.confidence=='confirmed failure'
		or r.code=='ADDON_ACTION_BLOCKED' or r.code=='ADDON_ACTION_FORBIDDEN' or r.code=='OBSERVER_PARTIAL' then return 3 end
	return r.severity=='information' and 1 or 2
end
local function room(rows,priority,reason)
	local evict,weight,oldest
	for i,r in ipairs(rows) do
		local rank,stamp=importance(r),tonumber(r.last) or 0
		if not evict or rank<weight or rank==weight and stamp<oldest then evict,weight,oldest=i,rank,stamp end
	end
	if priority<weight then
		audit.bump('droppedNoncritical');journal.droppedOther=(tonumber(journal.droppedOther) or 0)+1
		audit.loss('record',reason,'more urgent evidence retained')
		return false
	end
	local old=table.remove(rows,evict)
	pending[old.id]=nil
	audit.loss('record',old,'pressure')
	if weight==3 then
		journal.rotatedCritical=(tonumber(journal.rotatedCritical) or 0)+1
		local log=journal.criticalRotation or {};journal.criticalRotation=log
		if #log>=32 then table.remove(log,1);audit.bump('expiredCriticalSummaries') end
		log[#log+1]={id=old.id,code=old.code,source=old.source,count=old.count,last=old.last}
	end
	audit.bump('rotated')
	return true
end
local function report(sub,code,expected,actual,confidence,source,severity,detail,path)
	if not journal then return end
	local fields={}
	local origin,rawCode,rawSource,rawDetail,rawExpected=sub,code,source,detail,expected
	sub,code,source=scalar(sub,fields,'subsystem'),scalar(code,fields,'code'),scalar(source,fields,'source')
	confidence,severity,detail=scalar(confidence,fields,'confidence'),scalar(severity,fields,'severity'),scalar(detail,fields,'detail',type(path)=='string' and 2048 or 256)
	expected,actual,path=scalar(expected,fields,'expected',256),scalar(actual,fields,'observed',256),scalar(path,fields,'path')
	if type(sub)~='string' or type(code)~='string' then audit.bump('invalid');CPAPI.JournalInternalFailure('invalid finding');return end
	local signature=part(origin)..part(rawCode)..part(source and rawSource)..part(detail and rawDetail)
		..part(expected and rawExpected)..part(confidence)..part(severity)..part(path)
	if #signature>160 then signature=digest(signature) end
	local now=GetTime()
	if active and now>=deadline then finish('complete') end
	local rows=journal.records
	local row
	for i=#rows,1,-1 do
		local r=rows[i]
		if r.signature==signature and r.version==version and r.build==build and r.subsystem==sub and r.code==code then row=r;break end
	end
	local brief
	if row then
		audit.bump('duplicates')
		row.count=(tonumber(row.count) or 0)+1;row.last=time();row.lastSession=session;row.update=id()
		brief=row.sampleSession==session and now-(row.sampleAt or 0)<5 and actual==row.lastObserved
	else
		row={id=id(),first=time(),last=time(),firstSession=session,lastSession=session,count=1,version=version,
			build=build,client=CPAPI.IsCamelotVersion and 'Forever' or 'Retail',subsystem=sub,code=code,
			source=source,severity=severity or 'warning',confidence=confidence,expected=expected,detail=detail,
			path=path,signature=signature,omitted=fields.omitted,partial=fields.partial,restricted=fields.restricted}
		row.priority=importance(row)
		if #rows>=80 and not room(rows,row.priority,row) then return end
		row.update=row.id;rows[#rows+1]=row
	end
	local operation
	if audit and sub~='finder' and sub~='mana' then
		operation=audit.transition('issue.'..sub,confidence=='confirmed failure' and 'failed' or 'anomaly',code,expected,actual,signature,row.priority==3,fields)
	end
	row.lastOperation,row.lastObserved=operation,actual
	correlate(row)
	if brief then return end
	local sample={operation=operation,state=safeState(),before=history(32),after={},observed=actual,session=session,time=time(),
		omitted=fields.omitted,restricted=fields.restricted,invalid=fields.invalid}
	-- Link nearby evidence in this session without assigning causality.
	for i=#rows,1,-1 do
		local prior=rows[i]
		if prior~=row and prior.sampleSession==session and now-(prior.sampleAt or 0)<=2 then
			sample.related=sample.related or {};sample.related[#sample.related+1]=prior.id
			if #sample.related==4 then break end
		end
	end
	row.firstSample=row.firstSample or sample; row.latest=sample
	row.sampleAt=now;row.sampleSession=session
	-- Each record can collect follow-up even when several distinct failures coincide.
	pending[row.id]={sample=sample,untilTime=now+3}
	return sample
end
local function note(sub,op,value,extra)
	if not journal then return end
	local now=GetTime()
	if active and now>=deadline then finish('complete') end
	sub,op=scalar(sub),scalar(op)
	if type(sub)~='string' or type(op)~='string' then audit.bump('invalid');return end
	if head==500 and audit then audit.bump('historyWraps') end
	head=head%500+1;used=math.min(500,used+1)
	local e=ring[head] or {};ring[head]=e
	sequence=sequence+1
	e.omitted,e.restricted,e.invalid,e.partial,e.unsupported=nil,nil,nil,nil,nil
	e[1],e[2],e[3],e[4],e[5],e[6]=now,sub,op,scalar(value,e,'value',sub=='smartRing' and 256 or 96),scalar(extra,e,'extra'),sequence
	e[7]=e.omitted or e.restricted and 'restricted' or e.invalid or e.unsupported
	if active then
		if #active.events<500 then active.events[#active.events+1]={unpack(e,1,7)} else active.dropped=(active.dropped or 0)+1;audit.bump('captureOverflow') end
	end
	for k,p in pairs(pending) do
		if now>p.untilTime or #p.sample.after>=12 then pending[k]=nil
		else p.sample.after[#p.sample.after+1]={unpack(e,1,7)} end
	end
end
-- Sparse LED transition history. Native writes have no physical acknowledgement.
local function ledDelivery(stage,color,detail)
 if not journal then return end
 local rows=journal.ledDelivery
 if type(rows)~='table' then rows={};journal.ledDelivery=rows end
 if #rows>=96 then table.remove(rows,1) end
 local d=CPAPI.FeedbackDevices
 local row={session=session,version=version,time=time(),at=GetTime(),stage=stage,
  afk=read(UnitIsAFK,'player'),mounted=read(IsMounted),primary=d and d.first,partner=d and d.second,
  selected=read(GetCVar,'GamePadSingleActiveID'),active=read(C_GamePad.GetActiveDeviceID),
  detail=scalar(detail)}
 if stage=='primary transition write' then
	 row.faction=read(UnitFactionGroup,'player');row.stealthed=read(IsStealthed)
	 row.combat=read(InCombatLockdown);row.resting=read(IsResting)
 end
 if color then
  row.r,row.g,row.b=scalar(color.r),scalar(color.g),scalar(color.b)
  -- This is a snapshot of the client's active output, never a device acknowledgement.
  if (stage=='primary transition write' or stage=='partner write returned') and C_GamePad.GetLedColor then
   local ok,current=pcall(C_GamePad.GetLedColor)
   if ok and not (issecretvalue and issecretvalue(current)) and type(current)=='table' then
    row.outputR,row.outputG,row.outputB=scalar(current.r),scalar(current.g),scalar(current.b)
   end
   if type(row.outputR)=='number' and type(row.outputG)=='number' and type(row.outputB)=='number'
    and type(row.r)=='number' and type(row.g)=='number' and type(row.b)=='number' then
    local delta=math.max(math.abs(row.r-row.outputR),math.abs(row.g-row.outputG),math.abs(row.b-row.outputB))
    row.readback=delta<=1/255 and 'client color matched' or 'client color differs'
   else row.readback='unverified' end
  end
 end
 if stage=='primary transition write' then
		local prior=journal.lastPrimarySession==session and journal.lastPrimaryPattern
		if detail=='low mana' or prior=='low mana' then
			checkpoint(detail=='low mana' and 'manaOutput' or 'manaExitOutput',
				row.readback=='client color differs' and 'mismatch' or 'physical unverified',detail,row.readback,'client readback only')
		end
		journal.lastPrimaryPattern,journal.lastPrimarySession=scalar(detail),session
	end
 rows[#rows+1]=row
end
function CPAPI.JournalLedDelivery(...) guard(ledDelivery,...) end
function CPAPI.JournalEvent(...) guard(note,...) end
-- Fixed counters only. No draft, prediction, channel recipient or character identifier.
local commStages={['controller submit requested']=true,['dictionary initialized']=true,['public submission attempted']=true,
	['submission unverified']=true,['own message observed']=true,['chat action denied']=true,
	['keyboard focus acquired']=true,['keyboard focus released']=true,['prediction inserted']=true,
	['phrase inserted']=true,['channel selected']=true,['ring context prepared']=true,['local learning reset']=true}
function CPAPI.JournalCommunication(stage)
	if not journal or issecretvalue and issecretvalue(stage) or not commStages[stage] then return end
	local counts=journal.communication
	if type(counts)~='table' or counts.session~=session then counts={session=session};journal.communication=counts end
	counts[stage]=math.min(65535,(tonumber(counts[stage]) or 0)+1)
end
function CPAPI.JournalState(sub,key,value)
	guard(function()
		value=scalar(value)
		if type(key)~='string' or #key>96 then audit.bump('invalid');return end
		if latest[key]~=value then
			latest[key]=value;note(sub,key,value)
			if journal and sub=='camera' and key=='profile' then
				local prior=journal.lastStalledZoom
				if prior and prior.session==session and not prior.settledAt and not prior.superseded then prior.superseded=time() end
			end
			if journal and key=='restoreNativeStage' then
				journal.lastRestore={stage=value,time=time(),session=session,version=version}
			end
			if journal and (key=='assignedPrimary' or key=='assignedCompanion' or key=='temporaryPrimary' or key=='nativeAssistantAvailable') then
				local rows=journal.assignmentHistory or {};journal.assignmentHistory=rows
				if #rows>=24 then table.remove(rows,1) end
				rows[#rows+1]={session=session,time=time(),version=version,key=key,value=value}
			end
		end
	end)
end
function CPAPI.JournalFinding(...) return guard(report,...) end
-- Observe only while a controller pointer is over an ability or a click awaits an outcome.
-- Global mouse events report dispatch, not which device sent the click.
local abilityFrame,abilityFocus,abilityRow,abilityTimer
local castEvents={"UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED"}
local function finishAbility()
	if abilityTimer then abilityTimer:Cancel();abilityTimer=nil end
	if abilityRow and abilityRow.controllerDown and not abilityRow.mouseDown then abilityRow.outcome='native mouse dispatch unobserved' end
	abilityRow=nil
	if abilityFrame then
		for _,name in ipairs(castEvents) do
			if abilityFrame:IsEventRegistered(name) then abilityFrame:UnregisterEvent(name) end
		end
		if not abilityFocus then abilityFrame:UnregisterEvent('GLOBAL_MOUSE_DOWN') end
	end
end
local function observeAbility(stage,side,chord)
	local node=abilityFocus
	if not node or node:IsForbidden() or not journal then return end
	local hit
	for _,f in ipairs(GetMouseFoci()) do
		if f:IsForbidden() then return end
		local clickable=CPAPI.MouseFocusClickable(f)
		if clickable==nil then return end
		if clickable then hit=f;break end
	end
	if hit~=node then return end
	local now=GetTime()
	local row=abilityRow
	if not row or row.side~=side or row[stage] or now-row.at>.15 then
		finishAbility()
		local rows=journal.abilityClicks or {};journal.abilityClicks=rows
		if #rows>=24 then table.remove(rows,1) end
		local spell=read(node.GetAttribute,node,'spell') or scalar(node.spellID)
		local slot=read(node.GetAttribute,node,'action') or scalar(node.action)
		if type(slot)=='number' and GetActionInfo then
			local kind,id=GetActionInfo(slot)
			if scalar(kind)=='spell' then spell=scalar(id) end
		end
		local parent=node:GetParent()
		if not spell and parent and (parent==StanceBar or parent==StanceBarFrame or parent==ShapeshiftBarFrame)
			and GetShapeshiftFormInfo then
			local index=read(node.GetID,node)
			if index and index>0 then spell=scalar(select(4,GetShapeshiftFormInfo(index))) end
		end
		row={at=now,time=time(),version=version,session=session,side=side,focus=read(node.GetName,node) or 'unnamed',
			slot=slot,spell=type(spell)=='number' and spell or nil,combat=read(InCombatLockdown),
			enabled=read(node.IsEnabled,node),outcome='unverified'}
		rows[#rows+1]=row;abilityRow=row
		if row.spell then
			for _,name in ipairs(castEvents) do
				if CPAPI.IsEventValid(name) then abilityFrame:RegisterUnitEvent(name,'player','pet') end
			end
		end
		abilityTimer=C_Timer.NewTimer(5,finishAbility)
	end
	row[stage]=true
	if chord then
		row.chord=chord
		row.nativeButton=read(GetCVar,side=='LeftButton' and 'GamePadCursorLeftClick' or 'GamePadCursorRightClick')
		row.nativeSlotMatches=row.nativeButton==chord:match('(PAD[%u%d]+)$')
	end
end
local function abilityEvent(_,event,a,b,c)
	if event=='GLOBAL_MOUSE_DOWN' then
		if a=='LeftButton' or a=='RightButton' then observeAbility('mouseDown',a) end
	elseif abilityRow and abilityRow.mouseDown and abilityRow.spell and scalar(c)==abilityRow.spell then
		if event=='UNIT_SPELLCAST_START' then abilityRow.castStarted=true
		elseif event=='UNIT_SPELLCAST_SUCCEEDED' then abilityRow.outcome='matching spell succeeded';finishAbility()
		elseif event=='UNIT_SPELLCAST_INTERRUPTED' or event=='UNIT_SPELLCAST_FAILED' then
			abilityRow.outcome=event=='UNIT_SPELLCAST_FAILED' and 'matching spell failed' or 'matching spell interrupted'
			finishAbility()
		end
	end
end
local function abilityFocusChanged(node)
	if abilityFocus==node then return end
	if node and abilityRow then finishAbility() end
	abilityFocus=node
	if not node then
		if abilityFrame then abilityFrame:UnregisterEvent('GLOBAL_MOUSE_DOWN') end
		return
	end
	if not abilityFrame then
		abilityFrame=CreateFrame('Frame')
		abilityFrame:SetScript('OnEvent',function(...) guard(abilityEvent,...) end)
	end
	if CPAPI.IsEventValid('GLOBAL_MOUSE_DOWN') then abilityFrame:RegisterEvent('GLOBAL_MOUSE_DOWN') end
end
function CPAPI.JournalAbilityFocus(node) guard(abilityFocusChanged,node) end
function CPAPI.JournalAbilityPress(side,chord)
	if abilityFocus then guard(observeAbility,'controllerDown',side,chord) end
end

function CPAPI.JournalRecording() return active~=nil and GetTime()<deadline end
-- Keep one recent input in memory. Resolve details only when WoW denies the action.
local lastChord,lastPress
local function deniedContext(subsystem)
	local cursor=diagnosticDB and diagnosticDB.Cursor
	local grid=cursor and cursor:GetCurrentNode()
	local hits=GetMouseFoci and GetMouseFoci()
	local pointer=hits and hits[1]
	local context={outcome='denied by client',cursorVisible=cursor and read(cursor.IsShown,cursor),
		pointerMode=read(IsGamePadCursorControlEnabled),route=cursor and scalar(cursor.pointerRoute)}
	if subsystem=='pvp queue' then
		local button=HonorFrame and HonorFrame.QueueButton
		context.mode=HonorFrame and scalar(HonorFrame.type)
		context.combat=read(InCombatLockdown)
		context.queueEnabled=button and read(button.IsEnabled,button)
	end
	if lastPress and GetTime()-lastPress<=1 then
		context.recentChord=lastChord
		context.effectiveBinding=read(GetBindingAction,lastChord,true)
		local widgets=diagnosticDB and diagnosticDB.Input and diagnosticDB.Input.Widgets
		local widget=widgets and widgets[lastChord]
		local winner=widget and widget.activeOverride
		if winner and cursor and winner.owner==cursor then
			context.focusBindingTarget=scalar(winner.target)
			context.focusBindingButton=scalar(winner.button)
			local attrs=winner.attributes
			if attrs then
				context.focusBindingAction=scalar(attrs[CPAPI.ActionTypeRelease])
				context.secureItemSlot=scalar(attrs.item)
			end
		end
	end
	local function describe(node)
		if not node or node:IsForbidden() then return end
		local data={name=read(node.GetName,node),kind=read(node.GetObjectType,node)}
		if subsystem=='inventory' and node.GetSlotAndBagID then
			local ok,slot,bag=pcall(node.GetSlotAndBagID,node)
			slot,bag=scalar(slot),scalar(bag)
			if ok and type(slot)=='number' and type(bag)=='number' then
				data.bag,data.slot=bag,slot
				data.item=read(C_Container and C_Container.GetContainerItemID,bag,slot)
				if data.item and C_Item then
					data.spell=read(C_Item.GetItemSpell,data.item)
					if C_Item.GetItemInfoInstant then
						data.class=scalar(select(6,C_Item.GetItemInfoInstant(data.item)))
					end
				end
			end
		end
		return data
	end
	context.grid,context.pointer=describe(grid),describe(pointer)
	local panels={}
	for _,name in ipairs({'MerchantFrame','BankFrame','GuildBankFrame','MailFrame','TradeFrame','AuctionHouseFrame','ItemSocketingFrame','TransmogFrame'}) do
		local panel=_G[name]
		if panel and read(panel.IsVisible,panel) then panels[#panels+1]=name end
	end
	context.panels=panels
	if subsystem=='transmog' then
		local popup=TransmogFrame and TransmogFrame.OutfitPopup
		local box=popup and popup.BorderBox
		if box then
			if CPAPI.GetOutfitKeyboardEditStage then context.controllerEdit=read(CPAPI.GetOutfitKeyboardEditStage,popup) end
			context.mode=scalar(popup.mode)
			context.dialogVisible=read(popup.IsVisible,popup)
			context.nameFocused=GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()==box.IconSelectorEditBox
			context.okayEnabled=box.OkayButton and read(box.OkayButton.IsEnabled,box.OkayButton)
		end
	end
	return context
end
function CPAPI.ObserveOutfitRecovery(cursor)
	RunNextFrame(function()
		guard(function()
			local node=cursor:GetCurrentNode()
			local visible=read(cursor.IsShown,cursor)
			local focused=node and not node:IsForbidden() and read(node.IsVisible,node)
			note('transmog','post-denial cursor visible/focus visible',visible,focused)
		end)
	end)
end
function CPAPI.JournalDeniedContext(subsystem) return guard(deniedContext,subsystem) end
local heldFrame,heldTimer,heldRow,heldStarted
local function finishHeld()
	if heldTimer then heldTimer:Cancel();heldTimer=nil end
	if heldFrame then heldFrame:UnregisterAllEvents() end
	heldRow,heldStarted=nil,nil
end
-- Correlate observed Square edges with native map visibility; a binding read is not a cast.
local square,mapOpen
local function binding(chord) return read(GetBindingAction,chord,true) end
local function squareEdge(button,chord,up)
	if button~='PAD3' then return end
	if up then
		if square then
			if square.map then square.map.releaseBinding=binding(square.chord);square.map.releasePhase=mapOpen and 'map open' or 'map closed' end
			square=nil
		end
	else
		square={chord=chord,downBinding=binding(chord),downAt=GetTime()}
	end
end
local function squareState()
	local gamepad=diagnosticDB and diagnosticDB.Gamepad
	local pad=C_GamePad
	if not gamepad or not gamepad.GetState or not pad or not pad.ButtonBindingToIndex then return end
	local state=gamepad:GetState()
	local index=pad.ButtonBindingToIndex('PAD3')
	if state and state.buttons and index and index>=0 then return scalar(state.buttons[index+1]) end
end
function CPAPI.JournalMapInputSnapshot()
	-- Blizzard may reject pin setup before our map OnShow hook runs.
	local chord=square and square.chord or read(CPAPI.CreateKeyChord,'PAD3') or 'PAD3'
	return {mapped=squareState(),chord=chord,effective=binding(chord),downBinding=square and square.downBinding,
		downEdgeObserved=square~=nil and square.downAt~=nil}
end
local function mapTransition(open)
	mapOpen=open
	if not journal then return end
	local row=journal.heldMap
	if open then
		local down=squareState()
		if not square then
			if down~=true then return end
			square={chord=read(CPAPI.CreateKeyChord,'PAD3') or 'PAD3'}
		end
		row={session=session,version=version,time=time(),chord=square.chord,downBinding=square.downBinding,
			mappedAtOpen=down,downAge=square.downAt and GetTime()-square.downAt,openBinding=binding(square.chord),combat=read(InCombatLockdown),
			releasePhase='release not observed'}
		journal.heldMap=row;square.map=row
		if down==false then row.releasePhase='up state observed without release edge';square=nil end
	elseif row and row.session==session and not row.closed then
		row.closed=true
		RunNextFrame(function()
			row.mappedAfterClose=squareState()
			row.closeBinding=binding(row.chord)
			row.restoration=row.mappedAtOpen~=false and row.closeBinding and row.downBinding and (row.closeBinding==row.downBinding and 'binding restored' or 'different binding observed') or 'unverified'
		end)
	end
end
if EventUtil and EventUtil.ContinueOnAddOnLoaded then
	EventUtil.ContinueOnAddOnLoaded('Blizzard_WorldMap',function()
		local map=WorldMapFrame
		if map then
			map:HookScript('OnShow',function() guard(mapTransition,true) end)
			map:HookScript('OnHide',function() guard(mapTransition,false) end)
		end
	end)
end
local function observeHeld(button,chord,up)
	if up then
		if heldRow and heldRow.button==button and not heldRow.released then heldRow.released=true;heldRow.releaseMs=math.floor((GetTime()-heldStarted)*1000+.5) end
		return
	end
	local command=read(GetBindingAction,chord,true)
	if not command or not CPAPI.NativeHeldSlots[command] then return end
	local slot=diagnosticDB.Actionbar.Binding[command]
	if not slot or not GetActionInfo then return end
	local kind,spell=GetActionInfo(slot)
	spell=scalar(spell)
	if scalar(kind)~='spell' or type(spell)~='number' then return end
	finishHeld()
	local rows=journal.heldCasts or {};journal.heldCasts=rows
	if #rows>=24 then table.remove(rows,1) end
	heldRow={session=session,version=version,time=time(),button=button,chord=chord,slot=slot,spell=spell,outcome='no matching cast observed'}
	rows[#rows+1]=heldRow
	heldStarted=GetTime()
	heldRow.queueWindowMs=read(GetCVar,'SpellQueueWindow')
	if GetNetStats then local _,_,_,world=GetNetStats();heldRow.worldLatencyMs=scalar(world) end
	if C_Spell and C_Spell.GetSpellCooldown then
		local function remaining(id)
			local ok,cd=pcall(C_Spell.GetSpellCooldown,id)
			if not ok or issecretvalue and issecretvalue(cd) or type(cd)~='table' then return end
			local start,duration,rate=scalar(cd.startTime),scalar(cd.duration),scalar(cd.modRate)
			if type(start)=='number' and type(duration)=='number' and type(rate)=='number' and rate>0 then
				return math.max(0,math.floor((start+duration/rate-heldStarted)*1000+.5))
			end
		end
		heldRow.gcdMs=remaining(61304)
		heldRow.spellCooldownMs=remaining(spell)
	end
	if not heldFrame then
		heldFrame=CreateFrame('Frame')
		heldFrame:SetScript('OnEvent',function(_,event,unit,_,id)
			if heldRow and unit=='player' and scalar(id)==heldRow.spell then
				local elapsed=math.floor((GetTime()-heldStarted)*1000+.5)
				heldRow.lastCastMs=elapsed
				heldRow.lastCastPhase=heldRow.released and 'after release' or 'while held'
				if event=='UNIT_SPELLCAST_SUCCEEDED' then
					heldRow.firstSuccessMs=heldRow.firstSuccessMs or elapsed
					heldRow.successCount=(heldRow.successCount or 0)+1
					heldRow.outcome='matching player cast succeeded'
				elseif event=='UNIT_SPELLCAST_INTERRUPTED' then heldRow.outcome='matching player cast interrupted'
				else heldRow.outcome='matching player cast failed' end
			end
		end)
	end
	heldFrame:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED','player')
	heldFrame:RegisterUnitEvent('UNIT_SPELLCAST_FAILED','player')
	if CPAPI.IsEventValid('UNIT_SPELLCAST_INTERRUPTED') then heldFrame:RegisterUnitEvent('UNIT_SPELLCAST_INTERRUPTED','player') end
	heldTimer=C_Timer.NewTimer(5,finishHeld)
end
-- Native world interaction has no per-press completion token. Keep timestamped
-- observations separately so event order and unrelated mouse input stay visible.
local interactKind, lastWorldPress, lastEntrance, lastRightDown
local function worldContext(row)
	local hits=GetMouseFoci and GetMouseFoci()
	local hit=hits and hits[1] or GetMouseFocus and GetMouseFocus()
	row.focus=hit and not hit:IsForbidden() and (read(hit.GetName,hit) or read(hit.GetObjectType,hit)) or nil
	row.facing=read(GetPlayerFacing)
	if UnitPosition then
		local x,y,_,instance=UnitPosition('player')
		row.playerX=scalar(x);row.playerY=scalar(y);row.instance=scalar(instance)
	end
	if GetCursorPosition then
		local x,y=GetCursorPosition()
		row.cursorX=scalar(x);row.cursorY=scalar(y)
	end
	row.pointer=read(IsGamePadCursorControlEnabled)
	row.mouseover=read(UnitExists,'mouseover')
	row.softUnit=read(UnitExists,'softinteract')
	row.softKind=interactKind
end
local recentRight
function CPAPI.JournalWorldRightDown()
	lastRightDown=GetTime()
	-- Sample the comparison click only during a capture or near an Interact attempt.
	recentRight=nil
	if journal and (active or lastWorldPress and lastRightDown-lastWorldPress<=5) then
		guard(function()
			local sample={at=lastRightDown}
			worldContext(sample)
			recentRight=sample
		end)
	end
end
local function worldRow(observation)
	local rows=journal.worldInteractions
	if not rows then rows={};journal.worldInteractions=rows end
	if #rows>=48 then table.remove(rows,1) end
	local row={session=session,version=version,build=build,time=time(),at=GetTime(),
		observation=observation,map=read(C_Map and C_Map.GetBestMapForUnit,'player')}
	rows[#rows+1]=row
	note('world interaction',observation,row.map)
	return row
end
local function observeInteractKey(chord,source)
	if not journal or not chord then return end
	local binding=CPAPI.GetBindingAction
	local assigned=read(binding,chord,false)
	local effective=read(binding,chord,true)
	if assigned~='INTERACTTARGET' and effective~='INTERACTTARGET' then return end
	local row=worldRow('bound key down')
	row.outcome='unverified';row.source=source;row.chord=chord;row.assigned=assigned;row.effective=effective
	worldContext(row)
	row.target=read(UnitExists,'target')
	if row.softUnit then row.inRange=read(CPAPI.GetInteractionRange,'softinteract') end
	row.freelook=read(IsGamePadFreelookEnabled)
	row.combat=read(InCombatLockdown)
	for _,name in ipairs({'SoftTargetInteract','SoftTargetIconInteract','SoftTargetIconGameObject',
		'SoftTargetInteractRange','SoftTargetInteractRangeIsHard','SoftTargetInteractArc','SoftTargetMatchLocked'}) do
		row[name]=read(GetCVar,name)
	end
	lastWorldPress=row.at
end
function CPAPI.JournalInteractKeyboard(key)
	guard(function() observeInteractKey(read(CPAPI.CreateKeyChord,key) or key,'keyboard') end)
end
local function observeWorldEvent(name,a,b)
	if name=='PLAYER_SOFT_INTERACT_CHANGED' then
		local guid=scalar(b)
		interactKind=type(guid)=='string' and guid:match('^(%a+)%-') or nil
	elseif name=='PLAYER_SOFT_TARGET_INTERACTION' then
		local row=worldRow('native soft interaction event')
		row.softKind=interactKind
	elseif name=='PLAYER_INTERACTION_MANAGER_FRAME_SHOW' then
		local kind=scalar(a)
		local tiered=Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.TieredEntrance
		if tiered and kind==tiered then
			local row=worldRow('native tiered entrance interaction opened')
			row.entranceMap=read(C_DelvesUI and C_DelvesUI.GetDelveEntranceMapID)
			row.gamepad=read(IsUsingGamepad)
			if lastRightDown then row.secondsSinceRightDown=row.at-lastRightDown end
			if lastWorldPress then row.secondsSinceBoundPress=row.at-lastWorldPress end
			if recentRight and row.at-recentRight.at<=2 then row.recentRightDown=recentRight end
			lastEntrance=row
			-- The interaction manager can dispatch before the load-on-demand UI is visible.
			C_Timer.After(0,function()
				guard(function()
					local frame=DelvesDifficultyPickerFrame
					row.pickerVisible=frame and read(frame.IsVisible,frame) or false
					if row.pickerVisible and frame.EnterDelveButton then
						row.enterEnabled=read(frame.EnterDelveButton.IsEnabled,frame.EnterDelveButton)
					end
				end)
			end)
		elseif lastWorldPress and GetTime()-lastWorldPress<=2 then
			worldRow('native interaction panel opened').interactionType=kind
		end
	elseif name=='UI_ERROR_MESSAGE' and lastWorldPress and GetTime()-lastWorldPress<=2 then
		worldRow('client error near interact press').errorID=scalar(a)
	elseif name=='PLAYER_ENTERING_WORLD' and lastEntrance then
		if lastEntrance.closedAt and GetTime()-lastEntrance.closedAt>15 then lastEntrance=nil;return end
		local row=worldRow('world entry after entrance interaction')
		row.entranceMap=lastEntrance.entranceMap
		if GetInstanceInfo then
			local _,instanceType,difficulty=GetInstanceInfo()
			row.instanceType=scalar(instanceType);row.difficulty=scalar(difficulty)
		end
		lastEntrance=nil
	elseif name=='PLAYER_INTERACTION_MANAGER_FRAME_HIDE' and lastEntrance and Enum.PlayerInteractionType.TieredEntrance==scalar(a) then
		lastEntrance.closedAt=GetTime()
	end
end
-- Fixed feature and outcome keys supplied by the adventure interfaces.
function CPAPI.JournalAdventure(feature,stage,detail)
	guard(function()
		if not journal then return end
		journal.adventure=journal.adventure or {}
		local row=type(journal.adventure[feature])=='table' and journal.adventure[feature] or {}
		journal.adventure[feature]=row
		row[stage]=math.min((tonumber(row[stage]) or 0)+1,1000000)
		row.omitted,row.partial,row.restricted=nil,nil,nil
		row.version,row.time,row.last,row.detail=version,time(),stage,scalar(detail,row,'detail',feature=='smartRing' and 256 or 96)
		note(feature,stage,row.detail,row.omitted)
		if audit and feature~='finder' and feature~='mana' and feature~='resourceDisplay' and feature~='hud' then
			local phase=stage:match('Mismatch$') and 'mismatch' or stage:match('Unverified$') and 'unverified'
				or stage:match('Requested$') and 'requested' or stage:match('Failed$') and 'failed' or 'observed'
			if feature=='talentPlan' then
				if stage=='purchase requested' then phase='started'
				elseif stage=='commit requested' then phase='requested'
				elseif stage=='rank committed' then phase='confirmed'
				elseif stage=='native exception' or stage=='rollback incomplete' then phase='failed'
				elseif stage=='native restriction' then phase='restricted'
				elseif stage=='suspended' then phase='interrupted'
				elseif stage=='rollback observed' then phase='restored' end
			end
			audit.transition('view.'..feature,phase,stage)
		end
	end)
end
-- Sample observable button state after a recommendation change. Pixels are not observable.
local nextAssistedSample=0
function CPAPI.JournalAssistedVisual(button,spell,usable,mana,oldUsable,oldMana)
	if not journal then return end
	if issecretvalue and (issecretvalue(usable) or issecretvalue(mana) or issecretvalue(oldUsable) or issecretvalue(oldMana)) then
		audit.bump('restricted');return
	end
	local stale=oldUsable~=nil and (oldUsable~=usable or oldMana~=mana)
	if not stale and GetTime()<nextAssistedSample then return end
	nextAssistedSample=GetTime()+2
	guard(function()
		local icon=button.icon
		if not icon then return end
		local expected=read(button.GetTexture,button)
		local actual=read(icon.GetTexture,icon)
		local r,g,b=icon:GetVertexColor()
		if usable==nil then usable=read(button.IsUsable,button) end
		local slot=scalar(button.action)
		local lock=slot and C_LevelLink and read(C_LevelLink.IsActionLocked,slot)
		local grey=scalar(r)==.4 and scalar(g)==.4 and scalar(b)==.4
		local unexpected=grey and usable==true and scalar(button.outOfRange)==false and lock==false
		local previous=journal.assistedVisual
		journal.assistedVisual={version=version,time=time(),spell=scalar(spell),slot=slot,
			usable=scalar(usable),resource=scalar(mana),eventUsable=scalar(oldUsable),eventResource=scalar(oldMana),
			locked=lock,stale=stale,unexpected=unexpected,iconAlpha=read(icon.GetAlpha,icon),
			cooldownVisible=button.cooldown and read(button.cooldown.IsVisible,button.cooldown),
			expected=expected,texture=actual,red=scalar(r),green=scalar(g),blue=scalar(b),
			desaturated=read(icon.IsDesaturated,icon),alpha=read(icon.GetEffectiveAlpha,icon),
			cooldown=button.cooldown and read(button.cooldown.IsShown,button.cooldown),
			outOfRange=scalar(button.outOfRange),outcome='visual appearance unverified'}
		if (stale or unexpected or actual and expected and actual~=expected) and history then
			local cases=journal.rotationCases or {};journal.rotationCases=cases
			if #cases>=12 then table.remove(cases,1) end
			cases[#cases+1]={previous=previous,current=journal.assistedVisual,before=history(6)}
		end
	end)
end
-- At ring focus only. Native usability and texture state do not prove physical appearance.
function CPAPI.JournalToyVisual(button,id)
	guard(function()
		if not journal or not button.icon then return end
		local icon=button.icon
		local r,g,b,a=icon:GetVertexColor()
		journal.toyVisual={version=version,time=time(),item=id,owned=read(PlayerHasToy,id),
			usable=read(C_ToyBox.IsToyUsable,id),baseAlpha=read(icon.GetAlpha,icon),vertexAlpha=scalar(a),
			red=scalar(r),green=scalar(g),blue=scalar(b),desaturated=read(icon.IsDesaturated,icon),
			effectiveAlpha=read(icon.GetEffectiveAlpha,icon),cooldown=button.cooldown and read(button.cooldown.IsShown,button.cooldown),
			outcome='visual appearance unverified'}
	end)
end
-- One outstanding observation. A quantity change is evidence about inventory only.
local bagUseTimer,bagUseFrame,bagUseRow
local function endBagObservation()
	if bagUseTimer then bagUseTimer:Cancel();bagUseTimer=nil end
	if bagUseFrame then bagUseFrame:UnregisterAllEvents() end
	bagUseRow=nil
end
local function observeBagCast(_,event,unit,_,spell)
	if not bagUseRow or not bagUseRow.spell or unit~='player' or scalar(spell)~=bagUseRow.spell then return end
	bagUseRow.cast=event
	if event=='UNIT_SPELLCAST_FAILED' then bagUseRow.outcome='matching cast failed'
	elseif event=='UNIT_SPELLCAST_INTERRUPTED' then bagUseRow.outcome='matching cast interrupted'
	elseif event=='UNIT_SPELLCAST_SUCCEEDED' then bagUseRow.outcome='matching cast succeeded' end
end
function CPAPI.JournalBagUse(address)
	guard(function()
		if not journal or type(scalar(address))~='string' then return end
		local bag,slot=address:match('^(%d+) (%d+)$')
		if not slot then return end
		local id=read(C_Container and C_Container.GetContainerItemID,tonumber(bag),tonumber(slot))
		local count=C_Item and C_Item.GetItemCount or GetItemCount
		local before=id and read(count,id)
		if bagUseRow then
			if bagUseRow.outcome=='unverified' then bagUseRow.outcome='superseded' end
			if audit then audit.transition('bagUse','superseded',bagUseRow.item) end
			note('inventory',bagUseRow.outcome,bagUseRow.item)
			endBagObservation()
		end
		local rows=type(journal.bagUseAttempts)=='table' and journal.bagUseAttempts or {};journal.bagUseAttempts=rows
		if #rows>=16 then table.remove(rows,1) end
		local row={item=id,address=address,session=session,version=version,time=time(),outcome='unverified'}
		row.mapID=read(C_Map and C_Map.GetBestMapForUnit,'player')
		if audit then row.operation=audit.transition('bagUse','requested',id) end
		row.quantityBefore=before
		if GetInstanceInfo then
			local _,kind,difficulty=GetInstanceInfo()
			row.instanceType,row.difficulty=scalar(kind),scalar(difficulty)
		end
		rows[#rows+1]=row;bagUseRow=row
		local spellAPI=C_Item and C_Item.GetItemSpell
		if id and spellAPI then
			local ok,_,spell=pcall(spellAPI,id)
			if ok then row.spell=scalar(spell) end
		end
		if id then row.usable=read(C_Item and C_Item.IsUsableItem,id) end
		if row.spell then
			if not bagUseFrame then bagUseFrame=CreateFrame('Frame');bagUseFrame:SetScript('OnEvent',observeBagCast) end
			for _,name in ipairs(castEvents) do
				if CPAPI.IsEventValid(name) then
					local ok,registered=pcall(bagUseFrame.RegisterUnitEvent,bagUseFrame,name,'player')
					if not ok or registered==false or bagUseFrame.IsEventRegistered and not bagUseFrame:IsEventRegistered(name) then
						row.castCoverage='partial';if audit then audit.missing(name) end
					end
				end
			end
		end
		note('inventory','secure use requested',id,address)
		bagUseTimer=C_Timer.NewTimer(5,function()
			if bagUseRow~=row then return end
			bagUseTimer=nil
			endBagObservation()
			guard(function()
				local after=id and read(count,id)
				row.quantityDecreased=before and after and after<before
				if row.outcome=='unverified' then row.outcome=row.quantityDecreased and 'quantity decreased' or 'outcome unverified' end
				row.quantityAfter=after
				if audit then
					local phase=row.outcome=='matching cast succeeded' and 'confirmed' or row.outcome=='matching cast failed' and 'rejected'
						or row.outcome=='matching cast interrupted' and 'interrupted' or row.quantityDecreased and 'partial' or 'unverified'
					audit.transition('bagUse',phase,id)
				end
				note('inventory',row.outcome,id,address)
			end)
		end)
	end)
end
-- Fixed integration keys, one latest observation per field. Never store widget text.
function CPAPI.JournalInterfaceState(id, field, value)
	guard(function()
		if not journal then return end
		journal.interfaces = journal.interfaces or {}
		value=scalar(value)
		local row = type(journal.interfaces[id])=='table' and journal.interfaces[id] or {}
		journal.interfaces[id] = row
		if row.session ~= session then wipe(row); row.session = session; row.version = version end
		if row[field] == value then return end
		row[field] = value
		note('interface',field,id,value)
		if audit then audit.transition('ui.'..id,'observed',field) end
	end)
end
-- Bounded observations around ordinary panel use and configured clicks. Reading
-- the mapped Pad stick never takes input focus or changes either controller.
local touchTimer, nextWindow, lastPointerPress
local function startPointerWindow(reason)
	if not journal or touchTimer or GetTime()<(nextWindow or 0) then return end
	local pad=C_GamePad
	local gp=diagnosticDB.Gamepad
	if not (pad and pad.GetDeviceMappedState and gp and gp.Index and gp.Index.Stick and GetCursorPosition) then return end
	local index
	for i,name in pairs(gp.Index.Stick.ID) do if name=='Pad' then index=i;break end end
	local device=(CPAPI.GetCompanionControllerIDs and CPAPI.GetCompanionControllerIDs()) or read(pad.GetActiveDeviceID)
	if not index or not device then return end
	nextWindow=GetTime()+8
	local row={version=version,session=session,time=time(),reason=reason,device=device,
		enabled=read(GetCVar,'GamePadTouchCursorEnable'),speed=read(GetCVar,'GamePadTouchCursorSpeed'),
		threshold=read(GetCVar,'GamePadTouchCursorMoveThreshold'),samples=0,padChanges=0,cursorChanges=0}
	local px,py,cx,cy
	local function sample()
		local state=pad.GetDeviceMappedState(device)
		local stick=state and state.sticks and state.sticks[index]
		if not stick then return end
		local x,y=scalar(stick.x),scalar(stick.y)
		local a,b=GetCursorPosition();a,b=scalar(a),scalar(b)
		if type(x)~='number' or type(y)~='number' or type(a)~='number' or type(b)~='number' then return end
		if px and (math.abs(x-px)>.01 or math.abs(y-py)>.01) then row.padChanges=row.padChanges+1 end
		if cx and (cx~=a or cy~=b) then row.cursorChanges=row.cursorChanges+1 end
		px,py,cx,cy=x,y,a,b
		row.samples=row.samples+1
		row.pointer=read(IsGamePadCursorControlEnabled)
		row.freeLook=read(IsGamePadFreelookEnabled)
		row.active=read(pad.GetActiveDeviceID)
		row.selected=read(GetCVar,'GamePadSingleActiveID')
	end
	sample()
	row.initialPointer,row.initialActive=row.pointer,row.active
	local remaining=8
	touchTimer=C_Timer.NewTicker(.2,function()
		guard(sample)
		remaining=remaining-1
		if remaining==0 then
			touchTimer=nil
			journal.lastTouchWindow=row
			if row.padChanges>0 then journal.lastTouchMotion=row end
		end
	end,remaining)
end
function CPAPI.JournalPointerWindow(reason) guard(startPointerWindow,reason) end
local function pointerPress(chord)
	if not journal then return end
	local gp=diagnosticDB.Gamepad
	local mouse=gp and gp.Mouse
	local cursor=diagnosticDB.Cursor
	local keys=(cursor and cursor.hudMouseKeys) or (mouse and mouse.HUDKeys)
	local side=keys and keys[chord]
	if not side then return end
	local rows=journal.pointerPresses or {};journal.pointerPresses=rows
	if #rows>=16 then table.remove(rows,1) end
	local hits=GetMouseFoci and GetMouseFoci()
	local hit=hits and hits[1]
	local row={version=version,session=session,time=time(),at=GetTime(),chord=chord,side=side,
		effective=read(CPAPI.GetBindingAction,chord,true),native=read(GetCVar,mouse.Cvars[side]),
		focus=hit and not hit:IsForbidden() and (read(hit.GetDebugName,hit) or read(hit.GetName,hit)),
		pointer=read(IsGamePadCursorControlEnabled),route=cursor and scalar(cursor.pointerRoute),
		outcome='unverified'}
	rows[#rows+1]=row;lastPointerPress=row
	startPointerWindow('bound click')
end
function CPAPI.JournalPointerMouseDown(button)
	if issecretvalue and issecretvalue(button) then audit.bump('restricted');return end
	if lastPointerPress and GetTime()-lastPointerPress.at<=.4 and
		button==(lastPointerPress.side=='LeftClick' and 'LeftButton' or 'RightButton') then
		lastPointerPress.nearbyMouseDown=true
	end
end
-- Forever 032. Observe ownership at the native form boundaries. Never
-- instrument the protected Search function or write to a Blizzard control.
local listingAt, listingDenied, finderInstalled
local pendingActivities
local function intended(form)
 if type(form.activities)~='table' then return end
 local set={n=0}
 for id,on in pairs(form.activities) do
  if scalar(on)==true then
   if type(scalar(id))~='number' or set.n>=64 then return end
   set[id]=true;set.n=set.n+1
  end
 end
 if set.n>0 then return set end
end
local function matchesListing()
 if not pendingActivities or not C_LFGList.GetActiveEntryInfo then return end
 local ok,entry=pcall(C_LFGList.GetActiveEntryInfo)
 if not ok or issecretvalue and issecretvalue(entry) or type(entry)~='table' then return end
 local ids=entry.activityIDs
 if issecretvalue and issecretvalue(ids) or type(ids)~='table' then return end
 if #ids~=pendingActivities.n then return false end
 local seen={}
 for i=1,#ids do
  local id=scalar(ids[i])
  if type(id)~='number' then return end
  if not pendingActivities[id] or seen[id] then return false end
  seen[id]=true
 end
 return true
end
local function finderStage(stage,source)
 if not journal or not CPAPI.IsCamelotVersion or not CPAPI.JournalFinderFields or not LFGListingFrame then return end
 local form=LFGListingFrame
 local trace=journal.finderTrace
 if not trace or trace.session~=session or trace.version~=version then
  trace={session=session,version=version,steps={},first={}}
  journal.finderTrace=trace
 end
 local steps=trace.steps
 local last=steps[#steps]
 local owners=CPAPI.JournalFinderFields()
 local at=GetTime()
 local row={at=at,stage=stage,source=source,owners=owners,
  category=scalar(form.categorySelection),activities=scalar(form.selectedActivities),
  dirty=scalar(form.dirty),listed=read(C_LFGList and C_LFGList.HasActiveEntryInfo),
  searching=scalar(LFGBrowseFrame and LFGBrowseFrame.searching)}
 for key,owner in pairs(owners) do
  if owner~='secure' and owner~='unavailable' and not trace.first[key] then
   trace.first[key]={at=at,stage=stage,source=source,owner=owner,
    previous=last and last.stage,prior=last and last.owners[key]}
  end
 end
 if #steps==32 then table.remove(steps,1) end
 steps[#steps+1]=row
 if stage=='post input' then trace.post=row;trace.accepted=nil;trace.rejected=nil end
 if stage=='entry event' and row.listed and listingAt and at-listingAt<=20 and not trace.accepted then
  row.matches=matchesListing()
  if row.matches then
   trace.accepted=row
   checkpoint('finderAccepted','entry observed',true,true,source)
  end
  checkpoint('finderMatch',row.matches and 'activities matched' or 'unverified',true,row.matches,'server activity set, no request token')
 end
 if stage=='blocked' then
  listingDenied=true
  trace.rejected=row
  -- Freeze a short pre-denial history even if another refresh follows.
  local copy={}
  for i=math.max(1,#steps-15),#steps do copy[#copy+1]=steps[i] end
  return copy
 end
end
function CPAPI.JournalFinderDenied(route)
 return guard(finderStage,'blocked',route)
end

-- Observe only the three listing menus. Keep choice IDs (never comments,
-- player names or widget references) in the existing bounded finder trace.
local function listingMenuEvent(stage,kind,value)
 if not journal or not CPAPI.IsCamelotVersion or not LFGListingFrame then return end
 finderStage('menu '..stage,kind)
 local trace=journal.finderTrace
 if not trace or not trace.steps then return end
 local row=trace.steps[#trace.steps]
 local form=LFGListingFrame
 local actual
 if kind=='playstyle' then actual=scalar(form.ActivityView.generalPlaystyle)
 elseif kind=='voice' then actual=scalar(form.voiceMode)
 elseif kind=='role' then actual=read(UnitGroupRolesAssigned,'player') end
 row.value=actual
 if stage=='focus' or stage=='navigate' or stage=='select' then
  row.choice=read(value and value.GetData,value)
  if stage=='select' then
   trace.pick=row
   checkpoint('finderChoice','unverified',row.choice,actual,kind)
  end
 elseif stage=='opened' or stage=='owner toggle' then
  trace.pick=nil
  row.visible=scalar(value)
  checkpoint('finderPointer',row.visible and 'menu visible' or 'unverified',true,row.visible,kind)
 elseif stage=='closed' then
  local pick=trace.pick
  if pick and pick.source==kind and pick.choice~=nil then
   local verified=actual~=nil and actual==pick.choice and pick.value~=actual
   checkpoint('finderChoice',verified and 'change observed' or 'unverified',pick.choice,actual,kind)
   row.choice=pick.choice
  end
  trace.pick=nil
 elseif stage=='restore' or stage=='no row focus' then
  row.focused=scalar(value)
  checkpoint('finderFocus',row.focused and 'restored' or 'incomplete',true,row.focused,kind)
 end
end
function CPAPI.JournalFinderMenu(...) guard(listingMenuEvent,...) end

local function finderCallback(stage)
 local path=debugstack and debugstack(2,15,0) or ''
 local cause
 for _,label in ipairs({'SearchActiveEntry','LoadActiveEntry','OnPlayStyleSelectedInternal',
   'SetAllActivitiesForActivityGroup','ToggleActivity','Comment_OnTextChanged',
   'FriendlyButtonCheckButton_OnClick','LFGListingPostButton_OnClick','LFGBrowseSearchButton_OnClick',
   'OnMenuResponse','SetCategorySelection','OnShow','OnEvent'}) do
  if path:find(label,1,true) then cause=label;break end
 end
 -- Only static source locations, never arguments or listing text.
 local file,line=path:match('Blizzard_LFGVanilla_(%w+)%.lua%]?:([0-9]+)')
 if file then cause=(cause or 'native')..' '..file..':'..line end
 finderStage(stage,cause)
end
local function installFinder()
 if finderInstalled or not hooksecurefunc or not LFGListingFrame or not LFGBrowseFrame then return end
 finderInstalled=true
 local function watch(object,key,label)
  if object and type(object[key])=='function' then
   local function capture() guard(finderCallback,label) end
   if object==_G then hooksecurefunc(key,capture) else hooksecurefunc(object,key,capture) end
  end
 end
 local form=LFGListingFrame
 local view=form.ActivityView
 finderStage('loaded')
 watch(form,'SetDirty','form change')
 watch(form,'ClearActivities','activities cleared')
 watch(form,'UpdateActivities','activities rebuilt')
 watch(form,'SetCategorySelection','category')
 watch(form,'ClearCategorySelection','category cleared')
 watch(view and view.PlayStyleDropdown,'SetMenuOpen','playstyle menu')
 watch(view and view.VoiceChatDropdown,'SetMenuOpen','voice menu')
 watch(_G,'LFGListingActivityView_OnPlayStyleSelectedInternal','playstyle choice')
 watch(form,'CreateOrUpdateListing','submit returned')
 watch(form,'LoadActiveEntry','entry loaded')
 watch(LFGBrowseFrame.CategoryDropdown,'SetValue','browse category')
 watch(_G,'LFGBrowse_DoSearch','search handler returned')
end
local function startFinder()
 if not CPAPI.IsCamelotVersion then return end
 if LFGListingFrame and LFGBrowseFrame then guard(installFinder)
 elseif EventUtil and EventUtil.ContinueOnAddOnLoaded then
  EventUtil.ContinueOnAddOnLoaded('Blizzard_GroupFinder_VanillaStyle',function() guard(installFinder) end)
 end
end
local function listingInput(chord, effective)
 local form=LFGListingFrame
 local post=form.PostButton
 if not post or not read(post.IsVisible,post) then return end
 local name=read(post.GetName,post)
 local direct=name and (effective=='CLICK '..name..':LeftButton' or effective=='CLICK '..name)
 if not direct then
  local input=diagnosticDB and diagnosticDB.Input
  local widget=input and input.Widgets and input.Widgets[chord]
  local winner=widget and widget.activeOverride
  if not winner or winner.button~='LeftButton' then return end
  local node=winner.attributes and winner.attributes.clickbutton or winner.target and _G[winner.target]
  if node~=post then
   local cursor=diagnosticDB and diagnosticDB.Cursor
   if not node and winner.command=='UIOnMenu' and cursor then node=cursor:GetCurrentNode() end
   if node and node.GetParent and not read(node.IsForbidden,node) then
    local parent=node:GetParent()
    local view=form.ActivityView
    local menu=cursor and cursor.listingSession
    if menu and menu.choice and node==cursor:GetCurrentNode() and node.GetElementDescription
      and node:GetElementDescription()==menu.choice then listingMenuEvent('select',menu.kind,menu.choice)
    elseif parent and parent==form.CategoryView then finderStage('category input',chord)
    elseif view and (node==view.PlayStyleDropdown or node==view.VoiceChatDropdown) then finderStage('option input',chord)
    elseif parent and view and view.ScrollBox and (node==parent.CheckButton or node==parent.NameButton or node==parent.ExpandOrCollapseButton) then
     for i=1,6 do
      if parent==view.ScrollBox then finderStage('activity input',chord);break end
      if not parent or not parent.GetParent or read(parent.IsForbidden,parent) then break end
      parent=parent:GetParent()
     end
    elseif parent and (parent==form.SoloRoleButtons or parent==form.NewPlayerFriendlyButton) then finderStage('preference input',chord) end
   end
   return
  end
 end
 listingAt,listingDenied=GetTime(),nil
 pendingActivities=intended(form)
 finderStage('post input',chord)
	checkpoint('finderPress','input observed',chord,read(post.IsEnabled,post),direct and 'native binding' or 'override target only')
	checkpoint('finderEntry','unverified','active listing',nil,'waiting for entry update')
 checkpoint('finderAccepted','unverified','matching listing',nil,'waiting for entry update')
	checkpoint('finderSearch','unverified','search results',nil,'no native result yet')
	if CPAPI.JournalListingOwners then
		local category,count,dirty,activities,browse = CPAPI.JournalListingOwners()
		checkpoint('finderSelection','before post',category,count,'category / activity count owners')
		checkpoint('finderForm','before post',dirty,activities,'dirty / activities owners')
		checkpoint('finderCategory','before post',nil,browse,'browse category owner')
	end
end

local function listingEvent(name,created)
	local recent=listingAt and GetTime()-listingAt<=20
 if name=='LFG_LIST_ACTIVE_ENTRY_UPDATE' then
  finderStage('entry event',scalar(created) and 'created' or 'update or removal')
 elseif name=='LFG_LIST_SEARCH_RESULTS_RECEIVED' then
  local total=read(C_LFGList and C_LFGList.GetFilteredSearchResults)
  finderStage('results event',total)
  checkpoint('finderResults',type(total)=='number' and 'count observed' or 'unverified','filtered result count',total,'native event, attribution unverified')
 else finderStage(name) end
 if not recent then listingAt=nil;return end
	if name=='LFG_LIST_ACTIVE_ENTRY_UPDATE' then
		local present=read(C_LFGList and C_LFGList.HasActiveEntryInfo)
  checkpoint('finderEntry','entry event',true,present,scalar(created) and 'created' or 'updated or removed')
  if present==false then listingAt=nil end
	elseif name=='LFG_LIST_ENTRY_CREATION_FAILED' then
		checkpoint('finderEntry','rejected','active listing',false,name)
		listingAt=nil
	elseif name=='LFG_LIST_SEARCH_RESULTS_RECEIVED' or name=='LFG_LIST_SEARCH_FAILED' then
		local results=name=='LFG_LIST_SEARCH_RESULTS_RECEIVED'
		if not listingDenied then checkpoint('finderSearch',results and 'results observed' or 'rejected','search results',results,'native event, attribution unverified') end
		listingAt=nil
	end
end

local aimSeat,observeSeat
function CPAPI.JournalInput(button,device,up)
	guard(function()
		local b=scalar(button)
		if not b or not b:match('^PAD[%u%d]+$') then return end
		if not device and (b=='PADLSHOULDER' or b=='PADRSHOULDER') then
			local cursor=diagnosticDB.Cursor
			if cursor and cursor.ObserveCollectionShoulder then cursor:ObserveCollectionShoulder(b,up) end
		end
		local chord=read(CPAPI.CreateKeyChord,b) or b
		if not device and journal then squareEdge(b,chord,up) end
		if not device and journal and (CPAPI.NativeHeldSlots or up and heldRow) then observeHeld(b,chord,up) end
		if not up and not device then
			if aimSeat then
    if observeSeat and not aimSeat.firstPress then
     aimSeat.firstPress=observeSeat();aimSeat.firstPress.binding=read(GetBindingAction,chord,true)
    end
    local action=read(GetBindingAction,chord,true)
    if action=='FLIPCAMERAYAW' or type(action)=='string' and action:match('^VEHICLEAIM') then
     aimSeat.lastAimBinding=action;aimSeat.lastAimChord=chord
    end
   end
   lastChord,lastPress=chord,GetTime()
			pointerPress(chord)
			observeInteractKey(chord,'controller')
		end
		note('input',up and 'up' or 'down',chord,scalar(device))
		if not device and not up then
			local effective=read(GetBindingAction,chord,true)
			local base=read(GetBindingAction,chord,false)
			local function category(action)
				if not action then return 'unknown' end
				if action=='' then return 'unbound' end
				return action:match('^(%u[%u%d_]+)') or 'other'
			end
			local route=category(effective)
			if CPAPI.IsCamelotVersion and LFGListingFrame and journal and route=='CLICK' then listingInput(chord,effective) end
			note('bindings','down owner',route,category(base))
			checkpoint('binding','dispatch unverified',chord,route,effective~=base)
			if chord=='PADDDOWN' and effective=='VEHICLEEXIT' then
				checkpoint('vehicleExit','input observed','vehicle left',read(CanExitVehicle),'native binding')
			end
		elseif active then note('bindings','effective',chord,read(GetBindingAction,chord,true)) end
	end)
end
-- Read only mapped buttons of the two assigned devices, only during the explicit short recording.
local priorButtons={}
local lastSecond
local function sampleDevice(device,role)
	if not device or not C_GamePad or not C_GamePad.GetDeviceMappedState then return end
	local state=C_GamePad.GetDeviceMappedState(device)
	if not state or not state.buttons then return end
	local prior=priorButtons[role]
	if not prior or prior.id~=device then prior={id=device};priorButtons[role]=prior end
	for i=1,math.min(40,#state.buttons) do
		local down=scalar(state.buttons[i])
		if down~=nil and down~=prior[i] then
			if down or prior[i]~=nil then
				local key=read(C_GamePad.ButtonIndexToBinding,i-1)
				if key then
					note(role,down and 'mapped pressed' or 'mapped released',key,device)
					if down then local chord=read(CPAPI.CreateKeyChord,key) or key;note(role,'binding',chord,read(GetBindingAction,chord,true)) end
				end
			end
			prior[i]=down
		end
	end
end
local function pulse()
	if not active then return end
	if GetTime()>=deadline then finish('complete');return end
	local second=math.ceil(deadline-GetTime())
	if second~=lastSecond then lastSecond=second;badge:SetText(second) end
	local d=CPAPI.FeedbackDevices or {}
	sampleDevice(d.first,'primary');sampleDevice(d.second,'secondary')
end
local function acquireCapture()
	local now=GetTime()
	if not badge then
		local label=icon:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
		label:SetPoint('BOTTOM',icon,'TOP',0,1)
		badge=label
	end
	for _,name in ipairs({'GLOBAL_MOUSE_DOWN','GLOBAL_MOUSE_UP'}) do
		if CPAPI.IsEventValid(name) then
			local registered=eventFrame:RegisterEvent(name)
			if registered==false or eventFrame.IsEventRegistered and not eventFrame:IsEventRegistered(name) then
				error('capture listener unavailable')
			end
		end
	end
	local row={id=id(),session=session,version=version,build=build,started=time(),startTick=now,
		before=history(500),events={},findings={},initial=safeState(),reason='interrupted'}
	deadline=now+15
	wipe(priorButtons);lastSecond=15
	timer=C_Timer.NewTicker(.05,function()
		local errors=journal.monitor.errors
		guard(pulse)
		if active and errors~=journal.monitor.errors then guard(finish,'capture error') end
	end)
	if not timer then error('capture ticker unavailable') end
	badge:SetText('15')
	return row
end
local function start()
	if not journal or active then return end
	if finishedTimer then finishedTimer:Cancel();finishedTimer=nil end
	local ok,row=pcall(acquireCapture)
	if not ok then
		releaseCapture()
		audit.bump('captureStartErrors')
		error('capture interrupted')
	end
	active=row
	local list=journal.reproductions
	if #list>=4 then audit.loss('reproduction',table.remove(list,1),'pressure');audit.bump('rotatedCaptures') end
	list[#list+1]=active
end
function CPAPI.StartJournalReproduction() guard(start) end
function CPAPI.JournalSpan(sub,source,start)
	guard(function()
		if not start then return end
		local ms=debugprofilestop()-start
		if active then note(sub,'elapsed ms',source,ms) end
		if ms>50 then report('performance','SLOW_OPERATION','Complete in 50 ms or less',ms,'suspected anomaly',source,'warning') end
	end)
end
function CPAPI.JournalFocus(expected,actual)
	guard(function()
		if active or expected~=actual then note('navigation','selected',focusState(expected),focusState(actual)) end
		checkpoint('focus',expected==actual and (actual and 'observed' or 'cancelled') or not actual and 'incomplete' or 'mismatch',focusState(expected),focusState(actual))
		if expected and actual~=expected then report('navigation','FOCUS_MISMATCH','Requested eligible node owns cursor',focusState(actual),'suspected anomaly','Cursor.SetCurrentNode','warning') end
	end)
end
local function verifyRelease(widget,key)
	if widget.state then report('input','HELD_AFTER_CLEAR','Released input after disconnect cleanup',key,'confirmed failure','Input.OnControllerDisconnected','error') end
end
function CPAPI.JournalReleased(widget,key) guard(verifyRelease,widget,key) end
local function checkHUD(dim)
	if dim and (read(InCombatLockdown) or read(UnitExists,'target')) then
		report('hud','DIM_WHILE_ACTIVE','HUD idle flag cleared in combat or with a target',true,'confirmed failure','Manager.updateHUD','error')
	end
end
function CPAPI.JournalHUD(dim) guard(checkHUD,dim) end
local function partyOverlays(owner,expected,drawn)
	note('targeting','DisplayBindings',expected,drawn)
	if latest.loading or expected==0 or not read(IsInGroup) then return end
	local function inspect(f)
		if not f or f:IsForbidden() or not read(f.IsVisible,f) then return end
		local unit=scalar(f.unit) or read(f.GetAttribute,f,'unit')
		if not unit or not unit:match('^party[1-4]$') or not owner.Assignments[unit] then return end
		local overlay=owner.UnitFrames[unit] and owner.UnitFrames[unit][f]
		if not overlay or read(overlay.IsShown,overlay)==false then
			report('targeting','NO_TRACKED_OVERLAY','Visible assigned party frame has a targeting indicator',unit,
				'suspected anomaly','UnitHotkeys.DisplayBindings','warning')
		end
	end
	for i=1,5 do
		inspect(_G['CompactPartyFrameMember'..i])
		inspect(PartyFrame and PartyFrame['MemberFrame'..i] or _G['PartyMemberFrame'..i])
	end
end
function CPAPI.JournalParty(...) guard(partyOverlays,...) end
local stalledProfile, stalledAt, stalls
local function cameraResult(profile,goal,actual,timeout,settling)
	if journal and journal.lastStalledZoom then
		local prior=journal.lastStalledZoom
		if prior.session==session and prior.target==goal and not prior.settledAt and not prior.superseded then
			prior.later=actual
			if math.abs(goal-actual)<=.08 then prior.settledAt=time() end
		end
	end
	if settling then return checkpoint('camera','settling',goal,actual,profile) end
	note('camera',timeout and 'progress timeout' or 'motion ended',goal,actual)
	checkpoint('camera',math.abs(goal-actual)<=.08 and 'observed' or timeout and 'incomplete' or 'mismatch',goal,actual,profile)
	if profile=='Combat' or profile=='Boss' then
		journal.lastCombatZoom={profile=profile,goal=goal,actual=actual,settled=math.abs(goal-actual)<=.08,session=session,version=version,time=time()}
	end
	if not timeout then stalls=0;return end
	local now=GetTime()
	if profile~=stalledProfile or not stalledAt or now-stalledAt>30 then stalls=0 end
	stalledProfile,stalledAt,stalls=profile,now,stalls+1
	if stalls==3 then report('camera','REPEATED_ZOOM_STALL','Zoom progresses or settles after a new profile request',actual,
		'insufficient evidence','DynamicCamera.update','warning') end
end
function CPAPI.JournalCamera(...) guard(cameraResult,...) end
local events={
	PLAYER_SOFT_INTERACT_CHANGED='world',PLAYER_SOFT_TARGET_INTERACTION='world',
	PLAYER_INTERACTION_MANAGER_FRAME_SHOW='world',PLAYER_INTERACTION_MANAGER_FRAME_HIDE='world',UI_ERROR_MESSAGE='world',
	TRANSMOG_OUTFITS_CHANGED='transmog',
	PLAYER_ENTERING_WORLD='world',PLAYER_LEAVING_WORLD='world',PLAYER_LOGOUT='world',
	LOADING_SCREEN_ENABLED='world',LOADING_SCREEN_DISABLED='world',PLAYER_REGEN_DISABLED='combat',PLAYER_REGEN_ENABLED='combat',UPDATE_BINDINGS='bindings',
	MODIFIER_STATE_CHANGED='input',GAME_PAD_CONNECTED='controller',GAME_PAD_DISCONNECTED='controller',
	GAME_PAD_POWER_CHANGED='feedback',GAME_PAD_ACTIVE_CHANGED='controller',UPDATE_OVERRIDE_ACTIONBAR='vehicle',
	UPDATE_VEHICLE_ACTIONBAR='vehicle',UPDATE_POSSESS_BAR='vehicle',ACTIONBAR_PAGE_CHANGED='actionbar',
	PET_BATTLE_OPENING_START='petbattle',PET_BATTLE_CLOSE='petbattle',GROUP_ROSTER_UPDATE='targeting',
	LOOT_OPENED='inventory',LOOT_CLOSED='inventory',MERCHANT_SHOW='automation',MERCHANT_CLOSED='automation',
	MAIL_SHOW='automation',MAIL_CLOSED='automation',PLAYER_MOUNT_DISPLAY_CHANGED='movement',
}
if CPAPI.IsCamelotVersion then
	events.LFG_LIST_ACTIVE_ENTRY_UPDATE='finder'
	events.LFG_LIST_ENTRY_CREATION_FAILED='finder'
	events.LFG_LIST_SEARCH_RESULTS_RECEIVED='finder'
	events.LFG_LIST_SEARCH_FAILED='finder'
end
-- At flight transitions, retain the input and motion the client actually exposes.
-- One follow-up sample provides a comparison without tracking every stick event.
local flightTimer
local function flightSample(trigger)
	if not journal or not C_PlayerInfo or not C_PlayerInfo.GetGlidingInfo then return end
	local rows=journal.flightSamples or {};journal.flightSamples=rows
	local d=CPAPI.FeedbackDevices or {}
	local pad=C_GamePad
	local activeID=pad and read(pad.GetActiveDeviceID)
	local device=scalar(d.first) or activeID
	local row={version=version,build=build,session=session,time=time(),at=GetTime(),event=trigger,
		gliding=read(C_PlayerInfo.GetGlidingInfo),primary=device,active=activeID,partner=scalar(d.second),
		selected=read(GetCVar,'GamePadSingleActiveID'),pitchControl=read(GetCVar,'advFlyPitchControl'),
		turnWithCamera=read(GetCVar,'GamePadTurnWithCamera'),analog=read(GetCVar,'GamePadAnalogMovement'),
		combat=read(InCombatLockdown),pointer=read(IsGamePadCursorControlEnabled),route=scalar(d.ledStatus),
		cameraProfile=scalar(latest.profile),forward=read(GetBindingKey,'MOVEFORWARD'),back=read(GetBindingKey,'MOVEBACKWARD'),
		pitchUp=read(GetBindingKey,'PITCHUP'),pitchDown=read(GetBindingKey,'PITCHDOWN')}
	if UnitPosition then
		local ok,_,_,height=pcall(UnitPosition,'player')
		if ok then row.height=scalar(height) end
	end
	if device and pad and pad.GetDeviceMappedState and pad.StickIndexToConfigName then
		local mapped=pad.GetDeviceMappedState(device)
		for i,stick in ipairs(mapped and mapped.sticks or {}) do
			local name=pad.StickIndexToConfigName(i-1)
			if name=='Movement' or name=='Camera' then row[name..'X']=scalar(stick.x);row[name..'Y']=scalar(stick.y) end
		end
	end
	if #rows>=24 then table.remove(rows,1) end
	rows[#rows+1]=row
end
if CPAPI.IsRetailVersion then events.PLAYER_IS_GLIDING_CHANGED='movement' end
-- Preserve a small sample when a dead unit becomes the hard target.
-- This is context only: selecting a corpse for loot or resurrection is valid.
local function deadTargetSample()
	if read(UnitIsDeadOrGhost,'target')~=true then return end
	local rows=journal.deadTargets or {};journal.deadTargets=rows
	if #rows>=8 then table.remove(rows,1) end
	rows[#rows+1]={version=version,session=session,time=time(),combat=read(InCombatLockdown),
		hostile=read(UnitCanAttack,'player','target'),friendly=read(UnitIsFriend,'player','target'),
		softEnemy=read(UnitIsUnit,'target','softenemy'),interact=read(UnitIsUnit,'target','softinteract'),
		history=history(8)}
end
events.PLAYER_TARGET_CHANGED='targeting'
-- One row per player seat. Listen for pitch only until actual movement is observed.
local seatTimer
observeSeat=function()
 local pad=C_GamePad
 local id=CPAPI.FeedbackDevices and scalar(CPAPI.FeedbackDevices.first) or pad and read(pad.GetActiveDeviceID)
 local row={time=time(),device=id,face=read(GetPlayerFacing),zoom=read(GetCameraZoom),
  targeting=read(SpellIsTargeting),cursor=read(IsGamePadCursorControlEnabled),mouselook=read(IsMouselooking),
  control=read(UnitInVehicleControlSeat,'player'),vehicleBar=read(HasVehicleActionBar),override=read(HasOverrideActionBar)}
 if CPAPI.GetSeatCameraObservation then
  row.profile,row.addonPitch,row.addonYaw=CPAPI.GetSeatCameraObservation()
 end
 if id and pad.GetDeviceMappedState and pad.StickIndexToConfigName then
  local state=pad.GetDeviceMappedState(id)
  for i,s in ipairs(state and state.sticks or {}) do
   if read(pad.StickIndexToConfigName,i-1)=='Camera' then row.x,row.y=scalar(s.x),scalar(s.y);break end
  end
 end
 return row
end
local function stopAim()
 if seatTimer then seatTimer:Cancel();seatTimer=nil end
 if aimSeat and aimSeat.listening then eventFrame:UnregisterEvent('VEHICLE_ANGLE_UPDATE');aimSeat.listening=nil end
 aimSeat=nil
end
local function aimEvent(name,unit,hasPitch)
 if name=='UNIT_ENTERED_VEHICLE' and unit=='player' then
  stopAim()
  local rows=journal.vehicleSeats or {};journal.vehicleSeats=rows
  if #rows>=8 then table.remove(rows,1) end
  aimSeat={session=session,version=version,time=time(),vehicle=read(UnitName,'vehicle'),pitch=scalar(hasPitch),
   adjustable=read(IsVehicleAimAngleAdjustable),initial=read(VehicleAimGetAngle),pointer=read(IsGamePadCursorControlEnabled),
   turnWithCamera=read(GetCVar,'GamePadTurnWithCamera'),up=read(GetBindingKey,'VEHICLEAIMUP'),down=read(GetBindingKey,'VEHICLEAIMDOWN')}
  rows[#rows+1]=aimSeat
  if aimSeat.pitch==false and aimSeat.adjustable==false then
   aimSeat.entry=observeSeat()
   local seat=aimSeat
   seatTimer=C_Timer.NewTimer(1,function()
    if seat==aimSeat then seatTimer=nil;guard(function() seat.settled=observeSeat() end) end
   end)
  end
  if CPAPI.IsEventValid('VEHICLE_ANGLE_UPDATE') then
   eventFrame:RegisterEvent('VEHICLE_ANGLE_UPDATE');aimSeat.listening=true
  end
 elseif name=='VEHICLE_ANGLE_UPDATE' and aimSeat then
  local angle=read(VehicleAimGetAngle)
  if type(angle)=='number' then
   if aimSeat.initial==nil then aimSeat.initial=angle
   elseif math.abs(angle-aimSeat.initial)>.001 then
    aimSeat.observedAngle=angle;eventFrame:UnregisterEvent(name);aimSeat.listening=nil
   end
  end
 elseif name=='UNIT_EXITED_VEHICLE' and unit=='player' or name=='PLAYER_LEAVING_WORLD' then
  if aimSeat then aimSeat.closed=name;if aimSeat.entry then aimSeat.departure=observeSeat() end;stopAim() end
 end
end
events.UNIT_ENTERED_VEHICLE='vehicle';events.UNIT_EXITED_VEHICLE='vehicle'
local rates={}
local function event(_,name,a,b)
	if events[name]=='finder' then return listingEvent(name,a) end
	if name=='PLAYER_LEAVING_WORLD' or name=='PLAYER_LOGOUT' then listingAt,pendingActivities=nil,nil end
	if name=='PLAYER_ENTERING_WORLD' or name=='PLAYER_LOGOUT' or name=='PLAYER_LEAVING_WORLD' or name=='GAME_PAD_DISCONNECTED' then
		local device=CPAPI.FeedbackDevices
		checkpoint('lifecycle','observed',name,device and device.active,device and device.transaction and 'route in progress' or 'no routing transaction')
		checkpoint('pending','unverified',abilityRow and 'ability' or heldRow and 'held' or 'none',bagUseRow and 'item' or 'none',active and 'recording' or 'idle')
		if name=='PLAYER_LOGOUT' and device and device.transaction then checkpoint('routing','incomplete','selection restored',read(GetCVar,'GamePadSingleActiveID'),device.first) end
	end
	observeWorldEvent(name,a,b)
	if name=='UI_ERROR_MESSAGE' then
		if bagUseRow then
			local id=scalar(a);if type(id)=='number' then bagUseRow.nearbyErrorID=id end
		end
		-- An error near a press can explain an ineligible cast, but cannot prove causality.
		if heldRow and GetTime()-heldStarted<=1 and not heldRow.nearbyErrorID then
			local id=scalar(a)
			if type(id)=='number' then heldRow.nearbyErrorID=id end
		end
		return
	end
	if name=='PLAYER_SOFT_INTERACT_CHANGED' then return end
	if name=='GLOBAL_MOUSE_DOWN' or name=='GLOBAL_MOUSE_UP' then if active then note('mouse',name,a) end;return end
	local now=GetTime()
	if flightTimer and (name=='PLAYER_LEAVING_WORLD' or name=='PLAYER_LOGOUT' or name=='PLAYER_IS_GLIDING_CHANGED') then
		flightTimer:Cancel();flightTimer=nil
	end
	if name=='PLAYER_IS_GLIDING_CHANGED' or (CPAPI.IsRetailVersion and (name=='PLAYER_REGEN_DISABLED' or name=='PLAYER_REGEN_ENABLED' or name=='UPDATE_BINDINGS') and C_PlayerInfo and read(C_PlayerInfo.GetGlidingInfo)) then
		flightSample(name)
		if not flightTimer and C_PlayerInfo and read(C_PlayerInfo.GetGlidingInfo) then
			flightTimer=C_Timer.NewTimer(1,function() flightTimer=nil;guard(flightSample,'follow-up') end)
		end
	end
	if name=='TRANSMOG_OUTFITS_CHANGED' then
		local id=scalar(a)
		if type(id)=='number' and id>0 then
			journal.lastOutfitAdded={id=id,time=time(),session=session,version=version}
			note('transmog','new outfit observed',id)
		end
		return
	end
	if name=='PLAYER_TARGET_CHANGED' then deadTargetSample() end
	local bucket=rates[name]
	if not bucket then bucket={start=now,count=0};rates[name]=bucket end
	if now-bucket.start>=1 then bucket.start,bucket.count=now,0 end
	bucket.count=bucket.count+1
	if bucket.count==120 then report('performance','EVENT_BURST','Fewer than 120 observed notifications per second',bucket.count,'suspected anomaly',name,'warning') end
	if name=='LOADING_SCREEN_ENABLED' or name=='LOADING_SCREEN_DISABLED' then latest.loading=name=='LOADING_SCREEN_ENABLED' end
	if name=='MODIFIER_STATE_CHANGED' then note('input',name,a,b)
	elseif name:find('GAME_PAD',1,true) then note(events[name],name,type(a)=='number' and a)
	else note(events[name],name) end
	if name=='PLAYER_LEAVING_WORLD' or name=='PLAYER_LOGOUT' then
		if bagUseRow then
			if bagUseRow.outcome=='unverified' then bagUseRow.outcome='interrupted' end
			endBagObservation()
		end
	end
	if name=='PLAYER_LOGOUT' then finish('logout') end
end
function CPAPI.InitJournalDiagnostics(store,s,v,b,button)
	journal=store;session=s;version=v;build=b;icon=button
	audit.begin(store)
	store.schema=5;store.serial=tonumber(store.serial) or 0
	for _,key in ipairs({'records','reproductions','workflow114','interfaces','adventure','assignmentHistory','criticalRotation','rotationCases','heldCasts','abilityClicks','pointerPresses','flightSamples','deadTargets','vehicleSeats','bagUseAttempts'}) do
		if store[key]~=nil and type(store[key])~='table' then store[key]=nil;audit.bump('invalid');audit.loss(key,{},'invalid saved field') end
	end
	store.records=audit.dense(store.records or {},'record')
	store.reproductions=audit.dense(store.reproductions or {},'reproduction')
	if type(store.errors)=='table' then store.errors=audit.dense(store.errors,'error') end
	while #store.reproductions>4 do audit.loss('reproduction',table.remove(store.reproductions,1),'migration');audit.bump('rotatedCaptures') end
	-- A reload can deserialize older or malformed entries. Retain all valid rows
	-- inside the documented limits and rebuild no live timer from a saved table.
	wipe(pending);wipe(latest);wipe(ring);head,used,sequence,calls=0,0,0,0
	for i=#store.records,1,-1 do
		local r=store.records[i]
		if type(r)~='table' or type(r.id)~='string' or type(r.code)~='string' then
			table.remove(store.records,i);audit.bump('invalid');audit.loss('record',{},'invalid saved row')
		else
			r.count=tonumber(r.count) or 1;r.sampleAt=tonumber(r.sampleAt)
		end
	end
	while #store.records>80 do room(store.records,3) end
	for k,row in pairs(store.workflow114 or {}) do
		if type(k)~='string' or type(row)~='table' then
			store.workflow114[k]=nil;audit.bump('invalid');audit.loss('workflow',{},'invalid saved entry')
		else audit.bump('workflows') end
	end
	if not pcall(startFinder) then audit.bump('initializationErrors');CPAPI.JournalInternalFailure('initialization') end
	if audit.scope then store.settingsScope=audit.scope end
	if audit.settings then checkpoint('settingsLoad',audit.settings.ready and 'observed' or 'incomplete',audit.settings.fresh,audit.settings.ready,audit.settings.kind) end
	for name in pairs(events) do
		local ok,res=pcall(audit.register,name)
		if not ok or res==false then audit.missing(name) end
	end
	local health=CPAPI.JournalHealth
	if health then
		if type(store.health)=='table' then store.health.initializedSession=nil end
		guard(health.Init,store,s,v,b,eventFrame,report,note)
	end
	store.monitor.healthReady=health and type(store.health)=='table' and store.health.version==v
		and store.health.build==b and store.health.initializedSession==s or false
	eventFrame:SetScript('OnEvent',function(f,name,a,b,c,d,e,g,pitch)
  if name=='VEHICLE_ANGLE_UPDATE' or name=='UNIT_ENTERED_VEHICLE' or name=='UNIT_EXITED_VEHICLE' or name=='PLAYER_LEAVING_WORLD' then
   guard(aimEvent,name,a,pitch)
   if name=='VEHICLE_ANGLE_UPDATE' then return end
  end
		if events[name] or name=='GLOBAL_MOUSE_DOWN' or name=='GLOBAL_MOUSE_UP' then guard(event,f,name,a,b) end
		if health and store.monitor.healthReady then
			local ok,watches=pcall(health.Watches,name)
			if not ok then CPAPI.JournalInternalFailure('listener',watches);audit.bump('errors')
			elseif watches or name=='PLAYER_LOGOUT' or name=='PLAYER_LEAVING_WORLD' or name=='LOADING_SCREEN_ENABLED' then
				local good,reason=pcall(health.Event,name,a)
				if not good then CPAPI.JournalInternalFailure('health dispatch',reason);audit.bump('errors') end
			end
		end
		if name=='PLAYER_LOGOUT' and active then guard(finish,'logout') end
		if name=='PLAYER_LOGOUT' or name=='PLAYER_LEAVING_WORLD' then guard(audit.close,name=='PLAYER_LOGOUT') end
	end)
	store.monitor.ready=true
end
function CPAPI.WipeJournalDiagnostics()
	guard(function()
		listingAt,listingDenied,pendingActivities,journal.finderTrace=nil,nil,nil,nil
		if CPAPI.JournalHealth then CPAPI.JournalHealth.Reset() end
		if touchTimer then touchTimer:Cancel();touchTimer=nil end
		nextWindow,lastPointerPress=nil,nil;journal.workflow114=nil;journal.observerTiming=nil;journal.rotationCases=nil;journal.lastCombatZoom=nil;journal.zoomPath=nil;journal.lastStalledZoom=nil;journal.settingsScope=nil;journal.barSetupEvidence=nil;journal.lastTouchWindow=nil;journal.lastTouchMotion=nil;journal.pointerPresses=nil
		wipe(latest);journal.communication=nil;journal.toyVisual=nil;journal.assistedVisual=nil
		local prior=journal.monitor
		journal.lastPrimarySession=nil;journal.lastPrimaryPattern=nil;journal.previousMonitor=nil;journal.previousHealth=nil;journal.monitor=nil;audit.begin(journal)
		for _,k in ipairs({'ready','healthReady','events','missing','failedEvents','unsupportedEvents'}) do journal.monitor[k]=prior and prior[k] end
		if flightTimer then flightTimer:Cancel();flightTimer=nil end
		lastWorldPress,lastEntrance,interactKind,lastRightDown,recentRight=nil,nil,nil,nil,nil;journal.worldInteractions=nil;journal.adventure=nil;journal.interfaces=nil
		stopAim();journal.vehicleSeats=nil;endBagObservation();journal.bagUseAttempts=nil;finishHeld();square=nil;journal.heldMap=nil;journal.heldCasts=nil;journal.lastRestore=nil;journal.lastOutfitAdded=nil;lastChord,lastPress=nil,nil;finishAbility();journal.abilityClicks=nil;journal.assignmentHistory=nil;journal.deadTargets=nil;journal.flightSamples=nil;journal.lastCaptureFailure=nil;journal.lastObserverFailure=nil;finish('wiped');journal.ledDelivery=nil;journal.criticalRotation=nil;journal.rotatedCritical=nil;journal.droppedOther=nil;journal.observerErrors=nil;wipe(journal.records);wipe(journal.reproductions);wipe(pending);wipe(ring);used=0;head=0
	end)
end
