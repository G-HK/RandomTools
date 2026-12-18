// Replacement for Wine's start.exe in the Plarium Play prefix.
// Plarium runs: start.exe "\"\"" "<url>"  (empty window title, like Windows' `start "" url`).
// Wine's start.exe treats the title as the file to open and crashes, so the login URL never opens.
// This skips /options and an empty/quote-only title, then opens the target via ShellExecute.
using System.Diagnostics;
using System.Linq;

var rest = args.ToList();
int i = 0;
bool IsTitleLike(string a) => a.Trim('"', ' ').Length == 0;
while (i < rest.Count && (rest[i].StartsWith("/") || IsTitleLike(rest[i]))) i++;
if (i >= rest.Count) return 1;
var file = rest[i];
var param = string.Join(" ", rest.Skip(i + 1).Select(a => a.Contains(' ') ? "\"" + a + "\"" : a));
try
{
    Process.Start(new ProcessStartInfo(file) { UseShellExecute = true, Arguments = param });
    return 0;
}
catch { return 2; }
