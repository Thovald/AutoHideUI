local _, Private = ...
local L = LibStub("AceLocale-3.0"):GetLocale("AutoHideUI")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
Private.Main = {}
Private.Config = {}
Private.Frames = {}
Private.Fading = {}
Private.FrameFinder = {}
Private.MouseoverAreas = {}
Private.Changelog = {}
Private.ManualControl = {}
Private.ConditionsTab = {}
Private.FramesTab = {}
Private.Migration = {}

Private.isMainline = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
Private.isForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
Private.flavor = Private.isForever and "Forever" or "Mainline"

local Main = Private.Main
local Config = Private.Config
local Frames = Private.Frames
local Fading = Private.Fading
local ManualControl = Private.ManualControl
local ConditionsTab = Private.ConditionsTab
local MouseoverAreas = Private.MouseoverAreas
local Migration = Private.Migration

-- unlike systemFrame, Main.frame's events are registered based on which conditions are enabled
Main.frame = CreateFrame("Frame", "AutoHideUI")
local systemFrame = CreateFrame("Frame")
systemFrame:RegisterEvent("ADDON_LOADED")
systemFrame:RegisterEvent("PLAYER_LOGIN")
systemFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
systemFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
systemFrame:RegisterEvent("FIRST_FRAME_RENDERED")
systemFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
systemFrame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")

-- these are what we read and write to on runtime
Main.activeStrings = {} -- [frameString] = { frames = {frameObject, ...}, args = {} , group = reference to parent group}
Main.activeGroups = {} -- [1] = { frames = {frameObject, ...}, config = {}, states = {}, conditions = {combat = {}, ...}}
Main.activeFrames = {} -- {frameObject = {isInUse = bool, isCustom = bool, group = groupTable, frameString = string}, ...}

-- mouseover stuff
local GetCursorPosition = GetCursorPosition
local cursorX, cursorY = -1, -1 -- -1 to force a poll on login if mouse never moved
local MOUSEOVER_PREFERENCE = "polling" -- "hooks" or "polling", can be overriden per frame
local mouseoverTicker
local mouseoverFrames = {} -- {frameObject = groupTable, ...}
local mouseoverGroups = {} -- {groupTable = true, ...}
local hookedMouseoverFrames = {}
local hookedMouseoverGroups = {}
local isPollingDirty = true
local MOUSE_TICKER_INTERVAL = 0.125

-- health-check stuff
local TIME_TO_FLAG_FULL_HEALTH = 3
local healthStates = {
    player = {
        isMissingHealth = false,
        maxHealthChangeTime = 0,
        timer = nil,
    },
    party = {
        isMissingHealth = false,
        maxHealthChangeTime = 0,
        timer = nil,
    }
}
local PARTY_UNITS = {
    party1 = true,
    party2 = true,
    party3 = true,
    party4 = true,
}

-- power-check stuff
local TIME_TO_FLAG_IDLE_POWER = 3
local powerState = {
    currentPower = "",
    rawPowerType = nil,
    byType = {},
    maxPowerChangeTimes = {},
    powerTypeTransition = nil,
}

-- mapping of power types to condition names
local CONDITION_POWER_MAPPING = {
    MANA = "powerMana",
    RAGE = "powerRage",
    FOCUS = "powerFocus",
    ENERGY = "powerEnergy",
    RUNIC_POWER = "powerRunicPower",
    LUNAR_POWER  = "powerLunarPower",
    MAELSTROM = "powerMaelstrom",
    INSANITY = "powerInsanity",
    FURY = "powerFury",
}

local INSTANCE_TYPE_MAPPING = {
    pvp = "instanceBattleground",
    arena = "instanceArena",
    party = "instanceDungeon",
    raid = "instanceRaid",
    scenario = "instanceScenario",
    neighborhood = "instanceNeighborhood",
    interior = "instanceHousing",
}

Main.DEFAULT_STATES = {
    startAlpha = 1,
    endAlpha = 1,
    fadeEndTime = 0, -- if GetTime() < fadeEndTime we measure and use currentAlpha as startAlpha
    lastMouseover = nil, -- combined polling/hook state; only update when it changes.
    isPolledMouseover = false,
    fadeMode = "",
    priorityFade = false, -- if fadeMode == "OUT" and priority, we fade out without delay
    activeConditions = { -- key: name of condition -- value: false or alpha of condition
        normal = {},
        priority = {},
    },
}

Main.inCombat = InCombatLockdown()
local isTurning = false
local isMoving = IsPlayerMoving()
local isFalling = IsFalling("player")
local isFallingTicker
local FALLING_TICKER_INTERVAL = 0.25
local isMounted = IsMounted()
local isFlightShape = false
local isFlying = IsFlying()
local isGliding = C_PlayerInfo.GetGlidingInfo()
local isInteracting = false
local isFlyingTicker
local FLYING_TICKER_INTERVAL = 0.25
local lastLowHealthVis = LowHealthFrame:IsVisible()
local lastInstanceCheck = 0
local lastDelve = C_DelvesUI.HasActiveDelve()
local INSTANCE_THROTTLE = 1
Main.runAfterCombat = {} -- {{fn, arg1, arg2, ...}, ...}
Main.framesThatToggleVisibility = {} -- {frame = {threshold = 0.1, group = groupTable }, ...}
Main.helperFrames = {} -- generic helper frames for mouseover
Main.refreshFramesOnSpecChange = false

