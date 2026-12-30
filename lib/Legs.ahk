Legs(way) {
	while RegExMatch(way, "(\d+)x\(([^()]*)\)", &part) {
		again := ""
		loop Integer(part[1])
			again .= " " part[2]
		way := StrReplace(way, part[0], again, , , 1)
	}
	return Machines.Steps(way)
}
