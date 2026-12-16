# Terminal Quick Reference

**Authored by:** Kevin Pledger

**Verified (and occasionally updated) by:** Claude

**Last updated:** December 10, 2026

CMD, PowerShell, Bash — plus paths, redirection, and orientation.

---

## 1. The Three Shells, at a Glance

| | CMD (Command Prompt) | PowerShell | Linux / Bash (Git Bash, WSL) |
|---|---|---|---|
| **Age** | Old Windows shell | Newer Windows shell | Unix standard |
| **Flag style** | Forward slashes — `/S /F /A` | Dashes — `-Recurse -Force` | Dashes — `-r -f -a` |
| **Path style** | Backslashes | Accepts **both** `C:\Users` and `C:/Users` | Forward slashes |
| **Typical commands** | `dir`, `cd`, `copy`, `del`, `type`, `tree` | `Get-ChildItem`, `Set-Location`, `Copy-Item`, `Remove-Item` | `ls`, `cd`, `cp`, `rm`, `cat`, `find`, `grep` |

PowerShell carries aliases that mimic both CMD and Linux — `dir`, `ls`, and `cd` all work. It also runs most CMD commands, but **flag handling differs**, which is where things break.

### 1.1. Windows PowerShell 5.1 vs PowerShell 7

**Note:** Command Prompt and PowerShell will both open in Windows Terminal. In fact, so will Windows PowerShell. They are different programs. Windows PowerShell (blue icon) is an old version. It has been superseded by PowerShell 7 (x64) (black icon, just referred to in Windows as PowerShell). You want to use this one as it has more functionality. The first time you use it, you need to go into the settings dropdown on Terminal. In the Default Profile dropdown, select the PowerShell with the black icon. This will ensure that you always have the better version load.

How to tell which one you are in: The icon color only helps at launch; if you're already in a tab you need a check: `$PSVersionTable.PSVersion`
- Major version 5.1 = Windows PowerShell (the old one)
- Major version 7.x = PowerShell 7.
- The executables differ too: old is powershell.exe, new is pwsh.exe — useful when writing scripts or shortcuts that must hit the right one.

---

## 2. Listing Files and Folders

| Goal | CMD | PowerShell | Linux |
|---|---|---|---|
| Tree, folders only | `tree` | `Get-ChildItem -Recurse -Directory` | — |
| Tree, folders + files | `tree /F /A` | `Get-ChildItem -Recurse` | — |
| Flat recursive listing | `dir /S` | `Get-ChildItem -Recurse \| Select-Object FullName` | `ls -R` or `find .` |
| Just this folder | `dir` | `ls` | `ls` |

Flag meanings: `/F` = show **F**iles · `/A` = **A**SCII characters (for `tree`) and **A**ttributes (for `dir`) · `/S` = include **S**ubdirectories

---

## 3. Flag Gotchas

**The underlying rule behind the gotchas collected here:** External `.com`/`.exe` commands take their own flags anywhere; PowerShell aliases that shadow CMD command names do not.

| Command | Valid flags | Trap |
|---|---|---|
| `tree` | `/F` `/A` | Case and order don't matter — `/F /A` == `/a /f` |
| `dir` | `/S` `/A` `/B` `/O` | **No `/F`** — that's a `tree` flag |

**When PowerShell rejects a CMD command** (symptom: *"Too many parameters"* or other weirdness), pick one:

1. Tunnel through CMD — `cmd /c "tree /F /A"`
2. Call the `.com` binary directly — `tree.com /F /A`
3. Use the PowerShell native equivalent — `Get-ChildItem -Recurse`

---

## 4. Redirecting Output to a File

Same syntax in all three shells:

| Operator | Effect |
|---|---|
| `> file.txt` | Overwrite, or create new |
| `>> file.txt` | Append to existing |

*Note: The redirection encoding changed between PowerShell 5.1 and 7.*
1. Windows PowerShell 5.1: `>` and `>>` write **UTF-16LE**
2. PowerShell 7: they write **UTF-8**, no **BOM**

```powershell
tree /F /A > structure.txt
```
```cmd
dir "C:\Unity Projects\RHWM Emergency Response v0.5" /s > "C:\Unity Projects\RHWM Emergency Response v0.5\structure.txt"
```

---

## 5. Auto-Suggestions (PSReadLine Predictions)

### Turning predictions on and off

| Command | Does |
|---|---|
| `Set-PSReadLineOption -PredictionSource None` | Turn inline predictions off |
| `Set-PSReadLineOption -PredictionSource History` | Predict from your command history |
| `Set-PSReadLineOption -PredictionSource HistoryAndPlugin` | History **plus** installed predictor modules (Azure, Git) |
| `Set-PSReadLineOption -PredictionViewStyle ListView` | Show predictions as a list instead of inline (`F2` toggles) |

