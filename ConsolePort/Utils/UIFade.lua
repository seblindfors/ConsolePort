local _, db = ...; db:Register('Alpha', {})
---------------------------------------------------------------
-- UIFade.lua: Taint-free alpha animation framework
---------------------------------------------------------------
-- Provides a framework for managing alpha animations without
-- risk of spreading taint.
-- Args:
--	Fade: frame, timeToFade, startAlpha, endAlpha, info
-- 	Flash: frame, fadeInTime, fadeOutTime, flashDuration, showWhenDone, flashInHoldTime, flashOutHoldTime, syncId

local FADE = CreateFrame('Frame')
local function SetAlpha(frame, alpha)
	getmetatable(frame).__index.SetAlpha(frame, alpha)
end

local active = {}
local releaseFlash
function FADE:Remove(frame)
	if active[frame] then
		active[frame] = nil
		tDeleteItem(self, frame)
		if #self == 0 then self:SetScript('OnUpdate', nil) end
	end
end

function FADE:Add(frame, info)
	if releaseFlash then releaseFlash(frame) end
	local previous = active[frame]
	if previous then
		-- Reversals start at the visible alpha. The latest completion owns the frame.
		if previous.endAlpha == info.endAlpha and previous.timeToFade == info.timeToFade
			and not previous.finishedFunc and not info.finishedFunc then return end
		info.startAlpha = frame:GetAlpha()
	end
	if not previous then tinsert(self, frame) end
	info.fadeTimer = 0
	active[frame] = info
	SetAlpha(frame, info.startAlpha)
	self:SetScript('OnUpdate', self.Update)
end

function FADE:Update(elapsed)
	for index = #self, 1, -1 do
		local frame = self[index]
		local info = active[frame]
		if info then
			info.fadeTimer = info.fadeTimer + elapsed
			if info.fadeTimer < info.timeToFade then
				local t = info.fadeTimer / info.timeToFade
				t = t*t*(3-2*t)
				SetAlpha(frame, info.startAlpha + t*(info.endAlpha-info.startAlpha))
			else
				SetAlpha(frame, info.endAlpha)
				if info.fadeTimer >= info.timeToFade + (info.fadeHoldTime or 0) then
					self:Remove(frame)
					if info.settledObserver then info.settledObserver() end
     if info.finishedFunc then info.finishedFunc(info.finishedArg1, info.finishedArg2, info.finishedArg3, info.finishedArg4) end
				end
			end
		end
	end
end

function db.Alpha.Goal(frame) return active[frame] and active[frame].endAlpha end

-- A replaced or cancelled fade discards its observer along with its state.
function db.Alpha.WhenSettled(frame,goal,callback)
 local info=active[frame]
 if info and info.endAlpha==goal then info.settledObserver=callback;return true end
end

function db.Alpha.Cancel(frame, alpha)
	FADE:Remove(frame)
	if alpha ~= nil then SetAlpha(frame, alpha) end
end

-- Native transform groups run only while visible and never own the frame's anchors.
function db.Alpha.Transform(frame, from, to, a, b, duration)
	local group=frame:CreateAnimationGroup()
	if from~=to then
		local scale=group:CreateAnimation('Scale')
		scale:SetScaleFrom(from,from); scale:SetScaleTo(to,to); scale:SetDuration(duration); scale:SetSmoothing('OUT')
	end
	local fade=group:CreateAnimation('Alpha')
	fade:SetFromAlpha(a); fade:SetToAlpha(b); fade:SetDuration(duration); fade:SetSmoothing('IN_OUT')
	return group,fade
end

-- Leave tooltip content, comparisons, closure and native outgoing fades with the owner.
function db.Alpha.AttachTooltip(tip)
	local last,group,fade
	tip:HookScript('OnShow',function(self)
		if self:IsForbidden() or self:IsProtected() or CPAPI.IsObjectRestricted(self) then return end
		local now=GetTime()
		if last and now-last < .12 then return end
		local alpha=CPAPI.Scrub(self:GetAlpha())
		if not alpha or alpha<=0 then return end
		if not group then group,fade=db.Alpha.Transform(self,1,1,0,1,.10) end
		fade:SetFromAlpha(alpha*.82); fade:SetToAlpha(alpha); group:Play()
	end)
	tip:HookScript('OnHide',function() if group then group:Stop() end; last=GetTime() end)
	return tip
