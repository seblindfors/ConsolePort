local _,db=...
local Menu={}
db.CompanionMenu=Menu
local path='Interface\\AddOns\\ConsolePort\\Assets\\Icons\\32\\'
local function texture(panel,size,x,y,layer)
	local t=panel:CreateTexture(nil,layer or 'ARTWORK')
	t:SetSize(size,size);t:SetPoint('TOPLEFT',panel,'TOPLEFT',x,y)
	return t
end
local function text(panel,font,x,y,width)
	local t=panel:CreateFontString(nil,'OVERLAY',font)
	t:SetPoint('TOPLEFT',panel,'TOPLEFT',x,y);t:SetWidth(width);t:SetJustifyH('LEFT')
	return t
end
local function glyph(key) return '|T'..path..key..':14:14|t' end
local arrows=glyph('all_l_left')..glyph('all_l_right')
local hints=glyph('ps_r_cross')..' Select   '..glyph('ps_r_circle')..' Back'
local family={'Humanoid','Dragonkin','Flying','Undead','Critter','Magic','Elemental','Beast','Aquatic','Mechanical'}
local emotes={'Dance','Cheer','Wave','Sit','Sleep'}
function Menu:Create(parent)
	local p=CreateFrame('Frame',nil,parent)
	p:EnableMouse(false);p:SetClampedToScreen(true)
	self.panel=p
	local bg=p:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints();bg:SetColorTexture(.035,.025,.055,.93)
	self.preview=texture(p,30,7,-7)
	self.title=text(p,'GameFontNormal',45,-6,220)
	self.detail=text(p,'GameFontHighlightSmall',45,-24,220)
	self.help=text(p,'GameFontHighlightSmall',8,-48,257)
	self.rows={}
	for i=1,18 do
		local x=8+((i-1)%6)*40;local y=-50-math.floor((i-1)/6)*31
		local border=CreateFrame('Frame',nil,p)
        border:SetSize(29,29);border:SetPoint('TOPLEFT',p,'TOPLEFT',x,y);border:EnableMouse(false)
        for _,edge in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
            local line=border:CreateTexture(nil,'OVERLAY')
            line:SetPoint(edge,border,edge)
            local horizontal=edge=='TOP' or edge=='BOTTOM'
            line:SetSize(horizontal and 29 or 2,horizontal and 2 or 29)
            line:SetColorTexture(1,.8,.18,1)
        end
		local icon=texture(p,25,x+2,y-2)
		self.rows[i]={icon=icon,border=border}
	end
	self.emotes={}
	for i,name in ipairs(emotes) do
		local a=(i-1)*math.pi*2/5
		local t=p:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
		t:SetPoint('CENTER',p,'CENTER',math.sin(a)*80,math.cos(a)*29+5);t:SetText(name)
		self.emotes[i]=t
	end
	p:Hide()
end
-- Called only on menu entry and while it is visible. Reanchor only if geometry changes.
function Menu:Place()
	local p=self.panel
	local chat=ChatFrame1
	local x,y=12,36
	local w,h=UIParent:GetWidth(),UIParent:GetHeight()
	if chat and chat:IsVisible() then
		local k=chat:GetEffectiveScale()/UIParent:GetEffectiveScale()
		local left,top=chat:GetLeft(),chat:GetTop()
		if left and top then
			x,y=left*k,top*k+8
			if y+p:GetHeight()>h-4 then
				local right=chat:GetRight()*k+8
				if right+p:GetWidth()<w then x,y=right,h-p:GetHeight()-6
				else x,y=left*k-p:GetWidth()-8,h-p:GetHeight()-6 end
			end
		end
	end
	x=math.max(4,math.min(x,w-p:GetWidth()-4));y=math.max(4,math.min(y,h-p:GetHeight()-4))
	local hud=db.CompanionView.hud
    if hud and hud.GetRect then
        local hx,hy,hw,hh=hud:GetRect()
        if hx and x<hx+hw+8 and x+p:GetWidth()>hx-8 and y<hy+hh+28 and y+p:GetHeight()>hy-16 then
            if hx-p:GetWidth()-8>=4 then x=hx-p:GetWidth()-8
            else y=math.min(h-p:GetHeight()-4,hy+hh+28) end
        end
    end
    if self.x~=x or self.y~=y then
		self.x,self.y=x,y;p:ClearAllPoints();p:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',x,y)
	end
end
function Menu:Show(mode,choice,list,index,follow)
	local p=self.panel
	p:SetShown(mode~=nil)
	if not mode then return end
	local grid=mode=='collection'
	local ring=mode=='emote'
	p:SetSize(264,grid and 181 or ring and 111 or 83)
	self:Place()
	local pet=list[index]
	self.preview:SetShown(not ring and pet~=nil)
	self.title:SetShown(not ring);self.detail:SetShown(not ring)
	if not ring then
		if pet then self.preview:SetTexture(pet.icon or 134400) end
		self.title:SetText(glyph('all_l_left')..' '..(pet and pet.name or 'No owned pets')..' '..glyph('all_l_right'))
		self.detail:SetText(pet and (_G['BATTLE_PET_NAME_'..pet.family] or family[pet.family] or '') or '')
	end
	local page=math.floor((index-1)/18)
	for i,row in ipairs(self.rows) do
		local n=page*18+i
		row.icon:SetShown(grid and list[n]~=nil);row.border:SetShown(grid and n==index and list[n]~=nil)
		if grid and list[n] then row.icon:SetTexture(list[n].icon or 134400) end
	end
	for i,t in ipairs(self.emotes) do
		t:SetShown(ring)
		if i==choice then t:SetTextColor(1,.8,.15) else t:SetTextColor(.85,.85,.85) end
	end
	local help=self.help
	help:ClearAllPoints();help:SetPoint('BOTTOMLEFT',p,'BOTTOMLEFT',8,5)
	if ring then help:SetText(glyph('ps_r_cross')..' Play    '..glyph('ps_r_circle')..' Close')
	elseif grid then help:SetText(hints..'    '..glyph('ps_s_l1')..glyph('ps_s_r1')..' Page '..(page+1)..'/'..math.max(1,math.ceil(#list/18)))
	else help:SetText(hints..'    '..glyph('ps_r_triangle')..' Collection\n'..glyph('ps_r_square')..' Follow '..(follow and 'on' or 'off')) end
end
