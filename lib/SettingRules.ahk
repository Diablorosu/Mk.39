; Which settings can be changed from outside, for example from Discord, and to what.
#Include "%A_LineFile%\..\Settings.ahk"

class SettingRules {
	static fields := "Bamboo|Blue Flower|Cactus|Clover|Coconut|Dandelion|Mountain Top|Mushroom|Pepper|Pine Tree|Pineapple|Pumpkin|Rose|Spider|Strawberry|Stump|Sunflower"
	static planters := "PaperPlanter|TicketPlanter|PlasticPlanter|CandyPlanter|BlueClayPlanter|RedClayPlanter|TackyPlanter|PesticidePlanter|HeatTreatedPlanter|HydroponicPlanter|PetalPlanter|PlanterOfPlenty"
	static mixes := "BlueExtract|RedExtract|Enzymes|Oil|Glue|TropicalDrink|Gumdrops|MoonCharms|Glitter|StarJelly|PurplePotion|SoftWax|HardWax|SwirledWax|CausticWax|FieldDice|SmoothDice|LoadedDice|Turpentine"
	; the key to the bot, where it listens and who may use it: only in the macro's own window
	static own := "i)^(bottoken|webhook|NightAnnouncementWebhook|discordMode|discordCheck|MainChannelCheck|MainChannelID|discordUIDCommands)$"
	; these spend items or tickets
	static spending := "i)^(ShrineCheck|BlenderCheck|StickerStack(Check|Hive|Cub|Voucher)|StickerPrinterCheck|AntPassBuyCheck|HoneystormCheck|PlanterGlitter[1-3])$"

	; {part, name, value (the one it has when nothing was changed)}, or 0 when there is no such setting
	static Find(name) {
		static parts := SettingFile.Defaults(SettingDefaults())
		for part, values in parts
			if values.Has(name)
				for right, value in values
					if (right = name)
						return {part: part, name: right, value: value}
		return 0
	}
	; the names that can be changed: Map of part -> list of names
	static All() {
		all := Map()
		for part, values in SettingFile.Defaults(SettingDefaults())
			for name in values
				if (this.Allowed(name) != "") {
					if !all.Has(part)
						all[part] := []
					all[part].Push(name)
				}
		return all
	}