end

-- Choose only a presentation delay. User-defined durations and actionable alerts
-- keep their original animation and deadlines.
function db.Alpha.AdaptRewardDuration(alert)
	if alert:IsForbidden() or alert:IsProtected() or CPAPI.IsObjectRestricted(alert) then return end
	local queue=alert.queue
	if not queue or not alert.waitAndAnimOut or not alert.waitAndAnimOut:IsPlaying()
		or not alert.ManagesOwnOutroAnimation
		or not alert:ManagesOwnOutroAnimation() or alert:IsMouseOver() or not AlertFrame_PlayOutAnimation then return end
	local duration=CPAPI.Scrub(alert.duration)
	if (issecretvalue and issecretvalue(alert.duration)) or duration~=nil and duration~=4 then return end
	local delay
	if queue==MoneyWonAlertSystem then delay=2.8
	elseif queue==LootAlertSystem and C_Item and C_Item.GetItemInfo then
		local link=CPAPI.Scrub(alert.hyperlink)
		if type(link)=='string' and link:find('item:',1,true) then
			local quality=CPAPI.Scrub(select(3,C_Item.GetItemInfo(link)))
			if quality and quality<=2 then delay=3 elseif quality and quality>=3 then delay=5.5 end
		end
	elseif queue==AchievementAlertSystem or queue==CriteriaAlertSystem or queue==WorldQuestCompleteAlertSystem
		or queue==NewPetAlertSystem or queue==NewMountAlertSystem or queue==NewToyAlertSystem
		or queue==NewCosmeticAlertFrameSystem or queue==LootUpgradeAlertSystem or queue==LegendaryItemAlertSystem then delay=5.5 end
	if delay then
		alert.waitAndAnimOut:Stop()
		AlertFrame_PlayOutAnimation(alert,delay)
	end
end

-- Convenience function for simple fade in
db.Alpha.FadeIn = function (frame, timeToFade, startAlpha, endAlpha, info)
	if not frame then return end
	local fadeInfo = info or {}
	fadeInfo.mode = 'IN'
	fadeInfo.timeToFade = timeToFade
	fadeInfo.startAlpha = startAlpha or 0.0
	fadeInfo.endAlpha = endAlpha or 1.0
	FADE:Add(frame, fadeInfo)
end;

-- Convenience function for simple fade out
db.Alpha.FadeOut = function (frame, timeToFade, startAlpha, endAlpha, info)
	if not frame then return end
	local fadeInfo = info or {}
	fadeInfo.mode = 'OUT'
	fadeInfo.timeToFade = timeToFade
	fadeInfo.startAlpha = startAlpha or 1.0
	fadeInfo.endAlpha = endAlpha or 0.0
	FADE:Add(frame, fadeInfo)
end;

-- Convenience function for localizing both faders
db.Alpha.Fader = setmetatable({
		In  = db.Alpha.FadeIn;
		Out = db.Alpha.FadeOut;
		Toggle = function(region, timeToFade, toggle, showOnFadeOut)
			if toggle then
				region:Show()
				db.Alpha.FadeIn(region, timeToFade, region:GetAlpha(), 1)
			else
				db.Alpha.FadeOut(region, timeToFade * 2, region:GetAlpha(), 0, not showOnFadeOut and {
					finishedFunc = region.Hide;
					finishedArg1 = region;
				} or nil)
			end
		end;
	}, {
	__call = function(self, type, ...)
		local func = type == 'in' and self.In or type == 'out' and self.Out
		return func(...)
	end;
});


---------------------------------------------------------------
-- Flash: Taint-free flash functions
---------------------------------------------------------------
local FLASH = CreateFrame('FRAME')

local flashing = {}
local FlashTimers = {}
local FlashTimerRefCount = {}

