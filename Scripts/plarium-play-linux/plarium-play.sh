#!/bin/bash
# Start Plarium Play in its own Wine prefix with portable Wine 11.23 staging
export WINEPREFIX="$HOME/Games/plarium-prefix" WINEDEBUG=-all
exec "$HOME/.local/share/bottles/runners/wine-11.23-staging-amd64-wow64/bin/wine" \
  "C:\\users\\$USER\\AppData\\Local\\PlariumPlay\\PlariumPlay.exe" "$@"
