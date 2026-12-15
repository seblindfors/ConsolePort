local _, db = ...
if not (CPAPI.HasGamepadLight or CPAPI.HasGamepadVibration or CPAPI.HasGamepadBattery) then return end

local pad, clean = C_GamePad, CPAPI.Scrub
local function connected()
	return CPAPI.FeedbackDevices.output
end

local function cancel(timer)
	if timer then timer:Cancel() end
end

-- r, g, b, cycle in seconds. Reuse the sixteen brightness levels per color.
local white = {1, 1, 1, 4}
local alliance = {0, 0, 1, 4}
local horde = {.86, .078, .235, 4}
local cyan = {0, 1, 1, 4}
local combatColor = {1, .34, 0, 0}
local health = {1, 0, 0, .8}
local purple = {.65, 0, 1, .8}
local green = {0, 1, .12, 4}
local yellow = {1, .8, 0, 8}
local pink = {1, .12, .55, 1.8}
local ghost = {.84, .88, .92, 4}
local stealth = {.19, .025, .33, 5}
local rested = {1, .63, .09, 4}
local surface = {.22, .67, 1, 4}
local sky = {.48, .72, 1, 0}
local revived = {1, .75, .15, 1.2}
local portal = {.55, .08, 1, 1}
local hearth = {.12, .72, .9, 0}
local portalUntil, castStart, castEnd, hearthGuid, exitAt, welcomeAt, welcomePending, welcomeSeen
local function factionLight(faction)
	return faction == 'Alliance' and alliance or faction == 'Horde' and horde or white
end
local wasDead, reviveUntil, swimming, gliding, speed
local function flight()
	local active, velocity = CPAPI.Gameplay.gliding()
	return active or false, velocity or 0
end
local lightFrame, lit, animation, pattern, lastColor, start, waterCheck, submerged
local configureTravel
local loading
local interval, flightBrightness

-- Cache colors per pattern, brightness step and native power category.
local ceilings = {
	[alliance]=.4, [horde]=.4, [white]=.4, [combatColor]=.65, [health]=1, [purple]=.8,
	[green]=.4, [cyan]=.4, [yellow]=.15, [stealth]=.2, [pink]=.3, [ghost]=.4,
	[rested]=.32, [surface]=.38, [sky]=.45, [revived]=.55, [portal]=.5, [hearth]=.4,
}
local stateNames={
	[white]='neutral',[alliance]='alliance',[horde]='horde',[cyan]='underwater',[combatColor]='combat',[health]='low health',
	[purple]='low mana',[green]='mounted',[yellow]='AFK',[pink]='critical battery',[ghost]='dead',[stealth]='stealth',
	[rested]='rested',[surface]='swimming',[sky]='gliding',[revived]='revived',[portal]='portal',[hearth]='hearth'
}
local backgroundScale = { [0]=1, .85, .67, .5 }
local tier = 0
local function powerTier()
	local levels = Enum and Enum.GamePadPowerLevel
	local value = levels and CPAPI.FeedbackDevices:Power(CPAPI.FeedbackDevices.first)
	if value ~= nil and levels then
		if value == levels.Critical then return 3 end
		if value == levels.Low then return 2 end
		if value == levels.Medium then return 1 end
	end
	return 0
end

local function resetLightAnimation(keepTravelState)
	cancel(animation)
	if not keepTravelState then
		portalUntil, castStart, castEnd, hearthGuid, exitAt, welcomeAt = nil,nil,nil,nil,nil,nil
	end
	animation, pattern, lastColor, interval = nil, nil, nil, nil
end
local function clearLight()
 CPAPI.FeedbackDevices:CancelLightHandoff()
 resetLightAnimation()
 if lit then
  pad.ClearLedColor()
  if CPAPI.JournalLedDelivery then CPAPI.JournalLedDelivery('primary clear returned') end
  lit=nil
 end
	CPAPI.FeedbackDevices:QueuePartnerLight(nil,nil)
end

