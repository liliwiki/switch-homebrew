#!/usr/bin/env bash
# Build dist/switch-homebrew.zip for upload to Claude app chat
# (claude.ai / the Claude desktop app) and for release assets.
#
# The archive is built from a committed revision (default: HEAD), so
# uncommitted changes are never shipped. Its top-level folder is named
# after the skill, as Claude requires (<name>/SKILL.md), and
# maintainer-only files are left out.
#
# Usage: scripts/package-skill.sh [<rev>]
set -euo pipefail

REV=${1:-HEAD}
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# ---- validate SKILL.md frontmatter (Agent Skills specification) ------------
skill_md=$(git cat-file -p "$REV:SKILL.md")
front=$(printf '%s\n' "$skill_md" | awk 'NR==1 && $0=="---"{f=1; next} f && $0=="---"{exit} f')
name=$(printf '%s\n' "$front" | sed -n 's/^name:[[:space:]]*//p')
desc=$(printf '%s\n' "$front" | sed -n 's/^description:[[:space:]]*//p')

[[ -n "$name" ]] || { echo "SKILL.md: missing name" >&2; exit 2; }
[[ -n "$desc" ]] || { echo "SKILL.md: missing description" >&2; exit 2; }
[[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ && ${#name} -le 64 ]] \
  || { echo "SKILL.md: name '$name' must be lowercase letters, digits and hyphens, max 64" >&2; exit 2; }
(( ${#desc} <= 1024 )) \
  || { echo "SKILL.md: description is ${#desc} characters, max 1024" >&2; exit 2; }

# ---- build ------------------------------------------------------------------
# Maintainer-only files that are not part of the installed skill.
EXCLUDE=(':(exclude).github' ':(exclude).gitattributes' ':(exclude).gitignore'
         ':(exclude)docs' ':(exclude)scripts'
         ':(exclude)CONTRIBUTING.md' ':(exclude)SECURITY.md')

mkdir -p dist
out="dist/$name.zip"
rm -f "$out"
git -c core.autocrlf=false -c core.eol=lf archive --format=zip --prefix="$name/" -o "$out" "$REV" -- . "${EXCLUDE[@]}"

# ---- check ------------------------------------------------------------------
listing=$(git -c core.autocrlf=false -c core.eol=lf archive --format=tar --prefix="$name/" "$REV" -- . "${EXCLUDE[@]}" | tar -t)
grep -qx "$name/SKILL.md" <<<"$listing" \
  || { echo "archive does not contain $name/SKILL.md" >&2; exit 3; }
if git -c core.autocrlf=false -c core.eol=lf archive --format=tar --prefix="$name/" "$REV" -- SKILL.md \
     | tar -xO | grep -q $'\r'; then
  echo "archived SKILL.md has CRLF line endings" >&2; exit 3
fi
files=$(grep -vc '/$' <<<"$listing")
size=$(wc -c < "$out")
echo "built $out from $(git rev-parse --short "$REV"): $name/, $files files, $size bytes"
echo "description: ${#desc}/1024 characters"
