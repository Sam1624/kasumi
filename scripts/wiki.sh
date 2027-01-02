#!/bin/sh
# Publish wiki/ to the GitHub wiki of the public repository.
#
#   scripts/wiki.sh            publish (release.sh runs it after a release)
#   scripts/wiki.sh --dry-run  only build the pages into a folder and say where
#
# Pages in wiki/ link with relative paths, so they read well in the repository
# too: ../docs/x.webp becomes a file on main, Page.md a wiki page.
set -eu
cd "$(dirname "$0")/.."

die() { echo "wiki: $*" >&2; exit 1; }

dry=${1:-}
[ -z "$dry" ] || [ "$dry" = --dry-run ] || die "unknown option $dry"
[ -d wiki ] || die "no wiki/ folder"

origin=$(git remote get-url origin)
version=$(git describe --tags --always)
repo=$(echo "$origin" | sed -E 's#^.*[:/]([^/]+/[^/]+)$#\1#; s#\.git$##')
out=$(mktemp -d)

if [ -z "$dry" ]; then
    trap 'rm -rf "$out"' EXIT
    # The wiki repository exists only after its first page is made on GitHub
    git clone -q --depth 1 "${origin%.git}.wiki.git" "$out" 2>/dev/null ||
        die "no wiki yet: create any first page at https://github.com/$repo/wiki once, then run again"
    find "$out" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
fi

python3 - "$out" "$repo" <<'EOF'
import os, re, sys

out, repo = sys.argv[1], sys.argv[2]
raw = f"https://raw.githubusercontent.com/{repo}/main/"
blob = f"https://github.com/{repo}/blob/main/"
images = (".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".mp4")

def repo_link(m):
    lead, path, rest = m.group(1), m.group(2), m.group(3)
    bare = path.split("#")[0]
    if bare == "README.md" or bare == "README.ru.md":
        base = f"https://github.com/{repo}/blob/main/"
    else:
        base = raw if bare.lower().endswith(images) else blob
    return lead + base + path + rest

for name in sorted(os.listdir("wiki")):
    if not name.endswith(".md") or name == "README.md":
        continue
    text = open(os.path.join("wiki", name), encoding="utf-8").read()
    # ../path → the file on main, in markdown links and in <img src="…">
    text = re.sub(r'(\]\(|src=")\.\./([^)"\s]+)([)"])', repo_link, text)
    # Page.md → Page, the way wiki pages link to each other
    text = re.sub(r'\]\(([^/):#]+)\.md(#[^)]*)?\)', lambda m: f"]({m.group(1)}{m.group(2) or ''})", text)
    open(os.path.join(out, name), "w", encoding="utf-8").write(text)
EOF

if [ -n "$dry" ]; then
    echo "Pages built in $out:"
    (cd "$out" && find . -name '*.md' | sort | sed 's#^\./#  #')
    exit 0
fi

cd "$out"
git add -A
if git diff --cached --quiet; then
    echo "The wiki is up to date."
    exit 0
fi
git commit -q -m "Update from $version"
git push -q origin HEAD || die "push failed"
echo "Wiki updated: https://github.com/$repo/wiki"
