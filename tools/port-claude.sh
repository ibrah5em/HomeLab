#!/usr/bin/env bash
# Port the private .claude/ agent setup into this repo, sanitized and de-personalized.
#
# As with port-docs.sh, the substitution map is deliberately NOT in this repo —
# it contains the real values. It lives at:
#
#   MAP=~/.local/share/homelab-writeup/map-claude.sed
#
# Heads up before re-running this: the private setup was trimmed when the lab was
# decommissioned (five agents to two, thirteen commands to three, four skills to
# two). What's published under claude-setup/ is the full pre-trim snapshot, which
# is what the posts and both READMEs describe. Re-porting replaces it with the
# smaller current one — a content decision, not a refresh.
set -euo pipefail

# The frozen pre-merge copy. Lab merged into ~/projects/dashboard on 2026-11-15 and its
# .claude now shares the root with dashboard's own, so porting that would publish both.
# The local copy (~/projects/Archive/Lab) was deleted on 2026-11-28, so the default is a
# shallow clone of the archived GitHub repo, which holds the same tracked files.
if [ -z "${SRC:-}" ]; then
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  git clone -q --depth 1 https://github.com/ibrah5em/Lab.git "$tmp/Lab"
  SRC=$tmp/Lab/.claude
fi
DST="${DST:-$(dirname "$0")/../claude-setup}"
MAP="${MAP:-$HOME/.local/share/homelab-writeup/map-claude.sed}"

[ -r "$MAP" ] || { echo "missing substitution map: $MAP" >&2; exit 1; }

# keep the hand-written README, replace everything else
find "$DST" -mindepth 1 -not -name README.md -delete 2>/dev/null || true

find "$SRC" -type f | while read -r f; do
  rel="${f#$SRC/}"
  mkdir -p "$DST/$(dirname "$rel")"
  sed -f "$MAP" < "$f" > "$DST/$rel"
done

echo "ported $(find "$DST" -type f -not -name README.md | wc -l) files"
