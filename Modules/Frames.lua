local _, Private = ...
local L = LibStub("AceLocale-3.0"):GetLocale("AutoHideUI")
local Main = Private.Main
local Config = Private.Config
local Frames = Private.Frames

local minimapHelperFrameList = {} -- mouseover helpers for when minimap is hidden
local addonLoadedStates = {}
local FRAME_INFO_TEMPLATE = {frames = {}, args = {}, frameString = ""}
local DYNAMIC_ADDON_FRAMES = {}
local HOOKED_ALPHA_FRAMES = {}
local HOOKED_VISIBILITY_FRAMES = {}
local missingFramesTimer = nil
Frames.missingFrames = {}
local remainingTries = 0
local MAX_RETRY_TIME_DEFAULT = 10
local MAX_RETRY_TIME_OVERRIDE = nil
local RETRY_INTERVAL = 2

local FRAME_ALPHA_STATE = {
    fadeFactor = 1, -- the alpha value coming from AHUI. may be override or multiplier
    alphaMode = "multiply", -- can be "override" or "multiply"
    lastRequest = "scalar", -- either "boolean" or "scalar"
    lastAlphaScalar = 1,
    lastBooleanVal = true,
    lastAlphaIfTrue = 1,
    lastAlphaIfFalse = 0,
    ApplyAlpha = nil, -- assign appropriate method during frame collection
    ApplyAlphaFromBoolean = nil, -- assign appropriate method during frame collection
    useSecretValueOverride = false, -- true until game assigns a non-secret alpha
    SecretValueOverride = nil, -- running this function if a secret value prevented from doing our alpha math
    -- the values above can't be used to accurately restore the frame
    -- because secret values may have forced us to dismiss a call
    restoreFunc = nil, -- actual name of method to call when restoring the frame
    restoreVal = {}, -- the arguments to pass into the restore method. doesn't include the frame itself
}

local FRAME_VISIBILITY_STATE = {
    forceVisibility = false,
    shouldShow = false,
    restoreFunc = "Show"
}

-- ─────────────────────────────────────────────────────────────────────────────
-- Spell Flyout Frame
-- ─────────────────────────────────────────────────────────────────────────────

local spellFlyoutFrame = SpellFlyout
local IS_HOOKED_LABFlyoutHandlerFrame = false

local function IsDescendantOf(frame, potentialParent)
    local p = frame
    while p do
        if p == potentialParent then
            return true
        end
        p = p:GetParent()
    end
    return false
end

local function SpellFlyoutOnShow()
    -- need to find the actionbar of the button SpellFlyout is anchored to.
    -- that bar should belong to mouseoverFrames, otherwise we don't care about it anyway.
    -- if the bar is identified, we add the SpellFlyout to mouseoverFrames with the bar's group settings.
    local mouseoverFrames = Main:GetMouseoverFrames()
    for frame, groupInfo in pairs(mouseoverFrames) do
        if IsDescendantOf(spellFlyoutFrame, frame) then
            mouseoverFrames[spellFlyoutFrame] = groupInfo
            break
        end
    end
end

local function SpellFlyoutOnHide()
    local mouseoverFrames = Main:GetMouseoverFrames()
    mouseoverFrames[spellFlyoutFrame] = nil
end

SpellFlyout:HookScript("OnShow", function() RunNextFrame(SpellFlyoutOnShow) end)
SpellFlyout:HookScript("OnHide", function() RunNextFrame(SpellFlyoutOnHide) end)


local function HookLABFlyoutHandlerFrame()
    if IS_HOOKED_LABFlyoutHandlerFrame or not LABFlyoutHandlerFrame then
        return
    end

    LABFlyoutHandlerFrame:HookScript("OnShow", function() RunNextFrame(SpellFlyoutOnShow) end)
    LABFlyoutHandlerFrame:HookScript("OnHide", function() RunNextFrame(SpellFlyoutOnHide) end)
    IS_HOOKED_LABFlyoutHandlerFrame = true
    spellFlyoutFrame = LABFlyoutHandlerFrame
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Missing Frames Check
-- ─────────────────────────────────────────────────────────────────────────────

function Frames.CancelMissingFramesTimer()
    if missingFramesTimer then
        missingFramesTimer:Cancel()
        missingFramesTimer = nil
    end
end

local function ReCheckMissingFrames()
    local frameFound = false
    missingFramesTimer = nil
    remainingTries = remainingTries - 1

    for _, info in ipairs(Frames.missingFrames) do
        local frameString, groupDB = unpack(info)
        local frameInfo = Frames.GetAllFrameObjectsFromString(frameString, groupDB)
        if frameInfo then
            frameFound = true
        end
    end

    if frameFound then
        Main.ReInitAddon()
    end

    if remainingTries <= 0 or #Frames.missingFrames == 0 then
        Frames.CancelMissingFramesTimer()
        return
    end

    missingFramesTimer = C_Timer.NewTimer(RETRY_INTERVAL, ReCheckMissingFrames)
end

local function CheckForQuestieTracker()
    -- The timing of when Questie's QuestTracker frame is created highly depends on the game's framerate.
    for _, groupDB in ipairs(Private.db.profile.groups) do
        if string.match(groupDB.config.customFrames, "Questie_BaseFrame") then
        local questie = _G["Questie"]
        local trackerEnabled = questie
            and questie.db
            and questie.db.profile
            and questie.db.profile.trackerEnabled
            return trackerEnabled
        end
    end

    return false
end

function Frames.SetupInitialMissingFramesCheck()
    if CheckForQuestieTracker() then
        MAX_RETRY_TIME_OVERRIDE = 30
    end

end

function Frames.QueueMissingFramesCheck()
    Frames.CancelMissingFramesTimer()
    remainingTries = (MAX_RETRY_TIME_OVERRIDE or MAX_RETRY_TIME_DEFAULT) / RETRY_INTERVAL
    MAX_RETRY_TIME_OVERRIDE = nil

    if #Frames.missingFrames > 0 then
        Frames.CancelMissingFramesTimer()
        missingFramesTimer = C_Timer.NewTimer(RETRY_INTERVAL, ReCheckMissingFrames)
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Frames
-- ─────────────────────────────────────────────────────────────────────────────

local function MINIMAPCLUSTER_CUSTOMGETTER(frameString)
    local frameList = {}
    local minimapFrame = Frames.GetFrameObjectFromString(frameString)
    if not minimapFrame then return
        frameList
    end
    tinsert(frameList, minimapFrame)

    local helperFrame = minimapHelperFrameList[frameString]
    if not helperFrame then
        helperFrame = CreateFrame("Frame", "AHUI_"..frameString, UIParent)
        helperFrame:SetPoint("CENTER", minimapFrame,"CENTER", 0,0)
        local w, h = minimapFrame:GetSize()
        local padding = 40 -- to account for elements around the minimap, like buttons
        helperFrame:SetSize(w + padding, h + padding)

        local t = helperFrame:CreateTexture()
        t:SetAllPoints()
        t:SetColorTexture(0,1,0,0.25)
        helperFrame.texture = t
        helperFrame.texture:Hide()

        Main.helperFrames[helperFrame] = {frameString = "MinimapCluster"}
        minimapHelperFrameList[frameString] = helperFrame
    end
    tinsert(frameList, helperFrame)

    Main.framesThatToggleVisibility[minimapFrame] = {
        threshold = 0.1,
        instantVisibility = true and Private.db.global.minimapNoIntermediateAlpha,
    }

    return frameList
end

