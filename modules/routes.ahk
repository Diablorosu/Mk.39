/*
Diablo Macro - routes between places
Written for Diablo Macro on 2026-12-24. Licensed under GPL-3.0, see LICENSE.md.

Routes are written as directions on the map and distances in tiles: "S12 SE7.5 E30". North is where the hives look from the
player's side: standing in front of the hives and facing them, N is ahead and E is to the right.
	jE10	jump, then walk		press	press E		wait500	wait 0.5 s		turn2	turn the camera until it faces direction 2
The camera faces one of eight directions, counted clockwise: 0 = N, 1 = NE, 2 = E ... 7 = NW.
*/

; the text of a path, for dm_createPath. face: where the camera looks at the start, end: where it has to look afterwards
dm_Route(steps, face, end := "")
{
	static compass := Map("N", 0, "NE", 1, "E", 2, "SE", 3, "S", 4, "SW", 5, "W", 6, "NW", 7)
		, keys := ["FwdKey", "FwdKey, RightKey", "RightKey", "BackKey, RightKey", "BackKey", "BackKey, LeftKey", "LeftKey", "FwdKey, LeftKey"]
	text := ""
	for step in StrSplit(steps (end = "" ? "" : " turn" end), " ")
	{
		if (step = "")
			continue
		if (step = "press")
			text .= 'send "{" SC_E " down}"`nHyperSleep(100)`nsend "{" SC_E " up}"`n'
		else if RegExMatch(step, "^wait(\d+)$", &m)
			text .= "HyperSleep(" m[1] ")`n"
		else if RegExMatch(step, "^turn(\d)$", &m)
		{
			if (by := Mod(m[1] - face + 8, 8))
				text .= 'send "{" ' (by > 4 ? "RotLeft" : "RotRight") ' " ' (by > 4 ? 8-by : by) '}"`nHyperSleep(100)`n'
			face := m[1]
		}
		else if RegExMatch(step, "^(j?)([NESW]{1,2})([\d.]+)$", &m)
			text .= (m[1] ? 'send "{" SC_Space " down}"`nHyperSleep(100)`nsend "{" SC_Space " up}"`n' : "") "dm_Walk(" m[3] ", " keys[Mod(compass[m[2]] - face + 8, 8) + 1] ")`n"
		else
			throw ValueError("Unknown step in a route", -1, step)
	}
	return text
}
dm_WalkRoute(steps, face, end := "")
{
	dm_setShiftLock(0)
	dm_createPath(dm_Route(steps, face, end))
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T120 L"
	dm_endWalk()
}

; where the camera looks in each field, after the route from the hive
dm_FieldFace(field)
{
	static face := Map("Cactus", 0, "Pumpkin", 4, "Pine Tree", 4, "Strawberry", 2, "Spider", 4, "Bamboo", 6, "Pineapple", 4, "Stump", 6
		, "Sunflower", 2, "Mushroom", 4, "Dandelion", 6, "Rose", 2, "Clover", 0, "Blue Flower", 6)
	return face.Has(field) ? face[field] : ""
}
; the way from one field straight to another, "" when there is none worth walking
dm_FieldRoute(from, to)
{
	static ways := Map(
		"Cactus>Pumpkin", "S21",
		"Pumpkin>Cactus", "N20",
		"Cactus>Pine Tree", "SE14 E24",
		"Pumpkin>Pine Tree", "E36",
		"Pine Tree>Pumpkin", "N16 W42",
		"Pine Tree>Cactus", "N14 W30 NW18 N10",
		"Strawberry>Spider", "S12 SW15 W18 N15 W28 S6",
		"Spider>Strawberry", "S22.5 E27 N14 E30 SE6",
		"Spider>Bamboo", "S22.5 E27 N8 W56",
		"Bamboo>Spider", "S15 W25 N7 E60",
		"Clover>Blue Flower", "S30 E8")
	return ways.Has(from ">" to) ? ways[from ">" to] : ""
}

; called at the end of a gather, when the quest wants something else now. Instead of walking home with an almost empty bag:
; 2 = walked straight on, the character stands in the next field; 1 = go on from a reset; 0 = go home as usual
dm_StraightTo(field)
{
	global FieldAt := ""
	if (!StraightOn || youDied || dm_NightInterrupt())
		return 0
	bag := dm_BagPercent()
	if (bag < 60 && QuestShare != "Every 2nd" && QuestGatherField && QuestGatherField != "None" && !dm_QuestSkipped()
		&& (way := dm_FieldRoute(field, QuestGatherField)) && !dm_SomethingDue())
	{
		global HiveConfirmed := 0
		dm_setStatus("Traveling", QuestGatherField "`nStraight from " field)
		dm_WalkRoute(way, dm_FieldFace(field), dm_FieldFace(QuestGatherField))
		FieldAt := QuestGatherField
		return 2
	}
	return bag <= 10
}
