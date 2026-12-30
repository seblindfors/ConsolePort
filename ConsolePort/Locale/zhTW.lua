local L = select(2, ...).Locale;
---------------------------------------------------------------
-- zhTW 繁體中文 traditional Chinese
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = '此形態當前處於激活狀態，你的主動作條正在顯示與之相關的技能。'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = '將鏡頭拉近。按住進行連續縮放。'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = '將鏡頭拉遠。按住進行連續縮放。'; -- en:a6b9d796
L.DESC_INSPECT                = '開啟目標的單位選單，按住選擇目標按鈕時顯示團隊標記。使用遊戲內建的觀察按鈕。'; -- en:0290b557
L.DESC_INTERACT               = '與軟目標互動、攻擊敵方目標或拾取。按住可切換自動拾取。使用遊戲內建的互動按鈕。'; -- en:3b3e14ba
L.DESC_OPENALLBAGS            = '打開/關閉所有背包。'; -- en:4a74797f
L.DESC_RING_TARGET            = '以環形顯示你的單位池，讓你可以使用徑向搖桿選擇目標單位。'; -- en:294b636e
L.DESC_TARGET_ANY             = '按住以用準星瞄準任意單位，無論友方還是敵方。放開時選擇準星選中的單位。'; -- en:80342d8d
L.DESC_SHORTCUTS              = '按住時，一組按鍵會執行其他綁定，例如上一頁和下一頁快捷列，並且一個搖桿可縮放鏡頭。這組按鍵在設定中選擇。'; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND    = '在你附近的友方玩家和角色之間切換。'; -- en:fe545284
L.DESC_TARGET_FRIENDLY        = '按住以用準星瞄準友方單位。短按選擇最近的友方。與「選擇敵方目標」一同按住時，開啟快捷操作。'; -- en:2a10707f
L.DESC_TARGET_HOSTILE         = '按住以用準星瞄準敵方單位。短按選擇最近的敵方。與「選擇友方目標」一同按住時，開啟快捷操作。'; -- en:a0bc0385
L.DESC_TOGGLEWORLDMAP_CLASSIC = '顯示/關閉世界地圖。'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = '顯示/關閉世界地圖和任務日誌。'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s（按住）'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = '|cFF00FFFF%s|r 環'; -- en:68d18518
L.NAME_EASY_MOTION            = '目標單位框架（按住）'; -- en:e6f0c131
L.NAME_INSPECT                = '觀察'; -- en:18ca87af
L.NAME_INTERACT               = '智慧互動'; -- en:482c925f
L.NAME_PAGE_NEXT              = '下一頁'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = '上一頁'; -- en:27e16676
L.NAME_QUICK_MENU             = '快捷菜單'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = '團隊光標(焦點)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = '團隊光標（目標）'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = '切換團隊光標'; -- en:79fb9d46
L.NAME_RING_MENU              = '菜單環'; -- en:8d7e5939
L.NAME_RING_PET               = '寵物環'; -- en:8dab5a0e
L.NAME_RING_TARGET            = '目標環（按住）'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = '工具環'; -- en:96bc880d
L.NAME_SHORTCUTS              = '快捷操作（按住）'; -- en:6a063f5e
L.NAME_TARGET_ANY             = '選擇任意目標（按住）'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = '選擇友方目標（按住）'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = '選擇敵方目標（按住）'; -- en:bc8d3927
L.NAME_TOOLBAR                = '切換工具列'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = '切換界面光標'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = '%s 已綁定到 %s：它點擊遊戲世界，並在游標啟用時作為介面上的%s。'; -- en:fd73841a
L.PROMPT_MOUSE_EMULATION      = '%s 在游標啟用時作為介面上的%s，現在也已綁定到 %s 以點擊遊戲世界。'; -- en:24ae4e58
L.RING_EMPTY_DESC             = '你在此環中尚未放置任何能力。'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[激活此形態將自動切換你的主動作條以顯示與此形態相關的技能。

該形態與你的主動作條共享快捷鍵，允许你使用常規組合鍵访問此形態中的技能。

當你退出此形態時，你的主動作條將恢複到之前的狀態，顯示你的常規技能。]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[主動作條是你放置循環技能和其他常用動作的主要位置。

該動作條是動態的，可以根據你當前的狀况自動切換到不同的页面。

例如，當你進入載具、參與宠物對戰、變身為不同形態、進入戰斗姿態或控製其他單位時，主動作條會切換到特殊的技能組。

這允许你访問特定情境下的技能，无需手動更改你的動作條設置。

當你回到正常狀態時，你的常規技能將重新出現在動作條上。]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[由於動作條系統最初的設計方式，動作條的實際页码并不總是與顯示的名称匹配。

如果你没有使用自定義動作页面解決方案，可以忽略此差异。两者都顯示以供參考。]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00清空 %s|r
你確定要清空此環吗？]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	你的手柄類型 (%s) 的推荐設置已應用。
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	你的手柄類型 (%s) 没有任何推荐設置可應用。
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	為你的單位框架中的每一個單位生成一個快捷鍵，
	按下對應快捷鍵即可切換目標。

	按住快捷鍵，然後點擊你要選擇的目標上
	看到的提示鍵，然後釋放快捷鍵即可更改目標。

	強烈推薦5人本中的治療職業使用，
	因為它提供了在較小組中非常快速的目標選擇方法。

	在團隊中，該功能在選取目標時操作可能過於複雜，會較為難用。
	該功能是切換友方目標的方案之一，請參閱"團隊光標"查看另一個方案。
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	額外動作按鈕容納一種临時能力，用於
	各種任務、場景和首领戰斗。

	當此快捷鍵未設置時，額外動作按鈕始終
	可在工具環上使用。

	此按鈕作為常規動作按鈕出現在你的手柄動作條上，
	但你无法更改其內容。
]]; -- en:6dd42998
L.DESC_INTERACTTARGET = [[
	允许你與游戏世界中的 NPC 和對象互動。

	具有與居中光標相同的能力，但不需要你將光標或准星直接對准目標。

	可交互對象在範圍內時會被高亮顯示。
]]; -- en:b1478add
L.DESC_JUMP = [[
	還可以用於在水下向上游泳、與飞行坐騎一起上升，
	以及在驭龍術中起飞或向上扑翼。

	跳跃對於在執行需要拇指的左手動作時
	弥补移動中的空隙很有用。

	在常規設置中，左摇杆控製你的移動。
	如果你需要在移動中按下方向鍵組合，
	可以使用跳跃來维持你的前進動量，同時
	短暫地將拇指从摇杆上移開。
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	用於開啟/關閉自由光標模式，在該模式下你可以使用鏡頭桿（一般為右搖桿）移動鼠標指針
	綁定到此處的單一按鈕在游標啟用時也會在介面上執行左鍵點擊。
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	用於切換居中光標模式，允许你在游戏世界的中心固定鼠標位置與對象和角色互動。
	綁定到此處的單一按鈕在游標啟用時也會在介面上執行右鍵點擊。
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	一個快捷菜單，集中游戏中常用的操作，
	例如對組隊戰利品進行掷骰、取消增益效果
	或使用背包中的物品。
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	切換一個夹緊到你屏幕上單位框架的光標，
	允许你在保持另一個目標的同時治疗友方玩家。

	團隊光標也可以設置為直接目標選擇，
	移動光標會切換你當前的目標。

	使用時，團隊光標占用一組
	方向鍵組合來控製光標位置。

	在路由模式下，光標不會重新路由宏或
	模糊的法術，例如牧師的「忏悔」。

	请參阅「單位框架瞄准」以获取其他選擇。
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	一個環形菜單，你可以在其中添加你不想為之牺牲動作條空間的
	物品、法術、宏和坐騎。

	要使用，按住快捷鍵，朝你想選擇的物品方向倾斜你的摇杆，
	然後釋放快捷鍵。

	要从環中删除物品，將該物品聚焦後按提示框提示操作。
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	一個環形菜單，將常用面板和頻繁操作
	集中在一個地方以便快速訪問。

	該環還可以通過切換頁面從遊戲菜單中訪問，
	無需單獨綁定。
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	一個環形菜單，允許你控制當前的寵物。
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	一個環形菜單，你可以在其中添加你不想為之牺牲動作條空間的
	物品、法術、宏和坐騎。

	要使用，按住快捷鍵，朝你想選擇的物品方向倾斜你的摇杆，
	然後釋放快捷鍵。

	要向環中添加物品，按界面光標的提示操作，
	或者，用你的鼠標光標拾取物品，然後按快捷鍵將其放入環中。

	要从環中删除物品，將該物品聚焦後按提示框提示操作。

	工具環會自動添加未放在你動作條上的任務物品和临時能力。
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	在你面前最近的敌方目標之間切換。
	没有當前目標時，將選擇最居中的敌人。
	否則，它將在最近的目標之間循環。

	按住可在決定切換目標之前
	高亮顯示目標。

	建議用作辅助目標選擇快捷鍵，
	或在休闲游戏中用作主要目標選擇快捷鍵，
	或者當目標扫描需要太多精度而不舒适時使用。

	不建議用於地下城或其他高精度場景。
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	在你面前的狹窄圓錐中掃描敵人。
	按住可持續切換，直至鬆開。

	特別適用於在戰鬥中快速切換目標
	精確度高。

	最靠近圓錐中心的目標將被優先選擇。
	如果目標更接近圓錐中心，即使他離你距離更遠，也會被優先選擇。

	推薦大多數玩家將其設置為主要的切換目標快捷鍵。 
]]; -- en:2de05bb9
L.DESC_TOGGLEAUTORUN = [[
	自動奔跑將使你的角色继续朝你面對的方向移動，
	而无需你的任何输入。

	自動奔跑對於减轻長時間移動的拇指疲劳很有用，
	或者在你移動時解放你的拇指做其他事情。
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	菜單快捷鍵處理鍵盤上按下 Esc 鍵時发生的所有功能。
	它根據當前游戏狀態處理不同的操作。

	如果有與法術或目標選擇相關的正在進行的動作，
	它們將被取消。在有活動目標的情况下按下快捷鍵
	將清除它。在施法時按下快捷鍵將
	中斷施法。

	快捷鍵還根據屏幕上當前顯示的內容處理
	各種其他情况。例如，如果有面板
	打開，例如法術書，快捷鍵將執行
	必要的操作來關閉或隐藏它。

	如果以上情况都不适用，按下時游戏菜單將
	打開或關閉。
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	開啟快捷列工具列，其中包含微型選單、
	背包欄位和捷徑。
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	PlayStation 4 控製器（也称為 DualShock 4）是 Sony 的上一代手柄。

	它是一款功能丰富的手柄，具有觸摸板、動作控製以及在游戏中支持其所有按鈕。

	要充分利用所有功能，你可能需要安裝 PlayStation Accessories (Windows)。
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	PlayStation 5 控製器（也称為 DualSense）目前是《魔兽世界》最好的手柄。

	它是目前最完整的手柄，具有動作控製、觸摸板，以及在 Edge 變體的情况下，原生背部拨片。
	手柄上的所有按鈕都可以在游戏中使用。

	要充分利用所有功能，你可能需要安裝 PlayStation Accessories (Windows)。
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Steam Deck 通常通過 Steam 客戶端的 Proton 运行《魔兽世界》。

	通過 Steam 玩游戏時，設備應使用至少覆盖標准 Xbox 布局的游戏配置文件。

	手柄+鼠標觸控板提供了坚實的基础。

	Steam Deck 不能在《魔兽世界》中原生使用其拨片。
	可以使用模拟或在 Steam Input 設置中使用鍵盤鍵來映射拨片。

	游戏內 Steam Deck 预設也可能适合其他掌上电腦，因為控製布局相似。
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	Nintendo Switch Pro 控製器的布局與 Xbox 控製器類似，但按鈕標簽反轉。

	Pro 控製器有四個中央按鈕，使其相對於標准 Xbox 控製器略有優势。

	Nintendo Switch 2 Pro 控製器不能在游戏中原生使用其拨片或 C 按鈕。
	使用外部软件，例如 Steam 或 reWASD，可以將它們映射到鍵盤鍵，允许在游戏中使用。
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Xbox 變體是最常見的手柄，并被《魔兽世界》良好支持。

	Xbox Elite 控製器不能在游戏中原生使用其拨片，但可以使用它們來模拟其他手柄按鈕，
	使用 Xbox Accessories 應用 (Windows)。

	使用外部软件，例如 Steam 或 reWASD，可以將拨片映射到鍵盤鍵，允许在游戏中使用。

	中央按鈕保留給 Xbox Guide，无法在游戏中使用。

	也推荐用於 Steam Input，與其模拟的 Xbox 360 控製器一致。
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00導出|r

選擇你要導出的數據。將生成一個字符串，你可以將其粘貼到另一個客戶端，或與他人分享。

使用 %s 複製字符串。
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00导入|r

在下面粘貼导出的字符串，然後加載并選擇要导入的數據。导入的數據將在适用時覆盖你當前的數據。

使用 %s 从源複製字符串，使用 %s 在下面粘貼字符串。
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00导入|r

导入失敗：
]]; -- en:a7555666
L.LINK_COPY = [[
	鏈接到 %s。

	按 Ctrl+A 選擇，Ctrl+C 複製。

	在浏览器中粘貼 (Ctrl+V) 鏈接。
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	你可以在這個社區中获得支持、讨論玩法、分享想法，并結識誌同道合的玩家。

	點擊此處加入服務器。
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	這個插件的開发和维护需要大量的時間和精力，
	但 ConsolePort 將始終完全免費。

	成為 Patreon 支持者以解鎖你的 Discord 徽章，并支持項目的未來。

	點擊此處成為讚助者。
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	捐款將直接重新投入插件的開发和维护。

	任何贡献，无論大小，都將受到高度讚赏。

	點擊此處通過 PayPal 捐款。
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s 已綁定到 %s：它點擊遊戲世界。作為介面上的%s需要單一按鈕，因此該功能已關閉。

	要為介面選擇按鈕，請查看 %s > %s > %s。
]]; -- en:6bd55d64
L.REMOVE_RING_TEXT = [[|cFFFFFF00移除 %s|r
你確定要移除此環吗？]]; -- en:1a461a1a
L.RING_MENU_DESC = [[創建你自己的環形菜單，你可以在其中添加不想犧牲動作欄空間的物品、法術、宏和坐騎。

要使用，請按住選定的快捷鍵，向你要選擇的物品方向傾斜搖桿，然後釋放快捷鍵。

默認環或 |CFF00FF00工具環|r 具有特殊屬性，可以幫你使用任務物品或其他交互物品，並且不是靜態的。它將根據需要自動添加和移除物品。

如果你想創建一個在輸出循環中用到的環，強烈建議使用自定義環而不是工具環。]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00設置快捷鍵|r

%s 在 %s 中尚未分配快捷鍵。

按下按鈕組合以為此插槽選擇一個新的快捷鍵。

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00設置快捷鍵|r

按下按鈕組合以為 %s 選擇一個新的快捷鍵。

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s（帳號預設）';
L['%s (chosen for this character)'] = '%s（此角色已選擇）';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s 預設關閉，已被停用。請在設定 > 模組中開啟。';
L['%s remaining'] = '剩餘 %s';
L['%s will be disabled the next time the interface is reloaded.'] = '%s將在下次重新載入介面時停用。';
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = '用於摄像機的 2D 死區，同時考虑俯仰和偏航运動。';
L['2D deadzone for movement that takes into account X and Y movement together.'] = '用於移動的 2D 死區，同時考虑 X 和 Y 移動。';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = '左側的快捷列承載你的快捷鍵。其上的每條規則都是一個條件，並用線纜連到右側的一個快捷列。';
L['A button cluster for all modifiers of a single button.'] = '單個按鈕所有修飾鍵的按鈕集群。';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = '集群條下方有水平放置的工具栏。';
L['A cluster bar with a toolbar below it.'] = '集群條下方有工具栏。';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = '條件就是巨集條件語句，自訂條件可以使用其中任意一個。掃描 QR 碼查看完整清單。';
L['A divider to separate elements.'] = '用於分隔元素的分隔符。';
L['A friendly soft target can be acquired while having an enemy hard target.'] = '在拥有敌對硬目標的同時，可以获取友善软目標。';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = '未綁定任何內容的修飾鍵組合不會觸發任何操作，而不會回退到無修飾鍵的按鈕。';
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = '修飾鍵會獲得專屬快捷列，不與任何鍵組合。開啟點按鎖定時：雙擊切換到該快捷列，直到再次點按。關閉時：點按後按住即可在按住期間使用。';
L['A regular action bar.'] = '常規動作條。';
L['A ring of buttons for pet commands.'] = '用於宠物指令的按鈕環。';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = '規則作用於 ConsolePort 在其快捷列上顯示的按鈕。';
L['A texture or atlas with conditional file, size, color and scale.'] = '帶有條件檔案、大小、顏色和縮放的材質或圖集。';
L['About'] = '關於';
L['Acceleration of cursor per second as it continues to move.'] = '光標在继续移動時每秒的加速度。';
L['Accent Color'] = '強調色';
L['Accept Button'] = '接受按鈕';
L['Action'] = '動作';
L['Action Bar'] = '快捷列';
L['Action Bar Configuration'] = '動作條配置';
L['Action bar is scaled separately.'] = '動作條單独缩放。';
L['Action Bar Loadout'] = '動作條配置';
L['Action Bar Loadout (Deprecated)'] = '動作條配置（已棄用）';
L['Action Bar Paging'] = '快捷列翻頁';
L['Action Bar Presets'] = '動作條预設';
L['Action Bar Setup'] = '動作條設置';
L['Action Button'] = '動作按鈕';
L['Action Button Group'] = '動作按鈕組';
L['Action Page'] = '動作页面';
L['Action Page Condition'] = '動作页面條件';
L['Action Page Response'] = '動作页面響應';
L['Activate targeting components only while their bindings are in use.'] = '僅在相應快捷鍵被使用時激活目標選擇組件。';
L['Active Color'] = '活動颜色';
L['Active Device'] = '活動設備';
L['Add a new element to your loadout.'] = '向你的配置添加新元素。';
L['Add condition'] = '新增條件';
L['Add Key'] = '新增按鍵';
L['Add Layer'] = '新增層';
L['Add Row'] = '新增列';
L['Add slot range'] = '新增插槽範圍';
L['Add the interact binding to the interact tooltip.'] = '在互動提示框中加入互動按鍵。';
L['Add to %s'] = '添加到 %s';
L['Add, remove or reset a frame from cursor stack.'] = '从光標堆栈添加、删除或重置框架。';
L['Affects both mouse and gamepad.'] = '影響鼠標和手柄。';
L['Aim With Reticle'] = '使用準星瞄準';
L['Alignment'] = '對齐';
L['Alignment of the counter text on buttons.'] = '按鈕上計數器文本的對齐方式。';
L['Alignment of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的對齐方式。';
L['Alignment of the macro text on buttons.'] = '按鈕上宏文本的對齐方式。';
L['All characters'] = '所有角色';
L['All combines all connected devices into one.'] = '「全部」將所有连接的設備合并為一個。';
L['Allow binding discrete radial stick inputs.'] = '允许绑定離散的徑向摇杆输入。';
L['Allow binding multiple combos to the same binding.'] = '允许將多個組合绑定到同一快捷鍵。';
L['Allow Binding Overlap'] = '允许快捷鍵重叠';
L['Allow casting on mouseover targets, when enabled in the game options.'] = '在遊戲選項中啟用後，可對滑鼠懸停目標施法。';
L['Allow cursor to interact with and show preference for group loot frames.'] = '允许光標與組隊拾取框架交互并優先顯示。';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = '允许光標與彈出窗口和静態對話框交互并優先顯示。';
L['Allow cursor to interact with the entire interface, not only panels.'] = '允许光標與整個界面交互，而不僅僅是面板。';
L['Allow Radial Bindings'] = '允许徑向快捷鍵';
L['Allows the use of the touchpad to control cursor movement.'] = '允许使用觸摸板控製光標移動。';
L['Alphabet to use for dictionary suggestions and word processing.'] = '用於字典建議和文字處理的字母表。';
L['Alt held'] = '按住 Alt';
L['Always keep cursor centered and visible when controlling camera.'] = '控製摄像機時始終保持光標居中并可見。';
L['Always Show'] = '總是顯示';
L['Always Show All Buttons'] = '始終顯示所有按鈕';
L['Always Show Cursor'] = '始終顯示游標';
L['Always show nameplate for soft enemy target.'] = '始終為软敌方目標顯示姓名板。';
L['Always show nameplate for soft friendly target.'] = '始終為软友方目標顯示姓名板。';
L['An action button in a group.'] = '組中的動作按鈕。';
L['Analog Movement'] = '模拟移動';
L['Anchor'] = '锚點';
L['Anchor point of parent to pair with.'] = '父級用於配對的锚點。';
L['Anchor point of the counter text on buttons.'] = '按鈕上計數器文本的锚點。';
L['Anchor point of the hotkey icon on group buttons.'] = '組按鈕上快捷鍵圖標的锚點。';
L['Anchor point of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的锚點。';
L['Anchor point of the macro text on buttons.'] = '按鈕上宏文本的锚點。';
L['Anchor point to attach.'] = '用於附加的锚點。';
L['Appearance'] = '外觀';
L['Apply default settings to the current category or all settings.'] = '將默認設置應用於當前類別或所有設置。';
L['Arc Allowance'] = '弧度允许';
L['Are you sure you want to delete %s from %s?'] = '你確定要从 %s 删除 %s 吗？';
L['Are you sure you want to overwrite %s with %s?'] = '你確定要用 %s 覆盖 %s 吗？';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = '你確定要重新生成鍵盤字典吗？你將丢失所有自定義短語。';
L['Are you sure you want to reset all device profiles?'] = '你確定要重置所有設備配置文件吗？';
L['Are you sure you want to reset the keyboard grid layout?'] = '確定要重設鍵盤網格配置嗎？';
L['Are you sure you want to reset the keyboard layout?'] = '你確定要重置鍵盤布局吗？';
L['Are you sure you want to reset your device profile?'] = '你確定要重置你的設備配置文件吗？';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = '你確定要清除鍵盤字典吗？它當前包含 %d 個單詞。';
L['Area where the interact key can find a suitable target.'] = '互動鍵可以找到合适目標的區域。';
L['Art'] = '美術';
L['Artifact Power'] = '神兵之力';
L['Artwork flavor.'] = '美術风格變體。';
L['Artwork for the interface.'] = '界面美術。';
L['Artwork style.'] = '美術樣式。';
L['Assign or clear bindings for this set.'] = '為此集合分配或清除快捷鍵。';
L['Assist Mode'] = '協助模式';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = '將敵方、友方、瞄準和準星提示框附著到單位的姓名板上（如果有）。';
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = '將互動提示框附著到單位的姓名板上（如果有）。';
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = '自動調整你的摄像機，允许你使用單個摇杆控製移動。';
L['Auto-Sell Gear Level Limit'] = '自動出售裝備等級限製';
L['Auto-Sell Junk'] = '自動出售杂物';
L['Auto-set target to match soft target.'] = '自動設置目標以匹配软目標。';
L['Automatic Binding Backups'] = '自動快捷鍵備份';
L['Automatic Cursor Timeout'] = '自動光標超時';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = '自動將追踪的任務物品和額外法術添加到主工具環。';
L['Automatically backup your bindings when you change them, for import and export.'] = '當你更改快捷鍵時自動備份它們，用於导入和导出。';
L['Automatically Bind Extra Items'] = '自動绑定額外物品';
L['Automatically Control Cursor Pickups'] = '自動控製光標拾取';
L['Automatically control cursor when picking up items.'] = '拾取物品時自動控製光標。';
L['Automatically disabled if an inactive component is clicked from a macro.'] = '如果通過宏點擊了未激活的組件，將自動禁用。';
L['Automatically sell junk when interacting with a merchant.'] = '與商人互動時自動出售杂物。';
L['Axis Interpretation'] = '轴解釋';
L['Azerite'] = '艾澤萊';
L['Bag controls on the toolbar.'] = '工具列上的背包控制項。';
L['Bags'] = '背包';
L['Balance'] = '平衡';
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = '基本重定向无法路由宏或模糊的法術。使用目標模式或焦點模式以及 [@focus] 宏來控製行為。';
L['Battery Level'] = '电池电量';
L['Behavior'] = '行為';
L['Bind Cursor Items'] = '綁定光標物品';
L['Binding Catch Timeframe'] = '快捷鍵捕获時間';
L['Blend Mode'] = '混合模式';
L['Blend mode of the artwork.'] = '美術的混合模式。';
L['Blizzard Bars'] = '暴雪快捷列';
L['Blizzard_Collections'] = 'Blizzard_Collections';
L['Blizzard_DelvesCompanionConfiguration'] = 'Blizzard_DelvesCompanionConfiguration';
L['Blizzard_EditMode'] = 'Blizzard_EditMode';
L['Blizzard_HelpPlate'] = 'Blizzard_HelpPlate';
L['Blizzard_HouseEditor'] = 'Blizzard_HouseEditor';
L['Blizzard_HousingTemplates'] = 'Blizzard_HousingTemplates';
L['Blizzard_MapCanvas'] = 'Blizzard_MapCanvas';
L['Blizzard_PlayerSpells'] = 'Blizzard_PlayerSpells';
L['Blizzard_PVPMatch'] = 'Blizzard_PVPMatch';
L['Blizzard_SharedMapDataProviders'] = 'Blizzard_SharedMapDataProviders';
L['Bluetooth'] = '藍牙';
L['Border Vertex Color'] = '邊框頂點颜色';
L['Bottom Bar Text Format'] = '下方監視條文字格式';
L['Bottom Bar Text Visibility'] = '下方監視條文字顯示';
L['Breadth'] = '宽度';
L['Breadth of the divider.'] = '分隔符的宽度。';
L['Button %d'] = '按鈕 %d';
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = '當給定條件适用時用於單擊的按鈕或組合，否則作為常規快捷鍵操作。';
L['Button Set'] = '按鈕集';
L['Button that emulates '] = '模拟以下按鍵的按鈕：';
L['Button that emulates the '] = '模拟以下按鍵的按鈕：';
L['Button to cancel or exit the quick menu.'] = '取消或退出快捷菜單的按鈕。';
L['Button to handle cancel actions, such as exiting menus.'] = '處理取消操作（如退出菜單）的按鈕。';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = '處理上下文操作（如向工具環添加物品或對戰利品棄權）的按鈕。';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = '處理上下文操作（如向工具環添加物品）的按鈕。';
L['Button to insert suggested word.'] = '用於插入建議單詞的按鈕。';
L['Button to move the cursor down.'] = '向下移動光標的按鈕。';
L['Button to move the cursor left.'] = '向左移動光標的按鈕。';
L['Button to move the cursor right.'] = '向右移動光標的按鈕。';
L['Button to move the cursor up.'] = '向上移動光標的按鈕。';
L['Button to replicate left click. This is the primary interface action.'] = '複製左鍵單擊的按鈕。這是主要的界面操作。';
L['Button to replicate right click. This is the secondary interface action.'] = '複製右鍵單擊的按鈕。這是次要的界面操作。';
L['Button to select next suggested word.'] = '選擇下一個建議單詞的按鈕。';
L['Button to select previous suggested word.'] = '選擇上一個建議單詞的按鈕。';
L['Button to switch to the next keyboard layer.'] = '切換到下一個鍵盤層的按鈕。';
L['Button to type the selected key.'] = '輸入所選按鍵的按鈕。';
L['Button to use for combo hotkey 1.'] = '用於組合快捷鍵 1 的按鈕。';
L['Button to use for combo hotkey 2.'] = '用於組合快捷鍵 2 的按鈕。';
L['Button to use for combo hotkey 3.'] = '用於組合快捷鍵 3 的按鈕。';
L['Button to use for combo hotkey 4.'] = '用於組合快捷鍵 4 的按鈕。';
L['Button to use for combo hotkey 5.'] = '用於組合快捷鍵 5 的按鈕。';
L['Button to use for combo hotkey 6.'] = '用於組合快捷鍵 6 的按鈕。';
L['Button to use for combo hotkey 7.'] = '用於組合快捷鍵 7 的按鈕。';
L['Button to use for combo hotkey 8.'] = '用於組合快捷鍵 8 的按鈕。';
L['Button to use to erase characters.'] = '用於擦除字符的按鈕。';
L['Button to use to move the cursor leftwards.'] = '用於向左移動光標的按鈕。';
L['Button to use to move the cursor rightwards.'] = '用於向右移動光標的按鈕。';
L['Button to use to trigger the enter command.'] = '用於觸发回車命令的按鈕。';
L['Button to use to trigger the escape command.'] = '用於觸发 Esc 命令的按鈕。';
L['Button to use to trigger the space command.'] = '用於觸发空格命令的按鈕。';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = '用於關閉環形選單而不使用任何內容的按鍵。遊戲選單鍵同樣會關閉環形選單。';
L['Button used to confirm a selected item from a ring.'] = '用於確認从環中選擇的物品的按鈕。';
L['Button used to remove a selected item from an editable ring.'] = '用於从可编辑環中删除選定物品的按鈕。';
L['Button |cFF00FFFF%s|r'] = '按鈕 |cFF00FFFF%s|r';
L['Buttons'] = '按鈕';
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = '模拟修飾鍵的按鈕在時間範圍內按下并釋放時，將觸发快捷鍵。';
L['Buttons in the cluster bar.'] = '集群條中的按鈕。';
L['Buttons in the group.'] = '組中的按鈕。';
L['By default, shows modifiers on mouseover and on cooldown.'] = '默認情况下，在鼠標悬停和冷却時顯示修飾鍵。';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = '手中的線纜：%s。把它放到一個快捷列上即可插入。';
L['Camera 2D Deadzone'] = '摄像機 2D 死區';
L['Camera Look'] = '摄像機查看';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = '摄像機查看是基於當前模拟输入的临時摄像機轉動。';
L['Camera Pitch Axis'] = '摄像機俯仰轴';
L['Camera Pitch Speed'] = '摄像機俯仰速度';
L['Camera Pitch-Only Deadzone'] = '摄像機僅俯仰死區';
L['Camera speed for pitch - moving up/down.'] = '用於俯仰的摄像機速度 — 上/下移動。';
L['Camera speed for yaw - turning left/right.'] = '用於偏航的摄像機速度 — 左/右轉動。';
L['Camera Yaw Axis'] = '摄像機偏航轴';
L['Camera Yaw Speed'] = '摄像機偏航速度';
L['Camera Yaw-Only Deadzone'] = '摄像機僅偏航死區';
L['Cancel Button'] = '取消按鈕';
L['Cannot open configuration menu in combat.'] = '戰斗中无法打開配置菜單。';
L['Cannot swap bags in combat.'] = '戰鬥中無法更換背包。';
L['Casting Bar'] = '施法栏';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = '在沒有可協助目標時施放此法術，將打開目標環以選擇目標。';
L['Center Gap'] = '中心間隙';
L['Center gap, as fraction of overall crosshair size.'] = '中心間隙，占整個准星大小的比例。';
L['Change before touchpad moves the cursor.'] = '觸摸板移動光標前的阈值。';
L['Change bluetooth state for active device.'] = '更改活動設備的藍牙狀態。';
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = '更改團隊光標获取目標的方式。重定向和焦點模式將重新路由适當的法術而不改變你的目標。';
L['Change or print a value from the active device configuration.'] = '从活動設備配置中更改或打印值。';
L['Character Specific'] = '角色特定';
L['Charging'] = '充電中';
L['Choose'] = '選擇';
L['Choose a negative value to invert the axis.'] = '選擇负值以反轉轴。';
L['Choose what the bottom or only watch bar text displays.'] = '選擇下方或唯一的監視條文字顯示的內容。';
L['Choose what the top watch bar text displays.'] = '選擇上方監視條文字顯示的內容。';
L['Choose when to show text on the bottom or only watch bar.'] = '選擇何時在下方或唯一的監視條上顯示文字。';
L['Choose when to show text on the top watch bar.'] = '選擇何時在上方監視條上顯示文字。';
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = '選擇此角色或所有角色是使用各自的配置和快捷列設定，還是使用共享的設定。按鍵綁定和快捷列內容仍按角色保存。';
L['Class Bar'] = '職業栏';
L['Class Colored Health'] = '職業顏色生命值';
L['Clear all items from this set.'] = '清除此集合中的所有物品。';
L['Clear Binding'] = '清除快捷鍵';
L['Clear configured gamepad bindings and reload interface.'] = '清除配置的手柄快捷鍵并重新加載界面。';
L['Clear Focus Deadzone'] = '清除焦點死區';
L['Clear Focus Mode'] = '清除焦點模式';
L['Clear Focus Time'] = '清除焦點時間';
L['Clear Slot'] = '清除插槽';
L['Clear slot or binding'] = '清除插槽或快捷鍵';
L['Click here to reset your device profile.'] = '點擊此處重置你的設備配置文件。';
L['Click on Down'] = '按下時點擊';
L['Click Override Button'] = '點擊覆盖按鈕';
L['Click Override Condition'] = '點擊覆盖條件';
L['Click to close.'] = '點擊關閉。';
L['Click to equip this bag in the slot.'] = '點擊將此背包裝備到該欄位。';
L['Click to open.'] = '點擊開啟。';
L['Cluster Action Bar'] = '集群動作條';
L['Cluster Handle'] = '集群手柄';
L['Cluster Modifier Toggle'] = '集群修飾鍵切換';
L['Clusters'] = '集群';
L['Color'] = '顏色';
L['Color accent of radial menu items.'] = '徑向菜單項的颜色強調。';
L['Color and opacity of the empty portion of the watch bars.'] = '監視條空白部分的顏色和不透明度。';
L['Color of a partially selected slice.'] = '部分選中的扇區的颜色。';
L['Color of the active slice.'] = '活動扇區的颜色。';
L['Color of the cooldown swipe effect on buttons.'] = '按鈕上冷却扫掠效果的颜色。';
L['Color of the counter text on buttons.'] = '按鈕上計數器文本的颜色。';
L['Color of the divider.'] = '分隔符的颜色。';
L['Color of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的颜色。';
L['Color of the macro text on buttons.'] = '按鈕上宏文本的颜色。';
L['Color of the main XP bar.'] = '主經驗條的颜色。';
L['Color of the mana indicator on buttons.'] = '按鈕上法力指示器的颜色。';
L['Color of the range indicator on buttons.'] = '按鈕上距離指示器的颜色。';
L['Color of the reticle and the aim indicator.'] = '準心和瞄準指示器的顏色。';
L['Color of the sticky selection slice.'] = '粘性選擇扇區的颜色。';
L['Color of the vertices on the border of buttons.'] = '按鈕邊框頂點的颜色。';
L['Color the health bars in the target ring by class.'] = '按職業為目標環中的生命條著色。';
L['Color tint for combo hotkey 1.'] = '組合快捷鍵 1 的颜色色調。';
L['Color tint for combo hotkey 2.'] = '組合快捷鍵 2 的颜色色調。';
L['Color tint for combo hotkey 3.'] = '組合快捷鍵 3 的颜色色調。';
L['Color tint for combo hotkey 4.'] = '組合快捷鍵 4 的颜色色調。';
L['Color tint for combo hotkey 5.'] = '組合快捷鍵 5 的颜色色調。';
L['Color tint for combo hotkey 6.'] = '組合快捷鍵 6 的颜色色調。';
L['Color tint for combo hotkey 7.'] = '組合快捷鍵 7 的颜色色調。';
L['Color tint for combo hotkey 8.'] = '組合快捷鍵 8 的颜色色調。';
L['Colors are written as AARRGGBB in hexadecimal.'] = '顏色以十六進位 AARRGGBB 格式書寫。';
L['Combat bar'] = '戰鬥快捷列';
L['Combination to show, written with the same shorthand as a modifier driver.'] = '要顯示的組合，使用與修飾鍵驅動相同的簡寫形式。';
L['Combine with '] = '結合 ';
L['Combine with use on demand for full cursor control.'] = '結合「按需使用」以获得完整的光標控製。';
L['Combined Input Overlap Time'] = '組合输入重叠時間';
L['Combo Button 1'] = '組合按鈕 1';
L['Combo Button 2'] = '組合按鈕 2';
L['Combo Button 3'] = '組合按鈕 3';
L['Combo Button 4'] = '組合按鈕 4';
L['Combo Button 5'] = '組合按鈕 5';
L['Combo Button 6'] = '組合按鈕 6';
L['Combo Button 7'] = '組合按鈕 7';
L['Combo Button 8'] = '組合按鈕 8';
L['Combo Color 1'] = '組合颜色 1';
L['Combo Color 2'] = '組合颜色 2';
L['Combo Color 3'] = '組合颜色 3';
L['Combo Color 4'] = '組合颜色 4';
L['Combo Color 5'] = '組合颜色 5';
L['Combo Color 6'] = '組合颜色 6';
L['Combo Color 7'] = '組合颜色 7';
L['Combo Color 8'] = '組合颜色 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = '以逗號分隔的容器框架列表，用於掃描單位框架和動作按鈕。';
L['Command Modifier'] = '命令修飾鍵';
L['Command the key runs instead of typing text.'] = '按鍵執行的指令，用於取代輸入文字。';
L['Common'] = '常用';
L['Configure the casting bar.'] = '配置施法栏。';
L['Configure the class related bar.'] = '配置職業相關條。';
L['Connect your controller.'] = '连接你的控製器。';
L['Connected device(s):'] = '已连接的設備：';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = '容器名稱從全域環境中解析。無效項目會被忽略；如果沒有項目可解析，則使用 UIParent。';
L['Context Button'] = '上下文按鈕';
L['Controls the cutoff range where an interactable target or object can be found.'] = '控製可以找到可交互目標或對象的截止範圍。';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = '控製你的角色何時開始奔跑。表示為你總移動摇杆半徑的一部分。';
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = '控製你的角色在戰斗中何時从橫移過渡到面向你的移動摇杆方向。以度數表示，从直視前方開始。';
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = '控製你的角色在空中時何時从橫移過渡到面向你的移動摇杆方向。以度數表示，从直視前方開始。';
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = '控製你的角色何時从橫移過渡到面向你的移動摇杆方向。以度數表示，从直視前方開始。';
L['Copy'] = '複製';
L['Copy %s from %s:'] = '从 %s 複製 %s：';
L['Copy this element to a new name.'] = '將此元素複製為新名称。';
L['Correlation between stick position and pie selection.'] = '摇杆位置與饼形選擇之間的相關性。';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = '無法識別動作插槽 %d 中的巨集，它將不會被匯出。';
L['Create Binding Preset'] = '創建快捷鍵预設';
L['Critical'] = '嚴重';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = '緊急、低、中、高、有線/充电中或未知/已斷開连接。';
L['Crossbar: Minimal'] = '十字栏：精簡';
L['Crossbar: Triggers'] = '十字栏：扳機';
L['Crossbar: Triple'] = '十字栏：三重';
L['Crosshair'] = '准星';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = '十字線：圍繞中心空隙的四條線。準心：一個小圓點。';
L['Ctrl held'] = '按住 Ctrl';
L['Current/Max'] = '目前/最大';
L['Cursor Acceleration'] = '光標加速度';
L['Cursor acceleration for touchpad control.'] = '觸摸板控製的光標加速度。';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = '光標按需出現，而不是響應面板出現。';
L['Cursor hides when you start moving, if free of obstacles.'] = '當你開始移動時，如果没有障礙物，光標會隐藏。';
L['Cursor Max Speed'] = '光標最大速度';
L['Cursor Move Threshold'] = '光標移動阈值';
L['Cursor Speed'] = '光標速度';
L['Cursor speed for touchpad control.'] = '觸摸板控製的光標速度。';
L['Cursor Start Speed'] = '光標起始速度';
L['Custom %d-%d'] = '自訂 %d-%d';
L['Custom color to use for the touchpad LED.'] = '用於觸摸板 LED 的自定義颜色。';
L['Custom condition'] = '自訂條件';
L['Cyan'] = '青色';
L['Deadzone for simple point-to-select rings.'] = '用於簡單點選環的死區。';
L['Deadzone to clear focus after intercepting stick input.'] = '在截获摇杆输入後清除焦點的死區。';
L['Decrease'] = '减少';
L['Decrease lightness'] = '减少亮度';
L['Decrease opacity'] = '减少不透明度';
L['Default Action'] = '預設動作';
L['Default to '] = '默認為 ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = '脱離戰斗後重新激活界面光標的延迟，以秒為單位。';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = '摄像機控製空闲時開始調整角度的延迟，以秒為單位。';
L['Delay is doubled if you are dead.'] = '如果你死亡，延迟會加倍。';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = '按住方向時移動重複之前的延迟，以秒為單位。';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = '按住方向時第一次移動重複之前的延迟，以秒為單位。';
L['Delete Key'] = '刪除按鍵';
L['Delete Layer'] = '刪除層';
L['Delete layer %s?'] = '刪除層 %s？';
L['Delete Row'] = '刪除列';
L['Delete the row holding the selected key?'] = '刪除包含所選按鍵的列？';
L['Delete the selected key?'] = '刪除所選按鍵？';
L['Delete this element.'] = '删除此元素。';
L['Depth'] = '深度';
L['Depth of the divider.'] = '分隔符的深度。';
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = '降序為標準寫法：M2M1 表示同時按住 Ctrl 和 Shift 修飾鍵。其他順序僅在啟用修飾鍵順序時才是獨立的層，而同一修飾鍵按兩次（如 M1M1）則是它的雙擊快捷列。';
L['Designed for the directional pad followed by face buttons.'] = '為方向鍵加上正面按鈕而設計。';
L['Designed for the directional pad without a modifier.'] = '為不帶修飾鍵的方向鍵而設計。';
L['Detected %d out of 8 possible sensors.'] = '在 8 個可能的传感器中检测到 %d 個。';
L['Detected %d valid button(s).'] = '检测到 %d 個有效按鈕。';
L['Device Information'] = '設備信息';
L['Device Mappings'] = '設備映射';
L['Device Profiles'] = '設備配置文件';
L['Device Selection'] = '設備選擇';
L['Device Settings'] = '設備設置';
L['Diamond Grid'] = '钻石网格';
L['Dictionary Match Alphabet'] = '字典匹配字母表';
L['Dictionary Match Pattern'] = '字典匹配模式';
L['Direction'] = '方向';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = '彈出按鈕的方向，例如門戶、毒藥和宠物工具。';
L['Direction of the button cluster.'] = '按鈕集群的方向。';
L['Disable Drag and Drop'] = '禁用拖放';
L['Disable dragging and dropping abilities on action bars.'] = '禁用在動作條上拖放能力。';
L['Disable free-roaming mouse cursor when you jump.'] = '跳跃時禁用自由漫游鼠標光標。';
L['Disable free-roaming mouse cursor when you use your sticks.'] = '使用摇杆時禁用自由漫游鼠標光標。';
L['Disable Hotkey Rendering'] = '禁用快捷鍵渲染';
L['Disable if your mouse cursor is invisible.'] = '如果鼠標光標不可見，请禁用。';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = '禁用重複光標移動 — 每次點擊只會移動光標一次。';
L['Disable Repeated Movement'] = '禁用重複移動';
L['Disable to use discrete legacy movement controls.'] = '禁用以使用離散的旧版移動控製。';
L['Disable Wrapping'] = '禁用環繞';
L['Disables customization to hotkeys on regular action bars.'] = '禁用常規動作條上的快捷鍵自定義。';
L['Disabling this may cause worse performance with many panels open.'] = '禁用此功能可能导致打開许多面板時性能下降。';
L['Disconnected'] = '已斷開连接';
L['Discord'] = 'Discord';
L['Disenchant'] = '分解';
L['Display icon next to the power level for the current active gamepad.'] = '為當前活動手柄的电量旁邊顯示圖標。';
L['Display power level for the current active gamepad.'] = '顯示當前活動手柄的电量。';
L['Display power level status text for the current active gamepad.'] = '顯示當前活動手柄的电量狀態文本。';
L['Display the action bar grid when picking up a spell on the cursor.'] = '在光標上拾取法術時顯示動作條网格。';
L['Displays a briefing for newly acquired abilities.'] = '顯示新获得能力的簡介。';
L['Divider'] = '分隔符';
L['Do you want to load settings for %s?'] = '你要為 %s 加載設置吗？';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = '不影響實際與目標互動的能力，該能力可能具有不同的範圍。';
L['Donate via PayPal'] = '通過 PayPal 捐款';
L['Dot Size'] = '圓點大小';
L['Double Tap Modifier'] = '雙擊修飾鍵';
L['Double Tap Timeframe'] = '雙擊時間範圍';
L['Doubled Bar'] = '雙擊快捷列';
L['Drag the cable to another bar, or left click to pick it up.'] = '將線纜拖到另一個快捷列，或左鍵點擊將其拿起。';
L['Drag the name to change the order. The first rule that applies wins.'] = '拖曳名稱以變更順序。第一條生效的規則優先。';
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = '顯示在按鍵上以取代其文字。可為純文字，或材質、圖集逸出序列。lua 按鍵的標籤以其名稱保存。';
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = '在準心周圍繪製一個隨每次自動攻擊填充的圓環。雙持時按手分開。目標超出揮擊距離時變暗。';
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = '按住目標按鍵時，從你的角色出發沿鏡頭搖桿的方向在地面上繪製一個箭頭。';
L['%s Button %d'] = '%s 按鈕 %d';
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = '同時使用手柄和鼠標後切換到其中一個或另一個之前的持续時間，以毫秒為單位。';
L['Dynamic Pitch'] = '動態俯仰';
L['Dynamic will use the button set that does not conflict with your '] = '「動態」將使用不與你的 ';
L['E.g. '] = '例如 ';
L['Edit Binding'] = '编辑快捷鍵';
L['Edit Mode'] = '編輯模式';
L['Edit Slot'] = '编辑插槽';
L['Every layer needs at least one key.'] = '每個層至少需要一個按鍵。';
L['Export action bar paging'] = '匯出快捷列翻頁';
L['Filled by the game'] = '由遊戲填入';
L['First slot of the new target. It covers %d slots from there.'] = '新目標的第一個插槽。從該處起涵蓋 %d 個插槽。';
L['Flying'] = '飛行中';
L['Friendly target'] = '友方目標';
L['Gamepad Bar %d'] = '手把快捷列 %d';
L['Gamepad Bars'] = '手把快捷列';
L['Gamepad Extra Bars'] = '手把額外快捷列';
L['Gap'] = '間隔';
L['Grid Position'] = '網格位置';
L['Gyro Scale'] = '陀螺儀比例';
L['Has bindings'] = '有快捷鍵';
L['Height of the key in rows.'] = '按鍵高度（以列為單位）。';
L['Help'] = '說明';
L['Hostile target'] = '敵對目標';
L['How far the gyro pointer travels for a given tilt.'] = '給定傾斜角度時陀螺儀指標移動的距離。';
L['In a group'] = '在隊伍中';
L['In combat'] = '戰鬥中';
L['Include the current action bar paging in the preset data.'] = '在預設資料中包含目前的快捷列翻頁。';
L['Indoors'] = '室內';
L['Key'] = '按鍵';
L['Key %s failed: %s'] = '按鍵 %s 失敗：%s';
L['Key %s has nothing to pick from right now.'] = '按鍵 %s 目前沒有可選項目。';
L['Keyboard Bars'] = '鍵盤快捷列';
L['Keyboard Grid Layout'] = '鍵盤網格配置';
L['Keyboard grid layout has been updated.'] = '鍵盤網格配置已更新。';
L['Keyboard Labels'] = '鍵盤標籤';
L['Keyboard Layout'] = '鍵盤配置';
L['Keyboard Radial Layout'] = '鍵盤環形配置';
L['Label'] = '標籤';
L['Layer'] = '層';
L['Layer: %s'] = '層：%s';
L['Layers'] = '層';
L['Macro condition, without brackets. Example: combat,harm'] = '巨集條件，不帶方括號。範例：combat,harm';
L['Modifier States'] = '修飾鍵狀態';
L['Mounted'] = '騎乘中';
L['Name of the layer, shown on keys that switch to it.'] = '層的名稱，顯示在切換到該層的按鍵上。';
L['Next Layer'] = '下一層';
L['Out of combat'] = '脫離戰鬥';
L['Outdoors'] = '室外';
L['Override bar'] = '覆蓋快捷列';
L['Page of %s'] = '%s 的頁面';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = '在快捷列的空插孔上選擇一個條件，然後點擊要插入的快捷列。拖曳線纜可移動它，拖曳規則名稱可變更順序，右鍵點擊插孔可移除規則。';
L['Pick when this bar shows another bar, then pick that bar.'] = '選擇此快捷列何時顯示另一個快捷列，然後選擇那個快捷列。';
L['Pointer'] = '指標';
L['Possess bar'] = '控制快捷列';
L['Quick Bar %d'] = '快速快捷列 %d';
L['Quick Bars'] = '快速快捷列';
L['Radial'] = '環形';
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = '環形使用搖桿和面板按鍵輸入。網格是經典鍵盤：方向鍵或左搖桿在按鍵間移動，從頂列向上可到達單字建議，游標、滑鼠或陀螺儀可以指向並點擊。';
L['Remove %s and every rule that pages to it?'] = '移除 %s 以及所有翻頁到它的規則？';
L['Remove every paging rule of %s?'] = '移除 %s 的所有翻頁規則？';
L['Remove the rule %s from %s?'] = '將規則 %s 從 %s 移除？';
L['Reset'] = '重置';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = '將快捷列翻頁重置為預設值？你建立的所有翻頁規則都會被移除。';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = '將鍵盤重設為預設配置。儲存前不會寫入任何內容。';
L['Reset the keyboard to the default layout?'] = '將鍵盤重設為預設配置？';
L['Restore Default'] = '恢復預設';
L['Right click to remove the rule.'] = '右鍵點擊以移除規則。';
L['Save the layouts and close the editor.'] = '儲存配置並關閉編輯器。';
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = '網格鍵盤的螢幕位置。拖曳鍵盤框架的邊框即可移動。';
L['Select a free bar to give it bindings and paging rules.'] = '選擇一個空閒的快捷列，為其設定快捷鍵和翻頁規則。';
L['Several bars page to this bar. Bindings are set on those bars.'] = '有多個快捷列翻頁到此快捷列。快捷鍵在那些快捷列上設定。';
L['Shift held'] = '按住 Shift';
L['Slots %s'] = '插槽 %s';
L['Set %d'] = '組 %d';
L['Slots %s, set %d'] = '插槽 %s，組 %d';
L['Stance/Form %d'] = '姿態/形態 %d';
L['Stances and Forms'] = '姿態和形態';
L['Stealth bar'] = '潛行快捷列';
L['Stealthed'] = '潛行中';
L['Sticks'] = '搖桿';
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = '搖桿：每個搖桿在網格上移動各自的指標，放開時吸附到最近的按鍵。陀螺儀：傾斜指向按鍵。';
L['Swimming'] = '游泳中';
L['Temporary shapeshift'] = '暫時變形';
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = '按鍵輸入的文字。將 lua 程式區塊寫為 <Name: code>，即可從其回傳的清單中選擇。標籤只改變按鍵的外觀，不改變輸入內容。';
L['The game blocked that input here. Your text was kept.'] = '遊戲在此處阻止了該輸入。你的文字已保留。';
L['Type Key'] = '輸入按鍵';
L['What the binding does when no hotkey prompt is selected.'] = '未選擇任何熱鍵提示時該綁定的行為。';
L['empty'] = '空';
L['Emulate '] = '模擬 ';
L['Emulate P1 '] = '模拟 P1 ';
L['Emulate P2 '] = '模拟 P2 ';
L['Emulate P3 '] = '模拟 P3 ';
L['Emulate P4 '] = '模拟 P4 ';
L['Enable'] = '啟用';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = '為集群啟用所有修飾鍵狀態，包括未映射的修飾鍵。';
L['Enable Animation'] = '啟用動畫';
L['Enable casting bar ownership.'] = '啟用施法栏所有權。';
L['Enable class bar ownership.'] = '啟用職業栏所有權。';
L['Enable Cooldown Numbers'] = '啟用冷却數字';
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = '啟用自定義鼠標處理，在使用左右鼠標按鈕模拟時自動化光標切換和超時。';
L['Enable Group Loot'] = '啟用組隊拾取';
L['Enable Interact Key'] = '啟用互動鍵';
L['Enable interact key to interact with objects and creatures in the game world.'] = '啟用互動鍵以與游戏世界中的對象和生物互動。';
L['Enable Lazy Loading'] = '啟用延遲加載';
L['Enable Mouse Handling'] = '啟用鼠標處理';
L['Enable Player Interact'] = '啟用玩家互動';
L['Enable Popups'] = '啟用彈出窗口';
L['Enable separate strafe angle threshold for when your character is in the air.'] = '為你的角色在空中時啟用單独的橫移角度阈值。';
L['Enable Sound'] = '開啟音效';
L['Enable Strafe Angle (Jump)'] = '啟用橫移角度 (跳跃)';
L['Enable Tint'] = '啟用色調';
L['Enable touch tap to press touchpad buttons.'] = '啟用觸摸點擊以按下觸摸板按鈕。';
L['Enable Touchpad Cursor'] = '啟用觸摸板光標';
L['Enable Vehicle'] = '啟用載具';
L['Enable Watch Bars'] = '啟用监視條';
L['Enemy Soft Targeting'] = '敌方软目標選擇';
L['Enter'] = 'Enter';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = '當你的角色低於此等級時，質量差的可裝備物品將不會被出售。';
L['Erase'] = '擦除';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = '一個配置中包含所有元素類型，用於測試。';
L['Exit the vehicle you are currently controlling.'] = '退出你當前控製的載具。';
L['Exit Vehicle'] = '離開載具';
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = '顯式僅通過使用目標選擇快捷鍵匹配硬鎖定的目標，而隐式匹配你攻擊的目標。';
L['Export'] = '导出';
L['Export %s to a string:'] = '將 %s 导出為字符串：';
L['Export action page logic'] = '导出動作页面逻辑';
L['Export All'] = '全部导出';
L['Export all your custom presets to a string that can be shared with others.'] = '將你所有的自定義预設导出為可與他人共享的字符串。';
L['Export current options'] = '导出當前選項';
L['Export serialized settings for sharing or backup.'] = '导出序列化設置以共享或備份。';
L['Export this preset to a string that can be shared with others.'] = '將此预設导出為可與他人共享的字符串。';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = '以毫秒表示。按下任何修飾鍵和按鈕的組合將取消效果。';
L['Fade Buttons'] = '淡出按鈕';
L['Fade out the pet ring when not moused over.'] = '未鼠標悬停時淡出宠物環。';
L['Fade out the watch bars when not mousing over the toolbar.'] = '未鼠標悬停工具栏時淡出监視條。';
L['Fade Watch Bars'] = '淡出监視條';
L['Features'] = '功能';
L['File'] = '檔案';
L['Filter Condition'] = '過滤條件';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = '用於查找團隊光標框架的過滤條件，作為 Lua 中的布尔表達式。';
L['Flavor'] = '风格';
L['Flyout Direction'] = '彈出方向';
L['FOAS Adjust Delay'] = 'FOAS 調整延迟';
L['FOAS Adjust Ease In'] = 'FOAS 調整淡入';
L['Follow Layer'] = '跟隨層';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = '字體標誌';
L['Font flags of the counter text on buttons.'] = '按鈕上計數器文本的字體標誌。';
L['Font flags of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的字體標誌。';
L['Font flags of the macro text on buttons.'] = '按鈕上宏文本的字體標誌。';
L['Font Size'] = '字體大小';
L['Font size of the counter text on buttons.'] = '按鈕上計數器文本的字體大小。';
L['Font size of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的字體大小。';
L['Font size of the macro text on buttons.'] = '按鈕上宏文本的字體大小。';
L['Font size of the ring slice buttons.'] = '環切片按鈕的字體大小。';
L['for this character only'] = '僅此角色';
L['Force Hard Target'] = '強製硬目標';
L['Form %d'] = '形態 %d';
L['Format'] = '格式';
L['Frame level of the element.'] = '元素的框架級別。';
L['Frame Level Offset'] = '框架級別偏移';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = '快捷鍵提示相對於單位框架的框架級別偏移。';
L['Frame Scan Containers'] = '框架掃描容器';
L['Frame strata of the element.'] = '元素的框架層級。';
L['Free Cursor Timein'] = '自由光標進入時間';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = '使用時釋放你的鼠標光標，如果光標當前居中固定或隐藏。';
L['Friend Soft Targeting'] = '友方软目標選擇';
L['Friendly Players Only'] = '僅限友方玩家';
L['Full State Modifier'] = '全狀態修飾鍵';
L['Gallery'] = '圖庫';
L['Game Menu'] = '遊戲選單';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = '切換到姿態或形態快捷列的手把快捷列，與鍵盤的主快捷列行為相同。';
L['Global color of the tint effect on the toolbar and dividers.'] = '工具栏和分隔符上色調效果的全局颜色。';
L['Global Scale'] = '全局缩放';
L['Global Visibility'] = '全局可見性';
L['Glyph'] = '字形';
L['Green'] = '綠色';
L['Grid'] = '网格';
L['Ground Targeting Cursor'] = '地面目標游標';
L['Ground targeting means anything you place on the ground.'] = '地面目標指你放置在地面上的任何東西。';
L['Ground Tilt'] = '地面傾斜';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = '地面目標法術使用自由游標，而不是固定在中心的準心。';
L['Group buttons by modifier in a diamond layout.'] = '按修飾鍵以钻石布局對按鈕分組。';
L['Group buttons by modifier in a grid layout.'] = '按修飾鍵以网格布局對按鈕分組。';
L['Group buttons for left and right triggers, with modifier swapping.'] = '為左右扳機分組按鈕，带修飾鍵切換。';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = '在單個十字栏布局中分組按鈕，带修飾鍵切換。';
L['Group buttons in three layouts, with modifier swapping.'] = '在三個布局中分組按鈕，带修飾鍵切換。';
L['Groups'] = '群組';
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = '將按鈕組合分組到圆形集群中，當使用修飾鍵時，集群在不同動作之間切換。';
L['Guide'] = '指南';
L['Height'] = '高度';
L['Height of the artwork.'] = '美術的高度。';
L['Height of the cluster bar.'] = '集群條的高度。';
L['Height of the crosshair, in scaled pixel units.'] = '准星的高度，以缩放像素單位表示。';
L['Height of the group.'] = '組的高度。';
L['Hidden'] = '隱藏';
L['Hide'] = '隱藏';
L['Hide Action Bar 2'] = '隱藏快捷列 2';
L['Hide Action Bar 3'] = '隱藏快捷列 3';
L['Hide Action Bar 4'] = '隱藏快捷列 4';
L['Hide Action Bar 5'] = '隱藏快捷列 5';
L['Hide Action Bar 6'] = '隱藏快捷列 6';
L['Hide Action Bar 7'] = '隱藏快捷列 7';
L['Hide Action Bar 8'] = '隱藏快捷列 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 2，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 3，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 4，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 5，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 6，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 7，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = '隱藏暴雪的快捷列 8，而不是將其留在畫面上與控制器快捷列並排顯示。';
L['Hide Cursor on Jump'] = '跳跃時隐藏光標';
L['Hide Cursor On Movement'] = '移動時隐藏光標';
L['Hide Cursor on Stick Input'] = '摇杆输入時隐藏光標';
L['Hide Flyout Buttons'] = '隐藏彈出按鈕';
L['Hide Macro Text'] = '隐藏宏文本';
L['Hide the class bar.'] = '隐藏職業栏。';
L['Hide the macro text on buttons.'] = '隐藏按鈕上的宏文本。';
L['High'] = '高';
L['Higher is slower.'] = '值越高越慢。';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = '较高的值顯示在较低值之上。有效範圍 0-10000。';
L['Highlight Color'] = '高亮颜色';
L['Hold a ring binding without moving the stick to open the ring editor.'] = '按住環的綁定且不移動搖桿，即可開啟環編輯器。';
L['Hold to Edit'] = '按住編輯';
L['Honor'] = '榮譽';
L['Horizontal Offset'] = '水平偏移';
L['Horizontal offset from anchor point.'] = '锚點的水平偏移。';
L['Horizontal offset of the counter text on buttons.'] = '按鈕上計數器文本的水平偏移。';
L['Horizontal offset of the hotkey icon on group buttons.'] = '組按鈕上快捷鍵圖標的水平偏移。';
L['Horizontal offset of the hotkey prompt position, in pixels.'] = '快捷鍵提示位置的水平偏移，以像素為單位。';
L['Horizontal offset of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的水平偏移。';
L['Horizontal offset of the macro text on buttons.'] = '按鈕上宏文本的水平偏移。';
L['Horizontal Padding'] = '水平內邊距';
L['Hotkey Anchor'] = '快捷鍵锚點';
L['Hotkey Offset X'] = '快捷鍵 X 偏移';
L['Hotkey Offset Y'] = '快捷鍵 Y 偏移';
L['Hotkey prompts appear on applicable name plates.'] = '快捷鍵提示出現在适用的姓名板上。';
L['Hotkey prompts linger on unit frames after targeting.'] = '目標選擇後快捷鍵提示停留在單位框架上。';
L['Hotkey Relative Anchor'] = '快捷鍵相對锚點';
L['Hotkey Size'] = '快捷鍵大小';
L['Hotkeys activate their target immediately.'] = '快捷鍵立即激活其目標。';
L['Hotkeys always target the same unit.'] = '快捷鍵始終瞄准同一單位。';
L['Hotkeys control your focus target instead of your current target.'] = '快捷鍵控製你的焦點目標而不是當前目標。';
L['Hotkeys use '] = '快捷鍵使用 ';
L['Hover'] = '懸停';
L['Hover - Default'] = '懸停 - 預設';
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = '按住目標按鈕時，鏡頭搖桿需要推多遠才開始選取目標而不是移動鏡頭。';
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = '鏡頭搖桿需要從最遠推桿位置回拉多遠才會釋放選取，以便下一次推桿重新選擇。';
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = '瞄準指示器下方地面的繪製扁平程度。數值越低，越符合更貼近地面的鏡頭。';
L['How long the cursor should take to transition from one node to another.'] = '光標从一個節點過渡到另一個節點所需的時間。';
L['How to clear focus after intercepting stick input.'] = '如何在截获摇杆输入後清除焦點。';
L['Import'] = '匯入';
L['Import serialized preset(s) from an external source.'] = '从外部源导入序列化预設。';
L['Import serialized preset(s):'] = '导入序列化预設：';
L['Import serialized settings from an external source.'] = '从外部源导入序列化設置。';
L['In Combat'] = '戰鬥中';
L['Inactive Opacity'] = '非活動不透明度';
L['Include the current action page logic in the preset data.'] = '在预設數據中包含當前動作页面逻辑。';
L['Include the current options from the %s tab in the preset data.'] = '在预設數據中包含 %s 選項卡的當前選項。';
L['Increase'] = '增加';
L['Increase lightness'] = '增加亮度';
L['Increase opacity'] = '增加不透明度';
L['Insert'] = '插入';
L['Insert Suggestion'] = '插入建議';
L['Intensity'] = '強度';
L['Intensity of the gradient.'] = '漸變的強度。';
L['Interact Tooltip Binding Hint'] = '互動提示框按鍵提示';
L['Interact Tooltip on Name Plate'] = '姓名板上的互動提示框';
L['Interact Tooltip Without Background'] = '無背景互動提示框';
L['Interface Cursor'] = '界面光標';
L['Interference'] = '干扰';
L['Invert Pitch'] = '反轉俯仰';
L['Invert the camera pitch axis - moving up/down.'] = '反轉鏡頭俯仰軸 - 上下移動。';
L['Invert the camera yaw axis - turning left/right.'] = '反轉鏡頭偏航軸 - 左右轉動。';
L['Invert Yaw'] = '反轉偏航';
L['Inverted'] = '反轉';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = '為界面光標提供物品、法術和單位選單，以及可選的遊戲選單替代。';
L['Join Discord'] = '加入 Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = '只要單位存在就一直顯示提示框，不淡出。';
L['Keep Tooltip Shown'] = '保持顯示提示框';
L['Keeps your character centered to reduce motion sickness.'] = '保持你的角色居中以减少晕動症。';
L['Key %d'] = '鍵 %d';
L['Keyboard'] = '鍵盤';
L['Keyboard button to emulate the back button.'] = '用於模擬返回按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the forward button.'] = '用於模擬前進按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the pad 5 button.'] = '用於模擬 Pad 5 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the pad 6 button.'] = '用於模擬 Pad 6 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the paddle 1 button.'] = '用於模拟拨片 1 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the paddle 2 button.'] = '用於模拟拨片 2 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the paddle 3 button.'] = '用於模拟拨片 3 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the paddle 4 button.'] = '用於模拟拨片 4 按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the social button.'] = '用於模擬社交按鈕的鍵盤按鍵。';
L['Keyboard button to emulate the system button.'] = '用於模擬系統按鈕的鍵盤按鍵。';
L['Keyboard Layout Editor'] = '鍵盤布局编辑器';
L['Larger value for easier taps.'] = '较大的值便於點擊。';
L['Layout'] = '布局';
L['Lazy loading has been disabled to activate the raid cursor.'] = '延遲加載已禁用，以激活團隊光標。';
L['Lazy loading has been disabled to activate the target ring.'] = '延遲加載已禁用，以激活目標環。';
L['Lazy loading has been disabled to activate unit hotkeys.'] = '延遲加載已禁用，以激活單位快捷鍵。';
L['LED Color Type'] = 'LED 颜色類型';
L['LED Custom Color'] = 'LED 自定義颜色';
L['Left'] = '左';
L['left click'] = '左鍵點擊';
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = '左鼠標按鈕模拟切換居中固定模式而不是自由漫游模式。右鼠標按鈕模拟切換自由漫游模式而不是居中固定模式。';
L['Level'] = '等級';
L['Load'] = '加載';
L['Loaded binding preset %s.'] = '已加載快捷鍵預設 %s。';
L['Loadout'] = '配置';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = '看起來像常規動作條，但顯示按鈕組合而不是動作槽。';
L['Low'] = '低';
L['Lua pattern to match words for dictionary lookups.'] = '用於字典查詢匹配單詞的 Lua 模式。';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 是 Shift，M2 是 Ctrl，M3 是 Alt。M2M1 表示兩者同時按住，M1M1 是雙擊快捷列。';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = '當條件滿足時，按名稱自動加載快捷鍵預設的宏條件。';
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = '啟用點擊覆盖按鈕的宏條件。默認條件是在没有敌方目標時點擊右鼠標按鈕。';
L['Macro condition to evaluate action bar page.'] = '用於评估動作條页面的宏條件。';
L['Macro condition to override the strafe angle threshold for combat.'] = '用於覆盖戰斗橫移角度阈值的宏條件。';
L['Macro condition to override the strafe angle threshold for travel.'] = '用於覆盖旅行橫移角度阈值的宏條件。';
L['Macro Text'] = '宏文本';
L['Main Button Border Style'] = '主按鈕邊框樣式';
L['Maintain offset relative to scale.'] = '保持相對於缩放的偏移。';
L['Make sure your choice does not conflict with your bindings.'] = '確保你的選擇不與你的快捷鍵冲突。';
L['Make this preset the default layout for all new characters.'] = '將此预設設為所有新角色的默認布局。';
L['Marks your hidden center cursor position at all times.'] = '始終標記你隱藏的中央游標位置。';
L['Match appropriate soft target to locked target.'] = '將适當的软目標與鎖定目標匹配。';
L['Max Pitch'] = '最大俯仰';
L['Max time for a touch to register a tap/click, in milliseconds.'] = '觸摸注册為點擊/單擊的最長時間，以毫秒為單位。';
L['Max Yaw'] = '最大偏航';
L['Maximum Pitch adjust for the camera "look" feature.'] = '摄像機「查看」功能的最大俯仰調整。';
L['Maximum Yaw adjust for the camera "look" feature.'] = '摄像機「查看」功能的最大偏航調整。';
L['Medium'] = '中';
L['Menu'] = '選單';
L['Menu buttons to display on the toolbar.'] = '要在工具栏上顯示的菜單按鈕。';
L['Menus'] = '選單';
L['Micro Menu'] = '微型菜單';
L['Milliseconds a tooltip stays up before it fades.'] = '提示框在淡出前保持顯示的毫秒數。';
L['Modifications'] = '修改';
L['Modifier'] = '修飾鍵';
L['Modifier 1: Shift'] = '修飾鍵 1：Shift';
L['Modifier 2: Ctrl'] = '修飾鍵 2：Ctrl';
L['Modifier 3: Alt'] = '修飾鍵 3：Alt';
L['Modifier Order'] = '修飾鍵順序';
L['Modifier Tap Window'] = '修飾鍵點擊窗口';
L['Modifiers'] = '修飾鍵';
L['Modules'] = '模組';
L['Mouseover Cast'] = '滑鼠懸停施法';
L['Move'] = '移動';
L['Move Down'] = '向下移動';
L['Move Left'] = '向左移動';
L['Move one of the sticks.'] = '移動其中一個摇杆。';
L['Move Right'] = '向右移動';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = '使用搖桿或滑鼠移動框體。確認以儲存，取消以恢復。';
L['Move Up'] = '向上移動';
L['Movement'] = '移動';
L['Movement Deadzone'] = '移動死區';
L['Movement is analog, translated from your movement stick angle.'] = '移動是模拟的，从你的移動摇杆角度轉換。';
L['Movement X Axis'] = '移動 X 轴';
L['Movement Y Axis'] = '移動 Y 轴';
L['Name Plate Tooltip Delay'] = '姓名板提示框延遲';
L['Navigate the interface with the gamepad using a virtual cursor.'] = '使用虛擬游標透過手把操作介面。';
L['Needs to be long enough to press and release the button.'] = '需要足够長以按下并釋放按鈕。';
L['Nested Rings'] = '嵌套環';
L['Next Word'] = '下一個單詞';
L['No axis input detected yet.'] = '尚未检测到轴输入。';
L['No binding preset named %s exists.'] = '不存在名為 %s 的快捷鍵預設。';
L['No button input detected yet.'] = '尚未检测到按鈕输入。';
L['No buttons were detected during the test.'] = '测試期間未检测到按鈕。';
L['No sensors were detected.'] = '未检测到传感器。';
L['No spare bags in inventory.'] = '背包中沒有備用背包。';
L['Normal background color of pie slices.'] = '饼圖扇區的正常背景颜色。';
L['Normal Color'] = '正常颜色';
L['Notch'] = '凹口';
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = '凹口：點擊凹口或按下快捷鍵，選單保持開啟。懸停：滑鼠位於工具列上方時選單滑出，離開後不久以原始大小關閉。';
L['Nudge Modifier'] = '推動修飾鍵';
L['Number of buttons in the page.'] = '页面中的按鈕數。';
L['Number of buttons per row or column.'] = '每行或每列的按鈕數。';
L['Numbers + Pct'] = '數值 + 百分比';
L['Offset'] = '偏移';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = '指针箭頭相對於所選節點中心的偏移，以像素為單位。';
L['Offset X'] = 'X 偏移';
L['Offset Y'] = 'Y 偏移';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = '將摄像機水平偏移於你的角色，以获得更具电影感的視角。';
L['Only open the unit menu when interacting with friendly players.'] = '僅在與友方玩家互動時開啟單位選單。';
L['Only recommended for super users.'] = '僅建議超級用戶使用。';
L['Only use taps for cursor clicks, do not use tap presses.'] = '僅將點擊用於光標點擊，不要使用點擊按下。';
L['Opacity'] = '不透明度';
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = '不透明度以百分比表示，其中 100 完全可見，0 完全透明。0-100 範圍外的值將被钳製。';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = '目標選擇後單位框架上非活動快捷鍵提示的不透明度。';
L['Open'] = '開啟方式';
L['Open Designer'] = '打開設計器';
L['Open Main Config'] = '打開主配置';
L['Open the configuration menu for the action bar.'] = '打開動作條的配置菜單。';
L['Open the main configuration window.'] = '打開主配置窗口。';
L['Open the main edit mode window.'] = '打開主编辑模式窗口。';
L['Open the unit menu for the target unit.'] = '打開目標單位的單位菜單。';
L['Open unit menu when interacting with other players.'] = '與其他玩家互動時打開單位菜單。';
L['Optimize Algorithm'] = '優化算法';
L['or'] = '或';
L['Orientation'] = '方向';
L['Orientation of the page.'] = '页面方向。';
L['Orthodox'] = '正統';
L['Out of Combat'] = '非戰鬥中';
L['Out of Mana Color'] = '法力耗尽颜色';
L['Out of Range Color'] = '超出範圍颜色';
L['Outcome'] = '結果';
L['Over Shoulder'] = '肩部上方';
L['Override'] = '覆盖';
L['Override Class File'] = '覆盖職業文件';
L['Override class theme for interface styling.'] = '覆盖職業主題以進行界面樣式設置。';
L['Padding between buttons horizontally.'] = '按鈕之間的水平內邊距。';
L['Padding between buttons vertically.'] = '按鈕之間的垂直內邊距。';
L['Page'] = '页面';
L['Page Condition'] = '页面條件';
L['Page Hotkeys'] = '页面快捷鍵';
L['Page Response'] = '页面響應';
L['Page |cFF00FFFF%s|r'] = '页面 |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = '百分比';
L['Performs an action and closes the menu.'] = '執行操作并關閉菜單。';
L['Performs an action without closing the menu.'] = '執行操作而不關閉菜單。';
L['Pet Ring'] = '宠物環';
L['Pet Ring Position'] = '寵物環位置';
L['Pet Ring Stick'] = '寵物環搖桿';
L['Pick a replacement bag from your inventory.'] = '從背包中選擇一個替換背包。';
L['Pick up'] = '拾取';
L['Pickup'] = '拾取';
L['Pitch Axis'] = '俯仰轴';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = '摄像機的僅俯仰死區，在 2D 死區之前應用。';
L['Pitches the camera upwards as you zoom out.'] = '缩小時向上倾斜摄像機。';
L['Place in slot'] = '放入插槽';
L['Place on action bar'] = '放置在動作條上';
L['Play a sound when the pointer arrow reaches its destination.'] = '當指针箭頭到達目的地時播放聲音。';
L['Please provide a unique name for a new %s in %s:'] = '请為 %s 中的新 %s 提供一個唯一的名称：';
L['Plural Button'] = '複數按鈕';
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = '指针箭頭朝行進方向旋轉，肖像在移動時放大和缩小。';
L['Pointer arrow rotates in the direction of travel.'] = '指针箭頭朝行進方向旋轉。';
L['Pointer Offset'] = '指针偏移';
L['Pointer Size'] = '指针大小';
L['Position'] = '位置';
L['Position of the artwork.'] = '美術的位置。';
L['Position of the button cluster.'] = '按鈕集群的位置。';
L['Position of the button.'] = '按鈕的位置。';
L['Position of the class bar.'] = '職業栏的位置。';
L['Position of the cluster bar.'] = '集群條的位置。';
L['Position of the divider.'] = '分隔符的位置。';
L['Position of the element.'] = '元素的位置。';
L['Position of the glyph.'] = '字形的位置。';
L['Position of the group.'] = '組的位置。';
L['Position of the page.'] = '页面的位置。';
L['Position of the pet ring.'] = '宠物環的位置。';
L['Position of the texture.'] = '材質的位置。';
L['Position of the toolbar.'] = '工具栏的位置。';
L['Position of the watch bar.'] = '監視條的位置。';
L['Power Level'] = '电池电量';
L['Preferred size of radial menus, in pixels.'] = '徑向菜單的首選大小，以像素為單位。';
L['Preset Load Condition'] = '預設加載條件';
L['Presets'] = '预設';
L['Press a ring binding to place a cursor item into the bound ring.'] = '按下環綁定鍵，將光標上的物品放入對應的環。';
L['Press and Hold'] = '按住';
L['Press your gamepad buttons to test them.'] = '按下你的手柄按鈕以测試它們。';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = '先按 Ctrl 再按 Shift，與先按 Shift 再按 Ctrl 是不同的層。';
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = '按下「選擇任意目標（按住）」時先選擇最近的敵方或友方。按住期間由準星調整選擇。';
L['Prevent the cursor from wrapping when navigating.'] = '防止光標在导航時環繞。';
L['Previous Word'] = '上一個單詞';
L['Primary accept button, to use or confirm a quick menu action.'] = '主接受按鈕，用於使用或確認快捷菜單操作。';
L['Primary Button'] = '主按鈕';
L['Primary Stick'] = '主摇杆';
L['Purple'] = '紫色';
L['Quick Menu'] = '快捷菜單';
L['Radial Menus'] = '徑向菜單';
L['Radial on-screen keyboard for typing with the gamepad.'] = '用於手把輸入的徑向螢幕鍵盤。';
L['Raid Cursor'] = '團隊光標';
L['Re-apply config for the active device.'] = '為活動設備重新應用配置。';
L['Reactivation Delay'] = '重新激活延迟';
L['Realm'] = '伺服器';
L['Recharge'] = '充能';
L['Recommended as first choice modifier.'] = '推荐作為第一選擇修飾鍵。';
L['Recommended as second choice modifier.'] = '推荐作為第二選擇修飾鍵。';
L['Red'] = '紅色';
L['Reduces unexpected camera movement to reduce motion sickness.'] = '减少意外的摄像機移動以减少晕動症。';
L['Regenerate Dictionary'] = '重新生成字典';
L['Regular'] = '常規';
L['Relative Anchor'] = '相對锚點';
L['Relative anchor point of the counter text on buttons.'] = '按鈕上計數器文本的相對锚點。';
L['Relative anchor point of the hotkey icon on group buttons.'] = '組按鈕上快捷鍵圖標的相對锚點。';
L['Relative anchor point of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的相對锚點。';
L['Relative anchor point of the macro text on buttons.'] = '按鈕上宏文本的相對锚點。';
L['Relative Rescale'] = '相對重新缩放';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = '未選擇就放開「選擇友方目標（按住）」時，選擇最近的友方。';
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = '未選擇就放開「選擇敵方目標（按住）」時，選擇最近的敵方。';
L['Releasing the button with the stick below this keeps the camera moving.'] = '搖桿低於此值時放開按鈕，鏡頭會繼續移動。';
L['Reload'] = '重新加載';
L['Remaining'] = '剩餘';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = '移除所有已保存的設置和快捷鍵，禁用插件并重新加載界面。';
L['Remove all saved settings and reload interface.'] = '移除所有已保存的設置并重新加載界面。';
L['Remove Button'] = '移除按鈕';
L['Remove from %s'] = '从 %s 移除';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = '互動提示框位於姓名板上時移除其背景。';
L['Remove this set. This action cannot be undone.'] = '移除此集合。此操作无法撤消。';
L['Rename'] = '重新命名';
L['Rename %s in %s:'] = '重新命名 %s（位於 %s）：';
L['Rename this element.'] = '重新命名此元素。';
L['Repeated Movement Delay'] = '重複移動延迟';
L['Repeated Movement First Delay'] = '重複移動首次延迟';
L['Replaces the default action bars with a layout designed for gamepad play.'] = '以專為手把設計的配置取代預設快捷列。';
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = '用针對控製器导航優化的自定義版本替換默認拾取框架。';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = '以適合手把的選單和快速存取環取代遊戲選單。';
L['Request early landing from the taxi you are currently riding.'] = '请求从你當前乘坐的出租車提前降落。';
L['Requires '] = '需要 ';
L['Requires /reload to fully unhook when disabled.'] = '禁用時需要 /reload 才能完全解除。';
L['Requires a touchpad with LED support.'] = '需要支持 LED 的觸摸板。';
L['Requires reload.'] = '需要重新加載。';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = '需要將設置 > 「摇杆输入時隐藏光標」設為「无」。';
L['Requires the mouseover cast option in the game combat settings.'] = '需要在遊戲戰鬥設定中啟用滑鼠懸停施法。';
L['Requires Toggle Interface Cursor binding to use the cursor.'] = '需要「切換界面光標」快捷鍵才能使用光標。';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = '重置所有映射配置并重新加載。(不會影響快捷鍵)';
L['Response to condition for custom processing.'] = '條件響應，用於自定義處理。';
L['Reticle'] = '準心';
L['Reticle Position'] = '準心位置';
L['Return Button'] = '返回按鈕';
L['Returns to the previous menu.'] = '返回上一菜單。';
L['Reverse Mouse Handling'] = '反轉鼠標處理';
L['Reverse Order'] = '反轉顺序';
L['Reverse the order of the buttons.'] = '反轉按鈕的顺序。';
L['right click'] = '右鍵點擊';
L['Ring Manager'] = '環管理器';
L['Ring Scale'] = '環缩放';
L['Ring Size'] = '環大小';
L['Rings'] = '環';
L['Rings (Account)'] = '環（賬戶）';
L['Rings (Character)'] = '環（角色）';
L['Rotation'] = '旋轉';
L['Rotation of the divider.'] = '分隔符的旋轉。';
L['Run / Walk Threshold'] = '奔跑/行走阈值';
L['Run Tests'] = '运行测試';
L['Save as default'] = '保存為默認';
L['Save preset from %s:'] = '从 %s 保存预設：';
L['Save your current loadout to the preset list.'] = '將你當前的配置保存到预設列表。';
L['Scale'] = '縮放';
L['Scale of all radial menus, relative to UI scale.'] = '所有徑向菜單的缩放，相對於 UI 缩放。';
L['Scale of most ConsolePort frames, relative to UI scale.'] = '大多數 ConsolePort 框架的缩放，相對於 UI 缩放。';
L['Scale of the cursor.'] = '光標的缩放。';
L['Scale of the game menu and radial companion.'] = '游戏菜單和徑向伴侣的缩放。';
L['Scale of the keyboard.'] = '鍵盤的缩放。';
L['Scale of the pet ring.'] = '宠物環的缩放。';
L['Scale of the toolbar menu when opened by the notch.'] = '透過凹口開啟時工具列選單的縮放。';
L['Screen position of the ring.'] = '環形選單在螢幕上的位置。';
L['Secondary accept button, to use or confirm a quick menu action.'] = '次要接受按鈕，用於使用或確認快捷菜單操作。';
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = '單位需保持被選中多少秒後，其提示框才顯示在姓名板上。';
L['Select a device from the list to continue.'] = '从列表中選擇一個設備以继续。';
L['Select a slot to bind %s and place this action.'] = '選擇一個插槽來綁定 %s 並放置此動作。';
L['Select a slot to place this action.'] = '選擇一個插槽來放置此動作。';
L['Select the device you want to configure.'] = '選擇你要配置的設備。';
L['Select the device you want to use.'] = '選擇你要使用的設備。';
L['Selecting an item on a ring will stick until another item is chosen.'] = '在環上選擇項目將保持粘性，直到選擇另一個項目。';
L['Sell'] = '賣出';
L['Sensors'] = '传感器';
L['Set %d |cFF757575(%s)|r'] = '集合 %d |cFF757575(%s)|r';
L['Set binding'] = '設置快捷鍵';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = '設置範圍是否應為硬截止，即使對於你可以與之交互的东西。';
L['Share Across Characters'] = '跨角色共享';
L['Share them'] = '共享';
L['shared by all characters'] = '所有角色共享';
L['Shift-click to Edit Binding'] = '按住 Shift 并點擊以编辑快捷鍵';
L['Shift-right-click to Clear Binding'] = '按住 Shift 并右鍵點擊以清除快捷鍵';
L['Show a color tint on the toolbar.'] = '在工具栏上顯示色調。';
L['Show Ability Briefings'] = '顯示能力簡介';
L['Show Action Bar Grid on Spell Pickup'] = '拾取法術時顯示動作條网格';
L['Show active buffs in the quick menu.'] = '在快捷菜單中顯示活動增益。';
L['Show active debuffs in the quick menu.'] = '在快捷菜單中顯示活動减益。';
L['Show Aim Indicator'] = '顯示瞄準指示器';
L['Show Aiming Tooltip'] = '顯示瞄準提示框';
L['Show All Action Bars'] = '顯示所有動作條';
L['Show all enabled combinations in the cluster at all times.'] = '始終在集群中顯示所有啟用的組合。';
L['Show bonus bar configuration for characters without stances.'] = '為没有姿態的角色顯示奖励條配置。';
L['Show connected devices.'] = '顯示已连接的設備。';
L['Show Default Button'] = '顯示默認按鈕';
L['Show Enemy Nameplate'] = '顯示敌方姓名板';
L['Show Enemy Target Icon'] = '顯示敌方目標圖標';
L['Show Enemy Tooltip'] = '顯示敌方提示框';
L['Show Flyout Buttons'] = '顯示彈出按鈕';
L['Show Flyouts'] = '顯示彈出菜單';
L['Show Friendly Nameplate'] = '顯示友方姓名板';
L['Show Friendly Target Icon'] = '顯示友方目標圖標';
L['Show Friendly Tooltip'] = '顯示友方提示框';
L['Show Gauge'] = '顯示仪表';
L['Show Grid'] = '顯示格線';
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = '在快捷菜單中顯示組隊拾取掷骰，允许你在戰斗中使用手柄按鈕對物品掷骰。';
L['Show Hard Target Tooltip'] = '顯示硬目標提示框';
L['Show help for command(s).'] = '顯示命令的帮助。';
L['Show Hotkeys'] = '顯示快捷鍵';
L['Show icon above the current enemy soft target.'] = '在當前敌方软目標上方顯示圖標。';
L['Show icon above the current friendly soft target.'] = '在當前友方软目標上方顯示圖標。';
L['Show icon above the current interactable object.'] = '在當前可交互對象上方顯示圖標。';
L['Show icon above the current interactable target.'] = '在當前可交互目標上方顯示圖標。';
L['Show Interact Tooltip'] = '顯示互動提示框';
L['Show item type in the quick menu.'] = '在快捷菜單中顯示物品類型。';
L['Show Main Icons'] = '顯示主圖標';
L['Show Modifier Icons'] = '顯示修飾鍵圖標';
L['Show numerical cooldown text on buttons.'] = '在按鈕上顯示數字冷却時間文本。';
L['Show Object Icon'] = '顯示對象圖標';
L['Show on Name Plates'] = '顯示在姓名板上';
L['Show pet action bar in the quick menu.'] = '在快捷菜單中顯示宠物動作條。';
L['Show ping commands in the quick menu.'] = '在快捷菜單中顯示 ping 命令。';
L['Show Portrait'] = '顯示肖像';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = '為當前單位顯示肖像，附带生命值百分比和适用的法術施放。';
L['Show Reticle'] = '顯示準心';
L['Show Reticle Tooltip'] = '顯示準星提示框';
L['Show Status Text'] = '顯示狀態文本';
L['Show Swing Timer'] = '顯示揮擊計時器';
L['Show Target Icon'] = '顯示目標圖標';
L['Show the default mouse action button.'] = '顯示默認鼠標動作按鈕。';
L['Show the empty buttons in the page.'] = '在页面中顯示空按鈕。';
L['Show the flyout of small buttons for the button cluster.'] = '為按鈕集群顯示小按鈕彈出菜單。';
L['Show the hotkeys on the buttons.'] = '在按鈕上顯示快捷鍵。';
L['Show the icons for main buttons.'] = '顯示主按鈕的圖標。';
L['Show the icons for modifier buttons.'] = '顯示修飾鍵按鈕的圖標。';
L['Show the notch at all times instead of on mouse over.'] = '始終顯示凹口，而不是僅在滑鼠懸停時顯示。';
L['Show the pet power and health status.'] = '顯示宠物的力量和生命值狀態。';
L['Show the pet ring when in a vehicle.'] = '在載具中時顯示宠物環。';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = '按住「按住選目標」按鍵時，顯示每個被選中單位的提示框。';
L['Show the tooltip of the interactable you are facing.'] = '顯示你面對的可互動對象的提示框。';
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = '游標隱藏或置中時，顯示準星下方單位的提示框。';
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = '在未顯示瞄準、互動或準星提示框時，顯示你目前目標的提示框。';
L['Show the tooltip of your enemy soft target.'] = '顯示敵方軟目標的提示框。';
L['Show the tooltip of your friendly soft target.'] = '顯示友方軟目標的提示框。';
L['Show the watch bars at the bottom of the toolbar.'] = '在工具栏底部顯示监視條。';
L['Show tooltips on buttons when moused over.'] = '鼠標悬停時在按鈕上顯示提示框。';
L['Show Type Icon'] = '顯示類型圖標';
L['Show whichever layer is currently active, instead of a fixed combination.'] = '顯示目前啟用的層，而不是固定的組合。';
L['Showing it again requires a reload.'] = '再次顯示需要重新載入。';
L['Shows the buttons that make up a modifier combination.'] = '顯示組成修飾鍵組合的按鈕。';
L['Sit'] = '坐下';
L['Size'] = '大小';
L['Size of each button icon.'] = '每個按鈕圖示的大小。';
L['Size of pointer arrow, in pixels.'] = '指针箭頭的大小，以像素為單位。';
L['Size of the button cluster.'] = '按鈕集群的大小。';
L['Size of the hotkey icon on group buttons.'] = '組按鈕上快捷鍵圖標的大小。';
L['Size of the reticle dot, in scaled pixel units.'] = '準心圓點的大小，以縮放像素為單位。';
L['Size of the texture.'] = '材質的大小。';
L['Size of unit hotkeys, in pixels.'] = '單位快捷鍵的大小，以像素為單位。';
L['Slots'] = '欄位';
L['Space'] = '空格';
L['Space between icons.'] = '圖示之間的間距。';
L['Spacing'] = '間距';
L['Speed of cursor when it starts moving.'] = '光標開始移動時的速度。';
L['Split stack'] = '拆分堆叠';
L['Start moving the configuration window.'] = '開始移動配置窗口。';
L['Starting point of the page.'] = '页面的起始點。';
L['Status Bar'] = '狀態栏';
L['Stick to use for main radial actions.'] = '用於主要徑向操作的摇杆。';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = '寵物環使用的搖桿。預設跟隨徑向選單的主搖桿。';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = '此環形選單使用的搖桿。預設跟隨徑向選單的主搖桿。';
L['Sticky Color'] = '粘性颜色';
L['Sticky Selection'] = '粘性選擇';
L['Stop sharing them'] = '停止共享';
L['Strafe Angle (Combat)'] = '橫移角度 (戰斗)';
L['Strafe Angle (Jump)'] = '橫移角度 (跳跃)';
L['Strafe Angle (Travel)'] = '橫移角度 (旅行)';
L['Strafe Angle Macro Condition (Combat)'] = '橫移角度宏條件 (戰斗)';
L['Strafe Angle Macro Condition (Travel)'] = '橫移角度宏條件 (旅行)';
L['Strata'] = '層級';
L['Strict Modifier Bindings'] = '嚴格的修飾鍵綁定';
L['Stride'] = '步幅';
L['Style'] = '樣式';
L['Style of the border around main buttons.'] = '主按鈕周圍的邊框樣式。';
L['Support on Patreon'] = '在 Patreon 上支持';
L['Swap Bag'] = '更換背包';
L['Swap to a specified action bar layout.'] = '切換到指定的動作條布局。';
L['Swipe Color'] = '扫掠颜色';
L['Switch Button'] = '切換按鈕';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = '將快捷列配置切換為%s？目前的配置將被取代。';
L['Switches between the main menu and the radial companion.'] = '在主菜單和徑向伴侣之間切換。';
L['Synchronize Bindings'] = '同步快捷鍵';
L['Synchronize Config'] = '同步配置';
L['Tab Target Friendly on Release'] = '放開時 Tab 選取友方';
L['Tab Target Hostile on Release'] = '放開時 Tab 選取敵方';
L['Take ownership of, and move the bag slots to the toolbar.'] = '接管背包欄位並將其移到工具列。';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = '接管并將微型菜單按鈕移動到工具栏。';
L['Tank'] = '坦克';
L['Tap to Latch'] = '點按鎖定';
L['Tap to Latch and Doubled Bar'] = '點按鎖定與雙擊快捷列';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = '點按修飾鍵會將其鎖定，直到再次點按。按住始終優先。';
L['Taps for cursor clicks are right clicks instead of left.'] = '光標點擊的點擊是右鍵點擊而不是左鍵。';
L['Target'] = '目標';
L['Target Any Tab Targeting'] = '任意目標的 Tab 選取';
L['Target enemies automatically by looking at them.'] = '通過查看自動選擇敌人。';
L['Target friends automatically by looking at them.'] = '通過查看自動選擇朋友。';
L['Target Match Lock'] = '目標匹配鎖定';
L['Target Range'] = '目標範圍';
L['Target Range Hard Cutoff'] = '目標範圍硬截止';
L['Target Ring'] = '目標環';
L['Targeting Button Deadzone'] = '目標按鈕死區';
L['Targeting Button Pullback'] = '目標按鈕回拉';
L['Targeting Mode'] = '目標選擇模式';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = '目標工具：團隊游標、單位快捷鍵和目標環。';
L['Test Device'] = '测試設備';
L['Texture'] = '材質';
L['The analog input for forward/back movement.'] = '前進/後退移動的模拟输入。';
L['The analog input for left/right Camera Yaw "look" feature.'] = '左/右摄像機偏航「查看」功能的模拟输入。';
L['The analog input for left/right Camera Yaw.'] = '左/右摄像機偏航的模拟输入。';
L['The analog input for left/right movement.'] = '左/右移動的模拟输入。';
L['The analog input for up/down Camera Pitch "look" feature.'] = '上/下摄像機俯仰「查看」功能的模拟输入。';
L['The analog input for up/down Camera Pitch.'] = '上/下摄像機俯仰的模拟输入。';
L['The configuration is accessible by the chat command %s or from the game menu.'] = '可以通過聊天命令 %s 或从游戏菜單访問配置。';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = '遊戲會從沒有綁定的組合中去掉修飾鍵，改為觸發無修飾鍵的按鈕。此選項會將這些組合保持為空，因此按住修飾鍵時始終切換按鈕集。';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = '帶有捷徑和背包插槽的微型選單，透過凹口或滑鼠懸停開啟。';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = '修飾鍵可用於通過方向鍵推動光標位置。';
L['The modifier can be used to scroll together with the directional pad.'] = '修飾鍵可與方向鍵一起用於滚動。';
L['The notch that opens the toolbar.'] = '開啟工具列的凹口。';
L['The quick menu binding can be used to close the menu as well.'] = '快捷菜單快捷鍵也可用於關閉菜單。';
L["The Reticle style shows the game's own swing timer instead."] = '準心樣式改為顯示遊戲內建的揮擊計時器。';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = '从空闲摄像機控製過渡到自動調整 (FOAS) 所需的時間。';
L['Thickness'] = '厚度';
L['Thickness in scaled pixel units.'] = '厚度，以缩放像素單位表示。';
L['Thickness of the divider.'] = '分隔符的厚度。';
L['This button is necessary to use or sell an item directly from your bags.'] = '此按鈕是直接从你的背包使用或出售物品所必需的。';
L['This character'] = '此角色';
L['This feature is only available in Classic.'] = '此功能僅在 Classic 中可用。';
L['This only affects gamepad bindings.'] = '這只影響手柄快捷鍵。';
L['This will not affect your bindings, interface settings or system-wide settings.'] = '這不會影響你的快捷鍵、界面設置或系統範圍的設置。';
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = '這不适用於通過藍牙连接的 Xbox 控製器。需要 Xbox 适配器。';
L['Time in milliseconds for the opacity to change from one state to another.'] = '不透明度从一種狀態變為另一種狀態的時間，以毫秒為單位。';
L['Time in seconds to automatically hide centered cursor.'] = '自動隐藏居中光標的時間，以秒為單位。';
L['Time in seconds to enable free cursor.'] = '啟用自由光標的時間，以秒為單位。';
L['Time to clear focus after intercepting stick input, in seconds.'] = '截获摇杆输入後清除焦點的時間，以秒為單位。';
L['Timeframe to catch a binding in the configuration, in seconds.'] = '在配置中捕获快捷鍵的時間範圍，以秒為單位。';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = '雙擊選定修飾鍵時切換鼠標光標的時間範圍。';
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = '超時在設定的時間後清除焦點，死區在摇杆输入為中性時清除焦點。';
L['Tint Color'] = '色調颜色';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = '切換集群動作條所有修飾鍵彈出菜單的可見性。';
L['Toggle visibility of all modifier flyouts.'] = '切換所有修飾鍵彈出菜單的可見性。';
L['Toolbar'] = '工具栏';
L['Tooltip'] = '提示框';
L['Tooltip Duration'] = '提示框持續時間';
L['Tooltips'] = '提示框';
L['Top Bar Text Format'] = '上方監視條文字格式';
L['Top Bar Text Visibility'] = '上方監視條文字顯示';
L['Top speed of cursor movement.'] = '光標移動的最高速度。';
L['Touch Tap Buttons'] = '觸摸點擊按鈕';
L['Touch Tap Exclusive Click'] = '觸摸點擊独占點擊';
L['Touch Tap Max Time'] = '觸摸點擊最大時間';
L['Touch Tap Right Click'] = '觸摸點擊右鍵';
L['Touchpad'] = '觸摸板';
L['Transition'] = '過渡';
L['Transition time for opacity changes.'] = '不透明度變化的過渡時間。';
L['Travel Time'] = '行進時間';
L['Trigger button actions on press instead of release.'] = '在按下而不是釋放時觸发按鈕操作。';
L['Triggers'] = '扳機';
L['Turn Character With Camera'] = '用摄像機轉動角色';
L['Turn your character facing when you turn your camera angle.'] = '當你轉動摄像機角度時，轉動你的角色面向方向。';
L['Type of LED color to use for the touchpad.'] = '用於觸摸板的 LED 颜色類型。';
L['Types are PlayStation, Xbox, or Generic.'] = '類型為 PlayStation、Xbox 或通用。';
L['Unit Hotkeys'] = '單位快捷鍵';
L['Unit Pool'] = '單位池';
L['Unit Targeting'] = '單位選擇';
L['Unit Tooltips on Name Plate'] = '姓名板上的單位提示框';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = '要監視的單位，以巨集條件選擇的單位標記列表形式。使用 [] 作為無條件回退。';
L['Unknown device selected.'] = '選擇了未知設備。';
L['Unlimited Navigation'] = '无限导航';
L['Unmapped keyboard key(s) detected:'] = '检测到未映射的鍵盤按鍵：';
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = '為游戏菜單使用自定義按鈕集，否則按鈕集將動態確定。';
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = '使用肩部按鈕結合准星實現平滑精確的互動。點擊在准星或光標位置執行。';
L['Use a targeting binding to turn a soft target into a hard target.'] = '使用目標選擇快捷鍵將软目標轉換為硬目標。';
L['Use character specific addon settings for this character.'] = '為此角色使用角色特定的插件設置。';
L['Use Custom Button Set'] = '使用自定義按鈕集';
L['Use Custom Loot Frame'] = '使用自定義拾取框架';
L['Use Default Hotkey Icons'] = '使用默認快捷鍵圖標';
L['Use Focus Mode'] = '使用焦點模式';
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = '為拾取信息使用全局游戏提示框，允许其他插件向可拾取物品添加信息。';
L['Use Global Loot Tooltip'] = '使用全局拾取提示框';
L['Use Hardware Mouse Cursor'] = '使用硬件鼠標光標';
L['Use Instant Mode'] = '使用即時模式';
L['Use On Demand'] = '按需使用';
L['Use optimized pathfinding algorithm for cursor movement.'] = '為光標移動使用優化的寻路算法。';
L['Use press and hold to navigate and use rings. Press, point, release.'] = '使用按住進行导航和使用環。按住、指向、釋放。';
L['Use Static Mode'] = '使用静態模式';
L['Use the hardware cursor provided by the operating system.'] = '使用操作系統提供的硬件光標。';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = '與 [@cursor] 宏一起使用，單擊放置准星法術。';
L['Used for interacting with the world, at a center-fixed position.'] = '用於在中心固定位置與世界互動。';
L['Used when Press and Hold is disabled, and in nested rings.'] = '在按住模式關閉時以及巢狀環形選單中生效。';
L['Uses global tint color when transparent.'] = '透明時使用全局色調颜色。';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = '使用默認快捷鍵圖標而不是 ConsolePort 提供的自定義圖標。';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = '用於法術、物品和巨集的實用環，透過徑向搖桿選擇。';
L['Valid Action Deadzone'] = '有效動作死區';
L['Value below two may appear interlaced or not at all.'] = '低於二的值可能顯示為隔行扫描或完全不顯示。';
L['Vertical Offset'] = '垂直偏移';
L['Vertical offset from anchor point.'] = '锚點的垂直偏移。';
L['Vertical offset of the counter text on buttons.'] = '按鈕上計數器文本的垂直偏移。';
L['Vertical offset of the hotkey icon on group buttons.'] = '組按鈕上快捷鍵圖標的垂直偏移。';
L['Vertical offset of the hotkey prompt position, in pixels.'] = '快捷鍵提示位置的垂直偏移，以像素為單位。';
L['Vertical offset of the hotkey text on buttons.'] = '按鈕上快捷鍵文本的垂直偏移。';
L['Vertical offset of the macro text on buttons.'] = '按鈕上宏文本的垂直偏移。';
L['Vertical Padding'] = '垂直內邊距';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = '準心、置中游標和目標選擇的垂直位置，以螢幕高度的比例表示。';
L['Visibility'] = '能見度';
L['Visibility Condition'] = '可見性條件';
L['Watch Bar'] = '監視條';
L['Watch Bar Backdrop Color'] = '監視條背景顏色';
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = '監視條包括經驗、聲望、榮譽、神兵之力、艾澤萊，以及可用時的宅邸好感。';
L['When disabled, a button press will also act as a cursor click.'] = '禁用時，按下按鈕也會作為光標點擊。';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = '禁用時，只能在 ConsolePort 設定中編輯環。';
L['When disabled, you will need to press the accept button to confirm a selection.'] = '禁用時，你需要按下接受按鈕以確認選擇。';
L['When enabled, a tap will act as a button press.'] = '啟用時，點擊將作為按下按鈕。';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = '設置為两個摇杆時，只有同時使用两個摇杆時光標才會禁用。';
L['Whether client keybindings should be saved to the server.'] = '客戶端按鍵绑定是否應保存到服務器。';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = '鍵盤是否應始終顯示，或僅在手柄處於活動狀態時顯示。';
L['Whether to save character- and account-scoped variables to the server.'] = '是否將角色和賬戶範圍的變量保存到服務器。';
L['Which button set to use for unit hotkeys.'] = '用於單位快捷鍵的按鈕集。';
L['Which modifier to use for modified commands.'] = '用於修改命令的修飾鍵。';
L['Which modifier to use for nudging the cursor.'] = '用於推動光標的修飾鍵。';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = '雙擊時用於切換鼠標光標的修飾鍵。';
L['Which modifier to use with the movement buttons to move the cursor.'] = '用於與移動按鈕一起移動光標的修飾鍵。';
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = '禁用時，光標超時以及自由漫游和居中固定光標之間的切換也被禁用。';
L['While held down, can simulate dragging by clicking on the directional pad.'] = '按住時，可以通過點擊方向鍵模拟拖拽。';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = '條件成立時，快捷列會顯示其線纜所插入的快捷列的插槽，你的快捷鍵也會使用這些插槽。規則從上往下檢查，第一條成立的規則優先。沒有規則成立時，快捷列顯示自己的插槽。';
L['Width'] = '寬度';
L['Width of the artwork.'] = '美術的宽度。';
L['Width of the cluster bar.'] = '集群條的宽度。';
L['Width of the crosshair, in scaled pixel units.'] = '准星的宽度，以缩放像素單位表示。';
L['Width of the group.'] = '組的宽度。';
L['Width of the key in column units.'] = '按鍵寬度（以欄為單位）。';
L['Width of the watch bar.'] = '監視條的寬度。';
L['Wipe Dictionary'] = '清除字典';
L['Wired'] = '有線';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = '像常規動作條一樣工作，顯示指定動作页面的動作槽。';
L['World'] = '世界';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = '世界互動輔助：快捷選單、拾取視窗和臨時技能提示。';
L['X Offset'] = 'X 偏移';
L['XP'] = '經驗';
L['XP and reputation bars with a color tint, and the class specific bars.'] = '帶有色調的經驗和聲望條，以及職業專屬條。';
L['XP Bar Color'] = '經驗條颜色';
L['Y Offset'] = 'Y 偏移';
L['Yaw Axis'] = '偏航轴';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = '摄像機的僅偏航死區，在 2D 死區之前應用。';
L['Your bar'] = '你的快捷列';
L['your current loadout'] = '你當前的配置';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s 已绑定到
%s

你要將其更改為
%s 吗？]];
L['+ Normal\n- Inverted'] = [[+ 正常
- 反轉]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[配置和快捷列設定目前為%s。

%s僅對此角色，還是對所有角色？所有角色會設定帳號預設值，所有沒有自行選擇的角色都會跟隨該預設值。介面將重新載入。不會刪除任何內容。]];
L['Takes the format of...\n'] = [[格式為...
]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[光標使用時，按鈕組合的底層快捷鍵將不可用。

修飾鍵也可以按按鈕配置。]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[設置為零時，始終面向你的移動摇杆方向。
設置為最大時，永遠不要面向你的移動摇杆方向。]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[你的 %s 設備對藍牙和有線连接有單独的處理方式。
你正在使用哪一種？]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   廠商：|cFF00FFFF%s|r，產品：|cFF00FFFF%s|r，配置：%s，電池電量：%s';
L['%d: |cFFFFFFFF%s|r'] = '%d：|cFFFFFFFF%s|r';
L['%s was added to your utility ring. Use: %s'] = '%s 已加入你的工具環。使用方式：%s';
L['%s was removed from your utility ring.'] = '%s 已從你的工具環移除。';
L['<none>'] = '<無>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = '雙擊的修飾鍵自成一條快捷列，無法與其他修飾鍵組合。';
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = '要轉送給回應處理器的簡單值（數字、字串、布林值），實際的快捷列頁碼會在該處計算。';
L['Action Buttons'] = '快捷列按鈕';
L['Action bar settings have been reset to default.'] = '快捷列設定已重置為預設值。';
L['All presets are valid.'] = '所有預設皆有效。';
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = '覆蓋快捷列啟用中，可使用載具介面或未套用外觀的覆蓋快捷列。';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = '覆蓋快捷列啟用中，用於沒有載具介面的特定情境。';
L['Arguments'] = '參數';
L['Around'] = '周圍';
L['Artifact'] = '神器';
L['Bar'] = '快捷列';
L['Beveled'] = '斜角';
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = '元素的綁定覆蓋條件。接受成對的巨集條件與覆蓋狀態，或單一覆蓋狀態。';
L['Bindings are removed from the element.'] = '移除元素上的綁定。';
L['Bindings are set to the element when it is hidden.'] = '元素隱藏時為其設定綁定。';
L['Bindings are set to the element when it is shown.'] = '元素顯示時為其設定綁定。';
L['Bindings are set to the element.'] = '為元素設定綁定。';
L['Bluetooth set to %s for %s.'] = '藍牙已設為 %s（%s）。';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = '要切換到的按鈕集，其中 n 為修飾鍵編號。可組合多個修飾鍵。';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = '模擬 |cff0070ddAlt|r 鍵的按鈕。按住此按鈕可切換你的所有綁定集。';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = '模擬 |cff0070ddCtrl|r 鍵的按鈕。按住此按鈕可切換你的綁定集。';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = '模擬 |cff0070ddShift|r 鍵的按鈕。按住此按鈕可切換你的綁定集。';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = '控制滑鼠游標時模擬|cff0070dd左鍵點擊|r的按鈕。';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = '控制滑鼠游標時模擬|cff0070dd右鍵點擊|r的按鈕。';
L['Camera'] = '鏡頭';
L['Center'] = '中';
L['Changes the opacity of the element based on the condition.'] = '依條件變更元素的不透明度。';
L['Class'] = '職業';
L['Cluster'] = '集群';
L['Collage'] = '拼貼';
L['Cone'] = '錐形';
L['Config was applied for your %s device.'] = '已為你的 %s 設備套用配置。';
L['Connected devices:'] = '已連接的設備：';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort：正在升級快捷列布局...';
L['Crossbar'] = '十字欄';
L['CtrlShift'] = 'Ctrl+Shift';
L['Custom'] = '自訂';
L['Deadzone'] = '死區';
L['Device test concluded.'] = '設備測試已結束。';
L['Disabled'] = '停用';
L['DividerLeft'] = '左分隔符';
L['DividerMid'] = '中分隔符';
L['DividerRight'] = '右分隔符';
L['Double scale.'] = '兩倍縮放。';
L['Dragonriding'] = '飛龍騎術';
L['Dynamic'] = '動態';
L['Dynamic page number, matching the global page number.'] = '動態頁碼，與全域頁碼一致。';
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = '動態會使用不與你的 |cff0070ddL[Target Unit Frames (Hold)]|r 綁定衝突的按鈕集。';
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = '例如 |cff0070dd[group:party] party1-4, player [] player|r 會在組隊時監看你的隊伍，否則只監看你自己。';
L['Either'] = '任一';
L['Empty condition, always true.'] = '空條件，永遠成立。';
L['Enabled'] = '啟用';
L['Expired ring %s removed from %s.'] = '過期的環 %s 已從 %s 移除。';
L['Explicit'] = '明確';
L['Faction'] = '陣營';
L['Failed to add new ring with name %s, because it already exists.'] = '無法新增名為 %s 的環，因為它已存在。';
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = '材質的檔案條件。接受成對的巨集條件與圖集名稱或材質路徑，或單一圖集名稱或材質路徑。';
L['Frame %s was added under %s.'] = '框架 %s 已加入 %s 之下。';
L['Frame %s was registered to %s, but does not exist yet.'] = '框架 %s 已註冊到 %s，但尚不存在。';
L['Frame %s was removed from %s.'] = '框架 %s 已從 %s 移除。';
L['Frame %s was reset.'] = '框架 %s 已重置。';
L['Frame owner %s is not eligble. Reason: %s'] = '框架擁有者 %s 不符合資格。原因：%s';
L['Friendly'] = '友方';
L['Front'] = '前方';
L['Fully opaque.'] = '完全不透明。';
L['Fully transparent.'] = '完全透明。';
L['Gamepad'] = '手把';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = '快捷列可見性的全域條件。所有快捷列共用此條件。';
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = '快捷列頁面的全域條件。接受成對的巨集條件與頁碼，或單一頁碼。';
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = '以 Lua 對快捷列頁面條件進行全域後處理。所有快捷列與系統共用。僅限受限環境 API。';
L['GlyphLayer'] = '字形圖層';
L['GlyphShift'] = 'Shift 字形';
L['Group'] = '群組';
L['Gyro'] = '陀螺儀';
L['Gyro X'] = '陀螺儀 X';
L['Gyro Y'] = '陀螺儀 Y';
L['Half scale.'] = '一半縮放。';
L['Half visible.'] = '半透明。';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = '材質的高度條件。接受成對的巨集條件與高度，或單一高度。';
L['Hide the action bar(s).'] = '隱藏快捷列。';
L['Hide the element.'] = '隱藏元素。';
L['Hold Shift + Left Click to move.'] = '按住 Shift + 左鍵點擊以移動。';
L['Hostile'] = '敵對';
L['Implicit'] = '隱含';
L['Invalid item removed from %s in slot %d.'] = '已從 %s 的第 %d 格移除無效物品。';
L['Invalid layout data, ignoring changes.'] = '布局資料無效，已忽略變更。';
L['Invalid spell removed from %s in slot %d.'] = '已從 %s 的第 %d 格移除無效法術。';
L['Keep Character Centered'] = '讓角色保持置中';
L['Keyboard command buttons were restored to your saved choices.'] = '鍵盤指令按鈕已還原為你儲存的選擇。';
L['Keyboard dictionary has been reset to default.'] = '鍵盤字典已重置為預設值。';
L['Keyboard dictionary has been wiped.'] = '鍵盤字典已清除。';
L['Keyboard layout has been updated.'] = '鍵盤布局已更新。';
L['Large'] = '大';
L['Layout "%s" does not exist.'] = '布局「%s」不存在。';
L['Left Stick X'] = '左搖桿 X';
L['Left Stick Y'] = '左搖桿 Y';
L['Left Trigger'] = '左扳機';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = '元素的修飾鍵條件。接受成對的巨集條件與修飾鍵。';
L['Module selection now lives in the AddOns list; your modules were restored there.'] = '模組選擇現已移至插件列表；你的模組已在該處還原。';
L['No active config found.'] = '找不到啟用中的配置。';
L['No connected devices found.'] = '找不到已連接的設備。';
L['NoCombat'] = '非戰鬥';
L['Nomod'] = '無修飾鍵';
L['Normal'] = '一般';
L['Normal scale.'] = '一般縮放。';
L['Off'] = '關閉';
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = '元素的不透明度條件。接受成對的巨集條件與不透明度百分比，或單一不透明度值。';
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = '元素的頁面條件。接受成對的巨集條件與頁面識別碼，或單一頁碼。';
L['Page number to forward to the response handler.'] = '要轉送給回應處理器的頁碼。';
L['Petring'] = '寵物環';
L['Ping'] = '指示';
L['Player'] = '玩家';
L['Player action bar setup.'] = '玩家快捷列設定。';
L['Player is in a pet battle.'] = '玩家正在寵物對戰中。';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = '控制快捷列可見，例如精神控制或野獸之眼。';
L['Prefix for matching a modifier being held.'] = '用於比對按住中修飾鍵的前綴。';
L['Preset %s cannot be modified.'] = '預設 %s 無法修改。';
L['Preset %s has been applied.'] = '已套用預設 %s。';
L['Preset %s has been created.'] = '已建立預設 %s。';
L['Preset %s has been deleted.'] = '已刪除預設 %s。';
L['Preset %s is not a valid layout.'] = '預設 %s 不是有效的布局。';
L['Preset icon cannot be empty.'] = '預設圖示不可為空。';
L['Preset key %s already exists.'] = '預設鍵值 %s 已存在。';
L['Preset key cannot be empty.'] = '預設鍵值不可為空。';
L['Preset key is unchanged.'] = '預設鍵值未變更。';
L['Preset name cannot be empty.'] = '預設名稱不可為空。';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = '團隊光標掃描因戰鬥鎖定而失敗。正在等待戰鬥結束...';
L['Redirect'] = '重新導向';
L['Reduce Camera Motion'] = '減少鏡頭動作';
L['Removed bindings that cannot be used: %s'] = '已移除無法使用的綁定：%s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = '需要將 |cff0070ddL[Button Set]|r 設為 |cff0070ddL[Custom]|r 才能個別控制每個按鈕。';
L['Resolves to the current override or vehicle page.'] = '解析為目前的覆蓋或載具頁面。';
L['Right'] = '右';
L['Right Stick X'] = '右搖桿 X';
L['Right Stick Y'] = '右搖桿 Y';
L['Right Trigger'] = '右扳機';
L['Rings settings have been reset to default.'] = '環設定已重置為預設值。';
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = '元素的縮放條件。接受成對的巨集條件與縮放百分比，或單一縮放值。';
L['Scales the element to the applicable scale.'] = '將元素縮放至適用的比例。';
L['Selected page 1 (default)'] = '已選擇頁面 1（預設）';
L['Selected page 2'] = '已選擇頁面 2';
L['Selected page 3'] = '已選擇頁面 3';
L['Selected page 4'] = '已選擇頁面 4';
L['Selected page 5'] = '已選擇頁面 5';
L['Selected page 6'] = '已選擇頁面 6';
L['Sends the resulting page to the response handler for post-processing.'] = '將結果頁面傳送給回應處理器進行後處理。';
L['Sets or unsets applicable bindings to the element.'] = '為元素設定或取消適用的綁定。';
L['Sets the height of the texture to the applicable value.'] = '將材質的高度設為適用的值。';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = '將結果頁面設定到動作標頭，再由其更新快捷列按鈕。';
L['Sets the visibility of all action bar components based on the result of the condition.'] = '依條件結果設定所有快捷列組件的可見性。';
L['Sets the width of the texture to the applicable value.'] = '將材質的寬度設為適用的值。';
L['Settings have been reset to default.'] = '設定已重置為預設值。';
L['Shorthand for no modifiers.'] = '無修飾鍵的簡寫。';
L['Shorthand for the Alt modifier.'] = 'Alt 修飾鍵的簡寫。';
L['Shorthand for the Ctrl modifier.'] = 'Ctrl 修飾鍵的簡寫。';
L['Shorthand for the Shift modifier.'] = 'Shift 修飾鍵的簡寫。';
L['Show Buffs'] = '顯示增益法術';
L['Show Debuffs'] = '顯示減益法術';
L['Show the action bar(s).'] = '顯示快捷列。';
L['Show the element.'] = '顯示元素。';
L['Shows or hides the element based on the condition.'] = '依條件顯示或隱藏元素。';
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = '顯示適用的圖集或材質檔案。含有斜線的值為材質路徑，其餘皆為圖集名稱。';
L['Skipped layout element %s: %s'] = '已略過布局元素 %s：%s';
L['Snap'] = '貼齊';
L['Stance/Form 1'] = '姿態/形態 1';
L['Stance/Form 2'] = '姿態/形態 2';
L['Stance/Form 3'] = '姿態/形態 3';
L['Stance/Form 4'] = '姿態/形態 4';
L['States'] = '狀態';
L['Static page number to swap to.'] = '要切換到的固定頁碼。';
L['Swaps the buttons to show the applicable modifier.'] = '切換按鈕以顯示適用的修飾鍵。';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = '連按兩次相同的修飾鍵需要啟用雙擊快捷列選項。';
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = '暫時變形，但不包括擁有專屬快捷列的形態或姿態。';
L['TextureAtlas'] = '圖集材質';
L['TextureID'] = '材質 ID';
L['TexturePath'] = '材質路徑';
L['That button is reserved for %s.'] = '該按鈕已保留給 %s。';
L['The import data contains some outdated content. It will not be imported.'] = '匯入資料包含過時的內容，將不會匯入。';
L['The import data is invalid.'] = '匯入資料無效。';
L['The resulting page number to set on the action headers.'] = '要設定到動作標頭的結果頁碼。';
L['The resulting value from the condition handler.'] = '條件處理器產生的結果值。';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = '相同的修飾鍵出現兩次即為其雙擊快捷列，連按兩下即可切換。';
L['This action will remove all your saved settings and reload your interface.'] = '此操作將移除你所有已儲存的設定並重新載入介面。';
L['Those modifiers do not form a layer that can be bound.'] = '這些修飾鍵無法組成可綁定的層。';
L['Timeout'] = '逾時';
L['Tints the texture with the applicable color.'] = '以適用的顏色為材質著色。';
L['TouchPad X'] = '觸控板 X';
L['TouchPad Y'] = '觸控板 Y';
L['Unknown command |cFF00FFFF%s|r.'] = '未知指令 |cFF00FFFF%s|r。';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = '用法：|cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = '正在驗證預設 %s...';
L['Value %s set at %s.'] = '值 %s 已設定於 %s。';
L['Value found for %s:'] = '找到 %s 的值：';
L['Value not found for %s.'] = '找不到 %s 的值。';
L['Variable |cFFFFFFFF%s|r reset to default.'] = '變數 |cFFFFFFFF%s|r 已重置為預設值。';
L['Variable |cFFFFFFFF%s|r updated to:'] = '變數 |cFFFFFFFF%s|r 已更新為：';
L['Vehicle'] = '載具';
L['Vehicle UI is active.'] = '載具介面啟用中。';
L['VehicleL'] = '左載具';
L['VehicleR'] = '右載具';
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = '材質的頂點顏色條件。接受成對的巨集條件與十六進位顏色，或單一顏色。';
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = '元素的可見性條件。接受成對的巨集條件與可見性狀態，或單一可見性狀態。';
L['Watchbar'] = '追蹤條';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = '材質的寬度條件。接受成對的巨集條件與寬度，或單一寬度。';
L['Your gamepad configuration has changed.'] = '你的手把配置已變更。';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['Error while compiling:\n%s'] = [[編譯時發生錯誤：
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[無法載入 %s。原因：%s
請檢查你的安裝。]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[無法將綁定 %s 設為 %s。
請透過遊戲內客服回報此錯誤。
目前的解決步驟：
1. 備份綁定。
2. 完全退出遊戲。
3. 刪除 WTF/Account/%s/bindings-cache.wtf。
4. 重新啟動遊戲並從備份還原綁定。]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[已從 %s 移除無效物品：
ID：%s
連結：%s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[團隊光標過濾器無效：
%s
已套用預設過濾器。]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[已從 %s 移除無效法術：
ID：%s
連結：%s]];
L['Method execution failed in %s handler:\n%s'] = [[%s 處理器中的方法執行失敗：
%s]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[團隊光標過濾器未通過測試：
%s
已套用預設過濾器。]];
L['Script execution failed in %s handler:\n%s'] = [[%s 處理器中的腳本執行失敗：
%s]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[將按鈕切換到適用的頁面，公式為：
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[格式為...
|cFF3FC7EB[條件] 預設名稱; nil|r

自動儲存的預設命名為「角色 (專精) 伺服器」，在經典版中以職業取代專精。

條件成立時，預設會在戰鬥外載入。角色預設優先於設備預設。]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[格式為...
|cff0070dd[條件] 角度; nil|r
...其中每組條件/角度以分號分隔，「nil」會清除覆蓋。]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[格式為...
|cff0070dd[條件] bindingID; nil|r
...其中每組條件/綁定以分號分隔，「nil」會清除覆蓋。]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r 在放開時選取準星下的單位，除非按下了熱鍵。';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r 是目前正在檢查的框架。
|cff0070ddunit|r 是該框架目前的單位 ID。]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = '疊加';
L['BACKGROUND'] = '背景';
L['BLEND'] = '混合';
L['BOTTOM'] = '下方';
L['BOTTOMLEFT'] = '左下';
L['BOTTOMRIGHT'] = '右下';
L['CENTER'] = '置中';
L['DIALOG'] = '對話框';
L['DOWN'] = '下';
L['FULLSCREEN'] = '全螢幕';
L['FULLSCREEN_DIALOG'] = '全螢幕對話框';
L['HIGH'] = '高';
L['HORIZONTAL'] = '水平';
L['KBM'] = '鍵鼠';
L['LEFT'] = '左';
L['LOW'] = '低';
L['MEDIUM'] = '中';
L['MONOCHROME'] = '單色';
L['OUTLINE'] = '描邊';
L['RIGHT'] = '右';
L['THICKOUTLINE'] = '粗描邊';
L['TOOLTIP'] = '提示框';
L['TOP'] = '上方';
L['TOPLEFT'] = '左上';
L['TOPRIGHT'] = '右上';
L['UP'] = '上';
L['VERTICAL'] = '垂直';
L['ALT'] = 'Alt';
L['CTRL'] = 'Ctrl';
L['SHIFT'] = 'Shift';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Shift';
L['CTRL-SHIFT'] = 'Ctrl-Shift';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = '斜角銀色';
L['Round Silver'] = '圓形銀色';
L['Round Gold'] = '圓形金色';
L['Hex Gold'] = '六邊形金色';
L['Squared Gold'] = '方形金色';
L['Cluster - %s'] = '集群 - %s';
L['Cluster - Orthodox'] = '集群 - 正統';
L['Cluster Design'] = '集群外觀';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = '選擇集群按鈕的形狀和材質。金色外觀也會套用到寵物環。';
L['Cooldown Swipe Color'] = '冷卻掃掠顏色';
L['Color and opacity of regular cooldown and swing timer shading.'] = '一般冷卻和揮擊計時器遮罩的顏色與不透明度。';
L['Global Cooldown Swipe Color'] = '共用冷卻掃掠顏色';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = '集群按鈕上共用冷卻遮罩的顏色與不透明度。';

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d 個按鈕';
L['%d degrees'] = '%d 度';
L['%s held'] = '按住 %s';
L['%s in that order'] = '依 %s 的順序';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = '一個按鈕佔一行：名稱、x 與 y，之後是可省略的錨點與設定。';
L['A button prompt appears on each unit frame.'] = '每個單位框架上都會出現一個按鍵提示。';
L['A classic keyboard. The d-pad moves between keys.'] = '傳統鍵盤。用方向鍵在按鍵之間移動。';
L['A cursor appears on your unit frames.'] = '游標會出現在你的單位框架上。';
L['A good second targeting button, or the main one in relaxed play.'] = '很適合作為第二個目標選擇按鈕，輕鬆遊玩時也可當主要按鈕。';
L['A loot window you step through with the d-pad.'] = '可用方向鍵逐項瀏覽的拾取視窗。';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = '位置寫作錨點、x 與 y。x 之前的第二個錨點是父框架上的錨點。';
L['A short briefing when you learn an ability.'] = '學會新技能時顯示簡短說明。';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = '短按「選擇友方目標」或「選擇敵方目標」會選擇最近的友方或敵方。按得久一點則只進行瞄準。';
L['A short press targets the nearest enemy.'] = '短按選擇最近的敵方。';
L['A short press targets the nearest friend.'] = '短按選擇最近的友方。';
L['Action Bar Paging Ranges'] = '快捷列翻頁範圍';
L['Action Bar Paging Sets'] = '快捷列翻頁組';
L['Action Page %d'] = '快捷列第 %d 頁';
L['Add this modifier to the ones held, or take it away.'] = '將此修飾鍵加入目前按住的組合，或從中移除。';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = '按下 %s 之後，亮起的按鈕會改做其他事，直到再次按下它。其餘按鈕維持原本的綁定。';
L['Aim'] = '瞄準';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = '用準星瞄準敵人。放開時選擇準星選中的目標。';
L['Aim at friends with the reticle. Release to target the one it picked.'] = '用準星瞄準友方。放開時選擇準星選中的目標。';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = '每個元件以類型和名稱開頭。之後以「名稱 = 值」列出設定，且只列出與預設值不同的項目。';
L['and %d more'] = '以及其他 %d 項';
L['Apply all'] = '全部套用';
L['Backpedal Threshold'] = '後退臨界值';
L['Bar page'] = '快捷列頁面';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[低於此值時，角色會倒退行走並保持面向前方。
設為零時，一律轉身。]];
L['Binding this button carries while the shortcuts binding is held.'] = '按住快捷操作綁定時，此按鈕所帶的綁定。';
L['Bindings the buttons carry while the shortcuts binding is held.'] = '按住快捷操作綁定時，各按鈕所帶的綁定。';
L['Blank'] = '空白';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = '兩個按住鍵都在左側。左手切換組合，右手按鈕。';
L['Both Target Holds Open Shortcuts'] = '同時按住兩個選擇目標按鈕開啟快捷操作';
L['Bound to'] = '已綁定到';
L['Choose Binding'] = '選擇綁定';
L['Choose your features'] = '選擇你要的功能';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = '清除所有手把綁定，包括遊戲預設值。選單按鈕與滑鼠點擊會保留，鍵盤綁定維持原狀。';
L['Click'] = '點擊';
L['Click buttons'] = '點擊鍵';
L['Closes the menu or window.'] = '關閉選單或視窗。';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort 有 %d 項設定。在你的手把上，只有以下項目與預設值不同。';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = 'ConsolePort 有 %d 項設定。你的手把全部使用預設值，因此這裡沒有需要套用的項目。';
L['Context'] = '情境';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = '決定將移動搖桿往後拉時，角色何時轉身。以移動搖桿總半徑的比例表示。';
L['Custom slot ranges used as paging targets.'] = '用作翻頁目標的自訂欄位範圍。';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = '可自訂的手把綁定。所有快捷列整組翻頁。';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = '可自訂的手把綁定。只有主快捷列翻頁。';
L['Detected'] = '已偵測到';
L['Doubled bar of %s'] = '%s 的雙擊快捷列';
L['Enemies'] = '敵方';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = '每條線纜之後都可以在設定的「快捷列翻頁」中移動。';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = '以文字呈現配置中的每個元件。編輯後儲存，即可依此重建快捷列。';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = '面向你想選的敵人。會選中最靠近扇形範圍中央的那一個。';
L['Fade out the action bars while the legend is shown.'] = '顯示圖例時淡出快捷列。';
L['First hold button'] = '第一個按住鍵';
L['For your %s'] = '適用於你的 %s';
L['Gamepad Backend'] = '手把後端';
L['Give every button the binding it carries by default.'] = '讓每個按鈕使用其預設綁定。';
L['Held together with Target Friendly, it opens the shortcuts.'] = '與「選擇友方目標」一同按住時，開啟快捷操作。';
L['Held together with Target Hostile, it opens the shortcuts.'] = '與「選擇敵方目標」一同按住時，開啟快捷操作。';
L['Hide Action Bars Behind Legend'] = '圖例顯示時隱藏快捷列';
L['Highlights the pick. Release to change your target.'] = '醒目標示選中的對象。放開即可變更目標。';
L['Hold'] = '按住';
L['Hold %s and press %s or %s to change the bar page.'] = '按住 %s 並按 %s 或 %s 以切換快捷列頁面。';
L['Hold %s and press up or down to scroll a list.'] = '按住 %s 並按上或下以捲動清單。';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = '按住 %s 並用方向鍵微移指標。';
L['Hold and click'] = '按住並點擊';
L['Hold buttons'] = '按住鍵';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = '按住鍵就是你的修飾鍵：按住其中一個，所有按鈕就會切換到另一組。點擊鍵就是你的滑鼠點擊。選擇一組預設，或在右側逐一設定每個按鈕。';
L['Hold one and the bar shows the spells of that set.'] = '按住其中一個，快捷列就會顯示該組的法術。';
L['Hold the button of a ring to show it.'] = '按住環的按鈕即可顯示該環。';
L['Hold to continue'] = '按住以繼續';
L['Hold to go back'] = '按住以返回';
L['Holding %s'] = '按住 %s';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = '同時按住「選擇友方目標」與「選擇敵方目標」，等同於按住快捷操作綁定。';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = '搖桿縮放鏡頭的速度，以推到底時每秒的碼數表示。';
L['How it works'] = '運作方式';
L['How you target'] = '如何選擇目標';
L['How your bars change'] = '快捷列如何切換';
L['If a line cannot be read, nothing is applied and the line is selected.'] = '如果有某一行無法讀取，就不會套用任何內容，並會選取該行。';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = '戰鬥中一律橫移與倒退，讓你保持面向前方。脫離戰鬥後，搖桿指向哪裡就往哪裡跑。';
L['Keep the binding this button carries now.'] = '保留此按鈕目前的綁定。';
L['Keyboard keys'] = '鍵盤按鍵';
L['Keys sent by paddles or remapping software show up here.'] = '撥片或按鍵對應軟體送出的按鍵會顯示在這裡。';
L['Layout Text'] = '配置文字';
L['Left click'] = '左鍵點擊';
L['Left stick'] = '左搖桿';
L['Left stick click is your left click. Right stick click is your right click.'] = '按下左搖桿是左鍵點擊。按下右搖桿是右鍵點擊。';
L['Legend Delay'] = '圖例延遲';
L['Line %d: %s'] = '第 %d 行：%s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = 'LT、RT 以及兩者同時按住，各對應一條八個按鈕的快捷列。單獨的方向鍵是快速快捷列。LB 與 RB 用於選擇友方和敵方目標，同時按住則開啟快捷操作。';
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = '大多數手把使用預設設定就很好用。有些手把調整幾項後會更順手。不套用直接繼續，即可保留你自己的設定。';
L['Move both sticks and press each button. Everything the game receives lights up here.'] = '轉動兩個搖桿並按下每個按鈕。遊戲接收到的輸入都會在這裡亮起。';
L['Native'] = '原生';
L['Never strafes or walks backwards. You always run where the stick points.'] = '永不橫移或倒退。搖桿指向哪裡就往哪裡跑。';
L['New abilities'] = '新技能';
L['No button changes the bar page yet. Bind %s to change it.'] = '目前沒有任何按鈕可切換快捷列頁面。綁定 %s 即可切換。';
L['No buttons bound. Build your own from scratch.'] = '未綁定任何按鈕。從頭打造你自己的配置。';
L['No free macro slot for %s.'] = '沒有可供 %s 使用的空巨集欄位。';
L['none'] = '無';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = '這些都還沒有按鈕。選擇一項即可查看運作方式並指定按鈕。';
L['Not bound'] = '未綁定';
L['Not installed'] = '未安裝';
L['Not moved yet'] = '尚未移動';
L['Nothing held'] = '未按住任何鍵';
L['Now'] = '目前';
L['Nudge'] = '微移';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = '上一頁與下一頁綁定可循環切換的快捷列頁數，從第一頁起算。';
L['Off after reload'] = '重新載入後關閉';
L['On'] = '開啟';
L['One bar for each stance or form'] = '每個姿態或形態各一條快捷列';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = '兩手食指下各一個按住鍵。肩鍵可空出來做其他綁定。';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = '單一組快捷列。只有主快捷列會因姿態、載具和控制而切換。';
L['Open a menu'] = '開啟選單';
L['Opens the menu of an item or spell.'] = '開啟物品或法術的選單。';
L['Original'] = '原始';
L['Paddles %d to %d as keys'] = '撥片 %d 到 %d 作為按鍵';
L['Pages'] = '頁面';
L['Paging rules of action bars.'] = '快捷列的翻頁規則。';
L['Pick a starting layout'] = '選擇起始配置';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = '選擇一種風格，或自行設定兩個角度。將風格反白並推動左搖桿即可試用。';
L['Pick your gamepad'] = '選擇你的手把';
L['Picks a friend near you, then the next one along.'] = '選擇你附近的一個友方，再按則換下一個。';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = '選擇最靠近視野中央的敵人，再按則換下一個。';
L['Pings, your buffs, loot rolls and items, on one button.'] = '指示、你的增益法術、拾取擲骰和物品，全部集中在一個按鈕上。';
L['Place a spell'] = '放置法術';
L['Press'] = '按下';
L['Press %s or %s to change the bar page.'] = '按 %s 或 %s 以切換快捷列頁面。';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = '游標停在法術或物品上時按下它，然後選擇「放置在快捷列上」。';
L['Press it with the cursor on an item or spell to put it on a ring.'] = '游標停在物品或法術上時按下它，即可將其放入環中。';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = '游標停在物品或法術上時按下它，即可查看可進行的操作。';
L['Press the buttons shown on your target.'] = '按下目標身上顯示的按鈕。';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = '按一下快捷操作綁定開啟快捷操作，再按一下關閉，取代按住的方式。';
L['Quick menu'] = '快捷選單';
L['Range'] = '距離';
L['Recommended as the main targeting button for most players.'] = '建議大多數玩家作為主要的目標選擇按鈕。';
L['Recommended settings'] = '建議設定';
L['Replace your gamepad bindings and action bar paging with %s?'] = '要將你的手把綁定與快捷列翻頁替換為 %s 嗎？';
L['Right click'] = '右鍵點擊';
L['Right stick'] = '右搖桿';
L['Right stick click is your left click. Left stick click is your right click.'] = '按下右搖桿是左鍵點擊。按下左搖桿是右鍵點擊。';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = '按鈕與遊戲本身的手把模式相同。LT 和 RT 按住可切換法術快捷列。';
L['Scroll'] = '捲動';
L['Second hold button'] = '第二個按住鍵';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = '按住快捷操作幾秒後顯示圖例。快速按一下不會顯示任何內容。';
L['Set button'] = '設定按鈕';
L['Sets every line on the right at once.'] = '一次設定右側的所有項目。';
L['Settings of features that are off are set as well.'] = '已關閉功能的設定也會一併設定。';
L['Shortcut on %s'] = '%s 上的快捷操作';
L['Shortcuts'] = '快捷操作';
L['Show Legend'] = '顯示圖例';
L['Show what each button does while shortcuts are held.'] = '按住快捷操作時，顯示每個按鈕的作用。';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = '顯示快捷列在此頁面上各動作按鈕的內容。快捷列仍停留在目前的頁面。';
L['Shows the units of your group in a ring.'] = '以環形顯示你的隊伍單位。';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = '法術與物品放在其他按鈕上。每個按住鍵會給你另一組。';
L['Spells go to the unit under the cursor while your target stays.'] = '法術會施放到游標下的單位，同時保留你的目標。';
L['Squared'] = '方形';
L['Stance bars'] = '姿態快捷列';
L['Stance or form'] = '姿態或形態';
L['Stays as it is'] = '維持原狀';
L['Step from the last page to the first, and from the first page to the last.'] = '從最後一頁跳到第一頁，以及從第一頁跳到最後一頁。';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = '在所有開啟視窗的按鈕之間移動。視窗開啟時會出現游標。';
L['Stick in green: you keep facing ahead and strafe.'] = '搖桿在綠色區域：保持面向前方並橫移。';
L['Stick in red: you turn and run that way.'] = '搖桿在紅色區域：轉身朝該方向跑。';
L['Stick pulled back a little, in blue: you back up.'] = '搖桿稍微往後拉，在藍色區域：倒退。';
L['Stick that zooms the camera in and out while shortcuts are held.'] = '按住快捷操作時，用來拉近拉遠鏡頭的搖桿。';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = '向兩側各橫移至最多 115 度，超過後轉身朝搖桿指向的方向跑。';
L['Suggestions'] = '單字建議';
L['Suited to healing in a party of five.'] = '適合在五人隊伍中治療。';
L['Suited to healing in a raid.'] = '適合在團隊副本中治療。';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = '與你面向的對象交談、拾取或使用，無需瞄準。';
L['Tap'] = '短按';
L['Tap Target Hold to Cycle'] = '短按選擇目標按住鍵以循環切換';
L['Test your gamepad'] = '測試你的手把';
L['The %s stick zooms.'] = '%s搖桿用於縮放。';
L['The bar shows other buttons while this holds.'] = '此條件成立時，快捷列會顯示其他按鈕。';
L['The bar shows the buttons of the vehicle.'] = '快捷列顯示載具的按鈕。';
L['The bar shows the spells of that stance or form.'] = '快捷列顯示該姿態或形態的法術。';
L['The bar swaps to its buttons on that page.'] = '快捷列切換為其在該頁面上的按鈕。';
L['The bar this modifier has to itself. It combines with nothing else.'] = '此修飾鍵專屬的快捷列。它不與任何鍵組合。';
L['The d-pad moves it from frame to frame.'] = '用方向鍵在框架之間移動。';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = '遊戲本身的手把目標選擇：一個按鈕控制敵方準星。';
L["The game's own gamepad targeting: a reticle for friends on one button."] = '遊戲本身的手把目標選擇：一個按鈕控制友方準星。';
L['The layout cannot be rebuilt in combat.'] = '戰鬥中無法重建配置。';
L['The main action of what the cursor is on.'] = '對游標所指對象執行主要動作。';
L['The paging rules of the starting layout page every gamepad bar with the set.'] = '起始配置的翻頁規則會讓每條手把快捷列整組翻頁。';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = '其餘維持預設值。所有設定都在「設定」分頁中，可隨時變更。';
L['The second action, such as using an item.'] = '次要動作，例如使用物品。';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = '這些輸入會以鍵盤按鍵的形式傳入。請將其當作按鍵綁定，或在遊戲外對應到手把按鈕。';
L['This binds your buttons. Every button can be changed later.'] = '這會綁定你的按鈕。每個按鈕之後都可以變更。';
L['This button keeps its own binding while shortcuts are held.'] = '按住快捷操作時，此按鈕保留自己的綁定。';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = '這會設定畫面上的按鈕圖示，不會改變手把的運作方式。';
L['Tilt the stick toward a slot, then release the button to use it.'] = '將搖桿推向某個欄位，然後放開按鈕即可使用。';
L['Tilt the stick toward a unit, then release to target it.'] = '將搖桿推向某個單位，然後放開即可將其選為目標。';
L['Toggle'] = '切換';
L['Toggle Shortcuts'] = '切換快捷操作';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = '如果你的裝置有按鈕缺少或被合併（例如觸控板的左右兩半），請嘗試其他後端。若變更未生效，請重新連接裝置或重新啟動遊戲。';
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = '關閉你不需要的功能。之後都可以在設定中變更。';
L['Turn on or off'] = '開啟或關閉';
L['Type with the sticks and the face buttons.'] = '用搖桿和面板按鍵打字。';
L['Unit frames'] = '單位框架';
L['Use this gamepad'] = '使用此手把';
L['Use this layout'] = '使用此配置';
L['Use this look'] = '使用此外觀';
L['Use this preset'] = '使用此預設';
L['Use this style'] = '使用此風格';
L['Vehicle bar'] = '載具快捷列';
L['What each button does on its own.'] = '各按鈕單獨按下時的作用。';
L['What each button does when the modifiers are pressed in this order.'] = '依此順序按下修飾鍵時，各按鈕的作用。';
L['What each button does while this is held.'] = '按住此鍵時，各按鈕的作用。';
L['What you can interact with is highlighted when in range.'] = '可互動的對象進入範圍時會醒目標示。';
L['Which input backend the game reads your gamepad through.'] = '遊戲透過哪一種輸入後端讀取你的手把。';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = '按住 %s 時，亮起的按鈕會改做其他事。其餘按鈕維持原本的綁定。';
L['With %s'] = '搭配 %s';
L['Words appear as you type. Pick one to finish the word.'] = '打字時會出現建議單字。選一個即可完成該單字。';
L['Wrap Around Pages'] = '翻頁首尾循環';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = '你的快捷列分為三組。切換快捷列頁面會將所有按鈕換到下一組。';
L['Your bars on the left, what they change to on the right.'] = '左側是你的快捷列，右側是它們切換後的內容。';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = '你的按鈕無需重新綁定就能顯示其他法術。線纜從一個快捷列連到它改為顯示的內容，標籤則說明何時切換。';
L['Your buttons will look like this'] = '你的按鈕看起來會像這樣';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = '你的配置已將其中 %d 項放到按鈕上。選擇一項即可查看運作方式並指定按鈕。';
L['Your own angles. They match none of the three styles.'] = '你自訂的角度。與三種風格都不相符。';
L['Your own click buttons. They match neither preset.'] = '你自訂的點擊鍵。與兩組預設都不相符。';
L['Your own hold buttons. They match neither preset.'] = '你自訂的按住鍵。與兩組預設都不相符。';
L['Your target changes.'] = '你的目標改變。';
L['Zoom'] = '縮放';
L['Zoom Speed'] = '縮放速度';
L['Zoom Stick'] = '縮放搖桿';
L['%s to %s'] = '%s 到 %s';
L['Add'] = '新增';
L['Apply'] = '套用';
L['Back'] = '返回';
L['Both'] = '同時按住';
L['Cast'] = '施法';
L['Combat'] = '戰鬥';
L['Friends'] = '友方';
L['Look'] = '外觀';
L['Loot'] = '拾取';
L['Overview'] = '總覽';
L['Page %d'] = '第 %d 頁';
L['Release'] = '放開';
L['Select'] = '選擇';
L['Settings'] = '設定';
L['Test'] = '測試';
L['Travel'] = '旅行';