local function CHATFRAME_CUSTOMGETTER()

    local function AddChatElements(info, chatFrame, i)
        -- if tab is not visible, this chatFrame is not in use
        local tab = _G[info.prefix..i.."Tab"]
        if not tab then
            return false
        elseif not tab:IsVisible() then
            return false
        else
            -- only adding tabs that aren't children of GeneralDockManager
            local dockManager = _G["GeneralDockManager"]
            if dockManager and tab:GetParent() ~= dockManager then
                tinsert(info.frameList, tab)
            end
        end

        -- editbox borders
        for _, suffix in pairs({"EditBoxLeft", "EditBoxMid", "EditBoxRight"}) do
            local ebBorder = _G[info.prefix..i..suffix]
            if ebBorder then
                tinsert(info.frameList, ebBorder)
            end
        end

        return true
    end

    local frameList = {}

    -- Chat Frames
    local frameInfo = {
        prefix = "ChatFrame",
        suffix = "",
        frameList = frameList,
        fn = AddChatElements,
    }
    frameList = Frames.GetIncrementalFrames(frameInfo)

    -- Misc
    local chatElements = {
        "GeneralDockManager",
        "ChatFrame1ButtonFrame",
        "QuickJoinToastButton",
        "TextToSpeechButtonFrame"
    }
    for _, element in pairs(chatElements) do
        local frameObject = _G[element]
        if frameObject and frameObject:IsVisible() then
            tinsert(frameList, frameObject)
        end
    end

    return frameList
end

local function BARTENDER_CUSTOMGETTER(frameString)
    local MAPPING = {
        MainActionBar = {
            bar = {"BT4Bar1", "BT4Bar2", "BT4Bar7", "BT4Bar8", "BT4Bar9", "BT4Bar10"},
            firstButton = {"BT4Button1","BT4Button13", "BT4Button73", "BT4Button85", "BT4Button97", "BT4Button109"}
        },
        MultiBarBottomLeft = {
            bar = {"BT4Bar6"},
            firstButton = {"BT4Button61"}
        },
        MultiBarBottomRight = {
            bar = {"BT4Bar5"},
            firstButton = {"BT4Button49"}
        },
        MultiBarRight = {
            bar = {"BT4Bar3"},
            firstButton = {"BT4Button25"}
        },
        MultiBarLeft = {
            bar = {"BT4Bar4"},
            firstButton = {"BT4Button37"}
        },
        MultiBar5 = {
            bar = {"BT4Bar13"},
            firstButton = {"BT4Button145"}
        },
        MultiBar6 = {
            bar = {"BT4Bar14"},
            firstButton = {"BT4Button157"}
        },
        MultiBar7 = {
            bar = {"BT4Bar15"},
            firstButton = {"BT4Button169"}
        },
        PetActionBar = {
            bar = {"BT4BarPetBar"},
            firstButton = {"BT4PetButton1"},
        },
        StanceBar = {
            bar = {"BT4BarStanceBar"},
            firstButton = {"BT4StanceButton1"},
        },
        MicroMenu = {
            bar = {"BT4BarMicroMenu"},
            firstButton = {"CharacterMicroButton"},
        },
        BagsBar = {
            bar = {"BT4BarBagBar"},
            firstButton = {"CharacterReagentBag0Slot"},
        },
    }

    local frameList = {}

    if frameString == "MainActionBar" then
        local artBar = Frames.GetFrameObjectFromString("BT4BarBlizzardArt")
        if artBar then
            tinsert(frameList, artBar)
        end
    end

    local function HandleBar(barString, buttonString)
        local barFrame = Frames.GetFrameObjectFromString(barString)
        local buttonFrame = Frames.GetFrameObjectFromString(buttonString)
        if not barFrame or not buttonFrame then
            return
        end

        local helper
        for frame, info in pairs(Main.helperFrames) do
            if info.frameString and info.frameString == barString then
                helper = frame
                break
            end
        end

        if not helper then
            helper = CreateFrame("Frame", nil, buttonFrame)
            helper:SetPoint("LEFT")
            helper:SetSize(barFrame:GetSize())
            Main.helperFrames[helper] = {
                frameString = frameString,
                isAnchor = true,
            }
            helper:Show()
        end

        tinsert(frameList, barFrame)
        tinsert(frameList, helper)

    end

    for i, barString in ipairs(MAPPING[frameString].bar) do
        local buttonString = MAPPING[frameString].firstButton[i]
        HandleBar(barString, buttonString)
    end

    return frameList
end

