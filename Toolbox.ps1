<#
.SYNOPSIS
    Toolbox IT - Graficzny panel automatyzacji i zarzadzania stacja robocza (WPF/XAML).
.DESCRIPTION
    Kompleksowy zestaw narzedzi podzielony na niezalezne moduly zakladek w katalogu Tabs\:
    - Tab-WinGet.ps1   : Menedzer aplikacji WinGet
    - Tab-YouTube.ps1  : YouTube Downloader + biblioteka playlist
    - Tab-MKV.ps1      : Konwerter wideo MKV (GPU NVENC/QSV/AMF)
    - Tab-GIF.ps1      : Generator animacji GIF i nagrywanie ekranu
    - Tab-Sanitize.ps1 : Sanityzacja i diagnostyka dyskow
#>

[CmdletBinding()]
param()

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32HotKey {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
}
"@

@('Mount-OrInitializeDisk', 'Clear-StorageDisk', 'Start-BitLockerCryptoShred', 'Get-StorageDriveInventory', 'Get-StorageDriveHierarchy', 'Get-DiskHealthReport', 'Test-DiskSurfaceRead', 'Start-DiskZeroFill', 'Repair-StorageVolumeSectors', 'New-DiskPartitionWithOffset') | ForEach-Object {
    Remove-Item "function:global:$_" -Force -ErrorAction SilentlyContinue
    Remove-Item "function:script:$_" -Force -ErrorAction SilentlyContinue
    Remove-Item "function:$_" -Force -ErrorAction SilentlyContinue
}
Remove-Module ToolboxEngine -Force -ErrorAction SilentlyContinue

$enginePsm1 = Join-Path $PSScriptRoot "ToolboxEngine.psm1"
$enginePsd1 = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
if (Test-Path $enginePsm1) {
    Import-Module $enginePsm1 -DisableNameChecking -Force -Global
} elseif (Test-Path $enginePsd1) {
    Import-Module $enginePsd1 -DisableNameChecking -Force -Global
}

