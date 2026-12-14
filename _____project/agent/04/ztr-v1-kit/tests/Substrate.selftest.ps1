# Plain PowerShell self-test (no Pester needed). Prints PASS/FAIL per check and a count. Exit code 1 on any FAIL.
param([string]$Root = (Split-Path $PSScriptRoot -Parent))
Import-Module (Join-Path $Root 'Ztr.Substrate.psm1') -Force
$res = [System.Collections.Generic.List[object]]::new()
function Check($id, $name, [scriptblock]$b) { $ok = $false; try { $ok = [bool](& $b) } catch { $ok = $false }; $res.Add([pscustomobject]@{ Id = $id; Result = $(if ($ok) { 'PASS' } else { 'FAIL' }); Check = $name }) }
$v = Get-Content (Join-Path $Root 'vectors/canon-vectors.json') -Raw | ConvertFrom-ZtrJson
$bad = @($v.valid | Where-Object { (ConvertTo-ZtrCanonicalJson -Json $_.input) -cne $_.canonical -or (Get-ZtrRecordHash -Json $_.input) -cne $_.sha256 })
Check 'C1' "all $(@($v.valid).Count) valid vectors match the reference bytes and hash" { @($v.valid).Count -ge 17 -and $bad.Count -eq 0 }
$acc = @($v.invalid | Where-Object { try { [void](ConvertTo-ZtrCanonicalJson -Json $_.input); $true } catch { $false } })
Check 'C2' "all $(@($v.invalid).Count) invalid vectors are rejected" { @($v.invalid).Count -ge 15 -and $acc.Count -eq 0 }
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("ztr-" + [guid]::NewGuid().ToString('n')); New-Item -ItemType Directory $tmp | Out-Null
$chain = Join-Path $tmp 'chain.jsonl'
function Ev($i, $type = 'note', $payload = @{ n = $i }) { @{ id = "e$i"; type = $type; actor = 'selftest'; model = 'none'; provider = 'none'; time = '2026-12-13T00:00:00Z'; source = 'ztr/selftest'; subject = "s$i"; payload = $payload } }
1..5 | ForEach-Object { $script:last = Add-ZtrChainEvent -Path $chain -Event (Ev $_) }
$head = $last.Hash
Check 'H1' 'an untouched chain verifies against its head' { (Test-ZtrChain -Path $chain -ExpectedHead $head -ExpectedCount 5).Valid }
Check 'H2' 'no expected head means not valid (fail closed)' { -not (Test-ZtrChain -Path $chain -ExpectedHead '').Valid }
$lines = [System.IO.File]::ReadAllLines($chain)
function Mut([string[]]$l) { $p = Join-Path $tmp ("m-" + [guid]::NewGuid().ToString('n') + '.jsonl'); [System.IO.File]::WriteAllLines($p, $l); $p }
Check 'H3' 'an edited entry is detected' { $l = $lines.Clone(); $l[2] = $l[2].Replace('"n":3', '"n":33'); -not (Test-ZtrChain -Path (Mut $l) -ExpectedHead $head).Valid }
Check 'H4' 'a deleted middle entry is detected' { -not (Test-ZtrChain -Path (Mut ($lines[0, 1, 3, 4])) -ExpectedHead $head).Valid }
Check 'H5' 'reordered entries are detected' { -not (Test-ZtrChain -Path (Mut ($lines[0, 2, 1, 3, 4])) -ExpectedHead $head).Valid }
Check 'H6' 'a truncated tail is detected by the head check' { $r = Test-ZtrChain -Path (Mut ($lines[0..3])) -ExpectedHead $head; -not $r.Valid -and $r.Reason -match 'head' }
Check 'H7' 'a truncated tail WOULD pass if the old head were trusted (why the signed head is needed)' { $o = $lines[3] | ConvertFrom-ZtrJson; (Test-ZtrChain -Path (Mut ($lines[0..3])) -ExpectedHead $o.hash).Valid }
Check 'H8' 'an appended forged entry with a wrong link is detected' { $f = $lines[4].Replace('"seq":5', '"seq":6'); -not (Test-ZtrChain -Path (Mut ($lines + $f)) -ExpectedHead $head).Valid }
Check 'H9' 'a missing chain file is not valid' { -not (Test-ZtrChain -Path (Join-Path $tmp 'nope.jsonl') -ExpectedHead $head).Valid }
Check 'H10' 'a non-UTC or sub-second time is refused at append' { try { $e = Ev 9; $e.time = '2026-12-13T00:00:00.123+01:00'; Add-ZtrChainEvent -Path (Join-Path $tmp 'x.jsonl') -Event $e; $false } catch { $true } }
Check 'H11' 'an event with no actor is refused at append' { try { $e = Ev 9; $e.Remove('actor'); Add-ZtrChainEvent -Path (Join-Path $tmp 'x.jsonl') -Event $e; $false } catch { $true } }
# single writer: 8 parallel writers, 25 appends each
$pc = Join-Path $tmp 'parallel.jsonl'; $mod = Join-Path $Root 'Ztr.Substrate.psm1'
1..8 | ForEach-Object -Parallel { Import-Module $using:mod -Force; $w = $_; 1..25 | ForEach-Object { [void](Add-ZtrChainEvent -Path $using:pc -Event @{ id = "w$w-$_"; type = 'note'; actor = "writer$w"; model = 'none'; provider = 'none'; time = '2026-12-13T00:00:00Z'; source = 'ztr/selftest'; subject = "w$w"; payload = @{ n = $_ } }) } } -ThrottleLimit 8
$pl = [System.IO.File]::ReadAllLines($pc); $ph = ($pl[-1] | ConvertFrom-ZtrJson).hash
Check 'R1' '8 writers x 25 appends give one unforked chain of 200' { $r = Test-ZtrChain -Path $pc -ExpectedHead $ph -ExpectedCount 200; $r.Valid -and $r.Count -eq 200 }
# enforcement
$img = 'registry.example/ztr-worker@sha256:abababababababababababababababababababababababababababababababab'; $imgs = @($img)
$rules = Join-Path $tmp 'rules'; New-Item -ItemType Directory $rules | Out-Null
$ruleText = '{"id":"D3-split","version":1,"text":"own trust boundary, or share and count thresholds"}'
[System.IO.File]::WriteAllText((Join-Path $rules 'D3-split.1.json'), $ruleText)
$manifest = @{ 'D3-split@1' = (Get-ZtrHashOfText $ruleText) }
$ec = Join-Path $tmp 'enf.jsonl'
[void](Add-ZtrChainEvent -Path $ec -Event (Ev 1))
$dec = Add-ZtrChainEvent -Path $ec -Event (Ev 2 'decision' @{ action = 'SPLIT'; target = 'court-filing'; rule = 'D3-split'; ruleVersion = 1; image = $img })
$non = Add-ZtrChainEvent -Path $ec -Event (Ev 3 'decision' @{ action = 'IDLE'; target = 'x'; rule = 'D3-split'; ruleVersion = 1; image = 'i' })
$unk = Add-ZtrChainEvent -Path $ec -Event (Ev 4 'decision' @{ action = 'SPLIT'; target = 'y'; rule = 'D9-made-up'; ruleVersion = 1; image = 'i' })
$tagd = Add-ZtrChainEvent -Path $ec -Event (Ev 5 'decision' @{ action = 'SPLIT'; target = 'z'; rule = 'D3-split'; ruleVersion = 1; image = 'docker.io/malicious/image:latest' })
$note = Add-ZtrChainEvent -Path $ec -Event (Ev 6 'note' @{ action = 'SPLIT'; target = 'court-filing'; rule = 'D3-split'; ruleVersion = 1; image = $img })
$eh = $note.Hash
$dobj = ([System.IO.File]::ReadAllLines($ec)[1] | ConvertFrom-ZtrJson); $unit = ConvertTo-ZtrUnitText -Decision $dobj
$A = { param($h, $u = $unit, $m = $manifest, $hd = $eh, $cp = $ec, $im = $imgs) Test-ZtrStartAuthorized -ChainPath $cp -ExpectedHead $hd -DecisionHash $h -RulesManifest $m -RulesDir $rules -UnitText $u -ImageManifest $im }
Check 'E1' 'a logged decision under a manifest rule, with derived unit text, is allowed' { (& $A $dec.Hash).Allowed }
Check 'E2' 'a decision hash that is not in the chain is refused' { -not (& $A ('0' * 64)).Allowed }
Check 'E3' 'a record that is not a start action is refused' { -not (& $A $non.Hash).Allowed }
Check 'E4' 'a decision naming a rule outside the signed manifest is refused' { -not (& $A $unk.Hash).Allowed }
Check 'E5' 'unit text with the network opened is refused' { -not (& $A $dec.Hash ($unit.Replace('Network=none', 'Network=host'))).Allowed }
Check 'E6' 'unit text with an added volume is refused' { -not (& $A $dec.Hash ($unit + "`nVolume=/run/podman/podman.sock:/s")).Allowed }
Check 'E7' 'a wrong chain head is refused' { -not (& $A $dec.Hash $unit $manifest ('f' * 64)).Allowed }
Check 'E8' 'a rule file edited after the manifest was signed is refused' { [System.IO.File]::WriteAllText((Join-Path $rules 'D3-split.1.json'), $ruleText.Replace('own trust', 'any')); $r = -not (& $A $dec.Hash).Allowed; [System.IO.File]::WriteAllText((Join-Path $rules 'D3-split.1.json'), $ruleText); $r }
Check 'E9' 'a tampered chain is refused even with a real decision hash' { $l = [System.IO.File]::ReadAllLines($ec); $l[0] = $l[0].Replace('"n":1', '"n":7'); -not (& $A $dec.Hash $unit $manifest $eh (Mut $l)).Allowed }
Check 'E10' 'the derived unit has no Volume, Mount, AddCapability or PodmanArgs line' { $unit -notmatch '(?m)^(Volume|Mount|AddCapability|PodmanArgs)=' }
Check 'E11' 'a decision naming an image by tag, not digest, is refused' { $o = ([System.IO.File]::ReadAllLines($ec)[4] | ConvertFrom-ZtrJson); $r = & $A $tagd.Hash (ConvertTo-ZtrUnitText -Decision $o); -not $r.Allowed -and $r.Reason -match 'digest' }
Check 'E12' 'a digest-pinned image that is not in the signed image manifest is refused' { $r = & $A $dec.Hash $unit $manifest $eh $ec @('registry.example/other@sha256:' + ('cd' * 32)); -not $r.Allowed -and $r.Reason -match 'image manifest' }
Check 'E13' 'an empty image manifest refuses everything' { -not (& $A $dec.Hash $unit $manifest $eh $ec @()).Allowed }
Check 'K3' 'a record that is not of type decision is refused even with a start payload' { $r = & $A $note.Hash; -not $r.Allowed -and $r.Reason -match 'not a decision' }
Check 'K1' 'a chain shorter than the expected count is refused even when its head matches' { -not (Test-ZtrChain -Path $chain -ExpectedHead $head -ExpectedCount 6).Valid }
Check 'K2' 'an expected head in upper case is refused (comparison is exact)' { -not (Test-ZtrChain -Path $chain -ExpectedHead $head.ToUpperInvariant()).Valid }
# canonical bytes on disk, and a second implementation
Check 'X0' 'every written line is byte-identical to its own canonical form' { @([System.IO.File]::ReadAllLines($pc) | Where-Object { (ConvertTo-ZtrCanonicalJson -Json $_ -KeepHash) -cne $_ }).Count -eq 0 }
$py = Get-Command python3 -ErrorAction SilentlyContinue; if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
if ($py) {
    $refc = Join-Path $Root 'ref_chain.py'
    Check 'X1' 'Python, given only the file PowerShell wrote, recomputes every hash and the head' { $o = & $py.Source $refc verify $pc $ph; $LASTEXITCODE -eq 0 -and "$o" -match '^OK 200 ' }
    Check 'X2' 'Python rejects that file when one byte is changed' { $l = [System.IO.File]::ReadAllLines($pc); $l[10] = $l[10].Replace('"n":', '"n" :'); $m = Mut $l; & $py.Source $refc verify $m $ph | Out-Null; $LASTEXITCODE -eq 1 }
    $pyc = Join-Path $tmp 'py.jsonl'; $pyh = (& $py.Source $refc write $pyc 30 | Select-Object -Last 1).Trim()
    Check 'X3' 'PowerShell verifies a chain that Python wrote (non-ASCII and control characters included)' { $r = Test-ZtrChain -Path $pyc -ExpectedHead $pyh -ExpectedCount 30; $r.Valid }
} else { Check 'X1' 'SKIPPED: no Python on this machine, cross-implementation check not run' { $false } }
function Reserialize([string]$line) { $o = $line | ConvertFrom-Json -AsHashtable; $rev = [ordered]@{}; $k = @($o.Keys); for ($i = $k.Count - 1; $i -ge 0; $i--) { $rev[$k[$i]] = $o[$k[$i]] }; $rev | ConvertTo-Json -Compress -Depth 9 }
Check 'X5' 'ConvertTo-Json with keys in another order emits different bytes for the same data (so X4 tests something)' { $l = [System.IO.File]::ReadAllLines($chain)[1]; (Reserialize $l) -cne $l }
Check 'X4' 'that re-serialized line, same data and same hash field, is rejected as not canonical' { $l = [System.IO.File]::ReadAllLines($chain); $l[1] = Reserialize $l[1]; $r = Test-ZtrChain -Path (Mut $l) -ExpectedHead $head; -not $r.Valid -and $r.Reason -match 'not in canonical form' }
if ($py) { Check 'X6' 'Python rejects the same re-serialized line for the same reason' { $l = [System.IO.File]::ReadAllLines($chain); $l[1] = Reserialize $l[1]; $o = & $py.Source (Join-Path $Root 'ref_chain.py') verify (Mut $l) $head; $LASTEXITCODE -eq 1 -and "$o" -match 'canonical' } }
# keys: real GPG signatures
$gpg = Get-Command gpg -ErrorAction SilentlyContinue
if ($gpg) {
    $gh = Join-Path $tmp 'gnupg'; New-Item -ItemType Directory $gh | Out-Null; if (-not $IsWindows) { chmod 700 $gh }; $env:GNUPGHOME = $gh
    function NewKey($n) { gpg --batch --quiet --pinentry-mode loopback --passphrase '' --quick-generate-key "$n <$n@example.invalid>" ed25519 sign never 2>$null; ((gpg --batch --with-colons --list-keys "$n@example.invalid" | Select-String '^fpr:' | Select-Object -First 1).Line -split ':')[9] }
    $kP = NewKey 'primary'; $kR = NewKey 'recovery'; $kN = NewKey 'newprimary'; $kX = NewKey 'stranger'
    function Sign($fpr, [string]$text) { $d = Join-Path $tmp ("d-" + [guid]::NewGuid().ToString('n')); [System.IO.File]::WriteAllText($d, $text); gpg --batch --quiet --pinentry-mode loopback --passphrase '' --local-user $fpr --detach-sign --output "$d.sig" $d 2>$null; [Convert]::ToBase64String([System.IO.File]::ReadAllBytes("$d.sig")) }
    $verify = { param($fpr, $text, $sig) try { $d = Join-Path $tmp ("v-" + [guid]::NewGuid().ToString('n')); [System.IO.File]::WriteAllText($d, $text); [System.IO.File]::WriteAllBytes("$d.sig", [Convert]::FromBase64String($sig))
        $o = (gpg --batch --status-fd 1 --verify "$d.sig" $d 2>$null | Out-String); $m = [regex]::Match($o, '(?m)^\[GNUPG:\] VALIDSIG \S+ .*?(\S+)\s*$'); $m.Success -and $m.Groups[1].Value -ceq $fpr } catch { $false } }
    function KeyChain([scriptblock]$build) { $p = Join-Path $tmp ("k-" + [guid]::NewGuid().ToString('n') + '.jsonl'); $h = & $build $p; [pscustomobject]@{ Path = $p; Head = $h } }
    $g = { param($p, $pr = $kP, $rc = $kR) (Add-ZtrChainEvent -Path $p -Event (Ev 1 'genesis' @{ primary = $pr; recovery = $rc })).Hash }
    $rotate = { param($p, $prev, $new, $by, $signer = $by) (Add-ZtrChainEvent -Path $p -Event (Ev 2 'key.rotation' @{ newPrimary = $new; signedBy = $by; signature = (Sign $signer "$new|$prev") })).Hash }
    $c1 = KeyChain { param($p) & $g $p }
    Check 'G1' 'genesis names a primary and a recovery key' { $s = Get-ZtrKeyState -ChainPath $c1.Path -ExpectedHead $c1.Head -VerifySignature $verify; $s.Valid -and $s.Primary -ceq $kP -and $s.Recovery -ceq $kR }
    $c2 = KeyChain { param($p) $h = & $g $p; & $rotate $p $h $kN $kR }
    Check 'G2' 'with the primary lost, a rotation signed by the recovery key installs a new primary' { $s = Get-ZtrKeyState -ChainPath $c2.Path -ExpectedHead $c2.Head -VerifySignature $verify; $s.Valid -and $s.Primary -ceq $kN -and $s.Rotations -eq 1 }
    $c3 = KeyChain { param($p) $h = & $g $p; & $rotate $p $h $kN $kX }
    Check 'G3' 'a rotation signed by a key that is neither primary nor recovery is refused' { -not (Get-ZtrKeyState -ChainPath $c3.Path -ExpectedHead $c3.Head -VerifySignature $verify).Valid }
    $c4 = KeyChain { param($p) $h = & $g $p; & $rotate $p $h $kN $kR $kX }
    Check 'G4' 'a rotation that claims the recovery key but carries a stranger''s signature is refused' { -not (Get-ZtrKeyState -ChainPath $c4.Path -ExpectedHead $c4.Head -VerifySignature $verify).Valid }
    $c5 = KeyChain { param($p) (Add-ZtrChainEvent -Path $p -Event (Ev 1)).Hash }
    Check 'G5' 'a chain that does not begin with a genesis event has no key state' { -not (Get-ZtrKeyState -ChainPath $c5.Path -ExpectedHead $c5.Head -VerifySignature $verify).Valid }
    $c6 = KeyChain { param($p) & $g $p $kP $kP }
    Check 'G6' 'a genesis whose recovery key equals the primary is refused' { -not (Get-ZtrKeyState -ChainPath $c6.Path -ExpectedHead $c6.Head -VerifySignature $verify).Valid }
    $c7 = KeyChain { param($p) $h = & $g $p; $sig = Sign $kR "$kN|$('0' * 64)"; (Add-ZtrChainEvent -Path $p -Event (Ev 2 'key.rotation' @{ newPrimary = $kN; signedBy = $kR; signature = $sig })).Hash }
    Check 'G7' 'a valid signature replayed against a different chain position is refused' { -not (Get-ZtrKeyState -ChainPath $c7.Path -ExpectedHead $c7.Head -VerifySignature $verify).Valid }
    gpgconf --kill gpg-agent 2>$null
} else { Check 'G1' 'SKIPPED: no gpg on this machine, key checks not run' { $false } }
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
$res | Format-Table Id, Result, Check -AutoSize | Out-String -Width 170
$f = @($res | Where-Object Result -eq 'FAIL').Count
"PASS $(@($res).Count - $f) of $(@($res).Count)"
if ($f) { exit 1 }
