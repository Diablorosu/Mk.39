class Hotbar {
	static slots := []
	static own := Map("Microconverter", "MicroConverterKey", "Whirligig", "WhirligigKey", "Enzymes", "EnzymesKey", "Glitter", "GlitterKey")
	static Load() {
		global MicroConverterKey, WhirligigKey, EnzymesKey, GlitterKey
		for , variable in this.own
			%variable% := "None"
		this.slots := []
		for when in ["Always", "Attacking", "Gathering", "At Hive", "GatherStart", "Snowflake"]
			Loop 6
				if (HotbarWhile%A_Index + 1% = when)
					this.slots.Push({slot: A_Index + 1, when: when, wait: HotbarTime%A_Index + 1%, last: LastHotkey%A_Index + 1%})
		Loop 6 {
			slot := 8 - A_Index, use := HotbarWhile%slot%
			if this.own.Has(use)
				variable := this.own[use], %variable% := this.Key(slot)
		}
	}
	static Key(slot) => "sc00" slot + 1
	static Press() {
		for one in this.slots {
			if (nowUnix() - one.last <= one.wait || !this.Now(one))
				continue
			Send "{" this.Key(one.slot) "}"
			one.last := nowUnix(), dm_KeepSetting("LastHotkey" one.slot, one.last)
			if (one.when = "GatherStart" && one.wait <= 10)
				one.last += 10
			return
		}
	}
	static Now(one) {
		field := state = "Gathering" && (fieldOverrideReason = "None" || fieldOverrideReason = "Boost" || (fieldOverrideReason = "Quest" && QuestBoostCheck = 1))
		switch one.when {
			case "Always": return 1
			case "Attacking": return state = "Attacking"
			case "Gathering": return field
			case "GatherStart": return field && nowUnix() - GatherStartTime < 10
			case "At Hive": return state = "Converting"
			case "Snowflake": return beesmasActive && this.FewSnowflakes(HotbarMax%one.slot%)
		}
		return 0
	}
	static FewSnowflakes(most) {
		if (!dm_GamePlace() || !windowWidth)
			return 0
		if (!dm_FindHud() || dm_imgSearch("e_button.png", 30, "buff")[1] = 0)
			return 0
		if !GamePictures.Known("buffs\snowflake")
			return A_Sec < 5 && Mod(A_Min, 5) = 0
		return dm_Buff("snowflake") < most
	}
}
dm_Buff(name) {
	static row := 0
	dm_GamePlace(), top := dm_GameTop()
	if (windowWidth < 300)
		return 0
	if (!row || row.width != windowWidth)
		row := Shot(windowWidth, 160)
	return BuffBar.Read(row.Take(windowX, windowY), top + 2).Get(name, 0)
}
dm_hotbar(*) => Hotbar.Press()
