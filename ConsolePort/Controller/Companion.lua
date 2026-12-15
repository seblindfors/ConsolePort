-- Local, screen-space companion. No bindings, action buttons or combat pet APIs.
local _,db=...
local view,pad,pets=db.CompanionView,C_GamePad,C_PetJournal
local frame,enabled,primary,secondary,identity,partner,previous,blocked
local temporaryPrimary,roleTimer
function CPAPI.IsTemporaryGameplayController()
	return temporaryPrimary ~= nil
end
function CPAPI.GetCompanionControllerIDs()
    if enabled and not blocked then return temporaryPrimary or primary,secondary end
end
local catalog,index,browse,mode,choice={},1,1,nil,1
local buttons,held,rawFallback={},{},{}
local moveStick,lookStick,firstSample
local x,y,facing,dash,follow=0,-45,0,0,true
local hidden,events={},{}
local dirty, missingPrimary
local knownOthers={}
local activeEvents={'PET_JOURNAL_LIST_UPDATE','NEW_PET_ADDED','PET_JOURNAL_PET_DELETED','COMPANION_UPDATE',
	'PLAYER_REGEN_ENABLED','CINEMATIC_START','CINEMATIC_STOP','PLAY_MOVIE','STOP_MOVIE',
	'LOADING_SCREEN_ENABLED','LOADING_SCREEN_DISABLED','PLAYER_ENTERING_WORLD','ENCOUNTER_END','SCENARIO_COMPLETED'}
local function saved()
	ConsolePortVRCompanion=ConsolePortVRCompanion or {}
	return ConsolePortVRCompanion
end
local function say(s) print('|cffffcf66VR Companion|r — '..s) end
local function register(e)
	if not events[e] and CPAPI.IsEventValid(e) then frame:RegisterEvent(e);events[e]=true end
end
local function unreg(e)
	if events[e] then frame:UnregisterEvent(e);events[e]=nil end
end
local function restorePet()
	local store=saved()
	if not store.dismissed or secondary then return end
	if InCombatLockdown() then register('PLAYER_REGEN_ENABLED');return end
	local id=store.dismissed;store.dismissed=nil
	if not pets.GetSummonedPetGUID() and pets.GetPetInfoByPetID(id) and pets.PetIsSummonable(id) then pets.SummonPetByGUID(id) end
end
local pendingDismiss,observedDismiss
local function dismiss()
	if not pendingDismiss or InCombatLockdown() then return end
	local id=pendingDismiss;pendingDismiss=nil
	if pets.GetSummonedPetGUID()==id then
		saved().dismissed=id
		pets.DismissSummonedPet(id)
        observedDismiss=pets.GetSummonedPetGUID()==nil
	end
end
local function showMenu()
	db.CompanionMenu:Show(mode,choice,catalog,browse,follow)
end
-- Keep temporary appearances separate from the owner's chosen pet.
local flyingFamily, undeadFamily, aquaticFamily = 3, 4, 9
local phasePets, activeFamily, nextStateCheck = {}, nil, 0
local function refreshAppearance()
    local pet = catalog[index]
    if activeFamily then
        local chosen, matches = nil, 0
        for _, candidate in ipairs(catalog) do
            if candidate.family == activeFamily then
                if candidate.id == phasePets[activeFamily] then
                    chosen = candidate
                    break
                end
            end
        end
        if not chosen then
            for _, candidate in ipairs(catalog) do
                if candidate.family == activeFamily then
                    matches = matches + 1
                    if math.random(matches) == 1 then chosen = candidate end
                end
            end
        end
        phasePets[activeFamily] = chosen and chosen.id
        pet = chosen or pet
    end
    local old = view.pet
    if old ~= pet and (not old or not pet or old.id ~= pet.id or old.display ~= pet.display
        or old.name ~= pet.name or old.quality ~= pet.quality or old.favorite ~= pet.favorite) then
        view:Select(pet)
    end
end
local function updateAppearanceState(now)
    if now < nextStateCheck then return end
    nextStateCheck = now + .2
    local dead = CPAPI.Gameplay.dead()
    local flying = CPAPI.Gameplay.flying()
    local swimming = CPAPI.Gameplay.swimming()
    if not dead then phasePets[undeadFamily] = nil end
    if not flying then phasePets[flyingFamily] = nil end
    if not swimming then phasePets[aquaticFamily] = nil end
    local family = dead and undeadFamily or flying and flyingFamily or swimming and aquaticFamily or nil
    if family ~= activeFamily then
        activeFamily = family
        refreshAppearance()
    end
end
local function selectPet(i)
	index=i; browse=i
	local pet=catalog[i]
	if pet then saved().pet=pet.id end
	refreshAppearance()
