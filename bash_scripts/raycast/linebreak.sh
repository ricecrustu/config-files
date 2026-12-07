#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Replace \n with Line Breaks
# @raycast.mode silent
# @raycast.packageName Text Utils

# Optional parameters:
# @raycast.icon 📝
# @raycast.description Replace \n in clipboard with actual line breaks and paste

# Get clipboard content and replace \n with actual line breaks
pbpaste | sed 's/\\n/\n/g; s/\\t/\t/g' | pbcopy

# Paste the converted text
osascript -e 'tell application "System Events" to keystroke "v" using command down'
