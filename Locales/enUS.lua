local L = LibStub("AceLocale-3.0"):NewLocale("AutoHideUI", "enUS", true)

-- ─────────────────────────────────────────────────────────────────────────────
-- Messages
-- ─────────────────────────────────────────────────────────────────────────────
L["error_optionsOpen"] = "Options Window needs to be open to change options!"
L["print_overrideResult"] = "AutoHideUI Override: "
L["print_duplicateKeybind"] = "Duplicate keybind '%s' removed from Override '%s' !"
L["print_duplicateMacro"] = "Duplicate macro '%s' removed from Override '%s' !"
L["print_resetSuccess"] = "Current Profile has been reset!"
L["print_switchMissing"] = "Profile does not exist: "
L["print_switchSame"] = "Already set to Profile: "
L["print_switchSuccess"] = "Switched to Profile: "
L["print_toggleError1"] = "Need to provide two profile names!"
L["print_toggleError2"] = "Both profiles are the same!"
L["print_toggleError3"] = "These profiles don't exist: "
L["warning_schema2"] = "Middle Mouse Button is no longer supported!|nA Hotkey in the following Profile has been reset: "
L["attention"] = "Attention!"
L["MinimapWarningText"] = "The Minimap may not fade as expected because its Group uses Alpha values not supported by the Minimap.|n"..
                          "Read the Minimap's tooltip in the option menu's \"%s\" tab to learn more."
L["MinimapWarningGroup"] = "Relevant Group: "
L["MinimapWarningSettings"] = "Relevant Settings: "

-- ─────────────────────────────────────────────────────────────────────────────
-- Group Setup
-- ─────────────────────────────────────────────────────────────────────────────
L["header_viewingGroup"] = "Viewing Group: "
L["descr_groups"] = "Create Groups to assign different settings to different Frames"
L["tab_setup"] = "Group Setup"
L["dropdown_groupSelect"] = "Group Selection"
L["name_defaultGroup"] = "Default Group"
L["button_newGroup"] = "New Group"
L["name_newGroup"] = "New Group"
L["button_renameGroup"] = "Rename"
L["button_deleteGroup"] = "Delete"
L["button_create"] = "Create"
L["button_rename"] = "Rename"
L["button_delete"] = "Delete"
L["button_cancel"] = "Cancel"
L["popup_deleteGroup"] = "Delete selected Group?"
L["popup_renameGroup"] = "Rename Group:"
L["popup_createGroup"] = "Name of new Group:"

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Frame Selection
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_frameSelect"] = "Frame Selection"
L["descr_frames"] = "The same Frame can't be assigned to multiple Groups."
L["group_defaultFrames"] = "Common Frames"

L["Show active Frames:"] = true
L["Common"] = true
L["Custom"] = true
L["Mouseover"] = true

L["Player Frame"] = true
L["Target Frame"] = true
L["Focus Frame"] = true
L["Pet Frame"] = true
L["Party Frame"] = true
L["Player Castbar"] = true

L["ActionBar 1"] = true
L["descr_ActionBar1"] = "This bar includes all extra-bars an AddOn may include.".."|n|n"..
                        "If unwanted, disable this bar and manually add the names of the bars you want in the Custom Frames section below.".."|n|n"..
                        "Useful if you want some extra-bars to not fade or to assign them to a different group."
L["ActionBar 2"] = true
L["ActionBar 3"] = true
L["ActionBar 4"] = true
L["ActionBar 5"] = true
L["ActionBar 6"] = true
L["ActionBar 7"] = true
L["ActionBar 8"] = true
L["Stance Bar"] = true
L["Pet Bar"] = true

L["CDM Essential"] = true
L["CDM Utility"] = true
L["CDM Buffs"] = true
L["CDM Bars"] = true
L["Buff Frame"] = true
L["Debuff Frame"] = true
L["Personal Resource"] = true


L["Damage Meter"] = true
L["Minimap"] = true
L["descr_Minimap"] = "The Minimap is a special case and will only consider Alpha values of exactly 0 or 1.|n|n"..
                     "If your group uses other Alpha values, they won't be applied to the Minimap to prevent it from bugging.|n|n"..
                     "There is an option in the \"Misc\" tab to turn this safety off."

