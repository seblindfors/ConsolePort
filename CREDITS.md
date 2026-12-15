# Credits

ConsolePort was created by Sebastian Lindfors (MunkDev) and contributors. ConsolePort VR is an independent modified distribution based on version 3.3.16. [Upstream source](https://github.com/seblindfors/ConsolePort/tree/3.3.16) · [ConsolePort on CurseForge](https://www.curseforge.com/wow/addons/console-port)

The original Artistic License 2.0 and copyright notice accompany the addon. VR modifications use the same license, with no additional restrictions. Original artwork and embedded source notices remain with the files.

| Embedded component | Credit and terms |
|---|---|
| ConsolePortNode, RelaTable, Carpenter and Tabular | Sebastian Lindfors. GPL version 2. A copy is included in ConsolePort/Libs/GPL-2.0.txt. |
| LibActionButton-1.0 and LibButtonGlow-1.0 | Hendrik Leppkes and contributors. BSD notices are in the library sources. |
| CallbackHandler-1.0 | CallbackHandler contributors. [Library and BSD license](https://www.curseforge.com/wow/addons/callbackhandler/license). |
| LibStub | Public-domain dedication and contributor list in LibStub.lua. |
| LibWoWQRCode | Sebastian Lindfors. Includes luaqrcode by Patrick Gundlach and contributors under the three-clause BSD license. |
| MountsRarity | Sören Gade. GPL version 3 or later. The source and license are in ConsolePort_Rings/Libs/MountsRarity. |

Portal location data includes [Mapzeroth](https://github.com/tr0tsky0/Mapzeroth) by tr0tsky, Suramar Telemancy by Kemayo, and Nooks and Crannies by Mulambo. The bundled data retains the MIT notice and source revision in [Geography.lua](ConsolePort_Cursor/Controller/Geography.lua).

## Forever maps and encounter data

- [OpenMap contributors](https://github.com/openmap-world/openmap/tree/c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee) provided map index data under the [MIT license](ConsolePort_Cursor/Assets/Forever/OpenMap-MIT.txt).
- [Forever Dungeon Routes by Checkov23](https://github.com/Checkov23/ForeverDungeonRoutes/tree/10e1ba4c2b507617440a3b0a7f52ecd519f7766a) provided map layouts, the five raid drawings, boss sites and creature display references. [Dungeon Crawler Forever by perweum and contributors](https://github.com/perweum/dungeon-crawler-forever/tree/fcce82687bc58c27c310a7f79cc4ff5fc6418211) provided additional boss, name and display information.
- The adapted Forever map and encounter datasets and raid drawings retain their specific GPL terms. See the [map credits and change notices](ConsolePort_Cursor/Assets/Forever/CREDITS.txt) and [GPL text](ConsolePort_Cursor/Assets/Forever/GPL-3.txt), including acknowledgements to CMaNGOS contributors and Smoergi for OneForAll. Blizzard Entertainment owns the original game data and artwork.

## Development

ConsolePort VR is an independently maintained fork of [ConsolePort](https://www.curseforge.com/wow/addons/console-port), based on [version 3.3.16](https://github.com/seblindfors/ConsolePort/tree/3.3.16) and published with permission from Sebastian Lindfors (MunkDev). Special thanks to Munk and the original ConsolePort developers and contributors.

Development, testing and documentation for ConsolePort VR include AI assistance. The upstream project and third-party components retain their original authorship and notices.

The source is available on [GitHub](https://github.com/VinnyRadev/ConsolePort-VR). ConsolePort is listed as a **Tool** relation on CurseForge. ConsolePort VR imposes no additional restrictions on its changes. Improvements can be shared with the wider ConsolePort community under the applicable licenses.

## Forever routes, progression and professions

The route and marker data use Blizzard’s [transport paths](https://wago.tools/db2/TaxiPathNode?build=1.60.1.71427), [map bounds](https://wago.tools/db2/UiMapAssignment?build=1.60.1.71427) and [atlas entries](https://wago.tools/db2/UiTextureAtlasMember?build=1.60.1.71427) as indexed by Wago.tools. The addon projects its own stop positions and uses the game’s artwork. Level references include [Blizzard’s dungeon guide](https://worldofwarcraft.blizzard.com/en-us/news/24301455), [zone recommendations](https://mobalytics.gg/wow-forever/guides/zone-map-level-ranges) and [explicit dungeon entry messages](https://wago.tools/db2/MapDifficulty?build=1.60.1.71427).

The access summaries draw on [Onyxia attunement](https://undying.app/raids/attunement/alliance), [Dalaran](https://www.wowforeveraddon.com/dungeons/city-of-dalaran/), [Seal of Ascension](https://wowfwiki.com/wiki/Seal_of_Ascension), [raid keys](https://undying.app/raids/keys) and the [Brooch of the Wardens](https://bytetavern.com/wow-forever-brooch-of-the-wardens/). Profession references include [Forever Mining](https://www.wowhead.com/forever/guide/professions/mining/overview-leveling), [Herbalism](https://maxdps.com/forever/professions/herbalism) and [resource variants](https://www.curseforge.com/wow/addons/gatherskilltooltip/files/9771712).

Thanks to the [Questie team](https://www.curseforge.com/wow/addons/questie) for quest and object metadata used to check quest steps and identify resource variants. ConsolePort VR includes its own limited tables of game IDs, skill bands and route summaries. Questie remains an optional, separately installed addon. Its implementation and database are not distributed here. Original game content belongs to Blizzard Entertainment.
