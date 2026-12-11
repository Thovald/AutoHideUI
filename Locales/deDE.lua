local L = LibStub("AceLocale-3.0"):NewLocale("AutoHideUI", "deDE")
if not L then return end

-- ─────────────────────────────────────────────────────────────────────────────
-- Messages
-- ─────────────────────────────────────────────────────────────────────────────
L["error_optionsOpen"] = "Das Options Menü muss geöffnet sein um Optionen zu ändern!"
L["print_overrideResult"] = "AutoHideUI Steuerung: "
L["print_duplicateKeybind"] = "Entferne bereits bestehendes Tastenkürzel '%s' von Steuerung '%s' !"
L["print_duplicateMacro"] = "Entferne bereits bestehendes Makro '%s' von Steuerung  '%s' !"
L["print_resetSuccess"] = "Aktuelles Profil wurde zurückgesetzt!"
L["print_switchMissing"] = "Profil existiert nicht: "
L["print_switchSame"] = "Profil bereits aktiv: "
L["print_switchSuccess"] = "Profil gewechselt zu: "
L["print_toggleError1"] = "Es werden zwei Profil-Namen benötigt!"
L["print_toggleError2"] = "Beide Profile sind identisch!"
L["print_toggleError3"] = "Die folgenden Profile existieren nicht: "
L["warning_schema2"] = "Die mittlere Maus Taste wird nicht mehr unterstützt!|nEin Hotkey im folgenden Profil wurde zurückgesetzt: "
L["attention"] = "Achtung!"
L["MinimapWarningText"] = "Es ist möglich, dass die Minikarte, wegen der Alpha Werte ihrer Gruppierung, nicht wie erwartet ausblended.|n"..
                          "Lies den Tooltip der Minikarte im \"%s\"-Bereich des Optionsmenüs um mehr zu erfahren."
L["MinimapWarningGroup"] = "Betroffene Gruppierung: "
L["MinimapWarningSettings"] = "Betroffene Einstellungen: "

-- ─────────────────────────────────────────────────────────────────────────────
-- Group Setup
-- ─────────────────────────────────────────────────────────────────────────────
L["header_viewingGroup"] = "Zeige Gruppierung: "
L["descr_groups"] = "Erstelle Gruppierungen um andere Einstellungen für andere Frames zu verwenden"
L["tab_setup"] = "Gruppierungen Setup"
L["dropdown_groupSelect"] = "Gruppierungen"
L["name_defaultGroup"] = "Standard Gruppierung"
L["button_newGroup"] = "Neue Gruppierung"
L["name_newGroup"] = "Neue Gruppe"
L["button_renameGroup"] = "Umbenennen"
L["button_deleteGroup"] = "Löschen"
L["button_create"] = "Erstellen"
L["button_rename"] = "Umbenennen"
L["button_delete"] = "Löschen"
L["button_cancel"] = "Abbrechen"
L["popup_deleteGroup"] = "Ausgewählte Gruppierung löschen?"
L["popup_renameGroup"] = "Gruppierung umbenennen:"
L["popup_createGroup"] = "Name für neue Gruppierung:"

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Frame Selection
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_frameSelect"] = "Frame Auswahl"
L["descr_frames"] = "Ein Frame kann nicht mehreren Gruppierung zugewiesen werden."
L["group_defaultFrames"] = "Gewöhnliche Frames"

L["Show active Frames:"] = "Zeige aktive Frames:"
L["Common"] = "Gewöhnliche"
L["Custom"] = "Benutzerdef."
L["Mouseover"] = true

L["Player Frame"] = "Spieler"
L["Target Frame"] = "Ziel"
L["Focus Frame"] = "Fokus"
L["Pet Frame"] = "Begleiter"
L["Party Frame"] = "Gruppe"
L["Player Castbar"] = "Zauberbalken"

L["ActionBar 1"] = "Aktionsleiste 1"
L["descr_ActionBar1"] = "Diese Leiste wählt ebenfalls alle eventuellen Sonder-Leisten aus.".."|n|n"..
                        "Falls unerwünscht, kann diese Leiste abgeschaltet und die entsprechenden Leisten einzeln als Benutzerdefinierte Frames manuell eingetragen werden.".."|n|n"..
                        "Nützlich etwa wenn diese Sonder-Leisten einer anderen Gruppe zugewiesen werden sollen."