local function paint(time,transition)
	if CPAPI.FeedbackDevices:LightBusy(pattern) then return end
	local step = 15
	if pattern == hearth and castEnd then
		step = math.floor(15*math.max(0,math.min(1,(time-castStart)/(castEnd-castStart)))+.5)
	elseif pattern == sky then
		local target = 3 + 12 * math.min(1, math.max(0, speed or 0) / 100)
		flightBrightness = flightBrightness and flightBrightness + (target-flightBrightness)*.45 or target
		step = math.floor(flightBrightness+.5)
	elseif pattern[4] > 0 then
		local phase = ((time - start) / pattern[4]) % 1
		if pattern == pink then
			-- Two distinct peaks followed by a longer quiet interval.
			step = phase < .6 and math.floor(15 * math.sin(math.pi * phase / .3)^2 + .5) or 0
		else
			step = math.floor(7.5 + 7.5 * math.cos(2 * math.pi * phase) + .5)
		end
	end
	if exitAt then
		local portion = (time-exitAt)/.45
		if portion >= 1 then exitAt=nil else step=math.floor(step*(.65+.35*portion)+.5) end
	end
	if welcomeAt then
		local phase=(time-welcomeAt)/1.5
		if phase>=1 then welcomeAt=nil else step=math.floor(2+13*math.sin(math.pi*phase)^2+.5) end
	end
	local band = tier
	if pattern == pink or pattern == health or pattern == purple or pattern == combatColor then band = 0 end
	local ceiling = ceilings[pattern] * backgroundScale[band]
	local warning = pattern==pink or pattern==health or pattern==purple or pattern==combatColor
	if not warning and not welcomeAt then
		if GameMenuFrame and GameMenuFrame:IsShown() then ceiling=ceiling*.55 end
		if pattern==yellow then
			ceiling=ceiling*(1-.55*math.min(1,math.max(0,(time-start-30)/150)))
		end
	end
	-- Quantize the final output after all reductions, so two dim steps that
	-- would produce the same LED command reuse the same immutable color.
	local units = math.max(1,math.floor((.13+.87*step/15)*ceiling*127+.5))
	local index = 5 + units
	local color = pattern[index]
	if not color then
		local v = units / (127*math.max(pattern[1],pattern[2],pattern[3]))
		color = CreateColor(pattern[1]*v, pattern[2]*v, pattern[3]*v)
		pattern[index] = color
	end
	if color ~= lastColor then
		if transition and CPAPI.JournalCheckpoint and pattern==purple then
			CPAPI.JournalCheckpoint('manaLEDWrite','attempt','purple','no return yet','primary')
		end
		pad.SetLedColor(color)
		if transition and CPAPI.JournalCheckpoint and pattern==purple then
			CPAPI.JournalCheckpoint('manaLEDWrite','request returned','purple','physical output unverified','primary')
		end
  if transition and CPAPI.JournalLedDelivery then CPAPI.JournalLedDelivery('primary transition write',color,stateNames[pattern]) end
		-- The partner holds one sample per state. AFK breathing can reach a
		-- practically dark trough before the two controllers become idle.
		local partnerColor=color
		if pattern==yellow then
			local peak=math.max(1,math.floor(ceiling*127+.5))
			yellow.partnerColors=yellow.partnerColors or {}
			if not yellow.partnerColors[peak] then yellow.partnerColors[peak]=CreateColor(peak/127,.8*peak/127,0) end
			partnerColor=yellow.partnerColors[peak]
		end
		CPAPI.FeedbackDevices:QueuePartnerLight(pattern,partnerColor)
		lit, lastColor = true, color
	end
end

local function low(current, maximum, threshold)
	current, maximum = clean(current), clean(maximum)
	return current and maximum and maximum > 0 and current <= threshold * maximum
end

local function lowHealth()
	local percent = UnitHealthPercent and clean(UnitHealthPercent('player', false))
	if percent then return percent <= .25 end
	return low(UnitHealth('player', false), UnitHealthMax('player'), .25)
end

local mountedForLight
local function chooseLight(lowMana)
	if tier == 3 then return pink end
	if clean(CPAPI.Gameplay.dead()) then return ghost end
	if lowHealth() then return health end
	if lowMana then return purple end
	if submerged then return cyan end
	if InCombatLockdown() then return combatColor end
	if reviveUntil and GetTime() < reviveUntil then return revived end
	if portalUntil then return portal end
	if castEnd then return hearth end
	if IsStealthed and clean(IsStealthed()) then return stealth end
	if clean(CPAPI.Gameplay.afk()) then return yellow end
	if swimming then return surface end
	if gliding then return sky end
	if mountedForLight then return green end
	if IsResting and IsResting() then return rested end
	return factionLight(UnitFactionGroup('player'))
end

local refreshLight
local tickLight
local function scheduleLight(seconds)
	if interval == seconds then return end
	cancel(animation)
	interval = seconds
	animation = C_Timer.NewTicker(seconds, tickLight)
end
tickLight = function()
	local now = GetTime()
	if loading then paint(now);return end
	-- Reconcile movement state here if it settled after the display event.
	if now >= waterCheck then
		waterCheck = now + .5
		local water, swim = CPAPI.Gameplay.underwater(), IsSwimming and CPAPI.Gameplay.swimming()
		if water ~= submerged or swim ~= swimming or CPAPI.Gameplay.mounted() ~= mountedForLight then
			submerged, swimming = water, swim
			refreshLight()
		end
	end
	if pattern == sky then gliding, speed = flight(); if not gliding then refreshLight() end end
	if portalUntil and now >= portalUntil then portalUntil=nil; refreshLight() end
	if castEnd and now >= castEnd then castEnd,castStart,hearthGuid=nil,nil,nil; refreshLight() end
	if reviveUntil and now >= reviveUntil then reviveUntil = nil; refreshLight() end
	paint(now)
	if not welcomeAt and not exitAt and pattern[4]>=4 and interval==.12 then
		scheduleLight(pattern==yellow and .35 or .22)
	end
