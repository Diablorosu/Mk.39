; Ways written short: "f8 fr3.5 l2" means 8 tiles forward, 3.5 forward and right at once, 2 to the left.
; f, b, l, r = forward, back, left, right; the number is the length in tiles. "4x(l5 b1.5 r5 b1.5)" does the part in brackets 4 times.
; Legs(way) gives the code that the walking script runs
Legs(way) {
	global FwdKey, BackKey, LeftKey, RightKey
	keys := Map("f", FwdKey, "b", BackKey, "l", LeftKey, "r", RightKey), code := ""
	while RegExMatch(way, "(\d+)x\(([^()]*)\)", &part) {
		again := ""
		loop Integer(part[1])
			again .= " " part[2]
		way := StrReplace(way, part[0], again, , , 1)
	}
	for leg in StrSplit(Trim(RegExReplace(way, "\s+", " ")), " ") {
		if !RegExMatch(leg, "^([fblr]{1,2})(\d+(?:\.\d+)?)$", &part)
			throw ValueError("This isn't a leg of a way", , leg)
		names := StrSplit(part[1])
		code .= ((names.Length = 1) ? dm_Walk(Number(part[2]), keys[names[1]]) : dm_Walk(Number(part[2]), keys[names[1]], keys[names[2]])) "`n"
	}
	return code
}
