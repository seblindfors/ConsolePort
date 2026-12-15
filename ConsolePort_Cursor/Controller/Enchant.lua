-- Retail item actions share one target snapshot across shortcuts and menu rows.
if not (CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.enchantItems)) then return end
local env, db = CPAPI.GetEnv(...)
local E = {}
CPAPI.EnchantActions = E
local hooks = env.Hooks
local skill = C_TradeSkillUI

E.Learned = CPAPI.HasEnchantingProfession or function()
	local first, second = GetProfessions()
	return (first and select(7,GetProfessionInfo(first)) == 333)
		or (second and select(7,GetProfessionInfo(second)) == 333) or false
end
local tradeRevision, pressRevision = 0, 0
local focusedNode, refreshPending
local function RefreshBindings()
	refreshPending = nil
	local cursor = env.Cursor
	if focusedNode and cursor and cursor:IsShown() and cursor:GetCurrentNode() == focusedNode and not InCombatLockdown() then
		E:Bind(cursor, focusedNode)
	end
end
local events = CreateFrame('Frame')
events:RegisterEvent('TRADE_SHOW')
events:RegisterEvent('TRADE_CLOSED')
events:RegisterEvent('TRADE_TARGET_ITEM_CHANGED')
events:RegisterEvent('PLAYER_REGEN_DISABLED')
events:RegisterEvent('BAG_UPDATE_DELAYED')
events:RegisterEvent('PLAYER_EQUIPMENT_CHANGED')
events:RegisterEvent('SKILL_LINES_CHANGED')
events:RegisterEvent('SPELLS_CHANGED')
events:RegisterEvent('CVAR_UPDATE')
events:SetScript('OnEvent', function(_, event, slot)
	if event == 'CVAR_UPDATE' and not (type(slot) == 'string' and slot:lower():match('^gamepademulate')) then return end
	if event == 'PLAYER_REGEN_DISABLED' then
		pressRevision = pressRevision + 1
		return
	elseif event == 'TRADE_SHOW' or event == 'TRADE_CLOSED' or (event == 'TRADE_TARGET_ITEM_CHANGED' and (not slot or slot == TRADE_ENCHANT_SLOT)) then
		tradeRevision = tradeRevision + 1
	end
	if focusedNode and not refreshPending and not InCombatLockdown() then
		refreshPending = true
		RunNextFrame(RefreshBindings)
	end
end)

function E:Bag(location)
	local bag, slot = CPAPI.Scrub(location:GetBagAndSlot())
	if type(bag) ~= 'number' or type(slot) ~= 'number' or slot < 1 or bag < 0 or bag > NUM_TOTAL_EQUIPPED_BAG_SLOTS then return end
	return self:Owned(location)
end

function E:Owned(location)
	if CPAPI.Scrub(C_Item.DoesItemExist(location)) and CPAPI.Scrub(C_Item.IsLocked(location)) == false then
		local guid = CPAPI.Scrub(C_Item.GetItemGUID(location))
		if guid then
			local target = {loc=location, guid=guid, link=CPAPI.Scrub(C_Item.GetItemLink(location)), id=CPAPI.Scrub(C_Item.GetItemID(location))}
			if location:IsBagAndSlot() then target.bag, target.slot = location:GetBagAndSlot() end
			return target
		end
	end
end

local function tradeButton()
	return _G['TradeRecipientItem'..TRADE_ENCHANT_SLOT..'ItemButton']
end

function E:FromNode(node)
	if not node or node:IsForbidden() or InCombatLockdown() or not self:Learned() then return end
	if TradeFrame and TradeFrame:IsShown() and node == tradeButton() then
		local link = CPAPI.Scrub(GetTradeTargetItemLink(TRADE_ENCHANT_SLOT))
		return link and {trade=true, link=link, revision=tradeRevision}
	end
	local loc = hooks:GetOccupiedBagLocation(node)
	if loc then return self:Bag(loc) end
	local name = CPAPI.Scrub(node:GetName())
	if name and name:match('^Character[%a%d]+Slot$') then
		local slot = CPAPI.Scrub(node:GetID())
		if type(slot) == 'number' and slot > 0 then return self:Owned(ItemLocation:CreateFromEquipmentSlot(slot)) end
	end
end

function E:Valid(t)
	if not t or InCombatLockdown() or not self:Learned() then return false end
	if t.trade then
		return t.revision == tradeRevision and TradeFrame and TradeFrame:IsShown() and t.link == CPAPI.Scrub(GetTradeTargetItemLink(TRADE_ENCHANT_SLOT))
	end
	if t.bag then
		local bag, slot = t.loc:GetBagAndSlot()
		if bag ~= t.bag or slot ~= t.slot then return false end
	end
	return CPAPI.Scrub(C_Item.DoesItemExist(t.loc)) and CPAPI.Scrub(C_Item.GetItemGUID(t.loc)) == t.guid
		and CPAPI.Scrub(C_Item.IsLocked(t.loc)) == false
