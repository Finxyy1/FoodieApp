$files = Get-ChildItem "d:\flutterKEPL\uas_keplkelompok10\lib\*.dart"
foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $updated = $content -replace '\.withOpacity\((\d+\.?\d*)\)', '.withValues(alpha: $1)'
    if ($content -ne $updated) {
        Set-Content $file.FullName -Value $updated -NoNewline
        Write-Host "Fixed: $($file.Name)"
    }
}
