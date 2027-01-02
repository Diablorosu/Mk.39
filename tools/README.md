# Building and testing Mk.39 Macro

For Claude, on Linux. Nothing in `tools/` goes into the exe or the zip. Remade on 2026-12-30 from the exe of Mark XXIX.III, because the first scripts were lost with the project they were in.

## Set up once per container
`dpkg --add-architecture i386 && apt-get update && apt-get install -y wine wine64 wine32:i386 xvfb imagemagick zip`

## A release
1. Raise `VersionID` in `modules/begin.ahk`, write the Mark at the top of `CHANGES.md`, `git add` new files.
2. `tools/test/run.sh`: everything at once, about 3 minutes. One part: `run.sh code|pages|start|play|snail|green|crab|quests|stack|items|trip`. Look at the pictures in `/tmp/mk39-test/results/pages`.
3. Merge, then on the merged source `python3 tools/build/release.py`: makes `Diablo Macro.exe` and `Mk.39 Macro.zip` in `/tmp/mk39-release`. It stops for a token, webhook, private server link or key, for files git doesn't know, and when version, Mark and CHANGES.md differ.
4. On D's PC: the exe goes over `Diablo Macro.exe` in every folder of the vault note `Macro folders to update.md`, the zip over `Mk.39 Macro.zip`. Never write in an `app\` folder: the exe updates that itself and keeps settings, patterns and paths. Then the vault notes.

## The AI for the Coconut Crab
- `lib/CrabMind.ahk` (`dm_Crab`) runs the fight in the walk script. `lib/src/vision.c` does the counting: `force` 8 finds the field, red spots, claws and crab in the picture (2 ms), `force` 7 runs the net `lib/data/crab.bin`. After a change: `lib/src/build-vision.sh`, then its base64 goes into `Load()` of `lib/Vision.ahk` in pieces of 4000.
- `tools/train` (needs torch and numpy): `crabsim.py` is the simulated fight, all measured numbers are in `draw`. `crabtrain.py 20 mind.pt [start.pt]` trains, `crabplay.py mind.pt` compares it with standing still, random walking and written rules, `crabexport.py mind.pt` writes `crab.bin` and checks that vision.c decides the same.
- With "Save its pictures" on, fights are kept in `settings/diagnostics/ai/crab` on the PC: measure there first when a real fight goes differently. Never put those pictures on GitHub.

Only training, in the real game: `settings\test_plan.txt` with `train|CoconutCrab|6` (fights again and again for up to 6 hours, until it is won or not there three times) and `loop`, then Start. Each fight goes to `settings\test_results.txt`; with "Save its pictures" on, pictures go to `settings\diagnostics\ai\crab` and every look to `settings\diagnostics\ai\crab.txt` (ms, place, health %, fit, crab, claw cells, tokens, way, red spots as x,y,age).

## The AI that sees tokens, petals and green dots
- `lib/data/vision.bin` is the net, `lib/src/vision.c` runs it, `lib/AiWalk.ahk` walks. Classes: token, petal (leaf shaped; the round blocks are gumdrops), bloom, mark, bubble (round see-through domes), spike (red spots), star (green discs on the ground, 2 to 6 tiles wide, seen about 4 seconds before something lands there).
- `tools/train/vision`: `model.py` reads and writes `vision.bin` as a torch net, `labels4.json`, `part.json` and `bub.json` (not on GitHub) say what is in which picture, where only petals and dots are marked and where every bubble is; `n5.txt` lists the newest pictures, `crops.py list tag net.bin` shows what a net proposes as numbered cut-outs, the quickest way to mark, `data.py` makes training pictures from them (moved, recoloured, with drawn discs and petals), `train.py from.bin to.bin minutes rate [kept.bin]` trains and keeps what kept.bin knows, `ev.py a.bin b.bin` counts found and wrong on pictures kept apart. The pictures and labels are private: on D's side in `macro-tests/vision-ai`, never on GitHub.
- The edge of the field: ten small steps before the net's last one make a map of 120 x 64 places, above 0 field, below 0 not (number 7 of the header says where in the workspace; 0: no map). `dm_Vision.Field` reads it, `lib/EdgeLook.ahk` decides with it, and with the colours as before. Training: pictures with hand-drawn edges (private, `macro-tests/field-edge`), `edge_data.py` keeps what the net sees of them in many variants, `edge.py` trains (100 s) or tests on fields left out, `edge_export.py edge.pt vision.bin` puts it in; the steps that find tokens don't change, so their finds stay the same.

## What the tests cover
| Part | Checks |
|---|---|
| code | every program loads; no name without a value; every way and pattern loads and presses the same keys as `test/ways.txt`; Memory Match against pretend boards; prize pictures; Mark and CHANGES.md |
| pages | every page opens and isn't empty; pictures to look at |
| start | the exe in an empty folder; over an older install (settings, own pattern and way kept, old files gone) |
| quests | the quest log of a pretend game (`questgame.ahk`): one click to open and one to shut, also in a slow game and with white behind the tabs; finished quests handed in, Honey Bee's not |
| stack | Sticker Stack: finds an ordinary sticker, or a ticked hive skin, by its badge anywhere in the list, never an unknown kind; tickets; no answer from the game |
| items | the search for a planter in a pretend inventory (`itemgame.ahk`): found, or known to be missing once the planters have gone by; an own planter the macro had lost track of is harvested where it stands |
| trip | a short gathering trip in Sunflower and the walk home, as `trip\|Pine Tree\|60` in `settings\test_plan.txt` does in the real game; `AWAY=1`: the hive is found only on the second try |
| play | Start before a pretend game: main loop, reset, walk by the cannon to Sunflower, gathering; a pause in which the pattern and then the field are changed; no errors |
| snail | Stump Snail: the AI fetches pretend tokens and stays off the rim, though it really walks further than it believes; it tells its place by the drawn door behind the field; a whole fight before a pretend game with a health bar |
| green | green dots that land after 4 seconds, and tokens, fall in a pretend field: the AI has to stand in enough of them; then it fetches tokens along the edge of a field and has to stay in it |
| crab | Coconut Crab: field, red spots, claws and bar drawn as the camera shows them, and the AI (vision, net, keys) has to dodge and fetch tokens for 45 seconds; then the macro's part before a pretend game |

Before changing a walk home: `python3 tools/test/waysim.py [field ["way"]]` tries it on a flat map with walls. Where a gap is narrow, feel for it (`b1 l3 f5` repeated) instead of one counted walk; steps come out up to 30% too long with Haste.

After a way was changed on purpose: `ACCEPT=1 tools/test/run.sh code` and commit `ways.txt`.

Not covered: whether a way ends at the right place in the real game, night and the other bosses (they need saved pictures of the game), Discord, reading text by Windows (Wine can't). Under Wine a walk goes by a file instead of a pipe (`test/wine_walk.py`), in the test copy only.
