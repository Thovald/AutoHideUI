local _, Private = ...
local Main = Private.Main
local Fading = Private.Fading
local Frames = Private.Frames
local ApplyAlpha = Frames.ApplyAlpha

local  max, min = max, min

local FADE_QUEUE = {}
local FADE_QUEUE_SET = {} -- for easier lookups
local totalElapsed = 0
local FADE_THROTTLE = 0.02
local pendingFades = {}
Fading.offsetForFadeDelay = 0

local function RemoveFromFadeQueue(frame)
    if FADE_QUEUE_SET[frame] then
        tDeleteItem(FADE_QUEUE, frame)
        FADE_QUEUE_SET[frame] = nil
    end
end

local function PickPreferredAlpha(a1, a2, mode)
    local maxMin = mode == 1 and max or min
    return a1 and maxMin(a1, a2) or a2
end

local function GetCurrentAlpha(group)
    local alphaFrame
    local fallbackAlpha
    local idleAlpha = group.config.idleAlpha

    for _, frame in pairs(group.frames) do
        local visibilityInfo = Main.framesThatToggleVisibility[frame]
        if not Main.helperFrames[frame] and not (visibilityInfo and visibilityInfo.instantVisibility) then
            local state = frame._ahuiAlpha
            if state then
                local fadeFactor = state.fadeFactor
                fallbackAlpha = fallbackAlpha and min(fallbackAlpha, fadeFactor) or fadeFactor

                if frame:IsVisible() then
                    alphaFrame = alphaFrame and min(alphaFrame, fadeFactor) or fadeFactor
                end
            end
        end
    end

    return alphaFrame or fallbackAlpha or group.states.endAlpha or idleAlpha
end

local function GetTargetAlpha(group)
    local alpha
    local activeConditions = group.states.activeConditions

    for _, cAlpha in pairs(activeConditions.priority) do
        if cAlpha then
            alpha = PickPreferredAlpha(alpha, cAlpha, group.config.prioAlphaPref)
        end
    end

    if alpha then
        group.states.priorityFade = true
        return alpha
    else
        group.states.priorityFade = false
    end

    for i, cAlpha in pairs(activeConditions.normal) do
        if cAlpha then
            alpha = PickPreferredAlpha(alpha, cAlpha, group.config.normalAlphaPref)
        end
    end

    return alpha or group.config.idleAlpha
end

local function GetFrameAlpha(frame, targetAlpha)
    local visibilityInfo = Main.framesThatToggleVisibility[frame]
    if visibilityInfo and visibilityInfo.instantVisibility then
        return targetAlpha >= visibilityInfo.threshold and 1 or 0
    end
    return targetAlpha
end

function Fading.SetGroupAlpha(group, targetAlpha)
    if group.overrideDB then
        targetAlpha = group.overrideDB.alpha
    end

    local newAlpha = targetAlpha or GetTargetAlpha(group)
    group.states.endAlpha = newAlpha
    for _, frame in pairs(group.frames) do
        if not Main.helperFrames[frame] then
            local visibilityInfo = Main.framesThatToggleVisibility[frame]
            if visibilityInfo and visibilityInfo.instantVisibility then
                RemoveFromFadeQueue(frame)
                frame._ahuiFadeInfo = nil
            end

            ApplyAlpha(frame, frame._ahuiAlpha, GetFrameAlpha(frame, newAlpha))
        end
    end
end

function Fading.SetAllAlpha(targetAlpha)
    for _, group in ipairs(Main.activeGroups) do
        Fading.SetGroupAlpha(group, targetAlpha)
    end
    Fading.UpdateAllFrameVisibility()
end

local function ApplyFadeAlpha(frame, alpha)
    local state = frame._ahuiAlpha
    if state then
        ApplyAlpha(frame, state, alpha)
        return state.fadeFactor
    end

    frame:SetAlpha(alpha)
    return alpha
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Fade Stuff
-- ─────────────────────────────────────────────────────────────────────────────