# Ladowanie niezaleznych modulow zakladek
$tabsDir = Join-Path $PSScriptRoot "Tabs"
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
    $tabPath = Join-Path $tabsDir $tm.File
    if (Test-Path $tabPath) {
        . $tabPath
        [void]$tabsXamlBuilder.AppendLine((& $tm.Xaml))
        [void]$loadedTabs.Add($tm)
    }
}
$tabsXaml = $tabsXamlBuilder.ToString()

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Toolbox IT - Panel Narzedziowy" Height="1000" Width="1500" MinHeight="760" MinWidth="1160"
        WindowStartupLocation="CenterScreen" Background="#F1F5F9" AllowDrop="True">
    <Window.Resources>
        <Style TargetType="TabItem">
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Foreground" Value="#1E293B"/>
            <Setter Property="Padding" Value="14,7"/>
        </Style>

        <Style x:Key="PrimaryButton" TargetType="Button">
            <Setter Property="Background" Value="#2563EB"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Height" Value="30"/>
            <Setter Property="Padding" Value="14,0"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>

        <Style x:Key="SecondaryButton" TargetType="Button">
            <Setter Property="Background" Value="#E2E8F0"/>
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="Padding" Value="10,0"/>
            <Setter Property="BorderBrush" Value="#CBD5E1"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>

        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="BorderBrush" Value="#94A3B8"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Padding" Value="6,3"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>

        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="BorderBrush" Value="#94A3B8"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="Medium"/>
            <Setter Property="Margin" Value="0,3,0,3"/>
        </Style>

        <Style TargetType="TextBlock">
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="FontSize" Value="11"/>
        </Style>

        <Style TargetType="GroupBox">
            <Setter Property="Foreground" Value="#0F172A"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="BorderBrush" Value="#CBD5E1"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Margin" Value="0,0,0,8"/>
            <Setter Property="Padding" Value="8"/>
        </Style>

        <Style TargetType="DataGrid">
            <Setter Property="FontSize" Value="11"/>
        </Style>
    </Window.Resources>

    <Grid Margin="12">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="160"/>
        </Grid.RowDefinitions>

        <Border Grid.Row="0" Margin="0,0,0,10" Background="#0F172A" Padding="12,7" CornerRadius="6">
            <DockPanel LastChildFill="True">
                <Image Name="imgAppIcon" Width="34" Height="34" Margin="0,0,10,0" VerticalAlignment="Center" DockPanel.Dock="Left"/>

                <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" VerticalAlignment="Center">
                    <Border Name="brdAdminBadge" Background="#16A34A" CornerRadius="4" Padding="7,3" Margin="0,0,8,0">
                        <TextBlock Name="txtAdminBadge" Text="ADMINISTRATOR" Foreground="#FFFFFF" FontWeight="Bold" FontSize="10"/>
                    </Border>
                    <Button Name="btnElevateAdmin" Content="Uruchom jako Admin" Style="{StaticResource SecondaryButton}" Height="26" Padding="9,0" FontSize="10" Visibility="Collapsed"/>
                </StackPanel>

                <StackPanel VerticalAlignment="Center">
                    <StackPanel Orientation="Horizontal">
                        <TextBlock Text="Toolbox IT" FontSize="16" FontWeight="Bold" Foreground="#38BDF8" VerticalAlignment="Center"/>
                        <TextBlock Name="txtAppVersion" Text="v0.2.12" FontSize="10" FontWeight="SemiBold" Foreground="#94A3B8" VerticalAlignment="Center" Margin="8,2,0,0"/>
                        <TextBlock Text="  |  Panel Automatyzacji i Zarzadzania Stacja Robocza" FontSize="11" Foreground="#E2E8F0" VerticalAlignment="Center"/>
                    </StackPanel>
                    <TextBlock Text="Zarzadzanie aplikacjami, wideo MKV/GIF, pobieranie YouTube oraz sanityzacja nosnikow BitLocker" FontSize="10" Foreground="#94A3B8"/>
                </StackPanel>
            </DockPanel>
        </Border>

        <TabControl Name="mainTabControl" Grid.Row="1" Background="#FFFFFF" BorderBrush="#CBD5E1">
$tabsXaml
        </TabControl>

        <GroupBox Grid.Row="2" Header="Dziennik zdarzen i postepu" Background="#FFFFFF" Margin="0,8,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <TextBox Grid.Row="0" Name="txtConsole" Background="#0F172A" Foreground="#22C55E"
                         FontFamily="Consolas" FontSize="11" IsReadOnly="True"
                         VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                         TextWrapping="Wrap" Height="Auto" BorderThickness="0" Padding="6"/>

                <StackPanel Grid.Row="1" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,5,0,0">
                    <Button Name="btnClearLog" Content="Wyczysc dziennik" Style="{StaticResource SecondaryButton}" Height="22" Padding="10,0" FontSize="10"/>
                </StackPanel>
            </Grid>
        </GroupBox>
    </Grid>
</Window>
"@

$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml.OuterXml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

$mainTabControl = $window.FindName("mainTabControl")
$txtConsole = $window.FindName("txtConsole")
$btnClearLog = $window.FindName("btnClearLog")
$imgAppIcon = $window.FindName("imgAppIcon")
$brdAdminBadge = $window.FindName("brdAdminBadge")
$txtAdminBadge = $window.FindName("txtAdminBadge")
$btnElevateAdmin = $window.FindName("btnElevateAdmin")

