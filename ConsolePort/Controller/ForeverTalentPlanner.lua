-- Forever's active combat configuration is the only spend target. Editing uses Blizzard's
-- separate view config, never the active config, an imported loadout, or a button click.
if not CPAPI.IsCamelotVersion then return end
local _,db=...
local T,C,S=C_Traits,C_ClassTalents,C_SpecializationInfo
local view=Constants and Constants.TraitConsts and Constants.TraitConsts.VIEW_TRAIT_CONFIG_ID
local function record(stage,id)
	if CPAPI.JournalAdventure then CPAPI.JournalAdventure('talentPlan',stage,id) end
end
local function requires(t,keys)
	for key in keys:gmatch('%w+') do if not t or not t[key] then return false end end
	return true
end
if not view or not requires(T,'GetConfigInfo GetTreeNodes GetNodeInfo GetNodeCost GetEntryInfo GetDefinitionInfo GetTreeCurrencyInfo ConfigHasStagedChanges GetStagedChanges CanPurchaseRank PurchaseRank SetSelection RollbackConfig')
	or not requires(C,'InitializeViewLoadout ViewLoadout GetTraitTreeForSpec GetActiveConfigID CommitConfig CanChangeTalents')
	or not requires(S,'GetActiveSpecGroup GetCombatConfigIDForSpecGroup GetSpecialization GetSpecializationInfo') then
	EventUtil.ContinueOnAddOnLoaded('Blizzard_PlayerSpells',function() record('unsupported') end)
	return
end

local function store()
	local data=ConsolePortVRTalentPlans
	if data==nil then data={};ConsolePortVRTalentPlans=data end
	if type(data)~='table' then return end
	if not data.orderedRanks then data.orderedRanks={} end
	if type(data.orderedRanks)=='table' then return data.orderedRanks end
end
local function context()
	local group=S.GetActiveSpecGroup()
	local cfg=group and S.GetCombatConfigIDForSpecGroup(group)
	if not cfg or cfg~=C.GetActiveConfigID() or cfg==view then return end
	local info=T.GetConfigInfo(cfg)
	local tree=info and info.treeIDs and info.treeIDs[1]
	if not tree then return end
	local nodes=T.GetTreeNodes(tree)
	if not nodes or not nodes[1] then return end
	return {group=group,cfg=cfg,tree=tree,nodes=nodes}
end
-- Map each paid node to an exact cumulative rank and entry. Free grants are not steps.
local function learned(x,cfg)
	local state={}
	for _,id in ipairs(x.nodes) do
		local n=T.GetNodeInfo(cfg,id)
		if not n or not n.ranksPurchased then return end
		if n.ranksPurchased>0 then
			if not n.activeEntry then return end
			state[id]={entry=n.activeEntry.entryID,rank=n.ranksPurchased}
		end
	end
	return state
end
local function same(a,b)
	if not a or not b then return false end
	for k,v in pairs(a) do
		local other=b[k]
		if not other or other.entry~=v.entry or other.rank~=v.rank then return false end
	end
	for k in pairs(b) do if not a[k] then return false end end
	return true
end
local function prefix(plan,count)
	local state={}
	for id,v in pairs(plan.base) do state[id]=v end
	for i=1,count do
		local step=plan.steps[i]
		if not step or not step.id or not step.entry then return end
		local old=state[step.id]
		if step.rank~=(old and old.rank or 0)+1 or old and old.entry~=step.entry then return end
		state[step.id]=step
	end
	return state
end
local function progress(plan,actual)
	local count=0
	if not actual then return end
	for _,v in pairs(actual) do count=count+v.rank end
	for _,v in pairs(plan.base) do count=count-v.rank end
	if count<plan.index or count>#plan.steps then return end
	if same(prefix(plan,count),actual) then return count end
end
local function points(x,cfg,id)
	local cost=T.GetNodeCost(cfg,id)
	if not cost or #cost~=1 or cost[1].amount~=1 then return end
	for _,currency in ipairs(T.GetTreeCurrencyInfo(cfg,x.tree,false) or {}) do
		if currency.traitCurrencyID==cost[1].ID then return currency.quantity end
	end
