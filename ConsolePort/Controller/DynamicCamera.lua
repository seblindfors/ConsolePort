-- All automatic camera movement has one owner.
if not (CPAPI.IsRetailVersion or CPAPI.HasForeverCamera) then return end
local _, db = ...
local encounterInProgress = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress or IsEncounterInProgress
local frame = CreateFrame('Frame')
local keyObserver = CreateFrame('Frame')
keyObserver:Hide()
keyObserver:SetPropagateKeyboardInput(true)
keyObserver:EnableKeyboard(true)

local enabled, ticker, profile, pending, deadline, baseline, manual
local manualZoomProfile, afkCommandedDistance
local motion, pitchStop, yaw, alpha, originalAlpha
local profileGoal, observedDistance, settlingSince, checkDistanceAt, unsettledGoal
local submittedDistance, submittedAt
local appliedAlpha
local extraZoom, internalZoom, lastZoomTime, lastDirection
local quest, gossip, boss, cinema, loading, moved, afkDismissed
local cameraKeys, settings, manualDistance = {}, {}, {}
local diveOrigin, fallStart, groundSpeed, running, movingSince, stoppedSince
local resetting, lostControl
local combatFromFlight
local ranks = {Boss=5, Combat=4, Dialogue=3, Flight=2, Mount=1}

local function playerAFK()
	local value = CPAPI.Gameplay.afk()
	if issecretvalue and issecretvalue(value) then return nil end
	return not not value
end

local function visible(widget)
	return widget and widget:IsShown()
end

local function flying()
	return CPAPI.Gameplay.flying() or (CPAPI.Gameplay.gliding())
end

local function controlledVehicle()
	return CPAPI.Gameplay.vehicle() and (not UnitInVehicleControlSeat or UnitInVehicleControlSeat('player')) and ((HasVehicleActionBar and HasVehicleActionBar())
		or (HasOverrideActionBar and HasOverrideActionBar()))
end

local seatPitch, batterySeat
-- The Battery reports no adjustable pitch. Blizzard still owns its gun camera.
local function isBattery(guid)
 if not CPAPI.IsRetailVersion then return false end
 guid=CPAPI.Scrub(guid) or (UnitGUID and CPAPI.Scrub(UnitGUID('vehicle')))
 if type(guid)=='string' and select(6,strsplit('-',guid))=='122789' then return true end
 return UnitName and CPAPI.Scrub(UnitName('vehicle'))=='Lightforged Battery'
end
local function nativeAim()
 if seatPitch or batterySeat then return true end
 if IsVehicleAimAngleAdjustable and CPAPI.Gameplay.vehicle() then
  return CPAPI.Scrub(IsVehicleAimAngleAdjustable()) == true
 end
end

local function protectedView()
	return loading or nativeAim() or (lostControl and not controlledVehicle()) or cinema or visible(CinematicFrame) or visible(MovieFrame)
		or (CPAPI.Gameplay.vehicle() and not controlledVehicle()) or UnitOnTaxi('player')
		or (HasVehicleActionBar and HasVehicleActionBar() and not controlledVehicle())
		or (not controlledVehicle() and HasOverrideActionBar and HasOverrideActionBar() and not (HasTempShapeshiftActionBar and HasTempShapeshiftActionBar()))
		or (IsInCinematicScene and IsInCinematicScene())
		or (C_PetBattles and C_PetBattles.IsInBattle())
		or (CPAPI.Gameplay.swimming() and not CPAPI.Gameplay.underwater() and not diveOrigin)
end

-- Match the player's current native cast, including localized profession names.
local skillProfiles = {[131474]='Fishing',[7620]='Fishing',[2575]='Gathering',[2366]='Gathering',[8613]='Gathering'}
local skillNames, knownSkills = {}, {}
local activityGuid
local activity, activityOrigin, originProfile, gatherGrace, worldRecovery
local function readActivity()
	if not UnitCastingInfo or not UnitChannelInfo then return end
	local name, _, _, started, ends, _, _, _, id = UnitCastingInfo('player')
	if issecretvalue and issecretvalue(name) then return end
	if not name then
		name, _, _, started, ends, _, _, id = UnitChannelInfo('player')
	end
	if (issecretvalue and (issecretvalue(name) or issecretvalue(id) or issecretvalue(ends))) or not name then return end
	local kind = skillProfiles[id] or skillNames[name]
	if not kind and C_Spell and C_Spell.GetSpellName then
		for spell, category in pairs(skillProfiles) do
			if not knownSkills[spell] then
				local label=C_Spell.GetSpellName(spell)
				if label then skillNames[label],knownSkills[spell]=category,true end
			end
		end
		kind=skillNames[name]
	end
	if kind=='Gathering' and (not ends or ends*.001-GetTime()<.8) then return end
	return kind
