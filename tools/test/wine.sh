#!/bin/bash
# source this: gives $WORK, "ahk 32|64 script args" and "exe path args" under Wine on an own virtual screen.
# Needs once: dpkg --add-architecture i386; apt-get update; apt-get install wine wine64 wine32:i386 xvfb imagemagick zip
TOOLS=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); SRC=$(dirname "$TOOLS"); WORK=${WORK:-/tmp/mk39-test}; SCREEN=${SCREEN:-:93}
mkdir -p "$WORK/home"
# Wine aborts with the container's own environment, and every check "passes" without a screen: so a clean one with a screen
W() { env -i PATH="$PATH" HOME="$WORK/home" DISPLAY=$SCREEN WINEPREFIX="$WORK/wine" WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" LANG=C.UTF-8 "$@"; }
WINE=$(ls /usr/lib/wine/wine /usr/lib/wine/wine64 2>/dev/null | head -1)
[ -n "$WINE" ] || { echo "Wine is missing, see tools/README.md"; exit 2; }
if ! [ -e "/tmp/.X11-unix/X${SCREEN#:}" ]; then Xvfb $SCREEN -screen 0 1920x1080x24 >/dev/null 2>&1 & sleep 2; fi
[ -e "/tmp/.X11-unix/X${SCREEN#:}" ] || { echo "No virtual screen"; exit 2; }
[ -d "$WORK/wine/drive_c/windows/syswow64" ] || { W "$WINE" wineboot -i >/dev/null 2>&1; W wineserver -w 2>/dev/null; }
ahk() { local bits=$1; shift; W timeout ${LIMIT:-90} "$WINE" "$SRC/submacros/AutoHotkey$bits.exe" /ErrorStdOut=UTF-8 "$@"; }
exe() { W timeout ${LIMIT:-90} "$WINE" "$@"; }
winpath() { echo "Z:${1//\//\\}"; }
stopwine() { W wineserver -k 2>/dev/null; }