L["ActionBar 2"] = "Aktionsleiste 2"
L["ActionBar 3"] = "Aktionsleiste 3"
L["ActionBar 4"] = "Aktionsleiste 4"
L["ActionBar 5"] = "Aktionsleiste 5"
L["ActionBar 6"] = "Aktionsleiste 6"
L["ActionBar 7"] = "Aktionsleiste 7"
L["ActionBar 8"] = "Aktionsleiste 8"
L["Stance Bar"] = "Haltungsleiste"
L["Pet Bar"] = "Begleiterleiste"

L["CDM Essential"] = "CDManager Essenziell"
L["CDM Utility"] = "CDManager Strategisch"
L["CDM Buffs"] = true
L["CDM Bars"] = "CDManager Balken"
L["Buff Frame"] = "Verstärkungszauber"
L["Debuff Frame"] = "Schwächungszauber"
L["Personal Resource"] = "Persönliche Ressourcen"


L["Damage Meter"] = "Schadensanzeige"
L["Minimap"] = "Minikarte"
L["descr_Minimap"] = "Die Minikarte ist ein Sonderfall und berücksichtigt nur Alpha Werte von genau 0 oder 1.|n|n"..
                     "Falls die Gruppierung andere Werte benutzt, werden diese nicht an der Minikarte angewandt, da sie ansonsten nicht korrekt aktualisiert.|n|n"..
                     "Diese Sicherung kann unter \"Sonstiges\" abgeschaltet werden."

L["Micro Menu"] = "Mikro Menü"
L["Objectives Frame"] = "Quest Liste"
L["Experience Bar"] = "Erfahrungsbalken"
L["Bags Bar"] = "Taschen Menü"
L["Chat"] = "Chat Fenster"
L["descr_Chat"] = "Wenn du ein neues Chat Fenster erstellst, öffne und schließe AutoHideUI's Optionsmenü um das neue Fenster zu erfassen.|n"..
                  "Oder führe einfach \"/reloadui\" aus."

L["group_customFrames"] = "Benutzerdefinierte Frames"
L["descr_customFrames"] =   "Benutze den Frame Sucher oder gebe hier die Namen beliebiger Frames ein.".."|n"..
                            "Trenne die Einträge mit einem Komma."


L["frameFinder"] = "Frame Sucher"
L["descr_frameFinder"] = "Started ein Tool, das dabei hilft Frames zu finden, die nicht oben aufgelistet sind."
L["mouseoverAreas"] = "Mouseover Bereiche"
L["descr_mouseoverAreas"] = "Erstelle benutzerdefinierte Bereiche, die Mouseover-Ereignisse erfassen können."

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Fade Settings
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_fadeSetup"] = "Fade Einstellungen"
L["group_fadeAnimation"] = "Fade Animation"
L["slider_fadeOutDelay"] = "Warte vorm Ausblenden"
L["slider_fadeInDelay"] = "Warte vorm Einblenden"
L["slider_durationFadeOut"] = "Dauer der Ausblend Animation"
L["slider_durationFadeIn"] = "Dauer der Einblend Animation"