local function AutoHide_FrameFade_OnUpdate(self, elapsed)
    totalElapsed = totalElapsed + elapsed
    if totalElapsed < FADE_THROTTLE then
        return
    end

    -- if throttle is lower than current framerate, we use this to adjust alphaStep
    local framerateDiff = totalElapsed/FADE_THROTTLE

    local index = 1
	local frame, fadeInfo, newAlpha

	while FADE_QUEUE[index] do
		frame = FADE_QUEUE[index]
		fadeInfo = frame._ahuiFadeInfo
		fadeInfo.fadeTimer = fadeInfo.fadeTimer + totalElapsed

		if fadeInfo.fadeTimer < fadeInfo.fadeDuration then
            newAlpha = fadeInfo.currentAlpha + (fadeInfo.alphaStep * framerateDiff)
            fadeInfo.currentAlpha = ApplyFadeAlpha(frame, newAlpha)
		else
            ApplyFadeAlpha(frame, fadeInfo.endAlpha)
            RemoveFromFadeQueue(frame)
            frame._ahuiFadeInfo = nil
            if fadeInfo.finishedFunc then
                fadeInfo.finishedFunc(fadeInfo.finishedArg1, fadeInfo.finishedArg2, fadeInfo.finishedArg3, fadeInfo.finishedArg4)
                fadeInfo.finishedFunc = nil
            end
		end

		index = index + 1
	end

    totalElapsed = 0

	if #FADE_QUEUE == 0 then
		self:SetScript("OnUpdate", nil)
	end
end

function Fading.StartFadeScript()
    Main.frame:SetScript("OnUpdate", AutoHide_FrameFade_OnUpdate)
end

function Fading.AddToFadeQueue(frame)
    if not FADE_QUEUE_SET[frame] then
        tinsert(FADE_QUEUE, frame)
        FADE_QUEUE_SET[frame] = true
    end
end

function Fading.WipeFadeQueue()
    Main.frame:SetScript("OnUpdate", nil)
    for _, frame in pairs(FADE_QUEUE) do
        frame._ahuiFadeInfo = nil
    end

    wipe(FADE_QUEUE)
    wipe(FADE_QUEUE_SET)
end

function Fading.RemoveGroupFromFadeQueue(group)
    for _, frame in ipairs(group.frames) do
        RemoveFromFadeQueue(frame)
        frame._ahuiFadeInfo = nil
    end
end

function Fading.SetVisibilityFromAlpha(frame, endAlpha, threshold)
    if Main.inCombat and frame:IsProtected() then
        return
    end

    if endAlpha > threshold then
        Frames.SetFrameShown(frame, frame._ahuiVisibility)
    else
        Frames.SetFrameHidden(frame, frame._ahuiVisibility)
    end
end

local function UpdateFrameVisibility(frame, frameInfo, targetAlpha)
    if (Main.inCombat and frame:IsProtected()) or not frameInfo then
        return
    end
    local isShown = frame:IsShown()
    local alpha = targetAlpha or frameInfo.group.states.endAlpha

    if alpha >= frameInfo.threshold and not isShown then
        Frames.SetFrameShown(frame, frame._ahuiVisibility)
    elseif alpha < frameInfo.threshold and isShown then
        Frames.SetFrameHidden(frame, frame._ahuiVisibility)
    end
end

local function SetInstantVisibilityFrame(frame, targetAlpha, visibilityInfo)
    RemoveFromFadeQueue(frame)
    frame._ahuiFadeInfo = nil
    ApplyAlpha(frame, frame._ahuiAlpha, GetFrameAlpha(frame, targetAlpha))
    UpdateFrameVisibility(frame, visibilityInfo, targetAlpha)
end

function Fading.UpdateAllFrameVisibility(setVisibilityToValue)
    for frame, frameInfo in pairs(Main.framesThatToggleVisibility) do
        if frameInfo.isInUse then
            if setVisibilityToValue == nil or not frame:IsProtected() then
                UpdateFrameVisibility(frame, frameInfo)
            elseif setVisibilityToValue then
                Frames.SetFrameShown(frame, frame._ahuiVisibility)
            else
                Frames.SetFrameHidden(frame, frame._ahuiVisibility)
            end
        end
    end
end

local function HandleVisibilityForFade(frame, fadeInfo)
    if not Main.framesThatToggleVisibility[frame] then
        return
    end

    if fadeInfo.mode == "OUT" then
        fadeInfo.finishedFunc = UpdateFrameVisibility
        fadeInfo.finishedArg1 = frame
        fadeInfo.finishedArg2 = Main.framesThatToggleVisibility[frame]
    else
        UpdateFrameVisibility(frame, Main.framesThatToggleVisibility[frame])
    end
end

function Fading.IsFadeInProgress(states)
    return GetTime() < states.fadeEndTime
end

function Fading.CancelPendingFade(group)
    if pendingFades[group] and pendingFades[group].timer then
        pendingFades[group].timer:Cancel()
        pendingFades[group] = nil
    end
end

local function GetFadeDuration(group)
    return group.states.fadeMode == "OUT" and group.config.durationFadeOut or group.config.durationFadeIn
end

