# Copy the Downloads template to your user registry
$RegPath = "Software\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes\{885a186e-a440-4ada-812b-db871b942259}"
$TempFile = Join-Path $env:TEMP ("DownloadsNoGroup-{0}.reg" -f [guid]::NewGuid())
try {
    reg export "HKLM\$RegPath" $TempFile /y
    if ($LASTEXITCODE -ne 0) { throw 'Downloads template export failed.' }
    $original = Get-Content -LiteralPath $TempFile -Raw -ErrorAction Stop
    $updated = $original.Replace('"GroupBy"="System.DateModified"', '"GroupBy"=""')
    if ($updated -eq $original) { throw 'Expected Downloads grouping setting was not found. No changes made.' }
    $updated.Replace('HKEY_LOCAL_MACHINE', 'HKEY_CURRENT_USER') |
        Set-Content -LiteralPath $TempFile -Encoding Unicode -ErrorAction Stop
    reg import $TempFile
    if ($LASTEXITCODE -ne 0) { throw 'Registry import failed. Folder views left intact.' }
} finally {
    Remove-Item -LiteralPath $TempFile -ErrorAction SilentlyContinue
}

# Clear cached folder views (Optional, for existing subfolders)
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU" /f
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags" /f
Stop-Process -Name explorer -Force

# Note: Major Windows feature updates occasionally reset FolderTypes overrides, so keep the snippet handy if it ever reverts after an upgrade. Alternatively, the open-source tool WinSetView automates this exact registry configuration across all folder templates (including Open/Save file dialogs) if you ever want to adjust other folder types.