end

local previousMana,previousManaPattern,previousSource,previousCombat
refreshLight = function()
	mountedForLight = CPAPI.Gameplay.mounted()
	-- The HUD publishes its actual decision, including false and unknown.
	-- Keep the existing independent path when that display does not own mana.
	local mana,source=CPAPI.ManaPulseActive,CPAPI.ManaPulseSource
	if not source then mana,source=CPAPI.IsLowMana() end
	if source and CPAPI.JournalState then CPAPI.JournalState('feedback','manaObservation',source) end
	local nextPattern=chooseLight(mana)
	local readable=mana==nil and 'unreadable' or mana and 'belowThreshold' or 'aboveOrNoPool'
	local decision=mana and stateNames[nextPattern] or nil
	local combat=mana==nil and InCombatLockdown() or false
	if readable~=previousMana or decision~=previousManaPattern or previousSource~=source or combat~=previousCombat then
		previousCombat=combat
		previousSource=source
		if CPAPI.JournalCheckpoint then
			local why=source
			if mana==nil and C_Secrets and C_Secrets.ShouldUnitPowerBeSecret then
				local ok,secret=pcall(C_Secrets.ShouldUnitPowerBeSecret,'player',0)
				if ok and clean(secret) then why='native mana restricted' end
			end
			if mana then
				CPAPI.JournalCheckpoint('manaDecision',nextPattern==purple and 'accepted' or 'priority',
					'low mana',stateNames[nextPattern],source)
			elseif mana==nil then
				CPAPI.JournalCheckpoint(combat and 'manaUnavailableCombat' or 'manaUnavailableIdle','unverified',
					'readable threshold',why,stateNames[nextPattern])
			elseif previousMana=='belowThreshold' and not mana then
				CPAPI.JournalCheckpoint('manaRecovery','selected','mana warning ended',stateNames[nextPattern],source)
			end
			CPAPI.JournalCheckpoint('manaLED',mana==nil and 'unverified' or mana and (nextPattern==purple and 'selected' or 'priority') or 'inactive',
				readable,stateNames[nextPattern],why)
		end
		previousMana,previousManaPattern=readable,decision
		if CPAPI.JournalAdventure then CPAPI.JournalAdventure('manaWarning',readable,decision) end
	end
	local factionPattern = nextPattern == alliance or nextPattern == horde or nextPattern == white
	if welcomePending and connected() and UnitFactionGroup('player') then
		welcomePending=nil
		if factionPattern then welcomeAt=GetTime() end
	end
	if not factionPattern then welcomeAt=nil end
	if nextPattern == pink or nextPattern == ghost or nextPattern == health or nextPattern == purple or nextPattern == cyan or nextPattern == combatColor then exitAt=nil end
	if nextPattern == pattern then return end
	pattern, start, flightBrightness = nextPattern, GetTime(), nil
	CPAPI.JournalEvent('feedback','lighting changed',stateNames[nextPattern])
	local period = .12
	if pattern == combatColor then period = .5
	elseif welcomeAt or exitAt then period=.12
	elseif pattern == yellow then period = .35
	elseif pattern[4] >= 4 then period = .22 end
	scheduleLight(period)
	paint(start,true)
end

function CPAPI.ManaPulseChanged()
	local ready=pattern and not loading and connected()
	if CPAPI.ManaPulseActive and CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('manaDispatch',ready and 'dispatched' or 'inactive','lighting receiver',
			loading and 'loading' or not connected() and 'no output' or pattern and 'ready' or 'lighting inactive',CPAPI.ManaPulseSource)
	end
	if ready then refreshLight() end
end

local lightEvents = {'PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED',
	'UPDATE_STEALTH','PLAYER_UPDATE_RESTING','PLAYER_IS_GLIDING_CHANGED','NEUTRAL_FACTION_SELECT_RESULT','PLAYER_MOUNT_DISPLAY_CHANGED','PLAYER_FLAGS_CHANGED','GAME_PAD_POWER_CHANGED','PLAYER_ALIVE','PLAYER_DEAD','PLAYER_UNGHOST'}
local function watchDevice(frame)
	frame:UnregisterAllEvents()
	frame:RegisterEvent('PLAYER_LOGOUT')
end

local loadingKeys = { [alliance]='loading-alliance', [horde]='loading-horde', [white]='loading-neutral' }
local function paintLoading()
 if connected() then resetLightAnimation() else clearLight();return end
	if powerTier()==3 then
		pattern,start=pink,GetTime();scheduleLight(.12);paint(start)
	else
		local c=factionLight(UnitFactionGroup('player'))
		if CPAPI.FeedbackDevices:LightBusy(loadingKeys[c]) then return end
		local color=CreateColor(c[1]*.055,c[2]*.055,c[3]*.055)
		pad.SetLedColor(color)
		CPAPI.FeedbackDevices:QueuePartnerLight(loadingKeys[c],color)
		lit=true
	end
