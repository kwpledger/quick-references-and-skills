<# :
@echo off
REM ============================================================
REM  sit-pull.bat  -  the "sit-pull" half of sit-pull-stand-push
REM  Runs `git pull` in every repo subfolder of the roots below.
REM  (Hybrid file: cmd runs this header, PowerShell runs the rest.)
REM  Shared defaults for all PCs. Configure sweep folders below;
REM  the user folder comes from $env:USERPROFILE.
REM ============================================================
title Sit-Pull
set "SELF=%~f0"
pwsh -NoProfile -ExecutionPolicy Bypass -NoExit -Command "iex ((Get-Content -LiteralPath $env:SELF) | Where-Object { $skip -or ($_ -match '^#>') -and ($skip = $true) } | Out-String)"
exit /b
#>

# ---- Folders to sweep (add/remove roots here) ----
$roots = @(
    'D:\github-repos',
    'D:\_imported-github-repos'
)

# ---- Single repos to include directly, without sweeping their parent folder ----
$singles = @(
    "$env:USERPROFILE\.claude"
)

# Every sweep root and every single repo, in that order
$targets = @($roots   | ForEach-Object { [pscustomobject]@{ Path = $_; Single = $false } }) +
           @($singles | ForEach-Object { [pscustomobject]@{ Path = $_; Single = $true  } })

$ok = 0; $failed = @(); $skipped = @(); $needsYou = @()

$reports = @()
foreach ($t in $targets) {
    $report = [pscustomobject]@{ Path = $t.Path; Single = $t.Single; Updated = @(); Current = 0 }
    $reports += $report
    $root = $t.Path
    if (-not (Test-Path -LiteralPath $root)) { Write-Host "`nMissing $(if ($t.Single) {'repo'} else {'root'}): $root" -ForegroundColor Red; $failed += "$root (missing)"; continue }
    Set-Location -LiteralPath $root

    if ($t.Single) {
        # Just this one folder - no sweep of its parent
        Write-Host "`n=== $root (single repo) ===" -ForegroundColor Cyan
        $subs = @(Get-Item -LiteralPath $root -Force)
    } else {
        Write-Host "`n=== $root ===" -ForegroundColor Cyan
        # Poll for subfolders fresh every run; skip .git and anything that isn't a repo
        $subs = Get-ChildItem -LiteralPath $root -Directory -Force | Where-Object { $_.Name -ne '.git' } | Sort-Object Name
    }
    foreach ($d in $subs) {
        if (-not (Test-Path -LiteralPath (Join-Path $d.FullName '.git'))) {
            Write-Host "  skip  $($d.Name) (not a git repo)" -ForegroundColor DarkGray
            $skipped += "$($d.FullName)"; continue
        }
        Push-Location -LiteralPath $d.FullName

        # Show which branch is checked out, so a repo left off main is visible at a glance
        $branch = git symbolic-ref --short -q HEAD
        if (-not $branch) {
            Write-Host "`n--> $($d.Name)  [detached HEAD]" -ForegroundColor Yellow
            Write-Host "  Not on a branch. Run: git switch main" -ForegroundColor Magenta
            $needsYou += "$($d.FullName)  (detached HEAD)"
            Pop-Location; continue
        }
        Write-Host "`n--> $($d.Name)  [$branch]" -ForegroundColor Yellow

        # If this branch tracks a remote branch that has been deleted (usually: merged PR,
        # head branch auto-deleted), say so instead of letting git pull fail cryptically.
        $remote = git config --get "branch.$branch.remote"
        $merge  = git config --get "branch.$branch.merge"
        if ($remote -and $merge -and $remote -ne '.') {
            git fetch --prune --quiet $remote
            if ($LASTEXITCODE -eq 0) {
                $tracking = "refs/remotes/$remote/" + ($merge -replace '^refs/heads/', '')
                git show-ref --verify --quiet $tracking
                if ($LASTEXITCODE -ne 0) {
                    Write-Host "  '$branch' no longer exists on $remote (merged and deleted?)." -ForegroundColor Magenta
                    Write-Host "  Run: git switch main; git pull; git branch -d $branch" -ForegroundColor Magenta
                    $needsYou += "$($d.FullName)  ('$branch' is gone on $remote)"
                    Pop-Location; continue
                }
            }
        }

        # Compare commits, independent of Git's language or pull strategy.
        $before = git rev-parse --verify --quiet HEAD
        git pull
        if ($LASTEXITCODE -ne 0) {
            $failed += $d.FullName
        } else {
            $after = git rev-parse --verify --quiet HEAD
            if (-not $after) {
                $needsYou += "$($d.FullName)  (pull succeeded but could not verify HEAD)"
            } else {
                $ok++
                if ($before -eq $after) { $report.Current++ }
                else { $report.Updated += $d.Name }
            }
        }
        Pop-Location
    }
}

Write-Host "`n================ SUMMARY ================" -ForegroundColor Cyan
Write-Host "Pulled OK : $ok" -ForegroundColor Green
foreach ($report in $reports) {
    $names = $report.Updated
    $count = $names.Count
    $total = $count + $report.Current
    if ($report.Single) {
        if (-not $total) { continue } # No successful pull to mark.
        Write-Host "    $($report.Path) (single repo)"
        $tick = [char]0x2714
        Write-Host "        Pulled$(if ($count) { " $tick" })"
        Write-Host "        Already up to date$(if ($report.Current) { " $tick" })"
        continue
    }
    Write-Host "    $($report.Path) ($total)"
    $line = "        Pulled from $count"
    if ($count) { $line += ':' }
    try { $width = [Console]::WindowWidth } catch { $width = 88 }
    if ($width -lt 1) { $width = 88 }
    for ($i = 0; $i -lt $count; $i++) {
        $item = $names[$i]
        if ($count -gt 1 -and $i -eq $count - 1) { $item = "and $item" }
        if ($count -gt 2 -and $i -lt $count - 1) { $item += ',' }
        if ($i -gt 0 -and $line.Length + $item.Length + 1 -gt $width) {
            Write-Host $line
            $line = '           '
        }
        $line += " $item"
    }
    Write-Host $line
    Write-Host "        Already up to date: $($report.Current)"
}
if ($skipped) { Write-Host "Skipped   : $($skipped.Count) (not repos)" -ForegroundColor DarkGray }
if ($needsYou) {
    Write-Host "NEEDS YOU : $($needsYou.Count) (not pulled - see message above each)" -ForegroundColor Magenta
    $needsYou | ForEach-Object { Write-Host "   $_" -ForegroundColor Magenta }
}
if ($failed) {
    Write-Host "FAILED    : $($failed.Count)" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "   $_" -ForegroundColor Red }
}
if (-not $failed -and -not $needsYou) { Write-Host "No failures. Go sit." -ForegroundColor Green }
if (Test-Path -LiteralPath 'D:\') { Set-Location -LiteralPath 'D:\' }
