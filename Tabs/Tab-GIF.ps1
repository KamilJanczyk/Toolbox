function Get-TabGIFXaml {
    return @'
            <TabItem Name="tabGif" Header="Generator GIF">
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

                        <!-- Pasek wyboru zrodla: Plik wideo vs Nagrywanie ekranu -->
                        <Border Grid.Row="0" Background="#F8FAFC" BorderBrush="#E2E8F0" BorderThickness="1" Padding="10,8" Margin="0,0,0,10" CornerRadius="4">
                            <WrapPanel VerticalAlignment="Center">
                                <TextBlock Text="Tryb zrodla animacji:" FontWeight="Bold" VerticalAlignment="Center" Margin="0,0,14,0"/>
                                <RadioButton Name="rbGifModeFile" Content="Konwersja z pliku wideo" IsChecked="True" VerticalAlignment="Center" Margin="0,0,14,0" FontWeight="SemiBold"/>
                                <RadioButton Name="rbGifModeScreen" Content="Bezposrednie nagranie pulpitu (Screen Capture)" VerticalAlignment="Center" FontWeight="SemiBold"/>
                            </WrapPanel>
                        </Border>

                        <!-- KONTENER 1: Tryb pliku wideo -->
                        <StackPanel Name="pnlGifFileMode" Grid.Row="1" Visibility="Visible">
                            <StackPanel Margin="0,0,0,10">
                                <TextBlock Text="Plik wideo zrodlowy (obsluguje przeciaganie plikow Drag &amp; Drop):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="110"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Grid.Column="0" Name="txtGifSourcePath"/>
                                    <Button Grid.Column="2" Name="btnBrowseGifFile" Content="Wybierz plik..." Style="{StaticResource SecondaryButton}"/>
                                </Grid>
                            </StackPanel>

                            <GroupBox Header="Przycinanie czasowe pliku wideo" Margin="0,0,0,10">
                                <Grid Margin="4">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="16"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Czas poczatkowy (np. 00:00:05 lub sekundy 5):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                        <TextBox Name="txtGifStart" Text="00:00:00" Height="28"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Czas trwania animacji w sekundach (np. 3 lub 5):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                        <TextBox Name="txtGifDuration" Text="5" Height="28"/>
                                    </StackPanel>
                                </Grid>
                            </GroupBox>
                        </StackPanel>

                        <!-- KONTENER 2: Tryb nagrywania pulpitu -->
                        <StackPanel Name="pnlGifScreenMode" Grid.Row="1" Visibility="Collapsed">
                            <!-- Wybor obszaru rejestracji (Caly pulpit vs Wycinek) -->
                            <GroupBox Header="Obszar nagrywania ekranu" Margin="0,0,0,10">
                                <StackPanel Margin="4">
                                    <DockPanel LastChildFill="True">
                                        <StackPanel Orientation="Horizontal" DockPanel.Dock="Left" VerticalAlignment="Center">
                                            <RadioButton Name="rbAreaFull" Content="Caly ekran (Pelny pulpit)" IsChecked="True" FontWeight="SemiBold" Margin="0,0,16,0"/>
                                            <RadioButton Name="rbAreaCrop" Content="Wybrany wycinek ekranu" FontWeight="SemiBold" Margin="0,0,16,0"/>
                                        </StackPanel>
                                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" DockPanel.Dock="Right">
                                            <Button Name="btnSelectArea" Content="Zaznacz obszar mysza..." Style="{StaticResource SecondaryButton}" Height="26" Padding="12,0" Margin="0,0,6,0"/>
                                            <Button Name="btnResetArea" Content="Resetuj (Caly ekran)" Style="{StaticResource SecondaryButton}" Height="26" Padding="10,0"/>
                                        </StackPanel>
                                    </DockPanel>

                                    <Border Background="#F8FAFC" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="4" Padding="8,5" Margin="0,6,0,0">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="65"/>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="65"/>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="70"/>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="70"/>
                                                <ColumnDefinition Width="*"/>
                                            </Grid.ColumnDefinitions>
                                            <TextBlock Grid.Column="0" Text="X:" VerticalAlignment="Center" FontWeight="SemiBold" Margin="0,0,4,0"/>
                                            <TextBox Grid.Column="1" Name="txtCropX" Text="0" Height="24" VerticalContentAlignment="Center" Margin="0,0,10,0"/>

                                            <TextBlock Grid.Column="2" Text="Y:" VerticalAlignment="Center" FontWeight="SemiBold" Margin="0,0,4,0"/>
                                            <TextBox Grid.Column="3" Name="txtCropY" Text="0" Height="24" VerticalContentAlignment="Center" Margin="0,0,10,0"/>

                                            <TextBlock Grid.Column="4" Text="Szerokosc:" VerticalAlignment="Center" FontWeight="SemiBold" Margin="0,0,4,0"/>
                                            <TextBox Grid.Column="5" Name="txtCropW" Text="0" Height="24" VerticalContentAlignment="Center" Margin="0,0,10,0"/>

                                            <TextBlock Grid.Column="6" Text="Wysokosc:" VerticalAlignment="Center" FontWeight="SemiBold" Margin="0,0,4,0"/>
                                            <TextBox Grid.Column="7" Name="txtCropH" Text="0" Height="24" VerticalContentAlignment="Center" Margin="0,0,10,0"/>

                                            <TextBlock Grid.Column="8" Name="lblAreaStatus" Text="Tryb: Pelny pulpit" Foreground="#64748B" FontSize="11" FontWeight="SemiBold" VerticalAlignment="Center" HorizontalAlignment="Right"/>
                                        </Grid>
                                    </Border>
                                </StackPanel>
                            </GroupBox>

                            <Grid Margin="0,0,0,10">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="16"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <!-- Lewa kolumna: Parametry nagrywania -->
                                <GroupBox Grid.Column="0" Header="Sterowanie czasem nagrywania">
                                    <StackPanel Margin="4">
                                        <TextBlock Text="Opoznienie startu (Odliczanie na przelaczenie okna):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                        <ComboBox Name="cmbGifRecordDelay" SelectedIndex="0" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                            <ComboBoxItem Content="3 sekundy (Zalecane na przygotowanie okna)"/>
                                            <ComboBoxItem Content="5 sekund"/>
                                            <ComboBoxItem Content="1 sekunda"/>
                                            <ComboBoxItem Content="Brak opoznienia (Natychmiast)"/>
                                        </ComboBox>

                                        <TextBlock Text="Czas trwania nagrania pulpitu:" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                        <ComboBox Name="cmbGifRecordDuration" SelectedIndex="1" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8">
                                            <ComboBoxItem Content="3 sekundy (Krotki klip)"/>
                                            <ComboBoxItem Content="5 sekund (Standard)"/>
                                            <ComboBoxItem Content="8 sekund"/>
                                            <ComboBoxItem Content="10 sekund"/>
                                            <ComboBoxItem Content="15 sekund (Maksymalny zalecany dla GIF)"/>
                                            <ComboBoxItem Content="Manualne zatrzymanie (Skrot F9 / Ikonka Stop)"/>
                                        </ComboBox>
                                    </StackPanel>
                                </GroupBox>

                                <!-- Prawa kolumna: Opcje i folder docelowy -->
                                <GroupBox Grid.Column="2" Header="Opcje zrzutu ekranu">
                                    <StackPanel Margin="4">
                                        <CheckBox Name="chkGifMinimize" Content="Minimalizuj okno Toolbox na czas nagrywania" IsChecked="True"/>
                                        <CheckBox Name="chkGifDrawMouse" Content="Rejestruj kursor myszy na nagraniu" IsChecked="True"/>
                                        <TextBlock Text="Zatrzymanie: klawisz F9, Ctrl+Shift+S lub plywajaca ikonka Stop." Foreground="#2563EB" FontWeight="SemiBold" FontSize="11" Margin="0,2,0,4"/>
                                        
                                        <TextBlock Text="Folder zapisu utworzonego GIF-a:" FontWeight="SemiBold" Margin="0,4,0,3"/>
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="8"/>
                                                <ColumnDefinition Width="90"/>
                                            </Grid.ColumnDefinitions>
                                            <TextBox Grid.Column="0" Name="txtGifScreenOutDir" Height="28"/>
                                            <Button Grid.Column="2" Name="btnBrowseScreenOutDir" Content="Wybierz..." Style="{StaticResource SecondaryButton}" Height="28"/>
                                        </Grid>
                                    </StackPanel>
                                </GroupBox>
                            </Grid>
                        </StackPanel>

                        <!-- WSPOLNE: Parametry jakosci i formatu -->
                        <Grid Grid.Row="2" Margin="0,0,0,10">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="16"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <GroupBox Grid.Column="0" Header="Plynnosc animacji (FPS)">
                                <StackPanel Margin="4">
                                    <TextBlock Text="Liczba klatek na sekunde:" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <ComboBox Name="cmbGifFps" SelectedIndex="1" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8">
                                        <ComboBoxItem Content="10 FPS (Bardzo maly rozmiar pliku)"/>
                                        <ComboBoxItem Content="15 FPS (Zalecany standard - zbalansowany)"/>
                                        <ComboBoxItem Content="24 FPS (Plynny ruch kinowy)"/>
                                        <ComboBoxItem Content="30 FPS (Maksymalna plynnosc)"/>
                                    </ComboBox>
                                </StackPanel>
                            </GroupBox>

                            <GroupBox Grid.Column="2" Header="Rozdzielczosc i skalowanie">
                                <StackPanel Margin="4">
                                    <TextBlock Text="Szerokosc obrazu (proporcje zachowane):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <ComboBox Name="cmbGifWidth" SelectedIndex="1" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8">
                                        <ComboBoxItem Content="480 px (Kompaktowy - komunikatory / web)"/>
                                        <ComboBoxItem Content="640 px (Optymalna jakosc standardowa)"/>
                                        <ComboBoxItem Content="720 px (Wysoka jakosc HD)"/>
                                        <ComboBoxItem Content="Oryginalna rozdzielczosc wideo"/>
                                    </ComboBox>
                                </StackPanel>
                            </GroupBox>
                        </Grid>

                        <!-- WSPOLNE: Opcje zaawansowane palety i petli -->
                        <GroupBox Grid.Row="3" Header="Opcje generowania i palety kolorow" Margin="0,0,0,10">
                            <StackPanel Margin="4">
                                <CheckBox Name="chkGifPalette" Content="Zaawansowany filtr palety (palettegen/paletteuse - 256 kolorow bez bandingu)" IsChecked="True"/>
                                <CheckBox Name="chkGifLoop" Content="Nieskonczone zapetlanie animacji (Infinite Loop)" IsChecked="True"/>
                                <TextBlock Text="Wskazowka: Dwufazowy filtr analizuje klatki i generuje unikalna palete barw, eliminujac plamy i ziarno." Foreground="#64748B" FontSize="11" Margin="0,4,0,0"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Pasek przyciskow akcji -->
                        <DockPanel Grid.Row="4" Margin="0,4,0,0">
                            <Button Name="btnOpenGifFolder" Content="Otworz folder z wygenerowanym GIF-em" Style="{StaticResource SecondaryButton}" IsEnabled="False" DockPanel.Dock="Left"/>
                            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                <Button Name="btnGenerateGif" Content="Wygeneruj animowany GIF" Style="{StaticResource PrimaryButton}"/>
                                <Button Name="btnStartRecordGif" Content="Rozpocznij nagrywanie ekranu" Style="{StaticResource PrimaryButton}" Visibility="Collapsed"/>
                                <Button Name="btnStopRecordGif" Content="Zatrzymaj nagrywanie i utworz GIF (F9)" Background="#DC2626" Foreground="#FFFFFF" FontWeight="Bold" Height="34" Padding="18,0" BorderThickness="0" Cursor="Hand" Visibility="Collapsed" Margin="6,0,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Grid>
                </ScrollViewer>
            </TabItem>

'@
}

