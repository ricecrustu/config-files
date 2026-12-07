#!/usr/bin/env bash

source $HOME/dotfiles/bash_scripts/helpers.sh

set -euo pipefail

log "Updating Yazi plugins"
if has_cmd ya; then
    ya pkg upgrade
else
    echo "ya not found, skipping Yazi plugins"
fi

log "Updating tmux plugins"
TPM_UPDATE="$HOME/.config/tmux/plugins/tpm/bin/update_plugins"

if [ -x "$TPM_UPDATE" ]; then
    "$TPM_UPDATE" all
else
    echo "TPM update script not found at: $TPM_UPDATE"
    echo "Skipping tmux plugins"
fi

log "Updating herdr plugins"
if has_cmd herdr; then
    herdr plugin install cloudmanic/herdr-plus
    herdr plugin install javoscript/herdr-pickr
    herdr plugin install paulbkim-dev/vim-herdr-navigation
else
    echo "herdr not found, skipping herdr plugins"
fi

log "Updating espanso packages"
if has_cmd espanso; then
    espanso package update all
else
    echo "espanso  not found, skipping espanso packages"
fi

log "Updating Oh My Zsh plugins/themes"
if zsh -ic 'type upgrade_oh_my_zsh_all >/dev/null 2>&1'; then
    zsh -ic 'upgrade_oh_my_zsh_all'
else
    echo "upgrade_oh_my_zsh_all not found in interactive zsh, skipping"
fi

log "🦕 ... All updates Done!"
