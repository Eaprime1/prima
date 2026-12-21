#!/usr/bin/env bash
# new_from_prima.sh — first run in a repo made from the prima template.
#
# Dry run by default: it prints what it would do and changes nothing.
#   bash tools/new_from_prima.sh --name "Hall of Distressed Lexeme" --slug hall-of-distressed-lexeme
#   bash tools/new_from_prima.sh --name "..." --slug ... --apply
#
# Nothing is deleted. Prima's own history (its turn log, PR journeys,
# changelog and identity) moves into .prima-origin/ as carbonites, so the
# new repo starts clean and prima stays the master of its own record.
# Run it once, from the new repo's root. It refuses to run inside prima.
set -euo pipefail

NAME=""
SLUG=""
APPLY=0

usage() {
  sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)  NAME="${2:-}"; shift 2 ;;
    --slug)  SLUG="${2:-}"; shift 2 ;;
    --apply) APPLY=1; shift ;;
    -h|--help) usage 0 ;;
    *) echo "Not an option: $1" >&2; usage 1 ;;
  esac
done

if [[ -z "$NAME" || -z "$SLUG" ]]; then
  echo "Both --name and --slug are needed." >&2
  usage 1
fi
if [[ ! "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "--slug must be lower case letters, digits and hyphens, e.g. hall-of-distressed-lexeme" >&2
  exit 1
fi
case "$NAME" in
  *'"'*|*'\'*|*'|'*) echo "--name must not contain \" \\ or |" >&2; exit 1 ;;
esac

if [[ ! -f prima.yaml || ! -d .git ]]; then
  echo "Run this from the root of a repo made from the prima template." >&2
  exit 1
fi

REMOTE="$(git remote get-url origin 2>/dev/null || true)"
if [[ "$REMOTE" =~ [/:][Ee]aprime1/prima(\.git)?$ ]]; then
  echo "This is prima itself. The tool is for repos made from it." >&2
  exit 1
fi
if [[ -e .prima-origin ]]; then
  echo ".prima-origin/ already exists, so this repo was set up before. Nothing to do." >&2
  exit 1
fi

STAMP="$(TZ=America/Los_Angeles date +%Y%m%d%H%M)"
ORIGIN=".prima-origin"

say() { echo "  $*"; }
run() {
  if [[ "$APPLY" -eq 1 ]]; then "$@"; fi
}

if [[ "$APPLY" -eq 1 ]]; then
  echo "Applying (stamp $STAMP):"
else
  echo "Dry run, nothing changes (add --apply to do it):"
fi

# 1. Carry prima's own record into .prima-origin/
say "make $ORIGIN/ to hold prima's own record as carbonites"
run mkdir -p "$ORIGIN/pr-journeys"

for f in turns/log.md CHANGELOG.md .sovran/identity.md; do
  if [[ -f "$f" ]]; then
    dest="$ORIGIN/$(echo "$f" | sed 's#^\.##; s#/#-#g')"
    say "copy $f -> $dest"
    run cp "$f" "$dest"
  fi
done

shopt -s nullglob
for f in pr-journeys/*.md pr-journeys/*/*.md; do
  [[ "$(basename "$f")" == "README.md" ]] && continue
  dest="$ORIGIN/$f"
  say "move $f -> $dest"
  if [[ "$APPLY" -eq 1 ]]; then
    mkdir -p "$(dirname "$dest")"
    git mv "$f" "$dest"
  fi
done
shopt -u nullglob

# 2. Start the new repo's own record
say "reset turns/log.md to its header (prima's entries are in $ORIGIN/)"
if [[ "$APPLY" -eq 1 && -f turns/log.md ]]; then
  awk '/^---$/ {exit} {print}' turns/log.md > turns/log.md.new
  mv turns/log.md.new turns/log.md
fi

say "start a fresh CHANGELOG.md for $NAME"
if [[ "$APPLY" -eq 1 ]]; then
  cat > CHANGELOG.md <<EOF
# Changelog

All notable changes to $NAME are recorded here.

## [Unreleased]

### Added

- Repo created from the prima template ($STAMP).
EOF
fi

say "write a starter .sovran/identity.md for $NAME (prima's is in $ORIGIN/)"
if [[ "$APPLY" -eq 1 ]]; then
  mkdir -p .sovran
  cat > .sovran/identity.md <<EOF
# $NAME — identity

*Started from the prima template, $STAMP. Write who this repo is here.*

## Who it is

<!-- one paragraph: what this repo holds and why it exists -->

## What it is not

<!-- guardrails: what does not belong here -->

## Voice

Until this repo grows its own voice, its reviews speak in prima's
(see $ORIGIN/sovran-identity.md).
EOF
fi

# 3. Name the concept
say "set prima.yaml name: \"$NAME\" and slug: \"$SLUG\""
if [[ "$APPLY" -eq 1 ]]; then
  # sed reads a bare & on the right side as "the whole match", so escape it in the name.
  NAME_SED="$(printf '%s' "$NAME" | sed 's/&/\\&/g')"
  sed -i.bak -E \
    -e "s|^(  name: )\"[^\"]*\"|\1\"$NAME_SED\"|" \
    -e "s|^(  slug: )\"[^\"]*\"|\1\"$SLUG\"|" \
    prima.yaml
  rm -f prima.yaml.bak
fi

# 4. Say where this repo came from
say "write $ORIGIN/ORIGIN.md naming the template and the date"
if [[ "$APPLY" -eq 1 ]]; then
  cat > "$ORIGIN/ORIGIN.md" <<EOF
# Origin

- **Made from:** the Eaprime1/prima template
- **Set up:** $STAMP (Pacific) by tools/new_from_prima.sh
- **Name / slug:** $NAME / $SLUG

The files in this folder are carbonites of prima's own record at the time
this repo was made. Prima holds the masters. Nothing here was deleted;
it was moved or copied so this repo's own record starts empty.
EOF
fi

echo
echo "Still yours to do (see docs/new-repo-from-prima.md):"
echo "  - check .github/CODEOWNERS"
echo "  - add the secret CLAUDE_OAUTH_KEY_PRIMA if you want Claude reviews"
echo "  - set the variable PAGES_ENABLED=true only if you turn Pages on"
echo "  - run: bash tools/scan_lexeme.sh"
