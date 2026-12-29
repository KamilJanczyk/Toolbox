function Get-TabYouTubeXaml {
    return @'
            <TabItem Header="YouTube Downloader">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" Background="#FFFFFF" MinHeight="380">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <!-- Biblioteka playlist (szybki wybor i zapisywanie) -->
                        <StackPanel Grid.Row="0" Margin="0,0,0,10">
                            <TextBlock Text="Biblioteka playlist (szybki wybor i synchronizacja):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="130"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="90"/>
                                </Grid.ColumnDefinitions>
                                <ComboBox Grid.Column="0" Name="cmbSavedPlaylists" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8"/>
                                <Button Grid.Column="2" Name="btnSaveCurrentPlaylist" Content="Zapisz biezaca" Style="{StaticResource SecondaryButton}"/>
                                <Button Grid.Column="4" Name="btnDeleteSavedPlaylist" Content="Usun" Style="{StaticResource SecondaryButton}"/>
                            </Grid>
                        </StackPanel>

                        <StackPanel Grid.Row="1" Margin="0,0,0,10">
                            <TextBlock Text="Adres URL wideo lub playlisty YouTube:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="140"/>
                                </Grid.ColumnDefinitions>
                                <TextBox Grid.Column="0" Name="txtYtUrl"/>
                                <Button Grid.Column="2" Name="btnPasteYtUrl" Content="Wklej ze schowka" Style="{StaticResource SecondaryButton}"/>
                            </Grid>
                        </StackPanel>

                        <Grid Grid.Row="2" Margin="0,0,0,10">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="18"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <StackPanel Grid.Column="0">
                                <TextBlock Text="Jakosc / Format wideo:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <ComboBox Name="cmbYtFormat" SelectedIndex="0" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                    <ComboBoxItem Content="Najwyzsza dostepna jakosc (best)"/>
                                    <ComboBoxItem Content="1080p (Full HD)"/>
                                    <ComboBoxItem Content="720p (HD)"/>
                                    <ComboBoxItem Content="480p"/>
                                    <ComboBoxItem Content="Tylko dzwiek (MP3)"/>
                                </ComboBox>

                                <TextBlock Text="Bitrate dla plikow audio MP3:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <ComboBox Name="cmbYtMp3Bitrate" SelectedIndex="0" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                    <ComboBoxItem Content="320 kbps (Najwyzsza jakosc)"/>
                                    <ComboBoxItem Content="256 kbps (Bardzo dobra jakosc)"/>
                                    <ComboBoxItem Content="192 kbps (Standardowa jakosc MP3)"/>
                                    <ComboBoxItem Content="128 kbps (Oszczedny rozmiar)"/>
                                </ComboBox>

                                <TextBlock Text="Uwierzytelnianie YouTube (cookies):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <ComboBox Grid.Column="0" Name="cmbYtCookies" SelectedIndex="0" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8">
                                        <ComboBoxItem Content="Brak (tryb anonimowy)"/>
                                        <ComboBoxItem Content="Edge (--cookies-from-browser edge)"/>
                                        <ComboBoxItem Content="Chrome (--cookies-from-browser chrome)"/>
                                        <ComboBoxItem Content="Firefox (--cookies-from-browser firefox)"/>
                                        <ComboBoxItem Content="Brave (--cookies-from-browser brave)"/>
                                        <ComboBoxItem Content="Plik cookies.txt (katalog skryptu lub .ytdlp)"/>
                                    </ComboBox>
                                    <Button Grid.Column="2" Name="btnPasteYtCookies" Content="Wklej JSON/TXT..." Height="30" Padding="10,0" Style="{StaticResource SecondaryButton}"/>
                                </Grid>
                            </StackPanel>

                            <StackPanel Grid.Column="2">
                                <TextBlock Text="Preferowany jezyk sciezki dzwiekowej:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <ComboBox Name="cmbYtAudioLang" SelectedIndex="0" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                    <ComboBoxItem Content="Multi-Audio: Polski lektor + Oryginal (obie sciezki w MKV)"/>
                                    <ComboBoxItem Content="Polski (jesli dostepny dubbing / dzwiek PL)"/>
                                    <ComboBoxItem Content="Domyslny / Oryginalny (Original Audio)"/>
                                    <ComboBoxItem Content="Angielski (English)"/>
                                </ComboBox>

                                <TextBlock Text="Napisy i parametry zaawansowane:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <CheckBox Name="chkYtSubtitles" Content="Pobierz i wbuduj polskie napisy (pl, pl-orig)" IsChecked="True"/>
                                <CheckBox Name="chkYtSubtitlesEn" Content="Pobierz i wbuduj angielskie napisy (en, en-orig)" IsChecked="True"/>
                                <CheckBox Name="chkYtPlaylist" Content="Pobierz cala playliste jesli podano link do listy"/>
                                <CheckBox Name="chkYtAudioOnly" Content="Wyodrebnij wylacznie dzwiek (MP3)"/>
                            </StackPanel>
                        </Grid>

                        <StackPanel Grid.Row="3" Margin="0,0,0,10">
                            <TextBlock Text="Folder docelowy pobierania (lokalny lub sieciowy \\serwer\udzial):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="100"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="80"/>
                                </Grid.ColumnDefinitions>
                                <TextBox Grid.Column="0" Name="txtYtFolder"/>
                                <Button Grid.Column="2" Name="btnBrowseYtFolder" Content="Przegladaj..." Style="{StaticResource SecondaryButton}"/>
                                <Button Grid.Column="4" Name="btnSaveYtFolder" Content="Zapisz" Style="{StaticResource SecondaryButton}"/>
                            </Grid>
                        </StackPanel>

                        <!-- Pasek postepu pobierania -->
                        <StackPanel Grid.Row="4" Margin="0,0,0,6">
                            <DockPanel Margin="0,0,0,3">
                                <TextBlock Text="Postep zadania yt-dlp:" FontSize="11" FontWeight="SemiBold" DockPanel.Dock="Left"/>
                                <TextBlock Name="lblYtProgress" Text="Gotowy do pracy" FontSize="11" Foreground="#64748B" HorizontalAlignment="Right"/>
                            </DockPanel>
                            <ProgressBar Name="pbYtProgress" Height="14" Minimum="0" Maximum="100" Value="0" Background="#E2E8F0" Foreground="#2563EB" BorderThickness="0"/>
                        </StackPanel>

                        <StackPanel Grid.Row="6" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,6,0,0">
                            <Button Name="btnSyncAllPlaylists" Content="Zsynchronizuj wszystkie zapisane playlisty" Style="{StaticResource SecondaryButton}" Margin="0,0,10,0"/>
                            <Button Name="btnDownloadYt" Content="Rozpocznij pobieranie (yt-dlp)" Style="{StaticResource PrimaryButton}"/>
                        </StackPanel>
                    </Grid>
                </ScrollViewer>
            </TabItem>

'@
}