local ADDON_FRAME_MAPPING = {
    {
        name = "UnhaltedUnitFrames",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("UnhaltedUnitFrames") end,
        frames = {
            PlayerFrame = {"UUF_Player"},
            TargetFrame = {"UUF_Target", "UUF_TargetTarget"},
            FocusFrame = {"UUF_Focus", "UUF_FocusTarget"},
            PetFrame = {"UUF_Pet", "UUF_PetTarget"},
        },
        args = {forceAlpha = true},
    },
    {
        name = "UnhaltedUnitFrames_CastBar",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("UnhaltedUnitFrames") end,
        frames = {
            PlayerCastingBarFrame = {"UUF_Player_CastBar"}
        },
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "Dominos",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Dominos") end,
        frames = {
            MainActionBar = {"DominosFrame1", "DominosFrame2", "DominosFrame7", "DominosFrame8", "DominosFrame9", "DominosFrame10", "DominosFrame11"}, -- stealth and shapeshift bars
            MultiBarBottomLeft = {"DominosFrame6"},
            MultiBarBottomRight = {"DominosFrame5"},
            MultiBarRight = {"DominosFrame3"},
            MultiBarLeft = {"DominosFrame4"},
            MultiBar5 = {"DominosFrame12"},
            MultiBar6 = {"DominosFrame13"},
            MultiBar7 = {"DominosFrame14"},
            StanceBar = {"DominosFrameclass"},
            PetActionBar = {"DominosFramepet"},
            MicroMenu = {"DominosFramemenu"},
            BagsBar = {"DominosFramebags"},
            MainStatusTrackingBarContainer = {"DominosFrameexp"},
        },
        args = {},
    },
    {
        name = "DominosCastBar",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Dominos_Cast") end,
        frames = {
            PlayerCastingBarFrame = {"DominosFramecast"},
        },
        args = {forceAlpha = true},
    },
    {
        name = "Bartender",
        isLoaded = function() 
            local isLoaded = C_AddOns.IsAddOnLoaded("Bartender4")

            if isLoaded then
                HookLABFlyoutHandlerFrame()
            end

            return isLoaded
        end,
        frames = {
            MainActionBar = {},
            MultiBarBottomLeft = {},
            MultiBarBottomRight = {},
            MultiBarRight = {},
            MultiBarLeft = {},
            MultiBar5 = {},
            MultiBar6 = {},
            MultiBar7 = {},
            StanceBar = {},
            PetActionBar = {},
            MicroMenu = {},
            BagsBar = {},
            -- MainStatusTrackingBarContainer = {"DominosFrameexp"},
        },
        customGetter = function(frameString)
            HookLABFlyoutHandlerFrame()
            return BARTENDER_CUSTOMGETTER(frameString)
        end,
        args = {forceAlpha = true},
    },
    {
        name = "ElvUI_XpBar",
        isLoaded = function() return ElvUI and ElvUI[1] and ElvUI[1].db and ElvUI[1].DataBars and ElvUI[1].DataBars.db and ElvUI[1].DataBars.db.experience and ElvUI[1].DataBars.db.experience.enable end,
        frames = {
            MainStatusTrackingBarContainer = {"ElvUI_ExperienceBarHolder"},
        },
        args = {},
    },
    {
        name = "ElvUI_Minimap",
        isLoaded = function() return ElvUI and ElvUI[1] and ElvUI[1]:GetModule("Minimap") and ElvUI[1]:GetModule("Minimap").Initialized end,
        frames = {
            MinimapCluster = {},
        },
        args = {},
        customGetter = function()
            local frameList = MINIMAPCLUSTER_CUSTOMGETTER("MinimapCluster")
            local addonButton =  Frames.GetFrameObjectFromString("AddonCompartmentFrame")
            if addonButton then
                tinsert(frameList, addonButton)
            end
            return frameList
        end,
    },
    {
        name = "ElvUI_PlayerAuras",
        isLoaded = function() return ElvUI and ElvUI[1] and ElvUI[1]:GetModule("Auras") and ElvUI[1]:GetModule("Auras").Initialized end,
        frames = {
            BuffFrame = {"ElvUIPlayerBuffs"},
            DebuffFrame = {"ElvUIPlayerDebuffs"},
        },
        args = {},
    },
    {
        name = "ElvUI_UnitFrames",
        isLoaded = function() return ElvUI and ElvUI[1] and ElvUI[1]:GetModule("UnitFrames") and ElvUI[1]:GetModule("UnitFrames").Initialized end,
        frames = {
            PlayerFrame = {"ElvUF_Player"},
            TargetFrame = {"ElvUF_Target", "ElvUF_TargetTarget"},
            FocusFrame = {"ElvUF_Focus", "ElvUF_FocusTarget"},
            PetFrame = {"ElvUF_Pet", "ElvUF_PetTarget"},
            PartyFrame = {"ElvUF_Party"},
            PlayerCastingBarFrame = {"ElvUF_Player_CastBar"},
        },
        args = {forceAlpha = true},
    },
    {
        name = "ElvUI_ActionBars",
        isLoaded = function()
            local isLoaded = ElvUI and ElvUI[1] and ElvUI[1]:GetModule("ActionBars") and ElvUI[1]:GetModule("ActionBars").Initialized

            if isLoaded then
                HookLABFlyoutHandlerFrame()
            end

            return isLoaded
        end,
        frames = {
            MainActionBar = {"ElvUI_Bar1", "ElvUI_Bar2", "ElvUI_Bar7", "ElvUI_Bar8", "ElvUI_Bar9", "ElvUI_Bar10"}, -- stealth and shapeshift bars
            MultiBarBottomLeft = {"ElvUI_Bar6"},
            MultiBarBottomRight = {"ElvUI_Bar5"},
            MultiBarRight = {"ElvUI_Bar3"},
            MultiBarLeft = {"ElvUI_Bar4"},
            MultiBar5 = {"ElvUI_Bar13"},
            MultiBar6 = {"ElvUI_Bar14"},
            MultiBar7 = {"ElvUI_Bar15"},
            StanceBar = {"ElvUI_StanceBar"},
            PetActionBar = {"ElvUI_BarPet"},
            MicroMenu = {"ElvUI_MicroBar"},
        },
        args = {reparent = true, forceAlpha = true},
    },
    {
        name = "ElvUI_Chat",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("ElvUI") end,
        frames = {
            ChatFrame = {},
        },
        customGetter = function()
            local frameList = CHATFRAME_CUSTOMGETTER()
            local chatElements = {"LeftChatPanel", "RightChatPanel", "ChatFrameChannelButton"}

            for _, element in pairs(chatElements) do
                local frameObject = Frames.GetFrameObjectFromString(element)
                if frameObject then
                    tinsert(frameList, frameObject)
                end
            end

            return frameList
        end,
        args = {forceAlpha = true},
    },
    {
        name = "Details",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Details") end,
        frames = {
            DamageMeter = {},
        },
        args = {forceAlpha = true},
        customGetter = function()
            local baseNames = {"DetailsBaseFrame!", "DetailsRowFrame!", "DetailsBaseFrame!FullWindowFrame"}
            local count = 1
            local frameList = {}

            local detailsFrame = {}
            while detailsFrame and count < 50 do
                for i, name in ipairs(baseNames) do
                    detailsFrame = Frames.GetFrameObjectFromString(string.gsub(name, "!", count))
                    if detailsFrame then
                        tinsert(frameList, detailsFrame)
                    end
                end
                count = count + 1
            end

            count = 1
            local tooltipFrame = Frames.GetFrameObjectFromString("GameCooltipFrame"..count)
            while tooltipFrame do
                tinsert(frameList, tooltipFrame)
                count = count + 1
                tooltipFrame = Frames.GetFrameObjectFromString("GameCooltipFrame"..count)
            end

            return frameList
        end
    },
    {
        name = "EllesmereUI_ObjectivesTracker",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIQuestTracker") end,
        frames = {
            ObjectiveTrackerFrame = {"EllesmereUIQTBackground", "EUI_CustomQuestTracker"},
        },
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "EllesmereUI_Minimap",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIMinimap") end,
        frames = {
            MinimapCluster = {},
        },
        customGetter = function() return MINIMAPCLUSTER_CUSTOMGETTER("Minimap") end,
        args = {forceAlpha = true, forceVisibility = true},
    },
    {
        name = "EllesmereUI_ActionBars",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIActionBars") end,
        frames = {
            MainActionBar = {"EABBar_MainBar"},
            MultiBarBottomLeft = {"EABBar_Bar2"},
            MultiBarBottomRight = {"EABBar_Bar3"},
            MultiBarRight = {"EABBar_Bar4"},
            MultiBarLeft = {"EABBar_Bar5"},
            MultiBar5 = {"EABBar_Bar6"},
            MultiBar6 = {"EABBar_Bar7"},
            MultiBar7 = {"EABBar_Bar8"},
            StanceBar = {"EABBar_StanceBar"},
            PetActionBar = {"EABBar_PetBar"},
        },
        args = {forceAlpha = true, includeDefaultFrames = false, forceAlphaDefault = false},
    },
    {
        -- we need EUI's frame for the end caps and the default frames cause those are actually used.
        name = "EllesmereUI_ExtraBars",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIActionBars") end,
        frames = {
            MicroMenu = {"EllesmereEAB_MicroBar"},
            BagsBar = {"EllesmereEAB_BagBar"},
            MainStatusTrackingBarContainer = {"EllesmereEAB_XPBar"},
        },
        args = {forceAlpha = true, includeDefaultFrames = true, forceAlphaDefault = true},
    },
    {
        name = "EllesmereUI_UnitFrames",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIUnitFrames") end,
        frames = {
            PlayerFrame = {},
            TargetFrame = {},
            FocusFrame = {},
            PetFrame = {},
            BuffFrame = {},
            DebuffFrame = {},
        },
        customGetter = function(frameString)
            local EUI_Lookup = {
                PlayerFrame = {"EllesmereUIUnitFrames_Player"},
                TargetFrame = {"EllesmereUIUnitFrames_Target", "EllesmereUIUnitFrames_TargetTarget"},
                FocusFrame = {"EllesmereUIUnitFrames_Focus", "EllesmereUIUnitFrames_FocusTarget"},
                PetFrame = {"EllesmereUIUnitFrames_Pet"},
                BuffFrame = {"EllesmereUIPlayerAuraBars_Buffs"},
                DebuffFrame = {"EllesmereUIPlayerAuraBars_Debuffs"},
            }

            local frameList = {}

            for _, euiFrameString in pairs(EUI_Lookup[frameString]) do
                local frame = Frames.GetFrameObjectFromString(euiFrameString)
                if frame then
                    tinsert(frameList, frame)
                    if frame.Portrait and frame.Portrait.backdrop and frame.Portrait.backdrop._3d then
                        Main.framesThatToggleVisibility[frame.Portrait.backdrop._3d] = {threshold = 0.1, parent = frame}
                    end
                end
            end

            return frameList
        end,
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "EllesmereUI_CDM",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUICooldownManager") end,
        frames = {
            EssentialCooldownViewer = {"ECME_CDMBar_cooldowns"},
            UtilityCooldownViewer = {"ECME_CDMBar_utility"},
            BuffIconCooldownViewer = {"ECME_CDMBar_buffs"},
        },
        args = {forceAlpha = true, includeDefaultFrames = true, forceAlphaDefault = true},
    },
    {
        name = "EllesmereUI_PlayerCastBar",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIResourceBars") end,
        frames = {
            PlayerCastingBarFrame = {},
        },
        customGetter = function()
            -- adding ERB_CastBarFrame breaks EUI's castbar.
            -- adding just ERB_CastBar leaves the background and other elements visible.
            -- so we add each castbar element individually.
            local frameList = {}

            local castbarFrame = Frames.GetFrameObjectFromString("ERB_CastBarFrame")
            if castbarFrame then
                local children = { castbarFrame:GetChildren() }
                for _, child in pairs(children) do
                    if child.GetObjectType and child:GetObjectType() == "Frame" then
                        tinsert(frameList, child)
                    end
                end
                -- background is a Texture type
                tinsert(frameList, castbarFrame._bg)
            end

            return frameList

        end,
        args = {forceAlpha = true},
    },
    {
        name = "EllesmereUI_ResourceBars",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIResourceBars") end,
        frames = {
            PersonalResourceDisplayFrame = {},
        },
        customGetter = function()
            if not EllesmereUI.Lite and not EllesmereUI.Lite._dbRegistry then
                return
            end

            local frameList = {}
            local erbProfile
            Main.refreshFramesOnSpecChange = false

            for _, dbInfo in pairs(EllesmereUI.Lite._dbRegistry) do
                if dbInfo.folder == "EllesmereUIResourceBars" then
                    erbProfile = dbInfo.profile
                    break
                end
            end

            local pbEnabled = erbProfile.primary.enabled
            local sbEnabled = erbProfile.secondary.enabled
            local hbEnabled = erbProfile.health.enabled

            if not pbEnabled and not sbEnabled and not hbEnabled then
                return
            end

            local specIndex = C_SpecializationInfo.GetSpecialization()
            local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex)
            Main.refreshFramesOnSpecChange = true

            if pbEnabled and erbProfile.primary.disabledSpecs and not erbProfile.primary.disabledSpecs[specID] then
                local frame = Frames.GetFrameObjectFromString("ERB_PrimaryBar")
                if frame then
                    tinsert(frameList, frame)
                end
            end

            if sbEnabled and erbProfile.secondary.disabledSpecs and not erbProfile.secondary.disabledSpecs[specID] then
                local frame = Frames.GetFrameObjectFromString("ERB_SecondaryFrame")
                if frame then
                    tinsert(frameList, frame)
                end
            end

            if hbEnabled and erbProfile.health.disabledSpecs and not erbProfile.health.disabledSpecs[specID] then
                local frame = Frames.GetFrameObjectFromString("ERB_HealthBar")
                if frame then
                    tinsert(frameList, frame)
                end
            end

            local frame = Frames.GetFrameObjectFromString("EllesmereUIResourceBarsFrame")
            if frame then
                tinsert(frameList, frame)
            end

            return frameList
        end,
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "EllesmereUI_DamageMeter",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIDamageMeters") end,
        frames = {
            DamageMeter = {},
        },
        customGetter = function()
            local frameList = {}
            local count = 1
            local frame = Frames.GetFrameObjectFromString("EllesmereUIDMFrame" .. count)

            while frame do
                tinsert(frameList, frame)
                count = count + 1
                frame = Frames.GetFrameObjectFromString("EllesmereUIDMFrame" .. count)
            end

            return frameList
        end,
        args = {forceAlpha = true, includeDefaultFrames = true, mouseoverPreference = "polling"},
    },
    {
        name = "EllesmereUI_PartyFrames",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIRaidFrames") end,
        frames = {
            PartyFrame = {},
        },
        customGetter = function()
            local frameList = {}
            local headers = {"ERFPartyHeader", "ERFPetHeader"}

            for k,v in pairs(headers) do
                local frame = Frames.GetFrameObjectFromString(v)
                if frame then
                    tinsert(frameList, frame)
                end
            end

            local partyFrames = {
                prefix = "ERFPartyHeaderUnitButton",
                suffix = "",
                frameList = frameList,
            }
            frameList = Frames.GetIncrementalFrames(partyFrames)

            local petFrames = {
                prefix = "ERFPetHeaderUnitButton",
                suffix = "",
                frameList = frameList,
            }
            frameList = Frames.GetIncrementalFrames(petFrames)

            return frameList
        end,
        args = {forceAlpha = true},
    },
    {
        name = "EllesmereUI_Chat",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("EllesmereUIChat") end,
        frames = {
            ChatFrame = {},
        },
        customGetter = function()
            -- used Claude to work out how to get the EUI elements
            local eui = EllesmereUI
            local chatNS = eui and eui._ModuleNS and eui._ModuleNS["EllesmereUIChat"]
            local cfd = eui and eui._chatCFD

            local frameList = CHATFRAME_CUSTOMGETTER()

            if not (chatNS and cfd) then
                return frameList
            end

            for _, frame in pairs(frameList) do
                local d = cfd(frame)
                if d and d.bg then
                    tinsert(frameList, d.bg)
                    tinsert(frameList, d.resizeGrip)
                end

                if frame == _G["ChatFrame1"] then
                    tinsert(frameList, d.sidebar)
                    local cfg = chatNS.ECHAT and chatNS.ECHAT.DB()
                    if cfg and cfg.scrollButtonOnChat then
                        tinsert(frameList, d.scrollBtn)
                    end
                end
            end

            -- EUI-owned pieces that aren't children of the per-window panel.
            tinsert(frameList, chatNS._chatBgExt)
            tinsert(frameList, chatNS._chatPanelBorder)
            tinsert(frameList, chatNS._sidebarSeparateBorder)
            tinsert(frameList, chatNS._chatTabStrip)

            return frameList
        end,
        args = {forceAlpha = true, },
    },
    {
        name = "Chattynator",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Chattynator") end,
        frames = {
            ChatFrame = {},
        },
        customGetter = function()
            local frameList = {}
            local chattynatorFrame = Chattynator.API:GetHyperlinkHandler()
            if chattynatorFrame then
                tinsert(frameList, chattynatorFrame)
            end

            -- getting all anonymous chat windows for mouseover.
            local f = EnumerateFrames()
            while f do
                if f:GetParent() == chattynatorFrame then
                    tinsert(frameList, f)
                end
                f=EnumerateFrames(f)
            end

            return frameList
        end,
        args = {forceAlpha = true},
    },
    {
        name = "Chatify",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Chatify") end,
        frames = {
            ChatFrame = {},
        },
        customGetter = function()
            local frameList = CHATFRAME_CUSTOMGETTER()
            local chatifyFrames = {"ChatifyQuickChatButtons", "ChatifyChatMenuSettingsContainer"}

            for _, frameString in pairs(chatifyFrames) do
                local frame = Frames.GetFrameObjectFromString(frameString)
                if frame then
                    tinsert(frameList, frame)
                end
            end

            return frameList
        end,
        args = {forceAlpha = true},
    },
    {
        name = "BasicMinimap",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("BasicMinimap") end,
        frames = {
            MinimapCluster = {},
        },
        args = {},
        customGetter = function()
            local frameList = MINIMAPCLUSTER_CUSTOMGETTER("Minimap")
            return frameList
        end,
    },
    {
        name = "AyijeCDM_ResourceBars",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Ayije_CDM") end,
        frames = {
            PersonalResourceDisplayFrame = {},
        },
        customGetter = function()
            local Ayije_CDM = _G["Ayije_CDM"]
            local frameList = {}

            if not Ayije_CDM or not Ayije_CDM.resourceBars then
                return frameList
            end

            for _,frame in pairs(Ayije_CDM.resourceBars) do
                tinsert(frameList, frame)
            end

            if not DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"] then
                hooksecurefunc(Ayije_CDM, "UpdateResources", function()
                    C_Timer.After(0.15, Frames.UpdateAyijeResourceBars)
                end)
            end

            DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"] = {
                lastUpdate = GetTime(),
                knownFrames = {},
            }

            for _, frame in ipairs(frameList) do
                DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"].knownFrames[frame] = true
            end

            -- this is for the border when the option to wrap resource bars is checked
            for _, v in pairs(Ayije_CDM.resourceUnifiedHosts) do
                tinsert(frameList, v.host)
                if v.hSeparators then
                    for _, separator in pairs(v.hSeparators) do
                        tinsert(frameList, separator)
                    end
                end
            end

            return frameList
        end,
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "AyijeCDM_Trinkets",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Ayije_CDM") and Ayije_CDM and Ayije_CDM.db.trinketsMode == "essential" end,
        frames = {
            EssentialCooldownViewer = {},
        },
        customGetter = function()
            local Ayije_CDM = _G["Ayije_CDM"]
            local trinketFrames = Ayije_CDM and Ayije_CDM:GetTrinketIconFrames()
            local frameList = {}

            if not trinketFrames then
                return frameList
            else
                for _, trinketFrame in ipairs(trinketFrames) do
                    tinsert(frameList, trinketFrame)
                end
            end

            return frameList
        end,
        args = {forceAlpha = true, includeDefaultFrames = true, forceAlphaDefault = true,},
    },
    {
        name = "AyijeCDM_CastBar",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("Ayije_CDM") and Ayije_CDM and Ayije_CDM.db.castBarEnabled end,
        frames = {
            PlayerCastingBarFrame = {"Ayije_CDM_CastBarContainer"},
        },
        args = {forceAlpha = true, includeDefaultFrames = true},
    },
    {
        name = "DandersFrames",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("DandersFrames") end,
        frames = {
            PartyFrame = {"DandersFramesContainer", "DandersPartyContainer", "DandersPartyHeader"},
        },
        args = {forceAlpha = true},
    },
    {
        name = "BetterPersonalResourceDisplay",
        isLoaded = function() return C_AddOns.IsAddOnLoaded("BetterPersonalResourceDisplay") end,
        frames = {
            PersonalResourceDisplayFrame = {"PersonalResourceDisplayFrame"},
        },
        args = {forceAlpha = true},
    },

}

