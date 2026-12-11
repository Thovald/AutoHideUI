local _, Private = ...
local Config = Private.Config
local Changelog = Private.Changelog
local L = LibStub("AceLocale-3.0"):GetLocale("AutoHideUI")

local CHANGELOG_DATA = {
    {
        version = "1.2.44",
        date = "Dec 11th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "\"Is Moving\" condition now recognizes jumping and falling as well."
                },
            },
        },
    },
    {
        version = "1.2.43",
        date = "Dec 11th",
        entries = {
            {
                title = "New",
                content =  {
                    "Added new \"Is Moving\" condition."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed a missing entry in the german locale."
                },
            },
        },
    },
    {
        version = "1.2.42",
        date = "Dec 10th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Further improved Mouseover performance."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed general regression of recent mouseover behavior update.|n"..
                    "Mouseover should work correctly on all frames again.",
                    "Fixed frames potentially getting stuck after loading screens when the game never sent an update for certain conditions.",
                },
            },
        },
    },
    {
        version = "1.2.41",
        date = "Dec 8th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed last update breaking mouseover on EllesmereUI DamageMeter frames."
                },
            },
        },
    },
    {
        version = "1.2.40",
        date = "Dec 8th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Improved Mouseover Handling to improve responsiveness, performance and to support frames that could not be polled with the previous method.",
                    "Removed \"Force Alpha on AddOn Frames\" setting because it's no longer needed."
                },

            },
            {
                title = "Fixes",
                content =  {
                    "Fixed a recently introduced bug where the ChatFrame could throw an error if the user had multiple groups.",
                },
            },
        },
    },
    {
        version = "1.2.39",
        date = "Dec 7th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Major rewrite to \"Alpha Handling\" code to fix long-standing bugs and enable new features in the future.|n"..
                    "This should mostly be an invisible change, but let me know if something isn't working the same way it used to."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed sources of taint, causing possible errors down the line.|n"..
                    "Particularly with the Cooldown Manager when respeccing.",

                    "Inactive EllesmereUI resource bars are now properly excluded from fading.",

                    "Manual Overrides no longer reset after loading screens",

                    "Fixed FrameFinder not filtering out frames anymore that can be selected in the regular GUI.",

                    "Fixed excessive frame collection in FrameFinder.",

                },
            },
        },
    },
    {
        version = "1.2.37",
        date = "Nov 30th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Now retrying for missing frames on login every 2sec for up to 10 seconds.|n"..
                    "This should more reliable catch Frames of AddOns that initialize their Frames very late. Like Questie.",
                },
            },
        },
    },
    {
        version = "1.2.36",
        date = "Nov 27th",
        entries = {
            {
                title = "New",
                content =  {
                    "FadeIn and FadeOut duration can now be set independently and increased range of fade duration sliders.",
                },
            },
        },
    },
    {
        version = "1.2.35",
        date = "Nov 24th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Improved handling of frames that were not immediately available at login and therefore were not included in the initial scan.|n"
                },
            },
        },
    },
    {
        version = "1.2.33",
        date = "Nov 24th",
        entries = {
            {
                title = "New",
                content =  {
                    "Added new Condition for Player Resource.|n"..
                    "Due to AddOn restrictions this relies on a workaround by simply monitoring resource activity:|n"..
                    "The condition is active if your resource value changed recently.|n"..
                    "And inactive if your resource didn't change for more than 3sec."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed \"isInteracting\" Condition not triggering when turning in quests.",
                    "Fixed some tooltips in the Conditions tab.",
                    "The \"Disable All\" button in the Conditions tab won't disable child-conditions anymore.",
                },
            },
        },
    },
    {
        version = "1.2.32",
        date = "Nov 20th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed EllesmereUI's ActionBars and other related bars showing the gryphon/wyvern graphics when they shouldn't.",
                    "Optimized ChatFrame collection and included some elements that were missing previously.",
                    "Fixed a bug where EllesmereUI's Minimap would be invisible to mouseovers when switching profiles."
                },
            },
        },
    },
    {
        version = "1.2.31",
        date = "Nov 18th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed DefaultUI's PartyFrame selection border not fading.",
                    "Fixed phasing indicator not fading on DefaultUI's oldschool PartyFrame.",
                    "Fixed EllesmereUI's party pets not fading.",
                    "Fixed EllesmereUI's party members not being visible for mouseovers.",
                    "Fixed an error that could happen with EUI's resource bars."
                },
            },
        },
    },
    {
        version = "1.2.30",
        date = "Nov 16th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Added support for Chatify"
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed EUI's player castbar not fading all castbar elements.",
                    "Fixed FrameFinder and MouseoverAreas tool sometimes not pausing the AddOn and they both now close when pressing ESC.",
                },
            },
        },
    },
    {
        version = "1.2.29",
        date = "Nov 14th",
        entries = {
            {
                title = "New",
                content =  {
                    "Added Chat to Common Frames selection.|n"..
                    "DefaultUI, EllesmereUI, ElvUI, Chattynator and Prat are supported."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed EllesmereUI interfering with Minimap visibility."
                },
            },
        },
    },
    {
        version = "1.2.28",
        date = "Nov 13th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed a recently introduced bug that could cause the AddOn to lock up when the options were opened."
                },
            },
        },
    },
    {
        version = "1.2.27",
        date = "Nov 13th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Added an option to the \"Misc\" tab to allow semi-transparent Minimaps again.|n"..
                    "Bear in mind that a bug in the game will prevent the Minimap to update reliably while it's semi-transparent.",
                    "Added a one-time warning if the Minimap's group would attempt to partially fade the Minimap."
                },
            },
        },
    },
    {
        version = "1.2.25",
        date = "Nov 11th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed minimap button.",
                    "The minimap now fades instantly, fixing potential visibility issues.",
                    "Fixed BagsBar sometimes popping up when it shouldn't.",
                    "Fixed EllesmereUI's default Buff and Debuff frames not being recognized anymore",
                    "Fixed EllesmereUI's BagBar and MicroMenu not being recognized anymore.",
                    "Fixed EllesmereUI's custom QuestTracker not being recognized.",
                },
            },
        },
    },
    {
        version = "1.2.24",
        date = "Nov 7th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed an issue where the Delve Condition could sometimes fail to fire.",
                },
            },
        },
    },
    {
        version = "1.2.22",
        date = "Nov 5th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Added initial support for WoW Forever.|n"..
                    "I won't be playing it much, so let me know if you encounter errors!",
                },
            },
        },
    },
    {
        version = "1.2.20",
        date = "Sept 25th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed a major oversight that basically made this AddOn unusable on new installs when no prior profile was present.|n"..
                    "The corrupted profiles that resulted from this will be reset to default.",
                    "Fixed an error that could happen when migrating from a very old profile.",
                },
            },
        },
    },
    {
        version = "1.2.19",
        date = "Sept 20th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "ElvUI: Fixed various errors caused by the Buff and Debuff frames.|n"..
                    "These frames are no longer checked for mouseover events in AutoHideUI and won't show a preview frame in the AutoHideUI options anymore.",
                    "EllesmereUI: Fixed Buff and Debuff Frames not being automatically recognized."
                },
            },
        },
    },
    {
        version = "1.2.18",
        date = "Sept 16th",
        entries = {
            {
                title = "New",
                content =  {
                    'Added new "Is Interacting" condition for when player is interacting with an NPC.',
                    'Renamed "Interactable" condition to "Can Interact".',
                },
            },
            {
                title = "Fixes",
                content =  {
                    'Fixed tooltips not being shown when hovering over Conditions.',
                },
            },
        },
    },
    {
        version = "1.2.17",
        date = "Sept 10th",
        entries = {
            {
                title = "Misc",
                content =  {
                    'Added Minimap Button. Disabled by default. Can be toggled in the option menu\'s "Misc" tab.',
                    'Added new "/ahui" command to open the options menu.'
                },
            },
        },
    },
    {
        version = "1.2.16",
        date = "Aug 27th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    'Fixed a potential error that could happen when EllesmereUI UnitFrames was loaded.',
                },
            },
        },
    },
    {
        version = "1.2.12",
        date = "July 15th",
        entries = {
            {
                title = "Misc",
                content =  {
                    'Improved support for Better Personal Resource Display.',
                },
            },
        },
    },
    {
        version = "1.2.11",
        date = "July 07th",
        entries = {
            {
                title = "Misc",
                content =  {
                    'Applied the new Slug-style Outline to all Frames labels.',
                },
            },
        },
    },
    {
        version = "1.2.10",
        date = "June 29th",
        entries = {
            {
                title = "EllesmereUI's ResourceBars",
                comment = "Improved compatibility with EllesmereUI's ResourceBars.",
                content =  {
                    "Added support for the Health Bar.",
                    "User's spec-specific bar visibility settings are now respected by AutoHideUI.",
                    "Respeccing will update AutoHideUI's frames accordingly.",
                    "Changing some of EllesmereUI's spec-specific bar visibility settings may require a reload to be picked up by AutoHideUI."
                },
            },
        },
    },
    {
        version = "1.2.9",
        date = "June 27th",
        entries = {
            {
                title = "Misc",
                content =  {
                    "Added new tab to the ManualControl tab to document all available commands.",
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed EllesmereUI's QuestTracker.",
                },
            },
        },
    },
    {
        version = "1.2.7",
        date = "June 13th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed Flying Condition not updating immediately when dismounting mid-air with steady flight.",

                    "Improved frame initialization on first login and after loading screens.|n"..
                    "This should resolve issues with some AddOns loading their frames very late, such as EllesmereUI's DamageMeter.",

                    "Improved method to restore frames to their original state when user disables them for all groups.",
                },
            },
        },
    },
    {
        version = "1.2.5",
        date = "June 9th",
        entries = {
            {
                title = "Misc",
                content =  {
                    'Viewing the Frames-tab can now highlight active Common Frames, Custom Frames and Mouseover Areas of the current Group.',

                    "Added support for EllesmereUI's Party Frames.",

                    'The height of the options menu is now based on the UI scale to better fit all screens.',

                    'Changed the look of the Expand-Widget in the Conditions tab to make its purpose more obvious.',
                },
            },
            {
                title = "Fixes",
                content =  {
                    'Fixed newly created mouseover-areas saving the wrong position if they were never moved after creation.',

                    'Further improved Vehicle Condition to hopefully only fire when player is unable to use their own spells.'
                },
            },
        },
    },
    {
        version = "1.2.4",
        date = "May 31st",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Fixed druid flight forms not triggering the Flying Condition anymore.",
                },
            },
        },
    },
    {
        version = "1.2.3",
        date = "May 30th",
        entries = {
            {
                title = "Hotkey Changes",
                comment = "Replaced the system that handles Hotkeys with something more robust.|n"..
                "Your existing Overrides will carry over, but some new restrictions apply.",
                content =  {
                    "The previous system could potentially block inputs for other AddOns.|n"..
                    "The new system has no such risk.",

                    "Unlike the previous system, bindings are now exclusive.|n"..
                    "You can't have an Override and something else bound to the same key-combination anymore.",

                    "The Middle Mouse Button is no longer supported, unfortunately.|n"..
                    "Any Override-bindings that were using it will be reset automatically and print a warning in chat.",

                    "Override Hotkeys can't be set or changed during combat anymore.|n"..
                    "The AddOn will block that and try again when combat ends.|n"..
                    "Logging in or reloading during combat should be unaffected."
                },
            },
            {
                title = "New Commands",
                comment = "Added a bunch of commands that can be used in a macro.",
                content =  {
                    '/autohide setProfile NAME|n'..
                    'Switches to the specified profile.',

                    '/autohide toggleProfile NAME1 NAME2|n'..
                    'Switches between the two specified profiles.',

                    '/autohide resetProfile|n'..
                    'Resets current profile to default.',

                    'Lua command: AutoHideUI:SetProfile("NAME")|n'..
                    'Switches to the specified profile. Could be used for automatic switching.'
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed an issue that could allow frames to fade out while the options menu was open.",
                },
            },
        },
    },
    {
        version = "1.2.2",
        date = "May 27th",
        entries = {
            {
                title = "Fixes",
                content =  {
                    "Lowered the hotkey listener's frame strata to reduce likelyhood of it blocking other AddOn Frames from receiving inputs.",
                    
                    "Listener frame is now hidden when there are no keybinds or macros assigned to overrides."
                },
            },
        },
    },
    {
        version = "1.2.0",
        date = "May 24th",
        entries = {
            {
                title = "New - Grouped Conditions",
                comment = "Take a look at the Conditions settings for 'Instance', 'Target' and 'Focus' to check if your old settings have been converted correctly.",
                content =  {
                    "Some Conditions have been converted to a new type of grouped Condition.|n"..
                    "The head of the group (parent) controls the settings of the group contents (children).|n"..
                    "The user can toggle and customize the settings of each child individually.",

                    "'Instance' Condition has been converted to a grouped Condition.",

                    "New Dungeon, Raid, Battleground, Arena, Scenario and Neighborhood Conditions have been added as children to the 'Instance' Condition.",

                    "'Housing' Condition is now a child of the 'Instance' Condition and has been split up into 'Neighborhood' and 'Housing'.",

                    "'Target' Condition is now a grouped Condition and no longer includes focus targeting.",

                    "New grouped Condition 'Focus' to handle focus targeting",
                },
            },
            {
                title = "New - Manual Controls",
                comment = "Control a Group's Alpha with a keybind or macro.",
                content =  {
                    "Create new Overrides in the 'Manual Control' tab.",

                    "Customize each Override's setting for Keybind, Macro, Alpha and which Groups to affect.",

                    "An Override can be toggled with a keybind and/or macro",

                    "While an Override is engaged, conditions for affected Groups are ignored.",

                    "Useful to quickly show/hide Groups of your choice.",
                },
            },
            {
                title = "New - Mouseover Areas",
                comment = "A tool to create custom areas that you can hover over to trigger mouseover events.",
                content =  {
                    "Access it in the Custom Frames section.",

                    "Create new elements and drag /resize them to define an area.",

                    "The Group's mouseover will trigger when hovering over these areas." .. "|n" ..
                    "Hovering over the Group's Frames works as usual.",

                    "Useful for example to get your Group to fade in when your cursor moves to the edges of your screen.",
                },
            },
            {
                title = "Misc",
                content =  {
                    "Added 'Changelog' Button.",

                    "Added new chat command '/autohide reset' to set the active profile back to defaults.",

                    "The name of the currently selected group is now shown more prominently at the top.",

                    "Replaced the 'Priority Condition' checkbox with a more compact icon.",

                    "Improved version control to repair or convert user settings on major updates.",

                    "The Group-delete button will now gray out if there is only one Group remaining."
                },
            },
            {
                title = "Fixes",
                content =  {
                    "Fixed EllesmereUI's Minimap not being recognized anymore.",

                    "Fixed a bug where a Group with no Frames selected could break the fade for other Groups.",
                
                    "Fixed Custom Frames not being recognized if they had spaces in their names.",

                    "Added more restrictions to the Vehicle Condition to stop it from firing when you wouldn't expect it to."
                },
            },
        },
    },

}

