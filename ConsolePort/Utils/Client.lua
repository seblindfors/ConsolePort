local projectID = WOW_PROJECT_ID;
-- return true or nil (nil for dynamic table insertions)
CPAPI.IsClassicEraVersion = projectID ~= nil and projectID == WOW_PROJECT_CLASSIC or nil;
CPAPI.IsClassicVersion    = projectID ~= nil and projectID == WOW_PROJECT_MISTS_CLASSIC or nil;
CPAPI.IsWrathVersion      = projectID ~= nil and projectID == WOW_PROJECT_WRATH_CLASSIC or nil;
CPAPI.IsRetailVersion     = projectID ~= nil and projectID == WOW_PROJECT_MAINLINE or nil;
CPAPI.IsAnniVersion       = projectID ~= nil and projectID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC or nil;
CPAPI.IsCamelotVersion    = projectID ~= nil and projectID == WOW_PROJECT_CAMELOT or nil;
CPAPI.IsModernVersion     = CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion or nil;
-- Camelot can supply the native soft-interact icon independently of its
-- gamepad navigation provider. Keep the existing opt-in off when unavailable.
CPAPI.HasForeverInteractPlate = CPAPI.IsCamelotVersion and C_NamePlate and C_NamePlate.GetNamePlateForUnit
	and GetCVar and GetCVar('SoftTargetNameplateInteract')~=nil
CPAPI.HasGamepadLight = CPAPI.IsModernVersion and C_GamePad and type(C_GamePad.SetLedColor) == 'function'
	and type(C_GamePad.ClearLedColor) == 'function' and type(CreateColor) == 'function';
