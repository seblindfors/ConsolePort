local env, db, _, L = CPAPI.GetEnv(...);
---------------------------------------------------------------

function env:GetCollections(currentSetID, isSharedSet)
	-- NOTE: securecall wrapper, so if one of the collectors fails, the rest can still run
	local collections, collect = {}, securecallfunction;

	local function AddCollection(collection, configuration)
		collections[#collections + 1] = configuration;
		configuration.items = collection;
		return configuration, collections;
	end

	local function IsDataValid(data)
		return (data and next(data) ~= nil);
	end

	local function EnumerateSets()
		-- NOTE: using nested rings is a one-way street; you should
		-- not be able to nest a personal ring inside a shared ring,
		-- (except for the default ring which is always personal but
		-- can be shared because it can't be deleted).
		if isSharedSet then
			local sets = CopyTable(env:GetShared(true))
			local defaultSet = env:GetData(true)[CPAPI.DefaultRingSetID];
			tinsert(sets, 1, defaultSet);
			return pairs(sets);
		end
		return self:EnumerateAvailableSets(true);
	end

	local nestedRings = collect(function()
		local otherRings = {};
		for otherID in EnumerateSets() do
			if otherID ~= currentSetID then
				tinsert(otherRings, otherID);
			end
		end
		return otherRings;
	end)

	local bindings = collect(function()
		local bindings = {};
		for bindingID in env.table.spairs(db.Bindings.Macroable) do
			tinsert(bindings, db.Bindings.Custom[bindingID]);
		end
		return bindings;
	end)

	if IsDataValid(nestedRings) then
		AddCollection(nestedRings, {
			name    = L'Nested Rings';
			header  = SPECIAL;
			map     = function(map, id) return map.ring(id) end;
			title   = function(id) return env.Frame:GetBindingDisplayNameForSetID(id) end;
			tooltip = function(tooltip, id)
				tooltip:SetText(env.Frame:GetBindingDisplayNameForSetID(id), 1, 1, 1);
				tooltip:AddLine(env:GetDescriptionFromRingLink(env.Frame:GetRingLink(id)));
				tooltip:Show()
			end;
			texture = function(id) return env:GetSetIcon(id) end;
		});
	end

	if IsDataValid(bindings) then
		AddCollection(bindings, {
			name    = KEY_BINDINGS;
			header  = SPECIAL;
			map = function(map, id)
				return map.binding(id)
			end;
			title = function(id)
				return select(3, db.Bindings:GetDescriptionForBinding(id))
			end;
			tooltip = function(tooltip, id)
				local desc, _, name = db.Bindings:GetDescriptionForBinding(id, true, 50);
				tooltip:SetText(name, 1, 1, 1);
				tooltip:AddLine(desc or SPECIAL);
				tooltip:Show()
			end;
			texture = function(id)
				return (select(4, db.Bindings:GetDescriptionForBinding(id)))
			end;
		});
	end

	collect(function() -- Action bar slots
		local function GetActionSlotName(id)
			return BINDING_NAME_ACTIONBUTTON1:gsub('%d', id);
		end

		local configuration = {
			header  = ACTIONBARS_LABEL;
			map     = function(map, id) return map.action(id) end;
			texture = function(id)
				local texture = GetActionTexture(id);
				if texture then
					return texture;
				end
				return CPAPI.GetAsset([[Textures\Button\NotBound]])
			end;
			title   = function(id)
				local name = db.Loadout and db.Loadout:GetActionInfo(id) or EMPTY;
				return ('%s |cFF757575(%d)|r'):format(name, id);
			end;
			tooltip = function(tooltip, id)
				tooltip:SetAction(id);
				tooltip:AddLine(GetActionSlotName(id), 1, 1, 1);
				tooltip:Show()
			end;
		};

		local bars = {};
		for groupID, container in db:For('Actionbar/Pages') do
			for barIndex, barID in ipairs(container) do
				local stanceBarInfo = db.Actionbar.Lookup.Stances[barID];
				local stanceBarName = stanceBarInfo and stanceBarInfo.name;

				local items = {};
				for i = 1, db.Actionbar:GetBarWidth(barID) do
					tinsert(items, db.Actionbar:GetSlotID(barID, i));
				end
				local barConfig = CPAPI.Proxy({
					name     = stanceBarName or db.Actionbar.Names[barID];
					priority = (stanceBarName and 0 or groupID) * 100 + barIndex;
				}, configuration)
				bars[barConfig] = items;
			end
		end

		local function SortBarsByPriority(_, a, b)
			return a.priority < b.priority;
		end

		for barConfig, items in env.table.spairs(bars, SortBarsByPriority) do
			AddCollection(items, barConfig);
		end
	end) -- Action bar slots

	return collections;
end
-- Native collection, independent of the Toy Box's current search and filters.
function env.Frame:ObserveToy() end -- Collection diagnostics may be unavailable on this client.
local api=C_ToyBox
if api and api.GetToyInfo and api.GetNumFilteredToys and api.GetToyFromIndex and api.IsToyUsable
	and C_Item and C_Item.GetItemSpell and PlayerHasToy and UseToy and GameTooltip and GameTooltip.SetToyByItemID
	and CPAPI.IsEventValid('NEW_TOY_ADDED') and CPAPI.IsEventValid('TOYS_UPDATED') then
	local toys={pages={},byID={},owned={},meta={},extra={},dirty=true,exclusions={}}
	env.Toys=toys
	-- Blizzard Toy.ItemID for each installed client. Live discoveries extend this list.
	local catalog=CPAPI.IsRetailVersion and {1973,13379,17712,17716,18660,18984,18986,21540,23767,30542,30544,30690,32542,32566,32782,33079,33219,33223,
33927,34480,34499,34686,35227,35275,36862,36863,37254,37460,37710,38301,38578,40727,40768,40895,43499,43824,
44430,44606,44719,44820,45011,45013,45014,45015,45016,45017,45018,45019,45020,45021,45057,45063,45984,46709,
46780,46843,48933,49703,49704,50471,52201,52253,53057,54212,54343,54437,54438,54452,54651,54653,60854,63141,
63269,64358,64361,64373,64383,64456,64457,64481,64482,64488,64646,64651,64881,64997,66888,67097,68806,69215,
69227,69775,69776,69777,69895,69896,70159,70161,70722,71137,71259,71628,72159,72161,72220,72221,72222,72223,
72224,72225,72226,72227,72228,72229,72230,72231,72232,72233,75042,79769,80822,82467,85500,85973,86565,86568,
86571,86573,86575,86578,86581,86582,86583,86584,86586,86588,86589,86590,86593,86594,86596,87214,87215,87528,
88370,88375,88377,88381,88385,88387,88417,88531,88566,88579,88580,88584,88587,88589,88801,88802,89139,89205,
89222,89614,89869,89999,90000,90067,90175,90427,90883,90888,90899,91904,92738,93672,95567,95568,95589,95590,
97919,97921,97942,97994,98132,98136,98552,101571,102467,103685,104262,104294,104302,104309,104318,104323,104324,104329,
104331,105898,108631,108632,108633,108634,108635,108735,108739,108743,108745,109167,109183,109739,110560,110586,111476,111821,
112059,112324,113096,113375,113540,113542,113543,113570,113631,113670,114227,115468,115472,115501,115503,115505,115506,116067,
116113,116115,116120,116122,116125,116139,116396,116400,116435,116440,116456,116651,116689,116690,116691,116692,116757,116758,
116763,116856,116888,116889,116890,116891,117550,117569,117573,118191,118221,118222,118224,118244,118427,118716,118935,118937,
118938,119001,119003,119039,119083,119092,119093,119134,119144,119145,119160,119163,119178,119180,119182,119210,119211,119212,
119215,119217,119218,119219,119220,119221,119421,119432,120276,120857,122117,122119,122120,122121,122122,122123,122126,122129,
122283,122293,122298,122304,122674,122681,122700,123851,126931,127394,127652,127655,127659,127666,127668,127669,127670,127695,
127696,127707,127709,127766,127859,127864,128223,128310,128328,128462,128471,128536,128636,128776,128794,128807,129045,129055,
129057,129093,129111,129113,129149,129165,129211,129279,129367,129926,129929,129938,129952,129956,129958,129960,129961,129965,
130102,130147,130151,130157,130158,130169,130170,130171,130191,130194,130199,130209,130214,130232,130249,130251,130254,131717,
131724,131811,131812,131814,131900,131933,132518,133511,133542,133997,133998,134004,134007,134019,134020,134021,134022,134023,
134024,134026,134031,134032,134034,134831,136846,136849,136855,136927,136928,136934,136935,136937,137294,137663,138111,138202,
138415,138490,138873,138876,138878,138900,139337,139587,139773,140160,140192,140231,140309,140314,140324,140325,140336,140363,
140632,140779,140780,140786,141296,141297,141298,141299,141300,141301,141306,141331,141605,141649,141862,141879,142265,142341,
142452,142494,142495,142496,142497,142528,142529,142530,142531,142532,142536,142542,143534,143543,143544,143545,143660,143662,
143727,143827,143828,143829,144072,144339,144393,147307,147308,147309,147310,147311,147312,147537,147708,147832,147838,147843,
147867,150547,150743,150744,150745,150746,151016,151184,151265,151270,151271,151343,151344,151348,151349,151652,151877,152556,
152574,152982,153004,153039,153124,153126,153179,153180,153181,153182,153183,153193,153194,153204,153253,153293,156649,156833,
156871,158149,159749,159753,160509,160740,160751,161342,162539,162642,162643,162973,163045,163200,163201,163206,163210,163211,
163463,163565,163566,163603,163607,163697,163704,163705,163713,163735,163736,163738,163740,163741,163742,163744,163745,163750,
163775,163795,163828,163829,163924,163986,163987,164310,164373,164374,164375,164983,165021,165669,165670,165671,165672,165673,
165674,165675,165676,165791,165802,166247,166308,166461,166544,166662,166663,166678,166701,166702,166703,166704,166743,166744,
166746,166747,166777,166778,166779,166784,166785,166787,166788,166790,166808,166851,166877,166879,166880,167698,167931,168012,
168014,168016,168123,168667,168807,168808,168824,168836,168907,169108,169275,169276,169277,169278,169297,169298,169303,169347,
169768,169796,169865,170154,170155,170187,170196,170197,170198,170199,170203,170204,170380,170469,170476,172179,172219,172222,
172223,172924,173727,173951,173984,174445,174830,174871,174873,174874,174920,174921,174924,174926,174928,174995,175063,175140,
177951,178530,179393,180290,180873,180947,180993,181794,181825,182694,182695,182696,182729,182732,182773,182780,182890,183716,
183847,183856,183876,183900,183901,183903,183986,183988,183989,184075,184218,184223,184292,184312,184318,184353,184396,184404,
184410,184413,184415,184418,184435,184447,184449,184476,184487,184489,184490,184495,184508,186501,186686,186702,186973,186974,
186985,187051,187075,187113,187139,187140,187154,187155,187159,187174,187176,187184,187185,187339,187344,187416,187417,187419,
187420,187422,187512,187591,187689,187705,187793,187834,187840,187860,187861,187869,187875,187895,187896,187897,187898,187899,
187900,187913,187957,187958,188680,188694,188695,188698,188699,188701,188952,190177,190196,190237,190238,190333,190457,190734,
190754,190853,190926,191891,191925,191937,192099,192443,192485,192495,193032,193033,193476,193478,193588,194052,194056,194057,
194058,194059,194060,194885,197719,197961,197986,198039,198090,198156,198173,198206,198227,198264,198402,198409,198428,198474,
198537,198646,198720,198721,198722,198728,198729,198827,198857,199337,199554,199649,199650,199767,199768,199769,199770,199771,
199830,199892,199894,199896,199897,199899,199900,199902,200116,200142,200148,200160,200178,200198,200249,200469,200550,200551,
200597,200628,200630,200631,200636,200640,200707,200857,200869,200878,200926,200960,200999,201435,201815,201927,201930,201931,
201933,202019,202020,202021,202022,202042,202207,202253,202261,202283,202309,202360,202711,202851,202856,202859,202862,202865,
203716,203725,203734,203757,203852,204170,204220,204256,204257,204262,204389,204405,204675,204686,204687,204818,205045,205255,
205418,205419,205463,205688,205796,205904,205908,205936,205963,206008,206038,206043,206195,206267,206268,206343,206347,206565,
206696,206993,207092,207099,207730,208057,208058,208092,208096,208186,208415,208421,208433,208658,208704,208798,208825,208880,
208883,209035,209052,209858,209859,209944,210042,210411,210455,210467,210497,210656,210725,210864,210974,210975,211424,211788,
211864,211869,211931,211946,212337,212500,212518,212523,212524,212525,215145,215147,216881,216887,217723,217724,217725,217726,
218112,218128,218308,218310,219387,219403,220692,220777,221962,221964,221966,223146,223312,224192,224251,224552,224554,224585,
224643,224783,225347,225547,225556,225641,225659,225910,225933,225969,226191,226373,226519,226810,227538,227539,228413,228698,
228705,228706,228707,228789,228914,228940,228966,229828,230727,230850,230924,231064,232301,232302,232303,232304,232305,232306,
232307,232308,233202,233486,234473,234950,234951,235015,235016,235017,235041,235050,235220,235288,235519,235669,235670,235671,
235672,235799,235801,235807,236687,236749,236751,236769,237345,237346,237347,237382,238850,238852,239007,239018,239693,242323,
242520,242534,242636,243056,243146,243304,244470,244792,244888,245567,245580,245631,245942,245946,245970,246227,246565,246903,
246905,246907,246908,248485,249468,249713,250319,250320,250722,250974,251491,251633,251903,252265,253629,254666,256141,256552,
256881,256893,257736,258129,258135,258136,258840,258963,259084,259240,259335,259899,260170,262431,263198,263244,263489,263871,
263933,263975,264313,264367,264368,264413,264414,264517,264666,264672,264695,264805,265100,266370,267139,267291,267323,267456,
267472,268455,268456,268504,268695,268717,268728,272287,272339,274730,274817,274921,274967,275039,275683,275825,275988,276189,
276207,276229,276258,276370,276371,276925,277954,278557,279021,279052,279054,279590,280201,280419,280541,280820,280821,280822,
280823,280825,281136,281615,284159,284220,284572,286643,286660,288899,288912} or {1973,13379,17712,17716,18660,21540,22728,221315,269900,270868,270870,276236,276242,276896,279471,279519,280740,284164,
286203,286573,288185,289439}
	local function note(stage,id) CPAPI.JournalAdventure('toyRing',stage,id) end
	local function equal(a,b)
		for k in pairs(a) do if not b[k] then return false end end
		for k in pairs(b) do if not a[k] then return false end end
		return true
	end
	function toys:Scan()
		local owned={}
		local function check(id) if type(id)=='number' and id>0 and PlayerHasToy(id) then owned[id]=true end end
		for _,id in ipairs(catalog) do check(id) end
		for i=1,api.GetNumFilteredToys() do local id=api.GetToyFromIndex(i);if id and id>0 then self.extra[id]=true end end
		for id in pairs(self.extra) do check(id) end
		self.scanned=true
		if equal(owned,self.owned) then return end
		self.owned,self.dirty=owned,true
		return true
	end
	function toys:CollectionEvent(event,id)
		if type(id)=='number' and id>0 then
			self.extra[id]=true
			local owned=PlayerHasToy(id) and true or nil
			if self.scanned and owned==self.owned[id] then return end
		end
		if self.queued then return end
		self.queued=true
		RunNextFrame(function()
			self.queued=nil
			if self:Scan() then env.Frame:QueueRefresh() end
		end)
	end
	local function itemID(v)
		return tonumber(v) or type(v)=='string' and (tonumber(v:match('item:(%d+)')) or C_Item.GetItemInfoInstant and C_Item.GetItemInfoInstant(v))
	end
	function toys:Prepare(sets)
		if not self.scanned then self:Scan() end
		local exclude={}
		self.watchesMacros,self.watchesSlots=false,false
		local function mark(v)
			local id=itemID(v)
			if id and self.owned[id] then exclude[id]=true end
		end
		local function macro(body)
			if type(body)~='string' then return end
			for cmd,args in body:gmatch('/(%a+)%s+([^\r\n]+)') do
				if cmd=='use' or cmd=='cast' then
					for choice in args:gmatch('[^;]+') do
						local value=choice:gsub('%b[]',''):match('^%s*(.-)%s*$')
						if not tonumber(value) or tonumber(value)>19 then mark(value) end
					end
				end
			end
		end
		local function scan(rows)
			for _,a in ipairs(rows or {}) do
				mark(a.travelToy or a.toy or a.item or a.type=='item' and a.link or type(a.link)=='string' and a.link:match('item:(%d+)'))
				if a.macrotext then macro(a.macrotext)
				elseif a.type=='macro' and a.macro and GetMacroBody then self.watchesMacros=true;macro(GetMacroBody(a.macro))
				elseif a.type=='action' and GetActionInfo then
					self.watchesSlots=true
					local k,id=GetActionInfo(a.action)
					if k=='item' or k=='toy' then mark(id) elseif k=='macro' and GetMacroBody then self.watchesMacros=true;macro(GetMacroBody(id)) end
				end
			end
		end
		for _,rows in pairs(sets) do scan(rows) end
		scan(env.Consumables)
		if not self.dirty and equal(exclude,self.exclusions) then return false end
		self.dirty,self.exclusions=false,exclude
		local ids={}
		for id in pairs(self.owned) do if not exclude[id] then ids[#ids+1]=id end end
		table.sort(ids)
		self.pages,self.byID={},{}
		for i,id in ipairs(ids) do
			local p=math.ceil(i/8)
			self.pages[p]=self.pages[p] or {}
			self.pages[p][#self.pages[p]+1]={type='item',item='item:'..id,collectionToy=id}
			self.byID[id]=p
		end
		note('eligibleCount',#ids)
		return true
	end
	function toys:Info(id)
		local m=self.meta[id]
		if not m then m={};self.meta[id]=m end
		if not m.name or not m.icon then
			local _,name,icon=api.GetToyInfo(id)
			m.name,m.icon=name or m.name,icon or m.icon
		end
		return m
	end
	function env.Frame:ObserveToyPage(set)
		if self.nestedSelections then self.nestedSelections.toyPage=tonumber(set:match('%d+$')) end
	end
	local pending,timeout
	local function finish(stage)
		if not pending then return end
		if timeout then timeout:Cancel();timeout=nil end
		note(stage,pending.id);pending=nil
		toys.events:UnregisterEvent('UNIT_SPELLCAST_SUCCEEDED')
	end
	function env.Frame:ObserveToy(id)
		finish('outcomeUnverified')
		note(api.IsToyUsable(id) and 'secureUseRequested' or 'nativeRestrictionAtRequest',id)
		local _,spell=C_Item.GetItemSpell(id)
		spell=CPAPI.Scrub(spell)
		if not spell then note('outcomeUnverified',id);return end
		if not toys.events then
			toys.events=CreateFrame('Frame')
			toys.events:SetScript('OnEvent',function(_,_,unit,_,cast)
				if pending and unit=='player' and CPAPI.Scrub(cast)==pending.spell then finish('matchingPlayerCastObserved') end
			end)
		end
		local observation={id=id,spell=spell}
		pending=observation
		toys.events:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED','player')
		timeout=C_Timer.NewTimer(6,function() if pending==observation then finish('outcomeUnverified') end end)
	end
end
