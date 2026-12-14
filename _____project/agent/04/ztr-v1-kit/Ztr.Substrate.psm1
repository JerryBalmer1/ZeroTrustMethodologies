#Requires -Version 7.4
# Ztr.Substrate v0.2 (2026-12-13). Changes from v0.1: lines on disk are the canonical bytes; images must be digest-pinned and in a signed manifest;
# key state (genesis, rotation) is computed from the chain.  The smallest working core: canonical form, hash, one chain, and
# one enforcement decision that can refuse. No network. Starts no process. Writes only the chain file it is given.
Set-StrictMode -Version Latest
$script:KeyRx = [regex]'^[A-Za-z][A-Za-z0-9]*$'
$script:IntRx = [regex]'^-?(0|[1-9][0-9]*)$'
$script:MaxInt = [decimal]9007199254740991
$script:TimeRx = [regex]'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$'

function ConvertTo-ZtrEscaped([string]$s) {
    if (-not $s.IsNormalized([System.Text.NormalizationForm]::FormC)) { throw 'string not NFC' }
    $sb = [System.Text.StringBuilder]::new('"')
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]; $n = [int]$c
        if ([char]::IsHighSurrogate($c)) { if ($i + 1 -ge $s.Length -or -not [char]::IsLowSurrogate($s[$i + 1])) { throw 'lone surrogate' }; [void]$sb.Append($c).Append($s[$i + 1]); $i++; continue }
        if ([char]::IsLowSurrogate($c)) { throw 'lone surrogate' }
        switch ($n) {
            0x22 { [void]$sb.Append('\"') } 0x5C { [void]$sb.Append('\\') }
            0x08 { [void]$sb.Append('\b') } 0x0C { [void]$sb.Append('\f') } 0x0A { [void]$sb.Append('\n') }
            0x0D { [void]$sb.Append('\r') } 0x09 { [void]$sb.Append('\t') }
            default { if ($n -lt 0x20) { [void]$sb.Append('\u').Append($n.ToString('x4')) } else { [void]$sb.Append($c) } }
        }
    }
    [void]$sb.Append('"'); $sb.ToString()
}
function ConvertTo-ZtrCanonElement([System.Text.Json.JsonElement]$e, [bool]$DropHash) {
    switch ($e.ValueKind) {
        'Object' {
            $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
            $items = [System.Collections.Generic.List[object]]::new()
            foreach ($p in $e.EnumerateObject()) {
                if (-not $seen.Add($p.Name)) { throw "duplicate key $($p.Name)" }
                if ($DropHash -and $p.Name -ceq 'hash') { continue }
                if (-not $script:KeyRx.IsMatch($p.Name)) { throw "bad key $($p.Name)" }
                $items.Add([pscustomobject]@{ N = $p.Name; V = (ConvertTo-ZtrCanonElement $p.Value $false) })
            }
            $names = [string[]]@($items | ForEach-Object N); $vals = [string[]]@($items | ForEach-Object V)
            [array]::Sort($names, $vals, [System.StringComparer]::Ordinal)
            $parts = for ($i = 0; $i -lt $names.Length; $i++) { '"' + $names[$i] + '":' + $vals[$i] }
            return '{' + (@($parts) -join ',') + '}'
        }
        'Array' { return '[' + (@(foreach ($x in $e.EnumerateArray()) { ConvertTo-ZtrCanonElement $x $false }) -join ',') + ']' }
        'String' { return ConvertTo-ZtrEscaped $e.GetString() }
        'Number' {
            $raw = $e.GetRawText()
            if ($raw -ceq '-0') { throw 'negative zero' }
            if (-not $script:IntRx.IsMatch($raw)) { throw 'float or exponent' }
            if ([math]::Abs([decimal]::Parse($raw, [cultureinfo]::InvariantCulture)) -gt $script:MaxInt) { throw 'integer out of range' }
            return $raw
        }
        'True' { return 'true' } 'False' { return 'false' }
        default { throw 'null or unsupported value' }
    }
}
function ConvertFrom-ZtrJsonElement([System.Text.Json.JsonElement]$e) {
    switch ($e.ValueKind) {
        'Object' { $h = [ordered]@{}; foreach ($p in $e.EnumerateObject()) { $h[$p.Name] = (ConvertFrom-ZtrJsonElement $p.Value) }; return $h }
        'Array' { return , @(foreach ($x in $e.EnumerateArray()) { ConvertFrom-ZtrJsonElement $x }) }
        'String' { return $e.GetString() }
        'Number' { return $e.GetInt64() }
        'True' { return $true } 'False' { return $false }
        default { return $null }
    }
}
function ConvertFrom-ZtrJson {
    <# Reads JSON without PowerShell's date guessing: a string stays the string that was written. #>
    param([Parameter(Mandatory, ValueFromPipeline)][string]$Json)
    process { $d = [System.Text.Json.JsonDocument]::Parse($Json); try { ConvertFrom-ZtrJsonElement $d.RootElement } finally { $d.Dispose() } }
}
function ConvertTo-ZtrCanonicalJson {
    <# Frozen subset of RFC 8785. Input is JSON text. The top-level "hash" field is dropped. Throws on anything outside the subset. #>
    param([Parameter(Mandatory)][string]$Json, [switch]$KeepHash)
    $opt = [System.Text.Json.JsonDocumentOptions]::new(); $opt.AllowTrailingCommas = $false; $opt.CommentHandling = 'Disallow'
    $doc = [System.Text.Json.JsonDocument]::Parse($Json, $opt)
    try {
        if ($doc.RootElement.ValueKind -ne 'Object') { throw 'top level must be an object' }
        ConvertTo-ZtrCanonElement $doc.RootElement (-not $KeepHash)
    } finally { $doc.Dispose() }
}
function ConvertTo-ZtrJsonText($v) {
    <# Serializes PowerShell data to JSON text with no help from ConvertTo-Json. Output is fed to the canonicalizer, which is the only thing that defines the bytes. #>
    if ($null -eq $v) { throw 'null' }
    if ($v -is [bool]) { if ($v) { return 'true' } else { return 'false' } }
    if ($v -is [string]) { return ConvertTo-ZtrEscaped $v }
    if ($v -is [int] -or $v -is [long]) { return ([long]$v).ToString([cultureinfo]::InvariantCulture) }
    if ($v -is [System.Collections.IDictionary]) { return '{' + (@(foreach ($k in $v.Keys) { (ConvertTo-ZtrEscaped ([string]$k)) + ':' + (ConvertTo-ZtrJsonText $v[$k]) }) -join ',') + '}' }
    if ($v -is [System.Collections.IEnumerable]) { return '[' + (@(foreach ($x in $v) { ConvertTo-ZtrJsonText $x }) -join ',') + ']' }
    throw "unsupported type $($v.GetType().Name)"
}
function Get-ZtrHashOfText([string]$Text) {
    -join ([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($Text)) | ForEach-Object { $_.ToString('x2') })
}
function Get-ZtrRecordHash { param([Parameter(Mandatory)][string]$Json) Get-ZtrHashOfText (ConvertTo-ZtrCanonicalJson -Json $Json) }