function CPAPI.GetMinimapButton()
	if ConsolePortBugJournalButton then return ConsolePortBugJournalButton end
	local button=CreateFrame('Button','ConsolePortBugJournalButton',Minimap)
	button:SetSize(35,27)
	local function anchor()
        local mx,my=Minimap:GetCenter()
        if not CPAPI.Scrub(mx) or not CPAPI.Scrub(my) then return end
        local scale=Minimap:GetEffectiveScale()
        local factor=UIParent:GetEffectiveScale()/scale
        local sw,sh=UIParent:GetWidth()*factor,UIParent:GetHeight()*factor
        local rx,ry=Minimap:GetWidth()/2,Minimap:GetHeight()/2
        local width,height=button:GetSize()
        local extra=button.partner and button.partner:IsShown() and height+3 or 0
        local obstacles={}
        for _,other in ipairs({Minimap:GetChildren()}) do
            if other~=button and other~=button.partner and not other:IsForbidden() and other:IsObjectType('Button') and CPAPI.Scrub(other:IsVisible()) then
                local x,y=other:GetCenter()
                local w,h=other:GetSize()
                if CPAPI.Scrub(x) and CPAPI.Scrub(y) and CPAPI.Scrub(w) and CPAPI.Scrub(h) then
                    local k=other:GetEffectiveScale()/scale
                    obstacles[#obstacles+1]={x*k-mx,y*k-my,w*k/2,h*k/2}
                end
            end
        end
        local bx,by,best
        local function candidate(x,y)
            local l,r=x-width/2,x+width/2
            local b,t=y-height/2,y+height/2+extra
            local off=math.max(0,-mx-l)+math.max(0,mx+r-sw)+math.max(0,-my-b)+math.max(0,my+t-sh)
            local score=off*100000
            for _,o in ipairs(obstacles) do
                score=score+math.max(0,math.min(r,o[1]+o[3]+2)-math.max(l,o[1]-o[3]-2))
                    *math.max(0,math.min(t,o[2]+o[4]+2)-math.max(b,o[2]-o[4]-2))
            end
            if not best or score<best then bx,by,best=x,y,score end
        end
        for _,side in ipairs({1,-1}) do
            for _,fraction in ipairs({.45,0,-.45,.85,-.85}) do
                candidate(side*(rx+width/2+4),ry*fraction-extra/2)
            end
        end
        for _,fraction in ipairs({.55,0,-.55}) do
            candidate(rx*fraction,-ry-height/2-extra-4)
            candidate(rx*fraction,ry+height/2+4)
        end
        button:ClearAllPoints()
        button:SetPoint('CENTER',Minimap,'CENTER',bx,by)
    end
    local pending
	local function schedule()
		if pending then return end
		pending=true
		RunNextFrame(function() pending=nil; anchor() end)
	end
	anchor()
	Minimap:HookScript('OnSizeChanged',schedule)
	Minimap:HookScript('OnShow',schedule)
	button:HookScript('PostClick',schedule)
    button.RefreshDock=schedule
    if EventRegistry then EventRegistry:RegisterCallback('EditMode.Exit',schedule,button) end
	schedule()
	button:SetFrameLevel(Minimap:GetFrameLevel()+6)
	-- A button's native normal texture can be shown again on mouse release.
	-- Keep the logo under the same explicit ownership as the battery regions.
	button.journalLogo=button:CreateTexture(nil,'ARTWORK')
	button.journalLogo:SetAllPoints()
	button.journalLogo:SetTexture([[Interface\AddOns\ConsolePort\Assets\Textures\Logo\CP_Thumb]])
	return button
end
CPAPI.HasGamepadBattery = CPAPI.IsModernVersion and C_GamePad and type(C_GamePad.GetPowerLevel) == 'function'
	and Enum and Enum.GamePadPowerLevel;
CPAPI.HasGamepadVibration = CPAPI.IsModernVersion and C_GamePad and type(C_GamePad.SetVibration) == 'function'
	and type(C_GamePad.StopVibration) == 'function';
CPAPI.IsNativeGamepadUI   = C_GamepadUI ~= nil or nil;

-- Zoom hooks and profile predicates must be available before installing the engine.
CPAPI.HasForeverCamera = CPAPI.IsCamelotVersion and not not (
	GetCameraZoom and CameraZoomIn and CameraZoomOut and IsFlying and IsMounted
	and IsSwimming and IsSubmerged and IsIndoors
	and ((C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress) or IsEncounterInProgress)
	and UnitInVehicle and UnitOnTaxi and UnitIsDeadOrGhost and UnitIsAFK
	and C_AddOns and C_AddOns.IsAddOnLoaded and C_Timer and C_Timer.NewTicker and C_Timer.NewTimer
);

function CPAPI.IsNativeNavigationActive()
	return CPAPI.IsCamelotVersion
		and InputUtil and type(InputUtil.IsGamepadUIEnabled) == "function"
		and InputUtil.IsGamepadUIEnabled() or false;
end

-- Static engine capability. Blizzard UI providers may still load later.
CPAPI.GamepadBindingContext = CPAPI.IsCamelotVersion and Enum.BindingContext
	and Enum.BindingContext.GamepadModeInGameCore or nil;

function CPAPI.CanTargetAny()
	return CPAPI.GamepadBindingContext ~= nil
		and Enum.GamepadTargetingFilters and Enum.GamepadTargetingFilters.All ~= nil
		and C_GamepadTargeting and type(C_GamepadTargeting.SetFilter) == 'function'
		and type(C_GamepadTargeting.Enable) == 'function' and type(C_GamepadTargeting.Disable) == 'function';
end

-- Optional Forever features share the same predicates in settings and runtime.
if CPAPI.IsCamelotVersion then
	local f = {}
	CPAPI.ForeverFeatures = f
	local bag = C_Container
	local slots = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS
	local travel = slots and bag and bag.GetContainerItemID and bag.GetContainerNumSlots
	local mounts, pets, gossip = C_MountJournal, C_PetJournal, C_GossipInfo
	f.ringGenerateall, f.ringGeneratesmart, f.ringGeneratemarkers = true, true, SetRaidTarget
	f.ringGeneratetravel = travel and C_Spell and C_Spell.GetSpellName and GetInventoryItemID
	f.ringGeneratemounts = mounts and mounts.GetMountIDs and mounts.GetMountInfoByID and mounts.GetMountInfoExtraByID
		and mounts.GetMountUsabilityByID and mounts.SummonByID
	f.ringMountFavoritesOnly = f.ringGeneratemounts
	f.ringGenerateprofessions = GetProfessions and GetProfessionInfo and C_Spell and C_Spell.GetSpellName
		and C_SpellBook and C_SpellBook.GetSpellBookItemInfo and C_SpellBook.GetNumSpellBookSkillLines
		and C_SpellBook.GetSpellBookSkillLineInfo and C_TradeSkillUI and C_TradeSkillUI.CanTradeSkillShowCraftingUI
	f.ringGeneratepings = C_Ping and C_Ping.SendMacroPing
	f.ringGenerateaddons = MenuUtil and MenuUtil.CreateContextMenu
	f.ringGeneratepets = pets and pets.GetOwnedPetIDs and pets.GetPetInfoTableByPetID and pets.PetIsSummonable
		and pets.IsCurrentlySummoned and pets.GetPetStats and pets.SummonPetByGUID and pets.DismissSummonedPet
		and pets.SummonRandomPet and pets.HasFavoritePets and C_PetBattles and C_PetBattles.IsInBattle
	f.ringPetsEnabled = f.ringGeneratepets
	f.ringPetLevel, f.ringPetFavorites, f.ringPetUnique, f.ringPetFavoritesOnly =
		f.ringGeneratepets, f.ringGeneratepets, f.ringGeneratepets, f.ringGeneratepets
	f.bagCapacity = slots and bag and bag.GetContainerNumFreeSlots and bag.GetContainerItemInfo and bag.GetContainerNumSlots
		and C_Item and C_Item.GetItemInfo and C_Item.GetItemFamily and Enum.BagIndex
	f.retailFastLoot = f.bagCapacity and Enum.LootSlotType and LootSlot and GetLootSlotType and GetLootSlotInfo and GetLootSlotLink
	f.smartBagCleanup = f.retailFastLoot and bag.GetContainerItemQuestInfo and bag.PickupContainerItem
		and C_Item.GetItemGUID and ItemLocation and ItemLocation.CreateFromBagAndSlot and DeleteCursorItem
	f.retailCollectMail = GetInboxNumItems and C_Timer and C_Timer.NewTimer
	f.retailPersonalRepair = RepairAllItems and GetRepairAllCost and CanMerchantRepair and GetMoney
	f.retailGuildRepair = f.retailPersonalRepair and CanGuildBankRepair and GetGuildBankWithdrawMoney and GetGuildBankMoney
	f.retailQuestTurnIn = gossip and gossip.GetActiveQuests and gossip.SelectActiveQuest and GetNumQuestItems and GetNumQuestCurrencies
		and GetQuestMoneyToGet and IsQuestCompletable and CompleteQuest and GetNumQuestChoices and GetQuestReward
	f.retailSingleGossip = gossip and gossip.GetNumAvailableQuests and gossip.GetNumActiveQuests and gossip.GetOptions
		and gossip.GetText and gossip.SelectOption and Enum.GossipOptionStatus
	f.retailAcceptReady, f.retailReleasePvP = ConfirmReadyCheck, RepopMe
	f.retailGroupSummon = C_SummonInfo and C_SummonInfo.GetSummonConfirmSummoner and C_SummonInfo.ConfirmSummon
		and C_SummonInfo.IsSummonSkippingStartExperience and C_SummonInfo.GetSummonConfirmTimeLeft
	f.retailResurrect = GetCorpseRecoveryDelay and AcceptResurrect and StaticPopup_FindVisible and UnitIsDeadOrGhost
	f.retailShareAccept = StaticPopup_FindVisible and UnitInParty and UnitInRaid
	f.retailBindOnLoot = StaticPopup_Show and hooksecurefunc and GetLootSlotLink and (StaticPopup_FindVisible or StaticPopup_Visible)
	f.retailDepositReagents = C_Bank and C_Bank.CanUseBank and C_Bank.AutoDepositItemsIntoBank and Enum.BankType and Enum.BankType.Character
	f.retailDepositWarbound = f.retailDepositReagents and Enum.BankType.Account and C_Bank.IsItemAllowedInBankType
		and C_Item and C_Item.IsBoundToAccountUntilEquip and C_Item.IsItemBindToAccount and C_Item.GetItemGUID
		and ItemLocation and bag and bag.UseContainerItem and travel
	f.retailTransmogDiscount = StaticPopup_Show and hooksecurefunc and (StaticPopup_FindVisible or StaticPopup_Visible)
		and C_TransmogOutfitInfo and C_TransmogOutfitInfo.IsUsableDiscountAvailable
	f.mountOptions = mounts and mounts.GetDisplayedMountInfo and mounts.GetMountInfoByID and mounts.NeedsFanfare
		and mounts.GetIsFavorite and mounts.SetIsFavorite
	f.petOptions = f.ringGeneratepets and pets.IsJournalUnlocked and pets.PetIsRevoked and pets.PetIsLockedForConvert
		and pets.PetNeedsFanfare and pets.PetIsFavorite and pets.SetFavorite and pets.PetIsTradable
		and pets.PetIsSlotted and pets.PetIsHurt and pets.GetPetLoadOutInfo and pets.SetPetLoadOutInfo
	f.smartFishingBinding = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(131474)
		and UnitChannelInfo and GetBindingKey and SetOverrideBinding and ClearOverrideBindings
	f.socketItems = bag and bag.SocketContainerItem and C_Item and C_Item.GetItemNumSockets
		and C_Item.GetItemGUID and C_Item.DoesItemExist and ItemLocation and ItemLocation.CreateFromEquipmentSlot
		and C_ItemSocketInfo and C_ItemSocketInfo.GetSocketItemInfo and SocketInventoryItem
		and MenuUtil and MenuUtil.CreateContextMenu and OpenAllBags
	f.enchantItems = GetProfessions and GetProfessionInfo and C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill
		and C_TradeSkillUI.CanStoreEnchantInItem and GetTradeTargetItemLink and TRADE_ENCHANT_SLOT
		and C_Item and C_Item.GetItemGUID and C_Item.GetItemLink and C_Item.GetItemID and C_Item.DoesItemExist
		and C_Item.IsLocked and C_Item.IsEquippableItem and ItemLocation and ItemLocation.CreateFromEquipmentSlot
		and MenuUtil and MenuUtil.CreateContextMenu
	local auction = C_AuctionHouse
	f.market = auction and auction.ReplicateItems and auction.IsThrottledMessageSystemReady
		and auction.GetNumReplicateItems and auction.GetReplicateItemInfo and auction.GetReplicateItemLink
		and GetCurrentRegion and GetRealmID and C_Timer and C_Timer.NewTimer and C_Timer.After
		and Enum.TooltipDataType and Enum.TooltipDataType.Item and bag and bag.GetContainerItemInfo
	f.vrBugSound = C_AddOns and C_AddOns.GetAddOnMetadata and debugstack and geterrorhandler and seterrorhandler
		and Minimap and GameTooltip and SOUNDKIT and SOUNDKIT.RAID_WARNING
	local pad = C_GamePad
	f.vrCenterMap = pad and pad.GetAllDeviceIDs and pad.GetDeviceRawState and pad.GetConfig
		and pad.GetAllConfigIDs and pad.SetConfig and pad.DeleteConfig and pad.ApplyConfigs
		and pad.ButtonBindingToIndex and pad.ButtonIndexToConfigName
	f.dynamicBarHUD = C_Timer and C_Timer.NewTimer and UnitExists and InCombatLockdown
	f.hideTalkingHead = C_TalkingHead and C_TalkingHead.GetCurrentLineInfo
end

-- Incoming offers and corpse recovery have distinct native actions. Never accept self-resurrection here.
function CPAPI.GetResurrectionButton()
	if not StaticPopup_FindVisible then return end
	local popup = StaticPopup_FindVisible('RESURRECT_NO_TIMER') or StaticPopup_FindVisible('RESURRECT_NO_SICKNESS') or StaticPopup_FindVisible('RESURRECT')
		or RetrieveCorpse and StaticPopup_FindVisible('RECOVER_CORPSE')
	if popup and not popup:IsForbidden() then
		return popup.GetButton1 and popup:GetButton1() or popup.button1, popup.which
	end
end

-- Shared travel catalogue used by the managed ring and controller feedback.
CPAPI.HearthTravelItems = {
	-- Hearthstones and recall items
	6948, 110560, 140192, 208704, 37118, 44314, 44315, 54452, 64488, 93672,
	142298, 142542, 142543, 162973, 163045, 163206, 165669, 165670, 165802, 166746,
	166747, 168907, 172179, 180290, 182773, 183716, 184353, 188952, 190196, 190237,
	193588, 200630, 206195, 209035, 210455, 212337, 228940, 235016, 236687, 245970,
	246565, 250411, 257736, 263489, 263933, 264367, 265100, 281136, 281615,
}
CPAPI.TravelSpells = {556,50977,193753,18960,126892,3561,3562,3565,3566,3567,3563,32271,32272,33690,35715,49358,49359,53140,88342,88344,132621,132627,176248,224869,281403,344587,395277,446540}
