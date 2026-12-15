-- Cosmetic repertoire built once per pet selection. No battle actions or world effects.
local _, db = ...
local FX = {}
db.CompanionEffects = FX
-- RGB, motion motif, and role names for heal, guard and finale.
local themes = {
    {1,.81,.42,'rune','Guiding Light','Sentinel Ward','Radiant Standard'},
    {.89,.47,.19,'wing','Draconic Renewal','Scale Aegis','Aspect Ascendant'},
    {.72,.91,1,'wing','Restoring Breeze','Wing Mantle','Cyclone Flight'},
    {.56,.94,.65,'wisp','Soul Siphon','Bone Ward','Spectral Procession'},
    {.61,1,.42,'leaf','Meadow Bloom','Bramble Cover','Wildflower Rush'},
    {.78,.47,1,'rune','Arcane Renewal','Prismatic Veil','Astral Convergence'},
    {.45,.91,.83,'wisp','Essence Spring','Primal Mantle','Elemental Surge'},
    {1,.66,.30,'claw','Second Wind','Primal Guard','Stampede'},
    {.21,.84,1,'wave','Healing Tide','Bubble Shell','Tidal Crest'},
    {.46,.83,.96,'gear','Field Repair','Armor Plating','Reactor Overdrive'},
    {1,.35,.08,'flame','Rekindle','Cinder Mantle','Volcanic Eruption'},
    {.62,.92,1,'shard','Frost Renewal','Ice Armor','Glacial Crown'},
    {.84,.65,.34,'shard','Earthen Renewal','Stone Bulwark','Seismic Uprising'},
    {.62,.66,1,'spark','Recharge','Static Field','Thunderstorm'},
}
local neutral = {.85,.85,.94,'wisp','Renewal','Ward','Nova'}
local signature = {[172]=11,[179]=11,[409]=11,[503]=11,[436]=13}
local nativeRoles = {[436]=4,[310]=4,[172]=5,[179]=5}
-- Also match native ability art on localized clients where names are unavailable in English.
local art = {
    {11,'Spell_Fire_Fireball','Spell_Fire_Immolation','Spell_Fire_FlameBolt'},
    {12,'Spell_Frost_FrostBolt02','Spell_Frost_Frost','Spell_Frost_IceStorm'},
    {13,'Spell_Nature_StoneSkinTotem','Spell_Nature_Earthquake','Spell_Nature_RockBiter'},
    {14,'Spell_Nature_Lightning','Spell_Nature_ChainLightning','Spell_Nature_LightningShield'},
}
local artIndex
local function element(name)
    if name:find('lightning') or name:find('thunder') or name:find('static') then return 14 end
    if name:find('frost') or name:find('blizzard') or name:find('glaci') or name:find('freeze') or name:find('ice shard') then return 12 end
    if name:find('flam') or name:find('burn') or name:find('fire') or name:find('molten') or name:find('lava') or name:find('magma') then return 11 end
    if name:find('stone') or name:find('rock') or name:find('quake') or name:find('earthen') then return 13 end
end
local function roleOf(name)
    if name:find('heal') or name:find('repair') or name:find('renew') or name:find('regenerat') or name:find('wish') then return 3 end
    if name:find('shield') or name:find('armor') or name:find('barrier') or name:find('plating') or name:find('dodge') then return 4 end
end
function FX:Resolve(pet, ids)
    if not artIndex then
        artIndex={}
        if GetFileIDFromPath then
            for _,row in ipairs(art) do for i=2,#row do
                local id=GetFileIDFromPath('Interface\\Icons\\'..row[i]..'.blp')
                if id and id>0 then artIndex[id]=row[1] end
            end end
        end
    end
    local entries,votes={},{}
    local best,score=pet.family,0
    for _,id in ipairs(ids or {}) do
        local name,icon,cooldown
        if C_PetBattles and C_PetBattles.GetAbilityInfoByID then
            local _,n,texture,cd=C_PetBattles.GetAbilityInfoByID(id)
            name,icon,cooldown=n,texture,cd
        end
        if not name and C_PetJournal.GetPetAbilityInfo then name,icon=C_PetJournal.GetPetAbilityInfo(id) end
        if name and icon then
            local key=name:lower()
            local theme=signature[id] or artIndex[icon] or element(key)
            if theme then
                votes[theme]=(votes[theme] or 0)+1
                if votes[theme]>score then best,score=theme,votes[theme] end
            end
            local role=nativeRoles[id] or roleOf(key) or 5
            local rank=(nativeRoles[id] and 100 or 0)+(cooldown or 0)
            if not entries[role] or rank>entries[role].rank then
                entries[role]={name=name,icon=icon,rank=rank,id=id,theme=theme}
            end
        end
    end
    if pet.family==7 then best=element((pet.speciesName or ""):lower()) or best end
    for role=3,5 do
        local e=entries[role] or {}
        local theme=themes[e.theme or best] or neutral
        e.style=theme
        e.animation=role==4 and 54 or role==5 and 17 or 53
        e.name=e.name or theme[role+2]
        e.variant=((pet.species or 0)+(e.id or 0))%7
        entries[role]=e
    end
    return entries
end

function FX:Position(effect,role,index,t)
    local motif=effect.style[4]
    local angle=index*math.pi/6+effect.variant*.32
    local phase=t
    if role==5 and index%2==0 then phase=math.max(0,(t-.24)/.76) end
    local radius=role==3 and .54*(1-phase) or role==4 and .44+.06*math.sin(phase*math.pi) or .13+.90*phase
    local twist=motif=='gear' and 1 or motif=='wisp' and 4 or motif=='rune' and -2 or .65
    angle=angle+phase*twist
    local x,y=math.cos(angle)*radius,math.sin(angle)*radius
    if motif=='wing' then y=math.abs(x)*.8+y*.32+math.sin(phase*7)*.12
    elseif motif=='wave' then y=y*.56+math.sin(x*5+phase*7)*.18
    elseif motif=='gear' then x=x*(index%2==0 and .74 or 1);y=y*(index%2==0 and .74 or 1)
    elseif motif=='claw' then x=(index%3-1)*.17+x*.42;y=y+phase*.28
    elseif motif=='leaf' then y=y+phase*.34;x=x+math.sin(phase*6+index)*.11
    elseif motif=='flame' then x=x*(1-.5*phase);y=y*.55+phase*.57
    elseif motif=='shard' then y=y*(index%2==0 and .65 or 1.18)
    elseif motif=='spark' then x=x+.10*math.sin(index+phase*21);y=y+.09*math.sin(index*2+phase*18)
    elseif motif=='wisp' then y=y*.68+phase*.25 end
    return x,y
end
