#!/bin/bash
# Start Gamyun Oyun with the Java 8 runtime in ~/.local/opt/java8
cd "$(dirname "$(readlink -f "$0")")"
exec "$HOME/.local/opt/java8/bin/java" -Dawt.useSystemAAFontSettings=on -jar GamyunOyun.exe "$@"
