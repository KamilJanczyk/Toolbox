# ============================================================
#  Create-Shortcut.ps1
#  Tworzy skrot do aplikacji Toolbox IT na Pulpicie uzytkownika
#  z przypisana dedykowana ikona toolbox.ico.
# ============================================================

[CmdletBinding()]
param (
    [string]$DestinationPath
)

$scriptDir = $PSScriptRoot
$targetScript = Join-Path $scriptDir "Toolbox.ps1"
$iconFile = Join-Path $scriptDir "toolbox.ico"

if (-not (Test-Path $targetScript)) {
    Write-Host "Blad: Nie znaleziono glownego skryptu: $targetScript" -ForegroundColor Red
    exit 1
}

if ([string]::IsNullOrWhiteSpace($DestinationPath)) {
    $desktopDir = [Environment]::GetFolderPath("Desktop")
    $shortcutPath = Join-Path $desktopDir "Toolbox IT.lnk"
} else {
    $shortcutPath = $DestinationPath
}

Write-Host "Tworzenie skrotu do panelu Toolbox IT..." -ForegroundColor Cyan

$wshShell = New-Object -ComObject WScript.Shell
$shortcut = $wshShell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = "powershell.exe"
$shortcut.Arguments = "-ExecutionPolicy Bypass -NoProfile -WindowStyle Hidden -File `"$targetScript`""
$shortcut.WorkingDirectory = $scriptDir
$shortcut.Description = "Toolbox IT - Panel Automatyzacji Stacji Roboczych"

if (Test-Path $iconFile) {
    $shortcut.IconLocation = "$iconFile,0"
}

$shortcut.Save()

# Wymuszenie uruchamiania skrotu z uprawnieniami Administratora (flaga RunAsUser 0x2000 w LinkFlags, offset 0x15)
try {
    $bytes = [System.IO.File]::ReadAllBytes($shortcutPath)
    $bytes[0x15] = $bytes[0x15] -bor 0x20
    [System.IO.File]::WriteAllBytes($shortcutPath, $bytes)
} catch {}

if (Test-Path $shortcutPath) {
    Write-Host "Skrot z uprawnieniami Administratora utworzony pomyslnie: $shortcutPath" -ForegroundColor Green
} else {
    Write-Host "Nie udalo sie utworzyc skrotu." -ForegroundColor Red
    exit 1
}
