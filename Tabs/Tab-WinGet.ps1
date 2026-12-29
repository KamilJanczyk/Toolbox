function Get-TabWinGetXaml {
    return @'
            <TabItem Header="Aplikacje (WinGet)">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" Background="#FFFFFF" MinHeight="380">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <!-- Pasek profili instalacyjnych -->
                        <Border Grid.Row="0" Background="#F8FAFC" BorderBrush="#E2E8F0" BorderThickness="1" Padding="10,6" Margin="0,0,0,10" CornerRadius="4">
                            <WrapPanel VerticalAlignment="Center">
                                <TextBlock Text="Szybki profil aplikacji:" FontWeight="Bold" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                <Button Name="btnProfileAll" Content="Wszystkie" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnProfileBasic" Content="Podstawowe" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnProfileMedia" Content="Multimedia" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnProfile3D" Content="Druk 3D" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnProfileGaming" Content="Gry / Akcesoria" Style="{StaticResource SecondaryButton}" Margin="0,0,12,0"/>
                                <Button Name="btnCheckInstalled" Content="Sprawdz stan instalacji" Style="{StaticResource SecondaryButton}" Background="#EFF6FF" BorderBrush="#93C5FD"/>
                            </WrapPanel>
                        </Border>

                        <TextBlock Grid.Row="1" Text="Zaznacz aplikacje do instalacji lub aktualizacji:" FontWeight="SemiBold" Margin="0,0,0,6"/>

                        <UniformGrid Grid.Row="2" Name="spAppsList" Columns="3" VerticalAlignment="Top">
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp1" Content="K-Lite Codec Pack Full&#10;(CodecGuide.K-LiteCodecPack.Full)" IsChecked="True" Tag="CodecGuide.K-LiteCodecPack.Full" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp2" Content="Bambu Studio&#10;(Bambulab.Bambustudio)" IsChecked="True" Tag="Bambulab.Bambustudio" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp3" Content="Foobar2000&#10;(PeterPawlowski.foobar2000)" IsChecked="True" Tag="PeterPawlowski.foobar2000" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp4" Content="Brave Browser&#10;(Brave.Brave)" IsChecked="True" Tag="Brave.Brave" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp5" Content="Google Drive&#10;(Google.GoogleDrive)" IsChecked="True" Tag="Google.GoogleDrive" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp6" Content="Discord&#10;(Discord.Discord)" IsChecked="True" Tag="Discord.Discord" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp7" Content="7-Zip&#10;(7zip.7zip)" IsChecked="True" Tag="7zip.7zip" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp8" Content="Spotify&#10;(Spotify.Spotify)" IsChecked="True" Tag="Spotify.Spotify" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp9" Content="Logi Options+&#10;(Logitech.OptionsPlus)" IsChecked="True" Tag="Logitech.OptionsPlus" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkApp10" Content="Logitech G HUB&#10;(Logitech.GHUB)" IsChecked="True" Tag="Logitech.GHUB" VerticalContentAlignment="Center"/>
                            </Border>
                            <Border Background="#F8FAFC" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="4">
                                <CheckBox Name="chkAppSteam" Content="Steam&#10;(Valve.Steam)" IsChecked="True" Tag="Valve.Steam" VerticalContentAlignment="Center"/>
                            </Border>
                        </UniformGrid>

                        <!-- Konfiguracja dedykowana: Dysk docelowy Steam -->
                        <Border Name="pnlSteamConfig" Grid.Row="3" Background="#F1F5F9" BorderBrush="#CBD5E1" BorderThickness="1" CornerRadius="4" Padding="10,8" Margin="0,8,0,0">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="Auto"/>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>
                                <TextBlock Grid.Row="0" Text="Katalog / dysk docelowy dla Steam (cicha instalacja na wybrany dysk):" FontWeight="SemiBold" FontSize="11" Foreground="#334155" Margin="0,0,0,4"/>
                                <Grid Grid.Row="1">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="90"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Grid.Column="0" Name="txtSteamPath" Height="26" VerticalContentAlignment="Center" Background="#FFFFFF" BorderBrush="#94A3B8" Padding="4,0" Text="D:\Steam"/>
                                    <Button Grid.Column="2" Name="btnBrowseSteamFolder" Content="Przeglądaj..." Height="26" Style="{StaticResource SecondaryButton}"/>
                                </Grid>
                            </Grid>
                        </Border>

                        <DockPanel Grid.Row="4" Margin="0,12,0,0">
                            <Button Name="btnUpgradeAll" Content="Aktualizuj wszystkie programy (winget upgrade --all)" Style="{StaticResource SecondaryButton}" Background="#FEF3C7" BorderBrush="#F59E0B" DockPanel.Dock="Left"/>
                            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                <Button Name="btnSelectAllApps" Content="Zaznacz" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0" Padding="12,0"/>
                                <Button Name="btnUnselectAllApps" Content="Odznacz" Style="{StaticResource SecondaryButton}" Margin="0,0,10,0" Padding="12,0"/>
                                <Button Name="btnInstallApps" Content="Zainstaluj zaznaczone" Style="{StaticResource PrimaryButton}"/>
                            </StackPanel>
                        </DockPanel>
                    </Grid>
                </ScrollViewer>
            </TabItem>

'@
}

