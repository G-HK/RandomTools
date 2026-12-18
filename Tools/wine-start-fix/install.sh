#!/bin/bash
# Install the built start.exe into a Wine prefix, replacing Wine's own start.exe.
# Wine's original is kept as start.exe.wine-orig; run with --uninstall to restore it.
#
# Usage: ./install.sh <WINEPREFIX> <wine-bin-dir> [--uninstall]
set -euo pipefail
PREFIX="${1:?Usage: $0 <WINEPREFIX> <wine-bin-dir> [--uninstall]}"
WINE_BIN="${2:?Usage: $0 <WINEPREFIX> <wine-bin-dir> [--uninstall]}"
S32="$PREFIX/drive_c/windows/system32"
export WINEPREFIX="$PREFIX" WINEDEBUG=-all

if [ "${3:-}" = "--uninstall" ]; then
  [ -f "$S32/start.exe.wine-orig" ] && mv "$S32/start.exe.wine-orig" "$S32/start.exe"
  "$WINE_BIN/wine" reg delete 'HKCU\Software\Wine\DllOverrides' /v start.exe /f || true
  echo "Restored Wine's original start.exe"
  exit 0
fi

BUILT="$(cd "$(dirname "$0")" && pwd)/out/start.exe"
[ -f "$BUILT" ] || { echo "Build first: ./build.sh" >&2; exit 1; }
[ -f "$S32/start.exe.wine-orig" ] || cp -p "$S32/start.exe" "$S32/start.exe.wine-orig"
cp "$BUILT" "$S32/start.exe"
# Make Wine load this file instead of its builtin start.exe
"$WINE_BIN/wine" reg add 'HKCU\Software\Wine\DllOverrides' /v start.exe /d native /f
echo "Installed start.exe fix into $PREFIX"
