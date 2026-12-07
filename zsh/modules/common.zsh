export XDG_CONFIG_HOME="$HOME/.config"
export ZSH="$HOME/.oh-my-zsh"
# to check for updates once a week
export UPDATE_ZSH_DAYS=7

# ──────────────────────────── set vi mode ─────────────────────────────
# Use the following command to download github repo for this plugin
# git clone https://github.com/jeffreytse/zsh-vi-mode $ZSH_CUSTOM/plugins/zsh-vi-mode
export ZVM_INIT_MODE=sourcing
export ZVM_SYSTEM_CLIPBOARD_ENABLED=true
export ZVM_VI_HIGHLIGHT_BACKGROUND=#45475a
export ZVM_VI_EDITOR=nvim
# Only changing the escape key to `jk` in insert mode
export ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
# ignore ctrl-d EOF
setopt ignoreeof

# ────────────────────────────── Editors ───────────────────────────────
export EDITOR=nvim
export VISUAL=nvim