function Initialize-TabWinGet {
$spAppsList = $window.FindName("spAppsList")
$btnSelectAllApps = $window.FindName("btnSelectAllApps")
$btnUnselectAllApps = $window.FindName("btnUnselectAllApps")
$btnInstallApps = $window.FindName("btnInstallApps")
$btnProfileAll = $window.FindName("btnProfileAll")
$btnProfileBasic = $window.FindName("btnProfileBasic")
$btnProfileMedia = $window.FindName("btnProfileMedia")
$btnProfile3D = $window.FindName("btnProfile3D")
$btnProfileGaming = $window.FindName("btnProfileGaming")
$btnCheckInstalled = $window.FindName("btnCheckInstalled")
$btnUpgradeAll = $window.FindName("btnUpgradeAll")
$chkAppSteam = $window.FindName("chkAppSteam")
$pnlSteamConfig = $window.FindName("pnlSteamConfig")
$txtSteamPath = $window.FindName("txtSteamPath")
$btnBrowseSteamFolder = $window.FindName("btnBrowseSteamFolder")

# LOGIKA: APLIKACJE WINGET (Opcja C)
# ============================================================

function Get-AppCheckBoxes {
    $list = [System.Collections.Generic.List[System.Windows.Controls.CheckBox]]::new()
    foreach ($child in $spAppsList.Children) {
        if ($child -is [System.Windows.Controls.CheckBox]) {
            [void]$list.Add($child)
        } elseif ($child -is [System.Windows.Controls.Border] -and $child.Child -is [System.Windows.Controls.CheckBox]) {
            [void]$list.Add($child.Child)
        }
    }
    return $list
}

$btnSelectAllApps.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) { $c.IsChecked = $true }
})

$btnUnselectAllApps.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) { $c.IsChecked = $false }
})

$btnProfileAll.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) { $c.IsChecked = $true }
    Write-Log "Wybrano profil: Wszystkie aplikacje." "INFO"
})

$btnProfileBasic.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) {
        $c.IsChecked = ($c.Tag -in @("7zip.7zip", "Brave.Brave", "Google.GoogleDrive", "Discord.Discord"))
    }
    Write-Log "Wybrano profil: Podstawowe aplikacje (7-Zip, Brave, Google Drive, Discord)." "INFO"
})

$btnProfileMedia.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) {
        $c.IsChecked = ($c.Tag -in @("CodecGuide.K-LiteCodecPack.Full", "PeterPawlowski.foobar2000", "Spotify.Spotify"))
    }
    Write-Log "Wybrano profil: Multimedia i dzwiek (K-Lite Codec, Foobar2000, Spotify)." "INFO"
})

$btnProfile3D.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) {
        $c.IsChecked = ($c.Tag -eq "Bambulab.Bambustudio")
    }
    Write-Log "Wybrano profil: Druk 3D (Bambu Studio)." "INFO"
})

