---------------------------------------------------------------
-- Interact button
---------------------------------------------------------------
-- Simple interact button using center-fixed cursor, when given
-- macro condtions apply.

local _, db = ...;
local Interact = db:Register('Interact', CPAPI.DataHandler(ConsolePortInteract))

Interact:SetAttribute('_onstate-override', [[
	self:SetAttribute('enabled', newstate)
	self:RunAttribute('OnOverrideChanged', newstate)
]])
Interact:SetAttribute('OnOverrideChanged', CPAPI.ConvertSecureBody([[
	local action = ...;
	local slug, name = self:GetAttribute('slug'), self:GetName();
	if action then
		layers::Claim(name, 'OVERRIDE', slug, 'binding', action)
	else
		layers::Release(name, slug)
	end
]]))
Interact:SetAttribute('OnBindingsChanged', [[
	self:RunAttribute('OnOverrideChanged', self:GetAttribute('enabled'))
]])

function Interact:OnDataLoaded()
	local button = db('interactButton')
	local condition = db('interactCondition')

	self:SetAttribute('slug', button)
	self:SetFrameRef('Layers', db.Layers)
	self:Execute([[ layers = self:GetFrameRef('Layers') ]])
	db.Layers:ReleaseAll(self)
	UnregisterStateDriver(self, 'override')

	if ( IsBindingForGamePad(button) and not CPAPI.IsCamelotVersion ) then
		RegisterStateDriver(self, 'override', condition)
		self:Execute([[self:RunAttribute('OnBindingsChanged')]])
	end

	return CPAPI.KeepMeForLater;
end

db:RegisterSafeCallback('Settings/interactButton', Interact.OnDataLoaded, Interact)
db:RegisterSafeCallback('Settings/interactCondition', Interact.OnDataLoaded, Interact)
-- One request per taxi flight, shared by the toolbar, radial and secure HUD button.
-- Returning from the request does not tell us whether Blizzard accepted a stop.
if CPAPI.IsModernVersion and UnitOnTaxi and TaxiRequestEarlyLanding then
	function CPAPI.RequestTaxiStop()
		if not UnitOnTaxi('player') or CPAPI.taxiStopRequested then return end
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('taxiStop','requested','next flight point') end
		TaxiRequestEarlyLanding()
		CPAPI.taxiStopRequested=true
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('taxiStop','request returned','next flight point','unverified') end
		print('Taxi: Stop at next flight point requested.')
	end
	function CPAPI.ObserveTaxiEnd()
		if CPAPI.taxiStopRequested and not UnitOnTaxi('player') then
			CPAPI.taxiStopRequested=nil
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('taxiStop','flight ended','next flight point','stop location unverified') end
		end
	end
	Interact:RegisterEvent('PLAYER_CONTROL_GAINED')
	Interact:HookScript('OnEvent',function(_,event)
		if event=='PLAYER_CONTROL_GAINED' then CPAPI.ObserveTaxiEnd() end
	end)
