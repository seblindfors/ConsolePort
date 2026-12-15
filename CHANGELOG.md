# Changelog

## 1.2.1

### New features

- Change saved equipment sets from a controller ring. WoW Forever also gains transport stops, level guidance, a character access tracker and a Guild Bank browser.
- **Automatic Thank You Emote** is off by default. When enabled, it directs the native thank emote to an identifiable player who buffs you while solo. It keeps your target, skips parties and raids, and limits repeats from the same player for five minutes. Late aura details can identify a sender without counting a known failed attempt as a successful thank.

### World Map improvements

- **Forever** adds 25 boarding points for 12 routes across 16 maps. Inspect Alliance and neutral boats, Horde zeppelins and Forever skyships with the controller or mouse. Tooltips show the onward destination. Nearby stops share a tooltip until you zoom in. Quest markers stay above them.
- See suggested levels for 44 outdoor leveling zones, 28 dungeons and three raids. The color changes relative to your level. Check the entrance tooltip or any of the 80 interior pages. Separate minimum entry levels appear for 19 dungeons where an explicit requirement is available.
- Defeated bosses now have a distinct skull. A missing portrait uses different artwork. A shared marker changes only after both defeats are confirmed.
- The existing entrance and transport markers retain their verified artwork on Forever build 71427 when the native atlas lookup returns no information. Existing map reveal, interior browsing, floor navigation and Retail portal behavior remain available.

### Auction House improvements

- Large scans recover delayed item information and check every position before replacing saved prices. A partial response, changed dataset or cancelled scan leaves the previous valid prices available.
- Chat reports progress at each 10% milestone. Several milestones reached together share a line. At 100% the addon still has to validate the results.
- Processing can continue after the window closes while the client keeps the data accessible. If access lapses, the addon can pause and check the dataset before resuming. An expired or unverifiable scan stops safely. Selling, buying and cancelling stay under your control.

### Character progression and attunements

- **Forever** adds **Attunements** under **Champion Stats → Adventure**. Expand a route to see prerequisites, current objectives, remaining steps and available quest giver details. Progress updates as character information changes.
- Follow the faction-specific Onyxia’s Lair attunement, City of Dalaran sewer key, Blackrock Spire seal, Scholomance key and the inner prison in The Barrow Deeps. Completing a key quest and currently carrying the key are separate facts.
- Each route shows **Not Started**, **In Progress**, **Completed** or **Unknown**. Native character records take priority. A compatible, optional Questie installation can fill gaps in history, objectives or location details. A database entry alone never proves completion.

### Equipment management

- Open **Equipment Set Ring** from Smart Ring when you have saved sets, or assign a standalone binding. Browse eight sets per page with native names, icons and equipped status. The ring remembers its own selection. Press Cross to use it immediately outside combat.
- Set changes refresh both rings. A successful request alone cannot mark a set fully equipped. Missing pieces and partial swaps remain distinct.
- In Equipment Manager, select a saved row and press Triangle or your Special action. Check the name in Blizzard’s deletion dialog. Cancelling keeps the set. After deletion, focus returns to a neighboring row or New Set.

### Inventory and banking

- **Forever** offers Personal Bank and Guild Bank. Browse authorized guild tabs after visiting them, with dated snapshots, search, stack counts, rarity borders and item tooltips. The browser is read-only and checks guild identity and access. Retail keeps Warband Bank.
- Auto Loot and Priority Loot handle delayed item details, locked slots and manual visits more consistently. Smart Bag Cleanup respects manual collection. The addon distinguishes item receipt from an item disappearing from the loot window.
- Mail collection handles delayed deliveries between steps, bag limits, interrupted visits and the hidden native Open All button more reliably. An empty inbox alone cannot confirm receipt.
- Fixed the Forever inventory shortcut opening only the backpack. Improved item tooltip restoration and native input handling during inventory and reward interactions.

### Controller accessibility

- The Adventure button appears only on Champion Stats. Switching to Equipment Manager or another panel releases hidden focus and keeps the native controls clear.
- Corrected the oversized cursor animation on Forever attunement rows. Improved focus return, contextual hint cleanup and binding labels, including unmapped controls in the keyboard editor.
- Restored compatible controller paths for native dialog and pointer input, friendly targeting, Camera Back and temporary action pages on older layouts. Group Finder retains the controller listing path on Forever.
- Contextual Interact tooltips keep native Mining, Herbalism and Skinning requirements and difficulty colors where exposed. Forever can supplement missing ranks for 49 mining and 97 herbalism object IDs across 65 resource names, using effective profession skill. Skinning requires a positive skinnable signal. Details clear when the target changes.

