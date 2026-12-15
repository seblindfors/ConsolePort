local _, Data, env, db, name = CPAPI.LinkEnv(...);
---------------------------------------------------------------
LibStub('RelaTable')(name, env);
---------------------------------------------------------------

env.QMenuID = CreateCounter();
env.ActionButton  = LibStub('ConsolePortActionButton');

function env:GetTooltipPromptForClick(clickID, text)
	local device = db.Gamepad.Active;
	local btnID = db('QMenu'..clickID)
	if device and btnID then
		return device:GetTooltipButtonPrompt(btnID, text)
	end
end

function env:AddQMenuFactory(collectionID, factory)
	self:RegisterSafeCallback('QMenu.Loaded', function(QMenu)
		if db(collectionID) then return factory(QMenu) end
		db:RegisterSafeCallback('Settings/'..collectionID, function()
			if db(collectionID) then
				db:UnregisterCallback('Settings/'..collectionID, self)
				factory(QMenu)
			end
		end, self)
	end)
end

---------------------------------------------------------------
ConsolePort:AddVariables({
---------------------------------------------------------------
	_(ACCESSIBILITY_LABEL, INTERFACE_LABEL);
	showAbilityBriefing = _{Data.Bool(true);
		name = 'Show Ability Briefings';
		desc = 'Displays a briefing for newly acquired abilities.';
	};
	useCustomLootFrame = _{Data.Bool(true);
		name = 'Use Custom Loot Frame';
		desc = 'Replaces the default loot frame with a custom version optimized for controller navigation.';
		list = LOOT;
	};
	useGlobalLootTooltip = _{Data.Bool(true);
		name = 'Use Global Loot Tooltip';
		desc = 'Use global game tooltip for loot information, allowing other addons to add information to lootable items.';
		list = LOOT;
	};
	_('Quality of Life', SETTING_GROUP_GAMEPLAY);
	autoThank = _{Data.Bool(false); name='Automatic Thank You Emote'; desc='Use /thank for identifiable players who buff you while solo. Once per player every five minutes during this session.'; hide=not (C_ChatInfo and C_ChatInfo.PerformEmote and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID and UnitGUID and UnitIsPlayer and UnitIsFriend and UnitCanAssist and UnitName and IsPlayerInWorld and IsInGroup and IsInRaid and C_Timer and C_Timer.NewTimer); };
	filterPublicChat = _{Data.Bool(true); name='Filter repetitive public chat'; desc='Suppress repeated public messages from the same sender. Group, guild and private messages are preserved.'; };
	retailCollectMail = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailCollectMail)); name = 'Open all mail on mailbox visit'; desc = 'Starts Blizzard’s Open All when the inbox is ready.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailCollectMail); };
	retailDepositWarbound = _{Data.Bool(true); name = 'Deposit Warbound items in Warband Bank'; desc = 'Move eligible carried Warbound items when opening the Warband Bank. Hold Shift to skip this visit.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailDepositWarbound); };
	retailDepositReagents = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailDepositReagents)); name = 'Deposit reagents on opening bank'; desc = 'Uses character-bank tabs configured for reagents.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailDepositReagents); };
	retailReleasePvP = _{Data.Bool(false); name = 'Release spirit in battlegrounds'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailReleasePvP); };
	retailShareAccept = _{Data.Bool(false); name = 'Accept quests shared by group members'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailShareAccept); };
	retailTransmogDiscount = _{Data.Bool(false); name = 'Confirm transmog using an available discount'; desc = 'Uses the discount after you choose Save Outfit.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailTransmogDiscount); };
	retailFastLoot = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailFastLoot)); name = 'Fast auto loot'; desc = 'Collect loot as soon as it is ready with either loot window when Auto Loot is enabled.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailFastLoot); };
	retailBindOnLoot = _{Data.Bool(false); name = 'Confirm bind-on-pickup loot'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailBindOnLoot); };
	retailAcceptReady = _{Data.Bool(false); name = 'Accept group ready checks'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailAcceptReady); };
	smartBagCleanup = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.smartBagCleanup)); name = 'Bag cleanup beside loot'; desc = 'Automatically list eligible stacks beside full-bag loot. With this off, choose a bag item manually.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.smartBagCleanup); };
	hideTalkingHead = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.hideTalkingHead)); name = 'Hide Talking Head'; desc = 'Hide Talking Head broadcasts, including during combat.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.hideTalkingHead); };
	retailGroupSummon = _{Data.Bool(false); name = 'Accept group summons'; desc = 'Accept ordinary summons out of combat from a current party or raid member.'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailGroupSummon); };
	retailGuildRepair = _{Data.Bool(false); name = 'Repair using guild funds'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailGuildRepair); };
	retailPersonalRepair = _{Data.Bool(false); name = 'Allow repairs with personal funds'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailPersonalRepair); };
	retailQuestTurnIn = _{Data.Bool(false); name = 'Automatically turn in completed quests'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailQuestTurnIn); };
	retailSingleGossip = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailSingleGossip)); name = 'Automatically continue safe dialogue'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailSingleGossip); };
	retailResurrect = _{Data.Bool(not not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailResurrect)); name = 'Automatically accept resurrection and reclaim your corpse'; hide = not (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.retailResurrect); };
	_('Quick Menu', INTERFACE_LABEL);
	QMenuLeftButton = _{Data.Button('PAD1');
		name = table.concat({ACCEPT, PRIMARY, KEY_BUTTON1}, ' | ');
		desc = 'Primary accept button, to use or confirm a quick menu action.';
	};
	QMenuRightButton = _{Data.Button('PAD3');
		name = table.concat({ACCEPT, SECONDARY, KEY_BUTTON2}, ' | ');
		desc = 'Secondary accept button, to use or confirm a quick menu action.';
	};
	QMenuMiddleButton = _{Data.Button('PAD4');
		name = table.concat({SPECIAL, KEY_BUTTON3}, ' | ');
		desc = 'Button to handle contextual actions, such as adding items to the utility ring or passing on loot.';
	};
	QMenuCancelButton = _{Data.Button('PAD2');
		name = CANCEL;
		desc = 'Button to cancel or exit the quick menu.';
		note = 'The quick menu binding can be used to close the menu as well.';
	};
	QMenuCollectionBuffs = _{Data.Bool(true);
		name = SHOW_BUFFS or 'Show Buffs';
		desc = 'Show active buffs in the quick menu.';
		list = SETTING_GROUP_GAMEPLAY;
	};
	QMenuCollectionDebuffs = _{Data.Bool(true);
		name = SHOW_DEBUFFS or 'Show Debuffs';
		desc = 'Show active debuffs in the quick menu.';
		list = SETTING_GROUP_GAMEPLAY;
	};
	QMenuCollectionGroupLoot = _{Data.Bool(true);
		name = LOOT;
		desc = 'Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.';
		list = SETTING_GROUP_GAMEPLAY;
		hide = CPAPI.IsRetailVersion;
	};
	QMenuCollectionPet = _{Data.Bool(true);
		name = PET;
		desc = 'Show pet action bar in the quick menu.';
		list = SETTING_GROUP_GAMEPLAY;
	};
	QMenuCollectionPing = _{Data.Bool(true);
		name = PING_SYSTEM_LABEL or 'Ping';
		desc = 'Show ping commands in the quick menu.';
		list = SETTING_GROUP_GAMEPLAY;
		hide = not CPAPI.IsModernVersion;
	};
})
