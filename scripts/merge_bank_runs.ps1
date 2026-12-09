# merge_bank_runs.ps1 -- union two extraction runs of the same bank BEFORE the provenance gate.
#
# Different Muse runs sometimes pick up different plan variants of the same bank (all quoted from
# primary sources). This script appends to data/banks/<id>.json every plan / danshin entry of the
# previous run (-PrevDir) that the current run does not have. It only moves claims around; nothing
# is accepted here -- run verify_bank_data.ps1 afterwards, which re-checks every quote against the
# files that are on disk now.
#
# Plans are compared by (rate_type, cost_type, and the five numeric values).
param(
    [string]$PrevDir = 'data/_prev_banks'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
function Abs([string]$rel) { return (Join-Path $root ($rel.Replace('/', '\'))) }
function Val($ev) { if ($null -eq $ev -or $null -eq $ev.value) { return 'null' } else { return ([string]([double]$ev.value)) } }
function PlanKey($p) {
    return (@([string]$p.rate_type, [string]$p.cost_type, (Val $p.rate_pct), (Val $p.upfront_fee_pct), (Val $p.upfront_fee_yen),
            (Val $p.guarantee_upfront_yen_per_million_35y), (Val $p.guarantee_rate_addon_pct)) -join '|')
}

$prevFiles = Get-ChildItem (Abs $PrevDir) -Filter '*.json' -ErrorAction SilentlyContinue | Sort-Object Name
foreach ($f in $prevFiles) {
    $id = $f.BaseName
    $curPath = Abs "data/banks/$id.json"
    if (-not (Test-Path $curPath)) { Copy-Item $f.FullName $curPath; Write-Output "[$id] current run missing -> restored previous run"; continue }
    try {
        $cur = [System.IO.File]::ReadAllText($curPath, $utf8) | ConvertFrom-Json
        $old = [System.IO.File]::ReadAllText($f.FullName, $utf8) | ConvertFrom-Json
    } catch { Write-Output "[$id] skipped (invalid json)"; continue }

    $plans = @($cur.plans | Where-Object { $null -ne $_ })
    $keys = @{}
    foreach ($p in $plans) { $keys[(PlanKey $p)] = $true }
    $addedPlans = 0
    foreach ($p in @($old.plans | Where-Object { $null -ne $_ })) {
        $k = PlanKey $p
        if ($keys.ContainsKey($k)) { continue }
        if ($null -eq $p.rate_pct -or $null -eq $p.rate_pct.value) { continue }
        $keys[$k] = $true; $plans += $p; $addedPlans++
    }
    $dans = @($cur.danshin | Where-Object { $null -ne $_ })
    $names = @{}
    foreach ($d in $dans) { $names[[string]$d.name] = $true }
    $addedDan = 0
    foreach ($d in @($old.danshin | Where-Object { $null -ne $_ })) {
        if ($names.ContainsKey([string]$d.name)) { continue }
        $names[[string]$d.name] = $true; $dans += $d; $addedDan++
    }
    if ($null -eq $cur.full_prepay_fee_yen -and $null -ne $old.full_prepay_fee_yen) {
        $cur.full_prepay_fee_yen = $old.full_prepay_fee_yen
    }
    if ($null -eq $cur.rate_month -and $null -ne $old.rate_month) { $cur.rate_month = $old.rate_month }
    $cur.plans = $plans
    $cur.danshin = $dans
    [System.IO.File]::WriteAllText($curPath, (ConvertTo-Json -InputObject $cur -Depth 8), $utf8)
    Write-Output "[$id] plans +$addedPlans (total $($plans.Count)), danshin +$addedDan"
}
exit 0