function Initialize-TabGIF {
# Definicja plywajacej ikonki / paska zatrzymania nagrywania na pulpicie
[xml]$overlayXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Nagrywanie ekranu" Height="52" Width="380"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Topmost="True" ShowInTaskbar="False" WindowStartupLocation="Manual">
    <Border Name="brdOverlayMain" Background="#0F172A" BorderBrush="#EF4444" BorderThickness="2" CornerRadius="8" Padding="10,6" Cursor="SizeAll">
        <DockPanel VerticalAlignment="Center">
            <Border Background="#EF4444" CornerRadius="4" Padding="6,2" Margin="0,0,8,0" VerticalAlignment="Center" DockPanel.Dock="Left">
                <TextBlock Text="REC" FontWeight="Bold" FontSize="11" Foreground="#FFFFFF"/>
            </Border>
            <TextBlock Name="txtOverlayTimer" Text="00:00" Foreground="#38BDF8" FontWeight="Bold" FontSize="13" VerticalAlignment="Center" Margin="0,0,10,0" DockPanel.Dock="Left"/>
            <Button Name="btnOverlayStop" Content="Zatrzymaj (F9)" Background="#DC2626" Foreground="#FFFFFF" FontWeight="Bold" FontSize="12" Height="32" Padding="12,0" BorderThickness="0" Cursor="Hand" DockPanel.Dock="Right"/>
            <TextBlock Name="txtOverlayTitle" Text="Nagrywanie pulpitu..." Foreground="#E2E8F0" FontSize="11" FontWeight="SemiBold" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Border>
</Window>
"@

$overlayReader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($overlayXaml.OuterXml))
$overlayWindow = [System.Windows.Markup.XamlReader]::Load($overlayReader)

