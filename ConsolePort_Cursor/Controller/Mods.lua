---------------------------------------------------------------
-- Mods
---------------------------------------------------------------
-- Modifications to the UI to support better cursor behavior.

local env, db, _ = CPAPI.GetEnv(...); _ = env.OnAddonLoaded;

-- Popups:
-- Since popups normally appear in response to an event or
-- crucial action, the UI cursor will automatically move to
-- a popup when it is shown. StaticPopup1 has first priority.
local attributeWriters = {}
local function SetPanelAttribute(frame, key, value)
	if not frame or frame:IsForbidden() then return end
	local write = attributeWriters[key]
	if not write then
		write = function(target, desired)
			if not target:IsForbidden() and CPAPI.Scrub(target:GetAttribute(key)) ~= desired then
				target:SetAttribute(key, desired)
			end
		end
		attributeWriters[key] = write
	end
	db:RunSafeKey(frame, write, frame, value)
end

do
	local order, known = {}, {}
	local oldNode, focusedPopup, forbiddenPopup
	local focusRevision = 0

	local function PopupOwner(node)
		while node and not node:IsForbidden() do
			if known[node] then return node end
			node = node:GetParent()
		end
	end

	-- Button release and the frame-stack refresh can finish after a dialog changes.
	-- Resolve its target on the next frame and discard work for superseded popups.
	local function AfterForbiddenTransition(popup, restore)
		focusRevision = focusRevision + 1
		local revision = focusRevision
		RunNextFrame(function()
			local cursor = env.Cursor
			if revision ~= focusRevision or InCombatLockdown() or not db('UIenablePopups')
				or not cursor or not cursor:IsShown() or not IsGamePadFreelookEnabled() then return end
			local current = cursor:GetCurrentNode()
			if popup then
				if focusedPopup ~= popup or popup:IsForbidden() or not CPAPI.Scrub(popup:IsVisible())
					or popup.which ~= 'ADDON_ACTION_FORBIDDEN' then return end
				local ignore = popup.GetButton2 and popup:GetButton2() or popup.button2
				if ignore and not ignore:IsForbidden() and CPAPI.Scrub(ignore:IsVisible()) and CPAPI.Scrub(ignore:IsEnabled()) then
					cursor:SetCurrentNodeIfActive(ignore)
				end
			elseif not focusedPopup then
				-- Keep focus if the user or another panel already took it.
				if current and not current:IsForbidden() and not PopupOwner(current)
					and CPAPI.Scrub(current:IsVisible()) and current ~= restore then return end
				if restore and not restore:IsForbidden() and CPAPI.Scrub(restore:IsVisible())
					and cursor:SetCurrentNodeIfActive(restore) then return end
				cursor:Refresh()
			end
		end)
	end

	local function UpdatePopup()
		local first
		for _, popup in ipairs(order) do
			if not popup:IsForbidden() and CPAPI.Scrub(popup:IsVisible()) then first = popup; break end
		end
		if not env.Cursor or InCombatLockdown() or not db('UIenablePopups') then
			focusRevision = focusRevision + 1
			oldNode, focusedPopup, forbiddenPopup = nil, nil, nil
			return
		end
		if focusedPopup == first then return end
		focusRevision = focusRevision + 1
		local previous, wasForbidden = focusedPopup, forbiddenPopup
		forbiddenPopup = first and first.which == 'ADDON_ACTION_FORBIDDEN' and first
		focusedPopup = first
		if first then
			local current = env.Cursor:GetCurrentNode()
			if not previous and current and not current:IsForbidden() and not PopupOwner(current) then oldNode = current end
			if forbiddenPopup then return AfterForbiddenTransition(first) end
			local button = first.GetButton1 and first:GetButton1() or first.button1
			if button then env.Cursor:SetCurrentNodeIfActive(button) end
		else
			local restore = oldNode
			oldNode = nil
			if wasForbidden then return AfterForbiddenTransition(nil, restore) end
			local current = env.Cursor:GetCurrentNode()
			if restore and (not current or PopupOwner(current)) and not restore:IsForbidden() and CPAPI.Scrub(restore:IsVisible()) then
				env.Cursor:SetCurrentNodeIfActive(restore)
			end
		end
	end

	db:RegisterCallback('OnCursorShow', function()
		if forbiddenPopup then AfterForbiddenTransition(forbiddenPopup) end
	end)

	for _, name in ipairs(env.StaticPopupStack) do
		local popup = _G[name]
		if popup and not known[popup] then
			order[#order+1], known[popup] = popup, true
			popup:HookScript('OnShow', UpdatePopup)
			popup:HookScript('OnHide', UpdatePopup)
		end
	end
end

-- Map canvas:
-- Disable automatic cursor scrolling.
local hookedScrollMixin
local function SetupMapScroll()
	-- Retail map canvases are recognized at the point of use.
	if CPAPI.IsRetailVersion then return end
	local mixin = MapCanvasScrollControllerMixin
	if mixin and mixin.OnLoad and mixin ~= hookedScrollMixin then
		hooksecurefunc(mixin, 'OnLoad', function(frame)
			SetPanelAttribute(frame, env.Attributes.IgnoreScroll, true)
		end)
		hookedScrollMixin = mixin
	end
	if WorldMapFrame then SetPanelAttribute(WorldMapFrame.ScrollContainer, env.Attributes.IgnoreScroll, true) end
end
SetupMapScroll()
_('Blizzard_MapCanvas', SetupMapScroll)

-- Group loot frames:
-- Set priority to icon/tooltip to minimize accidental need/greed/pass.
do local NUM_GROUP_LOOT_FRAMES = NUM_GROUP_LOOT_FRAMES or 4;
	for i=1, NUM_GROUP_LOOT_FRAMES do
		local frame = _G['GroupLootFrame'..i];
		local iconFrame = frame and frame.IconFrame;
		if iconFrame then
			SetPanelAttribute(iconFrame, env.Attributes.Priority, 1)
		end
	end
end

-- Focusing the bonus prompt must never invoke its native spending action.
-- Prefer the nonspending choice. Both buttons keep their own click scripts.
local function SetupBonusRoll()
	local prompt = BonusRollFrame and BonusRollFrame.PromptFrame
	if prompt then SetPanelAttribute(prompt.PassButton, env.Attributes.Priority, 1) end
end
SetupBonusRoll()
_('Blizzard_UIPanels_Game', SetupBonusRoll)

-- High priority frames:
local function SetupQuestButtons()
	for _, name in ipairs({'QuestFrameAcceptButton', 'QuestFrameCompleteButton', 'QuestFrameCompleteQuestButton'}) do
		SetPanelAttribute(_G[name], env.Attributes.Priority, 1)
	end
end
SetupQuestButtons()
_('Blizzard_UIPanels_Game', function()
	SetupMapScroll()
	SetupQuestButtons()
end)

if CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.socketItems) then
	_('Blizzard_ItemSocketingUI',function()
		local panel = ItemSocketingFrame
		if not panel or not panel.SocketingContainer then return end
		local bags = CreateFrame('Button',nil,panel,'UIPanelButtonTemplate')
		bags:SetSize(115,22)
		bags:SetPoint('BOTTOMLEFT',panel,'BOTTOMLEFT',12,1)
		bags:SetText(INVENTORY_TOOLTIP)
		bags:SetScript('OnClick',function() if not InCombatLockdown() then OpenAllBags() end end)
		panel:HookScript('OnShow',function()
			CPAPI.socketSession = (CPAPI.socketSession or 0) + 1
		end)
		panel:HookScript('OnHide',function()
			local node = CPAPI.socketReturnNode
			CPAPI.socketReturnNode = nil
			if node and not InCombatLockdown() and not node:IsForbidden() and node:IsVisible() then
				env.Cursor:SetCurrentNodeIfActive(node)
			end
		end)
	end)
