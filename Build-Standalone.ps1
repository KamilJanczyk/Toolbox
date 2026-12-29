<#
.SYNOPSIS
    Kompiluje modulowe zrodla Toolbox IT (ToolboxEngine + Tabs\Tab-*.ps1 + Toolbox.ps1)
    w jeden samowystarczalny plik Toolbox-Standalone.ps1 gotowy do uruchomienia przez irm ... | iex.
#>

[CmdletBinding()]
param(
    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"
if (-not $OutputPath) {
    $OutputPath = Join-Path $PSScriptRoot "Toolbox-Standalone.ps1"
}

$enginePath = Join-Path $PSScriptRoot "ToolboxEngine.psm1"
$hostPath = Join-Path $PSScriptRoot "Toolbox.ps1"
$tabsDir = Join-Path $PSScriptRoot "Tabs"
$tabFiles = @("Tab-WinGet.ps1", "Tab-YouTube.ps1", "Tab-MKV.ps1", "Tab-GIF.ps1", "Tab-Sanitize.ps1", "Tab-Nmap.ps1")

if (-not (Test-Path $enginePath)) { throw "Brak pliku: $enginePath" }
if (-not (Test-Path $hostPath)) { throw "Brak pliku: $hostPath" }

$engineCode = Get-Content -Path $enginePath -Raw -Encoding UTF8
# Usuniecie Export-ModuleMember z konca, bo New-Module z pustym Export-ModuleMember * eksportuje wszystko lub uzyjemy Export-ModuleMember w New-Module
$sb = [System.Text.StringBuilder]::new()

[void]$sb.AppendLine("# Toolbox IT - Wersja Standalone (skompilowana automatycznie przez Build-Standalone.ps1)")
[void]$sb.AppendLine("# Uruchamianie zdalne: irm 'https://raw.githubusercontent.com/KamilJanczyk/Toolbox/main/Toolbox-Standalone.ps1' | iex")
[void]$sb.AppendLine("")
[void]$sb.AppendLine('$script:ToolboxWorkDir = if ($PSScriptRoot) { $PSScriptRoot } else { Join-Path $env:TEMP "Toolbox" }')
[void]$sb.AppendLine('if (-not (Test-Path $script:ToolboxWorkDir)) { New-Item -ItemType Directory -Path $script:ToolboxWorkDir -Force | Out-Null }')
[void]$sb.AppendLine('$script:ToolboxVersion = "0.2.13"')
$psdPath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
if (Test-Path $psdPath) {
    $manifest = Import-PowerShellDataFile -Path $psdPath -ErrorAction SilentlyContinue
    if ($manifest.ModuleVersion) {
        [void]$sb.AppendLine("`$script:ToolboxVersion = `"$($manifest.ModuleVersion)`"")
    }
}
[void]$sb.AppendLine("")

# Wbudowanie ikon jako Base64 (opcjonalnie)
foreach ($iconPair in @(@{ Name = "Ico"; File = "toolbox.ico" }, @{ Name = "Png"; File = "toolbox.png" })) {
    $p = Join-Path $PSScriptRoot $iconPair.File
    if (Test-Path $p) {
        $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($p))
        [void]$sb.AppendLine("`$script:Embedded$($iconPair.Name)Base64 = `"$b64`"")
    } else {
        [void]$sb.AppendLine("`$script:Embedded$($iconPair.Name)Base64 = `"`"")
    }
}
[void]$sb.AppendLine("")

# Wbudowanie modulu ToolboxEngine jako dynamiczny modul w pamieci
[void]$sb.AppendLine("Remove-Module ToolboxEngine -Force -ErrorAction SilentlyContinue")
[void]$sb.AppendLine('$null = New-Module -Name ToolboxEngine -ScriptBlock {')
[void]$sb.AppendLine($engineCode)
[void]$sb.AppendLine('} | Import-Module -DisableNameChecking -Force -Global')
[void]$sb.AppendLine("")

# Wbudowanie wszystkich zakladek z Tabs\
foreach ($tf in $tabFiles) {
    $tp = Join-Path $tabsDir $tf
    if (-not (Test-Path $tp)) { throw "Brak pliku zakladki: $tp" }
    $tabCode = Get-Content -Path $tp -Raw -Encoding UTF8
    $tabCode = $tabCode.Replace('$PSScriptRoot', '$script:ToolboxWorkDir')
    [void]$sb.AppendLine("# --- BEGIN $tf ---")
    [void]$sb.AppendLine($tabCode)
    [void]$sb.AppendLine("# --- END $tf ---")
    [void]$sb.AppendLine("")
}

# Wczytanie i adaptacja glownej powloki Toolbox.ps1
$hostCode = Get-Content -Path $hostPath -Raw -Encoding UTF8

# Wyciecie naglowka param() i bloku importu modulu/tabs z Toolbox.ps1 (zastapione powyzszym kodem)
$markerStart = "Add-Type -AssemblyName PresentationFramework"
$idxStart = $hostCode.IndexOf($markerStart)
if ($idxStart -lt 0) { throw "Nie znaleziono markera startowego w Toolbox.ps1" }
$hostBody = $hostCode.Substring($idxStart)

# Usuniecie bloku dynamicznego importu ToolboxEngine i dot-sourcowania Tabs\
$hostBody = [regex]::Replace($hostBody, '(?s)Remove-Module ToolboxEngine.*?\$tabsXaml = \$tabsXamlBuilder\.ToString\(\)', @'
$tabModules = @(
    @{ File = "Tab-WinGet.ps1";   Xaml = "Get-TabWinGetXaml";   Init = "Initialize-TabWinGet" },
    @{ File = "Tab-YouTube.ps1";  Xaml = "Get-TabYouTubeXaml";  Init = "Initialize-TabYouTube" },
    @{ File = "Tab-MKV.ps1";      Xaml = "Get-TabMKVXaml";      Init = "Initialize-TabMKV" },
    @{ File = "Tab-GIF.ps1";      Xaml = "Get-TabGIFXaml";      Init = "Initialize-TabGIF" },
    @{ File = "Tab-Sanitize.ps1"; Xaml = "Get-TabSanitizeXaml"; Init = "Initialize-TabSanitize" },
    @{ File = "Tab-Nmap.ps1";     Xaml = "Get-TabNmapXaml";     Init = "Initialize-TabNmap" }
)
$loadedTabs = [System.Collections.Generic.List[hashtable]]::new()
$tabsXamlBuilder = [System.Text.StringBuilder]::new()
foreach ($tm in $tabModules) {
    [void]$tabsXamlBuilder.AppendLine((& $tm.Xaml))
    [void]$loadedTabs.Add($tm)
}
$tabsXaml = $tabsXamlBuilder.ToString()
'@)

# Bezpieczne odwolania do sciezek i ikon w trybie iex
$hostBody = $hostBody.Replace('$PSScriptRoot', '$script:ToolboxWorkDir')
$hostBody = $hostBody.Replace('($PSCommandPath)', '(Standalone/GitHub)')
$hostBody = $hostBody.Replace('$PSCommandPath', '"Standalone/GitHub"')
$hostBody = [regex]::Replace($hostBody, '(?s)function Restart-AsAdmin \{.*?\n\}', @'
function Restart-AsAdmin {
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "powershell.exe"
        if ($PSCommandPath -and (Test-Path $PSCommandPath)) {
            $psi.Arguments = "-ExecutionPolicy Bypass -NoProfile -File `"$PSCommandPath`""
        } else {
            $psi.Arguments = "-ExecutionPolicy Bypass -NoProfile -Command `"irm 'https://raw.githubusercontent.com/KamilJanczyk/Toolbox/main/Toolbox-Standalone.ps1' | iex`""
        }
        $psi.Verb = "RunAs"
        $psi.UseShellExecute = $true
        [System.Diagnostics.Process]::Start($psi) | Out-Null
        $window.Close()
    } catch {
        Write-Log "Anulowano lub nie udalo sie uruchomic ponownie jako Administrator." "WARN"
    }
}
'@)

# Ladowanie ikon z Base64 jesli nie ma plikow lokalnych
$hostBody = [regex]::Replace($hostBody, '(?s)\$iconPath = Join-Path.*?(?=\r?\n\r?\nfunction Write-Log)', @'
$iconPath = Join-Path $script:ToolboxWorkDir "toolbox.ico"
$pngPath = Join-Path $script:ToolboxWorkDir "toolbox.png"
if (-not (Test-Path $iconPath) -and $script:EmbeddedIcoBase64) {
    try { [System.IO.File]::WriteAllBytes($iconPath, [Convert]::FromBase64String($script:EmbeddedIcoBase64)) } catch {}
}
if (-not (Test-Path $pngPath) -and $script:EmbeddedPngBase64) {
    try { [System.IO.File]::WriteAllBytes($pngPath, [Convert]::FromBase64String($script:EmbeddedPngBase64)) } catch {}
}
if (Test-Path $iconPath) {
    try { $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new($iconPath)) } catch {}
}
if ((Test-Path $pngPath) -and $imgAppIcon) {
    try { $imgAppIcon.Source = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new($pngPath)) } catch {}
}
'@)

$hostBody = $hostBody.Replace('$appVersion = "0.2.13"', '$appVersion = $script:ToolboxVersion')

[void]$sb.AppendLine($hostBody)

$outText = $sb.ToString()
$asciiPairs = @(
    @([char]0x0105, 'a'), @([char]0x0107, 'c'), @([char]0x0119, 'e'), @([char]0x0142, 'l'), @([char]0x0144, 'n'), @([char]0x00F3, 'o'), @([char]0x015B, 's'), @([char]0x017A, 'z'), @([char]0x017C, 'z'),
    @([char]0x0104, 'A'), @([char]0x0106, 'C'), @([char]0x0118, 'E'), @([char]0x0141, 'L'), @([char]0x0143, 'N'), @([char]0x00D3, 'O'), @([char]0x015A, 'S'), @([char]0x0179, 'Z'), @([char]0x017B, 'Z'),
    @([char]0x2013, '-'), @([char]0x2014, '-'), @([char]0x2019, "'"), @([char]0x2018, "'"), @([char]0x201D, '"'), @([char]0x201E, '"')
)
foreach ($pair in $asciiPairs) {
    $outText = $outText.Replace([string]$pair[0], [string]$pair[1])
}
[System.IO.File]::WriteAllText($OutputPath, $outText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "[OK] Wygenerowano $OutputPath ($($outText.Length) znakow)" -ForegroundColor Green