end

function E:CanEnchant(t)
	local item = t and (t.link or t.id)
	if not item then return false end
	return CPAPI.Scrub(C_Item.IsEquippableItem(item)) or (t.guid and CPAPI.Scrub(skill.CanStoreEnchantInItem(t.guid)))
end

function E:CanDisenchant(t)
	return t and t.bag and CPAPI.CanPlayerDisenchantItem and CPAPI.CanPlayerDisenchantItem(t.id, t.loc)
end

function E:Open(t)
	if self:Valid(t) and self:CanEnchant(t) then return skill.OpenTradeSkill(333) end
end

-- The secure button receives an actual hardware click. Resolve the target at
-- activation and let Blizzard cast Disenchant and apply it to this bag slot.
function E:CreateDisenchantButton(name,parent,getTarget,afterCast)
	if not name then
		self.menuButtonCount = (self.menuButtonCount or 0) + 1
		name = 'ConsolePortMenuDisenchant' .. self.menuButtonCount
	end
	local button = CreateFrame('Button',name,parent,'SecureActionButtonTemplate,SecureHandlerStateTemplate')
	button.professionClickTarget = true
	button:RegisterForClicks('AnyDown','AnyUp')
	button:SetAttribute('useOnKeyDown',false)
	button:SetAttribute('_onstate-combat', [[
		if newstate == '1' then
			self:SetAttribute('type', nil)
			self:SetAttribute('target-bag', nil)
			self:SetAttribute('target-slot', nil)
		end
	]])
	RegisterStateDriver(button, 'combat', '[combat] 1; 0')
	local pressSerial, revision
	local pressedGUID, pressedBag, pressedSlot
	button:SetScript('PreClick',function(self,mouse,down)
		if InCombatLockdown() then return end
		self:SetAttribute('type',nil)
		self:SetAttribute('target-bag',nil)
		self:SetAttribute('target-slot',nil)
		local t = mouse=='LeftButton' and getTarget()
		local bag,slot
		if t and E:Valid(t) and E:CanDisenchant(t) and not SpellIsTargeting() then
			bag,slot=t.loc:GetBagAndSlot()
		end
		if down then
			pressSerial, revision = CPAPI.ControllerDisconnectSerial, pressRevision
			pressedGUID,pressedBag,pressedSlot = bag and t.guid or false,bag,slot
		elseif bag and revision == pressRevision and pressSerial == CPAPI.ControllerDisconnectSerial
			and pressedGUID == t.guid and pressedBag == bag and pressedSlot == slot then
			self:SetAttribute('spell',13262)
			self:SetAttribute('target-bag',bag)
			self:SetAttribute('target-slot',slot)
			self:SetAttribute('type','spell')
		end
	end)
	button:SetScript('PostClick',function(self,_,down)
		if down or InCombatLockdown() then return end
		pressSerial, revision = nil, nil
		pressedGUID,pressedBag,pressedSlot=nil,nil,nil
		local cast=self:GetAttribute('type')=='spell'
		self:SetAttribute('type',nil)
		self:SetAttribute('target-bag',nil)
		self:SetAttribute('target-slot',nil)
		if cast and afterCast then afterCast() end
	end)
	button:HookScript('OnHide',function() pressedGUID,pressedBag,pressedSlot=nil,nil,nil end)
	return button
end

function E:Chord(trigger)
	local mod=db.Gamepad:GetActiveModifier(trigger)
	return mod and (mod:upper()..'-PAD3')
end

function E:Prompts(tip,t)
	local device=db('Gamepad/Active')
	if not device or not self:Valid(t) then return end
	local function line(trigger,label)
		local first = device:GetHotkeyStringForButton(trigger)
		local second = device:GetTooltipButtonPrompt('PAD3',label,64)
		if first and second then tip:AddLine(first..' + '..second) end
	end
	if self:CanDisenchant(t) then line('PADLTRIGGER',ROLL_DISENCHANT or C_Spell.GetSpellName(13262)) end
	if self:CanEnchant(t) then line('PADRTRIGGER',CREATE_PROFESSION_ENCHANT or 'Enchant') end
end

-- Scope these two shortcuts to the focused item. The ordinary cursor click
-- bindings remain underneath the claims, including vendor and bank actions.
local hotkeys, disenchantButton, focusedItem, heldTarget
local boundLeft, boundRight

local function SameTarget(a, b)
	return a and b and a.guid == b.guid and a.link == b.link and a.revision == b.revision
		and a.bag == b.bag and a.slot == b.slot
end
local leftPhysical, rightPhysical, physicalAction

local function triggerHeld(buttons, state, key)
	local i = buttons[key]
	return i and state and state.buttons and state.buttons[i+1]
end

