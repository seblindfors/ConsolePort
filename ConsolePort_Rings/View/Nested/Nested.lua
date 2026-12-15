local env, db, Container = CPAPI.GetEnv(...); Container = env.Frame;
---------------------------------------------------------------
local Ring = {
---------------------------------------------------------------
	relScale = 1 / .75;
	offScale = .75;
};

local function HideContainer(hidden)
	db.Alpha.Cancel(Container)
	Container:SetAlpha(hidden and 0 or 1)
	Container.ActiveSlice:SetIgnoreParentAlpha(hidden)
	Container.Arrow:SetIgnoreParentAlpha(hidden)
end

function Ring:OnLoad()
	self.iconsOnlyPreview=true
	self.skipRingPresentation=true
	self:SetFrameLevel(100)
	self:SetIgnoreParentAlpha(true)
	env:RegisterCallback('OnSelectionChanged', self.OnSelectionChanged, self)
end

function Ring:OnHide()
	self:SetScript('OnUpdate', nil)
	self:ReleaseAll()
	self:ClearAllPoints()
	self:ClearOwner()
	HideContainer(false)
end

function Ring:OnShow()
	self:SetScale(self.offScale)
	self:SetSliceTextSize(self.relScale * Container:GetSliceTextSize())
	HideContainer(true)
end

function Ring:OnSelectionChanged(reportData)
	if reportData and reportData.ring and self:IsShown() then self:Hide() end
end

function Ring:SetOwner(owner)
	-- GetCenter is in each frame's own effective scale and slices are
	-- scaled by the secure layout, so convert both through screen pixels
	-- before expressing the offset in this ring's (offScale) units.
	local containerScale, ownerScale = Container:GetEffectiveScale(), owner:GetEffectiveScale();
	local ringScale = containerScale * self.offScale;
	local pX, pY = Container:GetCenter()
	local oX, oY = owner:GetCenter()
	owner:SetIgnoreParentAlpha(true)
	self:SetAlpha(1)

	self:ClearAllPoints()
	self:SetPoint('CENTER', Container, 'CENTER',
		(oX * ownerScale - pX * containerScale) / ringScale,
		(oY * ownerScale - pY * containerScale) / ringScale
	);
	self.owner = owner;
	self:Show()

end

function Ring:ClearOwner()
	if self.owner then
		self.owner:SetIgnoreParentAlpha(false)
		self.owner = nil;
	end

end

function Ring:SetData(owner, data)
	if not data then return self:Hide() end;
	local size = self:GetParent():GetSize();
	self:SetSize(size, size)
	if self:Mock(data) then
		self:SetSliceTextAlpha(0)
		self:ClearOwner()
		self:SetOwner(owner)
	end
end

---------------------------------------------------------------
-- Observer
---------------------------------------------------------------
env:RegisterCallback('OnButtonFocus', function(self, button, focused)
	if button:IsOwned(self.NestedRing) then return end;
	if not focused and self.NestedRing and self.NestedRing.owner==button then
		self.NestedRing:Hide()
	end
	if focused then
		if self.NestedRing and self.NestedRing.owner==button and self.NestedRing:IsShown() then return end
		if not button:IsCustomType() then return end;
		local data = button:RunCustom('focus')
		if not data or ( data.type ~= self.Attributes.NestedRing ) then return end;

		if not self.NestedRing then
			self.NestedRing = env:CreateMockRing('$parentNested', self.Frame)
			self.NestedRing:Hide()
			CPAPI.SpecializeOnce(self.NestedRing, Ring)
		end
		local id=Container:GetSetForBindingSuffix(data.ring)
		local set=id=='Addons' and self:GetAvailableSets(true).Addons or nil
		if id=='~ContextEmotes' then set=self.EmoteEntries and self.EmoteEntries[self.Frame:GetAttribute('emoteSet') or '~emoteGeneral']
		elseif self.Toys and type(id)=='string' and (id=='~Toys' or id:match('^~toys%d+$')) then
			local start=Container:GetAttribute('toyStart') or '~toys1'
			set=self.Toys.pages[tonumber(id:match('%d+$') or start:match('%d+$')) or 1]
		elseif self.EquipmentSets and type(id)=='string' and (id=='~Equipment' or id:match('^~gear%d+$')) then
			local start=Container:GetAttribute('gearStart') or '~gear1'
			set=self.EquipmentSets.pages[tonumber(id:match('%d+$') or start:match('%d+$')) or 1]
		elseif self.Wardrobe and type(id)=='string' and (id=='~Wardrobe' or id:match('^~wardrobe%d+$')) then
			set=self.Wardrobe.pages[tonumber(id:match('%d+$')) or self.Wardrobe.byID[self.Wardrobe.lastOutfit] or 1]
		elseif id=='~Communication' then set=self.CommunicationEntries elseif id=='~Consumables' then set=self.Consumables elseif id~='Addons' then set=self:GetSet(id) end
		self.NestedRing:SetData(button,set)
	end
end, env)