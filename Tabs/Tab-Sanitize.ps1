function Get-TabSanitizeXaml {
    return @'
            <TabItem Name="tabSanitize" Header="Sanityzacja Dyskow">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" MinHeight="380">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <!-- Pasek ostrzezenia SecOps -->
                        <Border Grid.Row="0" Background="#FEF2F2" BorderBrush="#EF4444" BorderThickness="1" CornerRadius="4" Padding="10,6" Margin="0,0,0,8">
                            <DockPanel>
                                <Border Background="#EF4444" CornerRadius="3" Padding="6,2" Margin="0,0,10,0" DockPanel.Dock="Left" VerticalAlignment="Center">
                                    <TextBlock Text="SECOPS" Foreground="#FFFFFF" FontWeight="Bold" FontSize="10"/>
                                </Border>
                                <TextBlock Text="Dysk systemowy C: oraz partycje rozruchowe sa calkowicie zabezpieczone przed wyborem. Procedury niszcza dane wylacznie na wskazanym nosniku zewnetrznym." 
                                           Foreground="#991B1B" FontSize="11" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"/>
                            </DockPanel>
                        </Border>

                        <!-- Wybor dysku i przyciski odswiezania / diagnostyki -->
                        <GroupBox Grid.Row="1" Header="Wskazanie dysku do sanityzacji" Margin="0,0,0,10">
                            <Grid Margin="4">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="100"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="140"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="150"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="140"/>
                                </Grid.ColumnDefinitions>
                                <ComboBox Grid.Column="0" Name="cmbSanitizeDrives" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" VerticalContentAlignment="Center"/>
                                <Button Grid.Column="2" Name="btnRefreshDrives" Content="Odswiez" Style="{StaticResource SecondaryButton}" Height="30"/>
                                <Button Grid.Column="4" Name="btnCheckDiskHealth" Content="Sprawdz SMART" Style="{StaticResource SecondaryButton}" Height="30"/>
                                <Button Grid.Column="6" Name="btnPrepareDisk" Content="Przygotuj (Litera/GPT)" Style="{StaticResource SecondaryButton}" Height="30"/>
                                <Button Grid.Column="8" Name="btnClearPartitions" Content="Usun partycje" Style="{StaticResource SecondaryButton}" Foreground="#DC2626" Height="30"/>
                            </Grid>
                        </GroupBox>

                        <!-- Kolumny: Informacje diagnostyczne oraz Parametry procedury -->
                        <Grid Grid.Row="2" Margin="0,0,0,10">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="16"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <!-- Lewa kolumna: Diagnostyka i stan SMART -->
                            <GroupBox Grid.Column="0" Header="Diagnostyka nośnika i parametry SMART">
                                <StackPanel Margin="6">
                                    <Grid Margin="0,0,0,4">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="130"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock Grid.Column="0" Text="Model fizyczny:" FontWeight="SemiBold" Foreground="#475569" FontSize="11"/>
                                        <TextBlock Grid.Column="1" Name="lblDiskModel" Text="Wybierz dysk z listy..." FontWeight="Bold" Foreground="#0F172A" FontSize="11" TextTrimming="CharacterEllipsis"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,4">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="130"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock Grid.Column="0" Text="Magistrala / Typ:" FontWeight="SemiBold" Foreground="#475569" FontSize="11"/>
                                        <TextBlock Grid.Column="1" Name="lblDiskBusType" Text="-" FontWeight="SemiBold" Foreground="#0F172A" FontSize="11"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,4">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="130"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock Grid.Column="0" Text="Stan zdrowia (SMART):" FontWeight="SemiBold" Foreground="#475569" FontSize="11"/>
                                        <TextBlock Grid.Column="1" Name="lblDiskHealth" Text="-" FontWeight="Bold" Foreground="#0F172A" FontSize="11"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,4">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="130"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock Grid.Column="0" Text="Status BitLocker:" FontWeight="SemiBold" Foreground="#475569" FontSize="11"/>
                                        <TextBlock Grid.Column="1" Name="lblDiskBitLocker" Text="-" FontWeight="SemiBold" Foreground="#0F172A" FontSize="11"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,2">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="130"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock Grid.Column="0" Text="Temperatura / Bledy:" FontWeight="SemiBold" Foreground="#475569" FontSize="11"/>
                                        <TextBlock Grid.Column="1" Name="lblDiskTempErrors" Text="-" FontWeight="SemiBold" Foreground="#0F172A" FontSize="11"/>
                                    </Grid>
                                </StackPanel>
                            </GroupBox>

                            <!-- Prawa kolumna: Parametry Crypto-Shredding -->
                            <GroupBox Grid.Column="2" Header="Parametry niszczenia i formatowania">
                                <StackPanel Margin="6">
                                    <CheckBox Name="chkClearPartitionsFirst" Content="Usun najpierw partycje dysku i utworz nowy wolumin" IsChecked="False" Margin="0,0,0,6"/>
                                    <CheckBox Name="chkFullDiskCrypto" Content="Pelne szyfrowanie (dane + wolna przestrzen - 100% sektorow)" IsChecked="True" Margin="0,0,0,6"/>
                                    <CheckBox Name="chkFormatAfterCrypto" Content="Sformatuj nosnik po zakonczeniu (zniszczenie naglowka i kluczy)" IsChecked="True" Margin="0,0,0,8"/>
                                    
                                    <Grid Margin="0,0,0,6">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="10"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0">
                                            <TextBlock Text="System plikow:" FontWeight="SemiBold" Margin="0,0,0,3" FontSize="11"/>
                                            <ComboBox Name="cmbSanitizeFs" SelectedIndex="0" Height="26" Background="#FFFFFF" FontSize="11">
                                                <ComboBoxItem Content="NTFS (Standardowy)"/>
                                                <ComboBoxItem Content="exFAT (Dla USB / Multiplatform)"/>
                                                <ComboBoxItem Content="FAT32"/>
                                            </ComboBox>
                                        </StackPanel>
                                        <StackPanel Grid.Column="2">
                                            <TextBlock Text="Etykieta woluminu:" FontWeight="SemiBold" Margin="0,0,0,3" FontSize="11"/>
                                            <TextBox Name="txtSanitizeLabel" Text="Tested" Height="26" VerticalContentAlignment="Center" FontSize="11"/>
                                        </StackPanel>
                                    </Grid>
                                    <TextBlock Text="Zgodnosc ze standardem NIST SP 800-88 Cryptographic Erasure." Foreground="#64748B" FontSize="10"/>
                                </StackPanel>
                            </GroupBox>
                        </Grid>

                        <!-- Naprawa sektorow, skan powierzchni i izolacja stref -->
                        <GroupBox Grid.Row="3" Header="Naprawa, Skan Powierzchni i Izolacja Sektorow (HDD / SSD)" Margin="0,0,0,10">
                            <StackPanel Margin="6">
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Button Grid.Column="0" Name="btnSurfaceScan" Content="Skan powierzchni (tylko odczyt)" Style="{StaticResource SecondaryButton}" Height="30"/>
                                    <Button Grid.Column="2" Name="btnRepairVolume" Content="Napraw wolumin (chkdsk /r)" Style="{StaticResource SecondaryButton}" Height="30"/>
                                    <Button Grid.Column="4" Name="btnZeroFillDisk" Content="Pelne zerowanie (Realokacja)" Style="{StaticResource SecondaryButton}" Foreground="#B91C1C" Height="30"/>
                                </Grid>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="65"/>
                                        <ColumnDefinition Width="16"/>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="65"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Pomin poczatek (GB):" FontSize="11" FontWeight="SemiBold" Foreground="#475569" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                    <TextBox Grid.Column="1" Name="txtSkipStartGB" Text="0" Height="26" VerticalContentAlignment="Center" FontSize="11"/>
                                    <TextBlock Grid.Column="3" Text="Pomin koniec (GB):" FontSize="11" FontWeight="SemiBold" Foreground="#475569" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                    <TextBox Grid.Column="4" Name="txtSkipEndGB" Text="0" Height="26" VerticalContentAlignment="Center" FontSize="11"/>
                                    <Button Grid.Column="6" Name="btnCreateOffsetPart" Content="Utworz partycje z ominieciem stref" Style="{StaticResource SecondaryButton}" Height="26" Padding="12,0" FontSize="11"/>
                                </Grid>
                            </StackPanel>
                        </GroupBox>

                        <!-- Pasek postepu i status -->
                        <GroupBox Grid.Row="4" Header="Stan procedury i postep operacji" Margin="0,0,0,10">
                            <StackPanel Margin="6">
                                <Grid Margin="0,0,0,4">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Name="lblSanitizeStatus" Text="Oczekiwanie na wybor nosnika i rozpoczecie procedury..." Foreground="#475569" FontWeight="SemiBold" FontSize="11"/>
                                    <TextBlock Grid.Column="1" Name="lblSanitizePercent" Text="0%" FontWeight="Bold" Foreground="#2563EB" FontSize="11"/>
                                </Grid>
                                <ProgressBar Name="pbSanitizeProgress" Height="14" Minimum="0" Maximum="100" Value="0" Foreground="#2563EB" Background="#E2E8F0" BorderThickness="0"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Przycisk startu i przerwania -->
                        <DockPanel Grid.Row="5" Margin="0,4,0,0">
                            <TextBlock Text="Wymagane uprawnienia administratora do operacji na dyskach i BitLocker." Foreground="#64748B" FontSize="11" VerticalAlignment="Center" DockPanel.Dock="Left"/>
                            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" DockPanel.Dock="Right">
                                <Button Name="btnCancelDiskOp" Content="Przerwij skan / zerowanie" Style="{StaticResource SecondaryButton}" Height="36" Margin="0,0,10,0" IsEnabled="False"/>
                                <Button Name="btnStartSanitize" Content="Rozpocznij Crypto-Shredding BitLockerem" Style="{StaticResource PrimaryButton}" Background="#DC2626" Height="36" Padding="20,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Grid>
                </ScrollViewer>
            </TabItem>
'@
}