end
local function rebuild()
	local store=saved()
	local browsing=catalog[browse] and catalog[browse].id
	local ids=pets.GetOwnedPetIDs()
	if not ids then return end
	wipe(catalog)
	for _,id in ipairs(ids) do
		local species,custom,_,_,_,display,fav,name,icon,family=pets.GetPetInfoByPetID(id)
		if species and (not display or display==0) and pets.GetDisplayIDByIndex then display=pets.GetDisplayIDByIndex(species,1) end
		if species and display and display>0 then
			catalog[#catalog+1]={id=id,species=species,name=custom or name or tostring(species),favorite=fav,
				speciesName=name,family=family or 0,display=display,icon=icon,quality=pets.GetPetStats and select(5,pets.GetPetStats(id))}
		end
	end
	table.sort(catalog,function(a,b) if a.name==b.name then return a.id<b.id end return a.name<b.name end)
	local selected,preview=1,nil
	for i,p in ipairs(catalog) do
		if p.id==store.pet then selected=i end
		if p.id==browsing then preview=i end
	end
	selectPet(selected)
	browse=preview or selected
	showMenu()
end
local function cycle(i,delta,n) return n>0 and ((i-1+delta)%n)+1 or 1 end
local function menu(m)
	mode=m;browse=index;choice=1;showMenu()
end
-- Render a trailing berth in the screen plane around the player's foot position.
local side,trailX,trailY=1,0,1
local function readable(value)
    if CPAPI.Scrub then return CPAPI.Scrub(value) end
    return value
end
local function berth()
    local radius=view.actor:GetWidth()*.5
    local zoom=GetCameraZoom and readable(GetCameraZoom()) or 15
    local scale=math.max(.85,math.min(1.35,1.35-zoom*.021))
    local lateral=radius*(1.4+.60*(view.model.widthRatio or .75))*scale
    local depth=radius*(.8+.35*(view.model.heightRatio or .75))*scale
    return lateral,depth
end
local function recall()
    trailX,trailY=0,1
    local lateral,depth=berth()
    x,y=side*lateral*.55,-depth-lateral*.62;dash=0
    view.actor:SetPoint('CENTER',UIParent,'CENTER',x,y)
