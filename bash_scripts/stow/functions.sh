usage() {
    cat <<EOF
Usage: stow_dotfiles [OPTIONS]

Options:
    -n, --dry-run         Show what would be done
    -nf, --no-folding     Disable any further tree folding or refolding
    -D, --delete          Unstow packages
    -R, --restow          Restow packages
    -h, --help            Show this help

Environment:
    DOTFILES_DIR          Dotfiles repo path. Default: \$HOME/dotfiles
    TARGET_DIR            Stow target path. Default: \$HOME
EOF
}

flag_case() {
    case "$1" in
    -n | --dry-run)
        COMMON_STOW_FLAGS+=(--no)
        ;;
    -nf | --no-folding)
        COMMON_STOW_FLAGS+=(--no-folding)
        ;;
    -D | --delete)
        STOW_ACTION=(-D)
        ;;
    -R | --restow)
        STOW_ACTION=(-R)
        ;;
    -h | --help)
        usage
        exit 0
        ;;
    *)
        EXTRA_FLAGS+=("$1")
        ;;
    esac
}

parse_flags() {
    while [[ $# -gt 0 ]]; do
        flag_case "$1"

        shift
    done
}

update_operation() {
    local action="$1"
    shift

    if [[ $# -gt 0 ]]; then
        REQUESTED_OPERATIONS+=("$action $*")
    fi
}

parse_args() {
    local current_action="-S"
    local cur_pkgs=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
        -S | --stow)
            update_operation "$current_action" "${cur_pkgs[@]}"
            current_action="-S"
            cur_pkgs=()
            ;;
        -D | --delete)
            update_operation "$current_action" "${cur_pkgs[@]}"
            current_action="-D"
            cur_pkgs=()
            ;;
        -R | --restow)
            update_operation "$current_action" "${cur_pkgs[@]}"
            current_action="-R"
            cur_pkgs=()
            ;;
        --)
            # Remaining arguments are literal package names.
            shift

            while [[ $# -gt 0 ]]; do
                cur_pkgs+=("$1")
                shift
            done

            break
            ;;
        -*)
            # General flags: dry-run, no-folding, help, etc.
            flag_case "$1"
            ;;
        *)
            cur_pkgs+=("$1")
            ;;
        esac

        shift
    done

    update_operation "$current_action" "${cur_pkgs[@]}"
}

get_path() {
    local package="$1"
    if array_contains "$package" "${DOT_PATH[@]}"; then
        echo "$TARGET_DIR/.$package"
    elif array_contains "$package" "${NO_PARENT_DIR[@]}"; then
        echo "$TARGET_DIR"
    elif [[ -v SPECIAL_PATH["$package"] ]]; then
        echo "$TARGET_DIR/${SPECIAL_PATH[$package]}"
    else
        echo "$TARGET_DIR/.config/$package"
    fi
}

validate_stow() {
    if [[ ! -d "$DOTFILES_DIR/$1" ]]; then
        log "Skipping missing package: $1"
        return
    fi

    local package_path="$(get_path $1)"
    if [[ ! -d "$package_path" ]]; then
        mkdir -p "$package_path"
        log "Created dir: $package_path"
    fi
}

stow_packages() {
    local action="$1"
    shift

    for package in "$@"; do
        validate_stow "$package"
        log "Stowing $package with $action"
        if [[ ${#EXTRA_FLAGS[@]} -gt 0 ]]; then
            echo "-> EXTRA FLAGS: ${EXTRA_FLAGS[@]}"
        fi
        # echo "${COMMON_STOW_FLAGS[@]}" "${EXTRA_FLAGS[@]}" "$action" "$package"
        stow "${COMMON_STOW_FLAGS[@]}" "${EXTRA_FLAGS[@]}" "$action" "$package"
    done
}
