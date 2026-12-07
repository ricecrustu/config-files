#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Music
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🎶
# @raycast.packageName Custom Launcher
# @raycast.description Open Music and move to scratchpad M

# Documentation:
# @raycast.author Tuuuuu
# @raycast.authorURL https://raycast.com/Tuuuuu

set -euo pipefail

source "./launcher.sh"

# ────────────────────────── script variables ──────────────────────────
opener="/usr/bin/open"
ctl="/opt/homebrew/bin/omniwmctl"
jq="/opt/homebrew/bin/jq"
bundle_id="com.apple.Music"
slot=2

# ──────────────────────────── window size ─────────────────────────────
WIN_WIDTH_RATIO=60
WIN_MIN_WIDTH=800
WIN_MAX_WIDTH=2000
WIN_HEIGHT_RATIO=80
WIN_MIN_HEIGHT=800
WIN_MAX_HEIGHT=0

declare -i WIN_WIDTH
declare -i WIN_HEIGHT
source "../calculate_win_size.sh"
calculate_win_size

# ─────────────────────── run launcher function ────────────────────────
launch_app "Music" >/dev/null