-- used for frames in the GUI's frame selector
local SPECIAL_FRAMES = {
    MainActionBar = {
        onAdded = function()
            local function ReparentVehicleButton()
                MainMenuBarVehicleLeaveButton:SetParent(UIParent)
            end
            if Main.inCombat then
                tinsert(Main.runAfterCombat, {ReparentVehicleButton})
            else
                ReparentVehicleButton()
            end
        end
    },
    PartyFrame = {
        onAdded = function()
            if not C_AddOns.IsAddOnLoaded("BetterBlizzFrames") then return end
            for i = 1, 5 do
                local frame = _G["CompactPartyFrameMember" .. i]
                if frame and frame.background then
                    frame.background:SetIgnoreParentAlpha(false)
                    frame.background._orig_SetIgnoreParentAlpha = frame.background.SetIgnoreParentAlpha
                    frame.background.SetIgnoreParentAlpha = function(_, _) end
                end
            end
        end,
        customGetter = function()
            local selectionBorder = {
                prefix = "CompactPartyFrameMember",
                suffix = "SelectionHighlight",
                frameList = nil,
            }
            local frameList = Frames.GetIncrementalFrames(selectionBorder)

            local partyFrame = Frames.GetFrameObjectFromString("PartyFrame")
            if partyFrame then
                tinsert(frameList, partyFrame)

                -- phased icon on oldschool party frames
                for i=1,4 do
                    local memberFrame = partyFrame["MemberFrame"..i]
                    if memberFrame and memberFrame.NotPresentIcon then
                        tinsert(frameList, memberFrame.NotPresentIcon)
                    end
                end

            end

            return frameList
        end,
    },
    DamageMeter = {
        customGetter = function()
            local info = {
                prefix = "DamageMeterSessionWindow",
                suffix = "",
                frameList = nil,
            }
            local frameList = Frames.GetIncrementalFrames(info)
            return frameList
        end
    },
    ChatFrame = {
        customGetter = CHATFRAME_CUSTOMGETTER,
    },
    MinimapCluster = {
        customGetter = MINIMAPCLUSTER_CUSTOMGETTER,
    },
    PersonalResourceDisplayFrame = {
        onAdded = function()
            if not C_AddOns.IsAddOnLoaded("BetterBlizzFrames") then return end
            local borderContainer = _G["PersonalResourceDisplayFrame"].bbfBorderContainer
            if not borderContainer then return end
            for _, child in ipairs({borderContainer:GetChildren()}) do
                child:SetIgnoreParentAlpha(false)
            end
            for _, region in ipairs({borderContainer:GetRegions()}) do
                region:SetIgnoreParentAlpha(false)
            end
        end
    },
}

