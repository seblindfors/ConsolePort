local _, env = ...;
local Manager, db = Mixin(ConsolePortBarManager, CPAPI.AdvancedSecureMixin), env.db;
---------------------------------------------------------------
env.Manager = Manager;
---------------------------------------------------------------
Manager.Env = {
	_onhide = [[
		self::CancelAssist()
		layers::ClearRegistered()
		layers::ApplyRegistered()
	]];
	_onshow = [[
		self::ApplyBindings()
		mouse::OnBindingsChanged()
		if cursor then cursor::ActionPageChanged() end
	]];
	RefreshBindings = [[
		local owner = ...;
		self::ApplyBindings()
		if owner then
			mouse::OnBindingsChanged()
			if cursor then cursor::OwnerChanged(owner) end
		end
	]];
	-- Registered with the layer controller rather than bound here.
	ApplyBindings = [[
		layers::ClearRegistered()
		if not self:IsVisible() then
			layers::ApplyRegistered()
			return
		end
		for owner, set in pairs(bindings) do
			if self:GetAttribute(owner) then
				for _, entry in pairs(set) do
					layers::SetRegistered(entry[1], entry[2], entry[3], 'ControllerInput', entry[4])
				end
			end
		end
		layers::ApplyRegistered()
	]];
	CancelAssist = [[
		if assist then
			assist:SetAttribute('pressAndHoldAction', assist:GetAttribute('backup-pressAndHold'))
			assist:SetAttribute('backup-pressAndHold', nil)
			assist:SetAttribute('discard-assist-release', true)
			assist, assistAction, assistSpell = nil, nil, nil
			ring::CloseAssist()
		end
	]];
};

---------------------------------------------------------------
-- Secure callbacks
---------------------------------------------------------------

function Manager:OnDataLoaded()
	self:CreateEnvironment()
	self.hasEnvironment = true;
	self:OnPropsChanged()
	self:OnNewBindings(db.Gamepad:GetBindings(true))
end

function Manager:OnPropsChanged(refreshBindings)
	local layout = env.Layout;
	db.Layers:RegisterStateDriver(self, env.Attributes.Visible, env.ConvertDriver(layout.visibility or 'show'))
	local hasVehiclePage = false
	local configured, acquired = 0, 0
	for id, props in pairs(layout.children or {}) do
		if props.type=='Page' and props.page=='override' then hasVehiclePage=true end
		local widget = env:Acquire(props.type, id)
		configured=configured+1
		if widget then
			acquired=acquired+1
			securecallfunction(widget.SetProps, widget, props)
		end
	end
	if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and not hasVehiclePage and env.Presets and env.Presets.Default then
		local preset=env.Presets.Default.children.VehicleL
		if preset then
			local props=CopyTable(preset)
			props.slots,props.pos.x=6,0
			self.fallbackVehicle=env:Acquire(props.type,'FallbackVehicle')
			self.fallbackVehicle:SetProps(props)
		end
	elseif self.fallbackVehicle then
		env:Release(self.fallbackVehicle)
		self.fallbackVehicle=nil
	end
	if CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('layoutCount',acquired==configured and 'observed' or 'incomplete',configured,acquired,
			self.fallbackVehicle and 'fallback' or hasVehiclePage and 'vehicle page' or 'configured only')
	end
	if refreshBindings then
		self:OnNewBindings(self.bindingSnapshot)
	end
end

function Manager:OnNewBindings(bindings)
	self.bindingSnapshot = bindings;
	if self.hasEnvironment then self:Run([[wipe(bindings)]]) end
	env:TriggerEvent('OnNewBindings', bindings)
	self:UpdateOverrides()
end

function Manager:OnBindingIconChanged()
	-- Don't expect this to happen very often, but there are
	-- obviously better ways to handle this than a full refresh.
	self:OnNewBindings(db.Gamepad:GetBindings(true))
end

function Manager:GetBindings(buttonID)
	if buttonID then
		return self.bindingSnapshot and self.bindingSnapshot[buttonID];
	end
	return self.bindingSnapshot;
end

---------------------------------------------------------------
-- Secure environment
---------------------------------------------------------------

function Manager:ClearOverrides()
	if not self.hasEnvironment then return end;
	self:Run([[
		bindings = wipe(bindings);
		layers::ClearRegistered()
		layers::ApplyRegistered()
	]])
end

function Manager:UpdateOverrides()
	if not self.hasEnvironment then return end;
	self:Run([[
		self::ApplyBindings()
		mouse::OnBindingsChanged()
	]])
	CPAPI.JournalEvent('actionbar','UpdateOverrides completed')
end

-- Split here: the controller stores by layer, the engine keys by chord.
function Manager:RegisterOverride(owner, ref, ...)
	for i = 1, select('#', ...) do
		local key = select(i, ...);
		if type(key) == 'string' and key ~= '' then
			local layer, button = key:match('^(.*%-)(.+)$');
			self:Parse([[
				bindings[{owner}] = bindings[{owner}] or newtable();
				bindings[{owner}][{key}] = newtable({layer}, {button}, {ref}, {temporary});
			]], {
				temporary = owner.props and owner.props.page == 'override' and true or false;
				owner  = env:GetSignature(owner);
				key    = key;
				layer  = layer or '';
				button = button or key;
				ref    = ref;
			})
		end
	end
end

function Manager:UnregisterOverride(owner, key) self:Parse([[
	if bindings[{owner}] and bindings[{owner}][{key}] then
		bindings[{owner}][{key}] = nil;
		manager:RunAttribute('ApplyBindings')
	end
]], { owner = env:GetSignature(owner), key = key }) end

function Manager:UnregisterOverrides(owner) self:Parse([[
	if bindings[{owner}] then
		bindings[{owner}] = nil;
		manager:RunAttribute('ApplyBindings')
	end
]], { owner = env:GetSignature(owner) }) end

function Manager:ReleaseSlotOverrides(owner, ref)
	self:Parse([[
		local set = bindings[{owner}]
		if not set then return end
		local changed
		for key, entry in pairs(set) do
			if entry[3] == {ref} then
				set[key] = nil
				changed = true
			end
		end
		if changed then manager:RunAttribute('ApplyBindings') end
	]], { owner = env:GetSignature(owner), ref = ref })
end

