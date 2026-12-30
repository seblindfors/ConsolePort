local L = select(2, ...).Locale;
---------------------------------------------------------------
-- zhCN 简体中文 simplified Chinese
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = '此形态当前处于激活状态，你的主动作条正在显示与之相关的技能。'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = '将摄像机拉近。按住进行连续缩放。'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = '将摄像机拉远。按住进行连续缩放。'; -- en:a6b9d796
L.DESC_INSPECT                = '打开目标的单位菜单，按住选择目标按钮时显示团队标记。使用游戏自带的观察按钮。'; -- en:0290b557
L.DESC_INTERACT               = '与软目标互动、攻击敌方目标或拾取。按住可切换自动拾取。使用游戏自带的互动按钮。'; -- en:3b3e14ba
L.DESC_OPENALLBAGS            = '打开/关闭所有背包。'; -- en:4a74797f
L.DESC_RING_TARGET            = '以环形显示你的单位池，让你可以使用径向摇杆选择目标单位。'; -- en:294b636e
L.DESC_TARGET_ANY             = '按住以用准星瞄准任意单位，无论友方还是敌方。松开时选择准星选中的单位。'; -- en:80342d8d
L.DESC_SHORTCUTS              = '按住时，一组按键会执行其他绑定，例如上一页和下一页动作条，并且一个摇杆可缩放镜头。这组按键在设置中选择。'; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND    = '在你附近的友方玩家和角色之间切换。'; -- en:fe545284
L.DESC_TARGET_FRIENDLY        = '按住以用准星瞄准友方单位。短按选择最近的友方。与“选择敌方目标”一同按住时，打开快捷操作。'; -- en:2a10707f
L.DESC_TARGET_HOSTILE         = '按住以用准星瞄准敌方单位。短按选择最近的敌方。与“选择友方目标”一同按住时，打开快捷操作。'; -- en:a0bc0385
L.DESC_TOGGLEWORLDMAP_CLASSIC = '显示/关闭世界地图。'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = '显示/关闭世界地图和任务日志。'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s（按住）'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = '|cFF00FFFF%s|r 环'; -- en:68d18518
L.NAME_EASY_MOTION            = '目标单位框架（按住）'; -- en:e6f0c131
L.NAME_INSPECT                = '观察'; -- en:18ca87af
L.NAME_INTERACT               = '智能互动'; -- en:482c925f
L.NAME_PAGE_NEXT              = '下一页'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = '上一页'; -- en:27e16676
L.NAME_QUICK_MENU             = '快捷菜单'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = '团队光标(焦点)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = '团队光标(目标)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = '切换团队光标'; -- en:79fb9d46
L.NAME_RING_MENU              = '菜单环'; -- en:8d7e5939
L.NAME_RING_PET               = '宠物环'; -- en:8dab5a0e
L.NAME_RING_TARGET            = '目标环（按住）'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = '工具环'; -- en:96bc880d
L.NAME_SHORTCUTS              = '快捷操作（按住）'; -- en:6a063f5e
L.NAME_TARGET_ANY             = '选择任意目标（按住）'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = '选择友方目标（按住）'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = '选择敌方目标（按住）'; -- en:bc8d3927
L.NAME_TOOLBAR                = '切换工具栏'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = '切换界面光标'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = '%s 已绑定到 %s：它点击游戏世界，并在光标激活时作为界面上的%s。'; -- en:fd73841a
L.PROMPT_MOUSE_EMULATION      = '%s 在光标激活时作为界面上的%s，现在也已绑定到 %s 以点击游戏世界。'; -- en:24ae4e58
L.RING_EMPTY_DESC             = '你在此环中尚未放置任何能力。'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[激活此形态将自动切换你的主动作条以显示与此形态相关的技能。

该形态与你的主动作条共享快捷键，允许你使用常规组合键访问此形态中的技能。

当你退出此形态时，你的主动作条将恢复到之前的状态，显示你的常规技能。]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[主动作条是你放置循环技能和其他常用动作的主要位置。

该动作条是动态的，可以根据你当前的状况自动切换到不同的页面。

例如，当你进入载具、参与宠物对战、变身为不同形态、进入战斗姿态或控制其他单位时，主动作条会切换到特殊的技能组。

这允许你访问特定情境下的技能，无需手动更改你的动作条设置。

当你回到正常状态时，你的常规技能将重新出现在动作条上。]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[由于动作条系统最初的设计方式，动作条的实际页码并不总是与显示的名称匹配。

如果你没有使用自定义动作页面解决方案，可以忽略此差异。两者都显示以供参考。]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00清空 %s|r
你确定要清空此环吗？]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	你的手柄类型 (%s) 的推荐设置已应用。
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	你的手柄类型 (%s) 没有任何推荐设置可应用。
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	为你的单位框架中的每一个单位生成一个快捷键，
	按下对应快捷键即可切换目标。

	按住快捷键，然后点击你要选择的目标上
	看到的提示键，然后释放快捷键即可更改目标。

	强烈推荐5人本中的治疗职业使用，
	因为它提供了在较小组中非常快速的目标选择方法。

	在团队中，该功能在选取目标时操作可能过于复杂,会较为难用。
	该功能是切换友方目标的方案之一, 请参阅"团队光标"查看另一个方案。
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	额外动作按钮容纳一种临时能力，用于
	各种任务、场景和首领战斗。

	当此快捷键未设置时，额外动作按钮始终
	可在工具环上使用。

	此按钮作为常规动作按钮出现在你的手柄动作条上，
	但你无法更改其内容。
]]; -- en:6dd42998
L.DESC_INTERACTTARGET = [[
	允许你与游戏世界中的 NPC 和对象互动。

	具有与居中光标相同的能力，但不需要你将光标或准星直接对准目标。

	可交互对象在范围内时会被高亮显示。
]]; -- en:b1478add
L.DESC_JUMP = [[
	还可以用于在水下向上游泳、与飞行坐骑一起上升，
	以及在驭龙术中起飞或向上扑翼。

	跳跃对于在执行需要拇指的左手动作时
	弥补移动中的空隙很有用。

	在常规设置中，左摇杆控制你的移动。
	如果你需要在移动中按下方向键组合，
	可以使用跳跃来维持你的前进动量，同时
	短暂地将拇指从摇杆上移开。
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	用于开启/关闭自由光标模式，在该模式下你可以使用摄像机杆(一般为右摇杆)移动鼠标指针
	绑定到此处的单个按钮在光标激活时也会在界面上执行左键点击。
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	用于切换居中光标模式，允许你在游戏世界的中心固定鼠标位置与对象和角色互动。
	绑定到此处的单个按钮在光标激活时也会在界面上执行右键点击。
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	一个快捷菜单，集中游戏中常用的操作，
	例如对组队战利品进行掷骰、取消增益效果
	或使用背包中的物品。
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	切换一个夹紧到你屏幕上单位框架的光标，
	允许你在保持另一个目标的同时治疗友方玩家。

	团队光标也可以设置为直接目标选择，
	移动光标会切换你当前的目标。

	使用时，团队光标占用一组
	方向键组合来控制光标位置。

	在路由模式下，光标不会重新路由宏或
	模糊的法术，例如牧师的「忏悔」。

	请参阅「单位框架瞄准」以获取其他选择。
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	一个环形菜单，你可以在其中添加你不想为之牺牲动作条空间的
	物品、法术、宏和坐骑。

	要使用，按住快捷键，朝你想选择的物品方向倾斜你的摇杆，
	然后释放快捷键。

	要从环中删除物品，将该物品聚焦后按提示框提示操作。
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	一个环形菜单，将常用面板和频繁操作
	集中在一个地方以便快速访问。

	该环还可以通过切换页面从游戏菜单中访问，
	无需单独绑定。
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	一个环形菜单，允许你控制当前的宠物。
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	一个环形菜单，你可以在其中添加你不想为之牺牲动作条空间的
	物品、法术、宏和坐骑。

	要使用，按住快捷键，朝你想选择的物品方向倾斜你的摇杆，
	然后释放快捷键。

	要向环中添加物品，按界面光标的提示操作，
	或者，用你的鼠标光标拾取物品，然后按快捷键将其放入环中。

	要从环中删除物品，将该物品聚焦后按提示框提示操作。

	工具环会自动添加未放在你动作条上的任务物品和临时能力。
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	在你面前最近的敌方目标之间切换。
	没有当前目标时，将选择最居中的敌人。
	否则，它将在最近的目标之间循环。

	按住可在决定切换目标之前
	高亮显示目标。

	建议用作辅助目标选择快捷键，
	或在休闲游戏中用作主要目标选择快捷键，
	或者当目标扫描需要太多精度而不舒适时使用。

	不建议用于地下城或其他高精度场景。
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	在你面前的狭窄圆锥中扫描敌人。
	按住可持续切换, 直至松开。

	特别适用于在战斗中快速切换目标
	精确度高。

	最靠近圆锥中心的目标将被优先选择。
	如果目标更接近圆锥中心,	即使他离你距离更远, 也会被优先选择。

	推荐大多数玩家将其设置为主要的切换目标快捷键。 
]]; -- en:2de05bb9
L.DESC_TOGGLEAUTORUN = [[
	自动奔跑将使你的角色继续朝你面对的方向移动，
	而无需你的任何输入。

	自动奔跑对于减轻长时间移动的拇指疲劳很有用，
	或者在你移动时解放你的拇指做其他事情。
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	菜单快捷键处理键盘上按下 Esc 键时发生的所有功能。
	它根据当前游戏状态处理不同的操作。

	如果有与法术或目标选择相关的正在进行的动作，
	它们将被取消。在有活动目标的情况下按下快捷键
	将清除它。在施法时按下快捷键将
	中断施法。

	快捷键还根据屏幕上当前显示的内容处理
	各种其他情况。例如，如果有面板
	打开，例如法术书，快捷键将执行
	必要的操作来关闭或隐藏它。

	如果以上情况都不适用，按下时游戏菜单将
	打开或关闭。
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	打开动作条工具栏，其中包含微型菜单、
	背包栏位和快捷方式。
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	PlayStation 4 控制器（也称为 DualShock 4）是 Sony 的上一代手柄。

	它是一款功能丰富的手柄，具有触摸板、动作控制以及在游戏中支持其所有按钮。

	要充分利用所有功能，你可能需要安装 PlayStation Accessories (Windows)。
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	PlayStation 5 控制器（也称为 DualSense）目前是《魔兽世界》最好的手柄。

	它是目前最完整的手柄，具有动作控制、触摸板，以及在 Edge 变体的情况下，原生背部拨片。
	手柄上的所有按钮都可以在游戏中使用。

	要充分利用所有功能，你可能需要安装 PlayStation Accessories (Windows)。
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Steam Deck 通常通过 Steam 客户端的 Proton 运行《魔兽世界》。

	通过 Steam 玩游戏时，设备应使用至少覆盖标准 Xbox 布局的游戏配置文件。

	手柄+鼠标触控板提供了坚实的基础。

	Steam Deck 不能在《魔兽世界》中原生使用其拨片。
	可以使用模拟或在 Steam Input 设置中使用键盘键来映射拨片。

	游戏内 Steam Deck 预设也可能适合其他掌上电脑，因为控制布局相似。
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	Nintendo Switch Pro 控制器的布局与 Xbox 控制器类似，但按钮标签反转。

	Pro 控制器有四个中央按钮，使其相对于标准 Xbox 控制器略有优势。

	Nintendo Switch 2 Pro 控制器不能在游戏中原生使用其拨片或 C 按钮。
	使用外部软件，例如 Steam 或 reWASD，可以将它们映射到键盘键，允许在游戏中使用。
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Xbox 变体是最常见的手柄，并被《魔兽世界》良好支持。

	Xbox Elite 控制器不能在游戏中原生使用其拨片，但可以使用它们来模拟其他手柄按钮，
	使用 Xbox Accessories 应用 (Windows)。

	使用外部软件，例如 Steam 或 reWASD，可以将拨片映射到键盘键，允许在游戏中使用。

	中央按钮保留给 Xbox Guide，无法在游戏中使用。

	也推荐用于 Steam Input，与其模拟的 Xbox 360 控制器一致。
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00导出|r

选择你要导出的数据。将生成一个字符串，你可以将其粘贴到另一个客户端，或与他人分享。

使用 %s 复制字符串。
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00导入|r

在下面粘贴导出的字符串，然后加载并选择要导入的数据。导入的数据将在适用时覆盖你当前的数据。

使用 %s 从源复制字符串，使用 %s 在下面粘贴字符串。
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00导入|r

导入失败：
]]; -- en:a7555666
L.LINK_COPY = [[
	链接到 %s。

	按 Ctrl+A 选择，Ctrl+C 复制。

	在浏览器中粘贴 (Ctrl+V) 链接。
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	你可以在这个社区中获得支持、讨论玩法、分享想法，并结识志同道合的玩家。

	点击此处加入服务器。
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	这个插件的开发和维护需要大量的时间和精力，
	但 ConsolePort 将始终完全免费。

	成为 Patreon 支持者以解锁你的 Discord 徽章，并支持项目的未来。

	点击此处成为赞助者。
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	捐款将直接重新投入插件的开发和维护。

	任何贡献，无论大小，都将受到高度赞赏。

	点击此处通过 PayPal 捐款。
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s 已绑定到 %s：它点击游戏世界。作为界面上的%s需要单个按钮，因此该功能已关闭。

	要为界面选择按钮，请查看 %s > %s > %s。
]]; -- en:6bd55d64
L.REMOVE_RING_TEXT = [[|cFFFFFF00移除 %s|r
你确定要移除此环吗？]]; -- en:1a461a1a
L.RING_MENU_DESC = [[创建你自己的环形菜单，你可以在其中添加不想牺牲动作栏空间的物品、法术、宏和坐骑。

要使用，请按住选定的快捷键，向你要选择的物品方向倾斜摇杆，然后释放快捷键。

默认环或 |CFF00FF00工具环|r 具有特殊属性，可以帮你使用任务物品或其他交互物品，并且不是静态的。它将根据需要自动添加和移除物品。

如果你想创建一个在输出循环中用到的环，强烈建议使用自定义环而不是工具环。]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00设置快捷键|r

%s 在 %s 中尚未分配快捷键。

按下按钮组合以为此插槽选择一个新的快捷键。

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00设置快捷键|r

按下按钮组合以为 %s 选择一个新的快捷键。

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s（账号默认）';
L['%s (chosen for this character)'] = '%s（此角色已选择）';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s 默认关闭，已被停用。请在设置 > 模块中开启。';
L['%s remaining'] = '剩余 %s';
L['%s will be disabled the next time the interface is reloaded.'] = '%s将在下次重载界面时被禁用。';
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = '用于摄像机的 2D 死区，同时考虑俯仰和偏航运动。';
L['2D deadzone for movement that takes into account X and Y movement together.'] = '用于移动的 2D 死区，同时考虑 X 和 Y 移动。';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = '左侧的动作条承载你的快捷键。其上的每条规则都是一个条件，并用线缆连到右侧的一个动作条。';
L['A button cluster for all modifiers of a single button.'] = '单个按钮所有修饰键的按钮集群。';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = '集群条下方有水平放置的工具栏。';
L['A cluster bar with a toolbar below it.'] = '集群条下方有工具栏。';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = '条件就是宏条件语句，自定义条件可以使用其中任意一个。扫描二维码查看完整列表。';
L['A divider to separate elements.'] = '用于分隔元素的分隔符。';
L['A friendly soft target can be acquired while having an enemy hard target.'] = '在拥有敌对硬目标的同时，可以获取友善软目标。';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = '未绑定任何内容的修饰键组合不会触发任何操作，而不会回退到无修饰键的按钮。';
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = '修饰键会获得专属动作条，不与任何键组合。开启点按锁定时：双击切换到该动作条，直到再次点按。关闭时：点按后按住即可在按住期间使用。';
L['A regular action bar.'] = '常规动作条。';
L['A ring of buttons for pet commands.'] = '用于宠物指令的按钮环。';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = '规则作用于 ConsolePort 在其动作条上显示的按钮。';
L['A texture or atlas with conditional file, size, color and scale.'] = '带有条件文件、大小、颜色和缩放的纹理或图集。';
L['About'] = '关于';
L['Acceleration of cursor per second as it continues to move.'] = '光标在继续移动时每秒的加速度。';
L['Accent Color'] = '强调色';
L['Accept Button'] = '接受按钮';
L['Action'] = '动作';
L['Action Bar'] = '动作条';
L['Action Bar Configuration'] = '动作条配置';
L['Action bar is scaled separately.'] = '动作条单独缩放。';
L['Action Bar Loadout'] = '动作条配置';
L['Action Bar Loadout (Deprecated)'] = '动作条配置（已弃用）';
L['Action Bar Paging'] = '动作条翻页';
L['Action Bar Presets'] = '动作条预设';
L['Action Bar Setup'] = '动作条设置';
L['Action Button'] = '动作按钮';
L['Action Button Group'] = '动作按钮组';
L['Action Page'] = '动作页面';
L['Action Page Condition'] = '动作页面条件';
L['Action Page Response'] = '动作页面响应';
L['Activate targeting components only while their bindings are in use.'] = '仅在相应快捷键被使用时激活目标选择组件。';
L['Active Color'] = '活动颜色';
L['Active Device'] = '活动设备';
L['Add a new element to your loadout.'] = '向你的配置添加新元素。';
L['Add condition'] = '添加条件';
L['Add Key'] = '添加按键';
L['Add Layer'] = '添加层';
L['Add Row'] = '添加行';
L['Add slot range'] = '添加插槽范围';
L['Add the interact binding to the interact tooltip.'] = '在互动提示框中加入互动按键。';
L['Add to %s'] = '添加到 %s';
L['Add, remove or reset a frame from cursor stack.'] = '从光标堆栈添加、删除或重置框架。';
L['Affects both mouse and gamepad.'] = '影响鼠标和手柄。';
L['Aim With Reticle'] = '使用准星瞄准';
L['Alignment'] = '对齐';
L['Alignment of the counter text on buttons.'] = '按钮上计数器文本的对齐方式。';
L['Alignment of the hotkey text on buttons.'] = '按钮上快捷键文本的对齐方式。';
L['Alignment of the macro text on buttons.'] = '按钮上宏文本的对齐方式。';
L['All characters'] = '所有角色';
L['All combines all connected devices into one.'] = '「全部」将所有连接的设备合并为一个。';
L['Allow binding discrete radial stick inputs.'] = '允许绑定离散的径向摇杆输入。';
L['Allow binding multiple combos to the same binding.'] = '允许将多个组合绑定到同一快捷键。';
L['Allow Binding Overlap'] = '允许快捷键重叠';
L['Allow casting on mouseover targets, when enabled in the game options.'] = '在游戏选项中启用后，可对鼠标悬停目标施法。';
L['Allow cursor to interact with and show preference for group loot frames.'] = '允许光标与组队拾取框架交互并优先显示。';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = '允许光标与弹出窗口和静态对话框交互并优先显示。';
L['Allow cursor to interact with the entire interface, not only panels.'] = '允许光标与整个界面交互，而不仅仅是面板。';
L['Allow Radial Bindings'] = '允许径向快捷键';
L['Allows the use of the touchpad to control cursor movement.'] = '允许使用触摸板控制光标移动。';
L['Alphabet to use for dictionary suggestions and word processing.'] = '用于字典建议和文字处理的字母表。';
L['Alt held'] = '按住 Alt';
L['Always keep cursor centered and visible when controlling camera.'] = '控制摄像机时始终保持光标居中并可见。';
L['Always Show'] = '始终显示';
L['Always Show All Buttons'] = '始终显示所有按钮';
L['Always Show Cursor'] = '始终显示光标';
L['Always show nameplate for soft enemy target.'] = '始终为软敌方目标显示姓名板。';
L['Always show nameplate for soft friendly target.'] = '始终为软友方目标显示姓名板。';
L['An action button in a group.'] = '组中的动作按钮。';
L['Analog Movement'] = '模拟移动';
L['Anchor'] = '锚点';
L['Anchor point of parent to pair with.'] = '父级用于配对的锚点。';
L['Anchor point of the counter text on buttons.'] = '按钮上计数器文本的锚点。';
L['Anchor point of the hotkey icon on group buttons.'] = '组按钮上快捷键图标的锚点。';
L['Anchor point of the hotkey text on buttons.'] = '按钮上快捷键文本的锚点。';
L['Anchor point of the macro text on buttons.'] = '按钮上宏文本的锚点。';
L['Anchor point to attach.'] = '用于附加的锚点。';
L['Appearance'] = '外观';
L['Apply default settings to the current category or all settings.'] = '将默认设置应用于当前类别或所有设置。';
L['Arc Allowance'] = '弧度允许';
L['Are you sure you want to delete %s from %s?'] = '你确定要从 %s 删除 %s 吗？';
L['Are you sure you want to overwrite %s with %s?'] = '你确定要用 %s 覆盖 %s 吗？';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = '你确定要重新生成键盘字典吗？你将丢失所有自定义短语。';
L['Are you sure you want to reset all device profiles?'] = '你确定要重置所有设备配置文件吗？';
L['Are you sure you want to reset the keyboard grid layout?'] = '确定要重置键盘网格布局吗？';
L['Are you sure you want to reset the keyboard layout?'] = '你确定要重置键盘布局吗？';
L['Are you sure you want to reset your device profile?'] = '你确定要重置你的设备配置文件吗？';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = '你确定要清除键盘字典吗？它当前包含 %d 个单词。';
L['Area where the interact key can find a suitable target.'] = '互动键可以找到合适目标的区域。';
L['Art'] = '美术';
L['Artifact Power'] = '神器能量';
L['Artwork flavor.'] = '美术风格变体。';
L['Artwork for the interface.'] = '界面美术。';
L['Artwork style.'] = '美术样式。';
L['Assign or clear bindings for this set.'] = '为此集合分配或清除快捷键。';
L['Assist Mode'] = '协助模式';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = '将敌方、友方、瞄准和准星提示框附着到单位的姓名板上（如果有）。';
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = '将互动提示框附着到单位的姓名板上（如果有）。';
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = '自动调整你的摄像机，允许你使用单个摇杆控制移动。';
L['Auto-Sell Gear Level Limit'] = '自动出售装备等级限制';
L['Auto-Sell Junk'] = '自动出售杂物';
L['Auto-set target to match soft target.'] = '自动设置目标以匹配软目标。';
L['Automatic Binding Backups'] = '自动快捷键备份';
L['Automatic Cursor Timeout'] = '自动光标超时';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = '自动将追踪的任务物品和额外法术添加到主工具环。';
L['Automatically backup your bindings when you change them, for import and export.'] = '当你更改快捷键时自动备份它们，用于导入和导出。';
L['Automatically Bind Extra Items'] = '自动绑定额外物品';
L['Automatically Control Cursor Pickups'] = '自动控制光标拾取';
L['Automatically control cursor when picking up items.'] = '拾取物品时自动控制光标。';
L['Automatically disabled if an inactive component is clicked from a macro.'] = '如果通过宏点击了未激活的组件，将自动禁用。';
L['Automatically sell junk when interacting with a merchant.'] = '与商人互动时自动出售杂物。';
L['Axis Interpretation'] = '轴解释';
L['Azerite'] = '艾泽里特';
L['Bag controls on the toolbar.'] = '工具栏上的背包控件。';
L['Bags'] = '背包';
L['Balance'] = '平衡';
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = '基本重定向无法路由宏或模糊的法术。使用目标模式或焦点模式以及 [@focus] 宏来控制行为。';
L['Battery Level'] = '电池电量';
L['Behavior'] = '行为';
L['Bind Cursor Items'] = '绑定光标物品';
L['Binding Catch Timeframe'] = '快捷键捕获时间';
L['Blend Mode'] = '混合模式';
L['Blend mode of the artwork.'] = '美术的混合模式。';
L['Blizzard Bars'] = '暴雪动作条';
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
L['Bluetooth'] = '蓝牙';
L['Border Vertex Color'] = '边框顶点颜色';
L['Bottom Bar Text Format'] = '下方监视条文字格式';
L['Bottom Bar Text Visibility'] = '下方监视条文字显示';
L['Breadth'] = '宽度';
L['Breadth of the divider.'] = '分隔符的宽度。';
L['Button %d'] = '按钮 %d';
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = '当给定条件适用时用于单击的按钮或组合，否则作为常规快捷键操作。';
L['Button Set'] = '按钮集';
L['Button that emulates '] = '模拟以下按键的按钮：';
L['Button that emulates the '] = '模拟以下按键的按钮：';
L['Button to cancel or exit the quick menu.'] = '取消或退出快捷菜单的按钮。';
L['Button to handle cancel actions, such as exiting menus.'] = '处理取消操作（如退出菜单）的按钮。';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = '处理上下文操作（如向工具环添加物品或对战利品弃权）的按钮。';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = '处理上下文操作（如向工具环添加物品）的按钮。';
L['Button to insert suggested word.'] = '用于插入建议单词的按钮。';
L['Button to move the cursor down.'] = '向下移动光标的按钮。';
L['Button to move the cursor left.'] = '向左移动光标的按钮。';
L['Button to move the cursor right.'] = '向右移动光标的按钮。';
L['Button to move the cursor up.'] = '向上移动光标的按钮。';
L['Button to replicate left click. This is the primary interface action.'] = '复制左键单击的按钮。这是主要的界面操作。';
L['Button to replicate right click. This is the secondary interface action.'] = '复制右键单击的按钮。这是次要的界面操作。';
L['Button to select next suggested word.'] = '选择下一个建议单词的按钮。';
L['Button to select previous suggested word.'] = '选择上一个建议单词的按钮。';
L['Button to switch to the next keyboard layer.'] = '切换到下一个键盘层的按钮。';
L['Button to type the selected key.'] = '输入所选按键的按钮。';
L['Button to use for combo hotkey 1.'] = '用于组合快捷键 1 的按钮。';
L['Button to use for combo hotkey 2.'] = '用于组合快捷键 2 的按钮。';
L['Button to use for combo hotkey 3.'] = '用于组合快捷键 3 的按钮。';
L['Button to use for combo hotkey 4.'] = '用于组合快捷键 4 的按钮。';
L['Button to use for combo hotkey 5.'] = '用于组合快捷键 5 的按钮。';
L['Button to use for combo hotkey 6.'] = '用于组合快捷键 6 的按钮。';
L['Button to use for combo hotkey 7.'] = '用于组合快捷键 7 的按钮。';
L['Button to use for combo hotkey 8.'] = '用于组合快捷键 8 的按钮。';
L['Button to use to erase characters.'] = '用于擦除字符的按钮。';
L['Button to use to move the cursor leftwards.'] = '用于向左移动光标的按钮。';
L['Button to use to move the cursor rightwards.'] = '用于向右移动光标的按钮。';
L['Button to use to trigger the enter command.'] = '用于触发回车命令的按钮。';
L['Button to use to trigger the escape command.'] = '用于触发 Esc 命令的按钮。';
L['Button to use to trigger the space command.'] = '用于触发空格命令的按钮。';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = '用于关闭环形菜单而不使用任何内容的按键。游戏菜单键同样会关闭环形菜单。';
L['Button used to confirm a selected item from a ring.'] = '用于确认从环中选择的物品的按钮。';
L['Button used to remove a selected item from an editable ring.'] = '用于从可编辑环中删除选定物品的按钮。';
L['Button |cFF00FFFF%s|r'] = '按钮 |cFF00FFFF%s|r';
L['Buttons'] = '按钮';
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = '模拟修饰键的按钮在时间范围内按下并释放时，将触发快捷键。';
L['Buttons in the cluster bar.'] = '集群条中的按钮。';
L['Buttons in the group.'] = '组中的按钮。';
L['By default, shows modifiers on mouseover and on cooldown.'] = '默认情况下，在鼠标悬停和冷却时显示修饰键。';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = '手中的线缆：%s。把它放到一个动作条上即可插入。';
L['Camera 2D Deadzone'] = '摄像机 2D 死区';
L['Camera Look'] = '摄像机查看';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = '摄像机查看是基于当前模拟输入的临时摄像机转动。';
L['Camera Pitch Axis'] = '摄像机俯仰轴';
L['Camera Pitch Speed'] = '摄像机俯仰速度';
L['Camera Pitch-Only Deadzone'] = '摄像机仅俯仰死区';
L['Camera speed for pitch - moving up/down.'] = '用于俯仰的摄像机速度 — 上/下移动。';
L['Camera speed for yaw - turning left/right.'] = '用于偏航的摄像机速度 — 左/右转动。';
L['Camera Yaw Axis'] = '摄像机偏航轴';
L['Camera Yaw Speed'] = '摄像机偏航速度';
L['Camera Yaw-Only Deadzone'] = '摄像机仅偏航死区';
L['Cancel Button'] = '取消按钮';
L['Cannot open configuration menu in combat.'] = '战斗中无法打开配置菜单。';
L['Cannot swap bags in combat.'] = '战斗中无法更换背包。';
L['Casting Bar'] = '施法栏';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = '在没有可协助目标时施放此法术，将打开目标环以选择目标。';
L['Center Gap'] = '中心间隙';
L['Center gap, as fraction of overall crosshair size.'] = '中心间隙，占整个准星大小的比例。';
L['Change before touchpad moves the cursor.'] = '触摸板移动光标前的阈值。';
L['Change bluetooth state for active device.'] = '更改活动设备的蓝牙状态。';
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = '更改团队光标获取目标的方式。重定向和焦点模式将重新路由适当的法术而不改变你的目标。';
L['Change or print a value from the active device configuration.'] = '从活动设备配置中更改或打印值。';
L['Character Specific'] = '角色特定';
L['Charging'] = '充电中';
L['Choose'] = '选择';
L['Choose a negative value to invert the axis.'] = '选择负值以反转轴。';
L['Choose what the bottom or only watch bar text displays.'] = '选择下方或唯一的监视条文字显示的内容。';
L['Choose what the top watch bar text displays.'] = '选择上方监视条文字显示的内容。';
L['Choose when to show text on the bottom or only watch bar.'] = '选择何时在下方或唯一的监视条上显示文字。';
L['Choose when to show text on the top watch bar.'] = '选择何时在上方监视条上显示文字。';
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = '选择此角色或所有角色是使用各自的配置和动作条设置，还是使用共享的设置。按键绑定和动作条内容仍按角色保存。';
L['Class Bar'] = '职业栏';
L['Class Colored Health'] = '职业颜色生命值';
L['Clear all items from this set.'] = '清除此集合中的所有物品。';
L['Clear Binding'] = '清除快捷键';
L['Clear configured gamepad bindings and reload interface.'] = '清除配置的手柄快捷键并重新加载界面。';
L['Clear Focus Deadzone'] = '清除焦点死区';
L['Clear Focus Mode'] = '清除焦点模式';
L['Clear Focus Time'] = '清除焦点时间';
L['Clear Slot'] = '清除插槽';
L['Clear slot or binding'] = '清除插槽或快捷键';
L['Click here to reset your device profile.'] = '点击此处重置你的设备配置文件。';
L['Click on Down'] = '按下时点击';
L['Click Override Button'] = '点击覆盖按钮';
L['Click Override Condition'] = '点击覆盖条件';
L['Click to close.'] = '点击关闭。';
L['Click to equip this bag in the slot.'] = '点击将此背包装备到该栏位。';
L['Click to open.'] = '点击打开。';
L['Cluster Action Bar'] = '集群动作条';
L['Cluster Handle'] = '集群手柄';
L['Cluster Modifier Toggle'] = '集群修饰键切换';
L['Clusters'] = '集群';
L['Color'] = '颜色';
L['Color accent of radial menu items.'] = '径向菜单项的颜色强调。';
L['Color and opacity of the empty portion of the watch bars.'] = '监视条空白部分的颜色和不透明度。';
L['Color of a partially selected slice.'] = '部分选中的扇区的颜色。';
L['Color of the active slice.'] = '活动扇区的颜色。';
L['Color of the cooldown swipe effect on buttons.'] = '按钮上冷却扫掠效果的颜色。';
L['Color of the counter text on buttons.'] = '按钮上计数器文本的颜色。';
L['Color of the divider.'] = '分隔符的颜色。';
L['Color of the hotkey text on buttons.'] = '按钮上快捷键文本的颜色。';
L['Color of the macro text on buttons.'] = '按钮上宏文本的颜色。';
L['Color of the main XP bar.'] = '主经验条的颜色。';
L['Color of the mana indicator on buttons.'] = '按钮上法力指示器的颜色。';
L['Color of the range indicator on buttons.'] = '按钮上距离指示器的颜色。';
L['Color of the reticle and the aim indicator.'] = '准心和瞄准指示器的颜色。';
L['Color of the sticky selection slice.'] = '粘性选择扇区的颜色。';
L['Color of the vertices on the border of buttons.'] = '按钮边框顶点的颜色。';
L['Color the health bars in the target ring by class.'] = '按职业为目标环中的生命条着色。';
L['Color tint for combo hotkey 1.'] = '组合快捷键 1 的颜色色调。';
L['Color tint for combo hotkey 2.'] = '组合快捷键 2 的颜色色调。';
L['Color tint for combo hotkey 3.'] = '组合快捷键 3 的颜色色调。';
L['Color tint for combo hotkey 4.'] = '组合快捷键 4 的颜色色调。';
L['Color tint for combo hotkey 5.'] = '组合快捷键 5 的颜色色调。';
L['Color tint for combo hotkey 6.'] = '组合快捷键 6 的颜色色调。';
L['Color tint for combo hotkey 7.'] = '组合快捷键 7 的颜色色调。';
L['Color tint for combo hotkey 8.'] = '组合快捷键 8 的颜色色调。';
L['Colors are written as AARRGGBB in hexadecimal.'] = '颜色以十六进制 AARRGGBB 格式书写。';
L['Combat bar'] = '战斗动作条';
L['Combination to show, written with the same shorthand as a modifier driver.'] = '要显示的组合，使用与修饰键驱动相同的简写形式。';
L['Combine with '] = '结合 ';
L['Combine with use on demand for full cursor control.'] = '结合「按需使用」以获得完整的光标控制。';
L['Combined Input Overlap Time'] = '组合输入重叠时间';
L['Combo Button 1'] = '组合按钮 1';
L['Combo Button 2'] = '组合按钮 2';
L['Combo Button 3'] = '组合按钮 3';
L['Combo Button 4'] = '组合按钮 4';
L['Combo Button 5'] = '组合按钮 5';
L['Combo Button 6'] = '组合按钮 6';
L['Combo Button 7'] = '组合按钮 7';
L['Combo Button 8'] = '组合按钮 8';
L['Combo Color 1'] = '组合颜色 1';
L['Combo Color 2'] = '组合颜色 2';
L['Combo Color 3'] = '组合颜色 3';
L['Combo Color 4'] = '组合颜色 4';
L['Combo Color 5'] = '组合颜色 5';
L['Combo Color 6'] = '组合颜色 6';
L['Combo Color 7'] = '组合颜色 7';
L['Combo Color 8'] = '组合颜色 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = '以逗号分隔的容器框体列表，用于扫描单位框体和动作按钮。';
L['Command Modifier'] = '命令修饰键';
L['Command the key runs instead of typing text.'] = '按键执行的命令，用于代替输入文本。';
L['Common'] = '常用';
L['Configure the casting bar.'] = '配置施法栏。';
L['Configure the class related bar.'] = '配置职业相关条。';
L['Connect your controller.'] = '连接你的控制器。';
L['Connected device(s):'] = '已连接的设备：';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = '容器名称从全局环境中解析。无效条目会被忽略；如果没有条目可解析，则使用 UIParent。';
L['Context Button'] = '上下文按钮';
L['Controls the cutoff range where an interactable target or object can be found.'] = '控制可以找到可交互目标或对象的截止范围。';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = '控制你的角色何时开始奔跑。表示为你总移动摇杆半径的一部分。';
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = '控制你的角色在战斗中何时从横移过渡到面向你的移动摇杆方向。以度数表示，从直视前方开始。';
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = '控制你的角色在空中时何时从横移过渡到面向你的移动摇杆方向。以度数表示，从直视前方开始。';
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = '控制你的角色何时从横移过渡到面向你的移动摇杆方向。以度数表示，从直视前方开始。';
L['Copy'] = '复制';
L['Copy %s from %s:'] = '从 %s 复制 %s：';
L['Copy this element to a new name.'] = '将此元素复制为新名称。';
L['Correlation between stick position and pie selection.'] = '摇杆位置与饼形选择之间的相关性。';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = '无法识别动作插槽 %d 中的宏，它将不会被导出。';
L['Create Binding Preset'] = '创建快捷键预设';
L['Critical'] = '严重';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = '紧急、低、中、高、有线/充电中或未知/已断开连接。';
L['Crossbar: Minimal'] = '十字栏：精简';
L['Crossbar: Triggers'] = '十字栏：扳机';
L['Crossbar: Triple'] = '十字栏：三重';
L['Crosshair'] = '准星';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = '十字线：围绕中心空隙的四条线。准心：一个小圆点。';
L['Ctrl held'] = '按住 Ctrl';
L['Current/Max'] = '当前/最大';
L['Cursor Acceleration'] = '光标加速度';
L['Cursor acceleration for touchpad control.'] = '触摸板控制的光标加速度。';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = '光标按需出现，而不是响应面板出现。';
L['Cursor hides when you start moving, if free of obstacles.'] = '当你开始移动时，如果没有障碍物，光标会隐藏。';
L['Cursor Max Speed'] = '光标最大速度';
L['Cursor Move Threshold'] = '光标移动阈值';
L['Cursor Speed'] = '光标速度';
L['Cursor speed for touchpad control.'] = '触摸板控制的光标速度。';
L['Cursor Start Speed'] = '光标起始速度';
L['Custom %d-%d'] = '自定义 %d-%d';
L['Custom color to use for the touchpad LED.'] = '用于触摸板 LED 的自定义颜色。';
L['Custom condition'] = '自定义条件';
L['Cyan'] = '青色';
L['Deadzone for simple point-to-select rings.'] = '用于简单点选环的死区。';
L['Deadzone to clear focus after intercepting stick input.'] = '在截获摇杆输入后清除焦点的死区。';
L['Decrease'] = '减少';
L['Decrease lightness'] = '减少亮度';
L['Decrease opacity'] = '减少不透明度';
L['Default Action'] = '默认动作';
L['Default to '] = '默认为 ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = '脱离战斗后重新激活界面光标的延迟，以秒为单位。';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = '摄像机控制空闲时开始调整角度的延迟，以秒为单位。';
L['Delay is doubled if you are dead.'] = '如果你死亡，延迟会加倍。';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = '按住方向时移动重复之前的延迟，以秒为单位。';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = '按住方向时第一次移动重复之前的延迟，以秒为单位。';
L['Delete Key'] = '删除按键';
L['Delete Layer'] = '删除层';
L['Delete layer %s?'] = '删除层 %s？';
L['Delete Row'] = '删除行';
L['Delete the row holding the selected key?'] = '删除包含所选按键的行？';
L['Delete the selected key?'] = '删除所选按键？';
L['Delete this element.'] = '删除此元素。';
L['Depth'] = '深度';
L['Depth of the divider.'] = '分隔符的深度。';
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = '降序为标准写法：M2M1 表示同时按住 Ctrl 和 Shift 修饰键。其他顺序仅在启用修饰键顺序时才是独立的层，而同一修饰键按两次（如 M1M1）则是它的双击动作条。';
L['Designed for the directional pad followed by face buttons.'] = '为方向键加上正面按钮而设计。';
L['Designed for the directional pad without a modifier.'] = '为不带修饰键的方向键而设计。';
L['Detected %d out of 8 possible sensors.'] = '在 8 个可能的传感器中检测到 %d 个。';
L['Detected %d valid button(s).'] = '检测到 %d 个有效按钮。';
L['Device Information'] = '设备信息';
L['Device Mappings'] = '设备映射';
L['Device Profiles'] = '设备配置文件';
L['Device Selection'] = '设备选择';
L['Device Settings'] = '设备设置';
L['Diamond Grid'] = '钻石网格';
L['Dictionary Match Alphabet'] = '字典匹配字母表';
L['Dictionary Match Pattern'] = '字典匹配模式';
L['Direction'] = '方向';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = '弹出按钮的方向，例如门户、毒药和宠物工具。';
L['Direction of the button cluster.'] = '按钮集群的方向。';
L['Disable Drag and Drop'] = '禁用拖放';
L['Disable dragging and dropping abilities on action bars.'] = '禁用在动作条上拖放能力。';
L['Disable free-roaming mouse cursor when you jump.'] = '跳跃时禁用自由漫游鼠标光标。';
L['Disable free-roaming mouse cursor when you use your sticks.'] = '使用摇杆时禁用自由漫游鼠标光标。';
L['Disable Hotkey Rendering'] = '禁用快捷键渲染';
L['Disable if your mouse cursor is invisible.'] = '如果鼠标光标不可见，请禁用。';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = '禁用重复光标移动 — 每次点击只会移动光标一次。';
L['Disable Repeated Movement'] = '禁用重复移动';
L['Disable to use discrete legacy movement controls.'] = '禁用以使用离散的旧版移动控制。';
L['Disable Wrapping'] = '禁用环绕';
L['Disables customization to hotkeys on regular action bars.'] = '禁用常规动作条上的快捷键自定义。';
L['Disabling this may cause worse performance with many panels open.'] = '禁用此功能可能导致打开许多面板时性能下降。';
L['Disconnected'] = '已断开连接';
L['Discord'] = 'Discord';
L['Disenchant'] = '分解';
L['Display icon next to the power level for the current active gamepad.'] = '为当前活动手柄的电量旁边显示图标。';
L['Display power level for the current active gamepad.'] = '显示当前活动手柄的电量。';
L['Display power level status text for the current active gamepad.'] = '显示当前活动手柄的电量状态文本。';
L['Display the action bar grid when picking up a spell on the cursor.'] = '在光标上拾取法术时显示动作条网格。';
L['Displays a briefing for newly acquired abilities.'] = '显示新获得能力的简介。';
L['Divider'] = '分隔符';
L['Do you want to load settings for %s?'] = '你要为 %s 加载设置吗？';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = '不影响实际与目标互动的能力，该能力可能具有不同的范围。';
L['Donate via PayPal'] = '通过 PayPal 捐款';
L['Dot Size'] = '圆点大小';
L['Double Tap Modifier'] = '双击修饰键';
L['Double Tap Timeframe'] = '双击时间范围';
L['Doubled Bar'] = '双击动作条';
L['Drag the cable to another bar, or left click to pick it up.'] = '将线缆拖到另一个动作条，或左键点击将其拿起。';
L['Drag the name to change the order. The first rule that applies wins.'] = '拖动名称以更改顺序。第一条生效的规则优先。';
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = '显示在按键上以代替其文本。可为纯文本，或材质、图集转义序列。lua 按键的标签以其名称保存。';
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = '在准心周围绘制一个随每次自动攻击填充的圆环。双持时按手分开。目标超出挥击距离时变暗。';
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = '按住目标按键时，从你的角色出发沿相机摇杆的方向在地面上绘制一个箭头。';
L['%s Button %d'] = '%s 按钮 %d';
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = '同时使用手柄和鼠标后切换到其中一个或另一个之前的持续时间，以毫秒为单位。';
L['Dynamic Pitch'] = '动态俯仰';
L['Dynamic will use the button set that does not conflict with your '] = '「动态」将使用不与你的 ';
L['E.g. '] = '例如 ';
L['Edit Binding'] = '编辑快捷键';
L['Edit Mode'] = '编辑模式';
L['Edit Slot'] = '编辑插槽';
L['Every layer needs at least one key.'] = '每个层至少需要一个按键。';
L['Export action bar paging'] = '导出动作条翻页';
L['Filled by the game'] = '由游戏填充';
L['First slot of the new target. It covers %d slots from there.'] = '新目标的第一个插槽。从该处起覆盖 %d 个插槽。';
L['Flying'] = '飞行中';
L['Friendly target'] = '友方目标';
L['Gamepad Bar %d'] = '手柄动作条 %d';
L['Gamepad Bars'] = '手柄动作条';
L['Gamepad Extra Bars'] = '手柄额外动作条';
L['Gap'] = '间隔';
L['Grid Position'] = '网格位置';
L['Gyro Scale'] = '陀螺仪比例';
L['Has bindings'] = '有快捷键';
L['Height of the key in rows.'] = '按键高度（以行为单位）。';
L['Help'] = '帮助';
L['Hostile target'] = '敌对目标';
L['How far the gyro pointer travels for a given tilt.'] = '给定倾斜角度时陀螺仪指针移动的距离。';
L['In a group'] = '在队伍中';
L['In combat'] = '战斗中';
L['Include the current action bar paging in the preset data.'] = '在预设数据中包含当前的动作条翻页。';
L['Indoors'] = '室内';
L['Key'] = '按键';
L['Key %s failed: %s'] = '按键 %s 失败：%s';
L['Key %s has nothing to pick from right now.'] = '按键 %s 当前没有可选项。';
L['Keyboard Bars'] = '键盘动作条';
L['Keyboard Grid Layout'] = '键盘网格布局';
L['Keyboard grid layout has been updated.'] = '键盘网格布局已更新。';
L['Keyboard Labels'] = '键盘标签';
L['Keyboard Layout'] = '键盘布局';
L['Keyboard Radial Layout'] = '键盘环形布局';
L['Label'] = '标签';
L['Layer'] = '层';
L['Layer: %s'] = '层：%s';
L['Layers'] = '层';
L['Macro condition, without brackets. Example: combat,harm'] = '宏条件，不带方括号。示例：combat,harm';
L['Modifier States'] = '修饰键状态';
L['Mounted'] = '骑乘中';
L['Name of the layer, shown on keys that switch to it.'] = '层的名称，显示在切换到该层的按键上。';
L['Next Layer'] = '下一层';
L['Out of combat'] = '脱离战斗';
L['Outdoors'] = '室外';
L['Override bar'] = '覆盖动作条';
L['Page of %s'] = '%s 的页面';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = '在动作条的空插孔上选择一个条件，然后点击要插入的动作条。拖动线缆可移动它，拖动规则名称可更改顺序，右键点击插孔可移除规则。';
L['Pick when this bar shows another bar, then pick that bar.'] = '选择此动作条何时显示另一个动作条，然后选择那个动作条。';
L['Pointer'] = '指针';
L['Possess bar'] = '控制动作条';
L['Quick Bar %d'] = '快捷动作条 %d';
L['Quick Bars'] = '快捷动作条';
L['Radial'] = '环形';
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = '环形使用摇杆和面板按键输入。网格是经典键盘：方向键或左摇杆在按键间移动，从顶行向上可到达单词建议，光标、鼠标或陀螺仪可以指向并点击。';
L['Remove %s and every rule that pages to it?'] = '移除 %s 以及所有翻页到它的规则？';
L['Remove every paging rule of %s?'] = '移除 %s 的所有翻页规则？';
L['Remove the rule %s from %s?'] = '将规则 %s 从 %s 移除？';
L['Reset'] = '重置';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = '将动作条翻页重置为默认值？你创建的所有翻页规则都会被移除。';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = '将键盘重置为默认布局。保存前不会写入任何内容。';
L['Reset the keyboard to the default layout?'] = '将键盘重置为默认布局？';
L['Restore Default'] = '恢复默认';
L['Right click to remove the rule.'] = '右键点击以移除规则。';
L['Save the layouts and close the editor.'] = '保存布局并关闭编辑器。';
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = '网格键盘的屏幕位置。拖动键盘框架的边框即可移动。';
L['Select a free bar to give it bindings and paging rules.'] = '选择一个空闲的动作条，为其设置快捷键和翻页规则。';
L['Several bars page to this bar. Bindings are set on those bars.'] = '有多个动作条翻页到此动作条。快捷键在那些动作条上设置。';
L['Shift held'] = '按住 Shift';
L['Slots %s'] = '插槽 %s';
L['Set %d'] = '组 %d';
L['Slots %s, set %d'] = '插槽 %s，组 %d';
L['Stance/Form %d'] = '姿态/形态 %d';
L['Stances and Forms'] = '姿态和形态';
L['Stealth bar'] = '潜行动作条';
L['Stealthed'] = '潜行中';
L['Sticks'] = '摇杆';
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = '摇杆：每个摇杆在网格上移动各自的指针，松开时吸附到最近的按键。陀螺仪：倾斜指向按键。';
L['Swimming'] = '游泳中';
L['Temporary shapeshift'] = '临时变形';
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = '按键输入的文本。将 lua 代码块写为 <Name: code>，即可从其返回的列表中选择。标签只改变按键的外观，不改变输入内容。';
L['The game blocked that input here. Your text was kept.'] = '游戏在此处阻止了该输入。你的文本已保留。';
L['Type Key'] = '输入按键';
L['What the binding does when no hotkey prompt is selected.'] = '未选择任何热键提示时该绑定的行为。';
L['empty'] = '空';
L['Emulate '] = '模拟 ';
L['Emulate P1 '] = '模拟 P1 ';
L['Emulate P2 '] = '模拟 P2 ';
L['Emulate P3 '] = '模拟 P3 ';
L['Emulate P4 '] = '模拟 P4 ';
L['Enable'] = '启用';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = '为集群启用所有修饰键状态，包括未映射的修饰键。';
L['Enable Animation'] = '启用动画';
L['Enable casting bar ownership.'] = '启用施法栏所有权。';
L['Enable class bar ownership.'] = '启用职业栏所有权。';
L['Enable Cooldown Numbers'] = '启用冷却数字';
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = '启用自定义鼠标处理，在使用左右鼠标按钮模拟时自动化光标切换和超时。';
L['Enable Group Loot'] = '启用组队拾取';
L['Enable Interact Key'] = '开启交互按键';
L['Enable interact key to interact with objects and creatures in the game world.'] = '启用互动键以与游戏世界中的对象和生物互动。';
L['Enable Lazy Loading'] = '启用延迟加载';
L['Enable Mouse Handling'] = '启用鼠标处理';
L['Enable Player Interact'] = '启用玩家互动';
L['Enable Popups'] = '启用弹出窗口';
L['Enable separate strafe angle threshold for when your character is in the air.'] = '为你的角色在空中时启用单独的横移角度阈值。';
L['Enable Sound'] = '开启声效';
L['Enable Strafe Angle (Jump)'] = '启用横移角度 (跳跃)';
L['Enable Tint'] = '启用色调';
L['Enable touch tap to press touchpad buttons.'] = '启用触摸点击以按下触摸板按钮。';
L['Enable Touchpad Cursor'] = '启用触摸板光标';
L['Enable Vehicle'] = '启用载具';
L['Enable Watch Bars'] = '启用监视条';
L['Enemy Soft Targeting'] = '敌方软目标选择';
L['Enter'] = 'Enter';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = '当你的角色低于此等级时，质量差的可装备物品将不会被出售。';
L['Erase'] = '擦除';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = '一个布局中包含所有元素类型，用于测试。';
L['Exit the vehicle you are currently controlling.'] = '退出你当前控制的载具。';
L['Exit Vehicle'] = '离开载具';
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = '显式仅通过使用目标选择快捷键匹配硬锁定的目标，而隐式匹配你攻击的目标。';
L['Export'] = '导出';
L['Export %s to a string:'] = '将 %s 导出为字符串：';
L['Export action page logic'] = '导出动作页面逻辑';
L['Export All'] = '全部导出';
L['Export all your custom presets to a string that can be shared with others.'] = '将你所有的自定义预设导出为可与他人共享的字符串。';
L['Export current options'] = '导出当前选项';
L['Export serialized settings for sharing or backup.'] = '导出序列化设置以共享或备份。';
L['Export this preset to a string that can be shared with others.'] = '将此预设导出为可与他人共享的字符串。';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = '以毫秒表示。按下任何修饰键和按钮的组合将取消效果。';
L['Fade Buttons'] = '淡出按钮';
L['Fade out the pet ring when not moused over.'] = '未鼠标悬停时淡出宠物环。';
L['Fade out the watch bars when not mousing over the toolbar.'] = '未鼠标悬停工具栏时淡出监视条。';
L['Fade Watch Bars'] = '淡出监视条';
L['Features'] = '功能';
L['File'] = '文件';
L['Filter Condition'] = '过滤条件';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = '用于查找团队光标框架的过滤条件，作为 Lua 中的布尔表达式。';
L['Flavor'] = '风格';
L['Flyout Direction'] = '弹出方向';
L['FOAS Adjust Delay'] = 'FOAS 调整延迟';
L['FOAS Adjust Ease In'] = 'FOAS 调整淡入';
L['Follow Layer'] = '跟随层';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = '字体标志';
L['Font flags of the counter text on buttons.'] = '按钮上计数器文本的字体标志。';
L['Font flags of the hotkey text on buttons.'] = '按钮上快捷键文本的字体标志。';
L['Font flags of the macro text on buttons.'] = '按钮上宏文本的字体标志。';
L['Font Size'] = '字体大小';
L['Font size of the counter text on buttons.'] = '按钮上计数器文本的字体大小。';
L['Font size of the hotkey text on buttons.'] = '按钮上快捷键文本的字体大小。';
L['Font size of the macro text on buttons.'] = '按钮上宏文本的字体大小。';
L['Font size of the ring slice buttons.'] = '环切片按钮的字体大小。';
L['for this character only'] = '仅此角色';
L['Force Hard Target'] = '强制硬目标';
L['Form %d'] = '形态 %d';
L['Format'] = '格式';
L['Frame level of the element.'] = '元素的框架级别。';
L['Frame Level Offset'] = '框架级别偏移';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = '快捷键提示相对于单位框架的框架级别偏移。';
L['Frame Scan Containers'] = '框体扫描容器';
L['Frame strata of the element.'] = '元素的框架层级。';
L['Free Cursor Timein'] = '自由光标进入时间';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = '使用时释放你的鼠标光标，如果光标当前居中固定或隐藏。';
L['Friend Soft Targeting'] = '友方软目标选择';
L['Friendly Players Only'] = '仅友方玩家';
L['Full State Modifier'] = '全状态修饰键';
L['Gallery'] = '画廊';
L['Game Menu'] = '游戏菜单';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = '切换到姿态或形态动作条的手柄动作条，与键盘的主动作条行为相同。';
L['Global color of the tint effect on the toolbar and dividers.'] = '工具栏和分隔符上色调效果的全局颜色。';
L['Global Scale'] = '全局缩放';
L['Global Visibility'] = '全局可见性';
L['Glyph'] = '字形';
L['Green'] = '绿色';
L['Grid'] = '网格';
L['Ground Targeting Cursor'] = '地面目标光标';
L['Ground targeting means anything you place on the ground.'] = '地面目标指你放置在地面上的任何东西。';
L['Ground Tilt'] = '地面倾斜';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = '地面目标法术使用自由光标，而不是固定在中心的准心。';
L['Group buttons by modifier in a diamond layout.'] = '按修饰键以钻石布局对按钮分组。';
L['Group buttons by modifier in a grid layout.'] = '按修饰键以网格布局对按钮分组。';
L['Group buttons for left and right triggers, with modifier swapping.'] = '为左右扳机分组按钮，带修饰键切换。';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = '在单个十字栏布局中分组按钮，带修饰键切换。';
L['Group buttons in three layouts, with modifier swapping.'] = '在三个布局中分组按钮，带修饰键切换。';
L['Groups'] = '分组';
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = '将按钮组合分组到圆形集群中，当使用修饰键时，集群在不同动作之间切换。';
L['Guide'] = '指南';
L['Height'] = '高度';
L['Height of the artwork.'] = '美术的高度。';
L['Height of the cluster bar.'] = '集群条的高度。';
L['Height of the crosshair, in scaled pixel units.'] = '准星的高度，以缩放像素单位表示。';
L['Height of the group.'] = '组的高度。';
L['Hidden'] = '隐藏';
L['Hide'] = '隐藏';
L['Hide Action Bar 2'] = '隐藏动作条 2';
L['Hide Action Bar 3'] = '隐藏动作条 3';
L['Hide Action Bar 4'] = '隐藏动作条 4';
L['Hide Action Bar 5'] = '隐藏动作条 5';
L['Hide Action Bar 6'] = '隐藏动作条 6';
L['Hide Action Bar 7'] = '隐藏动作条 7';
L['Hide Action Bar 8'] = '隐藏动作条 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 2，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 3，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 4，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 5，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 6，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 7，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = '隐藏暴雪的动作条 8，而不是将其留在屏幕上与手柄动作条并排显示。';
L['Hide Cursor on Jump'] = '跳跃时隐藏光标';
L['Hide Cursor On Movement'] = '移动时隐藏光标';
L['Hide Cursor on Stick Input'] = '摇杆输入时隐藏光标';
L['Hide Flyout Buttons'] = '隐藏弹出按钮';
L['Hide Macro Text'] = '隐藏宏文本';
L['Hide the class bar.'] = '隐藏职业栏。';
L['Hide the macro text on buttons.'] = '隐藏按钮上的宏文本。';
L['High'] = '高';
L['Higher is slower.'] = '值越高越慢。';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = '较高的值显示在较低值之上。有效范围 0-10000。';
L['Highlight Color'] = '高亮颜色';
L['Hold a ring binding without moving the stick to open the ring editor.'] = '按住环的绑定且不移动摇杆，即可打开环编辑器。';
L['Hold to Edit'] = '按住编辑';
L['Honor'] = '荣誉';
L['Horizontal Offset'] = '水平偏移';
L['Horizontal offset from anchor point.'] = '锚点的水平偏移。';
L['Horizontal offset of the counter text on buttons.'] = '按钮上计数器文本的水平偏移。';
L['Horizontal offset of the hotkey icon on group buttons.'] = '组按钮上快捷键图标的水平偏移。';
L['Horizontal offset of the hotkey prompt position, in pixels.'] = '快捷键提示位置的水平偏移，以像素为单位。';
L['Horizontal offset of the hotkey text on buttons.'] = '按钮上快捷键文本的水平偏移。';
L['Horizontal offset of the macro text on buttons.'] = '按钮上宏文本的水平偏移。';
L['Horizontal Padding'] = '水平内边距';
L['Hotkey Anchor'] = '快捷键锚点';
L['Hotkey Offset X'] = '快捷键 X 偏移';
L['Hotkey Offset Y'] = '快捷键 Y 偏移';
L['Hotkey prompts appear on applicable name plates.'] = '快捷键提示出现在适用的姓名板上。';
L['Hotkey prompts linger on unit frames after targeting.'] = '目标选择后快捷键提示停留在单位框架上。';
L['Hotkey Relative Anchor'] = '快捷键相对锚点';
L['Hotkey Size'] = '快捷键大小';
L['Hotkeys activate their target immediately.'] = '快捷键立即激活其目标。';
L['Hotkeys always target the same unit.'] = '快捷键始终瞄准同一单位。';
L['Hotkeys control your focus target instead of your current target.'] = '快捷键控制你的焦点目标而不是当前目标。';
L['Hotkeys use '] = '快捷键使用 ';
L['Hover'] = '悬停';
L['Hover - Default'] = '悬停 - 默认';
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = '按住目标按钮时，相机摇杆需要推多远才开始选取目标而不是移动相机。';
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = '相机摇杆需要从最远推杆位置回拉多远才会释放选取，以便下一次推杆重新选择。';
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = '瞄准指示器下方地面的绘制扁平程度。数值越低，越匹配更贴近地面的相机。';
L['How long the cursor should take to transition from one node to another.'] = '光标从一个节点过渡到另一个节点所需的时间。';
L['How to clear focus after intercepting stick input.'] = '如何在截获摇杆输入后清除焦点。';
L['Import'] = '导入';
L['Import serialized preset(s) from an external source.'] = '从外部源导入序列化预设。';
L['Import serialized preset(s):'] = '导入序列化预设：';
L['Import serialized settings from an external source.'] = '从外部源导入序列化设置。';
L['In Combat'] = '战斗中';
L['Inactive Opacity'] = '非活动不透明度';
L['Include the current action page logic in the preset data.'] = '在预设数据中包含当前动作页面逻辑。';
L['Include the current options from the %s tab in the preset data.'] = '在预设数据中包含 %s 选项卡的当前选项。';
L['Increase'] = '增加';
L['Increase lightness'] = '增加亮度';
L['Increase opacity'] = '增加不透明度';
L['Insert'] = '插入';
L['Insert Suggestion'] = '插入建议';
L['Intensity'] = '强度';
L['Intensity of the gradient.'] = '渐变的强度。';
L['Interact Tooltip Binding Hint'] = '互动提示框按键提示';
L['Interact Tooltip on Name Plate'] = '姓名板上的互动提示框';
L['Interact Tooltip Without Background'] = '无背景互动提示框';
L['Interface Cursor'] = '界面光标';
L['Interference'] = '干扰';
L['Invert Pitch'] = '反转俯仰';
L['Invert the camera pitch axis - moving up/down.'] = '反转镜头俯仰轴 - 上下移动。';
L['Invert the camera yaw axis - turning left/right.'] = '反转镜头偏航轴 - 左右转动。';
L['Invert Yaw'] = '反转偏航';
L['Inverted'] = '反转';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = '为界面光标提供物品、法术和单位菜单，以及可选的游戏菜单替代。';
L['Join Discord'] = '加入 Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = '只要单位存在就一直显示提示框，不淡出。';
L['Keep Tooltip Shown'] = '保持显示提示框';
L['Keeps your character centered to reduce motion sickness.'] = '保持你的角色居中以减少晕动症。';
L['Key %d'] = '键 %d';
L['Keyboard'] = '键盘';
L['Keyboard button to emulate the back button.'] = '用于模拟返回按钮的键盘按键。';
L['Keyboard button to emulate the forward button.'] = '用于模拟前进按钮的键盘按键。';
L['Keyboard button to emulate the pad 5 button.'] = '用于模拟 Pad 5 按钮的键盘按键。';
L['Keyboard button to emulate the pad 6 button.'] = '用于模拟 Pad 6 按钮的键盘按键。';
L['Keyboard button to emulate the paddle 1 button.'] = '用于模拟拨片 1 按钮的键盘按键。';
L['Keyboard button to emulate the paddle 2 button.'] = '用于模拟拨片 2 按钮的键盘按键。';
L['Keyboard button to emulate the paddle 3 button.'] = '用于模拟拨片 3 按钮的键盘按键。';
L['Keyboard button to emulate the paddle 4 button.'] = '用于模拟拨片 4 按钮的键盘按键。';
L['Keyboard button to emulate the social button.'] = '用于模拟社交按钮的键盘按键。';
L['Keyboard button to emulate the system button.'] = '用于模拟系统按钮的键盘按键。';
L['Keyboard Layout Editor'] = '键盘布局编辑器';
L['Larger value for easier taps.'] = '较大的值便于点击。';
L['Layout'] = '布局';
L['Lazy loading has been disabled to activate the raid cursor.'] = '延迟加载已禁用，以激活团队光标。';
L['Lazy loading has been disabled to activate the target ring.'] = '延迟加载已禁用，以激活目标环。';
L['Lazy loading has been disabled to activate unit hotkeys.'] = '延迟加载已禁用，以激活单位快捷键。';
L['LED Color Type'] = 'LED 颜色类型';
L['LED Custom Color'] = 'LED 自定义颜色';
L['Left'] = '左';
L['left click'] = '左键点击';
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = '左鼠标按钮模拟切换居中固定模式而不是自由漫游模式。右鼠标按钮模拟切换自由漫游模式而不是居中固定模式。';
L['Level'] = '等级';
L['Load'] = '加载';
L['Loaded binding preset %s.'] = '已加载快捷键预设 %s。';
L['Loadout'] = '配置';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = '看起来像常规动作条，但显示按钮组合而不是动作槽。';
L['Low'] = '低';
L['Lua pattern to match words for dictionary lookups.'] = '用于字典查询匹配单词的 Lua 模式。';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 是 Shift，M2 是 Ctrl，M3 是 Alt。M2M1 表示两者同时按住，M1M1 是双击动作条。';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = '当条件满足时，按名称自动加载快捷键预设的宏条件。';
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = '启用点击覆盖按钮的宏条件。默认条件是在没有敌方目标时点击右鼠标按钮。';
L['Macro condition to evaluate action bar page.'] = '用于评估动作条页面的宏条件。';
L['Macro condition to override the strafe angle threshold for combat.'] = '用于覆盖战斗横移角度阈值的宏条件。';
L['Macro condition to override the strafe angle threshold for travel.'] = '用于覆盖旅行横移角度阈值的宏条件。';
L['Macro Text'] = '宏文本';
L['Main Button Border Style'] = '主按钮边框样式';
L['Maintain offset relative to scale.'] = '保持相对于缩放的偏移。';
L['Make sure your choice does not conflict with your bindings.'] = '确保你的选择不与你的快捷键冲突。';
L['Make this preset the default layout for all new characters.'] = '将此预设设为所有新角色的默认布局。';
L['Marks your hidden center cursor position at all times.'] = '始终标记你隐藏的中央光标位置。';
L['Match appropriate soft target to locked target.'] = '将适当的软目标与锁定目标匹配。';
L['Max Pitch'] = '最大俯仰';
L['Max time for a touch to register a tap/click, in milliseconds.'] = '触摸注册为点击/单击的最长时间，以毫秒为单位。';
L['Max Yaw'] = '最大偏航';
L['Maximum Pitch adjust for the camera "look" feature.'] = '摄像机「查看」功能的最大俯仰调整。';
L['Maximum Yaw adjust for the camera "look" feature.'] = '摄像机「查看」功能的最大偏航调整。';
L['Medium'] = '中';
L['Menu'] = '菜单';
L['Menu buttons to display on the toolbar.'] = '要在工具栏上显示的菜单按钮。';
L['Menus'] = '菜单';
L['Micro Menu'] = '微型菜单';
L['Milliseconds a tooltip stays up before it fades.'] = '提示框在淡出前保持显示的毫秒数。';
L['Modifications'] = '修改';
L['Modifier'] = '修饰键';
L['Modifier 1: Shift'] = '修饰键 1：Shift';
L['Modifier 2: Ctrl'] = '修饰键 2：Ctrl';
L['Modifier 3: Alt'] = '修饰键 3：Alt';
L['Modifier Order'] = '修饰键顺序';
L['Modifier Tap Window'] = '修饰键点击窗口';
L['Modifiers'] = '修饰键';
L['Modules'] = '模块';
L['Mouseover Cast'] = '鼠标悬停施法';
L['Move'] = '移动';
L['Move Down'] = '下移';
L['Move Left'] = '向左移动';
L['Move one of the sticks.'] = '移动其中一个摇杆。';
L['Move Right'] = '向右移动';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = '使用摇杆或鼠标移动框体。确认以保存，取消以恢复。';
L['Move Up'] = '上移';
L['Movement'] = '移动';
L['Movement Deadzone'] = '移动死区';
L['Movement is analog, translated from your movement stick angle.'] = '移动是模拟的，从你的移动摇杆角度转换。';
L['Movement X Axis'] = '移动 X 轴';
L['Movement Y Axis'] = '移动 Y 轴';
L['Name Plate Tooltip Delay'] = '姓名板提示框延迟';
L['Navigate the interface with the gamepad using a virtual cursor.'] = '使用虚拟光标通过手柄操作界面。';
L['Needs to be long enough to press and release the button.'] = '需要足够长以按下并释放按钮。';
L['Nested Rings'] = '嵌套环';
L['Next Word'] = '下一个单词';
L['No axis input detected yet.'] = '尚未检测到轴输入。';
L['No binding preset named %s exists.'] = '不存在名为 %s 的快捷键预设。';
L['No button input detected yet.'] = '尚未检测到按钮输入。';
L['No buttons were detected during the test.'] = '测试期间未检测到按钮。';
L['No sensors were detected.'] = '未检测到传感器。';
L['No spare bags in inventory.'] = '背包中没有备用背包。';
L['Normal background color of pie slices.'] = '饼图扇区的正常背景颜色。';
L['Normal Color'] = '正常颜色';
L['Notch'] = '凹口';
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = '凹口：点击凹口或按下快捷键，菜单保持打开。悬停：鼠标位于工具栏上方时菜单滑出，离开后不久以原始大小关闭。';
L['Nudge Modifier'] = '推动修饰键';
L['Number of buttons in the page.'] = '页面中的按钮数。';
L['Number of buttons per row or column.'] = '每行或每列的按钮数。';
L['Numbers + Pct'] = '数值 + 百分比';
L['Offset'] = '偏移';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = '指针箭头相对于所选节点中心的偏移，以像素为单位。';
L['Offset X'] = 'X 偏移';
L['Offset Y'] = 'Y 偏移';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = '将摄像机水平偏移于你的角色，以获得更具电影感的视角。';
L['Only open the unit menu when interacting with friendly players.'] = '仅在与友方玩家互动时打开单位菜单。';
L['Only recommended for super users.'] = '仅建议超级用户使用。';
L['Only use taps for cursor clicks, do not use tap presses.'] = '仅将点击用于光标点击，不要使用点击按下。';
L['Opacity'] = '不透明度';
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = '不透明度以百分比表示，其中 100 完全可见，0 完全透明。0-100 范围外的值将被钳制。';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = '目标选择后单位框架上非活动快捷键提示的不透明度。';
L['Open'] = '打开方式';
L['Open Designer'] = '打开设计器';
L['Open Main Config'] = '打开主配置';
L['Open the configuration menu for the action bar.'] = '打开动作条的配置菜单。';
L['Open the main configuration window.'] = '打开主配置窗口。';
L['Open the main edit mode window.'] = '打开主编辑模式窗口。';
L['Open the unit menu for the target unit.'] = '打开目标单位的单位菜单。';
L['Open unit menu when interacting with other players.'] = '与其他玩家互动时打开单位菜单。';
L['Optimize Algorithm'] = '优化算法';
L['or'] = '或';
L['Orientation'] = '方向';
L['Orientation of the page.'] = '页面方向。';
L['Orthodox'] = '正统';
L['Out of Combat'] = '非战斗中';
L['Out of Mana Color'] = '法力耗尽颜色';
L['Out of Range Color'] = '超出范围颜色';
L['Outcome'] = '结果';
L['Over Shoulder'] = '肩部上方';
L['Override'] = '覆盖';
L['Override Class File'] = '覆盖职业文件';
L['Override class theme for interface styling.'] = '覆盖职业主题以进行界面样式设置。';
L['Padding between buttons horizontally.'] = '按钮之间的水平内边距。';
L['Padding between buttons vertically.'] = '按钮之间的垂直内边距。';
L['Page'] = '页面';
L['Page Condition'] = '页面条件';
L['Page Hotkeys'] = '页面快捷键';
L['Page Response'] = '页面响应';
L['Page |cFF00FFFF%s|r'] = '页面 |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = '百分比';
L['Performs an action and closes the menu.'] = '执行操作并关闭菜单。';
L['Performs an action without closing the menu.'] = '执行操作而不关闭菜单。';
L['Pet Ring'] = '宠物环';
L['Pet Ring Position'] = '宠物环位置';
L['Pet Ring Stick'] = '宠物环摇杆';
L['Pick a replacement bag from your inventory.'] = '从背包中选择一个替换背包。';
L['Pick up'] = '拾取';
L['Pickup'] = '拾取';
L['Pitch Axis'] = '俯仰轴';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = '摄像机的仅俯仰死区，在 2D 死区之前应用。';
L['Pitches the camera upwards as you zoom out.'] = '缩小时向上倾斜摄像机。';
L['Place in slot'] = '放入插槽';
L['Place on action bar'] = '放置在动作条上';
L['Play a sound when the pointer arrow reaches its destination.'] = '当指针箭头到达目的地时播放声音。';
L['Please provide a unique name for a new %s in %s:'] = '请为 %s 中的新 %s 提供一个唯一的名称：';
L['Plural Button'] = '复数按钮';
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = '指针箭头朝行进方向旋转，肖像在移动时放大和缩小。';
L['Pointer arrow rotates in the direction of travel.'] = '指针箭头朝行进方向旋转。';
L['Pointer Offset'] = '指针偏移';
L['Pointer Size'] = '指针大小';
L['Position'] = '位置';
L['Position of the artwork.'] = '美术的位置。';
L['Position of the button cluster.'] = '按钮集群的位置。';
L['Position of the button.'] = '按钮的位置。';
L['Position of the class bar.'] = '职业栏的位置。';
L['Position of the cluster bar.'] = '集群条的位置。';
L['Position of the divider.'] = '分隔符的位置。';
L['Position of the element.'] = '元素的位置。';
L['Position of the glyph.'] = '字形的位置。';
L['Position of the group.'] = '组的位置。';
L['Position of the page.'] = '页面的位置。';
L['Position of the pet ring.'] = '宠物环的位置。';
L['Position of the texture.'] = '纹理的位置。';
L['Position of the toolbar.'] = '工具栏的位置。';
L['Position of the watch bar.'] = '监视条的位置。';
L['Power Level'] = '电池电量';
L['Preferred size of radial menus, in pixels.'] = '径向菜单的首选大小，以像素为单位。';
L['Preset Load Condition'] = '预设加载条件';
L['Presets'] = '预设';
L['Press a ring binding to place a cursor item into the bound ring.'] = '按下环绑定键，将光标上的物品放入对应的环。';
L['Press and Hold'] = '按住';
L['Press your gamepad buttons to test them.'] = '按下你的手柄按钮以测试它们。';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = '先按 Ctrl 再按 Shift，与先按 Shift 再按 Ctrl 是不同的层。';
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = '按下“选择任意目标（按住）”时先选择最近的敌方或友方。按住期间由准星调整选择。';
L['Prevent the cursor from wrapping when navigating.'] = '防止光标在导航时环绕。';
L['Previous Word'] = '上一个单词';
L['Primary accept button, to use or confirm a quick menu action.'] = '主接受按钮，用于使用或确认快捷菜单操作。';
L['Primary Button'] = '主按钮';
L['Primary Stick'] = '主摇杆';
L['Purple'] = '紫色';
L['Quick Menu'] = '快捷菜单';
L['Radial Menus'] = '径向菜单';
L['Radial on-screen keyboard for typing with the gamepad.'] = '用于手柄输入的径向屏幕键盘。';
L['Raid Cursor'] = '团队光标';
L['Re-apply config for the active device.'] = '为活动设备重新应用配置。';
L['Reactivation Delay'] = '重新激活延迟';
L['Realm'] = '服务器';
L['Recharge'] = '充能';
L['Recommended as first choice modifier.'] = '推荐作为第一选择修饰键。';
L['Recommended as second choice modifier.'] = '推荐作为第二选择修饰键。';
L['Red'] = '红色';
L['Reduces unexpected camera movement to reduce motion sickness.'] = '减少意外的摄像机移动以减少晕动症。';
L['Regenerate Dictionary'] = '重新生成字典';
L['Regular'] = '常规';
L['Relative Anchor'] = '相对锚点';
L['Relative anchor point of the counter text on buttons.'] = '按钮上计数器文本的相对锚点。';
L['Relative anchor point of the hotkey icon on group buttons.'] = '组按钮上快捷键图标的相对锚点。';
L['Relative anchor point of the hotkey text on buttons.'] = '按钮上快捷键文本的相对锚点。';
L['Relative anchor point of the macro text on buttons.'] = '按钮上宏文本的相对锚点。';
L['Relative Rescale'] = '相对重新缩放';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = '未选择就松开“选择友方目标（按住）”时，选择最近的友方。';
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = '未选择就松开“选择敌方目标（按住）”时，选择最近的敌方。';
L['Releasing the button with the stick below this keeps the camera moving.'] = '摇杆低于此值时松开按钮，相机会继续移动。';
L['Reload'] = '重新加载';
L['Remaining'] = '剩余';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = '移除所有已保存的设置和快捷键，禁用插件并重新加载界面。';
L['Remove all saved settings and reload interface.'] = '移除所有已保存的设置并重新加载界面。';
L['Remove Button'] = '移除按钮';
L['Remove from %s'] = '从 %s 移除';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = '互动提示框位于姓名板上时移除其背景。';
L['Remove this set. This action cannot be undone.'] = '移除此集合。此操作无法撤消。';
L['Rename'] = '重命名';
L['Rename %s in %s:'] = '重命名 %s（位于 %s）：';
L['Rename this element.'] = '重命名此元素。';
L['Repeated Movement Delay'] = '重复移动延迟';
L['Repeated Movement First Delay'] = '重复移动首次延迟';
L['Replaces the default action bars with a layout designed for gamepad play.'] = '用为手柄设计的布局替换默认动作条。';
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = '用针对控制器导航优化的自定义版本替换默认拾取框架。';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = '用适合手柄的菜单和快速访问环替换游戏菜单。';
L['Request early landing from the taxi you are currently riding.'] = '请求从你当前乘坐的出租车提前降落。';
L['Requires '] = '需要 ';
L['Requires /reload to fully unhook when disabled.'] = '禁用时需要 /reload 才能完全解除。';
L['Requires a touchpad with LED support.'] = '需要支持 LED 的触摸板。';
L['Requires reload.'] = '需要重新加载。';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = '需要将设置 > 「摇杆输入时隐藏光标」设为「无」。';
L['Requires the mouseover cast option in the game combat settings.'] = '需要在游戏战斗设置中启用鼠标悬停施法。';
L['Requires Toggle Interface Cursor binding to use the cursor.'] = '需要「切换界面光标」快捷键才能使用光标。';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = '重置所有映射配置并重新加载。(不会影响快捷键)';
L['Response to condition for custom processing.'] = '条件响应，用于自定义处理。';
L['Reticle'] = '准心';
L['Reticle Position'] = '准心位置';
L['Return Button'] = '返回按钮';
L['Returns to the previous menu.'] = '返回上一菜单。';
L['Reverse Mouse Handling'] = '反转鼠标处理';
L['Reverse Order'] = '反转顺序';
L['Reverse the order of the buttons.'] = '反转按钮的顺序。';
L['right click'] = '右键点击';
L['Ring Manager'] = '环管理器';
L['Ring Scale'] = '环缩放';
L['Ring Size'] = '环大小';
L['Rings'] = '环';
L['Rings (Account)'] = '环（账户）';
L['Rings (Character)'] = '环（角色）';
L['Rotation'] = '旋转';
L['Rotation of the divider.'] = '分隔符的旋转。';
L['Run / Walk Threshold'] = '奔跑/行走阈值';
L['Run Tests'] = '运行测试';
L['Save as default'] = '保存为默认';
L['Save preset from %s:'] = '从 %s 保存预设：';
L['Save your current loadout to the preset list.'] = '将你当前的配置保存到预设列表。';
L['Scale'] = '缩放';
L['Scale of all radial menus, relative to UI scale.'] = '所有径向菜单的缩放，相对于 UI 缩放。';
L['Scale of most ConsolePort frames, relative to UI scale.'] = '大多数 ConsolePort 框架的缩放，相对于 UI 缩放。';
L['Scale of the cursor.'] = '光标的缩放。';
L['Scale of the game menu and radial companion.'] = '游戏菜单和径向伴侣的缩放。';
L['Scale of the keyboard.'] = '键盘的缩放。';
L['Scale of the pet ring.'] = '宠物环的缩放。';
L['Scale of the toolbar menu when opened by the notch.'] = '通过凹口打开时工具栏菜单的缩放。';
L['Screen position of the ring.'] = '环形菜单在屏幕上的位置。';
L['Secondary accept button, to use or confirm a quick menu action.'] = '次要接受按钮，用于使用或确认快捷菜单操作。';
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = '单位需保持被选中多少秒后，其提示框才显示在姓名板上。';
L['Select a device from the list to continue.'] = '从列表中选择一个设备以继续。';
L['Select a slot to bind %s and place this action.'] = '选择一个插槽来绑定 %s 并放置此动作。';
L['Select a slot to place this action.'] = '选择一个插槽来放置此动作。';
L['Select the device you want to configure.'] = '选择你要配置的设备。';
L['Select the device you want to use.'] = '选择你要使用的设备。';
L['Selecting an item on a ring will stick until another item is chosen.'] = '在环上选择项目将保持粘性，直到选择另一个项目。';
L['Sell'] = '出售';
L['Sensors'] = '传感器';
L['Set %d |cFF757575(%s)|r'] = '集合 %d |cFF757575(%s)|r';
L['Set binding'] = '设置快捷键';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = '设置范围是否应为硬截止，即使对于你可以与之交互的东西。';
L['Share Across Characters'] = '跨角色共享';
L['Share them'] = '共享';
L['shared by all characters'] = '所有角色共享';
L['Shift-click to Edit Binding'] = '按住 Shift 并点击以编辑快捷键';
L['Shift-right-click to Clear Binding'] = '按住 Shift 并右键点击以清除快捷键';
L['Show a color tint on the toolbar.'] = '在工具栏上显示色调。';
L['Show Ability Briefings'] = '显示能力简介';
L['Show Action Bar Grid on Spell Pickup'] = '拾取法术时显示动作条网格';
L['Show active buffs in the quick menu.'] = '在快捷菜单中显示活动增益。';
L['Show active debuffs in the quick menu.'] = '在快捷菜单中显示活动减益。';
L['Show Aim Indicator'] = '显示瞄准指示器';
L['Show Aiming Tooltip'] = '显示瞄准提示框';
L['Show All Action Bars'] = '显示所有动作条';
L['Show all enabled combinations in the cluster at all times.'] = '始终在集群中显示所有启用的组合。';
L['Show bonus bar configuration for characters without stances.'] = '为没有姿态的角色显示奖励条配置。';
L['Show connected devices.'] = '显示已连接的设备。';
L['Show Default Button'] = '显示默认按钮';
L['Show Enemy Nameplate'] = '显示敌方姓名板';
L['Show Enemy Target Icon'] = '显示敌方目标图标';
L['Show Enemy Tooltip'] = '显示敌方提示框';
L['Show Flyout Buttons'] = '显示弹出按钮';
L['Show Flyouts'] = '显示弹出菜单';
L['Show Friendly Nameplate'] = '显示友方姓名板';
L['Show Friendly Target Icon'] = '显示友方目标图标';
L['Show Friendly Tooltip'] = '显示友方提示框';
L['Show Gauge'] = '显示仪表';
L['Show Grid'] = '显示网格';
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = '在快捷菜单中显示组队拾取掷骰，允许你在战斗中使用手柄按钮对物品掷骰。';
L['Show Hard Target Tooltip'] = '显示硬目标提示框';
L['Show help for command(s).'] = '显示命令的帮助。';
L['Show Hotkeys'] = '显示快捷键';
L['Show icon above the current enemy soft target.'] = '在当前敌方软目标上方显示图标。';
L['Show icon above the current friendly soft target.'] = '在当前友方软目标上方显示图标。';
L['Show icon above the current interactable object.'] = '在当前可交互对象上方显示图标。';
L['Show icon above the current interactable target.'] = '在当前可交互目标上方显示图标。';
L['Show Interact Tooltip'] = '显示互动提示框';
L['Show item type in the quick menu.'] = '在快捷菜单中显示物品类型。';
L['Show Main Icons'] = '显示主图标';
L['Show Modifier Icons'] = '显示修饰键图标';
L['Show numerical cooldown text on buttons.'] = '在按钮上显示数字冷却时间文本。';
L['Show Object Icon'] = '显示对象图标';
L['Show on Name Plates'] = '显示在姓名板上';
L['Show pet action bar in the quick menu.'] = '在快捷菜单中显示宠物动作条。';
L['Show ping commands in the quick menu.'] = '在快捷菜单中显示 ping 命令。';
L['Show Portrait'] = '显示肖像';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = '为当前单位显示肖像，附带生命值百分比和适用的法术施放。';
L['Show Reticle'] = '显示准心';
L['Show Reticle Tooltip'] = '显示准星提示框';
L['Show Status Text'] = '显示状态文本';
L['Show Swing Timer'] = '显示挥击计时器';
L['Show Target Icon'] = '显示目标图标';
L['Show the default mouse action button.'] = '显示默认鼠标动作按钮。';
L['Show the empty buttons in the page.'] = '在页面中显示空按钮。';
L['Show the flyout of small buttons for the button cluster.'] = '为按钮集群显示小按钮弹出菜单。';
L['Show the hotkeys on the buttons.'] = '在按钮上显示快捷键。';
L['Show the icons for main buttons.'] = '显示主按钮的图标。';
L['Show the icons for modifier buttons.'] = '显示修饰键按钮的图标。';
L['Show the notch at all times instead of on mouse over.'] = '始终显示凹口，而不是仅在鼠标悬停时显示。';
L['Show the pet power and health status.'] = '显示宠物的力量和生命值状态。';
L['Show the pet ring when in a vehicle.'] = '在载具中时显示宠物环。';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = '按住“按住选目标”按键时，显示每个被选中单位的提示框。';
L['Show the tooltip of the interactable you are facing.'] = '显示你面对的可互动对象的提示框。';
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = '光标隐藏或居中时，显示准星下方单位的提示框。';
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = '在未显示瞄准、互动或准星提示框时，显示你当前目标的提示框。';
L['Show the tooltip of your enemy soft target.'] = '显示敌方软目标的提示框。';
L['Show the tooltip of your friendly soft target.'] = '显示友方软目标的提示框。';
L['Show the watch bars at the bottom of the toolbar.'] = '在工具栏底部显示监视条。';
L['Show tooltips on buttons when moused over.'] = '鼠标悬停时在按钮上显示提示框。';
L['Show Type Icon'] = '显示类型图标';
L['Show whichever layer is currently active, instead of a fixed combination.'] = '显示当前激活的层，而不是固定的组合。';
L['Showing it again requires a reload.'] = '再次显示需要重新加载。';
L['Shows the buttons that make up a modifier combination.'] = '显示组成修饰键组合的按钮。';
L['Sit'] = '坐下';
L['Size'] = '大小';
L['Size of each button icon.'] = '每个按钮图标的大小。';
L['Size of pointer arrow, in pixels.'] = '指针箭头的大小，以像素为单位。';
L['Size of the button cluster.'] = '按钮集群的大小。';
L['Size of the hotkey icon on group buttons.'] = '组按钮上快捷键图标的大小。';
L['Size of the reticle dot, in scaled pixel units.'] = '准心圆点的大小，以缩放像素为单位。';
L['Size of the texture.'] = '纹理的大小。';
L['Size of unit hotkeys, in pixels.'] = '单位快捷键的大小，以像素为单位。';
L['Slots'] = '栏位';
L['Space'] = '空格';
L['Space between icons.'] = '图标之间的间距。';
L['Spacing'] = '间距';
L['Speed of cursor when it starts moving.'] = '光标开始移动时的速度。';
L['Split stack'] = '拆分堆叠';
L['Start moving the configuration window.'] = '开始移动配置窗口。';
L['Starting point of the page.'] = '页面的起始点。';
L['Status Bar'] = '状态栏';
L['Stick to use for main radial actions.'] = '用于主要径向操作的摇杆。';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = '宠物环使用的摇杆。默认跟随径向菜单的主摇杆。';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = '此环形菜单使用的摇杆。默认跟随径向菜单的主摇杆。';
L['Sticky Color'] = '粘性颜色';
L['Sticky Selection'] = '粘性选择';
L['Stop sharing them'] = '停止共享';
L['Strafe Angle (Combat)'] = '横移角度 (战斗)';
L['Strafe Angle (Jump)'] = '横移角度 (跳跃)';
L['Strafe Angle (Travel)'] = '横移角度 (旅行)';
L['Strafe Angle Macro Condition (Combat)'] = '横移角度宏条件 (战斗)';
L['Strafe Angle Macro Condition (Travel)'] = '横移角度宏条件 (旅行)';
L['Strata'] = '层级';
L['Strict Modifier Bindings'] = '严格的修饰键绑定';
L['Stride'] = '步幅';
L['Style'] = '样式';
L['Style of the border around main buttons.'] = '主按钮周围的边框样式。';
L['Support on Patreon'] = '在 Patreon 上支持';
L['Swap Bag'] = '更换背包';
L['Swap to a specified action bar layout.'] = '切换到指定的动作条布局。';
L['Swipe Color'] = '扫掠颜色';
L['Switch Button'] = '切换按钮';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = '将动作条布局切换为%s？当前布局将被替换。';
L['Switches between the main menu and the radial companion.'] = '在主菜单和径向伴侣之间切换。';
L['Synchronize Bindings'] = '同步快捷键';
L['Synchronize Config'] = '同步配置';
L['Tab Target Friendly on Release'] = '松开时 Tab 选取友方';
L['Tab Target Hostile on Release'] = '松开时 Tab 选取敌方';
L['Take ownership of, and move the bag slots to the toolbar.'] = '接管背包栏位并将其移到工具栏。';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = '接管并将微型菜单按钮移动到工具栏。';
L['Tank'] = '坦克';
L['Tap to Latch'] = '点按锁定';
L['Tap to Latch and Doubled Bar'] = '点按锁定与双击动作条';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = '点按修饰键会将其锁定，直到再次点按。按住始终优先。';
L['Taps for cursor clicks are right clicks instead of left.'] = '光标点击的点击是右键点击而不是左键。';
L['Target'] = '目标';
L['Target Any Tab Targeting'] = '任意目标的 Tab 选取';
L['Target enemies automatically by looking at them.'] = '通过查看自动选择敌人。';
L['Target friends automatically by looking at them.'] = '通过查看自动选择朋友。';
L['Target Match Lock'] = '目标匹配锁定';
L['Target Range'] = '目标范围';
L['Target Range Hard Cutoff'] = '目标范围硬截止';
L['Target Ring'] = '目标环';
L['Targeting Button Deadzone'] = '目标按钮死区';
L['Targeting Button Pullback'] = '目标按钮回拉';
L['Targeting Mode'] = '目标选择模式';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = '目标工具：团队光标、单位快捷键和目标环。';
L['Test Device'] = '测试设备';
L['Texture'] = '纹理';
L['The analog input for forward/back movement.'] = '前进/后退移动的模拟输入。';
L['The analog input for left/right Camera Yaw "look" feature.'] = '左/右摄像机偏航「查看」功能的模拟输入。';
L['The analog input for left/right Camera Yaw.'] = '左/右摄像机偏航的模拟输入。';
L['The analog input for left/right movement.'] = '左/右移动的模拟输入。';
L['The analog input for up/down Camera Pitch "look" feature.'] = '上/下摄像机俯仰「查看」功能的模拟输入。';
L['The analog input for up/down Camera Pitch.'] = '上/下摄像机俯仰的模拟输入。';
L['The configuration is accessible by the chat command %s or from the game menu.'] = '可以通过聊天命令 %s 或从游戏菜单访问配置。';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = '游戏会从没有绑定的组合中去掉修饰键，改为触发无修饰键的按钮。此选项会将这些组合保持为空，因此按住修饰键时始终切换按钮集，而不会漏到主按钮。';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = '带有快捷方式和背包插槽的微型菜单，通过凹口或鼠标悬停打开。';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = '修饰键可用于通过方向键推动光标位置。';
L['The modifier can be used to scroll together with the directional pad.'] = '修饰键可与方向键一起用于滚动。';
L['The notch that opens the toolbar.'] = '打开工具栏的凹口。';
L['The quick menu binding can be used to close the menu as well.'] = '快捷菜单快捷键也可用于关闭菜单。';
L["The Reticle style shows the game's own swing timer instead."] = '准心样式改为显示游戏自带的挥击计时器。';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = '从空闲摄像机控制过渡到自动调整 (FOAS) 所需的时间。';
L['Thickness'] = '厚度';
L['Thickness in scaled pixel units.'] = '厚度，以缩放像素单位表示。';
L['Thickness of the divider.'] = '分隔符的厚度。';
L['This button is necessary to use or sell an item directly from your bags.'] = '此按钮是直接从你的背包使用或出售物品所必需的。';
L['This character'] = '此角色';
L['This feature is only available in Classic.'] = '此功能仅在 Classic 中可用。';
L['This only affects gamepad bindings.'] = '这只影响手柄快捷键。';
L['This will not affect your bindings, interface settings or system-wide settings.'] = '这不会影响你的快捷键、界面设置或系统范围的设置。';
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = '这不适用于通过蓝牙连接的 Xbox 控制器。需要 Xbox 适配器。';
L['Time in milliseconds for the opacity to change from one state to another.'] = '不透明度从一种状态变为另一种状态的时间，以毫秒为单位。';
L['Time in seconds to automatically hide centered cursor.'] = '自动隐藏居中光标的时间，以秒为单位。';
L['Time in seconds to enable free cursor.'] = '启用自由光标的时间，以秒为单位。';
L['Time to clear focus after intercepting stick input, in seconds.'] = '截获摇杆输入后清除焦点的时间，以秒为单位。';
L['Timeframe to catch a binding in the configuration, in seconds.'] = '在配置中捕获快捷键的时间范围，以秒为单位。';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = '双击选定修饰键时切换鼠标光标的时间范围。';
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = '超时在设定的时间后清除焦点，死区在摇杆输入为中性时清除焦点。';
L['Tint Color'] = '色调颜色';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = '切换集群动作条所有修饰键弹出菜单的可见性。';
L['Toggle visibility of all modifier flyouts.'] = '切换所有修饰键弹出菜单的可见性。';
L['Toolbar'] = '工具栏';
L['Tooltip'] = '提示框';
L['Tooltip Duration'] = '提示框持续时间';
L['Tooltips'] = '提示框';
L['Top Bar Text Format'] = '上方监视条文字格式';
L['Top Bar Text Visibility'] = '上方监视条文字显示';
L['Top speed of cursor movement.'] = '光标移动的最高速度。';
L['Touch Tap Buttons'] = '触摸点击按钮';
L['Touch Tap Exclusive Click'] = '触摸点击独占点击';
L['Touch Tap Max Time'] = '触摸点击最大时间';
L['Touch Tap Right Click'] = '触摸点击右键';
L['Touchpad'] = '触摸板';
L['Transition'] = '过渡';
L['Transition time for opacity changes.'] = '不透明度变化的过渡时间。';
L['Travel Time'] = '行进时间';
L['Trigger button actions on press instead of release.'] = '在按下而不是释放时触发按钮操作。';
L['Triggers'] = '扳机';
L['Turn Character With Camera'] = '用摄像机转动角色';
L['Turn your character facing when you turn your camera angle.'] = '当你转动摄像机角度时，转动你的角色面向方向。';
L['Type of LED color to use for the touchpad.'] = '用于触摸板的 LED 颜色类型。';
L['Types are PlayStation, Xbox, or Generic.'] = '类型为 PlayStation、Xbox 或通用。';
L['Unit Hotkeys'] = '单位快捷键';
L['Unit Pool'] = '单位池';
L['Unit Targeting'] = '单位选择';
L['Unit Tooltips on Name Plate'] = '姓名板上的单位提示框';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = '要监视的单位，以宏条件选择的单位标记列表形式。使用 [] 作为无条件回退。';
L['Unknown device selected.'] = '选择了未知设备。';
L['Unlimited Navigation'] = '无限导航';
L['Unmapped keyboard key(s) detected:'] = '检测到未映射的键盘按键：';
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = '为游戏菜单使用自定义按钮集，否则按钮集将动态确定。';
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = '使用肩部按钮结合准星实现平滑精确的互动。点击在准星或光标位置执行。';
L['Use a targeting binding to turn a soft target into a hard target.'] = '使用目标选择快捷键将软目标转换为硬目标。';
L['Use character specific addon settings for this character.'] = '为此角色使用角色特定的插件设置。';
L['Use Custom Button Set'] = '使用自定义按钮集';
L['Use Custom Loot Frame'] = '使用自定义拾取框架';
L['Use Default Hotkey Icons'] = '使用默认快捷键图标';
L['Use Focus Mode'] = '使用焦点模式';
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = '为拾取信息使用全局游戏提示框，允许其他插件向可拾取物品添加信息。';
L['Use Global Loot Tooltip'] = '使用全局拾取提示框';
L['Use Hardware Mouse Cursor'] = '使用硬件鼠标光标';
L['Use Instant Mode'] = '使用即时模式';
L['Use On Demand'] = '按需使用';
L['Use optimized pathfinding algorithm for cursor movement.'] = '为光标移动使用优化的寻路算法。';
L['Use press and hold to navigate and use rings. Press, point, release.'] = '使用按住进行导航和使用环。按住、指向、释放。';
L['Use Static Mode'] = '使用静态模式';
L['Use the hardware cursor provided by the operating system.'] = '使用操作系统提供的硬件光标。';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = '与 [@cursor] 宏一起使用，单击放置准星法术。';
L['Used for interacting with the world, at a center-fixed position.'] = '用于在中心固定位置与世界互动。';
L['Used when Press and Hold is disabled, and in nested rings.'] = '在按住模式关闭时以及嵌套环形菜单中生效。';
L['Uses global tint color when transparent.'] = '透明时使用全局色调颜色。';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = '使用默认快捷键图标而不是 ConsolePort 提供的自定义图标。';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = '用于法术、物品和宏的实用环，通过径向摇杆选择。';
L['Valid Action Deadzone'] = '有效动作死区';
L['Value below two may appear interlaced or not at all.'] = '低于二的值可能显示为隔行扫描或完全不显示。';
L['Vertical Offset'] = '垂直偏移';
L['Vertical offset from anchor point.'] = '锚点的垂直偏移。';
L['Vertical offset of the counter text on buttons.'] = '按钮上计数器文本的垂直偏移。';
L['Vertical offset of the hotkey icon on group buttons.'] = '组按钮上快捷键图标的垂直偏移。';
L['Vertical offset of the hotkey prompt position, in pixels.'] = '快捷键提示位置的垂直偏移，以像素为单位。';
L['Vertical offset of the hotkey text on buttons.'] = '按钮上快捷键文本的垂直偏移。';
L['Vertical offset of the macro text on buttons.'] = '按钮上宏文本的垂直偏移。';
L['Vertical Padding'] = '垂直内边距';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = '准心、居中光标和目标选择的垂直位置，以屏幕高度的比例表示。';
L['Visibility'] = '可见性';
L['Visibility Condition'] = '可见性条件';
L['Watch Bar'] = '监视条';
L['Watch Bar Backdrop Color'] = '监视条背景颜色';
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = '监视条包括经验、声望、荣誉、神器能量、艾泽里特，以及可用时的宅邸好感。';
L['When disabled, a button press will also act as a cursor click.'] = '禁用时，按下按钮也会作为光标点击。';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = '禁用时，只能在 ConsolePort 设置中编辑环。';
L['When disabled, you will need to press the accept button to confirm a selection.'] = '禁用时，你需要按下接受按钮以确认选择。';
L['When enabled, a tap will act as a button press.'] = '启用时，点击将作为按下按钮。';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = '设置为两个摇杆时，只有同时使用两个摇杆时光标才会禁用。';
L['Whether client keybindings should be saved to the server.'] = '客户端按键绑定是否应保存到服务器。';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = '键盘是否应始终显示，或仅在手柄处于活动状态时显示。';
L['Whether to save character- and account-scoped variables to the server.'] = '是否将角色和账户范围的变量保存到服务器。';
L['Which button set to use for unit hotkeys.'] = '用于单位快捷键的按钮集。';
L['Which modifier to use for modified commands.'] = '用于修改命令的修饰键。';
L['Which modifier to use for nudging the cursor.'] = '用于推动光标的修饰键。';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = '双击时用于切换鼠标光标的修饰键。';
L['Which modifier to use with the movement buttons to move the cursor.'] = '用于与移动按钮一起移动光标的修饰键。';
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = '禁用时，光标超时以及自由漫游和居中固定光标之间的切换也被禁用。';
L['While held down, can simulate dragging by clicking on the directional pad.'] = '按住时，可以通过点击方向键模拟拖拽。';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = '条件成立时，动作条会显示其线缆所插入的动作条的插槽，你的快捷键也会使用这些插槽。规则从上往下检查，第一条成立的规则优先。没有规则成立时，动作条显示自己的插槽。';
L['Width'] = '宽度';
L['Width of the artwork.'] = '美术的宽度。';
L['Width of the cluster bar.'] = '集群条的宽度。';
L['Width of the crosshair, in scaled pixel units.'] = '准星的宽度，以缩放像素单位表示。';
L['Width of the group.'] = '组的宽度。';
L['Width of the key in column units.'] = '按键宽度（以列为单位）。';
L['Width of the watch bar.'] = '监视条的宽度。';
L['Wipe Dictionary'] = '清除字典';
L['Wired'] = '有线';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = '像常规动作条一样工作，显示指定动作页面的动作槽。';
L['World'] = '世界';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = '世界交互助手：快捷菜单、拾取框和临时技能提示。';
L['X Offset'] = 'X 偏移';
L['XP'] = '经验';
L['XP and reputation bars with a color tint, and the class specific bars.'] = '带有色调的经验和声望条，以及职业专属条。';
L['XP Bar Color'] = '经验条颜色';
L['Y Offset'] = 'Y 偏移';
L['Yaw Axis'] = '偏航轴';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = '摄像机的仅偏航死区，在 2D 死区之前应用。';
L['Your bar'] = '你的动作条';
L['your current loadout'] = '你当前的配置';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s 已绑定到
%s

你要将其更改为
%s 吗？]];
L['+ Normal\n- Inverted'] = [[+ 正常
- 反转]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[配置和动作条设置当前为%s。

%s仅对此角色，还是对所有角色？所有角色会设置账号默认值，所有没有自行选择的角色都会跟随该默认值。界面将重新加载。不会删除任何内容。]];
L['Takes the format of...\n'] = [[格式为...
]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[光标使用时，按钮组合的底层快捷键将不可用。

修饰键也可以按按钮配置。]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[设置为零时，始终面向你的移动摇杆方向。
设置为最大时，永远不要面向你的移动摇杆方向。]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[你的 %s 设备对蓝牙和有线连接有单独的处理方式。
你正在使用哪一种？]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
-- Keys are the English text the addon hands to L(), so an untranslated
-- key still shows English. Covers settings tooltips, dropdown values,
-- slash-command help and log output that previously bypassed the locale.
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   厂商：|cFF00FFFF%s|r，产品：|cFF00FFFF%s|r，配置：%s，电量：%s';
L['%d: |cFFFFFFFF%s|r'] = '%d：|cFFFFFFFF%s|r';
L['%s was added to your utility ring. Use: %s'] = '已将 %s 添加到你的工具环。使用：%s';
L['%s was removed from your utility ring.'] = '已从你的工具环中移除 %s。';
L['<none>'] = '无';
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = '转发给响应处理器的简单值（数字、字符串、布尔值），由处理器计算真正的动作页面编号。';
L['Action bar settings have been reset to default.'] = '动作条设置已重置为默认值。';
L['Action Buttons'] = '动作按钮';
L['ADD'] = '叠加';
L['All presets are valid.'] = '所有预设均有效。';
L['ALT'] = 'Alt';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Shift';
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = '覆盖条处于激活状态，可使用载具界面或未套用外观的覆盖条。';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = '覆盖条处于激活状态，用于特定场景没有载具界面的情况。';
L['Arguments'] = '参数';
L['Around'] = '周围';
L['Artifact'] = '神器';
L['BACKGROUND'] = '背景';
L['Bar'] = '动作条';
L['Beveled'] = '斜角';
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = '元素的快捷键覆盖条件。接受宏条件与覆盖状态组成的成对值，或单个覆盖状态。';
L['Bindings'] = '快捷键';
L['Bindings are removed from the element.'] = '快捷键从元素中移除。';
L['Bindings are set to the element when it is hidden.'] = '元素隐藏时为其设置快捷键。';
L['Bindings are set to the element when it is shown.'] = '元素显示时为其设置快捷键。';
L['Bindings are set to the element.'] = '快捷键被设置到元素。';
L['BLEND'] = '混合';
L['Bluetooth set to %s for %s.'] = '蓝牙状态已设为 %s（%s）。';
L['BOTTOM'] = '下方';
L['BOTTOMLEFT'] = '左下';
L['BOTTOMRIGHT'] = '右下';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = '要切换到的按钮集，其中 n 为修饰键编号。可以组合多个修饰键。';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = '模拟 |cff0070ddAlt|r 键的按钮。按住此按钮可切换你所有的快捷键集。';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = '模拟 |cff0070ddCtrl|r 键的按钮。按住此按钮可切换你的快捷键集。';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = '模拟 |cff0070ddShift|r 键的按钮。按住此按钮可切换你的快捷键集。';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = '在控制鼠标光标时模拟 |cff0070dd左键单击|r 的按钮。';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = '在控制鼠标光标时模拟 |cff0070dd右键单击|r 的按钮。';
L['CENTER'] = '居中';
L['Changes the opacity of the element based on the condition.'] = '根据条件更改元素的不透明度。';
L['Class'] = '职业';
L['Collage'] = '拼贴';
L['Cone'] = '锥形';
L['Config was applied for your %s device.'] = '已为你的 %s 设备应用配置。';
L['Connected devices:'] = '已连接的设备：';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort：正在升级动作条布局...';
L['CTRL'] = 'Ctrl';
L['CTRL-SHIFT'] = 'Ctrl-Shift';
L['Custom'] = '自定义';
L['Deadzone'] = '死区';
L['Default'] = '默认';
L['Device test concluded.'] = '设备测试已结束。';
L['DIALOG'] = '对话框';
L['Disabled'] = '已禁用';
L['Double scale.'] = '双倍比例。';
L['DOWN'] = '下';
L['Dragonriding'] = '驭龙术';
L['Dynamic'] = '动态';
L['Dynamic page number, matching the global page number.'] = '动态页面编号，与全局页面编号一致。';
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = '动态模式会使用与你的 |cff0070ddL[Target Unit Frames (Hold)]|r 快捷键不冲突的按钮集。';
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = '例如 |cff0070dd[group:party] party1-4, player [] player|r 在组队时监视你的小队，否则只监视你自己。';
L['Either'] = '任意';
L['Empty condition, always true.'] = '空条件，始终为真。';
L['Enabled'] = '已启用';
L['Expired ring %s removed from %s.'] = '已将过期的环 %s 从 %s 中移除。';
L['Explicit'] = '显式';
L['Failed to add new ring with name %s, because it already exists.'] = '无法添加名为 %s 的新环，因为它已存在。';
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = '纹理的文件条件。接受宏条件与图集名称或纹理路径组成的成对值，或单个图集名称或纹理路径。';
L['Follow'] = '跟随';
L['Frame %s was added under %s.'] = '已将框架 %s 添加到 %s 下。';
L['Frame %s was registered to %s, but does not exist yet.'] = '框架 %s 已注册到 %s，但尚不存在。';
L['Frame %s was removed from %s.'] = '已将框架 %s 从 %s 中移除。';
L['Frame %s was reset.'] = '框架 %s 已重置。';
L['Frame owner %s is not eligble. Reason: %s'] = '框架所有者 %s 不符合条件。原因：%s';
L['Front'] = '正面';
L['Fully opaque.'] = '完全不透明。';
L['Fully transparent.'] = '完全透明。';
L['Gamepad'] = '手柄';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = '动作条可见性的全局条件。此设置由所有动作条共享。';
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = '动作条页面的全局条件。接受宏条件与页面编号组成的成对值，或单个页面编号。';
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = '用 Lua 对动作条页面条件进行全局后续处理。此设置由所有动作条和系统共享，仅限受限环境 API。';
L['Gyro X'] = '陀螺仪 X';
L['Gyro Y'] = '陀螺仪 Y';
L['Half scale.'] = '一半比例。';
L['Half visible.'] = '半透明。';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = '纹理的高度条件。接受宏条件与高度组成的成对值，或单个高度。';
L['Hide the action bar(s).'] = '隐藏动作条。';
L['Hide the element.'] = '隐藏元素。';
L['HIGH'] = '高';
L['Hold Shift + Left Click to move.'] = '按住 Shift + 左键单击以移动。';
L['HORIZONTAL'] = '水平';
L['Implicit'] = '隐式';
L['Invalid item removed from %s in slot %d.'] = '已从 %s 的槽位 %d 中移除无效物品。';
L['Invalid layout data, ignoring changes.'] = '布局数据无效，已忽略更改。';
L['Invalid spell removed from %s in slot %d.'] = '已从 %s 的槽位 %d 中移除无效法术。';
L['KBM'] = '键鼠';
L['Keep Character Centered'] = '保持角色居中';
L['Keyboard command buttons were restored to your saved choices.'] = '键盘命令按钮已恢复为你保存的选择。';
L['Keyboard dictionary has been reset to default.'] = '键盘字典已重置为默认值。';
L['Keyboard dictionary has been wiped.'] = '键盘字典已清空。';
L['Keyboard layout has been updated.'] = '键盘布局已更新。';
L['Large'] = '大';
L['Layout "%s" does not exist.'] = '布局“%s”不存在。';
L['LEFT'] = '左';
L['Left Stick X'] = '左摇杆 X';
L['Left Stick Y'] = '左摇杆 Y';
L['Left Trigger'] = '左扳机';
L['LOW'] = '低';
L['MEDIUM'] = '中';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = '元素的修饰键条件。接受宏条件与修饰键组成的成对值。';
L['Module selection now lives in the AddOns list; your modules were restored there.'] = '模块选择现在位于插件列表中；你的模块已在那里恢复。';
L['MONOCHROME'] = '单色';
L['No active config found.'] = '未找到活动配置。';
L['No connected devices found.'] = '未找到已连接的设备。';
L['NoCombat'] = '战斗中禁用';
L['Normal'] = '正常';
L['Normal scale.'] = '正常比例。';
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = '元素的不透明度条件。接受宏条件与不透明度百分比组成的成对值，或单个不透明度值。';
L['OUTLINE'] = '描边';
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = '元素的页面条件。接受宏条件与页面标识符组成的成对值，或单个页面编号。';
L['Page number to forward to the response handler.'] = '要转发给响应处理器的页面编号。';
L['Ping'] = '延迟';
L['Player is in a pet battle.'] = '玩家正在宠物对战中。';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = '控制条可见，例如精神控制或野兽之眼。';
L['Prefix for matching a modifier being held.'] = '用于匹配正在按住的修饰键的前缀。';
L['Preset %s cannot be modified.'] = '预设 %s 无法修改。';
L['Preset %s has been applied.'] = '预设 %s 已应用。';
L['Preset %s has been created.'] = '预设 %s 已创建。';
L['Preset %s has been deleted.'] = '预设 %s 已删除。';
L['Preset %s is not a valid layout.'] = '预设 %s 不是有效布局。';
L['Preset icon cannot be empty.'] = '预设图标不能为空。';
L['Preset key %s already exists.'] = '预设键 %s 已存在。';
L['Preset key cannot be empty.'] = '预设键不能为空。';
L['Preset key is unchanged.'] = '预设键未更改。';
L['Preset name cannot be empty.'] = '预设名称不能为空。';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = '团队光标扫描因战斗锁定失败。正在等待战斗结束...';
L['Reduce Camera Motion'] = '减少镜头晃动';
L['Removed bindings that cannot be used: %s'] = '已移除无法使用的快捷键：%s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = '需要将 |cff0070ddL[Button Set]|r 设为 |cff0070ddL[Custom]|r 才能单独控制每个按钮。';
L['Resolves to the current override or vehicle page.'] = '解析为当前的覆盖页面或载具页面。';
L['RGB'] = 'RGB';
L['Right'] = '右';
L['RIGHT'] = '右';
L['Right Stick X'] = '右摇杆 X';
L['Right Stick Y'] = '右摇杆 Y';
L['Right Trigger'] = '右扳机';
L['Rings settings have been reset to default.'] = '环设置已重置为默认值。';
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = '元素的缩放条件。接受宏条件与缩放百分比组成的成对值，或单个缩放值。';
L['Scales the element to the applicable scale.'] = '将元素缩放到适用的比例。';
L['Selected page 1 (default)'] = '已选择页面 1（默认）';
L['Selected page 2'] = '已选择页面 2';
L['Selected page 3'] = '已选择页面 3';
L['Selected page 4'] = '已选择页面 4';
L['Selected page 5'] = '已选择页面 5';
L['Selected page 6'] = '已选择页面 6';
L['Sends the resulting page to the response handler for post-processing.'] = '将结果页面发送给响应处理器进行后续处理。';
L['Sets or unsets applicable bindings to the element.'] = '为元素设置或取消设置适用的快捷键。';
L['Sets the height of the texture to the applicable value.'] = '将纹理的高度设置为适用的值。';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = '将结果页面设置到动作条标题，标题再更新动作按钮。';
L['Sets the visibility of all action bar components based on the result of the condition.'] = '根据条件结果设置所有动作条组件的可见性。';
L['Sets the width of the texture to the applicable value.'] = '将纹理的宽度设置为适用的值。';
L['Settings have been reset to default.'] = '设置已重置为默认值。';
L['SHIFT'] = 'Shift';
L['Shorthand for no modifiers.'] = '无修饰键的简写。';
L['Shorthand for the Alt modifier.'] = 'Alt 修饰键的简写。';
L['Shorthand for the Ctrl modifier.'] = 'Ctrl 修饰键的简写。';
L['Shorthand for the Shift modifier.'] = 'Shift 修饰键的简写。';
L['Show Buffs'] = '显示增益';
L['Show Debuffs'] = '显示减益';
L['Show the action bar(s).'] = '显示动作条。';
L['Show the element.'] = '显示元素。';
L['Shows or hides the element based on the condition.'] = '根据条件显示或隐藏元素。';
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = '显示适用的图集或纹理文件。包含斜杠的值是纹理路径，其他值视为图集名称。';
L['Skipped layout element %s: %s'] = '已跳过布局元素 %s：%s';
L['Snap'] = '吸附';
L['Stance/Form 1'] = '姿态/形态 1';
L['Stance/Form 2'] = '姿态/形态 2';
L['Stance/Form 3'] = '姿态/形态 3';
L['Stance/Form 4'] = '姿态/形态 4';
L['States'] = '状态';
L['Static page number to swap to.'] = '要切换到的静态页面编号。';
L['Swaps the buttons to show the applicable modifier.'] = '切换按钮以显示适用的修饰键。';
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[将按钮切换到适用的页面，公式为：
slotID = (page - 1) * slots + offset + i]];
L['Target Unit Frames (Hold)'] = '目标单位框架（按住）';
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = '临时变形，但不包括拥有独立动作条的形态或姿态。';
L['That button is reserved for %s.'] = '该按钮已保留给 %s。';
L['The import data contains some outdated content. It will not be imported.'] = '导入数据包含一些过时的内容，将不会被导入。';
L['The import data is invalid.'] = '导入数据无效。';
L['The resulting page number to set on the action headers.'] = '要设置到动作条标题的结果页面编号。';
L['The resulting value from the condition handler.'] = '条件处理器返回的结果值。';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = '同一修饰键写两次表示其双倍动作条，通过双击该修饰键进入。';
L['THICKOUTLINE'] = '粗描边';
L['This action will remove all your saved settings and reload your interface.'] = '此操作将清除你所有已保存的设置并重新加载界面。';
L['Timeout'] = '超时';
L['Tints the texture with the applicable color.'] = '用适用的颜色为纹理着色。';
L['TOP'] = '上方';
L['TOPLEFT'] = '左上';
L['TOPRIGHT'] = '右上';
L['TouchPad X'] = '触摸板 X';
L['TouchPad Y'] = '触摸板 Y';
L['Unknown command |cFF00FFFF%s|r.'] = '未知命令 |cFF00FFFF%s|r。';
L['UP'] = '上';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = '用法：|cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = '正在验证预设 %s...';
L['Value %s set at %s.'] = '在 %s 处设置了值 %s。';
L['Value found for %s:'] = '找到 %s 的值：';
L['Value not found for %s.'] = '未找到 %s 的值。';
L['Variable |cFFFFFFFF%s|r reset to default.'] = '变量 |cFFFFFFFF%s|r 已重置为默认值。';
L['Variable |cFFFFFFFF%s|r updated to:'] = '变量 |cFFFFFFFF%s|r 已更新为：';
L['Vehicle UI is active.'] = '载具界面处于激活状态。';
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = '纹理的顶点颜色条件。接受宏条件与十六进制颜色组成的成对值，或单个颜色。';
L['VERTICAL'] = '垂直';
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = '元素的可见性条件。接受宏条件与可见性状态组成的成对值，或单个可见性状态。';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = '纹理的宽度条件。接受宏条件与宽度组成的成对值，或单个宽度。';
L['Your gamepad configuration has changed.'] = '你的手柄配置已更改。';
---------------------------------------------------------------
-- Block entries (multi-line values)
---------------------------------------------------------------
L['  |cFF00FFFF%s|r |cFF00FF00%s|r \n- |cFFFFFFFF%s|r'] = [[  |cFF00FFFF%s|r |cFF00FF00%s|r 
- |cFFFFFFFF%s|r]];
L['Error while compiling:\n%s'] = [[编译时出错：
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[无法加载 %s。原因：%s
请检查你的安装。]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[无法将快捷键 %s 设置为 %s。
请通过游戏内客户支持报告此错误。
目前的解决步骤：
1. 备份快捷键。
2. 完全退出游戏。
3. 删除 WTF/Account/%s/bindings-cache.wtf。
4. 重启游戏并从备份恢复快捷键。]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[已从 %s 中移除无效物品：
ID：%s
链接：%s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[团队光标过滤器无效：
%s
已应用默认过滤器。]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[已从 %s 中移除无效法术：
ID：%s
链接：%s]];
L['Method execution failed in %s handler:\n%s'] = [[%s 处理器中的方法执行失败：
%s]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[团队光标过滤器未通过测试：
%s
已应用默认过滤器。]];
L['Script execution failed in %s handler:\n%s'] = [[%s 处理器中的脚本执行失败：
%s]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[格式为...
|cff0070dd[条件] 角度; nil|r
...其中每个条件/角度以分号分隔，"nil" 表示清除覆盖。]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[格式为...
|cff0070dd[条件] 绑定ID; nil|r
...其中每个条件/绑定以分号分隔，"nil" 表示清除覆盖。]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[格式为...
|cFF3FC7EB[条件] 预设名称; nil|r

自动保存的预设命名为“角色（专精）服务器”，在经典版本中使用职业代替专精。

条件满足时，预设会在战斗外加载。角色预设优先于设备预设。]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r 在松开时选中准星下的单位，除非按下了热键。';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r 是当前正在检查的框架。
|cff0070ddunit|r 是该框架当前的单位标识。]];

---------------------------------------------------------------
-- Loadout tree element names
---------------------------------------------------------------
-- Preset child keys and interface names are the labels drawn in the
-- loadout tree; the tree substitutes them where it renders.
---------------------------------------------------------------
L['Cluster'] = '集群';
L['Petring'] = '宠物环';
L['Watchbar'] = '监视条';
L['Vehicle'] = '载具';
L['VehicleL'] = '左载具';
L['VehicleR'] = '右载具';
L['Crossbar'] = '十字栏';
L['Center'] = '居中';
L['Group'] = '分组';
L['Nomod'] = '无修饰键';
L['CtrlShift'] = 'Ctrl+Shift';
L['GlyphLayer'] = '字形层';
L['GlyphShift'] = 'Shift 字形';
L['TextureAtlas'] = '图集纹理';
L['TextureID'] = '纹理 ID';
L['TexturePath'] = '纹理路径';
L['DividerMid'] = '中分隔符';
L['DividerLeft'] = '左分隔符';
L['DividerRight'] = '右分隔符';
L['Player action bar setup.'] = '玩家动作条配置。';
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = '双击修饰键本身就是一个独立的动作条，无法与其他修饰键组合。';
L['Camera'] = '镜头';
L['Faction'] = '阵营';
L['Friendly'] = '友方';
L['Gyro'] = '陀螺仪';
L['Hostile'] = '敌对';
L['Off'] = '关闭';
L['Player'] = '玩家';
L['Redirect'] = '重定向';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = '双击同一修饰键需要启用“双击动作条”选项。';
L['Those modifiers do not form a layer that can be bound.'] = '这些修饰键无法组成可绑定的层。';
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['FULLSCREEN'] = '全屏';
L['FULLSCREEN_DIALOG'] = '全屏对话框';
L['TOOLTIP'] = '提示框';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = '斜角银色';
L['Round Silver'] = '圆形银色';
L['Round Gold'] = '圆形金色';
L['Hex Gold'] = '六边形金色';
L['Squared Gold'] = '方形金色';
L['Cluster - %s'] = '集群 - %s';
L['Cluster - Orthodox'] = '集群 - 正统';
L['Cluster Design'] = '集群外观';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = '选择集群按钮的形状和材质。金色外观也会应用到宠物环。';
L['Cooldown Swipe Color'] = '冷却扫掠颜色';
L['Color and opacity of regular cooldown and swing timer shading.'] = '常规冷却和挥击计时器遮罩的颜色与不透明度。';
L['Global Cooldown Swipe Color'] = '公共冷却扫掠颜色';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = '集群按钮上公共冷却遮罩的颜色与不透明度。';

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d 个按钮';
L['%d degrees'] = '%d 度';
L['%s held'] = '按住 %s';
L['%s in that order'] = '按此顺序按住 %s';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = '每个按钮占一行：名称、x 和 y，其后是可选的锚点和设置。';
L['A button prompt appears on each unit frame.'] = '每个单位框架上会显示一个按键提示。';
L['A classic keyboard. The d-pad moves between keys.'] = '经典键盘。用方向键在按键间移动。';
L['A cursor appears on your unit frames.'] = '你的单位框架上会出现一个光标。';
L['A good second targeting button, or the main one in relaxed play.'] = '很好的第二目标选择按钮，在轻松的玩法中也可作为主按钮。';
L['A loot window you step through with the d-pad.'] = '用方向键逐项浏览的拾取窗口。';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = '位置写作锚点、x 和 y。x 之前的第二个锚点是父框体上的锚点。';
L['A short briefing when you learn an ability.'] = '学会新技能时的简短提示。';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = '短按“选择友方目标”或“选择敌方目标”会选择最近的友方或敌方。按住更久则只进行瞄准。';
L['A short press targets the nearest enemy.'] = '短按选择最近的敌方。';
L['A short press targets the nearest friend.'] = '短按选择最近的友方。';
L['Action Bar Paging Ranges'] = '动作条翻页范围';
L['Action Bar Paging Sets'] = '动作条翻页组';
L['Action Page %d'] = '动作页面 %d';
L['Add this modifier to the ones held, or take it away.'] = '将此修饰键加入已按住的组合，或从中移除。';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = '按下 %s 后，高亮的按钮会执行其他操作，直到再次按下为止。其余按钮保持原有绑定。';
L['Aim'] = '瞄准';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = '用准星瞄准敌方。松开时选择准星选中的单位。';
L['Aim at friends with the reticle. Release to target the one it picked.'] = '用准星瞄准友方。松开时选择准星选中的单位。';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = '元素以类型和名称开头。随后是“名称 = 值”形式的设置，且只列出与默认值不同的项。';
L['and %d more'] = '另有 %d 项';
L['Apply all'] = '全部应用';
L['Backpedal Threshold'] = '后退阈值';
L['Bar page'] = '动作条页面';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[低于此值时，你的角色会向后行走并保持面向前方。
设置为零时，总是转身。]];
L['Binding this button carries while the shortcuts binding is held.'] = '按住快捷操作按键时，此按钮执行的绑定。';
L['Bindings the buttons carry while the shortcuts binding is held.'] = '按住快捷操作按键时，各按钮执行的绑定。';
L['Blank'] = '空白';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = '两个按住键都在左侧。左手切换按钮组，右手按下按钮。';
L['Both Target Holds Open Shortcuts'] = '同时按住两个目标按钮打开快捷操作';
L['Bound to'] = '绑定到';
L['Choose Binding'] = '选择绑定';
L['Choose your features'] = '选择你需要的功能';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = '清除所有手柄快捷键，包括游戏默认设置。菜单按钮和鼠标点击会保留，键盘快捷键保持不变。';
L['Click'] = '点击';
L['Click buttons'] = '点击键';
L['Closes the menu or window.'] = '关闭菜单或窗口。';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort 共有 %d 项设置。在你的手柄上，只有以下这些与默认值不同。';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = 'ConsolePort 共有 %d 项设置。你的手柄全部使用默认值，因此这里没有需要应用的内容。';
L['Context'] = '情境菜单';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = '控制向后拉动移动摇杆时，何时让你的角色转身。表示为你总移动摇杆半径的一部分。';
L['Custom slot ranges used as paging targets.'] = '用作翻页目标的自定义插槽范围。';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = '可自定义的手柄快捷键。所有动作条成组翻页。';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = '可自定义的手柄快捷键。只有主动作条翻页。';
L['Detected'] = '已检测到';
L['Doubled bar of %s'] = '%s的双击动作条';
L['Enemies'] = '敌方';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = '之后可以随时在设置的“动作条翻页”中移动每条线缆。';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = '以文本形式列出布局中的所有元素。编辑后保存，即可据此重建动作条。';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = '面向你想要的敌人。最靠近锥形中央的敌人会被选中。';
L['Fade out the action bars while the legend is shown.'] = '显示按键说明时淡出动作条。';
L['First hold button'] = '第一个按住键';
L['For your %s'] = '适用于你的 %s';
L['Gamepad Backend'] = '手柄后端';
L['Give every button the binding it carries by default.'] = '让每个按钮都使用默认绑定。';
L['Held together with Target Friendly, it opens the shortcuts.'] = '与“选择友方目标”一同按住时，打开快捷操作。';
L['Held together with Target Hostile, it opens the shortcuts.'] = '与“选择敌方目标”一同按住时，打开快捷操作。';
L['Hide Action Bars Behind Legend'] = '按键说明显示时隐藏动作条';
L['Highlights the pick. Release to change your target.'] = '高亮显示选中的单位。松开时切换目标。';
L['Hold'] = '按住';
L['Hold %s and press %s or %s to change the bar page.'] = '按住 %s 并按 %s 或 %s 切换动作条页面。';
L['Hold %s and press up or down to scroll a list.'] = '按住 %s 并按上或下滚动列表。';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = '按住 %s 并使用方向键微移指针。';
L['Hold and click'] = '按住与点击';
L['Hold buttons'] = '按住键';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = '按住键就是你的修饰键：按住一个，所有按钮都会切换到另一组。点击键就是你的鼠标点击。选择一个预设，或在右侧逐个设置。';
L['Hold one and the bar shows the spells of that set.'] = '按住其中一个，动作条就会显示该组的法术。';
L['Hold the button of a ring to show it.'] = '按住环的按键即可显示该环。';
L['Hold to continue'] = '按住以继续';
L['Hold to go back'] = '按住以返回';
L['Holding %s'] = '按住 %s 时';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = '同时按住“选择友方目标”和“选择敌方目标”，视为按住快捷操作按键。';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = '摇杆缩放镜头的速度，即摇杆推到底时每秒移动的码数。';
L['How it works'] = '使用方法';
L['How you target'] = '你的目标选择方式';
L['How your bars change'] = '你的动作条如何切换';
L['If a line cannot be read, nothing is applied and the line is selected.'] = '如果某一行无法读取，则不会应用任何内容，并选中该行。';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = '战斗中你总是横移和向后行走，从而保持面向前方。非战斗时，你朝摇杆所指的方向奔跑。';
L['Keep the binding this button carries now.'] = '保留此按钮当前的绑定。';
L['Keyboard keys'] = '键盘按键';
L['Keys sent by paddles or remapping software show up here.'] = '拨片或改键软件发送的按键会显示在这里。';
L['Layout Text'] = '布局文本';
L['Left click'] = '左键点击';
L['Left stick'] = '左摇杆';
L['Left stick click is your left click. Right stick click is your right click.'] = '按下左摇杆为左键点击。按下右摇杆为右键点击。';
L['Legend Delay'] = '按键说明延迟';
L['Line %d: %s'] = '第 %d 行：%s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = 'LT、RT 以及两者同时按住，各对应一条八个按钮的动作条。单独使用方向键是一条快捷动作条。LB 和 RB 用于选择友方和敌方目标，同时按住则打开快捷操作。';
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = '大多数手柄使用默认设置即可良好运行。有些手柄修改其中几项后效果更好。不应用直接继续，即可保留你自己的设置。';
L['Move both sticks and press each button. Everything the game receives lights up here.'] = '移动两个摇杆并按下每个按钮。游戏接收到的所有输入都会在这里亮起。';
L['Native'] = '原生';
L['Never strafes or walks backwards. You always run where the stick points.'] = '从不横移或向后行走。你总是朝摇杆所指的方向奔跑。';
L['New abilities'] = '新技能';
L['No button changes the bar page yet. Bind %s to change it.'] = '还没有按钮可以切换动作条页面。绑定 %s 即可切换。';
L['No buttons bound. Build your own from scratch.'] = '不绑定任何按钮。从零开始自行配置。';
L['No free macro slot for %s.'] = '没有可用于 %s 的空闲宏栏位。';
L['none'] = '无';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = '这些功能都还没有分配按钮。选择一项，了解其用法并为它分配按钮。';
L['Not bound'] = '未绑定';
L['Not installed'] = '未安装';
L['Not moved yet'] = '尚未移动';
L['Nothing held'] = '未按住任何键';
L['Now'] = '当前';
L['Nudge'] = '微移';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = '上一页和下一页绑定从第一页开始可循环切换的动作条页数。';
L['Off after reload'] = '重载后关闭';
L['On'] = '开启';
L['One bar for each stance or form'] = '每种姿态或形态对应一条动作条';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = '两个食指下各有一个按住键。肩键可留给其他绑定。';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = '只有一组动作条。仅主动作条会因姿态、载具和控制而切换。';
L['Open a menu'] = '打开菜单';
L['Opens the menu of an item or spell.'] = '打开物品或法术的菜单。';
L['Original'] = '原版';
L['Paddles %d to %d as keys'] = '将拨片 %d 到 %d 设为键盘按键';
L['Pages'] = '页数';
L['Paging rules of action bars.'] = '动作条的翻页规则。';
L['Pick a starting layout'] = '选择初始布局';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = '选择一种风格，或自行设置两个角度。高亮某个风格后移动左摇杆即可试用。';
L['Pick your gamepad'] = '选择你的手柄';
L['Picks a friend near you, then the next one along.'] = '选中你附近的一个友方，再次按下选中下一个。';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = '选中最靠近视野中央的敌人，再次按下选中下一个。';
L['Pings, your buffs, loot rolls and items, on one button.'] = '信号标记、你的增益、拾取掷骰和物品，集中在一个按钮上。';
L['Place a spell'] = '放置法术';
L['Press'] = '按下';
L['Press %s or %s to change the bar page.'] = '按 %s 或 %s 切换动作条页面。';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = '将光标指向法术或物品时按下它，然后选择“放置到动作条”。';
L['Press it with the cursor on an item or spell to put it on a ring.'] = '将光标指向物品或法术时按下它，即可将其放入环中。';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = '将光标指向物品或法术时按下它，查看可执行的操作。';
L['Press the buttons shown on your target.'] = '按下目标上显示的按钮。';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = '按一次快捷操作按键开启快捷操作，再按一次关闭，无需一直按住。';
L['Quick menu'] = '快捷菜单';
L['Range'] = '范围';
L['Recommended as the main targeting button for most players.'] = '推荐大多数玩家将其作为主要的目标选择按钮。';
L['Recommended settings'] = '推荐设置';
L['Replace your gamepad bindings and action bar paging with %s?'] = '用 %s 替换你的手柄快捷键和动作条翻页？';
L['Right click'] = '右键点击';
L['Right stick'] = '右摇杆';
L['Right stick click is your left click. Left stick click is your right click.'] = '按下右摇杆为左键点击。按下左摇杆为右键点击。';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = '按键与游戏自带的手柄模式相同。按住 LT 和 RT 使用法术动作条。';
L['Scroll'] = '滚动';
L['Second hold button'] = '第二个按住键';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = '按住快捷操作按键多少秒后显示按键说明。快速按一下则不显示任何内容。';
L['Set button'] = '设置按钮';
L['Sets every line on the right at once.'] = '一次设置右侧的所有项目。';
L['Settings of features that are off are set as well.'] = '已关闭功能的设置也会一并设置。';
L['Shortcut on %s'] = '%s 上的快捷操作';
L['Shortcuts'] = '快捷操作';
L['Show Legend'] = '显示按键说明';
L['Show what each button does while shortcuts are held.'] = '按住快捷操作按键时，显示每个按钮的功能。';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = '查看动作按钮在此动作条页面上的内容。动作条仍停留在当前页面。';
L['Shows the units of your group in a ring.'] = '以环形显示你队伍中的单位。';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = '法术和物品放在其他按钮上。每个按住键都会提供另一组按钮。';
L['Spells go to the unit under the cursor while your target stays.'] = '法术会施放给光标下的单位，你的当前目标保持不变。';
L['Squared'] = '方形';
L['Stance bars'] = '姿态动作条';
L['Stance or form'] = '姿态或形态';
L['Stays as it is'] = '保持不变';
L['Step from the last page to the first, and from the first page to the last.'] = '从最后一页翻到第一页，从第一页翻到最后一页。';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = '在所有打开窗口的按钮间移动。打开窗口时光标会出现。';
L['Stick in green: you keep facing ahead and strafe.'] = '摇杆在绿色区域：你保持面向前方并横移。';
L['Stick in red: you turn and run that way.'] = '摇杆在红色区域：你转身朝该方向奔跑。';
L['Stick pulled back a little, in blue: you back up.'] = '摇杆稍微后拉到蓝色区域：你向后退。';
L['Stick that zooms the camera in and out while shortcuts are held.'] = '按住快捷操作按键时，用于拉近和拉远镜头的摇杆。';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = '向两侧横移最多 115 度，超过后转身朝摇杆所指方向奔跑。';
L['Suggestions'] = '单词建议';
L['Suited to healing in a party of five.'] = '适合五人小队中的治疗。';
L['Suited to healing in a raid.'] = '适合团队副本中的治疗。';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = '与你面向的对象交谈、拾取或使用，无需瞄准。';
L['Tap'] = '短按';
L['Tap Target Hold to Cycle'] = '短按目标按住键循环选择';
L['Test your gamepad'] = '测试你的手柄';
L['The %s stick zooms.'] = '%s摇杆用于缩放。';
L['The bar shows other buttons while this holds.'] = '满足此条件时，动作条显示其他按钮。';
L['The bar shows the buttons of the vehicle.'] = '动作条显示载具的按钮。';
L['The bar shows the spells of that stance or form.'] = '动作条显示该姿态或形态的法术。';
L['The bar swaps to its buttons on that page.'] = '动作条切换为其在该页面上的按钮。';
L['The bar this modifier has to itself. It combines with nothing else.'] = '此修饰键独享的动作条。它不与任何键组合。';
L['The d-pad moves it from frame to frame.'] = '用方向键在框架间移动它。';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = '游戏自带的手柄目标选择：一个按钮用准星瞄准敌方。';
L["The game's own gamepad targeting: a reticle for friends on one button."] = '游戏自带的手柄目标选择：一个按钮用准星瞄准友方。';
L['The layout cannot be rebuilt in combat.'] = '战斗中无法重建布局。';
L['The main action of what the cursor is on.'] = '对光标所指对象执行主要操作。';
L['The paging rules of the starting layout page every gamepad bar with the set.'] = '初始布局的翻页规则会让所有手柄动作条随整组一起翻页。';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = '其余保持默认值。所有设置都在“设置”选项卡中，可随时更改。';
L['The second action, such as using an item.'] = '次要操作，例如使用物品。';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = '这些输入以键盘按键的形式传入。请将它们作为键盘按键绑定，或在游戏外映射为手柄按钮。';
L['This binds your buttons. Every button can be changed later.'] = '这会绑定你的按钮。之后每个按钮都可以更改。';
L['This button keeps its own binding while shortcuts are held.'] = '按住快捷操作按键时，此按钮保留自身的绑定。';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = '此项设置屏幕上显示的按钮图标，不会改变手柄的工作方式。';
L['Tilt the stick toward a slot, then release the button to use it.'] = '将摇杆推向某个栏位，然后松开按钮即可使用。';
L['Tilt the stick toward a unit, then release to target it.'] = '将摇杆推向某个单位，然后松开即可选为目标。';
L['Toggle'] = '切换';
L['Toggle Shortcuts'] = '点按切换快捷操作';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = '如果你设备上的按钮缺失或被合并（例如触摸板的两半），请尝试其他后端。如果更改未生效，请重新连接设备或重启游戏。';
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = '关闭你不需要的功能。之后每项都可以在设置中更改。';
L['Turn on or off'] = '开启或关闭';
L['Type with the sticks and the face buttons.'] = '用摇杆和面板按键打字。';
L['Unit frames'] = '单位框架';
L['Use this gamepad'] = '使用此手柄';
L['Use this layout'] = '使用此布局';
L['Use this look'] = '使用此外观';
L['Use this preset'] = '使用此预设';
L['Use this style'] = '使用此风格';
L['Vehicle bar'] = '载具动作条';
L['What each button does on its own.'] = '每个按钮单独按下时的功能。';
L['What each button does when the modifiers are pressed in this order.'] = '按此顺序按下修饰键时，每个按钮的功能。';
L['What each button does while this is held.'] = '按住此键时，每个按钮的功能。';
L['What you can interact with is highlighted when in range.'] = '进入范围时，可互动的对象会高亮显示。';
L['Which input backend the game reads your gamepad through.'] = '游戏通过哪个输入后端读取你的手柄。';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = '按住 %s 时，高亮的按钮会执行其他操作。其余按钮保持原有绑定。';
L['With %s'] = '使用%s后';
L['Words appear as you type. Pick one to finish the word.'] = '输入时会出现候选单词。选择一个即可补全。';
L['Wrap Around Pages'] = '翻页首尾循环';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = '你的动作条分为三组。切换动作条页面会将所有按钮换到下一组。';
L['Your bars on the left, what they change to on the right.'] = '左侧是你的动作条，右侧是它们会切换成的内容。';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = '无需重新绑定，你的按钮就能显示其他法术。线缆从动作条连到它改为显示的内容，线缆上的标签说明何时切换。';
L['Your buttons will look like this'] = '你的按钮外观如下';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = '你的布局已将其中 %d 项分配到按钮上。选择一项，了解其用法并为它分配按钮。';
L['Your own angles. They match none of the three styles.'] = '你自定义的角度。与三种风格都不一致。';
L['Your own click buttons. They match neither preset.'] = '你自定义的点击键。与两种预设都不一致。';
L['Your own hold buttons. They match neither preset.'] = '你自定义的按住键。与两种预设都不一致。';
L['Your target changes.'] = '你的目标随之切换。';
L['Zoom'] = '缩放';
L['Zoom Speed'] = '缩放速度';
L['Zoom Stick'] = '缩放摇杆';
L['%s to %s'] = '%s 到 %s';
L['Add'] = '添加';
L['Apply'] = '应用';
L['Back'] = '返回';
L['Both'] = '同时按住';
L['Cast'] = '施法';
L['Combat'] = '战斗';
L['Friends'] = '友方';
L['Look'] = '外观';
L['Loot'] = '拾取';
L['Overview'] = '总览';
L['Page %d'] = '第 %d 页';
L['Release'] = '松开';
L['Select'] = '选择';
L['Settings'] = '设置';
L['Test'] = '测试';
L['Travel'] = '旅行';
