# Diablo Macro

A macro for Bee Swarm Simulator (Roblox) on Windows. It is an optimised version of BSS Macro, which was built from Natro Macro v1.1.2 by the Natro Team.

## Start
1. Close Natro Macro and BSS Macro. Two macros would fight over the mouse and keyboard, so Diablo Macro won't start while one of them is running.
2. Open Roblox and join Bee Swarm Simulator.
3. Double-click `Diablo Macro.exe` (or `START.bat` in this folder).
4. AutoHotkey 2.0.12, which the macro runs on, is in the `submacros` folder. Nothing has to be installed or downloaded.
5. Go through **Settings** and **Gather**, then press **Start** (F1). Pause is F2, Stop is F3.

Before the first run, open **Tools > Check Game Detection** while standing at your hive. It only looks at the screen and tells you whether the macro can see the game.

## Settings to check
- Movement speed is set to 28 and hive bees to 45.
- Hive slot (6) and sprinkler (Supreme) are Natro's standard values, not read from the game. Check both.
- **Copy Old Settings** on the Settings page copies fields, planters and Discord settings from a Natro Macro or BSS Macro folder. It leaves movement speed, bees, hive slot, sprinkler and colours alone.
- **Export Settings** on the Settings page makes a folder beside `Diablo Macro.exe` with your settings and your own patterns and paths. Paste what is in it into the `app` folder of another Mk.39 Macro, the same Mark or a later one, while that macro is closed. You choose whether Discord details and private server links come along.

## Look
The window looks like Steam's: tabs down the left, Start, Pause and Stop at the top. The **Appearance** page has three themes (Steam, Charcoal, Paper), colours you can change, and a background image from your PC. The image stays where it is; only its location is saved. Drop-downs and arrows follow the colours you choose.

## Good to know
- The macro only presses keys and clicks while Roblox is in front. Don't lay other windows over the game: it can't see through them.
- It asks for Roblox's lowest graphics quality. The message about that closes by itself after 15 seconds.

## Testing
Put a list of steps in `settings\test_plan.txt` and press Start, and the macro visits each place and saves pictures and results instead of running normally. The steps are explained at the top of `modules\feature_test.ahk`.

## Folders
- `submacros` start file and helper scripts
- `modules` the macro itself, one file per subject
- `lib`, `paths`, `patterns`, `dm_image_assets` shared code, routes, gather patterns and images
- `settings` created on first start: your settings, log, and detection reports in `settings\diagnostics`. It can contain your Discord webhook, so don't share this folder.

## Licence
GNU GPL v3, the same as Natro Macro (see `LICENSE.md`). Use and change it freely. If you give it to someone else, keep the licence and the credit to the Natro Team, and include the source.

Original: https://github.com/NatroTeam/NatroMacro