$brdOverlayMain = $overlayWindow.FindName("brdOverlayMain")
$brdOverlayMain.Add_MouseLeftButtonDown({ $overlayWindow.DragMove() })
$txtOverlayTimer = $overlayWindow.FindName("txtOverlayTimer")
$btnOverlayStop = $overlayWindow.FindName("btnOverlayStop")
$txtOverlayTitle = $overlayWindow.FindName("txtOverlayTitle")

# Timer odliczania na plywajacym pasku
$overlayTimer = New-Object System.Windows.Threading.DispatcherTimer
$overlayTimer.Interval = [TimeSpan]::FromSeconds(1)
$overlayTimer.Add_Tick({
    if ($script:recordStartTime) {
        $elapsed = [Math]::Floor(((Get-Date) - $script:recordStartTime).TotalSeconds)
        $txtOverlayTimer.Text = [TimeSpan]::FromSeconds($elapsed).ToString("mm\:ss")
    }
})
$gifIconPath = Join-Path $PSScriptRoot "toolbox.ico"
if (Test-Path $gifIconPath) { try { $overlayWindow.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new($gifIconPath)) } catch {} }

$tabGif = $window.FindName("tabGif")
$rbGifModeFile = $window.FindName("rbGifModeFile")
$rbGifModeScreen = $window.FindName("rbGifModeScreen")
$pnlGifFileMode = $window.FindName("pnlGifFileMode")
$pnlGifScreenMode = $window.FindName("pnlGifScreenMode")
$txtGifSourcePath = $window.FindName("txtGifSourcePath")
$btnBrowseGifFile = $window.FindName("btnBrowseGifFile")
$txtGifStart = $window.FindName("txtGifStart")
$txtGifDuration = $window.FindName("txtGifDuration")
$cmbGifRecordDelay = $window.FindName("cmbGifRecordDelay")
$cmbGifRecordDuration = $window.FindName("cmbGifRecordDuration")
$chkGifMinimize = $window.FindName("chkGifMinimize")
$chkGifDrawMouse = $window.FindName("chkGifDrawMouse")
$txtGifScreenOutDir = $window.FindName("txtGifScreenOutDir")
$btnBrowseScreenOutDir = $window.FindName("btnBrowseScreenOutDir")
$cmbGifFps = $window.FindName("cmbGifFps")
$cmbGifWidth = $window.FindName("cmbGifWidth")
$chkGifPalette = $window.FindName("chkGifPalette")
$chkGifLoop = $window.FindName("chkGifLoop")
$btnGenerateGif = $window.FindName("btnGenerateGif")
$btnStartRecordGif = $window.FindName("btnStartRecordGif")
$btnStopRecordGif = $window.FindName("btnStopRecordGif")
$btnOpenGifFolder = $window.FindName("btnOpenGifFolder")
$rbAreaFull = $window.FindName("rbAreaFull")
$rbAreaCrop = $window.FindName("rbAreaCrop")
$btnSelectArea = $window.FindName("btnSelectArea")
$btnResetArea = $window.FindName("btnResetArea")
$txtCropX = $window.FindName("txtCropX")
$txtCropY = $window.FindName("txtCropY")
$txtCropW = $window.FindName("txtCropW")
$txtCropH = $window.FindName("txtCropH")
$lblAreaStatus = $window.FindName("lblAreaStatus")
$txtGifScreenOutDir.Text = [Environment]::GetFolderPath("Desktop")