end

local function pick()
	if protectedView() then return 'Protected' end
	if CPAPI.Gameplay.dead() then return 'Ghost' end
	if controlledVehicle() then
		if flying() and settings.Flight then return 'Flight' end
		if settings.Mount then return 'Mount' end
	end
	if settings.Boss and (boss or encounterInProgress()) then return 'Boss' end
	if settings.Combat and InCombatLockdown() then return 'Combat' end
	if settings.Dialogue and not moved and (quest or gossip) then return 'Dialogue' end
	if settings.Flight and flying() then return 'Flight' end
	if settings.Mount and CPAPI.Gameplay.mounted() and not flying() then return 'Mount' end
	if settings.AFK and not afkDismissed and not InCombatLockdown() and playerAFK()
		and not boss and not encounterInProgress() and not CPAPI.Gameplay.mounted() and not flying()
		and not (quest or gossip) and not visible(GameMenuFrame) then return 'AFK' end
	if CPAPI.Gameplay.underwater() then return 'Underwater' end
	if not InCombatLockdown() and not CPAPI.Gameplay.mounted() and not CPAPI.Gameplay.swimming() and not CPAPI.Gameplay.vehicle() then
		if activity then return activity end
		if profile=='Gathering' and gatherGrace and GetTime()<gatherGrace then return profile end
	end
	if diveOrigin and CPAPI.Gameplay.swimming() then return 'Surface' end
	if settings.Indoor and IsIndoors() then return 'Indoor' end
	return settings.Explore and 'Explore' or 'Baseline'
end

local function stopMotion()
	if pitchStop then pitchStop(); pitchStop = nil end
	motion = nil
end

function CPAPI.GetSeatCameraObservation()
 return enabled and (profile or 'pending') or 'disabled',not not pitchStop,not not yaw
end
local function stopEffects()
	submittedDistance, submittedAt = nil, nil
	checkDistanceAt=nil
	profileGoal, observedDistance, settlingSince, unsettledGoal = nil, nil, nil, nil
	afkCommandedDistance = nil
	if extraZoom then extraZoom:Cancel(); extraZoom=nil end
	stopMotion()
	if yaw then MoveViewRightStop(); yaw = nil end
	if appliedAlpha and UIParent:GetAlpha() == appliedAlpha then
		UIParent:SetAlpha(originalAlpha)
		if originalAlpha>0 and appliedAlpha<originalAlpha then
			db:TriggerEvent('OnAFKPresentationRestored',appliedAlpha/originalAlpha)
		end
	end
	alpha, originalAlpha, appliedAlpha = nil, nil, nil
	keyObserver:Hide()
	frame:SetScript('OnUpdate', nil)
end

local function suspendView()
	stopEffects()
	profile, pending, manualZoomProfile = 'Protected', nil, nil
end

local enter
local function leaveAFK(zoomDelta)
	afkDismissed = playerAFK() or nil
	local distance = afkCommandedDistance or GetCameraZoom()
	enter(pick(), true, distance + (zoomDelta or 0))
end

local function override()
	if not enabled then return end
	local wasAFK = profile == 'AFK' or pending == 'AFK'
	if wasAFK then
		if profile == 'AFK' then leaveAFK()
		else afkDismissed, pending = true, nil end
		return
	end
	stopEffects()
	profile, pending, manual = pick(), nil, true
end
keyObserver:SetScript('OnKeyDown', override)

local function padInput(any)
	local state = db.Gamepad:GetState()
	if not state then return false end
	for i, stick in ipairs(state.sticks or {}) do
		local name = db.Gamepad.Index.Stick.ID[i]
		if (any or name == 'Right' or name == 'Camera' or name == 'Look') and stick.len > 0.17 then return true end
	end
	if any then
		for _, pressed in ipairs(state.buttons or {}) do if pressed then return true end end
	end
end

local function zoomStep(direction, amount)
	if amount <= 0 then return end
	internalZoom = true
	if direction > 0 then CameraZoomOut(amount) else CameraZoomIn(amount) end
	internalZoom = false
end

