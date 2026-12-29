# ============================================================
#  Convert-ToMKV.ps1
#  Konwertuje pliki wideo do formatu MKV z akceleracja GPU (NVENC/QSV/AMF/CPU)
#  oraz bezpieczna weryfikacja danych przed usunieciem pliku zrodlowego.
#
#  Uzycie:
#    .\Convert-ToMKV.ps1 -Path "C:\Filmy\film.mp4"
#    .\Convert-ToMKV.ps1 -Path "C:\Filmy\" -Recurse
#    .\Convert-ToMKV.ps1 -Path "C:\Filmy\" -DeleteOriginal
#    .\Convert-ToMKV.ps1 -Path "C:\Filmy\film.mp4" -Encoder NVENC -Codec H.265
# ============================================================

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
    [string]$Path,

    [ValidateSet("Auto", "NVENC", "QuickSync", "AMF", "CPU")]
    [string]$Encoder = "Auto",

    [ValidateSet("H.264", "H.265", "copy")]
    [string]$Codec = "copy",

    [switch]$Recurse,

    [switch]$DeleteOriginal
)

$Path = $Path.Trim().Trim('"', "'")

$enginePath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
if (Test-Path $enginePath) {
    Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
    Import-Module $enginePath -DisableNameChecking -Force
}

function Write-Info ($msg) { Write-Host "  >> $msg" -ForegroundColor Cyan }
function Write-Ok   ($msg) { Write-Host "  OK $msg" -ForegroundColor Green }
function Write-Warn ($msg) { Write-Host "  !! $msg" -ForegroundColor Yellow }
function Write-Err  ($msg) { Write-Host "  XX $msg" -ForegroundColor Red }

$SupportedExtensions = @(
    '.mp4', '.avi', '.mov', '.wmv', '.flv', '.webm',
    '.ts',  '.m2ts', '.mts', '.mpg', '.mpeg', '.m4v',
    '.3gp', '.ogv',  '.vob', '.divx', '.rmvb', '.rm',
    '.asf', '.f4v',  '.mkv'
)

$ffmpeg = Ensure-FFmpeg
if (-not $ffmpeg) {
    Write-Err "FFmpeg nie jest dostepny w systemie."
    exit 1
}

Write-Host ""
Write-Host "==============================" -ForegroundColor Cyan
Write-Host "   Konwerter wideo do MKV     " -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""

$filesToProcess = @()

if (Test-Path $Path -PathType Leaf) {
    $file = Get-Item $Path
    if ($SupportedExtensions -contains $file.Extension.ToLower()) {
        $filesToProcess += $file
    } else {
        Write-Err "Nieobslugiwany format pliku: $($file.Extension)"
        exit 1
    }
} elseif (Test-Path $Path -PathType Container) {
    Write-Info "Przeszukiwanie katalogu: $Path"
    $filesToProcess = Get-ChildItem -Path $Path -File -Recurse:$Recurse |
                      Where-Object { $SupportedExtensions -contains $_.Extension.ToLower() } |
                      Sort-Object FullName

    if ($filesToProcess.Count -eq 0) {
        Write-Warn "Nie znaleziono zadnych plikow wideo w: $Path"
        exit 0
    }
    Write-Host "  Znaleziono plikow: $($filesToProcess.Count)" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Err "Nie znaleziono podanej sciezki: $Path"
    exit 1
}

$successCount = 0
$totalFiles = $filesToProcess.Count
$fileIndex = 0

foreach ($file in $filesToProcess) {
    $fileIndex++
    if ($file.Extension.ToLower() -eq ".mkv") {
        Write-Warn "Pominieto (plik juz posiada format MKV): $($file.Name)"
        continue
    }

    $outMkv = Join-Path $file.DirectoryName ("$($file.BaseName).mkv")
    $curIndex = $fileIndex
    $curFileName = $file.Name

    $progCallback = {
        param([double]$pct, [string]$status)
        Write-Progress -Activity "Konwersja do MKV [$curIndex/$totalFiles]: $curFileName" `
                       -Status $status `
                       -PercentComplete ([int][Math]::Min(100, [Math]::Max(0, $pct)))
    }

    $res = Convert-MediaToMkv -InputPath $file.FullName `
                              -OutputPath $outMkv `
                              -Encoder $Encoder `
                              -CodecChoice $Codec `
                              -DeleteOriginal:$DeleteOriginal `
                              -ProgressCallback $progCallback

    Write-Progress -Activity "Konwersja do MKV [$curIndex/$totalFiles]: $curFileName" -Completed

    if ($res) {
        $successCount++
    }
}

Write-Host ""
Write-Host "==============================" -ForegroundColor Green
Write-Host "   Przetwarzanie zakonczone!  " -ForegroundColor Green
Write-Host "   Pomyslnie: $successCount z $($filesToProcess.Count) plikow." -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green
Write-Host ""
