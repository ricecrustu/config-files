# ─────────────────────────── common aliases ───────────────────────────
alias c="clear -x"
alias cc="cd && clear -x"
alias e="exit"

# ─────────────────────────── venv activate ────────────────────────────
alias uactivate="source ./.venv/bin/activate"

# ──────────────────────────────── tmux ────────────────────────────────
alias ta="tmux attach"
alias tn="tmux new-session"
alias tk="tmux kill-server"
alias tls="tmux list-sessions"
alias ts="tmuxinator start"

# ────────────────────────────── lazygit ───────────────────────────────
alias lg="lazygit"

# ──────────────────────────────── stow ────────────────────────────────
alias stow="bash ~/dotfiles/bash_scripts/stow/stow_packages.sh"

# ──────────────────────── ghostty ssh wrapper ─────────────────────────
# only avilable in ghostty v1.4+
# alias ssh='ghostty +ssh'