local function update(_, dt)
	if protectedView() then suspendView(); return end
	local afk = profile == 'AFK'
	if padInput(afk) or IsMouseButtonDown('RightButton') then
		if afk then override(); return end
		-- Rotation owns the camera angle. A distance-only transition can finish
		-- without moving that angle or restarting when the stick is released.
		if pitchStop then pitchStop(); pitchStop = nil end
		if motion then motion.pitch = false end
	end
	if afk then
		local x,y = GetCursorPosition()
		if InCombatLockdown() or not playerAFK() then leaveAFK(); return end
		if x ~= frame.mouseX or y ~= frame.mouseY then override(); return end
		if originalAlpha and UIParent:GetAlpha() ~= appliedAlpha then
			-- A different UI owner changed the parent during our fade.
			alpha, originalAlpha, appliedAlpha = nil, nil, nil
		elseif originalAlpha and alpha > originalAlpha * .30 then
			alpha = math.max(originalAlpha * .30, alpha - dt * originalAlpha)
			UIParent:SetAlpha(alpha)
			appliedAlpha = UIParent:GetAlpha()
		end
	end
	if not motion or motion.paused then return end
	local m = motion
	m.elapsed = m.elapsed + dt
	local t = math.min(1, m.elapsed / m.duration)
	local ease = settings.Smooth and t*t*(3-2*t) or t
	local actual = GetCameraZoom()
	-- WoW processes continuous zoom velocity between Lua frames, including
	-- long frame stalls. Send only bounded distance increments. Keep account
	-- of submitted distance even when the client's reported position lags.
	local distance = math.abs(m.target - m.start)
	local remaining = m.direction * (m.target - actual)
	local budget = distance - m.sent
	if math.abs(actual - m.lastPosition) > .025 then
		m.lastPosition, m.lastProgress = actual, m.elapsed
	end
	if (not m.queuedOrigin and remaining <= .035) or budget <= .001 or m.elapsed - m.lastProgress > 2 then
		local timeout=m.elapsed-m.lastProgress>2 and remaining>.035 and budget>.001
		-- Keep the timeout evidence and take the same passive settled reading
		-- after a long frame as after a normal finish. Never issue another move here.
		checkDistanceAt=not manual and profileGoal==m.target and profile~='AFK'
			and math.abs(m.target-actual)>.08 and GetTime()+.6 or nil
		if CPAPI.JournalReadback and (timeout or checkDistanceAt) then CPAPI.JournalReadback('zoomPath',m,actual,timeout) end
		CPAPI.JournalCamera(profile,m.target,actual,timeout,not timeout and checkDistanceAt~=nil)
		if (timeout or checkDistanceAt) and CPAPI.JournalCheckpoint then
			CPAPI.JournalCheckpoint('zoomBudget',timeout and 'stalled' or 'unverified',distance,m.sent,m.queuedOrigin and 'queued' or 'direct')
		end
		observedDistance, settlingSince = actual, nil
		stopMotion()
		if not afk then frame:SetScript('OnUpdate', nil) end
		return
	end
	local ahead = math.max(0, m.sent - m.direction * (actual - m.start))
	local step = math.min(distance * ease - m.sent, budget, m.queuedOrigin and budget or remaining, .65 - ahead)
	if step >= .05 or (t == 1 and step > .001 and (step >= budget-.001 or not m.queuedOrigin and step >= remaining-.001)) then
		zoomStep(m.direction, step)
		m.sent = m.sent + step
		submittedDistance, submittedAt = m.start + m.direction * m.sent, GetTime()
		if afk then afkCommandedDistance = m.start + m.direction * m.sent end
	end
	if m.pitch and not flying() then
		local angle = settings.Tilt * math.min(1, math.abs(m.target-m.start)/15)
		local rate = angle * (ease-m.prevEase) / math.max(dt,.001) / m.pitchSpeed
		if rate > 0 then
			if m.direction > 0 then MoveViewUpStart(rate); pitchStop = MoveViewUpStop
			else MoveViewDownStart(rate); pitchStop = MoveViewDownStop end
		elseif pitchStop then pitchStop(); pitchStop=nil end
	elseif pitchStop then pitchStop(); pitchStop=nil end
	m.prevEase = ease
end

