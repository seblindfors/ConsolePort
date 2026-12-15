-- Static interior pages for Forever. The native map owns geography and its viewport throughout.
if not CPAPI.IsCamelotVersion then return end
local _,env=...
local pages=env.InteriorPages
local function note(k,...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(k,...) end
end
local function public(v)
 if not issecretvalue or not issecretvalue(v) then return v end
end
local function inside()
 if not GetInstanceInfo then return end
 local _,kind,_,_,_,_,_,id,_,wing=GetInstanceInfo()
 kind=public(kind)
 if kind=='party' or kind=='raid' then return public(id),public(wing) end
end
local wingStart={[229]={[31]=1,[43]=7},[429]={[33]=5,[35]=2,[37]=1}}
local function location(id,wing)
 local rooms=pages[id].rooms
 if rooms then
  local index=rooms[public(GetSubZoneText())] or rooms[public(GetMinimapZoneText())]
  if index then return index,'room' end
  if wingStart[id] and wingStart[id][wing] then return wingStart[id][wing],'wing' end
 end
 return nil,'overview'
end

function env.CreateInteriorView(map,canvas)
 if not pages or not canvas then
  note('interiorInit','incomplete','missing catalogue or canvas')
  return
 end
 local view,body,title,picker,status
 local regions={}
 local bosses=env.CreateInteriorBosses and env.CreateInteriorBosses()
 if not bosses then note('bossRegistration','incomplete','missing map provider') end
 local used,revision=0,0
 local session,here,skip,loading,suspended
 local function valid()
  return session and view and view:IsVisible() and not InCombatLockdown()
 end
 local function release()
  view:SetScript('OnUpdate',nil)
  if bosses then bosses:Clear() end
  for i=1,used do
   local t=regions[i]
   t:Hide()
   t:SetTexture(nil)
  end
  used=0
 end
 local function clear()
  revision=revision+1
  if view then
   view:Hide()
   if picker:IsMenuOpen() then picker:SetMenuOpen(false) end
   env.InteriorFocus=nil
   if env.MapLevels then env.MapLevels:Interior() end
   release()
  end
 end
 local function focus(target,stage)
  local cursor=env.Cursor
  if cursor and cursor:IsShown() and not InCombatLockdown() then
   if target and target:IsVisible() then cursor:SetCurrentNodeIfActive(target,true)
   else cursor:Refresh() end
   local actual=cursor:GetCurrentNode()
   local visible=actual and not actual:IsForbidden() and actual:IsVisible()
   note('interiorFocus',target and (visible and actual==target and 'observed' or 'mismatch')
    or visible and 'focus visible' or 'unverified',stage,visible and 'visible' or 'missing')
  end
 end
 local function close(restore)
  local old=session
  session=nil
  clear()
  if not old then return end
  if not restore then
   -- Entry/exit and explicit map changes can retire a focused surface while
   -- the World Map itself stays open. Do not retain its scroll or click owner.
   if not loading and map:IsVisible() and not InCombatLockdown() then
    local token=revision
    RunNextFrame(function()
     if token~=revision or not map:IsVisible() or InCombatLockdown() then return end
     local node=env.Cursor and env.Cursor:GetCurrentNode()
     if node==view or node==picker or bosses and bosses:Owns(node) then focus(nil,'exit') end
    end)
   end
   return
  end
  skip=true
  local token=revision
  RunNextFrame(function()
   if revision~=token or not map:IsVisible() or InCombatLockdown() then return end
   local same=map:GetMapID()==old.mapID
   local match=same and math.abs(canvas:GetCanvasScale()-old.scale)<.001
   if match and old.x and old.y then
    match=math.abs((canvas:GetCurrentScrollX() or -1)-old.x)<.001
      and math.abs((canvas:GetCurrentScrollY() or -1)-old.y)<.001
   end
   note('interiorReturn',match and 'viewport observed' or 'mismatch',old.mapID,map:GetMapID(),old.id)
   local node=old.node
   if node and (not same or node:IsForbidden() or (old.poi and node.poiInfo~=old.poi)
    or (not old.poi and node.site~=old.site)) then node=nil end
   focus(node,'back')
  end)
 end

 -- One texture region per visible piece. Never turn on automatic tiling:
 -- it can rewrite the four UV corners during the engine's next layout pass.
 local function pieces(page,fn)
  if page.plate then
   if #page.plate~=12 then return false end
   for i,file in ipairs(page.plate) do
    local x,y=(i-1)%4*256,math.floor((i-1)/4)*256
    local w,h=math.min(256,1002-x),math.min(256,668-y)
    fn(i,file,x,y,w,h,0,0,0,0,h/256,w/256,0,w/256,h/256)
   end
  elseif page.drawing then
   fn(1,'Interface\\AddOns\\ConsolePort_Cursor\\Assets\\Forever\\'..page.drawing..'.blp',0,0,1002,668,0,0,0,0,.667,1,0,1,.667)
  else
   local a=page.minimap or page.rooms
   if not a or #a==0 or #a%14~=0 then return false end
   for i=1,#a,14 do
    fn(1+(i-1)/14,a[i],a[i+1],a[i+2],a[i+3],a[i+4],a[i+13],unpack(a,i+5,i+12))
   end
  end
  return true
 end
 local function fault(k,phase,i,file)
  if session.fault then return end
  session.fault=k
  note(k,phase,session.id..'/'..session.page,i,file)
 end
 local function tile(i,file,x,y,w,h,layer,...)
  if session.fault then return end
  local t=regions[i]
  if not t then
   t=body:CreateTexture(nil,'ARTWORK')
   regions[i]=t
   t:SetHorizTile(false)
   t:SetVertTile(false)
   t:SetSnapToPixelGrid(false)
   t:SetTexelSnappingBias(0)
  end
  used=i
  if t:SetTexture(file,'CLAMPTOBLACKADDITIVE','CLAMPTOBLACKADDITIVE','TRILINEAR')==false then
   return fault('interiorAssignment','rejected',i,file)
  end
  t:SetTexCoord(...)
  t:SetDrawLayer('ARTWORK',layer)
  t:ClearAllPoints()
  t:SetPoint('TOPLEFT',body,'TOPLEFT',x,-y)
  t:SetSize(w,h)
  t:Show()
 end
 local function near(x,y)
  return x and math.abs(x-y)<.00025
 end
 local function inspect(i,file,x,y,w,h,layer,a,b,c,d,e,f,g,j)
  if session.fault then return end
  local t=regions[i]
  if t and t:GetTexture() and not t:IsObjectLoaded() then
   if not session.waiting then session.waiting=file end
   return
  end
  if not t or not t:GetTexture() then return fault('interiorMissing','incomplete',i,file) end
  if type(file)=='number' and t:GetTextureFileID()~=file then
   return fault('interiorAssociation','mismatch',file,t:GetTextureFileID())
  end
  local A,B,C,D,E,F,G,J=t:GetTexCoord()
  local point,parent,corner,left,top=t:GetPoint(1)
  local draw,sub=t:GetDrawLayer()
  if t:GetHorizTile() or t:GetVertTile() or not (near(A,a) and near(B,b) and near(C,c) and near(D,d)
    and near(E,e) and near(F,f) and near(G,g) and near(J,j)) or draw~='ARTWORK' or sub~=layer
    or point~='TOPLEFT' or parent~=body or corner~='TOPLEFT' or math.abs(left-x)>.05 or math.abs(top+y)>.05
    or math.abs(t:GetWidth()-w)>.05 or math.abs(t:GetHeight()-h)>.05 then
   return fault('interiorAssembly','mismatch',i,file)
  end
  if t:IsShown() then session.ready=session.ready+1
  elseif not session.waiting then session.waiting=file end
 end
 local function readPage(attempt)
  if not valid() then return end
  local s=session
  local page=pages[s.id][s.page]
  local selection=s.node and s.site[5] or inside()
  if selection~=s.id or s.selected~=page then
   fault('interiorSelection','mismatch',selection,s.page)
  end
  s.ready,s.waiting=0,nil
  if not s.fault then pieces(page,inspect) end
  local ok=not s.fault and used>0 and s.ready==used
  body:SetAlpha(ok and 1 or 0)
  if bosses then
   if ok then bosses:Show(view,body,focus,s) else bosses:Clear() end
  end
  if ok then
   status:SetText('')
  elseif s.fault then
   status:SetText('Map artwork unavailable')
  else
   status:SetText(LOADING or 'Loading…')
  end
  -- IsObjectLoaded and region geometry are observable. The pixels are not.
  note('interiorArt',ok and 'geometry observed' or s.fault and 'incomplete' or 'unverified',used,s.ready,s.id)
  note('interiorFloor',s.fault and 'incomplete' or 'unverified',s.id,s.page,s.fault or s.reason)
  if ok or s.fault then return end
  if attempt and attempt<3 then
   local token=revision
   local function nextCheck() if token==revision then readPage(attempt+1) end end
   if attempt==0 then RunNextFrame(nextCheck) else C_Timer.After(attempt==1 and .25 or 1.5,nextCheck) end
  elseif attempt then
   note('interiorDecode','incomplete',s.id..'/'..s.page,s.waiting,'load unresolved')
   status:SetText('Map artwork unavailable')
  end
 end
 local function layout()
  if not valid() then return end
  local w,h=canvas:GetWidth(),canvas:GetHeight()
  if w<=0 or h<=0 then return end
  local s=session
  view.controls:SetScale(math.min(1,w/550,h/340))
  local factor=math.min(w/1002,h/668)*s.zoom
  local dx,dy=math.max(0,(1002-w/factor)/2),math.max(0,(668-h/factor)/2)
  s.xoff,s.yoff=Clamp(s.xoff,-dx,dx),Clamp(s.yoff,-dy,dy)
  body:ClearAllPoints()
  body:SetScale(factor)
  if bosses then bosses:Scale(s.zoom) end
  body:SetPoint('CENTER',view,'CENTER',-s.xoff,s.yoff)
  return factor
 end
 local function move(dx,dy,scale)
  if not valid() then return end
  local s=session
  if s.waiting and not s.fault then readPage() end
  if scale~=1 and bosses and env.Cursor and bosses:Owns(env.Cursor:GetCurrentNode()) then
   focus(view,'zoom')
  end
  s.zoom=Clamp(s.zoom*scale,1,6)
  s.xoff=s.xoff+dx
  s.yoff=s.yoff+dy
  local factor=layout()
  if not factor then return end
  local _,_,_,x,y=body:GetPoint(1)
  local match=x and math.abs(x+s.xoff)<.05 and math.abs(y-s.yoff)<.05 and near(body:GetScale(),factor)
  if not match or not s.moved then
   note('interiorNavigation',match and 'transform observed' or 'mismatch',s.id,s.page,s.zoom)
   s.moved=true
  end
 end
 local function render()
  local s=session
  local list=pages[s.id]
  local page=list[s.page]
  revision=revision+1
  local token=revision
  release()
  view:Show()
  env.InteriorFocus=view
  s.selected,s.fault,s.moved=page,nil,nil
  s.zoom,s.xoff,s.yoff=1,0,0
  picker:SetShown(#list>1)
  if #list>1 then
   picker:OverrideText(list.name..'  ·  '..s.page..'/'..#list..'  '..page.name)
  end
  title:SetText(#list==1 and list.name or '')
  if env.MapLevels then env.MapLevels:Interior(view.controls,#list==1 and title or picker,s.id,s.page) end
  status:SetText(LOADING or 'Loading…')
  body:SetAlpha(0)
  layout()
  note('interiorSelection','requested',s.id,s.page,s.reason)
  note('interiorFormat',page.clientOnly and 'client decode required' or 'BLP2 expected',s.id,s.page,
   page.plate and 'plate' or page.drawing and 'drawing' or 'minimap')
  if not pieces(page,tile) then fault('interiorFormat','rejected',s.page,'invalid layout') end
  RunNextFrame(function()
   if token~=revision or not valid() then return end
   if not layout() then note('interiorViewport','incomplete',s.id,s.page) end
   readPage(0)
   if s.initial then
    s.initial=nil
    focus(view,s.reason=='manual' and 'floor' or 'open')
   end
  end)
 end
 local function choose(n)
  if not valid() then return end
  local s=session
  if not pages[s.id][n] then note('interiorSelection','rejected',s.id,n,'missing floor');return end
  s.page,s.manual,s.reason=n,true,'manual'
  s.initial=true
  render()
 end
 local function back()
  if not valid() then return end
  if picker:IsMenuOpen() then picker:SetMenuOpen(false)
  else close(true) end
 end
 local function menu()
  if not valid() or not picker:IsShown() or picker:IsMenuOpen() then return end
  picker:SetMenuOpen(true)
  if not picker:IsMenuOpen() then note('interiorMenu','incomplete',session.id,session.page) end
 end
 local function direction(node,key)
  if not valid() or picker:IsMenuOpen() then return end
  if node==picker then
   if key=='DOWN' then focus(view,'map')
   elseif key=='LEFT' or key=='RIGHT' then
    local n=#pages[session.id]
    choose((session.page-1+(key=='LEFT' and -1 or 1))%n+1)
   else return end
   return true
  end
  local s=session
  if bosses then
   if bosses:Navigate(node,key,s) then return true end
   if bosses:Owns(node) then node=view end
  end
  if node~=view then return end
  if key=='UP' and s.zoom==1 and picker:IsShown() then focus(picker,'floors');return true end
  local dx=key=='LEFT' and -1 or key=='RIGHT' and 1 or 0
  local dy=key=='UP' and -1 or key=='DOWN' and 1 or 0
  if dx==0 and dy==0 then return end
  move(dx*120/s.zoom,dy*80/s.zoom,1)
  return true
 end
 local function wheel(_,d)
  if valid() and d~=0 then move(0,0,d>0 and 1.25 or .8) end
 end
 local function dragging()
  if not valid() then return end
  local x,y=GetCursorPosition()
  local s=session
  local scale=body:GetEffectiveScale()
  if scale>0 and s.dragX and (s.dragX~=x or s.dragY~=y) then
   move((s.dragX-x)/scale,(y-s.dragY)/scale,1)
  end
  s.dragX,s.dragY=x,y
 end
 local function create()
  view=CreateFrame('Button',nil,canvas)
  view:SetAllPoints(canvas)
  view:SetFrameLevel(math.max(canvas:GetFrameLevel()+60,map:GetCanvas():GetFrameLevel()+60))
  view:EnableMouse(true)
  view:EnableMouseWheel(true)
  view:RegisterForClicks('LeftButtonUp','RightButtonUp')
  view:RegisterForDrag('LeftButton')
  view:SetScript('OnMouseWheel',wheel)
  view:SetScript('OnDragStart',function()
   if not valid() or session.zoom<=1 then return end
   session.dragX,session.dragY=GetCursorPosition()
   view:SetScript('OnUpdate',dragging)
  end)
  view:SetScript('OnDragStop',function() view:SetScript('OnUpdate',nil) end)
  view:SetScript('OnClick',function(_,key)
   if not valid() then return end
   if key=='RightButton' and session.zoom==1 then back()
   else wheel(nil,key=='RightButton' and -1 or 1) end
  end)
  view.OnCancelClick=back
  view.OnSpecialClick=menu
  view.NavigateInterior=direction
  local background=view:CreateTexture(nil,'BACKGROUND')
  background:SetAllPoints(view)
  background:SetColorTexture(.045,.037,.03,1)
  local clip=CreateFrame('Frame',nil,view)
  clip:SetAllPoints(view)
  clip:SetClipsChildren(true)
  body=CreateFrame('Frame',nil,clip)
  body:SetSize(1002,668)
  local controls=CreateFrame('Frame',nil,view)
  controls:SetAllPoints(view)
  controls:SetFrameLevel(body:GetFrameLevel()+2)
  view.controls=controls
  -- Same dropdown, anchor, radio rows and menu ownership as WorldMapMixin.
  -- These pages have no native UiMap ID, so never call SetMapID for a floor.
  picker=CreateFrame('DropdownButton',nil,controls,'WorldMapFloorNavigationFrameTemplate')
  picker:SetPoint('TOPLEFT',controls,'TOPLEFT',2,0)
  picker:SetWidth(390)
  picker.OnCancelClick=back
  view.FloorPicker=picker
  picker:SetupMenu(function(_,root)
   if not valid() then return end
   local s=session
   root:SetTag('MENU_WORLD_MAP_FLOOR_NAV')
   local function selected(i) return session==s and s.page==i end
   local function selectFloor(i) if session==s then choose(i) end end
   for i,page in ipairs(pages[s.id]) do
    root:CreateRadio(i..'  '..page.name,selected,selectFloor,i)
   end
  end)
  picker:RegisterCallback(DropdownButtonMixin.Event.OnMenuClose,function()
   if not valid() or session.initial then return end
   local token=revision
   RunNextFrame(function()
    if token==revision and valid() and not picker:IsMenuOpen() then focus(view,'floor') end
   end)
  end,view)
  title=controls:CreateFontString(nil,'OVERLAY','GameFontNormalLarge')
  title:SetPoint('TOPLEFT',controls,'TOPLEFT',10,-8)
  status=controls:CreateFontString(nil,'OVERLAY','GameFontNormal')
  status:SetPoint('CENTER',controls,'CENTER',0,0)
 end
 local function open(id,n,reason,b,nativeSite)
  if not pages[id] or not pages[id][n] then
   note('interiorSelection','incomplete',id,n,reason)
   return
  end
  if not view then create() end
  session={id=id,page=n,reason=reason,initial=true,node=b,site=nativeSite or b and b.site,poi=nativeSite and b.poiInfo,
   mapID=map:GetMapID(),scale=canvas:GetCanvasScale(),x=canvas:GetCurrentScrollX(),y=canvas:GetCurrentScrollY()}
  -- This build has no interior UiMap or corresponding player-coordinate transform.
  -- Never plot the outdoor unit vector on a floor plan.
  note('interiorPosition','unsupported',id,'no interior UiMap')
  render()
 end
 local api={}
 function api:Entrance(b,nativeSite)
  local site=nativeSite or b.site
  if not b:IsVisible() or not site or InCombatLockdown() or loading or session then return end
  local id,n=site[5],site[6]
  note('interiorEntrance','selected',map:GetMapID(),id,n)
  if not pages[id] then note('interiorSelection','incomplete',id,n,'missing pages');return end
  if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
  here=inside()
  open(id,n,'entrance',b,nativeSite)
 end
 function api:Sync(event,...)
  if bosses then
   if event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_LEAVING_WORLD' or event=='ZONE_CHANGED_NEW_AREA' then bosses:Event(event)
   elseif event=='BOSS_KILL' or event=='ENCOUNTER_END' or event=='UPDATE_INSTANCE_INFO' then
    bosses:Event(event,...)
    return
   end
  end
  if event=='PLAYER_LEAVING_WORLD' then
   loading=true
   close(false)
   return
  elseif event=='PLAYER_ENTERING_WORLD' then
   loading,here,skip=nil,nil,nil
   close(false)
  end
  if not map:IsVisible() then
   if session then close(false) end
   here,skip,suspended=nil,nil,nil
   return
  end
  if loading then return end
  if InCombatLockdown() then
   if session and not suspended then suspended=true;clear() end
   return
  end
  local id,wing=inside()
  if here~=id then
   if session then
    local old=session.id
    close(false)
    note('interiorExit','view removed',old,id,map:GetMapID())
   end
   here,skip=id,nil
  end
  if session and session.mapID~=map:GetMapID() then
   -- Explicit navigation in the native map always wins.
   close(false)
   skip=true
  end
  if not session and id and not skip then
   if pages[id] then
    local n,reason=location(id,wing)
    open(id,n or 1,reason)
   else
    note('interiorSelection','unsupported instance',id)
    skip=true
   end
  elseif session then
   local s=session
   local resume=suspended
   if not s.node and not s.manual and id and not picker:IsMenuOpen() then
    local n,reason=location(id,wing)
    if n and n~=s.page and (reason=='room' or s.reason=='overview') then
     s.page,s.reason=n,reason
     resume=true
    end
   end
   if resume then
    if suspended then s.initial=true end
    render()
   elseif event=='resize' then
    layout()
    if s.waiting then readPage() end
   elseif event=='MAP_EXPLORATION_UPDATED' then readPage() end
  end
  suspended=nil
 end
 note('interiorInit','registered','Forever')
 return api
end
