CPAPI.StartQuestieAutoHide=function(report)
-- Journal data and a lazily created, native WoW window.
local J = {}
local db, actions, window, selected, page = nil, nil, nil, nil, 1
local recent = {}
function J.Public(value) return not (issecretvalue and issecretvalue(value)) end
function J.Safe(fn,...)
 if not fn then return end
 local ok,a,b,c,d,e,f,g,h=pcall(fn,...)
 if ok and J.Public(a) and J.Public(b) and J.Public(c) and J.Public(d) and J.Public(e) and J.Public(f) and J.Public(g) and J.Public(h) then return a,b,c,d,e,f,g,h end
end
local function copy(t)
    if not t then return nil end
    local result = {}; for k, v in pairs(t) do result[k] = v end; return result
end
function J.Snapshot(id)
    local title
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = J.Safe(C_QuestLog.GetTitleForQuestID,id) end
    if not title and GetQuestLogTitle and GetNumQuestLogEntries then
        for i = 1, (J.Safe(GetNumQuestLogEntries) or 0) do
            local name, _, _, _, _, _, _, questID = J.Safe(GetQuestLogTitle,i)
            if questID == id then title = name; break end
        end
    end
    if not title and QuestieLoader then
        local database=J.Safe(QuestieLoader.ImportModule,QuestieLoader,'QuestieDB')
        if database and database.QueryQuestSingle then title=J.Safe(database.QueryQuestSingle,id,'name') end
    end
    local entry = {id = id, title = title, zone = J.Safe(GetRealZoneText)}
    if C_Map and C_Map.GetBestMapForUnit then
        entry.mapID = J.Safe(C_Map.GetBestMapForUnit,"player")
        if entry.mapID and C_Map.GetPlayerMapPosition then
            local position = J.Safe(C_Map.GetPlayerMapPosition,entry.mapID,"player")
            if position and position.GetXY then entry.x, entry.y = J.Safe(position.GetXY,position) end
        end
    end
    return entry
end
function J.Initialize(saved, callbacks)
    db, actions = saved, callbacks
    if type(db.journal)~="table" then db.journal={} end
    -- This is a current hidden-quest list, not a historical archive.
    for id in pairs(db.journal) do if not db.hidden[id] then db.journal[id]=nil end end
    -- Old saved hides contain no historical timestamp or abandon location.
    for id in pairs(db.hidden) do
        if not db.journal[id] then
            local entry = J.Snapshot(id)
            entry.zone, entry.mapID, entry.x, entry.y = nil, nil, nil, nil
            entry.imported = true
            db.journal[id] = entry
        end
    end
end
function J.Record(id, snapshot)
    if not db or not db.hidden[id] or recent[id] then return end
    local previous = db.journal[id]
    recent[id] = {previous = copy(previous)}
    local entry = copy(snapshot or J.Snapshot(id))
    entry.id = id
    entry.title = entry.title or (previous and previous.title)
    entry.note = previous and previous.note or ""
    entry.count = ((previous and previous.count) or 0) + 1
    entry.firstTime = (previous and previous.firstTime) or (time and time())
    entry.lastTime = time and time()
    db.journal[id] = entry
    J.Refresh()
end
function J.Accepted(id) recent[id] = nil; J.Refresh() end
function J.Remove(id)
    if not db then return end
    db.journal[id]=nil;recent[id]=nil
    if selected==id then selected=nil end
    J.Refresh()
end
function J.TurnedIn(id) J.Remove(id) end
function J.Entries(query)
    local result = {}
    query = (query or ""):lower()
    for id, entry in pairs(db.journal) do
        local text = (tostring(id) .. " " .. (entry.title or "") .. " " .. (entry.zone or "") .. " " .. (entry.note or "")):lower()
        if db.hidden[id] and (not actions.Visible or actions.Visible(id)) and (query == "" or text:find(query, 1, true)) then result[#result + 1] = entry end
    end
    table.sort(result, function(a, b)
        if (a.lastTime or 0) == (b.lastTime or 0) then return a.id < b.id end
        return (a.lastTime or 0) > (b.lastTime or 0)
    end)
    return result
end
local function title(entry) return entry.title or ("Quest " .. entry.id) end
local function stamp(value) return value and date and date("%Y-%m-%d %H:%M", value) or "Unknown (older saved hide)" end
local function button(parent, text, width, height, x, y, callback)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, height); b:SetPoint("TOPLEFT", x, y); b:SetText(text); b:SetScript("OnClick", callback)
    return b
