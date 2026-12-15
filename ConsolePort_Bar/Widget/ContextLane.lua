-- Layout only. Buttons retain their original parents, scripts, alpha and bindings.
local _, env = ...
local lane = CreateFrame('Frame', 'ConsolePortContextLane', UIParent, 'SecureHandlerBaseTemplate')
lane:SetSize(236, 24)
lane:SetClampedToScreen(true)
local queue
local function fallback()
	lane:ClearAllPoints()
	lane:SetPoint('BOTTOM', UIParent, 'BOTTOM', 0, 174)
end
fallback()

function env:SetContextAnchor(button)
	self.contextAnchor = button
	if queue then queue() end
	if not button then return fallback() end
	lane:ClearAllPoints()
	lane:SetPoint('BOTTOMLEFT', button, 'TOP', 3, 28)
end

-- Position independent cells so native visibility changes can compact the row
-- in combat without moving a Blizzard button or running insecure layout code.
lane:Execute([[entries = newtable()]])
lane:SetAttribute('arrange', [[
	local index = 0
	for _, entry in ipairs(entries) do
		if entry.active and (entry.reserved or entry.button:IsVisible()) then
			if entry.index ~= index then
				entry.cell:ClearAllPoints()
				entry.cell:SetPoint('BOTTOMLEFT', self, 'BOTTOMLEFT', index * 24, 0)
				entry.index = index
			end
			index = index + 1
		end
	end
]])
local registered = {}
function CPAPI.IsDockedContextControl(frame)
	return registered[frame] ~= nil
end
local arrange = [[control:RunAttribute('arrange')]]
function env:DockContext(button, order, row)
	if not button or not button:GetParent() or button:IsForbidden() or InCombatLockdown() then return end
	local width = button:GetWidth()
	if row then width = 52 end
	if not width or width <= 0 then return end
	local item = registered[button]
	if not item then
		local cell = CreateFrame('Frame', nil, lane, 'SecureHandlerBaseTemplate')
		cell:SetSize(20,20)
		cell:SetPoint('BOTTOMLEFT')
		local _, protected = button:IsProtected()
		item = {cell=cell, scale=button:GetScale(), row=row}
		registered[button] = item
		lane:SetFrameRef('button', button)
		lane:SetFrameRef('cell', cell)
		lane:Execute(([[
			local e = newtable()
			e.button = self:GetFrameRef('button')
			e.cell = self:GetFrameRef('cell')
			e.order = %d
			e.reserved = %s
			local i = #entries + 1
			while i > 1 and entries[i-1].order > e.order do
				entries[i] = entries[i-1]
				i = i - 1
			end
			entries[i] = e
		]]):format(order,protected and 'false' or 'true'))
		if protected then
			lane:WrapScript(button, 'OnShow', arrange)
			lane:WrapScript(button, 'OnHide', arrange)
		end
	end
	if item.row then width=52 end
	local scale = 20 * lane:GetEffectiveScale() / (width * button:GetParent():GetEffectiveScale())
	if math.abs(button:GetScale()-scale) > .0001 then button:SetScale(scale) end
	local point, relative = button:GetPoint()
	local anchor = item.row and 'LEFT' or 'CENTER'
	if point ~= anchor or relative ~= item.cell or button:GetNumPoints() ~= 1 then
		button:ClearAllPoints()
		button:SetPoint(anchor,item.cell,anchor,0,0)
	end
	if not item.active then
		item.active = true
		lane:SetFrameRef('button', button)
		lane:Execute([[for _,e in ipairs(entries) do if e.button == self:GetFrameRef('button') then e.active=true end end
			self:RunAttribute('arrange')]])
	end
end

function env:UndockContext(button)
	local item = registered[button]
	if not item or not item.active then return end
	item.active = false
	button:SetScale(item.scale)
	lane:SetFrameRef('button', button)
	lane:Execute([[for _,e in ipairs(entries) do if e.button == self:GetFrameRef('button') then e.active=false end end
		self:RunAttribute('arrange')]])
end

-- Native action bars may rebuild their anchors on form or Edit Mode changes.
local queued, nativeHooked
local function refresh()
	queued = nil
	if InCombatLockdown() then lane:RegisterEvent('PLAYER_REGEN_ENABLED'); return end
	lane:UnregisterEvent('PLAYER_REGEN_ENABLED')
	if not nativeHooked and CPAPI.ObserveBarSetup then CPAPI.ObserveBarSetup(StanceBar,'before') end
	for i=1,NUM_STANCE_SLOTS or 10 do
		env:DockContext(StanceBar and StanceBar.actionButtons and StanceBar.actionButtons[i] or _G['StanceButton'..i] or _G['ShapeshiftButton'..i], 40+i)
	end
	env:DockContext(ExtraActionButton1, 70)
	if StanceBar and StanceBar.UpdateGridLayout and not nativeHooked then
		nativeHooked=true
		hooksecurefunc(StanceBar,'UpdateGridLayout',queue)
		if CPAPI.ObserveBarSetup then CPAPI.ObserveBarSetup(StanceBar,'after') end
	end
	local zone = ZoneAbilityFrame
	-- Anchor the native horizontal container before its pooled buttons exist.
	-- Newly granted zone abilities then inherit the position even during combat.
	if zone and zone.SpellButtonContainer then
		env:DockContext(zone.SpellButtonContainer,120,true)
		if registered[zone.SpellButtonContainer] and zone.Style and zone.Style:GetAlpha()~=0 then zone.Style:SetAlpha(0) end
	end
	-- Reserve the possible span even for controls first shown during combat.
	-- Scale in UIParent units only when a narrow viewport needs it.
	local count=0
	for button,item in pairs(registered) do
		if item.active then
			count=count+(item.row and math.max(1,math.ceil(button:GetWidth()/52)) or 1)
		end
	end
	local left=env.contextAnchor and env.contextAnchor:GetCenter()
	local screen=UIParent:GetWidth()
	if screen and screen>0 and count>0 then
		local origin=left and left*env.contextAnchor:GetEffectiveScale()/UIParent:GetEffectiveScale()+3 or screen/2-118
		lane:SetScale(math.min(1,math.max(24,screen-origin-4)/(count*24)))
	end
	for button,item in pairs(registered) do
		if item.active then env:DockContext(button,0,item.row) end
	end
	lane:Execute([[self:RunAttribute('arrange')]])
end
queue = function()
	if queued then return end
	queued = true
	RunNextFrame(refresh)
end
env.QueueContextLayout = queue
lane:SetScript('OnEvent', queue)
CPAPI.RegisterFrameForEvents(lane,{'PLAYER_ENTERING_WORLD','UPDATE_SHAPESHIFT_FORMS','SPELLS_CHANGED','UPDATE_EXTRA_ACTIONBAR','UI_SCALE_CHANGED','DISPLAY_SIZE_CHANGED'})
if EventRegistry then EventRegistry:RegisterCallback('EditMode.Exit',queue,lane) end
