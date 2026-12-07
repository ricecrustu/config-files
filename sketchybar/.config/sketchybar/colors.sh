#!/bin/bash

set_mocha_theme() {
    ROSEWATER="f5e0dc"
    FLAMINGO="f2cdcd"
    PINK="f5c2e7"
    MAUVE="cba6f7"
    RED="f38ba8"
    MAROON="eba0ac"
    PEACH="fab387"
    YELLOW="f9e2af"
    GREEN="a6e3a1"
    TEAL="94e2d5"
    SKY="89dceb"
    SAPPHIRE="74c7ec"
    BLUE="89b4fa"
    LAVENDER="b4befe"
    TEXT="cdd6f4"
    SUBTEXT1="bac2de"
    SUBTEXT0="a6adc8"
    OVERLAY2="9399b2"
    OVERLAY1="7f849c"
    OVERLAY0="6c7086"
    SURFACE2="585b70"
    SURFACE1="45475a"
    SURFACE0="313244"
    BASE="1e1e2e"
    MANTLE="181825"
    CRUST="11111b"
}

set_latte_theme() {
    ROSEWATER="dc8a78"
    FLAMINGO="dd7878"
    PINK="ea76cb"
    MAUVE="8839ef"
    RED="d20f39"
    MAROON="e64553"
    PEACH="fe640b"
    YELLOW="df8e1d"
    GREEN="40a02b"
    TEAL="179299"
    SKY="04a5e5"
    SAPPHIRE="209fb5"
    BLUE="1e66f5"
    LAVENDER="7287fd"
    TEXT="4c4f69"
    SUBTEXT1="5c5f77"
    SUBTEXT0="6c6f85"
    OVERLAY2="7c7f93"
    OVERLAY1="8c8fa1"
    OVERLAY0="9ca0b0"
    SURFACE2="acb0be"
    SURFACE1="bcc0cc"
    SURFACE0="ccd0da"
    BASE="eff1f5"
    MANTLE="e6e9ef"
    CRUST="dce0e8"
}

# Attempt to read the AppleInterfaceStyle to get the system appearance setting
appearance=$(defaults read -g AppleInterfaceStyle 2>/dev/null)

# Check the result and return "light" or "dark"
if [ "$appearance" == "Dark" ]; then
    set_mocha_theme
else # catppuccin latte theme
    set_latte_theme
fi

export ROSEWATER FLAMINGO PINK MAUVE RED MAROON PEACH YELLOW GREEN TEAL SKY SAPPHIRE BLUE LAVENDER TEXT SUBTEXT1 SUBTEXT0 OVERLAY2 OVERLAY1 OVERLAY0 SURFACE2 SURFACE1 SURFACE0 BASE MANTLE CRUST

export BAR_COLOR="0xFF$BASE"         # base
export ITEM_BG_COLOR="0xff$SURFACE0" # surface
export ACCENT_COLOR="0xff$MAUVE"     # yellow
export TEXT_COLOR="0xff$TEXT"        # text
