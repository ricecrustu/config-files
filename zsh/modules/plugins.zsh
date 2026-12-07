# ──────────────────────────── ZSH plugins ─────────────────────────────
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
plugins=(
    git
    history
    extract
    safe-paste
    command-not-found
    autoupdate
    zsh-vi-mode
    zsh-autosuggestions
    zsh-syntax-highlighting
)

# Add custom completion functions before Oh My Zsh runs compinit.
fpath=("$HOME/.zfunc" $fpath)

source $ZSH/oh-my-zsh.sh

# ───────────────────────── startship setting ──────────────────────────
export STARSHIP_CONFIG=$HOME/.config/starship/starship.toml
eval "$(starship init zsh)"

# ────────────────────────── Eza (better ls) ───────────────────────────
alias ls="eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"

# ──────────────────────────────── Yazi ────────────────────────────────
# Use y to toggle Yazi, will change the cwd unless quit with Q
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd <"$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# ───────────────────────── fzf configuration ──────────────────────────
# -- Use fd instead of fzf --
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"
export FZF_DEFAULT_OPTS=" --height ~80% --layout reverse --border \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"

# Use fd (https://github.com/sharkdp/fd) for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
_fzf_compgen_path() {
    fd --hidden --exclude .git . "$1"
}

# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
    fd --type=d --hidden --exclude .git . "$1"
}

# set up fzf key bindings and fuzzy completion
eval "$(fzf --zsh)"

# ───────────────────────── Zoxide (better cd) ─────────────────────────
# zoxide defines no ZLE widgets, so running it after syntax-highlighting is
# safe and makes its chpwd hook the last one registered (no doctor warning).
eval "$(zoxide init zsh)"
