/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23: rewritten as a loader for the files in modules\; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;@Ahk2Exe-SetName Diablo Macro
#MaxThreads 255
#Requires AutoHotkey v2.0
#SingleInstance Force

; ---- start-up, in this order: each file runs as it is loaded ----
#Include "%A_ScriptDir%\..\modules\keep_running.ahk"
#Include "%A_ScriptDir%\..\modules\01_startup.ahk"
#Include "%A_ScriptDir%\..\modules\02_patterns_and_paths.ahk"
#Include "%A_ScriptDir%\..\modules\03_config.ahk"
#Include "%A_ScriptDir%\..\modules\04_game_data.ahk"
#Include "%A_ScriptDir%\..\modules\05_field_defaults.ahk"
#Include "%A_ScriptDir%\..\modules\06_manual_planter_settings.ahk"
#Include "%A_ScriptDir%\..\modules\07_globals_and_status.ahk"
#Include "%A_ScriptDir%\..\modules\08_images_and_tray.ahk"
#Include "%A_ScriptDir%\..\modules\09_roblox_install.ahk"
#Include "%A_ScriptDir%\..\modules\roblox_settings.ahk"
#Include "%A_ScriptDir%\..\modules\10_gui.ahk"

; ---- everything below is functions only; 10_gui.ahk ends start-up ----
#Include "%A_ScriptDir%\..\modules\detection.ahk"
#Include "%A_ScriptDir%\..\modules\import_settings.ahk"
#Include "%A_ScriptDir%\..\modules\export_settings.ahk"
#Include "%A_ScriptDir%\..\modules\appearance.ahk"
#Include "%A_ScriptDir%\..\modules\gui_common.ahk"
#Include "%A_ScriptDir%\..\modules\gui_gather.ahk"
#Include "%A_ScriptDir%\..\modules\gui_collect_kill.ahk"
#Include "%A_ScriptDir%\..\modules\gui_boost.ahk"
#Include "%A_ScriptDir%\..\modules\gui_quests.ahk"
#Include "%A_ScriptDir%\..\modules\gui_trips.ahk"
#Include "%A_ScriptDir%\..\modules\gui_planters.ahk"
#Include "%A_ScriptDir%\..\modules\gui_status_discord.ahk"
#Include "%A_ScriptDir%\..\modules\gui_settings.ahk"
#Include "%A_ScriptDir%\..\modules\gui_misc_tools.ahk"
#Include "%A_ScriptDir%\..\modules\gui_credits_advanced.ahk"
#Include "%A_ScriptDir%\..\modules\main_loop.ahk"
#Include "%A_ScriptDir%\..\modules\feature_test.ahk"
#Include "%A_ScriptDir%\..\modules\reset_and_hive.ahk"
#Include "%A_ScriptDir%\..\modules\collect.ahk"
#Include "%A_ScriptDir%\..\modules\claim_times.ahk"
#Include "%A_ScriptDir%\..\modules\boost.ahk"
#Include "%A_ScriptDir%\..\modules\bugs_and_bosses.ahk"
#Include "%A_ScriptDir%\..\modules\gather_and_convert.ahk"
#Include "%A_ScriptDir%\..\modules\reconnect.ahk"
#Include "%A_ScriptDir%\..\modules\night_and_vicious_bee.ahk"
#Include "%A_ScriptDir%\..\modules\hotbar.ahk"
#Include "%A_ScriptDir%\..\modules\quest_log.ahk"
#Include "%A_ScriptDir%\..\modules\quests.ahk"
#Include "%A_ScriptDir%\..\modules\death_check.ahk"
#Include "%A_ScriptDir%\..\modules\walking.ahk"
#Include "%A_ScriptDir%\..\modules\travel.ahk"
#Include "%A_ScriptDir%\..\modules\trips.ahk"
#Include "%A_ScriptDir%\..\modules\queue.ahk"
#Include "%A_ScriptDir%\..\modules\beesmas_quests.ahk"
#Include "%A_ScriptDir%\..\modules\quest_steps.ahk"
#Include "%A_ScriptDir%\..\modules\quest_order.ahk"
#Include "%A_ScriptDir%\..\modules\quest_ask.ahk"
#Include "%A_ScriptDir%\..\modules\routes.ahk"
#Include "%A_ScriptDir%\..\modules\blooms.ahk"
#Include "%A_ScriptDir%\..\modules\vision.ahk"
#Include "%A_ScriptDir%\..\modules\planters.ahk"
#Include "%A_ScriptDir%\..\modules\controls.ahk"
