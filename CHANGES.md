# Changes in Diablo Macro

Based on BSS Macro 1.0.0 (2026-12-23), which is based on https://github.com/NatroTeam/NatroMacro at commit 094f9c7 (v1.1.2). Modified on 2026-12-23.

## Versions
- 1.27.25: Fix: since Mark XXVII.XXI the bar of the bag was read 22 dots too low, so a bag that was more than half full could count as empty and the macro didn't go home for it. The guiding star counter is looked for at the right height again too.
- 1.27.24: Fix: the calculated way to the Gingerbread House stopped 3 tiles beside it, in front of a shop, and E was pressed on Open Shop. It now ends at the Gingerbread House. When pressing E claims nothing, a picture is saved to show what was there.
- 1.27.23: Calculated ways to eight more places: Stockings, Treat Dispenser, Royal Jelly Dispenser, Honey Dispenser, Sticker Printer, Honey Wreath, Gingerbread House and the Mountain Top Booster. The points they lead to were measured from where the older paths end. They take turns with the older ways until both have arrived three times; two misses turn a calculated way off.
- 1.27.22: Own ways to the planters of fourteen fields: the macro flies or walks to the field, then to two walls of it, and steps out of the corner. A planter is fetched by the way it was placed with. Every second one uses the new way, until three have been fetched by both; two that weren't within reach turn it off for that field. Dandelion, Mushroom, Sunflower and Mountain Top are on the map for gathering too. When a planter isn't in the inventory and stands in the field where it was going to be placed, the macro now sees it and harvests it.
- 1.27.21: The script that watches the game once a second is new: deaths, guiding stars, pop star, night, bag, the reconnect at fixed times and the balloon warning. It names the right field for a guiding star; the search used to take the first field that was similar enough.
- 1.27.20: Thirteen ways begin with a hop onto the wooden step beside the hives, such as those to Pepper, Coconut, the Red Field Booster and the Honey Wreath. When that hop came too short, the character ran against the step and the rest of the way went wrong. The macro now sees that it stands still and hops again.
- 1.27.19: The macro could take the Blue Clay Planter for the Red Clay Planter, because the names look so alike. It now compares the line in the inventory with the names of all items and only takes it when no other name fits better. The small program behind a walk could end with an error window that stayed over the game; it no longer does, and one that hangs is closed. Ten more pictures that the macro looks for are our own.
- 1.27.18: Trips by the red cannon to Bamboo, Blue Flower, Cactus, Clover, Pineapple, Pumpkin, Rose, Spider, Strawberry and Stump: the macro now has a map of these fields and works the flight out by itself. When it goes there to gather, every second trip uses the new flight, until there are three pictures of both landings in `settings\diagnostics\landings`; then the new flight is taken. If it ends outside the field twice, the older way stays.
- 1.27.17: On the way to the red cannon the hop onto the wooden step sometimes came too short; the character then ran against the step for ten seconds and began again from the hive. It now hops again after two seconds. The first 21 pictures that the macro looks for on the screen are our own now, cut out of our game.
- 1.27.16: New code of our own for the planters, reconnecting and claiming a hive, the boosters, Auto Field Boost, Wind Shrine, Sticker Stack, and for walking: starting a walk, measuring its way, the ramp and the cannon, and going to fields, machines and quest givers. The pattern Kettle is drawn anew. After placing the sprinklers the macro reads whether the game says that it is not in a field, and then walks there again once. With "public fallback" off it no longer joins a public server.
- 1.27.15: With the path and the AI, the character slowly moved to the side where the tokens lay and could end up outside the field. It now makes up
  for what it was short of its place after each token, and fetching one no longer cuts a stretch of the path short.
- 1.27.14: The AI was trained on more pictures from both accounts, now also from Clover, Cactus, Pumpkin and Pineapple. It finds more tokens
  and takes fewer other things for a token.