end

local function startLight(routeRefresh)
	if configureTravel then configureTravel() end
	tier = powerTier()
 -- Repainting a live route immediately selects a new pattern. A transient clear
 -- here would cancel the partner's pending recovery for the same pattern.
 local repaint = routeRefresh and connected() and not loading
 if repaint then
  resetLightAnimation(true)
 else
  clearLight()
 end
	watchDevice(lightFrame)
	if loading then
		lightFrame:RegisterEvent('PLAYER_ENTERING_WORLD')
		lightFrame:RegisterEvent('GAME_PAD_POWER_CHANGED')
		return paintLoading()
	end
	if not connected() then lightFrame:RegisterEvent('PLAYER_ENTERING_WORLD'); return end
	if CPAPI.IsEventValid and CPAPI.IsEventValid('ADDON_RESTRICTION_STATE_CHANGED') then
		lightFrame:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
	end
	for _, event in ipairs(lightEvents) do
		if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid(event) then lightFrame:RegisterEvent(event) end
	end
	for _, event in ipairs({'UNIT_HEALTH','UNIT_MAXHEALTH','UNIT_POWER_UPDATE','UNIT_MAXPOWER','UNIT_DISPLAYPOWER'}) do
		lightFrame:RegisterUnitEvent(event, 'player')
	end
	submerged, swimming, waterCheck = CPAPI.Gameplay.underwater(), IsSwimming and CPAPI.Gameplay.swimming(), GetTime()+.5
	gliding, speed = flight()
	if not repaint then wasDead, reviveUntil = clean(CPAPI.Gameplay.dead()), nil end
	refreshLight()
end

local function lightingEvent(frame, event, unit)
 if event=='PLAYER_MOUNT_DISPLAY_CHANGED' and CPAPI.JournalLedDelivery then CPAPI.JournalLedDelivery('mount event') end
	if event == 'PLAYER_LOGOUT' then frame:UnregisterAllEvents(); return clearLight() end
	if event=='PLAYER_ENTERING_WORLD' and loading then
		loading=nil
		if unit==true and not welcomeSeen then welcomeSeen,welcomePending=true,true end
		return startLight()
	end
	if event == 'PLAYER_LEAVING_WORLD' then
		loading=true
		watchDevice(frame); frame:RegisterEvent('PLAYER_ENTERING_WORLD')
		frame:RegisterEvent('GAME_PAD_POWER_CHANGED')
		paintLoading()
		return
	end
	if event == 'PLAYER_ENTERING_WORLD' and unit == true and not welcomeSeen then welcomeSeen,welcomePending=true,true end
	if event == 'PLAYER_REGEN_ENABLED' and pattern==combatColor then exitAt=GetTime() end
	if event == 'PLAYER_ENTERING_WORLD' and not animation then return startLight() end
	if event == 'PLAYER_FLAGS_CHANGED' then
		if unit and unit ~= 'player' then return end
		CPAPI.InvalidateGameplay()
	end
	if event == 'GAME_PAD_POWER_CHANGED' then
		if loading then return paintLoading() end
		local previous = tier
		tier = powerTier()
		if previous ~= tier then refreshLight(); if pattern then paint(GetTime()) end end
		return
	end
	if event == 'PLAYER_ENTERING_WORLD' then
		submerged, swimming = CPAPI.Gameplay.underwater(), IsSwimming and CPAPI.Gameplay.swimming()
		gliding, speed = flight()
		wasDead, reviveUntil = clean(CPAPI.Gameplay.dead()), nil
	end
	if event == 'PLAYER_IS_GLIDING_CHANGED' then gliding, speed = flight() end
	if event == 'PLAYER_DEAD' then wasDead, reviveUntil = true, nil
	elseif event == 'PLAYER_ALIVE' or event == 'PLAYER_UNGHOST' then
		local dead = clean(CPAPI.Gameplay.dead())
		if dead == false and wasDead then reviveUntil = GetTime()+1.2 end
		wasDead = dead
	end
	refreshLight()
end

