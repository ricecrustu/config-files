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

STOW_ACTION=(-S)
COMMON_STOW_FLAGS=(
    --target="$TARGET_DIR"
    --dir="$DOTFILES_DIR"
    --verbose
)
PACKAGES=(
    "${COMMON_PACKAGES[@]}"
    "${OS_PACKAGES[@]}"
)

if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "Dotfiles directory does not exist: $DOTFILES_DIR" >&2
    exit 1
fi

case "$(uname -s)" in
Linux)
    OS_PACKAGES=("${LINUX_PACKAGES[@]}")
    ;;
Darwin)
    OS_PACKAGES=("${MACOS_PACKAGES[@]}")
    ;;
*)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

parse_flags "$@"
stow_packages "${STOW_ACTION[@]}" "${PACKAGES[@]}"

log "🦕 ... Stow operation Done!"
