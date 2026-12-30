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
	Sleep 7000
	dm_SendInput "{" SC_1 "}"
	Sleep 700
	return dm_imgSearch("standing.png", 30, "lowright")[1] = 0
}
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
