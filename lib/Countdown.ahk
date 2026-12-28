; What the macro waits for, and times as D writes and reads them.
#Include "%A_LineFile%\..\Time.ahk"

class Countdown {
	; group, name of the setting (Last<name> says when it was done, <name>Check whether it is on), name to show, seconds to wait, other names for it
	static list := [["Mobs", "BugrunLadybugs", "Ladybugs", 330], ["Mobs", "BugrunRhinoBeetles", "Rhino Beetles", 330, "beetle"], ["Mobs", "BugrunMantis", "Mantis", 1230]
		, ["Mobs", "BugrunScorpions", "Scorpions", 1230], ["Mobs", "BugrunSpider", "Spider", 1830], ["Mobs", "BugrunWerewolf", "Werewolf", 1830, "werewolves"]
		, ["Mobs", "KingBeetle", "King Beetle", 86400], ["Mobs", "TunnelBear", "Tunnel Bear", 172800], ["Mobs", "Commando", "Commando Chick", 1800], ["Mobs", "StumpSnail", "Stump Snail", 345600]
		, ["Machines", "Clock", "Wealth Clock", 3600], ["Machines", "HoneyDis", "Honey Dispenser", 3600, "honey"], ["Machines", "TreatDis", "Treat Dispenser", 3600]
		, ["Machines", "AntPass", "Ant Pass", 7200], ["Machines", "BlueberryDis", "Blueberry Dispenser", 14400], ["Machines", "StrawberryDis", "Strawberry Dispenser", 14400]
		, ["Machines", "Honeystorm", "Honeystorm", 14400], ["Machines", "CoconutDis", "Coconut Dispenser", 14400, "coco"], ["Machines", "GlueDis", "Glue Dispenser", 79200]
		, ["Machines", "RoyalJellyDis", "Royal Jelly Dispenser", 79200, "rj"], ["Machines", "RoboPass", "Robo Pass", 79200], ["Machines", "StickerPrinter", "Sticker Printer", 3600]
		, ["Machines", "NormalMemoryMatch", "Normal Memory Match", 7200], ["Machines", "MegaMemoryMatch", "Mega Memory Match", 14400], ["Machines", "NightMemoryMatch", "Night Memory Match", 28800]
		, ["Machines", "ExtremeMemoryMatch", "Extreme Memory Match", 28800], ["Beesmas", "Wreath", "Honey Wreath", 1800], ["Beesmas", "Stockings", "Stockings", 3600]
		, ["Beesmas", "Feast", "Beesmas Feast", 5400], ["Beesmas", "Gingerbread", "Gingerbread House", 7200], ["Beesmas", "SnowMachine", "Snow Machine", 7200, "snowstorm"]
		, ["Beesmas", "Candles", "Candles", 14400], ["Beesmas", "Samovar", "Samovar", 21600], ["Beesmas", "LidArt", "Lid Art", 28800], ["Beesmas", "GummyBeacon", "Gummy Beacon", 28800]
		, ["Beesmas", "WinterMemoryMatch", "Winter Memory Match", 14400]]

	; get(name): the value of a setting
	static All(get) {
		all := []
		for row in this.list {
			seconds := row[4]
			if (row[1] = "Mobs") ; bees and badges make them come back sooner
				seconds *= 1 - Number(get("MonsterRespawnTime") || 0) / 100
			all.Push({group: row[1], key: "Last" row[2], name: row[3], seconds: Round(seconds), on: row[1] = "Mobs" || get(row[2] "Check") = 1, other: row.Has(5) ? row[5] : ""})
		}
		return all
	}

	; those that fit what D wrote: "king", "extreme mm", "coco"
	static Fitting(all, words) {
		letters := RegExReplace(RegExReplace(StrLower(words), "[^a-z]"), "mm$", "memorymatch"), whole := [], begin := [], inside := []
		if (letters = "")
			return whole
		for one in all {
			name := RegExReplace(StrLower(one.name), "[^a-z]")
			if (letters = name || letters = one.other || letters = name "s" || letters "s" = name)
				whole.Push(one)
			else if InStr(name, letters) = 1
				begin.Push(one)
			else
				for word in StrSplit(StrLower(one.name), " ")
					if (A_Index > 1 && InStr(word, letters) = 1) {
						inside.Push(one)
						break
					}
		}
		return whole.Length ? whole : begin.Length ? begin : inside
	}

	; "Ready", or how long until then: "1d 2h 3m 4s"
	static Text(seconds) => (seconds <= 0) ? "Ready" : (seconds >= 86400) ? DurationFromSeconds(seconds, "d'd' h'h' m'm' s's'") : (seconds >= 3600) ? DurationFromSeconds(seconds, "h'h' m'm' s's'")
		: (seconds >= 60) ? DurationFromSeconds(seconds, "m'm' s's'") : Floor(seconds) "s"

	; "1:30:00", "5:00" or "45" as seconds; an error when it isn't a time of 24 hours at most
	static Seconds(text) {
		if RegExMatch(text, "^(?:(?:(\d{1,2}):)?(\d{1,4}):)?(\d{1,5})$", &part)
			if ((seconds := (part[1] || 0) * 3600 + (part[2] || 0) * 60 + part[3]) <= 86400)
				return seconds
		throw ValueError("``" text "`` isn't a time. Write it as ``h:m:s``, 24 hours at most.")
	}
}