local DRUID_FORMS= {
    {
        [3] = true, -- Travel/Mount Form
        [4] = true, -- Aquatic Form
        [27] = true, -- Swift Flight Form
        [29] = true, -- Flight Form
    },
    {
        [3] = true, -- Travel/Mount Form
        [27] = true, -- Swift Flight Form
        [29] = true, -- Flight Form
    },
    {}, -- user selected "None"
}

local GetTime, pairs, ipairs, C_Timer
    = GetTime, pairs, ipairs, C_Timer
local IsFalling, IsPlayerMoving, IsInInstance, IsMounted, GetShapeshiftFormID, UnitInVehicle,             HasOverrideActionBar, CanExitVehicle, UnitInVehicleControlSeat, UnitHasVehicleUI
    = IsFalling, IsPlayerMoving, IsInInstance, IsMounted, GetShapeshiftFormID, UnitInVehicle, C_ActionBar.HasOverrideActionBar, CanExitVehicle, UnitInVehicleControlSeat, UnitHasVehicleUI
local UnitCastingInfo, UnitChannelInfo, IsResting, IsFlying, UnitExists, UnitCanAttack,            HasActiveDelve,                            IsInteractingWithNpcOfType
    = UnitCastingInfo, UnitChannelInfo, IsResting, IsFlying, UnitExists, UnitCanAttack, C_DelvesUI.HasActiveDelve, C_PlayerInteractionManager.IsInteractingWithNpcOfType

-- ─────────────────────────────────────────────────────────────────────────────
-- Setup
-- ─────────────────────────────────────────────────────────────────────────────

local function InitMinimapButton()
    local LDB = LibStub("LibDataBroker-1.1")
    local icon = LibStub("LibDBIcon-1.0")

    local myDataObject = LDB:NewDataObject("AutoHideUI", {
        type = "data source",
        text = "Auto Hide UI",
        icon = "Interface\\AddOns\\AutoHideUI\\Media\\Icon.tga",

        OnClick = function(self, button)
            if button == "LeftButton" then
                Config.ToggleOptionsMenu()
            end
        end,

        OnTooltipShow = function(tooltip)
            tooltip:AddLine("Auto Hide UI")
        end,
    })

    Private.minimapButton = Private.db.global.minimapButton
    icon:Register("AutoHideUI", myDataObject, Private.minimapButton)
end

function Main.frame:SetProfile(newProfile)
    Config.SetProfile(newProfile)
end

function Private:OnProfileChanged()
    Config.SetSelectedGroup(true)
    Config.RebuildUI()
end

function Private:OnNewProfile(_, AceTable)
    -- defaultGroup is not part of defaultProfile anymore.
    -- adding defaultGroup to profile after profile creation.
    local profileName = AceTable:GetCurrentProfile()
    local profile = AceTable.profiles[profileName]
    local defaultGroup = Config.GetDefaultGroup(L["name_defaultGroup"])
    tinsert(profile.groups, defaultGroup)
    Config.SetSelectedGroup(true)
    Config.RebuildUI()
end

local function UpdateVersion()
    Private.db.global.version_last = Private.db.global.version or "1.0.0"
    Private.db.global.version = C_AddOns.GetAddOnMetadata("AutoHideUI", "version")
end

local function UpdateGlobalDB()
    -- anything that's not profile-specific
    for k,v in pairs(Config.DB_GLOBALS) do
        if Private.db.global[k] == nil then
            Private.db.global[k] = v
        end
    end

    UpdateVersion()
end

local function InitDB()
    local defaultProfile = Config.GetDefaultProfile()
    Private.db = LibStub("AceDB-3.0"):New("AutoHideUIDB", defaultProfile, true)

    Private.db.RegisterCallback(Private, "OnNewProfile", "OnNewProfile")
    Private.db.RegisterCallback(Private, "OnProfileReset", "OnNewProfile")
    Private.db.RegisterCallback(Private, "OnProfileChanged", "OnProfileChanged")
    Private.db.RegisterCallback(Private, "OnProfileCopied", "OnProfileChanged")

    Config.RegisterOptions()
    UpdateGlobalDB()
    Migration.UpdateDB()

    InitMinimapButton()
    Config.UpdateMinimapButtonVisibility()
end

local function InitOptions()
    Config.SetSelectedGroup()
    Config.CreateOptionsMenu()
    Config.SetHooksForMenus()
end

local function RegisterEventsInCondition(condition)
    local events
    local parents = {}

    for _, info in ipairs(ConditionsTab.CONDITION_DEFINITIONS) do
        if info.name == condition and info.events then
            events = info.events
            break
        elseif info.type == "parent" then
            parents[info.name] = info
        elseif info.name == condition and info.type == "child" then
            events = parents[info.parent].events
        end
    end

    for _, event in pairs(events) do
        Main.frame:RegisterEvent(event)
    end
end

local function RegisterEventsInGroup(group)
    for condition, info in pairs(group.conditions) do
        if info.enabled then
            RegisterEventsInCondition(condition)
        end
    end
end

local function RegisterAllEvents()
    Main.frame:UnregisterAllEvents()
    for _, group in ipairs(Main.activeGroups) do
        RegisterEventsInGroup(group)
    end
end

local function UnregisterAllEvents()
    Main.frame:UnregisterAllEvents()
end

local function ResetGroupStates(states)
    for k, v in pairs(states) do
        if type(v) == "table" then
            states[k] = CopyTable(Main.DEFAULT_STATES[k])
        else
            states[k] = Main.DEFAULT_STATES[k]
        end
    end
