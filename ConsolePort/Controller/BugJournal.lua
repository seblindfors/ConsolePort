-- Retail bug journal. Collection is event driven; the reader is built on demand.
if not (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.vrBugSound)) then return end
local addon, db = ...
local frame = CreateFrame('Frame')
local store, session, version, build
local index, current = {}, false
local nextSound = 0
local reader, box, heading, soundButton
local all = true

local function plain(value, limit)
	if issecretvalue and issecretvalue(value) then return '<restricted>' end
	if type(value)~='string' then return '' end
	if #value>limit and CPAPI.JournalClip then return CPAPI.JournalClip('error context',value,limit) end
	return value:sub(1, limit)
end

-- The security API accepts named fields only. An object's presence in a
-- dispatcher does not expose the security status of its frame-keyed entry.
local function fieldOwner(object, field)
	if not object or not issecurevariable then return 'unavailable' end
	local ok, secure, writer = pcall(issecurevariable, object, field)
	if not ok then return 'unavailable' end
	if secure then return 'secure' end
	local name = plain(writer, 80)
	return name ~= '' and name or 'unattributed'
end

-- Only read named fields. Blizzard's pending-listing flag is a local,
-- so checking the global of the same name would report a false secure result.
function CPAPI.JournalListingOwners()
	local listing, browse = LFGListingFrame, LFGBrowseFrame
	return fieldOwner(listing,'categorySelection'),fieldOwner(listing,'selectedActivities'),
		fieldOwner(listing,'dirty'),fieldOwner(listing,'activities'),
		fieldOwner(browse and browse.CategoryDropdown,'selectedCategoryID')
end

-- Observe the inputs to UpdatePostButtonEnableState as well as its later
-- outputs. No player, party, comment, or result content is retained.
function CPAPI.JournalFinderFields()
 local form,browse=LFGListingFrame,LFGBrowseFrame
 local view=form and form.ActivityView
 local style=view and view.PlayStyleDropdown
 local voice=view and view.VoiceChatDropdown
 local category,count,dirty,activities,search=CPAPI.JournalListingOwners()
 return {category=category,count=count,dirty=dirty,activities=activities,search=search,
  view=fieldOwner(form,'viewState'),style=fieldOwner(view,'generalPlaystyle'),
  commentRequired=fieldOwner(view,'commentRequired'),voice=fieldOwner(form,'voiceMode'),
  styleMenu=fieldOwner(style,'menuDescription'),voiceMenu=fieldOwner(voice,'menuDescription'),
  activityFilter=fieldOwner(browse and browse.ActivityDropdown,'selectedValues'),
  searching=fieldOwner(browse,'searching')}
end

-- Sample only while this addon adopts a native Retail bar, outside combat.
-- Field ownership is observable; C-side taint propagation is not.
local setupEvidence={}
local function observeBarSetup(frame,stage)
	if not (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) or not frame or frame:IsForbidden() then return end
	local name=frame:GetName()
	if not name then return end
	local row=setupEvidence[name] or {}
	setupEvidence[name]=row
	row[stage]={visibility=fieldOwner(frame,'isShownExternal'),buttons=fieldOwner(frame,'actionButtons'),
		layout=fieldOwner(frame,'UpdateGridLayout')}
	if store then setupEvidence.session,setupEvidence.version=session,version;store.barSetupEvidence=setupEvidence end
end
local function observerFailure(reason)
	if store then
		if type(store.monitor)=='table' then store.monitor.captureErrors=(tonumber(store.monitor.captureErrors) or 0)+1 end
		store.observerErrors=(tonumber(store.observerErrors) or 0)+1
		local site=plain(reason,256):match('([%w_]+%.lua:%d+)') or 'unreadable'
		store.lastCaptureFailure={session=session,version=version,build=build,reason=site}
		if CPAPI.JournalInternalFailure then CPAPI.JournalInternalFailure('capture',reason) end
	end
end

function CPAPI.ObserveBarSetup(frame,stage)
	local ok,reason=pcall(observeBarSetup,frame,stage)
	if not ok then observerFailure(reason) end
end

-- Read only named security metadata. Keep the last observation and the first
-- insecure observation of the exact native action field implicated in combat.
-- Neither an insecure field nor its first observation identifies the original writer call.
local boundary
function CPAPI.ObserveNativeActionBoundary(stage)
 if not CPAPI.IsRetailVersion or not store or boundary and boundary.firstInsecure then return end
 local owner=fieldOwner(MultiBarLeftButton11,'action')
 boundary=boundary or {session=session,version=version}
 if owner~='secure' and owner~='unavailable' then
  boundary.firstInsecure={stage=stage,at=GetTime(),owner=owner,neighbor=fieldOwner(MultiBarLeftButton10,'action')}
  boundary.preceding=boundary.latest
 else
  local latest=boundary.latest or {}
  latest.stage,latest.owner,latest.at=stage,owner,GetTime()
  boundary.latest=latest
 end
 store.nativeActionBoundary=boundary
end

