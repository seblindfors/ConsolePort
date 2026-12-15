-- Forever 1.60.1.71346. Recommended levels and known entry minimums.
-- UiMap for geography, instance ID and ordered interior pages for dungeons.
-- Each recommendation holds low, high, optional entry minimum and wing label.
if not CPAPI.IsCamelotVersion then return end
local _,env=...
local zones={
 [1411]={1,10}, -- Durotar
 [1412]={1,10}, -- Mulgore
 [1413]={10,25}, -- The Barrens
 [1416]={30,40}, -- Alterac Mountains
 [1417]={30,40}, -- Arathi Highlands
 [1418]={35,45}, -- Badlands
 [1419]={45,55}, -- Blasted Lands
 [1420]={1,10}, -- Tirisfal Glades
 [1421]={10,20}, -- Silverpine Forest
 [1422]={51,58}, -- Western Plaguelands
 [1423]={53,60}, -- Eastern Plaguelands
 [1424]={20,30}, -- Hillsbrad Foothills
 [1425]={40,50}, -- The Hinterlands
 [1426]={1,10}, -- Dun Morogh
 [1427]={43,50}, -- Searing Gorge
 [1428]={50,58}, -- Burning Steppes
 [1429]={1,10}, -- Elwynn Forest
 [1430]={55,60}, -- Deadwind Pass
 [1431]={18,30}, -- Duskwood
 [1432]={10,20}, -- Loch Modan
 [1433]={15,25}, -- Redridge Mountains
 [1434]={30,45}, -- Stranglethorn Vale
 [1435]={35,45}, -- Swamp of Sorrows
 [1436]={10,20}, -- Westfall
 [1437]={20,30}, -- Wetlands
 [1438]={1,10}, -- Teldrassil
 [1439]={10,20}, -- Darkshore
 [1440]={18,30}, -- Ashenvale
 [1441]={25,35}, -- Thousand Needles
 [1442]={15,27}, -- Stonetalon Mountains
 [1443]={30,40}, -- Desolace
 [1444]={40,50}, -- Feralas
 [1445]={35,45}, -- Dustwallow Marsh
 [1446]={40,50}, -- Tanaris
 [1447]={45,55}, -- Azshara
 [1448]={48,55}, -- Felwood
 [1449]={48,55}, -- Un'Goro Crater
 [1450]={55,60}, -- Moonglade
 [1451]={55,60}, -- Silithus
 [1452]={53,60}, -- Winterspring
 [2482]={55,60}, -- Mount Hyjal
 [2521]={1,12}, -- Zephras Isle
 [2548]={36,44}, -- Riverglades
 [2652]={38,45}, -- Shen'dralas
}
local instances={
 [33]={20,30,11}, -- Shadowfang Keep
 [34]={24,32,15}, -- Stormwind Stockade
 [36]={17,26,10}, -- Deadmines
 [43]={15,24,10}, -- Wailing Caverns
 [47]={29,38,25}, -- Razorfen Kraul
 [48]={24,32,15}, -- Blackfathom Deeps
 [70]={41,51,30}, -- Uldaman
 [90]={29,38,19}, -- Gnomeregan
 [109]={50,60,45}, -- Sunken Temple
 [129]={37,46,35}, -- Razorfen Downs
 [189]={[1]={30,38,20},[2]={33,41,20},[3]={36,44,20},[4]={38,46,20}}, -- Scarlet Monastery
 [209]={44,54,39}, -- Zul'Farrak
 [229]={[1]={55,60,48,"Lower"},[7]={59,60,48,"Upper"}}, -- Blackrock Spire
 [230]={52,60,42}, -- Blackrock Depths
 [249]={60,60}, -- Onyxia's Lair
 [289]={58,60,33}, -- Scholomance
 [329]={58,60,37}, -- Stratholme
 [349]={46,55,25}, -- Maraudon
 [389]={13,18,10}, -- Ragefire Chasm
 [429]={[1]={56,60,31},[2]={56,60,31},[5]={54,60,31}}, -- Dire Maul
 [2959]={28,33}, -- City of Dalaran
 [2970]={35,40}, -- The Drowned City
 [2974]={55,60}, -- Blackmaw Hold
 [2981]={60,60}, -- Hyjal Summit
 [2994]={48,53}, -- Alcaz Prison
 [2998]={26,33}, -- Excavation Site: Wetlands
 [2999]={15,20}, -- Ruins of Lordaeron
 [3001]={58,60}, -- The Shaper's Terrace
 [3039]={40,45}, -- Krol'dok Stronghold
 [3052]={60,60}, -- The Barrow Deeps
 [3065]={13,18}, -- The Hall of Thanes
}
local api={}
env.MapLevels=api
local map,level
local area,room={},{}
local function note(...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local function number(v)
 return not (issecretvalue and issecretvalue(v)) and type(v)=='number' and v>=1 and v<=60 and v%1==0
end
local function prepare(r)
 if type(r)~='table' or not number(r[1]) or not number(r[2]) or r[1]>r[2]
  or r[3] and (not number(r[3]) or r[3]>r[1]) then return false end
 local range=r[1]==r[2] and tostring(r[1]) or r[1]..'–'..r[2]
 r.text=(LEVEL or 'Level')..' '..range
 if r[3] then r.minimum='Minimum entry level '..r[3] end
 if r[4] then r.wing=r[4]..' · '..r.text end
 return true
end
local function pageRow(id,n)
 local list=env.InteriorPages and env.InteriorPages[id]
 local r=instances[id]
 if not (list and list[n] and r) then return end
 if id==189 then return r[n] end
 if id==229 then return r[n>=7 and 7 or 1] end
 if id==429 then return r[n>=5 and 5 or n>=2 and 2 or 1] end
 return r
end
-- Use the same comparison and palette as AreaLabelFrameMixin. The event's new
-- level may precede the player unit update, hence the explicit comparison.
local function color(r)
 if not level then
  local n=UnitLevel('player')
  if number(n) then level=n end
 end
 if not level or not QuestDifficultyColors then return end
 local target
 if level<r[1] then target=r[1]
 elseif level>r[2] then target=r[2]-2
 else return QuestDifficultyColors.difficult end
 if GetRelativeDifficultyColor then return GetRelativeDifficultyColor(level,target) end
 if GetQuestDifficultyColor then return GetQuestDifficultyColor(target) end
end
local function matches(label,c)
 if not label.GetTextColor or not c then return end
 local a,b,d=label:GetTextColor()
 if issecretvalue and (issecretvalue(a) or issecretvalue(b) or issecretvalue(d)) then return end
 if a and b and d then return math.abs(c.r-a)<.006 and math.abs(c.g-b)<.006 and math.abs(c.b-d)<.006 end
end
local function locked()
 local bar=map and map.NavBar
 return bar and InCombatLockdown() and bar.IsProtected and bar:IsProtected()
end
local function hide(slot)
 local line=slot.line
 if line and slot.anchor then
  line:SetText('')
  local restricted=slot==area and locked()
  if not restricted then
   line:Hide()
   line:ClearAllPoints()
  end
  slot.anchor,slot.r,slot.id,slot.n,slot.tint=nil,nil,nil,nil,nil
  note('levelCleanup',restricted and 'unverified' or line:IsShown() and 'mismatch' or 'observed',false,line:IsShown(),slot==area and 'zone' or 'page')
 end
end
local function paint(slot,owner,anchor,id,n,r)
 local key=slot==area and 'zoneLevel' or 'floorLevel'
 if not (r and r.text and anchor) then
  hide(slot)
  note(key,'incomplete',id,n,r and r.text and 'header unavailable' or 'missing or invalid level')
  return
 end
 local line=slot.line
 if not line then
  line=owner:CreateFontString(nil,'OVERLAY','SubZoneTextFont')
  line:SetScale(.695)
  line:SetJustifyH('CENTER')
  slot.line=line
 end
 local c=color(r)
 if not c then hide(slot);note(key,'unverified',id,n,'player level or palette unavailable');return end
 local old=line:GetText()
 local readable=not (issecretvalue and issecretvalue(old))
 if slot.anchor==anchor and slot.id==id and slot.n==n and slot.r==r and c==slot.tint and line:IsShown()
  and readable and old==r.text and matches(line,c)~=false and select(2,line:GetPoint(1))==anchor then return end
 if slot.anchor and readable and (old~=slot.r.text or not line:IsShown() or matches(line,slot.tint)==false or select(2,line:GetPoint(1))~=slot.anchor) then
  note(key,'mismatch',slot.id,slot.n,'stale header or anchor')
 end
 note(key,'requested',id,n,r.text)
 if slot.anchor~=anchor or select(2,line:GetPoint(1))~=anchor then
  line:ClearAllPoints()
  line:SetPoint('TOP',anchor,'BOTTOM',0,-10)
 end
 slot.anchor,slot.r,slot.id,slot.n,slot.tint=anchor,r,id,n,c
 line:SetTextColor(c.r,c.g,c.b)
 line:SetText(r.text)
 line:Show()
 local text=line:GetText()
 local tint=matches(line,c)
 local unknown=issecretvalue and issecretvalue(text)
 local bad=not line:IsShown() or select(2,line:GetPoint(1))~=anchor or tint==false or not unknown and text~=r.text
 note(key,bad and 'mismatch' or (unknown or tint==nil or not line:IsVisible()) and 'unverified' or 'observed',
  id,n,r.text..' / player '..level)
end

function api:Geography()
 if not map or not map:IsVisible() or env.InteriorFocus or self.leaving or locked() then hide(area);return end
 local id=map:GetMapID()
 local r=zones[id]
 if not r then hide(area);return end
 local bar=map.NavBar
 local last=bar and bar.navList and bar.navList[#bar.navList]
 if not last or last.id~=id or not last:IsShown() then
  hide(area)
  -- Refresh can run before the breadcrumb is rebuilt. Its own post-hook
  -- verifies the final button identity after the native refresh.
  return
 end
 paint(area,bar,last.text or last,id,0,r)
end
function api:Interior(owner,anchor,id,n)
 if not owner then hide(room);self:Geography();return end
 hide(area)
 paint(room,owner,anchor,id,n,pageRow(id,n))
end
function api:Player(value)
 level=number(value) and value or nil
 if room.anchor then
  paint(room,room.line:GetParent(),room.anchor,room.id,room.n,pageRow(room.id,room.n))
 else self:Geography() end
end
function api:Bind(m)
 if map then note('levelCatalogue','mismatch',1,2,'duplicate binding');return end
 map=m
 local g,pages=0,0
 for id,kind in pairs(env.GeographicMaps) do
  if kind==3 and (id<1453 or id>1458) then
   if prepare(zones[id]) then g=g+1 else note('levelLookup','incomplete',id,0,'zone') end
  end
 end
 for id,list in pairs(env.InteriorPages or {}) do
  for n=1,#list do
   local r=pageRow(id,n)
   if r and (r.text or prepare(r)) then pages=pages+1 else note('levelLookup','incomplete',id,n,'instance') end
  end
 end
 note('levelCatalogue',g==44 and pages==80 and 'observed' or 'incomplete',44,g,'interior pages '..pages..'/80')
 local bar=map.NavBar
 if bar and bar.Refresh then
  hooksecurefunc(bar,'Refresh',function()
   self:Geography()
   local id=map:GetMapID()
   if map:IsVisible() and zones[id] and not self.leaving and not env.InteriorFocus and not area.anchor and not locked() then
    local last=bar.navList and bar.navList[#bar.navList]
    note('zoneLevel','incomplete',id,last and last.id,'native title unavailable')
   end
  end)
 else note('zoneLevel','incomplete','WorldMapNavBar',nil,'provider unavailable') end
end

-- Tooltip lines are added after the native title. Keep each grouped door's
-- information adjacent to its own name. Inspect named regions after Show.
local expected,colors={},{}
local count,start,owner,identity
local function append(t,text,c)
 if not text then return end
 count=count+1
 expected[count],colors[count]=text,c
 if c then t:AddLine(text,c.r,c.g,c.b) else t:AddLine(text,1,1,1) end
end
function api:BeginTooltip(t,b)
 count,start,owner,identity=0,t.NumLines and t:NumLines(),b,b.site and b.site[5]
end
function api:Door(t,site,first)
 if not site then return end
 local id,n=site[5],site[6]
 identity=identity or id
 local r=pageRow(id,n)
 if not r or not r.text then note('levelLookup','incomplete',id,n,'entrance');return end
 if first then append(t,site[4] and (RAID or 'Raid') or (DUNGEON or 'Dungeon')) end
 if id==229 then
  local upper=pageRow(id,7)
  if upper and upper.wing then append(t,r.wing,color(r));append(t,upper.wing,color(upper)) end
 else append(t,r.text,color(r)) end
 append(t,r.minimum)
end
function api:EndTooltip(t)
 local last=t.NumLines and t:NumLines()
 local name=t.GetName and t:GetName()
 local phase='observed'
 if not t:IsOwned(owner) or not t:IsShown() or count==0 or last and start and last<start+count then phase='incomplete'
 elseif not name or not last or not start then phase='unverified'
 else
  local nextLine=start+1
  for i=1,count do
   local found=false
   while nextLine<=last do
    local line=_G[name..'TextLeft'..nextLine]
    nextLine=nextLine+1
    local value=line and line:GetText()
    if issecretvalue and issecretvalue(value) or not value then phase='unverified';break end
    if value==expected[i] then
     found=true
     if colors[i] then
      local tint=matches(line,colors[i])
      if tint==false then phase='mismatch' elseif tint==nil then phase='unverified' end
     end
     break
    end
   end
   if not found and phase~='unverified' then phase='mismatch';break end
   if phase~='observed' then break end
  end
 end
 note('levelTooltip',phase,identity,count,'level lines')
 owner=nil
end