function Initialize-TabYouTube {
$cmbSavedPlaylists = $window.FindName("cmbSavedPlaylists")
$btnSaveCurrentPlaylist = $window.FindName("btnSaveCurrentPlaylist")
$btnDeleteSavedPlaylist = $window.FindName("btnDeleteSavedPlaylist")
$txtYtUrl = $window.FindName("txtYtUrl")
$btnPasteYtUrl = $window.FindName("btnPasteYtUrl")
$cmbYtFormat = $window.FindName("cmbYtFormat")
$cmbYtMp3Bitrate = $window.FindName("cmbYtMp3Bitrate")
$cmbYtCookies = $window.FindName("cmbYtCookies")
$btnPasteYtCookies = $window.FindName("btnPasteYtCookies")
$cmbYtAudioLang = $window.FindName("cmbYtAudioLang")
$chkYtSubtitles = $window.FindName("chkYtSubtitles")
$chkYtSubtitlesEn = $window.FindName("chkYtSubtitlesEn")
$chkYtPlaylist = $window.FindName("chkYtPlaylist")
$chkYtAudioOnly = $window.FindName("chkYtAudioOnly")
$txtYtFolder = $window.FindName("txtYtFolder")
$btnBrowseYtFolder = $window.FindName("btnBrowseYtFolder")
$btnSaveYtFolder = $window.FindName("btnSaveYtFolder")
$btnSyncAllPlaylists = $window.FindName("btnSyncAllPlaylists")
$btnDownloadYt = $window.FindName("btnDownloadYt")
$pbYtProgress = $window.FindName("pbYtProgress")
$lblYtProgress = $window.FindName("lblYtProgress")
$txtYtFolder.Text = Join-Path $env:USERPROFILE "Downloads\YouTube"

# LOGIKA: YOUTUBE DOWNLOADER & BIBLIOTEKA PLAYLIST (Opcja B)
# ============================================================

$script:savedPlaylistsPath = Join-Path $env:USERPROFILE ".toolbox\playlists.json"
$script:ytSettingsPath = Join-Path $env:USERPROFILE ".toolbox\yt_settings.json"

function Save-YtSettings {
    try {
        $parentDir = [System.IO.Path]::GetDirectoryName($script:ytSettingsPath)
        if (-not (Test-Path $parentDir)) { New-Item -ItemType Directory -Path $parentDir -Force | Out-Null }
        $cfg = [PSCustomObject]@{
            OutputDir      = $txtYtFolder.Text.Trim()
            CookiesIndex   = $cmbYtCookies.SelectedIndex
            FormatIndex    = $cmbYtFormat.SelectedIndex
            AudioLangIndex = $cmbYtAudioLang.SelectedIndex
        }
        $cfg | ConvertTo-Json -Depth 3 | Set-Content $script:ytSettingsPath -Encoding UTF8
    } catch {}
}

function Load-YtSettings {
    $hasSettingsFile = $false
    try {
        if (Test-Path $script:ytSettingsPath) {
            $raw = Get-Content $script:ytSettingsPath -Raw -Encoding UTF8
            if (-not [string]::IsNullOrWhiteSpace($raw)) {
                $cfg = $raw | ConvertFrom-Json
                $hasSettingsFile = $true
                if ($cfg.OutputDir -and -not [string]::IsNullOrWhiteSpace([string]$cfg.OutputDir)) {
                    $txtYtFolder.Text = [string]$cfg.OutputDir
                }
                if ($null -ne $cfg.CookiesIndex -and $cfg.CookiesIndex -ge 0 -and $cfg.CookiesIndex -lt $cmbYtCookies.Items.Count) {
                    $cmbYtCookies.SelectedIndex = [int]$cfg.CookiesIndex
                }
                if ($null -ne $cfg.FormatIndex -and $cfg.FormatIndex -ge 0 -and $cfg.FormatIndex -lt $cmbYtFormat.Items.Count) {
                    $cmbYtFormat.SelectedIndex = [int]$cfg.FormatIndex
                }
                if ($null -ne $cfg.AudioLangIndex -and $cfg.AudioLangIndex -ge 0 -and $cfg.AudioLangIndex -lt $cmbYtAudioLang.Items.Count) {
                    $cmbYtAudioLang.SelectedIndex = [int]$cfg.AudioLangIndex
                }
            }
        }
    } catch {}

    if (-not $hasSettingsFile) {
        $defaultCookieCandidates = @(
            (Join-Path $PSScriptRoot "cookies.txt"),
            (Join-Path $env:USERPROFILE ".ytdlp\cookies.txt")
        )
        $foundCookie = $defaultCookieCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($foundCookie -and $cmbYtCookies) {
            for ($i = 0; $i -lt $cmbYtCookies.Items.Count; $i++) {
                if ($cmbYtCookies.Items[$i].Content -match 'cookies\.txt') {
                    $cmbYtCookies.SelectedIndex = $i
                    Write-Log "Wykryto plik cookies ($foundCookie) - automatycznie aktywowano tryb cookies.txt." "INFO"
                    break
                }
            }
        }
    }
}

function Get-SavedPlaylists {
    if (-not (Test-Path $script:savedPlaylistsPath)) {
        $parentDir = [System.IO.Path]::GetDirectoryName($script:savedPlaylistsPath)
        if (-not (Test-Path $parentDir)) {
            New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
        }
        Set-Content $script:savedPlaylistsPath "[]" -Encoding UTF8
    }
    $result = [System.Collections.ArrayList]::new()
    try {
        $raw = Get-Content $script:savedPlaylistsPath -Raw -Encoding UTF8
        if (-not [string]::IsNullOrWhiteSpace($raw)) {
            $parsed = $raw | ConvertFrom-Json
            foreach ($entry in @($parsed)) {
                if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace($entry.Name) -and -not [string]::IsNullOrWhiteSpace($entry.Url)) {
                    [void]$result.Add([PSCustomObject]@{ Name = [string]$entry.Name; Url = [string]$entry.Url })
                }
            }
        }
    } catch {
        Write-Log "Blad wczytywania zapisanych playlist: $($_.Exception.Message)" "WARN"
    }
    return ,$result
}