These apply to the current session only. To make one permanent, put the line in
your profile: `notepad $PROFILE` (click Yes if prompted to create the file).

### Clearing history — there are three of them

⚠️ `Clear-History` alone does **not** stop old commands from being suggested.
PowerShell keeps history in three separate places:

| Layer | Cleared by |
|---|---|
| Session history (what `Get-History` returns) | `Clear-History` |
| PSReadLine's in-memory buffer | `[Microsoft.PowerShell.PSConsoleReadLine]::ClearHistory()` |
| PSReadLine's persistent file (survives restarts) | Clearing `(Get-PSReadLineOption).HistorySavePath` |

Predictions draw from the **PSReadLine** layers, which is why `Clear-History`
looks like it did nothing.

Add to `$PROFILE` to clear all three at once:

```powershell
function Clear-FullHistory {
    Clear-History
    [Microsoft.PowerShell.PSConsoleReadLine]::ClearHistory()
    Clear-Content (Get-PSReadLineOption).HistorySavePath -ErrorAction SilentlyContinue
}
Set-Alias -Name clh -Value Clear-FullHistory
```
Then just run `clh`. Order matters: the in-memory buffer is cleared before the
file, or PSReadLine can write its entries straight back.

**Before relying on the alias:** run `Get-Alias clh` to confirm nothing already owns it. `clhy` is the built-in alias for `Clear-History`; `clh` appears to be free. `Set-Alias` overwrites silently, so a collision would shadow the existing alias without any warning.

---

## 6. Paths & Orientation

### Path conventions

| Shell | Example |
|---|---|
| Windows | `C:\Users\pledger2\Documents` |
| Linux | `/home/pledger2/documents` |
| PowerShell | either — `C:\Users` or `C:/Users` |

**Always quote paths with spaces:**

```powershell
cd "C:\Unity Projects\RHWM Emergency Response v0.5"
```

### "Where am I?"

| Goal | CMD | PowerShell | Linux |
|---|---|---|---|
| Show current folder | `cd` (no arguments) | `pwd` or `Get-Location` | `pwd` |
| Change folder | `cd "path\to\folder"` | same | same |

### Skip the `cd` entirely

In Windows File Explorer: right-click empty space inside the folder --> **Open in Terminal**. PowerShell opens already in that folder. Hold Ctrl and Shift while clicking **Open in Terminal** to open PowerShell in administrator mode.

### Passing a value from CMD to PowerShell (hybrid `.bat` files)

A path pasted into a quoted string breaks if the path itself contains a quote. `C:\Users\Kevin's Desktop PC` ends a `'...'` string at the apostrophe. Hand the value over as an **environment variable** instead:

```bat
set "SELF=%~f0"
powershell -NoProfile -Command "$f=$env:SELF; Get-Content -LiteralPath $f"
```

1. `set "SELF=..."` stores the value in cmd's environment.
2. The `powershell`/`pwsh` child process gets a copy of that environment.
3. PowerShell reads it as `$env:SELF`. The path never appears in the command text, so no character in it can break the quoting.

| Written in PowerShell | PowerShell reads it as | Result |
|---|---|---|
| `$f=SELF` | A command named `SELF` | Error: "not recognized" |
| `$f='SELF'` | The literal text S-E-L-F | Looks for a file named `SELF` |
| `$f=$env:SELF` | The environment variable `SELF` | ✅ The real path |
| `$f='%~f0'` | Whatever cmd pasted in | Breaks on any path with an apostrophe |

Same variable, different syntax per shell: `%SELF%` in CMD · `$env:SELF` in PowerShell · `$SELF` in Bash.

---

## 7. Things I Learned the Hard Way

- `tree` flag order and case don't matter (`/F /A` == `/a /f`).
- `dir` has no `/F` flag — that belongs to `tree`.
- *"Too many parameters - -f"* usually means mixed-up commands, or being in PowerShell when the syntax was CMD.
- PowerShell opens in `C:\Users\<me>` by default. `cd` to the project folder **before** running Git commands.
- `cmd1 && cmd2` chaining requires PowerShell 7. If it throws a syntax error, you're in Windows PowerShell 5.1 — check with `$PSVersionTable.PSVersion`. See §1.1.
- Quote paths with spaces. Always.
- An apostrophe in a path (Helios: `Kevin's Desktop PC`) breaks `'%~f0'` inside a PowerShell command. Use `set "SELF=%~f0"` and `$env:SELF`. See §6, "Passing a value from CMD to PowerShell."
