class HourFacts {
	static states := ["Gathering", "Converting", "Other"]
	static counted := ["Bosses", "Vicious Bees", "Bugs", "Planters", "Quests", "Disconnects"]
	__New(now) {
		this.begin := now, this.honey := [], this.bag := [], this.state := [[now, 0]], this.buffs := Map(), this.buffs.CaseSense := false
		this.counts := [0, 0, 0, 0, 0, 0], this.before := this.counts.Clone(), this.lastAverage := 0
	}
	AddHoney(now, value) => this.honey.Push([now, value])
	AddBuff(name, now, value) {
		if !this.buffs.Has(name)
			this.buffs[name] := []
		this.buffs[name].Push([now, value])
	}
	AddLater(list, time, value) => (!list.Length || time >= list[list.Length][1]) ? list.Push([time, value]) : 0
	Count(which, more) => this.counts.Has(which) ? this.counts[which] += more : 0
	static Moment(now, second, clock := A_Min * 60 + A_Sec) => now - Mod(clock - second + 3600, 3600)
	static At(list, time) {
		before := 0
		for one in list {
			if (one[1] >= time)
				return before ? before[2] + (one[2] - before[2]) * (time - before[1]) / Max(1, one[1] - before[1]) : one[2]
			before := one
		}
		return before ? before[2] : 0
	}
	Spent(from, to) {
		sums := [0, 0, 0]
		for at, one in this.state {
			start := Max(from, one[1]), stop := Min(to, this.state.Has(at + 1) ? this.state[at + 1][1] : to)
			if (stop > start)
				sums[(one[2] = 1) ? 1 : (one[2] = 2) ? 2 : 3] += stop - start
		}
		return sums
	}
	static Shares(parts) {
		all := 0, sum := 0, given := 0, shares := []
		for one in parts
			all += one
		for one in parts
			sum += all ? one * 100 / all : 0, shares.Push(Round(sum) - given), given := Round(sum)
		return shares
	}
	Sum(now) {
		from := now - 3600, sum := {from: from, to: now, rate: [], long: [], honeyNow: this.honey.Length ? this.honey[this.honey.Length][2] : 0}
		first := this.honey.Length ? this.honey[1] : [now, 0], sum.known := this.honey.Length > 1
		Loop 60 {
			start := from + (A_Index - 1) * 60, a := Max(start, first[1]), b := start + 60
			sum.rate.Push([start + 30, (b > a) ? (HourFacts.At(this.honey, b) - HourFacts.At(this.honey, a)) / 60 : 0])
		}
		Loop 145
			if ((time := now - 43200 + (A_Index - 1) * 300) >= first[1])
				sum.long.Push([time, HourFacts.At(this.honey, time)])
		sum.hour := sum.honeyNow - HourFacts.At(this.honey, Max(from, first[1]))
		sum.session := sum.honeyNow - first[2], sum.lasted := now - this.begin
		sum.average := sum.session * 3600 / Max(60, now - first[1]), sum.change := this.lastAverage ? (sum.average - this.lastAverage) * 100 / Abs(this.lastAverage) : 0
		sum.spentHour := this.Spent(Max(from, this.begin), now), sum.spentAll := this.Spent(this.begin, now)
		sum.more := []
		for at, value in this.counts
			sum.more.Push(value - this.before[at])
		return sum
	}
	Next(now, sum) {
		this.before := this.counts.Clone(), this.lastAverage := sum.average, first := this.honey.Length ? this.honey[1] : 0
		thin := []
		for one in this.honey
			if (one == first || one[1] > now - 3700 || (one[1] > now - 43500 && one[1] - thin[thin.Length][1] >= 240))
				thin.Push(one)
		this.honey := thin
		this.bag := HourFacts.Since(this.bag, now - 3600)
		for name, list in this.buffs.Clone()
			this.buffs[name] := HourFacts.Since(list, now - 3600)
	}
	static Since(list, time) {
		kept := []
		for at, one in list
			if (one[1] >= time || (list.Has(at + 1) ? list[at + 1][1] >= time : true))
				kept.Push(one)
		return kept
	}
	static Short(number) {
		static names := ["", " K", " M", " B", " T", " Qa", " Qi"]
		size := 1, left := Abs(number)
		while (left >= 999.5 && size < names.Length)
			left /= 1000, size++
		return (number < 0 ? "-" : "") ((size = 1) ? Round(left) : Round(left, (left >= 100) ? 1 : 2)) names[size]
	}
}
