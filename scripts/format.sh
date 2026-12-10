#!/bin/sh
# Format QML with qmlformat (4-space indent).
# Usage: scripts/format.sh [files.qml…]  (no arguments: every file)
root=$(cd "$(dirname "$0")/.." && pwd)
qmlformat=$(command -v qmlformat || echo /usr/lib/qt6/bin/qmlformat)
cd "$root" || exit 1
if [ $# -eq 0 ]; then
    set -- $(find . -name '*.qml' -not -path './.claude/*' -not -path './.git/*')
fi
"$qmlformat" -i -w 4 "$@"