L["Micro Menu"] = true
L["Objectives Frame"] = true
L["Experience Bar"] = true
L["Bags Bar"] = true
L["Chat"] = "Chat Windows"
L["descr_Chat"] = "When you create a new Chat Window, open and close AutoHideUI's options to register it for fading.|n"..
                  "Or simply run \"/reloadui\"."

L["group_customFrames"] = "Custom Frames"
L["descr_customFrames"] =   "Use the Frame Finder or manually add the name of any Frame here.".."|n"..
                            "Separate multiple entries with a comma."


L["frameFinder"] = "Frame Finder"
L["descr_frameFinder"] = "Launches a Tool to help you find and add Frames that aren't listed above."
L["mouseoverAreas"] = "Mouseover Areas"
L["descr_mouseoverAreas"] = "Create custom areas that can trigger a mouseover event."

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Fade Settings
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_fadeSetup"] = "Fade Settings"
L["group_fadeAnimation"] = "Fade Animation"
L["slider_fadeOutDelay"] = "Delay before Fade-Out"
L["slider_fadeInDelay"] = "Delay before Fade-In"
L["slider_durationFadeOut"] = "Duration of Fade-Out Animation"
L["slider_durationFadeIn"] = "Duration of Fade-In Animation"

L["group_alpha"] = "Alpha"
L["slider_idleAlpha"] = "Alpha when no Conditions are active"
L["descr_alphaPref"] = "The settings below determine which Alpha to choose when multiple (Prio-)Conditions are active at the same time."
L["dropdown_alphaPref"] = "Condition-Alpha Preference"
L["tooltip_alphaPref"] = "Which Condition's Alpha to choose when multiple Conditions are active."
L["dropdown_prioAlphaPref"] = "Prio-Condition-Alpha Preference"
L["tooltip_prioAlphaPref"] = "Which Priority-Condition's Alpha to choose when multiple Priority-Conditions are active."
L["Highest"] = true
L["Lowest"] = true

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Fade Conditions
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_fadeConditions"] = "Fade Conditions"
L["group_conditions"] = "Conditions"
L["descr_conditions"] = "Enable which Conditions should fade the Frames and what Alpha they should fade to.|nWhile no Condition is active, the Alpha in the 'Fade Settings' tab is used."
L["enable"] = "Enable"
L["alpha"] = "Alpha"
L["expandForMore"] = "Expand for more options"
L["checkbox_priority"] = "Priority Condition"
L["description_priority"] = "The Alpha of active Priority Conditions always wins out against the Alpha of normal Conditions".."|n|n"..
                            "For example, if the 'Instance' Condition is a priority and its Alpha is 0, your Frames will fade out when you're in a Dungeon.".."|n|n"..
                            "Even when 'Combat' or 'Mouseover' want to set it to 1, it will remain at 0.".."|n|n"..
                            "Only another Priority Condition can now fight this 'Instance' Condition on the Alpha.".."|n|n"..
                            "You could use this to always hide your CooldownManager when in a vehicle, while having it fade normally when not in a vehicle."
L["customize"] = "Customize"
L["description_override"] = "When enabled, this Condition will ignore the settings of the parent and instead use its own settings."
L["expand"] = "Expand"
L["collapse"] = "Collapse"
L["button_disableAll"] = "Disable All"
L["button_reset"] = "Reset to Defaults"

L["label_combat"] = "In Combat"

L["label_mouseover"] = "On Mouseover"
L["dropdown_mouseover"] = "Triggered by"
L["descr_mouseover"] = "Should this only respond to mousing over Frames of this Group?".."|n|n"..
                        "Or should this respond to mouseover events from any Group?"
L["dropdownOption_mouseover1"] = "this Group only"
L["dropdownOption_mouseover2"] = "any Group"

