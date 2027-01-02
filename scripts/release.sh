#!/bin/sh
# Publish everything on dev as one release commit on main.
#
#   scripts/release.sh 1.1.0            release
#   scripts/release.sh 1.1.0 --dry-run  only show what would be published
#
# X.Y.Z: Z — fixes, Y — new features, X — users have to change something by hand.
# Never switches branches, so a running shell does not reload old files.
#
# Ubuntu (experimental) runs from the ubuntu branch: dev plus the fixes only
# Ubuntu needs. If a local ubuntu branch exists, it has to contain dev, and the
# release publishes its tree on top of the new main as origin/ubuntu, so
# "git pull" there stays a fast-forward.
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
git fetch -q origin '+refs/heads/ubuntu:refs/remotes/origin/ubuntu' 2>/dev/null || true
main=$(git rev-parse main)
[ "$main" = "$(git rev-parse origin/main)" ] || die "main and origin/main differ"
git merge-base --is-ancestor main dev || die "dev does not contain main, run: git merge main"
! git rev-parse -q --verify "refs/tags/$tag" >/dev/null || die "$tag already exists"
[ -z "$(git ls-remote origin "refs/tags/$tag")" ] || die "$tag already exists on origin"
! git diff --quiet main dev || die "nothing to release"
python3 scripts/i18n-check.py >/dev/null || die "scripts/i18n-check.py failed"
ubuntu=
if git rev-parse -q --verify refs/heads/ubuntu >/dev/null; then
    git merge-base --is-ancestor dev ubuntu || die "ubuntu does not contain dev, run where ubuntu is checked out: git merge dev"
    ubuntu=$(git rev-parse ubuntu)
fi
[ -n "$dry" ] || command -v gh >/dev/null || die "gh is not installed"

# Commits since the previous release: after each one main is merged back into dev.
base=$(git rev-list --merges --parents dev | awk -v m="$main" '$3 == m { print $1; exit }')
notes=$(mktemp)
trap 'rm -f "$notes"' EXIT
# chore: commits are housekeeping, users do not need them
git log --reverse --no-merges --format='- %s' "${base:-$main}..dev" | { grep -vE '^- chore[:(!]' || true; } >"$notes"

echo "Files changed since the last release:"
git --no-pager diff --stat main dev
if [ -n "$ubuntu" ]; then
    echo "On top of it for Ubuntu (origin/ubuntu):"
    git --no-pager diff --stat dev ubuntu
fi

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
refs="$commit:refs/heads/main refs/tags/$tag"
if [ -n "$ubuntu" ]; then
    set -- -p "$commit"
    old=$(git rev-parse -q --verify refs/remotes/origin/ubuntu || true)
    [ -z "$old" ] || set -- "$@" -p "$old"
    ucommit=$(printf '%s for Ubuntu (experimental)\n' "$tag" | git commit-tree 'ubuntu^{tree}' "$@")
    refs="$refs $ucommit:refs/heads/ubuntu"
fi
# shellcheck disable=SC2086 # refs holds several words on purpose
if ! KASUMI_RELEASE=1 git push --atomic origin $refs; then
    git tag -d "$tag" >/dev/null
    die "push failed, nothing was published"
fi
git update-ref refs/heads/main "$commit" "$main"
git merge -q -m "Merge $tag back into dev" main
git push -q private dev || echo "release: could not push dev, run: git push private dev" >&2

repo=$(git remote get-url origin | sed -E 's#^.*[:/]([^/]+/[^/]+)$#\1#; s#\.git$##')
gh release create "$tag" --repo "$repo" --verify-tag --title "$tag" --notes-file "$notes" ||
    die "$tag is pushed, but the GitHub release failed: create it from the tag on GitHub"
scripts/wiki.sh || echo "release: the wiki was not updated, run: scripts/wiki.sh" >&2
