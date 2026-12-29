# ============================================================
# InstalacjaApek.ps1
# Automatyczna, cicha instalacja pakietow oprogramowania przez WinGet.
# ============================================================

[CmdletBinding()]
param()

$enginePath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
if (Test-Path $enginePath) {
    Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
    Import-Module $enginePath -DisableNameChecking -Force
}

Write-Host ""
Write-Host "==============================" -ForegroundColor Cyan
Write-Host "   Instalator Aplikacji WinGet" -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""

if (Get-Command Test-IsAdmin -ErrorAction SilentlyContinue) {
    if (-not (Test-IsAdmin)) {
        Write-Host "UWAGA: Konsola nie dziala w trybie administratora." -ForegroundColor Yellow
        Write-Host "Część instalatorów systemowych może wymagać podniesienia uprawnień (UAC)." -ForegroundColor Yellow
        Write-Host ""
    }
}

$AppIDs = @(
    "CodecGuide.K-LiteCodecPack.Full",
    "Bambulab.Bambustudio",
    "PeterPawlowski.foobar2000",
    "Brave.Brave",
    "Google.GoogleDrive",
    "Discord.Discord",
    "7zip.7zip",
    "Spotify.Spotify",
    "Logitech.OptionsPlus",
    "Logitech.GHUB",
    "Valve.Steam"
)

if (Get-Command Install-WinGetApps -ErrorAction SilentlyContinue) {
    Install-WinGetApps -AppIDs $AppIDs
} else {
    Write-Host "Aktualizuję repozytorium WinGet..." -ForegroundColor Yellow
    winget source update | Out-Null

    foreach ($ID in $AppIDs) {
        Write-Host "`nInstalowanie/Aktualizowanie: $ID..." -ForegroundColor Cyan
        $Params = @("install", "--id", $ID, "--exact", "--silent", "--accept-package-agreements", "--accept-source-agreements", "--disable-interactivity")
        $p = Start-Process -FilePath "winget.exe" -ArgumentList $Params -Wait -NoNewWindow -PassThru

        if ($p.ExitCode -eq 0 -or $p.ExitCode -eq -2131411130) {
            Write-Host "Sukces: $ID jest zainstalowane/zaktualizowane." -ForegroundColor Green
        } else {
            Write-Host "BŁĄD: Instalacja $ID nie powiodła się (Kod: $($p.ExitCode))." -ForegroundColor Red
        }
    }
}

Write-Host ""
Write-Host "==============================" -ForegroundColor Green
Write-Host "   Instalacja zakonczona!     " -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green
Write-Host ""