enter = function(nextProfile, restoringAFK, commandedDistance, recoveryGoal, arriving)
	lastZoomTime = nil
	local outgoing=profile
	if nextProfile=='Combat' or nextProfile=='Boss' then
		combatFromFlight=combatFromFlight or outgoing=='Flight' or flying()
	else combatFromFlight=nil end
	local workProfile=nextProfile=="Fishing" or nextProfile=="Gathering"
	local previous, timestamp = submittedDistance, submittedAt
	stopEffects()
	profile, pending, manual = nextProfile, nil, false
	CPAPI.JournalState('camera','profile',nextProfile)
	if profile == 'Protected' then return end
	-- Native zoom can still be applying the final AFK increment. Reverse
	-- from the submitted position so that increment is counted exactly once.
	local actual = GetCameraZoom()
	if not commandedDistance and not recoveryGoal and timestamp and GetTime()-timestamp < .3
		and math.abs(previous-actual) <= .66 then
		commandedDistance = previous
		submittedDistance, submittedAt = previous, timestamp
	end
	if workProfile and not activityOrigin then activityOrigin,originProfile=GetCameraZoom(),outgoing end
	if not workProfile and activityOrigin then
		if nextProfile==originProfile and not recoveryGoal then recoveryGoal=activityOrigin end
		activityOrigin,originProfile=nil,nil
	end
	local here = commandedDistance or actual
	local goal = recoveryGoal or manualDistance[profile] or settings[profile..'Distance'] or baseline or here
	if not recoveryGoal and not manualDistance[profile] and HasTempShapeshiftActionBar and HasTempShapeshiftActionBar()
		and (profile == 'Indoor' or profile == 'Explore' or profile == 'Baseline') then
		goal = math.max(goal, settings.MountDistance or goal)
	end
	if profile == 'Ghost' and not manualDistance.Ghost and not recoveryGoal then goal = (baseline or actual) + 1 end
	if not recoveryGoal and not manualDistance[profile] then
		if workProfile then
			local base=activityOrigin or here
			goal=base-math.min(profile=='Fishing' and 1.25 or .75,base*.1)
		elseif profile=='Underwater' then goal=(diveOrigin or here)+1.25
		elseif profile=='Surface' then goal=diveOrigin or here
		elseif profile=='Explore' and running then goal=goal+.75 end
	end
	local mountTransition=profile=="Mount" or outgoing=="Mount"
	local adjustPitch=not mountTransition and not workProfile and outgoing~='Fishing' and outgoing~='Gathering' and profile~='Underwater' and profile~='Surface' and outgoing~='Underwater' and outgoing~='Surface'
	local maxZoom = 15 * (tonumber(GetCVar('cameraDistanceMaxZoomFactor')) or 2.6)
	goal = math.min(maxZoom, math.max(1, goal))
	if not restoringAFK and not (combatFromFlight and not flying()) and (profile == 'Combat' or profile == 'Boss') then goal = math.max(here, goal) end
	if profile == 'AFK' then
		afkCommandedDistance = here
		if padInput(true) then override(); return end
		frame.mouseX, frame.mouseY = GetCursorPosition()
		keyObserver:Show()
		if not arriving and settings.Rotate and MoveViewRightStart and MoveViewRightStop then MoveViewRightStart(.025); yaw = true end
		if settings.Fade then
			originalAlpha = UIParent:GetAlpha()
			alpha, appliedAlpha = originalAlpha, originalAlpha
		end
	end
	profileGoal, observedDistance, unsettledGoal = goal, actual, nil
	if commandedDistance and math.abs(goal-here)<=.035 and math.abs(goal-actual)>.08 and profile~='AFK' then
		-- An outstanding command can already equal this goal while native zoom is still moving.
		checkDistanceAt=GetTime()+.6
		CPAPI.JournalCamera(profile,goal,actual,false,true)
	end
	if math.abs(goal-here) > .035 then
		motion = {start=here, target=goal, direction=goal>here and 1 or -1, elapsed=0, queuedOrigin=commandedDistance ~= nil,
			duration=mountTransition and math.max(.75,settings.Duration) or settings.Duration, prevEase=0, sent=0, lastPosition=here, lastProgress=0,
			pitchSpeed=math.max(1,tonumber(GetCVar('cameraPitchMoveSpeed')) or 90),
			pitch=adjustPitch and not restoringAFK and settings.Pitch and not padInput(false) and not IsMouseButtonDown('RightButton') and MoveViewUpStart and MoveViewUpStop and MoveViewDownStart and MoveViewDownStop and profile ~= 'Ghost' and profile ~= 'Flight' and profile ~= 'AFK' and not flying()}
	end
	if motion or profile == 'AFK' then frame:SetScript('OnUpdate', update) end
end

