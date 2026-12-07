#!/bin/bash

source $CONFIG_DIR/colors.sh

sketchybar --add item front_app left \
    --set front_app icon.color="0xFF${YELLOW}" \
    icon.font="sketchybar-app-font:Regular:16.0" \
    label.color="0xFF${YELLOW}" \
    script="$PLUGIN_DIR/front_app.sh" \
    display="active" \
    --subscribe front_app front_app_switched