-- everything below was mostly written by AI

-- ─────────────────────────────────────────────────────────────────────────────
-- Main Window
-- ─────────────────────────────────────────────────────────────────────────────

local changelogFrame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
Changelog.frame = changelogFrame
changelogFrame:SetSize(700, 790)
changelogFrame:SetPoint("TOPRIGHT")
changelogFrame:SetMovable(true)
changelogFrame:EnableMouse(true)
changelogFrame:RegisterForDrag("LeftButton")
changelogFrame:SetScript("OnDragStart", changelogFrame.StartMoving)
changelogFrame:SetScript("OnDragStop", changelogFrame.StopMovingOrSizing)

changelogFrame:SetBackdrop({
    bgFile = "interface/chatframe/chatframebackground",
    edgeFile = "Interface/DialogFrame/UI-DialogBox-Border",
    tile = false,
    tileSize = 16,
    edgeSize = 32,
    insets = {
        left = 8,
        right = 8,
        top = 8,
        bottom = 8,
    },
})
--changelogFrame:SetBackdropColor(0.1, 0.1, 0.1, 1)
changelogFrame:SetBackdropColor(0.08, 0.08, 0.08, 1)


changelogFrame:Hide()

-- Title
local frameTitle = changelogFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
frameTitle:SetPoint("TOP", 0, -16)
frameTitle:SetText("Changelog - Auto Hide UI")

