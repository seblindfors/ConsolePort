local _,env=...
local db,C=env.db,CPAPI.Communication
local K=ConsolePortKeyboard
local tools,page,rows
local function active(edit)
	return edit and K.IsChatField and K:IsChatField(edit) and not edit:IsForbidden()
		and not (edit.IsPassword and edit:IsPassword()) and not edit.isGM
end
function env:ClearChatTools() tools,page,rows=nil,nil,nil end
local function replace(edit,first,last,value)
	local text=CPAPI.Scrub(edit:GetText())
	if not text then return end
	local suffix=text:sub(last+1)
	local lead=text:sub(1,first)
	local space=value~='' and value:match('[%w%p\128-\255]$') and suffix=='' and ' ' or ''
	local updated=lead..value..space..suffix
	if edit.GetMaxBytes and edit:GetMaxBytes()>0 and #updated>edit:GetMaxBytes() then return end
	edit:SetText(updated);edit:SetCursorPosition(#lead+#value+#space)
end
function env:PrepareChatKey(edit,key)
	if not active(edit) or not db('smartPredict') then return key end
	local text=CPAPI.Scrub(edit:GetText())
	if not text or text:match('^%s*/') or text:find('|',1,true) then return key end
	local pos=edit:GetCursorPosition()
	local head=text:sub(1,pos)
	if key:match('^[,%.%!%?;:]$') and head:match('%S $') then
		edit:HighlightText(pos-1,pos)
	elseif key:match('^%l$') and (head=='' or head:match('[%.%!%?]%s+$')) then
		return key:upper()
	end
	return key
end
function env:InsertChatWord(edit,value)
	if not active(edit) then return end
	local text=CPAPI.Scrub(edit:GetText())
	if not text then return true end
	local pos=edit:GetCursorPosition()
	local head=text:sub(1,pos)
	local start=#(head:match("^(.-)([%w'\128-\255]*)$") or head)
	local finish=pos+#(text:sub(pos+1):match("^[%w'\128-\255]*") or '')
	if head:match('^%u') and start==0 then value=value:gsub('^%l',string.upper) end
	replace(edit,start,finish,value)
	return true
end
local function insertSnippet(edit,value)
	local text=CPAPI.Scrub(edit:GetText())
	if not text then return end
	local pos=edit:GetCursorPosition()
	local head,tail=text:sub(1,pos),text:sub(pos+1)
	local lead=head:match("[%w%p\128-\255]$") and not head:match('[%(%[]$') and ' ' or ''
	local space=tail:match("^[%w\128-\255]") and ' ' or ''
	edit:Insert(lead..value..space)
end
local function build(name,edit)
	local list={}
	local function add(label,value) if label and value and #list<400 then list[#list+1]={label,value} end end
	if name=='Chat tools' then
		for _,v in ipairs({'Channel','Recent','Favorites','Player names','Bag items','Spell links','Achievements','Word left','Word right','Delete previous word'}) do
			local available=v~='Recent' or db('smartHistory')
			if v=='Bag items' then available=C_Container and C_Container.GetContainerItemLink end
			if v=='Spell links' then available=C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_Spell and C_Spell.GetSpellLink end
			if v=='Achievements' then available=GetLatestCompletedAchievements and GetAchievementLink end
			if available then add(v,v) end
		end
	elseif name=='Channel' then
		for _,v in ipairs({'SAY','PARTY','RAID','INSTANCE_CHAT','GUILD','WHISPER'}) do
			if v=='SAY' or v=='PARTY' and IsInGroup() or v=='RAID' and IsInRaid() or v=='INSTANCE_CHAT' and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
				or v=='GUILD' and IsInGuild() or v=='WHISPER' and ChatFrameUtil.GetLastTellTarget and ChatFrameUtil.GetLastTellTarget() then
				add(v=='WHISPER' and 'Reply to whisper' or v,v)
			end
		end
		if GetChannelList and edit.SetChannelTarget then
			local channels={GetChannelList()}
			for i=1,#channels,3 do
				local id,title,disabled=CPAPI.Scrub(channels[i],channels[i+1],channels[i+2])
				if type(id)=='number' and type(title)=='string' and not disabled then add(title,id) end
			end
		end
	elseif name=='Recent' or name=='Favorites' then
		local data=name=='Favorites' and C.List('favorites') or db('smartHistory') and C.History() or {}
		for _,v in ipairs(data) do add(v,v) end
	elseif name=='Player names' then
		local seen={}
		local function player(v)
			v=CPAPI.Scrub(v)
			if v and not seen[v] then seen[v]=true;add(v,v) end
		end
		if CPAPI.Scrub(UnitIsPlayer('target')) then player(GetUnitName('target',true)) end
		for i=1,GetNumGroupMembers() do player(GetUnitName((IsInRaid() and 'raid' or 'party')..i,true)) end
		if IsInGuild() and GetGuildRosterInfo then
			for i=1,math.min(GetNumGuildMembers(),400) do player(GetGuildRosterInfo(i)) end
		end
	elseif name=='Bag items' and C_Container then
		local seen={}
		for b=0,NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS do for i=1,C_Container.GetContainerNumSlots(b) do
			local link=CPAPI.Scrub(C_Container.GetContainerItemLink(b,i))
			if link and not seen[link] then seen[link]=true;add(link,link) end
		end end
	elseif name=='Spell links' and C_SpellBook then
		for i=1,C_SpellBook.GetNumSpellBookSkillLines() do
			local line=C_SpellBook.GetSpellBookSkillLineInfo(i)
			if line and not line.shouldHide then for j=1,line.numSpellBookItems do
				local info=C_SpellBook.GetSpellBookItemInfo(line.itemIndexOffset+j,Enum.SpellBookSpellBank.Player)
				if info and info.spellID then add(info.name,C_Spell.GetSpellLink(info.spellID)) end
			end end
		end
	elseif name=='Achievements' and GetLatestCompletedAchievements and GetAchievementLink then
		for _,id in ipairs({GetLatestCompletedAchievements()}) do add(select(2,GetAchievementInfo(id)),GetAchievementLink(id)) end
	end
	return list
end
function env:ChatChoices(edit,text)
	if not active(edit) then self:ClearChatTools();return end
	local pos=edit:GetCursorPosition()
	local head=text:sub(1,pos)
	local first=#(head:match("^(.-)[%w'\128-\255]*$") or head)
	local last=pos+#(text:sub(pos+1):match("^[%w'\128-\255]*") or '')
	local labels,actions={},{}
	local function refresh()
		local value,caret=CPAPI.Scrub(edit:GetText(),edit:GetUTF8CursorPosition())
		if type(value)=='string' and type(caret)=='number' then K:OnTextChanged(value,caret,edit) end
	end
	local function open(name)
		tools,page,rows=name,1,build(name,edit);refresh()
	end
	local function offer(label,fn)
		labels[#labels+1]=label;actions[#labels]=function()
			if active(edit) and CPAPI.Scrub(edit:GetText())==text and edit:GetCursorPosition()==pos then fn() end
		end
	end
	if tools then
		for i=(page-1)*5+1,math.min(page*5,#rows) do
			local label,value=unpack(rows[i])
			offer(label,function()
				local section=tools
				if section=='Chat tools' and value~='Word left' and value~='Word right' and value~='Delete previous word' then return open(value) end
				self:ClearChatTools()
				if section=='Channel' then
					if type(value)=='number' then
						if GetChannelName(value)==value then edit:SetChatType('CHANNEL');edit:SetChannelTarget(value);edit:UpdateHeader() end
					elseif value=='WHISPER' then ChatFrameUtil.ReplyTell()
					else edit:SetChatType(value);edit:UpdateHeader() end
					C.Note('channel selected')
				elseif section=='Chat tools' then
					local start=head:find('%S+%s*$') or 1
					if value=='Word left' then edit:SetCursorPosition(start-1)
					elseif value=='Word right' then edit:SetCursorPosition(pos+#(text:sub(pos+1):match('^%s*%S*') or ''))
					else replace(edit,start-1,pos,'') end
				elseif section=='Player names' then replace(edit,first,last,value)
				else insertSnippet(edit,value) end
				refresh()
			end)
		end
		if page*5<#rows then offer('Next page',function() page=page+1;refresh() end) end
		if page>1 then offer('Previous page',function() page=page-1;refresh() end) end
		offer('Back',function() if tools=='Chat tools' then self:ClearChatTools();refresh() else open('Chat tools') end end)
	else
		if db('smartPredict') and not text:find('|',1,true) and not text:match('^%s*/') then
			for _,v in ipairs(C.Predict(head,CPAPI.Scrub(edit:GetChatType()))) do
				offer(v,function() replace(edit,first,last,v);C.Note(v:find('%s') and 'phrase inserted' or 'prediction inserted') end)
			end
		end
		offer('Chat tools',function() open('Chat tools') end)
	end
	return labels,actions,tools~=nil
end