end

local function ResetAllGroupStates()
    for _, group in ipairs(Main.activeGroups) do
        ResetGroupStates(group.states)
    end
end

local function GetGroupsForMouseoverFrame(frameGroup, globalGroups)
    -- returns which groups should be triggered when mousing over frames of this group
    local groupList = {frameGroup}

    for group in pairs(globalGroups) do
        if group ~= frameGroup then
            tinsert(groupList, group)
        end
    end

    return groupList
end

local function ResetStates()
    Fading.WipeFadeQueue()
    ResetAllGroupStates()
    healthStates.player.isMissingHealth = false
    healthStates.party.isMissingHealth = false
    Fading.ResetPendingFades()
end

function Main.CancelTicker(ticker)
    if ticker then
        ticker:Cancel()
    end
end

local function CancelTickers()
    Frames.CancelMissingFramesTimer()
    Main.CancelTicker(mouseoverTicker)
    mouseoverTicker = nil
    Main.CancelTicker(isFlyingTicker)
    isFlyingTicker = nil
    Main.CancelTicker(isFallingTicker)
    isFallingTicker = nil
end

local function ClearQueues()
    Fading.ResetPendingFades()
    Fading.WipeFadeQueue()
    wipe(Main.runAfterCombat)
end

local function ResetAddon()
    Frames.CancelMissingFramesTimer()
    Frames.ResetFrames()
    MouseoverAreas.ClearAreas()
    ResetStates()
    wipe(Main.framesThatToggleVisibility)
end

local function UpdatePlayerInfo()
    isTurning = false
    isMoving = IsPlayerMoving()
    isFlying = IsFlying()
    isFalling = IsFalling("player")
    isGliding = C_PlayerInfo.GetGlidingInfo()
    lastLowHealthVis = LowHealthFrame:IsVisible()
    lastDelve = C_DelvesUI.HasActiveDelve()
    Main.inCombat = InCombatLockdown()
    Main.UpdateCurrentPower("player")
end

local function InitAddon()
    UpdatePlayerInfo()
    Frames.InitFrames()
    Fading.ResetPendingFades()
    RegisterAllEvents()
    MouseoverAreas.CreateAreas()
    Frames.ToggleHelperFrames() -- must be before mouseover stuff!
    Main.SetupMouseover()
    Main.UpdateAllConditions()
    Fading.SetAllAlpha()
    ManualControl.StartListening()
end

function Main.SuspendAddon()
    UnregisterAllEvents()
    CancelTickers()
    ClearQueues()
    ManualControl.StopListening()
    ManualControl.DisableAllOverrides()
    Frames.ResetFrames()
end

function Main.ReInitAddon()
    ResetAddon()
    InitAddon()
end

function Main.GetErrorTitleString()
    return "|cff80ffffAutoHideUI: |r"
end

function Main.ColorString(string, clr)
    local clrTable = {
        red = "|cffff5959",
        green = "|cff59ff59",
        blue = "|cff80ffff",
        gold = "|cFFFFD100",
    }

    local clrString = clrTable[clr]
    if clrString then
        return clrString .. string .. "|r"
    else
        return string
    end
end

local function RunAfterCombatQueue()
    for _, entry in ipairs(Main.runAfterCombat) do
        local func = entry[1]
        if type(func) == "function" then
            func(unpack(entry, 2))
        end
    end
    wipe(Main.runAfterCombat)
end

local function GetConditionRelationships(conditionName)
    for _, conditionInfo in ipairs(ConditionsTab.CONDITION_DEFINITIONS) do
        if conditionInfo.name == conditionName then
            return conditionInfo.type, conditionInfo.parent
        end
    end
end

function Main.GetConditionsSettings(conditionsDB)
    -- some conditions may inherit their settings from their parent-condition.
    -- or they may use their own override settings.
    -- so we can't use the db directly and instead need to determine the actual values first.
    local conditions = {}

    for conditionName, conditionInfo in pairs(conditionsDB) do
        local conditionType, parentName = GetConditionRelationships(conditionName)

        if conditionType == "default" then
            conditions[conditionName] = CopyTable(conditionInfo)
        elseif conditionType == "child" then
            local childInfo
            local parentInfo = conditionsDB[parentName]
            local isChildEnabled = conditionInfo.enabled and parentInfo.enabled
            local useOverride = conditionInfo.customize

            if isChildEnabled and not useOverride then
                -- inheriting parent settings
                childInfo = CopyTable(parentInfo)
            elseif isChildEnabled and useOverride then
                -- using child's override settings
                childInfo = CopyTable(conditionInfo)
            else
                -- child is not enabled
                childInfo = CopyTable(conditionInfo)
                childInfo.enabled = false
            end

            conditions[conditionName] = childInfo
        end
    end

    return conditions
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Conditions
-- ─────────────────────────────────────────────────────────────────────────────

local function UpdateActiveConditions(group, condition, value)
    if not group.conditions[condition].enabled then
        return
    end

    local activeConditions = group.states.activeConditions

    if value then
        local conditionData = group.conditions[condition]
        local alpha = conditionData.alpha
        local priority = conditionData.priority

        if priority then
            activeConditions.priority[condition] = alpha
        else
            activeConditions.normal[condition] = alpha
        end
    else
        activeConditions.priority[condition] = false
        activeConditions.normal[condition] = false
    end
end

