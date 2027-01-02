#!/bin/sh
# Login screen for greetd. Run as your normal user, it asks for sudo itself.
#
#   preview [FILE]      show it in a window (password: demo), optionally with FILE
#                       as the background; changes nothing in the system
#   install             copy it to /usr/share/kasumi-greeter; also updates it
#   background [FILE…]  add videos, GIFs or images and use the first one;
#                       "none" for the scene of the theme, nothing to list them,
#                       "--remove NAME…" to take some out (Settings → Lock does all this too)
#   theme [ID]          use a theme; nothing to list them
#   sync                copy the current colours, avatar and language again
#   test                run it with the real greetd on tty8, next to the current DM
#   keyring             unlock KWallet / GNOME Keyring at login
#   enable              use it instead of the current display manager
#   disable             go back to the previous display manager
#   status              what is installed and enabled
#   uninstall           remove everything `install` added
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
share=/usr/share/kasumi-greeter
etc=/etc/kasumi-greeter
cache=/var/cache/kasumi-greeter
# Settings and backgrounds: owned by you, readable by the login screen
data=/var/lib/kasumi-greeter
dm_link=/etc/systemd/system/display-manager.service
dropin=/etc/systemd/system/greetd.service.d/kasumi-tty1.conf
unit=kasumi-greeter-test

die() { echo "greeter: $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
installed() { [ -f "$share/greeter.qml" ] && [ -f "$data/config.json" ]; }
current_dm() { basename "$(readlink "$dm_link" 2>/dev/null || echo none)"; }
# The user greetd runs the login screen as: "greeter" on Arch, "_greetd" on Debian and Ubuntu
greeter_user() {
    for u in greeter _greetd; do
        if getent passwd "$u" >/dev/null; then echo "$u"; return 0; fi
    done
    return 1
}

[ "$(id -u)" -ne 0 ] || die "run it as your normal user, not as root"

need_install() { installed || die "not installed, run: scripts/greeter.sh install"; }

# Write a config value: set_config KEY VALUE [--if-new]
# "_changed" lets the login screen see that a choice made there is out of date.
set_config() {
    python3 - "$data/config.json" "$@" <<'PY'
import json, os, sys, time
path, key, value, *flags = sys.argv[1:]
data = json.load(open(path, encoding="utf-8"))
if flags and data.get(key) == value:
    sys.exit()
data[key] = value
data.setdefault("_changed", {})[key] = int(time.time() * 1000)
with open(path + ".part", "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=4)
    f.write("\n")
os.chmod(path + ".part", 0o644)
os.replace(path + ".part", path)
PY
}

get_config() {
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1], encoding="utf-8")).get(sys.argv[2], ""))' "$data/config.json" "$1"
}

# Copy a file so that the login screen can read it: put SOURCE TARGET
put() {
    if cmp -s "$1" "$2"; then return; fi
    cp --reflink=auto "$1" "$2.part"
    chmod 644 "$2.part"
    mv -f "$2.part" "$2"
}

# Keyboard layout and monitors of the running Hyprland as Lua
local_lua() {
    python3 <<'PY'
import json, subprocess

def hypr(*args):
    try:
        return json.loads(subprocess.run(["hyprctl", *args, "-j"], capture_output=True, text=True).stdout)
    except (OSError, ValueError):
        return None

def text(name):
    return str((hypr("getoption", name) or {}).get("str") or "").replace("[[EMPTY]]", "").strip()

q = lambda s: json.dumps(s, ensure_ascii=False)
print("-- Keyboard and monitors for the login screen, same syntax as your Hyprland config.")
print("-- Created once by scripts/greeter.sh, never overwritten.")
print("hl.config({ input = {")
print(f"\tkb_layout = {q(text('input:kb_layout').replace(' ', '') or 'us')},")
print(f"\tkb_variant = {q(text('input:kb_variant'))},")
print(f"\tkb_options = {q(text('input:kb_options'))},")
print("} })")
for m in hypr("monitors") or []:
    print(f'hl.monitor({{ output = {q(m["name"])}, mode = "{m["width"]}x{m["height"]}@{m["refreshRate"]:.2f}",'
          f' position = "{m["x"]}x{m["y"]}", scale = {m["scale"]:g} }})')
PY
}

# Avatar path and language chosen in the shell
shell_setting() {
    python3 - "$1" "$root/config/user.json" "${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/state.json" <<'PY'
import json, os, sys
key, *files = sys.argv[1:]
value = ""
for path in files:
    try:
        value = json.load(open(path, encoding="utf-8")).get(key) or value
    except (OSError, ValueError):
        pass
print(os.path.expanduser(value))
PY
}

