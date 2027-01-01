@echo off
:: winget-update-all.bat
:: Lists every package winget can upgrade, then asks about each one
:: (Y/Space = update, N/S = skip, A = update all remaining, Q = quit).
:: The PowerShell code lives at the bottom of this same file.

setlocal DisableDelayedExpansion
set "SELF=%~f0"
powershell.exe -NoProfile -Command "iex ((Get-Content -LiteralPath $env:SELF -Raw) -split '(?m)^#(?:LAUNCH|PSBEGIN)\s*$')[1]"
if not errorlevel 1 exit /b 0
pause
exit /b 1

#LAUNCH
$ErrorActionPreference = 'Stop'
try {
    # Terminal profile names differ across PCs. Select the shell directly.
    $null = Get-Command pwsh.exe -CommandType Application
    $path = $env:SELF.Replace("'", "''")
    $run = "iex ((Get-Content -LiteralPath '$path' -Raw) -split '(?m)^#PSBEGIN\s*$')[1]"
    $arguments = '-w new new-tab pwsh.exe -NoProfile -Command "' + $run + '"'
    Start-Process -FilePath 'wt.exe' -Verb RunAs -ArgumentList $arguments
} catch {
    Write-Host "Could not open Windows Terminal with PowerShell 7 as administrator. $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

#PSBEGIN
try {
    if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host 'Administrator privileges are required.' -ForegroundColor Red
        return
    }
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host '==================================================='
Write-Host '  Checking for available updates...'
Write-Host '==================================================='

$raw = winget upgrade --include-unknown --accept-source-agreements 2>&1 | Out-String -Stream

# --- Parse the results table using the header's column positions ---
$hdr = $null
for ($i = 0; $i -lt $raw.Count; $i++) {
    if ($raw[$i] -match 'Name\s+Id\s+Version\s+Available') { $hdr = $i; break }
}
if ($null -eq $hdr) {
    Write-Host 'No upgradable packages found (or winget output was not recognized).'
    return
}

$h = $raw[$hdr]
$h = $h.Substring($h.IndexOf('Name'))
$cId  = $h.IndexOf('Id')
$cVer = $h.IndexOf('Version')
$cAv  = $h.IndexOf('Available')
$cSrc = $h.IndexOf('Source')

function Cut([string]$s, [int]$start, [int]$end) {
    if ($start -lt 0 -or $s.Length -le $start) { return '' }
    if ($end -lt $start -or $end -gt $s.Length) { $end = $s.Length }
    return $s.Substring($start, $end - $start).Trim()
}

$pkgs = @()
for ($i = $hdr + 2; $i -lt $raw.Count; $i++) {
    $l = $raw[$i]
    if ([string]::IsNullOrWhiteSpace($l)) { break }
    if ($l -match '^\d+ upgrades? available') { break }
    $pkgs += [pscustomobject]@{
        Name    = Cut $l 0 $cId
        Id      = Cut $l $cId $cVer
        Version = Cut $l $cVer $cAv
        Avail   = Cut $l $cAv $cSrc
        Source  = if ($cSrc -ge 0) { Cut $l $cSrc 9999 } else { '' }
    }
}

if ($pkgs.Count -eq 0) {
    Write-Host 'Everything is up to date.'
    return
}

$ellipsis = [string][char]0x2026
$idx = 0

Write-Host ''
Write-Host "$($pkgs.Count) update(s) available:"
Write-Host '---------------------------------------------------'
foreach ($p in $pkgs) {
    $idx++
    $srcTag = if ($p.Source) { " [$($p.Source)]" } else { '' }
    $isTrunc = ($p.Id -match $ellipsis) -or ($p.Id -match '\.\.\.') -or ([string]::IsNullOrWhiteSpace($p.Id))

    if ($isTrunc) {
        Write-Host ("  {0,2}. {1}{2}" -f $idx, $p.Name, $srcTag) -ForegroundColor Yellow
        Write-Host ("      {0} -> {1}   [Id truncated - will skip]" -f $p.Version, $p.Avail) -ForegroundColor Yellow
    } else {
        Write-Host ("  {0,2}. {1}{2}" -f $idx, $p.Name, $srcTag) -ForegroundColor Cyan
        Write-Host ("      {0}   ({1} -> {2})" -f $p.Id, $p.Version, $p.Avail)
    }
}
Write-Host '---------------------------------------------------'
Write-Host '  Y or Space = update    N or S = skip'
Write-Host '  A = update this and all remaining    Q = quit'
Write-Host ''

$all = $false
$done = 0; $skipped = 0; $failed = @()
$n = 0

foreach ($p in $pkgs) {
    $n++
    Write-Host '---------------------------------------------------'
    Write-Host ("[{0}/{1}] {2}" -f $n, $pkgs.Count, $p.Name) -ForegroundColor Cyan
    Write-Host ("        {0}   {1} -> {2}" -f $p.Id, $p.Version, $p.Avail)

    if ($p.Id -match $ellipsis -or $p.Id -eq '') {
        Write-Host '        Id was truncated by winget; skipping (update this one manually).' -ForegroundColor Yellow
        $skipped++
        continue
    }

    if (-not $all) {
        while ($true) {
            Write-Host '        Update? [Y/Space]=yes  [N/S]=skip  [A]=all  [Q]=quit : ' -NoNewline
            $key = [Console]::ReadKey($true)
            $c = ([string]$key.KeyChar).ToLower()
            if ($key.Key -eq 'Spacebar' -or $c -eq 'y') { Write-Host 'yes'; $choice = 'y'; break }
            if ($c -eq 'n' -or $c -eq 's')              { Write-Host 'skip'; $choice = 'n'; break }
            if ($c -eq 'a')                             { Write-Host 'all'; $choice = 'a'; break }
            if ($c -eq 'q' -or $key.Key -eq 'Escape')   { Write-Host 'quit'; $choice = 'q'; break }
            Write-Host ''
        }
        if ($choice -eq 'q') { break }
        if ($choice -eq 'n') { $skipped++; continue }
        if ($choice -eq 'a') { $all = $true }
    }

    $args2 = @('upgrade', '--id', $p.Id, '--exact', '--include-unknown',
               '--accept-source-agreements', '--accept-package-agreements')
    if ($p.Source) { $args2 += @('--source', $p.Source) }
    & winget @args2
    if ($LASTEXITCODE -eq 0) { $done++ } else { $failed += $p.Id }
}

Write-Host ''
Write-Host '==================================================='
Write-Host "  Updated: $done   Skipped: $skipped   Failed: $($failed.Count)"
if ($failed.Count -gt 0) { Write-Host "  Failed: $($failed -join ', ')" -ForegroundColor Yellow }
Write-Host '==================================================='
} finally {
    Write-Host ''
    [void](Read-Host 'Press Enter to exit')
}
