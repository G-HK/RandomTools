#!/bin/bash
# Install Plarium Play on Linux with Wine (tested on Fedora 45, KDE Plasma, Wine 11.23 staging).
#
# What it does:
#   1. Downloads a portable Wine build (Kron4ek, wow64) into the Bottles runner folder.
#   2. Creates a dedicated Wine prefix (~/Games/plarium-prefix), set to Windows 10.
#   3. Disables WPF hardware acceleration (otherwise the installer window is black), and the GPU path
#      of flash_wrapper.exe (otherwise Flash games such as Stormfall show a black screen).
#   4. Installs the start.exe fix from Tools/wine-start-fix (needed for Facebook/Google login).
#   5. Runs PlariumPlaySetup.exe (click "Continue" in its window).
#   6. Adds an app menu entry and a plariumplay:// link handler (login callback).
#
# Usage: ./install-plarium-play.sh /path/to/PlariumPlaySetup.exe
# Needs: curl, tar, xdg-utils, and the .NET SDK (dotnet) to build the start.exe fix.
set -euo pipefail

SETUP="${1:-}"
if [ -z "$SETUP" ] || [ ! -f "$SETUP" ]; then
  echo "Usage: $0 /path/to/PlariumPlaySetup.exe" >&2
  exit 1
fi

WINE_VER="11.23"
WINE_NAME="wine-${WINE_VER}-staging-amd64-wow64"
RUNNERS="$HOME/.local/share/bottles/runners"
WINE_BIN="$RUNNERS/$WINE_NAME/bin"
export WINEPREFIX="$HOME/Games/plarium-prefix"
export WINEDEBUG=-all
HERE="$(cd "$(dirname "$0")" && pwd)"
FIX_DIR="$(cd "$HERE/../../Tools/wine-start-fix" && pwd)"

# 1. Portable Wine
if [ ! -x "$WINE_BIN/wine" ]; then
  echo "Downloading $WINE_NAME..."
  mkdir -p "$RUNNERS"
  TMP="$(mktemp -d)"
  curl -fsSL -o "$TMP/wine.tar.xz" \
    "https://github.com/Kron4ek/Wine-Builds/releases/download/${WINE_VER}/${WINE_NAME}.tar.xz"
  tar -xJf "$TMP/wine.tar.xz" -C "$RUNNERS"
  rm -rf "$TMP"
fi
"$WINE_BIN/wine" --version

# 2 + 3. Prefix, Windows 10, WPF software rendering
"$WINE_BIN/wineboot" -i
"$WINE_BIN/wine" reg add 'HKCU\Software\Wine' /v Version /d win10 /f
"$WINE_BIN/wine" reg add 'HKCU\Software\Microsoft\Avalon.Graphics' /v DisableHWAcceleration /t REG_DWORD /d 1 /f

# Flash games (e.g. Stormfall: Age of War) run in flash_wrapper.exe, an old CEF browser whose GPU path
# (ANGLE: libGLESv2/libEGL on Direct3D) shows only a black window under Wine. Disabling those two DLLs
# for flash_wrapper.exe only makes CEF fall back to software rendering.
# Do NOT disable d3d9/d3d11 instead: libcef.dll imports them, so flash_wrapper.exe would not start at all.
FW_KEY='HKCU\Software\Wine\AppDefaults\flash_wrapper.exe\DllOverrides'
"$WINE_BIN/wine" reg add "$FW_KEY" /v libglesv2 /d "" /f
"$WINE_BIN/wine" reg add "$FW_KEY" /v libegl /d "" /f

# 4. start.exe fix
"$FIX_DIR/build.sh"
"$FIX_DIR/install.sh" "$WINEPREFIX" "$WINE_BIN"

# 5. Run the installer (GUI: click Continue). Plarium Play starts by itself when done.
echo "Running the Plarium Play installer - click 'Continue' in its window..."
"$WINE_BIN/wine" "$SETUP" || true

# 6. Launcher scripts, menu entry, plariumplay:// handler
mkdir -p "$HOME/Games" "$HOME/.local/share/applications"
install -m 755 "$HERE/plarium-play.sh" "$HOME/Games/plarium-play.sh"
install -m 755 "$HERE/plarium-url.sh" "$HOME/Games/plarium-url.sh"

cat > "$HOME/.local/share/applications/plarium-play.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Plarium Play
Comment=Plarium game launcher (Wine)
Exec=$HOME/Games/plarium-play.sh
Icon=applications-games
Terminal=false
Categories=Game;
StartupWMClass=plariumplay.exe
EOF

cat > "$HOME/.local/share/applications/plarium-play-url.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Plarium Play (login link handler)
Exec=$HOME/Games/plarium-url.sh %u
Terminal=false
NoDisplay=true
MimeType=x-scheme-handler/plariumplay;
EOF

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
xdg-mime default plarium-play-url.desktop x-scheme-handler/plariumplay

echo "Done. Start 'Plarium Play' from the app menu or run ~/Games/plarium-play.sh"
