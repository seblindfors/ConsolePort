local _,db=...
local pad=C_GamePad
if not CPAPI.IsModernVersion or not pad or not pad.GetAllDeviceIDs or not pad.GetDeviceRawState then return end

local primary,secondary
local levels=Enum and Enum.GamePadPowerLevel or {}
local function reading(value)
	if value==nil then return end
	if value==levels.Critical then return 'Crit',1,1,.18,.16 end
	if value==levels.Low then return 'Low',2,1,.55,.12 end
	if value==levels.Medium then return 'Med',3,.85,.85,.18 end
	if value==levels.High then return 'High',4,.25,1,.4 end
	if value==levels.Wired then return 'USB',0,.8,.8,.8 end
end

local function prepare(button)
	button:SetSize(43,27)
	button.back=button:CreateTexture(nil,'BACKGROUND')
	button.back:SetAllPoints()
	button.back:SetColorTexture(.04,.04,.05,.94)
	button.bars={}
	for i=1,4 do
		local bar=button:CreateTexture(nil,'ARTWORK')
		bar:SetSize(7,6);bar:SetPoint('TOPLEFT',3+(i-1)*10,-3)
		button.bars[i]=bar
	end
	button.label=button:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
	button.label:SetPoint('BOTTOM',0,1)
	button.badge=button:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
	button.badge:SetPoint('BOTTOMRIGHT',1,0)
end

local function draw(button,slot,id,raw)
	local value=CPAPI.FeedbackDevices:Power(id)
	local name=raw and raw.name
	if button.drawn and button.deviceID==id and button.power==value and button.deviceName==name then return end
	button.drawn,button.deviceID,button.power,button.deviceName=true,id,value,name
	local text,count,r,g,b=reading(value)
	local player='P'..slot
	button.deviceDescription=id and ('Controller %d: %s (device %d) — %s'):format(slot,name or 'Gamepad',id,text or 'Battery unknown') or 'No controller connected'
	button.batteryStatus,button.batteryCount,button.batteryRed,button.batteryGreen,button.batteryBlue=text,count,r,g,b
	button.journalLogo:SetShown(not text)
	button.back:SetShown(text~=nil)
	button.label:SetShown(text~=nil)
	button.badge:SetShown(id~=nil and not text)
	button.badge:SetText(player)
	if text then button.label:SetText(player..' '..text) end
	for i,bar in ipairs(button.bars) do
		bar:SetShown(text~=nil and value~=levels.Wired)
		if count and i<=count then bar:SetColorTexture(r,g,b,1) else bar:SetColorTexture(.28,.28,.28,1) end
	end
	if GameTooltip:IsOwned(button) then button:GetScript('OnEnter')(button) end
	if slot==1 then db:TriggerEvent('OnJournalIconChanged') end
end

local function refresh()
	if not primary then return end
    local devices=CPAPI.FeedbackDevices
    local byID,ids,first,second=devices.physical,devices.ids,devices.first,devices.second
    draw(primary,1,first,byID[first])
	if second and not secondary then
		secondary=CreateFrame('Button',nil,primary)
		secondary:SetPoint('BOTTOM',primary,'TOP',0,3)
		secondary.journalLogo=secondary:CreateTexture(nil,'ARTWORK')
		secondary.journalLogo:SetSize(27,27);secondary.journalLogo:SetPoint('CENTER')
		secondary.journalLogo:SetTexture(primary.journalLogo:GetTexture())
		secondary:SetHighlightTexture('Interface\\Buttons\\ButtonHilight-Square','ADD')
		for _,script in ipairs({'OnEnter','OnLeave','OnClick'}) do secondary:SetScript(script,primary:GetScript(script)) end
		prepare(secondary)
		primary.partner=secondary
	end
	if secondary then
		secondary:SetShown(second~=nil)
		if second then draw(secondary,2,second,byID[second]) end
	end
	if CPAPI.JournalCheckpoint then
		local two=secondary and secondary:IsShown() or false
		CPAPI.JournalCheckpoint('battery',two==(second~=nil) and 'observed' or 'mismatch',second~=nil,two,primary.batteryCount)
	end
	if primary.dockCount~=#ids then primary.dockCount=#ids;primary.RefreshDock() end
end

db:RegisterCallback('OnFeedbackRoute',refresh)
db:RegisterCallback('OnDataLoaded',function()
	if not Minimap then return end
	primary=CPAPI.GetMinimapButton()
	prepare(primary)
	primary.journalLogo:ClearAllPoints();primary.journalLogo:SetSize(27,27);primary.journalLogo:SetPoint('CENTER')
	primary:SetScript('OnEvent',primary.RefreshDock)
    CPAPI.RegisterFrameForEvents(primary,{'UI_SCALE_CHANGED','DISPLAY_SIZE_CHANGED'})
    refresh()
end)
