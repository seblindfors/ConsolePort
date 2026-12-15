local env, db = CPAPI.GetEnv(...);
local Fader = db.Alpha.Fader;
local TempAbility = Mixin(CPAPI.EventHandler(ConsolePortTempAbilityFrame, {
	'UPDATE_BONUS_ACTIONBAR';
	CPAPI.IsModernVersion and 'UPDATE_OVERRIDE_ACTIONBAR';
	CPAPI.IsModernVersion and 'UPDATE_VEHICLE_ACTIONBAR';
	CPAPI.IsModernVersion and 'UPDATE_SHAPESHIFT_FORM';
	CPAPI.IsModernVersion and 'UPDATE_EXTRA_ACTIONBAR';
}), CPFocusPoolMixin)

---------------------------------------------------------------
-- Shown ability mixin
---------------------------------------------------------------
local Ability = {};
local function slotSpell(slot)
	local actionInfo=GetActionInfo or C_ActionBar and C_ActionBar.GetActionInfo
	if not actionInfo then return end
	local kind, id = CPAPI.Scrub(actionInfo(slot))
	if kind == 'spell' and type(id) == 'number' and id > 0 then return id end
end

local function CreateTooltip(self)
	TempAbility.TooltipCount = (TempAbility.TooltipCount or 0) + 1;
	return db.Alpha.AttachTooltip(CreateFrame('GameTooltip', 'ConsolePortTempAbilityTooltip'..TempAbility.TooltipCount, self, 'GameTooltipTemplate'))
end

function Ability:Update()
	self:SetIcon(C_Spell.GetSpellTexture(self:GetID()))

	self.tooltip:SetOwner(self, 'ANCHOR_BOTTOMRIGHT', 0, 50)
	self.tooltip:SetSpellByID(self:GetID())
	self.tooltip.NineSlice:Hide()

	local find=C_ActionBar and C_ActionBar.FindSpellActionButtons
	local slots = find and find(self:GetID())
	if (not slots or not next(slots)) and self.actionID and slotSpell(self.actionID) == self:GetID() then
		slots = {self.actionID}
	end
	local page = db.Pager:GetTemporaryPage()
	for _, slot in ipairs(slots or {}) do
		local base = page and slot - (page - 1) * NUM_ACTIONBAR_BUTTONS
		local binding = db.Actionbar.Action[base and base > 0 and base <= NUM_ACTIONBAR_BUTTONS and base or slot];
		local direct = CPAPI.IsRetailVersion and base and base>0 and base<=NUM_ACTIONBAR_BUTTONS and CPAPI.VehicleAbilityKeys and CPAPI.VehicleAbilityKeys[base]
		local slug = direct and db.Hotkeys:GetButtonSlugForChord(direct) or binding and db.Hotkeys:GetButtonSlugForBinding(binding)
		if direct and not slug then
			CPAPI.JournalFinding('vehicle','MISSING_TEMP_HINT','Controller hint for configured temporary ability',base,
				'suspected anomaly','TempAbility.Ability.Update','warning')
		end
		if slug then
			self.tooltip:AddDoubleLine(KEY_BINDING, slug, 1, 1, 1)
		end
	end

	if self.tooltip:IsOwned(self) then
		self.tooltip:Show()
		self:SetScript('OnUpdate', self.OnUpdate)
	end
end

function Ability:OnLoad()
	CPAPI.Start(self)
	self.tooltip = CreateTooltip(self)
	self.QuestTexture:Hide()
	self:RegisterForDrag('LeftButton')
	self:OnHide()
end

function Ability:OnDragStart()
	self:GetParent():StartMoving()
end

function Ability:OnDragStop()
	self:GetParent():StopMovingOrSizing()
end

function Ability:OnClick()
	self:GetParent():RemoveSpell(self:GetID())
end

function Ability:OnHide()
	self:SetScript('OnUpdate', nil)
end

function Ability:OnUpdate()
	local width, height = (self.tooltip:GetWidth() or 330) + 50, (self.tooltip:GetHeight() or 50)
	width, height = math.max(width, 330), math.max(height, 50)
	local oldWidth, oldHeight = self.NameFrame:GetSize()
	if math.abs(width-oldWidth) > 0.5 or math.abs(height-oldHeight) > 0.5 then
		self.NameFrame:SetSize(width, height)
	end
