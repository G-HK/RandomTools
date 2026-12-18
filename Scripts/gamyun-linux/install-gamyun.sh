#!/bin/bash
# Install Gamyun Oyun on Linux (tested on Fedora 45).
# Gamyun is a Java 8 client wrapped in a small Windows launcher (GamyunOyun.exe is really a JAR),
# so it runs natively with a Java 8 runtime - no Wine needed.
#
# Usage: ./install-gamyun.sh /path/to/folder-with-GamyunOyun.exe
set -euo pipefail

SRC="${1:-}"
if [ -z "$SRC" ] || [ ! -f "$SRC/GamyunOyun.exe" ]; then
  echo "Usage: $0 /path/to/folder-containing-GamyunOyun.exe" >&2
  exit 1
fi

GAME_DIR="$HOME/Games/Gamyun"
JAVA_DIR="$HOME/.local/opt"
HERE="$(cd "$(dirname "$0")" && pwd)"

# 1. Java 8 runtime (Eclipse Temurin) in the home folder - Fedora no longer ships Java 8.
if [ ! -x "$JAVA_DIR/java8/bin/java" ]; then
  echo "Downloading Temurin Java 8 JRE..."
  mkdir -p "$JAVA_DIR"
  TMP="$(mktemp -d)"
  curl -fsSL -o "$TMP/jre8.tar.gz" \
    "https://api.adoptium.net/v3/binary/latest/8/ga/linux/x64/jre/hotspot/normal/eclipse"
  tar -xzf "$TMP/jre8.tar.gz" -C "$JAVA_DIR"
  rm -rf "$TMP"
  ln -sfn "$(ls -d "$JAVA_DIR"/jdk8u*-jre | sort | tail -1)" "$JAVA_DIR/java8"
fi
"$JAVA_DIR/java8/bin/java" -version

# 2. Game files: the launcher plus the newest application_tr_*.dat (the game JAR).
mkdir -p "$GAME_DIR"
cp "$SRC/GamyunOyun.exe" "$GAME_DIR/"
LATEST_DAT="$(ls "$SRC"/application_tr_*.dat 2>/dev/null | sort | tail -1 || true)"
[ -n "$LATEST_DAT" ] && cp "$LATEST_DAT" "$GAME_DIR/"
install -m 755 "$HERE/gamyun.sh" "$GAME_DIR/gamyun.sh"

# 3. App menu entry.
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/gamyun.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Gamyun Oyun
Comment=Gamyun online games (Java)
Exec=$GAME_DIR/gamyun.sh
Path=$GAME_DIR
Icon=applications-games
Terminal=false
Categories=Game;
EOF

echo "Done. Start 'Gamyun Oyun' from the app menu or run $GAME_DIR/gamyun.sh"