end
local function label(parent, x, y, width)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOPLEFT", x, y); text:SetWidth(width); text:SetJustifyH("LEFT")
    return text
end
function J.Refresh()
    if not window or not window:IsShown() then return end
    local list = J.Entries(window.search:GetText())
    local pages = math.max(1, math.ceil(#list / 7))
    page = math.max(1, math.min(page, pages))
    window.pages:SetText(page .. " / " .. pages .. "  (" .. #list .. " quests)")
    for i, row in ipairs(window.rows) do
        local entry = list[(page - 1) * 7 + i]
        if entry then
            row.id = entry.id
            row:SetText((entry.id == selected and "> " or "") .. title(entry))
            row:Show()
        else row:Hide() end
    end
    local entry = selected and db.journal[selected]
    if entry and actions.Visible and not actions.Visible(selected) then entry=nil;selected=nil end
    if entry then
        local location = entry.zone or "Unknown"
        if entry.x and entry.y then location = location .. string.format(" (%.1f, %.1f)", entry.x * 100, entry.y * 100) end
        window.details:SetText(title(entry) .. "\nQuest ID: " .. entry.id .. "\n\nLast abandoned: " .. stamp(entry.lastTime)
            .. "\nFirst recorded: " .. stamp(entry.firstTime) .. "\nTimes abandoned: " .. (entry.count or "Unknown")
            .. "\n\nAbandoned in: " .. location .. "\n\n" .. actions.Status(entry.id)
            .. "\n\nLocation is where you abandoned it,\nnot the quest giver's location.")
        -- Do not erase a note being typed when a background event refreshes.
        if window.noteID ~= selected then
            window.note:SetText(entry.note or ""); window.noteID = selected
        end
        window.save:Enable(); window.restore:Enable()
    else
        window.details:SetText(#list == 0 and "No hidden quests.\nAbandon a quest to hide it and list it here." or "Select a quest on the left.")
        window.note:SetText(""); window.noteID = nil
        window.save:Disable(); window.restore:Disable()
    end
end
function J.Toggle()
    if not db then return end
    if actions.Sync then actions.Sync() end
    if not window then
        window = CreateFrame("Frame", "QuestieAutoHideJournalWindow", UIParent, "BasicFrameTemplateWithInset")
        window:SetSize(700, 510); window:SetPoint("CENTER"); window:SetFrameStrata("DIALOG")
        window:SetMovable(true); window:EnableMouse(true); window:RegisterForDrag("LeftButton")
        window:SetScript("OnDragStart", window.StartMoving); window:SetScript("OnDragStop", window.StopMovingOrSizing)
        window.TitleText:SetText("Abandoned Quest Journal")
        if UISpecialFrames then table.insert(UISpecialFrames, "QuestieAutoHideJournalWindow") end
        label(window, 18, -39, 650):SetText("Search quests, zones, IDs, or your notes")
        window.search = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
        window.search:SetSize(650, 25); window.search:SetPoint("TOPLEFT", 24, -60)
        window.search:SetAutoFocus(false); window.search:SetMaxLetters(100)
        window.search:SetScript("OnTextChanged", function() page = 1; J.Refresh() end)
        window.search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        window.rows = {}
        for i = 1, 7 do
            local row
            row = button(window, "", 285, 38, 18, -100 - (i - 1) * 44, function()
                selected = row.id; J.Refresh()
            end)
            window.rows[i] = row
        end
        button(window, "Previous", 95, 26, 18, -419, function() page = page - 1; J.Refresh() end)
        button(window, "Next", 95, 26, 207, -419, function() page = page + 1; J.Refresh() end)
        window.pages = label(window, 18, -454, 285)
        window.details = label(window, 325, -101, 350)
        window.details:SetFontObject("GameFontHighlightSmall")
        label(window, 325, -335, 350):SetText("Your note / reason (Save note to keep changes)")
        window.note = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
        window.note:SetSize(335, 28); window.note:SetPoint("TOPLEFT", 330, -357)
        window.note:SetAutoFocus(false); window.note:SetMaxLetters(240)
        window.note:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        window.save = button(window, "Save note", 130, 28, 325, -400, function()
            local entry = selected and db.journal[selected]
            if entry then entry.note = window.note:GetText(); window.note:ClearFocus(); J.Refresh() end
        end)
        window.restore = button(window, "Unhide quest", 160, 28, 475, -400, function()
            if selected then actions.Unhide(selected); J.Refresh() end
        end)
        label(window, 325, -447, 350):SetText("Unhide removes the quest from this list.\nCompleted quests are removed automatically.")
        window:SetScript("OnShow", J.Refresh)
        window:Hide()
    end
    if window:IsShown() then window:Hide() else
        local stack=ConsolePortUIStackHandler
        if stack and stack.ObserveAddonWindow then stack:ObserveAddonWindow(window) end
        window:Show(); J.Refresh()
    end
end

do

local saved,library,button
local function tooltip(tip)
 tip:AddLine('Hidden Quest Journal')
 tip:AddLine('Click to open or close hidden quests.',1,1,1)
 tip:AddLine('Drag to move this button.',0.8,0.8,0.8)
end
local function position()
 if not button or not Minimap then return end
 local angle=math.rad(saved.minimap.minimapPos)
 button:ClearAllPoints();button:SetPoint('CENTER',Minimap,'CENTER',math.cos(angle)*80,math.sin(angle)*80)
end
function J.InitMinimap(db)
 if saved then return end;saved=db
 if type(saved.minimap)~='table' then saved.minimap={hide=false,minimapPos=225} end
 saved.minimap.minimapPos=tonumber(saved.minimap.minimapPos) or 225
 if LibStub then library=J.Safe(LibStub,'LibDBIcon-1.0',true) end
 if library then
  local ok=pcall(library.Register,library,'QuestieAutoHide',{type='launcher',text='Hidden Quest Journal',icon='Interface\\Icons\\INV_Misc_Book_09',OnClick=J.Toggle,OnTooltipShow=tooltip},saved.minimap)
  if ok then return end;library=nil
 end
 if not Minimap then return end
 button=CreateFrame('Button','QuestieAutoHideMinimapButton',Minimap)
 button:SetSize(32,32);button:SetFrameStrata('MEDIUM');button:SetFrameLevel(8)
 local icon=button:CreateTexture(nil,'BACKGROUND');icon:SetSize(20,20);icon:SetPoint('CENTER');icon:SetTexture('Interface\\Icons\\INV_Misc_Book_09')
 local border=button:CreateTexture(nil,'OVERLAY');border:SetSize(54,54);border:SetPoint('TOPLEFT');border:SetTexture('Interface\\Minimap\\MiniMap-TrackingBorder')
 button:SetHighlightTexture('Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight');button:RegisterForClicks('LeftButtonUp');button:RegisterForDrag('LeftButton')
 button:SetScript('OnClick',J.Toggle)
 button:SetScript('OnEnter',function(self) if GameTooltip then GameTooltip:SetOwner(self,'ANCHOR_LEFT');tooltip(GameTooltip);GameTooltip:Show() end end)
 button:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
 button:SetScript('OnDragStart',function(self)
  self:SetScript('OnUpdate',function()
   local x,y=J.Safe(GetCursorPosition);local scale=J.Safe(Minimap.GetEffectiveScale,Minimap);local cx,cy=J.Safe(Minimap.GetCenter,Minimap)
   if type(x)~='number' or type(y)~='number' or type(scale)~='number' or scale<=0 or type(cx)~='number' or type(cy)~='number' then return end
   saved.minimap.minimapPos=math.deg(math.atan2(y/scale-cy,x/scale-cx))%360;position()
  end)
 end)
 button:SetScript('OnDragStop',function(self) self:SetScript('OnUpdate',nil) end)
 button:SetScript('OnHide',function(self) self:SetScript('OnUpdate',nil) end)
 position();if saved.minimap.hide then button:Hide() end
end
function J.ShowMinimap(show)
 if not saved then return end
 saved.minimap.hide=not show
 if library then if show then library:Show('QuestieAutoHide') else library:Hide('QuestieAutoHide') end
 elseif button then if show then position();button:Show() else button:Hide() end end
end

end
do
-- QuestieAutoHide 1.3.0; companion for Questie 12.9.0 / Forever.
local journal = J
local frame = CreateFrame("Frame")
local db, quest, candidate
local pending, turnedIn, hooked = {}, {}, {}
local snapshots = {}
local releasing={}
local syncNeeded=true
local blockedActions={}
local lastAction, loginTime = "No abandon detected this session.", 0
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff55ff99QuestieAutoHide:|r " .. s) end
local function valid(id)
    return journal.Public(id) and type(id) == "number" and id > 0 and id == math.floor(id)
end
local function read(fn,...)
 if not fn then return nil,false end
 local ok,value=pcall(fn,...)
 if not ok or not journal.Public(value) then return nil,false end
 return value,true
end
local function inCombat() return journal.Safe(InCombatLockdown)==true end
local function completed(id)
    if turnedIn[id] then return true end
    local state=Questie and Questie.db and Questie.db.char and (Questie.db.char.complete or {})[id]
    if journal.Public(state) and (state==true or (type(state)=='number' and state>0)) then return true end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local value,ok=read(C_QuestLog.IsQuestFlaggedCompleted,id);if not ok then return nil end;return value==true
    end
    if IsQuestFlaggedCompleted then local value,ok=read(IsQuestFlaggedCompleted,id);if not ok then return nil end;return value==true end
    return false
end
local function inLog(id)
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local index,ok = read(C_QuestLog.GetLogIndexForQuestID,id)
        if not ok then return nil end
        return type(index) == "number" and index > 0
    end
    if GetNumQuestLogEntries and GetQuestLogTitle then
        for i = 1, (journal.Safe(GetNumQuestLogEntries) or 0) do
            local _, _, _, header, _, _, _, qid = journal.Safe(GetQuestLogTitle,i)
            if not header and qid == id then return true end
        end
        return false
    end
    return nil -- Unknown is never treated as confirmed absence.
end
local function selected()
    if C_QuestLog and C_QuestLog.GetSelectedQuest then return journal.Safe(C_QuestLog.GetSelectedQuest) end
    if GetQuestLogSelection and GetQuestLogTitle then
        local _, _, _, _, _, _, _, id = journal.Safe(GetQuestLogTitle,journal.Safe(GetQuestLogSelection))
        return id
    end
end
local function ready()
    return quest and Questie and Questie.API and Questie.API.isReady
        and Questie.db and Questie.db.char and Questie.db.char.hidden
end
local function release(id,force)
    frame:Show()
    force=force==true or releasing[id]==true
    local entry = db.hidden[id]
    if not entry then releasing[id]=nil;if journal then journal.Remove(id) end;return end
    if inCombat() or not ready() then releasing[id]=force or "owned";return end
    if type(entry)~="table" then entry={owned=false} end
    -- Do not undo a hide that already existed before this addon took ownership.
    if (force or entry.owned) and ready() and Questie.db.char.hidden[id] then
        local ok=pcall(quest.UnhideQuest,quest,id)
        if not ok or Questie.db.char.hidden[id] then releasing[id]=nil;report("release","unhide not observed");return end
        report("release","unhidden in Questie")
    end
    releasing[id]=nil
    db.hidden[id] = nil
    if journal then journal.Remove(id) end
end
local function syncHidden()
    if not db or not ready() or inCombat() then syncNeeded=true;return end
    syncNeeded=false
    for id in pairs(db.hidden) do
        if completed(id)==true then release(id)
        elseif not Questie.db.char.hidden[id] then db.hidden[id]=nil;if journal then journal.Remove(id) end end
    end
end
local function hide(id)
    if not ready() or inCombat() then return false end
    local done=completed(id);if done==nil then return false end
    if done then
        lastAction = "Skipped completed quest " .. id
        release(id); return true
    end
    local fresh = not db.hidden[id]
    if not db.hidden[id] then
        db.hidden[id] = {owned = not Questie.db.char.hidden[id]}
    end
    local ok=pcall(quest.HideQuest,quest,id)
    if not ok or not Questie.db.char.hidden[id] then
        if fresh then db.hidden[id]=nil end
        report("hide","hide not observed");return false
    end
    report("hide","hidden in Questie")
    lastAction = "Hidden quest " .. id
    if fresh then say(lastAction) end
    return true
end
local function capture()
    local id = selected()
    candidate = valid(id) and {id = id, snapshot = journal and journal.Snapshot(id)} or nil
    lastAction = candidate and ("Captured abandon target " .. id) or "Abandon confirmation had no readable quest ID."
end
local function abandoned()
    -- SetAbandonQuest identifies the confirmation target, which may differ from
    -- the current log selection when the user finally confirms the popup.
    local c = candidate
    candidate = nil
    if not db or not c then return end
    frame:Show()
    pending[c.id] = GetTime() + 60
    local snapshot = journal and journal.Snapshot(c.id)
    if snapshot and not snapshot.title and c.snapshot then snapshot.title = c.snapshot.title end
    snapshots[c.id] = snapshot or c.snapshot
    lastAction = "Waiting for quest " .. c.id .. " to leave the log."
end
local function installHooks()
    -- Opt-in compatibility only. Default mode never hooks native quest APIs.
    if not db or db.legacyHooks~=true then return end
    local function hook(t, name, callback, key)
        if not hooked[key] and type(t[name]) == "function" then
            hooksecurefunc(t, name, callback)
            hooked[key] = true
        end
    end
    hook(_G, "SetAbandonQuest", capture, "globalSet")
    hook(_G, "AbandonQuest", abandoned, "globalAbandon")
    if C_QuestLog then
        hook(C_QuestLog, "SetAbandonQuest", capture, "modernSet")
        hook(C_QuestLog, "AbandonQuest", abandoned, "modernAbandon")
    end
end
local function initialize()
    if not db then
        if type(ConsolePortVRQuestHides)~="table" then ConsolePortVRQuestHides={} end
        db = ConsolePortVRQuestHides
        if type(db.hidden)~="table" then db.hidden={} end
        db.version = 2
        if journal then
            journal.Initialize(db, {
                Sync = syncHidden,
                Visible = function(id) return db.hidden[id] and completed(id)~=true and (not ready() or Questie.db.char.hidden[id]) end,
                Status = function(id)
                    if completed(id) then return "Completed / turned in."
                    elseif inLog(id) then return "Currently in your quest log."
                    elseif db.hidden[id] then return "On the auto-hide list."
                    else return "Released from the auto-hide list." end
                end,
                Unhide = function(id)
                    if not ready() then say("Wait until Questie is ready."); return end
                    pending[id], snapshots[id] = nil, nil
                    release(id,true)
                    say("Unhide requested for quest " .. id .. ". Its entry is removed when the unhide completes.")
                end,
            })
        end
        if journal.InitMinimap then journal.InitMinimap(db) end
    end
    if QuestieLoader then
        local module = journal.Safe(QuestieLoader.ImportModule,QuestieLoader,"QuestieQuest")
        if type(module)=="table" and type(module.HideQuest) == "function" and type(module.UnhideQuest) == "function" then quest = module end
    end
    if not hooked.questieUpdates and Questie and Questie.API
        and type(Questie.API.RegisterForQuestUpdates) == "function" and Questie.API.Enums and Questie.API.Enums.QuestUpdateTriggerReason then
        local reasons = Questie.API.Enums.QuestUpdateTriggerReason
        Questie.API.RegisterForQuestUpdates(function(id, _, reason)
            if not valid(id) or not journal.Public(reason) then return end
            syncNeeded=true
            frame:Show()
            if reason == reasons.QUEST_ABANDONED then
                pending[id] = GetTime() + 60
                -- Defer metadata reads to our own update handler.
                snapshots[id] = snapshots[id] or {id=id}
                lastAction = "Questie reported abandoned quest " .. id
            elseif reason == reasons.QUEST_TURNED_IN then
                turnedIn[id] = true
                pending[id] = nil
                snapshots[id] = nil
                if journal then journal.TurnedIn(id) end
                if ready() then release(id) end
            elseif reason == reasons.QUEST_ACCEPTED then
                turnedIn[id] = nil
                if journal then journal.Accepted(id) end
            end
        end)
        hooked.questieUpdates = true
    end
    installHooks()
end
local elapsed, restored = 0, false
frame:SetScript("OnUpdate", function(_, delta)
    if restored and not next(pending) and not next(releasing) and not syncNeeded then frame:Hide();return end
    elapsed = elapsed + delta
    if elapsed < 0.25 or not db then return end
    elapsed = 0
    if not ready() then report("activation","Questie readiness lost");frame:Hide();return end
    if inCombat() then frame:Hide();return end
    for id in pairs(releasing) do release(id) end
    if not restored then
        restored = true
        for id in pairs(db.hidden) do hide(id) end
    end
    if syncNeeded then syncHidden() end
    for id, deadline in pairs(pending) do
        if GetTime()>deadline then
            pending[id],snapshots[id]=nil,nil;report("abandon","expired without confirmed hide")
        elseif completed(id) then
            lastAction = "Skipped completed quest " .. id
            release(id); pending[id] = nil
            snapshots[id] = nil
        elseif completed(id)==false and inLog(id) == false then
            if hide(id) then
                if journal then
                    local snapshot=snapshots[id]
                    if not snapshot or not snapshot.title then snapshot=journal.Snapshot(id) end
                    journal.Record(id,snapshot)
                end
                pending[id], snapshots[id] = nil, nil
            end
        end
    end
end)
frame:SetScript("OnEvent", function(_, event, arg, second)
    if event=='ADDON_ACTION_BLOCKED' or event=='ADDON_ACTION_FORBIDDEN' then
        if journal.Public(arg) and journal.Public(second) then
            blockedActions[#blockedActions+1]={addon=tostring(arg or 'Unknown'),action=tostring(second or 'Unknown')}
            if #blockedActions>8 then table.remove(blockedActions,1) end
        end
        return
    end
    syncNeeded=true
    frame:Show()
    if event == "PLAYER_LOGIN" then loginTime = GetTime(); initialize()
    elseif event == "QUEST_TURNED_IN" and db and valid(arg) then
        turnedIn[arg] = true
        pending[arg] = nil
        snapshots[arg] = nil
        if journal then journal.TurnedIn(arg) end
        if ready() then release(arg) end
    elseif event == "QUEST_ACCEPTED" then
        -- Completion flags are still consulted, but a prior session's turn-in
        -- notification must not classify a new repeatable acceptance.
        local id = second or arg -- Classic: log index, quest ID; newer clients: quest ID.
        if valid(id) then
            turnedIn[id] = nil
            if journal then journal.Accepted(id) end
        end
    end
    -- QUEST_REMOVED is deliberately only a wake-up signal. It is not proof of
    -- abandonment, and can arrive before or long before QUEST_TURNED_IN.
    elapsed = 0.25
end)
for _, event in ipairs({"PLAYER_REGEN_ENABLED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_LOG_UPDATE"}) do
    frame:RegisterEvent(event)
end
for _,event in ipairs({'ADDON_ACTION_BLOCKED','ADDON_ACTION_FORBIDDEN'}) do
    if not C_EventUtils or not C_EventUtils.IsEventValid or C_EventUtils.IsEventValid(event) then pcall(frame.RegisterEvent,frame,event) end
end
SLASH_QUESTIEAUTOHIDE1 = "/qah"
SLASH_QUESTIEAUTOHIDE2 = "/questieautohide"
SlashCmdList.QUESTIEAUTOHIDE = function(msg)
    if not db then say("Please wait for login."); return end
    local command, arg = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "journal" or command == "" then
        if journal then journal.Toggle() end
    elseif command=='errors' then
        if #blockedActions==0 then say('No blocked actions recorded this session.');return end
        for _,entry in ipairs(blockedActions) do say(entry.addon..': '..entry.action) end
    elseif command=='compatibility' then
        if arg~='on' and arg~='off' then say('/qah compatibility on | off (requires a full reload)');return end
        db.legacyHooks=arg=='on'
        say('Compatibility hooks '..(db.legacyHooks and 'enabled' or 'disabled')..'. Reload the UI to apply.')
    elseif command=='minimap' then
        if journal.ShowMinimap then journal.ShowMinimap(arg~='hide') end
    elseif command == "unhide" then
        local id = tonumber(arg)
        if not valid(id) then say("Usage: /qah unhide QUEST_ID"); return end
        if not ready() then say("Wait until Questie is ready."); return end
        pending[id] = nil
        snapshots[id] = nil
        release(id,true)
        say("Unhide requested for quest " .. id .. " from the auto-hide list.")
    elseif command == "reset" then
        if not ready() then say("Wait until Questie is ready."); return end
        for id in pairs(db.hidden) do release(id,true) end
        pending = {}
        snapshots = {}
        local remaining=0
        for _ in pairs(db.hidden) do remaining=remaining+1 end
        if remaining==0 then
            report("reset","hidden list cleared");say("Auto-hide list cleared.")
        else
            report("reset","hidden entries remain")
            say("Unhide requested. Remaining hidden quests: "..remaining..".")
        end
    elseif command == "list" then
        local ids = {}
        for id in pairs(db.hidden) do ids[#ids + 1] = id end
        table.sort(ids)
        say(#ids .. " saved quest(s).")
        for _, id in ipairs(ids) do say(tostring(id)) end
    elseif command == "status" then
        say("Version 1.3.0")
        say(ready() and "Ready; automatic hiding is enabled." or "Waiting for compatible Questie initialization.")
        say("Native abandon hooks: " .. ((hooked.globalSet or hooked.modernSet) and "compatibility mode" or "disabled; using Questie notifications"))
        say("Questie abandon notifications: " .. (hooked.questieUpdates and "connected" or "unavailable"))
        say(lastAction)
    else
        say("/qah journal | status | errors | list | unhide QUEST_ID | reset | minimap show/hide | compatibility on/off")
    end
end

loginTime=GetTime()
initialize()
report("activation","abandon tracking registered")

end
end