-- Each pattern has a priority, motor amplitudes, duration, and optional gap.
-- Only a higher priority can interrupt; excess events are discarded.
local preview = {1, .28, .34, .14}
local oxygen = {2, .32, .12, .16}
local critical = {3, .48, .35, .18}
local level = {4, .35, .66, .12, .10}
local invitation = {5, .52, .35, .16, .16}
local fall = {5, .90, .62, .19}
local heavy = {4,.4,.24,.16}
local danger = {6,.22,.65,.11}
local travelPulse = {2,.22,.27,.14}
local warnedTarget, warnedFocus
local heartbeat = {1, .25, .14, .09, .13}
local combatPulse = {2, .4, .4, .15}
local landing = {2, .27, .18, .12}
local environment = {3, .4, .22, .14}
local interrupt = {4, .5, .65, .10}
local control = {5, .54, .33, .22}
local encounter = {7, .7, .22, .22}
local resurrection = {4, .16, .22, .13, .06, .35, .42}
local death = {8, .85, .10, .38}
local rumbleFrame, playing, pulseTimer, breathTimer, lastStart, lastEffect, vibrating
local invites, cooldowns = {}, {}
local heartbeatTimer, combatTimer, flightTimer, landingTimer
local combatActive, bossID, deadBefore, fastFlight, lastFall

local function stopPattern()
	cancel(pulseTimer); pulseTimer = nil
	playing = nil
	if vibrating then CPAPI.FeedbackDevices:Motor(); vibrating = nil end
end

local routine = {[preview]=true,[travelPulse]=true,[landing]=true,[combatPulse]=true,[level]=true}
local motorScale = { [0]=.85, .79, .66, .49 }
local durationScale = { [0]=.86, .82, .76, .68 }
local function motors(effect, scale, second)
	vibrating = true
	CPAPI.FeedbackDevices:Motor((second and effect[6] or effect[2]) * scale, (second and effect[7] or effect[3]) * scale)
end

local function play(effect)
	local now = GetTime()
	if playing and playing[1] >= effect[1] then return end
	if cooldowns[effect] and now < cooldowns[effect] then return end
	if lastStart and now-lastStart < .35 and lastEffect[1] > effect[1] then return end
	local band = powerTier()
	local ordinary = routine[effect]
	if ordinary and lastStart and routine[lastEffect] and now-lastStart<.45 and lastEffect[1]>=effect[1] then return end
	if not CPAPI.AllowFeedback(effect, effect[1], 'motor', effect[4]+(effect[5] or 0)+(effect[5] and effect[4] or 0)) then return end
	cooldowns[effect] = now + (effect == environment and 2 or ordinary and (1.25+.4*band) or .85)
	-- The next pulse writes both channels immediately. Replace an interrupted
	-- pulse's deadline without a motor stop/start pair between commands.
	cancel(pulseTimer);pulseTimer=nil
	lastStart, lastEffect, playing = now, effect, effect
	local scale = ordinary and motorScale[band] or .90
	local duration = effect[4] * (ordinary and durationScale[band] or .90)
	pulseTimer = C_Timer.NewTimer(duration, function()
		CPAPI.FeedbackDevices:Motor(); vibrating = nil
		if not effect[5] then playing, pulseTimer = nil, nil; return end
		pulseTimer = C_Timer.NewTimer(effect[5], function()
			pulseTimer = C_Timer.NewTimer(duration, stopPattern)
			motors(effect, scale, true)
		end)
	end)
	motors(effect, scale)
	CPAPI.JournalEvent('feedback','motor command',effect[1],duration)
end

local function checkBreath()
	cancel(breathTimer); breathTimer = nil
	for i = 1, MIRRORTIMER_NUMTIMERS or 3 do
		local kind, value, maximum, scale, paused = GetMirrorTimerInfo(i)
		if kind == 'BREATH' then
			if paused == true or paused == 1 or not maximum or maximum <= 0 or not scale or scale >= 0 then return end
			value = GetMirrorTimerProgress('BREATH') or value
			if not value or value < 0 then return end
			local delay = (value - maximum*.20)/(-scale*1000)
			if delay <= 0 then play(oxygen); delay = 6 end
			breathTimer = C_Timer.NewTimer(math.max(.1,delay),checkBreath)
			return
		end
	end
end

local function checkHeartbeat()
	if clean(CPAPI.Gameplay.dead()) or not lowHealth() then
		cancel(heartbeatTimer); heartbeatTimer = nil
		if playing == heartbeat then stopPattern() end
	elseif not heartbeatTimer then
		play(heartbeat)
		heartbeatTimer = C_Timer.NewTicker(4, function() play(heartbeat) end)
	end
end

local function watchFlight()
	local mounted = CPAPI.Gameplay.mounted()
	local glide, velocity = flight()
	local airborne = mounted and (glide or IsFlying and CPAPI.Gameplay.flying())
	if airborne then
		local movement = GetUnitSpeed and clean(GetUnitSpeed('player')) or 0
		if math.max(velocity, movement) >= 20 then fastFlight = GetTime() end
	elseif fastFlight then
		if mounted and GetTime()-fastFlight < 2 and not CPAPI.Gameplay.underwater() and not (IsSwimming and CPAPI.Gameplay.swimming()) then
			cancel(landingTimer)
			landingTimer = C_Timer.NewTimer(.25, function()
				landingTimer = nil
				if CPAPI.Gameplay.mounted() and not (IsFlying and CPAPI.Gameplay.flying()) and (not lastFall or GetTime()-lastFall > .6) then play(landing) end
			end)
		end
		fastFlight = nil
	end
	if airborne and not flightTimer then flightTimer = C_Timer.NewTicker(.25, watchFlight)
	elseif not airborne then cancel(flightTimer); flightTimer = nil end
