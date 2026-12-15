#!/usr/bin/env bash
# Applies a zones preset to every display in ~/.config/shiftzones/zones.conf and sets the
# preferences it is meant for. Usage: scripts/apply-preset.sh presets/nine-grid.conf
set -euo pipefail
PRESET="${1:?usage: $0 presets/<name>.conf}"
CONF="$HOME/.config/shiftzones/zones.conf"
[ -f "$CONF" ] || { echo "No $CONF yet: open ShiftZones once first." >&2; exit 1; }

cp "$CONF" "$CONF.before-preset"
# Keep the header comments and each display's [name] and id lines; replace the zone lines
# of every display with the preset's lines (comments included).
awk -v preset="$PRESET" '
  BEGIN { while ((getline line < preset) > 0) lines = lines line "\n" }
  /^\[/          { insection = 1; print; next }
  insection && /^id *=/ { print; printf "%s", lines; next }
  insection      { next }
                 { print }
' "$CONF.before-preset" > "$CONF"

D=com.giulianini.ShiftZones
defaults write $D activationModifier -string off      # zones always on; hold Shift to move freely
defaults write $D overlapRule -string closestCenter
defaults write $D layerModifier -string off           # a single layer
defaults write $D spacing -float 0
echo "Applied $PRESET (old file: $CONF.before-preset). Restart ShiftZones to reload the preferences."
