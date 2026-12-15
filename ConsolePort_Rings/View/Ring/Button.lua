local env = CPAPI.GetEnv(...)
---------------------------------------------------------------
-- Display button mixin
---------------------------------------------------------------
local Button, ActionButton = env.DisplayButton, env.ActionButton;

function Button:OnLoad()
	self:SetPreventSkinning(true)
	self:Initialize()
	self:SetScript('OnHide', self.OnClear)
	self:SetScript('OnShow', self.UpdateLocal)
	self:SetRotation(self.rotation or 0)
	self.icon.SetTexture = ActionButton.SkinUtility.SetTexture;
	self:Skin()
end

function Button:SetFocused(focused)
	self.isFocused = focused;
end

function Button:IsFocused()
	return self.isFocused;
end

function Button:GetStateType()
	return self._state_type;
end

function Button:GetStateAction()
	return self._state_action;
end

function Button:IsCustomType()
	return not not self.RunCustom; -- see LAB
end

function Button:IsOwned(parent)
	return self:GetParent() == parent;
end

---------------------------------------------------------------
-- Button events
---------------------------------------------------------------
Button.Skin = ActionButton.Skin.UtilityRingButton;

function Button:OnFocus()
	self:LockHighlight()
	if not self:IsFocused() then
		self:SetFocused(true)
		self:OnFocusSet()
	end
end

function Button:OnFocusSet()
	local id=self:GetRingToy()
	if id and CPAPI.JournalToyVisual then CPAPI.JournalToyVisual(self,id) end
	if not self:IsCustomType() then
		self:SetFocusTooltip()
	end
	env:TriggerEvent('OnButtonFocus', self, true)
end

function Button:OnClear()
	self:SetFocused(false)
	self:UnlockHighlight()
	if GameTooltip:IsOwned(self) then
		GameTooltip:Hide()
	end
	env:TriggerEvent('OnButtonFocus', self, false)
end

function Button:UpdateLocal()
	self:SetFocused(false)
	local id,info=self:GetRingToy()
	if id then self.icon:SetAlpha(1) end
	if info and (not info.name or not info.icon) and self.pendingToyID~=id and Item and C_Item.DoesItemExistByID(id) then
		self.pendingToyID=id
		Item:CreateFromItemID(id):ContinueOnItemLoad(function()
			if self.pendingToyID~=id then return end
			self.pendingToyID=nil
			if self:GetRingToy()~=id or not self:IsVisible() then return end
			self:UpdateAction(true)
			env:TriggerEvent('OnButtonUpdated',self)
		end)
	end
	self:SetRotation(self.rotation or 0)
	self:Skin()
	RunNextFrame(function()
		env:TriggerEvent('OnButtonUpdated', self)
		local spellId = self:GetSpellId()
		if spellId and C_SpellActivationOverlay.IsSpellOverlayed(spellId) then
			self:ShowOverlayGlow()
		else
			self:HideOverlayGlow()
		end
	end)
end

---------------------------------------------------------------
-- Button data
---------------------------------------------------------------
function Button:SetFocusTooltip()
	if GameTooltip:IsOwned(self) then
		return;
	end
	GameTooltip_SetDefaultAnchor(GameTooltip, self)
	local toy=self:GetRingToy()
	if toy then GameTooltip:SetToyByItemID(toy) else self:SetTooltip() end
	if self.disableHints then return end;

	local use = env.Frame:GetTooltipUsePrompt()
	local remove = env.Frame:GetTooltipRemovePrompt()
	if use then
		GameTooltip:AddLine(use)
	end
	if ( remove and remove ~= use ) then
		GameTooltip:AddLine(remove)
	end
	GameTooltip:Show()
end

function Button:GetRingToy()
	if not env.Toys or self:GetStateType()~='item' then return end
	local action=self:GetStateAction()
	local id=tonumber(action) or type(action)=='string' and tonumber(action:match('item:(%d+)'))
	if id and PlayerHasToy(id) then return id,env.Toys:Info(id) end
end

function Button:GetActiveText()
	local toy=env.Toys and select(2,self:GetRingToy())
	if toy and toy.name then return toy.name end
	if self:IsCustomType() then
		local action = self:GetStateAction()
		if action.battlePet and C_PetJournal.IsCurrentlySummoned(action.battlePet) then
			return '|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t ' .. action.text
		end
		return action.text;
	end
	if self:GetStateType()=='item' then
		local value=self:GetStateAction()
		local id=tonumber(value) or type(value)=='string' and tonumber(value:match('item:(%d+)'))
		if id then
			local name=C_Item.GetItemInfo(id)
			if name then self.pendingLabelID=nil;return name end
			local linkName=type(value)=='string' and value:match('|h%[(.-)%]|h')
			if self.pendingLabelID~=id and C_Item.DoesItemExistByID(id) then
				self.pendingLabelID=id
				CPAPI.JournalAdventure('utility','itemNameRequested',id)
				Item:CreateFromItemID(id):ContinueOnItemLoad(function()
					if self.pendingLabelID~=id or self:GetStateType()~='item' or self:GetStateAction()~=value then return end
					local loaded=C_Item.GetItemInfo(id)
					CPAPI.JournalAdventure('utility',loaded and 'itemNameAvailable' or 'itemNameUnavailable',id)
					if loaded and self:IsVisible() then env:TriggerEvent('OnButtonUpdated',self) end
				end)
			end
			return linkName or nil
		end
	end
	local spell = self.GetSpellId and CPAPI.Scrub(self:GetSpellId())
	if tonumber(spell)==426756 then return C_Spell.GetSpellName(426756) or 'Dungeon Assistance' end
	local text = CPAPI.Scrub(self.Name:GetText())
	if text and text ~= '' then return text end
	if spell then return C_Spell.GetSpellName(spell)  end
end