function Save-PlaylistsToFile ($list) {
    $parentDir = [System.IO.Path]::GetDirectoryName($script:savedPlaylistsPath)
    if (-not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }
    $clean = @()
    foreach ($entry in @($list)) {
        if ($null -ne $entry -and -not [string]::IsNullOrWhiteSpace($entry.Name) -and -not [string]::IsNullOrWhiteSpace($entry.Url)) {
            $clean += [PSCustomObject]@{ Name = [string]$entry.Name; Url = [string]$entry.Url }
        }
    }
    if ($clean.Count -eq 0) {
        Set-Content $script:savedPlaylistsPath "[]" -Encoding UTF8
    } else {
        ConvertTo-Json -InputObject $clean -Depth 5 | Set-Content $script:savedPlaylistsPath -Encoding UTF8
    }
}

function Show-PlaylistNamePrompt ([string]$DefaultName = "Nowa Playlista") {
    $dlg = New-Object System.Windows.Window
    $dlg.Title = "Zapisz playliste w bibliotece"
    $dlg.Width = 420
    $dlg.Height = 165
    $dlg.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
    $dlg.Owner = $window
    $dlg.ResizeMode = [System.Windows.ResizeMode]::NoResize
    $dlg.Topmost = $true
    $dlg.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#F8FAFC")

    $panel = New-Object System.Windows.Controls.StackPanel
    $panel.Margin = New-Object System.Windows.Thickness(16)

    $lbl = New-Object System.Windows.Controls.TextBlock
    $lbl.Text = "Podaj czytelna nazwe dla playlisty:"
    $lbl.FontWeight = [System.Windows.FontWeights]::SemiBold
    $lbl.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#0F172A")
    $lbl.Margin = New-Object System.Windows.Thickness(0, 0, 0, 8)
    [void]$panel.Children.Add($lbl)

    $tb = New-Object System.Windows.Controls.TextBox
    $tb.Text = $DefaultName
    $tb.Height = 30
    $tb.Padding = New-Object System.Windows.Thickness(6, 4, 6, 4)
    $tb.Margin = New-Object System.Windows.Thickness(0, 0, 0, 12)
    [void]$panel.Children.Add($tb)

    $btnRow = New-Object System.Windows.Controls.StackPanel
    $btnRow.Orientation = [System.Windows.Controls.Orientation]::Horizontal
    $btnRow.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right

    $btnCancel = New-Object System.Windows.Controls.Button
    $btnCancel.Content = "Anuluj"
    $btnCancel.Width = 84
    $btnCancel.Height = 28
    $btnCancel.Margin = New-Object System.Windows.Thickness(0, 0, 8, 0)
    $btnCancel.IsCancel = $true
    [void]$btnRow.Children.Add($btnCancel)

    $btnOk = New-Object System.Windows.Controls.Button
    $btnOk.Content = "Zapisz"
    $btnOk.Width = 84
    $btnOk.Height = 28
    $btnOk.IsDefault = $true
    $btnOk.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#2563EB")
    $btnOk.Foreground = [System.Windows.Media.Brushes]::White
    $btnOk.Add_Click({
        $dlg.DialogResult = $true
        $dlg.Close()
    })
    [void]$btnRow.Children.Add($btnOk)
    [void]$panel.Children.Add($btnRow)

    $dlg.Content = $panel
    $dlg.Add_Loaded({
        $tb.Focus()
        $tb.SelectAll()
    })

    if ($dlg.ShowDialog() -eq $true) {
        return $tb.Text.Trim()
    }
    return $null
}

function Update-SavedPlaylistsDropdown {
    $cmbSavedPlaylists.Items.Clear()
    $playlists = Get-SavedPlaylists
    $placeholder = New-Object System.Windows.Controls.ComboBoxItem
    $placeholder.Content = "-- Wybierz zapisana playliste ($($playlists.Count)) --"
    $placeholder.Tag = $null
    [void]$cmbSavedPlaylists.Items.Add($placeholder)
    
    foreach ($p in $playlists) {
        $item = New-Object System.Windows.Controls.ComboBoxItem
        $item.Content = "$($p.Name)"
        $item.Tag = $p.Url
        [void]$cmbSavedPlaylists.Items.Add($item)
    }
    $cmbSavedPlaylists.SelectedIndex = 0
}

$cmbSavedPlaylists.Add_SelectionChanged({
    if ($cmbSavedPlaylists.SelectedIndex -gt 0) {
        $selectedItem = $cmbSavedPlaylists.SelectedItem
        if ($selectedItem -and $selectedItem.Tag) {
            $txtYtUrl.Text = $selectedItem.Tag
            $chkYtPlaylist.IsChecked = $true
            Write-Log "Zaladowano playliste z biblioteki: $($selectedItem.Content)" "INFO"
        }
    }
})

