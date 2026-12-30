class MemoryWishes {
	static games := ["Normal", "Mega", "Night", "Extreme", "Winter"]
	static Order(game, get) {
		bit := MemoryGames()[game].bit, usual := [], has := Map(), order := []
		for key, prize in MemoryPrizes()
			if (prize.games & bit) {
				at := 1
				while (at <= usual.Length && MemoryPrizes()[usual[at]].place < prize.place)
					at++
				usual.InsertAt(at, key), has[key] := 1
			}
		usual.Push("Other"), has["Other"] := 1
		for key in StrSplit(get.Call("MemoryOrder" game), ",")
			if has.Has(key)
				order.Push(key), has.Delete(key)
		for at, key in usual
			if has.Has(key)
				order.InsertAt(Min(at, order.Length + 1), key)
		return order
	}
	static Off(game, get) {
		off := Map(), list := get.Call("MemoryOff" game)
		if (list = "*") {
			for key, prize in MemoryPrizes()
				if (!(key ~= "^(StarEgg|MythicEgg|SpiritSticker|StarTreat|FestiveBean)$") && prize.games & (bit := MemoryGames()[game].bit) && Number(get.Call(key "MatchIgnore") || 0) & bit)
					off[key] := 1
		}
		else
			for key in StrSplit(list, ",")
				off[key] := 1
		return off
	}
	static Ranks(game, get) {
		ranks := Map(), off := this.Off(game, get)
		for at, key in this.Order(game, get)
			ranks[key] := off.Has(key) ? 0 : at
		return ranks
	}
	static Name(key) => (key = "Other") ? "Any other prize" : MemoryPrizes()[key].name
	static Moved(game, get, key, after) {
		order := this.Order(game, get), at := 1
		for i, one in order
			if (one = key) {
				order.RemoveAt(i)
				break
			}
		for i, one in order
			if (one = after)
				at := i + 1
		order.InsertAt(at, key)
		return this.Text(order*)
	}
	static Ticked(game, get, key, on) {
		off := this.Off(game, get)
		if !on
			off[key] := 1
		else if off.Has(key)
			off.Delete(key)
		return this.Text([off*]*)
	}
	static Text(keys*) {
		text := ""
		for key in keys
			text .= (A_Index > 1 ? "," : "") key
		return text
	}
}
