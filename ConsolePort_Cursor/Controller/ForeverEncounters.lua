-- Adapted Forever encounter sites, ConsolePort VR 1.2.0. GPL-3.0-or-later. See Assets/Forever/CREDITS.txt.
-- Page factories allocate only the visible page. Fractions use the unscaled 1002 x 668 drawing.
-- Site fields are x, y, nearest spacing, portrait ID, name, encounter IDs and optional shared encounter.
if not CPAPI.IsCamelotVersion then return end
local _,env=...
env.ForeverEncounterSites={
 [3301]=function() -- Shadowfang Keep / The Courtyard
  return "The Courtyard",{
   {0.2792,0.6045,50.00,3223,"Commander Springvale",{2751}},
   {0.6641,0.7219,50.00,524,"Rethilgore",{2748}},
  }
 end,
 [3302]=function() -- Shadowfang Keep / Dining Hall
  return "Dining Hall",{
   {0.4973,0.2387,50.00,524,"Razorclaw the Butcher",{2749}},
   {0.3006,0.768,50.00,3222,"Baron Silverlaine",{2750}},
  }
 end,
 [3304]=function() -- Shadowfang Keep / Lower Observatory
  return "Lower Observatory",{
   {0.5423,0.5291,50.00,2352,"Fenrus the Devourer",{2753}},
  }
 end,
 [3306]=function() -- Shadowfang Keep / Arugal's Chamber
  return "Arugal's Chamber",{
   {0.6803,0.3313,50.00,2353,"Archmage Arugal",{2755}},
   {0.5622,0.6259,50.00,11179,"Wolf Master Nandos",{2754}},
  }
 end,
 [3307]=function() -- Shadowfang Keep / The Wall Walk
  return "The Wall Walk",{
   {0.5639,0.5079,50.00,0,"Deathsworn Captain",{}},
   {0.5975,0.8192,50.00,522,"Odo the Blindwatcher",{2752}},
  }
 end,
 [3401]=function() -- Stormwind Stockade / Stormwind Stockade
  return "Stormwind Stockade",{
   {0.5021,0.2075,50.00,517,"Targorr the Dread",{2756}},
   {0.2192,0.2552,50.00,2149,"Dextren Ward",{2759}},
   {0.6922,0.2984,50.00,825,"Kam Deepfury",{2757}},
   {0.2873,0.4459,50.00,2142,"Bruegal Ironknuckle",{}},
   {0.7828,0.4582,50.00,3250,"Hamhock",{2758}},
   {0.8545,0.5123,50.00,1621,"Bazil Thredd",{2760}},
  }
 end,
 [3601]=function() -- Deadmines / The Deadmines
  return "The Deadmines",{
   {0.5266,0.5019,50.00,556,"Miner Johnson",{3676}},
   {0.6121,0.5957,50.00,7124,"Gilnid",{2743}},
   {0.3653,0.6173,50.00,14403,"Rhahk'Zor",{2741}},
   {0.5025,0.8664,50.00,7125,"Sneed & Sneed's Shredder",{2742}},
  }
 end,
 [3602]=function() -- Deadmines / Ironclad Cove
  return "Ironclad Cove",{
   {0.5527,0.2548,50.00,2026,"Mr. Smite",{2745}},
   {0.6055,0.3765,48.24,7113,"Captain Greenskin",{2744}},
   {0.6758,0.4012,50.00,1305,"Cookie",{2746}},
   {0.6067,0.4487,48.24,2029,"Edwin VanCleef",{2747}},
  }
 end,
 [4301]=function() -- Wailing Caverns / Wailing Caverns
  return "Wailing Caverns",{
   {0.3418,0.1332,50.00,4088,"Mutanus the Devourer",{592}},
   {0.8594,0.2855,50.00,4214,"Lord Pythas",{588}},
   {0.3057,0.3558,50.00,5126,"Kresh",{587}},
   {0.6729,0.3704,50.00,1267,"Deviate Faerie Dragon",{}},
   {0.3116,0.4421,50.00,4313,"Lady Anacondra",{585}},
   {0.5547,0.4729,50.00,4256,"Verdan the Everliving",{591}},
   {0.6153,0.5359,50.00,4215,"Lord Serpentis",{590}},
   {0.1612,0.5681,50.00,4213,"Lord Cobrahn",{586}},
   {0.9278,0.7863,50.00,4203,"Skum",{589}},
  }
 end,
 [4701]=function() -- Razorfen Kraul / Razorfen Kraul
  return "Razorfen Kraul",{
   {0.0988,0.2786,50.00,0,"Blind Hunter",{}},
   {0.6118,0.2846,43.05,0,"Razorfen Spearhide",{}},
   {0.2186,0.2965,50.00,4642,"Charlga Razorflank",{2778}},
   {0.5719,0.3085,43.05,4652,"Overlord Ramtusk",{2776}},
   {0.8743,0.4178,50.00,4644,"Death Speaker Jargba",{2775}},
   {0.4831,0.4387,50.00,0,"Earthcaller Halmgar",{}},
   {0.8074,0.515,50.00,6097,"Aggem Thorncurse",{2774}},
   {0.44,0.562,50.00,6110,"Roogug",{2773}},
   {0.0798,0.6826,50.00,2450,"Agathelos the Raging",{2777}},
  }
 end,
 [4801]=function() -- Blackfathom Deeps / The Pool of Ask'Ar
  return "The Pool of Ask'Ar",{
   {0.1119,0.3942,50.00,4979,"Lady Sarevess",{2699,2762,2915}},
   {0.545,0.5692,50.00,1773,"Gelihast",{2704,2763,2914}},
   {0.3301,0.6068,50.00,5027,"Ghamoo-ra",{2697,2761,2916}},
  }
 end,
 [4802]=function() -- Blackfathom Deeps / Moonshrine Sanctum
  return "Moonshrine Sanctum",{
   {0.3806,0.3959,50.00,12822,"Lorgus Jett",{2710,2764,2913}},
   {0.3991,0.7507,50.00,110,"Baron Aquanis",{2694}},
   {0.5245,0.7801,50.00,4939,"Twilight Lord Kelris",{2766,2825,2911}},
   {0.8593,0.865,50.00,2837,"Aku'mai",{2767,2891,2910}},
  }
 end,
 [4803]=function() -- Blackfathom Deeps / The Forgotten Pool
  return "The Forgotten Pool",{
   {0.5881,0.3077,50.00,1816,"Old Serra'kis",{2765,2912}},
  }
 end,
 [7001]=function() -- Uldaman / Hall of the Keepers
  return "Hall of the Keepers",{
   {0.2205,0.2604,50.00,11165,"Grimlok",{553}},
   {0.2655,0.3202,50.00,6059,"Galgann Firehammer",{552}},
   {0.477,0.4429,50.00,10798,"Ancient Stone Keeper",{551}},
   {0.2894,0.6,50.00,5285,"Obsidian Sentinel",{1887}},
   {0.5339,0.7242,50.00,5945,"Revelosh",{547}},
   {0.3703,0.7347,50.00,6089,"Ironaya",{549}},
   {0.5838,0.9217,50.00,5710,"The Lost Dwarves",{548}},
  }
 end,
 [7002]=function() -- Uldaman / Khaz'Goroth's Seat
  return "Khaz'Goroth's Seat",{
   {0.554,0.5093,50.00,5988,"Archaedas",{554}},
  }
 end,
 [9001]=function() -- Gnomeregan / The Hall of Gears
  return "The Hall of Gears",{
   {0.7747,0.6708,50.00,6533,"Grubbis",{2768,2925}},
  }
 end,
 [9002]=function() -- Gnomeregan / The Dormitory
  return "The Dormitory",{
   {0.7589,0.4599,50.00,5497,"Viscous Fallout",{2769,2928}},
   {0.2443,0.6798,50.00,6915,"Electrocutioner 6000",{2770,2927}},
  }
 end,
 [9003]=function() -- Gnomeregan / Launch Bay
  return "Launch Bay",{
   {0.4331,0.8811,50.00,6774,"Crowd Pummeler 9-60",{2771,2899}},
  }
 end,
 [9004]=function() -- Gnomeregan / Tinkers' Court
  return "Tinkers' Court",{
   {0.3123,0.2962,50.00,6980,"Mekgineer Thermaplugg",{2772,2940}},
   {0.277,0.6259,50.00,0,"Dark Iron Ambassador",{}},
  }
 end,
 [10902]=function() -- Sunken Temple / Sanctum of the Fallen God
  return "Sanctum of the Fallen God",{
   {0.466836,0.321133,39.77,6375,"Weaver",{487,3587}},
   {0.436941,0.360292,39.77,7553,"Dreamscythe",{486,3588}},
   {0.229018,0.407855,50.00,8053,"Avatar of Hakkar",{492,2956,3583}},
   {0.725189,0.413395,50.00,6708,"Jammal'an the Prophet & Ogom the Wretched",{488,3589}},
   {0.471516,0.785401,26.16,7975,"Morphaz",{490,3586}},
   {0.634741,0.811952,50.00,7806,"Shade of Eranikus",{493,2959,3584}},
   {0.471516,0.824559,26.16,9584,"Hazzas",{491,3585}},
  }
 end,
 [10903]=function() -- Sunken Temple / Hall of Serpents
  return "Hall of Serpents",{
   {0.441104,0.566794,50.00,7873,"Atal'alarion",{2814,2952,3582}},
  }
 end,
 [12901]=function() -- Razorfen Downs / Razorfen Downs
  return "Razorfen Downs",{
   {0.4801,0.2007,50.00,6124,"Plaguemaw the Rotting",{2781}},
   {0.5918,0.3384,50.00,7845,"Tuten'kash",{2780}},
   {0.8593,0.4491,50.00,8055,"Mordresh Fire Eye",{2782}},
   {0.4431,0.6003,50.00,7971,"Amnennar the Coldbringer",{2785}},
   {0.3473,0.6721,50.00,7864,"Glutton",{2784}},
   {0.528,0.6945,50.00,11382,"Ragglesnout",{2783}},
  }
 end,
 [18901]=function() -- Scarlet Monastery / Graveyard
  return "Graveyard",{
   {0.2207,0.5154,37.72,5230,"Fallen Champion",{}},
   {0.2402,0.5637,37.72,11396,"Bloodmage Thalnos",{2779}},
   {0.7236,0.593,50.00,2044,"Interrogator Vishas",{444}},
   {0.4287,0.6852,50.00,5231,"Ironspine",{}},
   {0.2471,0.694,50.00,5534,"Azshir the Sleepless",{}},
  }
 end,
 [18902]=function() -- Scarlet Monastery / Library
  return "Library",{
   {0.833,0.7467,50.00,5266,"Arcanist Doan",{447}},
   {0.293,0.8433,50.00,2040,"Houndmaster Loksey",{446}},
  }
 end,
 [18903]=function() -- Scarlet Monastery / Armory
  return "Armory",{
   {0.7864,0.1078,50.00,2041,"Herod",{448}},
  }
 end,
 [18904]=function() -- Scarlet Monastery / Cathedral
  return "Cathedral",{
   {0.492,0.1632,50.00,2043,"High Inquisitor Whitemane & Scarlet Commander Mograine",{450}},
   {0.5509,0.247,50.00,2605,"High Inquisitor Fairbanks",{449}},
  }
 end,
 [20901]=function() -- Zul'Farrak / Zul'Farrak
  return "Zul'Farrak",{
   {0.2207,0.1596,50.00,6433,"Sergeant Bly",{}},
   {0.2969,0.1625,20.88,6690,"Nekrum Gutchewer",{598}},
   {0.4424,0.1757,50.00,6434,"Witch Doctor Zum'rah",{597}},
   {0.315,0.178,20.88,6441,"Shadowpriest Sezz'ziz",{599}},
   {0.5429,0.2664,50.00,6696,"Theka the Martyr",{596}},
   {0.6445,0.2738,50.00,7353,"Antu'sul",{595}},
   {0.4248,0.3338,50.00,6439,"Chief Ukorz Sandscalp & Ruuzlu",{600}},
   {0.2949,0.3807,24.89,6685,"Hydromancer Velratha",{593}},
   {0.3125,0.407,22.83,7271,"Gahz'rilla",{594}},
   {0.5215,0.4231,50.00,9293,"Zerillis",{}},
   {0.2959,0.4304,22.83,9292,"Dustwraith",{}},
   {0.456,0.549,50.00,9291,"Sandarr Dunereaver",{}},
  }
 end,
 [22902]=function() -- Blackrock Spire / Lower • Skitterweb Tunnels
  return "Lower • Skitterweb Tunnels",{
   {0.5234,0.549,50.00,0,"Mor Grayhoof",{3761},"War Master Voone",{269}},
   {0.555,0.6977,50.00,9732,"Shadow Hunter Vosh'gajin",{268}},
   {0.6445,0.7233,26.20,0,"Crystal Fang",{}},
   {0.6211,0.7408,26.20,9929,"Mother Smolderweb",{270}},
  }
 end,
 [22903]=function() -- Blackrock Spire / Lower • Hordemar City
  return "Lower • Hordemar City",{
   {0.3691,0.5652,23.10,0,"Spirestone Battle Lord, Spirestone Lord Magus",{}},
   {0.4966,0.5771,50.00,0,"Spirestone Butcher",{}},
   {0.3857,0.5892,23.10,11565,"Highlord Omokk",{267}},
  }
 end,
 [22904]=function() -- Blackrock Spire / Lower • Hall of Blackhand
  return "Lower • Hall of Blackhand",{
   {0.4508,0.5452,42.38,11583,"Urok Doomhowl",{271}},
   {0.4552,0.6083,42.38,0,"Bannok Grimaxe",{}},
  }
 end,
 [22905]=function() -- Blackrock Spire / Lower • Halycon's Lair
  return "Lower • Halycon's Lair",{
   {0.3415,0.6861,50.00,0,"Ghok Bashguud",{}},
   {0.3948,0.793,35.06,9564,"Gizrul the Slavener",{273}},
   {0.3782,0.8392,35.06,9567,"Halycon",{274}},
   {0.5394,0.8432,50.00,9738,"Quartermaster Zigris",{272}},
  }
 end,
 [22906]=function() -- Blackrock Spire / Lower • Chamber of Battle
  return "Lower • Chamber of Battle",{
   {0.5758,0.6093,50.00,8711,"Overlord Wyrmthalak",{275}},
  }
 end,
 [22908]=function() -- Blackrock Spire / Upper • Hall of Binding
  return "Upper • Hall of Binding",{
   {0.374024,0.175941,50.00,2172,"Pyroguard Emberseer",{3062}},
   {0.617794,0.477492,50.00,9581,"Solakar Flamewreath",{}},
  }
 end,
 [22909]=function() -- Blackrock Spire / Upper • Blackrock Stadium
  return "Upper • Blackrock Stadium",{
   {0.262222,0.364417,50.00,0,"Goraluk Anvilcrack",{}},
   {0.321138,0.367988,50.00,9686,"Jed Runewatcher",{}},
   {0.477013,0.372795,50.00,9778,"Warchief Rend Blackhand & Gyth",{3063}},
   {0.683976,0.448466,50.00,10193,"The Beast",{3068}},
   {0.698945,0.535536,50.00,14308,"Lord Valthalak",{3070}},
   {0.287492,0.711736,50.00,10115,"General Drakkisath",{3069}},
  }
 end,
 [23001]=function() -- Blackrock Depths / Detention Block
  return "Detention Block",{
   {0.6339,0.2069,50.00,8704,"Fineous Darkvire",{234}},
   {0.5636,0.3093,50.00,1204,"Lord Incendius",{232}},
   {0.2532,0.5258,50.00,12162,"Bael'Gar",{235}},
   {0.5285,0.5815,50.00,9212,"Houndmaster Grebmar",{229}},
   {0.5089,0.6547,49.74,9329,"Ring of Law",{230},"Theldren",{3758}},
   {0.5576,0.6691,49.74,5781,"Lord Roccor",{228}},
   {0.4757,0.921,50.00,8761,"High Interrogator Gerstahn",{227}},
  }
 end,
 [23002]=function() -- Blackrock Depths / Shadowforge City
  return "Shadowforge City",{
   {0.9165,0.1145,21.10,8807,"Emperor Dagran Thaurissan",{2790}},
   {0.8032,0.1159,50.00,12162,"Magmus",{244}},
   {0.915,0.146,21.10,8705,"Princess Moira Bronzebeard",{2789}},
   {0.5357,0.2446,50.00,8687,"The Seven",{243}},
   {0.4761,0.3441,50.00,0,"Panzor the Invincible",{}},
   {0.5415,0.4832,50.00,8329,"Ambassador Flamelash",{242}},
   {0.5283,0.6208,33.20,8177,"Phalanx",{239}},
   {0.4961,0.6325,24.98,8667,"Ribbly Screwspigot",{240}},
   {0.3628,0.6456,50.00,8759,"Golem Lord Argelmach",{237}},
   {0.4775,0.6574,24.98,8652,"Plugger Spazzring",{241}},
   {0.6025,0.6603,13.91,9089,"Warder Stilgiss & Verek",{233}},
   {0.5132,0.6735,32.31,8658,"Hurley Blackbreath",{238}},
   {0.6113,0.6764,13.91,0,"The Vault / Watchman Doomgrip",{2791}},
   {0.3648,0.833,50.00,8756,"General Angerforge",{236}},
   {0.5405,0.9677,50.00,8762,"Pyromancer Loregrain",{231}},
  }
 end,
 [24901]=function() -- Onyxia's Lair / Onyxia's Lair
  return "Onyxia's Lair",{
   {0.6724,0.3099,50.00,8570,"Onyxia",{1084}},
  }
 end,
 [28902]=function() -- Scholomance / Chamber of Summoning
  return "Chamber of Summoning",{
   {0.4854,0.1054,50.00,7534,"Kirtonos the Herald",{2805}},
   {0.4443,0.6325,50.00,10248,"Marduk Blackpool",{2809}},
   {0.5273,0.7613,50.00,2606,"Vectus",{2813}},
  }
 end,
 [28903]=function() -- Scholomance / The Upper Study
  return "The Upper Study",{
   {0.542,0.1391,50.00,11073,"Jandice Barov",{2804}},
   {0.7236,0.224,50.00,11492,"Lorekeeper Polkelt",{2808}},
   {0.8887,0.4612,50.00,10901,"Doctor Theolen Krastinov",{2802}},
   {0.3174,0.6033,24.87,0,"Death Knight Darkreaver",{}},
   {0.3223,0.6398,24.87,12073,"Rattlegore",{2811}},
   {0.7266,0.7072,50.00,11069,"Instructor Malicia",{2803}},
  }
 end,
 [28904]=function() -- Scholomance / Headmaster's Study
  return "Headmaster's Study",{
   {0.6729,0.1537,50.00,11835,"Lady Illucia Barov",{2806}},
   {0.6914,0.2928,50.00,11070,"Darkmaster Gandling",{2801}},
   {0.792,0.3016,50.00,11072,"Lord Alexei Barov",{2807}},
   {0.6748,0.4861,50.00,10433,"The Ravenian",{2812}},
   {0.4238,0.7965,22.30,16020,"Kormok",{3055}},
   {0.4043,0.8126,22.30,7919,"Ras Frostwhisper",{2810}},
  }
 end,
 [32901]=function() -- Stratholme / Crusader's Square
  return "Crusader's Square",{
   {0.731,0.179,50.00,10771,"The Unforgiven",{472}},
   {0.35,0.2511,50.00,571,"Timmy the Cruel",{474}},
   {0.6056,0.3231,50.00,10482,"Hearthsinger Forresten",{473}},
   {0.708,0.396,50.00,10669,"Postmaster Malown",{2798}},
   {0.2984,0.4102,50.00,0,"Malor the Zealous",{476}},
   {0.078,0.46,46.36,10637,"Crimson Hammersmith",{2796}},
   {0.0382,0.4954,46.36,10674,"Cannon Master Willey",{475}},
   {0.5728,0.6518,35.20,2606,"Skul",{2799}},
   {0.5728,0.7045,35.20,0,"Ezra Grimm",{2797}},
   {0.2774,0.7397,50.00,10544,"Archivist Galford",{477}},
   {0.2047,0.8205,50.00,10545,"Balnazzar",{478},"Jarien and Sothos",{3760}},
  }
 end,
 [32902]=function() -- Stratholme / The Gauntlet
  return "The Gauntlet",{
   {0.5684,0.1537,50.00,10433,"Magistrate Barthilas",{482}},
   {0.4531,0.1959,50.00,12818,"Ramstein the Gorger",{483}},
   {0.391,0.203,50.00,10729,"Baron Rivendare",{484}},
   {0.677,0.2135,50.00,10546,"Maleki the Pallid",{481}},
   {0.5751,0.4578,50.00,9793,"Nerub'enkan",{480}},
   {0.7415,0.4578,32.89,10698,"Baroness Anastari",{479}},
   {0.72,0.495,32.89,775,"Black Guard Swordsmith",{2795}},
   {0.6641,0.5105,50.00,7856,"Stonespine",{2800}},
  }
 end,
 [34901]=function() -- Maraudon / Caverns of Maraudon
  return "Caverns of Maraudon",{
   {0.3575,0.098,50.00,11172,"Noxxion",{422}},
   {0.4746,0.1884,50.00,9418,"Veng",{}},
   {0.1663,0.3392,50.00,12389,"Razorlash",{423}},
   {0.5075,0.5233,50.00,9441,"Maraudos",{}},
   {0.2361,0.6305,50.00,0,"Meshlok the Harvester",{}},
   {0.3773,0.7011,50.00,12334,"Lord Vyletongue",{424}},
  }
 end,
 [34902]=function() -- Maraudon / Zaetar's Grave
  return "Zaetar's Grave",{
   {0.2456,0.1385,50.00,12350,"Celebras the Cursed",{425}},
   {0.4125,0.4822,50.00,12293,"Landslide",{426}},
   {0.5384,0.6666,50.00,7125,"Tinkerer Gizlock",{427}},
   {0.2545,0.7894,50.00,12292,"Princess Theradras",{429}},
   {0.4124,0.8145,50.00,13589,"Rotgrip",{428}},
  }
 end,
 [38901]=function() -- Ragefire Chasm / Ragefire Chasm
  return "Ragefire Chasm",{
   {0.4072,0.5737,50.00,7970,"Taragaman the Hungerer",{2733}},
   {0.6953,0.6484,50.00,11611,"Oggleflint",{2732}},
   {0.3418,0.8167,50.00,11429,"Jergosh the Invoker",{2734}},
   {0.4199,0.8635,50.00,2007,"Bazzalan",{2735}},
  }
 end,
 [42901]=function() -- Dire Maul / North • Gordok Commons
  return "North • Gordok Commons",{
   {0.3164,0.2648,26.43,11583,"King Gordok",{368}},
   {0.32,0.304,26.43,11537,"Cho'Rush the Observer",{367}},
   {0.3174,0.4998,50.00,11564,"Captain Kromcrush",{366}},
   {0.2615,0.5566,50.00,11561,"Guard Slip'kik",{365}},
   {0.6078,0.6808,50.00,11545,"Stomper Kreeg",{363}},
   {0.6946,0.7571,50.00,11561,"Guard Mol'dar",{362}},
   {0.495,0.7781,50.00,11561,"Guard Fengus",{364}},
  }
 end,
 [42902]=function() -- Dire Maul / West • Capital Gardens
  return "West • Capital Gardens",{
   {0.3318,0.531,50.00,14383,"Tendris Warpwood",{350}},
   {0.202,0.8124,50.00,11270,"Illyanna Ravenoak",{347}},
  }
 end,
 [42903]=function() -- Dire Maul / West • Court of the Highborne
  return "West • Court of the Highborne",{
   {0.3221,0.1426,50.00,11250,"Tsu'zee",{2794}},
   {0.2938,0.4365,50.00,14384,"Magister Kalendris",{348}},
  }
 end,
 [42904]=function() -- Dire Maul / West • Prison of Immol'Thar
  return "West • Prison of Immol'Thar",{
   {0.5988,0.2347,50.00,11256,"Prince Tortheldrin",{361}},
   {0.3477,0.5727,24.85,14173,"Immol'thar",{349}},
   {0.36,0.605,24.85,14556,"Lord Hel'nurath",{2793}},
  }
 end,
 [42905]=function() -- Dire Maul / East • Warpwood Quarter
  return "East • Warpwood Quarter",{
   {0.7577,0.448,50.00,7552,"Pusillin",{2792}},
   {0.4264,0.4821,50.00,14378,"Lethtendris",{345}},
  }
 end,
 [42906]=function() -- Dire Maul / East • The Shrine of Eldretharr
  return "East • The Shrine of Eldretharr",{
   {0.5584,0.2842,15.49,14416,"Alzzin the Wildshaper",{346}},
   {0.5437,0.2914,15.49,0,"Isalien",{3759}},
   {0.5333,0.7152,42.18,5489,"Hydrospawn",{344}},
   {0.5716,0.7414,42.18,11335,"Zevrim Thornhoof",{343}},
  }
 end,
 [295901]=function() -- City of Dalaran / City of Dalaran
  return "City of Dalaran",{
   {0.432524,0.222278,50.00,130061,"Shade of the Archmage",{3303}},
   {0.553605,0.314894,50.00,129954,"Unstable Sentinel",{3302}},
   {0.616613,0.347442,50.00,0,"Mana Elemental / Arcanic Enigma",{3301}},
   {0.512537,0.467386,50.00,129894,"Fel Ancient",{3299}},
   {0.474248,0.652495,50.00,129895,"Mana Devourer",{3300}},
   {0.586995,0.671356,50.00,129891,"Arcane Anomaly",{3298}},
  }
 end,
 [295902]=function() -- City of Dalaran / The Underbelly
  return "The Underbelly",{
   {0.437271,0.693166,50.00,145787,"Atrexis the Grave Knight",{3311}},
   {0.654019,0.736871,50.00,130235,"Lyn the Ignored",{3310}},
  }
 end,
 [297001]=function() -- The Drowned City / The Drowned City
  return "The Drowned City",{
   {0.517388,0.36287,23.16,0,"Pyromancer Braxton",{}},
   {0.539713,0.371843,23.16,142144,"Captain Dreadrise",{3476}},
   {0.47623,0.498348,50.00,143835,"Zin'aka",{}},
   {0.38024,0.52919,50.00,0,"Deathless Marrow / Deathless Guardians",{3478}},
   {0.266745,0.532475,50.00,142286,"Min'loth the Serpent",{3479}},
   {0.667191,0.534847,50.00,144475,"Zul'Alai",{3474}},
   {0.574988,0.593744,50.00,144023,"Gill",{}},
   {0.504281,0.681044,50.00,144487,"Var'Taka",{3475}},
  }
 end,
 [297002]=function() -- The Drowned City / Ataal'Byzal
  return "Ataal'Byzal",{
   {0.6719,0.5578,50.00,129945,"Primeval Elemental",{3511}},
  }
 end,
 [297401]=function() -- Blackmaw Hold / Blackmaw Hold
  return "Blackmaw Hold",{
   {0.599295,0.581343,50.00,130427,"Bonesnout the Unbroken",{3322}},
   {0.617849,0.670819,50.00,0,"Moontouched Wanderer",{}},
   {0.442985,0.680164,50.00,130432,"Impaan the Imprisoner",{3316}},
  }
 end,
 [297402]=function() -- Blackmaw Hold / Festering Grotto
  return "Festering Grotto",{
   {0.2344,0.4773,50.00,140708,"Withermaw",{3315}},
  }
 end,
 [297404]=function() -- Blackmaw Hold / Depths of the Elders
  return "Depths of the Elders",{
   {0.4307,0.3529,50.00,130440,"Elder Shaman Bloodmane",{3327}},
  }
 end,
 [297405]=function() -- Blackmaw Hold / Depths of the Burrow
  return "Depths of the Burrow",{
   {0.5645,0.3514,50.00,130436,"Blackmaw Behemoth",{3323}},
  }
 end,
 [297406]=function() -- Blackmaw Hold / Depths of Forbidden Magic
  return "Depths of Forbidden Magic",{
   {0.582,0.5681,50.00,130447,"Varrox Bleakhoof",{3334}},
   {0.5967,0.6501,50.00,0,"Gortek the Apprentice",{}},
  }
 end,
 [298101]=function() -- Hyjal Summit / Hyjal Summit
  return "Hyjal Summit",{
   {0.4672,0.3429,50.00,0,"Old Gloomlurker",{3338}},
   {0.7824,0.5068,50.00,0,"Sylvestris Dusksong",{3340}},
   {0.4055,0.5086,50.00,0,"Bandalar",{3337}},
   {0.5548,0.5092,50.00,0,"Ancient of Decay",{3344}},
   {0.6609,0.5094,50.00,0,"Time-Lost Battalion",{3339}},
   {0.3507,0.6598,50.00,0,"Anara Chillwind",{3341}},
   {0.2215,0.7984,50.00,0,"Tracker Stillwind",{3343}},
   {0.2981,0.8386,50.00,0,"Elder Minderel",{3342}},
  }
 end,
 [298102]=function() -- Hyjal Summit / The Undergrove
  return "The Undergrove",{
   {0.3702,0.373,50.00,0,"Gharalis the Abyssal",{3345}},
   {0.7478,0.739,50.00,0,"Kathris the Haunted",{3346}},
  }
 end,
 [298103]=function() -- Hyjal Summit / The Rootspire
  return "The Rootspire",{
   {0.2497,0.5332,50.00,0,"Nythus the Dreambound",{3348}},
   {0.3786,0.5433,50.00,0,"Council of Thorns",{3347}},
  }
 end,
 [298104]=function() -- Hyjal Summit / Dreambound Pinnacle
  return "Dreambound Pinnacle",{
   {0.498,0.8298,50.00,0,"The Wild King",{3349}},
  }
 end,
 [299401]=function() -- Alcaz Prison / Alcaz Prison
  return "Alcaz Prison",{
   {0.2461,0.1449,50.00,140092,"The Questioner",{3415}},
   {0.6504,0.3367,50.00,7914,"Overseer Wrex",{3403}},
   {0.3389,0.6881,50.00,4973,"Tidemistress Ca'zass",{3410}},
  }
 end,
 [299402]=function() -- Alcaz Prison / Maximum Security
  return "Maximum Security",{
   {0.3809,0.5344,50.00,2317,"Katerina the Cleaner",{3418}},
   {0.4199,0.6237,50.00,0,"Commander Folkar",{}},
   {0.6582,0.7086,50.00,6374,"Zarla Ober / Blazeroar",{3409}},
  }
 end,
 [299801]=function() -- Excavation Site: Wetlands / Excavation Site: Wetlands
  return "Excavation Site: Wetlands",{
   {0.109653,0.380357,50.00,9010,"Highland Horror",{3644}},
   {0.555679,0.402057,50.00,144209,"Saltspine",{3480}},
   {0.33599,0.472746,50.00,144210,"Shadetooth",{3481}},
   {0.35481,0.648408,50.00,144224,"Relic Guardian",{3482}},
  }
 end,
 [299901]=function() -- Ruins of Lordaeron / Ruins of Lordaeron
  return "Ruins of Lordaeron",{
   {0.40432,0.358643,50.00,144170,"Bjork",{3412}},
   {0.345039,0.383286,50.00,139050,"Lordaeron Captain",{3408}},
   {0.697149,0.401702,50.00,144189,"Witherfang",{3353}},
   {0.410054,0.51833,50.00,138667,"The Abandoned",{3357}},
   {0.464597,0.615777,50.00,144175,"Rath'mael",{3354}},
   {0.378472,0.636117,50.00,139455,"Viktor the Vile",{3411}},
   {0.587041,0.691278,50.00,144188,"The Baron / The Butcher",{3355}},
  }
 end,
 [300101]=function() -- The Shaper's Terrace / The Shaper's Terrace
  return "The Shaper's Terrace",{
   {0.205727,0.13954,50.00,143122,"Snowtalon",{3597}},
   {0.558272,0.263776,50.00,147098,"Vitrix",{3600}},
   {0.658232,0.331734,50.00,143039,"Izha'Rel and Tor'Rel / Ravasaur Hunters",{3499}},
   {0.255699,0.362339,50.00,142989,"Titanosaur",{3498}},
   {0.745144,0.506738,50.00,143832,"Nanaya",{3502}},
   {0.837183,0.529544,50.00,144515,"Direhorn Matriarch",{3507}},
   {0.488162,0.560732,20.99,143063,"Bolt",{3505}},
   {0.237958,0.570475,50.00,143035,"Cinder",{3503}},
   {0.471343,0.579473,20.99,144511,"Venomridge",{3501}},
   {0.659966,0.63444,50.00,144514,"Thunderhoof",{3500}},
   {0.927841,0.795638,50.00,143129,"King Op",{3504}},
  }
 end,
 [303901]=function() -- Krol'dok Stronghold / Krol'dok Stronghold
  return "Krol'dok Stronghold",{
   {0.676692,0.162332,50.00,0,"Overlord Mugg / Overseer Mugg",{3451}},
   {0.606307,0.451455,50.00,14424,"Bossman Toof",{}},
   {0.668407,0.490322,50.00,144671,"Tunk",{}},
   {0.62194,0.552779,50.00,0,"War Handler Ashka / Handler Ashka",{3453}},
   {0.37936,0.569891,50.00,141215,"Nar'gurk",{3449}},
   {0.415443,0.709923,50.00,141219,"Twilight Commander Zarmok",{3452}},
   {0.300429,0.729186,50.00,141217,"Slavecrusher Grox",{3450}},
  }
 end,
 [305201]=function() -- The Barrow Deeps / The Barrow Deeps
  return "The Barrow Deeps",{
   {0.44,0.2482,50.00,0,"Khalith the Dreadspinner",{3489}},
   {0.3127,0.3849,50.00,0,"Well of Sorrow",{3483}},
   {0.5534,0.5054,50.00,0,"Amethrax",{3484}},
   {0.4566,0.5207,50.00,0,"Chillhowl",{3491}},
   {0.5754,0.7594,50.00,0,"Elder Tangleclaw",{3486}},
  }
 end,
 [306501]=function() -- The Hall of Thanes / The Hall of Thanes
  return "The Hall of Thanes",{
   {0.504236,0.173849,50.00,142837,"Durgen Dirgehammer",{3496}},
   {0.711932,0.475699,50.00,1070,"Magmatus / Infurnus",{3495}},
   {0.508637,0.517852,50.00,142840,"Plunder",{3494}},
   {0.504401,0.661397,50.00,142826,"Faldrim Anvilmar",{3493}},
  }
 end,
}
env.ForeverEncounterCounts={
 [3301]=2,[3302]=2,[3304]=1,[3306]=2,[3307]=2,
 [3401]=6,
 [3601]=4,[3602]=4,
 [4301]=9,
 [4701]=9,
 [4801]=3,[4802]=4,[4803]=1,
 [7001]=7,[7002]=1,
 [9001]=1,[9002]=2,[9003]=1,[9004]=2,
 [10902]=7,[10903]=1,
 [12901]=6,
 [18901]=5,[18902]=2,[18903]=1,[18904]=2,
 [20901]=12,
 [22902]=4,[22903]=3,[22904]=2,[22905]=4,[22906]=1,[22908]=2,[22909]=6,
 [23001]=7,[23002]=15,
 [24901]=1,
 [28902]=3,[28903]=6,[28904]=6,
 [32901]=11,[32902]=8,
 [34901]=6,[34902]=5,
 [38901]=4,
 [42901]=7,[42902]=2,[42903]=2,[42904]=3,[42905]=2,[42906]=4,
 [295901]=6,[295902]=2,
 [297001]=8,[297002]=1,
 [297401]=3,[297402]=1,[297404]=1,[297405]=1,[297406]=2,
 [298101]=8,[298102]=2,[298103]=2,[298104]=1,
 [299401]=3,[299402]=3,
 [299801]=4,
 [299901]=7,
 [300101]=11,
 [303901]=7,
 [305201]=5,
 [306501]=4,
}
