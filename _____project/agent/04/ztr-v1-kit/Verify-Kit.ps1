#Requires -Version 5.1
# Checks every file in this folder against MANIFEST.sha256. Changes nothing. Exit code 0 only if every listed file
# is present and unchanged and no unlisted file exists. Works in Windows PowerShell 5.1 and PowerShell 7.
param([string]$Root = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$manifest = Join-Path $Root 'MANIFEST.sha256'
$want = @{}
foreach ($line in [System.IO.File]::ReadAllLines($manifest)) {
    if ($line -match '^([0-9a-f]{64})  (.+)$') { $want[$Matches[2]] = $Matches[1] }
}
$skip = '^(\.git/|gate/|__pycache__/|MANIFEST\.sha256$)|/__pycache__/'
$have = @{}
Get-ChildItem -LiteralPath $Root -Recurse -File -Force | ForEach-Object {
    $rel = $_.FullName.Substring($Root.TrimEnd('\', '/').Length + 1).Replace('\', '/')
    if ($rel -notmatch $skip) { $have[$rel] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower() }
}
$bad = 0
foreach ($k in ($want.Keys | Sort-Object)) {
    if (-not $have.ContainsKey($k)) { "MISSING  $k"; $bad++ }
    elseif ($have[$k] -cne $want[$k]) { "CHANGED  $k"; $bad++ }
}
foreach ($k in ($have.Keys | Sort-Object)) { if (-not $want.ContainsKey($k)) { "EXTRA    $k"; $bad++ } }
"manifest SHA-256: " + (Get-FileHash -LiteralPath $manifest -Algorithm SHA256).Hash.ToLower()
if ($bad -eq 0 -and $want.Count -gt 0) { "OK: $($want.Count) of $($want.Count) files present and unchanged, no extra files"; exit 0 }
"FAILED: $bad difference(s) across $($want.Count) listed files"; exit 1
