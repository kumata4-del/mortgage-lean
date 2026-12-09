# fetch_source.ps1 -- evidence-preserving downloader for primary sources.
#
# The ONLY sanctioned way for a worker (Muse) to obtain evidence. It downloads a URL,
# stores the raw bytes, derives a UTF-8 text file, and appends a manifest line with
# URL / timestamp / HTTP status / sha256. verify_bank_data.ps1 only accepts quotes that
# live in files listed in this manifest with an unchanged hash.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/fetch_source.ps1 `
#       -BankId mufg -Url https://example.co.jp/kinri.html -Name kinri [-Render]
#
# -Render : dump the DOM with headless Chrome/Edge (for pages whose rates are filled in by JavaScript).
# Output is ASCII only (KEY=VALUE lines). Read the saved .txt file to see the content.
param(
    [Parameter(Mandatory = $true)][string]$BankId,
    [Parameter(Mandatory = $true)][string]$Url,
    [Parameter(Mandatory = $true)][string]$Name,
    [switch]$Render
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false

if ($BankId -notmatch '^[a-z0-9_]{2,32}$') { Write-Output "ERROR=bad BankId (use ^[a-z0-9_]{2,32}$)"; exit 2 }
if ($Name -notmatch '^[A-Za-z0-9_-]{1,48}$') { Write-Output "ERROR=bad Name (use ^[A-Za-z0-9_-]{1,48}$)"; exit 2 }
if ($Url -notmatch '^https?://') { Write-Output "ERROR=bad Url (must start with http:// or https://)"; exit 2 }

$rawDir = Join-Path $root "raw\$BankId"
$pdfDir = Join-Path $root "pdfs\$BankId"
New-Item -ItemType Directory -Force $rawDir | Out-Null
$ua = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
$tmp = Join-Path $rawDir ('_tmp_' + [guid]::NewGuid().ToString('N'))

function Get-Sha256([string]$path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $fs = [System.IO.File]::OpenRead($path)
        try { return ([BitConverter]::ToString($sha.ComputeHash($fs)) -replace '-', '').ToLower() }
        finally { $fs.Dispose() }
    } finally { $sha.Dispose() }
}

# stale temp files from killed runs
Get-ChildItem $rawDir -Filter '_tmp_*' -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddMinutes(-10) } | Remove-Item -Force -ErrorAction SilentlyContinue

