#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Resize Center
# @raycast.mode silent

# Optional parameters:
# @raycast.icon ▫️
# @raycast.packageName Custom Window Management
# @raycast.description Resize windowm and move it to the center

# Documentation:
# @raycast.author Tuuuuu
# @raycast.authorURL https://raycast.com/Tuuuuu

set -euo pipefail

# ────────────────────────── script variables ──────────────────────────
opener="/usr/bin/open"
ctl="/opt/homebrew/bin/omniwmctl"
jq="/opt/homebrew/bin/jq"
slot=4

# ──────────────────────────── window size ─────────────────────────────
WIN_WIDTH_RATIO=50
WIN_MIN_WIDTH=800
WIN_MAX_WIDTH=1200
WIN_HEIGHT_RATIO=70
WIN_MIN_HEIGHT=600
WIN_MAX_HEIGHT=1000

declare -i WIN_WIDTH
declare -i WIN_HEIGHT
source "../calculate_win_size.sh"
calculate_win_size

# ─────────────────────── run launcher function ────────────────────────
"$opener" -g "raycast://customWindowManagementCommand?position=center&absoluteWidth=${WIN_WIDTH}&absoluteHeight=${WIN_HEIGHT}"