function Frames.ToggleHelperFrames()
    for frame, info in pairs(Main.helperFrames) do
        local frameString = info.frameString
        if Main.activeStrings[frameString] then
            if not Main.activeStrings[frameString].args.isInUse then
                Frames.SetFrameHidden(frame, frame._ahuiVisibility)
            else
                Frames.SetFrameShown(frame, frame._ahuiVisibility)
            end
        else
            Frames.SetFrameHidden(frame, frame._ahuiVisibility)
        end
    end
end

function Frames.GetIncrementalFrames(info)
    -- returns {ChatFrame1, ChatFrame2, etc}.
    -- fn is an optional function to add other elements and/or to check if the iterated frame should even be added.
    local frameList = info.frameList or {}
    local count = 1
    local addFrame = true

    local frameObject = Frames.GetFrameObjectFromString(info.prefix..count..info.suffix)
    while frameObject do
        if info.fn then
            addFrame = info.fn(info, frameObject, count)
        end

        if addFrame then
            tinsert(frameList, frameObject)
        end

        count = count + 1
        addFrame = true
        frameObject = Frames.GetFrameObjectFromString(info.prefix..count..info.suffix)
    end

    return frameList
end

function Main.FetchFramesFromString(frameString)
    if not Main.activeStrings[frameString] then
        return
    end

    return Main.activeStrings[frameString].frames
end

function Frames.GetFrameObjectFromString(frameString)
    local frameObject = _G[frameString]
    if frameObject and frameObject.SetAlpha and not frameObject:IsForbidden() then
        return frameObject
    end
end

local function WipeActiveFramesLists()
    wipe(Frames.missingFrames)
    wipe(Main.activeStrings)
    wipe(Main.activeGroups)
    wipe(Main.activeFrames)
end

local function GetFramesByArg(arg, val)
    local frameList = {}
    for _, frameInfo in pairs(Main.activeStrings) do
        if frameInfo.args[arg] == val then
            for _, frame in pairs(frameInfo.frames) do
                local frameString = frame:GetName()
                -- this may be a mix of addon and default frames. don't want to operate on default frames.
                if (not frameString or not frameInfo.args.includeDefaultFrames) or (frameString ~= frameInfo.frameString) or (frameInfo.args[arg.."Default"]) then
                    frameList[frame] = frameInfo
                end
            end
        end
    end
    return frameList