local function barEvidence(target, method)
	local evidence = {target=target, method=method, combat=InCombatLockdown()}
	if target then
		local button = _G[target]
		evidence.global = fieldOwner(_G, target)
		if button then
			for _, field in ipairs({'action', 'Update', 'UpdatePressAndHoldAction', 'isShownExternal', 'actionButtons', 'UpdateGridLayout'}) do
				evidence[field] = fieldOwner(button, field)
			end
		end
	end
	if CPAPI.IsRetailVersion then
  CPAPI.ObserveNativeActionBoundary('native failure')
  evidence.leftButton11Action=fieldOwner(MultiBarLeftButton11,'action')
  if boundary then evidence.firstInsecure=boundary.firstInsecure;evidence.preceding=boundary.preceding end
 end
 evidence.stanceLayout = fieldOwner(StanceBar, 'UpdateGridLayout')
	evidence.layout = fieldOwner(EditModeManagerFrame, 'UpdateActionBarLayout')
	evidence.bottomLayout=fieldOwner(EditModeManagerFrame,'UpdateBottomActionBarPositions')
	evidence.stancePoint=fieldOwner(StanceBar,'SetPointBase')
	evidence.stanceClear=fieldOwner(StanceBar,'ClearAllPointsBase')
	evidence.eventFrames = fieldOwner(ActionBarActionEventsFrame, 'frames')
	evidence.updateFrames = fieldOwner(ActionBarButtonUpdateFrame, 'frames')
	local parent=target and (target:match('^(MultiBar%w-)Button') or target:match('^ActionButton%d+$') and 'MainActionBar')
	local setup=setupEvidence[target] or setupEvidence[parent]
	if setup then evidence.setupBefore=setup.before;evidence.setupAfter=setup.after;evidence.setupSession=session end
	return evidence
end

local sources={UnitHotkeys='targeting',Targetring='targeting',Mouse='mouse',Cursor='navigation',DynamicCamera='camera',
	Cluster='actionbar/hud',Manager='actionbar/hud',Companion='companion',CompanionModel='companion',GamepadLight='feedback',BatteryIcons='feedback',
	FeedbackDevices='controller',Input='input',Layers='bindings',ConfigTransfer='configuration',Presets='rings',
	InventoryAutomation='inventory',RetailServices='automation',TempAbility='vehicle'}
local function clip(field,value,max,metadata)
	if CPAPI.JournalClip then return CPAPI.JournalClip(field,value,max,metadata) end
	return plain(value,max)
end
local function errorKey(message,stack)
	local signature=CPAPI.JournalSignature
	if signature then return signature(message)..':'..signature(stack) end
	return message..'\n'..stack
end
local function errorRoom(priority,incoming)
	local rows=store.errors
	local indexToRemove,rank,age
	for i,r in ipairs(rows) do
		local weight=r.priority==1 and 1 or 3
		local last=tonumber(r.last) or 0
		if not rank or weight<rank or weight==rank and last<age then indexToRemove,rank,age=i,weight,last end
	end
	if priority<rank then
		if CPAPI.JournalEvidenceLoss then CPAPI.JournalEvidenceLoss('error',incoming,'warnings at capacity') end
		return false
	end
	local old=table.remove(rows,indexToRemove)
	if store.monitor then store.monitor.rotatedErrors=(tonumber(store.monitor.rotatedErrors) or 0)+1 end
	if CPAPI.JournalEvidenceLoss then CPAPI.JournalEvidenceLoss('error',old,'pressure') end
	if old.signature and index[old.signature]==old then index[old.signature]=nil end
	return true