function Add-ZtrChainEvent {
    <# Appends one event. Takes an exclusive handle on the file for the read-last-then-append, so two writers cannot fork the chain. #>
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][hashtable]$Event, [int]$TimeoutSeconds = 30)
    foreach ($k in 'id', 'type', 'actor', 'model', 'provider', 'time', 'source', 'subject') { if (-not $Event.ContainsKey($k) -or [string]::IsNullOrWhiteSpace([string]$Event[$k])) { throw "event missing $k" } }
    if (-not $script:TimeRx.IsMatch([string]$Event.time)) { throw 'time must be UTC, whole seconds, ending in Z' }
    $deadline = [datetime]::UtcNow.AddSeconds($TimeoutSeconds); $fs = $null
    while (-not $fs) {
        try { $fs = [System.IO.FileStream]::new($Path, [System.IO.FileMode]::OpenOrCreate, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None) }
        catch [System.IO.IOException] { if ([datetime]::UtcNow -gt $deadline) { throw 'could not get the chain lease' }; Start-Sleep -Milliseconds (Get-Random -Minimum 5 -Maximum 40) }
    }
    try {
        $rd = [System.IO.StreamReader]::new($fs, [System.Text.UTF8Encoding]::new($false), $false, 4096, $true)
        $last = $null; while ($null -ne ($line = $rd.ReadLine())) { if ($line.Length) { $last = $line } }; $rd.Dispose()
        $prev = ''; $seq = 1
        if ($last) { $o = $last | ConvertFrom-ZtrJson; $prev = $o.hash; $seq = [int]$o.seq + 1 }
        $e = [ordered]@{}; foreach ($k in $Event.Keys) { $e[$k] = $Event[$k] }
        $e.specversion = '1.0'; $e.typeVersion = 1; $e.seq = $seq; $e.prev = $prev
        $e.hash = Get-ZtrRecordHash -Json (ConvertTo-ZtrJsonText $e)
        # The line written is the canonical form of the record including its hash: bytes on disk are defined by the canonicalizer alone.
        $line = ConvertTo-ZtrCanonicalJson -Json (ConvertTo-ZtrJsonText $e) -KeepHash
        $bytes = [System.Text.UTF8Encoding]::new($false).GetBytes($line + "`n")
        [void]$fs.Seek(0, 'End'); $fs.Write($bytes, 0, $bytes.Length); $fs.Flush($true)
        [pscustomobject]@{ Seq = $seq; Hash = $e.hash }
    } finally { $fs.Dispose() }
}
function Test-ZtrChain {
    <# Fails closed. Valid only if every hash and link recomputes AND the head equals -ExpectedHead AND the count is at least -ExpectedCount.
       Without -ExpectedHead a truncated chain would still look whole, so the caller must supply the head from a signed checkpoint. #>
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][AllowEmptyString()][string]$ExpectedHead, [int]$ExpectedCount = 0)
    $r = { param($ok, $why, $n, $head) [pscustomobject]@{ Valid = $ok; Reason = $why; Count = $n; Head = $head } }
    try {
        if (-not (Test-Path -LiteralPath $Path)) { return & $r $false 'chain file missing' 0 '' }
        $prev = ''; $n = 0
        foreach ($line in [System.IO.File]::ReadLines($Path)) {
            if (-not $line.Length) { return & $r $false "blank line after entry $n" $n $prev }
            $n++
            if ((ConvertTo-ZtrCanonicalJson -Json $line -KeepHash) -cne $line) { return & $r $false "entry $n is not in canonical form" $n $prev }
            $o = $line | ConvertFrom-ZtrJson
            if ([int]$o.seq -ne $n) { return & $r $false "entry $n has seq $($o.seq)" $n $prev }
            if ([string]$o.prev -cne $prev) { return & $r $false "entry $n does not link to the entry before it" $n $prev }
            if ((Get-ZtrRecordHash -Json $line) -cne [string]$o.hash) { return & $r $false "entry $n hash does not recompute" $n $prev }
            $prev = [string]$o.hash
        }
        if ($n -lt $ExpectedCount) { return & $r $false "chain has $n entries, expected at least $ExpectedCount" $n $prev }
        if ([string]::IsNullOrEmpty($ExpectedHead)) { return & $r $false 'no expected head supplied' $n $prev }
        if ($prev -cne $ExpectedHead) { return & $r $false 'head does not equal the expected head' $n $prev }
        & $r $true 'ok' $n $prev
    } catch { & $r $false "unreadable: $($_.Exception.Message)" 0 '' }
}
function Test-ZtrStartAuthorized {
    <# The one enforcement decision. Returns Allowed = $true only if ALL hold; anything else, including any error, is a refusal.
       1 chain verifies to the expected head; 2 a decision event with this hash is in it; 3 its action starts something;
       4 the rule it names, at that version, is in the signed rules manifest; 5 the rule file on disk hashes to the manifest value;
       6 the image is pinned by digest and listed in the signed image manifest; 7 the unit text offered equals the text derived from the decision. #>
    param([Parameter(Mandatory)][string]$ChainPath, [Parameter(Mandatory)][string]$ExpectedHead, [Parameter(Mandatory)][string]$DecisionHash,
          [Parameter(Mandatory)][hashtable]$RulesManifest, [Parameter(Mandatory)][string]$RulesDir, [Parameter(Mandatory)][string]$UnitText,
          [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$ImageManifest)
    $no = { param($why) [pscustomobject]@{ Allowed = $false; Reason = $why } }
    try {
        $c = Test-ZtrChain -Path $ChainPath -ExpectedHead $ExpectedHead
        if (-not $c.Valid) { return & $no "chain: $($c.Reason)" }
        $d = $null
        foreach ($line in [System.IO.File]::ReadLines($ChainPath)) { $o = $line | ConvertFrom-ZtrJson; if ([string]$o.hash -ceq $DecisionHash) { $d = $o; break } }
        if (-not $d) { return & $no 'no decision with that hash in the chain' }
        if ($d.type -cne 'decision') { return & $no 'that record is not a decision' }
        $p = $d.payload
        if ($p.action -cnotin 'SPLIT', 'SPAWN_REVIEWER') { return & $no "action $($p.action) starts nothing" }
        $key = "$($p.rule)@$($p.ruleVersion)"
        if (-not $RulesManifest.ContainsKey($key)) { return & $no "rule $key is not in the signed manifest" }
        $file = Join-Path $RulesDir "$($p.rule).$($p.ruleVersion).json"
        if (-not (Test-Path -LiteralPath $file)) { return & $no "rule file for $key is missing" }
        if ((Get-ZtrHashOfText ([System.IO.File]::ReadAllText($file))) -cne [string]$RulesManifest[$key]) { return & $no "rule file for $key does not match the manifest" }
        $img = [string]$p.image
        if ($img -cnotmatch '^[a-z0-9][a-z0-9._/-]*@sha256:[0-9a-f]{64}$') { return & $no 'image is not pinned by digest' }
        if ($ImageManifest -cnotcontains $img) { return & $no 'image is not in the signed image manifest' }
        if ((ConvertTo-ZtrUnitText -Decision $d) -cne $UnitText) { return & $no 'unit text differs from what the decision derives' }
        [pscustomobject]@{ Allowed = $true; Reason = 'ok' }
    } catch { & $no "error: $($_.Exception.Message)" }
}
function Get-ZtrKeyState {
    <# Walks the chain and returns the current signing key. Fails closed.
       Entry 1 must be type "genesis" with payload.primary and payload.recovery (40-hex fingerprints, different from each other).
       A "key.rotation" event sets a new primary only if payload.signedBy is the current primary or the recovery key AND
       -VerifySignature confirms payload.signature (detached, base64) over the text "<newPrimary>|<prev hash of that event>" by that key.
       Any rotation that does not verify makes the whole state invalid: a forged rotation is an incident, not something to skip. #>
    param([Parameter(Mandatory)][string]$ChainPath, [Parameter(Mandatory)][string]$ExpectedHead, [Parameter(Mandatory)][scriptblock]$VerifySignature)
    $bad = { param($why) [pscustomobject]@{ Valid = $false; Reason = $why; Primary = $null; Recovery = $null; Rotations = 0 } }
    try {
        $c = Test-ZtrChain -Path $ChainPath -ExpectedHead $ExpectedHead; if (-not $c.Valid) { return & $bad "chain: $($c.Reason)" }
        $fp = '^[0-9A-F]{40}$'; $primary = $null; $recovery = $null; $rot = 0; $n = 0
        foreach ($line in [System.IO.File]::ReadLines($ChainPath)) {
            $o = $line | ConvertFrom-ZtrJson; $n++
            if ($n -eq 1) {
                if ($o.type -cne 'genesis') { return & $bad 'entry 1 is not a genesis event' }
                $primary = [string]$o.payload.primary; $recovery = [string]$o.payload.recovery
                if ($primary -cnotmatch $fp -or $recovery -cnotmatch $fp -or $primary -ceq $recovery) { return & $bad 'genesis must name two different 40-hex fingerprints' }
                continue
            }
            if ($o.type -ceq 'genesis') { return & $bad "a second genesis event at entry $n" }
            if ($o.type -cne 'key.rotation') { continue }
            $np = [string]$o.payload.newPrimary; $by = [string]$o.payload.signedBy
            if ($np -cnotmatch $fp -or $np -ceq $recovery) { return & $bad "rotation at entry $n names a bad key" }
            if ($by -cne $primary -and $by -cne $recovery) { return & $bad "rotation at entry $n is signed by a key that is neither primary nor recovery" }
            if (-not (& $VerifySignature $by "$np|$($o.prev)" ([string]$o.payload.signature))) { return & $bad "rotation at entry $n has no valid signature by $by" }
            $primary = $np; $rot++
        }
        [pscustomobject]@{ Valid = $true; Reason = 'ok'; Primary = $primary; Recovery = $recovery; Rotations = $rot }
    } catch { & $bad "error: $($_.Exception.Message)" }
}
function ConvertTo-ZtrUnitText {
    <# Deterministic: the same decision always gives the same unit text. Nothing here comes from outside the decision record. #>
    param([Parameter(Mandatory)]$Decision)
    $p = $Decision.payload; $safe = ([string]$p.target -replace '[^A-Za-z0-9]+', '-').Trim('-').ToLowerInvariant()
    $kind = if ($p.action -ceq 'SPAWN_REVIEWER') { 'review' } else { 'svc' }
    @('[Unit]', "Description=ztr-$kind-$safe decision $($Decision.hash)", '', '[Container]', "Image=$($p.image)", "ContainerName=ztr-$kind-$safe",
      'Network=none', 'ReadOnly=true', 'ReadOnlyTmpfs=true', 'DropCapability=all', 'NoNewPrivileges=true', 'PidsLimit=256', 'User=65534',
      "Label=ztr.decision=$($Decision.hash)", '', '[Service]', $(if ($kind -eq 'review') { 'Restart=no' } else { 'Restart=on-failure' })) -join "`n"
}
Export-ModuleMember -Function ConvertFrom-ZtrJson, ConvertTo-ZtrCanonicalJson, Get-ZtrRecordHash, Get-ZtrHashOfText, ConvertTo-ZtrJsonText, Add-ZtrChainEvent, Test-ZtrChain, Test-ZtrStartAuthorized, Get-ZtrKeyState, ConvertTo-ZtrUnitText
