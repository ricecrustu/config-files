log() {
    printf '\n\033[1;32m==>\033[0m %s\n' "$*"
}

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

source_if_exists() {
    [ -f "$1" ] && source "$1"
}

array_contains() {
    local needle="$1"
    shift

    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done

    return 1
}
