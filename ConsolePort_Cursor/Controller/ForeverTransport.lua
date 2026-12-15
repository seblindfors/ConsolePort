-- Forever build 71346. Projected stop centres and directed services.
if not CPAPI.IsCamelotVersion then return end
local _,env=...
-- Normalized position, departure, next stop title, atlas affinity, onward stop, TaxiPath ID.
env.TransportSites={
 [1411]={ -- Durotar
  {0.5047398,0.1269445,"Orgrimmar","Zeppelin to Grom'gol Base Camp","horde",nil,285},
  {0.5097962,0.1390713,"Orgrimmar","Zeppelin to Undercity","horde",nil,302},
 },
 [1412]={ -- Mulgore
  {0.3432868,0.2605252,"Skywatcher Plateau","Skyship to Valanaar","horde",nil,11457},
 },
 [1413]={ -- The Barrens
  {0.6379504,0.3875098,"Ratchet","Boat to Booty Bay","neutral",nil,241},
 },
 [1416]={ -- Alterac Mountains
  {0.1282583,0.5117141,"Dalaran","Skyship to Valanaar","alliance",nil,11398},
 },
 [1420]={ -- Tirisfal Glades
  {0.6192130,0.5891788,"Undercity","Zeppelin to Grom'gol Base Camp","horde",nil,301},
  {0.6064366,0.5892527,"Undercity","Zeppelin to Orgrimmar","horde",nil,302},
 },
 [1424]={ -- Hillsbrad Foothills
  {0.5066873,0.7043505,"Southshore","Boat to Auberdine","alliance","Menethil Harbor",11167},
 },
 [1434]={ -- Stranglethorn Vale
  {0.2566844,0.7308119,"Booty Bay","Boat to Ratchet","neutral",nil,241},
  {0.3117365,0.3044683,"Grom'gol Base Camp","Zeppelin to Orgrimmar","horde",nil,285},
  {0.3148279,0.2910419,"Grom'gol Base Camp","Zeppelin to Undercity","horde",nil,301},
 },
 [1437]={ -- Wetlands
  {0.0474499,0.6375722,"Menethil Harbor","Boat to Theramore Isle","alliance",nil,292},
  {0.0448602,0.5665518,"Menethil Harbor","Boat to Southshore","alliance","Auberdine",11167},
 },
 [1438]={ -- Teldrassil
  {0.5481261,0.9721510,"Rut'theran Village","Boat to Auberdine","alliance",nil,293},
 },
 [1439]={ -- Darkshore
  {0.3331054,0.3982351,"Auberdine","Boat to Rut'theran Village","alliance",nil,293},
  {0.3234482,0.4413246,"Auberdine","Boat to Menethil Harbor","alliance","Southshore",11167},
  {0.3052561,0.4087911,"Auberdine","Boat to Stormwind Harbor","alliance",nil,11616},
 },
 [1444]={ -- Feralas
  {0.3100774,0.3951023,"Feathermoon Stronghold","Boat to Forgotten Coast","alliance",nil,303},
  {0.4312656,0.4275857,"Forgotten Coast","Boat to Feathermoon Stronghold","alliance",nil,303},
 },
 [1445]={ -- Dustwallow Marsh
  {0.7172549,0.5665877,"Theramore Isle","Boat to Menethil Harbor","alliance",nil,292},
 },
 [1446]={ -- Tanaris
  {0.6858012,0.2299132,"Steamwheedle Port","Boat to Powderfuse Port","neutral",nil,11391},
 },
 [1453]={ -- Stormwind City
  {0.2178317,0.5685973,"Stormwind Harbor","Boat to Auberdine","alliance",nil,11616},
 },
 [2521]={ -- Zephras Isle
  {0.6583552,0.8381031,"Valanaar","Skyship to Dalaran","alliance",nil,11398},
  {0.5778226,0.8101071,"Valanaar","Skyship to Skywatcher Plateau","horde",nil,11457},
 },
 [2548]={ -- Riverglades
  {0.8060046,0.5460719,"Powderfuse Port","Boat to Steamwheedle Port","neutral",nil,11391},
 },
}