local function MouseoverGroupNeedsUpdate(group, isMouseOver)
    if group.states.lastMouseover == isMouseOver then
        return false
    end

    group.states.lastMouseover = isMouseOver
    UpdateActiveConditions(group, "mouseover", isMouseOver)
    return true
end

local function EditHookedMouseoverGroups(group, operation)
    if operation == "add" then
        hookedMouseoverGroups[group] = hookedMouseoverGroups[group] or 0
        hookedMouseoverGroups[group] = hookedMouseoverGroups[group] + 1
    elseif operation == "remove" then
        if not hookedMouseoverGroups[group] then
            return
        end

        if hookedMouseoverGroups[group] == 1 then
            hookedMouseoverGroups[group] = nil
        else
            hookedMouseoverGroups[group] = hookedMouseoverGroups[group] - 1
        end
    end
end

local function UpdateHookedMouseover(self, isMouseOver)
    local mouseoverInfo = self._ahuiMouseover
    if not mouseoverInfo or mouseoverInfo.isMouseOver == isMouseOver then
        return
    end

    mouseoverInfo.isMouseOver = isMouseOver

    if isMouseOver then
        for _, group in ipairs(mouseoverInfo.groups) do
            EditHookedMouseoverGroups(group, "add")
            group.states.isPolledMouseover = false
        end
    else
        for _, group in ipairs(mouseoverInfo.groups) do
            EditHookedMouseoverGroups(group, "remove")
        end
        isPollingDirty = true -- if frame disappeared while cursor didnt move
    end

    for _, group in ipairs(mouseoverInfo.groups) do
        if MouseoverGroupNeedsUpdate(group, isMouseOver) then
            Fading.FadeGroup(group)
        end
    end
end

local function AttachMouseoverHooks(frame, groups)
    if not hookedMouseoverFrames[frame] then
        frame:HookScript("OnEnter", function(self)
            UpdateHookedMouseover(self, true)
        end)
        frame:HookScript("OnLeave", function(self)
            UpdateHookedMouseover(self, false)
        end)
    end

    frame._ahuiMouseover = {
        groups = groups,
        isMouseOver = false,
    }
    hookedMouseoverFrames[frame] = true
end

function Main.SetupMouseover()
    wipe(mouseoverFrames)
    wipe(mouseoverGroups)
    wipe(hookedMouseoverGroups)
    isPollingDirty = true

    for frame in pairs(hookedMouseoverFrames) do
        frame._ahuiMouseover = nil
    end

    local globalGroups = {}

    for _, group in ipairs(Main.activeGroups) do
        if group.conditions.mouseover.enabled then
            mouseoverGroups[group] = true
        end

        -- means this group responds to mouseovers events from any group
        if group.conditions.mouseover.trigger == 2 then
            globalGroups[group] = true
        end
    end

    for group in pairs(mouseoverGroups) do
        for _, frame in pairs(group.frames) do
            local preference = Main.activeFrames[frame].args.mouseoverPreference or MOUSEOVER_PREFERENCE
            local groups = GetGroupsForMouseoverFrame(group, globalGroups)
            local canHooks = frame.HasScript and frame:HasScript("OnEnter") and frame:HasScript("OnLeave")
            local canPolling = (not frame:IsAnchoringRestricted())
                                and canaccessvalue(frame:IsMouseOver())
                                and canaccessvalue(frame:IsVisible())
            local isMouseEnabled = (canaccessvalue(frame:IsMouseEnabled()) and frame:IsMouseEnabled())

            if canHooks and ((preference == "hooks" and isMouseEnabled) or not canPolling) then
                -- mouse check ensures that we don't block mouseclicks on frames that weren't blocking them before.
                -- like ObjectiveTracker, Chat etc
                AttachMouseoverHooks(frame, groups)
            elseif canPolling then
                mouseoverFrames[frame] = groups
            end
        end
    end

    for _, mouseoverArea in pairs(MouseoverAreas.ActiveAreas) do
        local group = Main.activeGroups[mouseoverArea.group]
        mouseoverFrames[mouseoverArea] = GetGroupsForMouseoverFrame(group, globalGroups)
    end

    Main.CreateMouseoverTicker()
end

function Main.GetMouseoverFrames()
    return mouseoverFrames
end

local function UpdateConditionForAllGroups(condition, value)
    for i, group in ipairs(Main.activeGroups) do
        UpdateActiveConditions(group, condition, value)
    end
end

local function ConditionCombat()
    UpdateConditionForAllGroups("combat", Main.inCombat)
end

local function ConditionTarget(unitToken)
    local isFriendly, isHostile = false, false

    if UnitExists(unitToken) then
        if UnitCanAttack("player", unitToken) then
            isHostile = true
        else
            isFriendly = true
        end
    end

    UpdateConditionForAllGroups(unitToken .. "Hostile", isHostile)
    UpdateConditionForAllGroups(unitToken .. "Friendly", isFriendly)
end

local function ConditionSoftTarget()
    if UnitExists("target") then
        return
    end

    local hasHostileSoftTarget, hasFriendlySoftTarget = false, false

    for _, group in pairs(Main.activeGroups) do
        if group.conditions.targetHostile.softTarget and UnitExists("softenemy") then
            hasHostileSoftTarget = true
        elseif group.conditions.targetFriendly.softTarget and UnitExists("softfriend") then
            -- Action Targeting doesn't turn on the CVar for friendly targets.
            -- PLAYER_SOFT_INTERACT_CHANGED fires on them regardless of Action Targeting setting.
            hasFriendlySoftTarget = true
        end

        UpdateActiveConditions(group, "targetHostile", hasHostileSoftTarget)
        UpdateActiveConditions(group, "targetFriendly", hasFriendlySoftTarget)
    end
