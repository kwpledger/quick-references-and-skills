<# :
@echo off
REM ============================================================
REM  stand-push.bat - the "stand-push" half of sit-pull-stand-push
REM  Runs `git push` in every repo subfolder of the roots below.
REM  (Hybrid file: cmd runs this header, PowerShell runs the rest.)
REM  Shared defaults for all PCs. Configure sweep folders below;
REM  the user folder comes from $env:USERPROFILE.
REM ============================================================
title Stand-Push
set "SELF=%~f0"
pwsh -NoProfile -ExecutionPolicy Bypass -NoExit -Command "iex ((Get-Content -LiteralPath $env:SELF) | Where-Object { $skip -or ($_ -match '^#>') -and ($skip = $true) } | Out-String)"
exit /b
#>

# ---- Folders to sweep (add/remove roots here) ----
$roots = @(
    'D:\github-repos'
)

# ---- Single repos to include directly, without sweeping their parent folder ----
$singles = @(
    "$env:USERPROFILE\.claude"
)

# Every sweep root and every single repo, in that order
$targets = @($roots   | ForEach-Object { [pscustomobject]@{ Path = $_; Single = $false } }) +
           @($singles | ForEach-Object { [pscustomobject]@{ Path = $_; Single = $true  } })

$ok = 0; $failed = @(); $skipped = @(); $needsYou = @(); $upToDate = 0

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

        # Show which branch is checked out
        $branch = git symbolic-ref --short -q HEAD
        if (-not $branch) {
            Write-Host "`n--> $($d.Name)  [detached HEAD]" -ForegroundColor Yellow
            Write-Host "  Cannot push from a detached HEAD state." -ForegroundColor Magenta
            $needsYou += "$($d.FullName)  (detached HEAD)"
            Pop-Location; continue
        }
        Write-Host "`n--> $($d.Name)  [$branch]" -ForegroundColor Yellow

        # Check if the local branch tracks a remote
        $remote = git config --get "branch.$branch.remote"
        if (-not $remote) {
            Write-Host "  This branch has no upstream remote configured." -ForegroundColor Magenta
            Write-Host "  Run: git push --set-upstream origin $branch" -ForegroundColor Magenta
            $needsYou += "$($d.FullName)  (no upstream tracking)"
            Pop-Location; continue
        }

        # Keep the existing git cherry check before attempting a push.
        $pending = git cherry -v
        if ($LASTEXITCODE -ne 0) {
            $failed += "$($d.FullName) (git cherry failed)"
            Pop-Location; continue
        }
        if (-not $pending) {
            Write-Host "  Everything is up-to-date." -ForegroundColor DarkGray
            $report.Current++
            $upToDate++
            Pop-Location; continue
        }

        # A successful push can still be a no-op if tracking information was stale.
        # Porcelain reports one tab-separated status per ref, with '=' for unchanged.
        $result = @(git push --porcelain)
        $exitCode = $LASTEXITCODE
        $result | ForEach-Object { Write-Host $_ }
        $changed = $result -match '^[ +*\-]\t'
        if ($exitCode -ne 0) {
            $detail = if ($changed) { ' (partial push; check output above)' } else { '' }
            $failed += "$($d.FullName)$detail"
        } elseif ($changed) {
            $report.Updated += $d.Name
            $ok++
        } elseif ($result -match '^=\t') {
            $report.Current++
            $upToDate++
        } else {
            $needsYou += "$($d.FullName) (could not verify push result)"
        }
        Pop-Location
    }
}

Write-Host "`n================ SUMMARY ================" -ForegroundColor Cyan
Write-Host "Pushed OK : $ok" -ForegroundColor Green
Write-Host "Up-to-date: $upToDate" -ForegroundColor DarkGray
foreach ($report in $reports) {
    $names = $report.Updated
    $count = $names.Count
    $total = $count + $report.Current
    if ($report.Single) {
        if (-not $total) { continue } # No successful push to mark.
        Write-Host "    $($report.Path) (single repo)"
        $tick = [char]0x2714
        Write-Host "        Pushed$(if ($count) { " $tick" })"
        Write-Host "        Already up to date$(if ($report.Current) { " $tick" })"
        continue
    }
    Write-Host "    $($report.Path) ($total)"
    $line = "        Pushed to $count"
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
    Write-Host "NEEDS YOU : $($needsYou.Count) (not pushed - see message above each)" -ForegroundColor Magenta
    $needsYou | ForEach-Object { Write-Host "   $_" -ForegroundColor Magenta }
}
if ($failed) {
    Write-Host "FAILED    : $($failed.Count)" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "   $_" -ForegroundColor Red }
}
if (-not $failed -and -not $needsYou) { Write-Host "No failures. Time to stand." -ForegroundColor Green }
if (Test-Path -LiteralPath 'D:\') { Set-Location -LiteralPath 'D:\' }
