# ============================================================
#  Convert-ToGIF.ps1
#  Tworzy zoptymalizowane animacje GIF z plikow wideo lub
#  bezposrednio z rejestracji ekranu (z obsluga sesji RDP i konsoli)
#  z wykorzystaniem dwuprzebiegowego filtra palety 256 kolorow.
#
#  Uzycie (z pliku wideo):
#    .\Convert-ToGIF.ps1 -Path "C:\Filmy\klip.mp4"
#    .\Convert-ToGIF.ps1 -Path "C:\Filmy\klip.mp4" -StartTime "00:00:05" -Duration 4 -Fps 20 -Width 480
#
#  Uzycie (nagrywanie pulpitu - pelny ekran):
#    .\Convert-ToGIF.ps1 -RecordScreen -Duration 5 -Delay 3 -Width 640
#
#  Uzycie (nagrywanie wybranego wycinka ekranu):
#    .\Convert-ToGIF.ps1 -RecordScreen -Region "800x600+100+100" -Duration 5
#    .\Convert-ToGIF.ps1 -RecordScreen -CropX 100 -CropY 100 -CropWidth 800 -CropHeight 600
# ============================================================

[CmdletBinding(DefaultParameterSetName = 'File')]
param (
    [Parameter(ParameterSetName = 'File', Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
    [string]$Path,

    [Parameter(ParameterSetName = 'Screen', Mandatory = $true)]
    [switch]$RecordScreen,

    [Parameter(ParameterSetName = 'Screen')]
    [int]$Delay = 3,

    [Parameter(ParameterSetName = 'Screen')]
    [switch]$NoMouse,

    [Parameter(ParameterSetName = 'Screen')]
    [string]$Region,

    [Parameter(ParameterSetName = 'Screen')]
    [int]$CropX = 0,

    [Parameter(ParameterSetName = 'Screen')]
    [int]$CropY = 0,

    [Parameter(ParameterSetName = 'Screen')]
    [int]$CropWidth = 0,

    [Parameter(ParameterSetName = 'Screen')]
    [int]$CropHeight = 0,

    [Parameter(ParameterSetName = 'File')]
    [string]$StartTime = "00:00:00",

    [string]$Duration = "5",

    [ValidateRange(1, 60)]
    [int]$Fps = 15,

    [int]$Width = 640,

    [switch]$NoPalette,

    [switch]$NoLoop,

    [string]$OutputFile
)

$enginePath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
if (Test-Path $enginePath) {
    Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
    Import-Module $enginePath -DisableNameChecking -Force
}

function Write-Info ($msg) { Write-Host "  >> $msg" -ForegroundColor Cyan }
function Write-Ok   ($msg) { Write-Host "  OK $msg" -ForegroundColor Green }
function Write-Warn ($msg) { Write-Host "  !! $msg" -ForegroundColor Yellow }
function Write-Err  ($msg) { Write-Host "  XX $msg" -ForegroundColor Red }

$ffmpeg = Ensure-FFmpeg
if (-not $ffmpeg) {
    Write-Err "FFmpeg nie jest dostepny w systemie."
    exit 1
}

Write-Host ""
Write-Host "==============================" -ForegroundColor Cyan
Write-Host "   Generator animacji GIF     " -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""

$tempMkv = $null
$sourcePath = $null
$targetGif = $null

if ($RecordScreen) {
    if ($Delay -gt 0) {
        Write-Info "Odliczanie do rozpoczecia nagrywania ekranu ($Delay sek.):"
        for ($i = $Delay; $i -gt 0; $i--) {
            Write-Host "  Start za $i sek..." -ForegroundColor Yellow
            Start-Sleep -Seconds 1
        }
    }

    $tempMkv = Join-Path $env:TEMP "screen_rec_$([Guid]::NewGuid().ToString('N')).mkv"
    $recDuration = [int]$Duration
    if ($recDuration -le 0) { $recDuration = 5 }

    if (-not [string]::IsNullOrWhiteSpace($Region)) {
        if ($Region -match '^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*$') {
            $CropX = [int]$Matches[1]
            $CropY = [int]$Matches[2]
            $CropWidth = [int]$Matches[3]
            $CropHeight = [int]$Matches[4]
        } elseif ($Region -match '^\s*(\d+)\s*x\s*(\d+)\s*\+\s*(\d+)\s*\+\s*(\d+)\s*$') {
            $CropWidth = [int]$Matches[1]
            $CropHeight = [int]$Matches[2]
            $CropX = [int]$Matches[3]
            $CropY = [int]$Matches[4]
        } elseif ($Region -match '^\s*(\d+)\s*x\s*(\d+)\s*$') {
            $CropWidth = [int]$Matches[1]
            $CropHeight = [int]$Matches[2]
            $CropX = 0
            $CropY = 0
        }
    }

    $drawMouse = (-not $NoMouse)
    if ($CropWidth -gt 0 -and $CropHeight -gt 0) {
        Write-Info "Trwa rejestracja wycinka pulpitu (${CropWidth}x${CropHeight} od [$CropX, $CropY], ${recDuration}s, ${Fps} FPS, Kursor: $drawMouse)..."
    } else {
        Write-Info "Trwa rejestracja pelnego pulpitu (${recDuration}s, ${Fps} FPS, Kursor: $drawMouse)..."
    }

    $recSuccess = Start-DesktopScreenRecording -OutputPath $tempMkv `
                                              -X $CropX `
                                              -Y $CropY `
                                              -Width $CropWidth `
                                              -Height $CropHeight `
                                              -Fps $Fps `
                                              -DrawMouse $drawMouse `
                                              -DurationSeconds $recDuration

    if (-not $recSuccess -or -not (Test-Path $tempMkv)) {
        Write-Err "Rejestracja pulpitu nie powiodla sie."
        exit 1
    }

    $sourcePath = $tempMkv
    $StartTime = "00:00:00"

    if ([string]::IsNullOrWhiteSpace($OutputFile)) {
        $desktopDir = [Environment]::GetFolderPath("Desktop")
        $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
        $targetGif = Join-Path $desktopDir "ScreenRecord_$timestamp.gif"
    } else {
        $targetGif = $OutputFile
    }
} else {
    if (-not (Test-Path $Path -PathType Leaf)) {
        Write-Err "Nie znaleziono wskazanego pliku wideo: $Path"
        exit 1
    }
    $file = Get-Item $Path
    $sourcePath = $file.FullName

    if ([string]::IsNullOrWhiteSpace($OutputFile)) {
        $outDir = $file.DirectoryName
        $baseName = $file.BaseName
        $targetGif = Join-Path $outDir "${baseName}_animated.gif"
        $counter = 1
        while (Test-Path $targetGif) {
            $targetGif = Join-Path $outDir "${baseName}_animated_$counter.gif"
            $counter++
        }
    } else {
        $targetGif = $OutputFile
    }
}

$usePalette = (-not $NoPalette)
$loopVal = if (-not $NoLoop) { "0" } else { "-1" }

Write-Info "Zrodlo         : $(if ($RecordScreen) { 'Rejestracja pulpitu' } else { $sourcePath })"
if ($RecordScreen) {
    Write-Info "Obszar ekranu  : $(if ($CropWidth -gt 0 -and $CropHeight -gt 0) { "${CropWidth}x${CropHeight} od [$CropX, $CropY]" } else { "Pelny ekran" })"
}
Write-Info "Plik GIF       : $targetGif"
Write-Info "Czas trwania   : ${Duration}s (start: $StartTime)"
Write-Info "Plynnosc       : $Fps FPS"
Write-Info "Szerokosc      : $(if ($Width -gt 0) { "${Width}px" } else { "Oryginalna" })"
Write-Info "Paleta barw    : $(if ($usePalette) { '256 kolorow (palettegen/paletteuse)' } else { 'Standardowa' })"
Write-Info "Zapetlanie     : $(if (-not $NoLoop) { 'W nieskonczonosc' } else { 'Brak' })"
Write-Host ""

Write-Info "Generowanie zoptymalizowanego pliku GIF..."
$res = Convert-MediaToGif -InputPath $sourcePath `
                          -OutputPath $targetGif `
                          -StartTime $StartTime `
                          -Duration $Duration `
                          -Fps $Fps `
                          -Width $Width `
                          -UsePalette $usePalette `
                          -LoopVal $loopVal

if ($tempMkv -and (Test-Path $tempMkv)) {
    Remove-Item $tempMkv -Force
}

if ($res) {
    Write-Host ""
    Write-Host "==============================" -ForegroundColor Green
    Write-Host "   Operacja zakonczona!       " -ForegroundColor Green
    Write-Host "==============================" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "Blad podczas generowania pliku GIF." -ForegroundColor Red
    exit 1
}
