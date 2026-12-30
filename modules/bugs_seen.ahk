dm_bugDeathCheck() {
	global BugDeathCheckLockout
	static lives := Map("Strawberry", [["Ladybugs", "ladybug", 1]], "Mushroom", [["Ladybugs", "ladybug", 1]], "Clover", [["Ladybugs", "ladybug", 1]]
		, "Blue Flower", [["RhinoBeetles", "rhino", 1]], "Bamboo", [["RhinoBeetles", "rhino", 2]], "Spider", [["Spider", "spider", 1]]
		, "Pineapple", [["Mantis", "mantis", 1], ["RhinoBeetles", "rhino", 1]], "Pine Tree", [["Mantis", "mantis", 2], ["Werewolf", "werewolf", 1]]
		, "Pumpkin", [["Werewolf", "werewolf", 1]], "Cactus", [["Werewolf", "werewolf", 1]], "Rose", [["Scorpions", "scorpion", 1]])
	if (BugDeathCheckLockout && nowUnix() - BugDeathCheckLockout <= 20)
		return
	BugDeathCheckLockout := 0
	for field, kinds in lives {
		if !InStr(objective, field)
			continue
		view := (kinds.Length > 1) ? (dm_GamePlace(), dm_Picture(windowX + windowWidth // 2, windowY + windowHeight // 2, windowWidth - windowWidth // 2 + 1, windowHeight - windowHeight // 2 + 1)) : 0
		for kind in kinds
			if (dm_imgSearch(kind[2] ".png", 30, "lowright", , view)[1] = 0)
				BugDeathCheckLockout := nowUnix(), dm_KeepSetting("LastBugrun" kind[1], nowUnix()), dm_CountUp("BugKills", kind[3])
		return
	}
}
