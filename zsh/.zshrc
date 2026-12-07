ZSH_CONFIG_DIR="$HOME/dotfiles/zsh/modules"

source_if_exists() {
    [ -f "$1" ] && source "$1"
}

source_if_exists "$ZSH_CONFIG_DIR/common.zsh"

case "$(uname -s)" in
Linux)
    source_if_exists "$ZSH_CONFIG_DIR/linux.zsh"
    ;;
Darwin)
    source_if_exists "$ZSH_CONFIG_DIR/macos.zsh"
    ;;
esac

source_if_exists "$ZSH_CONFIG_DIR/plugins.zsh"
source_if_exists "$ZSH_CONFIG_DIR/aliases.zsh"
source_if_exists "$ZSH_CONFIG_DIR/functions.zsh"