$btnSaveCurrentPlaylist.Add_Click({
    try {
        $url = $txtYtUrl.Text.Trim().Trim('"', "'")
        if ([string]::IsNullOrWhiteSpace($url)) {
            Write-Log "Pole URL jest puste. Wklej lub wprowadz link przed zapisem." "WARN"
            return
        }

        $name = Show-PlaylistNamePrompt "Nowa Playlista"
        if ([string]::IsNullOrWhiteSpace($name)) {
            return
        }

        $playlists = Get-SavedPlaylists
        $existing = $playlists | Where-Object { $_.Url -eq $url -or $_.Name -eq $name } | Select-Object -First 1
        if ($existing) {
            $existing.Name = $name
            $existing.Url = $url
            Write-Log "Zaktualizowano istniejaca playliste w bibliotece: $name" "OK"
        } else {
            [void]$playlists.Add([PSCustomObject]@{ Name = $name; Url = $url })
            Write-Log "Dodano nowa playliste do biblioteki: $name" "OK"
        }

        Save-PlaylistsToFile $playlists
        Update-SavedPlaylistsDropdown

        for ($i = 0; $i -lt $cmbSavedPlaylists.Items.Count; $i++) {
            if ($cmbSavedPlaylists.Items[$i].Content -eq $name) {
                $cmbSavedPlaylists.SelectedIndex = $i
                break
            }
        }
    } catch {
        Write-Log "Blad podczas zapisywania playlisty: $($_.Exception.Message)" "ERROR"
    }
})

$btnDeleteSavedPlaylist.Add_Click({
    try {
        if ($cmbSavedPlaylists.SelectedIndex -le 0) {
            Write-Log "Wybierz z listy rozwijanej playliste, ktora chcesz usunac." "WARN"
            return
        }

        $selectedItem = $cmbSavedPlaylists.SelectedItem
        $name = [string]$selectedItem.Content
        $url = [string]$selectedItem.Tag

        $playlists = Get-SavedPlaylists
        $filtered = [System.Collections.ArrayList]::new()
        foreach ($p in $playlists) {
            if ($p.Name -ne $name -and $p.Url -ne $url) {
                [void]$filtered.Add($p)
            }
        }

        Save-PlaylistsToFile $filtered
        Update-SavedPlaylistsDropdown
        Write-Log "Usunieto playliste '$name' z biblioteki." "OK"
    } catch {
        Write-Log "Blad podczas usuwania playlisty: $($_.Exception.Message)" "ERROR"
    }
})

$btnPasteYtUrl.Add_Click({
    if ([System.Windows.Clipboard]::ContainsText()) {
        $clip = [System.Windows.Clipboard]::GetText().Trim()
        $txtYtUrl.Text = $clip
        if ($clip -match 'youtube\.com|youtu\.be') {
            Write-Log "Wklejono poprawny link YouTube ze schowka." "OK"
        } else {
            Write-Log "Wklejono tekst ze schowka: $clip" "INFO"
        }
    } else {
        Write-Log "Schowek systemowy jest pusty." "WARN"
    }
})

$btnBrowseYtFolder.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = "Wybierz folder zapisu plikow YouTube (lokalny lub sieciowy \\serwer\udzial)"
    $dlg.Filter = "Foldery|*.none"
    $dlg.ValidateNames = $false
    $dlg.CheckFileExists = $false
    $dlg.CheckPathExists = $true
    $dlg.FileName = "Wybierz ten folder"

    $currentDir = $txtYtFolder.Text.Trim().Trim('"', "'")
    if (-not [string]::IsNullOrWhiteSpace($currentDir) -and (Test-Path -LiteralPath $currentDir -PathType Container)) {
        $dlg.InitialDirectory = $currentDir
    }

    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $selectedPath = $dlg.FileName
        if ([System.IO.Path]::GetFileName($selectedPath) -eq "Wybierz ten folder") {
            $selectedPath = [System.IO.Path]::GetDirectoryName($selectedPath)
        } elseif (-not (Test-Path -LiteralPath $selectedPath -PathType Container)) {
            $selectedPath = [System.IO.Path]::GetDirectoryName($selectedPath)
        }
        if (-not [string]::IsNullOrWhiteSpace($selectedPath)) {
            $txtYtFolder.Text = $selectedPath
            Save-YtSettings
            Write-Log "Zapisano sciezke pobierania YouTube: $selectedPath" "INFO"
        }
    }
})

if ($btnSaveYtFolder) {
    $btnSaveYtFolder.Add_Click({
        $resolved = Resolve-YtOutputDirectory -RawPath $txtYtFolder.Text
        $txtYtFolder.Text = $resolved
        Save-YtSettings
        Write-Log "Zapisano domyslna sciezke pobierania YouTube: $resolved" "OK"
    })
}

foreach ($cmb in @($cmbYtCookies, $cmbYtFormat, $cmbYtAudioLang)) {
    if ($cmb) { $cmb.Add_SelectionChanged({ Save-YtSettings }) }
}

