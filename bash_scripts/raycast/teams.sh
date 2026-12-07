#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Teams
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 💼
# @raycast.packageName Custom Launcher
# @raycast.description Open Teams and move to scratchpad W

# Documentation:
# @raycast.author Tuuuuu
# @raycast.authorURL https://raycast.com/Tuuuuu

set -euo pipefail

source "./launcher.sh"

# ────────────────────────── script variables ──────────────────────────
opener="/usr/bin/open"
ctl="/opt/homebrew/bin/omniwmctl"
jq="/opt/homebrew/bin/jq"
bundle_id="com.microsoft.teams2"
slot=3

# ──────────────────────────── window size ─────────────────────────────
# Width: 50% of available width, constrained to 800–1280, MAX=0 to disable MAX size.
WIN_WIDTH_RATIO=50
WIN_MIN_WIDTH=800
WIN_MAX_WIDTH=1200
# Height: 60% of available height, constrained to 600–1000, MAX=0 to disable MAX size.
WIN_HEIGHT_RATIO=70
WIN_MIN_HEIGHT=600
WIN_MAX_HEIGHT=1000

declare -i WIN_WIDTH
declare -i WIN_HEIGHT
source "../calculate_win_size.sh"
calculate_win_size

# ─────────────────────── run launcher function ────────────────────────
launch_app "Teams" >/dev/null
