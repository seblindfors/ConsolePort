local _, env = ...;
---------------------------------------------------------------
local CommonWidget = setmetatable({}, GetFrameMetatable());
env.CommonWidgetMixin = CommonWidget;
---------------------------------------------------------------
local CommonHandlers = {
	height = CommonWidget.SetHeight;
	level  = CommonWidget.SetFrameLevel;
	point  = CommonWidget.ClearAllPoints;
	scale  = CommonWidget.SetScale;
	strata = CommonWidget.SetFrameStrata;
	width  = CommonWidget.SetWidth;
};

function CommonWidget:SetCommonProps(props)
	for key, handler in pairs(CommonHandlers) do
		if ( props[key] ~= nil ) then
			handler(self, props[key]);
		end
	end
	if props.pos then
		local info = props.pos;
		self:ClearAllPoints()
		self:SetAttribute('offsetscale', info.offsetscale)
		self:SetPoint(info.point, UIParent, info.relPoint or info.point, info.x, info.y)
		if info.strata then
			self:SetFrameStrata(info.strata)
		end
		if info.level then
			self:SetFrameLevel(info.level)
		end
	end
	self.props = props;
end

---------------------------------------------------------------
local DynamicWidget = {};
env.DynamicWidgetMixin = DynamicWidget;
---------------------------------------------------------------
local NESTING_LEVEL = 1; -- How deep to register callbacks

local function flushPropertyChanges(widget)
	local queue = widget.pendingProps
	if not queue then return end
	widget.pendingProps = nil
	widget:RefreshDynamicCallbacks()
	for _, change in ipairs(queue) do
		local source = change.source
		if widget.dynamicEvents and widget.dynamicEvents[source.event] == source then
			widget:OnPropsChanged(unpack(change, 1, change.n))
		end
	end
end

local function dispatchProperty(widget, sub, key, ...)
	if not widget.dynamicEvents or widget.dynamicEvents[sub.event] ~= sub then return end
	local queue = widget.pendingProps
	local inCombat = InCombatLockdown()
	if not inCombat and not queue then
		widget:RefreshDynamicCallbacks()
		if widget.dynamicEvents[sub.event] == sub then return widget:OnPropsChanged(key, ...) end
		return
	end

	-- Ordinary edits rebuild from current props. Keep mover and highlight requests
	-- separate so a pointer event cannot displace a pending layout update.
	local kind = (key == 'OnMoveStart' or key == 'OnHighlight') and key or false
	if not queue then
		queue = {}
		widget.pendingProps = queue
		widget.flushDynamicProps = widget.flushDynamicProps or GenerateClosure(flushPropertyChanges, widget)
		env:RunSafe(widget.flushDynamicProps)
	end
	for i = #queue, 1, -1 do
		if queue[i].source == sub and queue[i].kind == kind then
			table.remove(queue, i)
			break
		end
	end
	queue[#queue + 1] = {source = sub, kind = kind, n = 1 + select('#', ...), key, ...}
	if not inCombat then flushPropertyChanges(widget) end
end

function DynamicWidget:SetDynamicCallbacks(props, level)
	local event = tostring(props)
	local sub = self.dynamicEvents[event]
	if not sub then
		sub = {event = event}
		self.dynamicEvents[event] = sub
		env:RegisterCallback(event, dispatchProperty, self, sub)
	end
	sub.current = true
	if level == 0 then return end;
	for _, datapoint in pairs(props) do
		if type(datapoint) == 'table' then
			self:SetDynamicCallbacks(datapoint, level - 1)
		end
	end
end

function DynamicWidget:ClearDynamicCallbacks()
	if not self.dynamicEvents then return end
	for event in pairs(self.dynamicEvents) do
		env:UnregisterCallback(event, self)
	end
	self.dynamicEvents = nil
	if self.pendingProps then wipe(self.pendingProps); self.pendingProps = nil end
end

function DynamicWidget:SetDynamicProps(props)
	if self.props ~= props then self:ClearDynamicCallbacks() end
	if self.SetCommonProps then
		self:SetCommonProps(props)
	end
	self.props = props;
	self.dynamicEvents = self.dynamicEvents or {}
	self:RefreshDynamicCallbacks()
end

function DynamicWidget:RefreshDynamicCallbacks()
	self:SetDynamicCallbacks(self.props, self:GetPropNestingLevel())
	for event, sub in pairs(self.dynamicEvents) do
		if not sub.current then
			env:UnregisterCallback(event, self)
			self.dynamicEvents[event] = nil
		else
			sub.current = nil
		end
	end
end

function DynamicWidget:OnPropsChanged(key, value)
	-- Implement in child
	CPAPI.Log('Config changed '..tostring(key)..' to '..tostring(value)..' but it was not handled.');
end

function DynamicWidget:GetPropNestingLevel()
	return NESTING_LEVEL;
end

---------------------------------------------------------------
local MovableWidget = {OnPropsUpdated = DynamicWidget.OnPropsChanged};
env.MovableWidgetMixin = MovableWidget;
---------------------------------------------------------------

function MovableWidget:OnPropsChanged(key, ...)
	if ( key == 'OnMoveStart' ) then
		return env:TriggerEvent('OnMoveFrame', self:GetMoveTarget(), ..., self:GetSnapSize())
	end
	if ( key == 'OnHighlight' ) then
		return env:TriggerEvent('OnHighlightFrame', self:GetMoveTarget(), ...)
	end
	return self:OnPropsUpdated(key, ...);
end

function MovableWidget:GetMoveTarget()
	return self; -- Implement in child
end

function MovableWidget:GetSnapSize()
	return self.snapToPixels or 1; -- Implement in child
end

---------------------------------------------------------------
local AnimatedWidgetMixin = { FadeIn = env.db.Alpha.FadeIn };
env.AnimatedWidgetMixin = AnimatedWidgetMixin;
---------------------------------------------------------------

local Clamp, tonumber = Clamp, tonumber;
function AnimatedWidgetMixin:OnAttributeChanged(attribute, value)
	if ( attribute == 'alpha' ) then
		local time = (self.props.transition or 50) * 0.001;
		local target = (tonumber(value) or 100) * 0.01;
		self:FadeIn(time, self:GetAlpha(), Clamp(target, 0, 1))
	elseif ( attribute == 'scale' ) then
		local scale = (tonumber(value) or 100) * 0.01;
		if self.useOffsetScale then
			local relScale = 1 / scale;
			local point, relFrame, relPoint = self:GetPoint()
			CPAPI.Index(self).SetPoint(self,
				point, relFrame, relPoint,
				self.x * relScale, self.y * relScale
			);
		end
		self:SetScale(scale)
	elseif ( attribute == 'offsetscale' ) then
		self.useOffsetScale = value;
	end
end

function AnimatedWidgetMixin:OnDriverChanged()
	local driver = self.props.opacity;
	if driver then
		env.db.Layers:RegisterAttributeDriver(self, 'alpha', env.ConvertDriver(driver))
	end

	driver = self.props.rescale;
	if driver then
		env.db.Layers:RegisterAttributeDriver(self, 'scale', env.ConvertDriver(driver))
	end
end

function AnimatedWidgetMixin:SetPoint(point, relFrame, relPoint, x, y)
	self.x, self.y = x, y;
	CPAPI.Index(self).SetPoint(self, point, relFrame, relPoint, x, y)
end

---------------------------------------------------------------
env.ConfigurableWidgetMixin = CreateFromMixins(
	CommonWidget,
	DynamicWidget,
	MovableWidget
);
---------------------------------------------------------------
