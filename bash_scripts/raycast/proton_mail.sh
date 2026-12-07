#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Proton Mail
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 📧
# @raycast.packageName Custom Launcher
# @raycast.description Open Proton-mail and move to scratchpad E

# Documentation:
# @raycast.author Tuuuuu
# @raycast.authorURL https://raycast.com/Tuuuuu

set -euo pipefail

source "./launcher.sh"

# ────────────────────────── script variables ──────────────────────────
opener="/usr/bin/open"
ctl="/opt/homebrew/bin/omniwmctl"
jq="/opt/homebrew/bin/jq"
bundle_id="ch.protonmail.desktop"
slot=1

# ──────────────────────────── window size ─────────────────────────────
WIN_WIDTH_RATIO=70
WIN_MIN_WIDTH=1280
WIN_MAX_WIDTH=0
WIN_HEIGHT_RATIO=100
WIN_MIN_HEIGHT=1000
WIN_MAX_HEIGHT=0

declare -i WIN_WIDTH
declare -i WIN_HEIGHT
source "../calculate_win_size.sh"
calculate_win_size

# ─────────────────────── run launcher function ────────────────────────
launch_app "Proton Mail" >/dev/null
