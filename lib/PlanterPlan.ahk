; Decides about planters: which nectar needs one, in which field, which planter, when to fetch it, and what it will bring.
; It only thinks. Walking, planting, and saving are done by whoever asks. Needs GameFacts.ahk (FieldPlanters, FieldNectar).
;
; The state it works on:
;   wants    [{nectar, least}] in order of importance; `least` is the percentage that nectar should have
;   has      Map: nectar -> percentage it has now
;   slots    [3 x {name, field, nectar, due, adds}]; an empty slot has name ""
;   planters Map: planter -> 1 when it may be used        fields  Map: field -> 1 when it may be used
;   last     Map: nectar -> field that was used last      most    how many planters may stand at once
;   here     field in which the character gathers         sip     1: a planter for the nectar of that field goes into that field
;   way      "auto" (as the nectar needs it), "grown" (when fully grown), "hours" (after `hours` at most)
;   now      time in seconds                              aside   function (name) -> 1 for a planter or field to leave alone for now
class PlanterPlan {
	__New(state) {
		this.s := state, this.missing := Map(), this.taken := Map(), this.missing.CaseSense := this.taken.CaseSense := false
		this.nectarOf := FieldNectar(), this.fieldsOf := Map()
		; the order of the fields within a nectar decides which one comes after which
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
	; how many may stand at once: the limit, or fewer when fewer kinds are allowed
	Room() {
		kinds := 0
		for name, allowed in this.s.planters
			kinds += (allowed != 0)
		return Min(this.s.most, kinds)
	}
	; what the planters standing now will add to a nectar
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

	; the fields of a nectar take turns, so that each can recover: the free one after the last used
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
	; the best allowed planter for a field that is neither standing somewhere nor missing
	PlanterFor(field) {
		for row in FieldPlanters()[field]
			if (this.s.planters.Get(row.name, 0) && !this.UsedPlanter(row.name) && !this.missing.Has(row.name) && !(this.s.aside)(row.name))
				return row
		return 0
	}

	; slots to fetch before their time. The planter for the nectar that is gathered must stand in the field itself, and a full nectar needs no more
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

	; when to fetch a planter that was just placed for a nectar, and what it adds until then.
	; `along`: slots that are due shortly after and may as well be fetched on the same walk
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

	; ---- "auto": every nectar stays active. A nectar runs down in a day at most, so the one that ends first gets the next planter

	Hours(nectar) => this.s.has.Get(nectar, 0) * 0.24
	; the wanted nectars without a planter, the one that ends first in front, equal ones by importance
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
	; a nectar has run out and nothing is free for it: the slot whose nectar lasts longest is given up, if that has 3 hours left and the
	; planter stands for over an hour. `placedAt`: Map slot -> time. Returns the slot or 0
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
	; the planter and the field for the nectar that ends first, chosen so that the waiting nectars together get the most for the free slots:
	; what a planter brings in an hour is its bonus times its speed there, and it counts more the sooner the nectar ends.
	; `tried`: Map of nectars that had their try. Returns {slot, nectar, hours, field, planter} or 0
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
					; the paper and ticket ones are gone after one use: only when nothing else is free
					rate := (row.name ~= "^(Paper|Ticket)Planter$") ? 0.1 : row.nectar * row.speed
					rate += (field != this.s.last.Get(item.nectar, "")) ? 0.01 : 0 ; of equal fields the rested one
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
		; gathering in a field with this nectar: into that field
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

; One round of planting for the ways "grown" and "hours". Next() gives {slot, nectar, field, planter} or 0 when there is nothing to do;
; after each try, Tell(result) takes "placed", "taken" (another planter is in that field), "missing" (not in the inventory), "lost" (not in
; the field) or "full" (the game allows no more). Whoever plants puts the new planter into the slot before Tell("placed").
; Three passes: nectars below their wish by importance; then the lowest first, up to the next one; then by importance whatever still fits.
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
			loop list.Length - 1 { ; lowest first, equal ones stay in order of importance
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
		if this.now ; the same spot again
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
		; ten tries that all fail mean that fewer fit than expected
		if this.now
			plan.s.most := Max(0, plan.s.most - 1), this.gaveUp := 1
		this.i++, this.Fresh()
	}
}
