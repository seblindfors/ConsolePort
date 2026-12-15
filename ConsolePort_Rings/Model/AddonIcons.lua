-- Minimap buttons are owned by other addons and can change their artwork in place.
local env,db=CPAPI.GetEnv(...)
local visible, mounted={},{}
local timer
local function region(value)
	return type(value)=='table' and value.GetTexture and value or nil
end
local function readIcon(button)
	if not button or button:IsForbidden() then return 134065 end
	if button.journalLogo then return button.journalLogo:GetTexture() end
	local field=button.icon or button.Icon
	local broker=button.dataObject
	if not region(field) and (type(field)=='number' or type(field)=='string') then return field,nil,nil,broker end
	if not region(field) and broker and broker.icon then return broker.icon,nil,nil,broker end
	local normal=button:GetNormalTexture()
	local image=region(field) or normal
	if not image or not image:IsShown() then
		for _,r in ipairs({button:GetRegions()}) do
			if r:IsObjectType('Texture') and r:IsShown() and r:GetDrawLayer()=='ARTWORK'
				and (r:GetAtlas() or r:GetTexture()) then image=r;break end
		end
	end
	if image and image:IsShown() and (image:GetAtlas() or image:GetTexture()) then
		return image:GetTexture(),image:GetAtlas(),image
	end
	return (broker and broker.icon) or (not region(field) and field) or 134065,nil,nil,broker
end

local function batteryArt(icon,parent,button)
	local art=icon.vrBattery
	if not art then
		art={};icon.vrBattery=art
		for i=1,4 do
			local bar=parent:CreateTexture(nil,'OVERLAY')
			bar:SetSize(5,8);bar:SetPoint('CENTER',icon,'CENTER',(i-2.5)*7,5)
			art[i]=bar
		end
		art.label=parent:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
		art.label:SetPoint('TOP',icon,'CENTER',0,-1)
	end
	for i,bar in ipairs(art) do
		if i<=button.batteryCount then bar:SetColorTexture(button.batteryRed,button.batteryGreen,button.batteryBlue,1)
		else bar:SetColorTexture(.28,.28,.28,1) end
		bar:Show()
	end
	art.label:SetText(button.batteryStatus);art.label:Show()
end
local function hideBattery(icon)
	local art=icon.vrBattery
	if art then for _,bar in ipairs(art) do bar:Hide() end;art.label:Hide() end
end
local function paint(state)
	local icon,button=state.icon,state.get(state.name)
	if button and button==ConsolePortBugJournalButton and button.batteryStatus then
		if not state.battery then icon:SetColorTexture(.04,.04,.05,.94) end
		batteryArt(icon,icon:GetParent(),button)
		state.battery=true
		return
	end
	if state.battery then hideBattery(icon);state.battery=nil;state.file=nil;state.atlas=nil end
	local file,atlas,image,broker=readIcon(button)
	if state.file~=file or state.atlas~=atlas then
		if atlas then icon:SetAtlas(atlas,false) else CPAPI.Index(icon).SetTexture(icon,file or 134065) end
		state.file,state.atlas=file,atlas
	end
	if image then
		local a,b,c,d,e,f,g,h=image:GetTexCoord()
		if a~=state.a or b~=state.b or c~=state.c or d~=state.d or e~=state.e or f~=state.f or g~=state.g or h~=state.h then
			icon:SetTexCoord(a,b,c,d,e,f,g,h)
			state.a,state.b,state.c,state.d,state.e,state.f,state.g,state.h=a,b,c,d,e,f,g,h
		end
		local r,g,b,alpha=image:GetVertexColor()
		if r~=state.red or g~=state.green or b~=state.blue or alpha~=state.alpha then
			icon:SetVertexColor(r,g,b,alpha);state.red,state.green,state.blue,state.alpha=r,g,b,alpha
		end
	else
		if state.red then icon:SetVertexColor(unpack(state.tint));state.red=nil end
		local coords=broker and broker.iconCoords or state.coords
		if state.a or coords~=state.fallbackCoords then icon:SetTexCoord(unpack(coords));state.a=nil;state.fallbackCoords=coords end
	end
end
local function visibility(icon,shown)
	local state=mounted[icon]
	if state and shown then
		paint(state)
		if state.name~='ConsolePortBugJournalButton' then visible[icon]=state end
	else visible[icon]=nil end
	if next(visible) and not timer then
		-- Third-party buttons need not publish an icon-change event. Sample only
		-- mounted, visible ring entries and stop when the last one disappears.
		timer=C_Timer.NewTicker(.1,function() for _,entry in pairs(visible) do paint(entry) end end)
	elseif timer and not next(visible) then timer:Cancel();timer=nil end
end
function env.AddonRingIcon(name,get)
	return function(icon,parent)
		if not icon.vrWatchVisibility then
			parent:HookScript('OnShow',function() visibility(icon,true) end)
			parent:HookScript('OnHide',function() visibility(icon,false) end)
			icon.vrWatchVisibility=true
		end
		local state={icon=icon,name=name,get=get,coords={icon:GetTexCoord()},tint={icon:GetVertexColor()}}
		mounted[icon]=state
		-- Mock ring buttons receive data before the preview parent is shown.
		-- Paint the first frame now; only visible buttons need ongoing updates.
		local shown=parent:IsVisible()
		if not shown then paint(state) end
		visibility(icon,shown)
		return function()
			mounted[icon]=nil;visibility(icon,false);hideBattery(icon)
			icon:SetTexCoord(unpack(state.coords));icon:SetVertexColor(unpack(state.tint))
		end
	end
end
db:RegisterCallback('OnJournalIconChanged',function()
	for icon,state in pairs(mounted) do
		if state.name=='ConsolePortBugJournalButton' and icon:IsVisible() then paint(state) end
	end
end)
