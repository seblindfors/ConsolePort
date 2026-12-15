-- WoW permits per-device battery reads. LED and vibration use the native output route.
local _,db=...
local pad=C_GamePad
if not CPAPI.IsModernVersion or not pad then return end
local devices={physical={},ids={}}
CPAPI.FeedbackDevices=devices
function devices:Scan()
	local map,ids=self.physical,self.ids
	wipe(map);wipe(ids)
	local combined=pad.GetCombinedDeviceID and pad.GetCombinedDeviceID() or 0
	for _,id in ipairs(pad.GetAllDeviceIDs() or {}) do
		if id~=combined and not map[id] then
			local raw=pad.GetDeviceRawState(id)
			if raw then map[id]=raw;ids[#ids+1]=id end
		end
	end
	table.sort(ids)
	local assigned,partner
	if CPAPI.GetCompanionControllerIDs then assigned,partner=CPAPI.GetCompanionControllerIDs() end
	local pin=tonumber(GetCVar('GamePadSingleActiveID'))
	local active=pad.GetActiveDeviceID()
	local owner=assigned or (pin and pin~=0 and pin~=combined and pin)
	local first
	if owner then first=map[owner] and owner
	else first=map[self.first] and self.first or map[active] and active or ids[1] end
	local second=partner~=first and map[partner] and partner or self.second~=first and map[self.second] and self.second or nil
	if not second then for _,id in ipairs(ids) do if id~=first then second=id;break end end end
	local output=first and pad.IsEnabled() and (active==first or active==combined and (#ids==1 or pin==first or not owner))
	local changed=self.first~=first or self.second~=second or self.active~=active or self.pin~=pin or self.output~=output
	self.first,self.second,self.active,self.pin,self.output,self.combined=first,second,active,pin,output,combined
	if changed then
		CPAPI.JournalEvent('controller','output route',first,second)
		if first and first==second then CPAPI.JournalFinding('controller','SHARED_ROLE','Distinct assigned device IDs',first,'confirmed failure','FeedbackDevices.Scan','critical') end
	end
	return changed
end
function devices:Power(id)
	if not id or not self.physical[id] or not pad.GetPowerLevel then return end
	local value=CPAPI.Scrub(pad.GetPowerLevel(id))
	local unknown=Enum and Enum.GamePadPowerLevel and Enum.GamePadPowerLevel.Unknown
	if (value==nil or value==unknown) and #self.ids==1 and self.first==id and self.output then
		-- Earlier versions read the native default. It is attributable only with an unambiguous device.
		local native=CPAPI.Scrub(pad.GetPowerLevel())
		if native~=nil then return native end
	end
	return value
end
-- Hardware output is routed through a temporary controller selection.
local selector = 'GamePadSingleActiveID'
local mirrored, disabled, low, high, pendingStop
local function writeMotor(l,h)
 if l==nil then pad.StopVibration();return end
 pad.SetVibration('Low',l)
 pad.SetVibration('High',h)
end
local function finding(code, expected, actual)
 CPAPI.JournalFinding('feedback',code,expected,actual,'confirmed failure','FeedbackDevices.MirrorMotor','warning')
end
function devices:OwnsSelectionEvent(event,key)
 if not self.transaction then return false end
 if event~='GAME_PAD_ACTIVE_CHANGED' and (event~='CVAR_UPDATE' or type(key)~='string' or key:lower()~='gamepadsingleactiveid') then return false end
 local current=tonumber(GetCVar(selector))
 return current==self.first or current==self.second
end
local function sendSecondary(self,l,h)
 SetCVar(selector,self.second)
 if self.interrupted or tonumber(GetCVar(selector))~=self.second then error('secondary selection interrupted') end
 if l~=nil then mirrored=self.second end
 writeMotor(l,h)
end
local function restore(original)
 if GetCVar(selector)~=original then SetCVar(selector,original) end
 return GetCVar(selector)==original
end
-- A partner retains a color after the primary is restored. Only switch for
-- a new gameplay color, never for individual breathing or pulse samples.
local ledPattern,ledPartner,ledBlocked
local handoff, pending, sampler, quietSince
-- Read physical IDs separately. Missing input data cannot establish idleness.
-- Bounded read-only status for live diagnosis. No history or per-frame logging.
devices.ledStatus='No partner update requested'
-- Back off only while this particular request is outstanding.
local retryTimer
local function cancelRetryTimer()
 if retryTimer then retryTimer:Cancel();retryTimer=nil end
end
local function resetAttempts()
 if pending then
  cancelRetryTimer()
  pending.failures,pending.retryAt=nil,nil
  if sampler and not InCombatLockdown() then sampler:Show() end
 end
end
local function retryLater(req,selected)
 if selected then req.failures=math.min((req.failures or 0)+1,3) end
 local failures=req.failures or 0
 -- If the route stays late, allow only one further selection per eight seconds.
 req.retryAt=GetTime()+(failures>=3 and 8 or .25*2^failures)
end
local function record(stage,color,detail)
 if CPAPI.JournalLedDelivery then CPAPI.JournalLedDelivery(stage,color,detail) end
end
local function waiting(reason,id,index)
 if pending and not pending.firstBlock and id and (index or reason=='Waiting for input data') then
  pending.firstBlock=true
  record('idle blocked',pending.color,reason..' pad '..id..' input '..tostring(index))
 end
 devices.ledStatus,devices.ledInputDevice,devices.ledInputIndex=reason,id,index
 return false
end
-- Ignore only named motion channels for the LED handoff. Unknown channels
-- and gameplay-mapped sticks keep the ordinary activity checks.
local axisKinds,stickKinds={},{}
local function mappedName(cache,lookup,index)
 if cache[index]==nil then cache[index]=(lookup and lookup(index-1)) or false end
 return cache[index]
end
local function isMotion(name)
 return name=='GStickX' or name=='GStickY' or name=='GStickZ' or name=='Gyro' or name=='GStick'
end
-- Look and Gyro are excluded only when deciding whether to route partner lighting.
local function isMotionStick(name)
 return name=='Look' or isMotion(name)
end
-- Half the Companion movement deadzone. Keep triggers and unknown inputs conservative.
local stickAxes={LStickX=true,LStickY=true,RStickX=true,RStickY=true}
local gameplaySticks={Left=true,Right=true,Movement=true,Camera=true,Cursor=true}
local function idleDevice(id)
 local state=pad.GetDeviceMappedState(id)
 local raw=pad.GetDeviceRawState(id)
 if not (state and state.buttons and state.axes and state.sticks and raw and raw.rawButtons) then
  return waiting('Waiting for input data',id)
 end
 for i,down in ipairs(state.buttons) do if down then return waiting('Button held',id,i) end end
 for i,down in ipairs(raw.rawButtons) do if down then return waiting('Raw button held',id,i) end end
 for i,axis in ipairs(state.axes) do
  local name=mappedName(axisKinds,pad.AxisIndexToConfigName,i)
  if math.abs(axis)>(stickAxes[name] and .08 or .04) and not isMotion(name) then
   return waiting('Axis active',id,i)
  end
 end
 for i,stick in ipairs(state.sticks) do
  local name=mappedName(stickKinds,pad.StickIndexToConfigName,i)
  local limit=gameplaySticks[name] and .08 or .04
  if stick.x*stick.x+stick.y*stick.y>limit*limit and not isMotionStick(name) then
   return waiting('Stick active',id,i)
  end
 end
 return true
end
local function idlePair(first,second)
 return not InCombatLockdown() and idleDevice(first) and idleDevice(second)
end
local function discardPending()
 cancelRetryTimer()
 pending,quietSince=nil,nil
 if sampler then sampler:Hide() end
end
-- The native LED API has no delivery acknowledgement. Reassert a new color once
-- through the normal idle and ownership checks, without extending either lease.
local repeatTimer,repeatColor
local function cancelRepeat()
 if repeatTimer then repeatTimer:Cancel();repeatTimer=nil end
 repeatColor=nil
end
local function scheduleRepeat(job)
 cancelRepeat()
 repeatColor=job.color
 repeatTimer=C_Timer.NewTimer(1,function()
  local color=repeatColor
  repeatTimer,repeatColor=nil,nil
  if ledBlocked or ledPattern~=job.pattern or ledPartner~=job.target then return end
  local first,second=CPAPI.GetCompanionControllerIDs()
  if first~=tonumber(job.original) or second~=job.target then return end
  ledPattern=nil
  devices:QueuePartnerLight(job.pattern,color)
  if pending and pending.pattern==job.pattern then pending.repeatWrite=true end
 end)
end
local function finishLight(job,apply,reason)
 if handoff~=job then return end
 if job.timer then job.timer:Cancel() end
 local ok,err=pcall(function()
  if not apply then return end
  if not devices.interrupted and tonumber(GetCVar(selector))==job.target and pad.GetActiveDeviceID()~=job.target then
   job.routeLate=true
   record('partner not active at write',job.color)
   return
  end
  if devices.interrupted or tonumber(GetCVar(selector))~=job.target or pad.GetActiveDeviceID()~=job.target then
   error('Partner route no longer active')
  end
  -- Refresh the selected partner output on the single recovery write.
  if job.color and job.repeatWrite then
   pad.ClearLedColor()
   record('partner recovery clear returned',nil)
   if devices.interrupted or tonumber(GetCVar(selector))~=job.target or pad.GetActiveDeviceID()~=job.target then
    error('Partner route changed during LED refresh')
   end
  end
  if job.color then pad.SetLedColor(job.color) else pad.ClearLedColor() end
  record(job.color and 'partner write returned' or 'partner clear returned',job.color,job.repeatWrite and 'recovery' or 'first')
 end)
 -- Leave a genuine external selection alone. Only unwind our own lease.
 local function unwind()
  if tonumber(GetCVar(selector))~=job.target then return true end
  return restore(job.original)
 end
 local recovered,matched=pcall(unwind)
 if not recovered or not matched then recovered,matched=pcall(unwind) end
 handoff=nil;devices.transaction=false
 record('handoff ended',job.color,reason or (not ok and tostring(err)) or (not matched and 'restore failed') or job.cancelCause or 'finished')
 if job.resumeRefresh then job.resumeRefresh() end
 if not recovered or not matched then
  waiting('Route failed');ledBlocked=true
  CPAPI.JournalFinding('feedback','LED_ROUTE_FAILED','Partner LED delivery and primary restoration',
   (not recovered or not matched) and 'Primary restoration failed' or tostring(reason or err),
   'confirmed failure','FeedbackDevices.PartnerLight','warning')
 elseif reason or not ok or job.routeLate then
  quietSince=nil
  if pending==job.request then
   retryLater(pending,true)
   waiting('Partner update pending',job.target)
   if pending.failures==1 then record('partner retry pending',pending.color,tostring(reason or err or 'route not active')) end
  end
 elseif apply then
  waiting(job.color and 'Color request sent' or 'LED clear requested',job.target)
  ledPattern,ledPartner=job.pattern,job.pattern and job.target or nil
  if job.color and not job.repeatWrite then scheduleRepeat(job) end
 end
end
function devices:CancelLightHandoff(cause)
 if handoff and not handoff.finishing then
  handoff.cancelCause=cause or devices.ledStatus
  handoff.finishing=true
  finishLight(handoff,false)
 end
end
local function startLight(self,pattern,color)
 local first,second
 if CPAPI.GetCompanionControllerIDs then first,second=CPAPI.GetCompanionControllerIDs() end
 if not pattern and not ledPartner then return end
 if pattern and (not second or second~=self.second or first~=self.first) then return end
 local target=second or ledPartner
 if not target or target~=self.second or not self.physical[target] or
    self.transaction or self.topologyDirty or not self.output or ledBlocked then return end
 if pattern and ledPartner==target and ledPattern==pattern then return end
 local info=C_CVar and C_CVar.GetCVarInfo
 if not info then return end
 local ok,original,_,_,_,locked,secure,readOnly=pcall(info,selector)
 if not ok or locked~=false or secure~=false or readOnly~=false or tonumber(original)~=self.first then return end
 local job={original=original,target=target,pattern=pattern,color=color,repeatWrite=pending and pending.repeatWrite,request=pending}
 handoff=job
 self.transaction,self.interrupted=true,false
 local started,reason=pcall(function()
  SetCVar(selector,target)
  record('selected partner',color)
  if handoff~=job then return end
  if self.interrupted or tonumber(GetCVar(selector))~=target then error('Partner selection interrupted') end
  local function deliver()
   if handoff==job then
    job.color=job.request.color
    job.finishing=true;finishLight(job,true)
   end
  end
  job.timer=C_Timer.NewTimer(.10,function()
   if handoff~=job then return end
   local sampled,idle=pcall(idlePair,tonumber(original),target)
   if sampled and idle then deliver() else self:CancelLightHandoff();quietSince=nil end
  end)
 end)
 if not started then finishLight(job,false,reason) end
end
local function sampleIdle(_,elapsed)
 local req=pending
 if not req then return discardPending() end
 local now=GetTime()
 if not handoff and req.nextSample and now<req.nextSample then return end
 req.nextSample=nil
 local first,second=CPAPI.GetCompanionControllerIDs()
 if first~=req.first or second~=req.second or devices.topologyDirty or ledBlocked then
  devices:CancelLightHandoff();return discardPending()
 end
 if (req.pattern and ledPattern==req.pattern and ledPartner==second) or (not req.pattern and not ledPartner) then
  return discardPending()
 end
 if req.retryAt and now<req.retryAt then
  sampler:Hide()
  quietSince=nil
  cancelRetryTimer()
  retryTimer=C_Timer.NewTimer(req.retryAt-now,function()
   retryTimer=nil
   if pending==req and not InCombatLockdown() then sampler:Show() end
  end)
  return
 end
 local sampled,idle=pcall(idlePair,first,second)
 if not sampled or not idle or low~=nil or pendingStop or elapsed>.12 then
  if not sampled then waiting('Input read failed') elseif low~=nil or pendingStop then waiting('Vibration active') elseif elapsed>.12 then waiting('Frame delay') end
  quietSince=nil;devices:CancelLightHandoff();req.nextSample=now+.04
  if (req.failures or req.retryAt) and sampled and not idle and not InCombatLockdown() and (devices.ledStatus=='Button held' or devices.ledStatus=='Raw button held' or devices.ledStatus=='Axis active' or devices.ledStatus=='Stick active') then resetAttempts() end
  return
 end
 if handoff then return end
 quietSince=quietSince or now
 waiting('Waiting for quiet interval')
 if now-quietSince<.25 then req.nextSample=math.min(now+.04,quietSince+.25);return end
 startLight(devices,req.pattern,req.color)
 if not handoff then
  if pending==req and not ledBlocked and (not req.retryAt or now>=req.retryAt) then
   retryLater(req,false)
   waiting('Route unavailable')
  end
 else quietSince=nil;waiting('Handoff active',second) end
end
function devices:QueuePartnerLight(pattern,color)
 if repeatTimer then
  if pattern==ledPattern then repeatColor=color else cancelRepeat() end
 end
 if handoff and handoff.pattern~=pattern then self:CancelLightHandoff() end
 if not CPAPI.GetCompanionControllerIDs then return end
 local first,second=CPAPI.GetCompanionControllerIDs()
 if not first or not second or ledBlocked or
    (not pattern and not ledPartner) or (pattern and ledPartner==second and ledPattern==pattern) then
  return discardPending()
 end
 if pending and pending.pattern==pattern and pending.first==first and pending.second==second then
  pending.color=color;return
 end
 cancelRetryTimer()
 if not pending then quietSince=nil end
 record('partner queued',color)
 pending={pattern=pattern,color=color,first=first,second=second}
 if not sampler then
  sampler=CreateFrame('Frame')
  sampler:SetScript('OnUpdate',sampleIdle)
 end
 if not InCombatLockdown() then sampler:Show() end
end
function devices:LightBusy(pattern)
 if handoff and handoff.pattern~=pattern then self:CancelLightHandoff() end
 return handoff~=nil
end
function devices:MirrorMotor(l,h)
 if self.transaction then return end
 if l==nil then
  if not mirrored then return end
  pendingStop=mirrored
 elseif disabled or pendingStop then return end
 if self.topologyDirty or not self.second or not self.output or #self.ids~=2 then return end
 if pendingStop and pendingStop~=self.second then return end
 -- Blizzard exposes the selector's actual writability on both clients. Check
 -- the flags for both edges so a lock is never treated as permission to write.
 local info=C_CVar and C_CVar.GetCVarInfo
 if not info or not pad.StopVibration then return end
 local readable,original,_,_,_,locked,secure,readOnly=pcall(info,selector)
 if not readable or locked~=false or secure~=false or readOnly~=false or tonumber(original)~=self.first then return end
 self.transaction,self.interrupted=true,false
 local ok=pcall(sendSecondary,self,l,h)
 local stopped=false
 if not ok then
  pcall(function()
   if tonumber(GetCVar(selector))==self.second then pad.StopVibration();stopped=true end
  end)
 end
 local recovered,matched=pcall(restore,original)
 if not recovered or not matched then recovered,matched=pcall(restore,original) end
 self.transaction=false
 if not recovered or not matched then
  disabled=true;mirrored=self.second;pendingStop=mirrored
  finding('MOTOR_RESTORE_FAILED','Primary controller selection restored',self.first)
 elseif not ok then
  if stopped then mirrored,pendingStop=nil,nil elseif mirrored then pendingStop=mirrored end
  if not self.interrupted then disabled=true;finding('MOTOR_MIRROR_FAILED','Secondary motor request returned',self.second) end
 else
  mirrored=l~=nil and self.second or nil
  pendingStop=nil
  if CPAPI.JournalRecording() then CPAPI.JournalEvent('feedback',l~=nil and 'secondary motor requested' or 'secondary stop requested',self.first,self.second) end
 end
end
function devices:Motor(l,h)
 self:CancelLightHandoff('vibration')
 if self.transaction then return end
 low,high=l,h
 if l==nil and mirrored then
  -- A failed primary stop must not prevent delivery of the secondary stop.
  local ok,err=pcall(pad.StopVibration)
  self:MirrorMotor(nil,nil)
  if not ok then error(err) end
 else
  writeMotor(l,h)
  self:MirrorMotor(l,h)
 end
end
function devices:PartnerChanged()
 mirrored,pendingStop=nil,nil
 if low~=nil then self:MirrorMotor(low,high) end
end



local queued,reattach
local function schedule(event)
	if event=='GAME_PAD_CONNECTED' or event=='GAME_PAD_DISCONNECTED' then reattach=true end
	if queued then return end
	queued=true
	RunNextFrame(function()
		queued=nil
        -- A routine scan must see the real primary, not the temporary LED target.
        -- Device removal and external reassignment cancel in the event path below.
        if handoff then
            handoff.resumeRefresh=schedule
            return
        end
		local oldFirst,oldSecond=devices.first,devices.second
		local changed=devices:Scan()
		devices.topologyDirty=nil
		if reattach then ledBlocked=nil;ledPattern=nil end
        if changed or reattach then resetAttempts() end
		if oldSecond~=devices.second then ledPartner=nil end
		local partnerOnly=not changed and oldFirst==devices.first and oldSecond~=devices.second
		changed=changed or (reattach and not partnerOnly)
		if oldSecond~=devices.second then mirrored,pendingStop=nil,nil end
		if partnerOnly then devices:PartnerChanged()
		elseif pendingStop then devices:MirrorMotor(nil,nil) end
		reattach=nil
		db:TriggerEvent('OnFeedbackRoute',changed)
	end)
end
db:RegisterCallback('Settings/companionMode',function() schedule() end)
db:RegisterCallback('OnDataLoaded',function()
	devices:Scan()
	local frame=CreateFrame('Frame')
	frame:SetScript('OnEvent',function(_,event,key)
		if event=='PLAYER_LOGOUT' then cancelRepeat();devices:CancelLightHandoff();discardPending();return end
  if event=='PLAYER_REGEN_DISABLED' then
   cancelRetryTimer();devices:CancelLightHandoff('combat');quietSince=nil;if sampler then sampler:Hide() end;return
  end
		if event=='PLAYER_REGEN_ENABLED' then
            resetAttempts()
			if pendingStop then devices:MirrorMotor(nil,nil) end
            if pending and sampler then sampler:Show() end
			return
		end
		if devices:OwnsSelectionEvent(event,key) then return end
        if handoff and (event=='PLAYER_ENTERING_WORLD' or event=='GAME_PAD_ACTIVE_CHANGED'
            or (event=='CVAR_UPDATE' and type(key)=='string' and
                (key:lower()=='gamepadsingleactiveid' or key:lower()=='gamepadenable'))) then
            devices:CancelLightHandoff()
        end
		if event=='GAME_PAD_CONNECTED' or event=='GAME_PAD_DISCONNECTED' then
			cancelRepeat();devices:CancelLightHandoff();discardPending();devices.interrupted=true;devices.topologyDirty=true
		end
		if event~='CVAR_UPDATE' or key and (key:lower()=='gamepadsingleactiveid' or key:lower()=='gamepadenable') then schedule(event) end
	end)
	CPAPI.RegisterFrameForEvents(frame,{'PLAYER_LOGOUT','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','CVAR_UPDATE','PLAYER_ENTERING_WORLD','GAME_PAD_CONNECTED','GAME_PAD_DISCONNECTED','GAME_PAD_ACTIVE_CHANGED','GAME_PAD_POWER_CHANGED'})
	reattach=true
	schedule()
end)
