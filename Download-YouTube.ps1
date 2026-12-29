#Requires -Version 5.1
<#
.SYNOPSIS
    Pobiera filmy z YouTube przy uzyciu yt-dlp oraz FFmpeg.
.EXAMPLE
    .\Download-YouTube.ps1 -Url "https://youtu.be/dQw4w9WgXcQ"
.EXAMPLE
    .\Download-YouTube.ps1 -Url "https://youtu.be/..." -Format 720p
.EXAMPLE
    .\Download-YouTube.ps1 -Url "https://www.youtube.com/playlist?list=..." -Playlist
.EXAMPLE
    .\Download-YouTube.ps1 -Url "https://youtu.be/..." -AudioOnly
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Url,

    [Parameter(Mandatory = $false)]
    [string]$OutputDir = "$HOME\Downloads\YouTube",

    [Parameter(Mandatory = $false)]
    [ValidateSet("best","1080p","720p","480p","360p","audio")]
    [string]$Format = "best",

    [Parameter(Mandatory = $false)]
    [switch]$AudioOnly,

    [Parameter(Mandatory = $false)]
    [switch]$Playlist,

    [Parameter(Mandatory = $false)]
    [switch]$MultiAudio,

    [Parameter(Mandatory = $false)]
    [string]$SubtitleLang = "pl,pl-orig,en,en-orig,en-US,en-GB",

    [Parameter(Mandatory = $false)]
    [string]$AudioLang = "pl",

    [Parameter(Mandatory = $false)]
    [string]$ArchiveFile = "",

    [Parameter(Mandatory = $false)]
    [ValidateSet("","edge","chrome","firefox","brave")]
    [string]$CookiesFromBrowser = "",

    [Parameter(Mandatory = $false)]
    [string]$CookiesFile = ""
)

$enginePath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
if (Test-Path $enginePath) {
    Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
    Import-Module $enginePath -DisableNameChecking -Force
}

function Write-Step    { param([string]$m); Write-Host "[>>] $m" -ForegroundColor Yellow }
function Write-Success { param([string]$m); Write-Host "[OK] $m" -ForegroundColor Green  }
function Write-Fail    { param([string]$m); Write-Host "[XX] $m" -ForegroundColor Red    }

$ytdlp = Ensure-YtDlp
if (-not $ytdlp) {
    Write-Fail "Nie znaleziono ani nie udalo sie zainstalowac yt-dlp."
    exit 1
}

$ffmpeg = Ensure-FFmpeg
if (-not $ffmpeg) {
    Write-Step "Ostrzezenie: Brak FFmpeg w systemie. Scalanie formatow i wbudowywanie napisow moze nie byc dostepne."
}