$txtGifSourcePath.AllowDrop = $true
$txtGifSourcePath.Add_Drop({
    param($sender, $e)
    if ($e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) {
        $files = $e.Data.GetData([System.Windows.DataFormats]::FileDrop)
        if ($files -and $files.Count -gt 0) {
            $txtGifSourcePath.Text = $files[0]
            Write-Log "Wskazano plik do generatora GIF: $($files[0])" "OK"
            $e.Handled = $true
        }
    }
})

# LOGIKA: GENERATOR ANIMACJI GIF
# ============================================================

# Rutyna bezpiecznego zatrzymywania nagrywania i generowania GIF-a
# Moze byc wywolana przez:
# 1. Przycisk w glownym oknie Toolbox
# 2. Przycisk na plywajacej ikonce na ekranie
# 3. Globalny skrot klawiszowy F9
# 4. Globalny skrot klawiszowy Ctrl+Shift+S
$script:StopRecordingRoutine = {
    if (-not [ToolboxEngine.ScreenRecorder]::IsRecording) { return }

    $overlayTimer.Stop()
    $overlayWindow.Hide()

    Write-Log "Zatrzymywanie nagrywania pulpitu..." "INFO"
    Stop-DesktopScreenRecording -LogCallback ${function:Write-Log} | Out-Null

    $btnStopRecordGif.Visibility = [System.Windows.Visibility]::Collapsed
    $btnStartRecordGif.Visibility = [System.Windows.Visibility]::Visible
    $btnStartRecordGif.IsEnabled = $true

    if ($window.WindowState -eq [System.Windows.WindowState]::Minimized) {
        $window.WindowState = [System.Windows.WindowState]::Normal
        $window.Show()
        $window.Activate()
        $window.Topmost = $true
        $window.Topmost = $false
        $window.Focus()
    }

    $tempMkv = $script:screenRecTempMkv
    $targetGif = $script:screenRecTargetGif

    if ($tempMkv -and (Test-Path $tempMkv) -and (Get-Item $tempMkv).Length -gt 0) {
        Write-Log "Przetwarzanie zarejestrowanego materialu do formatu GIF..." "INFO"

        $fps = $script:screenRecFps
        $gifWidth = $script:screenRecWidth
        $usePalette = $script:screenRecUsePalette
        $loopVal = $script:screenRecLoopVal

        $code = Convert-MediaToGif -InputPath $tempMkv `
                                   -OutputPath $targetGif `
                                   -StartTime "00:00:00" `
                                   -Duration "0" `
                                   -Fps $fps `
                                   -Width $gifWidth `
                                   -UsePalette $usePalette `
                                   -LoopVal $loopVal `
                                   -LogCallback ${function:Write-Log}

        if ($code -and (Test-Path $targetGif)) {
            $script:lastGeneratedGifPath = $targetGif
            $btnOpenGifFolder.IsEnabled = $true
        }
        if (Test-Path $tempMkv) { Remove-Item $tempMkv -Force -ErrorAction SilentlyContinue }
    } else {
        Write-Log "Brak zarejestrowanego materialu wideo do utworzenia GIF-a." "ERR"
    }
}

