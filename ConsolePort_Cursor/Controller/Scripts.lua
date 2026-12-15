---------------------------------------------------------------
-- Scripts
---------------------------------------------------------------
-- Replace problematic scripts or add custom functionality.
-- Original functions become taint-bearing when called insecurely
-- because they modify properties of protected objects, either
-- directly or indirectly by execution path.

local env, db, _, L = CPAPI.GetEnv(...); _ = env.OnAddonLoaded;
local xpcall, CallErrorHandler = xpcall, CallErrorHandler;
local Scripts = CPAPI.Proxy({}, function(self, key) return rawget(rawset(self, key, {}), key) end);

local function CanContinue(node, visible, cursor, serial)
	return not node:IsForbidden() and (not visible or CPAPI.Scrub(node:IsVisible()))
		and (not cursor or serial == cursor.selectionSerial)
end

-- Physical mouse hover owns the native alert timer. Controller focus is
-- synthetic and can outlive an alert, including while another panel is open.
local pinAnchor
local function HandleRetailHover(node, name, handler, alertsOnly)
	if name ~= 'OnEnter' and name ~= 'OnLeave' then return end
	-- Native talent currency widget layout uses restricted measurements on Retail.
	if not alertsOnly and TalentFrameCurrencyDisplayMixin and node.UpdateWidgetSet==TalentFrameCurrencyDisplayMixin.UpdateWidgetSet
		and node.UpdateWidgetSet and node.uiWidgetSetID then
		if name=='OnEnter' and not node:IsMouseOver() then
			local text=node.Text and CPAPI.Scrub(node.Text:GetText())
			if text then GameTooltip:SetOwner(node,'ANCHOR_RIGHT');GameTooltip:SetText(text);GameTooltip:Show() end
		elseif name=='OnLeave' and GameTooltip:IsOwned(node) then GameTooltip:Hide() end
		return true
	end
	-- The PaperDoll mastery hover calculates with restricted combat ratings.
	-- Use the native stat row's already formatted label and value for controller focus.
	if not alertsOnly and Mastery_OnEnter and node.onEnterFunc == Mastery_OnEnter then
		if name=='OnEnter' and not node:IsMouseOver() then
			GameTooltip:SetOwner(node,'ANCHOR_RIGHT')
			GameTooltip:SetText(MASTERY or 'Mastery')
			local value = node.Value and CPAPI.Scrub(node.Value:GetText())
			if value then GameTooltip:AddLine(value) end
			GameTooltip:Show()
		elseif name=='OnLeave' and GameTooltip:IsOwned(node) then GameTooltip:Hide() end
		return true
	end
	if handler and ((name == 'OnEnter' and handler == AlertFrame_PauseOutAnimation)
		or (name == 'OnLeave' and handler == AlertFrame_ResumeOutAnimation)) then
		return true
	end
	-- Both native loot templates wrap the pause call around this tooltip.
	if node.queue and (node.queue == LootAlertSystem or node.queue == LootUpgradeAlertSystem)
		and LootAlertFrame_OnEnter and node.UpdateTooltip == LootAlertFrame_OnEnter then
		if not node:IsMouseOver() then
			if name == 'OnEnter' then LootAlertFrame_OnEnter(node)
			elseif GameTooltip:IsOwned(node) then GameTooltip:Hide() end
		end
		return true
	end
	if alertsOnly then return end
	if name=='OnLeave' and pinAnchor and pinAnchor:GetParent()==node then
		if GameTooltip:IsOwned(pinAnchor) then GameTooltip:Hide() end
		pinAnchor:SetParent(UIParent)
	end
	local info = node.poiInfo
	local hub=node.AddSuppressedPinsToTooltip and node.GetSuppressedPinsSorted
	if not info or not node.GetDisplayName or not (hub or node.TryShowTooltip or node.pinTemplate=='AreaPOIEventPinTemplate') then return end
	-- Area POI subclasses share the native widget tooltip, including pooled event pins.
	if not hub and CPAPI.Scrub(info.tooltipWidgetSet)==nil and not (issecretvalue and issecretvalue(info.tooltipWidgetSet)) then return end
	-- Native widget layout performs arithmetic on restricted measurements.
	-- Keep the public pin information and leave native mouse widgets intact.
	if name == 'OnEnter' then
		if not CPAPI.Scrub(node:IsMouseOver()) then
			-- A pooled pin can retain Blizzard's UpdateTooltip after physical hover.
			-- Give the text tooltip its own anchor so refresh cannot enter widget layout.
			if not pinAnchor then
				pinAnchor=CreateFrame('Frame',nil,UIParent)
				pinAnchor:EnableMouse(false)
				pinAnchor:SetScript('OnHide',function(self)
					if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
				end)
			end
			pinAnchor:SetParent(node)
			pinAnchor:SetAllPoints(node)
			GameTooltip:SetOwner(pinAnchor, 'ANCHOR_RIGHT')
			local title=CPAPI.Scrub(node:GetDisplayName())
			GameTooltip:SetText(title or '')
			local description=CPAPI.Scrub(info.description)
			if description then GameTooltip_AddNormalLine(GameTooltip, description) end
			GameTooltip:Show()
		end
	elseif not node:IsMouseOver() and GameTooltip:IsOwned(node) then
		GameTooltip:Hide()
	end
	return true
