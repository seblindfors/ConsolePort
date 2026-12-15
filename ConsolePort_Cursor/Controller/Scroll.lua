---------------------------------------------------------------
-- Scroll management
---------------------------------------------------------------
-- Handles centered, interpolated and manual scrolling
-- of scroll frames and scroll boxes. The keyword "super" is
-- used to refer to a candidate scroll frame or scroll box that
-- is above the node in the hierarchy by one or more levels.

local Scroll, Node, Clamp, env, db =
	CreateFrame('Frame', '$parentUIScrollHandler', ConsolePort),
	LibStub('ConsolePortNode'),
	Clamp, CPAPI.GetEnv(...);

---------------------------------------------------------------
-- Auto-scrolling
---------------------------------------------------------------
local public = scrubsecretvalues or function(...) return ... end

local function scrollGeometry(node, super)
	if InCombatLockdown() or not Node.IsRelevant(node) or not Node.IsRelevant(super) then return end
	local content = super:GetScrollChild()
	local parent, rowOwner, rowData = node
	while parent and parent ~= content do
		if parent:IsForbidden() then return end
		if not rowOwner and type(parent.GetElementData) == 'function' then
			rowOwner, rowData = parent, parent:GetElementData()
			if issecretvalue and issecretvalue(rowData) then return end
		end
		parent = parent:GetParent()
	end
	if not parent then return end
	local _, center = public(super:GetCenter())
	local _, y = Node.GetCenter(node)
	local scale = public(super:GetEffectiveScale())
	local current, range = public(super:GetVerticalScroll(), super:GetVerticalScrollRange())
	if center and y and scale and scale > 0 and current and range and range >= 0 then
		local units = UIParent:GetEffectiveScale() / scale
		return current, range, center, y * units, units, rowOwner, rowData, content
	end
end

function Scroll:To(node, super, prev, force)
	self:StopAnimation()
	if InCombatLockdown() or not Node.IsRelevant(super) or not Node.IsRelevant(node) then return end
	if self:IsValidScrollFrame(super) then
		local current, range, center, y, units, owner, data, content = scrollGeometry(node, super)
		if not current then return end
		local previous = y
		if prev then
			local _, py = Node.GetCenter(prev)
			previous = py and py * units
		end
		local target = self:GetVerticalScrollTarget(current, center, y, previous, force, range)
		if current ~= target then
			self.node, self.viewport = node, super
			self.rowOwner, self.rowData, self.content = owner, data, content
			self.start, self.elapsed = current, 0
			self:SetScript('OnUpdate', self.Advance)
		end
	elseif self:IsValidScrollBox(super) then
		local index = self:GetScrollBoxElementDataIndex(super, node)
		if index then
			if CPAPI.IsRetailVersion and HonorFrame and super == HonorFrame.SpecificScrollBox then
				-- Keep visible rows in place. Centering can recycle a focused PvP row.
				super:ScrollToElementDataIndex(index, ScrollBoxConstants.AlignNearest)
			else
				super:ScrollToElementDataIndex(index)
			end
		end
	end
end

function Scroll:GetVerticalScrollTarget(currVert, scrollY, nodeY, prevY, force, maxVert)
	return Clamp(self:GetScrollTarget(currVert, scrollY, nodeY, prevY, force), 0, maxVert)
end

function Scroll:GetScrollTarget(curr, scrollPos, nodePos, prevPos, force)
	local new = curr + (scrollPos - nodePos)
	if force or not tonumber(prevPos) or (new > curr) ~= (nodePos > prevPos) then
		return new;
	end
	return curr;
end

function Scroll:IsValidScrollFrame(super)
	-- HACK: make sure this isn't a hybrid scroll frame
	return super:IsObjectType('ScrollFrame') and
		super:GetScript('OnLoad') ~= HybridScrollFrame_OnLoad;
end

function Scroll:IsValidScrollBox(super)
	return rawget(super, 'ScrollToElementDataIndex')
end

function Scroll:GetImmediateScrollTargetNode(super, node)
	local scrollTarget = super:GetScrollTarget()
	while node and not node:IsForbidden() do
		local parent = node:GetParent()
		if parent and parent == scrollTarget then return node end
		node = parent
	end
end

function Scroll:GetScrollBoxElementDataIndex(super, node)
	node = self:GetImmediateScrollTargetNode(super, node)
	if not node then return end;
	local getter = rawget(node, 'GetElementDataIndex')
	if not getter then return end;
	local ok, index = pcall(getter, node)
	index = public(index)
	return ok and type(index) == 'number' and index > 0 and index;
end