---------------------------------------------------------------
-- Initialize manager
---------------------------------------------------------------
Manager:SetFrameRef('Mouse', db.Interact)
Manager:SetFrameRef('Pager', db.Pager)
Manager:SetFrameRef('Layers', db.Layers)
Manager:Run([[
	bindings = {};
	owners   = {};
	manager  = self;
	mouse    = self:GetFrameRef('Mouse');
	pager    = self:GetFrameRef('Pager');
	layers   = self:GetFrameRef('Layers');
]])

---------------------------------------------------------------
-- Targeting module
---------------------------------------------------------------
local PendingBars, PendingParents = {}, {};

function Manager:CacheActionBar(bar)
	if db.Raid then
		return db.Raid:CacheActionBar(bar)
	end
	PendingBars[bar] = true;
end

function Manager:CacheActionButtons(parent)
	if db.Raid then
		return db.Raid:CacheActionButtons(parent)
	end
	PendingParents[parent] = true;
end

EventUtil.ContinueOnAddOnLoaded(CPAPI.TargetAddOn, function()
	db:RunSafe(function()
		Manager:SetFrameRef('Cursor', db.Raid)
		Manager:SetFrameRef('Ring', db.TargetRing)
		Manager:Run([[
			cursor = self:GetFrameRef('Cursor');
			ring   = self:GetFrameRef('Ring');
		]])
		if db.TargetRing then
			Manager:Hook(db.TargetRing, 'OnHide', [[manager::CancelAssist()]])
		end
		for bar in pairs(PendingBars) do
			db.Raid:CacheActionBar(bar)
		end
		for parent in pairs(PendingParents) do
			db.Raid:CacheActionButtons(parent)
		end
		PendingBars, PendingParents = nil, nil;
	end)
end)

---------------------------------------------------------------
-- Unit rerouting
---------------------------------------------------------------
-- While the target ring is held open, route clicks to the unit
-- under the radial stick without committing the target.
function Manager:RegisterReroute(button)
	if button.hasBarReroute then return end
	self:Hook(button, 'OnHide', [[if assist == self then manager::CancelAssist() end]])
	self:Hook(button, 'OnClick', [[
		if not ring then return end;
		if button == 'ControllerInput' then
			if not down and self:GetAttribute('discard-assist-release') then
				self:SetAttribute('discard-assist-release', nil)
				return false
			end
			if down then
				if assist == self then manager::CancelAssist() end
				self:SetAttribute('discard-assist-release', nil)
			elseif assist == self and (not ring:IsShown() or (cursor and cursor:IsShown()) or self:GetAttribute('type') ~= 'action'
				or self:GetAttribute('action') ~= assistAction or pager::GetSpellID(assistAction) ~= assistSpell) then
				manager::CancelAssist()
				self:SetAttribute('discard-assist-release', nil)
				return false
			end
		end
		if ( down and not ring:IsShown() ) then
			-- Assist spell pressed with no assistable target: block the press
			-- and bring up the ring, so the release casts on the hovered unit.
			if ( button == 'ControllerInput'
				and not ( cursor and cursor:IsShown() )
				and not PlayerCanAssist('target')
				and self:GetAttribute('type') == 'action' ) then
				local spellID = pager::GetSpellID(self:GetAttribute('action'))
				if ( spellID and ring::OpenAssist(spellID) ) then
					assist = self;
					assistAction = self:GetAttribute('action')
					assistSpell = spellID
					self:SetAttribute('backup-pressAndHold', self:GetAttribute('pressAndHoldAction'))
					self:SetAttribute('pressAndHoldAction', true)
					return false;
				end
			end
			return
		end
		if not ring:IsShown() then return end;
		local unit = ring::GetHoveredUnit()
		if unit then
			self:SetAttribute('backup-unit', self:GetAttribute('unit'))
			self:SetAttribute('unit', unit)
			if ( not down and button == 'ControllerInput' and assist == self ) then
				-- The press was blocked, so there is no held action to
				-- release; perform the full action instead.
				self:SetAttribute('backup-typerelease', self:GetAttribute('typerelease'))
				self:SetAttribute('typerelease', 'action')
				return nil, 'assist-release'
			end
			return nil, 'reroute';
		end
		if ( not down and button == 'ControllerInput' and assist == self ) then
			manager::CancelAssist()
			self:SetAttribute('discard-assist-release', nil)
			return false
		end
	]], [[
		if message == 'reroute' or message == 'assist-release' then
			self:SetAttribute('unit', self:GetAttribute('backup-unit'))
			self:SetAttribute('backup-unit', nil)
			if message == 'assist-release' then
				self:SetAttribute('typerelease', self:GetAttribute('backup-typerelease'))
				self:SetAttribute('backup-typerelease', nil)
			end
		end
		if ( not down and button == 'ControllerInput' and assist == self ) then
			assist, assistAction, assistSpell = nil, nil, nil;
			self:SetAttribute('pressAndHoldAction', self:GetAttribute('backup-pressAndHold'))
			self:SetAttribute('backup-pressAndHold', nil)
			ring::CloseAssist()
		end
	]])
	button.hasBarReroute = true
end

---------------------------------------------------------------
-- Frontend
---------------------------------------------------------------

local opacityTimer,opacityGoal,opacityGeneration=nil,nil,0
local function observeOpacity(owner,goal,delay)
	if not env('dynamicBarHUD') then
		if opacityTimer then opacityTimer:Cancel();opacityTimer=nil end
		return
	end
	if opacityGoal==goal and opacityTimer then return end
	if opacityTimer then opacityTimer:Cancel() end
	opacityGeneration=opacityGeneration+1
 local generation=opacityGeneration
 opacityGoal=goal
	local function sample()
  if generation~=opacityGeneration then return end
		opacityTimer=nil
		if goal~=opacityGoal or not env('dynamicBarHUD') or not owner:IsVisible() then return end
		if db.Alpha.Goal and db.Alpha.Goal(owner)==goal then
			if db.Alpha.WhenSettled and db.Alpha.WhenSettled(owner,goal,sample) then return end
		end
	
		local actual=owner:GetAlpha()
		if issecretvalue and issecretvalue(actual) then return end
		CPAPI.JournalAdventure('hud','observedAlpha',actual)
		if math.abs(actual-goal)>.02 then
			local row=CPAPI.JournalFinding('hud','OPACITY_MISMATCH',goal,actual,'suspected anomaly','Manager opacity','warning')
			if type(row)=='table' then
				row.fade={activeGoal=db.Alpha.Goal and db.Alpha.Goal(owner),requested=goal,delay=delay,
					idle=not not owner.hudDimmed,dialogue=not not owner.adventureDialogue,hints=not not owner.hintsHaveFocus}
			end
		end
	end

	opacityTimer=C_Timer.NewTimer(delay+.05,sample)