end

local function DispatchScript(node, name, ...)
	if not node or node:IsForbidden() then return end
	local visible = CPAPI.Scrub(node:IsVisible())
	if not visible and name ~= 'OnLeave' then return end
	-- A pooled POI can lose its map while the cursor still holds the old node.
	-- Native hover handlers dereference that map to update its area label.
	if (name=='OnEnter' or name=='OnLeave') and node.CheckClearAreaLabel and node.GetMap
		and (not visible or not node:GetMap()) then
		if GameTooltip:IsOwned(node) then GameTooltip:Hide() end
		return
	end
	local handlers = Scripts[name]
	local main = node:GetScript(name)
	if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and HandleRetailHover(node, name, main, CPAPI.IsCamelotVersion) then return end
	local replacement = handlers[node] or handlers[main]
	if replacement then return replacement(node, ...) end

	local cursor = env.Cursor
	local serial = cursor and cursor.selectionSerial
	local pre = node:GetScript(name, LE_SCRIPT_BINDING_TYPE_INTRINSIC_PRECALL)
	if pre then
		xpcall(pre, CallErrorHandler, node, ...)
		if not CanContinue(node, visible, cursor, serial) then return end
	end
	main = node:GetScript(name, LE_SCRIPT_BINDING_TYPE_EXTRINSIC)
	if main then
		xpcall(handlers[main] or main, CallErrorHandler, node, ...)
		if not CanContinue(node, visible, cursor, serial) then return end
	end
	local post = node:GetScript(name, LE_SCRIPT_BINDING_TYPE_INTRINSIC_POSTCALL)
	if post then xpcall(post, CallErrorHandler, node, ...) end
	if name == 'OnLeave' and env.HelpPlateButtons and env.HelpPlateButtons[node]
		and CanContinue(node, visible, cursor, serial) then
		env.ExecuteScript(node:GetParent(), name)
	end
end

function env.ExecuteScript(node, scriptType, ...)
	local ok, err = pcall(DispatchScript, node, scriptType, ...)
	if not ok then CPAPI.Log('Script execution failed in %s handler:\n%s', scriptType, tostring(err)) end
end

function env.ExecuteMethod(node, method, ...)
	if not node or node:IsForbidden() then return end
	local original = node[method]
	local handler = Scripts[method][original] or original
	if type(handler) == 'function' then
		local ok, err = pcall(handler, node, ...)
		if not ok then CPAPI.Log('Method execution failed in %s handler:\n%s', method, tostring(err)) end
	end
end

function env.ReplaceScript(scriptType, original, replacement)
	assert(type(scriptType)  == 'string',   'scriptType must be of type string'   )
	assert(type(original)    == 'function', 'original must be of type function'   )
	assert(type(replacement) == 'function', 'replacement must be of type function')
	Scripts[scriptType][original] = replacement;