end

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function TempAbility:UPDATE_EXTRA_ACTIONBAR()
	local extra=C_ActionBar and C_ActionBar.HasExtraActionBar or HasExtraActionBar
	if extra and extra() then
		local actionID = CPAPI.ExtraActionButtonID;
		local spellID  = slotSpell(actionID)
		if spellID then
			self:AddSpell(spellID, actionID)
		end
	end
end

do -- Vehicle and override bars
	
	function TempAbility:UPDATE_BONUS_ACTIONBAR()
		local barIndex = db.Pager:GetTemporaryPage()
		if barIndex then
			local offset = (barIndex - 1) * NUM_ACTIONBAR_BUTTONS;
			for i = offset + 1, offset + NUM_ACTIONBAR_BUTTONS do
				local spellID = slotSpell(i)
				if spellID then
					self:AddSpell(spellID, i)
				end
			end
		end
	end
end

-- Slot contents may arrive after the page changes, especially on the first visit.
function TempAbility:ACTIONBAR_SLOT_CHANGED(slot)
	if not slot or not db('showAbilityBriefing') then return end
	if slot == 0 then
		self:UPDATE_BONUS_ACTIONBAR()
		return self:UPDATE_EXTRA_ACTIONBAR()
	end
	local page = db.Pager:GetTemporaryPage()
	if page and slot > (page - 1) * NUM_ACTIONBAR_BUTTONS and slot <= page * NUM_ACTIONBAR_BUTTONS then
		local spell = slotSpell(slot)
		if spell then self:AddSpell(spell, slot) end
	elseif slot == CPAPI.ExtraActionButtonID then
		self:UPDATE_EXTRA_ACTIONBAR()
	end
end

function TempAbility:PLAYER_ENTERING_WORLD()
	self:UPDATE_BONUS_ACTIONBAR()
	self:UPDATE_EXTRA_ACTIONBAR()
end
TempAbility.UPDATE_POSSESS_BAR        = TempAbility.UPDATE_BONUS_ACTIONBAR;
TempAbility.UPDATE_SHAPESHIFT_FORM    = TempAbility.UPDATE_BONUS_ACTIONBAR;
TempAbility.UNIT_ENTERED_VEHICLE      = TempAbility.UPDATE_BONUS_ACTIONBAR;
TempAbility.UPDATE_VEHICLE_ACTIONBAR  = TempAbility.UPDATE_BONUS_ACTIONBAR;
TempAbility.UPDATE_OVERRIDE_ACTIONBAR = TempAbility.UPDATE_BONUS_ACTIONBAR;

-- Zone spells are already presented in the contextual lane and ring.

---------------------------------------------------------------
-- Temporary ability briefing frame
---------------------------------------------------------------
TempAbility.activeSpells, TempAbility.alreadyShown = {}, {};

function TempAbility:OnShow()
	self.Header.HeaderOpenAnim:Stop()
	self.Header.HeaderOpenAnim:Play()
end

function TempAbility:OnHide()
	self.Header.HeaderOpenAnim:Finish()
	self:ReleaseAll()
	wipe(self.activeSpells)
end

function TempAbility:OnDataLoaded()
	CPFocusPoolMixin.OnLoad(self)
	self:CreateFramePool('Button', 'CPWorldButtonTemplate', Ability)
	self:SetScript('OnHide', self.OnHide)
	self:SetScript('OnShow', self.OnShow)
	self:SetScript('OnUpdate', self.OnUpdate)

	self.Header:SetDurationMultiplier(.5)
	self:RegisterUnitEvent('UNIT_ENTERED_VEHICLE', 'player')
	if CPAPI.IsModernVersion then
		CPAPI.RegisterFrameForEvents(self,{'ACTIONBAR_SLOT_CHANGED','PLAYER_ENTERING_WORLD','UPDATE_POSSESS_BAR'})
		if CPAPI.JournalCheckpoint then
			local registered=self:IsEventRegistered('ACTIONBAR_SLOT_CHANGED')
			CPAPI.JournalCheckpoint('briefingRegistration',registered and 'registered' or 'incomplete','late slots',registered,db('showAbilityBriefing'))
		end
		self:UPDATE_BONUS_ACTIONBAR()
		self:UPDATE_EXTRA_ACTIONBAR()
	end
	return CPAPI.BurnAfterReading;