end
local function preview(x,plan)
	local index=S.GetSpecialization()
	local spec=index and S.GetSpecializationInfo(index)
	local cap=GetMaxLevelForPlayerExpansion and GetMaxLevelForPlayerExpansion()
	if not spec or not cap or C.GetTraitTreeForSpec(spec)~=x.tree then return end
	local state=prefix(plan,#plan.steps)
	if not state then return end
	C.InitializeViewLoadout(spec,cap)
	local entries={}
	for _,id in ipairs(x.nodes) do
		local n=T.GetNodeInfo(view,id)
		if not n then return end
		local v=state[id]
		local free=math.max(0,(n.currentRank or 0)-(n.ranksPurchased or 0))
		if v or free>0 then
			entries[#entries+1]={nodeID=id,ranksPurchased=v and v.rank or 0,ranksGranted=free,
				selectionEntryID=v and v.entry or n.activeEntry and n.activeEntry.entryID or n.entryIDs[1]}
		end
	end
	if not C.ViewLoadout(entries,nil) or not same(state,learned(x,view)) then return end
	return true
end
local function eligible(x,id,entry)
	local n=T.GetNodeInfo(view,id)
	if not n or n.isVisible==false or not n.isAvailable or n.isDisplayError or n.meetsEdgeRequirements==false
		or n.currentRank>=n.maxRanks or n.ranksPurchased>0 and n.activeEntry and n.activeEntry.entryID~=entry then return false end
	local e=T.GetEntryInfo(view,entry)
	if not e or e.isAvailable==false or e.isDisplayError then return false end
	if T.GetConditionInfo then
		for _,conditions in ipairs({n.conditionIDs or {},e.conditionIDs or {}}) do
			for _,key in ipairs(conditions) do
				local cond=T.GetConditionInfo(view,key)
				if cond and cond.isGate and not cond.isMet and not cond.isAlwaysMet then return false end
			end
		end
	end
	local balance=points(x,view,id)
	-- The view is read-only. Its availability, gates, edges and budget are computed
	-- for the projected ranks. CanPurchaseRank is checked on the actual spend target.
	return balance and balance>0 and true or false
end

local panel,launcher,editing,statusText,render,queue
local pending,deadline,scheduled,busy,lastMessage
local function status(message,announce)
	if panel and panel:IsShown() then statusText:SetText(message)
	elseif announce and message~=lastMessage then print('|cffffd100Talent Planner|r  '..message) end
	lastMessage=message
end
local function finishPending()
	if deadline then deadline:Cancel();deadline=nil end
	pending=nil
end
local function suspend(plan,reason)
	plan.enabled=false
	finishPending()
	record('suspended',reason)
	status('Paused. '..reason,true)
end
local function owns(x,plan)
	if not T.ConfigHasStagedChanges(x.cfg) then return false end
	local buys,refunds,swaps=T.GetStagedChanges(x.cfg)
	local step=plan.steps[plan.index+1]
	if not step or not buys or #buys~=1 or buys[1]~=step.id or refunds and next(refunds) then return false end
	if swaps then for _,id in ipairs(swaps) do if id~=step.id then return false end end end
	return same(learned(x,x.cfg),prefix(plan,plan.index+1))
end
local function reject(x,plan,reason)
	-- Only undo an isolated change made by this synchronous transaction.
	if not InCombatLockdown() and C.GetActiveConfigID()==x.cfg and owns(x,plan) then
		T.RollbackConfig(x.cfg)
		record(T.ConfigHasStagedChanges(x.cfg) and 'rollback incomplete' or 'rollback observed')
	end
	suspend(plan,reason)
end
local function advance()
	local data=ConsolePortVRTalentPlans
	local saved=data and data.orderedRanks
	local plan=saved and saved[S.GetActiveSpecGroup()]
	if not pending and (not plan or not plan.enabled) then return end
	local x=context()
	if pending and (plan~=pending.plan or not x or x.cfg~=pending.cfg) then
		return suspend(pending.plan,'Active configuration changed during allocation.')
	end
	if not x then return status('Waiting for active talent data.',true) end
	if x.tree~=plan.tree or x.cfg~=plan.cfg then return suspend(plan,'Talent configuration changed.') end
	if T.ConfigHasStagedChanges(x.cfg) then
		if not pending then status('Waiting for native edits to be applied or undone.',true);record('manual edits pending') end
		return
	end
	local actual=learned(x,x.cfg)
	if not actual then return status('Waiting for talent data.',true) end
	local count=progress(plan,actual)
	if not count then return suspend(plan,'Learned ranks conflict with the saved sequence.') end
	if pending then
		if count==plan.index then return end
		if count~=plan.index+1 then return suspend(plan,'Unexpected rank change.') end
		record('rank committed',pending.id)
		finishPending()
	elseif count>plan.index then record('manual prefix confirmed',count) end
	plan.index=count
	local step=plan.steps[count+1]
	if not step then
		plan.enabled=false;record('completed',count);return status('All planned ranks learned.',true)
	end
	if not plan.enabled or editing then return end
	if InCombatLockdown() then record('combat deferred');return status('Waiting for combat to end.',true) end
	local n=T.GetNodeInfo(x.cfg,step.id)
	local valid=false
	for _,id in ipairs(n and n.entryIDs or {}) do if id==step.entry then valid=true end end
	if not valid or not prefix(plan,count+1) or step.rank>n.maxRanks then return suspend(plan,'Next talent is invalid.') end
	local balance=points(x,x.cfg,step.id)
	if balance==nil then return suspend(plan,'Could not verify the single-point cost.') end
	if balance<1 then record('waiting for point',step.id);return status('Waiting for point '..(count+1)..'.') end
	local change,add=C.CanChangeTalents()
	if not (change or add) then
		record('native restriction',step.id);return status('Waiting for permission to change talents.',true)
	end
	if C.GetStarterBuildActive and C.GetStarterBuildActive() then return suspend(plan,'Starter build is active.') end
	if not T.CanPurchaseRank(x.cfg,step.id,step.entry) then return suspend(plan,'Client disallows the next rank. Check prerequisites.') end
	local transaction={cfg=x.cfg,plan=plan,id=step.id}
	pending=transaction
	record('purchase requested',step.id)
	local accepted
	if #n.entryIDs>1 and not n.activeEntry then
		accepted=T.SetSelection(x.cfg,step.id,step.entry)
	else
		accepted=T.PurchaseRank(x.cfg,step.id)
	end
	if pending~=transaction then return end
	if not accepted then return reject(x,plan,'Purchase rejected.') end
	if not T.ConfigHasStagedChanges(x.cfg) then
		if not same(learned(x,x.cfg),prefix(plan,count+1)) then return suspend(plan,'No purchased rank observed.') end
	else
		if not owns(x,plan) or T.IsReadyForCommit and not T.IsReadyForCommit() or InCombatLockdown() or C.GetActiveConfigID()~=x.cfg then
			return reject(x,plan,'Could not isolate the requested rank.')
		end
		record('commit requested',step.id)
		local submitted=C.CommitConfig()
		if pending~=transaction then return end
		if not submitted then return reject(x,plan,'Commit rejected.') end
	end
	deadline=C_Timer.NewTimer(8,function()
		if pending==transaction then
			if not T.ConfigHasStagedChanges(x.cfg) and same(learned(x,x.cfg),prefix(plan,count+1)) then queue()
			else suspend(plan,'Commit not confirmed. Check the native talent panel.') end
		end
	end)
	queue()
end
local function run()
	scheduled=nil
	if busy then return end
	busy=true
	local ok,reason=pcall(advance)
	busy=false
	if not ok then
		local db=store()
		local plan=pending and pending.plan or db and db[S.GetActiveSpecGroup()]
		if plan then suspend(plan,'Native operation failed.') end
		record('native exception')
		geterrorhandler()(reason)
	end
end
queue=function()
	if not scheduled then scheduled=true;RunNextFrame(run) end
end

-- The active tree owns the artwork, tabs, hit geometry and prerequisite arrows.
-- Never reparent, configure or dispatch clicks to its pooled purchase buttons.
local nodes,choices={},{}
local save,clear,auto,undo,mode,order,back,forward,summary,flyout
local function focus(button)
	if db and db.Cursor and db.Cursor.SetCurrentNodeIfActive and button and button:IsVisible() then
		db.Cursor:SetCurrentNodeIfActive(button,true)
	end
end
function CPAPI.GetTalentPlannerPanel()
	if panel and panel:IsVisible() then return flyout:IsShown() and flyout or panel end
end
local function close()
	if panel then panel:Hide() end
end
local function describe(entry)
	local info=T.GetEntryInfo(view,entry)
	local def=info and info.definitionID and T.GetDefinitionInfo(info.definitionID)
	local spell=def and def.spellID
	local name=def and def.overrideName
	if not name or name=='' then name=spell and C_Spell.GetSpellName(spell) end
	return name and name~='' and name or ('Talent '..entry),def
end
local function matches(host,x)
	return x and not host:IsInspecting() and host:IsActiveTabSelected()
		and host:GetConfigID()==x.cfg and host:GetTalentTreeID()==x.tree
		and S.GetActiveSpecGroup()==x.group and C.GetActiveConfigID()==x.cfg
end
local function updatePreview()
	local e=editing
	e.ready=preview(e.x,e.plan)
	if not e.ready then record('preview rejected') end
	return e.ready
end
local function changeLength(count)
	local e=editing
	if not e or count<e.plan.index then return end
	while #e.plan.steps>count do table.remove(e.plan.steps) end
	e.review=count
	if count==e.plan.index then e.plan.enabled=false end
	e.ask=nil;updatePreview();render()
	if e.ready then record('sequence shortened',count) end
end
local function append(id,entry)
	local e=editing
	if not e or not e.ready or not eligible(e.x,id,entry) then return end
	local steps=e.plan.steps
	local node=T.GetNodeInfo(view,id)
	steps[#steps+1]={id=id,entry=entry,rank=node.ranksPurchased+1}
	if not updatePreview() then
		table.remove(steps);updatePreview();render();return status('The native preview rejected this rank.')
	end
	e.ask=nil;e.review=#steps;render()
	record('rank planned',id)
end
local function removeRank(id)
	local e=editing
	local plan=e.plan
	local steps=plan.steps
	local i=#steps
	while i>plan.index and steps[i].id~=id do i=i-1 end
	if i<=plan.index then return status('Only planned points can be removed.') end
	if i==#steps then changeLength(i-1);record('rank removed',id);return end
	-- Check each affected prefix. The final distribution alone cannot prove
	-- that a prerequisite or tier was met at the time its dependent was added.
	local trial={base=plan.base,steps={}}
	for j=1,i-1 do trial.steps[j]=steps[j] end
	local valid=preview(e.x,trial)
	for j=i+1,#steps do
		local step=steps[j]
		if not valid or not eligible(e.x,step.id,step.entry) then valid=false;break end
		trial.steps[#trial.steps+1]=step
		valid=preview(e.x,trial)
	end
	if not valid then
		updatePreview();render();record('removal rejected',id)
		return status('A later step needs this point. Remove that step first or edit the order here.')
	end
	plan.steps=trial.steps;e.review=i;e.ask=nil;render();record('rank removed',id)
end

local function cancelTitle(b)
	local ticket=b.pendingTitle
	b.pendingTitle=nil
	if ticket and ticket.cancel then ticket.cancel() end
end
local function leave(b)
	cancelTitle(b)
	if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
end
local function tooltip(b,loaded)
	local e=editing
	if not e or not e.ready then return end
	local o=b.option
	if not o then return end
	local n=T.GetNodeInfo(view,o.id)
	local rank=b==order and o.rank or n.currentRank
	cancelTitle(b)
	local name,def=describe(o.entry)
	local spellID=def and def.spellID
	local spell=spellID and Spell and Spell.CreateFromSpellID and Spell:CreateFromSpellID(spellID)
	GameTooltip:SetOwner(b,'ANCHOR_RIGHT')
	-- Match TalentDisplayMixin. Cold spell data can return an empty name even
	-- when GetTraitEntry already has the effect. Do not lose the title on refresh.
	if not loaded and spell and not spell:IsSpellEmpty() and not spell:IsSpellDataCached() then
		local ticket={};b.pendingTitle=ticket
		local entry=o.entry
		GameTooltip:SetText(name~='Talent '..entry and name or RETRIEVING_ITEM_INFO or name,1,.82,0)
		GameTooltip:Show()
		record('title loading',entry)
		ticket.cancel=spell:ContinueWithCancelOnSpellLoad(function()
			if b.pendingTitle~=ticket then return end
			b.pendingTitle=nil
			if editing==e and b:IsVisible() and b.option and b.option.entry==entry and GameTooltip:IsOwned(b) then
				tooltip(b,true)
			end
		end)
		return
	end
	if spell and not spell:IsSpellEmpty() and (not def.overrideName or def.overrideName=='') then
		local nativeName=spell:GetSpellName()
		if nativeName and nativeName~='' then name=nativeName end
	end
	if GameTooltip_SetTitle then GameTooltip_SetTitle(GameTooltip,name) else GameTooltip:SetText(name,1,.82,0) end
	-- Use the same trait data and rank lookup as TalentDisplayMixin.
	GameTooltip:AppendInfo('GetTraitEntry',o.entry,math.max(1,rank))
	if rank>0 and rank<n.maxRanks then
		GameTooltip:AddLine(TALENT_BUTTON_TOOLTIP_NEXT_RANK,1,1,1)
		GameTooltip:AppendInfo('GetTraitEntry',o.entry,rank+1)
	end
	if b==order then
		GameTooltip:AddLine(e.review<=e.plan.index and 'Already learned' or 'Select to edit from this step.',1,.82,0)
	else
		local indices={}
		for i,step in ipairs(e.plan.steps) do
			if i>e.plan.index and step.id==o.id and step.entry==o.entry then indices[#indices+1]=i end
		end
		if #indices>0 then GameTooltip:AddLine('Planned steps  '..table.concat(indices,', '),.36,.91,1) end
		if b.canAdd then GameTooltip:AddLine('Available to plan',.34,1,.35)
		elseif n.currentRank>=n.maxRanks then GameTooltip:AddLine('Fully allocated',1,.82,0)
		else GameTooltip:AddLine('Unavailable in this plan',.72,.72,.72) end
	end
	GameTooltip:Show()
	local title=GameTooltipTextLeft1 and CPAPI.Scrub(GameTooltipTextLeft1:GetText())
	if name=='Talent '..o.entry or title=='' then record('title unavailable',o.entry)
	elseif loaded then record(title==name and 'loaded title observed' or 'title unverified',o.entry) end
end
local function dismiss()
	local origin=flyout.origin
	flyout.origin=nil
	flyout:Hide()
	if origin then focus(origin) end
end
local selectIcon
local function icon(parent)
	local b=CreateFrame('Button',nil,parent)
	b:RegisterForClicks('LeftButtonUp','RightButtonUp')
	b:SetScript('OnEnter',tooltip);b:SetScript('OnLeave',leave);b:SetScript('OnHide',leave)
	b:SetScript('OnClick',function(self,key) selectIcon(self,key) end)
	b.image=b:CreateTexture(nil,'ARTWORK')
	b.border=b:CreateTexture(nil,'OVERLAY')
	b.glow=b:CreateTexture(nil,'HIGHLIGHT')
	b.glow:SetBlendMode('ADD')
	b.tracked=b:CreateTexture(nil,'OVERLAY')
	b.tracked:SetAtlas('talents-node-square-yellow')
	b.tracked:SetBlendMode('ADD')
	b.plate=b:CreateTexture(nil,'OVERLAY',nil,2)
	b.plate:SetColorTexture(.025,.018,.012,.97)
	b.plate:SetPoint('BOTTOMRIGHT',3,-3);b.plate:SetHeight(15)
	b.rank=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
	b.rank:SetDrawLayer('OVERLAY',4)
	b.rank:SetPoint('CENTER',b.plate)
	return b
end
local function paint(b,n,entry,available,source)
	local id=b.option.id
	b.option.entry=entry
	b.canAdd=available
	local actual=editing.actual[id]
	local learnedRank=actual and actual.rank or 0
	local added=math.max(0,n.ranksPurchased-learnedRank)
	local known=n.currentRank-added
	local full=n.currentRank>=n.maxRanks
	local art=source.artSet or TalentButtonArtMixin.ArtSet.Square
	local atlas=full and art.maxed or available and art.selectable or art.disabled
	local texture,isAtlas
	if #n.entryIDs==1 and source.Icon then texture=source.Icon:GetTexture() end
	if not texture then
		local _,def=describe(entry)
		if def then texture,isAtlas=TalentButtonUtil.CalculateIconTextureFromInfo(def,nil) end
	end
	if isAtlas then b.image:SetAtlas(texture) else b.image:SetTexture(texture) end
	b.image:SetDesaturated(not available and not full and n.currentRank==0)
	b.border:SetAtlas(atlas);b.glow:SetAtlas(atlas)
	b.glow:SetAlpha(.6)
	local step=editing.plan.steps[editing.review]
	b.tracked:SetShown(source==b.native and step and step.id==id or false)
	local active=added>0 and ('|cff59eaff+'..added..'|r') or ''
	b.rank:SetText(('|cffffd469%d|r%s/%d'):format(known,active,n.maxRanks))
	b.plate:SetWidth(math.max(25,b.rank:GetStringWidth()+6))
end
local function choose(b,n)
	local count=#n.entryIDs
	flyout.origin=b
	local box=flyout.box
	box:SetWidth(math.max(118,count*52+12))
	box:ClearAllPoints()
	local dx=math.min(0,panel:GetRight()-b:GetCenter()-box:GetWidth()/2-6)
	dx=math.max(dx,panel:GetLeft()-b:GetCenter()+box:GetWidth()/2+6)
	if b:GetBottom()-panel:GetBottom()<105 then box:SetPoint('BOTTOM',b,'TOP',dx,4)
	else box:SetPoint('TOP',b,'BOTTOM',dx,-4) end
	for i,entry in ipairs(n.entryIDs) do
		local c=choices[i]
		if not c then
			c=icon(box);choices[i]=c;c:SetSize(40,40)
			c.image:SetSize(36,36);c.image:SetPoint('CENTER')
			c.border:SetSize(54,54);c.border:SetPoint('CENTER')
			c.glow:SetAllPoints(c.border)
		end
		c:ClearAllPoints();c:SetPoint('TOP',box,'TOP',(i-(count+1)/2)*52,-11)
		c.option={id=b.option.id}
		paint(c,n,entry,eligible(editing.x,b.option.id,entry),b.native)
		c:Show()
	end
	for i=count+1,#choices do choices[i]:Hide() end
	flyout:Show();focus(choices[1])
end
selectIcon=function(b,key)
	local e=editing
	if not e or not e.ready or not b.option or not b:IsVisible() or InCombatLockdown() then return end
	if not matches(launcher:GetParent(),e.x) then return close() end
	local id,entry=b.option.id,b.option.entry
	local source=launcher:GetParent():GetTalentButtonByNodeID(id)
	local anchor=b.native and b or flyout.origin
	if not source or not anchor or anchor.native~=source or not source:IsVisible() or source:GetNodeID()~=id then
		record('stale talent anchor',id)
		if flyout.origin then dismiss() end
		render();return
	end
	local n=T.GetNodeInfo(view,id)
	if not n then record('preview lost',id);return close() end
	e.ask=nil
	if b.native then
		if key=='RightButton' or e.remove then return removeRank(id) end
		if #n.entryIDs>1 and not n.activeEntry then return choose(b,n) end
	else
		if key=='RightButton' then return dismiss() end
		if not b.canAdd then return status('This choice is not available yet.') end
		dismiss()
	end
	if not b.canAdd then return status(n.currentRank>=n.maxRanks and 'This talent is full.' or 'Check requirements and available points.') end
	append(id,entry)
end

local function releaseNode(b)
	cancelTitle(b);b:Hide();b:ClearAllPoints()
	b.image:ClearAllPoints();b.border:ClearAllPoints()
	b.native=nil;b.option=nil
end
local function layout(host,e)
	local count,missing=0,0
	-- Keep the slot associated with the node even if a pooled button briefly
	-- disappears. A later icon must never slide under an existing focus.
	for _,id in ipairs(e.x.nodes) do
		local n=T.GetNodeInfo(view,id)
		if n and n.isVisible~=false and n.maxRanks>0 and n.entryIDs[1] then
			count=count+1
			local b=nodes[count]
			if not b then
				b=icon(panel);nodes[count]=b
				b.glow:SetAllPoints(b.border);b.tracked:SetAllPoints(b.border)
			end
			local source=host:GetTalentButtonByNodeID(id)
			if not source or not source:IsVisible() or source:GetNodeID()~=id then
				missing=missing+1;releaseNode(b)
			elseif b.native~=source or b.option.id~=id then
				releaseNode(b)
				b.native=source;b.option={id=id}
				b:SetAllPoints(source)
				b.image:SetAllPoints(source.Icon or source)
				b.border:SetAllPoints(source.StateBorder or source)
				b:Show()
			end
		end
	end
	for i=count+1,#nodes do if nodes[i].native then releaseNode(nodes[i]) end end
	if missing~=e.missing or count~=e.visible then
		record(missing>0 and 'tree anchors missing' or 'tree anchored',missing>0 and missing or count)
	end
	e.missing=missing;e.visible=count
end
render=function()
	local e=editing
	local plan=e.plan
	local steps=plan.steps
	e.review=math.min(math.max(1,e.review),#steps)
	local step=steps[e.review]
	local hasFuture=#steps>plan.index
	local name=step and e.ready and describe(step.entry)
	order.option=e.ready and step or nil
	order:SetText(name and ('%d/%d   %s   %d'):format(e.review,#steps,name,step.rank) or 'Allocation order')
	order:SetEnabled(name~=nil)
	back:SetEnabled(e.ready and e.review>1 or false)
	forward:SetEnabled(e.ready and e.review<#steps or false)
	mode:SetText(e.remove and 'Remove (-)' or 'Add (+)')
	mode:SetEnabled(e.ready and true or false)
	undo:SetEnabled(e.ready and hasFuture or false)
	clear:SetText(e.ask=='clear' and 'Confirm clear' or 'Clear')
	auto:SetText(plan.enabled and 'Auto on' or 'Auto off')
	auto:SetEnabled(e.ready and hasFuture or false)
	save:SetEnabled(e.ready and true or false)
	summary:SetText(('Talent Planner     |cffffd469Learned|r  |cff59eaff+ Planned|r     %d future'):format(math.max(0,#steps-plan.index)))
	if not e.ready then
		if flyout.origin then dismiss() end
		for _,b in ipairs(nodes) do if b.native then releaseNode(b) end end
		return status('Preview unavailable. Clear to start from learned ranks, or cancel to keep your plan.')
	end
	layout(launcher:GetParent(),e)
	e.first=nil
	for i=1,e.visible do
		local b=nodes[i]
		if b.native then
			local id=b.option.id
			local n=T.GetNodeInfo(view,id)
			local entry=n.activeEntry and n.activeEntry.entryID or n.entryIDs[1]
			local available=eligible(e.x,id,entry)
			if not available and not n.activeEntry then
				for j=2,#n.entryIDs do
					if eligible(e.x,id,n.entryIDs[j]) then available=true;entry=n.entryIDs[j];break end
				end
			end
			paint(b,n,entry,available,b.native)
			if available and (not e.first or n.posY<e.y or n.posY==e.y and n.posX<e.left) then
				e.first=b;e.y=n.posY;e.left=n.posX
			end
			if GameTooltip:IsOwned(b) and not b.pendingTitle then tooltip(b) end
		end
	end
	status(e.ask=='clear' and 'Clear future ranks and turn auto off? Save to keep the change.'
		or e.ask=='trim' and ('Select step %d again to edit from here. This removes this step and all later steps from the draft.'):format(e.review)
		or e.missing>0 and 'Waiting for native talent positions.'
		or e.remove and 'Select a talent to remove its last planned point. Switch back to Add to plan more.'
		or 'Select a talent to add a point. Right-click or switch to Remove to undo a rank. Select a step below to edit the order.')
end
local function open()
	if editing then return end
	if InCombatLockdown() or pending then return status('Wait for combat or allocation to finish.',true) end
	local x=context()
	local host=launcher:GetParent()
	if not matches(host,x) or T.ConfigHasStagedChanges(x.cfg) then
		return status('Open your active talents and finish any pending edits first.',true)
	end
	local actual=learned(x,x.cfg)
	local plans=store()
	if not actual or not plans then return status('Talent data is unavailable.',true) end
	local plan=plans[x.group] and CopyTable(plans[x.group]) or {tree=x.tree,cfg=x.cfg,base=actual,steps={},index=0}
	local count=progress(plan,actual)
	editing={plan=plan,x=x,actual=actual,review=#plan.steps}
	if count and plan.tree==x.tree and plan.cfg==x.cfg then
		plan.index=count;updatePreview()
	end
	panel:Show();render()
	focus(editing.first or nodes[1] and nodes[1]:IsVisible() and nodes[1] or clear)
	record('opened',x.tree)
end
local function persist()
	local e=editing
	local x=context()
	if not e or not e.ready or not matches(launcher:GetParent(),e.x) or not x or x.cfg~=e.x.cfg or x.tree~=e.x.tree or InCombatLockdown() or
		T.ConfigHasStagedChanges(x.cfg) or not same(e.actual,learned(x,x.cfg)) then
		return status('Talent state changed. Reopen the planner.')
	end
	local plan=e.plan
	if plan.index==#plan.steps then plan.enabled=false end
	local plans=store()
	plans[x.group]=#plan.steps>0 and plan or nil
	record('saved',#plan.steps);close()
end

local function button(parent,name,width,click)
	local b=CreateFrame('Button',nil,parent,'UIPanelButtonTemplate')
	b:SetSize(width,25);b:SetText(name);b:SetScript('OnClick',click)
	return b
end
local function shield(parent)
	local f=CreateFrame('Frame',nil,parent)
	f:Hide();f:EnableMouse(true);f:SetAttribute('nodepass',true)
	return f
end
local function inset(parent)
	local f=CreateFrame('Frame',nil,parent,'BackdropTemplate')
	f:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Tooltips/UI-Tooltip-Border',edgeSize=12})
	f:SetBackdropColor(.045,.037,.03,1)
	return f
end
local function review(delta)
	local e=editing
	e.ask=nil;e.review=e.review+delta
	render()
	if delta<0 and not back:IsEnabled() or delta>0 and not forward:IsEnabled() then focus(order) end
end
local function editStep()
	local e=editing
	if e.review<=e.plan.index then return status('Learned steps cannot be edited.') end
	if e.ask~='trim' then e.ask='trim';render();return end
	local id=e.plan.steps[e.review].id
	changeLength(e.review-1)
	for i=1,e.visible do if nodes[i].native and nodes[i].option.id==id then return focus(nodes[i]) end end
	focus(clear)
end
local function attach()
	local host=PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame
	if launcher or not host then return end
	if not requires(host,'SetTab GetTalentButtonByNodeID IsActiveTabSelected IsInspecting GetConfigID GetTalentTreeID ClassBackground Background') then
		record('native tree unavailable');return
	end
	launcher=button(host,'Talent Planner',146,open)
	launcher:SetPoint('BOTTOM',host.Background,'BOTTOM',-230,8)
	launcher:SetFrameLevel(host:GetFrameLevel()+12)
	panel=shield(host)
	panel:SetPoint('TOPLEFT',host.ClassBackground,'TOPLEFT',0,-4)
	panel:SetPoint('BOTTOMRIGHT',host.Background,'BOTTOMRIGHT')
	panel:SetFrameStrata('DIALOG')
	panel:SetFrameLevel(host:GetFrameLevel()+40)
	summary=panel:CreateFontString(nil,'OVERLAY','GameFontNormal')
	summary:SetPoint('TOPLEFT',20,-12)
	statusText=panel:CreateFontString(nil,'OVERLAY','GameFontHighlight')
	statusText:SetPoint('TOP',0,-46)
	local footer=inset(panel)
	footer:SetPoint('BOTTOMLEFT');footer:SetPoint('BOTTOMRIGHT');footer:SetHeight(36)
	local function control(name,x,width,handler)
		local b=button(footer,name,width,handler)
		b:SetPoint('CENTER',footer,'CENTER',x,0)
		return b
	end
	mode=control('Add (+)',-492,119,function()
		editing.remove=not editing.remove;editing.ask=nil;render()
	end)
	undo=control('Undo',-384,84,function()
		changeLength(#editing.plan.steps-1)
		if not undo:IsEnabled() then focus(mode) end
	end)
	back=control('<',-303,34,function() review(-1) end)
	order=control('Allocation order',-131,302,editStep)
	order:SetScript('OnEnter',tooltip);order:SetScript('OnLeave',leave);order:SetScript('OnHide',leave)
	forward=control('>',41,34,function() review(1) end)
	clear=control('Clear',146,132,function()
		local e=editing
		if e.ask~='clear' then e.ask='clear';render();return end
		e.plan={tree=e.x.tree,cfg=e.x.cfg,base=e.actual,index=0,steps={}}
		e.remove=false;changeLength(0)
	end)
	auto=control('Auto off',276,108,function()
		editing.ask=nil;editing.plan.enabled=not editing.plan.enabled;render()
		if editing.plan.enabled then status('Save to allocate available points in order and continue as you gain more.') end
	end)
	save=control('Save',392,106,persist)
	control('Cancel',507,106,close)
	flyout=shield(panel);flyout:SetAllPoints(panel);flyout:SetFrameLevel(panel:GetFrameLevel()+10)
	flyout:SetScript('OnMouseDown',dismiss)
	flyout.box=inset(flyout);flyout.box:SetHeight(92)
	button(flyout.box,'Back',90,dismiss):SetPoint('BOTTOM',0,6)
	panel:SetScript('OnHide',function()
		editing=nil
		flyout.origin=nil;flyout:Hide()
		for _,b in ipairs(nodes) do if b.native then releaseNode(b) end end
		if panel:IsShown() then panel:Hide() end
		if not InCombatLockdown() then focus(launcher) end
		queue()
	end)
	-- The native frame recycles buttons. Reattach after its layout settles,
	-- without rebuilding the preview or taking over the real spec tabs.
	EventRegistry:RegisterCallback('TalentFrameBase.ButtonsUpdated',function(_,tree)
		if not editing or tree~=editing.x.tree then return end
		if not matches(host,editing.x) then return close() end
		if flyout.origin then dismiss() end
		render()
	end,panel)
	hooksecurefunc(host,'SetTab',function()
		if editing and not matches(host,editing.x) then close() end
	end)
	record('attached')
end
local owner=CreateFrame('Frame')
owner:SetScript('OnEvent',function(_,event,arg)
	if event=='PLAYER_REGEN_DISABLED' then close();return end
	if event=='PLAYER_FLAGS_CHANGED' and arg~='player' then return end
	if event=='CONFIG_COMMIT_FAILED' then
		if pending and arg==pending.cfg then suspend(pending.plan,'Native commit failed.') end
		return
	end
	if event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_REGEN_ENABLED' then
		if not InCombatLockdown() then attach() end
	end
	if event=='ACTIVE_COMBAT_CONFIG_CHANGED' then close() end
	local plans=ConsolePortVRTalentPlans and ConsolePortVRTalentPlans.orderedRanks
	local active=plans and plans[S.GetActiveSpecGroup()]
	if pending or active and active.enabled and not editing then queue() end
end)
for _,event in ipairs({'PLAYER_ENTERING_WORLD','PLAYER_LEVEL_UP','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED',
	'TRAIT_CONFIG_UPDATED','TRAIT_TREE_CURRENCY_INFO_UPDATED','ACTIVE_COMBAT_CONFIG_CHANGED','CONFIG_COMMIT_FAILED',
	'PLAYER_UPDATE_RESTING','PLAYER_FLAGS_CHANGED'}) do
	if CPAPI.IsEventValid(event) then owner:RegisterEvent(event) end
end
EventUtil.ContinueOnAddOnLoaded('Blizzard_PlayerSpells',function() if not InCombatLockdown() then attach() end end)
