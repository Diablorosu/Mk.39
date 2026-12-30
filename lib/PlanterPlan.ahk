class PlanterPlan {
	__New(state) {
		this.s := state, this.missing := Map(), this.taken := Map(), this.missing.CaseSense := this.taken.CaseSense := false
		this.nectarOf := FieldNectar(), this.fieldsOf := Map()
		for field in ["Dandelion", "Bamboo", "Pine Tree", "Coconut", "Strawberry", "Blue Flower", "Pineapple", "Sunflower", "Pumpkin"
			, "Stump", "Spider", "Mushroom", "Rose", "Pepper", "Mountain Top", "Clover", "Cactus"]
			this.fieldsOf.Has(n := this.nectarOf[field]) ? this.fieldsOf[n].Push(field) : this.fieldsOf[n] := [field]
	}
	Placed() {
		count := 0
		for slot in this.s.slots
			count += (slot.name != "")
		return count
	}
	EmptySlot() {
		for i, slot in this.s.slots
			if (slot.name = "")
				return i
		return 0
	}
	Room() {
		kinds := 0
		for name, allowed in this.s.planters
			kinds += (allowed != 0)
		return Min(this.s.most, kinds)
	}
	Coming(nectar) {
		sum := 0
		for slot in this.s.slots
			if (slot.name != "" && slot.nectar = nectar)
				sum += slot.adds
		return sum
	}
	Expected(nectar) => this.s.has.Get(nectar, 0) + this.Coming(nectar)
	HereNectar() => this.nectarOf.Get(this.s.here, "")
	Sips(nectar) => this.s.sip && nectar = this.HereNectar()
	UsedField(field) {
		for slot in this.s.slots
			if (slot.name != "" && slot.field = field)
				return 1
		return this.taken.Has(field)
	}
	UsedPlanter(name) {
		for slot in this.s.slots
			if (slot.name = name)
				return 1
		return 0
	}
	FieldFor(nectar) {
		free := [], after := 0
		for field in this.fieldsOf[nectar]
			if (this.s.fields.Get(field, 0) && !this.UsedField(field)) {
				free.Push(field)
				if (field = this.s.last.Get(nectar, ""))
					after := free.Length
			}
		if !free.Length
			return ""
		return free[Mod(after ? after : 1, free.Length) + 1]
	}
	PlanterFor(field) {
		for row in FieldPlanters()[field]
			if (this.s.planters.Get(row.name, 0) && !this.UsedPlanter(row.name) && !this.missing.Has(row.name) && !(this.s.aside)(row.name))
				return row
		return 0
	}
	FetchEarly() {
		list := []
		for i, slot in this.s.slots {
			if (slot.name = "" || !this.Wanted(slot.nectar))
				continue
			has := this.s.has.Get(slot.nectar, 0), all := has + this.Coming(slot.nectar)
			strays := this.s.way != "grown" && this.Sips(slot.nectar) && slot.field != this.s.here
			spills := this.s.way = "auto" && (has > 99 || (has > 90 && all > 110) || all > 120)
			if (strays || spills)
				list.Push(i)
		}
		return list
	}
	Wanted(nectar) {
		for want in this.s.wants
			if (want.nectar = nectar)
				return 1
		return 0
	}
	Harvest(row, nectar) {
		s := this.s, expected := this.Expected(nectar), along := []
		if (s.way = "auto") {
			full := Max(0.25, Max(0, 100 - expected) * 0.24 / row.nectar / row.speed)
			hours := Max(0.5, Min(row.hours, full, Max(2, s.has.Get(nectar, 0) * 0.24 - 0.25)))
		} else
			hours := (s.way = "grown") ? row.hours : Min(row.hours, s.hours)
		seconds := Floor(hours * 3600), due := s.now + seconds
		if (s.way = "hours")
			for slot in s.slots
				if (slot.name != "" && slot.due > s.now && slot.due < due)
					due := slot.due
		if (s.way != "grown")
			for i, slot in s.slots
				if (slot.name != "" && slot.due > due && slot.due < due + 600)
					along.Push(i)
		return {due: due, adds: Round(seconds * row.nectar / 864, 1), along: along}
	}
	Hours(nectar) => this.s.has.Get(nectar, 0) * 0.24
	Waiting() {
		list := []
		for want in this.s.wants {
			n := want.nectar, usable := 0
			for slot in this.s.slots
				if (slot.name != "" && slot.nectar = n)
					continue 2
			for field in this.fieldsOf[n]
				usable += this.s.fields.Get(field, 0) && !(this.s.aside)(field)
			if !usable
				continue
			at := 1
			while (at <= list.Length && list[at].hours <= this.Hours(n))
				at++
			list.InsertAt(at, {nectar: n, hours: this.Hours(n)})
		}
		return list
	}
	FreePlanters() {
		list := []
		for name, allowed in this.s.planters
			if (allowed && !this.UsedPlanter(name) && !this.missing.Has(name) && !(this.s.aside)(name))
				list.Push(name)
		return list
	}
	GiveUp(placedAt) {
		if (this.Placed() < this.s.most && this.FreePlanters().Length)
			return 0
		if (!(list := this.Waiting()).Length || list[1].hours > 0)
			return 0
		best := 0, most := 3
		for i, slot in this.s.slots
			if (slot.name != "" && this.Hours(slot.nectar) >= most && this.s.now - placedAt.Get(i, 0) > 3600)
				best := i, most := this.Hours(slot.nectar)
		return best
	}
	Best(tried) {
		slot := this.EmptySlot(), room := this.s.most - this.Placed(), rows := []
		if (!slot || room <= 0)
			return 0
		free := this.FreePlanters()
		for item in this.Waiting() {
			if tried.Has(item.nectar)
				continue
			ways := Map()
			for field in this.fieldsOf[item.nectar] {
				if (!this.s.fields.Get(field, 0) || (this.s.aside)(field) || this.UsedField(field))
					continue
				for row in FieldPlanters()[field] {
					rate := (row.name ~= "^(Paper|Ticket)Planter$") ? 0.1 : row.nectar * row.speed
					rate += (field != this.s.last.Get(item.nectar, "")) ? 0.01 : 0
					if (!ways.Has(row.name) || rate > ways[row.name].rate)
						ways[row.name] := {slot: slot, nectar: item.nectar, hours: item.hours, field: field, planter: row, rate: rate, worth: rate * Exp(-item.hours / 5)}
				}
			}
			rows.Push(ways)
		}
		top := {worth: 0, first: 0}
		Share(1, room, 0, 0)
		if (!(pick := top.first))
			return 0
		if (this.Sips(pick.nectar) && !(this.s.aside)(this.s.here) && !this.UsedField(this.s.here) && row := this.PlanterFor(this.s.here))
			pick := {slot: slot, nectar: pick.nectar, hours: pick.hours, field: this.s.here, planter: row}
		return pick
		Share(i, left, worth, first) {
			if (worth > top.worth + 0.000001)
				top.worth := worth, top.first := first
			if (i > rows.Length || !left)
				return
			for k, name in free
				if (name != "" && rows[i].Has(name))
					free[k] := "", Share(i + 1, left - 1, worth + rows[i][name].worth, first ? first : rows[i][name]), free[k] := name
			Share(i + 1, left, worth, first)
		}
	}
}
class PlanterRound {
	__New(plan) {
		this.plan := plan, this.part := 1, this.i := 1, this.tries := 0, this.now := 0, this.done := 0, this.gaveUp := 0
		this.Line()
	}
	Line() {
		list := []
		for want in this.plan.s.wants
			list.Push({nectar: want.nectar, upTo: (this.part = 1) ? want.least : 1000000, value: this.plan.Expected(want.nectar)})
		if (this.part = 2) {
			loop list.Length - 1 {
				k := A_Index + 1, one := list[k]
				while (k > 1 && list[k - 1].value > one.value)
					list[k] := list[k - 1], k--
				list[k] := one
			}
			loop list.Length - 1
				list[A_Index].upTo := list[A_Index + 1].value
		}
		this.list := list
	}
	Next() {
		plan := this.plan
		if this.now
			return this.now
		while (!this.done && this.part <= 3) {
			if (this.i > this.list.Length) {
				this.part++, this.i := 1
				if (this.part <= 3)
					this.Line()
				continue
			}
			one := this.list[this.i]
			if ((slot := plan.EmptySlot()) && plan.Placed() < plan.Room() && this.Needs(one) && this.now := this.Spot(slot, one.nectar))
				return this.now
			if (!slot || plan.Placed() >= plan.Room())
				break
			this.i++, this.Fresh()
		}
		this.done := 1
		return 0
	}
	Needs(one) {
		plan := this.plan, standing := allowed := 0, expected := plan.Expected(one.nectar)
		for slot in plan.s.slots
			standing += (slot.name != "" && slot.nectar = one.nectar)
		if plan.Sips(one.nectar)
			allowed := 1
		else
			for field in plan.fieldsOf[one.nectar]
				allowed += (plan.s.fields.Get(field, 0) != 0)
		if (standing >= allowed)
			return 0
		if (this.part = 1)
			return expected < one.upTo && !(one.nectar = plan.HereNectar() && plan.Coming(one.nectar) > 0)
		return expected <= one.upTo
	}
	Spot(slot, nectar) {
		plan := this.plan
		field := (plan.Sips(nectar) && !plan.UsedField(plan.s.here)) ? plan.s.here : plan.FieldFor(nectar)
		return (field != "" && planter := plan.PlanterFor(field)) ? {slot: slot, nectar: nectar, field: field, planter: planter} : 0
	}
	Fresh() => (this.now := 0, this.tries := 0, this.plan.missing.Clear())
	Tell(result) {
		now := this.now, plan := this.plan, this.tries++
		switch result {
			case "placed":
				return this.Fresh()
			case "full":
				return (this.done := 1, this.now := 0)
			case "taken":
				plan.taken[now.field] := 1, plan.s.last[now.nectar] := now.field, plan.missing.Clear()
				this.now := this.Spot(now.slot, now.nectar)
			case "missing":
				plan.missing[now.planter.name] := 1
				(row := plan.PlanterFor(now.field)) ? now.planter := row : this.now := 0
		}
		if (this.now && this.tries < 10)
			return
		if this.now
			plan.s.most := Max(0, plan.s.most - 1), this.gaveUp := 1
		this.i++, this.Fresh()
	}
}
