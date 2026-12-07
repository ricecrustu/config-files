#!/usr/bin/env bash
set -euo pipefail

if ! command -v stow >/dev/null 2>&1; then
    echo "stow is not installed" >&2
    exit 1
fi

source "$HOME/dotfiles/bash_scripts/helpers.sh"
source "$HOME/dotfiles/bash_scripts/stow/packages.sh"
source "$HOME/dotfiles/bash_scripts/stow/functions.sh"

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
TARGET_DIR="${TARGET_DIR:-$HOME}"

COMMON_STOW_FLAGS=(
    --target="$TARGET_DIR"
    --dir="$DOTFILES_DIR"
    --verbose
)
EXTRA_FLAGS=()

if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "Dotfiles directory does not exist: $DOTFILES_DIR" >&2
    exit 1
fi

REQUESTED_OPERATIONS=()
parse_args "$@"

for op in "${REQUESTED_OPERATIONS[@]}"; do
    stow_packages "${op%% *}" "${op#* }"
done

log "🦕 ... Stow operation Done!"