L["group_alpha"] = "Alpha"
L["slider_idleAlpha"] = "Alpha wenn keine Konditionen aktiv sind"
L["descr_alphaPref"] = "Die unteren Einstellungen bestimmen für welche Alpha sich entschieden wird, wenn mehrere (Prio-)Bedingungen gleichzeitig aktiv sind."
L["dropdown_alphaPref"] = "Alpha Vorzug bei normalen Bedingungen"
L["tooltip_alphaPref"] = "Welcher Bedingungs-Alpha-Wert gewählt werden soll wenn mehrere Bedingungen aktiv sind."
L["dropdown_prioAlphaPref"] = "Alpha Vorzug bei Prio-Bedingungen"
L["tooltip_prioAlphaPref"] = "Welcher Prioritäts-Bedingungs-Alpha-Wert gewählt werden soll wenn mehrere Prioritäts-Bedingungen aktiv sind."
L["Highest"] = "Höchste"
L["Lowest"] = "Niedrigste"

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Fade Conditions
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_fadeConditions"] = "Fade Bedingungen"
L["group_conditions"] = "Bedingungen"
L["descr_conditions"] = "Bestimme welche Bedingungen die Frames einblenden und ihren Alpha Wert.|Sind keine Bedingungen aktiv, wird die Alpha in 'Fade Einstellungen' verwendet."
L["enable"] = "Ein"
L["alpha"] = "Alpha"
L["expandForMore"] = "Erweitern um weitere Optionen zu sehen."
L["checkbox_priority"] = "Prioritäts-Bedingung"
L["description_priority"] = "Die Alpha aktiver Prioritäts-Bedingungen hat immer Vorrang gegenüber normalen Bedingungen.".."|n|n"..
                            "Zum Beispiel, falls die 'Instanz' Bedingung eine Priorität ist und deren Alpha auf 0 steht, würden die Frames in Dungeons immer ausblenden.".."|n|n"..
                            "Selbst wenn 'Kampf' oder 'Mouseover' die Alpha auf 1 setzen möchten, würden die Frames ausgeblendet bleiben.".."|n|n"..
                            "Nur eine andere Prioritäts-Bedingung kann nun die Alpha der 'Instanz' Bedingung anfechten.".."|n|n"..
                            "Nützlich um zB den CooldownManager immer in einem Fahrzeug auszublenden, aber ansonsten wie alle anderen Frames verhalten zu lassen."
L["customize"] = "Überschreiben"
L["description_override"] = "Verwende die nebenstehenden Einstellungen anstelle der Einstellungen der übergeordneten Kondition."
L["expand"] = "Erweitern"
L["collapse"] = "Reduzieren"
L["button_disableAll"] = "Alle Aus"
L["button_reset"] = "Zurücksetzen"

L["label_combat"] = "Im Kampf"

L["label_mouseover"] = "Bei Mouseover"
L["dropdown_mouseover"] = "Auslöser"
L["descr_mouseover"] = "Bestimmt ob nur diese oder ob alle Mouseover Ereignisse als Auslöser gelten sollen."
L["dropdownOption_mouseover1"] = "nur diese Gruppierung"
L["dropdownOption_mouseover2"] = "alle Gruppierungen"

L["label_instance"] = "In einer Instanz"
L["label_instanceDungeon"] = "Dungeon"
L["label_instanceRaid"] = "Raid"
L["label_instanceBattleground"] = "Schlachtfeld"
L["label_instanceArena"] = "Arena"
L["label_instanceScenario"] = "Tiefe/Szenario"
L["label_instanceNeighborhood"] = "Nachbarschaft"
L["label_instanceHousing"] = "Behausung"

L["label_target"] = "Ziel vorhanden"
L["label_targetFriendly"] = "Freundlich"
L["label_targetHostile"] = "Feindlich"
L["checkbox_softTarget"] = "Soft-Ziel einschliessen"
L["descr_softTarget"] = "Für Spieler, welche die Spiel-Option für automatische Zielerfassung eingeschaltet haben."

L["label_focus"] = "Fokus vorhanden"
L["label_focusFriendly"] = "Freundlich"
L["label_focusHostile"] = "Feindlich"

L["label_canInteract"] = "Könnte Interagieren"
L["descr_canInteract"] = "Wenn sich etwas interagierbares in der Reichweite des Spielers befindet."
L["checkbox_excludeNPCs"] = "NPCs ausschliessen"
L["descr_excludeNPCs"] = "Ignoriert interagierbare Objekte, die nicht anvisiert werden können, wie zB NPCs."

L["label_isInteracting"] = "Am Interagieren"
L["descr_isInteracting"] = "Wenn der Spieler gerade mit einem NPC interagiert."

L["label_casting"] = "Beim Zaubern"

L["label_resting"] = "Beim Ausruhen"

