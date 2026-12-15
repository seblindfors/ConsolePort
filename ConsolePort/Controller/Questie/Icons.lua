CPAPI.StartQuestieDungeonIcons=function(report)
-- Companion for Questie 12.9.0 / WoW Forever; changes presentation only.

local settings, database, map, frameModule
local installed = false
local checklistConnected = false
local hooked = setmetatable({}, {__mode = "k"})
local purple = {0.8, 0.25, 1}
local green = {0.25, 1, 0.25}
local red = {1, 0.15, 0.15}
local coloring = false
local classifications={}
local function public(v) return not (issecretvalue and issecretvalue(v)) end
local function say(text) DEFAULT_CHAT_FRAME:AddMessage("|cffdd66ffQuestieDungeonIcons:|r " .. text) end
local function markerColor(frame)
    if not settings or not settings.enabled or not database then return false end
    local data = frame and frame.data
    if not data or frame.isManualIcon or (data.Type ~= "available" and data.Type ~= "complete") or data.IsObjectiveNote then return false end
    local id = data.QuestData and data.QuestData.Id or data.Id
    if type(id) ~= "number" then return false end
    if not public(id) then return end
    local category=classifications[id]
    if category==nil then
        local knownPvP,pvp=pcall(database.IsPvPQuest,id)
        local ok,dungeon=pcall(database.IsDungeonQuest,id)
        if not knownPvP or not ok or not public(pvp) or not public(dungeon) then return end
        category=pvp==true and 'pvp' or dungeon==true and 'dungeon' or false
        classifications[id]=category
    end
    if category=='pvp' then return red end
    if category=='dungeon' then return purple end
    local checklist = DungeonQuestChecklist
    if checklist and type(checklist.IsInstanceChainQuest) == "function" then
        local ok,value=pcall(checklist.IsInstanceChainQuest,id);if ok and public(value) and value==true then return purple end
    end
    if data.Type == "complete" and type(database.IsComplete) == "function" then
        local known, state = pcall(database.IsComplete, id)
        if known and public(state) and state == 1 then return green end
    end
end
local function recolor(frame, alpha)
    if coloring or not public(alpha) then return end
    local color = markerColor(frame)
    if not color then return end
    local texture = frame.texture
    if alpha == nil then
        local _, _, _, currentAlpha = texture:GetVertexColor()
        alpha = currentAlpha
    end
    coloring = true
    texture:SetVertexColor(color[1], color[2], color[3], alpha or 1)
    coloring = false
end
local function decorate(frame)
    if not markerColor(frame) or not frame.texture then return end
    -- Neutral textures allow category colors without a yellow color cast.
    local neutral = Questie.icons and (frame.data.Type == "complete" and Questie.icons.incomplete or Questie.icons.available_gray)
    if not neutral then return end
    frame.texture:SetTexture(neutral)
    recolor(frame)
    local r,g,b=frame.texture:GetVertexColor()
    local expected=markerColor(frame)
    if expected and public(r) and public(g) and public(b) and type(r)=="number" and type(g)=="number" and type(b)=="number" then
        local match=math.abs(r-expected[1])<0.005 and math.abs(g-expected[2])<0.005 and math.abs(b-expected[3])<0.005
        report("marker",match and "vertex color observed" or "vertex color mismatch")
    end
end
local function hookFrame(frame)
    if not frame or hooked[frame] or not frame.texture or type(frame.UpdateTexture) ~= "function" then return end
    hooked[frame] = true
    hooksecurefunc(frame, "UpdateTexture", function(self) decorate(self) end)
    hooksecurefunc(frame.texture, "SetVertexColor", function(_, _, _, _, alpha)
        -- Keep the selected color through Questie's fade and color-setting updates,
        -- retaining its original alpha (especially minimap fade logic).
        recolor(frame, alpha)
    end)
end
local function refresh()
    if not installed then return end
    classifications={}
    for _, names in pairs(map.questIdFrames or {}) do
        for _, name in pairs(names) do
            local icon = type(name) == "string" and _G[name] or nil
            if icon and icon.data and icon.UpdateTexture then
                hookFrame(icon)
                -- Always redraw through Questie's method; off restores its normal
                -- texture and color, without changing data or visibility.
                icon:UpdateTexture(Questie.usedIcons[icon.data.Icon])
            end
        end
    end
end
local function install()
    if installed or not settings or not Questie or not Questie.API or not Questie.API.isReady or not QuestieLoader then return end
    local okDB,db=pcall(QuestieLoader.ImportModule,QuestieLoader,"QuestieDB")
    local okMap,mp=pcall(QuestieLoader.ImportModule,QuestieLoader,"QuestieMap")
    local okFrame,fm=pcall(QuestieLoader.ImportModule,QuestieLoader,"QuestieFrame")
    if not okDB or not okMap or not okFrame then return end
    database,map,frameModule=db,mp,fm
    if type(database)~="table" or type(map)~="table" or type(frameModule)~="table" then return end
    if type(database.IsDungeonQuest) ~= "function" or type(database.IsPvPQuest) ~= "function" or type(frameModule.CreateIconFrame) ~= "function"
        or not Questie.icons or not Questie.icons.available_gray or not Questie.icons.incomplete or not Questie.usedIcons then return end
    hooksecurefunc(frameModule, "CreateIconFrame", function(id)
        hookFrame(_G["QuestieFrame" .. id])
    end)
    -- Frame names are sequential in Questie's pool, including unused frames.
    local id = 1
    while _G["QuestieFrame" .. id] do
        hookFrame(_G["QuestieFrame" .. id]); id = id + 1
    end
    if type(database.RefreshAfterCorrectionApply)=="function" then
        hooksecurefunc(database,"RefreshAfterCorrectionApply",function() classifications={} end)
    end
    installed = true
    local checklist = DungeonQuestChecklist
    if checklist and type(checklist.RegisterOnReady) == "function" then
        checklist.RegisterOnReady(refresh)
        checklistConnected = true
    end
    refresh()
end
if type(ConsolePortVRQuestIcons)~="table" then ConsolePortVRQuestIcons={} end
settings=ConsolePortVRQuestIcons
if type(settings.enabled)~="boolean" then settings.enabled=true end
install()
report("activation",installed and "icon hooks installed" or "unsupported Questie interfaces")
if not installed then return end
SLASH_QUESTIEDUNGEONICONS1 = "/qdi"
SlashCmdList.QUESTIEDUNGEONICONS = function(message)
    if not settings then say("Wait until login is complete."); return end
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "on" or command == "off" then
        settings.enabled = command == "on"
        install(); refresh()
        say(settings.enabled and "Purple dungeon, red PvP, and green normal quest turn-in markers enabled." or "Normal Questie icons restored.")
    elseif command == "refresh" then
        install(); refresh(); say(installed and "Icons refreshed." or "Waiting for compatible Questie initialization.")
    elseif command == "status" or command == "" then
        say("Version 1.2.2; " .. (settings.enabled and "enabled" or "disabled") .. "; "
            .. (installed and "connected to Questie." or "waiting for compatible Questie initialization."))
        if checklistConnected then
            say(DungeonQuestChecklist.ready and "Dungeon/raid chain coloring connected." or "Waiting for Dungeon Quest Checklist's chain index.")
        end
    else say("/qdi on | off | refresh | status") end
end

end
