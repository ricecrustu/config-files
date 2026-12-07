# ─────────────────────────── update plugins ───────────────────────────
update_plugins() {
    "$HOME/dotfiles/bash_scripts/update_plugins.sh"
}

update_all() {
    if command -v paru >/dev/null 2>&1; then
        paru -Syu
    elif command -v brew >/dev/null 2>&1; then
        brew update && brew upgrade && brew cleanup
    fi

    update_plugins
}

# ─────────────────────────── stow dotfiles ────────────────────────────
stow_dot() {
    "$HOME/dotfiles/bash_scripts/stow/stow_dotfiles.sh" "$@"
}

# ──────────────────────── fzf custom functions ────────────────────────

# Install packages using paru (change to pacman/AUR helper of your choice)
fpi() {
    if command -v paru >/dev/null 2>&1; then
        paru -Ssq "$1" | fzf -m --preview 'paru -Si {1}' | xargs -r -o paru -S
    elif command -v brew >/dev/null 2>&1; then
        local inst=$(brew search "$@" | fzf -m)
        if [[ $inst ]]; then
            for prog in $(echo $inst); do
                brew install $prog
            done
        fi
    fi
}

# Remove installed packages (change to pacman/AUR helper of your choice)
fpd() {
    if command -v paru >/dev/null 2>&1; then
        paru -Qq | fzf -q "$1" -m --preview 'paru -Qi {1}' | xargs -r -o paru -Rns
    elif command -v brew >/dev/null 2>&1; then
        local uninst=$(brew leaves | fzf -m)
        if [[ $uninst ]]; then
            for prog in $(echo $uninst); do
                brew uninstall $prog
            done
        fi
    fi
}

# ────────────────────────── list usb devices ──────────────────────────
list_usb() {
    "$HOME/dotfiles/bash_scripts/list_usb_devices.sh"
}

# ──────────────────────────── read & write ────────────────────────────

usbrw() {
    if (($# != 1)); then
        echo "Usage: $0 INTEGER..." >&2
        exit 2
    fi

    if [[ $1 =~ ^[0-9]+$ ]]; then
        sudo chmod a+rw "/dev/hidraw$1"
    else
        echo "Argument must be a non-negative integer"
    fi
}

cx() {
    if (($# != 1)); then
        echo "Usage: $0 FILE..." >&2
        exit 2
    fi

    chmod +x $1
}

# ─────────────────────────── f5vpn on linux ───────────────────────────

f5_start() {
    if command -v f5vpn-ng >/dev/null 2>&1; then
        systemctl --user start com.f5.f5vpn.service
        systemctl --user status com.f5.f5vpn.service
    else
        echo "Command f5vpn-ng not found."
    fi
}

f5_stop() {
    if command -v f5vpn-ng >/dev/null 2>&1; then
        systemctl --user stop com.f5.f5vpn.service
        systemctl --user status com.f5.f5vpn.service
    else
        echo "Command f5vpn-ng not found."
    fi
}