-- Close
local closeButton = CreateFrame("Button", nil, changelogFrame, "UIPanelCloseButton")
closeButton:SetPoint("TOPRIGHT", -6, -6)

-- ─────────────────────────────────────────────────────────────────────────────
-- Scroll Area
-- ─────────────────────────────────────────────────────────────────────────────

local scrollFrame = CreateFrame("ScrollFrame", nil, changelogFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 16, -40)
scrollFrame:SetPoint("BOTTOMRIGHT", -30, 16)

local contentFrame = CreateFrame("Frame", nil, scrollFrame)
contentFrame:SetSize(1, 1)

scrollFrame:SetScrollChild(contentFrame)

-- ─────────────────────────────────────────────────────────────────────────────
-- Helper
-- ─────────────────────────────────────────────────────────────────────────────

local currentYOffset = -10
local contentWidth = 655

local function AddLine(text, fontObject, indent, color, heightMultiplier)
    local fs = contentFrame:CreateFontString(nil, "OVERLAY", fontObject or "GameFontHighlight")

    fs:SetWidth(contentWidth - indent)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetPoint("TOPLEFT", indent, currentYOffset)
    fs:SetSpacing(2)

    if color then
        fs:SetText(color .. text .. "|r")
    else
        fs:SetText(text)
    end

    if heightMultiplier then
        local height = fs:GetFontHeight() * heightMultiplier
        fs:SetFontHeight(height)
    end

    currentYOffset = currentYOffset - fs:GetStringHeight() - 6

    return fs