end

local function ConditionCanInteract(canInteract)
    local softTarget = UnitExists("softinteract")
    for _, group in pairs(Main.activeGroups) do
        if group.conditions.canInteract.excludeNPCs and canInteract then
            canInteract = not softTarget
        else
            canInteract = canInteract or softTarget
        end
        UpdateActiveConditions(group, "canInteract", canInteract)
    end
end

local function ConditonIsInteracting()
    UpdateConditionForAllGroups("isInteracting", isInteracting)
end

local function ConditionInstance()
    local isInInstance, currentInstanceType = IsInInstance()
    lastDelve = HasActiveDelve()

    if not isInInstance and currentInstanceType ~= "scenario" then
        for _, instanceCondition in pairs(INSTANCE_TYPE_MAPPING) do
            UpdateConditionForAllGroups(instanceCondition, false)
        end
    else
        for instanceType, instanceCondition in pairs(INSTANCE_TYPE_MAPPING) do
            if instanceType == currentInstanceType then
                UpdateConditionForAllGroups(instanceCondition, true)
            else
                UpdateConditionForAllGroups(instanceCondition, false)
            end
        end
    end

end

local function IsHandledByHook(group)
    return hookedMouseoverGroups[group]
           or (next(hookedMouseoverGroups) and group.conditions.mouseover.trigger == 2) -- requires hooked groups to trigger global groups
end

local function ConditionMouseover()
    -- this is called whenever the cursor updates and in frequent intervals

    local newCursorX, newCursorY = GetCursorPosition()
    if newCursorX == cursorX and newCursorY == cursorY and not isPollingDirty then
        return
    else
        cursorX = newCursorX
        cursorY = newCursorY
    end

    isPollingDirty = false

    for frame, groups in pairs(mouseoverFrames) do
        if not IsHandledByHook(groups[1])
        and not groups[1].states.isPolledMouseover -- no need to check frames belonging to a group that's already flagged
        and frame:IsMouseOver() and frame:IsVisible() then
            for _, group in ipairs(groups) do
                if not IsHandledByHook(group) then
                    group.states.isPolledMouseover = true
                end
            end
        end
    end

    local groupsToUpdate = {}
    for group in pairs(mouseoverGroups) do
        if not IsHandledByHook(group) then
            local isPolledMouseover = group.states.isPolledMouseover
            group.states.isPolledMouseover = false

            if MouseoverGroupNeedsUpdate(group, isPolledMouseover) then
                tinsert(groupsToUpdate, group)
            end
        end
    end

    return #groupsToUpdate > 0, groupsToUpdate
end

local function ConditionFlying()
    for _, group in ipairs(Main.activeGroups) do
        local steady = isFlying and group.conditions.flying.style ~= 1
        local skyriding = isGliding and group.conditions.flying.style ~= 2
        UpdateActiveConditions(group, "flying", steady or skyriding)
    end
end

local function StartIsFlyingTicker()
    if isFlyingTicker then
        return
    end

    isFlyingTicker = C_Timer.NewTicker(FLYING_TICKER_INTERVAL, function()
        if isFlying ~= IsFlying() then
            isFlying = not isFlying
            ConditionFlying()
            Fading.FadeAllGroups()
        end
    end)
end

local function HandleIsFlyingTicker()
    if not isMounted and not isFlightShape then
        Main.CancelTicker(isFlyingTicker)
        isFlyingTicker = nil

        isFlying = false
        ConditionFlying()
        Fading.FadeAllGroups()

        return
    end

    local _, canGlide = C_PlayerInfo.GetGlidingInfo()
    for i, group in ipairs(Main.activeGroups) do
        if group.conditions.flying.enabled and group.conditions.flying.style ~= 1 and not canGlide then
            StartIsFlyingTicker()
            return
        end
    end
end

local function ConditionMounted()
    isMounted = IsMounted()

    UpdateConditionForAllGroups("mounted", isMounted)
    RunNextFrame(HandleIsFlyingTicker)
end

local function ConditionShapeshift()
    local shapeID = GetShapeshiftFormID()

    for _, group in ipairs(Main.activeGroups) do
        local formsKey = group.conditions.mounted.druidForms
        local validShapes = DRUID_FORMS[formsKey]
        local isMountShape = validShapes[shapeID]
        UpdateActiveConditions(group, "mounted", isMounted or isMountShape)
    end

    isFlightShape = shapeID == 27 or shapeID == 29
    RunNextFrame(HandleIsFlyingTicker)
end

local function ConditionHealth()
    for _, group in ipairs(Main.activeGroups) do
        local healthState
        if group.conditions.health.style == 1 then
            healthState = lastLowHealthVis
        elseif group.conditions.health.style == 2 then
            healthState = healthStates.player.isMissingHealth
        elseif group.conditions.health.style == 3 then
            healthState = healthStates.party.isMissingHealth
        else
            healthState = healthStates.player.isMissingHealth or healthStates.party.isMissingHealth
        end

        UpdateActiveConditions(group, "health", healthState)
    end
end

local function CheckLowHealthChange()
    local currentLowHealthVis = LowHealthFrame:IsVisible()
    if lastLowHealthVis ~= currentLowHealthVis then
        lastLowHealthVis = currentLowHealthVis
        return true
    else
        return false
    end
