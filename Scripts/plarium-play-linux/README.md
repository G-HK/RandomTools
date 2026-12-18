# Plarium Play on Linux (Wine)

Run the Plarium Play launcher (RAID: Shadow Legends, Mech Arena, ...) on Linux with Wine, **including
Facebook / Google login**. Tested on Fedora 45, KDE Plasma (Wayland), Wine 11.23 staging.

![Plarium Play running on Fedora](screenshot.png)

## Install

```bash
./install-plarium-play.sh ~/Downloads/PlariumPlaySetup.exe
```

Needs `curl`, `xdg-utils` and the .NET SDK (`sudo dnf install dotnet-sdk-11.0`) to build the login fix.
When the installer window appears, click **Continue**. Plarium Play starts by itself when it is done.

## Problems found and how they are fixed

| Problem | Cause | Fix |
|---------|-------|-----|
| No Wine on the system | – | Portable [Kron4ek Wine](https://github.com/Kron4ek/Wine-Builds) 11.23 staging (wow64) in the Bottles runner folder, so it also shows up in Bottles. No sudo needed. |
| Installer window is a **black box** | The installer's WPF (.NET) interface does not draw with hardware acceleration under Wine | Registry: `HKCU\Software\Microsoft\Avalon.Graphics` → `DisableHWAcceleration = 1` |
| Installer ignores `/quiet` | It has a custom installer interface | Run it normally and click **Continue** |
| **Facebook / Google login**: "waiting for authorization", browser never opens | Plarium runs `start.exe "\"\"" "<login url>"`. Windows treats the empty `""` as the window title; Wine's `start.exe` tries to open it as a file and crashes, so the URL never reaches the browser | Replacement `start.exe`, see [`Tools/wine-start-fix`](../../Tools/wine-start-fix) |
| Login result must come back to the app | The browser returns via a `plariumplay://` link, which Linux does not know | `plarium-url.sh` + a `.desktop` handler registered for `x-scheme-handler/plariumplay` |

## Files

| File | Purpose |
|------|---------|
| `install-plarium-play.sh` | Full setup: Wine, prefix, fixes, installer, menu entry, link handler |
| `plarium-play.sh` | Starts Plarium Play in its prefix (`~/Games/plarium-prefix`) |
| `plarium-url.sh` | Hands `plariumplay://` links from the browser to Plarium Play (`wine start <url>`) |
| `screenshot.png` | Plarium Play running on Fedora |

## Logging in with Facebook

1. In Plarium Play click **Log in → Facebook**. Your Linux browser opens the Facebook page.
2. Log in. At the end the browser asks to open the link with an app (`xdg-open` / Plarium Play): allow it.

## Debugging

Plarium's own logs are encrypted. To see what Wine does when a link should open:

```bash
WINEPREFIX=~/Games/plarium-prefix WINEDEBUG=+exec,+winebrowser,+process \
  ~/.local/share/bottles/runners/wine-11.23-staging-amd64-wow64/bin/wine \
  'C:\users\'"$USER"'\AppData\Local\PlariumPlay\PlariumPlay.exe' 2> trace.log
```
