class GatherTrip {
	static Urgent(reason) => reason ~= "^(Disconnect|You Died!|Night|Inactive Honey)$"
	__New(quest) {
		this.quest := quest, this.reason := "", this.began := nowUnix(), this.limit := FieldUntilMins * 60
		this.noHoney := 0, this.honeySeen := this.began, this.planterSeen := 0
		this.questField := FieldName, this.looked := 0, this.changed := quest.there ? 2 : 0
		this.round := this.best := quest.from, this.still := this.began - ((fieldOverrideReason = "Quest") ? dm_QuestStuck() : 0)
		this.fresh := 0, this.minutes := FieldUntilMins, this.walks := GatherTrip.Walks(), this.Drifts()
	}
	static Walks() => MoveSpeedNum "|" NewWalk "|" HiveSlot "|" HiveBees "|" KeyDelay "|" MoveMethod "|" TokenAI "|" StarAI "|" AiPictures
	Drifts() {
		this.exact := FieldDriftCheck && FieldPattern != "Stationary", this.drift := FieldPattern != "Stationary" && SprinklerType = "Supreme"
	}
	Renew() { ; 1: the trip has to end for the new settings
		global QueueGatherEnd
		got := FieldPlan.Renew(1), walks := GatherTrip.Walks()
		if (got = 2)
			return 1
		if (!got && walks == this.walks)
			return 0
		this.walks := walks, this.fresh := 1, this.Drifts(), dm_PatternKeys(), dm_setShiftLock(FieldPatternShift)
		SetKeyDelay 100 + KeyDelay
		if (FieldUntilMins != this.minutes)
			this.minutes := FieldUntilMins, this.limit := FieldUntilMins * 60, QueueGatherEnd := this.began + this.limit
		dm_setStatus("Gathering", FieldName " - new settings")
		return 0
	}
	Seconds => nowUnix() - this.began
	Boosted => nowUnix() - GatherFieldBoostedStart
	Glitter => nowUnix() - LastGlitter
	Run() {
		round := beside := early := 0
		while this.Goes() {
			this.Mouse()
			if !DisableToolUse
				Click "Down"
			dm_gather(FieldPattern, ++round, FieldPatternSize, FieldPatternReps, dm_FacesCorner())
			looks := 0
			Loop {
				if (this.reason := this.Look(looks++))
					break
				if (this.fresh && SprinklerType ~= "^(Supreme|Diamond)$") ; these find the way back to their middle, the others finish the round
					this.again := 1, dm_endWalk()
				; the check after the round says for sure, so a round is ended early only a few times for nothing
				if (FieldName != "Stump" && beside < 4 && early < 4 && Ground.Leaving())
					this.again := 1, early++, dm_endWalk()
				if this.again {
					round := 0
					break
				}
				Sleep 50
			} until (!GetKeyState("F14") || looks >= 3600)
			Click "Up"
			if this.reason {
				if (!GatherTrip.Urgent(this.reason) && InStr(patterns[FieldPattern], ";@NoInterrupt"))
					KeyWait "F14", "T180 L"
				break
			}
			; the snail's shell in Stump looks like plain ground. Four times in a row is a mistake, such as a wall in view
			if (FieldName != "Stump" && beside < 4 && (back := dm_BackToField()) != 1) {
				if !back {
					this.reason := "Left Field"
					break
				}
				beside++, early := round := 0, this.again := 1
			} else if (beside < 4)
				beside := 0
			if (SprinklerType = "Supreme" || SprinklerType = "Diamond")
				Sprinklers.Return((this.exact || this.again) ? 0 : 4)
			if (FieldName != "Stump" && beside < 4 && FieldPattern != "Stationary" && (Sprinklers.missed || !(SprinklerType ~= "^(Supreme|Diamond)$")))
				dm_StepInward()
			if this.fresh
				dm_endWalk(), this.fresh := round := 0
		}
		dm_endWalk()
	}
	Mouse() {
		if FieldPatternShift
			return
		dm_GamePlace()
		MouseMove windowX + 350, windowY + dm_GameTop() + 100
	}
	Goes() {
		if (this.Seconds < this.limit)
			return 1
		if (PFieldBoosted && this.Boosted < 840)
			return 1
		if (PFieldBoostExtend && this.Boosted < 1800 && this.Glitter < 900)
			return 1
		if (PFieldGuidExtend && FieldGuidDetected && this.Seconds < (FieldUntilMins + PFieldGuidExtend) * 60 && this.Boosted > 900 && this.Glitter > 900)
			return 1
		if (PPopStarExtend && HasPopStar && PopStarActive)
			return 1
		limit := this.limit, round := this.round
		more := dm_StayLonger(&limit, FieldUntilMins * 60, this.began, this.quest.to, &round, this.drift || FieldPattern = "Stationary")
		this.limit := limit, this.round := round
		return more
	}
	Look(n) {
		this.again := 0
		if (Mod(n, 20) = 0) {
			if this.Renew()
				return "New Settings"
			this.KeepBoost()
		}
		if (Mod(n, 5) = 0) {
			if DisconnectCheck()
				return "Disconnect"
			if youDied
				return "You Died!"
			if dm_NightInterrupt()
				return "Night"
		}
		if (Mod(n, 100) = 1)
			dm_CloseWindow(!DisableToolUse, FieldPatternShift)
		if (Mod(n, 20) = 0 && (why := this.Bag() || this.Honey() || this.Ended()))
			return why
		if (A_TickCount - this.looked >= (this.changed ? 2000 : 5000)) {
			this.looked := A_TickCount
			if (why := this.QuestLook())
				return why
		}
		return (Mod(n, 20) = 0) ? this.Errands() : ""
	}
	KeepBoost() {
		if (fieldOverrideReason = "None" && this.Boosted > 525)
			this.UseGlitter()
		dm_autoFieldBoost(FieldName), dm_fieldBoostGlitter()
	}
	UseGlitter() {
		if !(PFieldBoosted && this.Boosted < 900 && this.Glitter > 900 && GlitterKey != "none")
			return
		Send "{" GlitterKey "}"
		dm_Used("LastGlitter")
	}
	Bag() {
		if (BackpackPercentFiltered < FieldUntilPack - 2)
			return ""
		rested := nowUnix() - LastMicroConverter
		full := BackpackPercentFiltered >= ((FieldUntilPack < 90) ? 98 : FieldUntilPack - 2)
		if (full && rested > 30 && MicroConverterKey != "none" && (!PFieldBoosted || GatherFieldBoosted)) {
			Send "{" MicroConverterKey "}"
			dm_Used("LastMicroConverter")
			return ""
		}
		if (rested <= 10)
			return ""
		if (this.Boosted > 600 && fieldOverrideReason ~= "^(None|Boost)$")
			this.UseGlitter()
		return "Backpack exceeds " FieldUntilPack " percent"
	}
	Honey() {
		global GameFrozenCounter
		if (BackpackPercentFiltered >= FieldUntilPack)
			return ""
		if (dm_activeHoney() != 0) {
			this.noHoney := 0, this.honeySeen := nowUnix()
			return ""
		}
		if (++this.noHoney <= 30 || nowUnix() - this.honeySeen < 60)
			return ""
		GameFrozenCounter++
		return "Inactive Honey"
	}
	Ended() {
		global PMondoGuidComplete
		if (fieldOverrideReason = "Boost" && this.Boosted > 900 && this.Glitter > 900)
			return "Boost Over"
		if !dm_MondoInterrupt()
			return ""
		PMondoGuidComplete := 0
		return "Mondo"
	}
	QuestLook() {
		if !(fieldOverrideReason = "Quest" && RotateQuest && %RotateQuest%QuestCheck = 1)
			return ""
		dm_%RotateQuest%QuestProg()
		if (FieldPatternShift)
			dm_setShiftLock(1)
		if ((filled := dm_QuestFill()) >= 0) {
			this.quest.to := filled
			if (this.best < 0 || dm_QuestGained(this.best, filled))
				this.still := nowUnix()
			else if (QuestStuckMins && QuestGatherFieldSlot = this.quest.slot && nowUnix() - this.still >= QuestStuckMins * 60)
				return "No Quest Progress"
			this.best := filled
		}
		if (this.questField = QuestGatherField && !%RotateQuest%QuestComplete) {
			this.changed := 0
			return ""
		}
		if (++this.changed = 1 || this.quest.there)
			dm_SaveQuestLog(RotateQuest)
		return (this.changed >= 3) ? "Next Quest Step" : ""
	}
	Errands() {
		if (BloomMode != "Never" && dm_BloomHunt()) {
			this.noHoney := 0, this.again := 1
			return ""
		}
		if dm_GatherBoostInterrupt()
			return ""
		if (fieldOverrideReason = "Manual Planter" && PlanterMode = 1 && MPlanterGatherA) {
			if (nowUnix() - this.planterSeen > 120)
				dm_PlanterTimeUpdate(FieldName, 0), this.planterSeen := nowUnix()
			if FieldPlan.PlanterRipe()
				return "Planter Harvest"
		}
		spent := this.Seconds
		if (spent < Min(300, this.limit // 2) || (spent < this.limit && spent > this.limit - 150))
			return ""
		return dm_BugrunInterrupt() ? "Kill Bugs" : dm_BeesmasInterrupt() ? "Beesmas Machine" : dm_MemoryMatchInterrupt() ? "Memory Match" : ""
	}
}