end

local function CheckMissingHealthChange(key)
    local currentTime = GetTime()
    if currentTime == healthStates[key].maxHealthChangeTime then
        return false
    end

    if healthStates[key].timer then
        ---@diagnostic disable-next-line: undefined-field
        healthStates[key].timer:Cancel()
    end

    healthStates[key].isMissingHealth = true

    healthStates[key].timer = C_Timer.NewTimer(TIME_TO_FLAG_FULL_HEALTH, function()
        healthStates[key].isMissingHealth = false
        ConditionHealth()
        Fading.offsetForFadeDelay = TIME_TO_FLAG_FULL_HEALTH * -1
        Fading.FadeAllGroups()
        Fading.offsetForFadeDelay = 0
    end)

    return true
end

local function ConditionPower(powerType, val)
    local conditionName = CONDITION_POWER_MAPPING[powerType]
    if conditionName then
        UpdateConditionForAllGroups(conditionName, val)
    end
end

local function ConditionMoving()
    for _, group in ipairs(Main.activeGroups) do
        local state = isMoving or isFalling or group.conditions.isMoving.includeTurning and isTurning
        UpdateActiveConditions(group, "isMoving", state)
    end
end

local function StartIsFallingTicker()
    if isFallingTicker then
        return
    end

    isFallingTicker = C_Timer.NewTicker(FALLING_TICKER_INTERVAL, function()
        if isFalling ~= IsFalling("player") then
            isFalling = not isFalling
            ConditionMoving()
            Fading.FadeAllGroups()
        end
    end)
end

local function FadeAfterPowerTimeout()
    Fading.offsetForFadeDelay = TIME_TO_FLAG_IDLE_POWER * -1
    Fading.FadeAllGroups()
    Fading.offsetForFadeDelay = 0
end

local function SchedulePowerTimeout(powerType, state, delay)
    state.timer = C_Timer.NewTimer(delay, function()
        state.timer = nil
        local remaining = TIME_TO_FLAG_IDLE_POWER - (GetTime() - state.lastChange)
        if remaining > 0 then
            SchedulePowerTimeout(powerType, state, remaining)
            return
        end

        if state.isActive then
            state.isActive = false
            ConditionPower(powerType, false)
            FadeAfterPowerTimeout()
        end
    end)
end

local function SetPowerInactive(powerType)
    local state = powerState.byType[powerType]
    if not state then
        return
    end

    Main.CancelTicker(state.timer)
    state.timer = nil

    if not state.isActive then
        return
    end

    state.isActive = false
    ConditionPower(powerType, false)
    Fading.FadeAllGroups()
end

local function SetPowerActive(powerType)
    if not CONDITION_POWER_MAPPING[powerType] then
        return
    end

    local state = powerState.byType[powerType]
    if not state then
        state = {
            isActive = false,
            lastChange = 0,
            timer = nil,
        }
        powerState.byType[powerType] = state
    end

    state.lastChange = GetTime()
    if state.isActive then
        return
    end

    state.isActive = true
    ConditionPower(powerType, true)
    SchedulePowerTimeout(powerType, state, TIME_TO_FLAG_IDLE_POWER)
    Fading.FadeAllGroups()
end

function Main.UpdateCurrentPower(unit)
    if unit and unit ~= "player" then
        return
    end

    local _, powerType = UnitPowerType("player")

    -- if power changed it will also send a power_update event. that alone should not flag the condition as active.
    if powerState.rawPowerType and powerState.rawPowerType ~= powerType and powerType then
        local transition = { powerType = powerType }
        powerState.powerTypeTransition = transition
        C_Timer.After(0, function()
            if powerState.powerTypeTransition == transition then
                powerState.powerTypeTransition = nil
            end
        end)
    end
    powerState.rawPowerType = powerType

    local specialization = C_SpecializationInfo.GetSpecialization()
    local isHealer = specialization and select(5, C_SpecializationInfo.GetSpecializationInfo(specialization)) == "HEALER"

    if not isHealer then
        SetPowerInactive("MANA")
    end

    if powerType == "MANA" and not isHealer then
        powerType = ""
    end

    powerState.currentPower = powerType or ""
end

local function ConditionVehicle()
    UpdateConditionForAllGroups(
        "inVehicle",
        ( UnitInVehicle("player") and ( CanExitVehicle() or UnitInVehicleControlSeat("player") or UnitHasVehicleUI("player") )) -- player controls a vehicle
        or HasOverrideActionBar() -- player is unable to use their spells. playing a puzzle game or controlled in some way
    )
end

local function ConditionCasting(castState)
    local isCasting

    if castState ~= nil then
        isCasting = castState
    else
        isCasting = UnitCastingInfo("player") or UnitChannelInfo("player")
    end

    UpdateConditionForAllGroups("casting", isCasting)
end

local function ConditionResting()
    UpdateConditionForAllGroups("resting", IsResting())
end

function Main.UpdateAllConditions()
    ConditionCombat()
    ConditionTarget("target")
    ConditionTarget("focus")
    ConditionSoftTarget()
    ConditionCanInteract()
    ConditionInstance()
    ConditionMounted()
    ConditionShapeshift()
    ConditionMouseover()
    ConditionVehicle()
    ConditionCasting()
    ConditionResting()
    ConditionHealth()
    ConditionFlying()
    ConditonIsInteracting()
    ConditionMoving()
    for powerType, state in pairs(powerState.byType) do
        if state.isActive then
            ConditionPower(powerType, true)
        end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Events
