# wine-start-fix

A drop-in replacement for Wine's `start.exe` that handles an **empty window title**, like
`start "" "https://..."` on Windows.

## The problem

On Windows, the first quoted argument to `start` is the window title, so

```
start "" "https://example.com"
```

opens the URL. Some programs (for example **Plarium Play** for its Facebook/Google login) call it as

```
C:\windows\system32\start.exe "\"\"" "https://www.facebook.com/dialog/oauth?..."
```

Wine's `start.exe` treats the `""` as the file to open, calls `ShellExecute` on `""`, fails, and
crashes (`Unhandled exception c0000005`). The URL never reaches the browser, and the app hangs at
"waiting for authorization".

## The fix

`Program.cs` skips `/options` and any empty or quote-only title, then opens the first real argument
with `ShellExecute` (`Process.Start` with `UseShellExecute = true`). Wine sends URLs on to
`winebrowser` → `xdg-open` → your Linux browser.

## Build and install

Needs the .NET SDK (`sudo dnf install dotnet-sdk-11.0`). It builds a Windows x64 exe on Linux.

```bash
./build.sh                                       # -> out/start.exe (self-contained, ~14 MB)
./install.sh ~/Games/plarium-prefix ~/.local/share/bottles/runners/wine-11.23-staging-amd64-wow64/bin
./install.sh <prefix> <wine-bin> --uninstall     # restore Wine's original start.exe
```

`install.sh` keeps Wine's original as `start.exe.wine-orig` and sets the DLL override
`start.exe = native`, so Wine uses this file instead of its builtin.

## Test

```bash
WINEPREFIX=~/Games/plarium-prefix WINEDEBUG=+winebrowser wine out/start.exe '""' "https://example.com/?a=1&b=2"
# expected: winebrowser ... Trying "xdg-open" "https://example.com/?a=1&b=2"
```

## Scope

It only covers what such programs need (open a file or URL). Other `start` options such as `/wait`
and `/unix` are skipped, not run. Install it only in prefixes that need it.
