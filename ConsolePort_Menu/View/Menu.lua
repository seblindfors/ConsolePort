local env, db = CPAPI.GetEnv(...)
local Menu = CPAPI.EventHandler(ConsolePortMenu, {
	'ACTIVE_PLAYER_SPECIALIZATION_CHANGED';
	'PLAYER_LOGIN';
});

local GameMenu, MenuRing = GameMenuFrame, ConsolePortMenuRing;

Menu:SetFrameStrata(GameMenu:GetFrameStrata())
Menu:SetFrameLevel(GameMenu:GetFrameLevel() - 1)

---------------------------------------------------------------
-- Settings
---------------------------------------------------------------
function Menu:OnDataLoaded()
	self:OnSizingChanged()
	if IsLoggedIn() then
		self:PLAYER_LOGIN()
	end
	RunNextFrame(function()
		local x, y = self:GetTargetOffsets(MenuRing)
		if x and not self:IsVisible() then self:SetPoint('CENTER', UIParent, 'BOTTOMLEFT', x, y) end
	end)
	return CPAPI.BurnAfterReading;
end

function Menu:OnSizingChanged()
	self:SetScale(db('gameMenuScale'))
end

function Menu:OnFrameShown(visible, frame)
	self.Owners[frame].visible = visible
	if self.ownerUpdatePending then return end
	self.ownerUpdatePending = true
	RunNextFrame(function()
		self.ownerUpdatePending = nil
		local owner
		if self.Owners[GameMenu].visible and env:IsGameMenuEnabled() then
			owner = GameMenu
		elseif self.Owners[MenuRing].visible then
			owner = MenuRing
		end
		if owner then
			local config = self.Owners[owner]
			self.InnerMask:SetShown(config.isRing)
			self:InterpolatePoints(config, owner)
			self:UpdateMasks(config.isRing)
			if config.callback then config.callback(owner) end
			self:Show()
		else
			self:SetScript('OnUpdate', nil)
			self:Hide()
		end
		self:CheckVisible()
	end)
end

Menu.CheckVisible = CPAPI.Debounce(function(self)
	MenuRing:ShowHints(self:IsVisible(), GameMenu:IsVisible())
end, Menu)

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
Menu.ACTIVE_PLAYER_SPECIALIZATION_CHANGED = Menu.UpdateSpecializationArt
Menu.PLAYER_LOGIN = Menu.ACTIVE_PLAYER_SPECIALIZATION_CHANGED;


---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
do -- Skinning
		local SkinGameMenu = GameMenu and GameMenu.Border and GameMenu.Header and function()
			GameMenu.Border:SetShown(false)
			GameMenu.Header:SetShown(false)
			GameMenuFrameConsolePort:SetPoint('TOP', 0, CPAPI.IsModernVersion and 20 or 50)
		end or GameMenuFrame and GameMenuFrame.Header and GameMenuFrame.Border and function()
			GameMenuFrame.Header:SetShown(false)
			NineSliceUtil.SetLayoutShown(GameMenuFrame.Border, false)
		end or GameMenuFrameHeader and GameMenu and function()
			GameMenuFrameHeader:SetShown(false)
			NineSliceUtil.SetLayoutShown(GameMenu, false)
		end or nop;

	local X_O = CPAPI.IsModernVersion and 100 or 80;
	local Y_O = CPAPI.IsModernVersion and 250 or 160;
	local T_O = CPAPI.IsModernVersion and 116 or 60;
	local B_O = CPAPI.IsModernVersion and 112 or 54;
	
	Menu.Owners = {
		[GameMenu] = {
			tlX = -X_O, tlY = Y_O + 20, brX = X_O, brY = -Y_O;
			ltY =  T_O, lbY = -B_O;
			isRing   = false;
			visible  = false;
			callback = SkinGameMenu;
		};
		[MenuRing] = Menu:NewRingLayout();
	};
end

do -- Hooks
	local OnShow = GenerateClosure(Menu.OnFrameShown, Menu, true)
	local OnHide = GenerateClosure(Menu.OnFrameShown, Menu, false)

	for owner in pairs(Menu.Owners) do
		if owner:IsVisible() then OnShow(owner) end
		owner:HookScript('OnShow', OnShow)
		owner:HookScript('OnHide', OnHide)
	end
end

db:RegisterSafeCallbacks(Menu.OnSizingChanged, Menu,
	'Settings/gameMenuScale'
);