-- ─────────────────────────────────────────────────────────────────────────────

local function OnLoaded(addonName)
    if addonName == "AutoHideUI" then
        InitDB()
    end
end

local function OnLogin()
    InitOptions()
    ManualControl.StartListening()
end

local function OnFirstFrame()
    C_Timer.After(2, function()
        if Config.isOptionsOpen then
            return
        end
        Frames.SetupInitialMissingFramesCheck()
        InitAddon()
        Fading.UpdateAllFrameVisibility()
        Frames.QueueMissingFramesCheck()
    end)
end

local function OnTargetChange(unitToken)
    ConditionTarget(unitToken)
    Fading.FadeAllGroups()
end

local function OnSoftTargetChange()
    ConditionSoftTarget()
    Fading.FadeAllGroups()
end

local function OnInteractableChange(_, newTarget)
    if newTarget then
        ConditionCanInteract(true)
    else
        UpdateConditionForAllGroups("canInteract", false)
    end
    Fading.FadeAllGroups()
end

local function OnCombatChange(combatStatus)
    Main.inCombat = combatStatus

    -- we are running this here as well, because it's not guaranteed that both frames fire events in the order we want.
    if Main.inCombat then
        wipe(Main.runAfterCombat)
    else
        RunAfterCombatQueue()
    end

    ConditionCombat()
    Fading.FadeAllGroups()
end

local function OnCombatStart()
    wipe(Main.runAfterCombat)
    local setVisibilityToValue = true
    Fading.UpdateAllFrameVisibility(setVisibilityToValue)
    Main.inCombat = true
end

local function OnCombatEnd()
    Main.inCombat = false
    Fading.UpdateAllFrameVisibility()
    RunAfterCombatQueue()
end

local function OnMouseover()
    local mouseoverChanged, groups = ConditionMouseover()
    if mouseoverChanged then
        for _, group in ipairs(groups) do
            Fading.FadeGroup(group)
        end
    end
end

function Main.CreateMouseoverTicker()
    if next(mouseoverFrames) then
        if not mouseoverTicker then
            mouseoverTicker = C_Timer.NewTicker(MOUSE_TICKER_INTERVAL, OnMouseover)
        end
    else
        Main.CancelTicker(mouseoverTicker)
        mouseoverTicker = nil
    end
end

local function OnInstanceChange()
    local currentTime = GetTime()
    if currentTime - lastInstanceCheck < INSTANCE_THROTTLE then
        return
    end

    ConditionInstance()
    lastInstanceCheck = currentTime
end

local function OnDelveUpdate()
    local currentDelve = HasActiveDelve()
    if currentDelve ~= lastDelve then
        lastDelve = currentDelve
        ConditionInstance()
    end
end

local function OnMountChange()
    ConditionMounted()
    Fading.FadeAllGroups()
end

local function OnShapeshift()
    ConditionShapeshift()
    Fading.FadeAllGroups()
end

local function OnGlideChange(val)
    isGliding = val
    ConditionFlying()
    Fading.FadeAllGroups()
end

local function OnVehicleChange()
    ConditionVehicle()
    Fading.FadeAllGroups()
end

local function OnActionbarChange()
    ConditionVehicle()
    Fading.FadeAllGroups()
end

local function OnHealthChange(unit)
    local lowHealthChanged, missingHealthChanged

    if unit == "player" then
        lowHealthChanged = CheckLowHealthChange()
        missingHealthChanged = CheckMissingHealthChange("player")
    elseif PARTY_UNITS[unit] then
        missingHealthChanged = CheckMissingHealthChange("party")
    else
        return
    end

    if lowHealthChanged or missingHealthChanged then
        ConditionHealth()
        Fading.FadeAllGroups()
    end
end

local function OnMaxHealthChange(unit)
    if unit == "player" then
        healthStates.player.maxHealthChangeTime = GetTime()
    elseif PARTY_UNITS[unit] then
        healthStates.party.maxHealthChangeTime = GetTime()
    end
end

local function OnPowerChange(unit, powerType)
    if unit ~= "player" then
        return
    end

    if powerState.currentPower ~= powerType then
        return
    end

    local currentTime = GetTime()
    local transition = powerState.powerTypeTransition
    if powerState.maxPowerChangeTimes[powerType] == currentTime
    or (transition and transition.powerType == powerType) then -- no activation during power changes (shapeshift)
        return
    end

    SetPowerActive(powerType)
end

local function OnMaxPowerChange(unit, powerType)
    if unit == "player" and powerType then
        powerState.maxPowerChangeTimes[powerType] = GetTime()
    end
end

local function OnMaxHealthModifierChange(unit)
    if unit == "player" then
        healthStates.player.maxHealthChangeTime = GetTime()
    elseif PARTY_UNITS[unit] then
        healthStates.party.maxHealthChangeTime = GetTime()
    end
end

local function OnCastStart(unit)
    if unit ~= "player" then
        return
    end

    ConditionCasting(true)
    Fading.FadeAllGroups()
end

local function OnCastEnd(unit)
    if unit ~= "player" then
        return
    end

    ConditionCasting(false)
    Fading.FadeAllGroups()
end

local function OnRestingChange()
    ConditionResting()
    Fading.FadeAllGroups()
end

local function OnSpecChange()
    Main.UpdateCurrentPower("player")
    if Main.refreshFramesOnSpecChange then
        Main.ReInitAddon()
    end
