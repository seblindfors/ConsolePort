# Known limitations · ConsolePort VR 1.2.1

## Data availability and privacy

- **Equipment sets.** The ring needs the native equipment set APIs and at least one saved set to appear in Smart Ring. Combat, missing items and client restrictions can prevent a complete swap. The equipped marker uses native wear information. Deleting a set removes the saved configuration, not the items.
- **Attunements.** The five routes describe character progress. Another player may open a door. A completed chain does not guarantee that you still have its item or can enter now. The Barrow Deeps tracker covers an inner lock. Its last handoff order and reward flag can be uncertain. Missing evidence can produce Unknown.
- **Optional Questie.** The tracker uses compatible information only after initialization. The additional character history reader is limited to Questie 12.20.0 with matching identity. QuestieDB interface 6 may supply individual objectives and unambiguous giver locations. Unsupported interfaces leave the native tracker available. The addon does not write Questie data.
- **Bank.** A dated Guild Bank snapshot reflects the last authorized observation, which can be incomplete or stale. Tabs require native access and data. A change of guild, identity or permissions can make old results unavailable.
- **Gathering.** Some objects expose no usable identity, skill or numeric rank. The Forever lookup covers 146 object IDs, not every possible variant. Skinning requires a native indication. Retail uses its own profession information.
- **Auction House.** Closing the window can interrupt access to the dataset. Continuation requires valid data in the same session. Reloads and logout end the scan. Native callbacks have no unique snapshot identifier, so checks cannot rule out every server-side change.
- **VR Journal.** The addon cannot see every protected outcome. It groups incidents and may shorten fields or evict older evidence. Extra diagnostics cost some memory, CPU time and storage. SavedVariables depend on normal client saves. An unexpected exit can lose unsaved history. Keep personal logs and account files private.

## Native actions

- **Forever Group Finder.** Controller listing can succeed even if Blizzard then blocks its automatic search. Check the active listing before trying again.
- **Automatic Thank You.** Private auras, unknown senders, casting, combat and native restrictions may prevent a directed emote. No recipient receipt is available.
- **Map updates.** The Forever guide covers the catalogued locations and routes. Newly introduced areas and encounter records may lack pins. Transport stops show destinations only. They do not predict departures or create waypoints.

## WoW Forever maps

- **Five sites in the original map catalogue lack verified coordinates.** Mana Wraith in City of Dalaran has no dependable site. The proposed Unbound Spirit positions in Blackmaw Hold fall outside the drawn room. In The Barrow Deeps, the exact positions of Ravus and Darlissa, Del'lynar Songwood and Sonya Darkhallow remain unverified. Ravus and Darlissa count as one encounter.
- **New Forever encounters.** The 71427 client adds 23 encounter records. Eighteen match existing map sites. There are no pins for Archimonde’s Fall, Torment of the Sayaad, Del'lynar Songwood, Umbrinoth or Sonya Darkhallow. Some encounter titles differ from the boss names printed on the map. A result available only by name may stay unknown.
- **Some alternative doors are unmarked.** The 53 markers cover 31 catalogued instances. Some indicate a shared approach. Separate access points remain uncertain at Gnomeregan Workshop, Maraudon, Dire Maul East, Uldaman and the route into The Barrow Deeps through Blackmaw Hold.
- **Interiors are static.** Forever does not supply a reliable player position for these maps. The addon draws no estimated player arrow. Choose the floor manually when a wing or room cannot be identified. Locations indicate areas where fights occur, including optional encounters. They do not predict whether a boss has spawned.
- **Artwork varies by client.** Six of 80 pages require in-game decoding. They include both Alcaz Prison pages and the first pages of The Drowned City, Blackmaw Hold, The Shaper's Terrace and Krol'dok Stronghold. Native portrait rendering, final alignment and clipping still need gameplay confirmation. A skull appears when a portrait is unavailable.
- **Full color alone does not mean undefeated.** A tooltip shows status only when the game supplies enough evidence. Outside the instance this requires an unambiguous active saved lockout. Missing IDs, unmatched names or restricted data can leave a boss neutral. A shared icon shows the defeated skull only when both encounters are confirmed defeated.

## Controls and game restrictions

- **Low Mana lighting** requires a readable mana threshold. Blizzard can show the on-screen pulse while withholding the value needed to turn a controller purple. Hardware feedback depends on the client and controller.
- **Automatic talent allocation** requires a saved, enabled plan, an eligible point and permission to change talents. Conflicting manual edits or an unconfirmed rank can pause progress. Review the saved sequence before resuming.
- **Auction prices** can remain out of date if the server response is late, incomplete or unavailable. A missing deposit prevents posting until a valid quote arrives. A price refresh never posts an item for you.
- **Native restrictions** still govern combat actions, chat, item use, map pins and confirmations. Offline checks cannot establish message delivery, physical feedback, every vehicle's aiming behavior or the absence of all protected-action errors.
