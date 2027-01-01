class FieldPlan {
	static parts := Map("Pattern", "pattern", "PatternSize", "size", "PatternReps", "width", "PatternShift", "shiftlock", "PatternInvertFB", "invertFB"
		, "PatternInvertLR", "invertLR", "UntilMins", "gathertime", "UntilPack", "percent", "ReturnType", "convert", "SprinklerLoc", "sprinkler"
		, "SprinklerDist", "distance", "RotateDirection", "camera", "RotateTimes", "turns", "DriftCheck", "drift")
	static Choose() {
		if Sprouts.field {
			this.Take(Sprouts.field), this.Put("UntilMins", 10)
			return "Sprout"
		}
		if (BoostChaserCheck && (field := this.Boosted())) {
			this.Take(field)
			if (nowUnix() - GatherFieldBoostedStart > 900 && nowUnix() - LastGlitter > 900)
				global GatherFieldBoostedStart := nowUnix()
			return "Boost"
		}
		if (dm_QuestReady() && dm_QuestTurn()) {
			if (QuestGatherField = FieldName1)
				this.TakeSlot(1)
			else
				this.Take(QuestGatherField), this.Put("UntilMins", QuestGatherMins)
			this.Put("ReturnType", QuestGatherReturnBy)
			return "Quest"
		}
		if (PlanterMode = 1 && MPlanterGatherA && (slot := this.NextPlanter())) {
			global LastPlanterGatherSlot := slot
			IniWrite slot, "settings\dm_config.ini", "Planters", "LastPlanterGatherSlot"
			this.Take(PlanterField%slot%)
			return "Manual Planter"
		}
		if (PlanterMode = 2 && gotoPlanterField)
			for slot in [3, 2, 1]
				if FieldDefault.Has(PlanterField%slot%) {
					this.Take(PlanterField%slot%)
					return "Planter"
				}
		if (FieldName%CurrentFieldNum% = "None")
			dm_currentFieldDown()
		this.TakeSlot(CurrentFieldNum)
		return "None"
	}
	static Best(field) => (AdvancedGather ? FieldDefault : StandardFieldDefault)[field]
	static Put(part, value) {
		global FieldPattern, FieldPatternSize, FieldPatternReps, FieldPatternShift, FieldPatternInvertFB, FieldPatternInvertLR, FieldUntilMins, FieldUntilPack
			, FieldReturnType, FieldSprinklerLoc, FieldSprinklerDist, FieldRotateDirection, FieldRotateTimes, FieldDriftCheck
		Field%part% := value
	}
	static Take(field) {
		global FieldName := field
		this.slot := 0
		best := this.Best(field)
		for part, key in this.parts
			this.Put(part, best[key])
	}
	static TakeSlot(slot) {
		if !AdvancedGather
			return (this.Take(FieldName%slot%), this.slot := slot)
		global FieldName := FieldName%slot%
		this.slot := slot
		for part in this.parts
			this.Put(part, Field%part%%slot%)
	}
	; settings changed on the way (in a pause, or from Discord): what this trip can take over it takes at once, for the rest it ends
	static slot := 0, plan := Map(), order := ""
	static Begin() => (this.plan := this.Wanted(), this.order := this.Ranking())
	static Ranking() => QuestPriorityCheck ? QuestOrder : ""
	static Wanted() {
		slot := this.slot, own := slot && AdvancedGather, best := this.Best(FieldName), now := Map()
		for part, key in this.parts
			now[part] := own ? Field%part%%slot% : best[key]
		if (fieldOverrideReason = "Sprout")
			now["UntilMins"] := 10
		if (fieldOverrideReason = "Quest") {
			if !slot
				now["UntilMins"] := QuestGatherMins
			now["ReturnType"] := QuestGatherReturnBy
		}
		return now
	}
	static Dropped() {
		switch fieldOverrideReason {
			case "None": return this.slot != CurrentFieldNum || FieldName%CurrentFieldNum% != FieldName
			case "Sprout": return !SproutCheck
			case "Boost": return !BoostChaserCheck
			case "Quest": return this.order != this.Ranking() || RotateQuest && !((RotateQuest = "Beesmas" || RotateQuest = "Log") ? dm_LogOn(dm_QuestNow()) : %RotateQuest%QuestCheck)
			case "Manual Planter": return !(PlanterMode = 1 && MPlanterGatherA)
			case "Planter": return !(PlanterMode = 2 && gotoPlanterField)
		}
		return 0
	}
	static Renew(standing := 0) { ; 0: nothing new, 1: taken over, 2: this needs a new trip
		if this.Dropped()
			return 2
		now := this.Wanted(), changed := []
		for part, value in now
			if (value != this.plan[part])
				changed.Push(part)
		if standing
			for part in changed
				if (part ~= "^(Sprinkler|Rotate)")
					return 2
		for part in changed
			this.Put(part, now[part])
		this.plan := now
		return changed.Length > 0
	}
	static Boosted() {
		for colour in ["blue", "mountain", "red", "none"]
			for field, booster in FieldBoosters()
				if (booster[1] = colour) {
					name := StrTitle(field), ticked := (name = "Mountain Top") ? 1 : %StrReplace(name, " ")%BoosterCheck
					if (ticked && dm_fieldBoostCheck(name))
						return name
				}
		return ""
	}
	static PlanterOpen(slot) => MPlanterGather%slot% && !MPlanterHold%slot% && PlanterField%slot% != "None"
	static NextPlanter() {
		last := (LastPlanterGatherSlot ~= "^[123]$") ? LastPlanterGatherSlot : 3
		Loop 3
			if this.PlanterOpen(slot := Mod(last + A_Index - 1, 3) + 1)
				return slot
		return 0
	}
	static PlanterRipe() {
		Loop 3
			if (this.PlanterOpen(A_Index) && nowUnix() >= PlanterHarvestTime%A_Index%)
				return 1
		return 0
	}
	static Code() {
		code := 'FieldName := "' FieldName '"`n'
		for part in this.parts {
			value := Field%part%
			code .= 'Field' part ' := ' (IsNumber(value) ? value : '"' value '"') '`n'
		}
		return code
	}
}