end
function Manager:FadeIn(alpha, time)
	local idle = self.hudDimmed or self.adventureDialogue and env('dynamicBarHUD') and not InCombatLockdown()
	local idleAlpha = (tonumber(env('dynamicBarIdlePercent')) or 40) / 100
	db.Alpha.FadeIn(self, time or .25, alpha or 0, idle and idleAlpha or 1)
	observeOpacity(self,idle and idleAlpha or 1,time or .25)
end

function Manager:FadeOut(alpha, time)
	db.Alpha.FadeOut(self, time or 1, alpha or 1, 0)
	observeOpacity(self,0,time or 1)
end

function Manager:OnHintsFocus()
	self.hintsHaveFocus = true
	self:FadeOut(self:GetAlpha(), .1)
end

function Manager:OnHintsClear()
	self.hintsHaveFocus = false
	self:FadeIn(self:GetAlpha())
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
local hud = CreateFrame('Frame')
local idleTimer, inWorld = nil, true
local flightArt, inFlight = {}, false
local interacting, gossip, quest
local function setFlightArt(active)
	if active == inFlight then return end
	inFlight = active
	if active then
		env:Map('Art', '', function(widget)
			flightArt[widget]=db.Alpha.Goal(widget) or widget:GetAlpha()
			db.Alpha.Cancel(widget)
			widget:SetAlpha(flightArt[widget]*.25)
		end)
	else
		for widget, alpha in pairs(flightArt) do
			if widget:GetAlpha()==alpha*.25 then
				if env('dynamicBarHUD') then db.Alpha.FadeIn(widget,.22,alpha*.25,alpha)
				else db.Alpha.Cancel(widget,alpha) end
			end
			flightArt[widget]=nil
		end
	end
end
db:RegisterCallback('OnAFKPresentationRestored',function(_,fraction)
	if not env('dynamicBarHUD') or InCombatLockdown() or inFlight or Manager.hintsHaveFocus then return end
	env:Map('Art','',function(widget)
		local goal=db.Alpha.Goal(widget) or widget:GetAlpha()
		db.Alpha.FadeIn(widget,.22,goal*fraction,goal)
	end)
end,Manager)
local function hasInteraction()
	local unit=UnitExists('softinteract')
	return (issecretvalue and issecretvalue(unit)) or unit
