#Requires -Version 5.1
# Rebuilds prompts/manifest.json from every prompts/*.txt, hashing each prompt the same way the hook does
# (CRLF to LF, trim, UTF-8, SHA-256). Run it after editing any prompt, then commit and re-sign the intent tag.
param([string]$Root = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$sha = [System.Security.Cryptography.SHA256]::Create()
$utf8 = New-Object System.Text.UTF8Encoding($false)
$items = @(Get-ChildItem (Join-Path $Root 'prompts') -Filter *.txt | Sort-Object Name | ForEach-Object {
    $t = ([System.IO.File]::ReadAllText($_.FullName, $utf8) -replace "`r`n", "`n").Trim()
    $h = -join ($sha.ComputeHash($utf8.GetBytes($t)) | ForEach-Object { $_.ToString('x2') })
    '    { "name": "' + $_.BaseName + '", "sha256": "' + $h + '" }'
})
$text = "{`n  ""prompts"": [`n" + ($items -join ",`n") + "`n  ]`n}`n"
[System.IO.File]::WriteAllText((Join-Path $Root 'prompts/manifest.json'), $text, $utf8)
"wrote prompts/manifest.json with $($items.Count) prompts"
