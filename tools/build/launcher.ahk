#Requires AutoHotkey v2.0
#SingleInstance Ignore
#NoTrayIcon
build := "@BUILD@", dir := A_ScriptDir "\app", exe := dir "\submacros\AutoHotkey32.exe", main := dir "\submacros\diablo_macro.ahk"
shipped := Map(), shipped.CaseSense := false
try installed := Trim(FileRead(dir "\build.txt"), " `t`r`n")
catch
installed := ""
fresh := installed != build
DetectHiddenWindows 1
if (A_Args.Length && A_Args[1] = "1" && WinExist(main " ahk_class AutoHotkey") && !WinExist("backgroundDiablo.ahk ahk_class AutoHotkey"))
ExitApp 2
if (fresh && WinExist(main " ahk_class AutoHotkey")) {
WinClose
WinWaitClose(, , 15)
Sleep 1500
}
try {
Unpack()
if fresh {
Tidy()
try FileDelete(dir "\build.txt")
FileAppend(build, dir "\build.txt")
}
} catch as e {
MsgBox "The macro could not be unpacked to:`n" dir "`n`nClose Mk.39 Macro if it is running, and check that this folder can be written to and that your antivirus has not blocked a file.`n`n" e.Message, "Mk.39 Macro", "Iconx T60"
ExitApp 1
}
params := ""
for a in A_Args
params .= ' "' a '"'
try Run('"' exe '" "' main '"' params, dir)
catch as e {
MsgBox "The macro could not be started. Your antivirus may have removed this file:`n" exe "`n`n" e.Message, "Mk.39 Macro", "Iconx T60"
ExitApp 1
}
ExitApp
Put(name, size, install) {
file := dir "\" name, shipped[name] := 1
if (!fresh && FileExist(file))
return
SplitPath file, , &folder
DirCreate folder
try install()
catch
if (!FileExist(file) || FileGetSize(file) != size)
throw Error("This file is in use: " file)
}
Tidy() {
for folder in ["dm_image_assets", "lib", "modules", "submacros"]
Loop Files dir "\" folder "\*", "R"
if !shipped.Has(SubStr(A_LoopFileFullPath, StrLen(dir) + 2))
try FileDelete(A_LoopFileFullPath)
Loop 3
for folder in ["dm_image_assets", "lib", "modules", "submacros"]
Loop Files dir "\" folder "\*", "DR"
try DirDelete(A_LoopFileFullPath)
try FileDelete(dir "\LICENSE.md")
for name in StrSplit("gtb-blue gtb-mountain gtb-red gtc-antpass gtc-antpass-challenge gtc-blender gtc-blueberrydis gtc-blueberrydis-strawberrydis gtc-bluecannon gtc-candles gtc-challenge-fight gtc-challenge-passshop gtc-clock gtc-clock-blueberrydis gtc-clock-stockings gtc-coconutdis gtc-commando gtc-crabledge gtc-extrememm gtc-feast gtc-gingerbread gtc-gluedis gtc-gummybeacon gtc-honeydis gtc-honeydis-antpass gtc-honeylb gtc-honeystorm gtc-lidart gtc-megamm gtc-nightmm gtc-normalmm gtc-passshop-challenge gtc-rbpdelevel gtc-redportal gtc-robopass gtc-royaljellydis gtc-samovar gtc-snowmachine gtc-snowmachine-honeystorm gtc-stickerPrinter gtc-stickerstack gtc-stockings gtc-strawberrydis gtc-treatdis gtc-treatdis-normalmm gtc-tunnelbear gtc-WindShrine gtc-wintermm gtc-wreath gtc-yellowcannon gtf-bamboo gtf-blueflower gtf-cactus gtf-clover gtf-coconut gtf-dandelion gtf-mountaintop gtf-mushroom gtf-pepper gtf-pineapple gtf-pinetree gtf-pumpkin gtf-rose gtf-spider gtf-strawberry gtf-stump gtf-sunflower gtp-bamboo gtp-blueflower gtp-cactus gtp-clover gtp-coconut gtp-dandelion gtp-mountaintop gtp-mushroom gtp-pepper gtp-pineapple gtp-pinetree gtp-pumpkin gtp-rose gtp-spider gtp-strawberry gtp-stump gtp-sunflower gtq-bee gtq-black gtq-brown gtq-bucko gtq-dapper gtq-honey gtq-mother gtq-onett gtq-panda gtq-polar gtq-riley gtq-robo gtq-science gtq-spirit own-measure wf-bamboo wf-blueflower wf-cactus wf-clover wf-coconut wf-dandelion wf-mountaintop wf-mushroom wf-pepper wf-pineapple wf-pinetree wf-pumpkin wf-rose wf-spider wf-strawberry wf-stump wf-sunflower x-extrememm x-fwd x-right", " ")
try FileDelete(dir "\paths\" name ".ahk")
for name in StrSplit("Auryn CornerXSnake Diamonds e_lol Fork Kettle Lines Slimline Snake Squares Stationary SuperCat XSnake", " ")
try FileDelete(dir "\patterns\" name ".ahk")
try DirDelete(dir "\patterns")
}
