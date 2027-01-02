#Include "%A_ScriptDir%\..\lib"
#Include "Drawing.ahk"
#Include "SeePicture.ahk"
#Include "Time.ahk"
#Include "ErrorHandling.ahk"
#Include "FileCheck.ahk"
#Include "Signals.ahk"
#Include "Startup.ahk"
#Include "Settings.ahk"
#Include "SettingNames.ahk"
#Include "SettingRules.ahk"
#Include "GameFacts.ahk"
#Include "GameWindow.ahk"
#Include "GamePlace.ahk"
#Include "RobloxInstall.ahk"
#Include "InputGuard.ahk"
#Include "dm_CloseWindow.ahk"
#Include "ImageCache.ahk"
#Include "ColorShare.ahk"
#Include "JsonText.ahk"
#Include "Shot.ahk"
#Include "Picture.ahk"
#Include "HiveView.ahk"
#Include "HiveSign.ahk"
#Include "OwnHealth.ahk"
#Include "HealthBars.ahk"
#Include "BuffBar.ahk"
#Include "FieldBoosts.ahk"
#Include "GrowthBar.ahk"
#Include "AmuletBox.ahk"
#Include "FeedBox.ahk"
#Include "StackTime.ahk"
#Include "BloomSearch.ahk"
#Include "TopTabs.ahk"
#Include "ItemList.ahk"
#Include "PrinterWindow.ahk"
#Include "BlenderSlots.ahk"
#Include "MemoryWishes.ahk"
#Include "MemoryBoard.ahk"
#Include "Trails.ahk"
#Include "Stride.ahk"
#Include "Legs.ahk"
#Include "Flight.ahk"
#Include "Machines.ahk"
#Include "Visits.ahk"
#Include "Sprouts.ahk"
#Include "PlanterPlan.ahk"
#Include "GroundLook.ahk"
#Include "FieldCheck.ahk"
#Include "FieldPlan.ahk"
#Include "GatherTrip.ahk"
#Include "WalkView.ahk"
#Include "Sprinklers.ahk"
#Include "Countdown.ahk"
#Include "BugRun.ahk"
#Include "Bosses.ahk"
#Include "ViciousBee.ahk"
#Include "QuestGivers.ahk"
#Include "ui_theme.ahk"
#Include "MainWindow.ahk"
#Include "GatherPage.ahk"
#Include "CollectPage.ahk"
#Include "BoostPage.ahk"
#Include "QuestsPage.ahk"
#Include "PlantersPage.ahk"
#Include "StatusPage.ahk"
#Include "SettingsPage.ahk"
#Include "ToolsPage.ahk"
#Include "AdvancedPage.ahk"
#Include "DebugReport.ahk"
#Warn VarUnset, Off
VersionID := "1.32.16"
RunWith32() {
	SplitPath A_AhkPath, , &folder
	if (A_PtrSize = 4)
		return
	if !FileExist(folder "\AutoHotkey32.exe")
		Startup.Stop("AutoHotkey32.exe is missing in " folder ". Open Diablo Macro.exe: it puts back what is missing.")
	given := ""
	for one in A_Args
		given .= ' "' one '"'
	Run '"' folder '\AutoHotkey32.exe" /restart "' A_ScriptFullPath '"' given
	ExitApp
}
RunWith32()
SplitPath A_ScriptDir, , &MacroFolder
Startup.Prepare(MacroFolder)
exe_path32 := A_AhkPath
exe_path64 := (A_Is64bitOS && FileExist("submacros\AutoHotkey64.exe")) ? A_WorkingDir "\submacros\AutoHotkey64.exe" : A_AhkPath
dm_CloseScripts(spare := 0) => Startup.CloseLeftovers(spare)
dm_CloseScripts((A_Args.Length > 1 && IsInteger(A_Args[2])) ? Integer(A_Args[2]) : 0), dm_CloseStrayWalks()
if !Signals.Window(Signals.guard)
	dm_RunHeartbeat()
