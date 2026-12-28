; The part that every walk has in common. A walk is a small program of its own, so that the macro can look around while the character moves.
; modules\walking.ahk writes it: the settings, then this file, then Way(), which holds the steps.
;	F14 is held down for as long as the way is being walked. The macro waits for it to go down and up again
;	F13 (sent by the macro) walks the same way once more
;	F16 (sent by any script) lets go of all keys and stands still, and the next F16 goes on from there

WatchStep := 0 ; a function that walks long steps instead, see WalkWatch.ahk
OnExit(WalkOver)

F13::WalkOnce()
F16::StandStill()

WalkOnce() {
	Send "{F14 down}"
	Way()
	Send "{F14 up}"
}

; holds one key or two for a number of tiles. usual: how far this step gets when nothing is in the way, for steps that end at a wall
dm_Walk(tiles, key, second := 0, usual := 0) {
	if (WatchStep && !second && (usual || tiles >= 60))
		return WatchStep(tiles, key, usual)
	Send "{" key " down}" (second ? "{" second " down}" : "")
	Walk(tiles)
	Send "{" key " up}" (second ? "{" second " up}" : "")
}

; a hop: the space bar, pressed long enough for the game to see it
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
	Pause -1 ; this pauses the walk under this hotkey, or lets it go on
}

WalkOver(*) {
	for key in [FwdKey, BackKey, LeftKey, RightKey, SC_Space, SC_E, "F14"]
		Send "{" key " up}"
	try Gdip_Shutdown(pToken)
}
