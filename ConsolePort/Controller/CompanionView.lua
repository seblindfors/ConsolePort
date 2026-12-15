-- Cosmetic scene owned by the second player. No interactive or secure widgets.
local _, db = ...
local View = {}
db.CompanionView = View
local families = {'Humanoid','Dragon','Flying','Undead','Critter','Magical','Elemental','Beast','Water','Mechanical'}
local colors = {{.6,.5,1},{1,.5,.1},{.7,.9,1},{.65,.32,.8},{.5,1,.45},{.85,.4,1},{1,.58,.2},{1,.45,.22},{.2,.85,1},{.35,.8,1}}
local roles = {'Strike','Burst','Mend','Guard','Ultimate'}
local buttons = {'ps_r_cross','ps_r_square','ps_r_circle','ps_r_triangle','ps_s_r2'}
local roleIcons = {'Ability_MeleeDamage','Spell_Arcane_Blast','Spell_Nature_HealingTouch','Spell_Holy_PowerWordShield','Spell_Arcane_StarFire'}
local anims = {16,17,53,54,53}
local delays = {1,2,4,5,9}
local durations = {.48,.76,.95,1.12,1.45}
local gestures = {69,68,67,96,100}
local function label(parent,template,anchor,relative,point,x,y)
	local text=parent:CreateFontString(nil,'OVERLAY',template)
	text:SetPoint(anchor,relative,point,x,y)
	return text
end
function View:Dock(button)
    self.dockButton=button
    if not self.hud then return end
    self.hud:ClearAllPoints()
    if button then self.hud:SetPoint('BOTTOMRIGHT',button,'TOP',-3,28)
    else self.hud:SetPoint('BOTTOMRIGHT',UIParent,'BOTTOM',182,174) end
end
function View:Create()
	if self.root then return end
	local root=CreateFrame('Frame',nil,UIParent)
	self.root=root
	root:SetAllPoints(); root:SetFrameStrata('LOW'); root:EnableMouse(false)
	local actor=CreateFrame('Frame',nil,root)
    self.actor=actor;actor:SetSize(136,136);actor:EnableMouse(false)
    self.model=db.CompanionModel
    local pose=CreateFrame('Frame',nil,actor)
    pose:SetPoint('TOPLEFT',actor,'TOPLEFT',0,0)
    pose:SetPoint('BOTTOMRIGHT',actor,'BOTTOMRIGHT',0,0)
    pose:EnableMouse(false)
    self.pose=pose
    self.model:Init(pose)
    local hud=CreateFrame('Frame',nil,root)
	self.hud=hud
	hud:SetSize(116,20); hud:SetClampedToScreen(true); self:Dock(self.dockButton)
    self.title=label(hud,'GameFontNormalSmall','BOTTOM',hud,'TOP',0,3)
    local shade=hud:CreateTexture(nil,'BACKGROUND')
    shade:SetPoint('TOPLEFT',self.title,'TOPLEFT',-4,2)
    shade:SetPoint('BOTTOMRIGHT',self.title,'BOTTOMRIGHT',4,-2)
    shade:SetColorTexture(.025,.02,.04,.76)
    self.help=label(hud,'GameFontHighlightSmall','TOP',hud,'BOTTOM',0,-13)
    self.slots={}
	for i=1,5 do
		local slot=CreateFrame('Frame',nil,hud)
		slot:SetSize(20,20); slot:SetPoint('LEFT',hud,'LEFT',(i-1)*24,0)
		slot.icon=slot:CreateTexture(nil,'ARTWORK'); slot.icon:SetAllPoints()
		slot.cd=CreateFrame('Cooldown',nil,slot,'CooldownFrameTemplate');slot.cd:SetAllPoints()
		local glyph=slot:CreateTexture(nil,'OVERLAY')
        glyph:SetSize(12,12);glyph:SetPoint('TOP',slot,'BOTTOM',0,1)
        glyph:SetTexture('Interface\\AddOns\\ConsolePort\\Assets\\Icons\\32\\'..buttons[i])
		self.slots[i]=slot
	end
	db.CompanionMenu:Create(root)
    local overlay=CreateFrame('Frame',nil,root)
    overlay:SetAllPoints();overlay:EnableMouse(false);overlay:SetFrameLevel(actor:GetFrameLevel()+5)
    self.particles={}
	for i=1,12 do
		local p=overlay:CreateTexture(nil,'OVERLAY');p:SetBlendMode('ADD');p:Hide()
		self.particles[i]=p
	end
end
function View:Animate(id)
	if self.requestedAnim==id then return end
    self.requestedAnim=id
	self.model:Animation(id)
end
function View:Select(pet)
    self:Create()
    self.pet=pet;self:ResetEffects()
    self.model:Load(pet)
    if not pet then
        self.actor:Hide()
        self.title:SetText('VR Companion • Waiting for an owned pet model')
        for _,s in ipairs(self.slots) do s:Hide();s.cd:Clear() end
        return
    end
	

    self.actor:Show()
	self.title:SetWidth(0);self.title:SetText(pet.name)
    if self.title:GetStringWidth()>200 then self.title:SetWidth(200) end
	local q=ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[(pet.quality or 2)-1]
	self.title:SetTextColor(q and q.r or 1,q and q.g or .82,q and q.b or .35)
	local suffix=families[pet.family] or 'Magical'
	self.familyIcon='Interface\\PetBattles\\PetIcon-'..suffix
	local ids=C_PetJournal.GetPetAbilityList and C_PetJournal.GetPetAbilityList(pet.species)
	self.effects=db.CompanionEffects:Resolve(pet,ids)
	if CPAPI.JournalReadback then CPAPI.JournalReadback('fxPlan',self.effects,pet.family,pet.species) end
	for i,s in ipairs(self.slots) do
		s:Show()
		local icon
		if i<=2 and ids and ids[i] and C_PetBattles and C_PetBattles.GetAbilityInfoByID then
			local _,name,texture=C_PetBattles.GetAbilityInfoByID(ids[i])
			icon=texture;s.name=name
		elseif i>=3 then
            local effect=self.effects[i];s.name=effect.name;icon=effect.icon
        else s.name=nil end
		s.icon:SetTexture(icon or ('Interface\\Icons\\'..roleIcons[i]));s.ready=0;s.cd:Clear()
	end