end
local function mayDim()
	local speed=GetUnitSpeed and GetUnitSpeed('player')
	if not (issecretvalue and issecretvalue(speed)) and speed and speed>0 then return false end
	if hasInteraction() or inFlight or interacting or gossip or quest or (GameMenuFrame and GameMenuFrame:IsShown()) or not inWorld or not env('dynamicBarHUD') or (CPAPI and CPAPI.IsCamelotVersion and not (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.dynamicBarHUD)) or InCombatLockdown() then return false end
	if CPAPI and (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and
		((UnitInVehicle and CPAPI.Gameplay.vehicle()) or (HasVehicleActionBar and HasVehicleActionBar())
		or (HasOverrideActionBar and HasOverrideActionBar()) or (HasTempShapeshiftActionBar and HasTempShapeshiftActionBar())
		or (IsPossessBarVisible and IsPossessBarVisible()) or (HasExtraActionBar and HasExtraActionBar())) then return false end
	if (WorldMapFrame and WorldMapFrame:IsShown()) or (QuestLogFrame and QuestLogFrame:IsShown()) then return false end
	local target = UnitExists('target')
	return not (issecretvalue and issecretvalue(target)) and not target
end
-- Fade only decorative friendly-player names. The plate, health bar, quest
-- markers, interaction icons and every native visibility category keep their owners.
local labels = {}
local tracker, trackerAlpha, trackerGroup, trackerFade
local encounterActive
local previousHover = {}
local function readable(value)
	if issecretvalue and issecretvalue(value) then return nil end
	return value
end
local function restoreLabel(unit)
	local saved=labels[unit]
	if not saved then return end
	labels[unit]=nil
	if not saved.font:IsForbidden() and readable(saved.font:GetAlpha())==saved.dim then saved.font:SetAlpha(saved.original) end
end
local function explorationIdle()
	return Manager.hudDimmed and not Manager.hintsHaveFocus and not encounterActive
		and not (C_Scenario and C_Scenario.IsInScenario and C_Scenario.IsInScenario())
		and not (IsInInstance and IsInInstance()) and not (WorldMapFrame and WorldMapFrame:IsShown())
		and not (QuestLogFrame and QuestLogFrame:IsShown())
end
local function dimPlate(unit,plate)
	if not unit or labels[unit] or not plate or plate:IsForbidden() then return end
	if readable(UnitIsPlayer(unit))~=true or readable(UnitIsFriend('player',unit))~=true
		or readable(UnitIsUnit('player',unit)) or readable(UnitInParty(unit)) or readable(UnitInRaid(unit))
		or readable(UnitIsUnit('mouseover',unit)) or readable(UnitIsUnit('softinteract',unit)) then return end
	local content=plate.UnitFrame
	if not content or content:IsForbidden() then return end
	local font=content.name
	if not font or font:IsForbidden() then return end
	local alpha=readable(font:GetAlpha())
	if alpha and alpha>0 then
		local dim=alpha*.5
		labels[unit]={font=font,original=alpha,dim=dim}
		font:SetAlpha(dim)
	end
end
local function explorationPresentation(urgent)
	local idle=explorationIdle()
	if not idle then
		previousHover.mouseover, previousHover.softinteract=nil,nil
		for unit in pairs(labels) do restoreLabel(unit) end
	elseif C_NamePlate and C_NamePlate.GetNamePlates then
		for _,plate in ipairs(C_NamePlate.GetNamePlates()) do
			if not plate:IsForbidden() then
				local unit
				if plate.GetUnit then unit=readable(plate:GetUnit()) else unit=readable(plate.namePlateUnitToken) end
				dimPlate(unit,plate)
			end
		end
	end
	local current=ObjectiveTrackerFrame
	local fadeTracker=idle and current and not current:IsForbidden() and not current:IsMouseOver()
	if not fadeTracker or tracker~=current then
		if trackerAlpha then
			trackerGroup:Stop()
			if math.abs(tracker:GetAlpha()-trackerAlpha*.4)<.0001 then
				if urgent or not env('dynamicBarHUD') then db.Alpha.Cancel(tracker,trackerAlpha)
				else db.Alpha.FadeIn(tracker,.2,trackerAlpha*.4,trackerAlpha) end
			end
			trackerAlpha=nil
		end
	end
	if fadeTracker and current:IsShown() and not trackerAlpha then
		if tracker~=current then
			tracker=current
			trackerGroup=tracker:CreateAnimationGroup()
			trackerFade=trackerGroup:CreateAnimation('Alpha')
			trackerFade:SetDuration(.55)
			trackerGroup:SetScript('OnFinished',function()
				if trackerAlpha and tracker:GetAlpha()==trackerAlpha then tracker:SetAlpha(trackerAlpha*.4) end
			end)
		end
		trackerAlpha=db.Alpha.Goal(tracker) or tracker:GetAlpha()
		db.Alpha.Cancel(tracker,trackerAlpha)
		trackerFade:SetFromAlpha(trackerAlpha); trackerFade:SetToAlpha(trackerAlpha*.4)
		trackerGroup:Play()
	end
end
-- Contextual presentation is owned by the existing HUD lifecycle.
local function hudActive()
	return inWorld and env('dynamicBarHUD') and (not CPAPI.IsCamelotVersion or CPAPI.ForeverFeatures.dynamicBarHUD)
end
local function safeRegion(region)
	if not region or region:IsForbidden() then return false end
	if region.HasAccessConstraints and readable(region:HasAccessConstraints())~=false then return false end
	if region.HasAnyForbiddenAspects and readable(region:HasAnyForbiddenAspects())~=false then return false end
	return not (region.IsProtected and region:IsProtected())
end
local function nativeWarning()
	return LowHealthFrame and (LowHealthFrame:IsForbidden() or readable(LowHealthFrame:IsVisible())~=false)
end
local edge, edges, breathTimer, oxygen, lastColor, lastWidth, lastHeight, lastAlpha
local manaGate,manaPulse,warningStage
local function observedWarning(stage)
	if stage==warningStage then return end
	warningStage=stage
	if CPAPI.JournalAdventure then CPAPI.JournalAdventure('resourceDisplay',stage) end
end
local lastGate
local function publishPulse(active,source,gate)
	if CPAPI.ManaPulseSource==source and CPAPI.ManaPulseActive==active and lastGate==gate then return end
	lastGate=gate
	CPAPI.ManaPulseActive,CPAPI.ManaPulseSource=active,source
	if CPAPI.JournalCheckpoint then
		local phase=not source and 'released' or active==nil and 'unverified' or active and 'active' or 'inactive'
		CPAPI.JournalCheckpoint('manaPulse',phase,'visible threshold',source,warningStage)
		-- Retain the last request and the inaccessible gate separately across HUD teardown.
		if active then CPAPI.JournalCheckpoint('manaRequest','requested','low mana',source,warningStage)
		elseif gate then CPAPI.JournalCheckpoint('manaGate','unverified','visible threshold',gate,warningStage) end
	end
	if CPAPI.ManaPulseChanged then CPAPI.ManaPulseChanged() end
end
local function drawWarning()
	local color,alpha,low,source,gate
	if hudActive() and UnitIsDeadOrGhost and readable(CPAPI.Gameplay.dead())==false and not nativeWarning() then
		if oxygen then color,alpha='oxygen',.07+.13*(1-oxygen/.2)
		else
			low,source=CPAPI.IsLowMana()
			if low then color,alpha='mana',1
			elseif source=='restricted' and CPAPI.SetManaWarningAlpha then color,alpha='mana','curve' end
		end
	end
	if color~='mana' and manaPulse and manaPulse:IsPlaying() then manaPulse:Stop() end
	if lastAlpha=='curve' and alpha~='curve' then manaGate:SetAlpha(1) end
	if not color then
		if lastAlpha then edge:Hide();lastAlpha=nil;observedWarning('cleared') end
		publishPulse(low,source)
		return
	end
	if not edge then
		manaGate=CreateFrame('Frame',nil,UIParent)
		manaGate:SetAllPoints();manaGate:EnableMouse(false)
		edge=CreateFrame('Frame',nil,manaGate)
		edge:SetAllPoints(); edge:SetFrameStrata('BACKGROUND'); edge:EnableMouse(false)
		edges={}
		for i,points in ipairs({{'TOPLEFT','BOTTOMLEFT'},{'TOPRIGHT','BOTTOMRIGHT'},{'TOPLEFT','TOPRIGHT'},{'BOTTOMLEFT','BOTTOMRIGHT'}}) do
			local strip=edge:CreateTexture(nil,'ARTWORK')
			strip:SetPoint(points[1]); strip:SetPoint(points[2])
			strip:SetColorTexture(1,1,1)
			local clear,solid=CreateColor(1,1,1,0),CreateColor(1,1,1,1)
			local reverse=i==2 or i==3
			strip:SetGradient(i<=2 and 'HORIZONTAL' or 'VERTICAL',reverse and clear or solid,reverse and solid or clear)
			edges[i]=strip
		end
	end
	local width,height=UIParent:GetWidth(),UIParent:GetHeight()
	if lastColor~=color or lastWidth~=width or lastHeight~=height then
		for i,strip in ipairs(edges) do
			if i<=2 then strip:SetWidth(width*.055) else strip:SetHeight(height*.07) end
			strip:SetVertexColor(color=='mana' and .64 or 0,color=='oxygen' and .9 or .12,1)
		end
		lastColor,lastWidth,lastHeight=color,width,height
	end
	if alpha=='curve' then
		local applied,visible,access=CPAPI.SetManaWarningAlpha(manaGate)
		gate=access
		if not applied then
			if manaPulse then manaPulse:Stop() end
			edge:Hide();manaGate:SetAlpha(1);lastAlpha=nil;observedWarning('restricted')
			publishPulse(nil,source,'curve unavailable')
			return
		end
		if visible~=nil then low,source=visible,'pulse curve' end
	end
	if lastAlpha~=alpha then
		edge:SetAlpha(color=='mana' and 1 or alpha)
		edge:Show()
		lastAlpha=alpha
	end
	if color=='mana' then
		if not manaPulse then
			manaPulse=edge:CreateAnimationGroup()
			local pulse=manaPulse:CreateAnimation('Alpha')
			pulse:SetFromAlpha(.06);pulse:SetToAlpha(.21);pulse:SetDuration(.5);pulse:SetSmoothing('IN_OUT')
			manaPulse:SetLooping('BOUNCE')
		end
		if not manaPulse:IsPlaying() then manaPulse:Play() end
		observedWarning(not manaPulse:IsPlaying() and 'animation stopped' or low==nil and 'native alpha unverified' or low and 'mana pulse playing' or 'native gate closed')
	else observedWarning('oxygen') end
	publishPulse(low,source,gate)
end
local function sampleBreath()
	if breathTimer then breathTimer:Cancel(); breathTimer=nil end
	oxygen=nil
	if hudActive() and GetMirrorTimerInfo and GetMirrorTimerProgress and IsSubmerged and CPAPI.Gameplay.underwater() and not CPAPI.Gameplay.dead() then
		for i=1,MIRRORTIMER_NUMTIMERS or 3 do
			local kind,value,maximum,rate,paused=GetMirrorTimerInfo(i)
			if kind=='BREATH' then
				value=readable(GetMirrorTimerProgress(kind)) or readable(value)
				maximum,rate=readable(maximum),readable(rate)
				if value and maximum and rate and maximum>0 and value>=0 and rate<0 and paused~=true and paused~=1 then
					local fraction=value/maximum
					if fraction<=.2 then oxygen=fraction end
					local delay=oxygen and .5 or math.max(.1,(value-maximum*.2)/(-1000*rate))
					breathTimer=C_Timer.NewTimer(delay,sampleBreath)
				end
				break
			end
		end
	end
	drawWarning()
end

local faded=setmetatable({},{__mode='k'})
local function fadeRegion(region,dim)
	if not safeRegion(region) then return end
	local record=faded[region]
	if dim and region:IsVisible() then
		if record and record.original then return end
		local a=readable(region:GetAlpha())
		if not a or a<=0 then return end
		if not record then
			local group=region:CreateAnimationGroup()
			record={group=group,fade=group:CreateAnimation('Alpha')}
			faded[region]=record
			record.fade:SetDuration(.45)
			group:SetScript('OnFinished',function()
				if record.original and safeRegion(region) and readable(region:GetAlpha())==record.original then
					region:SetAlpha(record.dim)
				end
			end)
		end
		record.original,record.dim=a,a*.5
		record.fade:SetFromAlpha(a); record.fade:SetToAlpha(record.dim); record.group:Play()
	elseif record and record.original then
		record.group:Stop()
		if readable(region:GetAlpha())==record.dim then region:SetAlpha(record.original) end
		record.original=nil
	end
end
local classResources={ComboPointPlayerFrame=4,PaladinPowerBarFrame=9,MonkHarmonyBarFrame=12,
	EssencePlayerFrame=19,WarlockPowerFrame=7,MageArcaneChargesFrame=16}
local function updateResources()
	if not UnitPowerType then return end
	local eligible=hudActive() and mayDim() and not Manager.hintsHaveFocus and not encounterActive
		and not (UnitCastingInfo and readable(UnitCastingInfo('player'))) and not (UnitChannelInfo and readable(UnitChannelInfo('player')))
	local function showPower(region,kind)
		if not safeRegion(region) then return end
		local full=false
		if eligible and kind then
			local value,max=readable(UnitPower('player',kind)),readable(UnitPowerMax('player',kind))
			full=max and max>0 and value==max
		end
		fadeRegion(region,full)
	end
	local main=PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
	local bar=main and main.ManaBarArea and main.ManaBarArea.ManaBar or PlayerFrameManaBar
	showPower(bar and bar.GetStatusBarTexture and bar:GetStatusBarTexture(),readable(UnitPowerType('player')))
	for name,kind in pairs(classResources) do showPower(_G[name],kind) end
end

-- Only positively identified cosmetic appearances are eligible. Unknown and
-- restricted auras keep native presentation, including their last minute.
local cosmetic={[16739]=true,[24708]=true,[24709]=true,[24710]=true,[24711]=true}
local buffTimer
local dimIcons={}
local function updateBuffs()
	if buffTimer then buffTimer:Cancel(); buffTimer=nil end
	local nextWake
	if hudActive() and explorationIdle() and not InCombatLockdown() and BuffFrame and BuffFrame.auraFrames and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then
		for _,button in ipairs(BuffFrame.auraFrames) do
			local info=button and not button:IsForbidden() and (not CPAPI.IsObjectRestricted or not CPAPI.IsObjectRestricted(button)) and button.buttonInfo
			local id=info and readable(info.auraInstanceID)
			local aura=id and C_UnitAuras.GetAuraDataByAuraInstanceID('player',id)
			if aura and canaccesstable and not canaccesstable(aura) then aura=nil end
			local expires=aura and readable(aura.expirationTime)
			local rate=aura and readable(aura.timeMod)
			if expires and cosmetic[readable(aura.spellId)] and not readable(aura.isBossAura) then
				local left=(expires-GetTime())/(rate and rate>0 and rate or 1)
				if expires==0 or left>60 then
					local icon=button.Icon
					if safeRegion(icon) then dimIcons[icon]=true; fadeRegion(icon,true) end
					if expires>0 then
						local wake=expires-GetTime()-60*(rate and rate>0 and rate or 1)
						nextWake=math.min(nextWake or wake,wake)
					end
				end
			end
		end
	end
	for icon,seen in pairs(dimIcons) do
		if not seen then fadeRegion(icon,false); dimIcons[icon]=nil else dimIcons[icon]=false end
	end
	if nextWake then buffTimer=C_Timer.NewTimer(math.max(.05,nextWake),updateBuffs) end
end

-- The native subzone and PvP labels follow ZoneTextString's anchor. Move the
-- group together only when it still has its stock anchor and a free top lane.
local noticeOffset,noticeX
local noticeLanes={{0,-4},{-.23,-4},{.23,-4},{-.23,-48},{.23,-48}}
local noticeNeighbors={'MinimapCluster','BuffFrame','PlayerFrame','TargetFrame','ObjectiveTrackerFrame','UIErrorsFrame','RaidWarningFrame','ConsolePortBar','ConsolePortMenuRing'}
local function placeNotice()
	local frame=ZoneTextFrame
	if not safeRegion(frame) or frame:GetNumPoints()~=1 then return end
	local point,parent,relative,x,y=frame:GetPoint()
	if point~='TOP' or parent~=UIParent or relative~='TOP' or x~=(noticeX or 0) or y~=(noticeOffset or -128) then noticeOffset,noticeX=nil,nil; return end
	local offset,shift
	if hudActive() and mayDim() and not encounterActive and not (IsInInstance and IsInInstance())
		and not (frame.IsUserPlaced and frame:IsUserPlaced()) then
		local w,h=UIParent:GetWidth(),UIParent:GetHeight()
		for _,lane in ipairs(noticeLanes) do
			local dx,candidate=math.floor(lane[1]*w),lane[2]
			local center,top=w/2+dx,h+candidate-38
			local free=center>=264 and center<=w-264 and h>=400
			for _,name in ipairs(noticeNeighbors) do
				local other=_G[name]
				if safeRegion(other) and other:IsVisible() and other.GetRect then
					local l,b,width,height=other:GetRect()
					if readable(l) and readable(b) and readable(width) and readable(height) then
						local ratio=other:GetEffectiveScale()/UIParent:GetEffectiveScale()
						if l*ratio<center+256 and (l+width)*ratio>center-256 and b*ratio<top and (b+height)*ratio>top-92 then free=false;break end
					end
				end
			end
			if free then offset,shift=candidate,dx;break end
		end
	end
	if offset~=noticeOffset or shift~=noticeX then
		frame:ClearAllPoints(); frame:SetPoint(point,parent,relative,shift or 0,offset or -128)
		noticeOffset,noticeX=offset,shift
	end
end

local questActivity = {PLAYER_FLAGS_CHANGED=true,PLAYER_STARTED_MOVING=true,PLAYER_STOPPED_MOVING=true,CONTROLLER_ACTIVITY=true,QUEST_ACCEPTED=true, QUEST_WATCH_UPDATE=true, QUEST_TURNED_IN=true,
	QUEST_AUTOCOMPLETE=true, QUEST_WATCH_LIST_CHANGED=true, MAP_VISIBILITY=true, TRACKER_FOCUS=true,
	ENCOUNTER_START=true, ENCOUNTER_END=true, SCENARIO_UPDATE=true}
local waypointOwnsAlpha,waypointActive
local function waypointPresentation()
	if not (CPAPI and CPAPI.IsRetailVersion and SuperTrackedFrame and C_SuperTrack and Enum and Enum.SuperTrackingType) then return end
	local frame=SuperTrackedFrame
	local enabled=Manager.hudDimmed and env('dynamicBarHUD')
		and C_SuperTrack.GetHighestPrioritySuperTrackingType()==Enum.SuperTrackingType.UserWaypoint
	waypointActive=enabled
	if enabled and not waypointOwnsAlpha and not frame:IsIgnoringParentAlpha() then
		frame:SetIgnoreParentAlpha(true);waypointOwnsAlpha=true
	elseif not enabled and waypointOwnsAlpha then
		frame:SetIgnoreParentAlpha(false);waypointOwnsAlpha=nil
	end
end
if CPAPI and CPAPI.IsRetailVersion and EventUtil and EventUtil.ContinueOnAddOnLoaded then
	EventUtil.ContinueOnAddOnLoaded('Blizzard_QuestNavigation',function()
		local frame=SuperTrackedFrame
		if not frame or not frame.UpdateAlpha then return end
		frame:HookScript('OnEvent',function(_,event)
			if event=='SUPER_TRACKING_CHANGED' or event=='NAVIGATION_FRAME_CREATED' or event=='NAVIGATION_FRAME_DESTROYED' then waypointPresentation() end
		end)
		hooksecurefunc(frame,'UpdateAlpha',function(self)
			if not waypointActive or not self.navFrame or self.transparentUntil or self:IsMouseOver() then return end
			if self:GetAlpha()~=1 and C_Navigation.HasValidScreenPosition() and (self:GetTargetAlphaBaseValue() or 0)>0 then self:SetAlpha(1) end
		end)
		waypointPresentation()
	end)
end
local function refreshOpacity(urgent)
	waypointPresentation()
	if not Manager.hintsHaveFocus then
		if urgent then db.Alpha.Cancel(Manager,1);observeOpacity(Manager,1,0) else Manager:FadeIn(Manager:GetAlpha()) end
	end
	explorationPresentation(urgent)
	updateResources(); updateBuffs(); placeNotice()
end
db:RegisterCallback('OnAdventureDialogue',function(_,shown)
	Manager.adventureDialogue=shown or nil
	if env('dynamicBarHUD') and not Manager.hintsHaveFocus then Manager:FadeIn(Manager:GetAlpha()) end
end,Manager)
local lastInput
local function updateHUD(_, event, unit)
	if event=='PLAYER_FLAGS_CHANGED' and unit~='player' then return end
	if event=='ADDON_RESTRICTION_STATE_CHANGED' then drawWarning();return end
	if event and (event=='UNIT_POWER_UPDATE' or event=='UNIT_MAXPOWER' or event=='UNIT_DISPLAYPOWER' or event:match('^UNIT_SPELLCAST_')) then
		updateResources(); drawWarning(); return
	end
	if event and event:match('^MIRROR_TIMER_') then
		if event=='MIRROR_TIMER_STOP' and unit=='BREATH' then
			if breathTimer then breathTimer:Cancel(); breathTimer=nil end
			oxygen=nil; drawWarning()
		elseif unit=='BREATH' or event=='MIRROR_TIMER_PAUSE' then sampleBreath() end
		return
	end
	if event=='NAME_PLATE_UNIT_REMOVED' then restoreLabel(unit); return end
	if event=='NAME_PLATE_UNIT_ADDED' then
		if explorationIdle() and C_NamePlate and C_NamePlate.GetNamePlateForUnit then dimPlate(unit,C_NamePlate.GetNamePlateForUnit(unit)) end
		return
	end
	if event=='UPDATE_MOUSEOVER_UNIT' or event=='PLAYER_SOFT_INTERACT_CHANGED' then
		if explorationIdle() and C_NamePlate and C_NamePlate.GetNamePlateForUnit then
			local token=event=='UPDATE_MOUSEOVER_UNIT' and 'mouseover' or 'softinteract'
			local old=previousHover[token]
			local plate=C_NamePlate.GetNamePlateForUnit(token)
			local unit=plate and not plate:IsForbidden() and plate.GetUnit and readable(plate:GetUnit())
			if old and old~=unit then dimPlate(old,C_NamePlate.GetNamePlateForUnit(old)) end
			if unit then restoreLabel(unit) end
			previousHover[token]=unit or nil
		end
		if event=='UPDATE_MOUSEOVER_UNIT' then return end
	end
	if event=='GROUP_ROSTER_UPDATE' then
		if explorationIdle() then
			for key in pairs(labels) do restoreLabel(key) end
			explorationPresentation()
		end
		return
	end
	if event=="ENCOUNTER_START" then encounterActive=true
	elseif event=="ENCOUNTER_END" or event=="PLAYER_ENTERING_WORLD" then encounterActive=nil end
	local wasDimmed = Manager.hudDimmed
	if questActivity[event] then
		if idleTimer then idleTimer:Cancel(); idleTimer=nil end
		Manager.hudDimmed=false
	end
	if event == 'PLAYER_INTERACTION_MANAGER_FRAME_SHOW' then interacting=true
	elseif event == 'PLAYER_INTERACTION_MANAGER_FRAME_HIDE' then interacting=nil
	elseif event == 'GOSSIP_SHOW' then gossip=true elseif event == 'GOSSIP_CLOSED' then gossip=nil
	elseif event == 'QUEST_DETAIL' or event == 'QUEST_PROGRESS' or event == 'QUEST_COMPLETE' then quest=true
	elseif event == 'QUEST_FINISHED' then quest=nil
	elseif event == 'PLAYER_ENTERING_WORLD' or event == 'PLAYER_LEAVING_WORLD' then interacting,gossip,quest=nil,nil,nil end
	if event == 'PLAYER_LEAVING_WORLD' then inWorld = false
	elseif event == 'PLAYER_ENTERING_WORLD' then inWorld = true end
	local gliding=CPAPI.Gameplay.gliding()
	local taxi=UnitOnTaxi and readable(UnitOnTaxi('player'))
	local riding=IsMounted and CPAPI.Gameplay.mounted() and GetUnitSpeed and (readable(GetUnitSpeed('player')) or 0)>0
	local travel=hudActive() and not InCombatLockdown() and not encounterActive and not Manager.hintsHaveFocus
		and not interacting and not quest and not gossip and not readable(UnitExists('target')) and not hasInteraction()
		and (taxi or gliding or riding) and not (UnitInVehicle and CPAPI.Gameplay.vehicle())
	setFlightArt(not not travel)
	if not event or event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_LEAVING_WORLD' or event=='PLAYER_DEAD'
		or event=='PLAYER_ALIVE' or event=='PLAYER_UNGHOST' then sampleBreath() else drawWarning() end
	if event == 'PLAYER_REGEN_DISABLED' or not mayDim() then
		if idleTimer then idleTimer:Cancel(); idleTimer = nil end
		Manager.hudDimmed = false
	elseif not idleTimer and not Manager.hudDimmed then
		local timer
		local function expire()
			if timer ~= idleTimer then return end
			local delay=lastInput and 15-(GetTime()-lastInput)
			if delay and delay>0 then timer=C_Timer.NewTimer(delay,expire);idleTimer=timer;return end
			idleTimer = nil
			if mayDim() then Manager.hudDimmed = true; CPAPI.JournalState('hud','dimmed',true); refreshOpacity() end
		end
		timer=C_Timer.NewTimer(15,expire)
		idleTimer = timer
	end
	local urgent=event=='PLAYER_REGEN_DISABLED' or event=='ENCOUNTER_START' or event=='PLAYER_SOFT_INTERACT_CHANGED' and hasInteraction()
		or interacting or gossip or quest or not env('dynamicBarHUD')
	if urgent and tracker and db.Alpha.Goal(tracker) then db.Alpha.Cancel(tracker,db.Alpha.Goal(tracker)) end
	if event=='PLAYER_REGEN_DISABLED' or event=='PLAYER_TARGET_CHANGED' then CPAPI.JournalHUD(Manager.hudDimmed) end
	if wasDimmed~=Manager.hudDimmed then CPAPI.JournalState('hud','dimmed',Manager.hudDimmed) end
	if urgent or not event or questActivity[event] or wasDimmed ~= Manager.hudDimmed then refreshOpacity(urgent)
	else updateResources(); placeNotice() end
end
function CPAPI.HUDControllerActivity()
	if not idleTimer and not Manager.hudDimmed then return end
	lastInput=GetTime()
	if Manager.hudDimmed then updateHUD(nil,'CONTROLLER_ACTIVITY') end
end
local function configureHUD()
	hud:UnregisterAllEvents()
	if env('dynamicBarHUD') and (not CPAPI or not CPAPI.IsCamelotVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.dynamicBarHUD)) then
		for _, event in ipairs({'PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','PLAYER_TARGET_CHANGED',
			'PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD'}) do hud:RegisterEvent(event) end
		if CPAPI and (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) then
			for _, event in ipairs({'PLAYER_DEAD','PLAYER_ALIVE','PLAYER_UNGHOST','PLAYER_CONTROL_LOST','PLAYER_CONTROL_GAINED','ADDON_RESTRICTION_STATE_CHANGED','PLAYER_FLAGS_CHANGED','PLAYER_STARTED_MOVING','PLAYER_STOPPED_MOVING','PLAYER_MOUNT_DISPLAY_CHANGED','ZONE_CHANGED','ZONE_CHANGED_NEW_AREA','DISPLAY_SIZE_CHANGED','UI_SCALE_CHANGED','MIRROR_TIMER_START','MIRROR_TIMER_STOP','MIRROR_TIMER_PAUSE','ENCOUNTER_START','ENCOUNTER_END','SCENARIO_UPDATE','NAME_PLATE_UNIT_ADDED','NAME_PLATE_UNIT_REMOVED','UPDATE_MOUSEOVER_UNIT','GROUP_ROSTER_UPDATE','PLAYER_SOFT_INTERACT_CHANGED','QUEST_ACCEPTED','QUEST_WATCH_UPDATE','QUEST_TURNED_IN','QUEST_AUTOCOMPLETE','QUEST_WATCH_LIST_CHANGED','PLAYER_IS_GLIDING_CHANGED','PLAYER_INTERACTION_MANAGER_FRAME_SHOW','PLAYER_INTERACTION_MANAGER_FRAME_HIDE','QUEST_DETAIL','QUEST_COMPLETE','QUEST_PROGRESS','QUEST_FINISHED','GOSSIP_SHOW','GOSSIP_CLOSED','UPDATE_VEHICLE_ACTIONBAR','UPDATE_OVERRIDE_ACTIONBAR','UPDATE_SHAPESHIFT_FORM','UPDATE_POSSESS_BAR','UPDATE_EXTRA_ACTIONBAR'}) do
				if not CPAPI.IsEventValid or CPAPI.IsEventValid(event) then hud:RegisterEvent(event) end
			end
			for _,event in ipairs({'UNIT_POWER_UPDATE','UNIT_MAXPOWER','UNIT_DISPLAYPOWER','UNIT_SPELLCAST_START','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_CHANNEL_START','UNIT_SPELLCAST_CHANNEL_STOP'}) do
				if not CPAPI.IsEventValid or CPAPI.IsEventValid(event) then hud:RegisterUnitEvent(event,'player') end
			end
			if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid('UNIT_ENTERED_VEHICLE') then hud:RegisterUnitEvent('UNIT_ENTERED_VEHICLE','player') end
			if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid('UNIT_EXITED_VEHICLE') then hud:RegisterUnitEvent('UNIT_EXITED_VEHICLE','player') end
		end
	end
	updateHUD()