local function recoverDistance()
	if manual or not profileGoal or profile == 'AFK' then return end
	local actual = GetCameraZoom()
	if checkDistanceAt and (math.abs(actual-profileGoal)<=.08 or GetTime()>=checkDistanceAt) then
		checkDistanceAt=nil
		CPAPI.JournalCamera(profile,profileGoal,actual,false)
		if math.abs(actual-profileGoal)>.08 then
			unsettledGoal=profileGoal
			if CPAPI.JournalCheckpoint then
				local direction=math.abs(actual-observedDistance)<=.035 and 'stationary'
					or math.abs(actual-profileGoal)<math.abs(observedDistance-profileGoal) and 'approaching' or 'moving away'
				CPAPI.JournalCheckpoint('zoomReadback','unverified',observedDistance,actual,direction)
			end
		end
	elseif unsettledGoal==profileGoal and math.abs(actual-profileGoal)<=.08 then
		-- A delayed native return is observable on the existing distance sample.
		unsettledGoal=nil
		CPAPI.JournalCamera(profile,profileGoal,actual,false)
	end
	local delta = actual - observedDistance
	if math.abs(actual - profileGoal) <= .08 then
		observedDistance, settlingSince = actual, nil
	elseif math.abs(delta) > .035 then
		-- Wait for the native camera to start returning, then let it settle.
		-- A stationary obstruction or further compression never triggers a retry.
		settlingSince = math.abs(actual-profileGoal) < math.abs(observedDistance-profileGoal) and GetTime() or nil
		observedDistance = actual
	elseif settlingSince and GetTime() - settlingSince >= .6 then
		enter(profile, true, nil, profileGoal)
	end
end

local function evaluate()
	if not enabled then return end
	if afkDismissed and playerAFK() == false then afkDismissed = nil end
	local candidate = pick()
	if candidate == 'Protected' then
		if profile ~= candidate or pending then suspendView(); activityOrigin,originProfile=nil,nil end
		return
	end
	if worldRecovery then
		worldRecovery=nil
		enter(candidate,true,nil,nil,true)
		return
	end
	if manualZoomProfile and manualZoomProfile ~= candidate then
		local distance = GetCameraZoom()
		if distance >= 1 then
			manualDistance[manualZoomProfile] = distance
			if activityOrigin and originProfile and (manualZoomProfile=='Fishing' or manualZoomProfile=='Gathering') then
				activityOrigin,manualDistance[originProfile]=distance,distance
			end
		end
		manualZoomProfile = nil
	end
	-- A pending observation does not own the camera. If the observation
	-- reverses before the dwell deadline, keep the existing transition.
	if (candidate=='Combat' or candidate=='Boss') and not flying() and not controlledVehicle()
		and (profile=='Flight' or combatFromFlight) then
		if not manual or candidate~=profile then
			CPAPI.JournalAdventure('camera','groundedCombatTransition',profile..' to '..candidate)
			enter(candidate)
		end
		combatFromFlight=nil
		return
	end
	if candidate == profile then
		pending = nil
		if motion then motion.paused = nil else recoverDistance() end
		return
	end
	if profile == 'AFK' then leaveAFK(); return end
	if motion then
		-- Hold the current distance during the dwell period if the outgoing
		-- zoom conflicts with a wider combat view or a conversation has ended.
		motion.paused = (motion.direction < 0 and (candidate == 'Combat' or candidate == 'Boss'))
			or (profile == 'Dialogue' and (moved or not (quest or gossip)))
		if motion.paused and pitchStop then pitchStop(); pitchStop = nil end
	end
	if candidate=='Fishing' or candidate=='Gathering' or profile=='Fishing' or profile=='Gathering' then
		enter(candidate,true)
		return
	end
	if pending ~= candidate then
		local delay = (ranks[profile] or 0) > (ranks[candidate] or 0) and settings.Restore or settings.Delay
		if candidate == 'Indoor' or profile == 'Indoor' then delay = math.max(delay, settings.Doorway) end
		pending, deadline = candidate, GetTime()+delay
	end
	if GetTime() >= deadline then enter(candidate) end
end

-- cameraFov is the native world-camera preference. Restore only our own writes.
local fovBase, fovWritten, fovCeiling, fovManual
local function restoreFov()
	if fovBase and fovWritten and tonumber(C_CVar.GetCVar('cameraFov')) == fovWritten then
		C_CVar.SetCVar('cameraFov', fovBase)
	end
	fovBase, fovWritten, fovCeiling, fovManual = nil,nil,nil,nil
