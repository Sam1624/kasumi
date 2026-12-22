#!/bin/sh
# Print what the login screen can offer, tab-separated:
#   user        <login> <full name>
#   session     <id> <name> <DesktopNames, colon-separated> <Exec>
#   theme       <id> <JSON on one line>
#   background  <path inside the data folder>
#
#   list.sh THEMES_DIR DATA_DIR
themes=$1
data=$2

min=$(awk '$1 == "UID_MIN" { print $2 }' /etc/login.defs 2>/dev/null)
max=$(awk '$1 == "UID_MAX" { print $2 }' /etc/login.defs 2>/dev/null)
getent passwd | awk -F: -v min="${min:-1000}" -v max="${max:-60000}" '
    $3 >= min && $3 <= max && $7 !~ /(nologin|false)$/ {
        split($5, gecos, ",")
        printf "user\t%s\t%s\n", $1, gecos[1]
    }'

seen=" "
for dir in /usr/local/share/wayland-sessions /usr/share/wayland-sessions; do
    for file in "$dir"/*.desktop; do
        [ -f "$file" ] || continue
        id=$(basename "$file" .desktop)
        case $seen in *" $id "*) continue ;; esac
        seen="$seen$id "
        try=$(awk -F= '/^\[/ { on = $0 == "[Desktop Entry]" } on && $1 == "TryExec" { print $2; exit }' "$file")
        [ -z "$try" ] || command -v "$try" >/dev/null 2>&1 || continue
        awk -v id="$id" '
            /^\[/ { on = $0 == "[Desktop Entry]"; next }
            !on { next }
            /^Name=/ { name = substr($0, 6) }
            /^Exec=/ { cmd = substr($0, 6) }
            /^DesktopNames=/ { names = substr($0, 14) }
            /^(Hidden|NoDisplay)=true/ { hidden = 1 }
            END {
                gsub(/;+$/, "", names); gsub(/;/, ":", names)
                if (!hidden && cmd != "") printf "session\t%s\t%s\t%s\t%s\n", id, name, names, cmd
            }' "$file"
    done
done

for file in "$themes"/*.json "$data"/themes/*.json; do
    [ -r "$file" ] || continue
    id=$(basename "$file" .json)
    # The user's own theme replaces the built-in one
    [ "$file" = "$data/themes/$id.json" ] || [ ! -r "$data/themes/$id.json" ] || continue
    printf 'theme\t%s\t%s\n' "$id" "$(tr -d '\n\r\t' <"$file")"
done

for file in "$data"/backgrounds/*; do
    [ -f "$file" ] && [ -r "$file" ] || continue
    case $file in
        *.[mM][pP]4 | *.[wW][eE][bB][mM] | *.[mM][kK][vV] | *.[mM][oO][vV] | *.[mM]4[vV] | *.[aA][vV][iI] | \
            *.[gG][iI][fF] | *.[pP][nN][gG] | *.[jJ][pP][gG] | *.[jJ][pP][eE][gG] | *.[wW][eE][bB][pP])
            printf 'background\tbackgrounds/%s\n' "${file##*/}"
            ;;
    esac
done | sort -V
