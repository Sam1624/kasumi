#!/usr/bin/env bash
# kasumi is installed by kasumi-installer now:
#   https://github.com/Sam1624/kasumi-installer
# This script stays so that old links keep working. It fetches the installer
# (get.sh checks the download against the release's checksums) and hands the
# arguments over: --dry-run, --yes and --lang work as before, and --uninstall
# becomes "kasumi uninstall".
set -euo pipefail

get=https://raw.githubusercontent.com/Sam1624/kasumi-installer/main/get.sh
cmd=install
if [[ ${1:-} == --uninstall ]]; then
    cmd=uninstall
    shift
fi

echo "kasumi: install.sh has been replaced by kasumi-installer, starting it"
if command -v kasumi >/dev/null && kasumi version >/dev/null 2>&1; then
    exec kasumi "$cmd" "$@"
fi
curl -fsSL "$get" | KASUMI_CMD=$cmd sh -s -- "$@"
