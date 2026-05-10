#!/bin/bash
# Force the script to look at your primary monitor
export DISPLAY=:0
export GDK_BACKEND=x11

cd "$HOME/exopam emulator"
bash "./launcher.sh"
