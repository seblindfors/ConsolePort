
local _, db = ...;
local Cursor = db:Register('Secure', db.Nav(ConsolePortSecureCursor));

---------------------------------------------------------------
-- Registration of a secure cursor user frame
---------------------------------------------------------------
function Cursor:RegisterUser(user)
	self:WrapScript(user, 'OnShow', [[
		local parent = owner:GetParent();
		if (parent ~= self) then
			prevowner = parent;
			prevpoint = newtable(owner:GetPoint())
		end
		owner:ClearAllPoints()
		owner:SetParent(self)
		owner:SetFrameLevel(10000)
		owner:Run(ToggleCursor, true)
	]])
	self:WrapScript(user, 'OnHide', [[
		if owner:GetParent() ~= self then return end
		owner:Run(ToggleCursor, false)
		if prevowner then
			owner:ClearAllPoints()
			owner:SetParent(prevowner)
			if next(prevpoint) then
				owner:SetPoint(unpack(prevpoint))
			end
			prevowner, prevpoint = nil, nil;
		end
	]])
end

---------------------------------------------------------------
-- Navigation and input
---------------------------------------------------------------
Cursor:CreateEnvironment({
	ToggleCursor = [[
		enabled = ...;

		if enabled then
			self::SetBaseBindings()
			self::RefreshSelection()
			self:Show()
		else
			self::ClearHighlight()
			curnode, oldnode, selectedItem = nil, nil, nil
			wipe(CACHE)
			wipe(NODES)
			layers::ReleaseAll(OWNER)
			self:Hide()
		end
	]];
	RefreshSelection = [[
		local itemsChanged = ...
		wipe(CACHE)
		wipe(NODES)
		CACHE[self] = true
		self::UpdateNodes()
		if itemsChanged and selectedItem then
			self::ClearHighlight()
			for node in pairs(NODES) do
				if node:IsVisible() and node:GetAttribute('quickMenuItemID') == selectedItem then
					curnode = node
					self::PostNodeSelect()
					return
				end
			end
		elseif curnode and NODES[curnode] and curnode:IsVisible() then
			return
		else
			self::ClearHighlight()
		end
		curnode, oldnode = nil, nil
		self::SelectNewNode(0)
	]];
	Rebind = [[
		layers::ReleaseAll(OWNER)
		self::SetBaseBindings()
		self::ToggleClickBindings(true)
	]];
	ToggleClickBindings = [[
		local enabled = ...;

		local user = self:GetParent()
		local target = enabled and curnode and curnode:GetName();
		if target then
			for clickID, buttonID in pairs(CLICKS) do
				local button = user:GetAttribute(clickID) or buttonID;
				layers::Claim(OWNER, 'NAV', button, 'click', target, clickID)
			end
		else
			for clickID, buttonID in pairs(CLICKS) do
				local button = user:GetAttribute(clickID) or buttonID;
				layers::Release(OWNER, button)
			end
		end
	]];
	PostNodeSelect = [[
		selectedItem = curnode and curnode:GetAttribute('quickMenuItemID')
		if curnode then
			self:ClearAllPoints()
			self:SetPoint('TOPLEFT', curnode, 'CENTER', 0, 0)
			self::ToggleClickBindings(true)
			self:::CallScript('OnEnter', curnode:GetName())
			local secureOnEnterScript = curnode:GetAttribute('OnEnter')
			if secureOnEnterScript then
				self:RunFor(curnode, secureOnEnterScript)
			end
		else
			self::ToggleClickBindings(false)
		end
	]];
	ClearHighlight = [[
		if curnode then
			self:::CallScript('OnLeave', curnode:GetName())
			local secureOnLeaveScript = curnode:GetAttribute('OnLeave')
			if secureOnLeaveScript then
				self:RunFor(curnode, secureOnLeaveScript)
			end
		end
	]];
	SetNodeByName = [[
		local name = ...
		self::UpdateNodes()
		for node in pairs(NODES) do
			if node:GetName() == name then
				curnode = node;
				self::SelectNewNode(0)
				return;
			end
		end
	]];
})

Cursor:Wrap('PreClick', [[
	self::ClearHighlight()
	self::SelectNewNode(button)
	self:CallMethod('Chime')
]])

Cursor:Run([[
	CLICKS = {};
	CLICKS.LeftButton   = 'PAD1';
	CLICKS.RightButton  = 'PAD3';
	CLICKS.MiddleButton = 'PAD4';
]])

function Cursor:OnDataLoaded()
	self:SetAttribute('wrapDisable', db('UIWrapDisable'))
	return CPAPI.KeepMeForLater;
end

db:RegisterSafeCallbacks(Cursor.OnDataLoaded, Cursor,
	'OnDataLoaded',
	'Settings/UIWrapDisable'
);

function Cursor:CallScript(scriptID, name)
	local widget = _G[name];
	local script = widget and widget:GetScript(scriptID)
	if script then
		script(widget)
	end
end

---------------------------------------------------------------
-- Frontend
---------------------------------------------------------------
function Cursor:Chime()
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON, 'Master', false, false)
end
