class FieldPlan {
	static parts := Map("Pattern", "pattern", "PatternSize", "size", "PatternReps", "width", "PatternShift", "shiftlock", "PatternInvertFB", "invertFB"
		, "PatternInvertLR", "invertLR", "UntilMins", "gathertime", "UntilPack", "percent", "ReturnType", "convert", "SprinklerLoc", "sprinkler"
		, "SprinklerDist", "distance", "RotateDirection", "camera", "RotateTimes", "turns", "DriftCheck", "drift")
	static Choose() {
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
		best := this.Best(field)
		for part, key in this.parts
			this.Put(part, best[key])
	}
	static TakeSlot(slot) {
		if !AdvancedGather
			return this.Take(FieldName%slot%)
		global FieldName := FieldName%slot%
		for part in this.parts
			this.Put(part, Field%part%%slot%)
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
