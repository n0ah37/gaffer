#!/bin/sh
# launchd runs this in place of Siri AI, with Siri AI's own command line as arguments. It decides at every start
# whether to load the patch, then becomes Siri AI. After a crash with the patch loaded, Siri AI starts without it
# and stays that way until `gaffer on`.
here=$(cd "$(dirname "$0")" && pwd)
state="$here/state"
lib="$here/bin/gaffer.dylib"
now=$(date +%s)

if [ -f "$state/patched_since" ] && [ ! -f "$state/crashed" ]; then
    ended=$(launchctl print "gui/$(id -u)/com.apple.campo" | sed -n 's/^\tlast terminating signal = //p')
    ran=$((now - $(cat "$state/patched_since")))
    case "$ended" in
        "" | Terminated*) ;;
        Killed*) [ "$ran" -lt 60 ] && crash=1 ;;
        *) crash=1 ;;
    esac
    if [ -n "$crash" ]; then
        echo "$(date '+%F %T') Siri AI ended after ${ran}s with the patch loaded: $ended" | tee -a "$state/log" > "$state/crashed"
        osascript -e 'display notification "Siri AI crashed, so the search bar runs unpatched. Turn the patch back on with: gaffer on" with title "Gaffer"' > /dev/null 2>&1 &
    fi
fi

if [ -f "$lib" ] && [ -s "$state/features" ] && [ ! -f "$state/crashed" ]; then
    echo "$now" > "$state/patched_since"
    export DYLD_INSERT_LIBRARIES="$lib"
    export GAFFER="$(cat "$state/features")"
else
    rm -f "$state/patched_since"
fi
exec "$@"
