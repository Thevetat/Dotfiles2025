$ErrorActionPreference = "Stop"

$configHome = $env:KOMOREBI_CONFIG_HOME
if ([string]::IsNullOrWhiteSpace($configHome)) {
    $configHome = Join-Path $env:USERPROFILE ".config\komorebi"
}

$configPath = Join-Path $configHome "komorebi.json"
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Komorebi configuration not found: $configPath"
}

# Keep a snapshot from immediately before the reset so the offending window can
# be identified later. Snapshot failures must not prevent the repair.
try {
    $visibleWindowsJson = & komorebic.exe visible-windows
    if ($LASTEXITCODE -ne 0) {
        throw "Could not query visible windows"
    }

    $stateJson = & komorebic.exe state
    if ($LASTEXITCODE -ne 0) {
        throw "Could not query Komorebi state"
    }

    $diagnosticDirectory = Join-Path $env:LOCALAPPDATA "komorebi\ghost-repairs"
    New-Item -ItemType Directory -Path $diagnosticDirectory -Force | Out-Null

    $snapshot = [ordered]@{
        captured_at = (Get-Date).ToString("o")
        visible_windows = ($visibleWindowsJson | ConvertFrom-Json)
        state = ($stateJson | ConvertFrom-Json)
    }

    $snapshotPath = Join-Path $diagnosticDirectory ("ghost-repair-{0}.json" -f (Get-Date -Format "yyyyMMdd-HHmmss"))
    $snapshot | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $snapshotPath -Encoding UTF8

    Get-ChildItem -LiteralPath $diagnosticDirectory -Filter "ghost-repair-*.json" |
        Sort-Object LastWriteTime -Descending |
        Select-Object -Skip 10 |
        Remove-Item -Force
} catch {
    # The window manager may be unhealthy enough that state queries fail.
}

# A normal restart can reload the stale dumped state. --clean-state forces
# Komorebi to discover the windows that actually exist now.
& komorebic.exe stop
if ($LASTEXITCODE -ne 0) {
    throw "Could not stop Komorebi"
}

$deadline = (Get-Date).AddSeconds(5)
while ((Get-Process komorebi -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 100
}
if (Get-Process komorebi -ErrorAction SilentlyContinue) {
    throw "Komorebi did not stop within five seconds"
}

& komorebic.exe start --clean-state --config $configPath
if ($LASTEXITCODE -ne 0) {
    throw "Could not start Komorebi"
}

$ready = $false
for ($attempt = 0; $attempt -lt 50; $attempt++) {
    Start-Sleep -Milliseconds 100
    & komorebic.exe query version *> $null
    if ($LASTEXITCODE -eq 0) {
        $ready = $true
        break
    }
}
if (-not $ready) {
    throw "Komorebi did not become ready within five seconds"
}

& komorebic.exe retile
if ($LASTEXITCODE -ne 0) {
    throw "Komorebi restarted but could not retile"
}
