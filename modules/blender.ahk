dm_Blender() {
	global BlenderEnd
	if !(BlenderSlots.Next() && BlenderCheck && nowUnix() > BlenderTime%LastBlenderRot% && !dm_Until("Rest", "Blender"))
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_Reset(), dm_VisitNote("Blender", A_Index), dm_gotoCollect("Blender")
		if (dm_imgSearch("e_button.png", 30, "high")[1] != 0) {
			if dm_OnCooldown()
				return dm_Until("Rest", "Blender", 900)
			continue
		}
		if dm_WrongSign()
			continue
		dm_PressE()
		Sleep 500
		if (BlenderWindow.State() = "open")
			BlenderWindow.Click(230, 130)
		if (BlenderWindow.State() = "busy") {
			if !BlenderEnd
				return (dm_Until("Rest", "Blender", 900), dm_setStatus("Confirmed", "Blender is already in use"), BlenderWindow.Close())
			BlenderEnd := 0, BlenderSlots.Save("BlenderEnd"), BlenderWindow.Click(-120, 120)
		} else if (BlenderWindow.State() = "done")
			BlenderWindow.Click(-120, 120)
		Sleep 800
		if BlenderSlots.Craft()
			return
		BlenderWindow.Close()
		if !BlenderCheck
			return
	}
	dm_setStatus("Failed", "Blender"), BlenderSlots.Times(BlenderRot)
}