- 1.27.13: The gathering patterns that come with the macro are drawn anew, in one file (lib\Trails.ahk). They keep their names and reach as far as before, and each now ends exactly where it began, so that the character stays in its field longer.
- 1.27.12: Another round in a field only while the whole stay is under 11 minutes, unless the field uses drift compensation or is Pine Tree, which is large enough. After two more rounds the character had drifted out of Blue Flower into the Blue HQ.
- 1.27.11: New code of our own for four scripts that run beside the main one: Discord with its commands, the window with the planter times, the script that starts the macro again when it hangs, and the one that saves pictures when asked. A Discord line still goes out when its picture can't be taken.
- 1.27.10: When the macro finds something on the screen, it keeps a small cut of that place in settings\diagnostics\own, at most three for each picture. They stay on this computer and are the material for pictures of our own. New code of our own for clock times, waiting and the check of pattern and path files.
- 1.27.9: Vicious Bee: after a death in the fight the character goes back to the field at once. It kept fighting at the hive until the five minutes were over, because the line about the attack was still in the chat.
- 1.27.8: The AI was trained on pictures from both accounts, now also from Strawberry, Stump and Bamboo. It finds slightly more tokens with slightly fewer mistakes.
- 1.27.7: The window "Keep Old / Replace" of an amulet is found by its colours, clicked until it has closed, and looked for again before every trip. It could stay open for half an hour, and nothing can be claimed then. Gingerbread House and Extreme Memory Match: takes a few small steps closer when the character stopped beside the circle.
- 1.27.6: The macro remembers across a restart where and when each planter was placed. These notes were lost at every start.
- 1.27.5: Blue Flower: the character stays in the field. The pattern that came with this field needs the walls of a corner, but began in the center, and walked out of the field; settings that still have it get Diamonds. Bucko's Petals quest: only blooms with blue petals are visited, because it asks for blue ones, and a bloom behind one with the wrong petals is seen too. Once at a bloom, the character stays until it is gone, also when bees cover its petals. Planters: the question whether to harvest early is waited for longer, and a planter that can't be found in the inventory is looked for once in the field where it was placed last. Reading text no longer stops with an error when there is no picture.
- 1.27.4: The Bitterberry Auto-Feeder recognises the box that asks how many to feed in the same way as the quests do.
- 1.27.3: Quests: feeding bees works again. The box that asks how many to feed is recognised by its colours (green Feed above red Cancel on light blue), because Roblox now draws the word Feed differently. It is only noted as done when the box has closed, and a feeding that fails closes the box with Cancel instead of leaving it open.
- 1.27.2: The AI finds about a third more tokens, with no more mistakes: trained on 16 pictures from Blue Flower and on every token in the Pine Tree pictures. Something that is too small for a token at that distance is left alone.
- 1.27.1: The AI was trained on pictures from Pine Tree: cactuses, leaves, sprinklers and numbers no longer count as tokens so often. It ignores the parts of the screen where the game shows events and the pinned quest. It only goes to a token it is a little surer of, and saves a picture for training every 10 seconds instead of 20.
- 1.27.0: A small AI that runs on this PC sees tokens, falling petals, the red spots of Vicious Bee and the green spots of Star Shower. It goes to tokens beside the path or instead of it (Trips page: With path, Without path, Compare, Off), walks under falling petals, and keeps out of the red spots. It reads from the flowers how far the character really went. After the pattern had turned the camera, a bloom is looked for again before the character walks to it. Nothing is sent anywhere.
- 1.26.4: Quicker resets and looks at the screen, two machines in one trip where they are neighbours, the quest log is read at the hive while the bees sleep, no needless waits and second tries, log and Discord messages no longer get lost
- 1.26.3: Lists and menus of the window work while the macro is paused; the walk to the cannon keeps away from hives that stick out
- 1.26.2: Planters page in boxes like the other pages
- 1.26.1: No light lines between the hexagons of the title strips
- 1.26.0: Gather page with one box for each field, the highlight slides to the page you open, no light in the title bar
- 1.25.0: The window looks like the Mark 39 suit: white armour plates, dark hexagons, gold and the light of the reactor. New, smoother fonts (Oxanium and Rajdhani). The earlier looks are still on the Appearance page.
- 1.24.6: The hive is recognised again when the game draws its sign slightly differently: its words are read too. The macro's window no longer stays over the game.
- 1.24.5: The fade between pages starts only when the new page is ready, and also runs for Collect and Kill and for the planter pages.
- 1.24.4: The fade between pages runs evenly, also while the macro is busy.
- 1.24.3: Only the page itself fades: its name lights up at once and the frame around it stays still. Pages change about a third quicker.
- 1.24.2: The fade between pages is always seen, also when the computer is busy at that moment.
- 1.24.1: Pages change quicker, and the page names are lighter with a thin gap inside their line, so their letters are clearer.
- 1.24.0: New look of the window: its own title bar in the colours of the interface, the four names at the top over the whole width and without a line below them, pages that fade into each other instead of being drawn piece by piece, buttons that light up softly. Small text is Bahnschrift, which is like Agency FB but sharp, and text that is too dark or light for what is behind it is drawn so that it can be read. Also: text no longer gets rough while the macro runs.
- 1.23.4: The Blender and the Wind Shrine also know an item when its name is read with a wrong letter, such as GumdroDs.
- 1.23.3: Quests: the Red Portal and the cannons are used once in a visit, because they don't lead back. The Blender reads the names of its items in the right place. A hive with the sign Send Trade Request belongs to another player and is no longer taken for the own hive: after joining a server by hand the macro stood there making honey that never came.
- 1.23.2: Quests: new ways to the Yellow Cannon and the Blue Cannon for quests that ask for them. The way to the Blender no longer gets stuck at the Mega Memory Match, and the Blender's items are recognised by name. Fixed: the Red Portal's way was not loaded.
- 1.23.1: Quests: the Red Portal is used too (there and back until the quest has enough). The Wind Shrine and the Blender also recognise their items by name, so any item a quest asks for can be donated. The list of the quest log stays filled when quests are unticked.
- 1.23.0: every quest of the quest log is in the priority list with a tick box and is done by the same rules: fields, mobs and machines (Wind Shrine, Blender, boosters, dispensers, Ant Challenge, Memory Match); tokens, nectar and petals run along; a quest without progress for 10 minutes makes room for the next one
- 1.22.20: Beesmas things in the way: the shortcut from the Blueberry to the Strawberry Dispenser walks around the Honey Wreath; the routes to Pepper, Extreme Memory Match, Spirit Bear and the Wind Shrine pass to the right of the gift on the bears' ledge; Extreme Memory Match route a little quicker.
- 1.22.19: Vicious Bee: a field behind the chat that looks like its line no longer counts, the line must be readable too
- 1.22.18: Reading the quest log stops when no titles are on the screen, instead of hanging until the macro restarts itself
- 1.22.17: Gathers for at least five minutes (or half its time) before it leaves a field for a bug or a machine
- 1.22.16: A gather that ends within two and a half minutes is finished before the macro leaves for a bug or a machine
- 1.22.15: Planters Auto: picks nectar, field and planter together, so the free planters give the most nectar per hour to the nectars that run out first
- 1.22.14: gathers for at least two minutes before it leaves a field for a bug or a machine
- 1.22.13: opens the hourly report again when it has stopped, and watches its memory too
- 1.22.12: goes to the hive before it reads the quests, so that the reading takes no time of its own
- 1.22.11: turns the camera when a wall hides when an enemy is back, and accepts a name that is partly hidden
- 1.22.10: starts itself afresh between two tasks when its memory is nearly full, and writes its memory use down once an hour
- 1.22.9: keeps working when the signs look different (colours and words instead of pictures); a missing picture no longer stops the macro
- 1.22.8: Reads more often when an enemy is back: in front of flowers and trees, and when only its time is large enough to read. That saves a second walk to a field without an enemy.
- 1.22.7: Fixes the start of Mark XXII.VI, which began without its log and Discord part.
- 1.22.6: Keeps going by itself: an error no longer leaves a window that stops everything, the macro notes it (settings\diagnostics\errors.txt), starts again and goes on playing. A part that keeps failing is left out for two hours, and helper scripts that are gone are started again. Knows when it is Beesmas also without the file on the internet. Damaged settings files are put back from a copy. Log files stay small. Without eggs the Sticker Printer is tried again after 6 hours instead of at every restart.
- 1.22.5: Stopping the macro (F3) no longer ends in "An exception was thrown" and "Could not close the previous instance" when a field boost was checked before.
- 1.22.4: The Gifted Basic Bee Auto-Hatcher and the Bitterberry Auto-Feeder start again without the dm_SendEvent warning. They also use the macro's own item pictures, text search and dragging, so they find the items the way Roblox draws them now.
- 1.22.3: An item is only taken from the inventory once the list stands still: on a slow moment the item in the next row was taken, such as the Blue Clay Planter instead of the Red Clay Planter.
- 1.22.2: The sign at the Ant Pass and Robo Pass dispensers is read as words: "Use the Free Ant Pass Dispenser (1:06:28)" was taken for "10/10 passes", which postponed the next visit by up to two hours.
- 1.22.1: After the game moves everyone to a new server, the macro claims a free hive after about a minute instead of gathering in the hub first. A quest is no longer put aside after one trip that never reached the field.
- 1.22.0: Windows of the game that open by accident, such as that of a bee, are closed: before every walk, at every reset and every few seconds while gathering. Settings page: Export Settings makes a folder with the settings, to paste into another Mk.39 Macro
- 1.21.21: A quest that was read twice in the log is no longer unpinned
- 1.21.20: No walk to a field when a bug is about to come back, which ended the gather after a second: the macro waits for it at the hive. The werewolf no longer interrupts gathering 30 seconds before the macro goes for it
- 1.21.19: A machine with a red sign is never taken for one that can be claimed (the Gingerbread House's striped awning looked like the E button), and times with Playtime behind them are read
- 1.21.18: The return time of Rhino Beetles is also read when the game writes the name on two lines, so no second walk is needed
- 1.21.17: Quests: when a giver's quest isn't found in the log as it was read last, the whole log is read again before the macro walks to the giver. Bugs: one more look at the time deep in the spider's cave
- 1.21.16: Quests: the macro goes straight to a quest in the long quest log instead of reading all of it each time (about 10 seconds instead of 40). The whole log is read every 10 minutes and after each visit to a quest giver
- 1.21.15: Inventory: when the game ignores the mouse wheel the macro notices it, tries again and goes through the list from the other end, so a planter isn't reported missing. At the end of the list it stops looking at once
- 1.21.14: Vicious Bee: when another player defeats it before the character gets there, it no longer counts as our own win, and the trip there is left out
- 1.21.13: Ladybugs in the Mushroom Field: no second walk when the bees defeated them on arrival
- 1.21.12: Vicious Bee: the search doesn't wait at the hive before every field, so all six fields fit into one night; the result is reported when the time runs out
- 1.21.11: Honey Wreath on the way home: the pollen is turned into honey first, and the walk back that could get stuck is gone
- 1.21.10: Werewolf: the macro waits for it a little longer, as it comes out of its cave
- 1.21.9: Bugs: the time until they're back is also read when it stands far away at the back of the field
- 1.21.8: Ladybugs and rhino beetles: no second walk when they were defeated on arrival or aren't back yet
- 1.21.7: Feature test: an empty test list goes on with normal play instead of stopping the macro
- 1.21.6: Gummy Beacon: the walk ends on its disc instead of a step in front of it
- 1.21.5: Quest givers: when the walk ends a step beside the disc, a few small steps around find it
- 1.21.4: Bugs the bees defeat on arrival count as defeated, and the time until they're back is read more reliably
- 1.21.3: Spiders, mantises, scorpions and the werewolf: when they aren't back yet, the macro reads the time the game shows for them, comes back then, and doesn't walk there a second time
- 1.21.2: Waiting for the bees: looks only at the place around the character, because tokens from festive gifts flying around the hive looked like bees
- 1.21.1: Waiting for the bees: the macro now sees at the hive whether they are awake, instead of waiting a fixed time. From far fields they need over 40 seconds, from near ones 26
- 1.21.0: After a reset or a death the bees sleep in the hive for up to 28 seconds. The macro now waits for them at the hive before it goes into a field, to a planter or to a fight
- 1.20.3: Discord bot: ?restart restarts the macro, ?PC restart the computer. All commands that act on the computer itself (send, click, upload, download, activate, minimize, close, restart, debug) need PC in front. Old commands are not carried out when the bot starts
- 1.20.2: Waiting times on signs: more ways of reading them, among them only the end of the second line, because Windows often left out the time on the sign of the Royal Jelly Dispenser
- 1.20.1: Gather page: the save icons are drawn by the macro, a disk in the colour of the buttons with lines in the colour of their text, instead of the blue and grey pictures
- 1.20.0: The macro is called Mk.39 Macro (its folder and exe keep their names) and has a new icon. The bar at the top of its windows is always black. The time on a machine's sign is also read when its colon isn't recognised. With a light background and dark boxes, the strip beside the Start button takes the full colour of the boxes, so that its text can be read
- 1.19.0: Claim times: a dispenser's time is saved the moment it is claimed and is kept when the macro is restarted. The macro checks that the claim worked, and reads the time left from the sign when a dispenser isn't ready. A visit that failed no longer counts as a claim: it tries again after 10 minutes, then less and less often. A dispenser that is more than an hour overdue has its saved time checked. With 10 Ant Passes the macro no longer walks there after every start
- 1.18.1: The window shows the Mark (such as Mark XVIII.I) instead of the version number, and the line at the bottom right is gone
- 1.18.0: The whole interface uses the font Agency FB (the font of Windows where it isn't installed). The page names at the side and at the top are larger and have a line in the highlight colour around their letters
- 1.17.0: The quest priority can be switched off on the Priority page or from Discord with `?priority disable` and `?priority enable`. Without it the macro does the quests in its usual order and leaves the pins alone; the list is kept
- 1.16.2: The walk to the Extreme Memory Match gets past the Beesmas palm tree and up the ledge of the board
- 1.16.1: Only the two highest quests of the priority list are pinned in the game, all others are unpinned (the game shows no more than two)
- 1.16.0: Appearance: the colours of the Start button and of the other buttons can be chosen as well. Boxes to type in, lists and title strips take a touch of the button colour, sliders follow the highlight colour, and the light at the top follows the background
- 1.15.0: Discord bot: `?quest "black bear"` shows what the quests of an NPC ask for and how far each step is. A quest's own name works too, and `?quest beesmas` shows all Beesmas quests. With more than 60 pages in the quest log its top wasn't reached, so the first quests were missing from the list and their pins stayed; now it scrolls until nothing moves. A quest that is too tall for the pins is passed over for the next one that fits
- 1.14.0: Discord bot: `?"black bear" 1` moves an NPC's quest to that place in the priority list, `?priority` shows the list. The AutoHotkey installer is gone: the exe holds AutoHotkey again and downloads nothing. A second window of the macro in another Windows session no longer stops or takes an update
- 1.13.0: A quest that makes no progress in a gather (cooldown, petals or any other reason) is skipped for an hour, and the next one in the priority list has its turn. Each Beesmas quest is judged by itself, and progress is read from the numbers, so small steps count too
- 1.12.1: The quest log is read several times faster, because it scrolls from quest to quest. A pin that isn't ticked at the first click is clicked again. Up to three quests are pinned
- 1.12.0: A Priority page under Quests: drag the quests into the order the macro should do them in. The macro gathers for the highest quest that has something to gather, and pins the highest ones in the game, as many as fit on the screen
- 1.11.4: Faster: the constant checks take about half to a quarter of the time, because they share one picture of the screen and no longer wait 100 ms for nothing. Walking needs less than half as much processor time
- 1.11.3: Beesmas Quests no longer asks Gummy Bear for a quest by itself: he only talks to visitors with the Gummy Mask or Gummy Boots
- 1.11.2: Reads the whole quest log also when it is very long, no longer takes 'Complete 99,999 Honey Conversion Links' for finished, and knows a Beesmas quest's giver when its title can't be read
- 1.11.1: Finds Stick Bug's disc wherever the cannon lands on his mushroom, and reaches Gummy Bear
- 1.11.0: Beesmas Quests goes to ten more quest givers: Bee Bear, Mother Bear, Panda Bear, Science Bear, Onett, Dapper Bear, Stick Bug, Robo Bear, Spirit Bear and Gummy Bear (one gumdrop per visit). It accepts their quests and hands them in
- 1.10.0: Hide small messages on the Status page: keeps the routine lines out of Discord. Errors, disconnects, deaths, finished quests and messages with a picture or a ping are still sent
- 1.9.3: Honey Wreath is collected every 30 minutes, not only when the character walks home from a field
- 1.9.2: Vicious Bee: the chat is also read as text, so a bee that was already defeated isn't fought for 5 minutes
- 1.9.1: Night is recognised on the snow of Beesmas too, so Vicious Bee isn't skipped any more
- 1.9.0: Control from Discord in bot mode: status, queue, quests, field, on and off, resume. Risky commands need your own user ID, and features that spend items need a yes. The status log says what is missing in the bot's setup. The Coconut Dispenser isn't tried a second time when the Coconut Crab is there
- 1.8.5: The way home from Rose no longer ends on the ramp beside the hives
- 1.8.4: The walk home finds the hive again after rushing past it: it looks back step by step. The way home from Rose goes round the Beesmas gift box
- 1.8.3: The time in a field no longer ends with an error, without going home properly, when the bag is too full for another round
- 1.8.2: Beesmas quests: the shortest step is done first, petals are collected when a quest asks for them, and a quest whose title was read in two ways counts once
- 1.8.1: A quest whose title was read in two ways counts once
- 1.8.0: Beesmas Quests on the Quests page: finds all Beesmas quests in the quest log, gathers and fights for them, hands them in, then switches the machine of the quest on, uses it once and reports whether it works. The List button shows the quests, their steps and what the macro does for each
- 1.7.0: Queue on the Status page: the next 5 tasks with their times, and an option to send them to Discord. The quest log is read once for all quest givers with the text recognition of Windows, which takes seconds instead of most of a minute
- 1.6.3: Quests are recognised again after the Beesmas 2026 update, which made their names smaller: the macro now reads the names with the text recognition of Windows
- 1.6.2: After the game moves everyone to a new server, the macro claims a hive again: a free hive's "Claim Hive" prompt no longer counts as our own hive
- 1.6.1: Blocked walks: the paths say how far a step usually gets, so that walls it should reach and long corridors don't count as blocked
- 1.6.0: Walks home notice when something is in the way: with a nearly empty bag the character resets at once, otherwise it steps aside and goes on. Can be turned off on the Trips page
- 1.5.6: The priority list window no longer covers the game: it closes at Start, and while the macro runs its button asks to pause or stop first
- 1.5.5: Stump Snail and Commando Chick: when the time limit is reached the macro moves on, instead of fighting a second full round
- 1.5.4: Mantis: keeps walking for the whole fight and in a wider square, instead of standing still after looking the other way
- 1.5.3: Walking home: when the hive is missed on the way along the platforms, it is looked for once more on the way back, instead of only from the corner
- 1.5.2: A reset while honey is still being made no longer walks away from the own hive. The window can no longer stay half drawn on a busy computer. Honey and Treat Dispenser no longer give an error while they are on cooldown. Tidier Advanced and manual planter pages.
- 1.5.1: A planter that isn't found in the inventory is looked for a second time, after zooming out: with the camera too close the list doesn't scroll.
- 1.5.0: Planters, Auto: keeps every nectar active. The next planter goes to the nectar that runs out first, one planter per nectar, and it is harvested before that nectar runs out. A planter that isn't in the inventory is left out for an hour, and a planter that was placed just before the macro closed is remembered.
- 1.4.23: Honey Dispenser is also found from the front, and Auto resets with a bag up to 10% after blooms
- 1.4.22: Honey Dispenser: doesn't walk past it while it isn't ready yet
- 1.4.21: Leaves a field after rounds with blooms instead of drifting off it, counts quest progress per round, keeps away from the field's edges, and finds the Honey Dispenser at the first try
- 1.4.20: Polar Bear's green petals are looked for in Clover instead of Pineapple
- 1.4.19: Goes to blooms up to the edges of the field
- 1.4.18: Goes only to blooms in the field it gathers in, and a quest without progress gets no extra rounds
- 1.4.17: Finds the way back to the hive's platform faster after walking past it
- 1.4.16: Hourly report: the numbers on the buff icons are read again (Haste, Focus, boosts, Bomb Combo, Balloon Blessing and others), which the game draws differently since December 2026. They were all counted as 1.
- 1.4.15: Walks no longer overshoot while Haste is active: the game draws the number on the Haste icon differently since December 2026, so every Haste counted as x1. The number is read again (x1 to x10), also when Melody stands before it.
- 1.4.14: More machines in one trip: from the Wealth Clock on to the Blueberry Dispenser, and from there through the portal to the Strawberry Dispenser, when they are ready. When a quest wants another field, the macro walks straight there from a neighbouring field, and it no longer walks home with an almost empty bag. Trips page. The red "not ready yet" sign is also recognised in front of something bright, such as at the Blueberry Dispenser.
- 1.3.13: Trips page with five new features. To Hive By can be Auto: a reset when the bag is almost empty, walking otherwise. The macro stays for another round when the bag is almost empty and nothing else is ready. Quests can take every gather, every second one, or leave petal steps out, and a quest without progress is put aside for an hour. The Treat Dispenser and Normal Memory Match, and the Honey Dispenser and Ant Pass, are done in one trip. The macro goes to blooms, bursts them and picks up the petals.
- 1.3.14: The walk home from Pine Tree lines up with the corner of the field first, because it often missed the cannon. The log says when the hive was not found, and how full the bag was.
- 1.2.13: The AutoHotkey download failed on Windows with error 12044. The website asks for a certificate that nobody has, and the download now answers that there is none.
- 1.2.12: Roblox settings the macro can't work with are corrected automatically: graphics quality, text size, Shift Lock switch, camera and movement mode, inverted camera, MicroProfiler and performance stats. Roblox closes once for this and the macro joins again. Switch it off under Settings, Correct its settings. The macro also no longer closes Roblox in another Windows account that is logged in at the same time.
- 1.1.12: AutoHotkey is no longer packed into the exe. When a computer doesn't have it, Diablo Macro.exe downloads it from www.autohotkey.com and checks that it is the published file.
- 1.0.12: The macro stays at the hive until the bag is empty. With 1.0.10 it could still leave after one second, because the hive's prompt goes away for a moment.
- 1.0.11: The cause of the quest misreadings: the quest log was sometimes read while it was still opening. A reading that isn't in the quest log's own colours is now taken again. For all quest givers.
- 1.0.10: All pollen is turned into honey before leaving the hive. A bag that was up to about 4% full counted as empty, and that pollen was lost at the next reset.
- 1.0.9: Leaving a quest field needs three readings of the quest log that agree, 5 seconds apart. Two readings one second apart (1.0.3) could still both be wrong. A picture of each such reading is kept in settings\diagnostics\quests.
- 1.0.8: Locked number boxes no longer get a bright white frame while the macro runs.
- 1.0.7: While the macro runs, boxes and buttons that Windows drew in white at a busy moment get their colours back within 5 seconds.
- 1.0.6: Updating closes the running macro first, because it keeps some pictures open. Paths and patterns you added or changed yourself are kept.
- 1.0.5: Paths written for Natro work too, not only patterns. The Pine Tree paths installed on 2026-12-23 would have stopped the macro with an error on the way to that field.
- 1.0.4: Walking home to hive 4, 5 or 6 goes straight there from most fields. Before, the macro first went to the ramp on the other side.
- 1.0.3: The quest log is read twice before leaving a quest field. One wrong reading made the macro walk home after 2 seconds.
- 1.0.2: After a reset the macro goes on as soon as the hive's prompt is seen, instead of always waiting 3 seconds or more.
- 1.0.1: A new version can be opened while the macro is still open. Before, unpacking stopped with an error.
- 1.0.0: first version, tested in the real game on 2026-12-23.

## Faster, with the same results
- `lib\Gdip_ImageSearch.ahk`: new search engine (C source in `lib\src`), 6 to 12 times faster. Screen pictures are read in place instead of being copied before every search.
- `lib\Walk.ahk`: the speed is read about 60 times a second instead of without a break, except in the last 30 ms, so the stopping point stays the same. The picture used for it is kept instead of being made again each time.
- `lib\ImageCache.ahk`: pictures looked for on screen are kept in memory instead of being read from disk each time.
- `submacros\backgroundDiablo.ahk`: the night check takes one picture of the screen instead of two.
- `lib\Gdip_All.ahk`: functions the macro doesn't use moved to `Gdip_Extra.ahk`, so the helper started for each walk has less to load. Patterns that need them still get them.

## Works with how Roblox draws text now
- `lib\TextSearch.ahk`: Roblox spaces letters differently than when Natro's pictures were made, so names, quests and prompts were no longer found. Words that don't match exactly are now found by their shape.
- After a reset, the hive is also recognised by the "To Make Honey, Collect Pollen" and "Make Honey" prompts.

## Fixed after playing in the real game
- Started in a server where no hive was claimed yet, the macro stood on a free hive and reset over and over, because it only claimed a hive after joining by itself. It now claims the free hive, or walks along the others until it finds its own or a free one.
- The macro no longer closes Roblox and restarts after about 90 seconds (messages between its scripts still used old names).
- Bosses and mobs: it stays until no living enemy is in view, instead of leaving after a fixed number of checks. At Pine Tree and Pineapple it keeps moving, because the Mantises killed a character standing still.
- Deaths are noticed. The "You died" message is see-through while it fades and was missed.
- No needless wait of up to 14 seconds before travelling (seconds and milliseconds were mixed up).
- Night is confirmed again: the game's night colours are slightly different now. A shadow by day is no longer taken for night, because most of the ground has to be dark.
- Memory matches: the number of chances is read again, and the macro goes on as soon as the board closes. Before, it clicked on for up to 50 seconds.
- A machine that shows its time left isn't visited a second time straight away.
- Routes corrected: Pepper, Sticker Stack, and the walk from Dandelion to the hive. Night Memory Match now goes round the list of names that stands there in winter.
- Vicious Bee: the lines in the game's chat are read again. The macro reads which field it is in and goes straight there, and it ignores lines from before the search.
- Commando Chick: a quick kill is noticed, and its loot is picked up.
- Sticker Stack: the boost time in its window is read again, and a machine that isn't ready is noticed (`lib\StackTime.ahk`).
- Sprinkler search (Drift Compensation, Stump Snail): no longer stops with an error during Beesmas, when there is more than one picture of the sprinkler.

## Safer
- `lib\InputGuard.ahk`: keys and clicks only go to Roblox. Before, they went to whichever window was in front.
- The message about Roblox settings closes by itself, because it covered the game.
- `modules\feature_test.ahk`: test runs that visit places one by one and save the results.

## Removed
- Coconut Crab, at D's request: its checkbox, fight and timer are gone.

## New look
- The icon is a picture D chose.
- Boxes have a clearer border and room below their title bar, nothing overlaps the titles any more, the tabs on the left use the full height, and the Christmas tree picture is gone.
- Steam-like window with tabs on the left (`lib\ui_theme.ahk`), and drop-downs drawn by the macro (`lib\ui_dropdown.ahk`).

## Renamed
- Everything named after Natro: the program, its files and functions (`nm_` is now `dm_`), settings file (`dm_config.ini`), images folder and logo. Patterns written for Natro still load.
- Natro's name stays where it has to: the copyright notices, the licence credit and links, the check for a running Natro Macro, copying its settings, the online Beesmas switch, and the Hive Builder export format.

## From BSS Macro
- The Appearance page, Check Game Detection, copying old settings, calmer reconnecting, and a script split by subject. Automatic updates, the contributors list and Natro's Discord and bug report links are removed.
