-- Shared local communication state. Stored separately from portable configuration.
local _, db = ...
local C = {}
CPAPI.Communication = C
local defaults = {
	group={"Ready","Wait a second","Need mana","Need help","Let's go","Interrupt","Good job","Thanks"},
	pvp={"Attack","Defend","Group up","Incoming","Need help","Retreat","Follow me","Good game"},
	social={"Hello","How are you?","Invite me","One moment","Congratulations","No problem","Thank you","Good night"},
}
-- Resolve by text so reordering or favoriting a phrase keeps its icon.
local phraseIcons = {
    ['ready']='Ability_Warrior_BattleShout', ['wait a second']='INV_Misc_PocketWatch_01',
    ['need mana']='INV_Potion_76', ['need help']='Spell_Holy_FlashHeal',
    ["let's go"]='Ability_Rogue_Sprint', ['interrupt']='Ability_Kick',
    ['good job']='INV_Misc_Ribbon_01', ['thanks']='INV_ValentinesCard01',
    ['attack']='Ability_MeleeDamage', ['defend']='Ability_Defend',
    ['group up']='Spell_Holy_PrayerOfHealing', ['incoming']='INV_Misc_Horn_03',
    ['retreat']='Ability_Rogue_Feint', ['follow me']='Ability_Tracking',
    ['good game']='INV_Misc_Coin_01', ['hello']='INV_Letter_15',
    ['how are you?']='INV_Misc_Spyglass_03', ['invite me']='INV_Letter_09',
    ['one moment']='INV_Misc_PocketWatch_01', ['congratulations']='INV_Misc_Ribbon_01',
    ['no problem']='Spell_Holy_BlessingOfProtection', ['thank you']='INV_ValentinesCard01',
    ['good night']='Spell_Nature_Sleep',
}
function C.PhraseIcon(phrase)
    local icon = phrase and phraseIcons[strtrim(phrase):lower()]
    return icon and ([[Interface\Icons\]] .. icon) or [[Interface\AddOns\ConsolePort_Bar\Assets\Textures\Icons\Chat.blp]]
end
local allowed={SAY=true,YELL=true,PARTY=true,RAID=true,INSTANCE_CHAT=true,GUILD=true}
local lastAvailability
local function note(op,count)
	if op=='choices available' then
		if count==lastAvailability then return end
		lastAvailability=count
	end
	CPAPI.JournalEvent('communication',op,count)
	if CPAPI.JournalCommunication then CPAPI.JournalCommunication(op) end
end
C.Note=note
local function data()
	if not ConsolePortVRCommunication then ConsolePortVRCommunication={} end
	local d=ConsolePortVRCommunication
	for _,key in ipairs({'words','phrases','history','custom'}) do d[key]=d[key] or {} end
	return d
end
function C.Context()
	local _,kind=IsInInstance()
	local channel=IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and 'INSTANCE_CHAT' or IsInRaid() and 'RAID' or IsInGroup() and 'PARTY' or 'SAY'
	return (kind=='pvp' or kind=='arena') and 'pvp' or (channel~='SAY' or kind=='raid' or kind=='party') and 'group' or 'social',channel