end

local function OnInteractStart()
    -- this won't fire when talking to most questgivers
    isInteracting = true
    ConditonIsInteracting()
    Fading.FadeAllGroups()
end

local function OnInteractEnd()
    isInteracting = false
    ConditonIsInteracting()
    Fading.FadeAllGroups()
end

local function OnQuestDetail()
    -- talking to a questgiver that immediately opens the quest window won't fire PLAYER_INTERACTION_MANAGER_FRAME_SHOW
    local isInteractingQuest = IsInteractingWithNpcOfType(Enum.PlayerInteractionType.QuestGiver)
    if isInteractingQuest and not isInteracting then
        isInteracting = true
        ConditonIsInteracting()
        Fading.FadeAllGroups()
    end
end

local function OnLoadingScreen()
    UpdatePlayerInfo()
    Fading.ResetPendingFades()
    Fading.WipeFadeQueue()
    Main.UpdateAllConditions()
    Fading.SetAllAlpha()
end

local function OnMoving(valMoving, valTurning)
    isMoving = valMoving
    isTurning = valTurning

    if not isMoving and not isTurning then
        isFalling = IsFalling("player")
        StartIsFallingTicker()
    else
        Main.CancelTicker(isFallingTicker)
        isFallingTicker = nil
        isFalling = false
    end

    ConditionMoving()
    Fading.FadeAllGroups()
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Event Handler
-- ─────────────────────────────────────────────────────────────────────────────

local EVENT_HANDLER = {
    PLAYER_TARGET_CHANGED = function() OnTargetChange("target") end,
    PLAYER_FOCUS_CHANGED = function() OnTargetChange("focus") end,
    PLAYER_SOFT_ENEMY_CHANGED = OnSoftTargetChange,
    PLAYER_SOFT_FRIEND_CHANGED = OnSoftTargetChange,
    PLAYER_SOFT_INTERACT_CHANGED = OnInteractableChange,
    PLAYER_REGEN_DISABLED = function() OnCombatChange(true) end,
    PLAYER_REGEN_ENABLED = function() OnCombatChange(false) end,
    PLAYER_ENTERING_WORLD = OnInstanceChange,
    ACTIVE_DELVE_DATA_UPDATE = OnDelveUpdate,
    WORLD_CURSOR_TOOLTIP_UPDATE = OnMouseover,
    UPDATE_MOUSEOVER_UNIT = OnMouseover,
    PLAYER_MOUNT_DISPLAY_CHANGED = OnMountChange,
    UPDATE_SHAPESHIFT_FORM = OnShapeshift,
    PLAYER_IS_GLIDING_CHANGED = OnGlideChange,
    UNIT_ENTERED_VEHICLE = OnVehicleChange,
    UNIT_EXITED_VEHICLE = OnVehicleChange,
    UPDATE_OVERRIDE_ACTIONBAR = OnActionbarChange,
    UNIT_HEALTH = OnHealthChange,
    UNIT_MAXHEALTH = OnMaxHealthChange,
    UNIT_MAX_HEALTH_MODIFIERS_CHANGED = OnMaxHealthModifierChange,
    UNIT_DISPLAYPOWER = Main.UpdateCurrentPower,
    UNIT_POWER_UPDATE = OnPowerChange,
    UNIT_MAXPOWER = OnMaxPowerChange,
    UNIT_SPELLCAST_START = OnCastStart,
    UNIT_SPELLCAST_CHANNEL_START = OnCastStart,
    UNIT_SPELLCAST_STOP = OnCastEnd,
    UNIT_SPELLCAST_CHANNEL_STOP = OnCastEnd,
    PLAYER_UPDATE_RESTING = OnRestingChange,
    PLAYER_INTERACTION_MANAGER_FRAME_SHOW = OnInteractStart,
    PLAYER_INTERACTION_MANAGER_FRAME_HIDE = OnInteractEnd,
    QUEST_GREETING = OnInteractStart,
    QUEST_PROGRESS = OnInteractStart,
    QUEST_FINISHED = OnQuestDetail,
    QUEST_COMPLETE = OnQuestDetail,
    QUEST_DETAIL = OnQuestDetail,
    PLAYER_STARTED_MOVING = function() OnMoving(true, isTurning) end,
    PLAYER_STOPPED_MOVING = function() OnMoving(false, isTurning) end,
    PLAYER_STARTED_TURNING = function() OnMoving(isMoving, true) end,
    PLAYER_STOPPED_TURNING = function() OnMoving(isMoving, false) end,
}

local SYSTEM_EVENT_HANDLER = {
    ADDON_LOADED = OnLoaded,
    PLAYER_LOGIN = OnLogin,
    PLAYER_REGEN_ENABLED = OnCombatEnd,
    PLAYER_REGEN_DISABLED = OnCombatStart,
    FIRST_FRAME_RENDERED = OnFirstFrame,
    PLAYER_ENTERING_WORLD = OnLoadingScreen,
    ACTIVE_PLAYER_SPECIALIZATION_CHANGED = function() RunNextFrame(OnSpecChange) end,
}

function systemFrame:OnEvent(event, ...)
    SYSTEM_EVENT_HANDLER[event](...)
end

function Main.frame:OnEvent(event, ...)
    EVENT_HANDLER[event](...)
end

Main.frame:SetScript("OnEvent", Main.frame.OnEvent)
systemFrame:SetScript("OnEvent", systemFrame.OnEvent)