function Invoke-Extractor([string]$exe, [string]$argLine, [int]$timeoutMs) {
    $errFile = Join-Path $rawDir ('_tmp_' + [guid]::NewGuid().ToString('N') + '.stderr')
    $outFile = Join-Path $rawDir ('_tmp_' + [guid]::NewGuid().ToString('N') + '.stdout')
    try {
        $px = Start-Process -FilePath $exe -ArgumentList $argLine -NoNewWindow -PassThru `
            -RedirectStandardError $errFile -RedirectStandardOutput $outFile
        if (-not $px.WaitForExit($timeoutMs)) { & taskkill.exe /T /F /PID $px.Id 2>$null | Out-Null }
    } catch { }
    Remove-Item $errFile, $outFile -Force -ErrorAction SilentlyContinue
}
# Score = number of kana / kanji characters plus digits. A mis-decoded extraction (missing CMap)
# produces plenty of bytes but almost no Japanese characters, so it loses.
$jpClass = ('[{0}-{1}{2}-{3}0-9]' -f [char]0x3040, [char]0x30FF, [char]0x4E00, [char]0x9FFF)
function Get-TextScore([string]$path) {
    if (-not (Test-Path $path)) { return 0 }
    return [regex]::Matches([System.IO.File]::ReadAllText($path, $utf8), $jpClass).Count
}

$httpCode = ''; $ctype = ''; $effective = $Url
if ($Render) {
    $browser = @(
        'C:\Program Files\Google\Chrome\Application\chrome.exe',
        'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
        'C:\Program Files\Microsoft\Edge\Application\msedge.exe'
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $browser) { Write-Output 'ERROR=no headless browser found'; exit 3 }
    $profileDir = Join-Path $env:TEMP ('hl_' + [guid]::NewGuid().ToString('N'))
    $bargs = @(
        '--headless=new', '--disable-gpu', '--no-first-run', '--disable-extensions', '--mute-audio',
        "--user-data-dir=`"$profileDir`"", "--user-agent=`"$ua`"", '--lang=ja-JP',
        '--virtual-time-budget=15000', '--dump-dom', "`"$Url`""
    )
    $p = Start-Process -FilePath $browser -ArgumentList $bargs -RedirectStandardOutput $tmp `
        -RedirectStandardError "$tmp.err" -NoNewWindow -PassThru
    if (-not $p.WaitForExit(120000)) {
        & taskkill.exe /T /F /PID $p.Id 2>$null | Out-Null
        Remove-Item "$tmp", "$tmp.err" -Force -ErrorAction SilentlyContinue
        Write-Output 'ERROR=render timeout'; exit 4
    }
    Remove-Item "$tmp.err" -Force -ErrorAction SilentlyContinue
    Remove-Item $profileDir -Recurse -Force -ErrorAction SilentlyContinue
    $httpCode = 'rendered'; $ctype = 'text/html; charset=utf-8'
}
else {
    $meta = & curl.exe -sS -L --compressed --max-time 90 --retry 1 -A $ua -H 'Accept-Language: ja,en;q=0.8' `
        -o $tmp -w '%{http_code}|%{content_type}|%{url_effective}' $Url 2>$null
    $parts = ("$meta").Split('|')
    $httpCode = $parts[0]
    if ($parts.Length -gt 1) { $ctype = $parts[1] }
    if ($parts.Length -gt 2) { $effective = $parts[2] }
}

if (-not (Test-Path $tmp) -or (Get-Item $tmp).Length -eq 0) {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    Write-Output "ERROR=empty response (http=$httpCode)"; exit 5
}
if ($httpCode -ne 'rendered' -and $httpCode -notmatch '^2') {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    Write-Output "ERROR=http status $httpCode for $Url"; exit 6
}

$bytes = [System.IO.File]::ReadAllBytes($tmp)
$magic = [System.Text.Encoding]::ASCII.GetString($bytes, 0, [Math]::Min($bytes.Length, 5))
$kind = 'html'; $rawFile = $null; $textFile = Join-Path $rawDir "$Name.txt"; $text = ''

if ($magic -eq '%PDF-') {
    $kind = 'pdf'
    New-Item -ItemType Directory -Force $pdfDir | Out-Null
    $rawFile = Join-Path $pdfDir "$Name.pdf"
    Move-Item $tmp $rawFile -Force
    $pdftotext = @('C:\Program Files\Git\ucrt64\bin\pdftotext.exe', 'C:\Program Files\Git\mingw64\bin\pdftotext.exe') |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    # Text extraction runs in child processes with stderr sent to a file and a hard timeout.
    # (Piping a chatty native stderr through PowerShell 5.1 can deadlock: poppler prints a
    #  "Syntax Error: ... CMap" line per text run for some Japanese PDFs.)
    $candA = "$textFile.a.tmp"; $candB = "$textFile.b.tmp"
    Remove-Item $candA, $candB, $textFile -Force -ErrorAction SilentlyContinue
    if ($pdftotext) {
        Invoke-Extractor $pdftotext ('-layout -enc UTF-8 "{0}" "{1}"' -f $rawFile, $candA) 60000
    }
    $pyCode = "import sys,pypdf; r=pypdf.PdfReader(sys.argv[1]); sep=chr(10)+chr(12)+chr(10); open(sys.argv[2],'w',encoding='utf-8').write(sep.join((p.extract_text() or '') for p in r.pages))"
    Invoke-Extractor 'python' ('-I -c "{0}" "{1}" "{2}"' -f $pyCode, $rawFile, $candB) 90000
    # keep whichever extractor recovered more text (poppler without CJK CMaps drops Japanese runs)
    $best = $candA
    if ((Get-TextScore $candB) -gt (Get-TextScore $candA)) { $best = $candB }
    if (Test-Path $best) { Copy-Item $best $textFile -Force } else { [System.IO.File]::WriteAllText($textFile, '', $utf8) }
    Remove-Item $candA, $candB -Force -ErrorAction SilentlyContinue
    if (Test-Path $textFile) { $text = [System.IO.File]::ReadAllText($textFile, $utf8) }
}
else {
    $charset = $null
    if ($ctype -match 'charset=\s*"?([\w-]+)') { $charset = $Matches[1] }
    if (-not $charset) {
        $head = [System.Text.Encoding]::ASCII.GetString($bytes, 0, [Math]::Min($bytes.Length, 4096))
        if ($head -match 'charset\s*=\s*["'']?\s*([\w-]+)') { $charset = $Matches[1] }
    }
    if (-not $charset) { $charset = 'utf-8' }
    if ($charset -match '^(?i)(windows-31j|x-sjis|sjis|ms932|cp932|shift-jis)$') { $charset = 'shift_jis' }
    try { $enc = [System.Text.Encoding]::GetEncoding($charset) } catch { $enc = [System.Text.Encoding]::UTF8 }
    $decoded = $enc.GetString($bytes)

    $ext = 'html'
    $path = ($effective -split '[?#]')[0]
    if ($ctype -match 'json' -or $path -match '\.json$') { $ext = 'json' }
    elseif ($ctype -match 'javascript' -or $path -match '\.js$') { $ext = 'js' }
    elseif ($ctype -match 'csv' -or $path -match '\.csv$') { $ext = 'csv' }
    elseif ($ctype -match 'xml' -and $ctype -notmatch 'html') { $ext = 'xml' }
    elseif ($ctype -match 'text/plain') { $ext = 'dat' }
    $kind = $ext
    $rawFile = Join-Path $rawDir "$Name.$ext"
    Move-Item $tmp $rawFile -Force

    if ($ext -eq 'html') {
        $t = [regex]::Replace($decoded, '(?is)<(script|style|noscript|svg)\b.*?</\1\s*>', ' ')
        $t = [regex]::Replace($t, '(?s)<!--.*?-->', ' ')
        $t = [regex]::Replace($t, '(?i)<(br|/p|/div|/tr|/li|/h[1-6]|/table|/dt|/dd|/dl|/section|/article|/caption)\b[^>]*>', "`n")
        $t = [regex]::Replace($t, '(?i)</t[dh]\s*>', ' | ')
        $t = [regex]::Replace($t, '(?s)<[^>]+>', '')
        $t = [System.Net.WebUtility]::HtmlDecode($t)
        $t = [regex]::Replace($t, '[ \t\u00A0\u3000]+', ' ')
        $t = [regex]::Replace($t, '( *\r?\n *)+', "`n")
        $text = $t.Trim()
    } else {
        $text = $decoded
    }
    [System.IO.File]::WriteAllText($textFile, $text, $utf8)
}