function Initialize-TabSanitize {
$tabSanitize = $window.FindName("tabSanitize")
$cmbSanitizeDrives = $window.FindName("cmbSanitizeDrives")
$btnRefreshDrives = $window.FindName("btnRefreshDrives")
$btnCheckDiskHealth = $window.FindName("btnCheckDiskHealth")
$btnPrepareDisk = $window.FindName("btnPrepareDisk")
$btnClearPartitions = $window.FindName("btnClearPartitions")
$lblDiskModel = $window.FindName("lblDiskModel")
$lblDiskBusType = $window.FindName("lblDiskBusType")
$lblDiskHealth = $window.FindName("lblDiskHealth")
$lblDiskBitLocker = $window.FindName("lblDiskBitLocker")
$lblDiskTempErrors = $window.FindName("lblDiskTempErrors")
$chkClearPartitionsFirst = $window.FindName("chkClearPartitionsFirst")
$chkFullDiskCrypto = $window.FindName("chkFullDiskCrypto")
$chkFormatAfterCrypto = $window.FindName("chkFormatAfterCrypto")
$cmbSanitizeFs = $window.FindName("cmbSanitizeFs")
$txtSanitizeLabel = $window.FindName("txtSanitizeLabel")
$lblSanitizeStatus = $window.FindName("lblSanitizeStatus")
$lblSanitizePercent = $window.FindName("lblSanitizePercent")
$pbSanitizeProgress = $window.FindName("pbSanitizeProgress")
$btnStartSanitize = $window.FindName("btnStartSanitize")
$btnSurfaceScan = $window.FindName("btnSurfaceScan")
$btnRepairVolume = $window.FindName("btnRepairVolume")
$btnZeroFillDisk = $window.FindName("btnZeroFillDisk")
$txtSkipStartGB = $window.FindName("txtSkipStartGB")
$txtSkipEndGB = $window.FindName("txtSkipEndGB")
$btnCreateOffsetPart = $window.FindName("btnCreateOffsetPart")
$btnCancelDiskOp = $window.FindName("btnCancelDiskOp")

# LOGIKA: SANITYZACJA I DIAGNOSTYKA DYSKOW (ZAKLADKA 5)
# ============================================================

$script:discoveredDiskHierarchy = @()

function Update-SanitizeDriveList {
    $cmbSanitizeDrives.Items.Clear()
    $lblDiskModel.Text = "-"
    $lblDiskBusType.Text = "-"
    $lblDiskHealth.Text = "-"
    $lblDiskBitLocker.Text = "-"
    $lblDiskTempErrors.Text = "-"

    try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

    $script:discoveredDiskHierarchy = ToolboxEngine\Get-StorageDriveHierarchy
    if (-not $script:discoveredDiskHierarchy -or $script:discoveredDiskHierarchy.Count -eq 0) {
        $item = New-Object System.Windows.Controls.ComboBoxItem
        $item.Content = "(Brak dyskow zewnetrznych - C: jest zabezpieczony)"
        $item.IsEnabled = $false
        $cmbSanitizeDrives.Items.Add($item) | Out-Null
        $cmbSanitizeDrives.SelectedIndex = 0
        $lblSanitizeStatus.Text = "Brak podlaczonych nosnikow zewnetrznych lub dodatkowych dyskow niesystemowych."
        $btnStartSanitize.IsEnabled = $false
        $btnCheckDiskHealth.IsEnabled = $false
        $btnPrepareDisk.IsEnabled = $false
        $btnClearPartitions.IsEnabled = $false
        return
    }

    $firstSelectableIndex = -1

    foreach ($disk in $script:discoveredDiskHierarchy) {
        $dNum = $disk.DiskNumber
        $dModel = $disk.Model
        $dSize = $disk.SizeGB
        $dBus = $disk.BusType
        $dStyle = $disk.PartitionStyle
        $parts = $disk.Partitions

        $wholeDiskInfo = [PSCustomObject]@{
            IsWholeDisk      = $true
            DiskNumber       = $dNum
            DriveLetter      = $null
            Label            = if ($parts.Count -gt 0) { "Wszystkie partycje ($($parts.Count))" } else { "(Stan RAW)" }
            FileSystem       = if ($dStyle -eq 'RAW') { "RAW" } else { $dStyle }
            SizeGB           = $dSize
            FreeGB           = 0
            PartitionNumber  = $null
            Model            = $dModel
            BusType          = $dBus
            MediaType        = "Dysk fizyczny"
            HealthStatus     = $disk.HealthStatus
            BitLockerStatus  = "Operacja na calym dysku"
            BitLockerPercent = 0
            NeedsSetup       = ($parts.Count -eq 0 -or $dStyle -eq 'RAW')
            PartitionCount   = $parts.Count
        }

        # 1. Naglowek dysku fizycznego
        $headerItem = New-Object System.Windows.Controls.ComboBoxItem
        $headerItem.Content = "[Dysk $dNum] $dModel ($dSize GB, $dBus, $dStyle)"
        $headerItem.FontWeight = [System.Windows.FontWeights]::Bold
        $headerItem.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#E2E8F0")
        $headerItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#0F172A")
        $headerItem.Padding = [System.Windows.Thickness]::new(6, 4, 6, 4)
        $headerItem.Tag = $wholeDiskInfo
        $hIdx = $cmbSanitizeDrives.Items.Add($headerItem)
        if ($firstSelectableIndex -lt 0 -and -not $disk.IsZeroSize) {
            $firstSelectableIndex = $hIdx
        }

        if ($disk.IsZeroSize) {
            # Sloty czytnikow kart bez nosnika
            $emptyItem = New-Object System.Windows.Controls.ComboBoxItem
            $emptyItem.Content = "   \-- (Czytnik pusty / brak nosnika - 0 GB)"
            $emptyItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#94A3B8")
            $emptyItem.Padding = [System.Windows.Thickness]::new(18, 2, 6, 2)
            $emptyItem.Tag = $wholeDiskInfo
            $cmbSanitizeDrives.Items.Add($emptyItem) | Out-Null
        } elseif (-not $parts -or $parts.Count -eq 0) {
            # Dysk fizyczny surowy (RAW) bez partycji
            $rawItem = New-Object System.Windows.Controls.ComboBoxItem
            $rawItem.Content = "   \-- (Dysk surowy RAW - brak istniejacych partycji)"
            $rawItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#D97706")
            $rawItem.Padding = [System.Windows.Thickness]::new(18, 2, 6, 2)
            $rawItem.Tag = $wholeDiskInfo
            $rawIdx = $cmbSanitizeDrives.Items.Add($rawItem)
            if ($firstSelectableIndex -lt 0) { $firstSelectableIndex = $rawIdx }
        } else {
            # Wpis calego dysku (jesli dysk posiada wiecej niz 1 partycje)
            if ($parts.Count -gt 1) {
                $allPartsItem = New-Object System.Windows.Controls.ComboBoxItem
                $allPartsItem.Content = "   |-- (Caly dysk $dNum) - Wszystkie partycje ($($parts.Count))"
                $allPartsItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#475569")
                $allPartsItem.Padding = [System.Windows.Thickness]::new(18, 2, 6, 2)
                $allPartsItem.Tag = $wholeDiskInfo
                $cmbSanitizeDrives.Items.Add($allPartsItem) | Out-Null
            }

            # Wypisanie poszczegolnych partycji i woluminow
            for ($i = 0; $i -lt $parts.Count; $i++) {
                $p = $parts[$i]
                $isLast = ($i -eq ($parts.Count - 1))
                $prefix = if ($isLast) { "   \-- " } else { "   |-- " }

                $partItem = New-Object System.Windows.Controls.ComboBoxItem
                if ($p.DriveLetter) {
                    $partItem.Content = "$prefix$($p.DriveLetter) [$($p.Label)] - Partycja $($p.PartitionNumber) ($($p.SizeGB) GB, $($p.FileSystem))"
                } else {
                    $partItem.Content = "$prefix[Brak litery] - Partycja $($p.PartitionNumber) ($($p.SizeGB) GB, $($p.FileSystem))"
                }
                $partItem.Padding = [System.Windows.Thickness]::new(18, 2, 6, 2)
                $partItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#0F172A")
                $partItem.Tag = $p
                $pIdx = $cmbSanitizeDrives.Items.Add($partItem)
                if ($firstSelectableIndex -lt 0 -or $p.DriveLetter) {
                    $firstSelectableIndex = $pIdx
                }
            }
        }
    }

    if ($firstSelectableIndex -ge 0) {
        $cmbSanitizeDrives.SelectedIndex = $firstSelectableIndex
    } else {
        $cmbSanitizeDrives.SelectedIndex = 0
    }

    $lblSanitizeStatus.Text = "Wybierz dysk lub partycje i kliknij 'Rozpocznij Crypto-Shredding BitLockerem'."
    $btnStartSanitize.IsEnabled = $true
    $btnCheckDiskHealth.IsEnabled = $true
    $btnPrepareDisk.IsEnabled = $true
    $btnClearPartitions.IsEnabled = $true
}

$cmbSanitizeDrives.Add_SelectionChanged({
    $selected = $cmbSanitizeDrives.SelectedItem
    if ($selected -and $selected.Tag) {
        $info = $selected.Tag
        if ($info.IsWholeDisk) {
            $lblDiskModel.Text = "$($info.Model) ($($info.SizeGB) GB)"
            $lblDiskBusType.Text = "$($info.BusType) / Dysk fizyczny ($($info.FileSystem))"
            $lblDiskHealth.Text = "$($info.HealthStatus)"
            $lblDiskBitLocker.Text = if ($info.NeedsSetup) { "Niedostepny (Wymaga inicjalizacji)" } else { "Wybierz partycje lub zaznacz nowe partycjonowanie" }
        } else {
            $lblDiskModel.Text = "$($info.Model) ($($info.SizeGB) GB)"
            $lblDiskBusType.Text = "$($info.BusType) / Partycja $($info.PartitionNumber)"
            $lblDiskHealth.Text = "$($info.HealthStatus) ($($info.FileSystem))"
            $lblDiskBitLocker.Text = "$($info.BitLockerStatus) ($($info.BitLockerPercent)%)"
        }

        if ($info.SizeGB -le 0) {
            $lblSanitizeStatus.Text = "Ostrzezenie: Nosnik zglasza rozmiar 0 GB (brak karty w slocie czytnika). Wloz karte pamieci lub podlacz sprawny dysk."
            $btnStartSanitize.IsEnabled = $false
            $btnPrepareDisk.IsEnabled = $false
            $btnClearPartitions.IsEnabled = $false
        } else {
            $btnStartSanitize.IsEnabled = $true
            $btnPrepareDisk.IsEnabled = $true
            $btnClearPartitions.IsEnabled = $true
            if ($info.NeedsSetup) {
                $lblSanitizeStatus.Text = "Wybrany nosnik nie ma litery lub jest RAW. Uzyj 'Przygotuj (Litera/GPT)' lub kliknij 'Rozpocznij Crypto-Shredding BitLockerem'."
            } else {
                $lblSanitizeStatus.Text = "Nosnik gotowy do procedury Crypto-Shredding."
            }
        }
    }
})

$btnRefreshDrives.Add_Click({
    Write-Log "Odswiezanie listy dyskow niesystemowych (skanowanie szyny i buforow)..." "INFO"
    Update-SanitizeDriveList
    Write-Log "Zakonczono wyszukiwanie dyskow ($($script:discoveredDiskHierarchy.Count) fizycznych znalezionych)." "OK"
})

$btnCheckDiskHealth.Add_Click({
    $selected = $cmbSanitizeDrives.SelectedItem
    if (-not $selected -or -not $selected.Tag) {
        Write-Log "Nie wybrano prawidlowego dysku do diagnostyki." "WARN"
        return
    }

    $info = $selected.Tag
    $dl = $info.DriveLetter
    Write-Log "Pobieranie raportu diagnostycznego dla $dl..." "INFO"
    try {
        $rep = if ($info.DiskNumber -ne $null) {
            ToolboxEngine\Get-DiskHealthReport -DiskNumber $info.DiskNumber
        } else {
            ToolboxEngine\Get-DiskHealthReport -DriveLetter $dl
        }

        $lblDiskModel.Text = "$($rep.Model) ($($rep.SizeGB) GB)"
        $lblDiskBusType.Text = "$($rep.BusType) / $($rep.MediaType)"
        $lblDiskHealth.Text = "$($rep.HealthStatus) ($($rep.OperationalStatus))"
        $lblDiskTempErrors.Text = "Temp: $($rep.Temperature) | Bledy: R:$($rep.ReadErrors), W:$($rep.WriteErrors)"

        Write-Log "Diagnostyka dysku: Model: $($rep.Model), Szyna: $($rep.BusType), Stan: $($rep.HealthStatus), Temp: $($rep.Temperature)" "OK"
    } catch {
        Write-Log "Nie udalo sie pobrac pelnych danych SMART dla dysku: $_" "WARN"
    }
})

$btnPrepareDisk.Add_Click({
    $selected = $cmbSanitizeDrives.SelectedItem
    if (-not $selected -or -not $selected.Tag) {
        Write-Log "Nie wybrano dysku do przygotowania." "WARN"
        return
    }

    $info = $selected.Tag
    if ($info.SizeGB -le 0) {
        Write-Log "Blad: Wybrany nosnik zglasza rozmiar 0 GB (brak wlozonej karty w czytniku lub brak nosnika)." "ERROR"
        [System.Windows.MessageBox]::Show("Wybrany nosnik zglasza rozmiar 0 GB.`r`n`r`nUpewnij sie, ze karta pamieci jest wlozona do czytnika USB lub podlacz sprawny nosnik.", "Brak nosnika", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
        return
    }

    $diskNum = $info.DiskNumber
    if ($diskNum -eq $null -and $info.DriveLetter) {
        try {
            $p = Get-Partition -DriveLetter $info.DriveLetter.Substring(0, 1) -ErrorAction SilentlyContinue
            if ($p) { $diskNum = [int]$p.DiskNumber }
        } catch {}
    }

    if ($diskNum -eq $null) {
        Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do przygotowania." "ERROR"
        return
    }

    if (-not (Test-IsAdmin)) {
        Write-Log "Blad uprawnien: Przygotowanie partycji wymaga uprawnien Administratora." "ERROR"
        if (-not (Request-AdminElevationPrompt "Przygotowanie dysku/partycji")) {
            return
        }
        return
    }

    $fsChoice = "NTFS"
    if ($cmbSanitizeFs.Text -match 'exFAT') { $fsChoice = "exFAT" }
    elseif ($cmbSanitizeFs.Text -match 'FAT32') { $fsChoice = "FAT32" }
    $volLabel = $txtSanitizeLabel.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($volLabel)) { $volLabel = "Tested" }

    Write-Log "Przygotowywanie partycji dla dysku fizycznego $diskNum..." "INFO"
    try {
        $newLetter = ToolboxEngine\Mount-OrInitializeDisk -DiskNumber $diskNum -FileSystem $fsChoice -Label $volLabel -LogCallback ${function:Write-Log}
    } catch {
        Write-Log "Blad przygotowania dysku $diskNum`: $($_.Exception.Message)" "ERROR"
        return
    }
    if ($newLetter -is [array]) {
        $newLetter = ($newLetter | Where-Object { $_ -is [string] -and $_ -match '^[A-Za-z]:' } | Select-Object -Last 1)
    }
    if ($newLetter -match '([A-Za-z]:)') {
        $newLetter = $matches[1]
    }
    $newLetter = ([string]$newLetter).Trim()

    if ($newLetter) {
        Write-Log "Dysk fizyczny $diskNum zostal pomyslnie przygotowany (litera: $newLetter)." "OK"
        [System.Windows.MessageBox]::Show("Dysk $diskNum zostal pomyslnie przygotowany z litera $newLetter.", "Sukces", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
    } else {
        Write-Log "Blad podczas przygotowywania dysku $diskNum." "ERROR"
    }
    Update-SanitizeDriveList
})

$btnClearPartitions.Add_Click({
    $selected = $cmbSanitizeDrives.SelectedItem
    if (-not $selected -or -not $selected.Tag) {
        Write-Log "Nie wybrano dysku do usuniecia partycji." "WARN"
        return
    }

    $info = $selected.Tag
    if ($info.SizeGB -le 0) {
        Write-Log "Blad: Wybrany nosnik zglasza rozmiar 0 GB (brak wlozonej karty w czytniku lub brak nosnika)." "ERROR"
        [System.Windows.MessageBox]::Show("Wybrany nosnik zglasza rozmiar 0 GB.`r`n`r`nUpewnij sie, ze karta pamieci jest wlozona do czytnika USB lub podlacz sprawny nosnik.", "Brak nosnika", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
        return
    }

    $diskNum = $info.DiskNumber
    if ($diskNum -eq $null -and $info.DriveLetter) {
        try {
            $p = Get-Partition -DriveLetter $info.DriveLetter.Substring(0, 1) -ErrorAction SilentlyContinue
            if ($p) { $diskNum = [int]$p.DiskNumber }
        } catch {}
    }

    if ($diskNum -eq $null) {
        Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do wyczyszczenia." "ERROR"
        return
    }

    if (-not (Test-IsAdmin)) {
        Write-Log "Blad uprawnien: Usuniecie partycji dysku wymaga uprawnien Administratora." "ERROR"
        if (-not (Request-AdminElevationPrompt "Usuniecie partycji dysku")) {
            return
        }
        return
    }

    $msg = "OSTRZEZENIE SECOPS:`r`n`r`nCzy na pewno chcesz USUNAC WSZYSTKIE PARTYCJE z dysku fizycznego $diskNum ($($info.Model))?`r`n`r`nWszystkie istniejace woluminy, dane i tablica partycji zostana bezpowrotnie skasowane, a dysk stanie sie surowy (RAW).`r`n`r`nCzy kontynuowac?"
    $res = [System.Windows.MessageBox]::Show($msg, "Potwierdzenie usuniecia wszystkich partycji", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
    if ($res -ne [System.Windows.MessageBoxResult]::Yes) {
        Write-Log "Anulowano usuwanie partycji dysku $diskNum." "INFO"
        return
    }

    Write-Log "Rozpoczynanie usuwania wszystkich partycji z dysku fizycznego $diskNum..." "INFO"
    try {
        $success = ToolboxEngine\Clear-StorageDisk -DiskNumber $diskNum -RemoveData -LogCallback ${function:Write-Log}
    } catch {
        Write-Log "Blad usuwania partycji dysku $diskNum`: $($_.Exception.Message)" "ERROR"
        return
    }
    if ($success) {
        Write-Log "Wszystkie partycje z dysku $diskNum zostaly usuniete pomyslnie (dysk RAW)." "OK"
        [System.Windows.MessageBox]::Show("Wszystkie partycje z dysku $diskNum zostaly pomyslnie usuniete.`r`nDysk ma status surowy (RAW).", "Partycje usuniete", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
    } else {
        Write-Log "Operacja usuwania partycji dysku $diskNum zakonczona niepowodzeniem." "ERROR"
    }
    Update-SanitizeDriveList
})

$btnStartSanitize.Add_Click({
    $selected = $cmbSanitizeDrives.SelectedItem
    if (-not $selected -or -not $selected.Tag) {
        Write-Log "Wybierz dysk z listy przed rozpoczeciem sanityzacji." "WARN"
        return
    }

    $info = $selected.Tag
    $dl = $info.DriveLetter
    $mountPoint = $dl
    if ($info.SizeGB -le 0) {
        Write-Log "Blad: Wybrany nosnik zglasza rozmiar 0 GB (brak wlozonej karty w czytniku lub brak nosnika)." "ERROR"
        [System.Windows.MessageBox]::Show("Wybrany nosnik zglasza rozmiar 0 GB.`r`n`r`nUpewnij sie, ze karta pamieci jest wlozona do czytnika USB lub podlacz sprawny nosnik.", "Brak nosnika", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
        return
    }

    $diskNum = $info.DiskNumber

    if ($diskNum -eq $null -and $dl) {
        try {
            $p = Get-Partition -DriveLetter $dl.Substring(0, 1) -ErrorAction SilentlyContinue
            if ($p) { $diskNum = [int]$p.DiskNumber }
        } catch {}
    }

    if (-not (Test-IsAdmin)) {
        Write-Log "Blad uprawnien: Zarzadzanie BitLocker i formatowanie wymaga uprawnien Administratora." "ERROR"
        if (-not (Request-AdminElevationPrompt "Operacje BitLocker i niszczenie dyskow")) {
            return
        }
        return
    }

    $msg = "OSTRZEZENIE SECOPS:`r`n`r`nCzy na pewno chcesz bezpowrotnie zniszczyc wszystkie dane na wybranym nosniku ($($info.Model), $mountPoint)?`r`n`r`nCaly nosnik zostanie zaszyfrowany pelnym algorytmem BitLocker, a nastepnie sformatowany (Crypto-Shredding). Tej operacji nie mozna cofnac!"
    $res = [System.Windows.MessageBox]::Show($msg, "Potwierdzenie niszczenia danych", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
    if ($res -ne [System.Windows.MessageBoxResult]::Yes) {
        Write-Log "Operacja Crypto-Shredding dla nosnika zostala anulowana przez uzytkownika." "INFO"
        return
    }

    $fullDisk = [bool]$chkFullDiskCrypto.IsChecked
    $formatAfter = [bool]$chkFormatAfterCrypto.IsChecked
    $clearPartitionsFirst = [bool]$chkClearPartitionsFirst.IsChecked
    $fsChoice = "NTFS"
    if ($cmbSanitizeFs.Text -match 'exFAT') { $fsChoice = "exFAT" }
    elseif ($cmbSanitizeFs.Text -match 'FAT32') { $fsChoice = "FAT32" }
    $volLabel = $txtSanitizeLabel.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($volLabel)) { $volLabel = "Tested" }

    $btnStartSanitize.IsEnabled = $false
    $btnRefreshDrives.IsEnabled = $false
    $btnCheckDiskHealth.IsEnabled = $false
    $btnPrepareDisk.IsEnabled = $false
    $btnClearPartitions.IsEnabled = $false
    $pbSanitizeProgress.Value = 0
    $lblSanitizePercent.Text = "0%"
    $lblSanitizeStatus.Text = "Inicjalizacja procedury..."

    try {
        if ($clearPartitionsFirst -and $diskNum -ne $null) {
            Write-Log "Zaznaczono opcje usuniecia wszystkich partycji przed Crypto-Shreddingiem. Czyszczenie dysku $diskNum..." "INFO"
            try {
                $clearOk = ToolboxEngine\Clear-StorageDisk -DiskNumber $diskNum -RemoveData -LogCallback ${function:Write-Log}
            } catch {
                Write-Log "Blad czyszczenia partycji dysku $diskNum`: $($_.Exception.Message)" "ERROR"
                return
            }
            if (-not $clearOk) {
                Write-Log "Nie udalo sie wyczyscic partycji dysku $diskNum. Przerwanie procedury." "ERROR"
                return
            }
            $info.NeedsSetup = $true
        }

        if ($info.NeedsSetup -or -not $mountPoint -or $mountPoint -match '^\(Dysk') {
            if ($diskNum -eq $null) {
                Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do utworzenia woluminu." "ERROR"
                return
            }
            Write-Log "Nosnik wymaga przygotowania partycji i litery przed szyfrowaniem BitLocker..." "INFO"
            try {
                $prepLetter = ToolboxEngine\Mount-OrInitializeDisk -DiskNumber $diskNum -FileSystem $fsChoice -Label $volLabel -LogCallback ${function:Write-Log}
            } catch {
                Write-Log "Blad przygotowania dysku $diskNum`: $($_.Exception.Message)" "ERROR"
                return
            }
            if ($prepLetter -is [array]) {
                $prepLetter = ($prepLetter | Where-Object { $_ -is [string] -and $_ -match '^[A-Za-z]:' } | Select-Object -Last 1)
            }
            if ($prepLetter -match '([A-Za-z]:)') {
                $prepLetter = $matches[1]
            }
            $prepLetter = ([string]$prepLetter).Trim()

            if (-not $prepLetter) {
                Write-Log "Nie udalo sie zainicjalizowac dysku do sanityzacji." "ERROR"
                return
            }
            $mountPoint = $prepLetter
        }

        if ($mountPoint -match '([A-Za-z]:)') {
            $mountPoint = $matches[1]
        }
        $mountPoint = ([string]$mountPoint).Trim()

        Write-Log "Uruchamianie Crypto-Shredding na dysku $mountPoint (FullDisk: $fullDisk, Format: $formatAfter, FS: $fsChoice)..." "INFO"

        $progBlock = {
            param($percent, $status)
            $window.Dispatcher.Invoke([Action]{
                $pbSanitizeProgress.Value = $percent
                $lblSanitizePercent.Text = "$percent%"
                $lblSanitizeStatus.Text = $status
            }, [System.Windows.Threading.DispatcherPriority]::Background)
        }

        $logBlock = {
            param($msg, $type)
            Write-Log $msg $type
        }

        $result = ToolboxEngine\Start-BitLockerCryptoShred -DriveLetter $mountPoint `
                                            -FullDisk $fullDisk `
                                            -FormatAfter $formatAfter `
                                            -FileSystem $fsChoice `
                                            -NewVolumeLabel $volLabel `
                                            -ProgressCallback $progBlock `
                                            -LogCallback $logBlock

        if ($result) {
            Write-Log "Procedura Crypto-Shredding dla dysku $mountPoint zostala pomyslnie zakonczona." "OK"
            [System.Windows.MessageBox]::Show("Sanityzacja dysku $mountPoint zakonczona pomyslnie!`r`nDane zostaly zniszczone kryptograficznie (NIST SP 800-88 Crypto-Shredding).", "Sukces", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        } else {
            Write-Log "Procedura sanityzacji dla dysku $mountPoint zakonczona bledem." "ERROR"
        }
    } catch {
        Write-Log "Krytyczny wyjatek w procedurze sanityzacji: $($_.Exception.Message)" "ERROR"
    } finally {
        $btnStartSanitize.IsEnabled = $true
        $btnRefreshDrives.IsEnabled = $true
        $btnCheckDiskHealth.IsEnabled = $true
        $btnPrepareDisk.IsEnabled = $true
        $btnClearPartitions.IsEnabled = $true
        $btnSurfaceScan.IsEnabled = $true
        $btnRepairVolume.IsEnabled = $true
        $btnZeroFillDisk.IsEnabled = $true
        $btnCreateOffsetPart.IsEnabled = $true
        $btnCancelDiskOp.IsEnabled = $false
        Update-SanitizeDriveList
    }
})

function Set-DiskActionButtonsState ([bool]$running) {
    $enabled = (-not $running)
    $btnStartSanitize.IsEnabled = $enabled
    $btnRefreshDrives.IsEnabled = $enabled
    $btnCheckDiskHealth.IsEnabled = $enabled
    $btnPrepareDisk.IsEnabled = $enabled
    $btnClearPartitions.IsEnabled = $enabled
    $btnSurfaceScan.IsEnabled = $enabled
    $btnRepairVolume.IsEnabled = $enabled
    $btnZeroFillDisk.IsEnabled = $enabled
    $btnCreateOffsetPart.IsEnabled = $enabled
    $btnCancelDiskOp.IsEnabled = $running
}

function Resolve-SelectedDiskContext {
    $selected = $cmbSanitizeDrives.SelectedItem
    if (-not $selected -or -not $selected.Tag) {
        Write-Log "Wybierz najpierw nosnik z listy." "WARN"
        return $null
    }
    $info = $selected.Tag
    if ($info.SizeGB -le 0) {
        Write-Log "Blad: Wybrany nosnik zglasza rozmiar 0 GB." "ERROR"
        return $null
    }
    $diskNum = $info.DiskNumber
    if ($diskNum -eq $null -and $info.DriveLetter) {
        try {
            $p = Get-Partition -DriveLetter $info.DriveLetter.Substring(0, 1) -ErrorAction SilentlyContinue
            if ($p) { $diskNum = [int]$p.DiskNumber }
        } catch {}
    }
    return [PSCustomObject]@{ Info = $info; DiskNumber = $diskNum; DriveLetter = $info.DriveLetter }
}

$btnCancelDiskOp.Add_Click({
    [ToolboxEngine.RawDiskIO]::CancelRequested = $true
    Write-Log "Wyslano zadanie przerwania biezacej operacji dyskowej..." "WARN"
})

$btnSurfaceScan.Add_Click({
    $ctx = Resolve-SelectedDiskContext
    if (-not $ctx -or $ctx.DiskNumber -eq $null) {
        Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do skanu powierzchni." "ERROR"
        return
    }
    if (-not (Test-IsAdmin)) {
        Request-AdminElevationPrompt "Skan powierzchni dysku fizycznego" | Out-Null
        return
    }

    $progBlock = {
        param($percent, $status)
        $window.Dispatcher.Invoke([Action]{
            $pbSanitizeProgress.Value = $percent
            $lblSanitizePercent.Text = "$percent%"
            $lblSanitizeStatus.Text = $status
        }, [System.Windows.Threading.DispatcherPriority]::Background)
    }

    Set-DiskActionButtonsState $true
    try {
        $scanRes = ToolboxEngine\Test-DiskSurfaceRead -DiskNumber $ctx.DiskNumber -ProgressCallback $progBlock -LogCallback ${function:Write-Log}
        if ($scanRes -and $scanRes.Completed) {
            if ($scanRes.SuggestedSkipStartGB -gt 0 -or $scanRes.SuggestedSkipEndGB -gt 0) {
                $txtSkipStartGB.Text = [string]$scanRes.SuggestedSkipStartGB
                $txtSkipEndGB.Text = [string]$scanRes.SuggestedSkipEndGB
            }
            $summaryMsg = "Skan powierzchni Dysku $($ctx.DiskNumber) zakonczony.`r`nUszkodzone bloki (64 KB): $($scanRes.ErrorBlocks)`r`nSpowolnione bloki: $($scanRes.SlowBlocks)"
            [System.Windows.MessageBox]::Show($summaryMsg, "Raport skanu powierzchni", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        }
    } catch {
        Write-Log "Blad podczas skanu powierzchni: $($_.Exception.Message)" "ERROR"
    } finally {
        Set-DiskActionButtonsState $false
    }
})

$btnRepairVolume.Add_Click({
    $ctx = Resolve-SelectedDiskContext
    if (-not $ctx) { return }
    $dl = $ctx.DriveLetter
    if (-not $dl -or $dl -match '^\(Dysk' -or $dl -notmatch '[A-Za-z]:') {
        Write-Log "Naprawa chkdsk /r wymaga wybranej partycji z litera dysku (np. E:)." "WARN"
        return
    }
    if (-not (Test-IsAdmin)) {
        Request-AdminElevationPrompt "Naprawa woluminu chkdsk /r" | Out-Null
        return
    }

    $progBlock = {
        param($percent, $status)
        $window.Dispatcher.Invoke([Action]{
            $pbSanitizeProgress.Value = $percent
            $lblSanitizePercent.Text = "$percent%"
            $lblSanitizeStatus.Text = $status
        }, [System.Windows.Threading.DispatcherPriority]::Background)
    }

    Set-DiskActionButtonsState $true
    try {
        $ok = ToolboxEngine\Repair-StorageVolumeSectors -DriveLetter $dl -ProgressCallback $progBlock -LogCallback ${function:Write-Log}
        if ($ok) {
            [System.Windows.MessageBox]::Show("Naprawa woluminu $dl (chkdsk /r) zostala zakonczona.", "Sukces", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        }
    } catch {
        Write-Log "Blad podczas naprawy woluminu: $($_.Exception.Message)" "ERROR"
    } finally {
        Set-DiskActionButtonsState $false
        Update-SanitizeDriveList
    }
})

$btnZeroFillDisk.Add_Click({
    $ctx = Resolve-SelectedDiskContext
    if (-not $ctx -or $ctx.DiskNumber -eq $null) {
        Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do zerowania." "ERROR"
        return
    }
    if (-not (Test-IsAdmin)) {
        Request-AdminElevationPrompt "Pelne zerowanie dysku fizycznego" | Out-Null
        return
    }

    $confirmMsg = "OSTRZEZENIE SECOPS:`r`n`r`nPelne zerowanie bezpowrotnie usunie wszystkie partycje i nadpisze kazdy sektor Dysku $($ctx.DiskNumber) ($($ctx.Info.Model)) zerami, aby wymusic realokacje uszkodzonych sektorow przez kontroler.`r`n`r`nCzy na pewno kontynuowac?"
    if ([System.Windows.MessageBox]::Show($confirmMsg, "Potwierdzenie zerowania dysku", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning) -ne [System.Windows.MessageBoxResult]::Yes) {
        Write-Log "Zerowanie Dysku $($ctx.DiskNumber) anulowane przez uzytkownika." "INFO"
        return
    }

    $fsChoice = "NTFS"
    if ($cmbSanitizeFs.Text -match 'exFAT') { $fsChoice = "exFAT" }
    elseif ($cmbSanitizeFs.Text -match 'FAT32') { $fsChoice = "FAT32" }
    $volLabel = $txtSanitizeLabel.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($volLabel)) { $volLabel = "Tested" }

    $progBlock = {
        param($percent, $status)
        $window.Dispatcher.Invoke([Action]{
            $pbSanitizeProgress.Value = $percent
            $lblSanitizePercent.Text = "$percent%"
            $lblSanitizeStatus.Text = $status
        }, [System.Windows.Threading.DispatcherPriority]::Background)
    }

    Set-DiskActionButtonsState $true
    try {
        $ok = ToolboxEngine\Start-DiskZeroFill -DiskNumber $ctx.DiskNumber `
                                               -FormatAfter:([bool]$chkFormatAfterCrypto.IsChecked) `
                                               -FileSystem $fsChoice `
                                               -NewVolumeLabel $volLabel `
                                               -ProgressCallback $progBlock `
                                               -LogCallback ${function:Write-Log}
        if ($ok) {
            [System.Windows.MessageBox]::Show("Pelne zerowanie Dysku $($ctx.DiskNumber) zakonczone bez twardych bledow zapisu.", "Sukces", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        }
    } catch {
        Write-Log "Blad podczas zerowania dysku: $($_.Exception.Message)" "ERROR"
    } finally {
        Set-DiskActionButtonsState $false
        Update-SanitizeDriveList
    }
})

$btnCreateOffsetPart.Add_Click({
    $ctx = Resolve-SelectedDiskContext
    if (-not $ctx -or $ctx.DiskNumber -eq $null) {
        Write-Log "Nie udalo sie ustalic numeru dysku fizycznego do utworzenia partycji." "ERROR"
        return
    }
    if (-not (Test-IsAdmin)) {
        Request-AdminElevationPrompt "Partycjonowanie z przesunieciem stref" | Out-Null
        return
    }

    $skipStart = 0.0
    $skipEnd = 0.0
    if (-not [double]::TryParse($txtSkipStartGB.Text.Trim().Replace(',', '.'), [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$skipStart)) {
        Write-Log "Nieprawidlowa wartosc 'Pomin poczatek (GB)'." "WARN"
        return
    }
    if (-not [double]::TryParse($txtSkipEndGB.Text.Trim().Replace(',', '.'), [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$skipEnd)) {
        Write-Log "Nieprawidlowa wartosc 'Pomin koniec (GB)'." "WARN"
        return
    }

    $confirmMsg = "OSTRZEZENIE SECOPS:`r`n`r`nUtworzenie partycji z przesunieciem usunie istniejace partycje na Dysku $($ctx.DiskNumber) ($($ctx.Info.Model)) i utworzy nowa partycje pomijajac pierwsze $skipStart GB oraz ostatnie $skipEnd GB.`r`n`r`nCzy kontynuowac?"
    if ([System.Windows.MessageBox]::Show($confirmMsg, "Potwierdzenie izolacji strefy", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning) -ne [System.Windows.MessageBoxResult]::Yes) {
        return
    }

    $fsChoice = "NTFS"
    if ($cmbSanitizeFs.Text -match 'exFAT') { $fsChoice = "exFAT" }
    elseif ($cmbSanitizeFs.Text -match 'FAT32') { $fsChoice = "FAT32" }
    $volLabel = $txtSanitizeLabel.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($volLabel)) { $volLabel = "Isolated" }

    Set-DiskActionButtonsState $true
    try {
        $newDl = ToolboxEngine\New-DiskPartitionWithOffset -DiskNumber $ctx.DiskNumber `
                                                           -SkipStartGB $skipStart `
                                                           -SkipEndGB $skipEnd `
                                                           -FileSystem $fsChoice `
                                                           -Label $volLabel `
                                                           -LogCallback ${function:Write-Log}
        if ($newDl) {
            [System.Windows.MessageBox]::Show("Utworzono izolowana partycje $newDl na Dysku $($ctx.DiskNumber) (pominieto: poczatek=$skipStart GB, koniec=$skipEnd GB).", "Sukces", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        }
    } catch {
        Write-Log "Blad tworzenia partycji z przesunieciem: $($_.Exception.Message)" "ERROR"
    } finally {
        Set-DiskActionButtonsState $false
        Update-SanitizeDriveList
    }
})

Update-SanitizeDriveList
}
