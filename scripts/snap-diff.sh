#!/usr/bin/env bash
# Capture matching headless PNG snapshots from two binaries (e.g. a reference
# Rune app and a Blood+Bloodstained app) and run bloodstained_devtools's
# pure-Blood PNG differ + crimson heatmap generator on every scene.
#
# Usage:
#   REF_BIN=/path/to/ref-app BLOOD_BIN=/path/to/blood-app \
#     scripts/snap-diff.sh [--out DIR] [--tolerance N] [--max-diff-pct P] [--size WxH] [scene ...]
#
# If REF_BIN / BLOOD_BIN are omitted, builds bloodstained_showcase and captures
# its gallery scenes into --out for visual inspection.
set -euo pipefail

export PATH="$HOME/.blood/bin:$PATH"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REF_BIN="${REF_BIN:-}"
BLOOD_BIN="${BLOOD_BIN:-}"
OUT_DIR="/tmp/bloodstained-snap-diff"
TOLERANCE="8"
MAX_PCT="15.0"
SIZE="1280x840"
SCENES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref-bin) REF_BIN="$2"; shift 2 ;;
    --blood-bin) BLOOD_BIN="$2"; shift 2 ;;
    --out) OUT_DIR="$2"; shift 2 ;;
    --tolerance) TOLERANCE="$2"; shift 2 ;;
    --max-diff-pct) MAX_PCT="$2"; shift 2 ;;
    --size) SIZE="$2"; shift 2 ;;
    *) SCENES+=("$1"); shift ;;
  esac
done

mkdir -p "$OUT_DIR"

if [[ -z "$REF_BIN" || -z "$BLOOD_BIN" ]]; then
  if [[ ${#SCENES[@]} -eq 0 ]]; then
    SCENES=(kit pickers studio diagrams i18n)
  fi
  SHOWCASE_BIN="$OUT_DIR/bloodstained-showcase"
  echo "Building bloodstained_showcase..."
  (cd "$ROOT" && blood build bloodstained_showcase.main -o "$SHOWCASE_BIN")
  for sc in "${SCENES[@]}"; do
    out_png="$OUT_DIR/showcase-${sc}.png"
    "$SHOWCASE_BIN" --scene "$sc" --theme opencode_dark --snap "$out_png" >/dev/null 2>&1
    echo "Captured $out_png"
  done
  exit 0
fi

if [[ ${#SCENES[@]} -eq 0 ]]; then
  echo "error: provide at least one scene name when comparing REF_BIN and BLOOD_BIN" >&2
  exit 2
fi

DIFF_BIN="$OUT_DIR/snap-diff-bin"
echo "Building Bloodstained PNG diff CLI..."
(cd "$ROOT" && blood build bloodstained_devtools.main -o "$DIFF_BIN")

echo ""
printf "%-14s %-6s %-13s %-13s %s\n" "SCENE" "STATUS" "REF_SIZE" "BLOOD_SIZE" "DIFF_METRICS"
printf "%-14s %-6s %-13s %-13s %s\n" "-----" "------" "--------" "----------" "------------"

for sc in "${SCENES[@]}"; do
  ref_png="$OUT_DIR/ref-${sc}.png"
  blood_png="$OUT_DIR/blood-${sc}.png"
  heat_png="$OUT_DIR/diff-${sc}.png"

  "$REF_BIN" --scene "$sc" --scale 2 --snap "$ref_png" >/dev/null 2>&1
  "$BLOOD_BIN" --scene "$sc" --size "$SIZE" --scale 2 --snap "$blood_png" >/dev/null 2>&1

  set +e
  line="$("$DIFF_BIN" "$ref_png" "$blood_png" --tolerance "$TOLERANCE" --max-diff-pct "$MAX_PCT" --heatmap "$heat_png")"
  set -e

  status="$(echo "$line" | awk '{print $1}')"
  a_sz="$(echo "$line" | awk '{print $2}' | sed 's/^a=//')"
  b_sz="$(echo "$line" | awk '{print $3}' | sed 's/^b=//')"
  rest="$(echo "$line" | cut -d' ' -f4-)"
  printf "%-14s %-6s %-13s %-13s %s\n" "$sc" "$status" "$a_sz" "$b_sz" "$rest"
done

echo ""
echo "Snapshots & diff heatmaps written to: $OUT_DIR"
