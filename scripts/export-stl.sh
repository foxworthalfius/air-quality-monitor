#!/usr/bin/env bash
set -euo pipefail
#
# Export the four printable parts from enclosure.scad.
#
# OpenSCAD cannot export one module at a time from the command line, so this strips
# the file's trailing module call, appends one call per part, and exports each.
#
# Usage:  ./scripts/export-stl.sh [output-dir]     (default: stl)
# Needs:  openscad on PATH, or OPENSCAD=/path/to/openscad.appimage

SCAD="${SCAD:-enclosure.scad}"
OUT="${1:-stl}"
OPENSCAD="${OPENSCAD:-openscad}"

command -v "$OPENSCAD" >/dev/null 2>&1 || {
  echo "openscad not found. Set OPENSCAD=/path/to/openscad" >&2; exit 1; }
[[ -f "$SCAD" ]] || { echo "$SCAD not found" >&2; exit 1; }

mkdir -p "$OUT"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# body = everything except standalone module invocations
sed -E '/^[[:space:]]*[a-z_]+\(\)[[:space:]]*;[[:space:]]*$/d' "$SCAD" > "$tmp/body.scad"

parts=(
  sensor_hub_pod_base:01-hub-pod-base
  sensor_hub_pod_lid:02-hub-pod-lid
  sticks3_mcu_pod_base:03-mcu-pod-base
  sticks3_mcu_pod_lid:04-mcu-pod-lid
)

for pair in "${parts[@]}"; do
  mod="${pair%%:*}"; name="${pair##*:}"
  cp "$tmp/body.scad" "$tmp/$mod.scad"
  echo "$mod();" >> "$tmp/$mod.scad"
  "$OPENSCAD" -o "$OUT/$name.stl" "$tmp/$mod.scad" 2>&1 | grep -iE 'error|warning' || true
  printf '  %-22s %8s bytes  %s facets\n' "$name.stl" \
    "$(stat -c%s "$OUT/$name.stl")" "$(grep -c 'facet normal' "$OUT/$name.stl")"
done
echo "exported 4 parts -> $OUT"