function Convert-CookiesToNetscape {
    param([string]$RawText)

    $trimmed = if ($RawText) { $RawText.Trim() } else { "" }
    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        throw "Wklejony tekst jest pusty."
    }

    if ($trimmed.StartsWith("[") -or $trimmed.StartsWith("{")) {
        $parsed = $trimmed | ConvertFrom-Json -ErrorAction Stop
        $items = @($parsed)
        $lines = [System.Collections.Generic.List[string]]::new()
        [void]$lines.Add("# Netscape HTTP Cookie File")
        $count = 0
        foreach ($c in $items) {
            $domain = [string]$c.domain
            $name = [string]$c.name
            if ([string]::IsNullOrWhiteSpace($domain) -or [string]::IsNullOrWhiteSpace($name)) { continue }
            $includeSub = if ($domain.StartsWith(".") -or ($c.PSObject.Properties["hostOnly"] -and $c.hostOnly -eq $false)) { "TRUE" } else { "FALSE" }
            $path = if (-not [string]::IsNullOrWhiteSpace([string]$c.path)) { [string]$c.path } else { "/" }
            $secure = if ($c.secure -eq $true) { "TRUE" } else { "FALSE" }
            $exp = 0
            if ($null -ne $c.expirationDate) {
                try { $exp = [int64][Math]::Floor([double]$c.expirationDate) } catch { $exp = 0 }
            }
            $val = if ($null -ne $c.value) { ([string]$c.value) -replace "[\r\n\t]", "" } else { "" }
            [void]$lines.Add("$domain`t$includeSub`t$path`t$secure`t$exp`t$name`t$val")
            $count++
        }
        if ($count -eq 0) {
            throw "W JSON nie znaleziono poprawnych obiektow cookies (wymagane pola: domain, name)."
        }
        return [PSCustomObject]@{ Content = ($lines -join "`n") + "`n"; Count = $count; Format = "JSON" }
    }

    $rawLines = $trimmed -split "\r?\n"
    $validCount = 0
    $outLines = [System.Collections.Generic.List[string]]::new()
    if ($rawLines[0] -notmatch '^#\s*Netscape') {
        [void]$outLines.Add("# Netscape HTTP Cookie File")
    }
    foreach ($ln in $rawLines) {
        $l = $ln.TrimEnd("`r")
        if ([string]::IsNullOrWhiteSpace($l)) { continue }
        if ($l.StartsWith("#")) {
            [void]$outLines.Add($l)
            continue
        }
        if (($l -split "`t").Count -ge 7) {
            [void]$outLines.Add($l)
            $validCount++
        }
    }
    if ($validCount -eq 0) {
        throw "Nierozpoznany format. Wklej tablice JSON z Cookie-Editor lub plik Netscape cookies.txt."
    }
    return [PSCustomObject]@{ Content = ($outLines -join "`n") + "`n"; Count = $validCount; Format = "Netscape" }
}

