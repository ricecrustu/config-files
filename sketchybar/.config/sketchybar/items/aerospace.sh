#!/bin/bash
source $CONFIG_DIR/colors.sh
source $CONFIG_DIR/utils/aerospace.sh

sketchybar --add event aerospace_workspace_change

create_aerospace_workspaces

# Render a '>' separator between the spaces and the front app
# Since there is only one (and 36 window items), it's also
# an efficient place to handle aerospace events once per event
sketchybar --add item workspace_separator left \
    --set workspace_separator icon="􀆊" \
    icon.color=$ACCENT_COLOR \
    icon.padding_left=4 \
    background.drawing=off \
    display="active" \
    --subscribe workspace_separator front_app_switched \
    --subscribe workspace_separator aerospace_workspace_change
