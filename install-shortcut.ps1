# Install desktop shortcut untuk 9Router Desktop.
# Run sekali sahaja:  powershell -ExecutionPolicy Bypass -File install-shortcut.ps1
# Cipta "9Router.lnk" di Desktop -> klik = run launcher (tray mode).

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$vbs       = Join-Path $scriptDir "9router-desktop.vbs"
$ico       = Join-Path $scriptDir "9router.ico"

if (-not (Test-Path $vbs)) { Write-Error "9router-desktop.vbs tak jumpa dalam $scriptDir"; exit 1 }

$desktop = [Environment]::GetFolderPath("Desktop")
$lnkPath = Join-Path $desktop "9Router.lnk"

$ws  = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($lnkPath)
$lnk.TargetPath       = "wscript.exe"
$lnk.Arguments        = '"' + $vbs + '"'
$lnk.WorkingDirectory = $scriptDir
$lnk.Description      = "9Router - AI router & token saver (tray)"
if (Test-Path $ico) { $lnk.IconLocation = "$ico,0" }
$lnk.Save()

Write-Host "OK - shortcut dicipta: $lnkPath"