L["label_instance"] = "In Instance"
L["label_instanceDungeon"] = "Dungeon"
L["label_instanceRaid"] = "Raid"
L["label_instanceBattleground"] = "Battleground"
L["label_instanceArena"] = "Arena"
L["label_instanceScenario"] = "Delve/Scenario"
L["label_instanceNeighborhood"] = "Neighborhood"
L["label_instanceHousing"] = "House Interior"

L["label_target"] = "Has Target"
L["label_targetFriendly"] = "Friendly"
L["label_targetHostile"] = "Hostile"
L["checkbox_softTarget"] = "Incl. Soft Target"
L["descr_softTarget"] = "For players that have the game's 'Action Targeting' option enabled."

L["label_focus"] = "Has Focus"
L["label_focusFriendly"] = "Friendly"
L["label_focusHostile"] = "Hostile"

L["label_canInteract"] = "Can Interact"
L["descr_canInteract"] = "When something interactable is in reach of the player character."
L["checkbox_excludeNPCs"] = "Exclude NPCs"
L["descr_excludeNPCs"] = "Will ignore interactable objects that can be targeted, like NPCs."

L["label_isInteracting"] = "Is Interacting"
L["descr_isInteracting"] = "When the player is interacting with an NPC."

L["label_casting"] = "Casting"

L["label_resting"] = "Resting"

L["label_health"] = "Missing Health"
L["descr_health"] = "Due to AddOn restrictions, this relies entirely on workarounds."..
                    "|n|n"..
                    "When below 35% Health:".."|n"..
                    "Requires the game option 'Do Not Flash Screen at Low Health' to be disabled."..
                    "|n|n"..
                    "When hurt:".."|n"..
                    "Works by monitoring health events.".."|n"..
                    "Assumes you're at full health if no health event fired for 3sec."
L["dropdown_health"] = "Show when ..."
L["dropdownOption_health1"] = "below 35% HP"
L["dropdownOption_health2"] = "player is hurt"
L["dropdownOption_health3"] = "party is hurt"
L["dropdownOption_health4"] = "player/party is hurt"

L["label_power"] = "Resource Active"
L["descr_power"] = "When the player's primary resource is not at rest.|n|n"..
                   "For example when missing Mana or when more than 0 Rage is available."
L["label_powerMana"] = "Mana"
L["descr_powerMana"] = "Will only trigger in healing specs."
L["label_powerRage"] = "Rage"
L["label_powerFocus"] = "Focus"
L["label_powerEnergy"] = "Energy"
L["label_powerRunicPower"] = "Runic Power"
L["label_powerLunarPower"] = "Astral Power"
L["label_powerMaelstrom"] = "Maelstrom"
L["label_powerInsanity"] = "Insanity"
L["label_powerFury"] = "Fury"

L["label_isMoving"] = "Is Moving"
L["checkbox_includeTurning"] = "Include Turning"

L["label_mounted"] = "Mounted"
L["dropdown_druidForms"] = "Include Druid Forms"
L["dropdownOption_druid1"] = "Land/Air/Water"
L["dropdownOption_druid2"] = "Land/Air"
L["dropdownOption_druid3"] = "None"

L["label_flying"] = "Flying"
L["dropdown_flightStyle"] = "Flight Style"
L["dropdownOption_flight1"] = "Only Skyriding"
L["dropdownOption_flight2"] = "Only Steady Flight"
L["dropdownOption_flight3"] = "Both"

L["label_inVehicle"] = "In Vehicle"

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Manual Control
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_manualControl"] = "Manual Control"
L["descr_manualControl"] = "Define a Keybind or Macro to manually set the Alpha of your Groups.".."|n|n"..
                            "While an override is engaged, affected Groups will be set to that Alpha and ignore Conditions.".."|n|n"..
                            "When disengaged, the Groups will go back to using Conditions to determine their Alpha."

L["tab_hotkeys"] = "Alpha Override"
L["tab_commands"] = "All Commands"
L["button_newOverride"] = "New Override"
L["popup_createOverride"] = "Name of new Override:"
L["name_newOverride"] = "New Override"
L["popup_renameOverride"] = "Rename Override"
L["popup_deleteOverride"] = "Delete Override"
L["button_setHotkey"] = "No Keybind"
L["button_setHotkeyRecording"] = "Recording ..."
L["description_setHotkey"] = "Click to set a new Keybind.".."|n"..
                             "Esc or Right-Click to clear."