if ($btnPasteYtCookies) {
    $btnPasteYtCookies.Add_Click({
        $dlg = New-Object System.Windows.Window
        $dlg.Title = "Wklej cookies YouTube (JSON z Cookie-Editor lub Netscape TXT)"
        $dlg.Width = 620
        $dlg.Height = 420
        $dlg.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
        $dlg.Owner = $window
        $dlg.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#F8FAFC")

        $root = New-Object System.Windows.Controls.Grid
        $root.Margin = New-Object System.Windows.Thickness(14)
        $r0 = New-Object System.Windows.Controls.RowDefinition; $r0.Height = [System.Windows.GridLength]::Auto
        $r1 = New-Object System.Windows.Controls.RowDefinition; $r1.Height = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
        $r2 = New-Object System.Windows.Controls.RowDefinition; $r2.Height = [System.Windows.GridLength]::Auto
        [void]$root.RowDefinitions.Add($r0)
        [void]$root.RowDefinitions.Add($r1)
        [void]$root.RowDefinitions.Add($r2)

        $lbl = New-Object System.Windows.Controls.TextBlock
        $lbl.Text = "Wklej ponizej wyeksportowany JSON (np. z Cookie-Editor na Edge/Brave) lub tresc cookies.txt. Plik zostanie zapisany lokalnie w %USERPROFILE%\.ytdlp\cookies.txt (z uprawnieniami tylko dla Twojego konta)."
        $lbl.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $lbl.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#334155")
        $lbl.FontSize = 12
        $lbl.Margin = New-Object System.Windows.Thickness(0, 0, 0, 8)
        [System.Windows.Controls.Grid]::SetRow($lbl, 0)
        [void]$root.Children.Add($lbl)

        $tb = New-Object System.Windows.Controls.TextBox
        $tb.AcceptsReturn = $true
        $tb.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $tb.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
        $tb.FontFamily = New-Object System.Windows.Media.FontFamily("Consolas")
        $tb.FontSize = 11
        $tb.Padding = New-Object System.Windows.Thickness(6)
        $tb.Margin = New-Object System.Windows.Thickness(0, 0, 0, 10)
        [System.Windows.Controls.Grid]::SetRow($tb, 1)
        [void]$root.Children.Add($tb)

        $btnRow = New-Object System.Windows.Controls.DockPanel
        [System.Windows.Controls.Grid]::SetRow($btnRow, 2)

        $btnFromClip = New-Object System.Windows.Controls.Button
        $btnFromClip.Content = "Wklej ze schowka"
        $btnFromClip.Height = 30
        $btnFromClip.Padding = New-Object System.Windows.Thickness(12, 0, 12, 0)
        [System.Windows.Controls.DockPanel]::SetDock($btnFromClip, [System.Windows.Controls.Dock]::Left)
        $btnFromClip.Add_Click({
            if ([System.Windows.Clipboard]::ContainsText()) {
                $tb.Text = [System.Windows.Clipboard]::GetText()
            }
        })
        [void]$btnRow.Children.Add($btnFromClip)

        $rightBtns = New-Object System.Windows.Controls.StackPanel
        $rightBtns.Orientation = [System.Windows.Controls.Orientation]::Horizontal
        $rightBtns.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right

        $btnCancel = New-Object System.Windows.Controls.Button
        $btnCancel.Content = "Anuluj"
        $btnCancel.Width = 86
        $btnCancel.Height = 30
        $btnCancel.Margin = New-Object System.Windows.Thickness(0, 0, 8, 0)
        $btnCancel.IsCancel = $true
        [void]$rightBtns.Children.Add($btnCancel)

        $btnSave = New-Object System.Windows.Controls.Button
        $btnSave.Content = "Zapisz i aktywuj"
        $btnSave.Width = 130
        $btnSave.Height = 30
        $btnSave.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#2563EB")
        $btnSave.Foreground = [System.Windows.Media.Brushes]::White
        $btnSave.Add_Click({
            try {
                $conv = Convert-CookiesToNetscape -RawText $tb.Text
                $ytdlpDir = Join-Path $env:USERPROFILE ".ytdlp"
                if (-not (Test-Path $ytdlpDir)) { New-Item -ItemType Directory -Path $ytdlpDir -Force | Out-Null }
                $cookieOutPath = Join-Path $ytdlpDir "cookies.txt"
                [System.IO.File]::WriteAllText($cookieOutPath, $conv.Content, (New-Object System.Text.UTF8Encoding($false)))
                try {
                    $acl = New-Object System.Security.AccessControl.FileSecurity
                    $acl.SetAccessRuleProtection($true, $false)
                    $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
                    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($identity, "FullControl", "Allow")
                    $acl.SetAccessRule($rule)
                    [System.IO.File]::SetAccessControl($cookieOutPath, $acl)
                } catch {}

                for ($i = 0; $i -lt $cmbYtCookies.Items.Count; $i++) {
                    if ($cmbYtCookies.Items[$i].Content -match 'cookies\.txt') {
                        $cmbYtCookies.SelectedIndex = $i
                        break
                    }
                }
                Save-YtSettings
                Write-Log "Zapisano $($conv.Count) cookies (format $($conv.Format)) do $cookieOutPath i aktywowano plik cookies.txt." "OK"
                $dlg.DialogResult = $true
                $dlg.Close()
            } catch {
                [System.Windows.MessageBox]::Show("Blad przetwarzania cookies: $($_.Exception.Message)", "Blad cookies", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            }
        })
        [void]$rightBtns.Children.Add($btnSave)
        [void]$btnRow.Children.Add($rightBtns)
        [void]$root.Children.Add($btnRow)

        $dlg.Content = $root
        $dlg.Add_Loaded({
            if ([System.Windows.Clipboard]::ContainsText()) {
                $clipText = [System.Windows.Clipboard]::GetText().Trim()
                if ($clipText.StartsWith("[") -or $clipText -match '#\s*Netscape') {
                    $tb.Text = $clipText
                }
            }
            $tb.Focus()
        })
        [void]$dlg.ShowDialog()
    })
}

function Resolve-YtOutputDirectory {
    param([string]$RawPath)

    $dir = if ($RawPath) { $RawPath.Trim().Trim('"', "'") } else { "" }
    if ([string]::IsNullOrWhiteSpace($dir)) {
        $dir = Join-Path $HOME "Downloads\YouTube"
    }
    if ($dir.Length -gt 3) {
        $dir = $dir.TrimEnd('\', '/')
    }

    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        try {
            New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop | Out-Null
        } catch {
            Write-Log "Nie mozna uzyskac dostepu ani utworzyc folderu docelowego '$dir': $($_.Exception.Message)" "ERROR"
            return $null
        }
    }
    return $dir
}

function Invoke-YtDownloadTask {
    param(
        [string]$TargetUrl,
        [string]$TargetOutDir,
        [bool]$IsPlaylist
    )

    if ([string]::IsNullOrWhiteSpace($TargetUrl)) {
        Write-Log "Pole URL nie moze byc puste." "WARN"
        return $false
    }

    $TargetOutDir = Resolve-YtOutputDirectory -RawPath $TargetOutDir
    if (-not $TargetOutDir) { return $false }

    $ytdlp = Ensure-YtDlp -LogCallback ${function:Write-Log}
    if (-not $ytdlp) { return $false }

    $ffmpeg = Ensure-FFmpeg -LogCallback ${function:Write-Log}
    if (-not $ffmpeg) {
        Write-Log "Brak FFmpeg. Scalanie wideo/audio oraz osadzanie napisow moze nie zadzialac." "WARN"
    }

    $formatText = $cmbYtFormat.Text
    $mp3Bitrate = $cmbYtMp3Bitrate.Text
    $cookiesChoice = if ($cmbYtCookies) { $cmbYtCookies.Text } else { "" }
    $audioLangText = $cmbYtAudioLang.Text
    $subtitlesPlChecked = [bool]$chkYtSubtitles.IsChecked
    $subtitlesEnChecked = [bool]$chkYtSubtitlesEn.IsChecked
    $audioOnly = [bool]$chkYtAudioOnly.IsChecked

    $argsList = [System.Collections.ArrayList]::new()

    # Priorytet sciezki dzwiekowej / dubbingu (Multi-Audio)
    $isMultiAudio = $false
    $containerFormat = "mp4"

    if ($audioLangText -match "Multi-Audio") {
        $isMultiAudio = $true
        $containerFormat = "mkv"
        [void]$argsList.Add("--audio-multistreams")
        [void]$argsList.Add("-S")
        [void]$argsList.Add("lang:pl,lang:pol")
        $audioSelector = "(bestaudio[language^=pl]+bestaudio[language!*=pl][format_note*=original]/bestaudio[language^=pl]+bestaudio[language^=en]/bestaudio[language^=pl]/bestaudio)"
        Write-Log "Tryb Multi-Audio: pobieranie polskiego lektora oraz oryginalnego audio do kontenera MKV." "INFO"
    } elseif ($audioLangText -match "Polski") {
        [void]$argsList.Add("-S")
        [void]$argsList.Add("lang:pl,lang:pol")
        $audioSelector = "(bestaudio[language^=pl]/bestaudio)"
        Write-Log "Ustawiono priorytet jezyka polskiego dla audio (lang:pl)." "INFO"
    } elseif ($audioLangText -match "Angielski") {
        [void]$argsList.Add("-S")
        [void]$argsList.Add("lang:en")
        $audioSelector = "(bestaudio[language^=en]/bestaudio)"
        Write-Log "Ustawiono priorytet jezyka angielskiego dla audio (lang:en)." "INFO"
    } else {
        $audioSelector = "bestaudio"
    }

    # Napisy (polskie i/lub angielskie, pomijane w trybie samego audio MP3)
    $subLangParts = @()
    if ($subtitlesPlChecked) { $subLangParts += @("pl", "pl-orig") }
    if ($subtitlesEnChecked) { $subLangParts += @("en", "en-orig", "en-US", "en-GB") }

    if ($subLangParts.Count -gt 0 -and -not ($audioOnly -or $formatText -match "MP3")) {
        $subLangsStr = $subLangParts -join ","
        [void]$argsList.Add("--write-subs")
        [void]$argsList.Add("--write-auto-subs")
        [void]$argsList.Add("--sub-langs")
        [void]$argsList.Add($subLangsStr)
        [void]$argsList.Add("--embed-subs")
        Write-Log "Wlaczono pobieranie i wbudowywanie napisow ($subLangsStr)." "INFO"
    }
    
    # Szablon wyjsciowy z precyzyjnym limitem dlugosci pol i unikalnym ID wideo (ochrona przed kolizjami i MAX_PATH)
    $ephemeralArchivePath = $null
    [void]$argsList.Add("-o")
    if ($IsPlaylist) {
        [void]$argsList.Add("$TargetOutDir\%(playlist_title).80B\%(playlist_index)02d - %(title).120B [%(id)s].%(ext)s")
        [void]$argsList.Add("--ignore-errors")
        [void]$argsList.Add("--sleep-requests")
        [void]$argsList.Add("1")

        # Dynamiczne skanowanie folderu docelowego: wykrycie juz pobranych plikow po ID [xxxxxxxxxxx] bez trwalego pliku archive.txt
        $mediaExts = @('.mp4', '.mkv', '.webm', '.avi', '.mov', '.m4v', '.ts', '.flv', '.mp3', '.m4a', '.opus', '.flac', '.wav')
        $existingIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        Get-ChildItem -LiteralPath $TargetOutDir -Recurse -File -ErrorAction SilentlyContinue |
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
            [void]$argsList.Add("--download-archive")
            [void]$argsList.Add($ephemeralArchivePath)
            Write-Log "Skanowanie folderu docelowego: wykryto $($existingIds.Count) gotowych nagran (zostana pominiete)." "INFO"
        } else {
            Write-Log "Skanowanie folderu docelowego: brak wczesniejszych nagran, pobieranie calej playlisty." "INFO"
        }
    } else {
        [void]$argsList.Add("$TargetOutDir\%(title).150B [%(id)s].%(ext)s")
        [void]$argsList.Add("--no-playlist")
    }

    # Formaty i bitrate
    $kbps = if ($mp3Bitrate -match '320') { '320k' } elseif ($mp3Bitrate -match '256') { '256k' } elseif ($mp3Bitrate -match '128') { '128k' } else { '192k' }

    if ($audioOnly -or $formatText -match "MP3") {
        [void]$argsList.Add("-x")
        [void]$argsList.Add("-f")
        $mp3AudioSelector = if ($isMultiAudio) { "bestaudio[language^=pl]/bestaudio" } else { $audioSelector }
        [void]$argsList.Add($mp3AudioSelector)
        [void]$argsList.Add("--audio-format")
        [void]$argsList.Add("mp3")
        [void]$argsList.Add("--audio-quality")
        [void]$argsList.Add($kbps)
        Write-Log "Format wyjsciowy: Audio MP3 ($kbps)" "INFO"
    } elseif ($formatText -match "1080p") {
        [void]$argsList.Add("-f")
        [void]$argsList.Add("bestvideo[height<=1080]+$audioSelector/best[height<=1080]")
        [void]$argsList.Add("--merge-output-format")
        [void]$argsList.Add($containerFormat)
    } elseif ($formatText -match "720p") {
        [void]$argsList.Add("-f")
        [void]$argsList.Add("bestvideo[height<=720]+$audioSelector/best[height<=720]")
        [void]$argsList.Add("--merge-output-format")
        [void]$argsList.Add($containerFormat)
    } elseif ($formatText -match "480p") {
        [void]$argsList.Add("-f")
        [void]$argsList.Add("bestvideo[height<=480]+$audioSelector/best[height<=480]")
        [void]$argsList.Add("--merge-output-format")
        [void]$argsList.Add($containerFormat)
    } else {
        [void]$argsList.Add("-f")
        [void]$argsList.Add("bestvideo+$audioSelector/best")
        [void]$argsList.Add("--merge-output-format")
        [void]$argsList.Add($containerFormat)
    }

    [void]$argsList.Add("--no-overwrites")
    [void]$argsList.Add("--newline")
    [void]$argsList.Add("--progress")
    [void]$argsList.Add("--no-update")
    [void]$argsList.Add("--windows-filenames")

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
        [void]$argsList.Add("--js-runtimes")
        [void]$argsList.Add("deno:$($denoCmd.Source)")
        [void]$argsList.Add("--remote-components")
        [void]$argsList.Add("ejs:github")
    } elseif ($nodeCmd) {
        [void]$argsList.Add("--js-runtimes")
        [void]$argsList.Add("node:$($nodeCmd.Source)")
        [void]$argsList.Add("--remote-components")
        [void]$argsList.Add("ejs:github")
    }

    if ($cookiesChoice -match '--cookies-from-browser\s+(\w+)') {
        [void]$argsList.Add("--cookies-from-browser")
        [void]$argsList.Add($matches[1])
        Write-Log "Uzycie sesji przegladarki ($($matches[1])) do uwierzytelniania YouTube." "INFO"
    } elseif ($cookiesChoice -match 'cookies\.txt') {
        $cookieCandidates = @(
            (Join-Path $PSScriptRoot "cookies.txt"),
            (Join-Path $TargetOutDir "cookies.txt"),
            (Join-Path $env:USERPROFILE ".ytdlp\cookies.txt")
        )
        $cookieFile = $cookieCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($cookieFile) {
            [void]$argsList.Add("--cookies")
            [void]$argsList.Add($cookieFile)
            Write-Log "Uzycie pliku cookies: $cookieFile" "INFO"
        } else {
            Write-Log "Nie znaleziono pliku cookies.txt (szukano w katalogu skryptu, folderze docelowym i $env:USERPROFILE\.ytdlp)." "WARN"
        }
    }

    # Separator URL zapobiegajacy wstrzykiwaniu flag CLI
    [void]$argsList.Add("--")
    [void]$argsList.Add($TargetUrl)

    Write-Log "Rozpoczynam przetwarzanie przez yt-dlp ($ytdlp): $TargetUrl" "INFO"
    $pbYtProgress.Value = 0
    $lblYtProgress.Text = "Pobieranie w toku..."

    # Przygotowanie bezpiecznych argumentow CLI (ochrona metaznakow cmd.exe, w tym & w URL i nawiasow/daszkow w filtrach -f)
    $quotedArgs = @()
    foreach ($arg in $argsList) {
        if ($arg -match '[\s"()^&<>|]') {
            $cleanArg = $arg -replace '"', '\"'
            $quotedArgs += "`"$cleanArg`""
        } else {
            $quotedArgs += $arg
        }
    }

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "cmd.exe"
    # Przekierowanie 2>&1 w cmd.exe scala strumienie stdout i stderr w jeden bezpieczny potok bez delegatow CLR ThreadPool
    $psi.Arguments = "/c ""`"$ytdlp`" $($quotedArgs -join ' ') 2>&1`""
    $psi.RedirectStandardOutput = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    try {
        $p = [System.Diagnostics.Process]::Start($psi)
        $lastLogText = ""

        while (-not $p.StandardOutput.EndOfStream) {
            $line = $p.StandardOutput.ReadLine()
            if ($line) {
                if ($line -match '\[download\]\s+([0-9\.]+)%') {
                    $pct = [double]$matches[1]
                    $pbYtProgress.Value = $pct
                    $lblYtProgress.Text = "$pct %"
                }
                elseif ($line -match '\[download\] Destination|\[Merger\]|\[ExtractAudio\]|has already been downloaded|has already been recorded|ERROR|WARNING') {
                    if ($line -ne $lastLogText) {
                        $logType = if ($line -match 'ERROR') { "ERROR" } elseif ($line -match 'WARNING') { "WARN" } else { "INFO" }
                        Write-Log $line $logType
                        $lastLogText = $line
                    }
                }
            }
            $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        }
        $p.WaitForExit()

        if ($p.ExitCode -eq 0) {
            $pbYtProgress.Value = 100
            $lblYtProgress.Text = "Ukonczono 100%"
            Write-Log "Pobieranie zakonczone pomyslnie! Zapisano w: $TargetOutDir" "OK"
            return $true
        } else {
            Write-Log "Pobieranie zakonczone z kodem wyjscia: $($p.ExitCode)" "ERROR"
            return $false
        }
    } finally {
        if ($ephemeralArchivePath -and (Test-Path $ephemeralArchivePath)) {
            Remove-Item $ephemeralArchivePath -Force -ErrorAction SilentlyContinue
        }
    }
}

$btnDownloadYt.Add_Click({
    $btnDownloadYt.IsEnabled = $false
    $btnSyncAllPlaylists.IsEnabled = $false
    try {
        $url = $txtYtUrl.Text.Trim().Trim('"', "'")
        if ([string]::IsNullOrWhiteSpace($url)) {
            Write-Log "Pole URL nie moze byc puste." "WARN"
            return
        }

        $outDir = Resolve-YtOutputDirectory -RawPath $txtYtFolder.Text
        if (-not $outDir) { return }
        $txtYtFolder.Text = $outDir
        Save-YtSettings

        $playlist = [bool]$chkYtPlaylist.IsChecked
        [void](Invoke-YtDownloadTask -TargetUrl $url -TargetOutDir $outDir -IsPlaylist $playlist)
    } catch {
        Write-Log "Wyjatek podczas pobierania yt-dlp: $($_.Exception.Message)" "ERROR"
    } finally {
        $btnDownloadYt.IsEnabled = $true
        $btnSyncAllPlaylists.IsEnabled = $true
    }
})

$btnSyncAllPlaylists.Add_Click({
    $playlists = Get-SavedPlaylists
    if ($playlists.Count -eq 0) {
        Write-Log "Brak zapisanych playlist w bibliotece. Zapisz najpierw playliste." "WARN"
        return
    }

    $outDir = Resolve-YtOutputDirectory -RawPath $txtYtFolder.Text
    if (-not $outDir) { return }
    $txtYtFolder.Text = $outDir
    Save-YtSettings

    $btnDownloadYt.IsEnabled = $false
    $btnSyncAllPlaylists.IsEnabled = $false
    try {
        Write-Log "Rozpoczynam synchronizacje $($playlists.Count) zapisanych playlist..." "INFO"
        $idx = 0
        foreach ($p in $playlists) {
            $idx++
            Write-Log "[$idx/$($playlists.Count)] Synchronizacja playlisty: $($p.Name)..." "INFO"
            $txtYtUrl.Text = $p.Url
            $chkYtPlaylist.IsChecked = $true
            [void](Invoke-YtDownloadTask -TargetUrl $p.Url -TargetOutDir $outDir -IsPlaylist $true)
        }
        Write-Log "Ukonczono synchronizacje wszystkich zapisanych playlist." "OK"
    } catch {
        Write-Log "Wyjatek podczas synchronizacji playlist: $($_.Exception.Message)" "ERROR"
    } finally {
        $btnDownloadYt.IsEnabled = $true
        $btnSyncAllPlaylists.IsEnabled = $true
    }
})


Update-SavedPlaylistsDropdown
Load-YtSettings
}
