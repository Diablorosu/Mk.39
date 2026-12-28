/*
Reads the number on a buff icon, such as x4 on Haste. The icons are 38 pixels wide and high; the number is compared pixel by pixel
with how the game draws it since December 2026: o = white of the digit, # = black edge around it, . = either.
Written for Diablo Macro on 2026-12-24. Licensed under GPL-3.0, see LICENSE.md.
*/

; places in the 10x14 pixels of one digit that are white and black. 10 stands for the 0 of x10
BuffDigits()
{
	static edges := 0, digits := Map(
		2, "..#####.../.##.oo.##./#.oooooo##/.oo.##.o.#/##.#.##o.#/....##.o.#/...##.oo#./.##.oo.##./.#.oo.##../##oo##..../#.o#######/#ooooooo.#/#oooooooo#/##########",
		3, "..#####.../.#..o..#../..ooooo.#./...###oo#./######.o#./.....oo.#./.....oo.#./....##.o../.....##o.#/#.##.##o.#/.o.###.o#./#.ooooo.#./##..o..#../..#####...",
		4, ".....####./....#.o.#./...##oo.#./..##.oo.#./..#.o.o.#./##.o.#o.#./#.o.##o.#./#oo###o.##/.o....oo.#/.oooooooo#/######o.##/.....#o.#./.....#o.#./.....####.",
		5, "#########./#ooooooo#./#oo.....#./#o.######./#o..o..#../#oooooo.#./#..###.o#./####.##o.#/.....##o.#/....##.o#./#####.o.#./#ooooo.##./#..o..##.o/######..oo",
		6, "........../..##..#.##/..#.o.####/.#.o.#####/##oo######/#.o#######/#oo.o..###/#oooooo.##/.o.###.o.#/.o#####o.#/#o.###.o.#/#.ooooo.##/##..o..###/##########",
		7, "#########./.ooooooo../......oo.#/######oo#./....#.o.#./....#oo#../...#.o.#../...#.o#.../...#o.#.../...#o.#.../o.#.o##.../..#.o#..../..#.o#..../..####....",
		8, "..#####.../.#..o..#../#.ooooo.#./#oo###oo#./#oo###oo#./#.ooooo.#./#.ooooo.#./#o.###.o#./.o.#.##o.#/.o.#.##o.#/#oo###.o#./#.ooooo.#./.#..o..#../..#####...",
		9, "##########/##..o..###/#.ooooo.##/#o.###.o##/.o#####o.#/#o.###.o.#/#.oo.ooo.#/##..o.oo##/######o.##/#####.o###/####.o.###/###.o.####/####.#####/##########",
		10, "..#######./.##..o..##/##.ooooo.#/#.o.###oo#/#.o##.#.o./#oo#..##o./#oo#..##o./#oo#..##o./#oo#..##o./#.o##.#.o./#.o.###oo#/.#.ooooo.#/.##..o..##/..######..")
	if !edges
	{
		edges := Map()
		for n, text in digits
		{
			edges[n] := {white: [], black: []}
			Loop Parse StrReplace(text, "/")
				if (A_LoopField != ".")
					edges[n].%(A_LoopField = "o") ? "white" : "black"%.Push(A_Index)
		}
	}
	return edges
}

; how well the brightness of 10x14 pixels fits a digit, 0 to 1
MatchBuffDigit(pixels, n)
{
	digit := BuffDigits()[n], hits := 0
	for i in digit.white
		hits += (pixels[i] >= 215)
	for i in digit.black
		hits += (pixels[i] <= 120)
	return hits / (digit.white.Length + digit.black.Length)
}

; the digit that fits best, 0 if none does
FindBuffDigit(pixels)
{
	best := 0.9, found := 0
	for n in BuffDigits()
		if ((score := MatchBuffDigit(pixels, n)) > best)
			best := score, found := n
	return found
}