local function TriggerAvailable(trigger, opposite, physical)
	local buttons, state = db.Gamepad.Index.Button.Binding, db.Gamepad:GetState()
	local held = triggerHeld(buttons, state, trigger)
	return (not physical or held) and not (held and triggerHeld(buttons, state, opposite))
end

local function pollTriggers()
	local buttons = db.Gamepad.Index.Button.Binding
	local state = db.Gamepad:GetState()
	local left = triggerHeld(buttons, state, 'PADLTRIGGER')
	local right = triggerHeld(buttons, state, 'PADRTRIGGER')
	local action
	if leftPhysical and left and not right then action = 'Disenchant'
	elseif rightPhysical and right and not left then action = 'Enchant' end
	if action == physicalAction then return end
	pressRevision = pressRevision + 1
	heldTarget = nil
	physicalAction = action
	if action then
		db.Layers:Claim(hotkeys,'MODAL','PAD3','click',action=='Disenchant' and disenchantButton or hotkeys,'LeftButton')
	else
		db.Layers:Release(hotkeys,'PAD3')
	end
end

local function ensureHotkeys(cursor)
	if hotkeys then return end
	hotkeys = CreateFrame('Button','ConsolePortProfessionShortcuts',cursor,'SecureHandlerBaseTemplate')
	hotkeys:RegisterForClicks('AnyDown','AnyUp')
	disenchantButton = E:CreateDisenchantButton('ConsolePortBagDisenchant',hotkeys,function()
		if TriggerAvailable('PADLTRIGGER', 'PADRTRIGGER', leftPhysical) and cursor:GetCurrentNode() == focusedNode and SameTarget(focusedItem, E:FromNode(focusedNode)) then return focusedItem end
	end)
	RegisterStateDriver(hotkeys,'visibility','[combat] hide; show')
	SecureHandlerWrapScript(hotkeys,'OnHide',db.Layers,
		CPAPI.ConvertSecureBody([[control::ReleaseAll(self:GetName())]]))
	hotkeys:HookScript('OnHide',function()
		heldTarget, focusedNode, focusedItem, physicalAction = nil, nil, nil, nil
		hotkeys:SetScript('OnUpdate',nil)
	end)
	local selfSerial, selfRevision
	hotkeys:SetScript('OnClick',function(_,action,down)
		if down then
			heldTarget = TriggerAvailable('PADRTRIGGER', 'PADLTRIGGER', rightPhysical) and focusedItem
			selfSerial, selfRevision = CPAPI.ControllerDisconnectSerial, pressRevision
			return
		end
		local pressed = heldTarget
		heldTarget = nil
		if selfRevision == pressRevision and selfSerial == CPAPI.ControllerDisconnectSerial and pressed and focusedItem and pressed.guid==focusedItem.guid and pressed.link==focusedItem.link
			and TriggerAvailable('PADRTRIGGER', 'PADLTRIGGER', rightPhysical) and cursor:GetCurrentNode() == focusedNode and SameTarget(pressed, E:FromNode(focusedNode)) then
			E:Open(pressed)
		end
	end)
end

function E:Release()
	pressRevision = pressRevision + 1
	focusedNode = nil
	if not hotkeys then return end
	if not InCombatLockdown() then db.Layers:ReleaseAll(hotkeys) end
	heldTarget, focusedNode, focusedItem, physicalAction = nil, nil, nil, nil
	hotkeys:SetScript('OnUpdate', nil)
	if CPAPI.JournalCheckpoint and hotkeys.GetScript then
		local running=hotkeys:GetScript('OnUpdate')~=nil
		CPAPI.JournalCheckpoint('enchant',running and 'incomplete' or 'observer stopped',false,running,InCombatLockdown())
	end
end

function E:Bind(cursor,node)
	if InCombatLockdown() then return end
	local t = self:FromNode(node)
	if not t then
		if focusedItem then self:Release() end
		focusedNode = node
		return
	end
	local left = self:CanDisenchant(t) and (self:Chord('PADLTRIGGER') or true) or false
	local right = self:CanEnchant(t) and (self:Chord('PADRTRIGGER') or true) or false
	local same = focusedNode == node and SameTarget(t, focusedItem)
	if same and boundLeft == left and boundRight == right then return end
	ensureHotkeys(cursor)
	db.Layers:ReleaseAll(hotkeys)
	heldTarget = nil
	pressRevision = pressRevision + 1
	focusedNode, focusedItem, physicalAction = node, t, nil
	boundLeft, boundRight = left, right
	leftPhysical, rightPhysical = left == true, right == true
	if type(left) == 'string' then db.Layers:Claim(hotkeys, 'MODAL', left, 'click', disenchantButton, 'LeftButton') end
	if type(right) == 'string' then db.Layers:Claim(hotkeys, 'MODAL', right, 'click', hotkeys, 'LeftButton') end
	local poll = leftPhysical or rightPhysical
	hotkeys:SetScript('OnUpdate',poll and pollTriggers or nil)
	if poll then pollTriggers() end
end