end
local function updateFov()
	if not GetCameraFOVDefaults or not C_CVar or not C_CVar.GetCVar or not C_CVar.SetCVar then return end
	local glide, speed = CPAPI.Gameplay.gliding()
	local extra=0
	local falling=IsFalling and IsFalling()
	local sprint=groundSpeed/(BASE_MOVEMENT_SPEED or 7)
	if glide then
		fallStart=nil
		extra=8*math.min(1,math.max(0,speed or 0)/100)
	elseif (falling or sprint>1.25) and not CPAPI.Gameplay.mounted() and not CPAPI.Gameplay.flying() and not CPAPI.Gameplay.swimming()
		and not CPAPI.Gameplay.underwater() and not UnitOnTaxi('player') and not CPAPI.Gameplay.vehicle()
		and not (HasTempShapeshiftActionBar and HasTempShapeshiftActionBar()) then
		if falling then
			fallStart=fallStart or GetTime()
			extra=math.min(5,math.max(0,GetTime()-fallStart-1.25)*2)
		else
			fallStart=nil
			extra=math.min(3,(sprint-1.25)*4)
		end
	else fallStart=nil end
	if extra==0 and not fovBase then fovManual=nil; return end
	if protectedView() or CPAPI.Gameplay.dead() or CPAPI.Gameplay.vehicle() or playerAFK() or CPAPI.Gameplay.underwater() or CPAPI.Gameplay.swimming() then return restoreFov() end
	if fovManual then return end
	local current = tonumber(C_CVar.GetCVar('cameraFov'))
	if not current then return end
	if fovWritten and current ~= fovWritten then
		fovBase, fovWritten, fovManual = nil,nil,true
		return
	end
	if not fovBase then
		local _, _, maximum = GetCameraFOVDefaults()
		if not maximum then return end
		fovBase, fovCeiling = current, maximum
	end
	local target = fovBase
	target=math.min(fovCeiling,target+extra)
	local delta = target-current
	local nextValue = math.abs(delta)<.15 and target or current + math.max(-1, math.min(1,delta*.35))
	nextValue = math.floor(nextValue*10+.5)/10
	if nextValue ~= current then
		C_CVar.SetCVar('cameraFov',nextValue)
		fovWritten = tonumber(C_CVar.GetCVar('cameraFov'))
		if fovWritten == current and math.abs(delta) > .15 then
			-- The client rejected or rounded this step. Avoid repeating the same write.
			restoreFov(); fovManual=true; return
		end
	end
	if extra==0 and math.abs(delta)<.15 then restoreFov() end
end

local function tick()
	local velocity=GetUnitSpeed and GetUnitSpeed('player')
	groundSpeed=(not (issecretvalue and issecretvalue(velocity)) and velocity) or 0
	if CPAPI.Gameplay.underwater() then diveOrigin=diveOrigin or GetCameraZoom()
	elseif not CPAPI.Gameplay.swimming() then diveOrigin=nil end
	local previous=running
	if profile~='Explore' or InCombatLockdown() or CPAPI.Gameplay.mounted() or flying() or CPAPI.Gameplay.swimming() or CPAPI.Gameplay.underwater()
		or (IsFalling and IsFalling()) or CPAPI.Gameplay.vehicle() or (HasTempShapeshiftActionBar and HasTempShapeshiftActionBar()) then
		running,movingSince,stoppedSince=nil,nil,nil
	elseif groundSpeed>=6.5 then
		stoppedSince=nil; movingSince=movingSince or GetTime()
		if GetTime()-movingSince>=1 then running=true end
	else
		movingSince=nil; stoppedSince=stoppedSince or GetTime()
		if GetTime()-stoppedSince>=1.2 then running=nil end
	end
	if previous~=running and profile=='Explore' and not manual and not manualZoomProfile and not manualDistance.Explore and pick()==profile then
		enter(profile,true)
	end
	updateFov()
	-- Outdoor/indoor, swimming and actual flight do not share a reliable change event.
	evaluate()
end

