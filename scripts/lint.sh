#!/bin/sh
# Run qmllint. Quickshell builds the qs.* modules at runtime, so a temporary
# import tree with a qmldir per directory is generated here.
# Usage: scripts/lint.sh [files.qml…]  (no arguments: every file)
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
qmllint=$(command -v qmllint || echo /usr/lib/qt6/bin/qmllint)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for dir in $(cd "$root" && find . -name '*.qml' -not -path './.claude/*' -not -path './.git/*' -printf '%h\n' | sort -u); do
    d=${dir#./}
    [ "$d" = "." ] && continue
    mod="qs.$(echo "$d" | tr '/' '.')"
    out="$tmp/qs/$d"
    mkdir -p "$out"
    echo "module $mod" > "$out/qmldir"
    for f in "$root/$d"/*.qml; do
        name=$(basename "$f" .qml)
        ln -sf "$f" "$out/$name.qml"
        if grep -q '^pragma Singleton' "$f"; then
            echo "singleton $name 1.0 $name.qml" >> "$out/qmldir"
        else
            echo "$name 1.0 $name.qml" >> "$out/qmldir"
        fi
    done
done

if [ $# -eq 0 ]; then
    set -- $(cd "$root" && find . -name '*.qml' -not -path './.claude/*' -not -path './.git/*')
fi

# Lint the copies in the temporary tree, where each directory has a qmldir
# listing its singletons. shell.qml at the root is linted in place.
files=""
for f in "$@"; do
    f=${f#./}
    case "$f" in
        */*) files="$files $tmp/qs/$f" ;;
        *) files="$files $root/$f" ;;
    esac
done

cd "$root"
# shellcheck disable=SC2086
"$qmllint" -I "$tmp" -I /usr/lib/qt6/qml \
    --unqualified disable --missing-property warning --import warning \
    $files 2>&1 | sed "s|$tmp/qs/||g"
exit "${PIPESTATUS:-0}"
