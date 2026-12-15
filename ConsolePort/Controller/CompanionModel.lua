-- The scene measures and renders the same actor, in the same coordinate space.
local _,db=...
local Model={}
db.CompanionModel=Model
local fov=math.rad(38)
local function bounds(a,b,c,d,e,f)
	if (type(a)=='table' or type(a)=='userdata') and b then
		a,b,c,d,e,f=a.x,a.y,a.z,b.x,b.y,b.z
	end
	if not (a and b and c and d and e and f and d>=a and e>=b and f>=c) then return end
	local width,depth,height=d-a,e-b,f-c
	local radius=math.sqrt(width*width+depth*depth)*.5
	local extent=math.max(radius,height*.5)
	if not (extent>0 and extent<math.huge) then return end
	return (a+d)*.5,(b+e)*.5,(c+f)*.5,radius,extent,height
end
function Model:Face(yaw)
	self.yaw=yaw
	if self.ready then
		local c,s=math.cos(yaw),math.sin(yaw)
		self.unit:SetPosition(-self.cx*c+self.cy*s,-self.cx*s-self.cy*c,-self.cz)
		self.unit:SetYaw(yaw)
	elseif self.legacy then self.legacy:SetFacing(yaw) end
end
function Model:Animation(id)
	self.animation=id
	if self.ready then self.unit:SetAnimation(id)
	elseif self.legacy then
		local actor=self.legacy
		actor:SetAnimation(id==0 and 0 or actor:HasAnimation(id) and id or 0)
	end
end
function Model:Kit(kit)
	if self.ready then self.unit:SetSpellVisualKit(kit,true)
	elseif self.legacy and self.legacy.ApplySpellVisualKit then self.legacy:ApplySpellVisualKit(kit,true) end
end
function Model:Clear()
	self.widthRatio,self.heightRatio=.75,.75
	self.request=nil; self.ready=nil;self.deadline=nil;self.animation=0
	if self.unit then self.unit:SetOnModelLoadedCallback(nil);self.unit:ClearModel();self.scene:Hide() end
	if self.legacy then self.legacy:Hide();self.legacy:ClearModel() end
end
function Model:Fallback()
	if not self.request then return end
	self.deadline=nil
	if not self.legacy then
		local actor=CreateFrame('PlayerModel',nil,self.frame)
		actor:SetAllPoints();actor:EnableMouse(false)
		actor:SetScript('OnModelLoaded',function()
			if self.ready or not self.request then return end
			if actor.SetPortraitZoom then actor:SetPortraitZoom(0) end
			if actor.SetCamDistanceScale then actor:SetCamDistanceScale(1.25) end
			self:Face(self.yaw);self:Animation(self.animation)
		end)
		self.legacy=actor
	end
	self.legacy:Show();self.legacy:SetDisplayInfo(self.request.display)
end
function Model:Init(frame)
	self.frame=frame;self.yaw=0
	if not ModelSceneActorMixin then return end
	local scene=CreateFrame('ModelScene',nil,frame)
	scene:SetAllPoints();scene:EnableMouse(false);scene:Hide()
	local actor=scene:CreateActor(nil,'ModelSceneActorTemplate')
	if not (actor and actor.SetOnModelLoadedCallback and actor.GetMaxBoundingBox and actor.SetModelByCreatureDisplayID) then return end
	self.scene,self.unit=scene,actor
    if scene.SetLightVisible then
        scene:SetLightVisible(true);scene:SetLightAmbientColor(.68,.68,.68)
        scene:SetLightDiffuseColor(.85,.85,.85);scene:SetLightDirection(-.7,.35,-.6)
    end
	scene:SetCameraFieldOfView(fov);scene:SetCameraOrientationByYawPitchRoll(math.pi,0,0)
end
function Model:Load(pet)
	self:Clear()
	if not pet then return end
	local request={display=pet.display}
	self.request=request
	if not self.unit then self:Fallback();return end
	local actor,scene=self.unit,self.scene
	local function loaded()
		if self.request~=request or self.ready or not actor:IsLoaded() then return end
		local x,y,z,r,extent,height=bounds(actor:GetMaxBoundingBox())
		if not x then x,y,z,r,extent,height=bounds(actor:GetActiveBoundingBox()) end
		if not x then return end
		-- A square viewport, with clearance for the nearest corner at any yaw.
		local distance=r+1.10*extent/math.tan(fov*.5)
		scene:SetCameraNearClip(math.max(.001,(distance-r)*.1))
		scene:SetCameraFarClip(math.max(distance+r+extent+1,100))
		scene:SetCameraPosition(distance,0,0)
		self.cx,self.cy,self.cz=x,y,z
        self.widthRatio,self.heightRatio=r/extent,height/(2*extent)
		self.ready=true;self.deadline=nil
		self:Face(self.yaw);self:Animation(self.animation)
		scene:SetAlpha(1)
		if self.legacy then self.legacy:Hide();self.legacy:ClearModel() end
	end
	scene:SetAlpha(0);scene:Show()
	actor:SetOnModelLoadedCallback(loaded)
	self.deadline=GetTime()+2
	if actor:SetModelByCreatureDisplayID(pet.display)==false then self:Fallback() else loaded() end
end
function Model:CheckLoad(now)
	if self.deadline and now>=self.deadline then
		local cb=self.unit:GetOnModelLoadedCallback()
		if cb then cb() end
		if not self.ready then self:Fallback() end
	end
end
