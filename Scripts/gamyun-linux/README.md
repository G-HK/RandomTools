# Gamyun Oyun on Linux

Run the Gamyun Oyun game client (Okey, Tavla, Batak, Pişti, ...) on Linux. Tested on Fedora 45.

![Gamyun Oyun running on Fedora](screenshot.png)

## Why this works without Wine

`GamyunOyun.exe` looks like a Windows program, but it is really a small **Java launcher**: a JAR file
with a Windows stub in front of it. It loads the newest `application_tr_*.dat` file (the actual game,
also a JAR) from its own folder and updates it automatically.

So it only needs a **Java 8 runtime with graphics support**. Fedora no longer packages Java 8, and the
default `java-*-openjdk-headless` packages cannot open windows, so the script downloads
[Eclipse Temurin 8](https://adoptium.net/) into your home folder. No sudo needed.

## Install

```bash
./install-gamyun.sh /path/to/folder-with-GamyunOyun.exe
```

This:

1. Downloads the Temurin Java 8 JRE to `~/.local/opt/java8`.
2. Copies `GamyunOyun.exe` and the newest `application_tr_*.dat` to `~/Games/Gamyun`.
3. Installs `gamyun.sh` (the start script) and an app menu entry **"Gamyun Oyun"**.

## Files

| File | Purpose |
|------|---------|
| `install-gamyun.sh` | One-time setup (Java 8, game files, menu entry) |
| `gamyun.sh` | Starts the game with Java 8 (`java -jar GamyunOyun.exe`) |
| `screenshot.png` | The game running on Fedora (KDE Plasma, Wayland via XWayland) |

## Notes

- On the first start the launcher downloads the newest game version by itself.
- Old Windows crash logs (`hs_err_pid*.log`) and the bundled Windows `jre` folder are not needed.