# Podpiecie zamykania i sprzatania zasobow
$window.Add_Closing({
    if ($script:hwnd) {
        [Win32HotKey]::UnregisterHotKey($script:hwnd, 9001) | Out-Null
        [Win32HotKey]::UnregisterHotKey($script:hwnd, 9002) | Out-Null
    }
    if ($overlayWindow) {
        $overlayWindow.Close()
    }
    Stop-DesktopScreenRecording | Out-Null
    if ($script:screenRecTempMkv -and (Test-Path $script:screenRecTempMkv)) {
        Remove-Item $script:screenRecTempMkv -Force -ErrorAction SilentlyContinue
    }
})

# Rejestracja globalnych skrotow po zaladowaniu okna Win32
$window.Add_SourceInitialized({
    $helper = New-Object System.Windows.Interop.WindowInteropHelper($window)
    $script:hwnd = $helper.Handle

    # Rejestracja skrotow: 9001 = F9, 9002 = Ctrl+Shift+S (0x0006)
    [Win32HotKey]::RegisterHotKey($script:hwnd, 9001, 0, 0x78) | Out-Null
    [Win32HotKey]::RegisterHotKey($script:hwnd, 9002, 0x0006, 0x53) | Out-Null

    $source = [System.Windows.Interop.HwndSource]::FromHwnd($script:hwnd)
    $source.AddHook([System.Windows.Interop.HwndSourceHook]{
        param($h, $m, $w, $l, [ref]$handled)
        if ($m -eq 0x0312) { # WM_HOTKEY
            if ($w.ToInt32() -in @(9001, 9002)) {
                if ([ToolboxEngine.ScreenRecorder]::IsRecording) {
                    & $script:StopRecordingRoutine
                    $handled = $true
                }
            }
        }
    })
})

# Przelaczanie widokow: Plik wideo vs Nagrywanie ekranu
$rbGifModeFile.Add_Checked({
    $pnlGifFileMode.Visibility = [System.Windows.Visibility]::Visible
    $pnlGifScreenMode.Visibility = [System.Windows.Visibility]::Collapsed
    $btnGenerateGif.Visibility = [System.Windows.Visibility]::Visible
    $btnStartRecordGif.Visibility = [System.Windows.Visibility]::Collapsed
    $btnStopRecordGif.Visibility = [System.Windows.Visibility]::Collapsed
})

$rbGifModeScreen.Add_Checked({
    $pnlGifFileMode.Visibility = [System.Windows.Visibility]::Collapsed
    $pnlGifScreenMode.Visibility = [System.Windows.Visibility]::Visible
    $btnGenerateGif.Visibility = [System.Windows.Visibility]::Collapsed
    $btnStartRecordGif.Visibility = [System.Windows.Visibility]::Visible
    $btnStopRecordGif.Visibility = [System.Windows.Visibility]::Collapsed
})

$btnBrowseGifFile.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = "Wybierz plik wideo do utworzenia animacji GIF"
    $dlg.Filter = "Pliki wideo (*.mp4;*.mkv;*.mov;*.avi;*.webm;*.flv)|*.mp4;*.mkv;*.mov;*.avi;*.webm;*.flv|Wszystkie pliki (*.*)|*.*"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtGifSourcePath.Text = $dlg.FileName
    }
})

$btnBrowseScreenOutDir.Add_Click({
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = "Wybierz folder docelowy dla nagran ekranu GIF"
    if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtGifScreenOutDir.Text = $fbd.SelectedPath
    }
})