L["label_health"] = "Fehlende Gesundheit"
L["descr_health"] = "Aufgrund von AddOn-Beschränkungen beruht dies auf provisorischen Lösungen."..
                    "|n|n"..
                    "Wenn unter 35% Gesundheit:".."|n"..
                    "Benötigt, dass die folgende Blizzard-Option ausgeschaltet ist:|n"..
                    "'Bildschirm bei niedriger Gesundheit nicht aufleuchten lassen'."..
                    "|n|n"..
                    "Wenn verletzt:".."|n"..
                    "Funktioniert durch die Überwachung von Gesundheitsereignissen.|n"..
                    "Kein Ereignis für 3sec wird als volle Gesundheit interpretiert."
L["dropdown_health"] = "Zeige wenn ..."
L["dropdownOption_health1"] = "unter 35% Gesundheit"
L["dropdownOption_health2"] = "Spieler verletzt"
L["dropdownOption_health3"] = "Party verletzt"
L["dropdownOption_health4"] = "Spieler/Party verletzt"

L["label_power"] = "Ressource aktiv"
L["descr_power"] = "Wenn sich die primäre Ressource des Spielers nicht im Ruhezustand befindet.|n|n"..
                   "Zum Beispiel wenn Mana fehlt oder mehr als 0 Wut zur Verfügung steht."
L["label_powerMana"] = "Mana"
L["descr_powerMana"] = "Nur in Heilungsspezialisierungen aktiv."
L["label_powerRage"] = "Wut"
L["label_powerFocus"] = "Fokus"
L["label_powerEnergy"] = "Energie"
L["label_powerRunicPower"] = "Runenmacht"
L["label_powerLunarPower"] = "Astrale Macht"
L["label_powerMaelstrom"] = "Mahlstrom"
L["label_powerInsanity"] = "Wahnsinn"
L["label_powerFury"] = "Jähzorn"

L["label_isMoving"] = "Spieler in Bewegung"
L["checkbox_includeTurning"] = "Einschl. Drehung"

L["label_mounted"] = "Beim Reiten"
L["dropdown_druidForms"] = "Einschl. Druidenformen"
L["dropdownOption_druid1"] = "Land/Luft/Wasser"
L["dropdownOption_druid2"] = "Land/Luft"
L["dropdownOption_druid3"] = "Keine"

L["label_flying"] = "Beim Fliegen"
L["dropdown_flightStyle"] = "Flug Stil"
L["dropdownOption_flight1"] = "Nur Himmelsreiten"
L["dropdownOption_flight2"] = "Nur Statisch"
L["dropdownOption_flight3"] = "Beides"

L["label_inVehicle"] = "In einem Fahrzeug"

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Manual Control
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_manualControl"] = "Manuelle Steuerung"
L["descr_manualControl"] = "Erstelle ein Tastenkürzel oder Makro um manuell die Alpha der Gruppierungen zu steuern.".."|n|n"..
                            "Während eine Übersteuerung aktiv ist, werden die entsprechenden Gruppierungen auf den entsprechenden Alpha-Wert gesetzt und ihre Bedingungen ignoriert.".."|n|n"..
                            "Sobald deaktiviert, greifen die Gruppierungen wieder auf Bedingungen zurück um den Alpha-Wert zu bestimmen"

L["tab_hotkeys"] = "Alpha Übersteuerung"
L["tab_commands"] = "Alle Befehle"
L["button_newOverride"] = "Neue Steuerung"
L["popup_createOverride"] = "Name der neuen Steuerung:"
L["name_newOverride"] = "Neue Steuerung"
L["popup_renameOverride"] = "Steuerung umbenennen"
L["popup_deleteOverride"] = "Steuerung löschen"
L["button_setHotkey"] = "Kein Tastenkürzel"
L["button_setHotkeyRecording"] = "Zeichne auf ..."
L["description_setHotkey"] = "Klicke um neues Tastenkürzel zu setzen.".."|n"..
                             "Esc oder Rechtsklick zum löschen."
L["input_macro"] = "Makro (optional)"
L["description_macro"] = "Zusätzlich zu oder anstelle von Tastenkürzeln kann ein Makro verwendet werden.".."|n|n"..
                         "Erstelle das folgende Makro und ersetze 'MeinMakro' mit deinem eigenen Begriff:".."|n|n"..
                         "/autohide override MeinMakro"