end
local hooked={}
local function watchExplorationPanels()
	if LowHealthFrame and not hooked[LowHealthFrame] then
		hooked[LowHealthFrame]=true
		LowHealthFrame:HookScript('OnShow',drawWarning)
		LowHealthFrame:HookScript('OnHide',drawWarning)
	end
	if BuffFrame and BuffFrame.UpdateAuraButtons and not hooked[BuffFrame] then
		hooked[BuffFrame]=true
		hooksecurefunc(BuffFrame,'UpdateAuraButtons',function()
			if next(dimIcons) or hudActive() and explorationIdle() then updateBuffs() end
		end)
	end
	for _,name in ipairs({'WorldMapFrame','QuestLogFrame','ObjectiveTrackerFrame'}) do
		local panel=_G[name]
		if panel and not hooked[panel] then
			hooked[panel]=true
			local function wake()
				if env('dynamicBarHUD') then updateHUD(nil,name=='ObjectiveTrackerFrame' and 'TRACKER_FOCUS' or 'MAP_VISIBILITY') end
			end
			panel:HookScript('OnShow',wake)
			if name=='ObjectiveTrackerFrame' then panel:HookScript('OnEnter',wake); panel:HookScript('OnLeave',wake) else panel:HookScript('OnHide',wake) end
		end
	end
