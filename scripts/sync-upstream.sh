#!/usr/bin/env bash
# Sync bundled upstream references with their latest upstream versions.
#
#   libnx          -> latest vX.Y.Z release tag of switchbrew/libnx
#   switch-examples -> HEAD of switchbrew/switch-examples default branch
#
# Current pins are read from THIRD_PARTY_NOTICES.md. When an upstream has
# moved, the bundled directory is replaced with the upstream tree (no .git)
# and every version reference in the docs is updated. Historical files
# (docs/release-notes/, released CHANGELOG sections) are left untouched.
#
# Usage: scripts/sync-upstream.sh [--check]
#   --check  only report whether updates exist (exit 10 if any), change nothing
#
# Exit codes: 0 = already up to date / synced, 10 = updates available (--check),
#             other = error. A machine-readable summary is printed on the last
#             lines prefixed with "SYNC:".
set -euo pipefail

CHECK_ONLY=0
[[ "${1:-}" == "--check" ]] && CHECK_ONLY=1

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

LIBNX_URL=https://github.com/switchbrew/libnx
EXAMPLES_URL=https://github.com/switchbrew/switch-examples
NOTICES=THIRD_PARTY_NOTICES.md

# Files whose version references describe the *current* bundle.
DOC_FILES=(README.md README.zh-CN.md SKILL.md THIRD_PARTY_NOTICES.md
           references/api-index.md references/examples-map.md)

# ---- current pins -----------------------------------------------------------
cur_libnx_tag=$(grep -oP 'Bundled version: \Kv[0-9]+\.[0-9]+\.[0-9]+' "$NOTICES")
cur_libnx_sha=$(grep -oP 'Bundled version: v[0-9.]+ .*?\(`\K[0-9a-f]{40}' "$NOTICES")
cur_ex_sha=$(grep -oP 'Bundled commit: `\K[0-9a-f]{40}' "$NOTICES")
[[ -n "$cur_libnx_tag" && -n "$cur_libnx_sha" && -n "$cur_ex_sha" ]] \
  || { echo "cannot parse current pins from $NOTICES" >&2; exit 2; }