L["input_macro"] = "Macro (optional)"
L["description_macro"] = "In addition or instead of a keybind, you can use a macro to toggle this override.".."|n|n"..
                         "Make the following macro and replace 'MyMacro' with your custom word:".."|n|n"..
                         "/autohide override MyMacro"
L["dropdown_affectedGroups"] = "Affected Groups"
L["dropdownOption_affectedGroups1"] = "All"
L["dropdownOption_affectedGroups2"] = "Customize"
L["checkbox_printOverride"] = "Print Results"
L["description_printOverride"] = "Prints out a message in your chat showing which groups are now controlled by an override."

L["mouseMiddle"] = "MiddleMouse"
L["mouseBtn4"] = "Mouse4"
L["mouseBtn5"] = "Mouse5"
L["num+"] = "NumPlus"
L["num-"] = "NumMinus"
L["pageUp"] = "PageUp"
L["pageDown"] = "PageDown"
L["ctrl"] = "Ctrl"
L["alt"] = "Alt"
L["shift"] = "Shift"

L["chatCommands"] = "Chat Commands:"
L["cmd_options"] = "/ahui|n/autohide|n/autohideui"
L["descr_options"] = "Opens the options menu."
L["cmd_override"] = "/autohide override MACRO"
L["descr_override"] = "Engages the specified Alpha Override."
L["cmd_setProfile"] = "/autohide setProfile PROFILE"
L["descr_setProfile"] = "Switches to the specified profile."
L["cmd_toggleProfile"] = "/autohide toggleProfile PROFILE1 PROFILE2"
L["descr_toggleProfile"] = "Switches between the two specified profiles."
L["cmd_resetProfile"] = "/autohide resetProfile"
L["descr_resetProfile"] = "Resets the current profile to default."
L["cmd_setProfileLua"] = 'AutoHideUI:SetProfile("PROFILE")'
L["descr_setProfileLua"] = "Lua command to switch to specified profile.".."|n"..
                           "Can be used by AddOns to automate profile-switching."

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Misc
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_other"] = "Misc"
L["toggle_MinimapButton"] = "Show Minimap Button"
L["slider_MinimapButtonPosition"] = "Minimap Button Position"
L["toggle_NoMinimapTransparency"] = "Disable Minimap transparency"
L["descr_NoMinimapTransparency"] = "If enabled, the Minimap can only be fully visible or fully hidden|n|n"..
                                   "This prevents a bug in the game where the Minimap will not update reliably if it is partially visible.|n|n"..
                                   "You can disable this to allow a semi-transparent Minimap, but if you encounter an empty black background where the map should be, this is why."

-- ─────────────────────────────────────────────────────────────────────────────
-- Other
-- ─────────────────────────────────────────────────────────────────────────────
L["buttonChangelog"] = "View Changelog"
-- FrameFinder Window
L["ffButton_clear"] = "Clear Selection"
L["title_howTo"] = "How to Use"
L["ffDescr_howTo"] =    "Mouseover a Frame.".."|n"..
                        "Mousewheel to cycle overlapping Frames.".."|n"..
                        "Cycle until correct Frame is fading.".."|n"..
                        "Click to select/deselect.".."|n|n"..
                        "or".."|n|n"..
                        "Browse the list on the left.".."|n"..
                        "Click to select/deselect.".."|n"
L["ffButton_confirm"] = "Accept Selection"
L["ffButton_cancel"] = "Cancel"
L["ffTitle_available"] = "Available Custom Frames"
-- Mouseover Areas Window
L["button_newArea"] = "New Area"
L["button_close"] = "Close"
L["ffDescr_howToMouseoverAreas"] = "Create a new area.".."|n|n"..
                                "Left click to move/resize.".."|n|n"..
                                "Right click to delete."
