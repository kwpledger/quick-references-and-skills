# Shared Windows scripts

These instructions apply to this folder and its subfolders. Maintain one shared
version of each script for Helios, Hephaestus, and the work PC.

## Preserve existing behavior

- Add work PC support without changing how either personal PC behaves. Preserve
  existing commands, prompts, defaults, target folders, and elevation behavior
  unless the user explicitly requests a change.
- If a machine needs different behavior, isolate that difference and keep the
  common logic shared. If a change would break another PC, explain the conflict
  and ask before proceeding.

## Make scripts portable

- Use environment variables such as %USERPROFILE%, %LOCALAPPDATA%, and
  $env:USERPROFILE. Use %~dp0 or $PSScriptRoot for files beside the script.
  Quote paths and use -LiteralPath in PowerShell. Handle spaces and apostrophes.
- Detect available commands, versions, and folders before branching on a computer
  name. Prefer a local override for differences that cannot be detected. Keep
  credentials and private machine settings out of Git.
- Do not assume a particular Terminal profile name, Desktop location, or drive
  mapping. A drive mounted as G: during a transfer may be D: in normal use.
- If a prerequisite is missing, identify it and explain which operation was
  skipped. Never report a failed or skipped operation as successful.

## Verify changes

- Check both personal profile paths, C:\Users\Kevin's Desktop PC and
  C:\Users\kwp2, plus the work PC configuration when available. Exercise both
  the existing and new code paths. Parse embedded PowerShell as well as testing
  the batch launcher.
- Use dry runs or harmless substitutes for installs, Git transfers, registry
  edits, and other side effects unless the user requests live execution.
- Report which machines were tested directly, which cases were simulated, and
  what still needs verification.