end

local rumbleReady
local function stopRumble()
	rumbleReady=nil
	stopPattern()
	cancel(breathTimer); breathTimer, lastStart, lastEffect = nil, nil, nil
	cancel(heartbeatTimer); cancel(combatTimer); cancel(flightTimer); cancel(landingTimer)
	heartbeatTimer, combatTimer, flightTimer, landingTimer = nil,nil,nil,nil
	fastFlight, lastFall, bossID = nil,nil,nil
	warnedTarget,warnedFocus=nil,nil; wipe(invites); wipe(cooldowns)
end

local function checkInvites()
	for i = 1, GetMaxBattlefieldID() do
		local status, _, _, _, _, kind = GetBattlefieldStatus(i)
		local offered = status == 'confirm' and (kind == 'BATTLEGROUND' or kind == 'BRAWLSOLORBG' or kind == 'RATEDSOLORBG')
		if offered and not invites[i] then play(invitation) end
		invites[i] = offered or nil
	end
end

local function startRumble()
	if configureTravel then configureTravel() end
	stopRumble()
	watchDevice(rumbleFrame)
	if not connected() then return end
	rumbleReady=true
	combatActive, deadBefore = InCombatLockdown(), clean(CPAPI.Gameplay.dead())
	rumbleFrame:RegisterUnitEvent('UNIT_COMBAT', 'player')
	rumbleFrame:RegisterUnitEvent('UNIT_HEALTH','player')
	rumbleFrame:RegisterUnitEvent('UNIT_MAXHEALTH','player')
	if C_Spell and C_Spell.IsSpellImportant and UnitCastingInfo then rumbleFrame:RegisterUnitEvent('UNIT_SPELLCAST_START','target','focus') end
	rumbleFrame:RegisterUnitEvent('UNIT_FLAGS','player')
	for _, e in ipairs({'PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','PLAYER_ALIVE','PLAYER_UNGHOST','ENCOUNTER_START','ENCOUNTER_END','LOSS_OF_CONTROL_ADDED','UNIT_SPELLCAST_INTERRUPTED','PLAYER_IS_GLIDING_CHANGED','PLAYER_STARTED_MOVING','PLAYER_MOUNT_DISPLAY_CHANGED'}) do
		if not CPAPI.IsEventValid or CPAPI.IsEventValid(e) then rumbleFrame:RegisterEvent(e) end
	end
	watchFlight()
	checkHeartbeat()
	for _, event in ipairs({'PLAYER_DEAD','PLAYER_LEVEL_UP','PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD'}) do rumbleFrame:RegisterEvent(event) end
	if GetMaxBattlefieldID and GetBattlefieldStatus then rumbleFrame:RegisterEvent('UPDATE_BATTLEFIELD_STATUS') end
	if GetMirrorTimerInfo and GetMirrorTimerProgress then
		for _, event in ipairs({'MIRROR_TIMER_START','MIRROR_TIMER_STOP','MIRROR_TIMER_PAUSE'}) do rumbleFrame:RegisterEvent(event) end
		checkBreath()
	end
end

