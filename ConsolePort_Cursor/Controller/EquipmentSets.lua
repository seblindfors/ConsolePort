local env,db=CPAPI.GetEnv(...)
local hooks,api=env.Hooks,C_EquipmentSet
if not (api and api.GetEquipmentSetInfo and api.GetEquipmentSetIDs and api.DeleteEquipmentSet and StaticPopup_Show) then return end

local function note(...)
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local which='CONFIRM_DELETE_EQUIPMENT_SET'
local pending,owner,ownerID,hints,watching
local watched={}
local function member(ids,id)
	for index,value in ipairs(ids or {}) do if value==id then return index end end
end
local function manager()
	local m=PaperDollFrame and PaperDollFrame.EquipmentManagerPane
	if m and m.ScrollBox and m:IsVisible() then return m end
end
-- Selection is independent of cursor focus. ScrollBox rows are recycled.
local function selection(node)
	local m=manager()
	if not (m and node and not node:IsForbidden() and node.DeleteButton and node:IsVisible()
		and not InCombatLockdown() and not (GearManagerPopupFrame and GearManagerPopupFrame:IsVisible())) then return end
	local id=CPAPI.Scrub(node.setID)
	if type(id)~='number' or id<0 or id~=m.selectedSetID then return end
	local data=node.GetElementData and node:GetElementData()
	if not (data and data.index and m.equipmentSetIDs and m.equipmentSetIDs[data.index]==id and
		m.ScrollBox:FindFrame(data)==node) then return end
	local name,_,actual=api.GetEquipmentSetInfo(id)
	if actual==id and name and name~='' and node.text:GetText()==name then return id,name,data.index end
end

function hooks:ClearSetHint()
	if hints then hints:ToggleHintFocus(owner,false) end
	owner,ownerID,hints=nil,nil,nil
end
local function refreshHint()
	if owner or manager() then hooks:RefreshSetHint(env.Cursor and env.Cursor:GetCurrentNode()) end
end
function hooks:RefreshSetHint(node)
	if not owner and not (node and not node:IsForbidden() and node.DeleteButton and manager()) then return end
	local id=selection(node)
	if owner and (owner~=node or id~=ownerID) then self:ClearSetHint() end
	if not watching and manager() and PaperDollEquipmentManagerPane_Update then
		watching=true
		hooksecurefunc('PaperDollEquipmentManagerPane_Update',refreshHint)
		if GearManagerPopupFrame then
			GearManagerPopupFrame:HookScript('OnShow',refreshHint)
			GearManagerPopupFrame:HookScript('OnHide',refreshHint)
		end
		manager():HookScript('OnHide',function() hooks:ClearSetHint() end)
	end
	if not id or owner then return end
	hints=ConsolePort:ToggleHintFocus(node,true)
	if hints then
		owner,ownerID=node,id
		local hint=hints:AddHint(db('Settings/UICursorSpecial'),DELETE or 'Delete')
		note('gearHint',hint and hint:IsShown() and 'confirmed' or 'unverified',id,node.setID,'selected row')
	end
end

local function restore(op,deleted)
	local m,cursor=manager(),env.Cursor
	if not m or not cursor or not cursor:IsShown() or InCombatLockdown() or GetCurrentKeyBoardFocus() then
		note('gearFocus','restricted',op.id,nil,'manager unavailable')
		return
	end
	for _,name in ipairs(env.StaticPopupStack) do
		if _G[name] and _G[name]:IsVisible() then return note('gearFocus','restricted',op.id,nil,'another dialog') end
	end
	if deleted and member(m.equipmentSetIDs,op.id) and PaperDollEquipmentManagerPane_Update then
		PaperDollEquipmentManagerPane_Update(true)
	end
	local list=m.equipmentSetIDs or {}
	local idx=member(list,op.id) or math.min(op.index,#list)
	local target=list[idx]
	local box=m.ScrollBox
	local function find()
		if not target and m.NewSet then return m.NewSet end
		for _,row in box:EnumerateFrames() do
			if target and row.setID==target or not target and row:GetElementData().addSetButton then return row end
		end
	end
	local row=find()
	if not row and box.ScrollToElementDataIndex then
		box:ScrollToElementDataIndex(math.max(idx,1),nil,0,true)
		row=find()
	end
	local present=member(list,op.id)~=nil
	note('gearList',present~=deleted and 'confirmed' or 'mismatch',not deleted,present,op.id)
	if row and not row:IsForbidden() and row:IsVisible() then cursor:SetCurrentNodeIfActive(row) end
	local focused=row and not row:IsForbidden() and row:IsVisible() and cursor:GetCurrentNode()==row
	note('gearFocus',focused and 'restored' or 'incomplete',target or 'new',focused and (row.setID or 'new') or nil,op.id)
	refreshHint()
end
local function failure()
	UIErrorsFrame:AddMessage('Equipment set deletion could not be verified.',1,.2,.1)
end
local function settle(op,final)
	if op~=pending then return end
	local ids=api.GetEquipmentSetIDs()
	local gone=ids and not member(ids,op.id)
	op.settling=true
	if op.request and not gone and not final then
		C_Timer.After(.5,function() settle(op,true) end)
		return
	end
	pending=nil
	local phase=op.confirmed and not op.request and 'incomplete' or not ids and 'unverified' or op.request and (gone and 'confirmed' or 'failed') or
		(gone and 'unverified' or 'cancelled')
	note('gearDelete',phase,op.id,gone and 'absent' or ids and 'present' or 'unknown','native list')
	if gone then db:TriggerEvent('OnEquipmentSetDeleted',op.id) end
	if phase=='failed' or phase=='unverified' or phase=='incomplete' then failure() end
	restore(op,gone==true)
end
local function closed(dialog)
	local op=pending
	if op and dialog==op.dialog then
		-- Native dialogs may hide before running OnAccept.
		RunNextFrame(function() settle(op) end)
	end
end
local observing
function hooks:ConfirmSetDelete(node)
	local id,name,index=selection(node)
	if not id then return false end
	if pending then return true end
	note('gearDelete','input',id,node.setID,'special')
	if not observing then
		observing=true
		if StaticPopup_OnClick then
			hooksecurefunc('StaticPopup_OnClick',function(popup,index)
				if pending and popup==pending.dialog and not pending.settling then
					pending.confirmed=index==1
					note('gearDecision',index==1 and 'confirmed' or 'cancelled',pending.id,index,'dialog button')
				end
			end)
		end
		hooksecurefunc(api,'DeleteEquipmentSet',function(actual)
			if not pending or pending.settling then return end
			if pending.id~=actual then return note('gearIdentity','mismatch',pending.id,actual,'native delete') end
			pending.request=true
			note('gearDelete','dispatched',pending.id,actual,'native accept')
		end)
	end
	local dialog=StaticPopup_Show(which,name,nil,id)
	if not dialog then
		note('gearDelete','failed',id,nil,'dialog unavailable')
		failure()
		return true
	end
	pending={id=id,index=index,dialog=dialog}
	if not watched[dialog] then watched[dialog]=true;dialog:HookScript('OnHide',closed) end
	local first=dialog.GetButton1 and dialog:GetButton1() or dialog.button1
	local matches=dialog:IsVisible() and dialog.which==which and dialog.data==id
	note('gearDialog',matches and 'confirmed' or 'unverified',id,dialog.data,
		first and env.Cursor:GetCurrentNode()==first and 'accept focused' or 'focus unverified')
	return true
end
