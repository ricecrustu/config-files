#!/usr/bin/env bash

# make sure it's executable with:
# chmod +x ~/.config/sketchybar/plugins/aerospace.sh

source $CONFIG_DIR/utils/aerospace.sh

if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
    set_workspace_focused "$1"
else
    set_workspace_unfocused "$1"
fi