$btnProfileGaming.Add_Click({
    foreach ($c in (Get-AppCheckBoxes)) {
        $c.IsChecked = ($c.Tag -in @("Valve.Steam", "Logitech.GHUB", "Logitech.OptionsPlus", "Discord.Discord"))
    }
    Write-Log "Wybrano profil: Gry i Akcesoria (Steam, Logitech G HUB, Logi Options+, Discord)." "INFO"
})

# Inicjalizacja domyslnego dysku instalacji dla Steam na pierwszym dysku niesystemowym (jesli istnieje)
try {
    $fixedDrives = [System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.Name -ne "$($env:SystemDrive)\" }
    if ($fixedDrives -and $fixedDrives.Count -gt 0) {
        $txtSteamPath.Text = Join-Path $fixedDrives[0].Name "Steam"
    } else {
        $txtSteamPath.Text = "C:\Program Files (x86)\Steam"
    }
} catch {
    $txtSteamPath.Text = "C:\Program Files (x86)\Steam"
}

$btnBrowseSteamFolder.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Wybierz dysk lub folder instalacji dla Steam"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtSteamPath.Text = $dlg.SelectedPath
    }
})

if ($chkAppSteam) {
    $chkAppSteam.Add_Checked({
        $pnlSteamConfig.Visibility = [System.Windows.Visibility]::Visible
    })
    $chkAppSteam.Add_Unchecked({
        $pnlSteamConfig.Visibility = [System.Windows.Visibility]::Collapsed
    })
}

$btnCheckInstalled.Add_Click({
    Write-Log "Weryfikacja stanu instalacji aplikacji w systemie przez WinGet..." "INFO"
    $installed = winget list --accept-source-agreements 2>$null | Out-String
    foreach ($c in (Get-AppCheckBoxes)) {
        $id = $c.Tag
        if ($installed -match [regex]::Escape($id)) {
            $c.Content = "[ZAINSTALOWANO]`n$id"
            $c.Foreground = [System.Windows.Media.Brushes]::Green
            Write-Log "Pakiet zainstalowany: $id" "OK"
        } else {
            $c.Content = "[BRAK]`n$id"
            $c.Foreground = [System.Windows.Media.Brushes]::Black
            Write-Log "Pakiet niezainstalowany: $id" "WARN"
        }
    }
    Write-Log "Weryfikacja pakietow zakonczona." "INFO"
})

$btnUpgradeAll.Add_Click({
    $btnUpgradeAll.IsEnabled = $false
    $btnInstallApps.IsEnabled = $false
    try {
        Update-WinGetApps -LogCallback ${function:Write-Log} | Out-Null
    } catch {
        Write-Log "Wyjatek podczas aktualizacji pakietow: $($_.Exception.Message)" "ERROR"
    } finally {
        $btnUpgradeAll.IsEnabled = $true
        $btnInstallApps.IsEnabled = $true
    }
})

$btnInstallApps.Add_Click({
    $selectedApps = @()
    foreach ($child in (Get-AppCheckBoxes)) {
        if ($child.IsChecked) {
            $selectedApps += $child.Tag
        }
    }

    if ($selectedApps.Count -eq 0) {
        Write-Log "Nie wybrano zadnej aplikacji do zainstalowania." "WARN"
        return
    }

    $btnInstallApps.IsEnabled = $false
    $btnUpgradeAll.IsEnabled = $false
    try {
        $steamTarget = if ($chkAppSteam -and $chkAppSteam.IsChecked) { $txtSteamPath.Text.Trim().Trim('"', "'") } else { $null }
        Install-WinGetApps -AppIDs $selectedApps -SteamInstallPath $steamTarget -LogCallback ${function:Write-Log}
    } catch {
        Write-Log "Wyjatek podczas instalacji aplikacji: $($_.Exception.Message)" "ERROR"
    } finally {
        $btnInstallApps.IsEnabled = $true
        $btnUpgradeAll.IsEnabled = $true
    }
})

}
