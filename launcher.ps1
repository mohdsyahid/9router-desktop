# 9Router Desktop Launcher (Windows)
#
# Klik icon desktop -> launcher ni:
#   1. Semak update (npm registry). Kalau ada versi baru:
#      tutup 9router yang sedang jalan, lepas tu `npm install -g 9router`
#   2. Kalau 9router belum jalan -> start dalam system tray (`9router --tray`)
#   3. Kalau dah jalan -> buka dashboard (http://localhost:20128/dashboard)
#
# Tiada terminal nak ditaip. Double-click je.

$ErrorActionPreference = "SilentlyContinue"
Add-Type -AssemblyName System.Windows.Forms

$PkgName  = "9router"
$Port     = 20128
$CacheDir = Join-Path $env:LOCALAPPDATA "9router-launcher"
$CacheAge = (New-TimeSpan -Hours 6)

function Get-NpmGlobalRoot {
    $root = npm root -g 2>$null
    if ($root) { return $root.Trim() }
    return $null
}

function Get-InstalledVersion {
    $root = Get-NpmGlobalRoot
    if (-not $root) { return $null }
    $pkg = Join-Path $root "$PkgName\package.json"
    if (-not (Test-Path $pkg)) { return $null }
    try { return (Get-Content $pkg -Raw | ConvertFrom-Json).version } catch { return $null }
}

function Get-LatestVersion {
    try {
        $v = npm view "$PkgName" version 2>$null
        if ($v) { return ([string]$v).Trim() }
        return $null
    } catch { return $null }
}

function Test-VersionNewer([string]$a, [string]$b) {
    # true kalau $a > $b
    try { return ([version]$a -gt [version]$b) }
    catch { return ($a -ne $b) }
}

function Test-UpdateCheckDue {
    if (-not (Test-Path $CacheDir)) { return $true }
    $stamp = Join-Path $CacheDir "last-check.txt"
    if (-not (Test-Path $stamp)) { return $true }
    try {
        $last = Get-Item $stamp
        return ((Get-Date) - $last.LastWriteTime) -gt $CacheAge
    } catch { return $true }
}

function Set-UpdateCheckDone {
    New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null
    Set-Content -Path (Join-Path $CacheDir "last-check.txt") -Value (Get-Date -Format o)
}

function Test-9RouterRunning {
    $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    return [bool]$conn
}

function Stop-9Router {
    # Tutup dulu sebelum update - Windows kunci fail node_modules kalau process masih jalan.
    $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if (-not $conn) { return }
    $conn | Select-Object -Unique OwningProcess | ForEach-Object {
        try { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue } catch {}
    }
    Start-Sleep -Seconds 2
}

function Start-9Router {
    $root = Get-NpmGlobalRoot
    if (-not $root) {
        [System.Windows.Forms.MessageBox]::Show(
            "npm global root tak jumpa. Install Node.js dulu.", "9Router") | Out-Null
        return
    }
    $cli = Join-Path $root "$PkgName\cli.js"
    if (-not (Test-Path $cli)) {
        [System.Windows.Forms.MessageBox]::Show(
            "9router belum terpasang. Launcher akan cuba install automatik - kalau gagal, run: npm install -g 9router", "9Router") | Out-Null
        return
    }
    $node = (Get-Command node -ErrorAction SilentlyContinue).Source
    if (-not $node) { return }
    Start-Process -FilePath $node `
        -ArgumentList @("`"$cli`"", "--tray", "--skip-update") `
        -WindowStyle Hidden
}

function Open-Dashboard {
    Start-Process "http://localhost:$Port/dashboard"
}

# -- main --------------------------------------------------
$installed = Get-InstalledVersion

if (-not $installed) {
    # First run: install terus.
    npm install -g "$PkgName@latest" | Out-Null
}
elseif (Test-UpdateCheckDue) {
    $latest = Get-LatestVersion
    if ($latest -and (Test-VersionNewer $latest $installed)) {
        Stop-9Router
        npm install -g "$PkgName@latest" | Out-Null
    }
    Set-UpdateCheckDone
}

if (Test-9RouterRunning) {
    Open-Dashboard
} else {
    Start-9Router
}
