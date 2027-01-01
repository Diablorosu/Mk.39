dm_Night() {
	global CheckNight
	if (CheckNight != 1)
		return
	if (dm_NightInterrupt() && dm_confirmNight()) {
		if (dm_NightInterrupt() && dm_ClaimDue("NightMemoryMatch") && !dm_AmuletPrompt())
			dm_MemoryMatch("Night")
		ViciousBee.Hunt()
	}
	CheckNight := 0
}
dm_NightInterrupt() => CheckNight = 1 && !Sprouts.busy && (dm_ClaimDue("NightMemoryMatch") || ViciousBee.Wanted())
dm_confirmNight() {
	dm_Reset(0, 0, 0)
	dm_setStatus("Confirming", "Night")
	dm_GameFront(), dm_GamePlace()
	Send "{" RotUp " 10}{" ZoomOut " 7}"
	Sleep 200
	view := dm_Picture(windowX + 300, windowY + windowHeight // 2 + 50, windowWidth - 600, windowHeight // 2 - 50)
	night := ColorShare(view.bitmap, [0x17481F, 0x56646B, 0x5E6C75, 0x64757D]) >= 5
	Send "{" RotDown " 4}"
	dm_setStatus(night ? "Confirmed" : "Aborting", night ? "Night" : "Not night")
	return night
}
dm_OpenChat(text := "") {
	usual := A_KeyDelay
	SetKeyDelay 50
	Send "{" SC_Slash "}" text "`n"
	SetKeyDelay usual
}