sync() {
    # The shell calls this on every change, installed or not
    if [ "${1:-}" = --quiet ]; then
        if ! installed || [ ! -w "$data" ]; then return 0; fi
    fi
    need_install
    colors=${XDG_CACHE_HOME:-$HOME/.cache}/wallust/colors.json
    if [ -f "$colors" ]; then put "$colors" "$data/colors.json"; fi
    avatar=$(shell_setting avatarPath)
    if [ -f "$avatar" ]; then
        put "$avatar" "$data/avatar"
        set_config avatar avatar --if-new
    fi
    language=$(shell_setting language)
    if [ -n "$language" ]; then set_config language "$language" --if-new; fi
    [ "${1:-}" = --quiet ] || echo "Colours, avatar and language copied."
}

install_() {
    missing=
    for c in qs:quickshell start-hyprland:hyprland greetd:greetd agreety:greetd-agreety python3:python; do
        have "${c%%:*}" || missing="$missing ${c#*:}"
    done
    [ -z "$missing" ] || die "missing packages:$missing
  Arch: sudo pacman -S$missing
  Ubuntu: run install.sh and tick the login screen"
    guser=$(greeter_user) || die "there is no 'greeter' or '_greetd' user, the greetd package should create it"

    # Files in the repository may be private to you, the greeter user has to read them
    sudo rm -rf "$share.new"
    sudo install -d "$share.new"
    tar -C "$root" -cf - --exclude=config/user.json --exclude=__pycache__ \
        greeter.qml greeter components config i18n services state theme modules/greeter modules/lock LICENSE |
        sudo tar -C "$share.new" -xf - --no-same-owner
    sudo chown -R root:root "$share.new"
    sudo chmod -R u=rwX,go=rX "$share.new"
    sudo sed -i "s/^user = .*/user = \"$guser\"/" "$share.new/greeter/greetd.toml"
    sudo rm -rf "$share"
    sudo mv "$share.new" "$share"

    sudo install -d "$etc"
    sudo install -d -o "$guser" -g "$(id -gn "$guser")" -m700 "$cache"
    sudo install -d -o "$(id -un)" -g "$(id -gn)" -m755 "$data" "$data/backgrounds" "$data/themes"
    if [ ! -f "$etc/local.lua" ]; then
        tmp=$(mktemp)
        local_lua >"$tmp"
        sudo install -m644 "$tmp" "$etc/local.lua"
        rm -f "$tmp"
    fi
    if [ ! -f "$data/config.json" ]; then
        if [ -f "$etc/config.json" ]; then
            # Settings of the first version lived in /etc and needed sudo
            for f in "$etc"/media/background.*; do
                if [ -f "$f" ]; then put "$f" "$data/backgrounds/${f##*/}"; fi
            done
            sed 's|"media/background\.|"backgrounds/background.|; s|"media/avatar"|"avatar"|' "$etc/config.json" >"$data/config.json"
            sudo rm -rf "$etc/config.json" "$etc/colors.json" "$etc/media"
        else
            cp "$root/greeter/config.example.json" "$data/config.json"
            set_config defaultUser "$(id -un)"
        fi
        chmod 644 "$data/config.json"
    fi
    sync
    check
    echo "Installed. The display manager has not been changed (now: $(current_dm))."
    echo "Next: scripts/greeter.sh background FILE, then test and enable."
}

# Would Hyprland accept the login screen's config?
check() {
    out=$(Hyprland --verify-config --config "$share/greeter/hyprland.lua" 2>&1) || {
        printf '%s\n' "$out" | tail -n 15
        die "Hyprland rejects the config, see above ($etc/local.lua is included)"
    }
}

background() {
    need_install
    if [ $# -eq 0 ]; then
        now=$(get_config background)
        echo "Backgrounds in $data/backgrounds (* = set):"
        for f in "$data"/backgrounds/*; do
            [ -f "$f" ] || continue
            if [ "backgrounds/${f##*/}" = "$now" ]; then echo "  * ${f##*/}"; else echo "    ${f##*/}"; fi
        done
        return
    fi
    if [ "$1" = none ]; then
        set_config background ""
        echo "Background: the scene of the theme."
        return
    fi
    if [ "$1" = --remove ]; then
        shift
        now=$(get_config background)
        for name in "$@"; do
            name=${name##*/}
            [ -f "$data/backgrounds/$name" ] || die "no such background: $name"
            rm -f "$data/backgrounds/$name"
            echo "Removed: $name"
            if [ "backgrounds/$name" = "$now" ]; then
                set_config background ""
                echo "Background: the scene of the theme."
            fi
        done
        return
    fi
    first=
    for file in "$@"; do
        # A name from the list is fine too
        if [ ! -f "$file" ] && [ -f "$data/backgrounds/$file" ]; then file=$data/backgrounds/$file; fi
        [ -f "$file" ] || die "no such file: $file"
        case $(printf '%s' "${file##*.}" | tr '[:upper:]' '[:lower:]') in
            mp4 | webm | mkv | mov | m4v | avi | gif | png | jpg | jpeg | webp) ;;
            *) die "unsupported format: $file" ;;
        esac
        put "$file" "$data/backgrounds/${file##*/}"
        : "${first:=${file##*/}}"
        echo "Added: ${file##*/}"
    done
    set_config background "backgrounds/$first"
    echo "Background: $first. The others can be picked on the login screen."
}