local function zoomInput(dir, increment)
	if not enabled or internalZoom or increment == 0 or protectedView() then return end
	local owner = profile
	if owner == 'AFK' then leaveAFK(dir * (increment or 1)); return end
	override()
	if owner == profile and profile ~= 'AFK' then manualZoomProfile = profile end
	local now = GetTime()
	if settings.Reactive and lastDirection == dir and lastZoomTime and now-lastZoomTime < .24 then
		local scale = math.min(1, GetCameraZoom()/25)
		local reactiveProfile = profile
		local extra = math.min(3, (increment or 1)*settings.Boost*scale)
		local timer
		timer = C_Timer.NewTimer(0, function()
			if extraZoom ~= timer then return end
			extraZoom = nil
			if enabled and pick() == reactiveProfile and not padInput(false) then zoomStep(dir, extra) end
		end)
		extraZoom = timer
	end
	lastDirection, lastZoomTime = dir, now
end

local events = {'PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','PLAYER_MOUNT_DISPLAY_CHANGED',
	'ZONE_CHANGED','ZONE_CHANGED_INDOORS','ZONE_CHANGED_NEW_AREA','PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD',
	'UPDATE_SHAPESHIFT_FORM','UPDATE_OVERRIDE_ACTIONBAR','UPDATE_VEHICLE_ACTIONBAR','PLAYER_DEAD','PLAYER_ALIVE','PLAYER_UNGHOST','ENCOUNTER_START','ENCOUNTER_END','CINEMATIC_START',
	'CINEMATIC_STOP','QUEST_DETAIL','QUEST_PROGRESS','QUEST_COMPLETE','QUEST_FINISHED','GOSSIP_SHOW',
	'GOSSIP_CLOSED','PLAYER_CONTROL_LOST','PLAYER_CONTROL_GAINED','PLAYER_STARTED_MOVING','PLAYER_FLAGS_CHANGED','GLOBAL_MOUSE_DOWN','PLAYER_LOGOUT'}

local function readDialogue()
	quest, gossip = visible(QuestFrame), visible(GossipFrame)
end

local function resetContext()
 seatPitch,batterySeat=nil,nil
	combatFromFlight=nil
	activityGuid=nil
	activity,activityOrigin,originProfile,gatherGrace,worldRecovery=nil,nil,nil,nil,nil
	diveOrigin,fallStart,groundSpeed,running,movingSince,stoppedSince=nil,nil,0,nil,nil,nil
	manualZoomProfile = nil
	quest, gossip, boss, cinema, moved, afkDismissed, lastZoomTime, lostControl = nil,nil,nil,nil,nil,nil,nil,nil
end

frame:SetScript('OnEvent', function(_, event, unit, guid, control, indicator, vehicleGUID, exit, hasPitch)
	if event == 'PLAYER_LOGOUT' or event == 'PLAYER_LEAVING_WORLD' then
		if manualZoomProfile then manualDistance[manualZoomProfile]=GetCameraZoom() end
		
		restoreFov(); stopEffects(); resetContext(); loading, profile, pending = true,'Protected',nil; return
	elseif event == 'PLAYER_ENTERING_WORLD' then
		local returning=loading
		stopEffects(); loading, profile, pending = nil, nil, nil
		resetContext(); batterySeat=isBattery(); readDialogue(); activity=readActivity(); worldRecovery=returning
	elseif event=='UNIT_ENTERED_VEHICLE' or event=='UNIT_ENTERING_VEHICLE' then
  if unit~='player' then return end
  seatPitch=CPAPI.Scrub(hasPitch)==true
  batterySeat=isBattery(vehicleGUID)
 elseif event=='UNIT_EXITED_VEHICLE' then
  if unit~='player' then return end
  seatPitch,batterySeat=nil,nil
 elseif event:find('^UNIT_SPELLCAST_') then
		if unit~='player' then return end
		local current
		if event=='UNIT_SPELLCAST_START' or event=='UNIT_SPELLCAST_CHANNEL_START' then
			current=readActivity()
			activityGuid=not (issecretvalue and issecretvalue(guid)) and guid or nil
		elseif not (issecretvalue and issecretvalue(guid)) and activityGuid and guid and activityGuid~=guid then
			return
		else activityGuid=nil end
		if not current and activity=='Gathering' then gatherGrace=GetTime()+.35 end
		activity=current
	elseif event == 'UNIT_MODEL_CHANGED' or event == 'UPDATE_SHAPESHIFT_FORM' or event == 'UPDATE_OVERRIDE_ACTIONBAR' then
		if event == 'UNIT_MODEL_CHANGED' and unit ~= 'player' then return end
		local nextProfile = pick()
		if nextProfile == profile and profile ~= 'AFK' and profile ~= 'Protected' and not manual then
			local transformed = HasTempShapeshiftActionBar and HasTempShapeshiftActionBar()
			if frame.transformed ~= (not not transformed) then enter(nextProfile) end
			frame.transformed = not not transformed
		end
	elseif event == 'PLAYER_CONTROL_LOST' then lostControl = true
	elseif event == 'PLAYER_CONTROL_GAINED' then lostControl = nil
	elseif event == 'CINEMATIC_START' then cinema = true
	elseif event == 'CINEMATIC_STOP' then cinema = nil
	elseif event == 'ENCOUNTER_START' then boss = true
	elseif event == 'ENCOUNTER_END' then boss = nil
	elseif event == 'GOSSIP_SHOW' then gossip, moved = true,nil
	elseif event == 'GOSSIP_CLOSED' then gossip = nil
	elseif event == 'QUEST_DETAIL' or event == 'QUEST_COMPLETE' or event == 'QUEST_PROGRESS' then quest, moved = true,nil
	elseif event == 'QUEST_FINISHED' then quest = nil
	elseif event == 'PLAYER_STARTED_MOVING' then moved = true; if profile=='AFK' or pending=='AFK' then override() end
	elseif event == 'GLOBAL_MOUSE_DOWN' then if profile=='AFK' or pending=='AFK' then override() end; return
	elseif event == 'PLAYER_FLAGS_CHANGED' then
		if unit ~= 'player' then return end
		CPAPI.InvalidateGameplay()
	end
	evaluate()
end)

