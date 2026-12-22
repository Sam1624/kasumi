#!/bin/sh
# Publish everything on dev as one release commit on main.
#
#   scripts/release.sh 1.1.0            release
#   scripts/release.sh 1.1.0 --dry-run  only show what would be published
#
# X.Y.Z: Z — fixes, Y — new features, X — users have to change something by hand.
# Never switches branches, so a running shell does not reload old files.
set -eu
cd "$(dirname "$0")/.."

die() { echo "release: $*" >&2; exit 1; }

version=${1:-}
version=${version#v}
dry=${2:-}
echo "$version" | grep -qxE '[0-9]+\.[0-9]+\.[0-9]+' || die "usage: scripts/release.sh X.Y.Z [--dry-run]"
[ -z "$dry" ] || [ "$dry" = --dry-run ] || die "unknown option $dry"
tag=v$version

[ "$(git branch --show-current)" = dev ] || die "switch to dev first"
[ -z "$(git status --porcelain)" ] || die "there are uncommitted changes"
git fetch -q origin main
main=$(git rev-parse main)
[ "$main" = "$(git rev-parse origin/main)" ] || die "main and origin/main differ"
git merge-base --is-ancestor main dev || die "dev does not contain main, run: git merge main"
! git rev-parse -q --verify "refs/tags/$tag" >/dev/null || die "$tag already exists"
[ -z "$(git ls-remote origin "refs/tags/$tag")" ] || die "$tag already exists on origin"
! git diff --quiet main dev || die "nothing to release"
python3 scripts/i18n-check.py >/dev/null || die "scripts/i18n-check.py failed"
[ -n "$dry" ] || command -v gh >/dev/null || die "gh is not installed"

# Commits since the previous release: after each one main is merged back into dev.
base=$(git rev-list --merges --parents dev | awk -v m="$main" '$3 == m { print $1; exit }')
notes=$(mktemp)
trap 'rm -f "$notes"' EXIT
# chore: commits are housekeeping, users do not need them
git log --reverse --no-merges --format='- %s' "${base:-$main}..dev" | { grep -vE '^- chore[:(!]' || true; } >"$notes"

echo "Files changed since the last release:"
git --no-pager diff --stat main dev

if [ -n "$dry" ]; then
    printf '\nNotes for %s:\n' "$tag"
    cat "$notes"
    exit 0
fi

# The notes are public: edit them down to what matters to users.
sh -c "$(git var GIT_EDITOR) \"\$1\"" sh "$notes"
grep -q '[^[:space:]]' "$notes" || die "empty notes, cancelled"

printf '\nNotes for %s:\n' "$tag"
cat "$notes"
printf '\nPublish %s to %s? [y/N] ' "$tag" "$(git remote get-url origin)"
read -r answer
[ "$answer" = y ] || [ "$answer" = Y ] || die "cancelled"

commit=$({ printf '%s\n\n' "$tag"; cat "$notes"; } | git commit-tree 'dev^{tree}' -p "$main")
git tag -a "$tag" -m "$tag" "$commit"
if ! KASUMI_RELEASE=1 git push --atomic origin "$commit:refs/heads/main" "refs/tags/$tag"; then
    git tag -d "$tag" >/dev/null
    die "push failed, nothing was published"
fi
git update-ref refs/heads/main "$commit" "$main"
git merge -q -m "Merge $tag back into dev" main
git push -q private dev || echo "release: could not push dev, run: git push private dev" >&2

repo=$(git remote get-url origin | sed -E 's#^.*[:/]([^/]+/[^/]+)$#\1#; s#\.git$##')
gh release create "$tag" --repo "$repo" --verify-tag --title "$tag" --notes-file "$notes" ||
    die "$tag is pushed, but the GitHub release failed: create it from the tag on GitHub"