local function rumbleEvent(frame, event, unit, kind, flag, amount)
	if event == 'PLAYER_LOGOUT' then frame:UnregisterAllEvents(); return stopRumble() end
	if event == 'PLAYER_LEAVING_WORLD' then watchDevice(frame); frame:RegisterEvent('PLAYER_ENTERING_WORLD'); return stopRumble() end
	if event == 'PLAYER_ENTERING_WORLD' then return startRumble() end
	if event == 'UNIT_HEALTH' or event == 'UNIT_MAXHEALTH' then return checkHeartbeat() end
	if event == 'UNIT_FLAGS' or event == 'PLAYER_IS_GLIDING_CHANGED' or event == 'PLAYER_STARTED_MOVING' or event == 'PLAYER_MOUNT_DISPLAY_CHANGED' then return watchFlight() end
	if event == 'PLAYER_REGEN_ENABLED' then combatActive=false; cancel(combatTimer); combatTimer=nil; return end
	if event == 'PLAYER_REGEN_DISABLED' then
		if not combatActive and not bossID then
			combatTimer=C_Timer.NewTimer(.08,function() combatTimer=nil; if combatActive and not bossID then play(combatPulse) end end)
		end
		combatActive=true
		return
	end
	if event == 'ENCOUNTER_START' then
		if bossID ~= unit then bossID=unit; cancel(combatTimer); combatTimer=nil; play(encounter) end
		return
	elseif event == 'ENCOUNTER_END' then bossID=nil; return end
	if event == 'PLAYER_ALIVE' or event == 'PLAYER_UNGHOST' then
		local dead=clean(CPAPI.Gameplay.dead())
		if deadBefore and dead == false then play(resurrection) end
		deadBefore=dead; checkHeartbeat(); return
	end
	if event == 'UNIT_SPELLCAST_START' then
		local target, guid, spell = clean(unit), clean(kind), clean(flag)
		if not target or not guid or (guid==warnedTarget or guid==warnedFocus) or not spell or not clean(UnitCanAttack('player',target)) then return end
		if not clean(C_Spell.IsSpellImportant(spell)) then return end
		local _,_,_,_,ends,_,active,_,id=UnitCastingInfo(target)
		if clean(active)==guid and clean(id)==spell and clean(ends) and ends>GetTime()*1000 then
			if target=='focus' then warnedFocus=guid else warnedTarget=guid end
			play(danger)
		end
		return
	end
	if event == 'UNIT_SPELLCAST_INTERRUPTED' then
		local source=clean(amount)
		local target=clean(unit)
		if source and target and source == clean(UnitGUID('player')) and clean(UnitCanAttack('player',target)) then play(interrupt) end
		return
	end
	if event == 'LOSS_OF_CONTROL_ADDED' then
		local index=clean(kind)
		if clean(unit)=='player' and index and C_LossOfControl then
			local data=clean(C_LossOfControl.GetActiveLossOfControlData(index))
			local tag=data and (not canaccesstable or canaccesstable(data)) and clean(data.locType)
			if tag=='STUN' or tag=='STUN_MECHANIC' or tag=='FEAR' or tag=='FEAR_MECHANIC' or tag=='CONFUSE' or tag=='PACIFY_SILENCE' then play(control) end
		end
		return
	end
	if event == 'PLAYER_DEAD' then deadBefore=true; cancel(heartbeatTimer); heartbeatTimer=nil; cancel(breathTimer); breathTimer = nil; return play(death) end
	if event == 'PLAYER_LEVEL_UP' then return play(level) end
	if event == 'UPDATE_BATTLEFIELD_STATUS' then return checkInvites() end
	if event == 'UNIT_COMBAT' then
		kind, flag = clean(kind), clean(flag)
		if kind == 'FALLING' or (kind == 'ENVIRONMENTAL' and flag == 'FALLING') then
			local damage = clean(amount)
			if damage and damage > 0 then lastFall=GetTime(); cancel(landingTimer); landingTimer=nil; play(fall) end
		elseif kind == 'DROWNING' or kind == 'LAVA' or (kind == 'ENVIRONMENTAL' and (flag == 'DROWNING' or flag == 'LAVA')) then
			local damage=clean(amount)
			if damage and damage > 0 then play(environment) end
		elseif kind == 'WOUND' then
			local damage, maximum = clean(amount), clean(UnitHealthMax('player'))
			if damage and maximum and maximum>0 and damage >= maximum*.15 then
				heavy[2]=math.min(.92,.30+damage/maximum)
				heavy[3]=heavy[2]*.64
				play(heavy)
			elseif flag == 'CRITICAL' then play(critical) end
		end
	elseif unit == 'BREATH' then
		if event == 'MIRROR_TIMER_STOP' then cancel(breathTimer); breathTimer = nil else checkBreath() end
	end
end

local lightEnabled, rumbleEnabled
-- One listener serves both switches. No zone or loading event proves travel.
local cameraTravel
local travelFrame, travelOn, spells, unresolved, lastTravel
local function resolveItem(id)
	local _, spell=C_Item.GetItemSpell(id)
	if spell then spells[spell]='hearth'; unresolved[id]=nil end
end
db:RegisterCallback('OnAdventureDiscovery',function()
	if lightEnabled and animation and not portalUntil and not InCombatLockdown()
		and CPAPI.AllowFeedback(travelPulse,2,'light',.25) then
		portalUntil=GetTime()+.65
		refreshLight()
	end
end,travelFrame or {})
local lastArrival
local function arrival()
	local now=GetTime()
	if lastArrival and now-lastArrival<1 then return end
	lastArrival=now
	if cameraTravel then db:TriggerEvent('OnPlayerTravelCompleted') end
	castStart,castEnd,hearthGuid=nil,nil,nil
	if lightEnabled and animation and CPAPI.AllowFeedback(travelPulse,2,'light',.25) then portalUntil=now+1; refreshLight() end
	if rumbleEnabled and rumbleReady then play(travelPulse) end