$OutputDir = $OutputDir.Trim().Trim('"', "'")
if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = "$HOME\Downloads\YouTube"
}
if ($OutputDir.Length -gt 3) {
    $OutputDir = $OutputDir.TrimEnd('\', '/')
}

if (-not (Test-Path -LiteralPath $OutputDir -PathType Container)) {
    try {
        New-Item -ItemType Directory -Path $OutputDir -Force -ErrorAction Stop | Out-Null
    } catch {
        Write-Fail "Nie mozna uzyskac dostepu ani utworzyc folderu docelowego '$OutputDir': $($_.Exception.Message)"
        exit 1
    }
}

$dlArgs = [System.Collections.ArrayList]::new()

# Szablon zapisu plikow z precyzyjnym limitem dlugosci pol i unikalnym ID wideo (ochrona przed kolizjami i MAX_PATH)
$template = if ($Playlist) {
    "$OutputDir\%(playlist_title).80B\%(playlist_index)02d - %(title).120B [%(id)s].%(ext)s"
} else {
    "$OutputDir\%(title).150B [%(id)s].%(ext)s"
}
[void]$dlArgs.Add("-o")
[void]$dlArgs.Add($template)

$ephemeralArchivePath = $null
if ($Playlist) {
    [void]$dlArgs.Add("--ignore-errors")
    [void]$dlArgs.Add("--sleep-requests")
    [void]$dlArgs.Add("1")
    if ($ArchiveFile -ne "") {
        [void]$dlArgs.Add("--download-archive")
        [void]$dlArgs.Add($ArchiveFile)
    } else {
        $mediaExts = @('.mp4', '.mkv', '.webm', '.avi', '.mov', '.m4v', '.ts', '.flv', '.mp3', '.m4a', '.opus', '.flac', '.wav')
        $existingIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        Get-ChildItem -LiteralPath $OutputDir -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { ($mediaExts -contains $_.Extension.ToLower()) -and $_.Length -gt 0 } |
            ForEach-Object {
                if ($_.BaseName -match '\[([A-Za-z0-9_-]{11})\]') {
                    [void]$existingIds.Add($matches[1])
                }
            }
        if ($existingIds.Count -gt 0) {
            $ephemeralArchivePath = Join-Path $env:TEMP "toolbox_yt_scan_$([Guid]::NewGuid().ToString('N')).txt"
            $archiveEntries = foreach ($vidId in $existingIds) { "youtube $vidId" }
            Set-Content -Path $ephemeralArchivePath -Value $archiveEntries -Encoding ASCII
            [void]$dlArgs.Add("--download-archive")
            [void]$dlArgs.Add($ephemeralArchivePath)
            Write-Step "Skanowanie folderu: wykryto $($existingIds.Count) gotowych nagran (zostana pominiete)."
        }
    }
}

# Formaty i dzwiek
$containerFormat = "mp4"

if ($MultiAudio) {
    [void]$dlArgs.Add("--audio-multistreams")
    [void]$dlArgs.Add("-S")
    [void]$dlArgs.Add("lang:pl,lang:pol")
    $audioSelector = "(bestaudio[language^=pl]+bestaudio[language!*=pl][format_note*=original]/bestaudio[language^=pl]+bestaudio[language^=en]/bestaudio[language^=pl]/bestaudio)"
    $containerFormat = "mkv"
} elseif ($AudioLang -ne "") {
    $audioSelector = "(bestaudio[language^=$AudioLang]/bestaudio)"
    [void]$dlArgs.Add("-S")
    [void]$dlArgs.Add("lang:$AudioLang,lang:pol")
} else {
    $audioSelector = "bestaudio"
}

if ($AudioOnly -or $Format -eq "audio") {
    [void]$dlArgs.Add("-x")
    [void]$dlArgs.Add("-f")
    $mp3AudioSelector = if ($MultiAudio) { "(bestaudio[language^=pl]/bestaudio)" } else { $audioSelector }
    [void]$dlArgs.Add($mp3AudioSelector)
    [void]$dlArgs.Add("--audio-format")
    [void]$dlArgs.Add("mp3")
    [void]$dlArgs.Add("--audio-quality")
    [void]$dlArgs.Add("0")
} else {
    $formatFilter = switch ($Format) {
        "1080p" { "bestvideo[height<=1080]+$audioSelector/best[height<=1080]" }
        "720p"  { "bestvideo[height<=720]+$audioSelector/best[height<=720]"   }
        "480p"  { "bestvideo[height<=480]+$audioSelector/best[height<=480]"   }
        "360p"  { "bestvideo[height<=360]+$audioSelector/best[height<=360]"   }
        default { "bestvideo+$audioSelector/best" }
    }
    [void]$dlArgs.Add("-f")
    [void]$dlArgs.Add($formatFilter)
    [void]$dlArgs.Add("--merge-output-format")
    [void]$dlArgs.Add($containerFormat)
}

if (-not $Playlist) {
    [void]$dlArgs.Add("--no-playlist")
}

if ($SubtitleLang -ne "" -and -not ($AudioOnly -or $Format -eq "audio")) {
    [void]$dlArgs.Add("--write-subs")
    [void]$dlArgs.Add("--write-auto-subs")
    [void]$dlArgs.Add("--sub-langs")
    [void]$dlArgs.Add($SubtitleLang)
    [void]$dlArgs.Add("--embed-subs")
}

[void]$dlArgs.Add("--no-overwrites")
[void]$dlArgs.Add("--progress")
[void]$dlArgs.Add("--no-update")
[void]$dlArgs.Add("--windows-filenames")

# Wykrycie i przekazanie srodowiska JavaScript (Node.js / Deno) do yt-dlp (obsluga nsig i pelnych formatow YouTube)
$nodeDir = "$env:ProgramFiles\nodejs"
$denoDir = "$env:LOCALAPPDATA\Microsoft\WinGet\Links"
$pyUserScripts = "$env:APPDATA\Python\Python314\Scripts"
foreach ($pDir in @($nodeDir, $denoDir, $pyUserScripts)) {
    if ((Test-Path $pDir) -and ($env:PATH -notlike "*$pDir*")) {
        $env:PATH = "$pDir;$env:PATH"
    }
}

$denoCmd = Get-Command "deno" -ErrorAction SilentlyContinue
$nodeCmd = Get-Command "node" -ErrorAction SilentlyContinue
if ($denoCmd) {
    [void]$dlArgs.Add("--js-runtimes")
    [void]$dlArgs.Add("deno:$($denoCmd.Source)")
    [void]$dlArgs.Add("--remote-components")
    [void]$dlArgs.Add("ejs:github")
} elseif ($nodeCmd) {
    [void]$dlArgs.Add("--js-runtimes")
    [void]$dlArgs.Add("node:$($nodeCmd.Source)")
    [void]$dlArgs.Add("--remote-components")
    [void]$dlArgs.Add("ejs:github")
}

if ($CookiesFromBrowser -ne "") {
    [void]$dlArgs.Add("--cookies-from-browser")
    [void]$dlArgs.Add($CookiesFromBrowser)
    [void]$dlArgs.Add("--extractor-args")
    [void]$dlArgs.Add("youtube:player_client=tv,web_safari,mweb")
} elseif ($CookiesFile -ne "" -and (Test-Path $CookiesFile)) {
    [void]$dlArgs.Add("--cookies")
    [void]$dlArgs.Add($CookiesFile)
    [void]$dlArgs.Add("--extractor-args")
    [void]$dlArgs.Add("youtube:player_client=tv,web_safari,mweb")
}

# Separator opcji przed URL zabezpieczajacy przed wstrzykiwaniem flag CLI
[void]$dlArgs.Add("--")
[void]$dlArgs.Add($Url)

Write-Host ""
Write-Step "Rozpoczynam pobieranie..."
Write-Host "URL    : $Url"       -ForegroundColor Cyan
Write-Host "Folder : $OutputDir" -ForegroundColor Cyan
Write-Host "Format : $(if ($AudioOnly) {'audio (mp3)'} else {$Format})" -ForegroundColor Cyan
Write-Host ""

$exitCode = 1
try {
    & $ytdlp @($dlArgs.ToArray())
    $exitCode = $LASTEXITCODE
} finally {
    if ($ephemeralArchivePath -and (Test-Path $ephemeralArchivePath)) {
        Remove-Item $ephemeralArchivePath -Force -ErrorAction SilentlyContinue
    }
}

if ($exitCode -eq 0) {
    Write-Host ""
    Write-Success "Pobieranie zakonczone pomyslnie. Pliki zapisano w: $OutputDir"
    Write-Host ""
    $open = Read-Host "Czy chcesz otworzyc folder docelowy? (T/N)"
    if ($open -match "^[TtYy]") { Start-Process explorer.exe $OutputDir }
} else {
    Write-Host ""
    Write-Fail "Blad pobierania (kod wyjscia: $exitCode). Sprawdz poprawnosc adresu URL."
    exit $exitCode
}