function Test-IsAdmin {
    try {
        $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
        $p = New-Object System.Security.Principal.WindowsPrincipal($id)
        return $p.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

function Restart-AsAdmin {
    $scriptPath = $PSCommandPath
    if (-not $scriptPath) { $scriptPath = Join-Path $PSScriptRoot "Toolbox.ps1" }
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "powershell.exe"
        $psi.Arguments = "-ExecutionPolicy Bypass -NoProfile -File `"$scriptPath`""
        $psi.Verb = "RunAs"
        $psi.UseShellExecute = $true
        [System.Diagnostics.Process]::Start($psi) | Out-Null
        $window.Close()
    } catch {
        Write-Log "Anulowano lub nie udalo sie uruchomic ponownie jako Administrator." "WARN"
    }
}

if (Test-IsAdmin) {
    $brdAdminBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#16A34A")
    $txtAdminBadge.Text = "ADMINISTRATOR"
    $btnElevateAdmin.Visibility = [System.Windows.Visibility]::Collapsed
} else {
    $brdAdminBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#D97706")
    $txtAdminBadge.Text = "BRAK ADMINA"
    $btnElevateAdmin.Visibility = [System.Windows.Visibility]::Visible
}

if ($btnElevateAdmin) {
    $btnElevateAdmin.Add_Click({ Restart-AsAdmin })
}

$iconPath = Join-Path $PSScriptRoot "toolbox.ico"
$pngPath = Join-Path $PSScriptRoot "toolbox.png"
if (Test-Path $iconPath) {
    try { $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new($iconPath)) } catch {}
}
if ((Test-Path $pngPath) -and $imgAppIcon) {
    try { $imgAppIcon.Source = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new($pngPath)) } catch {}
}

function Write-Log {
    param([string]$Message, [string]$Type = "INFO")
    $timestamp = (Get-Date).ToString("HH:mm:ss")
    $txtConsole.AppendText("[$timestamp] [$Type] $Message`r`n")
    $txtConsole.ScrollToEnd()
    $txtConsole.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
}

$appVersion = "0.2.12"
try {
    $psdPath = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
    if (Test-Path $psdPath) {
        $manifest = Import-PowerShellDataFile -Path $psdPath -ErrorAction SilentlyContinue
        if ($manifest.ModuleVersion) { $appVersion = [string]$manifest.ModuleVersion }
    }
} catch {}
$window.Title = "Toolbox IT v$appVersion - Panel Narzedziowy ($PSScriptRoot)"
$txtAppVersion = $window.FindName("txtAppVersion")
if ($txtAppVersion) { $txtAppVersion.Text = "v$appVersion" }
Write-Log "Uruchomiono Toolbox IT v$appVersion ($PSCommandPath)" "INFO"

$btnClearLog.Add_Click({ $txtConsole.Clear() })

$window.Add_Drop({
    param($sender, $e)
    if ($e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) {
        $files = $e.Data.GetData([System.Windows.DataFormats]::FileDrop)
        if ($files -and $files.Count -gt 0) {
            $tabGifRef = $window.FindName("tabGif")
            $txtGifRef = $window.FindName("txtGifSourcePath")
            $tabMkvRef = $window.FindName("tabMkv")
            $txtMkvRef = $window.FindName("txtMkvPath")
            if ($tabGifRef -and $mainTabControl.SelectedItem -eq $tabGifRef -and $txtGifRef) {
                $txtGifRef.Text = $files[0]
                Write-Log "Przeciagnieto plik do generatora GIF: $($files[0])" "OK"
            } elseif ($txtMkvRef -and $tabMkvRef) {
                $txtMkvRef.Text = $files[0]
                $mainTabControl.SelectedItem = $tabMkvRef
                Write-Log "Przeciagnieto plik/folder do konwertera MKV: $($files[0])" "OK"
            }
        }
    }
})

$window.Add_DragOver({
    param($sender, $e)
    $e.Effects = [System.Windows.DragDropEffects]::Copy
    $e.Handled = $true
})

# Inicjalizacja kazdej zakladki w odizolowanym bloku
foreach ($tm in $loadedTabs) {
    try {
        . $tm.Init
    } catch {
        Write-Log "Blad inicjalizacji modulu $($tm.File): $($_.Exception.Message)" "ERROR"
    }
}

Write-Log "Panel narzedziowy Toolbox zaladowany i gotowy do pracy." "OK"
if (-not (Test-IsAdmin)) {
    Write-Log "Informacja SecOps: Skrypt dziala w standardowym kontekscie uprawnien (Non-Admin)." "INFO"
}
$window.ShowDialog() | Out-Null
