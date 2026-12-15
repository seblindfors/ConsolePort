local _, env = ...
if not env.GeographicMaps then return end
local function geographical(id)
	local first
	for depth=1,20 do
		local kind=env.GeographicMaps[id]
		if kind==nil then return end
		local info=C_Map.GetMapInfo(id)
		if not info or info.mapID~=id or info.mapType~=kind then return end
		first=first or info
		if kind<=1 then return first end
		id=info.parentMapID
		if not id or id==0 then return end
	end
end

EventUtil.ContinueOnAddOnLoaded('Blizzard_WorldMap', function()
	local map = WorldMapFrame
	if not map or not map.IsMaximized then return end
	local canvas = map.ScrollContainer
	local bar, active, destination, choices, index
	local generation = 0
	local pool,host,art,layer
	local waitingForLayer,unresolvedArt
	local forever=CPAPI and CPAPI.IsCamelotVersion
	local files=forever and {}
	local levels=forever and env.MapLevels
	if levels then levels:Bind(map) end
	local interior=forever and env.CreateInteriorView and env.CreateInteriorView(map,canvas)
	if forever and not interior and CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('interiorInit','incomplete','Forever map files','not loaded')
	end
	local function verifyArt()
		if not art or not files or not CPAPI.JournalCheckpoint then return end
		local count,loaded,reason=0,0
		for tex,file in pairs(files) do
			count=count+1
			local alpha
			if tex.GetEffectiveAlpha then alpha=tex:GetEffectiveAlpha()
			elseif tex.GetAlpha then alpha=tex:GetAlpha() end
			if not tex.IsVisible or not tex.GetTextureFileID then reason='readback unavailable'
			elseif not tex:IsVisible() then reason='region hidden'
			elseif tex.IsObjectLoaded and not tex:IsObjectLoaded() then reason='texture loading'
			elseif tex:GetTextureFileID()~=file then reason='file mismatch'
			elseif issecretvalue and issecretvalue(alpha) then reason='opacity restricted'
			elseif alpha and alpha<=0 then reason='transparent'
			else loaded=loaded+1 end
		end
		if reason and reason==unresolvedArt then return end
		unresolvedArt=reason
		if reason then CPAPI.JournalCheckpoint('revealPending','unverified',count,reason,art) end
		CPAPI.JournalCheckpoint('revealReadback',count>0 and loaded==count and 'visible regions' or 'unverified',count,loaded,art)
	end
	local function revealState(stage,id,key,tiles)
		if CPAPI and CPAPI.IsCamelotVersion and CPAPI.JournalState then
			CPAPI.JournalState('map','revealMap',id)
			CPAPI.JournalState('map','revealArt',key)
			CPAPI.JournalState('map','revealStage',stage)
			CPAPI.JournalState('map','revealTiles',tiles)
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('reveal',stage=='tile mismatch' and 'mismatch' or stage,id,key,tiles) end
		end
	end
	local function clearArt()
		if pool then pool:ReleaseAll() end
		art,layer,unresolvedArt=nil,nil,nil
		if files then for tex in pairs(files) do files[tex]=nil end end
	end
	local function powerSize(n,limit)
		if n==limit then return limit end
		local size=16
		while size<n do size=size*2 end
		return size
	end
	local function reveal(id)
		waitingForLayer=nil
		if not id or not env.db('revealUnexploredMap') or not C_Map.GetMapArtID or not C_Map.GetMapArtLayers or not map.GetCanvasContainer or not map.EnumeratePinsByTemplate then
			if art then clearArt() end
			return
		end
		local pin
		for candidate in map:EnumeratePinsByTemplate('MapExplorationPinTemplate') do pin=candidate;break end
		if forever and InCombatLockdown and InCombatLockdown() and pin and pin.IsProtected and pin:IsProtected() then return end
		local container=map:GetCanvasContainer()
		-- Maximize/Show may run before the canvas builds zoomLevels for the new map.
		if not container or not container.GetCurrentLayerIndex or not container.zoomLevels
			or not container.zoomLevels[1] or container.mapID and container.mapID~=id then
			if art then clearArt() end
			waitingForLayer=true;revealState("canvas pending",id)
			return
		end
		local index=container:GetCurrentLayerIndex()
		local key=C_Map.GetMapArtID(id)
		if key and key==art and index==layer and pin==host then
			if not files then return end
			local intact=true
			for tex,file in pairs(files) do
				local fileID=tex.GetTextureFileID and tex:GetTextureFileID()
				if tex.IsShown and not tex:IsShown() or fileID and fileID~=file then intact=false;break end
			end
			if intact then
				-- Texture streaming can outlast the first frame. Recheck only
				-- on an existing native refresh while a readback is unresolved.
				if unresolvedArt then verifyArt() end
				return
			end
			revealState('tile mismatch',id,key)
		end
		clearArt()
		local encoded=env.ExplorationArt[key]
		local layers=encoded and C_Map.GetMapArtLayers(id)
		local info=layers and layers[index]
		if not pin or not info or not info.tileWidth or not info.tileHeight or info.tileWidth<=0 or info.tileHeight<=0 then
			if forever and (not key or encoded) then waitingForLayer=true end
			revealState(not encoded and 'no art' or not pin and 'no exploration pin' or 'no layer',id,key)
			return
		end
		local count=0
		if host~=pin then host=pin;pool=CreateTexturePool(pin,'ARTWORK',-2) end
		art,layer=key,index
		for group in encoded:gmatch('[^;]+') do
			local values=group:gmatch('%-?%d+')
			local w,h,x,y,cols=tonumber(values()),tonumber(values()),tonumber(values()),tonumber(values()),tonumber(values())
			local tw,th=info.tileWidth,info.tileHeight
			if tw>0 and th>0 and cols==math.ceil(w/tw) then
				local i=0
				for file in values do
					local dx,dy=(i%cols)*tw,math.floor(i/cols)*th
					local width,height=math.min(tw,w-dx),math.min(th,h-dy)
					if height>0 then
						local tex=pool:Acquire()
						tex:ClearAllPoints()
						if map.AddMaskableTexture then map:AddMaskableTexture(tex) end
						tex:SetTexture(tonumber(file),nil,nil,'TRILINEAR')
						tex:SetSize(width,height)
						tex:SetTexCoord(0,width/powerSize(width,tw),0,height/powerSize(height,th))
						tex:SetPoint('TOPLEFT',pin,'TOPLEFT',x+dx,-y-dy)
						tex:Show()
						if files then files[tex]=tonumber(file) end
						count=count+1
					end
					i=i+1
				end
			end
		end
		if count==0 then art,layer=nil,nil end
		revealState(count==0 and 'tile mismatch' or 'textures requested',id,key,count)
		if files and RunNextFrame and CPAPI.JournalCheckpoint then
			RunNextFrame(function() if key==art and layer==index and pin==host then verifyArt() end end)
		end
	end
	local function displayedGeography()
		if not InCombatLockdown() and map:IsVisible() then
			local id = map:GetMapID()
			local info = geographical(id)
			if info then return id, info end
		end
	end
	local function eligible()
		if map:IsMaximized() then return displayedGeography() end
	end
	local function move(dx, dy, factor)
		local scale = canvas:GetCanvasScale()
		if not scale or scale <= 0 or not canvas.zoomLevels or #canvas.zoomLevels == 0 then return end
		local low, high = canvas:GetScaleForMinZoom(), canvas:GetScaleForMaxZoom()
		if not low or not high or high < low then return end
		local target = Clamp(scale * factor, low, high)
		canvas:InstantPanAndZoom(target, (canvas:GetCurrentScrollX() or .5) + dx / scale,
			(canvas:GetCurrentScrollY() or .5) + dy / scale, true)
		if CPAPI.JournalReadback then CPAPI.JournalReadback('mapZoom',canvas,target,factor==1 and 'pan' or 'zoom') end
	end
	local function cycle(step)
		if not choices then
			local info = geographical(active)
			if not info then return end
			choices = {info}
			local seen={[active]=true}
			local function add(id,label)
				if seen[id] then return end
				local entry=geographical(id)
				if entry then
					seen[id]=true
					choices[#choices+1]={mapID=id,name=label or entry.name}
				end
			end
			add(info.parentMapID)
			local group=C_Map.GetMapGroupID and C_Map.GetMapGroupID(active)
			if group then
				for _,floor in ipairs(C_Map.GetMapGroupMembersInfo(group) or {}) do add(floor.mapID,floor.name) end
			end
			for _,link in ipairs(C_Map.GetMapLinksForMap and C_Map.GetMapLinksForMap(active) or {}) do add(link.linkedUiMapID,link.name) end
			for _,child in ipairs(C_Map.GetMapChildrenInfo(active) or {}) do add(child.mapID) end
		end
		index = (index + step - 1) % #choices + 1
		destination:SetText(choices[index].name)
	end
	local function create()
		bar = CreateFrame('Frame', nil, canvas)
		bar:SetFrameLevel(canvas:GetFrameLevel() + 12)
		bar:SetSize(630, 26)
		bar:SetPoint('BOTTOM', canvas, 'BOTTOM', 0, 8)
		local mark = bar:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLarge')
		mark:SetPoint('CENTER', canvas)
		mark:SetText('+')
		local x = 0
		local function button(label, width, fn)
			local b = CreateFrame('Button', nil, bar, 'UIPanelButtonTemplate')
			b:SetPoint('LEFT', bar, 'LEFT', x, 0)
			b:SetSize(width, 26)
			b:SetText(label)
			x = x + width
			local pressed
			b:HookScript('OnMouseDown', function() pressed = generation end)
			b:SetScript('OnClick', function()
				local stale = pressed and pressed ~= generation
				pressed = nil
				if stale then return end
				if not InCombatLockdown() and active and eligible() == active then fn() end
			end)
			return b
		end
		button('Left', 45, function() move(-.12, 0, 1) end)
		button('Up', 40, function() move(0, -.12, 1) end)
		button('Down', 48, function() move(0, .12, 1) end)
		button('Right', 47, function() move(.12, 0, 1) end)
		button('-', 30, function() move(0, 0, .8) end)
		button('+', 30, function() move(0, 0, 1.25) end)
		button('<', 30, function() cycle(-1) end)
		destination = button('', 190, function()
			if index == 1 then return end
			local id = choices[index].mapID
			if geographical(id) then
				if CPAPI.JournalStage then CPAPI.JournalStage('mapFloor','requested',id) end
				C_Map.OpenWorldMap(id)
				if CPAPI.JournalReadback then CPAPI.JournalReadback('mapFloor',map,id) end
			end
		end)
		button('>', 30, function() cycle(1) end)
		button('Open',60,function()
			local x,y=canvas:GetCurrentScrollX(),canvas:GetCurrentScrollY()
			if not x or not y then return end
			local best,distance
			for _,link in ipairs(C_Map.GetMapLinksForMap and C_Map.GetMapLinksForMap(active) or {}) do
				local pos=link.position
				if pos and geographical(link.linkedUiMapID) then
					local px,py=pos:GetXY()
					local scale=canvas:GetCanvasScale()
					local dx=(px-x)*canvas:GetWidth()*scale
					local dy=(py-y)*canvas:GetHeight()*scale
					local squared=dx*dx+dy*dy
					if squared<=16*16 and (not distance or squared<distance) then best,distance=link.linkedUiMapID,squared end
				end
			end
			if best then C_Map.OpenWorldMap(best);return end
			local point=C_Map.GetMapInfoAtPosition(active,x,y)
			if point and point.mapID~=active and geographical(point.mapID) then C_Map.OpenWorldMap(point.mapID) end
		end)
		button('Waypoint',78,function()
			local x,y=canvas:GetCurrentScrollX(),canvas:GetCurrentScrollY()
			if x and y and C_Map.CanSetUserWaypointOnMap and C_Map.SetUserWaypoint and UiMapPoint and C_Map.CanSetUserWaypointOnMap(active) then
				C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(active,Clamp(x,0,1),Clamp(y,0,1)))
			end
		end)
	end
	-- Only entries with individual entrance coordinates are in PortalSites. The
	-- floor ID is the map being viewed, never the player's current zone.
	local portalButtons, portalList, portalMap
	local portalCount
	local function readable(v) return not (issecretvalue and issecretvalue(v)) end
	local function xy(pos)
		if not readable(pos) or not pos then return end
		local x,y=pos.x,pos.y
		if not readable(x) or not readable(y) then return end
		if x==nil and type(pos.GetXY)=='function' then x,y=pos:GetXY() end
		if readable(x) and readable(y) and type(x)=='number' and type(y)=='number' then return x,y end
	end
	local function placePortal(b)
		local row,id=b.site,portalMap
		if not row or not id then return end
		local detail=('%d %.4f %.4f'):format(id,row[1],row[2])
		local function log(k) CPAPI.JournalAdventure('map','portalWaypoint',k..' '..detail) end
		if not map:IsVisible() or map:GetMapID()~=id then log('stale map');return end
		if InCombatLockdown() then log('combat');return end
		if not C_Map.CanSetUserWaypointOnMap or not C_Map.CanSetUserWaypointOnMap(id)
			or not C_Map.SetUserWaypoint or not UiMapPoint.CreateFromCoordinates then log('unavailable');return end
		log('attempt')
		local ok=pcall(C_Map.SetUserWaypoint,UiMapPoint.CreateFromCoordinates(id,row[1],row[2]))
		if not ok then log('request failed');return end
		local got,point=pcall(C_Map.GetUserWaypoint)
		local x,y
		if got and readable(point) and point and readable(point.uiMapID) and point.uiMapID==id then x,y=xy(point.position) end
		if not x or math.abs(x-row[1])>=.0001 or math.abs(y-row[2])>=.0001 then log('position unverified');return end
		log('position verified')
		if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
	end
	local groupedPOI={[6014]=true,[6015]=true,[7919]=true,[8309]=true,[8310]=true,[8545]=true,[8642]=true}
	local function researched(row)
		if row[19] and not (C_Covenants and C_Covenants.GetActiveCovenantID and C_Covenants.GetActiveCovenantID()==row[19]) then return false end
		if not row[18] then return true end
		local info=C_Garrison and C_Garrison.GetTalentInfo and C_Garrison.GetTalentInfo(row[18])
		return info and info.researched
	end
	local function layoutSites(buttons,sites,size)
		if not sites or not sites[1] then return end
		local parent=map:GetCanvas()
		local scale=canvas:GetCanvasScale()
		if not scale or scale<=0 then return end
		for i,site in ipairs(sites) do
			local b=buttons[i]
			b:SetSize(size/scale,size/scale)
			b:ClearAllPoints()
			b:SetPoint('CENTER',parent,'TOPLEFT',site[1]*parent:GetWidth(),-site[2]*parent:GetHeight())
		end
	end
	local function portalLayout()
		if portalMap then layoutSites(portalButtons,portalList,36) end
	end
	local function portalRefresh()
		local id=map:IsVisible() and map:GetMapID()
		local rows=id and not InCombatLockdown() and env.db('showMissingPortals') and env.PortalSites[id]
		if not rows then
			if portalMap then for _,b in ipairs(portalButtons) do b:Hide();b.site=nil end end
			portalMap=nil;portalCount=nil
			return
		end
		local changed=portalMap~=id
		portalMap=id
		portalList=portalList or {};wipe(portalList)
		portalButtons=portalButtons or {}
		local pois,poiIDs={},{}
		for _,pid in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(id) or {}) do
			local info=C_AreaPoiInfo.GetAreaPOIInfo(id,pid)
			if info and info.position and not groupedPOI[pid] then pois[pid]=info;poiIDs[pid]=true end
		end
		local links=C_Map.GetMapLinksForMap(id) or {}
		local faction,level=UnitFactionGroup('player'),UnitLevel('player')
		local _,class=UnitClass('player')
		local done=C_QuestLog.IsQuestFlaggedCompleted
		local candidates,hidden={},{}
		local function match(info)
			local x,y=xy(info.position)
			if not x then return end
			local name=(info.name or ''):lower()
			if name:find('portal room',1,true) or name:find(' and ',1,true) then return end
			local nearest,dist,tie
			for _,c in ipairs(candidates) do
				local row,title=c[1],c[2]
				local dx,dy=x-row[1],y-row[2]
				if math.abs(dx)<=.009 and math.abs(dy)<=.009 then
					local linked=info.linkedUiMapID
					local matched=linked and linked~=id and linked==row[3]
					if not linked or linked==row[3] then
						local label=title:lower()
						matched=matched or name=='portal to '..label or name==label and (linked~=nil or (info.atlasName or ''):lower():find('portal',1,true))
					end
					if matched then
						local d=dx*dx+dy*dy
						if not dist or d<dist-1e-12 then nearest,dist,tie=row,d,false
						elseif math.abs(d-dist)<1e-12 then tie=true end
					end
				end
			end
			if nearest and not tie then hidden[nearest]=true end
		end
		for _,row in ipairs(rows) do
			if researched(row) and (not row[5] or row[5]==faction) and (not row[6] or level>=row[6]) and
				(not row[7] or done(row[7]) or (row[15] and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(row[15])) or (row[10] and C_QuestLog.IsQuestFlaggedCompletedOnAccount and C_QuestLog.IsQuestFlaggedCompletedOnAccount(row[7]))) and (not row[8] or not done(row[8])) and (not row[9] or row[9]==class) and
				(not row[11] or (C_Map.GetMapArtID and C_Map.GetMapArtID(row[11])==row[12])) and
				(not row[13] or (PlayerHasToy and PlayerHasToy(row[13])) or (row[14] and C_Item and C_Item.GetItemCount and C_Item.GetItemCount(row[14])>0)) then
				local info=C_Map.GetMapInfo(row[3])
				local localized=info and info.name
				local title=row[4]~='' and row[4] or localized
				if title then
					candidates[#candidates+1]={row,title}
					for n=16,17 do if row[n] and poiIDs[row[n]] then hidden[row]=true;pois[row[n]]=nil end end
				end
			end
		end
		for _,info in pairs(pois) do match(info) end
		for _,info in ipairs(links) do match(info) end
		for _,c in ipairs(candidates) do
			local row,title=c[1],c[2]
			if not hidden[row] then
					local i=#portalList+1
					local b=portalButtons[i]
					if not b then
						b=CreateFrame('Button',nil,map:GetCanvas())
						b:SetFrameLevel(map:GetCanvas():GetFrameLevel()+20)
						b:SetHighlightTexture('Interface/Buttons/ButtonHilight-Square')
						local icon=b:CreateTexture(nil,'ARTWORK');icon:SetAllPoints()
						if C_Texture.GetAtlasInfo('portalblue') then icon:SetAtlas('portalblue')
						else icon:SetTexture(C_Spell.GetSpellTexture(10059)) end
						b:SetScript('OnEnter',function(self)
							GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetText(self.label)
							if portalMap and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(portalMap) then GameTooltip:AddLine('Select to set a waypoint.') end
							GameTooltip:Show()
						end)
						local function leave(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
						b:SetScript('OnLeave',leave);b:SetScript('OnHide',leave)
						b:SetScript('OnClick',placePortal);portalButtons[i]=b
					end
					b.site,b.label=row,'Portal to '..title
					portalList[i]=row;b:Show()
			end
		end
		for i=#portalList+1,#portalButtons do portalButtons[i]:Hide();portalButtons[i].site=nil end
		portalLayout()
		if changed or portalCount~=#portalList then
			portalCount=#portalList
			CPAPI.JournalAdventure('map','portalPinsShown',id..'/'..portalCount)
		end
	end
	-- Same canvas, dimensions and controller-visible buttons as the portal overlay.
	-- No journal jump, tracking or waypoint action on this client.
	local entrances,shownSites,siteMap,siteCount,lastSiteState
	-- The same Blizzard artwork is packed at different UVs on each client.
	-- Keep the hit box at 20, but use the native 32-unit extent for the padded art.
	local function setSiteArt(b,atlas,raid,route)
		local info=C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
		local icon=b.icon
		local build = not (info and info.file) and select(2,GetBuildInfo())
		if info and info.file then
			b.artFile=info.file
			icon:SetTexture(info.file)
			icon:SetTexCoord(info.leftTexCoord,info.rightTexCoord,info.topTexCoord,info.bottomTexCoord)
		elseif build=='71346' or build=='71427' then
			-- Verified Forever 1.60.1 atlas 647. Never use these UVs on other builds.
			local left,top,size=203,raid and 373 or 321,50
			if route then left,top,size=route[2],route[3],64 end
			b.artFile=1121272
			icon:SetTexture(b.artFile)
			icon:SetTexCoord(left/1024,(left+size)/1024,top/1024,(top+size)/1024)
		elseif info then
			b.artFile=nil
			icon:SetAtlas(atlas,false)
		else
			b.artFile,b.artAtlas=nil,nil
			icon:Hide()
			return
		end
		b.artAtlas=atlas
		icon:SetAlpha(1)
		icon:Show()
		return true
	end
	local function siteTooltip(b)
		GameTooltip:SetText(b.label)
		if levels then
			levels:BeginTooltip(GameTooltip,b)
			levels:Door(GameTooltip,b.site,true)
		end
		local groupSize=1
		-- Distinct wing doors can be closer than one hit area. Keep every
		-- name and position accessible without moving any entrance.
		for i=1,siteCount do
			local other=entrances[i]
			if other.joinedTo==b then
				if groupSize==1 then
					GameTooltip:AddLine(('%.2f, %.2f'):format(b.siteX*100,b.siteY*100),1,1,1)
				end
				groupSize=groupSize+1
				local site=shownSites[i]
				GameTooltip:AddLine(('%.2f, %.2f  %s'):format(site[1]*100,site[2]*100,site[3]),1,1,1)
				if levels then levels:Door(GameTooltip,site) end
			end
		end
		GameTooltip:Show()
		if levels then levels:EndTooltip(GameTooltip) end
		return groupSize
	end
	local function entranceLayout()
		-- ResetZoom also runs for zones with no entrance pool. A pooled list
		-- from the previous map may still exist after the last pin is hidden.
		if not siteCount or siteCount==0 then return end
		local scale=canvas:GetCanvasScale()
		if not scale or scale<=0 then return end
		layoutSites(entrances,shownSites,20)
		local parent=map:GetCanvas()
		local width,height=parent:GetWidth()*scale,parent:GetHeight()*scale
		local hover
		for i=1,siteCount do
			local b,site=entrances[i],shownSites[i]
			b.siteX,b.siteY=site[1],site[2]
			b.icon:SetSize(32/scale,32/scale)
			local group
			for j=1,i-1 do
				local other=shownSites[j]
				if not entrances[j].joinedTo and site[4]==other[4]
					and math.abs(site[1]-other[1])*width<20 and math.abs(site[2]-other[2])*height<20 then
					group=entrances[j]
					break
				end
			end
			if group~=b.joinedTo then
				if group and GameTooltip:IsOwned(group) then hover=group
				elseif b.joinedTo and GameTooltip:IsOwned(b.joinedTo) then hover=b.joinedTo end
				b.joinedTo=group
			end
			if group then
				if b:IsShown() then b:Hide() end
			elseif not b:IsShown() then b:Show() end
		end
		if hover and hover:IsShown() and GameTooltip:IsOwned(hover) then siteTooltip(hover) end
	end
	local readingArt,readTransport
	local function readEntrances()
		if not siteMap or siteCount==0 or not map:IsVisible() then return end
		local ready,visible,reason=0,0
		for i=1,siteCount do
			local b=entrances[i]
			if not b.joinedTo then
				visible=visible+1
				local tex=b.icon
				local opacity,parentAlpha=tex:GetAlpha(),b:GetEffectiveAlpha()
				if not b.artAtlas then reason='missing atlas'
				elseif issecretvalue and (issecretvalue(opacity) or issecretvalue(parentAlpha)) then reason='restricted'
				elseif not tex:IsVisible() or opacity<=0 or parentAlpha<=0 then reason='hidden'
				elseif tex:GetWidth()<=0 or tex:GetHeight()<=0 then reason='no size'
				elseif tex:GetDrawLayer()~='OVERLAY' then reason='layer'
				elseif b.artFile and tex:GetTextureFileID()~=b.artFile then reason='wrong file'
				elseif not b.artFile and tex:GetAtlas()~=b.artAtlas then reason='wrong atlas'
				elseif tex.IsObjectLoaded and not tex:IsObjectLoaded() then reason='loading'
				else ready=ready+1 end
			end
		end
		CPAPI.JournalCheckpoint('instanceArt',visible>0 and ready==visible and 'visible regions' or (reason=='loading' or reason=='restricted') and 'unverified' or 'incomplete',visible,ready,reason or siteMap)
	end
	local function finishRead()
		readingArt=nil
		if siteCount and siteCount>0 then readEntrances() end
		if readTransport then readTransport() end
	end
	local function queueRead()
		if CPAPI.JournalCheckpoint and not readingArt then
			readingArt=true
			RunNextFrame(finishRead)
		end
	end
	local function showInstance(b)
		GameTooltip:SetOwner(b,'ANCHOR_RIGHT')
		local groupSize=siteTooltip(b)
		if CPAPI.JournalCheckpoint then
			readEntrances()
			if groupSize>1 then
				local lines=GameTooltip.NumLines and GameTooltip:NumLines()
				CPAPI.JournalCheckpoint('instanceGroup',lines and lines>=groupSize+1 and GameTooltip:IsOwned(b)
					and GameTooltip:IsShown() and 'observed' or 'unverified',groupSize+1,lines,siteMap)
			end
			CPAPI.JournalCheckpoint('instanceTooltip',GameTooltip:IsOwned(b) and GameTooltip:IsShown() and 'observed' or 'unverified',siteMap,b.label)
		end
	end
	local function leaveInstance(b)
		if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
	end
	-- The same canvas and level govern both draw order and cursor occlusion.
	-- Area POIs can sit above quest objectives. Keep all sites with entrances.
	local function siteLevel(levels)
		levels=levels or map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
		local level=levels and levels.GetValidFrameLevel and levels:GetValidFrameLevel('PIN_FRAME_LEVEL_DUNGEON_ENTRANCE')
		return math.max(level or 0,map:GetCanvas():GetFrameLevel()+20)
	end
	local function newSiteButton(onEnter,onLeave)
		local b=CreateFrame('Button',nil,map:GetCanvas())
		b:SetFrameLevel(siteLevel())
		b:SetHighlightTexture('Interface/Buttons/ButtonHilight-Square')
		b.icon=b:CreateTexture(nil,'OVERLAY')
		b.icon:SetPoint('CENTER',b,'CENTER',0,0)
		b:SetScript('OnEnter',onEnter)
		b:SetScript('OnLeave',onLeave)
		b:SetScript('OnHide',onLeave)
		return b
	end
	-- Transportation uses the same canvas, placement, atlas, hover and deferred
	-- region readback as the entrance layer. Never give these buttons an action.
	local refreshTransport,layoutTransport
	if forever and not env.TransportSites and CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('routeRegistration','incomplete','Forever routes',nil,'missing catalogue')
	end
	if forever and env.TransportSites then
		local atlas={
			alliance={'taxinode_continent_alliance_timed',863,131},
			horde={'taxinode_continent_horde_timed',137,197},
			neutral={'taxinode_continent_neutral_timed',137,329},
		}
		local buttons,sites={},{}
		local current,count,grouped,lastReason,waiting,previousInvalid=nil,0
		local function record(key,phase,expected,observed,detail)
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(key,phase,expected,observed,detail) end
		end
		local function stale(b)
			return not b.route or current~=map:GetMapID() or not b:IsVisible() or InCombatLockdown()
		end
		local function show(b,click)
			if stale(b) then return end
			local r=b.route
			readTransport()
			local cursor=env.Cursor
			local pad=cursor and (cursor.enteringNode==b or cursor.GetCurrentNode and cursor:GetCurrentNode()==b)
			local path=(pad and 'controller focus' or 'pointer')..(click and ' select' or ' hover')
			record('routeTooltip','input',current,r[7],path)
			-- A controller hover is virtual. Only compare physical pointer focus
			-- when the client supplies it, without redirecting or consuming input.
			local focus=not pad and GetMouseFoci and GetMouseFoci()
			local contested=focus and readable(focus[1]) and focus[1] and focus[1]~=b
			GameTooltip:SetOwner(b,'ANCHOR_RIGHT')
			GameTooltip:SetText(r[4],1,1,1)
			GameTooltip:AddLine('From '..r[3],1,.82,0)
			local lines=2
			if r[6] then GameTooltip:AddLine('Then '..r[6],1,.82,0);lines=3 end
			for i=1,count do
				local other=buttons[i]
				if other.joinedTo==b then
					if lines==(r[6] and 3 or 2) then
						GameTooltip:AddLine(('%.2f, %.2f'):format(r[1]*100,r[2]*100),1,1,1)
						lines=lines+1
					end
					local row=other.route
					GameTooltip:AddLine(('%s  (%.2f, %.2f)'):format(row[4],row[1]*100,row[2]*100),1,1,1)
					lines=lines+1
					if row[6] then GameTooltip:AddLine('Then '..row[6],1,.82,0);lines=lines+1 end
				end
			end
			GameTooltip:Show()
			local n=GameTooltip.NumLines and GameTooltip:NumLines()
			local owned=GameTooltip:IsOwned(b) and GameTooltip:IsShown()
			local phase=(not owned or n and n<lines) and 'incomplete' or (not n or contested) and 'unverified' or 'confirmed'
			record('routeTooltip',phase,lines,n,contested and path..' focus differs' or path)
		end
		local function hover(b) show(b,false) end
		local function selectRoute(b) show(b,true) end
		local function leave(b)
			if GameTooltip:IsOwned(b) then
				leaveInstance(b)
				if GameTooltip:IsOwned(b) and GameTooltip:IsShown() then
					record('routeTooltip','incomplete',false,true,'dismiss')
				end
			end
		end
		-- Cursor:OnEnterNode skips a node it still owns. End that hover before
		-- recycling a button for a different stop or folding it into a group.
		local function detach(b)
			local cursor=env.Cursor
			if cursor and cursor.hoveredNode==b and cursor.OnLeaveNode then cursor:OnLeaveNode(b) end
			leave(b)
		end
		local function retire(i)
			local b=buttons[i]
			detach(b)
			b:Hide()
			b:ClearAllPoints()
			b.icon:Hide()
			b.icon:SetTexture(nil)
			b.route,b.joinedTo,b.artFile,b.artAtlas,sites[i]=nil,nil,nil,nil,nil
			return b:IsShown() or b.icon:IsShown() or GameTooltip:IsOwned(b) and GameTooltip:IsShown()
				or env.Cursor and env.Cursor.hoveredNode==b
		end
		local function release()
			local retained=0
			for i=1,count do if retire(i) then retained=retained+1 end end
			if waiting then record('routePins','superseded',current,nil,'map closed or replaced') end
			if current then record('routeRelease',retained==0 and 'restored' or 'incomplete',0,retained,current) end
			current,count,grouped,lastReason,waiting,previousInvalid=nil,0
			wipe(sites)
		end
		local function nativeRoute(r,art)
			for pin in map:EnumeratePinsByTemplate('AreaPOIPinTemplate') do
				local info=pin.poiInfo
				if info and pin:IsShown() and readable(info.atlasName) and info.atlasName==art[1] then
					local x,y=xy(info.position)
					if x and math.abs(x-r[1])<.003 and math.abs(y-r[2])<.003 then return true end
				end
			end
		end
		local function duplicate(r)
			for i=1,count do
				local v=sites[i]
				if v[1]==r[1] and v[2]==r[2] and v[4]==r[4] then return true end
			end
		end
		local function cropMatches(b)
			if not b.artFile or not b.icon.GetTexCoord then return true end
			local info=C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(b.artAtlas)
			local u,v,_,_,_,_,right,bottom=b.icon:GetTexCoord()
			local crop=atlas[b.route[5]]
			local x,y=crop[2]/1024,crop[3]/1024
			if info and info.file then
				x,y=info.leftTexCoord,info.topTexCoord
				return u==x and v==y and right==info.rightTexCoord and bottom==info.bottomTexCoord
			end
			return u==x and v==y and right==x+64/1024 and bottom==y+64/1024
		end
		local function verify()
			if not current or count==0 then return end
			local parent=map:GetCanvas()
			local expected,ready,reason=count-(grouped or 0),0
			local levels=map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
			local reference=siteMap==current and siteCount and siteCount>0 and entrances[1]
			local level=reference and reference:GetFrameLevel() or siteLevel(levels)
			local strata=reference and reference:GetFrameStrata() or parent:GetFrameStrata()
			local mismatch
			local scale=canvas:GetCanvasScale()
			for i=1,count do
				local b,r=buttons[i],sites[i]
				local tex=b.icon
				if b.joinedTo then
					if b:IsShown() or not b.joinedTo:IsShown() then reason='group' end
				else
					local point,owner,anchor,x,y=b:GetPoint()
					local alpha=b:GetEffectiveAlpha()
					if b:GetParent()~=parent or b:GetFrameLevel()~=level or b:GetFrameStrata()~=strata then mismatch=b end
					if current~=map:GetMapID() or b.route~=r or not point or owner~=parent or anchor~='TOPLEFT'
						or math.abs(x-r[1]*parent:GetWidth())>.1 or math.abs(y+r[2]*parent:GetHeight())>.1 then reason='placement'
					elseif mismatch==b then reason='frame priority'
					elseif not b.artAtlas then reason='missing atlas'
					elseif not readable(alpha) then reason='restricted'
					elseif not b:IsVisible() or not tex:IsVisible() or alpha<=0 or tex:GetAlpha()<=0 then reason='hidden'
					elseif not scale or math.abs(tex:GetWidth()*scale-28)>.1 or math.abs(tex:GetHeight()*scale-28)>.1
						or tex:GetDrawLayer()~='OVERLAY' then reason='extent or layer'
					elseif b.artFile and tex:GetTextureFileID()~=b.artFile or not b.artFile and tex:GetAtlas()~=b.artAtlas then reason='wrong art'
					elseif tex.IsObjectLoaded and not tex:IsObjectLoaded() then reason='loading'
					elseif not cropMatches(b) then reason='wrong crop'
					else ready=ready+1 end
				end
			end
			if waiting or reason~=lastReason then
				-- Only assert the configured hierarchy. Pixels and the actual tooltip owner
				-- are separate observations. Older managers may not expose quest levels.
				local quest
				if levels and levels.GetFrameLevelStart then
					quest=math.min(levels:GetFrameLevelStart('PIN_FRAME_LEVEL_QUEST_OFFER'),levels:GetFrameLevelStart('PIN_FRAME_LEVEL_ACTIVE_QUEST'))
				end
				local actual=mismatch or buttons[1]
				local conflict=mismatch or quest and level>=quest
				record('routeLayer',conflict and 'incomplete' or quest and 'confirmed' or 'unverified',level,actual:GetFrameLevel(),
					('%d %s/%s quest %s'):format(current,strata,actual:GetFrameStrata(),quest or '?'))
				record('routePins',not reason and 'confirmed' or (reason=='loading' or reason=='restricted') and 'unverified' or 'incomplete',
					expected,ready,reason or current)
				lastReason,waiting=reason,nil
			end
		end
		readTransport=verify
		layoutTransport=function()
			if count==0 then return end
			local scale=canvas:GetCanvasScale()
			if not scale or scale<=0 then return end
			local parent=map:GetCanvas()
			local width,height=parent:GetWidth()*scale,parent:GetHeight()*scale
			layoutSites(buttons,sites,28)
			local collapsed,update=0
			local level=siteLevel()
			for i=1,count do
				local b,r,group=buttons[i],sites[i]
				if b:GetFrameLevel()~=level then
					b:SetFrameLevel(level)
					waiting=true
					queueRead()
				end
				b.icon:SetSize(28/scale,28/scale)
				for j=1,i-1 do
					local other=sites[j]
					if not buttons[j].joinedTo and r[3]==other[3] and math.abs(r[1]-other[1])*width<28
						and math.abs(r[2]-other[2])*height<28 then group=buttons[j];break end
				end
				if group~=b.joinedTo then
					if group and GameTooltip:IsOwned(group) then update=group
					elseif b.joinedTo and GameTooltip:IsOwned(b.joinedTo) then update=b.joinedTo end
					b.joinedTo=group
				end
				if group then
					collapsed=collapsed+1
					if b:IsShown() then detach(b);b:Hide() end
				elseif not b:IsShown() then b:Show() end
			end
			if grouped~=collapsed then
				grouped=collapsed
				record('routeGroup','observed',count,count-grouped,current)
				waiting=true
				queueRead()
			end
			if update and update:IsShown() then show(update,false) end
		end
		refreshTransport=function(id)
			local rows=id and env.TransportSites[id]
			if not rows or not map:GetCanvas() then
				if current then release() end
				return
			end
			if current and current~=id then release() end
			local first=not current
			current=id
			local previous,invalid,skipped,changed=count,0,0,first
			count=0
			for _,r in ipairs(rows) do
				local art=atlas[r[5]]
				if type(r[1])~='number' or type(r[2])~='number' or not (r[1]>0 and r[1]<1 and r[2]>0 and r[2]<1)
					or not art or not r[3] or not r[4] then invalid=invalid+1
				elseif duplicate(r) or nativeRoute(r,art) then skipped=skipped+1
				else
					count=count+1
					local b=buttons[count]
					if not b then
						b=newSiteButton(hover,leave)
						b:SetScript('OnClick',selectRoute)
						buttons[count]=b
					end
					if b.route~=r then detach(b);changed=true end
					b.route,sites[count]=r,r
					if b.artAtlas~=art[1] or not b.icon:IsShown() or b.artFile and b.icon:GetTextureFileID()~=b.artFile then
						setSiteArt(b,art[1],nil,art)
						changed=true
					end
				end
			end
			for i=previous,count+1,-1 do
				if retire(i) then record('routeRelease','incomplete',0,1,id) end
			end
			if count==0 and waiting then record('routePins','superseded',current,nil,'no custom pins');waiting=nil end
			if changed or previous~=count or previousInvalid~=invalid then
				previousInvalid=invalid
				record('routeRegistration',invalid>0 and 'incomplete' or 'confirmed',#rows,count+skipped,id)
				record('routeSuppression','observed',#rows,skipped,id)
				if count>0 then
					if not waiting then record('routePins','requested',id,count,'geographical map') end
					waiting=true
				end
			end
			layoutTransport()
			if count>0 and (waiting or lastReason) then queueRead() end
		end
	end

	local function hasNativeSite(site,rows)
		for pin in map:EnumeratePinsByTemplate('DungeonEntrancePinTemplate') do
			if pin:IsShown() then
				local info=pin.poiInfo
				local x,y=xy(info and info.position)
				if pin.name==site[3] then return pin end
				if x and math.abs(x-site[1])<.006 and math.abs(y-site[2])<.006 then
					-- The Graveyard and Cathedral are inside the old tolerance.
					-- One native marker may replace at most one mapped door.
					local nearest,distance
					for _,candidate in ipairs(rows) do
						local d=(candidate[1]-x)^2+(candidate[2]-y)^2
						if pin.name==candidate[3] then nearest=candidate;break end
						if not distance or d<distance then nearest,distance=candidate,d end
					end
					if nearest==site then return pin end
				end
			end
		end
	end
	-- Native pins are pooled. Resolve the current site on the click, never
	-- capture the identity assigned when a pin happened to be first observed.
	local nativeHooks
	local function observeEntrance(pin)
		if not interior or not pin.OnMouseClickAction or pin:IsForbidden() or pin:IsProtected() then return end
		if not nativeHooks then nativeHooks=setmetatable({},{__mode='k'}) end
		if nativeHooks[pin] then return end
		nativeHooks[pin]=true
		if levels and pin.CheckShowTooltip then
			hooksecurefunc(pin,'CheckShowTooltip',function(self)
				local tip=GetAppropriateTooltip and GetAppropriateTooltip() or GameTooltip
				if self:IsForbidden() or self:IsProtected() or not self:IsVisible() or not tip:IsOwned(self) or not tip:IsShown() or siteMap~=map:GetMapID() then return end
				local rows=env.InstanceSites[siteMap]
				if not rows or C_CVar and C_CVar.GetCVar('showDungeonEntrancesOnMap')=='0' then return end
				for _,site in ipairs(rows) do
					if hasNativeSite(site,rows)==self then
						levels:BeginTooltip(tip,self)
						levels:Door(tip,site)
						tip:Show()
						levels:EndTooltip(tip)
						return
					end
				end
			end)
		end
		hooksecurefunc(pin,'OnMouseClickAction',function(self,key)
			if key~='LeftButton' or not self:IsVisible() or InCombatLockdown() or siteMap~=map:GetMapID() then return end
			local candidates=env.InstanceSites[siteMap]
			if not candidates or C_CVar and C_CVar.GetCVar('showDungeonEntrancesOnMap')=='0' then return end
			for _,row in ipairs(candidates) do
				if hasNativeSite(row,candidates)==self then
					interior:Entrance(self,row)
					return
				end
			end
		end)
	end
	local function refreshEntrances(id)
		local rows=id and env.InstanceSites[id]
		local setting=rows and C_CVar and C_CVar.GetCVar and C_CVar.GetCVar('showDungeonEntrancesOnMap')
		if setting=='0' then rows=nil end
		local count,missing,native=0,0,0
		if rows and map.GetCanvas and map:GetCanvas() then
			entrances=entrances or {}
			shownSites=shownSites or {}
			wipe(shownSites)
			for _,site in ipairs(rows) do
				local atlas=site[4] and 'Raid' or 'Dungeon'
				local owned=hasNativeSite(site,rows)
				if owned then
					native=native+1
					observeEntrance(owned)
				else
					count=count+1
					local b=entrances[count]
					if not b then
						b=newSiteButton(showInstance,leaveInstance)
						if interior then
							local press
							b:SetScript('OnMouseDown',function(self) press=self.site end)
							b:SetScript('OnClick',function(self)
								local stale=press and press~=self.site
								press=nil
								if not stale and self:IsVisible() and siteMap==map:GetMapID() and not InCombatLockdown() then
									interior:Entrance(self)
								end
							end)
						else
							b:SetScript('OnClick',showInstance)
						end
						entrances[count]=b
					end
					if b.label~=site[3] then
						leaveInstance(b)
						b.label=site[3]
					end
					if b.artAtlas~=atlas or not b.icon:IsShown() or b.artFile and b.icon:GetTextureFileID()~=b.artFile then
						if not setSiteArt(b,atlas,site[4]) then missing=missing+1 end
					end
					b.site=site
					shownSites[count]=site
				end
			end
		end
		for i=count+1,siteCount or 0 do
			local b=entrances[i]
			if b.joinedTo then leaveInstance(b.joinedTo);b.joinedTo=nil end
			b:Hide()
		end
		local state=missing>0 and 'incomplete' or not rows and
				(setting=='0' and 'disabled' or 'no sites') or count+native==#rows and 'buttons prepared' or 'incomplete'
		if id and CPAPI.JournalCheckpoint and (siteCount~=count or siteMap~=id or lastSiteState~=state) then
			CPAPI.JournalCheckpoint('instancePins',state,id,count,missing>0 and 'atlas unavailable' or native)
		end
		siteMap,siteCount,lastSiteState=id,count,state
		if count>0 then
			entranceLayout()
			queueRead()
		end
	end

	local pending,settling
	local function refresh()
		local id, info = displayedGeography()
		if levels then levels:Geography() end
		-- The navigation bar is protected during combat. The cosmetic exploration
		-- layer can still follow native refreshes on its unprotected pin.
		local zone=id
		if forever and not zone and map:IsVisible() and InCombatLockdown() then
			local current=map:GetMapID()
			if geographical(current) then zone=current end
		end
		reveal(zone)
		if env.InstanceSites then refreshEntrances(id) end
		if refreshTransport then refreshTransport(id) end
		if forever and map:IsVisible() and (waitingForLayer or not zone and env.GeographicMaps[map:GetMapID()])
			and not pending and not settling then
			pending=true
			RunNextFrame(function()
				pending=nil
				if not map:IsVisible() then return end
				settling=true
				refresh()
				settling=nil
				if waitingForLayer and CPAPI.JournalCheckpoint then
					CPAPI.JournalCheckpoint('revealReadback','incomplete',map:GetMapID(),nil,'provider pending')
				end
			end)
		end
		-- The smaller quest-log map shares the native canvas, but retains native input.
		if id and not map:IsMaximized() then id=nil end
		if id == active then return end
		generation = generation + 1
		active, choices, index = id, nil, nil
		if id then
			if not bar then create() end
			index = 1
			destination:SetText(info.name)
			bar:Show()
		elseif bar then
			local cursor = env.Cursor
			local node = not InCombatLockdown() and cursor and cursor:GetCurrentNode()
			local returnFocus = node and not node:IsForbidden() and node:GetParent() == bar and cursor:IsShown()
			bar:Hide()
			if returnFocus then
				-- Let Blizzard finish releasing/acquiring pins before resolving hover.
				local revision = generation
				RunNextFrame(function()
					if revision ~= generation or InCombatLockdown() or not cursor:IsShown() then return end
					local current = cursor:GetCurrentNode()
					if not current or current == node then cursor:Refresh() end
				end)
			end
		end
	end
	if canvas.CreateZoomLevels then
		hooksecurefunc(canvas,'CreateZoomLevels',function()
			if waitingForLayer and not pending then
				waitingForLayer=nil
				RunNextFrame(refresh)
			end
		end)
	end
	local function updateView(event)
		refresh()
		if interior then interior:Sync(event) end
	end
	map:HookScript('OnSizeChanged',function() updateView('resize') end)
	map:HookScript('OnShow',function() updateView('open') end)
	map:HookScript('OnHide',function() updateView('close') end)
	hooksecurefunc(map,'SetMapID',function() updateView('map') end)
	if forever then
		if map.RefreshAllDataProviders then hooksecurefunc(map,'RefreshAllDataProviders',refresh) end
		if map.AddDataProvider then hooksecurefunc(map,'AddDataProvider',function(_,provider)
			if map:IsVisible() and provider and provider.pin and provider.pin.RefreshOverlays then refresh() end
		end) end
		if map.OnCanvasScaleChanged then hooksecurefunc(map,'OnCanvasScaleChanged',function()
			if not map:IsVisible() then return end
			local id=map:GetMapID()
			if waitingForLayer or art and canvas.zoomLevels and canvas.zoomLevels[1] and canvas:GetCurrentLayerIndex()~=layer
				or not InCombatLockdown() and id~=siteMap then refresh()
			else
				entranceLayout()
				if layoutTransport then layoutTransport() end
			end
		end) end
	elseif map.OnCanvasScaleChanged then hooksecurefunc(map,'OnCanvasScaleChanged',refresh) end
	env.db:RegisterCallback('Settings/revealUnexploredMap',refresh)
	local events = CreateFrame('Frame')
	events:RegisterEvent('PLAYER_ENTERING_WORLD')
	events:RegisterEvent('MAP_EXPLORATION_UPDATED')
	events:RegisterEvent('PLAYER_REGEN_DISABLED')
	events:RegisterEvent('PLAYER_REGEN_ENABLED')
	if forever then
		if levels then events:RegisterEvent('PLAYER_LEVEL_UP') end
		events:RegisterEvent('ZONE_CHANGED_NEW_AREA')
		if interior then
			events:RegisterEvent('ZONE_CHANGED')
			events:RegisterEvent('ZONE_CHANGED_INDOORS')
			events:RegisterEvent('PLAYER_LEAVING_WORLD')
			if env.CreateInteriorBosses then
				events:RegisterEvent('BOSS_KILL')
				events:RegisterEvent('ENCOUNTER_END')
				events:RegisterEvent('UPDATE_INSTANCE_INFO')
			end
		end
		events:RegisterEvent('CVAR_UPDATE')
	end
	events:SetScript('OnEvent', function(_,event,key,...)
		if levels then
			if event=='PLAYER_LEVEL_UP' then
				levels:Player(key)
				if not map:IsVisible() then return end
				for i=1,siteCount or 0 do
					local button=entrances[i]
					if button:IsVisible() and GameTooltip:IsOwned(button) and GameTooltip:IsShown() then siteTooltip(button);return end
				end
				local tip=GetAppropriateTooltip and GetAppropriateTooltip() or GameTooltip
				local pin=tip.GetOwner and tip:GetOwner()
				if pin and nativeHooks and nativeHooks[pin] and not pin:IsForbidden() and not pin:IsProtected() and pin.CheckShowTooltip and tip:IsShown() and not InCombatLockdown() then
					pin:CheckShowTooltip()
				end
				return
			elseif event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_LEAVING_WORLD' then
				levels.leaving=event=='PLAYER_LEAVING_WORLD'
				levels:Player()
			end
		end
		if interior and (event=='BOSS_KILL' or event=='ENCOUNTER_END' or event=='UPDATE_INSTANCE_INFO') then
			return interior:Sync(event,key,...)
		end
		if event=='CVAR_UPDATE' and key~='showDungeonEntrancesOnMap' then return end
		if interior then interior:Sync(event) end
		if event~='ZONE_CHANGED' and event~='ZONE_CHANGED_INDOORS' and event~='PLAYER_LEAVING_WORLD' and map:IsVisible() then refresh() end
	end)
	if interior and map:IsVisible() then updateView('open') end
	EventRegistry:RegisterCallback('WorldMapMaximized', refresh, events)
	EventRegistry:RegisterCallback('WorldMapMinimized', refresh, events)
	if env.PortalSites and C_AreaPoiInfo and C_Map.GetUserWaypoint and C_QuestLog and UiMapPoint then
		map:HookScript('OnShow',portalRefresh);map:HookScript('OnHide',portalRefresh)
		map:HookScript('OnSizeChanged',portalLayout)
		hooksecurefunc(map,'SetMapID',portalRefresh)
		if map.OnCanvasScaleChanged then hooksecurefunc(map,'OnCanvasScaleChanged',portalLayout) end
		env.db:RegisterCallback('Settings/showMissingPortals',portalRefresh)
		local pe=CreateFrame('Frame')
		for _,ev in ipairs({'AREA_POIS_UPDATED','QUEST_TURNED_IN','QUEST_ACCEPTED','QUEST_REMOVED','GARRISON_TALENT_COMPLETE','COVENANT_CHOSEN','PLAYER_LEVEL_UP','PLAYER_ENTERING_WORLD','PLAYER_REGEN_ENABLED','PLAYER_REGEN_DISABLED'}) do pe:RegisterEvent(ev) end
		pe:SetScript('OnEvent',function() if map:IsVisible() then portalRefresh() end end)
		portalRefresh()
	end
	refresh()
end)