end

---------------------------------------------------------------
do -- FrameXML
---------------------------------------------------------------
	local ActionButtonOnEnter = ActionButton1 and ActionButton1:GetScript('OnEnter')
	if ActionButtonOnEnter then
		Scripts.OnEnter[ ActionButtonOnEnter ] = function(self)
			-- strips action bar highlights from action buttons
			ActionButton_SetTooltip(self)
		end
	end
	local SpellButtonOnEnter = SpellButton1 and SpellButton1:GetScript('OnEnter')
	if SpellButtonOnEnter then
		Scripts.OnEnter[ SpellButtonOnEnter ] = function(self)
			-- spellbook buttons push updates to the action bar controller in order to draw highlights
			-- on actionbuttons that holds the spell in question. this taints the action bar controller.
			local slot = SpellBook_GetSpellBookSlot(self)
			GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
			GameTooltip:SetSpellBookItem(slot, SpellBookFrame.bookType)

			if ( self.SpellHighlightTexture and self.SpellHighlightTexture:IsShown() ) then
				GameTooltip:AddLine(SPELLBOOK_SPELL_NOT_ON_ACTION_BAR, LIGHTBLUE_FONT_COLOR.r, LIGHTBLUE_FONT_COLOR.g, LIGHTBLUE_FONT_COLOR.b)
			end
			GameTooltip:Show()
		end
	end
	local SpellButtonOnLeave = SpellButton_OnLeave or SpellButton1 and SpellButton1:GetScript('OnLeave')
	if SpellButtonOnLeave then
		Scripts.OnLeave[ SpellButtonOnLeave ] = function(self)
			GameTooltip:Hide()
		end
	end
end

---------------------------------------------------------------
do -- Misc addon fixes
---------------------------------------------------------------
	_('Blizzard_HelpPlate', function()
		if not (HelpPlateButtonMixin and HelpPlateButtonMixin.OnEnter) then return end
		Scripts.OnEnter[ HelpPlateButtonMixin.OnEnter ] = function(self)
			env.ExecuteScript(self:GetParent(), 'OnEnter')
		end;
	end)
end