local function PlayFadeAnimation(group, alphaStep)
    for _, frame in pairs(group.frames) do
        if not Main.helperFrames[frame] then
            local visibilityInfo = Main.framesThatToggleVisibility[frame]
            if visibilityInfo and visibilityInfo.instantVisibility then
                SetInstantVisibilityFrame(frame, group.states.endAlpha, visibilityInfo)
            else
                RemoveFromFadeQueue(frame) -- in case user managed to add frames to multiple groups
                frame._ahuiFadeInfo = {
                    mode = group.states.fadeMode,
                    fadeDuration = GetFadeDuration(group),
                    startAlpha = group.states.startAlpha,
                    endAlpha = group.states.endAlpha,
                    currentAlpha = group.states.startAlpha,
                    fadeTimer = 0,
                    alphaStep = alphaStep
                }
                HandleVisibilityForFade(frame, frame._ahuiFadeInfo)
                Fading.AddToFadeQueue(frame)
            end
        end
    end

    if #FADE_QUEUE > 0 then
        Fading:StartFadeScript()
    end
end

local function FadeImmediately(group)
    for _, frame in pairs(group.frames) do
        if not Main.helperFrames[frame] then
            local frameVisibilityInfo = Main.framesThatToggleVisibility[frame]
            if frameVisibilityInfo and frameVisibilityInfo.instantVisibility then
                SetInstantVisibilityFrame(frame, group.states.endAlpha, frameVisibilityInfo)
            else
                ApplyAlpha(frame, frame._ahuiAlpha, GetFrameAlpha(frame, group.states.endAlpha))
                if frameVisibilityInfo then
                    UpdateFrameVisibility(frame, frameVisibilityInfo)
                end
            end
        end
    end
end

function Fading.GetRequiredSteps(fadeDuration)
    return max(1, fadeDuration / FADE_THROTTLE)
end

local function ApplyFade(group, targetAlpha)
    Fading.CancelPendingFade(group)

    local states = group.states

    if Fading.IsFadeInProgress(states) then
        states.startAlpha = GetCurrentAlpha(group)
    else
        states.startAlpha = states.endAlpha
    end

    states.endAlpha = targetAlpha

    local fadeDuration = GetFadeDuration(group)
    states.fadeEndTime = GetTime() + fadeDuration

    local requiredSteps = Fading.GetRequiredSteps(fadeDuration)

    if requiredSteps >= 2 then
        local alphaDiff = states.endAlpha - states.startAlpha
        local alphaStep =  alphaDiff / requiredSteps
        PlayFadeAnimation(group, alphaStep)
    else
        Fading.RemoveGroupFromFadeQueue(group)
        FadeImmediately(group)
    end

end

local function ScheduleFade(group, targetAlpha, delay, fadeMode)
    local pendingFade = pendingFades[group]
    if pendingFade and pendingFade.fadeMode ~= fadeMode then
        Fading.CancelPendingFade(group)
    elseif pendingFade then
        pendingFade.targetAlpha = targetAlpha
        return
    end

    local timer = C_Timer.NewTimer(delay, function()
        local fadeInfo = pendingFades[group]
        if not fadeInfo then
            return
        end

        local currentTarget = GetTargetAlpha(group)
        if currentTarget == fadeInfo.targetAlpha then
            ApplyFade(group, currentTarget)
        end

        pendingFades[group] = nil
    end)

    pendingFades[group] = {
        timer = timer,
        fadeMode = fadeMode,
        targetAlpha = targetAlpha,
    }
end

local function ShouldDelayFade(group)
    local fadeInDelay = group.config.fadeInDelay + Fading.offsetForFadeDelay
    local fadeOutDelay = group.config.fadeOutDelay + Fading.offsetForFadeDelay
    if group.states.fadeMode == "IN" and fadeInDelay > 0 then
        return true, fadeInDelay
    elseif group.states.fadeMode == "OUT" and fadeOutDelay > 0 then
        return true, fadeOutDelay
    else
        return false, 0
    end
end

function Fading.FadeGroup(group)
    if group.overrideDB then
        return
    end

    local targetAlpha = GetTargetAlpha(group)
    if targetAlpha == group.states.endAlpha then
        Fading.CancelPendingFade(group)
        return
    end

    local fadeMode = targetAlpha > group.states.endAlpha and "IN" or "OUT"
    group.states.fadeMode = fadeMode

    local shouldDelayFade, delay = ShouldDelayFade(group)
    if shouldDelayFade then
        ScheduleFade(group, targetAlpha, delay, fadeMode)
    else
        ApplyFade(group, targetAlpha)
    end
end

function Fading.FadeAllGroups()
    for _, group in ipairs(Main.activeGroups) do
        Fading.FadeGroup(group)
    end
end

function Fading.ResetPendingFades()
    for _, fadeInfo in pairs(pendingFades) do
        if fadeInfo and fadeInfo.timer then
            fadeInfo.timer:Cancel()
        end
    end
    wipe(pendingFades)
end