# ConsolePort VR 1.2.1

Play World of Warcraft Retail and WoW Forever with a controller. Use context-sensitive action rings, a controller cursor and an on-screen keyboard alongside native game interfaces. Version 1.2.1 adds controller equipment management and brings transport routes, level guidance, attunements and guild storage to WoW Forever.

[Download on CurseForge](https://www.curseforge.com/wow/addons/consoleport-vr) · [What's new](CHANGELOG.md) · [Known limitations](KNOWN-LIMITATIONS.md) · [Credits](CREDITS.md)

## Switch equipment sets with the controller

Save a set in Blizzard’s Equipment Manager. Open **Smart Ring → Equipment Set Ring** or assign the ring its own binding. Browse eight sets per page. Press **Cross** to equip the highlighted set outside combat. The ring remembers your selection. Check the equipped indicator after a swap, especially if gear is missing.

To remove a set, select its row in **Equipment Manager** and press **Triangle / Special**. Check the name in the native confirmation window. Cancel to keep it. After deletion the list and both rings refresh.

## Find your next objective on WoW Forever

Open **Champion Stats → Adventure** and scroll to **Attunements**. Press Cross to expand a route or collapse its details. The tracker covers Onyxia’s Lair, City of Dalaran, Blackrock Spire, Scholomance and the prison inside The Barrow Deeps. It uses native character information first. Optional Questie support can add missing progress or quest details.

Choose **Bank** for Personal Bank or Guild Bank. Visit a guild tab you can view to update its dated snapshot. You can search and inspect items here. Use the native bank for transactions. Retail retains Warband Bank.

On the World Map, inspect a boat, zeppelin or skyship for its destination. Suggested levels change color as you level. For example, The Deadmines shows a recommended range of 17–26 and a separate minimum of 10. A suggested range is guidance, while entry is controlled by the game.

## While you play

- **Auction House** reports each tenth of a scan in chat. Wait for validation after 100%. If the client loses the auction data, the last good prices remain available.
- **Gathering** requirements appear in the Interact tooltip when reliable information is available. The addon uses profession skill and the game’s difficulty coloring.
- **Automatic Thank You Emote** is optional and off by default. It thanks eligible players who buff you while solo, without changing your target. It skips groups and limits repeat thanks to the same player.
- **VR Journal** keeps a bounded local history of incidents and recoveries. It records uncertainty when a result cannot be observed.

## Plan your talents on WoW Forever

Open your active talent tree and choose **Talent Planner**. The planner uses the familiar specialization tabs, talent art and prerequisite arrows. Use the controller to select a talent and add a planned rank. **Remove** takes away a future point. Select a numbered future step twice to edit the sequence from that point onward.

**Save** stores the plan for this character and active talent group. **Cancel** discards your draft. Editing does not spend points. Turn on **Auto** and save only when you want the planner to spend available points and continue as you level. It checks each learned rank before moving to the next step.

## Browse the Forever World Map

Select one of **53 entrance markers across 29 geographic maps** to browse the interior before you travel. Open the map inside a supported instance for automatic selection. The same World Map covers **31 playable instances and 80 floors or sections**.

**295 icons mark 298 encounters**. Select or hover over a portrait or skull to see the boss name. Three shared sites list two encounters each. A confirmed defeat replaces the portrait with a distinct skull. Unknown status has no label.

| Default control | On the interior map |
|---|---|
| D-pad Left, Right or Down at full view | Browse boss markers and their tooltips |
| D-pad Up from a marker | Return focus to the map |
| Cross / Square | Zoom in / out |
| D-pad while zoomed | Pan |
| Triangle / Special | Open the floor selector |
| Circle / Back | Return to the geographic map |

Your configured equivalents still apply. Mouse hover, wheel zoom and dragging are also available. The interior maps use fixed locations. They do not show a live player position.

## Install or upgrade

1. Close the game and back up your Interface/AddOns and WTF folders.
2. Extract **ConsolePort-VR-1.2.1-Retail-Forever.zip** directly into the target client's Interface/AddOns folder. Replace the nine existing ConsolePort module folders when upgrading. The main manifest should be at `Interface/AddOns/ConsolePort/ConsolePort.toc`.
3. Enable ConsolePort VR at character selection. Open **Settings → Guide** to review your layout. Use the same ZIP for both clients.

Upgrading from 1.2.0 keeps your compatible settings, bindings, profiles, custom rings and VR Journal history. Leave your WTF folder in place. The original ConsolePort and ConsolePort VR share folder names. Install one edition per client.

A fresh install supplies the built-in Universal Guide layout. Reset restores those defaults. **Empty** clears regular gameplay assignments and applies the Guide defaults. You do not need to reset anything to upgrade.

## Everyday controls

- **Universal Guide** keeps 128 controller assignment slots. The on-screen keyboard, button hints, controller cursor and touchpad support help you move between gameplay and menus.
- **Smart Ring and Menu Ring** remember their selections independently. Reach professions, mounts, pets, travel, consumables, emotes and Smart Communication from the Smart Ring. The Wardrobe and Toy rings page through supported collections. Toys assigned to other rings stay there.
- **Hybrid Input Mode** switches between controller and native action bars while keeping keyboard and gamepad bindings independent. Changes that require leaving combat wait until the game permits them.
- **Dynamic HUD and Dynamic Camera** respond to your activities. Dynamic Controller Lighting and Vibration are independent options on compatible hardware. The minimap can display the battery level reported by the game.
- **VR Companion** lets a second controller move a cosmetic companion independently while the primary controller plays the character.
- **Adventure and Bank** show supported progression and the last bank contents the addon observed. Stored bank information can be older than the live inventory.
- **Retail Midnight** keeps Blizzard's native dungeon maps. Show Missing Portals adds supported portal locations independently of Reveal Maps, with waypoints where allowed.
- **Character Synchronization, Export and Import** help move compatible settings between characters or clients. Recommended Blizzard Settings is optional and includes a restore option. VR Journal stores diagnostic history locally.

## Compatibility

The release profiles are Retail 12.1.7 and WoW Forever 1.60.1, including the 71427 map artwork update. The package targets Retail interfaces 120107, 120105 and 120100 and Forever interface 16001. Controller support depends on what the game detects. DualSense button names appear in examples. Hardware-specific features require support from the game and device. Optional Questie integration requires a compatible Questie installation.

### What to expect

Some boss locations remain unverified, and new encounter records may lack pins. Some alternative entrances are also unmarked. Forever interiors have no reliable live player position. Portraits can fall back to a skull, and unknown encounter status stays neutral. Some artwork and lockout transitions still need live confirmation. Low Mana lighting depends on Blizzard exposing enough mana information, even when the screen warning is visible.

See [known limitations](KNOWN-LIMITATIONS.md) for affected locations and [the changelog](CHANGELOG.md) for Auction House, controller and compatibility improvements.

## Credits and development

ConsolePort VR is an independently maintained fork of [ConsolePort](https://www.curseforge.com/wow/addons/console-port), based on [version 3.3.16](https://github.com/seblindfors/ConsolePort/tree/3.3.16) and published with permission from Sebastian Lindfors (MunkDev). Special thanks to Munk and the original ConsolePort developers and contributors.

Development, testing and documentation for ConsolePort VR include AI assistance. The upstream project and third-party components retain their original authorship and notices.

The source is available on [GitHub](https://github.com/VinnyRadev/ConsolePort-VR). ConsolePort is listed as a **Tool** relation on CurseForge. ConsolePort VR imposes no additional restrictions on its changes. Improvements can be shared with the wider ConsolePort community under the applicable licenses.

See the [Artistic License 2.0](LICENSE.md) and [third-party credits](CREDITS.md) for the applicable terms. Thank you to the Forever map and data contributors, including Checkov23, OpenMap contributors and perweum.
