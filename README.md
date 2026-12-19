# RandomTools

A collection of small scripts and tools, mostly for getting Windows-only programs and games to run on
Linux (tested on Fedora 45, KDE Plasma).

## Scripts

| Folder | What it does |
|--------|--------------|
| [`Scripts/gamyun-linux`](Scripts/gamyun-linux) | Runs the **Gamyun Oyun** game client on Linux with Java 8, no Wine needed |
| [`Scripts/plarium-play-linux`](Scripts/plarium-play-linux) | Runs **Plarium Play** with Wine, including Facebook/Google login |

## Tools

| Folder | What it does |
|--------|--------------|
| [`Tools/wine-start-fix`](Tools/wine-start-fix) | Replacement `start.exe` for Wine that handles `start "" <url>` (fixes app logins that never open the browser) |

## Layout

Each script or tool has its own folder with:

- `README.md`: what it is, why it is needed, how to use it
- the scripts / source code
- `screenshot.png` where it makes sense

## License

[MIT](LICENSE)
