/*
Diablo Macro - what the quest of an NPC asks for, for the Discord command "quest"
Written for Diablo Macro on 2026-12-26. Licensed under GPL-3.0, see LICENSE.md.

It answers from the last reading of the quest log (settings\diagnostics\quests\quest log.txt), so nothing is opened in the game and
it also works right after a start. The names of the quests are from https://bee-swarm-simulator.fandom.com
*/

; the NPC who gives a quest ("Black", "Mother" ...), "" when it isn't known
dm_QuestGiver(quest)
{
	static names := "", quests := Map("Black", "Start Honey, Dandelion Deed, Pollen Fetcher, Red Request, Into The Blue, Variety Fetcher, Bamboo Boogie, Cobweb Sweeper, Leisure Loot, White Pollen Wrangler, Pineapple Picking, Weed Wacker, Red + Blue = Gold, Colorless Collection, Spirit of Springtime, Lucky Landscaping, Azure Adventure, Pink Pineapples, Blue Mushrooms, Rojo-A-Go-Go, Pumpkin Plower, Bouncing Around Biomes, Blue Pineapples, Rose Request, Search For The White Clover, Stomping Grounds, Collecting Cliffside, Mountain Meandering, Quest Of Legends, High Altitude, Blissfully Blue, Rouge Round Up, White As Snow, Solo On The Stump, Colorful Craving, Pumpkins Please, Smorgasbord, White Clover Redux, Strawberry Field Forever, Tasting The Sky, Whispy and Crispy, Walk Through The Woods, Get Red-y, One Stop On The Tip Top, Pretty Pumpkins, Black Bear Why, Bee A Star, Rocky Red Mountain, Can't Without Ants, The 15 Bee Zone, Bubble Trouble, Sweet And Sour, Rare Red Clover, Low Tier Treck, Okey-Pokey, Capsaicin Collector, Mountain Mix, You Blue It, Getting Stumped, All-Whitey Then, Red Delicacy, Boss Battles, Myth In The Making"
		, "Mother", "Treat Tutorial, Bonding With Bees, Search For A Sunflower Seed, The Gist Of Jellies, Search For Strawberries, Binging On Blueberries, Royal Jelly Jamboree, Search For Sunflower Seeds, Picking Out Pineapples, Seven To Seven, Eight To Eight, Sights On The Stars, The Family Final"
		, "Science", "Preliminary Research, Biology Study, Proving The Hypothesis, Bear Botany, Kingdom Collection, Defensive Adaptions, Benefits Of Technology, Spider Study, Roses And Weeds, Blue Review, Ongoing Progress, Red / Blue Duality, Costs Of Computation, Pollination Practice, Optimizing Abilities, Ready For Infrared, Breaking Down Badges, Subsidized Agriculture, Meticulously Crafted, Smart Not Hard, Limits of Language, Patterns and Probability, Chemical Analysis, Mark Mechanics, Meditating On Phenomenon, Beesperanto, Hive Minded Bias, Mushroom Measurement Monotony, The Power Of Information, Testing Teamwork, Epistemological Endeavor, Repairing The White Drive, Corrupting The Glitched Drive"
		, "Panda", "Lesson on Ladybugs, Rhino Rumble, Beetle Battle, Spider Slayer, Ladybug Bonker, Rhino Wrecking, Final Showdown, Werewolf Hunter, Skirmish with Scorpions, Mantis Massacre, The REAL Final Showdown, Ant Arrival, Winged Wack Attack, Fire Fighter, Army Ant Assault, Colossal Combat, Eager Exterminator, Leaper Lickin', Outrageous Onslaught, Royal Rumble, Ultimate Ant Annihilation, Ready For The Red Drive"
		, "Dapper", "Planter Practice, Liquid Motivation, A Good Infection, All About Appearances, Means of Mutation, Creative Comforts, Keeping It Chromatic, Wandering Ambition, Unintended Intimidation, The Long Haul, The Trick To Tickets, Invigorating View, Ongoing Maintanence, Solitarily Steadfast, More Than Myth, Barter For The Blue Drive"
		, "Spirit", "Spirit's Starter, The First Offering, Rules of The Road, QR Quest, Pleasant Pastimes, Nature's Lessons, The Gifts Of Life, Out-Questing Questions, Forcefully Friendly, Sway Away, Memories of Memories, Beans Becoming, Do You Bee-lieve in Magic, The Ways Of The Winds, The Wind And Its Ways, Beauty Duty, Witness Grandeur, Beeternity, A Breath Of Blue, Glory Of Goo, Tickle The Wind, Rhubarb That Could Have Been, Dreams Of Being A Bee, The Sky Over The Stump, Space Oblivion, Pollenpalooza, Dancing With Stick Bug, Bear Without Despair, Spirit Spree, Echoing Call, Spring Out Of The Mountain"
		, "Onett", "Star Journey"
		, "Robo", "Repairing Robo Bear")
	if RegExMatch(quest.letters, "^i?(poiar|biack|brown|mother|panda|science|dapper|robo|spirit|gummy)bear|^i?(bucko|riiey|honey)bee|^i?honeyhunt|^i?onett|^i?stickbug")
		|| quest.beesmas
		if (giver := dm_BeesmasGiver({letters: RegExReplace(quest.letters, "honeyhunt", "honeybee"), title: quest.title, steps: quest.beesmas ? quest.steps : []}))
			return giver
	if quest.beesmas
		return ""
	if !names
	{
		names := []
		for giver, list in quests
			Loop Parse list, ","
				names.Push([dm_Letters(A_LoopField), giver])
	}
	giver := "", longest := 0
	for item in names ; the title can have a number at its end, or a letter too much
		if ((quest.letters = item[1] || (StrLen(item[1]) > 7 && InStr(quest.letters, item[1]))) && StrLen(item[1]) > longest)
			giver := item[2], longest := StrLen(item[1])
	if !giver ; "Complete! Talk to Black Bear."
		for step in quest.steps
			if RegExMatch(step.text, "i)Talk to (\w+)", &m)
				return m[1]
	return giver
}
; "Black Bear|Black|0" = name, giver, only the Beesmas quest. Giver "" = all Beesmas quests, "?" = the name is one of a quest
dm_QuestAsk(ask)
{
	part := StrSplit(ask, "|"), text := "", others := Map(), search := dm_Letters(part[1])
	log := dm_LogSaved(&read)
	if !log.Length
		return "The macro hasn't read the quest log yet. It does that when it looks at the quests."
	for quest in log
	{
		giver := dm_QuestGiver(quest)
		if (part[2] = "?" ? (StrLen(search) > 3 && InStr(quest.letters, search)) : part[2] = "" ? quest.beesmas : (giver = part[2] && (quest.beesmas || !part[3])))
		{
			done := 0, steps := ""
			for step in quest.steps
			{
				done += step.done
				if !(step.done && part[2] = "") ; all Beesmas quests at once: only what is left to do, or it is too long for one message
					steps .= "`n" (step.done ? "✅ " : "▫ ") dm_QuestStepText(step)
			}
			text .= (text = "" ? "" : "`n`n") "**" quest.title "**" (quest.beesmas ? " (Beesmas)" : "") (done = quest.steps.Length ? ", finished" : ", " done " of " quest.steps.Length " steps done") steps
		}
		else if giver
			others[giver] := 1
	}
	if (text = "")
	{
		text := (part[2] = "?") ? "I don't know an NPC or a quest called " part[1] "." : part[1] " has no " (part[3] ? "Beesmas " : "") "quest in your quest log."
		names := ""
		for giver in others
			names .= (names = "" ? "" : ", ") giver
		text .= "`nThere are quests from: " names "."
	}
	return text "`n`nQuest log read at " FormatTime(read, "HH:mm") (SubStr(read, 1, 8) = A_YYYY A_MM A_DD ? "" : FormatTime(read, " 'on' d MMMM")) "."
}
; the quests as they were read last, from the file. read = the time of that
dm_LogSaved(&read)
{
	log := [], read := ""
	try file := FileRead("settings\diagnostics\quests\quest log.txt", "UTF-8")
	catch
		return log
	Loop Parse file, "`n", "`r"
	{
		if (A_Index = 1)
			read := RegExReplace(A_LoopField, "\D")
		else if RegExMatch(A_LoopField, "^\[\d+\] (.*?)( \(Beesmas\))?$", &m)
			log.Push({title: Trim(StrReplace(m[1], "•", " ")), letters: dm_Letters(m[1]), beesmas: m[2] != "", steps: []})
		else if (log.Length && RegExMatch(A_LoopField, "^    (done|\s*\d+%)  (.*)$", &m))
			log[log.Length].steps.Push({text: m[2], done: m[1] = "done", part: Trim(m[1])})
	}
	return log
}
; "Collect 5.OOO.OOO Goo. 3.982.818/5.ooo.ooo" -> "Collect 5,000,000 Goo. 3,982,818/5,000,000 (79%)"
dm_QuestStepText(step)
{
	text := RegExReplace(RegExReplace(step.text, "^ollect", "Collect"), "\bI\b", "1"), at := 1
	text := RegExReplace(StrReplace(StrReplace(text, "the amboo", "the Bamboo"), "+lanters", " Planters"), "\.(?= (or|then) )", ",") ; letters that Windows misreads
	while (at := RegExMatch(text, "(?<![a-zA-Z0-9])[0-9IlOo]{1,3}([.,][0-9Oo]{3})+(?![a-zA-Z0-9])", &m, at)) ; the game writes commas
	{
		number := RegExReplace(RegExReplace(StrReplace(m[0], ".", ","), "[Oo]", "0"), "[Il]", "1")
		text := SubStr(text, 1, at-1) number SubStr(text, at+StrLen(m[0])), at += StrLen(number)
	}
	if step.done
		return Trim(RegExReplace(text, "i)\s*Complete\W?(\s*Talk to .*)?$"))
	text := RegExReplace(RegExReplace(text, "[\s|]+$"), "\. on$", ".")
	if (RegExMatch(text, "\s([\d,]+)/([\d,]+)$", &m) && RegExMatch(text, "\d[\d,]*", &goal) && goal.Pos < m.Pos && StrLen(goal[0]) = StrLen(m[2])) ; the goal stands in the sentence too, where it is read better
		text := SubStr(text, 1, m.Pos) m[1] "/" goal[0]
	if (RegExMatch(text, "\s([\d,]+)/([\d,]+)$", &m) && (all := StrReplace(m[2], ",")) > 0)
		return text " (" Min(100, StrReplace(m[1], ",")*100//all) "%)"
	return text (InStr(text, "%)") ? "" : " (" step.part ")")
}