### Stability and reliability

- Combat closes eligible windows on both clients while preserving quest transactions. Menu destinations follow the same rules regardless of how they were opened.
- Fixed small camera corrections that could stop short of the desired zoom. Improved camera restoration, stale input release, tooltip cleanup and recovery when panels or item data arrive late.
- Improved handling of character overrides, optional modules, settings restoration and controller ownership across interface changes. Existing bindings and profiles carry forward.

### VR Journal

- VR Journal correlates actions with preceding events, evidence of completion, interruption and recovery. It temporarily collects more context around a failure and can flag silent failures when the game exposes a reliable result.
- Up to 96 incident groups can survive normal saved sessions, compared with 12 samples per session earlier in stabilization. Repeated incidents share a record. Retention considers severity and preserves key context when detail must be shortened.
- Diagnostic health, interrupted operations, loss summaries and field truncation are recorded separately. Counters distinguish normal rotation from eviction and collection failures. A failing observer is isolated from other diagnostics.

### Performance

- Auction scans adjust the work per update to a time budget and reuse item information within the scan. Large offline workloads took fewer processing steps and made fewer game API calls. Server response time and available frame time still affect the total wait.
- Hidden ring effects avoid unnecessary animation starts on Forever. The expanded Journal uses bounded memory and storage, with extra processing when it collects or serializes evidence.

### Client-specific corrections

- Forever uses its own character sidebar, native equipment list, bank capabilities and controller routing. Contextual Interact can use the native range result when available. Raid and dungeon level guidance stays on Forever.
- Retail keeps its native instance maps and profession information, its own Equipment Manager layout and Warband Bank. No Forever gathering thresholds are applied to Retail.

### Known limitations

Blizzard can block automatic search after a successful Forever group listing, restrict hardware lighting when mana data is hidden, or deny protected actions. A directed emote has no delivery receipt. Server-side access, equipment swaps, live rendering and hardware effects still depend on the client. See [Known limitations](KNOWN-LIMITATIONS.md) for recording, map and access boundaries.

## 1.2.0

### Plan your leveling path on WoW Forever

Open **Talent Planner** from the active talent tree. Use the familiar specialization tabs, backgrounds, icons, arrows and tooltips to plan your next ranks. Learned ranks appear in gold and future ranks in blue. Editing a draft leaves learned talents alone.

- Add or remove points with the controller, review the numbered order and revise the plan from any future step. Save a separate plan for each character and active talent group.
- Turn on **Auto** and save to spend available points in order and continue as you level. The planner checks prerequisites and confirms each learned rank before advancing. Manual allocation remains available.

### Explore dungeons and raids on the Forever World Map

- Browse **53 entrances across 29 geographic maps**. Select an entrance to see inside before traveling, or open the map in an instance to see its interior automatically.
- Explore **80 floors and sections across 28 dungeons and three raids**, including Hyjal Summit and The Barrow Deeps. Use the native-style floor selector, zoom, pan and return to your original map view.
- Find **298 mapped encounters at 295 boss icons**. Three shared rooms list both encounters. Hover or focus a marker for names and any available status, even when browsing from outside. Defeated bosses turn grey only when encounter or lockout data supports it.
- Reveal Maps covers more Forever areas and restores exploration artwork more reliably after zone changes and map refreshes. Entrance markers stay separate from the reveal setting.

### Auction House

- On Forever, selecting a commodity price now gives the sale form time to finish loading the deposit. If the quote is missing, Post waits for valid information and checks it again before submission. You still decide when to post.
- Large market scans run in smaller batches. A late reply can finish the scan while the same Auction House visit remains open. Incomplete results leave previously saved prices intact.

### Controller navigation and gameplay

