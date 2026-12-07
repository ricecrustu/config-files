COMMON_PACKAGES=(
    espanso
    tmux
    bat
    ghostty
    lazygit
    nvim
    starship
    yazi
    tmuxinator
    claude
    codex
    gemini
    ssh
    git
    themes
    wallpapers
    zsh
    herdr
)

LINUX_PACKAGES=(
    wl-kbptr
    wlogout
    swaync
    waybar
    walker
    snappy-switcher
    kitty
    keyd
    hypr
    rime
)

MACOS_PACKAGES=(
    sketchybar
    omniwm
    borders
    karabiner
    vscode
    unison
)

# for `~/.[package]/` path handling
DOT_PATH=(
    claude
    codex
    gemini
    ssh
    unison
)

# for `~/.[package_items]` path handling
NO_PARENT_DIR=(
    git
    themes
    wallpapers
    zsh
)

declare -A SPECIAL_PATH=(
    [rime]=".local/share/fcitx5/rime"
)
