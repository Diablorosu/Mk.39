class QuestGivers {
	static About := Map("Polar", {quests: "Polar Bear", bugs: "Quest", shown: "Polar", kinds: ["Ladybugs", "RhinoBeetles", "Spider", "Mantis", "Scorpions", "Werewolf"]}
		, "Riley", {quests: "Riley Bee", bugs: "Riley", shown: "Riley", boost: "RedBoost", kinds: ["Ladybugs", "Scorpions", "All"]}
		, "Bucko", {quests: "Bucko Bee", bugs: "Bucko", shown: "Bucko", boost: "BlueBoost", kinds: ["RhinoBeetles", "Mantis"]}
		, "Black", {quests: "Black Bear", shown: "Black Bear", rest: 3600}
		, "Brown", {shown: "Brown Bear", rest: 3600})
	static Fields := Map("dandelion", ["Dandelion", "Dand"], "sunflower", ["Sunflower", "Sunf"], "mushroom", ["Mushroom", "Mush"], "blueflower", ["Blue Flower", "Bluf"]
		, "clover", ["Clover", "Clove"], "strawberry", ["Strawberry", "Straw"], "spider", ["Spider", "Spide"], "bamboo", ["Bamboo", "Bamb"], "pineapple", ["Pineapple", "Pinap"]
		, "stump", ["Stump", "Stump"], "cactus", ["Cactus", "Cact"], "pumpkin", ["Pumpkin", "Pump"], "pinetree", ["Pine Tree", "Pine"], "rose", ["Rose", "Rose"]
		, "mountaintop", ["Mountain Top", "Mount"], "pepper", ["Pepper", "Pepp"], "coconut", ["Coconut", "Coco"]
		, "redpollen", ["red", "Red"], "bluepollen", ["blue", "Blue"], "whitepollen", ["white", "White"])
	static FieldFor(where) {
		static best := Map("red", [[35, "Pepper"], [15, "Rose"], [5, "Strawberry"], [0, "Mushroom"]]
			, "blue", [[15, "Pine Tree"], [5, "Bamboo"], [0, "Blue Flower"]], "white", [[10, "Pineapple"], [5, "Spider"], [0, "Sunflower"]])
		if best.Has(colour := StrLower(where))
			for choice in best[colour]
				if (HiveBees >= choice[1])
					return choice[2]
		return where
	}
	static BugReady(kind) => BugRun.Bugs.Has(kind) && BugRun.Ready(kind)
	static Doing(giver) {
		some := []
		if this.About[giver].HasOwnProp("kinds")
			for kind in this.About[giver].kinds
				if %(this.About[giver].bugs kind)%
					some.Push(kind)
		return some
	}
	static Read(giver, fresh := 0) {
		global
		local about := this.About[giver], quest, steps, known, step, kind, name, text, title, left := 0, waiting := 0, anyField := 0, gatherColour := 0
		QuestGatherField := "None", QuestGatherFieldSlot := 0
		if about.HasOwnProp("boost")
			QuestAnt := 0, QuestFeed := "None", Quest%about.boost% := 0
		if about.HasOwnProp("kinds")
			for kind in about.kinds
				%(about.bugs kind)% := 0
		known := about.HasOwnProp("quests") ? QuestTasks(about.quests) : ""
		quest := dm_LogQuest(giver, known, !fresh)
		; complete: 1 ready to hand in, 2 no quest or nothing to do for it now
		%giver%QuestComplete := (quest = "") ? 0 : 2
		if !IsObject(quest)
			return 0
		steps := known ? this.KnownSteps(known[quest.name]) : this.ReadSteps(quest)
		title := %giver%Quest := known ? quest.name : this.NameOf(steps), text := title
		for step in steps {
			local colour := dm_LogColor(quest, step.slot), open := colour = 0xF46C55 || colour = 0x6EFF60
			text .= "|" step.action " " (step.where = "None" ? "Any" : step.where = "" ? "Unknown" : step.where) ": " (open ? "Incomplete" : colour = 0x96C3DE ? "Unknown" : "Complete")
			if !open
				continue
			left++
			switch step.action, 0 {
				case "kill": %(about.bugs step.where)% := 1
				case "feed": QuestFeed := step.where
				case "get":
					if (step.where = "ant")
						QuestAnt := 1
					else
						Quest%step.where% := 1
				default:
					local field := this.FieldFor(step.where)
					if (field = "any" || field = "None")
						anyField := 1
					else if (field != "" && (QuestGatherField = "None" || (gatherColour && field = step.where)))
						QuestGatherField := field, QuestGatherFieldSlot := step.slot, gatherColour := !known && field != step.where
			}
		}
		IniWrite text, "settings\dm_config.ini", "Quests", giver "QuestProgress"
		%giver%QuestProgress := text, Desk.Show(giver "QuestProgress")
		if !left {
			if (dm_BeesmasReady(quest) && quest.steps.Length >= steps.Length)
				%giver%QuestComplete := 1
			return quest
		}
		%giver%QuestComplete := 0
		if about.HasOwnProp("boost") {
			for kind in this.Doing(giver)
				waiting := waiting || (BugRun.Bugs.Has(kind) && !this.BugReady(kind))
			if !(QuestGatherField != "None" || (QuestAnt && nowUnix() - LastAntPass < 7200) || waiting)
				%giver%QuestComplete := 2
		}
		return quest
	}
	static KnownSteps(list) {
		steps := []
		for step in list
			steps.Push({slot: step.line, action: step.kind, where: step.what})
		return steps
	}
	static ReadSteps(quest) {
		steps := []
		for i, step in quest.steps {
			word := dm_ObjectiveIn(step.text, this.Fields)
			steps.Push({slot: i, action: "Collect", where: word = "" ? "" : this.Fields[word][1], short: word = "" ? "Unknown" : this.Fields[word][2]})
		}
		return steps
	}
	static NameOf(steps) {
		name := steps.Length = 1 ? "Solo" : ""
		for step in steps
			name .= (name = "" ? "" : "-") step.short
		return name
	}
	static Rested(giver) => !(giver ~= "^(Black|Brown)$" && %giver%QuestCheck && nowUnix() - Last%giver%Quest <= 3600)
	; only with a quest that is ready to hand in; the same visit gets the next one
	static Visit(giver, quest) {
		global
		local key := dm_HandInKey(quest)
		if (dm_Until("HandIn", key) || !this.Rested(giver))
			return quest
		dm_updateAction("Quest"), dm_VisitGiver(giver), quest := this.Read(giver, 1)
		if (%giver%QuestComplete = 1 && dm_HandInKey(quest) = key)
			dm_Until("HandIn", key, 3600)
		else if (quest || %giver%QuestComplete = 2) {
			dm_CountQuest()
			if this.About[giver].HasOwnProp("rest")
				IniWrite Last%giver%Quest := nowUnix(), "settings\dm_config.ini", "Quests", "Last" giver "Quest"
			if quest
				dm_setStatus("Starting", this.About[giver].shown " Quest: " %giver%Quest)
		}
		return quest
	}
	static Turn(giver) {
		global
		local about := this.About[giver], kind, busy := 0, went, quest
		if !%giver%QuestCheck
			return
		dm_setShiftLock(0), RotateQuest := giver, quest := this.Read(giver)
		if (%giver%QuestComplete = 1)
			quest := this.Visit(giver, quest)
		if (!quest || %giver%QuestComplete = 1 || about.HasOwnProp("rest"))
			return
		went := Outings
		if (about.HasOwnProp("boost") && QuestFeed != "None")
			dm_updateAction("Quest"), Outings += dm_Feed(QuestFeed), busy := 1
		if (about.HasOwnProp("boost") && QuestAnt)
			dm_Collect(), busy := 1
		if (about.HasOwnProp("boost") && Quest%about.boost%)
			dm_ToAnyBooster(), busy := 1
		for kind in this.Doing(giver)
			if this.BugReady(kind) {
				dm_Bugrun(), dm_QuestHome(), busy := 1
				break
			}
		if (!busy || Outings = went || dm_NightInterrupt())
			return
		dm_LogRenew([quest]), quest := this.Read(giver)
		if (%giver%QuestComplete = 1)
			this.Visit(giver, quest)
	}
}
