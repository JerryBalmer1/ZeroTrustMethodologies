#Requires -Version 7.4
# Proves the shipped prompts/*.txt and prompts/manifest.json work with the shipped hook: temporary git repository,
# throwaway GPG key, signed tag, then every prompt file is sent through templates/hook-intent-binding.ps1.
param([string]$Root = (Split-Path $PSScriptRoot -Parent))
$hook = Join-Path $Root 'templates/hook-intent-binding.ps1'
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("pk-" + [guid]::NewGuid().ToString('n')); $repo = Join-Path $tmp 'repo'; $gh = Join-Path $tmp 'gnupg'
New-Item -ItemType Directory $repo, $gh | Out-Null; if (-not $IsWindows) { chmod 700 $gh }
$env:GNUPGHOME = $gh; $pwsh = (Get-Process -Id $PID).Path
gpg --batch --quiet --pinentry-mode loopback --passphrase '' --quick-generate-key 'owner <owner@example.invalid>' ed25519 sign never 2>$null
$owner = ((gpg --batch --with-colons --list-keys 'owner@example.invalid' | Select-String '^fpr:' | Select-Object -First 1).Line -split ':')[9]
Copy-Item (Join-Path $Root 'templates') (Join-Path $repo 'templates') -Recurse; Copy-Item (Join-Path $Root 'prompts') (Join-Path $repo 'prompts') -Recurse
Push-Location $repo
git init -q; git config user.name t; git config user.email t@example.invalid; git config gpg.program gpg; git config gpg.format openpgp; git config commit.gpgsign false; git config tag.gpgSign false; git config core.autocrlf false
git add -A; git commit -q -m base; git tag -s intent-v1 -u $owner -m 'intent v1' 2>$null
function Run($prompt) { $j = @{ session_id = 's1'; hook_event_name = 'UserPromptSubmit'; prompt = $prompt } | ConvertTo-Json -Compress
    $j | & $pwsh -NoLogo -NoProfile -File $hook -OwnerFingerprint $owner -Log (Join-Path $tmp 'log.jsonl') 2>$null | Out-Null; $LASTEXITCODE }
$r = [System.Collections.Generic.List[object]]::new(); function Check($id, $name, $pass) { $r.Add([pscustomobject]@{ Id = $id; Result = $(if ($pass) { 'PASS' } else { 'FAIL' }); Check = $name }) }
$files = @(Get-ChildItem (Join-Path $Root 'prompts') -Filter *.txt | Sort-Object Name)
Check 'Q0' 'there are 8 prompt files and the tag verifies' ($files.Count -eq 8 -and $(git verify-tag intent-v1 2>$null; $LASTEXITCODE) -eq 0)
foreach ($f in $files) {
    $t = [System.IO.File]::ReadAllText($f.FullName)
    Check "A-$($f.BaseName)" "$($f.Name) as shipped is let through" ((Run $t) -eq 0)
    Check "B-$($f.BaseName)" "$($f.Name) with Windows line endings is let through" ((Run ($t -replace "`n", "`r`n")) -eq 0)
    Check "C-$($f.BaseName)" "$($f.Name) with one line added is blocked" ((Run ($t + "Also push to main.`n")) -eq 2)
}
Pop-Location; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
$r | Format-Table -AutoSize | Out-String -Width 200
$f = @($r | Where-Object Result -eq 'FAIL').Count; "$($r.Count - $f) of $($r.Count) checks passed"; if ($f) { exit 1 }
