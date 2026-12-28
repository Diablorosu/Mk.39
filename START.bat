@echo off
cd /d "%~dp0"
if not exist "submacros\AutoHotkey32.exe" (
	echo AutoHotkey32.exe is missing from the submacros folder. Open Diablo Macro.exe: it puts the file back.
	pause
	exit /b 1
)
rem optional third argument: seconds to wait before starting (used by the Auto-Start Manager)
if not "%~3"=="" timeout /t %~3 >nul
start "" "%~dp0submacros\AutoHotkey32.exe" "%~dp0submacros\diablo_macro.ahk" %*