end
watchExplorationPanels()
if EventUtil then
	for _,addon in ipairs({'Blizzard_WorldMap','Blizzard_ObjectiveTracker','Blizzard_BuffFrame','Blizzard_UnitFrame'}) do EventUtil.ContinueOnAddOnLoaded(addon,watchExplorationPanels) end
end
hud:SetScript('OnEvent', updateHUD)
if GameMenuFrame then
	local function menuChanged() if env('dynamicBarHUD') then updateHUD(nil,'MENU_CHANGED') end end
	GameMenuFrame:HookScript('OnShow',menuChanged)
	GameMenuFrame:HookScript('OnHide',menuChanged)
end
env:RegisterCallback('Settings/dynamicBarHUD', configureHUD, hud)
env:RegisterCallback('Settings/dynamicBarIdlePercent', configureHUD, hud)
env:RegisterSafeCallback('OnDataLoaded', configureHUD, hud)

db:RegisterCallback('OnHintsFocus', Manager.OnHintsFocus, Manager)
db:RegisterCallback('OnHintsClear', Manager.OnHintsClear, Manager)
db:RegisterSafeCallback('OnNewBindings', Manager.OnNewBindings, Manager)
db:RegisterSafeCallback('OnBindingIconChanged', Manager.OnBindingIconChanged, Manager)
env:RegisterSafeCallback('OnDataLoaded', Manager.OnDataLoaded, Manager)
env:RegisterSafeCallback('OnLayoutChanged', Manager.OnPropsChanged, Manager)


