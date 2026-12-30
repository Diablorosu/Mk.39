WatchStep := 0
OnExit(WalkOver)
F13::WalkOnce()
F16::StandStill()
WalkOnce() {
	Send "{F14 down}"
	Way()
	Send "{F14 up}"
}
dm_Walk(tiles, key, second := 0, usual := 0) {
	if (WatchStep && !second && (usual || tiles >= 60))
		return WatchStep(tiles, key, usual)
	Send "{" key " down}" (second ? "{" second " down}" : "")
	Walk(tiles)
	Send "{" key " up}" (second ? "{" second " up}" : "")
}
Hop() {
	Send "{" SC_Space " down}"
	HyperSleep(100)
	Send "{" SC_Space " up}"
}
StandStill() {
	static held := []
	if A_IsPaused {
		for key in held
			Send "{" key " down}"
		held := []
	} else {
		for key in [FwdKey, BackKey, LeftKey, RightKey, SC_E, "LButton", "RButton"]
			if GetKeyState(key)
				held.Push(key)
		for key in [FwdKey, BackKey, LeftKey, RightKey, SC_E, "LButton", "RButton"]
			Send "{" key " up}"
	}
	Pause -1
}
WalkOver(*) {
	for key in [FwdKey, BackKey, LeftKey, RightKey, SC_Space, SC_E, "F14"]
		Send "{" key " up}"
	try Gdip_Shutdown(pToken)
}
