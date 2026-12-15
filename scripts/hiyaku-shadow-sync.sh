#!/usr/bin/env bash
# Copy Akash's commits from every hiyaku-systems Bitbucket repo into the private
# GitHub repo Akashamba/hiyaku-contributions as empty commits with the same dates.
# No code or commit messages leave Bitbucket.
# Needs the Bitbucket API token in git's credential helper for bitbucket.org.
# Usage: hiyaku-shadow-sync.sh [since]   (default 2026-11-15)
set -euo pipefail

SINCE="${1:-2026-11-15}"
SHADOW="${HIYAKU_SHADOW_DIR:-$HOME/projects/hiyaku-contributions}"
MIRRORS="${HIYAKU_MIRRORS_DIR:-$HOME/.cache/hiyaku-mirrors}"
ATLASSIAN_EMAIL="akash@hiyakusystems.com"
AUTHOR_RE='akash@hiyakusystems\.com|akashambashankar@gmail\.com|akash@akashs-MacBook-Air'
GH_NAME="Akash Ambashankar"
GH_EMAIL="akashambashankar@gmail.com"

token=$(printf 'protocol=https\nhost=bitbucket.org\n\n' | git credential fill | sed -n 's/^password=//p')
[ -n "$token" ] || { echo "no Bitbucket token in git credential helper" >&2; exit 1; }

repos=$(curl -sf -u "$ATLASSIAN_EMAIL:$token" \
  "https://api.bitbucket.org/2.0/repositories/hiyaku-systems?pagelen=100&fields=values.slug" |
  python3 -c 'import json,sys; print("\n".join(v["slug"] for v in json.load(sys.stdin)["values"]))')

mkdir -p "$MIRRORS"
list=$(mktemp)
trap 'rm -f "$list"' EXIT
for slug in $repos; do
  dir="$MIRRORS/$slug.git"
  if [ -d "$dir" ]; then
    git -C "$dir" fetch -q --prune origin
  else
    git clone -q --mirror "https://bitbucket.org/hiyaku-systems/$slug.git" "$dir"
  fi
  git -C "$dir" log --all --since="$SINCE" --format='%aI %H %ae' | grep -E "$AUTHOR_RE" >> "$list" || true
done

[ -d "$SHADOW/.git" ] || gh repo clone Akashamba/hiyaku-contributions "$SHADOW" -- -q
cd "$SHADOW"
git pull -q --ff-only
done_shas=$(git log --format=%B | sed -n 's/^hiyaku: //p')

added=0
while read -r date sha _; do
  grep -qx "$sha" <<<"$done_shas" && continue
  GIT_AUTHOR_NAME="$GH_NAME" GIT_AUTHOR_EMAIL="$GH_EMAIL" GIT_AUTHOR_DATE="$date" \
  GIT_COMMITTER_NAME="$GH_NAME" GIT_COMMITTER_EMAIL="$GH_EMAIL" GIT_COMMITTER_DATE="$date" \
    git commit -q --allow-empty -m "hiyaku: $sha"
  added=$((added + 1))
done < <(sort -u "$list")

[ "$added" -gt 0 ] && git push -q origin HEAD:main
echo "added $added shadow commits"