end

local function RestoreOriginalParents()
    if Main.inCombat then
        tinsert(Main.runAfterCombat, {RestoreOriginalParents})
        return
    end

    local arg, val = "reparent", true
    local frameList = GetFramesByArg(arg, val)
    for frame in pairs(frameList) do
        if frame._origParent then
            frame:SetParent(frame._origParent)
            frame._origParent = nil
        end
    end
end

local function ReparentFrame(frame)
    if frame._origParent then
        return
    end

    local origParent = frame:GetParent()
    if not origParent then
        return
    end

    frame._origParent = origParent
    frame:SetParent(UIParent)
end

local function ReparentAllCustomFrames()
    if Main.inCombat then
        tinsert(Main.runAfterCombat, {ReparentAllCustomFrames})
        return
    end

    local arg, val = "reparent", true
    local frameList = GetFramesByArg(arg, val)
    for frame, frameInfo in pairs(frameList) do
        if frameInfo.args.isInUse then
            ReparentFrame(frame)
        end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Alpha Setup
-- ─────────────────────────────────────────────────────────────────────────────

local function ApplyAlpha(frame, state, alpha)
    state.fadeFactor = alpha or state.fadeFactor

    if state.useSecretValueOverride then
        state.SecretValueOverride(frame, state)
    elseif state.lastRequest == "scalar" then
        state.ApplyAlpha(frame, state)
    else
        state.ApplyAlphaFromBoolean(frame, state)
    end
end
Frames.ApplyAlpha = ApplyAlpha

local function ApplyOverrideAlpha(frame, state)
    local alpha = state.fadeFactor
    frame:_ahuiSetAlpha(alpha)
end

local function HandleSecretAlphaValue(frame, state)
    -- fallback method if we were unable to run a hook because of secret values.
    state.useSecretValueOverride = true
    state.SecretValueOverride(frame, state)
end

local function ApplyMultipliedAlpha(frame, state)
    if issecretvalue(state.lastAlphaScalar) then
        HandleSecretAlphaValue(frame, state)
        return
    end

    local alpha = state.lastAlphaScalar * state.fadeFactor
    frame:_ahuiSetAlpha(alpha)
end

local function ApplyMultipliedAlphaFromBoolean(frame, state)
    frame:_ahuiSetAlphaFromBoolean(state.lastBooleanVal, state.lastAlphaIfTrue * state.fadeFactor, state.lastAlphaIfFalse * state.fadeFactor)
end

local function SetAlphaHook(frame, alpha)
    local state = frame._ahuiAlpha

    if not state then
        return
    end

    state.restoreFunc = "SetAlpha"
    state.restoreVal.arg1 = alpha
    state.restoreVal.arg2 = nil
    state.restoreVal.arg3 = nil

    if state.alphaMode == "override" then
        ApplyOverrideAlpha(frame, state)
        return
    end

    if issecretvalue(alpha) then
        state.useSecretValueOverride = true
        ApplyAlpha(frame, state)
        return
    else
        state.useSecretValueOverride = false
    end

    state.lastRequest = "scalar"
    state.lastAlphaScalar = alpha

    ApplyAlpha(frame, state)
end

local function SetAlphaFromBooleanHook(frame, val, alphaIfTrue, alphaIfFalse)
    local state = frame._ahuiAlpha

    if not state then
        return
    end

    state.restoreFunc = "SetAlphaFromBoolean"
    state.restoreVal.arg1 = val
    state.restoreVal.arg2 = alphaIfTrue
    state.restoreVal.arg3 = alphaIfFalse

    if state.alphaMode == "override" then
        ApplyOverrideAlpha(frame, state)
        return
    end

    if issecretvalue(alphaIfTrue) or issecretvalue(alphaIfFalse) then
        state.useSecretValueOverride = true
        ApplyAlpha(frame, state)
        return
    else
        state.useSecretValueOverride = false
    end

    state.lastRequest = "boolean"
    state.lastBooleanVal = val
    state.lastAlphaIfTrue = alphaIfTrue or 1
    state.lastAlphaIfFalse = alphaIfFalse or 0

    ApplyAlpha(frame, state)
end

local function ApplyAlphaHooks(frame)
    hooksecurefunc(frame, "SetAlpha", SetAlphaHook)
    hooksecurefunc(frame, "SetAlphaFromBoolean", SetAlphaFromBooleanHook)
    HOOKED_ALPHA_FRAMES[frame] = true
end

local function SetAlphaStateTable(frame, frameConfig)
    frame._ahuiAlpha = CopyTable(FRAME_ALPHA_STATE)

    local state = frame._ahuiAlpha
    local initialAlpha = frame:GetAlpha()

    state.restoreFunc = "SetAlpha"
    state.lastAlphaScalar = initialAlpha
    state.restoreVal.arg1 = initialAlpha
    state.alphaMode = frameConfig.alphaMode or "multiply"

    -- could have some logic or user setting determine a per-frame method
    state.SecretValueOverride = ApplyOverrideAlpha

    if state.alphaMode == "override" then
        state.ApplyAlpha = ApplyOverrideAlpha
        state.ApplyAlphaFromBoolean = ApplyOverrideAlpha
    else
        state.ApplyAlpha = ApplyMultipliedAlpha
        state.ApplyAlphaFromBoolean = ApplyMultipliedAlphaFromBoolean
    end
end

local function SetupFrameAlphaHandler(frame, frameInfo)
    -- need conditional to ignore arg for frames that won't be fading!
    if frame._ahuiAlpha then
        return
    end

    if not HOOKED_ALPHA_FRAMES[frame] then
        ApplyAlphaHooks(frame)
    end

    frame._ahuiSetAlpha = getmetatable(frame).__index.SetAlpha
    frame._ahuiSetAlphaFromBoolean = getmetatable(frame).__index.SetAlphaFromBoolean
    SetAlphaStateTable(frame, frameInfo)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Visibility Setup
-- ─────────────────────────────────────────────────────────────────────────────

local function SetFrameShown(frame, state)
    if not state then
        frame:Show()
        return
    end

    state.forceVisibility = true
    state.shouldShow = true
    frame:_ahuiShow()
end
Frames.SetFrameShown = SetFrameShown

local function SetFrameHidden(frame, state)
    if not state then
        frame:Hide()
        return
    end

    state.forceVisibility = true
    state.shouldShow = false
    frame:_ahuiHide()
end
Frames.SetFrameHidden = SetFrameHidden

local function SetFrameVisibilityToDefault(frame, state)
    if not state then
        return
    end

    state.forceVisibility = false
    frame[state.restoreFunc](frame)
end
Frames.SetFrameVisibilityToDefault = SetFrameVisibilityToDefault

local function ShowHook(frame)
    local state = frame._ahuiVisibility

    if not state then
        return
    end

    state.restoreFunc = "Show"

    if state.forceVisibility then
        if state.shouldShow then
            frame:_ahuiShow()
        else
            frame:_ahuiHide()
        end
    end
end

local function HideHook(frame)
    local state = frame._ahuiVisibility

    if not state then
        return
    end

    state.restoreFunc = "Hide"

    if state.forceVisibility then
        if state.shouldShow then
            frame:_ahuiShow()
        else
            frame:_ahuiHide()
        end
    end
end

