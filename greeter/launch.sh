#!/bin/sh
# Started by greetd as the "greeter" user: runs the login screen in a minimal
# Hyprland. If that fails twice, falls back to agreety, a plain text login, so
# a broken update never leaves the machine without a way in.
share=$(cd "$(dirname "$0")/.." && pwd)
data=/var/lib/kasumi-greeter
cache=/var/cache/kasumi-greeter

# greetd starts the greeter with an almost empty environment
# agreety is in /usr/sbin on Debian and Ubuntu
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin
if [ -r /etc/locale.conf ]; then
    set -a
    # shellcheck disable=SC1091
    . /etc/locale.conf
    set +a
fi

# The greeter user has no home of its own
export XDG_CACHE_HOME=$cache XDG_STATE_HOME=$cache/state XDG_DATA_HOME=$cache/data XDG_CONFIG_HOME=$cache/config
export KASUMI_GREETER_DATA=$data
export KASUMI_GREETER_THUMBS=$cache/thumbs
export KASUMI_GREETER_STATE=$cache/last.json
export KASUMI_GREETER_MARK=$cache/started
export KASUMI_GREETER_SHARE="$share"
export QT_QPA_PLATFORM=wayland QS_NO_RELOAD_POPUP=1
# Qt would start xdg-desktop-portal for the greeter user, and its Hyprland
# backend crashes when the login screen closes (Ubuntu then reports it)
export QT_NO_XDG_DESKTOP_PORTAL=1

umask 077
mkdir -p "$cache/state" "$cache/data" "$cache/config"
# The palette comes from the theme, so the shell's own colour file must not be here
rm -rf "$cache/wallust"
sh "$share/greeter/thumbs.sh" "$data" "$KASUMI_GREETER_THUMBS" &

for try in 1 2; do
    rm -f "$KASUMI_GREETER_MARK"
    systemd-cat -t kasumi-greeter start-hyprland -- --config "$share/greeter/hyprland.lua"
    # Written by the login screen once greetd has accepted the session
    [ -e "$KASUMI_GREETER_MARK" ] && exit 0
    echo "login screen closed without a login, attempt $try" | systemd-cat -t kasumi-greeter -p err
done

cat <<'MSG'

The graphical login screen did not start, this is the text login.
  Desktop:  uwsm start hyprland.desktop   (or: start-hyprland)
  Log:      journalctl -b -t kasumi-greeter

MSG
# shellcheck disable=SC2016  # expanded later, in the user session
exec agreety --cmd '"${SHELL:-/bin/sh}" -l'
