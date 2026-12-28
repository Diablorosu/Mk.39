; Facts about the game: which planters suit which field, what the quests ask for, and which booster reaches which field.

; every planter: hours it needs to grow where nothing helps it
PlanterHours() => Map("PaperPlanter", 1, "TicketPlanter", 2, "PlasticPlanter", 2, "CandyPlanter", 4, "BlueClayPlanter", 6, "RedClayPlanter", 6, "TackyPlanter", 8, "PesticidePlanter", 10, "HeatTreatedPlanter", 12, "HydroponicPlanter", 12, "PetalPlanter", 14, "PlanterOfPlenty", 16)

; planters per field, best first: times as much nectar, times as fast, and the hours if they aren't what the speed gives. The ones that gain nothing stand from worst to best, so that
; the better ones stay free for other fields
FieldPlanters() {
	static made := 0
	if made
		return made
	hours := PlanterHours(), made := Map(), made.CaseSense := false
	for line in StrSplit("
	(
		Bamboo: Hydroponic 1.4 1.375, Petal 1.5 1.125, Pesticide 1 1.6, OfPlenty 1.5 1, BlueClay 1.2 1.1875, Tacky 1.25 1, Plastic 1 1, Candy 1 1, RedClay 1 1, HeatTreated 1 1, Paper 0.75 1, Ticket 2 1
		Blue Flower: Hydroponic 1.4 1.345, OfPlenty 1.5 1, Tacky 1 1.5, BlueClay 1.2 1.1725, Petal 1 1.155, Plastic 1 1, Candy 1 1, RedClay 1 1, Pesticide 1 1, HeatTreated 1 1, Paper 0.75 1, Ticket 2 1
		Cactus: HeatTreated 1.4 1.215, OfPlenty 1.5 1, RedClay 1.2 1.1075, Hydroponic 1 1.25, BlueClay 1 1.125, Petal 1 1.035, Plastic 1 1, Candy 1 1, Tacky 1 1, Pesticide 1 1, Paper 0.75 1, Ticket 2 1
		Clover: HeatTreated 1.4 1.17, Tacky 1 1.5, OfPlenty 1.5 1, RedClay 1.2 1.085, Hydroponic 1 1.17 10.57, Petal 1 1.16, BlueClay 1 1.085, Plastic 1 1, Candy 1 1, Pesticide 1 1, Paper 0.75 1, Ticket 2 1
		Coconut: OfPlenty 1.5 1.5, Candy 1 1.5, Petal 1 1.447, Hydroponic 1.4 1.023, BlueClay 1.2 1.0115, HeatTreated 1 1.03, RedClay 1 1.015, Plastic 1 1, Tacky 1 1, Pesticide 1 1, Paper 0.75 1, Ticket 2 1
		Dandelion: Petal 1.5 1.4235, Tacky 1.25 1.5, OfPlenty 1.5 1, Hydroponic 1.4 1.0485, BlueClay 1.2 1.02425, HeatTreated 1 1.028, RedClay 1 1.014, Plastic 1 1, Candy 1 1, Pesticide 1 1, Paper 0.75 1, Ticket 2 1
		Mountain Top: OfPlenty 1.5 1.5, HeatTreated 1.4 1.25, RedClay 1.2 1.125, Hydroponic 1 1.25, BlueClay 1 1.125, Plastic 1 1, Candy 1 1, Tacky 1 1, Pesticide 1 1, Petal 1 1, Paper 0.75 1, Ticket 2 1
		Mushroom: HeatTreated 1.4 1.3425, Tacky 1 1.5, OfPlenty 1.5 1, Pesticide 1.3 1, Candy 1.2 1, RedClay 1 1.17125, Petal 1 1.1575, Plastic 1 1, BlueClay 1 1, Hydroponic 1 1, Paper 0.75 1, Ticket 2 1
		Pepper: OfPlenty 1.5 1.5, HeatTreated 1.4 1.46, RedClay 1.2 1.23, Petal 1 1.04, Plastic 1 1, Candy 1 1, BlueClay 1 1, Tacky 1 1, Pesticide 1 1, Hydroponic 1 1, Paper 0.75 1, Ticket 2 1
		Pine Tree: Hydroponic 1.4 1.42, Petal 1.5 1.08, OfPlenty 1.5 1, BlueClay 1.2 1.21, Tacky 1.25 1, Plastic 1 1, Candy 1 1, RedClay 1 1, Pesticide 1 1, HeatTreated 1 1, Paper 0.75 1, Ticket 2 1
		Pineapple: Petal 1.5 1.445, Candy 1 1.5, OfPlenty 1.5 1, Pesticide 1.3 1, Tacky 1.25 1, RedClay 1.2 1.015, HeatTreated 1 1.03, Hydroponic 1 1.025, BlueClay 1 1.0125, Plastic 1 1, Paper 0.75 1, Ticket 2 1
		Pumpkin: Petal 1.5 1.285, OfPlenty 1.5 1, Pesticide 1.3 1, RedClay 1.2 1.055, Tacky 1.25 1, HeatTreated 1 1.11, Hydroponic 1 1.105, BlueClay 1 1.0525, Plastic 1 1, Candy 1 1, Paper 0.75 1, Ticket 2 1
		Rose: HeatTreated 1.4 1.41, OfPlenty 1.5 1, Pesticide 1.3 1, RedClay 1 1.205, Candy 1.2 1, Petal 1 1.09, Plastic 1 1, BlueClay 1 1, Tacky 1 1, Hydroponic 1 1, Paper 0.75 1, Ticket 2 1
		Spider: Pesticide 1.3 1.6, Petal 1 1.5, OfPlenty 1.5 1, HeatTreated 1.4 1, Candy 1.2 1, Plastic 1 1, BlueClay 1 1, RedClay 1 1, Tacky 1 1, Hydroponic 1 1, Paper 0.75 1, Ticket 2 1
		Strawberry: Pesticide 1 1.6, Candy 1 1.5, OfPlenty 1.5 1, Hydroponic 1.4 1, HeatTreated 1 1.345, BlueClay 1.2 1, RedClay 1 1.1725, Petal 1 1.155, Plastic 1 1, Tacky 1 1, Paper 0.75 1, Ticket 2 1
		Stump: OfPlenty 1.5 1.5, HeatTreated 1.4 1.03, Hydroponic 1 1.375, Pesticide 1.3 1, Candy 1.2 1, BlueClay 1 1.1875, Petal 1 1.095, RedClay 1 1.015, Plastic 1 1, Tacky 1 1, Paper 0.75 1, Ticket 2 1
		Sunflower: Petal 1.5 1.3415, Tacky 1.25 1.5, OfPlenty 1.5 1, Pesticide 1.3 1, RedClay 1.2 1.04175, HeatTreated 1 1.0835, Hydroponic 1 1.075, BlueClay 1 1.0375, Plastic 1 1, Candy 1 1, Paper 0.75 1, Ticket 2 1
	)", "`n", "`r `t") {
		row := StrSplit(line, ": "), made[row[1]] := list := []
		for one in StrSplit(row[2], ", ") {
			p := StrSplit(one, " "), name := (p[1] = "OfPlenty") ? "PlanterOfPlenty" : p[1] "Planter"
			list.Push({name: name, nectar: Number(p[2]), speed: Number(p[3]), hours: (p.Length > 3) ? Number(p[4]) : Ceil(Round(hours[name] / p[3] * 100, 4)) / 100})
		}
	}
	return made
}

; the nectar each field gives
FieldNectar() => Map("Dandelion", "Comforting", "Bamboo", "Comforting", "Pine Tree", "Comforting", "Coconut", "Refreshing", "Strawberry", "Refreshing"
	, "Blue Flower", "Refreshing", "Pineapple", "Satisfying", "Sunflower", "Satisfying", "Pumpkin", "Satisfying", "Stump", "Motivating", "Spider", "Motivating"
	, "Mushroom", "Motivating", "Rose", "Motivating", "Pepper", "Invigorating", "Mountain Top", "Invigorating", "Clover", "Invigorating", "Cactus", "Invigorating")

; which booster reaches a field, and how strongly
FieldBoosters() => Map("pine tree", ["blue", 1], "bamboo", ["blue", 1], "blue flower", ["blue", 3], "stump", ["blue", 1], "rose", ["red", 1], "strawberry", ["red", 1], 
	"mushroom", ["red", 3], "pepper", ["red", 1], "sunflower", ["mountain", 3], "dandelion", ["mountain", 3], "spider", ["mountain", 2], "clover", ["mountain", 2], 
	"pineapple", ["mountain", 2], "pumpkin", ["mountain", 1], "cactus", ["mountain", 1], "mountain top", ["none", 0], "coconut", ["none", 0])

; health of the Commando Chick, from level 3 on
CommandoHealth(level) {
	static health := [150, 2000, 10000, 15000, 25000, 50000, 100000, 150000, 200000, 300000, 400000, 500000, 750000, 1000000, 2500000, 5000000, 7500000]
	return (level < 3) ? 0 : (level - 2 > health.Length) ? 10000000 : health[level - 2]
}

; the quests of each bear and bee: name: what to do, in the order the macro does it. The number is the line in the game's list.
; +Field or +colour: collect pollen; !enemy: defeat it; anything else is written with its kind in front
QuestTasks(giver) {
	static texts := Map(
"Polar Bear", "
(
Aromatic Pie: 3 !Mantis, 4 !Ladybugs, 1 +Rose, 2 +Pine Tree
Beetle Brew: 3 !Ladybugs, 4 !RhinoBeetles, 1 +Pineapple, 2 +Dandelion
Candied Beetles: 3 !RhinoBeetles, 1 +Strawberry, 2 +Blue Flower
Exotic Salad: 1 +Cactus, 2 +Rose, 3 +Blue Flower, 4 +Clover
Extreme Stir-Fry: 6 !Werewolf, 5 !Scorpions, 4 !Spider, 1 +Cactus, 2 +Bamboo, 3 +Dandelion
High Protein: 4 !Spider, 3 !Scorpions, 2 !Mantis, 1 +Sunflower
Ladybug Poppers: 2 !Ladybugs, 1 +Blue Flower
Mantis Meatballs: 2 !Mantis, 1 +Pine Tree
Prickly Pears: 1 +Cactus
Pumpkin Pie: 3 !Mantis, 1 +Pumpkin, 2 +Sunflower
Scorpion Salad: 2 !Scorpions, 1 +Rose
Spiced Kebab: 3 !Werewolf, 1 +Clover, 2 +Bamboo
Spider Pot-Pie: 2 !Spider, 1 +Mushroom
Spooky Stew: 4 !Werewolf, 3 !Spider, 1 +Spider, 2 +Mushroom
Strawberry Skewers: 3 !Scorpions, 1 +Strawberry, 2 +Bamboo
Teriyaki Jerky: 3 !Werewolf, 1 +Pineapple, 2 +Spider
Thick Smoothie: 1 +Strawberry, 2 +Pumpkin
Trail Mix: 1 +Sunflower, 2 +Pineapple
Petal Tabbouleh: 1 +Clover, 2 +Strawberry, 3 !RhinoBeetles
Mashed Blooms: 1 +Pumpkin, 2 +Spider, 3 +Bamboo, 4 !Spider
)",
"Black Bear", "
(
Just White: 1 +White
Just Red: 1 +Red
Just Blue: 1 +Blue
A Bit Of Both: 1 +Red, 2 +Blue
Any Pollen: 1 +Any
The Whole Lot: 1 +Red, 2 +Blue, 3 +White
Between The Bamboo: 2 +Bamboo, 1 +Blue
Play In The Pumpkins: 2 +Pumpkin, 1 +White
Plundering Pineapples: 2 +Pineapple, 1 +Any
Stroll In The Strawberries: 2 +Strawberry, 1 +Red
Mid-Level Mission: 1 +Spider, 2 +Strawberry, 3 +Bamboo
Blue Flower Bliss: 1 +Blue Flower
Delve Into Dandelions: 1 +Dandelion
Fun In The Sunflowers: 1 +Sunflower
Mission For Mushrooms: 1 +Mushroom
Leisurely Lowlands: 1 +Sunflower, 2 +Dandelion, 3 +Mushroom, 4 +Blue Flower
Triple Trek: 1 +Mountain Top, 2 +Pepper, 3 +Coconut
Pepper Patrol: 1 +Pepper
)",
"Bucko Bee", "
(
Abilities: 1 +Any
Bamboo: 1 +Bamboo
Bombard: 4 Get Ant, 3 Get Ant, 2 !RhinoBeetles, 1 +Any
Booster: 2 Get BlueBoost, 1 +Any
Clean-Up: 1 +Blue Flower, 2 +Bamboo, 3 +Pine Tree
Extraction: 1 +Clover, 2 +Cactus, 3 +Pumpkin
Flowers: 1 +Blue Flower
Goo: 1 +Blue
Medley: 2 +Bamboo, 3 +Pine Tree, 1 +Any
Picnic: 5 Get Ant, 4 Get Ant, 3 Feed Blueberry, 1 +Blue Flower, 2 +Blue
Pine Trees: 1 +Pine Tree
Pollen: 1 +Blue
Scavenge: 1 +Blue, 3 +Blue, 2 +Any
Skirmish: 2 !RhinoBeetles, 1 +Blue Flower
Tango: 3 !Mantis, 1 +Blue, 2 +Any
Tour: 5 !Mantis, 4 !RhinoBeetles, 1 +Blue Flower, 2 +Bamboo, 3 +Pine Tree
Petals: 1 +Pine Tree, 2 +Clover, 3 +Pineapple
)",
"Riley Bee", "
(
Abilities: 1 +Any
Booster: 2 Get RedBoost, 1 +Any
Clean-Up: 1 +Mushroom, 2 +Strawberry, 3 +Rose
Extraction: 1 +Clover, 2 +Cactus, 3 +Pumpkin
Goo: 1 +Red
Medley: 2 +Strawberry, 3 +Rose, 1 +Any
Mushrooms: 1 +Mushroom
Picnic: 4 Get Ant, 3 Feed Strawberry, 1 +Mushroom, 2 +Strawberry
Pollen: 1 +Red
Rampage: 3 Get Ant, 2 !Ladybugs, 1 !All
Roses: 1 +Rose
Scavenge: 1 +Red, 3 +Strawberry, 2 +Any
Skirmish: 2 !Ladybugs, 1 +Mushroom
Strawberries: 1 +Strawberry
Tango: 3 !Scorpions, 1 +Red, 2 +Any
Tour: 5 !Scorpions, 4 !Ladybugs, 1 +Mushroom, 2 +Strawberry, 3 +Rose
Petals: 1 +Strawberry, 2 +Clover, 3 +Spider
)"), made := Map()
	if made.Has(giver)
		return made[giver]
	quests := made[giver] := Map(), quests.CaseSense := false
	for line in StrSplit(texts[giver], "`n", "`r") {
		row := StrSplit(line, ": "), quests[row[1]] := tasks := []
		for one in StrSplit(row[2], ", ") {
			RegExMatch(one, "^(\d+) (?:([+!])|(\w+) )(.*)$", &part)
			tasks.Push({line: Integer(part[1]), kind: (part[2] = "+") ? "Collect" : (part[2] = "!") ? "Kill" : part[3], what: part[4]})
		}
	}
	return quests
}

; The memory match games: a number of their own that settings add up (1 + 8 = Normal and Extreme), and the seconds until one can be played again
MemoryGames() => Map("Normal", {bit: 1, wait: 7200}, "Mega", {bit: 2, wait: 14400}, "Night", {bit: 4, wait: 28800}, "Extreme", {bit: 8, wait: 28800}
	, "Winter", {bit: 16, wait: 14400})

; what can be won, by the games that have it: setting name=name in the game (left out when they are the same)
MemoryPrizes() {
	static prizes := 0
	if prizes
		return prizes
	prizes := Map()
	for games, list in Map(
		"Normal Mega Night Extreme Winter", "Treat=Treats, Ticket=Tickets, MicroConverter=Micro-Converters, MagicBean=Magic Beans, Glitter",
		"Normal Mega Extreme", "SunflowerSeed=Sunflower Seeds, Blueberry=Blueberries, Strawberry=Strawberries, Pineapple=Pineapples, RoyalJelly=Royal Jellies",
		"Normal Mega Extreme Winter", "Gumdrop=Gumdrops, JellyBean=Jelly Beans",
		"Normal Mega Night", "MoonCharm=Moon Charms",
		"Normal Mega Night Winter", "FieldDice=Field Dice",
		"Normal Mega Night Extreme", "Oil=Oils, Enzyme=Enzymes",
		"Normal Night Winter", "NightBell=Night Bells",
		"Mega Night Winter", "Glue",
		"Mega Extreme", "RedExtract=Red Extracts, BlueExtract=Blue Extracts, Coconut=Coconuts",
		"Mega Night Extreme", "Stinger=Stingers",
		"Mega Night Extreme Winter", "StarJelly=Star Jellies",
		"Mega Extreme Winter", "TropicalDrink=Tropical Drinks",
		"Mega", "CyanTrim=Cyan Sticker",
		"Extreme", "CloudVial=Cloud Vials",
		"Winter", "SoftWax=Soft Wax, HardWax=Hard Wax, SwirledWax=Swirled Wax, Honeysuckle=Honeysuckles, SuperSmoothie=Super Smoothies, SmoothDice=Smooth Dice, Neonberry=Neonberries, Gingerbread=Gingerbread Bears, SilverEgg=Silver Eggs",
		"Extreme Winter", "GoldEgg=Gold Eggs",
		"Normal Extreme Winter", "DiamondEgg=Diamond Eggs")
	{
		bits := 0
		for game in StrSplit(games, " ")
			bits += MemoryGames()[game].bit
		for prize in StrSplit(list, ", ")
			part := StrSplit(prize, "="), prizes[part[1]] := {name: part.Has(2) ? part[2] : part[1], games: bits}
	}
	return prizes
}

; what can lie in the inventory, for "find item"
InventoryItems() => StrSplit("Cog|Ticket|Sprinkler Builder|Beequip Case|Gumdrops|Coconut|Stinger|Snowflake|Micro-Converter|Honeysuckle|Whirligig|Field Dice|Smooth Dice|Loaded Dice|Jelly Beans|Red Extract|Blue Extract"
	. "|Glitter|Glue|Oil|Enzymes|Tropical Drink|Purple Potion|Super Smoothie|Marshmallow Bee|Sprout|Magic Bean|Festive Bean|Cloud Vial|Night Bell|Box-O-Frogs|Ant Pass|Broken Drive|7-Pronged Cog|Robo Pass|Translator"
	. "|Spirit Petal|Present|Treat|Star Treat|Atomic Treat|Sunflower Seed|Strawberry|Pineapple|Blueberry|Bitterberry|Neonberry|Moon Charm|Gingerbread Bear|Aged Gingerbread Bear|White Drive|Red Drive|Blue Drive|Glitched Drive"
	. "|Comforting Vial|Invigorating Vial|Motivating Vial|Refreshing Vial|Satisfying Vial|Pink Balloon|Red Balloon|White Balloon|Black Balloon|Soft Wax|Hard Wax|Caustic Wax|Swirled Wax|Turpentine"
	. "|Paper Planter|Ticket Planter|Festive Planter|Plastic Planter|Candy Planter|Red Clay Planter|Blue Clay Planter|Tacky Planter|Pesticide Planter|Heat-Treated Planter|Hydroponic Planter|Petal Planter|The Planter Of Plenty"
	. "|Basic Egg|Silver Egg|Gold Egg|Diamond Egg|Mythic Egg|Star Egg|Gifted Silver Egg|Gifted Gold Egg|Gifted Diamond Egg|Gifted Mythic Egg|Royal Jelly|Star Jelly|Bumble Bee Egg|Bumble Bee Jelly|Rage Bee Jelly|Shocked Bee Jelly", "|")
