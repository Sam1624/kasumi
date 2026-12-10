#!/bin/sh
# Lock the screen through Quickshell and wait until the lock is in place
# (matters for swayidle before-sleep). Falls back to hyprlock if the shell does not answer.
if qs ipc call lock lock >/dev/null 2>&1; then
    i=0
    while [ $i -lt 30 ]; do
        [ "$(qs ipc call lock isLocked 2>/dev/null)" = "true" ] && exit 0
        sleep 0.1
        i=$((i + 1))
    done
    exit 0
fi
exec hyprlock