end

local function AddBullet(text)
    local bulletFrame = CreateFrame("Frame", nil, contentFrame)
    bulletFrame:SetPoint("TOPLEFT", 10, currentYOffset)
    bulletFrame:SetSize(contentWidth - 10, 1)

    -- Bullet
    local bullet = bulletFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    bullet:SetPoint("TOPLEFT", 0, 0)
    bullet:SetText("•")

    -- Text
    local fs = bulletFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetWidth(contentWidth - 30)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetPoint("TOPLEFT", 14, 0)

    fs:SetText(text)
    fs:SetSpacing(2)
    --fs:SetVertexColor(0.9, 0.9, 0.9, 1)

    local height = math.max(fs:GetStringHeight(), 12)

    bulletFrame:SetHeight(height)

    currentYOffset = currentYOffset - height - 10
end

local function AddSeparator()
    local line = contentFrame:CreateTexture(nil, "ARTWORK")

    line:SetAtlas("RecipeList-Divider")

    line:SetHeight(3)
    line:SetWidth(contentWidth - 20)

    line:SetPoint("TOPLEFT", 10, currentYOffset)

    currentYOffset = currentYOffset - 14
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Build Changelog
-- ─────────────────────────────────────────────────────────────────────────────

for _, versionData in ipairs(CHANGELOG_DATA) do

    -- Version Header
    AddLine(
        string.format("Version %s - %s", versionData.version, versionData.date),
        "GameFontNormalLarge",
        10,
        "|cffFFD100"
    )

    currentYOffset = currentYOffset - 4

    for _, entry in ipairs(versionData.entries) do

        -- Category Title
        if entry.title then
            AddLine(
                entry.title..":",
                "GameFontNormal",
                10,
                "|cffFFD100",
                1.1
            )
        end

        -- Comment
        if entry.comment then
            AddLine(
                entry.comment,
                "GameFontDisable",
                10,
                "|cffFFEB89"
            )
        end

        -- Bullet Entries
        if entry.content then
            for _, bulletText in ipairs(entry.content) do
                AddBullet(bulletText)
            end
        end

        currentYOffset = currentYOffset - 10
    end

    AddSeparator()
    currentYOffset = currentYOffset - 10
