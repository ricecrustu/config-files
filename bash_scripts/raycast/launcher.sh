launch_app() {
    local app="$1"

    "$opener" -b "$bundle_id"

    # Wait roughly up to 20 seconds, plus query time.
    for ((attempt = 0; attempt < 200; attempt++)); do
        window_json=$(
            "$ctl" query windows \
                --bundle-id "$bundle_id" \
                --focused \
                --fields id,scratchpad-index \
                --format json |
                "$jq" -c '.result.payload.windows[0] // empty'
        )

        if [[ -n "$window_json" ]]; then
            # "assign" toggles membership, so skip it if already assigned.
            current_slot=$(
                "$jq" -r '.scratchpadIndex // 0' <<<"$window_json"
            )

            if [[ "$current_slot" != "$slot" ]]; then
                "$ctl" command scratchpad assign "$slot"
            fi

            "$ctl" command scratchpad toggle "$slot"

            "$opener" -g "raycast://customWindowManagementCommand?position=center&absoluteWidth=${WIN_WIDTH}&absoluteHeight=${WIN_HEIGHT}"
            # echo "width: ${WIN_WIDTH}; height: ${WIN_HEIGHT}"

            exit 0
        fi

        sleep 0.1
    done

    printf '%s\n' \
        "$app did not become focused; no scratchpad assignment was made." >&2
    exit 1
}
