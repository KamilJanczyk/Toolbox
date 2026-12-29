function Get-TabMKVXaml {
    return @'
            <TabItem Name="tabMkv" Header="Konwerter Wideo (MKV)">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" Background="#FFFFFF" MinHeight="380">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <StackPanel Grid.Row="0" Margin="0,0,0,10">
                            <TextBlock Text="Plik wideo lub folder (obsluguje przeciaganie plikow Drag &amp; Drop):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="110"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="110"/>
                                </Grid.ColumnDefinitions>
                                <TextBox Grid.Column="0" Name="txtMkvPath"/>
                                <Button Grid.Column="2" Name="btnBrowseMkvFile" Content="Wybierz plik..." Style="{StaticResource SecondaryButton}"/>
                                <Button Grid.Column="4" Name="btnBrowseMkvFolder" Content="Wybierz folder..." Style="{StaticResource SecondaryButton}"/>
                            </Grid>
                        </StackPanel>

                        <Grid Grid.Row="1" Margin="0,0,0,10">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="16"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <!-- Lewa kolumna: Kodek i Enkoder GPU -->
                            <GroupBox Grid.Column="0" Header="Kodek i Akceleracja Sprzetowa (GPU)">
                                <StackPanel Margin="4">
                                    <TextBlock Text="Akcelerator sprzetowy enkodera:" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <ComboBox Name="cmbMkvEncoder" SelectedIndex="0" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                        <ComboBoxItem Content="Auto (Wykryj karte GPU w locie)"/>
                                        <ComboBoxItem Content="NVIDIA NVENC (nvenc - sprzetowy)"/>
                                        <ComboBoxItem Content="Intel QuickSync (qsv - sprzetowy)"/>
                                        <ComboBoxItem Content="AMD AMF (amf - sprzetowy)"/>
                                        <ComboBoxItem Content="Procesor CPU (libx264/libx265 - programowy)"/>
                                    </ComboBox>

                                    <TextBlock Text="Kodek docelowy wideo:" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <ComboBox Name="cmbMkvCodec" SelectedIndex="0" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8">
                                        <ComboBoxItem Content="H.264 / AVC (Płynny CFR, maksymalna kompatybilnosc i jakosc - CRF 18)"/>
                                        <ComboBoxItem Content="Bezstratna kopia (copy - 100% jakosci zrodla / remux)"/>
                                        <ComboBoxItem Content="H.265 / HEVC (Wysoka kompresja -50% miejsca)"/>
                                    </ComboBox>
                                </StackPanel>
                            </GroupBox>

                            <!-- Prawa kolumna: Opcje wsadowe -->
                            <GroupBox Grid.Column="2" Header="Opcje wsadowe i rekursja">
                                <StackPanel Margin="4">
                                    <CheckBox Name="chkMkvRecurse" Content="Przeszukuj podkatalogi rekursywnie (-Recurse)"/>
                                    <CheckBox Name="chkMkvDeleteOriginal" Content="Usun oryginalne pliki po zakonczonej konwersji (-DeleteOriginal)"/>
                                    <TextBlock Text="Wskazowka: Napisy wbudowane (SRT/ASS/PGS) oraz sciezki audio sa automatycznie zachowywane w pliku MKV." Foreground="#64748B" FontSize="11" Margin="0,6,0,0"/>
                                </StackPanel>
                            </GroupBox>
                        </Grid>

                        <!-- Pasek postepu konwersji wideo (FFmpeg) -->
                        <StackPanel Grid.Row="2" Margin="0,4,0,10" VerticalAlignment="Top">
                            <DockPanel Margin="0,0,0,3">
                                <TextBlock Text="Postep konwersji wideo (FFmpeg):" FontSize="11" FontWeight="SemiBold" DockPanel.Dock="Left"/>
                                <TextBlock Name="lblMkvProgress" Text="Gotowy do pracy" FontSize="11" Foreground="#64748B" HorizontalAlignment="Right"/>
                            </DockPanel>
                            <ProgressBar Name="pbMkvProgress" Height="14" Minimum="0" Maximum="100" Value="0" Background="#E2E8F0" Foreground="#2563EB" BorderThickness="0"/>
                        </StackPanel>

                        <StackPanel Grid.Row="3" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,6,0,0">
                            <Button Name="btnConvertMkv" Content="Uruchom konwersje do MKV" Style="{StaticResource PrimaryButton}"/>
                        </StackPanel>
                    </Grid>
                </ScrollViewer>
            </TabItem>

'@
}

function Initialize-TabMKV {
$txtMkvPath = $window.FindName("txtMkvPath")
$btnBrowseMkvFile = $window.FindName("btnBrowseMkvFile")
$btnBrowseMkvFolder = $window.FindName("btnBrowseMkvFolder")
$cmbMkvEncoder = $window.FindName("cmbMkvEncoder")
$cmbMkvCodec = $window.FindName("cmbMkvCodec")
$chkMkvRecurse = $window.FindName("chkMkvRecurse")
$chkMkvDeleteOriginal = $window.FindName("chkMkvDeleteOriginal")
$btnConvertMkv = $window.FindName("btnConvertMkv")
$pbMkvProgress = $window.FindName("pbMkvProgress")
$lblMkvProgress = $window.FindName("lblMkvProgress")

# LOGIKA: KONWERTER WIDEO (MKV) (Opcja A)
# ============================================================

$btnBrowseMkvFile.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = "Wybierz plik wideo do konwersji"
    $dlg.Filter = "Pliki wideo|*.mp4;*.avi;*.mov;*.wmv;*.flv;*.webm;*.ts;*.m2ts;*.mts;*.mpg;*.mpeg;*.m4v|Wszystkie pliki|*.*"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtMkvPath.Text = $dlg.FileName
    }
})

