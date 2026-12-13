#Requires -Version 7.4
# Ztr.Spawn v0.1  (2026-12-13)
# Decides, from typed events, when a new type is born, when a type gets its own
# container, when a reviewer is started on a red flag, and when a service goes
# idle or is retired. It only DECIDES and DESCRIBES. It starts nothing:
# no network, no process launch, no file writes. The caller acts on the result.
Set-StrictMode -Version Latest

$script:Policy = [ordered]@{
    PromoteCount      = 3      # same key seen this many times in the window -> a type is born
    WindowMinutes     = 60
    SplitShare        = 0.25   # a type carrying this share of traffic earns its own service
    SplitMinCount     = 10
    CooldownSeconds   = 300    # no activity this long -> idle (scale to zero)
    RetireSeconds     = 86400  # idle this long -> retired, type demoted
    MaxServices       = 8      # hard cap; beyond it every split is denied
    LeaseSeconds      = 900    # one reviewer per subject until the lease expires
    ReviewSeverity    = 'HIGH' # flag level that starts a reviewer
    ReviewerCaps      = @('read')
}
$script:Chain = [System.Collections.Generic.List[object]]::new()
$script:Required = 'id','source','specversion','type'

function Get-ZtrSpawnPolicy { [pscustomobject]$script:Policy }
function Set-ZtrSpawnPolicy {
    param([Parameter(Mandatory)][hashtable]$Values)
    foreach ($k in $Values.Keys) {
        if (-not $script:Policy.Contains($k)) { throw "Unknown policy key '$k'" }
        $script:Policy[$k] = $Values[$k]
    }
}
function Get-ZtrSpawnHash {
    param([Parameter(Mandatory)][string]$Text)
    $b = [System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($Text))
    -join ($b | ForEach-Object { $_.ToString('x2') })
}
function New-ZtrEvent {
    # Envelope follows CloudEvents 1.0: id, source, specversion, type are required.
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Type,
        [string]$Subject = '',
        [string]$Key = '',            # sameness key: what makes two events "the same kind"
        [string]$Trust = 'default',   # trust or credential boundary the event belongs to
        [string]$Flag = 'NONE',       # NONE, LOW, HIGH
        [datetime]$Time = [datetime]::UtcNow,
        [string]$Id = [guid]::NewGuid().ToString()
    )
    [pscustomobject]@{
        id = $Id; source = $Source; specversion = '1.0'; type = $Type
        subject = $Subject; time = $Time.ToUniversalTime().ToString('o')
        ztrkey = $(if ($Key) { $Key } else { $Type }); ztrtrust = $Trust; ztrflag = $Flag
    }
}
function Test-ZtrEvent {
    param([Parameter(Mandatory)]$Event)
    $missing = @($script:Required | Where-Object { -not $Event.PSObject.Properties[$_] -or [string]::IsNullOrWhiteSpace([string]$Event.$_) })
    [pscustomobject]@{ Valid = ($missing.Count -eq 0); Missing = $missing }
}
function Add-ZtrDecision {
    param([string]$Action, [string]$Target, [string]$Rule, [string]$Reason, $Inputs, [datetime]$Now)
    $prev = if ($script:Chain.Count) { $script:Chain[$script:Chain.Count - 1].Hash } else { '' }
    $body = [ordered]@{ seq = $script:Chain.Count + 1; time = $Now.ToUniversalTime().ToString('o'); action = $Action; target = $Target; rule = $Rule; reason = $Reason; inputs = $Inputs; prev = $prev }
    $hash = Get-ZtrSpawnHash -Text ($body | ConvertTo-Json -Depth 6 -Compress)
    $d = [pscustomobject]($body + [ordered]@{ Hash = $hash })
    $script:Chain.Add($d); $d
}
function Get-ZtrDecisionLog { , $script:Chain.ToArray() }
function Clear-ZtrDecisionLog { $script:Chain.Clear() }
function Test-ZtrDecisionLog {
    $prev = ''
    foreach ($d in $script:Chain) {
        $body = [ordered]@{ seq = $d.seq; time = $d.time; action = $d.action; target = $d.target; rule = $d.rule; reason = $d.reason; inputs = $d.inputs; prev = $d.prev }
        if ($d.prev -ne $prev) { return $false }
        if ((Get-ZtrSpawnHash -Text ($body | ConvertTo-Json -Depth 6 -Compress)) -ne $d.Hash) { return $false }
        $prev = $d.Hash
    }
    $true
}
function Get-ZtrSpawnDecision {
    <# State in, decisions out. Nothing is stored except the decision log.
       -Types:    names already promoted to types
       -Services: objects with Name, Type, State (RUNNING|IDLE), LastActive, Capabilities
       -Leases:   objects with Subject, Expires
       -ParentCapabilities: what the caller itself may do; no child may exceed it #>
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Events,
        [string[]]$Types = @(),
        [object[]]$Services = @(),
        [object[]]$Leases = @(),
        [string[]]$ParentCapabilities = @('read'),
        [hashtable]$RequestedCapabilities = @{},   # type name -> capabilities its service wants
        [datetime]$Now = [datetime]::UtcNow
    )
    $p = $script:Policy; $out = [System.Collections.Generic.List[object]]::new()
    $good = [System.Collections.Generic.List[object]]::new()
    # D0: shape check. A record that fails is quarantined, never guessed at.
    foreach ($e in $Events) {
        $t = Test-ZtrEvent -Event $e
        if ($t.Valid) { $good.Add($e) }
        else { $out.Add((Add-ZtrDecision 'QUARANTINE' ([string]$e.id) 'D0-shape' "missing: $($t.Missing -join ', ')" @{ missing = $t.Missing } $Now)) }
    }
    $since = $Now.AddMinutes(-$p.WindowMinutes)
    $win = @($good | Where-Object { [datetime]::Parse($_.time).ToUniversalTime() -ge $since.ToUniversalTime() })
    # D1: red flag -> one reviewer per subject, read-only, under a lease.
    foreach ($g in ($win | Where-Object { $_.ztrflag -eq $p.ReviewSeverity } | Group-Object subject)) {
        $held = @($Leases | Where-Object { $_.Subject -eq $g.Name -and $_.Expires -gt $Now })
        if ($held.Count) { $out.Add((Add-ZtrDecision 'NONE' $g.Name 'D1-lease-held' 'a reviewer already holds this subject' @{ expires = $held[0].Expires.ToString('o') } $Now)); continue }
        [string[]]$caps = @($p.ReviewerCaps | Where-Object { $_ -in $ParentCapabilities })
        if (-not $caps.Count) { $out.Add((Add-ZtrDecision 'DENY' $g.Name 'D1-capability' 'parent cannot grant read' @{} $Now)); continue }
        $out.Add((Add-ZtrDecision 'SPAWN_REVIEWER' $g.Name 'D1-red-flag' "$($g.Count) $($p.ReviewSeverity) flag(s)" @{ capabilities = $caps; leaseSeconds = $p.LeaseSeconds; ephemeral = $true } $Now))
    }
    $total = [math]::Max($win.Count, 1); $running = @($Services | Where-Object { $_.State -ne 'RETIRED' }).Count
    foreach ($g in ($win | Group-Object ztrkey)) {
        $name = $g.Name; $n = $g.Count
        # D2: repetition -> a type is born. No container yet.
        if ($name -notin $Types) {
            if ($n -ge $p.PromoteCount) { $out.Add((Add-ZtrDecision 'PROMOTE' $name 'D2-repetition' "seen $n times in $($p.WindowMinutes) min (threshold $($p.PromoteCount))" @{ count = $n } $Now)) }
            continue
        }
        if (@($Services | Where-Object { $_.Type -eq $name -and $_.State -ne 'RETIRED' }).Count) { continue }
        # D3: a type earns its own service on a trust boundary or on load.
        $trusts = @($g.Group.ztrtrust | Sort-Object -Unique); $share = $n / $total
        $why = if ($trusts.Count -eq 1 -and $trusts[0] -ne 'default') { "trust boundary '$($trusts[0])'" }
               elseif ($share -ge $p.SplitShare -and $n -ge $p.SplitMinCount) { "carries {0:P0} of traffic ({1} events)" -f $share, $n }
               else { $null }
        if (-not $why) { continue }
        [string[]]$want = if ($RequestedCapabilities.ContainsKey($name)) { @($RequestedCapabilities[$name]) } else { @('read') }
        $over = @($want | Where-Object { $_ -notin $ParentCapabilities })
        if ($over.Count) { $out.Add((Add-ZtrDecision 'DENY' $name 'D3-child-exceeds-parent' "asks for: $($over -join ', ')" @{ requested = $want; parent = $ParentCapabilities } $Now)); continue }
        if ($running -ge $p.MaxServices) { $out.Add((Add-ZtrDecision 'DENY' $name 'D3-max-services' "cap of $($p.MaxServices) reached" @{ running = $running } $Now)); continue }
        $running++
        $out.Add((Add-ZtrDecision 'SPLIT' $name 'D3-split' $why @{ capabilities = $want; trust = $trusts; share = [math]::Round($share, 3) } $Now))
    }
    # D4: silence. Idle first, retired later; the type dies when nothing reads it.
    foreach ($s in $Services) {
        $quiet = ($Now - $s.LastActive).TotalSeconds
        if ($s.State -eq 'RUNNING' -and $quiet -ge $p.CooldownSeconds) { $out.Add((Add-ZtrDecision 'IDLE' $s.Name 'D4-cooldown' ("quiet {0:N0}s (cooldown {1}s)" -f $quiet, $p.CooldownSeconds) @{} $Now)) }
        elseif ($s.State -eq 'IDLE' -and $quiet -ge $p.RetireSeconds) { $out.Add((Add-ZtrDecision 'RETIRE' $s.Name 'D4-retire' ("idle {0:N0}s (limit {1}s)" -f $quiet, $p.RetireSeconds) @{ demoteType = $s.Type } $Now)) }
    }
    , $out.ToArray()
}
function New-ZtrServiceSpec {
    param([Parameter(Mandatory)]$Decision, [Parameter(Mandatory)][string]$Image)
    if ($Decision.action -notin 'SPLIT','SPAWN_REVIEWER') { throw "No service for action '$($Decision.action)'" }
    $safe = ($Decision.target -replace '[^A-Za-z0-9]+', '-').Trim('-').ToLowerInvariant()
    $kind = if ($Decision.action -eq 'SPAWN_REVIEWER') { 'review' } else { 'svc' }
    [pscustomobject]@{
        name = "ztr-$kind-$safe"; kind = $kind; type = $Decision.target; image = $Image
        capabilities = @($Decision.inputs.capabilities); readOnly = $true; network = 'none'
        ephemeral = ($kind -eq 'review'); decisionHash = $Decision.Hash
    }
}
function ConvertTo-ZtrQuadlet {
    # Text of a rootless Podman .container unit. Returned as a string; nothing is written.
    param([Parameter(Mandatory)]$Spec)
    @(
        '[Unit]', "Description=$($Spec.name) (decision $($Spec.decisionHash.Substring(0,12)))", '',
        '[Container]', "Image=$($Spec.image)", "ContainerName=$($Spec.name)", "Network=$($Spec.network)",
        'ReadOnly=true', 'DropCapability=all', 'NoNewPrivileges=true',
        "Label=ztr.type=$($Spec.type)", "Label=ztr.decision=$($Spec.decisionHash)",
        "Label=ztr.capabilities=$($Spec.capabilities -join ',')", '',
        '[Service]', $(if ($Spec.ephemeral) { 'Restart=no' } else { 'Restart=on-failure' })
    ) -join "`n"
}
function Test-ZtrSpawn {
    $r = [System.Collections.Generic.List[object]]::new()
    $ok = { param($n, $c) $r.Add([pscustomobject]@{ Check = $n; Result = $(if ($c) { 'PASS' } else { 'FAIL' }) }) }
    $saved = $script:Chain.ToArray(); $script:Chain.Clear()
    $now = [datetime]::new(2026, 12, 13, 12, 0, 0, [DateTimeKind]::Utc)
    $ev = { param($k, $n, $trust = 'default', $flag = 'NONE', $subj = '') 1..$n | ForEach-Object { New-ZtrEvent -Source 'test' -Type $k -Key $k -Trust $trust -Flag $flag -Subject $subj -Time $now.AddMinutes(-1) } }
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 2) -Now $now;                         & $ok 'two of a kind is not yet a type' (@($d).Count -eq 0)
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 3) -Now $now;                         & $ok 'three of a kind promotes a type' ($d[0].action -eq 'PROMOTE')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 3) -Types 'a' -Now $now;              & $ok 'a type alone does not get a container' (@($d).Count -eq 0)
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 12) -Types 'a' -Now $now;             & $ok 'load splits a type into a service' ($d[0].action -eq 'SPLIT')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 3 'vault') -Types 'a' -Now $now;      & $ok 'a trust boundary splits at low volume' ($d[0].action -eq 'SPLIT')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 12) -Types 'a' -RequestedCapabilities @{ a = 'read','write' } -Now $now
                                                                                        & $ok 'a child asking more than its parent is denied' ($d[0].rule -eq 'D3-child-exceeds-parent')
    $full = 1..8 | ForEach-Object { [pscustomobject]@{ Name = "s$_"; Type = "t$_"; State = 'RUNNING'; LastActive = $now; Capabilities = @('read') } }
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 12) -Types 'a' -Services $full -Now $now; & $ok 'the service cap denies a ninth' ($d[0].rule -eq 'D3-max-services')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'x' 1 'default' 'HIGH' 'run-7') -Now $now; & $ok 'a red flag starts a read-only reviewer' ($d[0].action -eq 'SPAWN_REVIEWER' -and ($d[0].inputs.capabilities -join ',') -eq 'read')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'x' 1 'default' 'HIGH' 'run-7') -Leases ([pscustomobject]@{ Subject = 'run-7'; Expires = $now.AddMinutes(5) }) -Now $now
                                                                                        & $ok 'a held lease stops a second reviewer' ($d[0].rule -eq 'D1-lease-held')
    $svc = [pscustomobject]@{ Name = 's1'; Type = 'a'; State = 'RUNNING'; LastActive = $now.AddSeconds(-301); Capabilities = @('read') }
    $d = Get-ZtrSpawnDecision -Events @() -Services $svc -Now $now;                     & $ok 'silence past cooldown goes idle' ($d[0].action -eq 'IDLE')
    $svc.State = 'IDLE'; $svc.LastActive = $now.AddSeconds(-86401)
    $d = Get-ZtrSpawnDecision -Events @() -Services $svc -Now $now;                     & $ok 'long idle retires and demotes the type' ($d[0].action -eq 'RETIRE' -and $d[0].inputs.demoteType -eq 'a')
    $bad = [pscustomobject]@{ id = 'b1'; source = ''; specversion = '1.0'; type = 't'; time = $now.ToString('o'); ztrkey = 't'; ztrtrust = 'default'; ztrflag = 'NONE'; subject = '' }
    $d = Get-ZtrSpawnDecision -Events @($bad) -Now $now;                                & $ok 'a malformed event is quarantined' ($d[0].action -eq 'QUARANTINE')
    $d = Get-ZtrSpawnDecision -Events @(& $ev 'a' 12) -Types 'a' -Now $now
    $q = ConvertTo-ZtrQuadlet -Spec (New-ZtrServiceSpec -Decision $d[0] -Image 'localhost/ztr-worker:0.1')
                                                                                        & $ok 'the unit text is locked down' ($q -match 'DropCapability=all' -and $q -match 'Network=none' -and $q -match 'ReadOnly=true')
                                                                                        & $ok 'the decision log chain verifies' (Test-ZtrDecisionLog)
    $script:Chain[0].reason = 'edited';                                                 & $ok 'an edited decision is detected' (-not (Test-ZtrDecisionLog))
    $script:Chain.Clear(); foreach ($x in $saved) { $script:Chain.Add($x) }
    , $r.ToArray()
}
Export-ModuleMember -Function Get-ZtrSpawnPolicy, Set-ZtrSpawnPolicy, New-ZtrEvent, Test-ZtrEvent, Get-ZtrSpawnDecision, New-ZtrServiceSpec, ConvertTo-ZtrQuadlet, Get-ZtrDecisionLog, Clear-ZtrDecisionLog, Test-ZtrDecisionLog, Test-ZtrSpawn