L["dropdown_affectedGroups"] = "Beeinflusste Gruppierungen"
L["dropdownOption_affectedGroups1"] = "Alle"
L["dropdownOption_affectedGroups2"] = "Benutzerdefiniert"
L["checkbox_printOverride"] = "Ergebnisse ausgeben"
L["description_printOverride"] = "Gibt eine Nachricht im Chat aus, die anzeigt, welche Gruppen nun durch eine Übersteuerung kontrolliert werden."

L["mouseMiddle"] = "MittlereMaus"
L["mouseBtn4"] = "Maus4"
L["mouseBtn5"] = "Maus5"
L["num+"] = "NumPlus"
L["num-"] = "NumMinus"
L["pageUp"] = "BildAuf"
L["pageDown"] = "BildAb"
L["ctrl"] = "Strg"
L["alt"] = "Alt"
L["shift"] = "Shift"

L["chatCommands"] = "Chat Befehle:"
L["cmd_options"] = "/ahui|n/autohide|n/autohideui"
L["descr_options"] = "Öffnet das Options Menü."
L["cmd_override"] = "/autohide override MAKRO"
L["descr_override"] = "Aktiviert die entsprechende Alpha Übersteuerung."
L["cmd_setProfile"] = "/autohide setProfile PROFIL"
L["descr_setProfile"] = "Wechselt zum angegebenen Profil."
L["cmd_toggleProfile"] = "/autohide toggleProfile PROFIL1 PROFIL2"
L["descr_toggleProfile"] = "Wechselt zwischen den beiden angegebenen Profilen."
L["cmd_resetProfile"] = "/autohide resetProfile"
L["descr_resetProfile"] = "Setzt das gerade aktive Profil zurück."
L["cmd_setProfileLua"] = 'AutoHideUI:SetProfile("PROFIL")'
L["descr_setProfileLua"] = "Lua-Befehl um zum angegebenen Profil zu wechseln.".."|n"..
                           "Kann von AddOns benutzt werden um Profil-Wechsel zu automatisieren."

-- ─────────────────────────────────────────────────────────────────────────────
-- Tab: Misc
-- ─────────────────────────────────────────────────────────────────────────────
L["tab_other"] = "Sonstiges"
L["toggle_MinimapButton"] = "Zeige Minikarte Knopf"
L["slider_MinimapButtonPosition"] = "Minikarte Knopf Position"
L["toggle_NoMinimapTransparency"] = "Verhindere transparente Minikarte"
L["descr_NoMinimapTransparency"] = "Wenn eingeschaltet, kann die Minikarte nur vollständig sichtbar oder versteckt sein.|n|n"..
                                   "Ein Bug in WoW kann dafür sorgen, dass eine halb-transparente Minikarte nicht immer zuverlässig aktualisiert wird.|n|n"..
                                   "Du kannst diese Option deaktivieren wenn du eine durchsichtige Minikarte willst, aber wenn dir später auffällt, dass die Minikarte manchmal schwarz bleibt, weißt du Bescheid."

-- ─────────────────────────────────────────────────────────────────────────────
-- Other
-- ─────────────────────────────────────────────────────────────────────────────
L["buttonChangelog"] = "Zeige Changelog"
-- FrameFinder Window
L["ffButton_clear"] = "Auswahl zurücksetzen"
L["title_howTo"] = "Anleitung"
L["ffDescr_howTo"] =    "Maus über ein Frame fahren.".."|n"..
                        "Mausrad um durch überlappende Frames zu blättern.".."|n"..
                        "Suche bis das gewünschte Element blinkt.".."|n"..
                        "Mausklick zum aus-/abwählen.".."|n|n"..
                        "oder".."|n|n"..
                        "Benutze die Liste auf der linken Seite.".."|n"..
                        "Mausklick zum aus-/abwählen.".."|n"
L["ffButton_confirm"] = "Auswahl übernehmen"
L["ffButton_cancel"] = "Abbrechen"
L["ffTitle_available"] = "Verfügbare Frames"
-- Mouseover Areas Window
L["button_newArea"] = "Neuer Bereich"
L["button_close"] = "Schließen"
L["ffDescr_howToMouseoverAreas"] = "Erstelle einen neuen Bereich.".."|n|n"..
                                    "Linksklick zum Bewegen/Größe ändern.".."|n|n"..
                                    "Rechtsklick zum Löschen."