-----------------------------------------------------------
if CPAPI.IsModernVersion then -- Misc retail addon fixes
-----------------------------------------------------------
	_('Blizzard_Collections', function()
		if not ToySpellButton_OnEnter then return end
		Scripts.OnEnter[ ToySpellButton_OnEnter ] = function(self)
			-- Strip fanfare/UpdateTooltip from toy spell buttons,
			-- since the taint prevents UseToy from working.
			if self.itemID then
				GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
				GameTooltip:SetToyByItemID(self.itemID)
				GameTooltip:Show()
			end
		end
	end)
	_('Blizzard_HousingTemplates', function()
		if not (BaseHousingActionButtonMixin and BaseHousingActionButtonMixin.OnEnter and BaseHousingActionButtonMixin.OnLeave) then return end
		local hovered = setmetatable({}, {__mode='k'})
		local useFocus = CPAPI.Static(true)
		local function RestoreFocus(button)
			local saved = hovered[button]
			if saved then
				if rawget(button, 'IsMouseMotionFocus') == useFocus then button.IsMouseMotionFocus = saved.original end
				hovered[button] = nil
			end
		end
		Scripts.OnEnter[BaseHousingActionButtonMixin.OnEnter] = function(self)
			if not hovered[self] then hovered[self] = {original=rawget(self, 'IsMouseMotionFocus')} end
			self.IsMouseMotionFocus = useFocus
			local ok, err = pcall(BaseHousingActionButtonMixin.OnEnter, self)
			if not ok then RestoreFocus(self); error(err, 0) end
		end
		Scripts.OnLeave[BaseHousingActionButtonMixin.OnLeave] = function(self)
			RestoreFocus(self)
			return BaseHousingActionButtonMixin.OnLeave(self)
		end
	end)
	_('Blizzard_EditMode', function()
		-- Hovering writes instructionsShown, which taints the next Edit Mode session.
		if EditModeSystemSelectionBaseMixin and EditModeSystemSelectionBaseMixin.OnEnter and EditModeSystemSelectionBaseMixin.OnLeave then
			Scripts.OnEnter[ EditModeSystemSelectionBaseMixin.OnEnter ] = function(self)
				self.MouseOverHighlight:Show()
				self:CheckShowInstructionalTooltip()
			end;
			Scripts.OnLeave[ EditModeSystemSelectionBaseMixin.OnLeave ] = function(self)
				self.MouseOverHighlight:Hide()
				self:HideInstructionalTooltip()
			end;
		end
		local settings = EditModeManagerFrame and EditModeManagerFrame.AccountSettings
		for _, checkButton in pairs(settings and settings.settingsCheckButtons or {}) do
			local button = checkButton.Button;
			if button and checkButton.Label then
				Scripts.OnEnter[button] = function()
					if checkButton.Label:IsTruncated() then
						GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
						GameTooltip_AddHighlightLine(GameTooltip, checkButton.Label:GetText())
						GameTooltip:Show()
					end
				end;
				Scripts.OnLeave[button] = function()
					checkButton:HideButtonTooltip()
				end;
			end
		end
	end)
	_('Blizzard_DelvesCompanionConfiguration', function()
		-- CheckToggleAllowed() calls ClosestUnitPosition() which returns secret values.
		-- Skip the check on hover; and skip the check in OnMouseDown.
		if not (CompanionConfigSlotTemplateMixin and CompanionConfigSlotTemplateMixin.OnEnter and CompanionConfigSlotTemplateMixin.OnMouseDown) then return end
		Scripts.OnEnter[ CompanionConfigSlotTemplateMixin.OnEnter ] = function(self)
			if self:HasSelectionAndInfo() then
				local entry = self.selectionNodeInfo and self.selectionNodeInfo.activeEntry
				local selection = entry and self.selectionNodeOptions and self.selectionNodeOptions[entry.entryID]
				if selection then
					GameTooltip:SetOwner(self, 'ANCHOR_RIGHT', -5, -30)
					local spellID = selection.overriddenSpellID or selection.spellID;
					if spellID then
						GameTooltip:SetSpellByID(spellID, false)
					elseif selection.name and selection.description then
						GameTooltip_SetTitle(GameTooltip, selection.name)
						GameTooltip_AddNormalLine(GameTooltip, selection.description)
					end
					GameTooltip:Show()
				end
			end
			self.HighlightTexture:Show()
			self.BorderHighlight:Show()
		end
		Scripts.OnMouseDown[ CompanionConfigSlotTemplateMixin.OnMouseDown ] = function(self)
			if not self:IsEnabled() then
				return;
			end
			if not self.toggleNotAllowed then
				if self.OptionsList:IsShown() then
					self.OptionsList:Hide();

					if self.NewLabel:IsShown() then
						self.NewLabel:Hide();
						self.NewGlowHighlight:Hide();
					end
				else
					self.OptionsList:Show();
					self:SetSeenCurios();
				end
			end
		end;
	end)
end