releaseFlash = function(frame)
	if not flashing[frame] then return end
	flashing[frame]=nil
	tDeleteItem(FLASH,frame)
	frame.flashTimer=nil
	local id=frame.syncId
	if id and FlashTimerRefCount[id] then
		FlashTimerRefCount[id]=FlashTimerRefCount[id]-1
		if FlashTimerRefCount[id]==0 then FlashTimers[id],FlashTimerRefCount[id]=nil,nil end
		frame.syncId=nil
	end
	if #FLASH==0 then FLASH:SetScript('OnUpdate',nil) end
end

-- Function to stop flashing
function FLASH:Stop(frame, alpha)
	flashing[frame]=nil
	tDeleteItem(self, frame)
	SetAlpha(frame, alpha or 1.0)
	frame.flashTimer = nil
	if frame.syncId then
		FlashTimerRefCount[frame.syncId] = FlashTimerRefCount[frame.syncId]-1
		if FlashTimerRefCount[frame.syncId] == 0 then
			FlashTimers[frame.syncId] = nil
			FlashTimerRefCount[frame.syncId] = nil
		end
		frame.syncId = nil
	end
	if frame.showWhenDone then
		frame:Show()
	else
		frame:Hide()
	end
end

-- Called every frame to update flashing frames
function FLASH:Update(elapsed)
	local frame
	local index = #self

	-- Update timers for all synced frames
	for syncId, timer in pairs(FlashTimers) do
		FlashTimers[syncId] = timer + elapsed
	end

	while index > 0 and self[index] do
		frame = self[index]
		frame.flashTimer = frame.flashTimer + elapsed

		if (frame.flashTimer > frame.flashDuration) and frame.flashDuration ~= -1 then
			self:Stop(frame)
		else
			local flashTime = frame.flashTimer
			local alpha

			if frame.syncId then
				flashTime = FlashTimers[frame.syncId]
			end

			flashTime = flashTime%(frame.fadeInTime+frame.fadeOutTime+(frame.flashInHoldTime or 0)+(frame.flashOutHoldTime or 0))
			if flashTime < frame.fadeInTime then
				alpha = flashTime/frame.fadeInTime
			elseif flashTime < frame.fadeInTime+(frame.flashInHoldTime or 0) then
				alpha = 1
			elseif flashTime < frame.fadeInTime+(frame.flashInHoldTime or 0)+frame.fadeOutTime then
				alpha = 1 - ((flashTime - frame.fadeInTime - (frame.flashInHoldTime or 0))/frame.fadeOutTime)
			else
				alpha = 0
			end

			SetAlpha(frame, alpha)
			frame:Show()
		end

		-- Loop in reverse so that removing frames is safe
		index = index - 1
	end

	if #self == 0 then
		self:SetScript('OnUpdate', nil)
	end
end

db.Alpha.Stop = function(frame, alpha)
	FLASH:Stop(frame, alpha)
end;

-- Function to start a frame flashing
db.Alpha.Flash = function(frame, fadeInTime, fadeOutTime, flashDuration, showWhenDone, flashInHoldTime, flashOutHoldTime, syncId)
	if frame then
		FADE:Remove(frame)
		local index = 1
		-- If frame is already set to flash then return
		while FLASH[index] do
			if FLASH[index] == frame then
				return
			end
			index = index + 1
		end

		if syncId then
			frame.syncId = syncId
			if FlashTimers[syncId] == nil then
				FlashTimers[syncId] = 0
				FlashTimerRefCount[syncId] = 0
			end
			FlashTimerRefCount[syncId] = FlashTimerRefCount[syncId]+1
		else
			frame.syncId = nil
		end

		-- Time it takes to fade in a flashing frame
		frame.fadeInTime = fadeInTime
		-- Time it takes to fade out a flashing frame
		frame.fadeOutTime = fadeOutTime
		-- How long to keep the frame flashing
		frame.flashDuration = flashDuration
		-- Show the flashing frame when the fadeOutTime has passed
		frame.showWhenDone = showWhenDone
		-- Internal timer
		frame.flashTimer = 0
		-- How long to hold the faded in state
		frame.flashInHoldTime = flashInHoldTime
		-- How long to hold the faded out state
		frame.flashOutHoldTime = flashOutHoldTime

		flashing[frame]=true
		tinsert(FLASH, frame)

		FLASH:SetScript('OnUpdate', FLASH.Update)
	end
end;