end
local function button(key,now)
	CPAPI.JournalInput(key,secondary,false)
	if key=='PAD5' or key=='PADFORWARD' then menu(not mode and 'pets' or nil);return end
	if key=='PADLTRIGGER' then menu(mode~='emote' and 'emote' or nil);return end
	if mode then
		if key=='PAD2' then if mode=='collection' then mode='pets' else menu(nil) end
        elseif key=='PAD4' and mode=='pets' then mode='collection'
        elseif mode=='collection' and (key=='PADLSHOULDER' or key=='PADRSHOULDER') then browse=math.max(1,math.min(#catalog,browse+(key=='PADLSHOULDER' and -18 or 18)))
		elseif key=='PAD1' then
			if mode=='emote' then view:Emote(choice,now) else selectPet(browse) end
			menu(nil)
		elseif key=='PADDDOWN' or key=='PADDUP' then
			local d=key=='PADDDOWN' and -1 or 1
			if mode=='collection' then browse=math.max(1,math.min(#catalog,browse-d*6))
			elseif mode=='emote' then choice=cycle(choice,d,5) end
		elseif key=='PADDLEFT' or key=='PADDRIGHT' then
			local d=key=='PADDLEFT' and -1 or 1
			if mode~='emote' then browse=cycle(browse,d,#catalog) elseif mode=='emote' then choice=cycle(choice,d,5) end
		elseif key=='PAD3' then follow=not follow end
		showMenu();return
	end
	if key=='PAD1' then view:Ability(1,now)
	elseif key=='PAD3' then view:Ability(2,now)
	elseif key=='PAD2' then view:Ability(3,now)
	elseif key=='PAD4' then view:Ability(4,now)
	elseif key=='PADRTRIGGER' then view:Ability(5,now)
	elseif key=='PADLSHOULDER' then view:Animate(37);view.animEnd=now+.6
	elseif key=='PADRSHOULDER' then dash=now+.32
	elseif key=='PADDUP' then follow=not follow;view.help:SetText(follow and 'Follow on' or 'Follow off')
	elseif key=='PADDDOWN' then recall()
	elseif key=='PADDLEFT' or key=='PADDRIGHT' then menu('pets');browse=cycle(index,key=='PADDLEFT' and -1 or 1,#catalog);showMenu() end
end
local function axis(stick)
	if not stick then return 0,0,0 end
	local a,b=stick.x,stick.y
	local len=math.sqrt(a*a+b*b)
	if len<=.16 then return 0,0,0 end
	local speed=math.min(1,(len-.16)/.84)
	return a/len*speed,b/len*speed,speed
end
-- Sample only while following a moving character, on the existing animation callback.
-- Mapped primary movement gives screen-relative strafe/backpedal intent. When the
-- stick is idle, use actual player displacement for keyboard movement and autorun.
local travelX,travelY,nextSample=0,1,0
local oldNorth,oldWest,oldMap
local function resetTravel()
 travelX,travelY,nextSample=0,1,0
 oldNorth,oldWest,oldMap=nil,nil,nil
end
local function travelDirection(now,heading)
 if now<nextSample then return travelX,travelY end
 nextSample=now+.08
 local state=primary and pad.GetDeviceMappedState(primary)
 local stick=state and state.sticks and state.sticks[moveStick]
 local sx,sy,strength=axis(stick)
 local dx,dy
 if strength>.05 then
  dx,dy=sx/strength,sy/strength
  oldNorth,oldWest,oldMap=nil,nil,nil
 elseif UnitPosition and heading then
  local ok,n,w,_,map=pcall(UnitPosition,'player')
  if ok then
   n,w,map=readable(n),readable(w),readable(map)
   if n and w and oldNorth and oldMap==map then
    local dn,dw=n-oldNorth,w-oldWest
    local len=math.sqrt(dn*dn+dw*dw)
    if len>.01 and len<20 then
     local sn,cs=math.sin(heading),math.cos(heading)
     dx,dy=(dn*sn-dw*cs)/len,(dn*cs+dw*sn)/len
    end
   end
   oldNorth,oldWest,oldMap=n,w,map
  end
 end
 travelX,travelY=dx or 0,dy or 1
 return travelX,travelY
end

local function animate(_,elapsed)
	if dirty then dirty=nil;rebuild() end
	local state=pad.GetDeviceMappedState(secondary)
	if not state then firstSample=true;return end
	local now=GetTime()
    updateAppearanceState(now)
    view.model:CheckLoad(now)
	for i,down in ipairs(state.buttons) do
		if down and not held[i] and not firstSample and buttons[i] then button(buttons[i],now) end
		held[i]=down
	end
	    if next(rawFallback) then
        local raw=pad.GetDeviceRawState(secondary)
        if raw then
            for index,key in pairs(rawFallback) do
                local down=raw.rawButtons[index]
                if down and not held[key] and not firstSample then button(key,now) end
                held[key]=down
            end
        end
    end
    firstSample=false
    local a,b,speed=axis(state.sticks[moveStick])
	local u,v,turn=axis(state.sticks[lookStick])
	if mode then
		db.CompanionMenu:Place()
        if mode=='emote' and speed>.65 then
			local nextChoice=1+(math.floor(math.atan2(a,b)*5/(2*math.pi)+.5)%5)
			if nextChoice~=choice then choice=nextChoice;showMenu() end
		end
		a,b,speed,turn=0,0,0,0
	end
	local dt=math.min(elapsed,.1)
	local distance=(dash>now and 520 or 170)*dt
	if dash>now and speed==0 then a,b=math.cos(facing),math.sin(facing) end
	local oldX,oldY=x,y
	x,y=x+a*distance,y+b*distance
	local playerSpeed=0
    local mx,my=0,1
    if not mode and follow and speed==0 and dash<=now then
        playerSpeed=GetUnitSpeed and readable(GetUnitSpeed('player')) or 0
        local heading=GetPlayerFacing and readable(GetPlayerFacing())
        if playerSpeed>.1 then
            mx,my=travelDirection(now,heading)
            trailX,trailY=mx,my
        else
            resetTravel()
        end
        local lateral,depth=berth()
        -- Right-of-travel plus behind-travel, projected onto the ground plane.
        local tx=lateral*(side*.55*trailY-trailX)
        local ty=lateral*(-side*.55*trailX-trailY)
        local px,py=x,(y+depth)/.62
        local radius=math.sqrt(px*px+py*py)
        local goalRadius=math.sqrt(tx*tx+ty*ty)
        local angle=math.atan2(py,px)
        local delta=math.atan2(ty,tx)-angle
        delta=math.atan2(math.sin(delta),math.cos(delta))
        if math.abs(delta)*goalRadius>1 or math.abs(goalRadius-radius)>1 then
            local blend=1-math.exp(-dt*5)
            angle=angle+delta*blend
            radius=radius+(goalRadius-radius)*blend
            x,y=radius*math.cos(angle),-depth+.62*radius*math.sin(angle)
        end
    else
        resetTravel()
        if math.abs(x)>20 then side=x>0 and 1 or -1 end
	end
	local radius=view.actor:GetWidth()*.5
	local w=math.max(0,UIParent:GetWidth()*.5-radius)
	local h=math.max(0,UIParent:GetHeight()*.5-radius)
	x,y=math.max(-w,math.min(w,x)),math.max(-h,math.min(h,y))
	local following=math.abs(oldX-x)+math.abs(oldY-y)>dt*3 and not mode and follow and speed==0 and dash<=now
	if turn>0 or speed>0 or following or playerSpeed>.1 then
		local angle=turn>0 and math.atan2(v,u) or playerSpeed>.1 and math.atan2(my,mx) or following and math.atan2(trailY,trailX) or speed>0 and math.atan2(b,a) or math.pi*.5
		facing=facing+math.atan2(math.sin(angle-facing),math.cos(angle-facing))*math.min(1,dt*18)
		view.model:Face(facing + math.pi*.5)
	end
	if oldX~=x or oldY~=y then view.actor:SetPoint('CENTER',UIParent,'CENTER',x,y) end
	if view.pet and now>=(view.animEnd or 0) then
		local moving=playerSpeed>.1 or speed>.05 or math.abs(oldX-x)+math.abs(oldY-y)>.08
		local anim=moving and ((speed>.75 or playerSpeed>4 or (oldX-x)^2+(oldY-y)^2>(dt*135)^2) and 5 or 4) or 0
		if moving and IsSwimming and IsSwimming() then anim=42
		elseif moving and IsFlying and IsFlying() then anim=234
		elseif moving and IsMounted and IsMounted() then anim=5 end
		view:Animate(anim)
	end
	view:DrawEffects(now)
end
local function visibility()
	if not secondary then return end
	firstSample=true
	view.root:SetShown(not next(hidden))
end
local panelEvents={'UIParentPanelManager.ShowUIPanel','UIParentPanelManager.HideUIPanel','UIParentPanelManager.ForcePanelHide'}
local majorPanels={'WorldMapFrame','CollectionsJournal','PlayerSpellsFrame','AuctionHouseFrame','GameMenuFrame'}
local function panelsChanged(_,frameClosing)
    hidden.panel=nil
    for _,name in ipairs(majorPanels) do
        local panel=_G[name]
        if panel and panel~=frameClosing and panel:IsShown() then hidden.panel=true;break end
    end
    visibility()
end
local function suspend()
	if not secondary then return end
	CPAPI.JournalState('companion','partner',false)
	wipe(phasePets);activeFamily=nil;nextStateCheck=0
	secondary=nil;pendingDismiss=nil;observedDismiss=nil;dirty=nil
	if EventRegistry then for _,event in ipairs(panelEvents) do EventRegistry:UnregisterCallback(event,view) end end
    view.root:SetScript('OnUpdate',nil);view.root:Hide();view:ResetEffects()
	view.model:Clear();db.CompanionMenu.panel:Hide();view.pet=nil;wipe(catalog);wipe(held);mode=nil
	for _,e in ipairs(activeEvents) do unreg(e) end
	restorePet()
end
local function fingerprint(raw)
	return raw.vendorID..'/'..raw.productID..'/'..raw.name
end
-- Device IDs can change between sessions. Only a unique matching physical
-- controller, or the one identified alone during this session, can own P1.
local confirmedID, otherMatchingIDs=nil,{}
local function rememberedDevice(ids, physical)
    local pref=ConsolePortVRMainGamepad
    local match, count=nil,0
    for _,id in ipairs(ids) do
        local raw=physical[id]
        if raw and fingerprint(raw)==pref.identity and not otherMatchingIDs[id] then
            match=id; count=count+1
        end
    end
    if confirmedID and physical[confirmedID] and fingerprint(physical[confirmedID])==pref.identity then
        for _,id in ipairs(ids) do
            if id~=confirmedID and physical[id] and fingerprint(physical[id])==pref.identity then
                otherMatchingIDs[id]=true
            end
        end
        return confirmedID
    end
    confirmedID=nil
    if count==1 then return match end
end

local function activate(id,raw)
	if secondary==id and partner==fingerprint(raw) then return end
    local state=pad.GetDeviceMappedState(id)
    if not state then suspend();return end
	suspend()
	secondary=id;partner=fingerprint(raw)
	CPAPI.JournalState('companion','partner',id)
	if id==primary then CPAPI.JournalFinding('companion','DEVICE_COLLISION','Distinct primary and partner runtime IDs',id,'confirmed failure','Companion.activate','critical') end
	view:Create();view:Select(nil);resetTravel();recall();follow=true;firstSample=true
	view.actor:SetPoint('CENTER',UIParent,'CENTER',x,y)
	wipe(buttons);wipe(rawFallback);moveStick,lookStick=nil,nil
	for i=1,#state.buttons do buttons[i]=pad.ButtonIndexToBinding(i-1) end
	    -- Use a raw button only if the device profile explicitly maps it and
    -- the native mapped array omits that logical button.
    if pad.GetConfig and pad.ButtonIndexToConfigName and pad.ButtonBindingToIndex then
        local config=pad.GetConfig(raw)
        for _,key in ipairs({'PAD1','PAD2','PAD3','PAD4','PAD5','PADFORWARD','PADLTRIGGER','PADRTRIGGER','PADLSHOULDER','PADRSHOULDER','PADDUP','PADDDOWN','PADDLEFT','PADDRIGHT'}) do
            local i=pad.ButtonBindingToIndex(key)
            if i and i>=0 and state.buttons[i+1]==nil then
                local name=pad.ButtonIndexToConfigName(i)
                for _,mapping in ipairs(config and config.rawButtonMappings or {}) do
                    if name and mapping.button==name then rawFallback[mapping.rawIndex+1]=key;break end
                end
            end
        end
    end
    for i=1,#state.sticks do
		local name=pad.StickIndexToConfigName(i-1)
		if name=='Movement' then moveStick=i elseif name=='Camera' then lookStick=i end
	end
	for _,e in ipairs(activeEvents) do register(e) end
	pendingDismiss=pets.GetSummonedPetGUID()
	dismiss();rebuild()
	hidden.cursor=db.Cursor and db.Cursor.IsShown and db.Cursor:IsShown() or nil
	    hidden.cinematic=CinematicFrame and CinematicFrame:IsShown() or nil
    hidden.loading=nil
    if EventRegistry then
        EventRegistry:RegisterCallback(panelEvents[1],function(_,panel)
            for _,name in ipairs(majorPanels) do if panel and panel==_G[name] then hidden.panel=true;visibility();return end end
        end,view)
        for i=2,#panelEvents do EventRegistry:RegisterCallback(panelEvents[i],panelsChanged,view) end
    end
    view.root:SetScript('OnUpdate',animate);panelsChanged()
	say('Player 2 connected.')
end
local function restoreInput()
	local prior=previous;previous=nil
	if prior and tonumber(GetCVar('GamePadSingleActiveID'))==primary then SetCVar('GamePadSingleActiveID',prior) end
	if ConsolePortVRCompanion then ConsolePortVRCompanion.lease=nil end
end
local explicitEnable,waitingReason
local function waiting(message)
    if waitingReason~=message then say(message);waitingReason=message end
end
local reconcile
local function retryRole()
	if roleTimer then return end
	roleTimer=C_Timer.NewTimer(.25,function()
		roleTimer=nil
		if enabled or ConsolePortVRMainGamepad then reconcile() end
	end)
end
local function selectRole(id,physical)
	if tonumber(GetCVar('GamePadSingleActiveID'))==id then return true end
	if InCombatLockdown() then register('PLAYER_REGEN_ENABLED');return end
	for device,raw in pairs(physical) do
		local state=pad.GetDeviceMappedState(device)
		if not state or not state.buttons or not state.sticks then retryRole();return end
		for i,value in ipairs(state.axes or {}) do
			local name=pad.AxisIndexToConfigName and pad.AxisIndexToConfigName(i-1)
			if (name=='LTrigger' or name=='RTrigger') and math.abs(value)>.04 then retryRole();return end
		end
		for _,down in ipairs(state.buttons) do if down then retryRole();return end end
		for _,down in ipairs(raw.rawButtons or {}) do if down then retryRole();return end end
		for i,stick in ipairs(state.sticks) do
			local kind=pad.StickIndexToConfigName(i-1)
			if (kind=='Movement' or kind=='Camera' or kind=='Left' or kind=='Right') and
				stick.x*stick.x+stick.y*stick.y>.08*.08 then retryRole();return end
		end
	end
	SetCVar('GamePadSingleActiveID',id)
	if tonumber(GetCVar('GamePadSingleActiveID'))~=id then
		CPAPI.JournalFinding('controller','ROLE_SELECTION_FAILED','Requested gameplay controller selected',id,'confirmed failure','Companion.selectRole','warning')
		return
	end
	return true
end
local function updateAssignment()
	if blocked and not ConsolePortVRMainGamepad then return end
	local ids,physical=pad.GetAllDeviceIDs(),{}
	local combined=pad.GetCombinedDeviceID()
	for _,id in ipairs(ids) do
		if id~=combined then
			local raw=pad.GetDeviceRawState(id)
			if raw then physical[id]=raw end
		end
	end
	local configured=tonumber(GetCVar('GamePadSingleActiveID'))
	local only=next(physical)
	local pref=ConsolePortVRMainGamepad
	local expected=pref and pref.identity or identity or (enabled and saved().primaryDevice)
	local expectedID=confirmedID or primary or (pref and pref.id) or (enabled and saved().primaryID)
	local lone=only and not next(physical,only)
	if lone and expected and (fingerprint(physical[only])~=expected or knownOthers[only] or otherMatchingIDs[only] or (expectedID and expectedID~=only) or temporaryPrimary==only) then
		suspend()
		if selectRole(only,physical) and temporaryPrimary~=only then
			temporaryPrimary=only
			CPAPI.JournalState('controller','temporaryPrimary',only)
		end
		return
	end
	if temporaryPrimary then
		local match
		for id,raw in pairs(physical) do
			if id~=temporaryPrimary and fingerprint(raw)==expected then
				if match then return end
				match=id
			end
		end
		if not match or not selectRole(match,physical) then return end
		temporaryPrimary=nil
		confirmedID=match
		if previous and saved().lease then saved().lease.id=match end
		if enabled then primary,identity,missingPrimary=match,expected,nil end
		configured=match
		CPAPI.JournalState('controller','temporaryPrimary',false)
	end
    if ConsolePortVRMainGamepad then
        local id=rememberedDevice(ids,physical)
        if not id then
            suspend()
            if enabled then waiting('Main gamepad unavailable or ambiguous. Connect it alone to identify it.') end
            return
        end
        if configured~=id then
            suspend()
            if not selectRole(id,physical) then return end
            if tonumber(GetCVar('GamePadSingleActiveID'))~=id then
                suspend();waiting('WoW could not select the main gamepad.');return
            end
        end
        confirmedID=id
        ConsolePortVRMainGamepad.id=id
        if not enabled then return end
        if primary~=id then suspend();partner=nil;wipe(knownOthers) end
        primary,identity,configured=id,ConsolePortVRMainGamepad.identity,id
        previous,blocked,missingPrimary=nil,nil,nil
        saved().lease=nil
    elseif not enabled then return end
	if previous and configured==0 and (not physical[primary] or fingerprint(physical[primary])==identity) then
        -- Combined input cannot coexist with a running second-player session.
        SetCVar('GamePadSingleActiveID',primary)
        configured=tonumber(GetCVar('GamePadSingleActiveID'))
    end
    if previous and configured~=primary then
        suspend();previous=nil;if ConsolePortVRCompanion then ConsolePortVRCompanion.lease=nil end;blocked=true
		say('Device assignment changed externally. Toggle Companion Mode to reassign.');return
	end
	if not primary then
        if configured and configured~=0 then
            if physical[configured] then primary=configured end
        else
            local preferred=saved().primaryDevice
            local candidate
            for id,raw in pairs(physical) do
                if not preferred or fingerprint(raw)==preferred then
                    if candidate then candidate=nil;break end
                    candidate=id
                end
            end
            primary=candidate
            if not primary and explicitEnable then
                local active=pad.GetActiveDeviceID()
                if physical[active] then primary=active end
            end
        end
        if not primary then
            local last=saved().primaryID
            if configured==0 and saved().primaryDevice and last and last~=combined and last~=0 and not physical[last] and next(physical) then
                primary,identity=last,saved().primaryDevice
                SetCVar('GamePadSingleActiveID',last)
                if tonumber(GetCVar('GamePadSingleActiveID'))==last then
                    previous='0';saved().lease={id=last,prior=previous}
                else primary=nil end
            end
            if not primary then
                waiting('Companion suspended: select your primary controller under Device Selection, or connect it first.')
                return
            end
        end
        if physical[primary] then identity=fingerprint(physical[primary]) end
        saved().primaryDevice=identity
	end
	if not physical[primary] or fingerprint(physical[primary])~=identity then
		missingPrimary=true
        suspend()
        -- Combined input would route the remaining companion pad into gameplay.
        -- Keep the primary lease until reconnection or intentional deactivation.
        waiting('Primary controller unavailable. Companion suspended until it reconnects.')
		-- Never promote the surviving second player. Only reattach a unique
		-- matching primary identity; identical replacements require explicit reassignment.
		local replacement
		for id,raw in pairs(physical) do
			if fingerprint(raw)==identity and (partner~=identity or not knownOthers[id]) then
				if partner==identity then blocked=true;say('Primary identity is ambiguous. Toggle Companion Mode using the intended primary controller.');return end
                if replacement then return end
				replacement=id
			end
		end
		if not replacement then return end
		primary=replacement
		if previous then
            SetCVar('GamePadSingleActiveID',primary)
            if tonumber(GetCVar('GamePadSingleActiveID'))~=primary then primary=saved().lease.id;return end
            if tonumber(previous)==saved().lease.id then
                previous=tostring(primary)
                saved().lease.prior=previous
            end
            saved().lease.id=primary
        end
	end
	if missingPrimary and partner==identity then
		blocked=true;say('Identical controllers reconnected. Toggle Companion Mode with the primary controller to confirm assignment.');return
	end
	missingPrimary=nil
    saved().primaryID=primary
    waitingReason=nil
    wipe(knownOthers);for id in pairs(physical) do if id~=primary then knownOthers[id]=true end end
	local nextID
	if secondary and physical[secondary] and fingerprint(physical[secondary])==partner then nextID=secondary
	else
		for _,id in ipairs(ids) do
			if id~=primary and physical[id] and pad.GetDeviceMappedState(id) then
				nextID=nextID or id
				if fingerprint(physical[id])==partner then nextID=id;break end
			end
		end
	end
	if not nextID then suspend();return end
	if not previous and not ConsolePortVRMainGamepad then
		local value=GetCVar('GamePadSingleActiveID')
		SetCVar('GamePadSingleActiveID',primary)
		if tonumber(GetCVar('GamePadSingleActiveID'))~=primary then suspend();say('Native input isolation unavailable.');return end
		previous=value;saved().lease={id=primary,prior=value}
	end
	activate(nextID,physical[nextID])
end
local assigning=false
reconcile=function()
    if assigning then return end
    if CPAPI.FeedbackDevices and CPAPI.FeedbackDevices.transaction then retryRole();return end
    assigning=true
    local oldPrimary,oldSecondary,oldTemporary=primary,secondary,temporaryPrimary
    local ok,err=pcall(updateAssignment)
    assigning=false
    if ok and (oldPrimary~=primary or oldSecondary~=secondary or oldTemporary~=temporaryPrimary) then
        CPAPI.JournalState('controller','assignedPrimary',temporaryPrimary or primary)
        CPAPI.JournalState('controller','assignedCompanion',secondary)
        if EventRegistry then EventRegistry:TriggerEvent('ConsolePort.GamepadRolesChanged') end
    end
    if not ok then
        suspend();blocked=true
        say('Companion suspended after an assignment error. Disable Companion Mode to restore native input.')
        geterrorhandler()(err)
    end
end
local function onEvent(_,event,...)
	local route=CPAPI.FeedbackDevices
	if route and route.transaction then
		if route:OwnsSelectionEvent(event,...) then return end
		if event=='GAME_PAD_CONNECTED' or event=='GAME_PAD_DISCONNECTED' then
			route.interrupted=true
			local arg=...
			RunNextFrame(function() onEvent(_,event,arg) end)
			return
		end
	end
	if event=='PLAYER_LOGOUT' then
        if route then route:CancelLightHandoff() end
        suspend();restoreInput();return
    end
	if event=='PLAYER_REGEN_ENABLED' then
		if secondary then dismiss() else restorePet();unreg(event);if enabled or ConsolePortVRMainGamepad then reconcile() end end
	elseif event=='GAME_PAD_CONNECTED' or event=='GAME_PAD_DISCONNECTED' or event=='GAME_PAD_ACTIVE_CHANGED' then
        if event=='GAME_PAD_DISCONNECTED' then
            local departed=tonumber((...))
            if departed then
                otherMatchingIDs[departed]=nil
                if confirmedID==departed then confirmedID=nil end
            end
        end
        reconcile()
	elseif event=='CVAR_UPDATE' then
		local key=...
		if key and key:lower()=='gamepadsingleactiveid' then
            local selected=tonumber(GetCVar(key))
            if previous and selected~=primary then reconcile()
            elseif not previous and not primary then
                -- An explicit settings selection can resolve an ambiguous startup.
                reconcile()
            end
        end
	elseif event=='COMPANION_UPDATE' then
		local pet=pets.GetSummonedPetGUID()
		if not pet then observedDismiss=true
        elseif observedDismiss or pet~=saved().dismissed then saved().dismissed=nil end
		if pet~=pendingDismiss then pendingDismiss=nil end
	elseif event=='ENCOUNTER_END' then
		if select(5,...)==1 and view.root:IsVisible() then view:Celebrate(GetTime()) end
	elseif event=='SCENARIO_COMPLETED' then
		if view.root:IsVisible() then view:Celebrate(GetTime()) end
	elseif event=='CINEMATIC_START' or event=='CINEMATIC_STOP' then hidden.cinematic=event=='CINEMATIC_START' or nil;visibility()
	elseif event=='PLAY_MOVIE' or event=='STOP_MOVIE' then firstSample=true -- MovieFrame hides UIParent for the duration of playback.
	elseif event=='LOADING_SCREEN_ENABLED' then hidden.loading=true;visibility()
	elseif event=='PLAYER_ENTERING_WORLD' or event=='LOADING_SCREEN_DISABLED' then hidden.loading=nil;hidden.movie=nil;visibility()
	else dirty=true end
end
local function watchMainGamepad()
    if not ConsolePortVRMainGamepad then return end
    if not frame then frame=CreateFrame('Frame');frame:SetScript('OnEvent',onEvent) end
    register('GAME_PAD_CONNECTED');register('GAME_PAD_DISCONNECTED')
end

function CPAPI.SetSoleMainGamepad()
    if not (pad and pad.GetAllDeviceIDs and pad.GetCombinedDeviceID and pad.GetDeviceRawState) then
        return false,'Gamepad identification is unavailable.'
    end
    local chosen,device
    local combined=pad.GetCombinedDeviceID()
    for _,id in ipairs(pad.GetAllDeviceIDs() or {}) do
        if id~=0 and id~=combined then
            if chosen then return false,'Connect only your main gamepad, then press again.' end
            chosen,device=id,pad.GetDeviceRawState(id)
        end
    end
    if not chosen or not device or not device.name or not device.vendorID or not device.productID then
        return false,'Connect one identifiable gamepad, then press again.'
    end
    assigning=true
    local ok=pcall(SetCVar,'GamePadSingleActiveID',chosen)
    assigning=false
    if not ok or tonumber(GetCVar('GamePadSingleActiveID'))~=chosen then
        return false,'WoW could not select this gamepad.'
    end
    wipe(otherMatchingIDs);confirmedID=chosen
    ConsolePortVRMainGamepad={identity=fingerprint(device),id=chosen}
    previous,blocked=nil,nil
    saved().lease=nil
    watchMainGamepad();reconcile()
    return true,('Main gamepad saved: %s (ID %d).'):format(device.name,chosen)
end

function CPAPI.ForgetMainGamepad()
    ConsolePortVRMainGamepad,confirmedID=nil,nil;wipe(otherMatchingIDs)
    if frame and not enabled then unreg('GAME_PAD_CONNECTED');unreg('GAME_PAD_DISCONNECTED') end
end

local function configure(fromUser)
	local on=db('companionMode')
	if on==enabled then return end
	if not on then
        if roleTimer then roleTimer:Cancel();roleTimer=nil end
        temporaryPrimary=nil
        if CPAPI.FeedbackDevices then CPAPI.FeedbackDevices:CancelLightHandoff() end
		suspend();restoreInput()
		if frame then frame:UnregisterAllEvents();wipe(events);if saved().dismissed then register('PLAYER_REGEN_ENABLED') end end
		primary,identity,partner,enabled,blocked=nil,nil,nil,false,nil
		missingPrimary,waitingReason=nil,nil;wipe(knownOthers);wipe(hidden);watchMainGamepad();return
	end
	if not (CPAPI.IsModernVersion and pad and pad.GetCombinedDeviceID and pad.GetActiveDeviceID and pad.GetAllDeviceIDs
		and pad.GetDeviceMappedState and pad.GetDeviceRawState and pad.ButtonIndexToBinding and pad.StickIndexToConfigName
		and pets and pets.GetOwnedPetIDs and pets.GetPetInfoByPetID and pets.GetSummonedPetGUID and pets.DismissSummonedPet
		and pets.SummonPetByGUID and pets.PetIsSummonable and GetCVar('GamePadSingleActiveID')) then
		say('This client lacks a required controller or pet collection API.');return
	end
	enabled=true
	if not frame then frame=CreateFrame('Frame');frame:SetScript('OnEvent',onEvent) end
	for _,e in ipairs({'GAME_PAD_CONNECTED','GAME_PAD_DISCONNECTED','GAME_PAD_ACTIVE_CHANGED','CVAR_UPDATE','PLAYER_LOGOUT'}) do register(e) end
    explicitEnable=fromUser
    reconcile()
    explicitEnable=nil
	if not secondary then say('Waiting for two physical controllers. Use the primary controller first.') end
end
db:RegisterCallback('OnCursorShow',function() if enabled then hidden.cursor=true;visibility() end end)
db:RegisterCallback('OnCursorHide',function() if enabled then hidden.cursor=nil;visibility() end end)
db:RegisterCallback('OnDataLoaded',function()
	local store=ConsolePortVRCompanion
    if store then store.scale=nil end
	if store and store.lease then
		if tonumber(GetCVar('GamePadSingleActiveID'))==store.lease.id then SetCVar('GamePadSingleActiveID',store.lease.prior) end
		store.lease=nil
	end
	if store and store.dismissed and pets and pets.GetSummonedPetGUID and pets.PetIsSummonable and pets.SummonPetByGUID then
		frame=CreateFrame('Frame');frame:SetScript('OnEvent',onEvent);restorePet()
	end
	configure()
    if ConsolePortVRMainGamepad then watchMainGamepad();reconcile() end
end)
db:RegisterCallback('Settings/companionMode',function() configure(true) end)