end

-- Classic Spellbook:
-- Handle the spellbook frame using an unreferenced and hardcoded close button name.
if (SpellBookFrame and SpellBookCloseButton) then
	SpellBookFrame.CloseButton = SpellBookCloseButton;
end

-- PVP match results:
-- The PvP match results frame has a scroll box with a data provider that is recreated on every
-- rendered frame. If the cursor focuses a line in the scroll box, it will flicker around the
-- screen as the data provider is recreated, and the lines are recycled, appearing in a different
-- order. To prevent this, ignore the entire scroll box and limit acccess to just the scroll bar
-- and other standard frame elements.
_('Blizzard_PVPMatch', function()
	if (PVPMatchResults and PVPMatchResults.content and PVPMatchResults.content.scrollBox) then
		SetPanelAttribute(PVPMatchResults.content.scrollBox, env.Attributes.IgnoreNode, true)
	end
end)

-- Help plates:
-- Help plates are bound to a canvas frame that is not part of the regular cursor stack.
-- First step is adding the canvas so that the cursor can see the plates, but the plates
-- also need to be passthrough so that the anchor point is the (i) button on the plate,
-- rather than the center of the plate itself, since it often covers other UI elements.
-- Finally, handle the OnEnter/OnLeave scripts by propagating it from the button to the
-- plate, where OnLeave is handled here (because the button has no OnLeave script), and
-- OnEnter is handled in Scripts.lua with a replacement script.
_('Blizzard_HelpPlate', function()
	if not HelpPlateCanvas then return end
	db.Stack:SetFrame(HelpPlateCanvas, true)
	local buttons = setmetatable({}, {__mode='k'})
	env.HelpPlateButtons = buttons
	local function PrepareTiles(canvas)
		for _, tile in ipairs({canvas:GetChildren()}) do
			SetPanelAttribute(tile, env.Attributes.PassThrough, true)
			local button = tile.Button
			if button then buttons[button] = true end
		end
	end
	HelpPlateCanvas:HookScript('OnShow', PrepareTiles)
	if HelpPlateCanvas:IsVisible() then PrepareTiles(HelpPlateCanvas) end
end)

-- Hero talents selection dialog:
-- The Hero talents selection dialog is not piped through the cursor stack,
-- so it needs to be manually added to the stack.
_('Blizzard_PlayerSpells', function()
	if HeroTalentsSelectionDialog then db.Stack:SetFrame(HeroTalentsSelectionDialog, true) end
end)

-- Taint error callback:
-- Replace popup messages for forbidden actions which cannot be fixed by the addon.
function env.HandleTaintError(action)
	local errorMessage =  env.ForbiddenActions[action];
	if (errorMessage) then
		RunNextFrame(function()
			local message = CPAPI.FormatLongText(env.db.Locale(errorMessage))
			local popup = StaticPopup_FindVisible and StaticPopup_FindVisible('ADDON_ACTION_FORBIDDEN')
			if popup then
				local label = popup.GetTextFontString and popup:GetTextFontString() or _G[popup:GetName()..'Text']
				local button = popup.GetButton1 and popup:GetButton1() or popup.button1
				if label then label:SetText(message) end
				if button then button:SetEnabled(false) end
				if popup.Resize then popup:Resize() elseif StaticPopup_Resize then StaticPopup_Resize(popup, 'ADDON_ACTION_FORBIDDEN') end
			end
		end)
	end
end

_('Blizzard_HouseEditor', function()
	if HouseEditorFrame then db.Stack:SetFrame(HouseEditorFrame, true) end
	if GeneralDockManager then
		SetPanelAttribute(GeneralDockManager, env.Attributes.IgnoreNode, true)
	end
end)