end
local function record(message,stack)
	if not store then return end
	local metadata={}
	if issecretvalue and issecretvalue(message) then message='<restricted>';metadata.restricted='message' end
	if type(message)~='string' or message=='' then return end
	if issecretvalue and issecretvalue(stack) then stack='<restricted>';metadata.restricted='stack' end
	if type(stack)~='string' or stack=='' then
		metadata.window='native stack window 24+8'
		local ok,text=pcall(debugstack,4,24,8)
		if ok and not (issecretvalue and issecretvalue(text)) and type(text)=='string' then stack=text
		else stack='';metadata.partial=true;metadata.omitted='stack unavailable' end
	end
	local signature=errorKey(message,stack)
	message=clip('message',message,2048,metadata)
	stack=clip('stack',stack,8192,metadata)
	local row=index[signature]
	local first=not row
	if first then
		row={message=message,stack=stack,session=session,version=version,build=build,first=time(),last=time(),count=1,
			priority=message:match('^LUA_WARNING') and 1 or 3,signature=signature,client=CPAPI.IsCamelotVersion and 'Forever' or 'Retail',
			omitted=metadata.omitted,partial=metadata.partial,restricted=metadata.restricted,window=metadata.window}
		if #store.errors>=100 and not errorRoom(row.priority,row) then return end
		store.errors[#store.errors+1]=row
		index[signature]=row
	else
		row.count=(tonumber(row.count) or 0)+1
		row.last=time()
		row.lastSession=session
		row.latestStack=stack~=row.stack and stack or nil
	end
	local source = message:match('([%w_/-]+%.lua:%d+)') or message:match('^(ADDON_ACTION_%u+)') or 'Lua handler'
	source=source:sub(-128)
	local own=message:match('ConsolePort[%w_]*[/\\]')
	local subsystem=own and sources[source:match('([%w_]+)%.lua:')] or 'lua'
	local warning = message:match('^LUA_WARNING')
	local restricted = message:match('^ADDON_ACTION_BLOCKED') or message:match('^ADDON_ACTION_FORBIDDEN')
	local relayMutation = restricted and message:find('ConsolePortModifiedPointerClick:EnableGamePadButton',1,true)
	local owner,action=message:match('^ADDON_ACTION_%u+ (%S+) (%S+)$')
	local ours=owner=='ConsolePort' or owner and owner:match('^ConsolePort_%w+$')
	-- Camelot can redact the action name. Never attribute UNKNOWN from an
	-- earlier occurrence of the same (coalesced) message.
	-- Presence at the reporting boundary is evidence of involvement only.
	if type(stack)=='string' and (first or restricted) then
		local addons,native,external=false,false,false
		for folder,path in stack:sub(1,8192):gmatch('AddOns[/\\]([%w_%-]+)[/\\]([^\n]+)') do
			if folder:match('^Blizzard_') then native=true
			elseif folder:match('^ConsolePort') then
				if not path:find('BugJournal.lua',1,true) and not path:find('JournalDiagnostics.lua',1,true) then addons=true end
			else external=true end
		end
		row.frames={session=session,console=addons,native=native,external=external,origin='unverified'}
		if first then row.initialFrames=row.frames end
	elseif restricted then row.frames=nil end
	local nativeBagUse=restricted and ours and (action=='UseContainerItem()' or action=='C_Container.UseContainerItem()'
		or action=='UNKNOWN()' and stack and stack:find('UseContainerItem',1,true) and stack:find('ContainerFrameItemButton_OnClick',1,true))
	local outfitSwitch=restricted and ours and (action=='ChangeToOutfit()' or action=='C_TransmogOutfitInfo.ChangeToOutfit()')
	local outfitDenied=outfitSwitch or restricted and ours and (action=='AddNewOutfit()' or action=='C_TransmogOutfitInfo.AddNewOutfit()')
	local queueDenied=restricted and ours and action=='JoinBattlefield()'
	local tabDenied=restricted and owner=='ConsolePort_Cursor' and (action=='SetTab()' or action=='C_EncounterJournal.SetTab()')
	local barButton, method
	if restricted and ours and action then
		barButton, method=action:match('^(%w+):(%w+)%(%)$')
	end
	local forcedUpdate=restricted and ours and action=='ForceUpdateAction()'
 local bookCast=restricted and ours and (action=='CastSpellBookItem()' or action=='C_SpellBook.CastSpellBookItem()')
 local nativeBar=forcedUpdate or barButton and (barButton=='MainActionBar' or barButton=='StanceBar'
		or barButton:match('^StanceButton%d+$') or barButton:match('^StanceBarButtonContainer%d+$')
		or barButton=='ExtraAbilityContainer' or barButton=='ExtraActionBarFrame' or barButton:match('^OverrideActionBarButton%d+$')
		or barButton:match('^ActionButton%d+$') or barButton:match('^MultiBar%w+$'))
	local cooldown=message:find('ActionButton.lua',1,true) and message:find('SetCooldown',1,true)
	local checked=message:find('Blizzard_GamepadActionBars/ActionBarButton.lua',1,true) and message:find('SetChecked',1,true)
	if checked then nativeBar=true;method='SetChecked' end
	if nativeBar or cooldown then subsystem='native action bar' end
	local mapDenied=restricted and ours and (action=='Frame:SetPropagateMouseClicks()'
		or action=='Frame:SetPassThroughButtons()' or action=='Button:SetPassThroughButtons()')
		and type(stack or row.stack)=='string' and (stack or row.stack):find('Blizzard_MapCanvas',1,true)
	if mapDenied then subsystem='map input' end
	local chatDenied = restricted and owner == 'ConsolePort_Keyboard' and
		(action == 'SendChatMessage()' or action == 'C_ChatInfo.SendChatMessage()')
	local raidDenied = restricted and ours and action == 'GetAllPrivateAuras()'
	local guildDenied = restricted and ours and (action == 'IsUserOAuthed()' or action == 'GetGuildLinkStatus()'
		or action == 'UpdateDiscordServers()' or action == 'UpdateGuildLobby()')
	if chatDenied then subsystem = 'keyboard chat'
	elseif raidDenied then subsystem = 'raid private auras'
	elseif guildDenied then subsystem = 'guild controls' end
	local finderHistory
	local searchDenied=restricted and ours and (action=='Search()' or action=='C_LFGList.Search()')
	if searchDenied then
		searchDenied=stack:find('LFGBrowse_DoSearch',1,true)~=nil
		if searchDenied then
			subsystem='group search'
   if CPAPI.JournalFinderDenied then
    finderHistory=CPAPI.JournalFinderDenied(stack:find('SearchActiveEntry',1,true) and 'active entry' or 'browse')
   end
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('finderSearch','rejected','search results',false,restricted) end
		end
	end
	local failed=searchDenied or chatDenied or raidDenied or guildDenied or bookCast or mapDenied or nativeBar or relayMutation or nativeBagUse or outfitDenied or queueDenied or tabDenied
	local tooltipStack=stack
	if type(tooltipStack)=='string' then
		if tooltipStack:find('AreaPOIDataProvider.lua',1,true) and (tooltipStack:find('GameTooltip_AddWidgetSet',1,true) or tooltipStack:find('AddSuppressedPinsToTooltip',1,true)) then subsystem='map tooltip'
		elseif tooltipStack:find('Blizzard_SharedTalentFrameTemplates.lua',1,true) and tooltipStack:find('GameTooltip_AddWidgetSet',1,true) then subsystem='talent tooltip' end
	end
	if bookCast then subsystem='spellbook' elseif relayMutation or tabDenied then subsystem='navigation' elseif nativeBagUse then subsystem='inventory' elseif outfitDenied then subsystem='transmog' elseif queueDenied then subsystem='pvp queue' end
	local flyoutError = message:find('EquipmentFlyout.lua', 1, true) and message:find('PageTurnIndicator', 1, true)
	local cinematicHealth = message:find('LowHealthFrame.lua', 1, true) and message:find('secret', 1, true)
		and tooltipStack and tooltipStack:find('CinematicFrame.lua', 1, true)
	if flyoutError then subsystem = 'equipment flyout' elseif cinematicHealth then subsystem = 'cinematic health' end
	local sample=CPAPI.JournalFinding(subsystem,restricted or warning or 'LUA_ERROR','No runtime error or blocked action',source,
		failed and 'confirmed failure' or restricted and 'insufficient evidence' or warning and 'insufficient evidence' or 'confirmed failure',source,(restricted and not failed) and 'information' or 'error',message,signature)
	if sample then
		sample.stack=stack;sample.stackOmitted=metadata.omitted;sample.path=signature
		if row.frames and row.frames.session==session then sample.frames=row.frames end
		if restricted then
			sample.denial={owner=owner,action=action,combat=InCombatLockdown(),sourceOfTaint='unverified'}
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('secure','rejected',action,owner,restricted,signature) end
		end
		if searchDenied then
			local frame=LFGBrowseFrame
			sample.finderHistory=finderHistory
   sample.search={search=fieldOwner(C_LFGList,'Search'),handler=fieldOwner(_G,'LFGBrowse_DoSearch'),
				listing='local flag unavailable',busy=fieldOwner(frame,'searching'),
				listingCategory=fieldOwner(LFGListingFrame,'categorySelection'),
				activityCount=fieldOwner(LFGListingFrame,'selectedActivities'),
				categoryWrite=fieldOwner(frame and frame.CategoryDropdown,'SetValue'),
				filter=fieldOwner(frame and frame.ActivityDropdown,'selectedValues'),
				category=fieldOwner(frame and frame.CategoryDropdown,'selectedCategoryID'),
				categoryRead=fieldOwner(frame and frame.CategoryDropdown,'GetValue'),
				selection=fieldOwner(frame,'SetSelectedSearchActivities'),
				activityWrite=fieldOwner(frame and frame.ActivityDropdown,'ValueSetSelected'),
				route=stack:find('SearchActiveEntry',1,true) and 'active entry' or 'browse',
				origin='unverified'}
		end
		if tooltipStack and tooltipStack:find('AuctionHouseSellFrame.lua',1,true) and
			(tooltipStack:find('CanPostItem',1,true) or tooltipStack:find('UpdateDeposit',1,true)) then
			local ah=AuctionHouseFrame
			local commodity=tooltipStack:find('CommoditiesSellFrame',1,true) or ah and ah.CommoditiesSellFrame and
				ah.CommoditiesSellFrame:IsShown()
			local sell=ah and (commodity and ah.CommoditiesSellFrame or ah.ItemSellFrame)
			local post=tooltipStack:find('StartPost',1,true)~=nil
			local function number(method)
				if sell and method then
					local ok,n=pcall(method,sell)
					if ok and type(CPAPI.Scrub(n))=='number' then return n end
				end
			end
			-- Never rerun a failed calculation, click or post from an error handler.
			sample.auction={postPath=post,depositRead=tooltipStack:find('UpdateDeposit',1,true) and 'display failed' or 'native comparison failed',
				kind=commodity and 'commodity' or 'item',owner=fieldOwner(sell,'GetDepositAmount'),
				eligibility=fieldOwner(sell,'CanPostItem'),start=fieldOwner(sell,'StartPost'),
				calculator=fieldOwner(C_AuctionHouse,commodity and 'CalculateCommodityDeposit' or 'CalculateItemDeposit'),
				duration=number(sell and sell.GetDuration),quantity=number(sell and sell.GetQuantity),
				outcome=post and 'stopped before submission' or 'posting unverified'}
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('auctionDeposit','incomplete','native deposit',
				sample.auction.depositRead,sample.auction.outcome) end
		end
		if flyoutError then
			local nav = EquipmentFlyoutFrame and EquipmentFlyoutFrame.NavigationFrame
			sample.flyout = { left = nav and nav.PageTurnIndicatorLeft ~= nil, right = nav and nav.PageTurnIndicatorRight ~= nil,
				previous = nav and nav.PrevPagePrompt ~= nil, next = nav and nav.NextPagePrompt ~= nil }
		elseif cinematicHealth then
			sample.cinematicHealth = { evaluate = fieldOwner(LowHealthFrame, 'EvaluateVisibleState'),
				percent = fieldOwner(LowHealthFrame, 'GetHealthPercent'), dialog = fieldOwner(CinematicFrame, 'closeDialog'), lastPad = CPAPI.LastCinematicPad }
		end
		if raidDenied then
			sample.nativeOwners = {
				container = fieldOwner(ContainerPrivateAuraBehaviorMixin, 'AddPrivateAuraAnchor'),
				unit = fieldOwner(_G, 'CompactUnitFrame_SetUnit'),
				vehicle = fieldOwner(_G, 'CompactUnitFrame_UpdateInVehicle'),
				-- Blizzard dispatches this through its private aura namespace.
				auraAPI = 'native private API; writer unobservable',
			}
		elseif guildDenied then
			sample.nativeOwners = { setup = fieldOwner(_G, 'GuildControlUI_Setup'),
				selectRank = fieldOwner(_G, 'GuildControlUI_SetupSelected') }
		end
		if nativeBar or cooldown then
			sample.nativeBar=barEvidence(barButton,forcedUpdate and 'ForceUpdateAction' or method)
			if checked or cooldown then
				sample.nativeBar.classFlyout=stack:find('ClassSpellFlyout.lua',1,true)~=nil
				sample.nativeBar.handler=fieldOwner(GamepadActionBarStandardButtonMixin,'OnEvent')
				sample.nativeBar.gamepadUpdate=fieldOwner(GamepadActionBarButtonFlyoutMixin,'UpdateState')
				local page=GamepadMainActionBarFrame and GamepadMainActionBarFrame.PageUnit
				if page and sample.nativeBar.classFlyout then
					for _,side in ipairs({'LeftClassAction','RightClassAction'}) do
						local button=page[side]
						if button and not button:IsForbidden() then
							sample.nativeBar[side]={action=fieldOwner(button,'action'),state=fieldOwner(button,'UpdateState'),
								event=fieldOwner(button,'OnEvent'),cooldown=fieldOwner(button,'cooldown')}
						end
					end
				end
			end
			if cooldown then
				sample.nativeBar.updateCooldown=fieldOwner(_G,'ActionButton_UpdateCooldown')
				sample.nativeBar.updateMethod=fieldOwner(ActionBarActionButtonMixin,'Update')
			end
		end
		if subsystem=='map tooltip' or subsystem=='talent tooltip' or mapDenied then
			local owner=GameTooltip and GameTooltip:GetOwner()
			local ownerType=owner and not owner:IsForbidden() and plain(owner:GetObjectType(),40)
			sample.mapContext={map=WorldMapFrame and WorldMapFrame.GetMapID and CPAPI.Scrub(WorldMapFrame:GetMapID()),
				tooltipOwner=ownerType,template=ownerType and plain(CPAPI.Scrub(owner.pinTemplate),80) or nil,
				controllerHover=type(tooltipStack)=='string' and tooltipStack:find('OnEnterNode',1,true)~=nil}
		end
		if mapDenied then
			sample.mapInput={combat=InCombatLockdown(),pinAcquire=fieldOwner(WorldMapFrame,'AcquirePin'),
				refresh=fieldOwner(WorldMapFrame,'RefreshAllDataProviders'),pools=fieldOwner(WorldMapFrame,'pinPools'),
				acquireHandler=fieldOwner(SuperTrackablePinMixin,'OnAcquired'),passthrough=fieldOwner(MapCanvasPinMixin,'CheckMouseButtonPassthrough'),
				mapCommand=fieldOwner(_G,'ToggleQuestLog')}
			-- Record the native opening route and ownership of the fields it actually used.
			-- A blocked native call does not identify which addon first tainted the chain.
			local provider=stack and stack:match('/([%w_]+DataProvider)%.lua')
    local mixin=provider and _G[provider..'Mixin']
    sample.mapInput.providerRefresh=fieldOwner(mixin,'RefreshAllData')
    sample.mapInput.poiAcquire=fieldOwner(MapCanvasPinMixin,'OnAcquired')
    sample.mapInput.nativeQuestBinding=stack and stack:find('[TOGGLEQUESTLOG]',1,true)~=nil
			sample.mapInput.provider=stack and stack:match('/([%w_]+DataProvider)%.lua')
			sample.mapInput.onMapChanged=fieldOwner(WorldMapFrame,'OnMapChanged')
			sample.mapInput.setMapID=fieldOwner(WorldMapFrame,'SetMapID')
			sample.mapInput.providers=fieldOwner(WorldMapFrame,'dataProviders')
			if CPAPI.JournalMapInputSnapshot then
				local ok,state=pcall(CPAPI.JournalMapInputSnapshot)
				if ok then sample.mapInput.inputAtBlock=state end
			end
			local held=ConsolePortBugJournal and ConsolePortBugJournal.heldMap
			if held and held.session==ConsolePortBugJournal.session and not held.closed then
				sample.mapInput.square=held.releasePhase;sample.mapInput.chord=held.chord
			end
		end
		if (bookCast or nativeBagUse or outfitDenied or queueDenied or searchDenied) and CPAPI.JournalDeniedContext then
			sample.interaction=CPAPI.JournalDeniedContext(subsystem)
			if nativeBagUse then
				local hits=GetMouseFoci and GetMouseFoci()
				local node=hits and hits[1] or GetMouseFocus and GetMouseFocus()
				local evidence={handler=fieldOwner(_G,'ContainerFrameItemButton_OnClick'),
					useAPI=fieldOwner(C_Container,'UseContainerItem'),bankType=fieldOwner(BankFrame,'GetActiveBankType'),
					selection=fieldOwner(ItemButtonUtil,'MarkItemSelectionFromBag'),toggle=fieldOwner(_G,'ToggleAllBags')}
				if node and not node:IsForbidden() and node.GetSlotAndBagID then
					for _,key in ipairs({'bagID','GetBagID','GetID','GetSlotAndBagID','OnClick'}) do
						evidence[key]=fieldOwner(node,key)
					end
				end
				if node and not node:IsForbidden() and node.GetParent then
					local parent = node:GetParent()
					if parent and not parent:IsForbidden() then
						evidence.parentBagID = fieldOwner(parent, 'bagID')
						evidence.parentGetID = fieldOwner(parent, 'GetID')
					end
					evidence.itemLocation = fieldOwner(node, 'itemLocation')
				end
				local monitor=store.monitor
				local use=monitor and monitor.flows and monitor.flows.bagUse
				if use and use.open and type(use.start)=='number' and GetTime()-use.start<=1 then
					evidence.nearbyRequest=use.id -- temporal correlation only
				end
				evidence.lastToggle = CPAPI.LastMenuBagToggle
				evidence.proxyClickAtDenial = not not CPAPI.MenuInventoryProxyActive
				sample.bagSecurity=evidence
			end
		end
	end
	if first and db('vrBugSound') and GetTime() >= nextSound and CPAPI.AllowFeedback('journal',2,'sound',.6) then
		nextSound = GetTime() + 5
		PlaySound(SOUNDKIT.RAID_WARNING, 'Master')
	end
end

local function capture(message, stack)
	if current then
		if store then store.recursiveCaptures=(tonumber(store.recursiveCaptures) or 0)+1 end
		return
	end
	current = true
	local ok,reason=pcall(record, message, stack)
	if not ok then pcall(observerFailure,reason) end
	current = false
end

function CPAPI.RecordDiagnostic(line)
	if not store then return end
	local trace = store.trace
	if #trace >= 32 then table.remove(trace, 1) end
	trace[#trace+1] = ('[%s / %d] %s'):format(date('%H:%M:%S'), session, plain(line, 1200))
end

local function report()
	local lines = {'ConsolePort VR '..version..' / WoW build '..build}
	local m=store.monitor
	if type(m)=='table' then
		local active=CPAPI.JournalWatchCount and CPAPI.JournalWatchCount()
		local confirmed,unresolved=0,0
		for _,x in ipairs(m.incidents or {}) do if not x.recovered then unresolved=unresolved+1 end end
		for _,finding in ipairs(store.records or {}) do
			if type(finding)=='table' and finding.confidence=='confirmed failure' then confirmed=confirmed+1 end
		end
		local missed=(tonumber(m.failedEvents) or 0)+(type(store.health)=='table' and tonumber(store.health.registrationFailures) or 0)+(m.missingCapture or 0)
		local ready=m.ready and m.healthReady and not m.initializationErrors and missed==0 and store.initializationFailed~=session
		lines[#lines+1]=('Journal %s / session %d / %d core events registered / detected registration failures %d'):format(
			ready and 'initialized' or 'partial',session,m.events or 0,missed)
		lines[#lines+1]=('Observer errors (saved) %d / invalid %d / restricted fields %d / observer issues retained %d'):format(
			tonumber(store.observerErrors) or 0,m.invalid or 0,m.restricted or 0,#(m.healthIssues or {}))
		lines[#lines+1]=('%d flows / open %d / %d anomalies / %d incident repeats / %d flow recoveries'):format(
			m.keys or 0,m.open or 0,m.failures or 0,m.merged or 0,m.recoveries or 0)
		lines[#lines+1]=('Follow-up %s/4 / escalations %d / failed %d / capacity skips %d / flow key skips %d'):format(
			tostring(active or '?'),m.escalations or 0,m.escalationErrors or 0,m.budgetHits or 0,m.droppedKeys or 0)
		lines[#lines+1]=('Saved findings %d/80 / %d merged this session / incidents %d/96 / errors and denials %d/100'):format(
			#(store.records or {}),m.duplicates or 0,#(m.incidents or {}),#(store.errors or {}))
		lines[#lines+1]=('Saved confirmed failure findings %d / omitted invalid fields %d / restricted outcomes may be unverified'):format(
			confirmed,(m.serializationRisk or 0)+(m.unsupported or 0))
		lines[#lines+1]=('Routine transitions rotated %d / trimmed fields %d / incident evictions %d (%d unresolved)'):format(
			m.rotations or 0,m.truncated or 0,m.evicted or 0,m.unresolvedEvictions or 0)
		lines[#lines+1]=('Evidence lost or skipped %d / replaced summaries %d / capture events omitted %d'):format(
			m.evidenceLoss or 0,m.expiredSummaries or 0,m.captureOverflow or 0)
		lines[#lines+1]=('Saved loss summaries %d/32 / error evictions %d / finding evictions %d / reproduction evictions %d'):format(
			#(m.losses or {}),m.rotatedErrors or 0,m.rotated or 0,m.rotatedCaptures or 0)
		lines[#lines+1]=('Saved unresolved incidents %d / suspended or interrupted operations %d / capture errors %d'):format(
			unresolved,m.interrupted or 0,m.captureErrors or 0)
		lines[#lines+1]='Counts are session totals unless marked saved. Native delivery cannot be guaranteed.'
	else lines[#lines+1]='Journal initialization incomplete. Diagnostic coverage unavailable.' end
	local count = 0
	for i = #store.errors, 1, -1 do
		local row = store.errors[i]
		if type(row)=='table' and type(row.message)=='string' and type(row.first)=='number' and type(row.last)=='number'
			and type(row.count)=='number' and type(row.session)=='number' and (all or (row.lastSession or row.session) == session) then
			count = count + 1
			lines[#lines+1] = ('\n%s — %s (%dx) / session %d / %s / build %s\n%s\n%s'):format(
				date('%Y-%m-%d %H:%M:%S',row.first),date('%H:%M:%S',row.last),row.count,
				row.session,tostring(row.version),tostring(row.build),row.message,tostring(row.stack or ''))
			if row.omitted then lines[#lines+1]='Partial evidence / '..tostring(row.omitted) end
		end
	end
	if count==0 then lines[#lines+1]='No saved Lua errors or denials in this view.' end
	if #store.trace > 0 then
		lines[#lines+1] = '\nRecent ConsolePort VR diagnostics'
		for _, line in ipairs(store.trace) do if type(line)=='string' then lines[#lines+1] = line end end
	end
	local capture = store.trackerCapture
	if type(capture)=='table' and type(capture.version)=='string' and type(capture.started)=='number' and type(capture.lines)=='table' and (all or capture.session==session) then
		lines[#lines+1] = '\nTracker capture — '..capture.version..' / '..date('%H:%M:%S',capture.started)
		for _, line in ipairs(capture.lines) do if type(line)=='string' then lines[#lines+1] = line end end
	end
	for _,entry in ipairs(store.records or {}) do
		if type(entry)=='table' and (not entry.path or not index or not index[entry.path]) and (all or entry.lastSession==session) then
			count=count+1
			lines[#lines+1]=('%s  %s  %s  (%dx)  %s'):format(tostring(entry.id),tostring(entry.severity),tostring(entry.code),tonumber(entry.count) or 0,tostring(entry.source))
		end
	end
	return table.concat(lines, '\n'), count
end

local function refresh()
	reader.vrViewIndex = all and 1 or 2
	local ok,text,count=pcall(report)
	if not ok then
		observerFailure(text)
		text,count='Journal reader incomplete. Saved evidence retained.',0
	end
	box:SetText(text)
	box:SetCursorPosition(0)
	heading:SetText(('ConsolePort VR — %s (%d)'):format(all and 'All bugs' or 'This session', count))
	soundButton:SetText(db('vrBugSound') and 'Sound: on' or 'Sound: muted')
end

local function open()
	if not store or InCombatLockdown() then return end
	if not reader then
		reader = CreateFrame('Frame','ConsolePortBugReader',UIParent,'BasicFrameTemplateWithInset')
		reader:SetSize(600, 405)
		reader:SetPoint('CENTER')
		reader:SetFrameStrata('DIALOG')
		reader:EnableMouse(true)
		reader:SetClampedToScreen(true)
		heading = reader.TitleText
		local function button(label, x, y, width, fn)
			local b = CreateFrame('Button',nil,reader,'UIPanelButtonTemplate')
			b:SetPoint('TOPLEFT',x,y); b:SetSize(width,24); b:SetText(label); b:SetScript('OnClick',fn)
			return b
		end
		reader.vrViewButtons = {
			button('All bugs',12,-32,100,function() all=true; refresh() end),
			button('This session',116,-32,116,function() all=false; refresh() end),
		}
		soundButton = button('',438,-32,148,function() db('Settings/vrBugSound',not db('vrBugSound')); refresh() end)
		local scroll = CreateFrame('ScrollFrame',nil,reader,'UIPanelScrollFrameTemplate')
		scroll:SetPoint('TOPLEFT',18,-68); scroll:SetPoint('BOTTOMRIGHT',-38,51)
		box = CreateFrame('EditBox',nil,scroll)
		box:SetMultiLine(true); box:SetAutoFocus(false); box:SetFontObject(ChatFontNormal); box:SetWidth(535)
		box:SetAttribute('hidekeyboard',true)
		box:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
		scroll:SetScrollChild(box)
		button('Wipe saved bugs',12,-369,150,function()
			CPAPI.Popup('ConsolePort_WipeBugs',{text='Wipe all ConsolePort VR bug reports and recorded diagnostics?',
				button1=YES,button2=CANCEL,OnAccept=function()
					CPAPI.WipeJournalDiagnostics(); boundary=nil; store.nativeActionBoundary=nil; wipe(store.errors); wipe(store.trace); store.trackerCapture=nil; wipe(index); refresh()
				end})
		end)
		ConsolePort:AddInterfaceCursorFrame(reader)
		tinsert(UISpecialFrames,'ConsolePortBugReader')
	end
	reader:Show()
	refresh()
end

local function initialize()
	local invalidRoot=ConsolePortBugJournal~=nil and type(ConsolePortBugJournal)~='table'
	store = type(ConsolePortBugJournal)=='table' and ConsolePortBugJournal or {}
	local invalidErrors=store.errors~=nil and type(store.errors)~='table'
	ConsolePortBugJournal = store
	store.errors = type(store.errors)=='table' and store.errors or {}
	store.trace = type(store.trace)=='table' and store.trace or {}
	session = (tonumber(store.session) or 0)+1
	store.session = session
	version = C_AddOns.GetAddOnMetadata(addon,'Version') or '?'
	if next(setupEvidence) then setupEvidence.session,setupEvidence.version=session,version;store.barSetupEvidence=setupEvidence end
	build = select(2,GetBuildInfo())
	local haveIcon,icon=pcall(CPAPI.GetMinimapButton)
	if not haveIcon then icon=nil end
	local ok,reason=pcall(CPAPI.InitJournalDiagnostics,store,session,version,build,icon)
	if not ok then store.initializationFailed=session;observerFailure(reason) end
	if invalidRoot or invalidErrors then
		if CPAPI.JournalEvidenceLoss then CPAPI.JournalEvidenceLoss('initialization',{},'invalid saved container') end
	end
	for i=#store.errors,1,-1 do
		local row=store.errors[i]
		if type(row)~='table' or type(row.message)~='string' then
			table.remove(store.errors,i)
			if CPAPI.JournalEvidenceLoss then CPAPI.JournalEvidenceLoss('error',{},'invalid saved row') end
		else
			row.count=tonumber(row.count) or 1
			row.session=tonumber(row.session) or 0
			row.first=tonumber(row.first) or 0;row.last=tonumber(row.last) or row.first
			if row.version==version and row.build==build and type(row.signature)=='string' then index[row.signature]=row end
		end
	end
	while #store.errors>100 do errorRoom(3) end
	while #store.trace>32 do table.remove(store.trace,1) end
	local usingGrabber
	if BugGrabber and BugGrabber.GetErrorByID and EventRegistry and EventRegistry.RegisterCallback then
		local registered,accepted=pcall(EventRegistry.RegisterCallback,EventRegistry,'BugGrabber.BugGrabbed',function(_, id)
			local read,err=pcall(BugGrabber.GetErrorByID,BugGrabber,id)
			if read and type(err)=='table' then capture(err.message,err.stack)
			else observerFailure('BugGrabber lookup') end
		end,frame)
		usingGrabber=registered and accepted~=false
		if not usingGrabber then observerFailure('BugGrabber registration') end
	end
	if not usingGrabber then
		local previous = geterrorhandler()
		seterrorhandler(function(message,...)
			capture(message)
			return previous(message,...)
		end)
		for _, event in ipairs({'ADDON_ACTION_BLOCKED','ADDON_ACTION_FORBIDDEN','LUA_WARNING'}) do
			if not CPAPI.IsCamelotVersion or CPAPI.IsEventValid(event) then
				local ok,registered=pcall(frame.RegisterEvent,frame,event)
				if not ok or registered==false or frame.IsEventRegistered and not frame:IsEventRegistered(event) then
					if store.monitor then store.monitor.missingCapture=(tonumber(store.monitor.missingCapture) or 0)+1 end
					observerFailure('Missing '..event)
				end
			end
		end
	end
	if not icon then observerFailure('Missing journal icon');return end
	icon:SetHighlightTexture('Interface\\Buttons\\ButtonHilight-Square','ADD')
	icon:SetScript('OnClick',function(_,button)
		if button=='LeftButton' and IsShiftKeyDown() then CPAPI.StartJournalReproduction() else open() end
	end)
	icon:SetScript('OnEnter',function(self)
		GameTooltip:SetOwner(self,'ANCHOR_LEFT'); GameTooltip:SetText('ConsolePort VR bug journal')
		if self.deviceDescription then GameTooltip:AddLine(self.deviceDescription,1,1,1,true) end
		GameTooltip:AddLine('View or wipe saved bugs. Shift-click to record 15 seconds.'); GameTooltip:Show()
	end)
	icon:SetScript('OnLeave',function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
end

frame:RegisterEvent('ADDON_LOADED')
frame:SetScript('OnEvent',function(self,event,a,b)
	if event=='ADDON_LOADED' then
		if a==addon then
			self:UnregisterEvent(event)
			local ok,reason=pcall(initialize)
			if not ok and store then store.initializationFailed=session;pcall(observerFailure,reason) end
		end
	elseif event=='LUA_WARNING' then
		capture('LUA_WARNING '..(not (issecretvalue and issecretvalue(a)) and type(a)=='string' and a or plain(a,2048)))
	else
		local owner=not (issecretvalue and issecretvalue(a)) and type(a)=='string' and a or plain(a,128)
		local action=not (issecretvalue and issecretvalue(b)) and type(b)=='string' and b or plain(b,512)
		capture(event..' '..owner..' '..action)
		if (event=='ADDON_ACTION_BLOCKED' or event=='ADDON_ACTION_FORBIDDEN') and CPAPI.JournalHealth
			and (action:find('AcceptResurrect',1,true) or action:find('RetrieveCorpse',1,true)) and owner:match('^ConsolePort') then
			local ok,reason=pcall(CPAPI.JournalHealth.ResurrectionBlocked)
			if not ok then observerFailure(reason) end
		end
	end
end)
SLASH_CPBUGJOURNAL1='/cpbugs'
SlashCmdList.CPBUGJOURNAL=open