function Rel([string]$p) { return $p.Substring($root.Length + 1).Replace('\', '/') }

$entry = [ordered]@{
    bank_id       = $BankId
    name          = $Name
    url           = $Url
    url_effective = $effective
    http_code     = $httpCode
    content_type  = $ctype
    rendered      = [bool]$Render
    kind          = $kind
    fetched_at    = (Get-Date).ToString('yyyy-MM-ddTHH:mm:sszzz')
    raw_file      = (Rel $rawFile)
    text_file     = (Rel $textFile)
    raw_bytes     = (Get-Item $rawFile).Length
    text_chars    = $text.Length
    sha256_raw    = (Get-Sha256 $rawFile)
    sha256_text   = (Get-Sha256 $textFile)
}
$line = ($entry | ConvertTo-Json -Compress)
[System.IO.File]::AppendAllText((Join-Path $rawDir 'manifest.jsonl'), $line + "`n", $utf8)

Write-Output "OK=1"
Write-Output "HTTP=$httpCode"
Write-Output "KIND=$kind"
Write-Output "RAW_FILE=$(Rel $rawFile)"
Write-Output "TEXT_FILE=$(Rel $textFile)"
Write-Output "RAW_BYTES=$((Get-Item $rawFile).Length)"
Write-Output "TEXT_CHARS=$($text.Length)"
if ($kind -eq 'html' -and -not $Render -and $text.Length -lt 800) {
    Write-Output 'HINT=very little text; the page may be rendered by JavaScript. Retry with -Render, or look for a .json/.js data URL in the raw html.'
}
exit 0