theme() {
    need_install
    if [ $# -eq 0 ]; then
        now=$(get_config theme)
        echo "Themes (* = set):"
        for id in auto $(for f in "$root"/greeter/themes/*.json "$data"/themes/*.json; do [ -f "$f" ] && basename "$f" .json; done | sort -u); do
            if [ "$id" = "${now:-auto}" ]; then echo "  * $id"; else echo "    $id"; fi
        done
        return
    fi
    [ "$1" = auto ] || [ -f "$root/greeter/themes/$1.json" ] || [ -f "$data/themes/$1.json" ] || die "no such theme: $1"
    set_config theme "$1"
    echo "Theme: $1"
}

preview() {
    have qs || die "quickshell is not installed"
    if [ -n "${1:-}" ]; then
        [ -f "$1" ] || die "no such file: $1"
        KASUMI_GREETER_BACKGROUND=$(realpath "$1")
        export KASUMI_GREETER_BACKGROUND
    fi
    dir=$(mktemp -d)
    python3 "$root/greeter/fake-greetd.py" "$dir/greetd.sock" &
    fake=$!
    trap 'kill "$fake" 2>/dev/null; rm -rf "$dir"' EXIT
    trap 'exit 130' INT TERM
    i=0
    while [ ! -S "$dir/greetd.sock" ] && [ $i -lt 30 ]; do sleep 0.1; i=$((i + 1)); done
    echo "Preview: password \"demo\", Esc closes. Nothing is really started."
    # Its own copy of the state, so that nothing picked here reaches the shell
    thumbs=${XDG_CACHE_HOME:-$HOME/.cache}/kasumi-greeter/thumbs
    mkdir -p "$dir/state/quickshell" "$dir/cache"
    cp "${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/state.json" "$dir/state/quickshell/" 2>/dev/null || true
    if [ -n "${KASUMI_GREETER_DATA:-}" ]; then
        :
    elif installed; then
        KASUMI_GREETER_DATA=$data
    else
        KASUMI_GREETER_DATA=$dir/data
        mkdir -p "$dir/data"
        cp "$root/greeter/config.example.json" "$dir/data/config.json"
        cp "${XDG_CACHE_HOME:-$HOME/.cache}/wallust/colors.json" "$dir/data/" 2>/dev/null || true
    fi
    export KASUMI_GREETER_DATA
    sh "$root/greeter/thumbs.sh" "$KASUMI_GREETER_DATA" "$thumbs" &
    KASUMI_GREETER_PREVIEW=1 GREETD_SOCK="$dir/greetd.sock" \
        XDG_STATE_HOME="$dir/state" XDG_CACHE_HOME="$dir/cache" \
        KASUMI_GREETER_STATE="$dir/last.json" KASUMI_GREETER_THUMBS="$thumbs" \
        qs -p "$root/greeter.qml"
}

# Is this user logged in to a graphical session anywhere?
in_desktop() {
    for s in $(loginctl show-user "$(id -un)" -p Sessions --value); do
        info=$(loginctl show-session "$s" -p Type -p State 2>/dev/null | tr '\n' ' ')
        case $info in
            *State=closing*) ;;
            *Type=wayland* | *Type=x11*) return 0 ;;
        esac
    done
    return 1
}

test_() {
    need_install
    check
    if systemctl -q is-active "$unit"; then die "already running, stop it: sudo systemctl stop $unit"; fi
    dry=
    # Two graphical sessions of one user get in each other's way: from a running
    # session only the screen and the password are checked
    if in_desktop; then
        dry="env KASUMI_GREETER_DRY=1 "
    fi
    sed "s/^vt = .*/vt = 8/; s/^command = \"/&$dry/" "$share/greeter/greetd.toml" | sudo tee "$etc/greetd-test.toml" >/dev/null
    echo "Opening the login screen on tty8."
    echo "  back to this session:  Ctrl+Alt+F1 … F3"
    echo "  stop the test:         sudo systemctl stop $unit"
    if [ -n "$dry" ]; then
        echo "You are logged in to a desktop, so the password is checked but no session is started."
        echo "For a complete login, log out first and run this from a TTY (Ctrl+Alt+F3)."
    fi
    # A unit of its own, so that logind gives the greeter a proper session
    sudo systemd-run --quiet --collect --unit="$unit" -p KeyringMode=shared -p SendSIGHUP=yes \
        greetd --config "$etc/greetd-test.toml"
}

keyring() {
    pam=/etc/pam.d/greetd
    [ -f "$pam" ] || die "$pam not found"
    tmp=$(mktemp)
    awk '
        { line[NR] = $0 }
        /^-?auth/ { auth = NR }
        END {
            for (i = 1; i <= NR; i++) {
                print line[i]
                if (i == auth) for (m in want) print "-auth      optional     " m
            }
            for (m in want) print "-session   optional     " m "  auto_start"
        }
        BEGIN {
            split("pam_gnome_keyring.so pam_kwallet5.so", names, " ")
            for (i in names) want[names[i]] = 1
        }
        { for (m in want) if (index($0, m)) delete want[m] }' "$pam" >"$tmp"
    if cmp -s "$pam" "$tmp"; then
        echo "Already set up in $pam."
    else
        [ -f "$pam.before-kasumi" ] || sudo cp "$pam" "$pam.before-kasumi"
        sudo install -m644 "$tmp" "$pam"
        echo "Added to $pam (the old file is $pam.before-kasumi)."
    fi
    rm -f "$tmp"
}

enable_() {
    need_install
    check
    if [ -f /etc/greetd/config.toml ] && ! grep -q kasumi-greeter /etc/greetd/config.toml; then
        sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.before-kasumi
    fi
    sudo install -Dm644 "$share/greeter/greetd.toml" /etc/greetd/config.toml
    # The login screen is on tty1. Arch's greetd.service already makes room
    # there, Debian's and Ubuntu's expect tty7 and leave the text login on tty1.
    if ! systemctl show -p Conflicts --value greetd.service | grep -qw getty@tty1.service; then
        printf '[Unit]\nConflicts=getty@tty1.service\nAfter=getty@tty1.service\n' |
            sudo install -Dm644 /dev/stdin "$dropin"
        sudo systemctl daemon-reload
    fi
    old=$(current_dm)
    if [ "$old" != greetd.service ]; then
        echo "$old" | sudo tee "$etc/previous-dm" >/dev/null
        # The link itself too: on Ubuntu it points at gdm3.service, an alias,
        # and enabling that would enable gdm.service instead
        readlink "$dm_link" 2>/dev/null | sudo tee "$etc/previous-dm-link" >/dev/null
        if [ "$old" != none ]; then sudo systemctl disable "$old"; fi
    fi
    if ! sudo systemctl enable greetd.service; then
        if [ "$old" != none ]; then sudo systemctl enable "$old"; fi
        die "could not enable greetd, $old is back"
    fi
    echo "The login screen is used from the next boot. To go back: scripts/greeter.sh disable"
}

disable_() {
    old=$(cat "$etc/previous-dm" 2>/dev/null || echo none)
    if [ "$(current_dm)" = greetd.service ]; then sudo systemctl disable greetd.service; fi
    if [ -f /etc/greetd/config.toml.before-kasumi ]; then
        sudo mv /etc/greetd/config.toml.before-kasumi /etc/greetd/config.toml
    fi
    if [ -f "$dropin" ]; then sudo rm -f "$dropin" && sudo systemctl daemon-reload; fi
    link=$(cat "$etc/previous-dm-link" 2>/dev/null || true)
    if [ -n "$link" ] && [ -e "$link" ]; then
        sudo ln -sfn "$link" "$dm_link" && sudo systemctl daemon-reload
    elif [ "$old" != none ]; then
        sudo systemctl enable "$old"
    fi
    echo "Display manager from the next boot: $(current_dm)"
}

status() {
    if installed; then echo "installed:        yes ($share)"; else echo "installed:        no"; fi
    echo "display manager:  $(current_dm)"
    if installed; then echo "settings:         $data/config.json, $etc/local.lua"; fi
    if systemctl -q is-active "$unit"; then echo "test on tty8:     running"; fi
}

uninstall() {
    if [ "$(current_dm)" = greetd.service ] && grep -qs kasumi-greeter /etc/greetd/config.toml; then disable_; fi
    if [ -f /etc/pam.d/greetd.before-kasumi ]; then sudo mv /etc/pam.d/greetd.before-kasumi /etc/pam.d/greetd; fi
    sudo rm -rf "$share" "$etc" "$cache" "$data"
    echo "Removed. The greetd package itself was left alone."
}

case ${1:-} in
    preview) shift; preview "$@" ;;
    install) install_ ;;
    background) shift; background "$@" ;;
    theme) shift; theme "$@" ;;
    sync) shift; sync "$@" ;;
    test) test_ ;;
    keyring) keyring ;;
    enable) enable_ ;;
    disable) disable_ ;;
    status) status ;;
    uninstall) uninstall ;;
    *) sed -n '2,/^set -eu/{/^#/s/^# \{0,1\}//p}' "$0"; exit 1 ;;
esac
