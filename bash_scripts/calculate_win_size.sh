clamp() {
    local value="$1"
    local minimum="$2"
    local maximum="$3"

    if ((value < minimum)); then
        echo "$minimum"
    elif ((maximum != 0 && value > maximum)); then
        echo "$maximum"
    else
        echo "$value"
    fi
}

calculate_win_size() {
    read -r monitor_width monitor_height < <(
        "$ctl" query displays --current --fields visible-frame --format json |
            "$jq" -r '
              .result.payload.displays[0].visibleFrame
              | "\(.width | floor) \(.height | floor)"
          '
    )

    WIN_WIDTH=$(clamp \
        "$((monitor_width * WIN_WIDTH_RATIO / 100))" \
        "$WIN_MIN_WIDTH" "$WIN_MAX_WIDTH")

    WIN_HEIGHT=$(clamp \
        "$((monitor_height * WIN_HEIGHT_RATIO / 100))" \
        "$WIN_MIN_HEIGHT" "$WIN_MAX_HEIGHT")

    # Ensure the window fits even when the monitor is smaller than the minimum.
    if ((WIN_WIDTH > monitor_width)); then
        WIN_WIDTH=$monitor_width
    fi

    if ((WIN_HEIGHT > monitor_height)); then
        WIN_HEIGHT=$monitor_height
    fi

    return 0
}