-- Blizzard uses a separate presentation table for personal scrolling text.
-- Native outgoing world text and other message frames have independent owners.
if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	local suppressed, originals = {}, {}
	local categories = {
		floatingCombatTextDodgeParryMiss_v2=true, floatingCombatTextDamageReduction_v2=true,
		floatingCombatTextCombatState_v2=true, floatingCombatTextEnergyGains_v2=true,
		floatingCombatTextPeriodicEnergyGains_v2=true, floatingCombatTextComboPoints_v2=true,
	}
	local function applyFilter()
		local types = CombatTextTypeInfo
		if not types then
			if CPAPI.JournalStage then CPAPI.JournalStage('combatFilter','unverified','no native types') end
			return
		end
		local expected,actual,replaced=0,0,0
		local filtering=env('criticalCombatText')
		if filtering then
			for name, info in pairs(types) do
				if info ~= suppressed and (categories[info.cvar] or name:find('DAMAGE',1,true)
					or name:find('HEAL',1,true) and name ~= 'HEALTH_LOW' or name=='ABSORB_ADDED') then
					originals[name], types[name] = info, suppressed
				end
				if originals[name] then
					expected=expected+1
					if types[name]==suppressed then actual=actual+1 end
				end
			end
		else
			for name, info in pairs(originals) do
				if types[name] == suppressed then
					if info.cvar then info.show = C_CVar.GetCVarBool(info.cvar) and 1 or nil end
					types[name] = info
					expected=expected+1
					if types[name]==info then actual=actual+1 end
				else replaced=replaced+1 end
			end
			wipe(originals)
		end
		if CPAPI.JournalCheckpoint then
			CPAPI.JournalCheckpoint('combatFilter',expected~=actual and 'mismatch' or replaced>0 and 'unverified'
				or expected==0 and 'unverified' or filtering and 'observed' or 'restored',expected,actual,
				filtering and 'suppression table' or 'foreign changes '..replaced)
		end
	end
	env:RegisterCallback('Settings/criticalCombatText', applyFilter)
	env:RegisterSafeCallback('OnDataLoaded', applyFilter)
	EventUtil.ContinueOnAddOnLoaded('Blizzard_CombatText', applyFilter)
end