---------------------------------------------------------------
-- Interpolated scrolling
---------------------------------------------------------------
function Scroll:StopAnimation()
	if not self.viewport then return end
	self:SetScript('OnUpdate', nil)
	self.node, self.viewport = nil, nil
	self.rowOwner, self.rowData, self.content = nil, nil, nil
end

function Scroll:Advance(elapsed)
	local super = self.viewport
	if not super then return end
	if env.Cursor:GetCurrentNode() ~= self.node then return self:StopAnimation() end
	local current, range, center, y, _, owner, data, content = scrollGeometry(self.node, super)
	if not current or owner ~= self.rowOwner or data ~= self.rowData or content ~= self.content then
		return self:StopAnimation()
	end
	self.elapsed = self.elapsed + elapsed
	local progress = math.min(self.elapsed / .11, 1)
	local target = Clamp(current + center - y, 0, range)
	local value = Clamp(InterpolatorUtil.InterpolateEaseOut(self.start, target, progress), 0, range)
	if progress == 1 then self:StopAnimation() end
	if value ~= current then super:SetVerticalScroll(value) end
end

---------------------------------------------------------------
-- Scroll controller
---------------------------------------------------------------
function env.NavigationRepeatInterval(base, held)
	-- Honor a faster configured repeat. Accelerate one step at a time,
	-- never catching up with a burst after a slow frame.
	return math.max(math.min(base,.065),base/(1+math.min(2,math.max(0,held-.55))))
end

local ScrollControllerPrimitive, ScrollProxyMixin = ScrollControllerMixin, {};

function ScrollProxyMixin:Execute()
	local parent = self:GetParent();
	local super = parent.ActiveController;
	if not InCombatLockdown() and super and Node.IsRelevant(super) then
		parent:StopAnimation()
		env.ExecuteScript(super, 'OnMouseWheel', self.Delta)
	end
end

function ScrollProxyMixin:OnClick(_, down)
	if down then
		local owner = self:GetParent().ActiveController
		if not owner or InCombatLockdown() then return end
		self:Execute()
		if self:GetParent().ActiveController ~= owner then return end
		self.repeatHeld=0
		self.timer = -db('UIholdRepeatDelayFirst');
		self.ticker = db('UIholdRepeatDelay');
	end
	self:SetScript('OnUpdate', down and self.OnUpdate or nil)
end

function ScrollProxyMixin:OnUpdate(elapsed)
	self.timer = self.timer + elapsed;
	self.repeatHeld=self.repeatHeld+elapsed
	if self.timer > env.NavigationRepeatInterval(self.ticker,self.repeatHeld) then
		self.timer = 0;
		self:Execute()
	end
end

for direction, ProxyButton in pairs({
	Up   = Mixin(CreateFrame('Button', '$parentProxyUp', Scroll),   ScrollProxyMixin, { Delta = ScrollControllerPrimitive.Directions.Increase });
	Down = Mixin(CreateFrame('Button', '$parentProxyDown', Scroll), ScrollProxyMixin, { Delta = ScrollControllerPrimitive.Directions.Decrease });
}) do Scroll[direction] = ProxyButton;
	ProxyButton:SetScript('OnClick', ProxyButton.OnClick)
	ProxyButton:RegisterForClicks('AnyUp', 'AnyDown')
end

function Scroll:SetController(controller)
	if self.ActiveController ~= controller then
		self.Up:SetScript('OnUpdate', nil)
		self.Down:SetScript('OnUpdate', nil)
		self.ActiveController = controller
	end
end

function Scroll:Release()
	self:StopAnimation()
	self:SetController(nil)
end

db:RegisterCallback('OnControllerDisconnected', Scroll.Release, Scroll)

function Scroll:GetScrollButtonsForController(node, super)
	if node and env.InteriorFocus and (node==env.InteriorFocus or node.InteriorMapOwner==env.InteriorFocus) then
		self:SetController(env.InteriorFocus)
		return self.Up, self.Down
	end
	if self:IsValidScrollController(super) then
		self:SetController(super)
		return self.Up, self.Down;
	end
	-- We're at most two levels deep (thumb or up/down buttons),
	-- so we want to find the first scroll controller in the hierarchy.
	local depth, parent = 2, node:GetParent();
	while parent and depth > 0 do
		if self:IsValidScrollController(parent) then
			self:SetController(parent)
			return self.Up, self.Down;
		end
		depth, parent = depth - 1, parent:GetParent();
	end
	self:SetController(nil)
end

function Scroll:IsValidScrollController(super)
	return super and Node.IsRelevant(super) and super:GetScript('OnMouseWheel') == ScrollControllerPrimitive.OnMouseWheel;
end