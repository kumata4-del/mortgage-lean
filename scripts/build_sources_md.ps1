# build_sources_md.ps1 -- regenerate sources.md deterministically from the fetch manifests
# (raw/<id>/manifest.jsonl) and the verified data (data/verified/<id>.json).
# All Japanese wording lives in scripts/sources_strings.json so that this file stays ASCII.
param(
    [string]$TaskFile = 'scripts/banks.json'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
function Abs([string]$rel) { return (Join-Path $root ($rel.Replace('/', '\'))) }
function Read-Json([string]$abs) { return ([System.IO.File]::ReadAllText($abs, $utf8) | ConvertFrom-Json) }
function Cell([string]$s, [int]$max) {
    if ($null -eq $s) { return '' }
    $t = ($s -replace '\s+', ' ').Trim().Replace('|', '/')
    if ($t.Length -gt $max) { $t = $t.Substring(0, $max) + '...' }
    return $t
}

$S = Read-Json (Join-Path $PSScriptRoot 'sources_strings.json')
$parsed = Read-Json (Abs $TaskFile)
$banks = @($parsed | ForEach-Object { $_ })

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine($S.title)
[void]$sb.AppendLine('')
foreach ($l in $S.intro) { [void]$sb.AppendLine($l) }
[void]$sb.AppendLine('')
[void]$sb.AppendLine(('- {0}: {1}' -f $S.generated_at, (Get-Date).ToString('yyyy-MM-dd HH:mm zzz')))
[void]$sb.AppendLine('')

$rows = @(); $details = New-Object System.Text.StringBuilder
$nOk = 0; $nMonth = 0
foreach ($b in $banks) {
    $id = [string]$b.id
    $mfPath = Abs "raw/$id/manifest.jsonl"
    $vPath = Abs "data/verified/$id.json"
    $entries = @()
    if (Test-Path $mfPath) {
        foreach ($line in [System.IO.File]::ReadAllLines($mfPath, $utf8)) {
            if ($line.Trim()) { try { $entries += ($line | ConvertFrom-Json) } catch { } }
        }
    }
    $v = $null
    if (Test-Path $vPath) { try { $v = Read-Json $vPath } catch { $v = $null } }
    $name = [string]$b.name
    if ($v -and $v.bank_name) { $name = [string]$v.bank_name }

    $nRate = 0; $nPass = 0; $nFail = 0; $monthOk = $false
    if ($v) {
        $nRate = @($v.plans | Where-Object { $null -ne $_ -and $null -ne $_.rate_pct }).Count
        $nPass = @($v.evidence | Where-Object { $null -ne $_ }).Count
        $nFail = @($v.rejected | Where-Object { $null -ne $_ }).Count
        $monthOk = ([string]$v.rate_month -eq '2026-12')
    }
    if (-not $v -and $entries.Count -eq 0) { $status = $S.status_not_run }
    elseif ($nRate -gt 0 -and $monthOk) { $status = $S.status_ok }
    elseif ($nRate -gt 0) { $status = $S.status_no_month }
    elseif ($nPass -gt 0) { $status = $S.status_partial }
    else { $status = $S.status_none }
    if ($nRate -gt 0) { $nOk++; if ($monthOk) { $nMonth++ } }
    $monthCell = $(if ($monthOk) { $S.month_ok } else { $S.month_ng })
    $rows += ('| `{0}` | {1} | {2} | {3} | {4} | {5} | {6} | {7} |' -f $id, (Cell $name 40), $monthCell, $nRate, $nPass, $nFail, $entries.Count, $status)

    [void]$details.AppendLine(('### {0} (`{1}`)' -f (Cell $name 60), $id))
    [void]$details.AppendLine('')
    [void]$details.AppendLine($S.files_heading)
    [void]$details.AppendLine('')
    if ($entries.Count -gt 0) {
        [void]$details.AppendLine($S.files_cols)
        [void]$details.AppendLine('|---|---|---|---|---|')
        foreach ($e in $entries) {
            $saved = [string]$e.raw_file
            if ($e.kind -ne 'pdf') { $saved = [string]$e.text_file + ' (+ ' + [string]$e.raw_file + ')' } else { $saved = [string]$e.raw_file + ' (+ ' + [string]$e.text_file + ')' }
            $kind = [string]$e.kind
            if ($e.rendered) { $kind = "$kind (rendered)" }
            [void]$details.AppendLine(('| {0} | {1} | {2} | <{3}> | {4} |' -f $e.fetched_at, $e.http_code, $kind, $e.url, $saved))
        }
    } else { [void]$details.AppendLine($S.none) }
    [void]$details.AppendLine('')
    [void]$details.AppendLine($S.values_heading)
    [void]$details.AppendLine('')
    if ($v -and $nPass -gt 0) {
        [void]$details.AppendLine($S.values_cols)
        [void]$details.AppendLine('|---|---|---|---|')
        foreach ($e in $v.evidence) {
            $label = [string]$e.path
            if ($label -match '^plans\[(\d+)\]\.(.+)$') {
                $p = @($v.plans)[[int]$Matches[1]]
                $label = ('{0} / {1}' -f (Cell ([string]$p.plan_label) 40), $Matches[2])
            } elseif ($label -match '^danshin\[(\d+)\]\.(.+)$') {
                $d = @($v.danshin)[[int]$Matches[1]]
                $label = ('{0} / {1}' -f (Cell ([string]$d.name) 40), $Matches[2])
            }
            [void]$details.AppendLine(('| {0} | {1} | {2} | {3} |' -f $label, $e.value, $e.file, (Cell ([string]$e.quote) 110)))
        }
    } else { [void]$details.AppendLine($S.none) }
    [void]$details.AppendLine('')
    [void]$details.AppendLine($S.todo_heading)
    [void]$details.AppendLine('')
    $todos = @()
    if ($nRate -eq 0) { $todos += $S.todo_no_data }
    elseif (-not $monthOk) { $todos += $S.todo_month }
    if ($v) {
        foreach ($x in $v.rejected) { if ($null -ne $x) { $todos += ($S.todo_rejected -f $x.path, $x.value, $x.reason) } }
        foreach ($t in $v.todo) {
            if (-not $t) { continue }
            $tt = [string]$t
            if (-not $tt.StartsWith($S.todo_marker)) { $tt = $S.todo_marker + ': ' + $tt }
            $todos += $tt
        }
    }
    if ($todos.Count -eq 0) { [void]$details.AppendLine($S.none) }
    foreach ($t in $todos) { [void]$details.AppendLine('- `' + (Cell $t 400).Replace('`', "'") + '`') }
    [void]$details.AppendLine('')
}

[void]$sb.AppendLine($S.summary_heading)
[void]$sb.AppendLine('')
[void]$sb.AppendLine(($S.totals -f $banks.Count, $nOk, $nMonth))
[void]$sb.AppendLine('')
[void]$sb.AppendLine($S.summary_cols)
[void]$sb.AppendLine('|---|---|---|---|---|---|---|---|')
foreach ($r in $rows) { [void]$sb.AppendLine($r) }
[void]$sb.AppendLine('')
[void]$sb.AppendLine($S.detail_heading)
[void]$sb.AppendLine('')
[void]$sb.Append($details.ToString())

[System.IO.File]::WriteAllText((Abs 'sources.md'), $sb.ToString(), $utf8)
Write-Output ("SOURCES banks={0} with_verified_rate={1} month_confirmed={2}" -f $banks.Count, $nOk, $nMonth)
exit 0