local function ApplyVisibilityHooks(frame)
    hooksecurefunc(frame, "Show", ShowHook)
    hooksecurefunc(frame, "Hide", HideHook)
    HOOKED_VISIBILITY_FRAMES[frame] = true
end

local function SetupFrameVisibilityHandler(frame, frameInfo)
    if frame._ahuiVisibility or not frameInfo.args.forceVisibility then
        return
    end

    if not HOOKED_VISIBILITY_FRAMES[frame] then
        ApplyVisibilityHooks(frame)
    end

    frame._ahuiShow = getmetatable(frame).__index.Show
    frame._ahuiHide = getmetatable(frame).__index.Hide
    frame._ahuiVisibility = CopyTable(FRAME_VISIBILITY_STATE)

    local state = frame._ahuiVisibility
    local isShown = frame:IsShown()

    if issecretvalue(isShown) then
        state.restoreFunc = "Show"
    else
        state.restoreFunc = isShown and "Show" or "Hide"
    end

end

-- ─────────────────────────────────────────────────────────────────────────────
-- Frame Setup
-- ─────────────────────────────────────────────────────────────────────────────

local function SetupFrame(frame, frameInfo)
    SetupFrameAlphaHandler(frame, frameInfo)
    SetupFrameVisibilityHandler(frame, frameInfo)
end

local function SetupAllFrames()
    for _, frameInfo in pairs(Main.activeStrings) do
        for _, frame in pairs(frameInfo.frames) do
            if frameInfo.args.isInUse then
                SetupFrame(frame, frameInfo)
            end
        end
    end
end

local function RestoreFrameAlpha(frame, state)
    if not state then
        return
    end

    frame._ahuiAlpha = nil

    -- preferably calling original method with all its porential hooks
    -- our own hook is ignored because we've set frame._ahuiAlpha to nil
    if state.restoreFunc then
        frame[state.restoreFunc](frame, state.restoreVal.arg1, state.restoreVal.arg2, state.restoreVal.arg3)
    else
        if state.lastRequest == "scalar" then
            frame:_ahuiSetAlpha(state.lastAlphaScalar)
        else
            frame:_ahuiSetAlphaFromBoolean(state.lastBooleanVal, state.lastAlphaIfTrue, state.lastAlphaIfFalse)
        end
    end

    frame._ahuiSetAlpha = nil
    frame._ahuiSetAlphaFromBoolean = nil
end

local function RestoreFrameVisibility(frame, state)
    if not state then
        return
    end

    frame._ahuiVisibility = nil

    frame[state.restoreFunc](frame)
end

local function RestoreFrame(frame)
    frame._ahuiMouseover = nil
    RestoreFrameAlpha(frame, frame._ahuiAlpha)
    RestoreFrameVisibility(frame, frame._ahuiVisibility)
end

local function RestoreAllFrames()
    for _, frameInfo in pairs(Main.activeStrings) do
        for _, frame in pairs(frameInfo.frames) do
            RestoreFrame(frame)
        end
    end
end

function Frames.ResetFrames()
    RestoreAllFrames()
    RestoreOriginalParents()
    WipeActiveFramesLists()
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Frame Collection
-- ─────────────────────────────────────────────────────────────────────────────

local function CreateFrameGroup(groupDB, dbIndex)
    local groupInfo = {
        name = groupDB.name,
        frames = {},
        index = dbIndex,
        config = CopyTable(groupDB.config),
        states = CopyTable(Main.DEFAULT_STATES),
        conditions = Main.GetConditionsSettings(groupDB.conditions)
    }
    return groupInfo
end

local function CreateFrameInfo(frameList, frameString, args)
    local frameInfo = CopyTable(FRAME_INFO_TEMPLATE)
    frameInfo.frameString = frameString
    frameInfo.frames = frameList
    if args then
        frameInfo.args = args
    end
    return frameInfo
end

local function GetAddOnFrames(frameStringList)

    if not frameStringList then
        return
    end

    local frameList = {}

    for _, frameString in ipairs(frameStringList) do
        local frame = Frames.GetFrameObjectFromString(frameString)
        if frame then
            tinsert(frameList, frame)
        end
    end

    if frameList then
        return frameList
    end
end

local function CheckForAddOnStrings(frameString, addonInfo)
    -- if user enters the name of an AddOn frame instead of ticking the common frame.
    -- useful for ElvUI users who don't like that Bar1 hides other bars as well.
    -- still need to detect it this way to catch any custom args etc.
    local frameObject, args
    for _, frameStringList in pairs(addonInfo.frames) do
        for _, string in pairs(frameStringList) do
            if string == frameString then
                frameObject = Frames.GetFrameObjectFromString(frameString)
                break
            end
        end
    end

    if not frameObject then
        return false
    end

    args = CopyTable(addonInfo.args)

    return {frameObject}, args
end

local function GetAddonLoadedState(addonName, addonInfo)
    local isLoaded = addonLoadedStates[addonName]

    if isLoaded == nil then
        isLoaded = addonInfo:isLoaded()
        addonLoadedStates[addonName] = isLoaded
    end

    return isLoaded
end

local function CheckForAddOnFrames(frameString, groupDB)
    for addonName, addonInfo in ipairs(ADDON_FRAME_MAPPING) do
        local isLoaded = GetAddonLoadedState(addonName, addonInfo)
        if isLoaded then
            local frameList, args

            frameList, args = CheckForAddOnStrings(frameString, addonInfo)
            if frameList then
                local frameInfo = CreateFrameInfo(frameList, frameString, args)
                return frameInfo
            end

            if addonInfo.customGetter and addonInfo.frames[frameString] then
                frameList = addonInfo.customGetter(frameString)
                args = CopyTable(addonInfo.args)
            else
                frameList = GetAddOnFrames(addonInfo.frames[frameString])
                args = CopyTable(addonInfo.args)
            end

            if frameList and args.includeDefaultFrames then
                local defaultFrame = Frames.GetFrameObjectFromString(frameString)
                if defaultFrame then
                    tinsert(frameList, defaultFrame)
                end
            end

            if frameList then
                local frameInfo = CreateFrameInfo(frameList, frameString, args)
                return frameInfo
            end

        end
    end
end

local function IsDefaultFrame(frameString)
    for _, info in ipairs(Private.FramesTab.DEFAULT_FRAMES) do
        if frameString == info.frame then
            return true
        end
    end
    return false
end

local function HandleSpecialFrame(frameString, specialFrame)
    local frameList
    local args = specialFrame.args -- can be nil

    if specialFrame.customGetter then
        frameList = specialFrame.customGetter(frameString)
    else
        local frameObject = Frames.GetFrameObjectFromString(frameString)
        if not frameObject then
            return
        else
            frameList = {frameObject}
        end
    end

    if not frameList then
        return
    end

    if specialFrame.onAdded then
        specialFrame.onAdded()
    end

    local frameInfo = CreateFrameInfo(frameList, frameString, args)

    return frameInfo
end

local function GetAllFrameObjectsFromString(frameString, groupDB)
    local addonFrameInfo = CheckForAddOnFrames(frameString, groupDB)
    if addonFrameInfo then
        return addonFrameInfo
    end

    local specialFrame = SPECIAL_FRAMES[frameString]
    if specialFrame then
        local frameInfo = HandleSpecialFrame(frameString, specialFrame)
        if frameInfo then
            frameInfo.args.isDefault = IsDefaultFrame(frameString)
            return frameInfo
        end
    end

    local frameObject = Frames.GetFrameObjectFromString(frameString)
    if not frameObject then
        return
    end

    local frameList = {frameObject}
    local frameInfo = CreateFrameInfo(frameList, frameString)
    frameInfo.args.isDefault = IsDefaultFrame(frameString)

    return frameInfo
