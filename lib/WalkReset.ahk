#Include "HiveView.ahk"
#Include "OwnHealth.ahk"
CannonSign() {
	sign := Gdip_CreateBitmapFromFile("dm_image_assets\own\cannon sign.png")
	dm_Text.Needles[sign] := 180
	return sign
}
dm_Reset() {
	dm_GamePlace(dm_Game())
	dm_SendEvent "{Click " windowX + 350 " " windowY + offsetY + 100 " 0}"
	Loop 3 {
		DetectHiddenWindows 1
		if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey")
			PostMessage 0x5554, 1, DateDiff(A_NowUTC, "19700101000000", "Seconds")
		DetectHiddenWindows 0
		dm_GameFront()
		SetKeyDelay 250 + KeyDelay
		dm_PressReset()
		SetKeyDelay 100 + KeyDelay
		died := 0
		Loop 80 {
			Sleep 100
			empty := OwnHealth.Empty()
			if (died && !empty || !died && A_Index > 25)
				break
			died := died || empty
		}
		Sleep 1000
		if HiveView.Face(4)
			return
	}
	WinSetTitle "no hive", A_ScriptHwnd
	Send "{F14 up}"
	Exit
}