# ---- latest upstream --------------------------------------------------------
new_libnx_tag=$(git ls-remote --tags --refs "$LIBNX_URL" \
  | awk -F/ '{print $3}' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
# Commit the tag points to (peeled for annotated tags).
new_libnx_sha=$(git ls-remote "$LIBNX_URL" "refs/tags/$new_libnx_tag^{}" | cut -f1)
[[ -z "$new_libnx_sha" ]] && new_libnx_sha=$(git ls-remote "$LIBNX_URL" "refs/tags/$new_libnx_tag" | cut -f1)
new_ex_sha=$(git ls-remote "$EXAMPLES_URL" HEAD | cut -f1)
[[ -n "$new_libnx_tag" && -n "$new_libnx_sha" && -n "$new_ex_sha" ]] \
  || { echo "cannot query upstream" >&2; exit 3; }

libnx_changed=0; ex_changed=0
if [[ "$new_libnx_tag" != "$cur_libnx_tag" ]]; then
  # Only move forward, never to an older tag.
  if [[ "$(printf '%s\n%s\n' "$cur_libnx_tag" "$new_libnx_tag" | sort -V | tail -1)" == "$new_libnx_tag" ]]; then
    libnx_changed=1
  fi
fi
[[ "$new_ex_sha" != "$cur_ex_sha" ]] && ex_changed=1

echo "libnx:           $cur_libnx_tag -> $new_libnx_tag $([[ $libnx_changed == 1 ]] && echo '(UPDATE)' || echo '(up to date)')"
echo "switch-examples: ${cur_ex_sha:0:12} -> ${new_ex_sha:0:12} $([[ $ex_changed == 1 ]] && echo '(UPDATE)' || echo '(up to date)')"

if [[ $libnx_changed == 0 && $ex_changed == 0 ]]; then
  echo "SYNC: none"; exit 0
fi
if [[ $CHECK_ONLY == 1 ]]; then
  echo "SYNC: available libnx=$libnx_changed examples=$ex_changed"; exit 10
fi

[[ -z "$(git status --porcelain --untracked-files=no)" ]] \
  || { echo "tracked files have uncommitted changes; aborting" >&2; exit 4; }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

replace_tree() { # <src> <dst>
  local src=$1 dst=$2
  rm -rf "$src/.git"
  # Normalise to LF like the rest of the repo (.gitattributes text=auto).
  find "$src" -type f -print0 | while IFS= read -r -d '' f; do
    if file -b --mime-encoding "$f" | grep -qv binary && grep -q $'\r' "$f"; then
      sed -i 's/\r$//' "$f"
    fi
  done
  git rm -rq --cached "$dst" >/dev/null
  rm -rf "$dst"
  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
  git add -A "$dst"
}

subst() { # <old> <new>  across DOC_FILES
  local old=$1 new=$2
  sed -i "s/${old//./\\.}/${new}/g" "${DOC_FILES[@]}"
}

changes=()

if [[ $libnx_changed == 1 ]]; then
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$new_libnx_tag" "$LIBNX_URL" "$TMP/libnx"
  got=$(git -C "$TMP/libnx" rev-parse HEAD)
  [[ "$got" == "$new_libnx_sha" ]] || { echo "libnx tag sha mismatch: $got vs $new_libnx_sha" >&2; exit 5; }
  replace_tree "$TMP/libnx" references/libnx
  subst "$cur_libnx_sha" "$new_libnx_sha"
  subst "$cur_libnx_tag" "$new_libnx_tag"
  changes+=("Updated bundled libnx from $cur_libnx_tag to $new_libnx_tag (\`$new_libnx_sha\`).")
fi

if [[ $ex_changed == 1 ]]; then
  git clone -q --depth 1 "$EXAMPLES_URL" "$TMP/ex"
  new_ex_sha=$(git -C "$TMP/ex" rev-parse HEAD)
  replace_tree "$TMP/ex" references/switch-examples
  subst "$cur_ex_sha" "$new_ex_sha"
  changes+=("Updated bundled switch-examples from \`${cur_ex_sha:0:12}\` to \`$new_ex_sha\`.")
fi

# ---- CHANGELOG: add entries under [Unreleased] -> ### Changed ---------------
python3 - "${changes[@]}" <<'PY'
import sys, re
path = "CHANGELOG.md"
text = open(path, encoding="utf-8").read()
entries = "".join(f"- {c}\n" for c in sys.argv[1:])
m = re.search(r"## \[Unreleased\]\n", text)
if not m:
    sys.exit("no [Unreleased] section in CHANGELOG.md")
start = m.end()
nxt = re.search(r"\n## \[", text[start:])
end = start + nxt.start() + 1 if nxt else len(text)
section = text[start:end]
if "### Changed\n" in section:
    i = section.index("### Changed\n") + len("### Changed\n")
    section = section[:i] + entries + section[i:]
else:
    section = "\n### Changed\n\n" + entries + "\n" + section.lstrip("\n")
open(path, "w", encoding="utf-8").write(text[:start] + section + text[end:])
PY
git add CHANGELOG.md "${DOC_FILES[@]}"

# ---- verify index paths still exist ----------------------------------------
missing=()
while IFS= read -r p; do
  [[ -e "references/libnx/nx/include/switch/$p" ]] || missing+=("api-index: $p")
done < <(grep -oP '\|\s*`\K[A-Za-z0-9_/.-]+\.h(?=`)' references/api-index.md | sort -u)
while IFS= read -r p; do
  [[ -e "references/switch-examples/$p" ]] || missing+=("examples-map: $p")
done < <(grep -oP '\|\s*`\K[A-Za-z0-9_/.-]+/(?=`)' references/examples-map.md | sort -u)

echo "SYNC: updated libnx=$libnx_changed examples=$ex_changed"
echo "SYNC: libnx=$new_libnx_tag/$new_libnx_sha examples=$new_ex_sha"
if ((${#missing[@]})); then
  printf 'SYNC: missing %s\n' "${missing[@]}"
else
  echo "SYNC: index paths OK"
fi