end

contentFrame:SetSize(contentWidth, math.abs(currentYOffset) + 20)


-- ─────────────────────────────────────────────────────────────────────────────
-- Options button
-- ─────────────────────────────────────────────────────────────────────────────

local changelogButton = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
changelogButton:SetSize(140, 24)
changelogButton:SetFrameStrata("MEDIUM")
changelogButton:SetText(L["buttonChangelog"])

function Changelog.ShowButton(anchorFrame)
    changelogButton.optionsFrame = anchorFrame
    changelogButton:Show()
    changelogButton:SetParent(anchorFrame)
    changelogButton:SetPoint("TOPRIGHT", anchorFrame, "TOPRIGHT", 0, 12)

    if not changelogFrame:IsShown() then
        changelogFrame:SetParent(changelogButton)
        changelogFrame:ClearAllPoints()
        changelogFrame:SetPoint("TOPRIGHT", changelogButton, "TOPRIGHT", 50,-20)
        changelogFrame:SetFrameStrata("HIGH")
        changelogFrame:SetFrameLevel(50)
    end
end

function Changelog.HideButton()
    changelogButton:Hide()
end

changelogButton:SetScript("OnClick", function(self)
    local uiScale = UIParent:GetEffectiveScale()
    local t0, t1 = 0.65, 1.0
    local v0, v1 = 500, 575

    local scaledHeight = v0 + (v1 - v0) * ((uiScale - t0) / (t1 - t0))
    changelogFrame:SetHeight(min(max(575, scaledHeight), 500))

    changelogFrame:SetShown(not changelogFrame:IsShown())
end)