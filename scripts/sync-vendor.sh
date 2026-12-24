#!/usr/bin/env bash
# Sync Bloodstained packages from this repo into an app's vendor directory.
#
# Blood v0.0.19 requires `.Path` dependencies to be members of the app's own
# workspace, so apps vendor a copy under `<app>/vendor/bloodstained/`. This
# script keeps that copy in step with `pkg/`.
#
# Usage:
#   scripts/sync-vendor.sh <app-dir> [--check] [--force] [pkg ...]
#
#   --check   Report drift and exit 1 if the vendor copy differs. Changes nothing.
#   --force   Overwrite vendor files even if they were edited locally.
#   pkg ...   Packages to sync (default: whatever the app already vendors).
#
# Without --force, the script refuses to run when a vendor file differs from
# the copy recorded at the last sync (i.e. someone edited the vendor copy).
# Move those edits into `pkg/` first, then re-run.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/pkg"

usage() { sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

[[ $# -ge 1 ]] || usage
APP="$(cd "$1" && pwd)"; shift
CHECK=0; FORCE=0; PKGS=()
for a in "$@"; do
  case "$a" in
    --check) CHECK=1 ;;
    --force) FORCE=1 ;;
    -h|--help) usage ;;
    *) PKGS+=("$a") ;;
  esac
done

DEST="$APP/vendor/bloodstained"
STAMP="$DEST/.sync-manifest"

if [[ ${#PKGS[@]} -eq 0 ]]; then
  [[ -d "$DEST" ]] || { echo "error: $DEST does not exist; name packages explicitly" >&2; exit 2; }
  for d in "$DEST"/*/; do PKGS+=("$(basename "$d")"); done
fi

# Files that belong in a vendor copy: sources and manifests, no tests.
list_src() {
  (cd "$SRC/$1" && find . -type f \( -name '*.blood' -o -name 'package.blood' \) \
     ! -name '*_tests.blood' | sed 's|^\./||' | sort)
}

hash_of() { shasum -a 256 "$1" | cut -d' ' -f1; }

# 1. Detect local edits in the vendor copy since the last sync.
edited=()
if [[ -f "$STAMP" ]]; then
  while read -r h rel; do
    f="$DEST/$rel"
    [[ -f "$f" ]] || continue
    [[ "$(hash_of "$f")" == "$h" ]] || edited+=("$rel")
  done < "$STAMP"
fi

# 2. Compute drift between pkg/ and the vendor copy.
drift=()
for p in "${PKGS[@]}"; do
  [[ -d "$SRC/$p" ]] || { echo "error: no package pkg/$p" >&2; exit 2; }
  while read -r rel; do
    if [[ ! -f "$DEST/$p/$rel" ]]; then drift+=("+ $p/$rel")
    elif ! cmp -s "$SRC/$p/$rel" "$DEST/$p/$rel"; then drift+=("~ $p/$rel"); fi
  done < <(list_src "$p")
  if [[ -d "$DEST/$p" ]]; then
    while read -r rel; do
      [[ -f "$SRC/$p/$rel" ]] || drift+=("- $p/$rel")
    done < <(cd "$DEST/$p" && find . -type f -name '*.blood' ! -name '*_tests.blood' | sed 's|^\./||' | sort)
  fi
done

if [[ $CHECK -eq 1 ]]; then
  for e in "${edited[@]+"${edited[@]}"}"; do echo "edited-in-vendor $e"; done
  for d in "${drift[@]+"${drift[@]}"}"; do echo "$d"; done
  if [[ ${#drift[@]} -eq 0 && ${#edited[@]} -eq 0 ]]; then echo "in sync"; exit 0; fi
  exit 1
fi

if [[ ${#edited[@]} -gt 0 && $FORCE -eq 0 ]]; then
  echo "error: these vendor files were edited since the last sync:" >&2
  printf '  %s\n' "${edited[@]}" >&2
  echo "Move the edits into $SRC, or re-run with --force to discard them." >&2
  exit 1
fi

# 3. Copy.
for p in "${PKGS[@]}"; do
  mkdir -p "$DEST/$p"
  # Remove vendor sources that no longer exist upstream.
  while read -r rel; do
    [[ -f "$SRC/$p/$rel" ]] || rm -f "$DEST/$p/$rel"
  done < <(cd "$DEST/$p" && find . -type f -name '*.blood' ! -name '*_tests.blood' | sed 's|^\./||')
  while read -r rel; do
    mkdir -p "$(dirname "$DEST/$p/$rel")"
    cp "$SRC/$p/$rel" "$DEST/$p/$rel"
  done < <(list_src "$p")
done

# 4. Record what we wrote so the next run can spot local edits.
: > "$STAMP"
for p in "${PKGS[@]}"; do
  while read -r rel; do
    echo "$(hash_of "$DEST/$p/$rel") $p/$rel" >> "$STAMP"
  done < <(list_src "$p")
done

echo "synced ${#PKGS[@]} packages into $DEST (${#drift[@]} files changed)"
for d in "${drift[@]+"${drift[@]}"}"; do echo "  $d"; done
