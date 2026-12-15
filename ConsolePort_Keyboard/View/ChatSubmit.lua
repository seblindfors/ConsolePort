local Keyboard, env, db = ConsolePortKeyboard, CPAPI.GetEnv(...)
if not (CPAPI.IsModernVersion and ChatFrameUtil and ChatFrameUtil.GetActiveWindow) then return end

local send = CreateFrame('Button', 'ConsolePortKeyboardSendChat', Keyboard, 'UIPanelButtonTemplate')
send:SetSize(124, 26)
send:SetPoint('TOP', Keyboard, 'BOTTOM', 0, 0)
send:SetText(SEND_MESSAGE or 'Send message')
send:RegisterForClicks('LeftButtonDown', 'LeftButtonUp', 'MiddleButtonDown', 'MiddleButtonUp')
send:Hide()

-- Retail can receive the actual physical gamepad press on the keyboard frame.
-- A CLICK binding relayed as MiddleButton previously reached SendText and was
-- denied. Leave channel parsing, links, history and slash commands to the edit box.
function Keyboard:IsChatField(edit)
	return edit and edit == GetCurrentKeyBoardFocus() and edit == ChatFrameUtil.GetActiveWindow()
end

function Keyboard:SubmitChatInput()
	local edit = self.focusFrame
	if not self:IsShown() or not self:IsChatField(edit) then return end
	CPAPI.JournalCommunication('controller submit requested')
	edit:OnEnterPressed()
end

if CPAPI.IsRetailVersion then
	local function refresh()
		send:SetShown(Keyboard:IsShown() and not not Keyboard:IsChatField(Keyboard.focusFrame))
	end
	send:RegisterForClicks('LeftButtonUp')
	send:SetScript('OnClick', function() Keyboard:SubmitChatInput() end)
	hooksecurefunc(Keyboard, 'OnFocusChanged', refresh)
	return
end

local owner, key, armed
local function release()
	armed = nil
	if key and not InCombatLockdown() then db.Layers:ReleaseAll(send) end
	key = nil
end

local function refresh()
	local edit = Keyboard.focusFrame
	local visible = Keyboard:IsShown() and Keyboard:IsChatField(edit)
	send:SetShown(not not visible)
	local button = visible and db('keyboardEnterButton')
	if not button or not Keyboard.commands or Keyboard.commands[button] ~= Keyboard.Enter or InCombatLockdown() then return release() end
	if key == button then return end
	release()
	if not owner then
		owner = CreateFrame('Frame', nil, UIParent, 'SecureHandlerStateTemplate')
		owner:SetFrameRef('layers', db.Layers)
		owner:SetAttribute('_onstate-combat', [[
			if newstate == '1' then self:GetFrameRef('layers'):RunAttribute('ReleaseAll', 'ConsolePortKeyboardSendChat') end
		]])
		RegisterStateDriver(owner, 'combat', '[combat] 1; 0')
	end
	if db.Layers:Claim(send, 'MODAL', button, 'click', send, 'MiddleButton') then key = button end
end

function Keyboard:ChatEnterIsBound(button)
	return key == button and not IsModifierKeyDown() and not InCombatLockdown() and self:IsChatField(self.focusFrame)
end

send:SetScript('OnClick', function(_, mouseButton, down)
	local edit = Keyboard.focusFrame
	if not Keyboard:IsChatField(edit) or not send:IsVisible() then armed = nil; return end
	if down then
		armed = nil
		if mouseButton ~= 'MiddleButton' or not Keyboard:Stroke(db('keyboardEnterButton')) then armed = edit end
	elseif armed == edit then
		armed = nil
		edit:OnEnterPressed()
	end
end)
hooksecurefunc(Keyboard, 'OnFocusChanged', function() armed = nil; refresh() end)
hooksecurefunc(Keyboard, 'OnVariableChanged', refresh)
Keyboard:HookScript('OnHide', release)
send:RegisterEvent('PLAYER_REGEN_DISABLED')
send:RegisterEvent('PLAYER_REGEN_ENABLED')
send:SetScript('OnEvent', refresh)
