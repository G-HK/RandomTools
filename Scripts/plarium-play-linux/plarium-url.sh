#!/bin/bash
# Pass plariumplay:// links (e.g. Facebook/Google login callbacks) from Linux to Plarium Play in Wine
export WINEPREFIX="$HOME/Games/plarium-prefix" WINEDEBUG=-all
exec "$HOME/.local/share/bottles/runners/wine-11.23-staging-amd64-wow64/bin/wine" start "$1"