local function configure()
	if resetting then return end
	wipe(manualDistance)
	manualZoomProfile = nil
	for _,key in ipairs(cameraKeys) do settings[key:sub(4)] = db(key) end
	if settings.Defaults then
		resetting = true
		for _,key in ipairs(cameraKeys) do db('Settings/'..key, db.Variables(key):GetDefault()) end
		resetting = false
		return configure()
	end
	local competing = C_AddOns.IsAddOnLoaded('DynamicCam')
	local available = settings.Enabled and not competing and GetCameraZoom
		and CameraZoomIn and CameraZoomOut
	if not available then
		if enabled then
			db:TriggerEvent('OnCameraTravelInterest',false)
			restoreFov()
			local restore = not competing and not protectedView() and not manual and not padInput(false) and baseline
			stopEffects()
			if restore then local delta=restore-GetCameraZoom(); zoomStep(delta>0 and 1 or -1, math.abs(delta)) end
			ticker:Cancel(); frame:UnregisterAllEvents()
		end
		enabled, pending, profile, baseline = false,nil,nil,nil
		resetContext(); loading = nil
		return
	end
	if not enabled then
		enabled, baseline = true, GetCameraZoom()
  batterySeat=isBattery()
		db:TriggerEvent('OnCameraTravelInterest',true)
		readDialogue()
		for _,event in ipairs(events) do
			if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid(event) then frame:RegisterEvent(event) end
		end
		if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid('UNIT_MODEL_CHANGED') then
			frame:RegisterUnitEvent('UNIT_MODEL_CHANGED', 'player')
		end
		for _,event in ipairs({'UNIT_ENTERING_VEHICLE','UNIT_ENTERED_VEHICLE','UNIT_EXITED_VEHICLE','UNIT_SPELLCAST_START','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_INTERRUPTED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_CHANNEL_START','UNIT_SPELLCAST_CHANNEL_STOP'}) do
			if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid(event) then frame:RegisterUnitEvent(event,'player') end
		end
		activity=readActivity()
		ticker = C_Timer.NewTicker(.20,tick)
	elseif profile == 'AFK' and pick() ~= 'AFK' then
		leaveAFK()
		return
	else stopEffects() end
	profile, pending = nil,nil
	evaluate()
end

for key in pairs(db.Variables) do
	if type(key)=='string' and key:sub(1,3)=='dc7' then
		cameraKeys[#cameraKeys+1] = key
		db:RegisterCallback('Settings/'..key, configure)
	end
end
hooksecurefunc('CameraZoomIn', function(n) zoomInput(-1,n) end)
hooksecurefunc('CameraZoomOut', function(n) zoomInput(1,n) end)
db:RegisterCallback('OnPlayerTravelCompleted',function()
	if not enabled or loading then return end
	if manualZoomProfile then manualDistance[manualZoomProfile]=GetCameraZoom() end
	worldRecovery=true
end)
db:RegisterCallback('OnControllerDisconnected', override)
db:RegisterCallback('OnDataLoaded', configure)
EventUtil.ContinueOnAddOnLoaded('DynamicCam', function()
	if enabled then configure() end
end)
