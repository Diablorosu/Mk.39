#!/bin/bash
# run.sh [code|pages|start|play|snail|green|crab|quests|stack|items|trip]: tests the macro outside the game. Without a name: all eleven at once, each with its own Wine and screen (about 3 minutes).
# ACCEPT=1 run.sh code: keeps the present ways as the right ones.
if [ $# != 1 ]; then
	. "$(dirname "$0")/wine.sh"; base=$WORK; stopwine; n=0; bad=0
	for t in ${@:-code pages start play snail green crab quests stack items trip}; do
		n=$((n+1)); mkdir -p "$base/$t/home"; [ -d "$base/$t/wine" ] || { cp -al "$base/wine" "$base/$t/wine"; rm "$base/$t"/wine/*.reg; cp "$base"/wine/*.reg "$base/$t/wine/"; }
		WORK=$base/$t SCREEN=:$((93+n)) RESULTS=$base/results "$0" $t > "$base/$t.txt" 2>&1 & jobs[n]=$!; names[n]=$t
	done
	for i in ${!jobs[@]}; do wait ${jobs[i]} || bad=1; echo "== ${names[i]}"; cat "$base/${names[i]}.txt"; done
	[ $bad = 0 ] && echo "ALL PASSED" || echo "SOMETHING FAILED"; echo "Pictures and logs: $base/results"; exit $bad
fi
. "$(dirname "$0")/wine.sh"; RESULTS=${RESULTS:-$WORK/results}; mkdir -p "$RESULTS"; bad=0
say() { echo "$1 $2"; [ "$1" = PASS ] || bad=1; }
copy() { # a clean copy of what git knows, new files too, never settings or logs
	rm -rf "${WORK:?}/$1"; mkdir -p "$WORK/$1/settings/test"
	(cd "$SRC" && git ls-files -z -co --exclude-standard | grep -zv '^tools/' | while IFS= read -r -d '' f; do [ -e "$f" ] && printf '%s\0' "$f"; done | tar c --null -T -) | tar x -C "$WORK/$1"
	cp "$TOOLS/test/trace.ahk" "$WORK/$1/settings/test/"; cp "$TOOLS/test/inside.ahk" "$WORK/$1/settings/personal.ahk"
}
waitfor() { local n=0; until grep -qs "$2" "$1"; do sleep 0.5; [ $((n+=1)) -gt $(($3*2)) ] && return 1; done; return 0; }
engine() { local bits=$1; shift; W timeout 60 "$WINE" submacros/AutoHotkey$bits.exe /ErrorStdOut=UTF-8 "$@" 2>&1 | tr -d '\r'; }
inside() { # <job>: lets the macro test itself from within
	echo $1 > settings/test/job.txt; W "$WINE" submacros/AutoHotkey32.exe submacros/diablo_macro.ahk >/dev/null 2>&1 &
	waitfor settings/test/result.txt '^done' 200 || say FAIL "the macro didn't come to an end"
	grep -v ^done settings/test/result.txt; grep -q ^FAIL settings/test/result.txt && bad=1; errors "$(basename "$PWD")"
}
pages() { copy inside; cd "$WORK/inside" || exit 2; inside Pages; rm -rf "$RESULTS/pages"; cp -r settings/test/pages "$RESULTS/"; }
code() { # loads, names, ways, mark, memory match
	copy inside; cd "$WORK/inside" || exit 2
	sed -i 's/^dm_PlacePlanter(name, field, slot, there := 0) {/dm_PlacePlanter(name, field, slot, there := 0) => TestPlant(name, field, slot, there)\r\ndm_RealPlacePlanter(name, field, slot, there := 0) {/' modules/planters.ahk
	sed -i '/^dm_shrine() {/,/^}/{s/dm_Reset()/TestTrips++/;s/dm_gotoCollect("WindShrine")/Sleep(1)/;s/dm_imgSearch("e_button.png", 30, "high")\[1\]/TestSign/;s/dm_ShrineGive()/TestGive()/}' modules/boost.ahk
	cp modules/begin.ahk settings/test/begin; sed -i 's/#Warn VarUnset, Off/#Warn VarUnset, StdOut/' modules/begin.ahk
	engine 32 /Validate submacros/diablo_macro.ahk > settings/test/names.txt; cp settings/test/begin modules/begin.ahk
	grep -v 'Warning: This variable\|Specifically:' settings/test/names.txt | grep -q . && { say FAIL "load diablo_macro"; head -5 settings/test/names.txt; }
	for s in submacros/[!d]*.ahk; do said=$(engine 32 /Validate "$s"); [ -z "$said" ] && say PASS "load $s" || say FAIL "load $s: $said"; done
	inside Code; stopwine; rm -f settings/test/result.txt; inside AsideAgain
	said=$(engine 64 /Validate test_walks.ahk); [ -z "$said" ] && say PASS "load every way" || { say FAIL "load every way"; echo "$said" | head; }
	engine 64 test_trace.ahk | sed 's/^\xef\xbb\xbf//' > "$RESULTS/ways.txt"
	[ -n "$ACCEPT" ] && cp "$RESULTS/ways.txt" "$TOOLS/test/ways.txt"
	diff "$TOOLS/test/ways.txt" "$RESULTS/ways.txt" > "$RESULTS/ways.diff" && say PASS "ways: $(wc -l < "$RESULTS/ways.txt") as before" || { say FAIL "ways changed (ACCEPT=1 if meant)"; cut -c1-300 "$RESULTS/ways.diff" | head -20; }
}
quests() { # the quest log and the visits to the givers, before a pretend game with a quest log
	copy quests; cd "$WORK/quests" || exit 2
	sed -i 's/^dm_VisitGiver(giver) {/dm_VisitGiver(giver) => TestVisit(giver)\r\ndm_RealVisitGiver(giver) {/' modules/quests.ahk; tr -d '\r' < "$TOOLS/test/quests.txt" > settings/test/quests.txt
	mkdir -p "$WORK/game"; cp submacros/AutoHotkey64.exe "$WORK/game/RobloxPlayerBeta.exe"
	W "$WINE" "$WORK/game/RobloxPlayerBeta.exe" /ErrorStdOut=UTF-8 "$(winpath "$TOOLS/test/questgame.ahk")" "$(winpath "$WORK/quests")" > "$RESULTS/questgame.txt" 2>&1 &
	waitfor settings/test/log.txt '' 1; sleep 3; inside Quests; W import -window root "$RESULTS/quests.png"; [ -s "$RESULTS/questgame.txt" ] && { say FAIL "questgame"; head -5 "$RESULTS/questgame.txt"; }; stopwine
}
stack() { # the Sticker Stack before a pretend game with its window
	copy stack; cd "$WORK/stack" || exit 2; mkdir -p "$WORK/game"; cp submacros/AutoHotkey64.exe "$WORK/game/RobloxPlayerBeta.exe"
	W "$WINE" "$WORK/game/RobloxPlayerBeta.exe" /ErrorStdOut=UTF-8 "$(winpath "$TOOLS/test/stackgame.ahk")" "$(winpath "$WORK/stack")" > "$RESULTS/stackgame.txt" 2>&1 &
	sleep 4; inside Stack; [ -s "$RESULTS/stackgame.txt" ] && { say FAIL "stackgame"; head -5 "$RESULTS/stackgame.txt"; }; stopwine
}
items() { # the search for a planter before a pretend game with an inventory; an own planter that was lost track of
	copy items; cd "$WORK/items" || exit 2; mkdir -p "$WORK/game"; cp submacros/AutoHotkey64.exe "$WORK/game/RobloxPlayerBeta.exe"
	sed -i 's/^dm_OpenMenu(name := "", again := 0) {/dm_OpenMenu(name := "", again := 0) => 1\r\ndm_RealOpenMenu(name := "", again := 0) {/' lib/TopTabs.ahk
	sed -i 's/dm_SeesE() ? dm_PlanterSign(name) : ""/TestKind/;s/dm_FetchPlanter(i, 1)/TestFetch(i, 1)/' modules/planters.ahk
	W "$WINE" "$WORK/game/RobloxPlayerBeta.exe" /ErrorStdOut=UTF-8 "$(winpath "$TOOLS/test/itemgame.ahk")" "$(winpath "$WORK/items")" > "$RESULTS/itemgame.txt" 2>&1 &
	sleep 4; inside Items; W import -window root "$RESULTS/items.png"; [ -s "$RESULTS/itemgame.txt" ] && { say FAIL "itemgame"; head -5 "$RESULTS/itemgame.txt"; }; stopwine
}
errors() { local f="$WORK/$1/settings/diagnostics/errors.txt"; [ -s "$f" ] && { say FAIL "errors while running ($1)"; head -5 "$f"; } || say PASS "no errors ($1)"; }
start() { # the exe: in an empty folder, and over an older install
	rm -rf "$WORK/exe"; mkdir -p "$WORK/exe"; python3 -I "$TOOLS/build/exe.py" "$SRC" "$WORK/exe/Diablo Macro.exe" || { say FAIL "build"; return; }
	cd "$WORK/exe"; log=app/settings/debug_log.txt
	exe "$WORK/exe/Diablo Macro.exe"; waitfor $log 'Startup: UI' 60 && say PASS "exe starts in an empty folder" || say FAIL "exe doesn't start"
	missing=$(cd "$SRC"; git ls-files | grep -v '^tools/\|^\.git' | while read -r f; do cmp -s "$f" "$WORK/exe/app/$f" || echo "$f"; done)
	[ -z "$missing" ] && say PASS "exe unpacks every file" || say FAIL "not unpacked: $missing"
	stopwine; sleep 1
	# make it look older: another build, a leftover file, an own setting, an own way and pattern
	echo 0 > app/build.txt; echo old > app/lib/Leftover.ahk; echo broken > app/lib/Time.ahk; mkdir -p app/patterns app/paths
	sed -i 's/^MoveSpeedNum=.*/MoveSpeedNum=31.5/' app/settings/dm_config.ini; echo 'Walk(1)' > app/patterns/Own.ahk; echo 'Walk(1)' > app/paths/gtf-own.ahk; rm $log
	exe "$WORK/exe/Diablo Macro.exe"; waitfor $log 'Startup: UI' 60 && say PASS "exe updates an older install" || say FAIL "exe doesn't start after an update"
	[ ! -e app/lib/Leftover.ahk ] && cmp -s app/lib/Time.ahk "$SRC/lib/Time.ahk" && say PASS "old files replaced" || say FAIL "old files left"
	tr -d '\0' < app/settings/dm_config.ini | grep -q 'MoveSpeedNum=31.5' && [ -e app/patterns/Own.ahk ] && [ -e app/paths/gtf-own.ahk ] && say PASS "settings, pattern and way kept" || say FAIL "settings, pattern or way lost"
	f=app/settings/diagnostics/errors.txt; [ -s $f ] && { say FAIL "errors while starting"; head -5 $f; }; stopwine
}
pretend() { # <copy> [boss]: a copy of the macro and a pretend game
	copy $1; cd "$WORK/$1"
	python3 -I "$TOOLS/test/wine_walk.py" modules/walking.ahk || { say FAIL "$1 not possible"; return 1; }
	mkdir -p "$WORK/game"; cp submacros/AutoHotkey64.exe "$WORK/game/RobloxPlayerBeta.exe"
	W "$WINE" reg add 'HKLM\Software\Classes\roblox\shell\open\command' /ve /d "\"$(winpath "$WORK/game/RobloxPlayerBeta.exe")\" %1" /f >/dev/null 2>&1
	W "$WINE" "$WORK/game/RobloxPlayerBeta.exe" /ErrorStdOut=UTF-8 "$(winpath "$TOOLS/test/game.ahk")" "$(winpath "$WORK/$1")" $2 >/dev/null 2>&1 &
	sleep 3
}
green() { # the AI's walk to green dots and tokens, then along the edge of a field
	cd "$SRC"; engine 64 "$(winpath "$TOOLS/test/green.ahk")" > "$RESULTS/green.txt"; engine 64 "$(winpath "$TOOLS/test/edge.ahk")" >> "$RESULTS/green.txt"; cat "$RESULTS/green.txt"; [ $(grep -c ^PASS "$RESULTS/green.txt") = 2 ] || bad=1
}
snail() { # the Stump Snail: the AI's walk with pretend tokens, then the fight itself before a pretend game
	cd "$SRC"; engine 64 "$(winpath "$TOOLS/test/snail.ahk")" > "$RESULTS/snail.txt"; cat "$RESULTS/snail.txt"; grep -q ^FAIL "$RESULTS/snail.txt" && bad=1; grep -q ^PASS "$RESULTS/snail.txt" || bad=1
	pretend snail boss || return; sed -i 's/dm_gotoField("Stump")/Sleep(1)/' lib/Bosses.ahk; inside Snail
}
crab() { # the Coconut Crab: the AI in a drawn fight, its net against tools/train, then the macro's part before a pretend game
	cd "$SRC"; mkdir -p "$RESULTS/crab"; engine 64 "$(winpath "$TOOLS/test/crab.ahk")" "$(winpath "$RESULTS/crab")" > "$RESULTS/crab.txt"; cat "$RESULTS/crab.txt"; grep -q ^PASS "$RESULTS/crab.txt" || bad=1
	pretend crab boss || return; sed -i 's/dm_gotoField("Coconut")/Sleep(1)/' lib/Bosses.ahk; inside Crab
}
play() { # presses Start before a pretend game
	pretend play || return; echo Play > settings/test/job.txt; W "$WINE" submacros/AutoHotkey32.exe submacros/diablo_macro.ahk >/dev/null 2>&1 &
	for line in 'Begin: Main Loop' 'Traveling: ' 'Gathering: '; do waitfor settings/debug_log.txt "$line" ${PLAY:-90} && say PASS "play reaches $line" || { say FAIL "play never reaches $line"; tail -5 settings/debug_log.txt; break; }; done
	waitfor settings/test/result.txt '^done' 200 || say FAIL "the pause didn't come to an end"; grep -v ^done settings/test/result.txt; grep -q ^FAIL settings/test/result.txt && bad=1; W import -window root "$RESULTS/play.png"; errors play; grep -q "Error: " settings/debug_log.txt && say FAIL "the macro stopped after an error"; cp settings/debug_log.txt "$RESULTS/play.log"; stopwine
}
trip() { # a gathering trip with the walk home from settings/test_plan.txt, before a pretend game; AWAY=1: the hive is found only on the second try
	pretend trip || return; echo Trip > settings/test/job.txt; printf 'trip|Sunflower|12\nloop\n' > settings/test_plan.txt; W "$WINE" submacros/AutoHotkey32.exe submacros/diablo_macro.ahk >/dev/null 2>&1 &
	[ -z "$AWAY" ] || { waitfor settings/debug_log.txt 'Traveling: Hive' 80; : > settings/test/away.txt; waitfor settings/debug_log.txt 'trying again' 200 && say PASS 'no hive: tries again' || say FAIL 'no second try'; rm -f settings/test/away.txt; }
	waitfor settings/test_results.txt 'trip|' ${PLAY:-100}; grep -q 'trip|.*FOUND' settings/test_results.txt && say PASS "trip gathers and walks home: $(cut -f3,4 settings/test_results.txt | head -1)" || { say FAIL "trip: $(cat settings/test_results.txt)"; tail -8 settings/debug_log.txt; }
	errors trip; stopwine
}
stopwine; $1; stopwine; exit $bad