end
function C.List(kind) return data().custom[kind] or defaults[kind] or {} end
function C.SetList(kind,text)
	if type(text)~='string' or not (defaults[kind] or kind=='favorites') then return false end
	local custom={}
	for part in text:gmatch('[^;]+') do
		part=strtrim(part)
		if part~='' then
			if #custom==8 or #part>100 or part:find('[|%c]') or part:match('^/') then return false end
			custom[#custom+1]=part
		end
	end
	data().custom[kind]=#custom>0 and custom or nil
	db:TriggerEvent('OnCommunicationListChanged')
	return true
end
function C.History() return data().history end
local discardPending
function C.Reset()
	if discardPending then discardPending() end
	local d=data()
	wipe(d.words);wipe(d.phrases);wipe(d.history)
	note('local learning reset')
end
local function near(a,b)
	local la,lb=#a,#b
	if la<3 or math.abs(la-lb)>1 then return false end
	if la>lb then a,b,la,lb=b,a,lb,la end
	local i=1
	while i<=la and a:byte(i)==b:byte(i) do i=i+1 end
	if la~=lb then return a:sub(i)==b:sub(i+1) end
	return a:sub(i+1)==b:sub(i+1) or i<la and a:byte(i)==b:byte(i+1)
		and a:byte(i+1)==b:byte(i) and a:sub(i+2)==b:sub(i+2)
end
local function remember(list,value,channel,limit)
	for i,entry in ipairs(list) do
		if entry.value==value then
			table.remove(list,i);entry.count=math.min(100,entry.count+1);entry.channel=channel
			table.insert(list,1,entry);return
		end
	end
	table.insert(list,1,{value=value,count=1,channel=channel})
	list[limit+1]=nil
end
local function learn(text,channel)
	local d=data()
	if db('smartWords') then
		for word in text:lower():gmatch("[%a\128-\255][%w'\128-\255]*") do
			if #word>1 and #word<=32 then remember(d.words,word,channel,192) end
		end
	end
	if db('smartPhrases') and #text<=100 and text:find('%s') then remember(d.phrases,text,channel,64) end
	if db('smartHistory') then
		for i,v in ipairs(d.history) do if v==text then table.remove(d.history,i);break end end
		table.insert(d.history,1,text);d.history[17]=nil
	end
end
-- Wait for the matching native self echo. Only observe while a submission is pending.
local monitor=CreateFrame('Frame')
local pending,timer={},nil
local leaders={PARTY=true,RAID=true,INSTANCE_CHAT=true}
local function prune()
	local now=GetTime()
	for i=#pending,1,-1 do
		if pending[i].expires<=now then table.remove(pending,i);note('submission unverified') end
	end
	if timer then timer:Cancel();timer=nil end
	monitor:UnregisterAllEvents()
	for _,r in ipairs(pending) do
		monitor:RegisterEvent('CHAT_MSG_'..r.channel)
		if leaders[r.channel] then monitor:RegisterEvent('CHAT_MSG_'..r.channel..'_LEADER') end
	end
	if pending[1] then
		monitor:RegisterEvent('ADDON_ACTION_BLOCKED');monitor:RegisterEvent('ADDON_ACTION_FORBIDDEN')
	end
	if pending[1] then timer=C_Timer.NewTimer(math.max(.01,pending[1].expires-now),prune) end
end
discardPending=function() wipe(pending);prune() end
local function attempt(text,channel)
	if not (db('smartWords') or db('smartPhrases') or db('smartHistory')) then note('learning disabled');return end
	if not allowed[channel] or type(text)~='string' or #text==0 or #text>255 or text:find('[|%c]') or text:match('^%s*/') or text:find('@',1,true) or text:find('://',1,true) or text:match('%d%d%d%d') then return end
	if #pending>=8 then table.remove(pending,1);note('submission unverified') end
	pending[#pending+1]={text=text,channel=channel,expires=GetTime()+4}
	note('public submission attempted');prune()
end
monitor:SetScript('OnEvent',function(_,event,text,sender,_,_,_,_,_,_,_,_,_,guid)
	if event=='ADDON_ACTION_BLOCKED' or event=='ADDON_ACTION_FORBIDDEN' then
		local owner,action=CPAPI.Scrub(text,sender)
		if type(owner)=='string' and owner:match('^ConsolePort') and type(action)=='string' and action:find('SendChatMessage',1,true) then
			note('chat action denied')
		end
		return
	end
	guid,text=CPAPI.Scrub(guid,text)
	if not guid or guid~=CPAPI.Scrub(UnitGUID('player')) then return end
	for i,r in ipairs(pending) do
		if 'CHAT_MSG_'..r.channel==event:gsub('_LEADER$','') and text==r.text then
			table.remove(pending,i);learn(text,r.channel);note('own message observed');prune();return
		end
	end
end)
if EventRegistry and ChatFrameUtil and ChatFrameUtil.GetActiveWindow then EventRegistry:RegisterCallback('ChatFrame.OnEditBoxPreSendText',function(_,edit)
	if not edit or edit~=ChatFrameUtil.GetActiveWindow() or edit:IsForbidden() or edit.isGM or (edit.IsPassword and edit:IsPassword()) then return end
	local channel=CPAPI.Scrub(edit:GetChatType())
	if allowed[channel] then attempt(CPAPI.Scrub(edit:GetText()),channel) end
end,C) end
function C.SendSelection(kind,channel,source,index,selected)
	local current,destination=C.Context()
	if current~=kind or destination~=channel or not selected or selected~=C.List(source)[index] then return end
	local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
	if not send then note('chat API unavailable');return end
	note('ring send requested')
	attempt(selected,channel)
	send(selected,channel)
end
local terms={'aggro','cooldown','DPS','healer','interrupt','mana','pull','ready','resurrection','tank','summon','GG','BRB','LFG','Mythic+'}
function C.Predict(prefix,channel)
	local before,word=prefix:match("^(.-)([%w'\128-\255]*)$")
	local key=word:lower()
	local scored,seen={},{}
	local contextual=db('smartContext')
	local function add(value,score)
		if #value>100 or seen[value] and seen[value]>=score then return end
		seen[value]=score
	end
	local function candidate(value,score)
		if value:lower():sub(1,#key)==key and value:lower()~=key then
			if before=='' and word:match('^%u') then value=value:gsub('^%l',string.upper) end
			add(value,score)
		end
	end
	local d=data()
	if key~='' then
		for i,r in ipairs(d.words) do
			candidate(r.value,r.count*2+1/i+(contextual and r.channel==channel and 4 or 0))
			if r.value~=key and near(key,r.value) then add(r.value,1+1/i) end
		end
		for _,v in ipairs(terms) do candidate(v,1) end
	end
	local function complete(value,score)
		local prior=before:lower()
		local lower=value:lower()
		if prior~='' then
			local start=prior:match('([^%.%!%?]+)$') or prior
			start=start:gsub('^%s+','')
			if start~='' and lower:sub(1,#start)==start then
				local rest=value:sub(#start+1)
				if rest~='' and rest:lower():sub(1,#key)==key then
					add(rest:match('^%S+') or rest,score);add(rest,score+.1)
				end
			else
				local prev=prior:match("([%w'\128-\255]+)%s+$")
				if prev then for a,b in lower:gmatch("([%w'\128-\255]+)%s+()") do
					if a==prev then local nextWord=value:sub(b):match('^%S+');if nextWord then candidate(nextWord,score-1) end end
				end end
			end
		elseif key~='' then
			candidate(value,score)
			local two=value:match('^(%S+%s+%S+)')
			local four=value:match('^(%S+%s+%S+%s+%S+%s+%S+)')
			if two then candidate(two,score-.1) end
			if four then candidate(four,score-.2) end
		end
	end
	if key~='' or db('smartNext') then
		for i,r in ipairs(d.phrases) do if r.count>=2 then complete(r.value,5+r.count+1/i+(contextual and r.channel==channel and 4 or 0)) end end
		if contextual then
			if key~='' then
				for _,name in pairs(LOCALIZED_CLASS_NAMES_MALE or {}) do candidate(name,2) end
				local zone=GetRealZoneText and CPAPI.Scrub(GetRealZoneText())
				if zone and zone~='' then candidate(zone,2) end
			end
			local kind=C.Context()
			for _,v in ipairs(C.List(kind)) do complete(v,2) end
		end
	end
	for v,score in pairs(seen) do scored[#scored+1]={v,score} end
	table.sort(scored,function(a,b)return a[2]>b[2] or a[2]==b[2] and a[1]<b[1] end)
	local result={}
	for i=1,math.min(4,#scored) do result[i]=scored[i][1] end
	return result
end
