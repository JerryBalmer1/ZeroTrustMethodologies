#Requires -Version 7.4
# UserPromptSubmit hook, v2. A prompt is let through only if BOTH hold:
#   1. it begins with the signed intent text, unchanged; and
#   2. the SHA-256 of the whole prompt is listed in the signed prompt manifest.
# So nothing can be added before, after or inside a signed prompt. Intent and manifest are read from a tag whose
# signature must be valid AND made by the owner's key; the working tree is never consulted. Exit code 2 blocks.
param(
    [Parameter(Mandatory)][string]$OwnerFingerprint,     # 40 hex, the owner's primary key
    [string]$Tag = 'intent-v1',
    [string]$IntentPath = 'templates/INTENT.txt',
    [string]$ManifestPath = 'prompts/manifest.json',
    [string]$Log = 'gate/intent-binding.jsonl'
)
$ErrorActionPreference = 'Stop'
function Norm([string]$s) { ($s -replace "`r`n", "`n").Trim() }
function Sha([string]$s) { -join ([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($s)) | ForEach-Object { $_.ToString('x2') }) }
function FromTag([string]$path) { $o = git show "${Tag}:$path" 2>$null; if ($LASTEXITCODE -ne 0) { throw "cannot read $path at tag $Tag" }; $o -join "`n" }
$why = 'not checked'; $ok = $false; $rec = [ordered]@{ time = [datetime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ') }
try {
    $in = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $rec.session = [string]$in.session_id
    $raw = (git verify-tag --raw $Tag 2>&1 | Out-String)
    $m = [regex]::Match($raw, '(?m)^\[GNUPG:\] VALIDSIG \S+ .*?(\S+)\s*$')
    if ($LASTEXITCODE -ne 0 -or -not $m.Success) { throw "tag $Tag has no valid signature" }
    if ($m.Groups[1].Value -cne $OwnerFingerprint.ToUpperInvariant()) { throw "tag $Tag is signed by a key that is not the owner's" }
    $intent = Norm (FromTag $IntentPath); $allowed = @((FromTag $ManifestPath | ConvertFrom-Json).prompts.sha256)
    $prompt = Norm ([string]$in.prompt)
    $rec.intentSha256 = Sha $intent; $rec.promptSha256 = Sha $prompt
    if ($intent.Length -eq 0) { $why = 'signed intent is empty' }
    elseif (-not $prompt.StartsWith($intent, [System.StringComparison]::Ordinal)) { $why = 'prompt does not begin with the signed intent' }
    elseif ($allowed -cnotcontains $rec.promptSha256) { $why = 'prompt is not one of the signed prompts' }
    else { $ok = $true; $why = 'ok' }
} catch { $why = "could not be checked: $($_.Exception.Message)" }
$rec.bound = $ok; $rec.reason = $why
try { New-Item -ItemType Directory -Force (Split-Path $Log) | Out-Null; Add-Content -Path $Log -Value ($rec | ConvertTo-Json -Compress) } catch { }
if (-not $ok) { [Console]::Error.WriteLine("Blocked by intent binding: $why."); exit 2 }
exit 0