end
local function travelEvent(_,event,unit,guid,id)
	if event=='GARRISON_RECALL_PORTAL_USED' then
		if clean(unit)==true then arrival() end
		return
	end
	if event=='GET_ITEM_INFO_RECEIVED' then
		if unresolved[unit] then
			if guid then resolveItem(unit) end
			unresolved[unit]=nil
		end
		if not next(unresolved) then travelFrame:UnregisterEvent(event) end
		return
	end
	id=clean(id)
	if not id or not spells[id] then return end
	guid=clean(guid)
	if not guid then return end
	if event=='UNIT_SPELLCAST_SUCCEEDED' then
		if guid==lastTravel then return end
		lastTravel=guid
		arrival()
	elseif event=='UNIT_SPELLCAST_START' or event=='UNIT_SPELLCAST_DELAYED' then
		if not lightEnabled or not animation or spells[id]~='hearth' or not UnitCastingInfo then return end
		local _,_,_,a,b,_,current,_,spell=UnitCastingInfo('player')
		a,b=clean(a),clean(b)
		if clean(current)==guid and clean(spell)==id and a and b and b>a then
			castStart,castEnd,hearthGuid=a/1000,b/1000,guid; refreshLight()
		end
	elseif guid==hearthGuid then
		castStart,castEnd,hearthGuid=nil,nil,nil
		if animation then refreshLight() end
	end
end
configureTravel=function()
	local controller=(lightEnabled or rumbleEnabled) and connected()
	local on=lightEnabled and controller and 2 or (rumbleEnabled and controller or cameraTravel) and 1 or 0
	if travelOn==on then return end
	travelOn=on
	if on==0 then
		if travelFrame then travelFrame:UnregisterAllEvents() end
		spells,unresolved,lastTravel,lastArrival=nil,nil,nil,nil
		return
	end
	travelFrame=travelFrame or CreateFrame('Frame')
	travelFrame:UnregisterAllEvents()
	travelFrame:SetScript('OnEvent',travelEvent)
	if not CPAPI.IsEventValid or CPAPI.IsEventValid('GARRISON_RECALL_PORTAL_USED') then travelFrame:RegisterEvent('GARRISON_RECALL_PORTAL_USED') end
	if not spells then
		spells,unresolved={[8690]='hearth',[556]='hearth'},{}
		for _, id in ipairs(CPAPI.TravelSpells or {}) do
			-- Death Gate can open a portal without transporting the caster.
			if id~=50977 and id~=556 then spells[id]='teleport' end
		end
		if C_Item and C_Item.GetItemSpell then
			for _,id in ipairs(CPAPI.HearthTravelItems or {}) do
				if not C_Item.DoesItemExistByID or C_Item.DoesItemExistByID(id) then
					unresolved[id]=true; resolveItem(id)
					if unresolved[id] and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
				end
			end
		end
	end
	if next(unresolved) then travelFrame:RegisterEvent('GET_ITEM_INFO_RECEIVED') end
	travelFrame:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED','player')
	if on==1 then return end
	for _,event in ipairs({'UNIT_SPELLCAST_START','UNIT_SPELLCAST_DELAYED','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_INTERRUPTED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_FAILED_QUIET'}) do
		travelFrame:RegisterUnitEvent(event,'player')
	end
end
db:RegisterCallback('OnCameraTravelInterest',function(enabled)
	cameraTravel=enabled
	configureTravel()
end)
local menuObserved
local function menuChanged()
	if animation and pattern then paint(GetTime()) end
end
local function configureLight()
	local on = CPAPI.HasGamepadLight and db('dynamicControllerLighting')
	if on == lightEnabled then return end
	lightEnabled = on
	configureTravel()
	if on then
		lightFrame = lightFrame or CreateFrame('Frame')
		lightFrame:SetScript('OnEvent', lightingEvent)
		if GameMenuFrame and not menuObserved then
			menuObserved=true
			GameMenuFrame:HookScript('OnShow',menuChanged)
			GameMenuFrame:HookScript('OnHide',menuChanged)
		end
		startLight()
	elseif lightFrame then
		loading=nil
		lightFrame:UnregisterAllEvents()
		clearLight()
	end
end
local function configureRumble(test)
	local on = CPAPI.HasGamepadVibration and db('dynamicControllerVibration')
	if on == rumbleEnabled then return end
	rumbleEnabled = on
	configureTravel()
	if on then
		rumbleFrame = rumbleFrame or CreateFrame('Frame')
		rumbleFrame:SetScript('OnEvent', rumbleEvent)
		startRumble()
		if test and connected() then play(preview) end
	elseif rumbleFrame then
		rumbleFrame:UnregisterAllEvents()
		stopRumble()
	end
end
db:RegisterCallback('OnDataLoaded', function() configureLight(); configureRumble(false) end)
db:RegisterCallback('Settings/dynamicControllerLighting', configureLight)
db:RegisterCallback('Settings/dynamicControllerVibration', function() configureRumble(true) end)


db:RegisterCallback('OnFeedbackRoute',function(changed)
    if changed then
        if lightEnabled then startLight(true) end
        if rumbleEnabled then startRumble() end
    elseif lightEnabled and pattern and lastColor then
        CPAPI.FeedbackDevices:QueuePartnerLight(pattern,lastColor)
    end
end)
