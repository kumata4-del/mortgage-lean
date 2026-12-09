# run_bank_batch.ps1 -- parallel batch runner for Muse Ember workers (opencode run).
#
# For every task in -TaskFile it renders -PromptTemplate ({{ID}}, {{NAME}}, {{HINT}}, ... {{TODAY}})
# into logs/prompts/<id>.md and starts
#     opencode run -m <Model> "Read the file logs/prompts/<id>.md ..."
# keeping at most -Parallel workers alive. A task succeeds when its expected output file
# (-ExpectPattern, "{id}" substituted) exists and, if it is .json, parses. Failed / timed-out
# tasks are retried up to -Retries times. Afterwards the provenance gate and sources.md
# builder are run (skip with -NoVerify).
#
# Examples:
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run_bank_batch.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run_bank_batch.ps1 -Only mufg,smbc -Force
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run_bank_batch.ps1 `
#       -TaskFile scripts/tasks_sim.json -PromptTemplate prompts/simulate.md -ExpectPattern output/{id}.done -NoVerify
param(
    [string]$TaskFile = 'scripts/banks.json',
    [string]$PromptTemplate = 'prompts/collect_bank.md',
    [string]$ExpectPattern = 'data/banks/{id}.json',
    [string]$Model = 'opencode-go/muse-ember-1.1-free',
    [int]$Parallel = 5,
    [int]$TimeoutSec = 900,
    [int]$Retries = 1,
    [string[]]$Only,
    [switch]$Force,
    [switch]$NoVerify
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
function Abs([string]$rel) { return (Join-Path $root ($rel.Replace('/', '\'))) }

$logDir = Abs 'logs'
$promptDir = Abs 'logs/prompts'
New-Item -ItemType Directory -Force $logDir, $promptDir | Out-Null
foreach ($d in @('data/banks', 'data/verified', 'raw', 'pdfs', 'output')) { New-Item -ItemType Directory -Force (Abs $d) | Out-Null }

$opencode = (Get-Command opencode.cmd -ErrorAction SilentlyContinue).Source
if (-not $opencode) { $opencode = (Get-Command opencode -ErrorAction Stop).Source }

# PS 5.1: ConvertFrom-Json emits a JSON array as ONE pipeline object, so enumerate it explicitly.
$parsed = [System.IO.File]::ReadAllText((Abs $TaskFile), $utf8) | ConvertFrom-Json
$tasks = @($parsed | ForEach-Object { $_ })
if ($Only) {
    $Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $tasks = @($tasks | Where-Object { $Only -contains $_.id })
}
$template = [System.IO.File]::ReadAllText((Abs $PromptTemplate), $utf8)
$today = (Get-Date).ToString('yyyy-MM-dd')

function Get-Expect($task) { return (Abs ($ExpectPattern.Replace('{id}', [string]$task.id))) }
function Test-Done($task) {
    $p = Get-Expect $task
    if (-not (Test-Path $p)) { return $false }
    if ($p -like '*.json') {
        try { [System.IO.File]::ReadAllText($p, $utf8) | ConvertFrom-Json | Out-Null } catch { return $false }
    }
    return $true
}

$state = @{}
$queue = New-Object System.Collections.Queue
foreach ($t in $tasks) {
    $id = [string]$t.id
    if ($id -notmatch '^[a-z0-9_]{2,32}$') { throw "bad task id: $id" }
    if (-not $Force -and (Test-Done $t)) {
        $state[$id] = [ordered]@{ id = $id; status = 'skipped_existing'; attempts = 0; seconds = 0 }
        continue
    }
    $state[$id] = [ordered]@{ id = $id; status = 'queued'; attempts = 0; seconds = 0 }
    $queue.Enqueue($t)
}
Write-Output ("[batch] model={0} tasks={1} queued={2} parallel={3} timeout={4}s retries={5}" -f $Model, $tasks.Count, $queue.Count, $Parallel, $TimeoutSec, $Retries)

function Start-Worker($task) {
    $id = [string]$task.id
    $prompt = $template.Replace('{{TODAY}}', $today)
    foreach ($prop in $task.PSObject.Properties) {
        $prompt = $prompt.Replace('{{' + $prop.Name.ToUpper() + '}}', [string]$prop.Value)
    }
    [System.IO.File]::WriteAllText((Join-Path $promptDir "$id.md"), $prompt, $utf8)
    $state[$id].attempts++
    $n = $state[$id].attempts
    if ($Force -and $n -eq 1) { Remove-Item (Get-Expect $task) -Force -ErrorAction SilentlyContinue }
    $msg = "Read the file logs/prompts/$id.md and carry out the task described there exactly. Work in the current directory. Do not ask questions; finish the task on your own."
    $argLine = "run --pure -m $Model --title batch-$id `"$msg`""
    $p = Start-Process -FilePath $opencode -ArgumentList $argLine -WorkingDirectory $root -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $logDir "$id.attempt$n.out.log") `
        -RedirectStandardError (Join-Path $logDir "$id.attempt$n.err.log")
    $state[$id].status = 'running'
    return [pscustomobject]@{ task = $task; id = $id; proc = $p; started = (Get-Date) }
}

function Save-Status {
    $list = @($state.Values | Sort-Object { $_.id })
    [System.IO.File]::WriteAllText((Join-Path $logDir 'batch_status.json'), (ConvertTo-Json -InputObject $list -Depth 4), $utf8)
}

$running = @()
$t0 = Get-Date
while ($queue.Count -gt 0 -or $running.Count -gt 0) {
    while ($running.Count -lt $Parallel -and $queue.Count -gt 0) {
        $w = Start-Worker ($queue.Dequeue())
        $running += $w
        Write-Output ("[{0:HH:mm:ss}] start  {1} (attempt {2})" -f (Get-Date), $w.id, $state[$w.id].attempts)
        Start-Sleep -Milliseconds 1500
    }
    Start-Sleep -Seconds 3
    $still = @()
    foreach ($w in $running) {
        $elapsed = [int]((Get-Date) - $w.started).TotalSeconds
        $timedOut = $false
        if (-not $w.proc.HasExited) {
            if ($elapsed -lt $TimeoutSec) { $still += $w; continue }
            $timedOut = $true
            & taskkill.exe /T /F /PID $w.proc.Id 2>$null | Out-Null
            Start-Sleep -Seconds 1
        }
        $state[$w.id].seconds += $elapsed
        if (Test-Done $w.task) {
            $state[$w.id].status = $(if ($timedOut) { 'done_after_timeout' } else { 'done' })
            Write-Output ("[{0:HH:mm:ss}] done   {1} ({2}s{3})" -f (Get-Date), $w.id, $elapsed, $(if ($timedOut) { ', timeout' } else { '' }))
        }
        elseif ($state[$w.id].attempts -le $Retries) {
            Write-Output ("[{0:HH:mm:ss}] retry  {1} ({2}s, no valid output{3})" -f (Get-Date), $w.id, $elapsed, $(if ($timedOut) { ', timeout' } else { '' }))
            if ($elapsed -lt 30) { Start-Sleep -Seconds 20 }   # fast failure: probably rate limiting
            $state[$w.id].status = 'queued'
            $queue.Enqueue($w.task)
        }
        else {
            $state[$w.id].status = $(if ($timedOut) { 'failed_timeout' } else { 'failed_no_output' })
            Write-Output ("[{0:HH:mm:ss}] FAILED {1} ({2}s)" -f (Get-Date), $w.id, $elapsed)
        }
        Save-Status
    }
    $running = $still
}
Save-Status
$done = @($state.Values | Where-Object { $_.status -like 'done*' -or $_.status -eq 'skipped_existing' }).Count
Write-Output ("[batch] finished in {0:n0}s: ok={1} / {2}" -f ((Get-Date) - $t0).TotalSeconds, $done, $tasks.Count)

if (-not $NoVerify) {
    Write-Output '[batch] running provenance gate (verify_bank_data.ps1)'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'verify_bank_data.ps1') | Select-Object -Last 1
    $builder = Join-Path $PSScriptRoot 'build_sources_md.ps1'
    if (Test-Path $builder) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $builder | Select-Object -Last 1
    }
}
exit 0