$btnOpenGifFolder.Add_Click({
    if ($script:lastGeneratedGifPath -and (Test-Path $script:lastGeneratedGifPath)) {
        Start-Process explorer.exe -ArgumentList "/select,`"$($script:lastGeneratedGifPath)`""
    }
})

# Interaktywny selektor wycinka ekranu
function Invoke-ScreenRegionSelector {
    $window.WindowState = [System.Windows.WindowState]::Minimized
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Milliseconds 150

    [xml]$snipperXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Wybor obszaru nagrywania" WindowStyle="None" AllowsTransparency="True"
        Background="#25000000" Topmost="True" ShowInTaskbar="False"
        WindowStartupLocation="Manual" Cursor="Cross">
    <Grid>
        <Canvas Name="canvasSelect" Background="Transparent">
            <Rectangle Name="rectSelection" Stroke="#38BDF8" StrokeThickness="2" StrokeDashArray="4 2" Fill="#3338BDF8" Visibility="Collapsed"/>
            <Border Name="badgeDimensions" Background="#0F172A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="4" Padding="6,2" Visibility="Collapsed">
                <TextBlock Name="txtDimensions" Foreground="#38BDF8" FontWeight="Bold" FontSize="11" Text="0 x 0 px"/>
            </Border>
        </Canvas>
        <Border HorizontalAlignment="Center" VerticalAlignment="Top" Margin="0,24,0,0" Background="#0F172A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="6" Padding="14,6">
            <TextBlock Text="Zaznacz lewym przyciskiem myszy obszar ekranu do nagrania  |  Klawisz ESC aby anulowac" Foreground="#F8FAFC" FontWeight="Bold" FontSize="12"/>
        </Border>
    </Grid>
</Window>
"@
    $reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($snipperXaml.OuterXml))
    $selWindow = [System.Windows.Markup.XamlReader]::Load($reader)

    $vLeft = [System.Windows.SystemParameters]::VirtualScreenLeft
    $vTop = [System.Windows.SystemParameters]::VirtualScreenTop
    $vWidth = [System.Windows.SystemParameters]::VirtualScreenWidth
    $vHeight = [System.Windows.SystemParameters]::VirtualScreenHeight

    $selWindow.Left = $vLeft
    $selWindow.Top = $vTop
    $selWindow.Width = $vWidth
    $selWindow.Height = $vHeight

    $canvasSelect = $selWindow.FindName("canvasSelect")
    $rectSelection = $selWindow.FindName("rectSelection")
    $badgeDimensions = $selWindow.FindName("badgeDimensions")
    $txtDimensions = $selWindow.FindName("txtDimensions")

    $script:isDrawingSel = $false
    $script:selStartPoint = $null
    $script:capturedCrop = $null

    $selWindow.Add_SourceInitialized({
        $src = [System.Windows.PresentationSource]::FromVisual($selWindow)
        $script:dpiScaleX = 1.0
        $script:dpiScaleY = 1.0
        if ($src -and $src.CompositionTarget) {
            $script:dpiScaleX = $src.CompositionTarget.TransformToDevice.M11
            $script:dpiScaleY = $src.CompositionTarget.TransformToDevice.M22
        }
    })

    $canvasSelect.Add_MouseDown({
        param($sender, $e)
        if ($e.LeftButton -eq [System.Windows.Input.MouseButtonState]::Pressed) {
            $script:isDrawingSel = $true
            $script:selStartPoint = $e.GetPosition($canvasSelect)
            [System.Windows.Controls.Canvas]::SetLeft($rectSelection, $script:selStartPoint.X)
            [System.Windows.Controls.Canvas]::SetTop($rectSelection, $script:selStartPoint.Y)
            $rectSelection.Width = 0
            $rectSelection.Height = 0
            $rectSelection.Visibility = [System.Windows.Visibility]::Visible
            $badgeDimensions.Visibility = [System.Windows.Visibility]::Visible
            $canvasSelect.CaptureMouse() | Out-Null
        }
    })

    $canvasSelect.Add_MouseMove({
        param($sender, $e)
        if ($script:isDrawingSel) {
            $p = $e.GetPosition($canvasSelect)
            $x = [Math]::Min($script:selStartPoint.X, $p.X)
            $y = [Math]::Min($script:selStartPoint.Y, $p.Y)
            $w = [Math]::Abs($p.X - $script:selStartPoint.X)
            $h = [Math]::Abs($p.Y - $script:selStartPoint.Y)

            [System.Windows.Controls.Canvas]::SetLeft($rectSelection, $x)
            [System.Windows.Controls.Canvas]::SetTop($rectSelection, $y)
            $rectSelection.Width = $w
            $rectSelection.Height = $h

            $sX = if ($script:dpiScaleX) { $script:dpiScaleX } else { 1.0 }
            $sY = if ($script:dpiScaleY) { $script:dpiScaleY } else { 1.0 }
            $dispW = [int][Math]::Round($w * $sX)
            $dispH = [int][Math]::Round($h * $sY)
            $txtDimensions.Text = "$dispW x $dispH px"

            [System.Windows.Controls.Canvas]::SetLeft($badgeDimensions, ($x + 8))
            [System.Windows.Controls.Canvas]::SetTop($badgeDimensions, ($y + 8))
        }
    })

    $canvasSelect.Add_MouseUp({
        param($sender, $e)
        if ($script:isDrawingSel) {
            $script:isDrawingSel = $false
            $canvasSelect.ReleaseMouseCapture()
            $p = $e.GetPosition($canvasSelect)
            $x = [Math]::Min($script:selStartPoint.X, $p.X)
            $y = [Math]::Min($script:selStartPoint.Y, $p.Y)
            $w = [Math]::Abs($p.X - $script:selStartPoint.X)
            $h = [Math]::Abs($p.Y - $script:selStartPoint.Y)

            if ($w -ge 20 -and $h -ge 20) {
                $sX = if ($script:dpiScaleX) { $script:dpiScaleX } else { 1.0 }
                $sY = if ($script:dpiScaleY) { $script:dpiScaleY } else { 1.0 }

                $physX = [int][Math]::Round(($vLeft + $x) * $sX)
                $physY = [int][Math]::Round(($vTop + $y) * $sY)
                $physW = [int][Math]::Round($w * $sX)
                $physH = [int][Math]::Round($h * $sY)

                if ($physX -lt 0) { $physX = 0 }
                if ($physY -lt 0) { $physY = 0 }
                $physW = $physW - ($physW % 2)
                $physH = $physH - ($physH % 2)

                $script:capturedCrop = @{
                    X = $physX
                    Y = $physY
                    Width = $physW
                    Height = $physH
                }
            }
            $selWindow.Close()
        }
    })

    $selWindow.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) {
            $script:isDrawingSel = $false
            $selWindow.Close()
        }
    })

    $selWindow.ShowDialog() | Out-Null

    $window.WindowState = [System.Windows.WindowState]::Normal
    $window.Show()
    $window.Activate()

    return $script:capturedCrop
}

$btnSelectArea.Add_Click({
    $crop = Invoke-ScreenRegionSelector
    if ($crop) {
        $txtCropX.Text = $crop.X.ToString()
        $txtCropY.Text = $crop.Y.ToString()
        $txtCropW.Text = $crop.Width.ToString()
        $txtCropH.Text = $crop.Height.ToString()
        $rbAreaCrop.IsChecked = $true
        $lblAreaStatus.Text = "Wycinek: $($crop.Width)x$($crop.Height) (od [$($crop.X), $($crop.Y)])"
        $lblAreaStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#2563EB")
        Write-Log "Zaznaczono obszar: $($crop.Width)x$($crop.Height) px od punktu [$($crop.X), $($crop.Y)]." "OK"
    } else {
        Write-Log "Anulowano zaznaczanie obszaru ekranu." "INFO"
    }
})

$btnResetArea.Add_Click({
    $rbAreaFull.IsChecked = $true
    $txtCropX.Text = "0"
    $txtCropY.Text = "0"
    $txtCropW.Text = "0"
    $txtCropH.Text = "0"
    $lblAreaStatus.Text = "Tryb: Pelny pulpit"
    $lblAreaStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#64748B")
    Write-Log "Zresetowano obszar nagrywania do pelnego pulpitu." "INFO"
})

$rbAreaFull.Add_Checked({
    $lblAreaStatus.Text = "Tryb: Pelny pulpit"
    $lblAreaStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#64748B")
})

$rbAreaCrop.Add_Checked({
    $lblAreaStatus.Text = "Tryb: Wycinek ekranu"
    $lblAreaStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#2563EB")
})

# Generowanie GIF z istniejacego pliku wideo
$btnGenerateGif.Add_Click({
    $sourcePath = $txtGifSourcePath.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($sourcePath) -or -not (Test-Path $sourcePath -PathType Leaf)) {
        Write-Log "Wskazany plik zrodlowy wideo nie istnieje: $sourcePath" "WARN"
        return
    }

    if (-not (Ensure-FFmpeg -LogCallback ${function:Write-Log})) { return }

    $startTime = $txtGifStart.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($startTime)) { $startTime = "00:00:00" }

    $duration = $txtGifDuration.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($duration)) { $duration = "5" }

    $fps = 15
    if ($cmbGifFps.Text -match '(\d+)\s*FPS') { $fps = [int]$Matches[1] }

    $gifWidth = 640
    if ($cmbGifWidth.Text -match '(\d+)\s*px') { $gifWidth = [int]$Matches[1] }
    elseif ($cmbGifWidth.Text -match 'Oryginalna') { $gifWidth = 0 }

    $usePalette = [bool]$chkGifPalette.IsChecked
    $loopVal = if ($chkGifLoop.IsChecked) { '0' } else { '-1' }

    $sourceDir = [System.IO.Path]::GetDirectoryName($sourcePath)
    $sourceBase = [System.IO.Path]::GetFileNameWithoutExtension($sourcePath)
    $outGifPath = Join-Path $sourceDir "${sourceBase}_animated.gif"
    $counter = 1
    while (Test-Path $outGifPath) {
        $outGifPath = Join-Path $sourceDir "${sourceBase}_animated_$counter.gif"
        $counter++
    }

    Write-Log "Rozpoczynam generowanie GIF: $sourceBase -> $([System.IO.Path]::GetFileName($outGifPath))" "INFO"
    $btnGenerateGif.IsEnabled = $false
    $btnOpenGifFolder.IsEnabled = $false

    try {
        $res = Convert-MediaToGif -InputPath $sourcePath `
                                  -OutputPath $outGifPath `
                                  -StartTime $startTime `
                                  -Duration $duration `
                                  -Fps $fps `
                                  -Width $gifWidth `
                                  -UsePalette $usePalette `
                                  -LoopVal $loopVal `
                                  -LogCallback ${function:Write-Log}

        if ($res -and (Test-Path $outGifPath)) {
            $script:lastGeneratedGifPath = $outGifPath
            $btnOpenGifFolder.IsEnabled = $true
        }
    } finally {
        $btnGenerateGif.IsEnabled = $true
    }
})

# Rozpoczecie rejestracji ekranu (Pulpit)
$btnStartRecordGif.Add_Click({
    if (-not (Ensure-FFmpeg -LogCallback ${function:Write-Log})) { return }

    $outDir = $txtGifScreenOutDir.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($outDir) -or -not (Test-Path $outDir)) {
        $outDir = [Environment]::GetFolderPath("Desktop")
        $txtGifScreenOutDir.Text = $outDir
    }

    $delay = 3
    if ($cmbGifRecordDelay.Text -match '(\d+)\s*sek') {
        $delay = [int]$Matches[1]
    } elseif ($cmbGifRecordDelay.Text -match 'Brak') {
        $delay = 0
    }

    $isManual = ($cmbGifRecordDuration.Text -match 'Manual')
    $recDuration = 5
    if ($cmbGifRecordDuration.Text -match '(\d+)\s*sek') {
        $recDuration = [int]$Matches[1]
    }

    $fps = 15
    if ($cmbGifFps.Text -match '(\d+)\s*FPS') { $fps = [int]$Matches[1] }

    $gifWidth = 640
    if ($cmbGifWidth.Text -match '(\d+)\s*px') { $gifWidth = [int]$Matches[1] }
    elseif ($cmbGifWidth.Text -match 'Oryginalna') { $gifWidth = 0 }

    $usePalette = [bool]$chkGifPalette.IsChecked
    $loopVal = if ($chkGifLoop.IsChecked) { '0' } else { '-1' }
    $drawMouse = [bool]$chkGifDrawMouse.IsChecked
    $minimize = [bool]$chkGifMinimize.IsChecked

    $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
    $targetGif = Join-Path $outDir "ScreenRecord_$timestamp.gif"
    $tempMkv = Join-Path $env:TEMP "screen_rec_$([Guid]::NewGuid().ToString('N')).mkv"

    $script:screenRecTempMkv = $tempMkv
    $script:screenRecTargetGif = $targetGif
    $script:screenRecFps = $fps
    $script:screenRecWidth = $gifWidth
    $script:screenRecUsePalette = $usePalette
    $script:screenRecLoopVal = $loopVal
    $script:screenRecMinimize = $minimize

    $isCrop = [bool]$rbAreaCrop.IsChecked
    $cropX = 0
    $cropY = 0
    $cropW = 0
    $cropH = 0

    if ($isCrop) {
        [int]::TryParse($txtCropX.Text.Trim(), [ref]$cropX) | Out-Null
        [int]::TryParse($txtCropY.Text.Trim(), [ref]$cropY) | Out-Null
        [int]::TryParse($txtCropW.Text.Trim(), [ref]$cropW) | Out-Null
        [int]::TryParse($txtCropH.Text.Trim(), [ref]$cropH) | Out-Null

        if ($cropW -le 10 -or $cropH -le 10) {
            Write-Log "Wskazano nieprawidlowe wymiary wycinka ($cropW x $cropH). Przelaczono na pelny pulpit." "WARN"
            $cropX = 0; $cropY = 0; $cropW = 0; $cropH = 0
            $isCrop = $false
        } else {
            if ($cropX -lt 0) { $cropX = 0 }
            if ($cropY -lt 0) { $cropY = 0 }
            $cropW = $cropW - ($cropW % 2)
            $cropH = $cropH - ($cropH % 2)
        }
    }

    if ($minimize) {
        Write-Log "Minimalizowanie okna Toolbox przed zrzutem ekranu..." "INFO"
        $window.WindowState = [System.Windows.WindowState]::Minimized
        [System.Windows.Forms.Application]::DoEvents()
    }

    if ($delay -gt 0) {
        Write-Log "Odliczanie do nagrywania: start za $delay sek..." "INFO"
        for ($i = $delay; $i -gt 0; $i--) {
            Start-Sleep -Seconds 1
        }
    }

    if ($isCrop) {
        $txtOverlayTitle.Text = "Wycinek ${cropW}x${cropH}..."
        Write-Log "Rejestracja wycinka pulpitu (${cropW}x${cropH} od [$cropX, $cropY]) w toku (FPS: $fps, Kursor: $drawMouse)..." "INFO"
    } else {
        $txtOverlayTitle.Text = "Pelny pulpit..."
        Write-Log "Rejestracja pelnego pulpitu w toku (FPS: $fps, Kursor: $drawMouse)..." "INFO"
    }

    # Przygotowanie i wyswietlenie plywajacego paska na ekranie
    $screenArea = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $overlayWindow.Left = $screenArea.Right - 390
    $overlayWindow.Top = 30
    $txtOverlayTimer.Text = "00:00"
    $script:recordStartTime = Get-Date
    $overlayTimer.Start()
    $overlayWindow.Show()

    if (-not $isManual) {
        $btnStartRecordGif.IsEnabled = $false
        $btnOpenGifFolder.IsEnabled = $false

        $recOk = Start-DesktopScreenRecording -OutputPath $tempMkv `
                                              -X $cropX `
                                              -Y $cropY `
                                              -Width $cropW `
                                              -Height $cropH `
                                              -Fps $fps `
                                              -DrawMouse $drawMouse `
                                              -DurationSeconds $recDuration `
                                              -LogCallback ${function:Write-Log}

        & $script:StopRecordingRoutine
    } else {
        $btnStartRecordGif.Visibility = [System.Windows.Visibility]::Collapsed
        $btnStopRecordGif.Visibility = [System.Windows.Visibility]::Visible

        $recOk = Start-DesktopScreenRecording -OutputPath $tempMkv `
                                              -X $cropX `
                                              -Y $cropY `
                                              -Width $cropW `
                                              -Height $cropH `
                                              -Fps $fps `
                                              -DrawMouse $drawMouse `
                                              -DurationSeconds 0 `
                                              -LogCallback ${function:Write-Log}

        Write-Log "Nagrywanie aktywne. Aby zakonczyc: nacisnij F9, Ctrl+Shift+S lub kliknij czerwona ikonke 'Zatrzymaj' na ekranie." "INFO"
    }
})

# Podpiecie przyciskow zatrzymania do wspolnej rutyny
$btnStopRecordGif.Add_Click({
    & $script:StopRecordingRoutine
})

$btnOverlayStop.Add_Click({
    & $script:StopRecordingRoutine
})

}