-----------------------------------------------------------
if CPAPI.IsModernVersion then -- Modern spellbook/talents
-----------------------------------------------------------
	_('Blizzard_PlayerSpells', function()
		-- Talent frame customization:
		-- Remove action bar highlights from talent buttons, since they taint the action bar controller.
		-- Also, add a special click handler to split talent buttons, so that they can be selected by clicking on them,
		-- instead of on mouseover. Finally, hook the spell menu to remove focus from the talent frame so that
		-- pickups and bar placements from the talent frame can go smoothly.

		local talents = PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame
		local selectionChoiceFrame = talents and talents.SelectionChoiceFrame
		-- The native capstone waits for all tier spells, then checks physical
		-- mouse hover. Controller hover owns the same tooltip by logical focus.
		if ClassTalentButtonCapstoneWithTrackMixin and ClassTalentButtonCapstoneWithTrackMixin.OnEnter then
			Scripts.OnEnter[ClassTalentButtonCapstoneWithTrackMixin.OnEnter] = function(button)
				if button.spellContinuableContainer then button.spellContinuableContainer:Cancel() end
				local pending = ContinuableContainer:Create()
				button.spellContinuableContainer = pending
				local nodeID = button:GetNodeID()
				for _, id in ipairs(button:GetPipSpellIDs()) do
					local spell = Spell:CreateFromSpellID(id)
					if not spell:IsSpellEmpty() then pending:AddContinuable(spell) end
				end
				pending:ContinueOnLoad(function()
					if env.Cursor.hoveredNode == button and env.Cursor:GetCurrentNode() == button
						and not button:IsForbidden() and button:IsVisible() and button:GetNodeID() == nodeID
						and button.spellContinuableContainer == pending then button:SetTooltipInternal() end
				end)
				button:OnEnterVisuals()
			end
		end
		local function HasHover(mixin)
			return mixin and mixin.OnEnter and mixin.OnLeave
		end
		if selectionChoiceFrame and HasHover(ClassTalentButtonSpendMixin) and HasHover(ClassTalentButtonSelectMixin)
			and HasHover(ClassTalentSelectionChoiceMixin) and HasHover(ClassTalentButtonSplitSelectMixin)
			and HasHover(TalentDisplayMixin) and HasHover(TalentButtonSplitSelectMixin)
			and TalentButtonSpendMixin and TalentButtonSpendMixin.OnEnter
			and TalentButtonSelectMixin and TalentButtonSelectMixin.OnEnter then
			local currentBaseButton
			env.ActiveTalentChoices = function(focused)
				if selectionChoiceFrame:IsVisible() then
					local choices = selectionChoiceFrame.selectionFrameArray
					for _, choice in ipairs(choices or {}) do
						if choice == focused then return choices end
					end
				end
			end
			local function InChoices(node)
				while node and not node:IsForbidden() do
					if node == selectionChoiceFrame then return true end
					node = node:GetParent()
				end
			end
			local function OpenSplitChoice(button)
				if InCombatLockdown() then return end
				TalentButtonSplitSelectMixin.OnEnter(button)
				currentBaseButton = button
				RunNextFrame(function()
					local choices = selectionChoiceFrame.selectionFrameArray
					if currentBaseButton == button and not InCombatLockdown() and selectionChoiceFrame:IsVisible()
						and env.Cursor:GetCurrentNode() == button and choices and choices[1] then
						env.Cursor:SetCurrentNodeIfActive(choices[1])
					end
				end)
			end

			Scripts.OnEnter[ ClassTalentButtonSpendMixin.OnEnter ] = function(self)
				selectionChoiceFrame:Hide()
				TalentButtonSpendMixin.OnEnter(self)
			end;
			Scripts.OnEnter[ ClassTalentButtonSelectMixin.OnEnter ] = function(self)
				selectionChoiceFrame:Hide()
				TalentButtonSelectMixin.OnEnter(self)
			end;
			Scripts.OnEnter[ ClassTalentSelectionChoiceMixin.OnEnter ] = TalentDisplayMixin.OnEnter;
			Scripts.OnEnter[ ClassTalentButtonSplitSelectMixin.OnEnter ] = function(self)
				self:SetAttribute(env.Attributes.SpecialClick, OpenSplitChoice)
				selectionChoiceFrame:Hide()

				GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
				local spellID = self:GetSpellID()
				if spellID then
					GameTooltip:SetSpellByID(spellID)
					GameTooltip:AddLine(env.Hooks:GetSpecialActionPrompt(INSPECT_TALENTS_BUTTON))
					GameTooltip:Show()
				else
					GameTooltip:SetText(env.Hooks:GetSpecialActionPrompt(INSPECT_TALENTS_BUTTON))
					GameTooltip:Show()
				end
			end;

			selectionChoiceFrame:HookScript('OnHide', function(self)
				local base = currentBaseButton
				currentBaseButton = nil
				if base then
					RunNextFrame(function()
						local focused = env.Cursor:GetCurrentNode()
						if not currentBaseButton and not InCombatLockdown() and not self:IsVisible()
							and not base:IsForbidden() and CPAPI.Scrub(base:IsVisible()) and (focused == base or InChoices(focused)) then
							env.Cursor:SetCurrentNodeIfActive(base)
						end
					end)
				end
			end)

			-- Remove clearing of action bar highlights from talent buttons, since they taint the action bar controller.
			-- When leaving a split choice talent popup, hide the popup if the cursor is not over a nested selection button.
			Scripts.OnLeave[ ClassTalentButtonSpendMixin.OnLeave ] = function(self)
				selectionChoiceFrame:Hide()
				TalentDisplayMixin.OnLeave(self)
			end;
			Scripts.OnLeave[ ClassTalentButtonSelectMixin.OnLeave ] = function(self)
				selectionChoiceFrame:Hide()
				TalentButtonSelectMixin.OnLeave(self)
			end;

			Scripts.OnLeave[ ClassTalentButtonSplitSelectMixin.OnLeave ] = TalentButtonSplitSelectMixin.OnLeave;
			Scripts.OnLeave[ ClassTalentSelectionChoiceMixin.OnLeave ] = function(self)
				TalentDisplayMixin.OnLeave(self)
				RunNextFrame(function()
					if ConsolePortSpellMenu and ConsolePortSpellMenu:IsShown() then return end;

					local currentNode = env.Cursor:GetCurrentNode()
					if currentNode and not InChoices(currentNode) then
						selectionChoiceFrame:Hide()
					end
				end)
			end;

		end

		-- Spellbook items: strip the action bar highlights and the pet bar update.
		if SpellBookItemMixin and SpellBookItemMixin.ShowSpellBookTooltip and SpellBookItemButtonMixin and SpellBookItemButtonMixin.OnEnter and SpellBookItemButtonMixin.OnLeave then
			Scripts.OnEnter[ SpellBookItemButtonMixin.OnEnter ] = function(self)
				local item = self:GetParent()
				FlyoutButtonMixin.OnEnter(self)
				if item.isFiller then
					item:OnFillerEnter()
				end
				if not item:HasValidData() then return end;

				item:ShowSpellBookTooltip()
				if not item.isUnlearned then
					item.Button.IconHighlight:Show()
					item.Backplate:SetAlpha(item.hoverBackplateAlpha)
				end
			end;
			Scripts.OnLeave[ SpellBookItemButtonMixin.OnLeave ] = function(self)
				local item = self:GetParent()
				FlyoutButtonMixin.OnLeave(self)
				if not item:HasValidData() and not item.isFiller then return end;

				item.Button.IconHighlight:Hide()
				item.Button.IconHighlight:SetAlpha(item.iconHighlightHoverAlpha)
				item.Backplate:SetAlpha(item.defaultBackplateAlpha)
				GameTooltip:Hide()
			end;
		end

		_('ConsolePort_Menu', function()
			if not (ConsolePortSpellMenu and PlayerSpellsFrame) then return end
			local panel, menu = PlayerSpellsFrame, ConsolePortSpellMenu
			-- Dim an addon-owned layer; hiding it never requires touching protected panel attributes.
			local scrim,origin
			local function within(node,root)
				while node and not node:IsForbidden() do
					if node==root then return true end
					node=node:GetParent()
				end
			end
			local function record(stage)
				CPAPI.JournalAdventure('spellMenu',stage,CPAPI.Scrub(panel:GetAlpha()))
			end
			local function release()
				if not scrim or not scrim:IsShown() then return end
				scrim:Hide()
				record('dimmingReleased')
				local previous=origin
				origin=nil
				RunNextFrame(function()
					local cursor=env.Cursor
					local current=cursor:GetCurrentNode()
					if previous and not menu:IsVisible() and panel:IsVisible() and previous:IsVisible()
						and not InCombatLockdown() and (not current or within(current,menu) or current==previous) then
						cursor:SetCurrentNodeIfActive(previous,true)
						record(cursor:GetCurrentNode()==previous and 'focusRestored' or 'restoreUnverified')
					end
				end)
			end
			local function acquire()
				if not menu:IsVisible() or not panel:IsVisible() or InCombatLockdown() then return end
				local current=env.Cursor:GetCurrentNode()
				if not within(current,panel) then return end
				if not scrim then
					scrim=CreateFrame('Frame',nil,panel)
					scrim:EnableMouse(false)
					scrim:SetAllPoints(panel)
					local shade=scrim:CreateTexture(nil,'ARTWORK')
					shade:SetAllPoints();shade:SetColorTexture(0,0,0,.75)
				end
				scrim:SetFrameLevel(panel:GetFrameLevel()+100)
				origin=current
				scrim:Show()
				record('visibleMenuDimmed')
			end
			menu:HookScript('OnShow',acquire)
			menu:HookScript('OnHide',release)
			local function sourceClosed()
				if origin then menu:Hide();release() end
			end
			panel:HookScript('OnHide',sourceClosed)
			for _,child in pairs({panel.TalentsFrame,panel.SpellBookFrame}) do child:HookScript('OnHide',sourceClosed) end
		end)
	end)