end
-- One secure transition per combat entry. References are installed outside
-- lockdown; quest offers, reward panels and generic popups never enter this list.
if CPAPI.IsRetailVersion then
	-- User-initiated observation only. The timer and samples expire after 15 seconds.
	local diagnostic
	local function snapshot()
		local function value(v) return tostring(CPAPI.Scrub(v)) end
		local click=db('UICursorLeftClick') or 'PAD1'
		local node=db.Cursor and db.Cursor.GetCurrentNode and db.Cursor:GetCurrentNode()
		local alpha=node and node.GetEffectiveAlpha and not node:IsForbidden() and node:GetEffectiveAlpha()
		return ('combat=%s panel=%s lease=%s pointer=%s look=%s click=%s:%s Down=%s taxi=%s map=%s focusAlpha=%s facing=%s zoom=%s'):format(
			value(InCombatLockdown()),value(PVPUIFrame and PVPUIFrame:IsVisible()),value(db.Mouse and db.Mouse.nativeQueuePointer),
			value(IsGamePadCursorControlEnabled()),value(IsGamePadFreelookEnabled()),value(GetCVar('GamePadCursorLeftClick')),
			value(GetBindingAction(click,true)),value(GetBindingAction('PADDDOWN',true)),value(UnitOnTaxi('player')),
			value(WorldMapFrame and WorldMapFrame:GetMapID()),value(alpha),value(GetPlayerFacing()),value(GetCameraZoom()))
	end
	SLASH_CPVRSTATE1='/cpvrstate'
	SlashCmdList.CPVRSTATE=function(input)
		if input~='trace' then local line=snapshot(); print(line); CPAPI.RecordDiagnostic(line); return end
		if diagnostic then diagnostic:Cancel() end
		local samples,last={},nil
		local function sample(i)
			local line=snapshot()
			if line~=last then samples[#samples+1]=i..'s '..line;last=line end
		end
		sample(0)
		local ticks=0
		diagnostic=C_Timer.NewTicker(.5,function()
			ticks=ticks+1;sample(ticks*.5)
			if ticks==30 then
				diagnostic=nil
				for _,line in ipairs(samples) do print(line); CPAPI.RecordDiagnostic(line) end
			end
		end,30)
	end
end

if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	local panels = {'CharacterFrame','PlayerSpellsFrame','CollectionsJournal','WorldMapFrame',
		'AchievementFrame','ProfessionsFrame','ProfessionsBookFrame','PVEFrame','PVPUIFrame',
		'EncounterJournal','CalendarFrame','FriendsFrame','CommunitiesFrame','HousingDashboardFrame',
		'ArchaeologyFrame','ConsolePortConfig'}
	if CPAPI.IsCamelotVersion then
		-- Only menu destinations. Quest offers, rewards and shared prompts
		-- have distinct owners and must survive the transition.
		for _,name in ipairs({'SpellBookFrame','PlayerTalentFrame','LFGParentFrame','LegacySystemFrame',
			'GuildFrame','QuestLogFrame','PVPFrame','TradeSkillFrame'}) do
			panels[#panels+1]=name
		end
	end
	local owner = CreateFrame('Frame',nil,UIParent,'SecureHandlerStateTemplate')
	local registered={}
	local function loadPanels()
		for index,name in ipairs(panels) do
			local panel = _G[name]
			if panel and panel.IsObjectType and panel:IsObjectType('Frame') and not panel:IsForbidden() then
				if registered[index]~=panel then
					owner:SetFrameRef('panel'..index,panel)
					registered[index]=panel
				end
			end
		end
	end
	owner:SetAttribute('_onstate-combat', ([[
		if newstate == 'combat' then
			for i=1,%d do
				local panel = self:GetFrameRef('panel'..i)
				if panel and panel:IsProtected() and panel:IsShown() then panel:Hide(true) end
			end
		end
	]]):format(#panels))
	owner:RegisterEvent('ADDON_LOADED')
	owner:RegisterEvent('PLAYER_REGEN_ENABLED')
	owner:RegisterEvent('PLAYER_REGEN_DISABLED')
	owner:SetScript('OnEvent',function(_,event)
		if event=='PLAYER_REGEN_DISABLED' then
			local changed
			for i,panel in pairs(registered) do
				if not panel:IsForbidden() and panel:IsShown() then
					changed=true
					if not panel:IsProtected() then panel:Hide() end
				end
			end
			if changed and CPAPI.JournalCheckpoint then
				CPAPI.JournalCheckpoint('combatPanels','requested','menu panels hidden')
				-- The secure state driver and the combat event can run in either order.
				C_Timer.After(0,function()
					if not InCombatLockdown() then return end
					for i,panel in pairs(registered) do
						if not panel:IsForbidden() and panel:IsVisible() then
							return CPAPI.JournalCheckpoint('combatPanels','incomplete','menu panels hidden',panels[i])
						end
					end
					CPAPI.JournalCheckpoint('combatPanels','observed','menu panels hidden','none visible')
				end)
			end
		elseif not InCombatLockdown() then loadPanels() end
	end)
	db:RegisterCallback('OnConfigLoaded',function() if not InCombatLockdown() then loadPanels() end end,owner)
	loadPanels()
	RegisterStateDriver(owner,'combat','[combat] combat; idle')
end