end

function TempAbility:OnUpdate(elapsed)
	self:SetHeight(FrameDeltaLerp(self:GetTargetHeight(), self:GetHeight() or 0, 2))

	if not next(self.activeSpells) then return end;

	local count = #self.activeSpells;
	for i, activeSpell in ipairs_reverse(self.activeSpells) do
		activeSpell.showTime = activeSpell.showTime - elapsed;
		if activeSpell.showTime <= 0 then
			tremove(self.activeSpells, i)
		end
	end

	if not next(self.activeSpells) and (not self.fadeInfo or self.fadeInfo.mode ~= 'OUT') then
		Fader.Toggle(self, 0.1, false)
	elseif ( count ~= #self.activeSpells ) then
		self:UpdateItems()
	end
end

function TempAbility:GetTargetHeight()
	local newHeight = 0;
	for spell in self:EnumerateActive() do
		newHeight = newHeight + spell.NameFrame:GetHeight()
	end
	return newHeight;
end

function TempAbility:AddSpell(spellID, actionID)
	if self.alreadyShown[spellID] or not db('showAbilityBriefing') then return end
	self.alreadyShown[spellID] = true;
	CPAPI.JournalEvent('vehicle','briefing requested',spellID,actionID)

	local spell = Spell:CreateFromSpellID(spellID)
	spell:ContinueOnSpellLoad(function()
		if not db('showAbilityBriefing') then
			self.alreadyShown[spellID] = nil
			return
		end
		CPAPI.JournalEvent('vehicle','briefing loaded',spellID,actionID)
		tinsert(self.activeSpells, {
			spellID  = spellID;
			actionID = actionID;
			showTime = 10 * (#self.activeSpells + 1);
		})
		if not self.quickMenuOpen then self:UpdateItems() end
	end)
end

function TempAbility:RemoveSpell(spellID)
	for i, activeSpell in pairs(self.activeSpells) do
		if ( activeSpell.spellID == spellID ) then
			tremove(self.activeSpells, i)
			break
		end
	end
	self:UpdateItems()
end

function TempAbility:UpdateItems()
	if #self.activeSpells <= 1 then
		-- Never display the single New Ability Available briefing. Keep the
		-- multi-ability controller reference for vehicles and transformations.
		if self:IsShown() then self:Hide()
		elseif #self.activeSpells==1 then
			local single=self.activeSpells[1]
			RunNextFrame(function()
				if #self.activeSpells==1 and self.activeSpells[1]==single then wipe(self.activeSpells) end
			end)
		end
		return
	end
	self:ReleaseAll()
	local prev;
	for i, activeSpell in ipairs(self.activeSpells) do
		local spell, newObj = self:Acquire(i)
		if newObj then
			spell:OnLoad(i)
		end

		spell.actionID = activeSpell.actionID;
		spell:SetID(activeSpell.spellID)
		spell:Show()
		spell:Update()

		if prev then
			spell:SetPoint('TOPRIGHT', prev.NameFrame, 'BOTTOMLEFT', 36, -4)
		else
			spell:SetPoint('TOPLEFT', 0, -8)
		end
		prev = spell;
	end

	local numActive = self:GetNumActive()
	self.Header.Text:SetText(numActive > 1 and ABILITIES or LEVEL_UP_ABILITY)
	Fader.Toggle(self, 0.1, true)
	if CPAPI.JournalCheckpoint then
		CPAPI.JournalCheckpoint('briefing',self:IsShown() and numActive==#self.activeSpells and 'frame observed' or 'unverified',
			#self.activeSpells,numActive,self:IsShown())
	end
end

env:RegisterCallback('QMenu.Show', function(self, isVisible)
	self.quickMenuOpen = isVisible
	if isVisible and self:IsShown() then
		self:Hide();
	elseif not isVisible and #self.activeSpells > 0 then
		self:UpdateItems()
	end
end, TempAbility);

db:RegisterCallback('Settings/showAbilityBriefing', function(self)
	if db('showAbilityBriefing') then return end
	if self:IsShown() then
		self:Hide()
	else
		for _, spell in ipairs(self.activeSpells) do self.alreadyShown[spell.spellID] = nil end
		wipe(self.activeSpells)
	end
end, TempAbility)