end -- Modern spellbook/talents

---------------------------------------------------------------
-- Retail owns these methods on pooled pins, including during combat.
if CPAPI.IsModernVersion and not CPAPI.IsRetailVersion then -- MapCanvasPinMixin
---------------------------------------------------------------
	_('Blizzard_MapCanvas', function()
		_('Blizzard_SharedMapDataProviders', function()
			-- Map pins OnEnter/OnLeave scripts propagate to basically everywhere on the map,
			-- resulting in widespread taint. Because it's too ardous to figure out which taint
			-- is caused by which pin type, we just apply a safe mixin to all pins that
			-- overrides the problematic methods, so that they are not allowed to execute in
			-- combat. This is a bad solution, but it works for now.
			--
			-- Wouldn't it be nice if we could execute OnEnter/OnLeave securely out of combat?

			local function SetPassThrough(pin, ...)
				if not pin:IsForbidden() then CPAPI.Index(pin).SetPassThroughButtons(pin, ...) end
			end
			local function SetPropagate(pin, ...)
				if not pin:IsForbidden() then CPAPI.Index(pin).SetPropagateMouseClicks(pin, ...) end
			end
			local SafePinMixin = {}
			function SafePinMixin:SetPassThroughButtons(...)
				db:RunSafeKey(self, SetPassThrough, self, ...)
			end
			function SafePinMixin:SetPropagateMouseClicks(...)
				db:RunSafeKey(self, SetPropagate, self, ...)
			end

			local cachedPins, active = setmetatable({}, {__mode='k'}), false
			local function Prepare(pin)
				if not pin:IsForbidden() then Mixin(pin, SafePinMixin) end
			end
			local function Activate()
				if active then return end
				active = true
				for pin in pairs(cachedPins) do Prepare(pin) end
				wipe(cachedPins)
			end
			local function EnterPin(pin)
				Activate()
				return pin:OnMouseEnter()
			end
			local function LeavePin(pin)
				Activate()
				return pin:OnMouseLeave()
			end

			local function OnAcquirePin(map, template)
				for pin in map:EnumeratePinsByTemplate(template) do
					if active then
						Prepare(pin)
					elseif not cachedPins[pin] and not pin:IsForbidden() then
						cachedPins[pin] = true
						if pin.OnMouseEnter then Scripts.OnEnter[pin.OnMouseEnter] = EnterPin end
						if pin.OnMouseLeave then Scripts.OnLeave[pin.OnMouseLeave] = LeavePin end
					end
				end
			end

			local hookedMap
			local function SetupMap()
				local map = WorldMapFrame
				if map and map ~= hookedMap and map.AcquirePin and map.EnumeratePinsByTemplate then
					hooksecurefunc(map, 'AcquirePin', OnAcquirePin)
					hookedMap = map
				end
			end
			SetupMap()
			_('Blizzard_UIPanels_Game', SetupMap)
		end)
	end)
end -- MapCanvasPinMixin
