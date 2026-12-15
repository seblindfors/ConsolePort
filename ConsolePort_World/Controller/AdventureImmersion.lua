local env,db=CPAPI.GetEnv(...)
local A=env.Adventure
local log=CPAPI.JournalAdventure
local clean=CPAPI.Scrub

-- Filter only public streams. A chat line may be offered to several windows.
local history,order={},{}
local line,lastResult,lastEvent
local function filter(_,event,message,sender,_,_,_,_,zoneChannel,_,channel,_,lineID)
	message,sender,lineID,zoneChannel=clean(message,sender,lineID,zoneChannel)
	if event=='CHAT_MSG_CHANNEL' and (type(zoneChannel)~='number' or zoneChannel<=0) then return false end
	if type(lineID)~='number' or lineID<=0 or type(message)~='string' or type(sender)~='string' or sender=='' then return false end
	if line==lineID and lastEvent==event then return lastResult end
	line,lastEvent,lastResult=lineID,event,false
	if #message<16 or #message>768 then return false end
	local normal=message:lower():gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):gsub('%s+',' '):gsub('[!. ]+$','')
	local key=event..'/'..(clean(channel) or '')..'/'..sender..'/'..normal
	local now=GetTime()
	local entry=history[key]
	if entry and now-entry.start<30 then
		entry.count=entry.count+1
		lastResult=entry.count>2 or entry.count>1 and (normal:find('boost',1,true) or normal:find('www.',1,true))~=nil
		if lastResult then log('chatFilter','suppressed') end
	else
		if not entry then
			if #order>=96 then history[table.remove(order,1)]=nil end
			order[#order+1]=key
		end
		history[key]={start=now,count=1}
	end
	return lastResult
end
local add=ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter
local remove=ChatFrameUtil and ChatFrameUtil.RemoveMessageEventFilter or ChatFrame_RemoveMessageEventFilter
local filtering
local function configure()
	local wanted=not not db('filterPublicChat')
	if not add or not remove or wanted==filtering then return end
	filtering=wanted
	local apply=wanted and add or remove
	for _,event in ipairs({'CHAT_MSG_CHANNEL','CHAT_MSG_YELL','CHAT_MSG_SAY'}) do apply(event,filter) end
	wipe(history);wipe(order);line=nil
end
db:RegisterCallback('Settings/filterPublicChat',configure)
db:RegisterCallback('OnDataLoaded',configure)
configure()

-- Keep the actual gossip and quest controls, including special reward selectors.
local dialogue,dialogueRevision
local hooked=setmetatable({},{__mode="k"})
local function restore()
	if not dialogue then return end
	local f=dialogue
	dialogue=nil
	db:TriggerEvent('OnAdventureDialogue',false)
	log('dialogue','presentationEnded',f:GetName())
end
local function present(f)
	if not f or not f:IsVisible() or InCombatLockdown() or f:IsForbidden() or f==dialogue or not UnitExists('npc') then return end
	restore()
	if not hooked[f] then
		hooked[f]=true
		f:HookScript('OnHide',function(self) if dialogue==self then restore() end end)
	end
	-- Blizzard owns the dialogue layout. Only change the surrounding HUD.
	dialogue=f
	db:TriggerEvent('OnAdventureDialogue',true)
	log('dialogue',f:IsVisible() and 'presented' or 'presentationUnverified',f:GetName())
end
local events=CreateFrame('Frame')
local show={GOSSIP_SHOW=true,QUEST_GREETING=true,QUEST_DETAIL=true,QUEST_PROGRESS=true,QUEST_COMPLETE=true}
local function event(_,e,guid,onMap)
	if show[e] then
		local f=e=='GOSSIP_SHOW' and GossipFrame or QuestFrame
		dialogueRevision=(dialogueRevision or 0)+1
		local revision=dialogueRevision
		C_Timer.After(0,function() if revision==dialogueRevision then present(f) end end)
	elseif e=='GOSSIP_CLOSED' or e=='QUEST_FINISHED' then
		if dialogue==(e=='GOSSIP_CLOSED' and GossipFrame or QuestFrame) then restore() end
	elseif e=='VIGNETTE_MINIMAP_UPDATED' then A.Discovery(guid,onMap)
	elseif e=='PLAYER_TARGET_CHANGED' then A.RareUnit()
	else dialogueRevision=(dialogueRevision or 0)+1;restore() end
end
for e in pairs(show) do if CPAPI.IsEventValid(e) then events:RegisterEvent(e) end end
for _,e in ipairs({'GOSSIP_CLOSED','QUEST_FINISHED','PLAYER_STARTED_MOVING','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','PLAYER_LEAVING_WORLD'}) do events:RegisterEvent(e) end
events:SetScript('OnEvent',event)

local seen,ids={},{}
local function firstSight(key)
	local now=GetTime()
	if seen[key] and now-seen[key]<600 then return false end
	if not seen[key] then
		if #ids>=64 then seen[table.remove(ids,1)]=nil end
		ids[#ids+1]=key
	end
	seen[key]=now
	return true
end
-- Use the native message line for layout and opacity. Track only visible discovery notices.
local noticeDriver,noticeSlots,nextNotice
local function syncNotices()
	local active=false
	for _,slot in ipairs(noticeSlots) do
		if slot.text then
			local line=(not UIErrorsFrame.HasMessageByID or UIErrorsFrame:HasMessageByID(slot.id)) and UIErrorsFrame:GetFontStringByID(slot.id)
			if not slot.line and slot.awaitLayout and (not line or not line:IsShown() or line:GetStringHeight()<=0) then
				slot.awaitLayout=false
				active=true
				slot.box:Hide()
				for _,edge in ipairs(slot.edges) do edge:Hide() end
			elseif not line or not line:IsShown() or clean(line:GetText())~=slot.text then
				if not slot.line then log('exploration','backgroundLineUnavailable','UIErrorsFrame') end
				slot.text=nil
				slot.box:Hide()
				for _,edge in ipairs(slot.edges) do edge:Hide() end
				log('exploration','backgroundReleased')
			else
				active=true
				local width=UIErrorsFrame:GetWidth()
				if slot.line~=line or slot.width~=width then
				slot.line,slot.width=line,width
				local w=line.GetWrappedWidth and line:GetWrappedWidth() or line:GetStringWidth()
				slot.box:SetSize(math.min(UIErrorsFrame:GetWidth(),w)+8,line:GetStringHeight()+4)
				slot.box:ClearAllPoints()
				slot.box:SetPoint('CENTER',line)
				log('exploration','nativeLineSize',math.floor(w)..'x'..math.floor(line:GetStringHeight()))
				end
				local _,_,_,a=line:GetTextColor()
				slot.box:SetAlpha(line:GetAlpha()*(a or 1))
				slot.box:Show()
				if not slot.reported then
					slot.reported=true
					log('exploration',slot.box:IsVisible() and 'backgroundVisible' or 'backgroundHidden',slot.box:GetAlpha())
				end
				for _,edge in ipairs(slot.edges) do edge:SetAlpha(slot.box:GetAlpha());edge:Show() end
			end
		end
	end
	if not active then noticeDriver:Hide() end
end
local function discoveryNotice(text)
	local frame=UIErrorsFrame
	if not frame or not text or text=='' then return end
	if not frame.GetFontStringByID then frame:AddMessage(text,.58,.84,1);return end
	if not noticeDriver then
		noticeDriver=CreateFrame('Frame',nil,frame)
		noticeDriver:EnableMouse(false);noticeDriver:Hide()
		noticeDriver:SetScript('OnUpdate',syncNotices)
		noticeSlots={};nextNotice=0
	end
	nextNotice=nextNotice%6+1
	local slot=noticeSlots[nextNotice]
	if not slot then
		-- BACKGROUND textures on the native frame stay behind its font strings.
		local center=frame:CreateTexture(nil,'BACKGROUND')
		center:SetColorTexture(0,0,0,.54)
		local edges={}
		for _,point in ipairs({'TOP','BOTTOM'}) do
			local edge=frame:CreateTexture(nil,'BACKGROUND')
			edge:SetColorTexture(0,0,0,.54);edge:SetHeight(1)
			edge:SetPoint(point=='TOP' and 'BOTTOMLEFT' or 'TOPLEFT',center,point..'LEFT',1,0)
			edge:SetPoint(point=='TOP' and 'BOTTOMRIGHT' or 'TOPRIGHT',center,point..'RIGHT',-1,0)
			edges[#edges+1]=edge
		end
		slot={id=832000+nextNotice,box=center,edges=edges}
		noticeSlots[nextNotice]=slot
	end
	slot.text,slot.line,slot.reported,slot.awaitLayout=text,nil,nil,true
	frame:AddMessage(text,.58,.84,1,1,slot.id)
	noticeDriver:Show()
	syncNotices()
end
function A.RareUnit()
	if InCombatLockdown() then return end
	local rank=clean(UnitClassification('target'))
	if rank~='rare' and rank~='rareelite' then return end
	local guid=clean(UnitGUID('target'))
	local name=clean(UnitName('target'))
	if guid and name and firstSight(guid) and UIErrorsFrame then
		discoveryNotice('Rare • '..name)
		log('exploration','notificationRequested','rare unit')
		db:TriggerEvent('OnAdventureDiscovery')
	end
end
events:RegisterEvent('PLAYER_TARGET_CHANGED')
function A.Discovery(guid,onMap)
	if InCombatLockdown() then return end
	guid,onMap=clean(guid,onMap)
	if not guid or not onMap or not C_VignetteInfo then return end
	local v=C_VignetteInfo.GetVignetteInfo(guid)
	if not v or not clean(v.name) or clean(v.isDead) then return end
	local map=C_Map.GetBestMapForUnit('player')
	local key=clean(v.objectGUID) or tostring(map)..':'..tostring(clean(v.vignetteID))
	local kind
	local atlas=clean(v.atlasName) or ''
	if Enum.VignetteType and clean(v.type)==Enum.VignetteType.Treasure then kind='Treasure'
	elseif atlas:lower():find('kill',1,true) then kind='Encounter'
	elseif atlas:lower():find('event',1,true) or Enum.VignetteType and clean(v.type)==Enum.VignetteType.FyrakkFlight then kind='World event' end
	if not kind or not firstSight(key) then return end
	local rewardID=clean(v.rewardQuestID)
	local reward
	if rewardID and rewardID>0 and GetNumQuestLogRewards and GetQuestLogItemLink then
		for i=1,math.min(8,GetNumQuestLogRewards(rewardID) or 0) do
			local link=clean(GetQuestLogItemLink('reward',i,rewardID))
			if link and CPAPI.UncollectedLoot(link) then reward=link;break end
		end
	end
	if UIErrorsFrame then discoveryNotice(kind..' • '..v.name..(reward and '   '..reward or ''));log('exploration','notificationRequested',kind) end
	db:TriggerEvent('OnAdventureDiscovery')
end
if C_VignetteInfo and CPAPI.IsEventValid('VIGNETTE_MINIMAP_UPDATED') then events:RegisterEvent('VIGNETTE_MINIMAP_UPDATED') end