- Move through visible trainer rows, nested filters and the Train button on Forever. The Menu Ring opens Talents or Spellbook as selected, even if the other tab was open last.
- Use the controller to navigate loot history and bonus-roll prompts. The bonus prompt favors Pass so moving focus cannot spend currency.
- Improved controller clicks on native dialogs and Forever world transfer alerts, including their minimize button. Switching input modes restores pointer handling more reliably. The Addon Ring filters out ordinary map pins.
- Updated the on-screen keyboard's Send action for chat, links and slash commands. Native text and channel restrictions still apply.
- Use the contextual exit control to leave a vehicle or request an early taxi landing. Repeated presses send one landing request per flight. Temporary ability briefings on Forever can pick up actions that load late.
- In supported aiming seats, the controls for slots 11 and 12 adjust aim only when their respective slot is empty. A populated slot keeps its ability. Movement and steering recover more reliably after loading screens. Camera checks now account for zoom settling without sending extra zoom commands.
- Fixed stale range and usability tint on Retail's rotating Assisted Combat icon. Improved the Forever Toy Ring icon, equipment picker paging and low-mana warnings.

### Reliability

- Improved how controller navigation shares raid frames and action bars with Blizzard. Item click handlers now restore their original state after an error.
- VR Journal can distinguish more attempted actions from observed results and collect relevant failure details during normal play. Records remain local.
- Expanded automated checks for Retail and Forever. All 206 maintained checks passed offline. Coverage includes input, map navigation, talent planning, auction handling and existing configurations.

### What to expect

Five boss locations remain unverified and are omitted. Some alternative entrances are also unmarked. Forever interiors have no reliable live player position. Portraits can fall back to a skull, and unknown encounter status stays neutral. Some artwork and lockout transitions still need live confirmation. Low Mana lighting depends on Blizzard exposing enough mana information, even when the screen warning is visible.

## 1.1.1

- Added optional Recommended Blizzard Settings and restoration under System & Maintenance. Applying the preset requires confirmation.
- Dynamic Camera yields to native vehicle aiming seats and the Retail Lightforged Battery. The reported camera reversal still needs live confirmation.
- Improved Journal reporting for vehicle seats, map binding restoration, protected-action failures and HUD fades. Combat action-bar and map-pin failures remain under investigation.

## 1.1.0

### Controller input and navigation

- Added Hybrid Input Mode for controller and native action-bar presentation, independent keyboard and gamepad bindings, and combat-deferred presentation changes.
- Improved touchpad pointer ownership, controller mouse clicks, contextual button hints, shoulder-tab navigation and focus handling in native panels. Premade Group listing fields accept physical keyboard input without invoking the virtual keyboard or switching bar presentation.
- Fixed stale Assisted Combat highlights when the client clears a recommendation. Expanded secure bag-slot routing to cover item enhancements and consumables without a reported use spell. Above-target icons retain their native sizing.

### Rings and communication

- Added the Communication Ring, contextual phrases, local favorites and typing suggestions. Moved the Emote Ring into the Smart Ring.
- Added paged Wardrobe and Toy rings where the native collection APIs are available. Toy pages omit duplicates from other rings and retain selection. Owned toys in Travel, Utility and nested previews now use native toy usability for coloring.
- Improved remembered selections and immediate Cross activation, including independent Menu Ring memory.

### Adventure, maps and interface

- Added the Adventure dashboard and read-only Bank view, equipment upgrade indicators, optional immersive dialogue and contextual gameplay notices. The Bank view displays cached contents when the bank is closed.
- Added the independent Retail Midnight missing-portal overlay with destination tooltips, faction and quest checks, native-marker deduplication and waypoint placement where supported. The bundled inventory covers 225 entrance positions across 96 maps. Coverage of some phased and temporary routes remains incomplete.
- Improved waypoint visibility during HUD dimming, map interactions and settings organization. Added optional Questie integration for abandoned quests and marker colors on supported installations.

### Diagnostics and compatibility

- Expanded local VR Journal evidence for keyboard focus, controller clicks, item use, map input, HUD opacity and toy icon state. A dispatched action or an observed texture alone does not establish a successful gameplay outcome.
- Preserved existing Universal Guide bindings, configuration migration, profile backup and restoration across both clients.

## 1.0.0

First public ConsolePort VR package for Retail and WoW Forever. It preserves the unified controller layouts, settings migration, artwork and VR Journal.

Compared with original ConsolePort 3.3.16, this edition adds managed collection and profession rings, contextual HUD and camera behavior, controller feedback, a cosmetic second-controller companion, inventory automation, local diagnostics and cross-client configuration migration.

The release includes Forever profession discovery from the learned spellbook, native profession icons, Legacy panel shoulder navigation and pointer support for the minimap tracking dropdown. The character menu uses the native character button on Forever. VR Journal records denied battleground queue attempts as failures.
