#!/bin/bash
# Build start.exe (Windows x64, self-contained single file, ~14 MB) with the .NET SDK on Linux.
# Output: ./out/start.exe
set -euo pipefail
cd "$(dirname "$0")"
command -v dotnet >/dev/null || { echo "dotnet SDK not found (Fedora: sudo dnf install dotnet-sdk-11.0)" >&2; exit 1; }
dotnet publish -c Release -o out
ls -la out/start.exe
