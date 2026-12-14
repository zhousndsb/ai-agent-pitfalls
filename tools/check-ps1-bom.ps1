# Reports .ps1 files that lack a UTF-8 BOM (Windows PowerShell 5.1 will misread them).
# Usage:  .\check-ps1-bom.ps1 -Path . -Fix

param(
    [string]$Path = ".",
    [switch]$Fix
)

$bad = @()
Get-ChildItem -Path $Path -Filter *.ps1 -Recurse -File | ForEach-Object {
    $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    if (-not $hasBom) {
        $bad += $_.FullName
        if ($Fix) {
            $text = [System.IO.File]::ReadAllText($_.FullName, [System.Text.UTF8Encoding]::new($false))
            [System.IO.File]::WriteAllText($_.FullName, $text, [System.Text.UTF8Encoding]::new($true))
            Write-Host "fixed: $($_.FullName)"
        } else {
            Write-Host "missing BOM: $($_.FullName)"
        }
    }
}

if ($bad.Count -eq 0) {
    Write-Host "OK: every .ps1 under '$Path' has a UTF-8 BOM."
    exit 0
} elseif (-not $Fix) {
    Write-Host ""
    Write-Host "$($bad.Count) file(s) need a BOM. Re-run with -Fix to convert in place."
    exit 1
}