end
function View:StopEmote()
    if not self.emote then return end
    self.emote=nil
    self.help:SetText('')
    self.pose:SetPoint('TOPLEFT',self.actor,'TOPLEFT',0,0)
    self.pose:SetPoint('BOTTOMRIGHT',self.actor,'BOTTOMRIGHT',0,0)
end
function View:DrawEmote(now)
    local t=(now-self.emoteStart)/2
    if t>=1 then self:StopEmote();return end
    local phase=t*math.pi
    local envelope=math.min(1,t*8,(1-t)*8)
    local x,y=0,0
    if self.emote==1 then -- Dance, step side to side
        x=13*math.sin(phase*6);y=5*math.abs(math.sin(phase*6))
    elseif self.emote==2 then -- Cheer, two hops
        y=19*math.abs(math.sin(phase*2))
    elseif self.emote==3 then -- Wave, lean and rock
        x=7+5*math.sin(phase*8);y=4
    elseif self.emote==4 then -- Sit, settle and hold
        y=-9
    else -- Sleep, settle lower and breathe
        y=-14+2*math.cos(phase*4)
    end
    local scale=self.actor:GetWidth()/136*envelope
    self.pose:SetPoint('TOPLEFT',self.actor,'TOPLEFT',x*scale,y*scale)
    self.pose:SetPoint('BOTTOMRIGHT',self.actor,'BOTTOMRIGHT',x*scale,y*scale)
end
function View:ResetEffects()
    self:StopEmote()
	self.help:SetText('')
    self.effect=nil;self.animEnd=0;self.lastAnim=nil;self.requestedAnim=nil
	for _,p in ipairs(self.particles) do p:Hide() end
end
function View:Ability(i,now)
	local s=self.slots[i]
	if not self.pet or (s.ready or 0)>now then return end
	self:StopEmote()
	s.ready=now+delays[i];s.cd:SetCooldown(now,delays[i])
	self.help:SetText(s.name or roles[i])
	local effect=self.effects[i]
    local duration=durations[i]
    if effect then duration=duration*(.91+.12*(self.model.heightRatio or .75)+.025*effect.variant) end
    self:Animate(effect and effect.animation or anims[i]);self.animEnd=now+duration;self.effect=now;self.duration=duration;self.effectRole=i
    if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('companionFX','animation requested',i,self.effectRole,duration) end
    
    local c=effect and effect.style or colors[self.pet.family] or colors[6]
    for j,p in ipairs(self.particles) do
        p:SetTexture(j==1 and (s.icon:GetTexture() or self.familyIcon) or j%3==0 and self.familyIcon or 'Interface\\Cooldown\\star4')
        p:SetBlendMode(j==1 and 'BLEND' or 'ADD')
        p:SetVertexColor(c[1],c[2],c[3])
        p:Show()
    end
    self:DrawEffects(now)
end
function View:DrawEffects(now)
    if self.emote then self:DrawEmote(now) end
    if not self.effect then return end
    local t=(now-self.effect)/self.duration
    if t>=1 then
        self.effect=nil
        for _,p in ipairs(self.particles) do p:Hide() end
        if CPAPI.JournalReadback then CPAPI.JournalReadback('effectEnd',self.particles,self.effectRole) end
        if CPAPI.JournalCheckpoint then
            local particle=self.particles[1]
            local still=particle and particle.IsShown and particle:IsShown()
            CPAPI.JournalCheckpoint('companionFX',still and 'incomplete' or 'animation expired',self.effectRole,still)
        end
        self.help:SetText('');return
    end
    local role=self.effectRole
    local scale=self.actor:GetWidth()
    local heading=self.model.yaw or 0
    local c,s=math.cos(heading),math.sin(heading)
    for i,p in ipairs(self.particles) do
        local a=i*math.pi/6
        local x,y
        if role==1 then x,y=t*(.52+i*.035),math.sin(a)*.085
        elseif role==2 then x,y=t*.93*math.cos((i-6)*.095),t*.93*math.sin((i-6)*.095)
        else
            x,y=db.CompanionEffects:Position(self.effects[role],role,i,t)
            x=x*(.70+.35*(self.model.widthRatio or .75))
            y=y*(.70+.35*(self.model.heightRatio or .75))
        end
        if role<=2 then x,y=x*c-y*s,x*s+y*c end
        if i==1 and role>=3 then x,y=0,t*.2 end
        local width=scale*(i==1 and .22 or role==5 and .18 or .115)*(1-.32*t)
        p:SetSize(width,width);p:SetAlpha(math.min(1,(1-t)*3))
        p:ClearAllPoints();p:SetPoint('CENTER',self.actor,'CENTER',x*scale,y*scale)
    end
end
function View:Emote(index,now)
	if not self.pet or not gestures[index] then return end
    self:ResetEffects()
    self.emote=index;self.emoteStart=now
    self:Animate(gestures[index]);self.animEnd=now+2
    self.help:SetText(db.CompanionMenu.emotes[index]:GetText())
end
function View:Celebrate(now)
	if not self.pet then return end
	self:Emote(2,now)
	-- Blizzard PerksProgramModel uses this one-shot celebration visual kit.
	self.model:Kit(173390)
end