	; what a setting may be: [least, most], or the words with | between them, or a pattern that begins with ^. "" when it isn't for changing from outside
	static Allowed(name) {
		if (name ~= this.own || !(found := this.Find(name)))
			return ""
		for rule in this.Rules()
			if (name ~= "i)^(" rule[1] ")$")
				return (rule[2] is Func) ? rule[2]() : rule[2]
		if (found.name ~= "(Check|Loot|SS)\d?$" && (found.value = 0 || found.value = 1))
			return "0|1"
		return ""
	}
	static Rules() {
		static on := "0|1", time := [0, 9999999999], link := "^(https?://)?(www\.|web\.)?roblox\.com/(games/1537690962/?[^/?\s]*\?privateServerLinkCode=\w{32}(&\S*)?|share\?code=\w{32}&type=Server\S*)$|^$"
		static rules := [
			; gathering
			["FieldName1", () => this.fields], ["FieldName[23]", () => "None|" this.fields], ["FieldPattern[1-3]", () => this.Patterns()], ["FieldPatternSize[1-3]", "XS|S|M|L|XL"],
			["FieldPatternReps[1-3]", [1, 9]], ["FieldPattern(Shift|InvertFB|InvertLR)[1-3]|FieldDriftCheck[1-3]", on], ["FieldUntilMins[1-3]", [0, 9999]],
			["FieldUntilPack[1-3]", "5|10|15|20|25|30|35|40|45|50|55|60|65|70|75|80|85|90|95|100"], ["FieldReturnType[1-3]|QuestGatherReturnBy", "Walk|Reset|Auto"],
			["FieldSprinklerLoc[1-3]", "Center|Upper Left|Upper|Upper Right|Right|Lower Right|Lower|Lower Left|Left"], ["FieldSprinklerDist[1-3]", [1, 10]],
			["FieldRotateDirection[1-3]", "None|Left|Right"], ["FieldRotateTimes[1-3]", [1, 4]],
			; trips
			["TokenAI", "With path|Without path|Compare|Off"], ["PetalAI|SpikeAI|StarAI|AiPictures|JoinTrips|StraightOn|StayCheck|BlockedCheck", on], ["BloomMode", "Petal quests|Always|Never"],
			["QuestShare", "Always|Every 2nd|Not petals"], ["QuestStuckMins", [0, 60]], ["StayPack", [1, 95]], ["ClaimMethod", "Detect|To Slot"],
			; boosts
			["FieldBooster[1-3]", "None|Blue|Red|Mountain"], ["FieldBoosterMins", "0|5|10|15|20|30"], ["HotbarTime[2-7]", [0, 99999]], ["HotbarMax[2-7]", [0, 999]],
			["HotbarWhile[2-7]", "Never|Always|At Hive|Gathering|Attacking|Microconverter|Whirligig|Enzymes|GatherStart|Snowflake|Glitter"], ["StickerStackItem", "Tickets|Sticker|Sticker+Tickets"],
			["StickerStackTimer", [900, 86400]], ["StickerStack(Hive|Cub|Voucher|Mode)", on],
			; planters
			["PlanterName[1-3]", () => this.planters], ["PlanterField[1-3]", () => "None|" this.fields], ["PlanterNectar[1-3]", "None|Comforting|Refreshing|Satisfying|Motivating|Invigorating"],
			["PlanterHarvestFull[1-3]", "Full|Timed"], ["PlanterMode", [0, 2]], ["MaxAllowedPlanters", [0, 3]], ["PlanterManualCycle[1-3]", [0, 9]], ["PlanterEstPercent[1-3]", [0, 999]],
			["HarvestInterval", [0, 99]], ["PlanterGlitterC?[1-3]|PlanterHarvestNow[1-3]|M(PlanterGather|PuffMode)[A1-3]|MPlanter(Hold|Smoking)[1-3]|MConvertFullBagHarvest|HarvestFullGrown|AutomaticHarvestInterval|GotoPlanterField|GatherFieldSipping|GatherPlanterLoot|ConvertFullBagHarvest", on],
			; blender and shrine
			["BlenderItem[1-3]", () => "None|SuperSmoothie|" this.mixes], ["ShrineItem[12]", () => "None|Strawberries|Sunflowers|Pineapples|Blueberries|AntPass|CloudVial|" this.mixes],
			["(Blender|Shrine)Index[1-3]", "^(Infinite|\d{1,3})$"], ["(Blender|Shrine)Amount[1-3]|BlenderCount[1-3]", [0, 999]], ["(Last)?BlenderRot", [1, 3]], ["ShrineRot|LastShrineRot", [1, 2]],
			; collecting and enemies
			["AntPassAction", "Pass|Challenge"], ["StickerPrinterEgg", "Basic|Silver|Gold|Diamond|Mythic"], ["MondoAction", "Buff|Kill|Tag|Guid"], ["MondoLootDirection", "Left|Right|Random|Ignore"],
			["MondoSecs", [0, 999]], ["ChickTime|SnailTime", "5|10|15|Kill"], ["Input(Chick|Snail)Health", "^(100(\.0{1,2})?|\d{1,2}(\.\d{1,2})?)$"], ["MonsterRespawnTime", [0, 40]],
			; the bees, the hive and the game
			["ConvertBalloon", "always|never|every|gather"], ["ConvertMins|ConvertDelay", [0, 99]], ["HiveSlot", [1, 6]], ["HiveBees", [1, 50]], ["AutoResetPack", [1, 50]], ["QuestGatherMins", [1, 100]],
			["MoveSpeedNum", "^[1-9]\d(\.\d{1,3})?$"], ["MoveMethod", "cannon|walk"], ["SprinklerType", "None|Basic|Silver|Golden|Diamond|Supreme"], ["KeyDelay", [0, 999]],
			["ReconnectInterval", "^(1|2|3|4|6|8|12|24|)$"], ["ReconnectHour", "^([01]?\d|2[0-3]|)$"], ["ReconnectMin", "^([0-5]?\d|)$"], ["PrivServer|FallbackServer[1-3]", link],
			["PriorityListNumeric", "^(?!.*(.).*\1)[1-8]{8}$"], ["(KingBeetle|Shell)AmuletMode|PublicFallback|AnnounceGuidingStar|DisableToolUse|ShiftLockEnabled|NewWalk|.*InterruptCheck", on],
			; messages
			["commandPrefix", "^\S{1,3}$"], ["ReportChannelID", "^\d{17,20}$"], ["discordUID", "^&?\d{17,20}$"], ["NightAnnouncementName", "^[^\\]*$"], ["NightAnnouncementPingID", "^&?\d*$"],
			["DebugLogEnabled|DiscordHideSmall|QueueDiscord|ssDebugging|ssCheck|criticalCheck|WebhookEasterEgg", on],
			; when something was done last
			["Last(?!Shrine|\w*(Field|Slot|Guid)$)\w+|(Blender|PlanterHarvest)Time[1-3]|TimerInterval", time]]
		return rules
	}
	; the walking patterns that are there
	static Patterns() {
		names := ""
		Loop Files A_WorkingDir "\patterns\*.ahk"
			names .= "|" SubStr(A_LoopFileName, 1, -4)
		return SubStr(names, 2)
	}

	; the value as it belongs in the file, or an error that says what is allowed. Returns {name, part, value}
	static Check(name, value) {
		if (value = "<blank>")
			value := ""
		if ((allowed := this.Allowed(name)) = "")
			throw ValueError(this.Find(name) || name ~= this.own ? "``" name "`` can only be changed in the macro's window." : "There is no setting ``" name "``.")
		found := this.Find(name)
		if (allowed is Array) {
			if !(value ~= "^\d{1,10}$" && value >= allowed[1] && value <= allowed[2])
				throw ValueError("``" found.name "`` must be a whole number from " allowed[1] " to " allowed[2] ".")
			value := Integer(value)
		}
		else if (SubStr(allowed, 1, 1) = "^") {
			if !(value ~= "i)" allowed)
				throw ValueError("``" value "`` doesn't fit ``" found.name "``.")
		}
		else {
			for word in StrSplit(allowed, "|")
				if (word = value)
					return {name: found.name, part: found.part, value: word}
			throw ValueError("``" found.name "`` must be one of: " StrReplace(allowed, "|", ", ") ".")
		}
		return {name: found.name, part: found.part, value: value}
	}
}
