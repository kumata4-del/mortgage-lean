# verify_bank_data.ps1 -- provenance gate between Muse extraction and everything downstream.
#
# Reads data/banks/<id>.json (written by a Muse worker) and accepts a numeric field ONLY if
#   1. its evidence file is listed in raw/<id>/manifest.jsonl (i.e. fetched by fetch_source.ps1),
#   2. that file's sha256 is unchanged since it was fetched,
#   3. the quoted snippet occurs verbatim in the file (NFKC + whitespace-insensitive),
#   4. the claimed value literally appears as a number inside the quote.
# Everything else is nulled out and listed under "rejected". Output: data/verified/<id>.json
#
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify_bank_data.ps1 [-Only mufg,smbc]
param(
    [string[]]$Only
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$inDir = Join-Path $root 'data\banks'
$outDir = Join-Path $root 'data\verified'
New-Item -ItemType Directory -Force $outDir | Out-Null
if ($Only) { $Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

$PLAN_FIELDS = @('rate_pct', 'upfront_fee_pct', 'upfront_fee_yen', 'guarantee_upfront_yen_per_million_35y', 'guarantee_rate_addon_pct')
$RATE_TYPES = @('variable', 'fixed_2y', 'fixed_3y', 'fixed_5y', 'fixed_10y', 'fixed_15y', 'fixed_20y', 'fixed_full')
$COST_TYPES = @('fee_pct', 'fee_fixed_yen', 'guarantee_upfront', 'guarantee_rate_addon', 'no_fee')
# "zero" may be stated in words (nashi / muryo / fuyo / ...) rather than as the digit 0
$ZERO_WORDS = [regex]'(\u306A\u3057|\u7121\u3057|\u7121\u6599|\u4E0D\u8981|\u3042\u308A\u307E\u305B\u3093|\u304B\u304B\u308A\u307E\u305B\u3093|\u542B\u307E\u308C|\u8CA0\u62C5)'
$MONTH_RE = [regex]'(2026\u5E7412\u6708|\u4EE4\u548C8\u5E7412\u6708|2026[/.\-]12|R8[/.]12)'

function Norm([string]$s) {
    if ($null -eq $s) { return '' }
    return ($s.Normalize([System.Text.NormalizationForm]::FormKC) -replace '\s+', '')
}
function Get-Numbers([string]$s) {
    $n = $s.Normalize([System.Text.NormalizationForm]::FormKC)
    $n = [regex]::Replace($n, '(?<=\d),(?=\d{3})', '')
    $out = @()
    foreach ($m in [regex]::Matches($n, '\d+(?:\.\d+)?')) { $out += [double]$m.Value }
    return , $out
}
function Get-Sha256([string]$path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $fs = [System.IO.File]::OpenRead($path)
        try { return ([BitConverter]::ToString($sha.ComputeHash($fs)) -replace '-', '').ToLower() }
        finally { $fs.Dispose() }
    } finally { $sha.Dispose() }
}

$textCache = @{}
function Get-NormText([string]$abs) {
    if ($textCache.ContainsKey($abs)) { return $textCache[$abs] }
    $bytes = [System.IO.File]::ReadAllBytes($abs)
    try { $t = $utf8Strict.GetString($bytes) } catch { $t = [System.Text.Encoding]::GetEncoding(932).GetString($bytes) }
    $n = Norm $t
    $textCache[$abs] = $n
    return $n
}

function Test-Evidence($ev, [hashtable]$manifest, [string]$mode) {
    # returns @{ ok; reason; value; url; file; quote }
    $r = @{ ok = $false; reason = ''; value = $null; url = $null; file = $null; quote = $null }
    if ($null -eq $ev) { $r.reason = 'null'; return $r }
    if ($ev -isnot [System.Management.Automation.PSCustomObject]) { $r.reason = 'not an evidence object {value,file,quote}'; return $r }
    if ($null -eq $ev.value) { $r.reason = 'null'; return $r }
    $r.value = $ev.value; $r.quote = [string]$ev.quote
    if (-not $ev.file -or -not $ev.quote) { $r.reason = 'missing file or quote'; return $r }
    $rel = ([string]$ev.file).Replace('\', '/').TrimStart('./')
    $r.file = $rel
    $key = $rel.ToLower()
    if (-not $manifest.ContainsKey($key)) { $r.reason = "file not in manifest (not fetched via fetch_source.ps1): $rel"; return $r }
    $m = $manifest[$key]
    $r.url = $m.url
    $abs = Join-Path $root ($rel.Replace('/', '\'))
    if (-not (Test-Path $abs)) { $r.reason = "file missing: $rel"; return $r }
    if ((Get-Sha256 $abs) -ne $m.sha) { $r.reason = "file modified after fetch (sha256 mismatch): $rel"; return $r }
    $nq = Norm $ev.quote
    if ($nq.Length -lt 6) { $r.reason = 'quote too short (<6 chars)'; return $r }
    if ($nq.Length -gt 400) { $r.reason = 'quote too long (>400 chars)'; return $r }
    $nt = Get-NormText $abs
    if (-not $nt.Contains($nq)) { $r.reason = 'quote not found verbatim in file'; return $r }
    if ($mode -eq 'month') {
        if ([string]$ev.value -ne '2026-12') { $r.reason = 'rate_month is not 2026-12'; return $r }
        if (-not $MONTH_RE.IsMatch($nq)) { $r.reason = 'quote does not state 2026-12 (2026nen12gatsu / Reiwa8nen12gatsu)'; return $r }
        $r.ok = $true; return $r
    }
    $v = 0.0
    if (-not [double]::TryParse([string]$ev.value, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$v)) {
        $r.reason = 'value is not numeric'; return $r
    }
    $r.value = $v
    $nums = Get-Numbers $ev.quote
    $hit = $false
    foreach ($x in $nums) { if ([Math]::Abs($x - $v) -lt 1e-9) { $hit = $true; break } }
    if (-not $hit -and $v -eq 0 -and $ZERO_WORDS.IsMatch($nq)) { $hit = $true }
    if (-not $hit) { $r.reason = "value $v does not appear as a number in the quote"; return $r }
    $r.ok = $true
    return $r
}

$files = Get-ChildItem $inDir -Filter '*.json' -ErrorAction SilentlyContinue | Sort-Object Name
if ($Only) { $files = $files | Where-Object { $Only -contains $_.BaseName } }
$summary = @()
foreach ($f in $files) {
    $id = $f.BaseName
    $evidence = @(); $rejected = @(); $structural = @()
    try { $j = [System.IO.File]::ReadAllText($f.FullName, $utf8) | ConvertFrom-Json }
    catch { Write-Output "[$id] INVALID_JSON: $($_.Exception.Message)"; $summary += [pscustomobject]@{ bank = $id; pass = 0; fail = 0; status = 'invalid_json' }; continue }

    $manifest = @{}
    $mf = Join-Path $root "raw\$id\manifest.jsonl"
    if (Test-Path $mf) {
        foreach ($line in [System.IO.File]::ReadAllLines($mf, $utf8)) {
            if (-not $line.Trim()) { continue }
            try { $e = $line | ConvertFrom-Json } catch { continue }
            $manifest[([string]$e.text_file).ToLower()] = @{ url = $e.url; sha = $e.sha256_text; fetched_at = $e.fetched_at }
            if ($e.kind -ne 'pdf') { $manifest[([string]$e.raw_file).ToLower()] = @{ url = $e.url; sha = $e.sha256_raw; fetched_at = $e.fetched_at } }
        }
    }
    if ([string]$j.bank_id -ne $id) { $structural += "bank_id '$($j.bank_id)' does not match file name '$id'" }

    $out = [ordered]@{
        bank_id = $id; bank_name = [string]$j.bank_name; fetched_at = [string]$j.fetched_at
        rate_month = $null; plans = @(); danshin = @(); full_prepay_fee_yen = $null
    }

    $r = Test-Evidence $j.rate_month $manifest 'month'
    if ($r.ok) { $out.rate_month = '2026-12'; $evidence += [ordered]@{ path = 'rate_month'; value = '2026-12'; url = $r.url; file = $r.file; quote = $r.quote } }
    elseif ($r.reason -ne 'null') { $rejected += [ordered]@{ path = 'rate_month'; value = $r.value; reason = $r.reason } }

    $r = Test-Evidence $j.full_prepay_fee_yen $manifest 'num'
    if ($r.ok) { $out.full_prepay_fee_yen = $r.value; $evidence += [ordered]@{ path = 'full_prepay_fee_yen'; value = $r.value; url = $r.url; file = $r.file; quote = $r.quote } }
    elseif ($r.reason -ne 'null') { $rejected += [ordered]@{ path = 'full_prepay_fee_yen'; value = $r.value; reason = $r.reason } }

    $i = 0
    foreach ($p in @($j.plans)) {
        if ($null -eq $p) { continue }
        $po = [ordered]@{ plan_label = [string]$p.plan_label; rate_type = [string]$p.rate_type; cost_type = [string]$p.cost_type }
        if ($RATE_TYPES -notcontains $po.rate_type) { $structural += "plans[$i].rate_type '$($po.rate_type)' not in: $($RATE_TYPES -join ', ')" }
        if ($COST_TYPES -notcontains $po.cost_type) { $structural += "plans[$i].cost_type '$($po.cost_type)' not in: $($COST_TYPES -join ', ')" }
        foreach ($fld in $PLAN_FIELDS) {
            $path = "plans[$i].$fld"
            $r = Test-Evidence $p.$fld $manifest 'num'
            if ($r.ok) { $po[$fld] = $r.value; $evidence += [ordered]@{ path = $path; value = $r.value; url = $r.url; file = $r.file; quote = $r.quote } }
            else { $po[$fld] = $null; if ($r.reason -ne 'null') { $rejected += [ordered]@{ path = $path; value = $r.value; reason = $r.reason } } }
        }
        $po['note'] = [string]$p.note
        $out.plans += $po
        $i++
    }
    $i = 0
    foreach ($d in @($j.danshin)) {
        if ($null -eq $d) { continue }
        $path = "danshin[$i].addon_pct"
        $do = [ordered]@{ name = [string]$d.name; addon_pct = $null }
        $r = Test-Evidence $d.addon_pct $manifest 'num'
        if ($r.ok) { $do.addon_pct = $r.value; $evidence += [ordered]@{ path = $path; value = $r.value; url = $r.url; file = $r.file; quote = $r.quote } }
        elseif ($r.reason -ne 'null') { $rejected += [ordered]@{ path = $path; value = $r.value; reason = $r.reason } }
        $out.danshin += $do
        $i++
    }
    $out['evidence'] = $evidence
    $out['rejected'] = $rejected
    $out['structural_errors'] = $structural
    $out['todo'] = @($j.todo | Where-Object { $_ } | ForEach-Object { [string]$_ })
    [System.IO.File]::WriteAllText((Join-Path $outDir "$id.json"), (ConvertTo-Json -InputObject $out -Depth 8), $utf8)

    $nRate = @($out.plans | Where-Object { $null -ne $_.rate_pct }).Count
    Write-Output "[$id] PASS=$($evidence.Count) FAIL=$($rejected.Count) STRUCT=$($structural.Count) plans_with_verified_rate=$nRate rate_month=$($out.rate_month)"
    foreach ($e in $evidence) { Write-Output "  PASS $($e.path) = $($e.value)" }
    foreach ($x in $rejected) { Write-Output "  FAIL $($x.path) = $($x.value) :: $($x.reason)" }
    foreach ($s in $structural) { Write-Output "  STRUCT $s" }
    $summary += [pscustomobject]@{ bank = $id; pass = $evidence.Count; fail = $rejected.Count; status = $(if ($nRate -gt 0) { 'ok' } else { 'no_verified_rate' }) }
}
if (-not $Only) {
    [System.IO.File]::WriteAllText((Join-Path $root 'data\verification_summary.json'), (ConvertTo-Json -InputObject @($summary) -Depth 4), $utf8)
    $okCount = @($summary | Where-Object { $_.status -eq 'ok' }).Count
    Write-Output "SUMMARY banks=$($summary.Count) with_verified_rate=$okCount"
}
exit 0