end
Frames.GetAllFrameObjectsFromString = GetAllFrameObjectsFromString

local function GetAllCommonFrames(groupDB)
    -- the GUI's frame selection
    local frameList = {}
    for frameString, isChecked in pairs(groupDB.frames) do
        local frameInfo = GetAllFrameObjectsFromString(frameString, groupDB)

        if frameInfo then
            frameList[frameString] = frameInfo
            frameInfo.args.isInUse = isChecked
            frameInfo.args.isCustom = false
        else
            tinsert(Frames.missingFrames, {frameString, groupDB})
        end
    end

    return frameList
end

local function GetAllCustomFrames(groupDB)
    local frameList = {}
    local frameStringList = string.gmatch(groupDB.config.customFrames, "[^,]+")
    for frameString in frameStringList do
        frameString = frameString:match("^%s*(.-)%s*$")
        if frameString ~= "" then
            local frameInfo = GetAllFrameObjectsFromString(frameString, groupDB)
            if frameInfo then
                frameInfo.args.isInUse = true
                frameInfo.args.isCustom = true
                frameList[frameString] = frameInfo
            else
                tinsert(Frames.missingFrames, {frameString, groupDB})
            end
        end
    end

    return frameList
end

local function CreateActiveFramesList()
    for frameString, info in pairs(Main.activeStrings) do
        for _, frame in pairs(info.frames) do
            if not Main.activeFrames[frame] or not Main.activeFrames[frame].isInUse then
                Main.activeFrames[frame] = {
                    frameString = frameString,
                    group = info.group,
                    isInUse = info.args.isInUse,
                    isCustom = info.args.isCustom,
                    name = frame:GetName() or "",
                    args = info.args,
                }
            end
        end
    end
end

local function FinishVisibilityFrames()
    for frame, frameInfo in pairs(Main.framesThatToggleVisibility) do
        local parentFrame = frameInfo.parent or frame
        if Main.activeFrames[parentFrame] then
            frameInfo.group = Main.activeFrames[parentFrame].group
            frameInfo.isInUse = Main.activeFrames[parentFrame].isInUse
        end
    end
end

local function CombineFrameLists(frameString, frameInfo, framesInUse, indexedFrames, groupInfo)
    if not frameInfo.frames then
        return
    end

    -- reject if ANY frame is already used.
    for _, frame in ipairs(frameInfo.frames) do
        if framesInUse[frame] then
            return
        end
    end

    for _, frame in ipairs(frameInfo.frames) do
        if frameInfo.args.isInUse then
            framesInUse[frame] = true
            tinsert(indexedFrames, frame)
        end
    end

    -- without this check, having multiple groups could flag used frames as not in use
    if (not Main.activeStrings[frameString]) or (not Main.activeStrings[frameString].args.isInUse) then
        frameInfo.group = groupInfo
        Main.activeStrings[frameString] = frameInfo
    end
end

local function HandleAllGroupFrames(dbIndex, groupDB)
    wipe(addonLoadedStates)
    local commonFrames = GetAllCommonFrames(groupDB)
    local customFrames = GetAllCustomFrames(groupDB)

    Main.activeGroups[dbIndex] = CreateFrameGroup(groupDB, dbIndex)

    -- helper tables to assemble final tables
    local framesInUse = {}
    local indexedFrames = {}

    -- order matters! prefer commonFrames 
    for _, source in ipairs({ commonFrames, customFrames }) do
        for frameString, frameInfo in pairs(source) do
            CombineFrameLists(frameString, frameInfo, framesInUse, indexedFrames, Main.activeGroups[dbIndex])
        end
    end

    Main.activeGroups[dbIndex].frames = indexedFrames
end

function Frames.InitFrames()
    WipeActiveFramesLists()

    for dbIndex, groupDB in ipairs(Private.db.profile.groups) do
        HandleAllGroupFrames(dbIndex, groupDB)
    end

    CreateActiveFramesList()
    FinishVisibilityFrames()
    ReparentAllCustomFrames()
    SetupAllFrames()
    Frames.CheckMinimapSettings()
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Special Workarounds
-- ─────────────────────────────────────────────────────────────────────────────

-- Ayije_CDM creates resourceBars as they are needed, for example when shapeshifting or respeccing.
-- need to update the frame lists when that happens. this is run after a 0.15s delay.
function Frames.UpdateAyijeResourceBars()
    if not Main.activeStrings["PersonalResourceDisplayFrame"].args.isInUse then
        return
    end

    -- throttle because this gets called multiple times at once
    local currentTime = GetTime()
    if currentTime - DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"].lastUpdate < 1 then
        return
    end
    DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"].lastUpdate = currentTime

    local knownFrames = DYNAMIC_ADDON_FRAMES["AyijeCDM_ResourceBars"].knownFrames
    local newFrames = {}

    for _, frame in pairs(Ayije_CDM.resourceBars) do
        if not knownFrames[frame] then
            tinsert(newFrames, frame)
            knownFrames[frame] = true
        end
    end

    if #newFrames == 0 then
        return
    end

    local groupIndex = Main.activeStrings["PersonalResourceDisplayFrame"].group.index
    local groupInfo = Main.activeGroups[groupIndex]
    local groupFrames = groupInfo.frames
    local activeStringFrames = Main.activeStrings["PersonalResourceDisplayFrame"].frames

    for _, newFrame in ipairs(newFrames) do
        local frameInfo = CreateFrameInfo({newFrame}, "AyijeCDM_ResourceBars")
        tinsert(groupFrames, newFrame)
        tinsert(activeStringFrames, newFrame)
        SetupFrame(newFrame, frameInfo)
    end

    Main.SetupMouseover()
end

-- there's currently a bug that prevents the minimap to update if its alpha is anything other than 0 or 1.
-- a workaround is in place to prevent intermediate alpha values.
-- here we check if the minimap is enabled in a group with problematic alpha values.
-- !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
-- REMOVE minimapWarningShown FROM DB IF THIS EVER GETS FIXED
-- !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
function Frames.CheckMinimapSettings()
    if (not Private.db.global.minimapNoIntermediateAlpha) or Private.db.profile.minimapWarningShown then
        return
    end

    local minimapInfo = Main.activeStrings["MinimapCluster"]

    if not minimapInfo or not minimapInfo.args.isInUse or not minimapInfo.group.config.enabled then
        return
    end

    local function IsInvalidAlphaForMinimap(alpha)
        return alpha > 0 and alpha < 1
    end

    local offenders = {}

    if IsInvalidAlphaForMinimap(minimapInfo.group.config.idleAlpha) then
        table.insert(offenders, L["slider_idleAlpha"])
    end

    for k, v in pairs (minimapInfo.group.conditions) do
        if v.enabled and IsInvalidAlphaForMinimap(v.alpha) then
            table.insert(offenders, L["label_"..k])
        end
    end

    if #offenders > 0 then
        Frames.PrintMinimapWarning(minimapInfo.group.name, offenders)
    end
end

function Frames.PrintMinimapWarning(groupName, offenders)
    local title = Main.GetErrorTitleString()
    local warningText = string.format(L["MinimapWarningText"], L["tab_frameSelect"] )
    local groupText = Main.ColorString(L["MinimapWarningGroup"], "red")..groupName
    local settingsText = Main.ColorString(L["MinimapWarningSettings"], "red")

    for _, v in ipairs(offenders) do
        settingsText = settingsText..v..", "
    end

    print(title..Main.ColorString(L["attention"], "red"))
    print(title..warningText)
    print(title..groupText)
    print(title..settingsText)

    Private.db.profile.minimapWarningShown = true
end