# Mk.39 Macro

A macro for Bee Swarm Simulator (Roblox) on Windows 10 and 11, made by D and Claude.

## Start
1. Close any other macro for the game. Two macros would fight over the mouse and keyboard.
2. Open Roblox and join Bee Swarm Simulator.
3. Double-click `Diablo Macro.exe` (or `START.bat` in this folder).
4. AutoHotkey 2.0.12, which the macro runs on, is in the `submacros` folder. Nothing has to be installed or downloaded.
5. Go through **Settings** and **Gather**, then press **Start** (F1). Pause is F2, Stop is F3.

Before the first run, open **Tools > Check Game Detection** while standing at your hive. It only looks at the screen and tells you whether the macro can see the game.

## Settings to check
- Movement speed, number of bees, hive slot and sprinkler on the Settings page. They aren't read from the game.
- **Export Settings** makes a folder beside `Diablo Macro.exe` with your settings and your own patterns and paths. Paste what is in it into the `app` folder of another Mk.39 Macro, the same Mark or a later one, while that macro is closed. You choose whether Discord details and private server links come along.

## Good to know
- The macro only presses keys and clicks while Roblox is in front. Don't lay other windows over the game: it can't see through them.
- It asks for Roblox's lowest graphics quality.
- It works out the ways to fields, planters and machines by itself. A file of your own in `paths` (such as `gtf-rose.ahk`) is used instead, and a pattern of your own goes in `patterns`.

## Testing
Put a list of steps in `settings\test_plan.txt` and press Start, and the macro visits each place and saves pictures and results instead of running normally. The steps are explained at the top of `modules\feature_test.ahk`.

## Folders
- `submacros` start file and helper scripts
- `modules` the macro itself, one file per subject
- `lib`, `dm_image_assets` shared code, ways, gather patterns and pictures
- `settings` created on first start: your settings, log, and detection reports in `settings\diagnostics`. It can contain your Discord webhook, so don't share this folder.

## Work of others
See `NOTICES.md`.