$btnBrowseMkvFolder.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = "Wybierz folder zawierajacy pliki wideo (lokalny lub sieciowy \\serwer\udzial)"
    $dlg.Filter = "Foldery|*.none"
    $dlg.ValidateNames = $false
    $dlg.CheckFileExists = $false
    $dlg.CheckPathExists = $true
    $dlg.FileName = "Wybierz ten folder"

    $currentDir = $txtMkvPath.Text.Trim().Trim('"', "'")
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
            $txtMkvPath.Text = $selectedPath
        }
    }
})

$btnConvertMkv.Add_Click({
    $targetPath = $txtMkvPath.Text.Trim().Trim('"', "'")
    if ([string]::IsNullOrWhiteSpace($targetPath) -or -not (Test-Path -LiteralPath $targetPath)) {
        Write-Log "Wskazana sciezka nie istnieje: $targetPath" "WARN"
        return
    }

    if (-not (Ensure-FFmpeg -LogCallback ${function:Write-Log})) { return }

    $recurse = $chkMkvRecurse.IsChecked
    $delOrig = $chkMkvDeleteOriginal.IsChecked
    $encoderChoice = $cmbMkvEncoder.Text
    $codecChoice = $cmbMkvCodec.Text

    $supportedExts = @('.mp4', '.avi', '.mov', '.wmv', '.flv', '.webm', '.ts', '.m2ts', '.mts', '.mpg', '.mpeg', '.m4v')

    $btnConvertMkv.IsEnabled = $false
    try {
        $pbMkvProgress.Value = 0
        $lblMkvProgress.Text = "Rozpoczynam konwersje..."
        $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

        $okCount = 0
        $failCount = 0

        if (Test-Path -LiteralPath $targetPath -PathType Leaf) {
            $file = Get-Item -LiteralPath $targetPath
            $outMkv = Join-Path $file.DirectoryName ("$($file.BaseName).mkv")

            $progCallback = {
                param([double]$pct, [string]$status)
                $window.Dispatcher.Invoke([Action]{
                    $pbMkvProgress.Value = $pct
                    $lblMkvProgress.Text = $status
                }, [System.Windows.Threading.DispatcherPriority]::Background)
            }

            $res = Convert-MediaToMkv -InputPath $file.FullName `
                                      -OutputPath $outMkv `
                                      -Encoder $encoderChoice `
                                      -CodecChoice $codecChoice `
                                      -DeleteOriginal:$delOrig `
                                      -LogCallback ${function:Write-Log} `
                                      -ProgressCallback $progCallback
            if ($res) { $okCount++ } else { $failCount++ }
        } else {
            $files = @(Get-ChildItem -LiteralPath $targetPath -File -Recurse:$recurse |
                       Where-Object { $supportedExts -contains $_.Extension.ToLower() })
            if ($files.Count -eq 0) {
                Write-Log "Nie znaleziono plikow wideo do konwersji w $targetPath" "WARN"
                $lblMkvProgress.Text = "Brak plikow wideo do konwersji"
                return
            }
            Write-Log "Znaleziono $($files.Count) plikow wideo do przetworzenia." "INFO"
            $fileIdx = 0
            $totalCount = $files.Count
            foreach ($f in $files) {
                $fileIdx++
                $curIdx = $fileIdx
                $curName = $f.Name
                $outMkv = Join-Path $f.DirectoryName ("$($f.BaseName).mkv")

                $progCallback = {
                    param([double]$pct, [string]$status)
                    $window.Dispatcher.Invoke([Action]{
                        $pbMkvProgress.Value = $pct
                        $lblMkvProgress.Text = "[$curIdx/$totalCount] $($curName): $status"
                    }, [System.Windows.Threading.DispatcherPriority]::Background)
                }

                $res = Convert-MediaToMkv -InputPath $f.FullName `
                                          -OutputPath $outMkv `
                                          -Encoder $encoderChoice `
                                          -CodecChoice $codecChoice `
                                          -DeleteOriginal:$delOrig `
                                          -LogCallback ${function:Write-Log} `
                                          -ProgressCallback $progCallback
                if ($res) { $okCount++ } else { $failCount++ }
            }
        }

        if ($failCount -eq 0) {
            $pbMkvProgress.Value = 100
            $lblMkvProgress.Text = "Ukonczono pomyslnie (100%)"
            Write-Log "Wszystkie zadania konwersji MKV zostaly zakonczone (sukces: $okCount)." "OK"
        } else {
            $lblMkvProgress.Text = "Zakonczono z bledami (sukces: $okCount, bledy: $failCount)"
            Write-Log "Konwersja MKV zakonczona: sukces=$okCount, bledy/pominiete=$failCount." "WARN"
        }
    } finally {
        $btnConvertMkv.IsEnabled = $true
    }
})

}
