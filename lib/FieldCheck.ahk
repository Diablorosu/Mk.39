; Did the way end in the field? The game itself knows: "You must be standing in a field to build a Sprinkler" stands at the bottom right
; when the sprinkler key is pressed anywhere else.

; right after placing the sprinklers. 1: the character isn't in a field
dm_OutsideField() {
	global SprinklerType, SC_1
	if (SprinklerType = "None")
		return 0
	Loop 4 {
		if (outside := dm_imgSearch("standing.png", 30, "lowright")[1] = 0)
			break
		Sleep 250
	}
	if (!outside || SprinklerType = "Supreme" || SprinklerType = "Basic")
		return outside
	; the ones that are placed in a jump bring the same line when the jump was too high: once more from the ground, when the line is gone
	Sleep 7000
	dm_SendInput "{" SC_1 "}"
	Sleep 700
	return dm_imgSearch("standing.png", 30, "lowright")[1] = 0
}

; the way went wrong, for example off a ramp: back to the hive and there once more. 1: the character is in the field now
dm_FieldAgain(field, loc, dist) {
	dm_setStatus("Failed", "Not in " field ", going there again")
	dm_Reset()
	dm_setStatus("Traveling", field)
	dm_gotoField(field)
	dm_setSprinkler(field, loc, dist)
	if !dm_OutsideField()
		return 1
	dm_setStatus("Failed", "Not in " field " after two tries")
	return 0
}
