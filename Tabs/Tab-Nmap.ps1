function Get-TabNmapXaml {
    return @'
            <TabItem Name="tabNmap" Header="Skaner Sieci (Nmap)">
                <Grid Margin="10" Background="#FFFFFF">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                        <!-- Sekcja celow skanowania -->
                        <GroupBox Grid.Row="0" Header="Cele skanowania i zakres portow" Margin="0,0,0,6">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="2*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <StackPanel Grid.Row="0" Grid.Column="0">
                                    <TextBlock Text="Cel (IP, CIDR, zakres, host lub domena):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="6"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBox Grid.Column="0" Name="txtNmapTarget" Text=""/>
                                        <Button Grid.Column="2" Name="btnNmapDetectSubnet" Content="Wykryj podsiec" Style="{StaticResource SecondaryButton}" Height="28"/>
                                    </Grid>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="2">
                                    <TextBlock Text="Porty (-p, opcjonalnie):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <TextBox Name="txtNmapPorts" ToolTip="Np. 22,80,443,3389 lub 1-1024"/>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="4">
                                    <TextBlock Text="Wyklucz hosty (--exclude):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <TextBox Name="txtNmapExclude" ToolTip="Np. 192.168.1.1"/>
                                </StackPanel>
                            </Grid>
                        </GroupBox>

                        <!-- Profil i opcje skanowania -->
                        <Grid Grid.Row="1" Margin="0,0,0,6">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <GroupBox Grid.Column="0" Header="Profil skanowania" Margin="0">
                                <StackPanel>
                                    <TextBlock Text="Wybierz silnik i tryb:" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                    <ComboBox Name="cmbNmapProfile" SelectedIndex="1" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8" Margin="0,0,0,6">
                                        <ComboBoxItem Content="PowerShell Native - Odkrywanie hostow (bez instalacji Nmap)"/>
                                        <ComboBoxItem Content="PowerShell Native - Skan portow TCP (bez instalacji Nmap)"/>
                                        <ComboBoxItem Content="Nmap: Ping Sweep - odkrywanie aktywnych hostow (-sn)"/>
                                        <ComboBoxItem Content="Nmap: Szybki skan Top 100 portow (-F)"/>
                                        <ComboBoxItem Content="Nmap: Standardowy skan TCP Connect (-sT)"/>
                                        <ComboBoxItem Content="Nmap: SYN Stealth Scan (-sS, wymaga Admin/Npcap)"/>
                                        <ComboBoxItem Content="Nmap: Wykrywanie uslug i wersji (-sV)"/>
                                        <ComboBoxItem Content="Nmap: Wykrywanie systemu OS + Traceroute (-O --traceroute)"/>
                                        <ComboBoxItem Content="Nmap: Pelny skan wszystkich portow 1-65535 (-p-)"/>
                                        <ComboBoxItem Content="Nmap: Audyt podatnosci NSE (--script vuln,safe -sV)"/>
                                        <ComboBoxItem Content="Nmap: Skan UDP Top 50 portow (-sU --top-ports 50)"/>
                                    </ComboBox>

                                    <Grid Name="pnlNmapTimingArgs">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="8"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0">
                                            <TextBlock Text="Agresywnosc / Timing (tylko Nmap):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                            <ComboBox Name="cmbNmapTiming" SelectedIndex="1" Height="28" Background="#FFFFFF" Foreground="#0F172A" FontSize="11" BorderBrush="#94A3B8">
                                                <ComboBoxItem Content="T3 - Normalny (domyslny)"/>
                                                <ComboBoxItem Content="T4 - Agresywny (szybki LAN)"/>
                                                <ComboBoxItem Content="T2 - Uprzejmy (niski ruch)"/>
                                                <ComboBoxItem Content="T1 - Skryty (wolny)"/>
                                                <ComboBoxItem Content="T5 - Maksymalna predkosc"/>
                                            </ComboBox>
                                        </StackPanel>
                                        <StackPanel Grid.Column="2">
                                            <TextBlock Text="Dodatkowe flagi CLI (tylko Nmap):" FontWeight="SemiBold" Margin="0,0,0,3"/>
                                            <TextBox Name="txtNmapExtraArgs" Height="28" ToolTip="Np. --reason --packet-trace"/>
                                        </StackPanel>
                                    </Grid>
                                </StackPanel>
                            </GroupBox>

                            <StackPanel Grid.Column="2">
                                <GroupBox Header="Opcje wspolne (PowerShell Native i Nmap)" Margin="0,0,0,6">
                                    <UniformGrid Columns="3" VerticalAlignment="Top">
                                        <CheckBox Name="chkNmapSkipPing" Content="Pomin ping (-Pn)" Margin="0,2,8,2"/>
                                        <CheckBox Name="chkNmapNoDns" Content="Bez DNS (-n)" IsChecked="True" Margin="0,2,8,2"/>
                                        <CheckBox Name="chkNmapOpenOnly" Content="Tylko otwarte (--open)" IsChecked="True" Margin="0,2,0,2"/>
                                    </UniformGrid>
                                </GroupBox>

                                <GroupBox Name="grpNmapOnlyOptions" Header="Opcje tylko dla Nmap (NSE i detekcja)" Margin="0">
                                    <StackPanel>
                                        <UniformGrid Columns="3" VerticalAlignment="Top">
                                            <CheckBox Name="chkNmapServiceVersion" Content="Wersje uslug (-sV)" Margin="0,2,8,2"/>
                                            <CheckBox Name="chkNmapOsDetect" Content="System OS (-O)" Margin="0,2,8,2"/>
                                            <CheckBox Name="chkNmapDefaultScripts" Content="Skrypty NSE (-sC)" Margin="0,2,0,2"/>
                                        </UniformGrid>
                                        <TextBlock Name="lblNmapOnlyNote" Text="Nieaktywne dla trybu PowerShell Native - wybierz profil Nmap powyzej." FontSize="10" Foreground="#64748B" FontStyle="Italic" Margin="0,2,0,0"/>
                                    </StackPanel>
                                </GroupBox>
                            </StackPanel>
                        </Grid>

                        <!-- Podglad komendy -->
                        <Grid Grid.Row="2" Margin="0,0,0,6">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="8"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Grid.Column="0" Text="Podglad polecenia:" FontWeight="SemiBold" VerticalAlignment="Center"/>
                            <TextBox Grid.Column="2" Name="txtNmapCmdPreview" IsReadOnly="True" Background="#F8FAFC" FontFamily="Consolas" FontSize="11" Height="26"/>
                        </Grid>

                        <!-- Pasek postepu i przyciski akcji -->
                        <Grid Grid.Row="3" Margin="0,0,0,6">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                <DockPanel Margin="0,0,0,2">
                                    <TextBlock Name="lblNmapProgressTitle" Text="Postep skanowania:" FontSize="11" FontWeight="SemiBold" DockPanel.Dock="Left"/>
                                    <TextBlock Name="lblNmapStatus" Text="Gotowy" FontSize="11" Foreground="#64748B" HorizontalAlignment="Right"/>
                                </DockPanel>
                                <ProgressBar Name="pbNmapProgress" Height="12" Minimum="0" Maximum="100" Value="0" Background="#E2E8F0" Foreground="#2563EB" BorderThickness="0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                                <Button Name="btnNmapEnsure" Content="Sprawdz / Instaluj Nmap" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapExport" Content="Eksportuj raport..." Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStop" Content="Zatrzymaj" Style="{StaticResource SecondaryButton}" Background="#FEE2E2" BorderBrush="#EF4444" Foreground="#991B1B" IsEnabled="False" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStart" Content="Uruchom skan" Style="{StaticResource PrimaryButton}"/>
                            </StackPanel>
                        </Grid>

                        <!-- Wynik skanowania Nmap: tylko ta sekcja jest przewijana -->
                        <TabControl Grid.Row="4" Name="tcNmapResults" Background="#FFFFFF" BorderBrush="#CBD5E1" MinHeight="160">
                            <TabItem Header="Tabela wynikow">
                                <DataGrid Name="dgNmapResults" AutoGenerateColumns="False" IsReadOnly="True"
                                          CanUserAddRows="False" CanUserDeleteRows="False" CanUserSortColumns="True"
                                          HeadersVisibility="Column" GridLinesVisibility="Horizontal"
                                          HorizontalGridLinesBrush="#E2E8F0" AlternatingRowBackground="#F8FAFC"
                                          Background="#FFFFFF" Foreground="#0F172A" FontSize="11" MinRowHeight="24"
                                          VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                                          BorderThickness="0" SelectionUnit="FullRow">
                                    <DataGrid.Columns>
                                        <DataGridTextColumn Header="Host (IP)" Binding="{Binding IP}" Width="125" FontWeight="SemiBold"/>
                                        <DataGridTextColumn Header="Nazwa DNS" Binding="{Binding Hostname}" Width="180"/>
                                        <DataGridTextColumn Header="MAC / Producent" Binding="{Binding MAC}" Width="170"/>
                                        <DataGridTextColumn Header="Status" Binding="{Binding Status}" Width="60"/>
                                        <DataGridTextColumn Header="Ping" Binding="{Binding Latency}" Width="65"/>
                                        <DataGridTextColumn Header="Otwarte porty / Uslugi" Binding="{Binding Ports}" Width="*">
                                            <DataGridTextColumn.ElementStyle>
                                                <Style TargetType="TextBlock">
                                                    <Setter Property="TextWrapping" Value="Wrap"/>
                                                    <Setter Property="FontSize" Value="11"/>
                                                    <Setter Property="Padding" Value="2,3,2,3"/>
                                                </Style>
                                            </DataGridTextColumn.ElementStyle>
                                        </DataGridTextColumn>
                                    </DataGrid.Columns>
                                </DataGrid>
                            </TabItem>
                            <TabItem Header="Raport konsolowy (Tabela + Log)">
                                <TextBox Name="txtNmapOutput" Background="#0F172A" Foreground="#E2E8F0"
                                         FontFamily="Consolas" FontSize="11" IsReadOnly="True"
                                         AcceptsReturn="True" TextWrapping="NoWrap"
                                         VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                                         Height="Auto" VerticalContentAlignment="Top"
                                         BorderThickness="0" Padding="8"/>
                            </TabItem>
                        </TabControl>
                </Grid>
            </TabItem>
'@
}

function Initialize-TabNmap {
    $txtNmapTarget = $window.FindName("txtNmapTarget")
    $btnNmapDetectSubnet = $window.FindName("btnNmapDetectSubnet")
    $txtNmapPorts = $window.FindName("txtNmapPorts")
    $txtNmapExclude = $window.FindName("txtNmapExclude")
    $cmbNmapProfile = $window.FindName("cmbNmapProfile")
    $cmbNmapTiming = $window.FindName("cmbNmapTiming")
    $txtNmapExtraArgs = $window.FindName("txtNmapExtraArgs")
    $chkNmapServiceVersion = $window.FindName("chkNmapServiceVersion")
    $chkNmapOsDetect = $window.FindName("chkNmapOsDetect")
    $chkNmapSkipPing = $window.FindName("chkNmapSkipPing")
    $chkNmapDefaultScripts = $window.FindName("chkNmapDefaultScripts")
    $chkNmapNoDns = $window.FindName("chkNmapNoDns")
    $chkNmapOpenOnly = $window.FindName("chkNmapOpenOnly")
    $txtNmapCmdPreview = $window.FindName("txtNmapCmdPreview")
    $lblNmapStatus = $window.FindName("lblNmapStatus")
    $pbNmapProgress = $window.FindName("pbNmapProgress")
    $btnNmapEnsure = $window.FindName("btnNmapEnsure")
    $btnNmapExport = $window.FindName("btnNmapExport")
    $btnNmapStop = $window.FindName("btnNmapStop")
    $btnNmapStart = $window.FindName("btnNmapStart")
    $txtNmapOutput = $window.FindName("txtNmapOutput")
    $dgNmapResults = $window.FindName("dgNmapResults")
    $tcNmapResults = $window.FindName("tcNmapResults")
    $pnlNmapTimingArgs = $window.FindName("pnlNmapTimingArgs")
    $grpNmapOnlyOptions = $window.FindName("grpNmapOnlyOptions")
    $lblNmapOnlyNote = $window.FindName("lblNmapOnlyNote")
    $lblNmapProgressTitle = $window.FindName("lblNmapProgressTitle")

    $script:nmapTableItems = New-Object System.Collections.ObjectModel.ObservableCollection[object]
    if ($dgNmapResults) { $dgNmapResults.ItemsSource = $script:nmapTableItems }

    $script:nmapProcess = $null
    $script:nmapStopRequested = $false
    $script:nmapLastXmlPath = $null

    function Remove-LastNmapTempXml {
        if ($script:nmapLastXmlPath -and (Test-Path -LiteralPath $script:nmapLastXmlPath)) {
            try { Remove-Item -LiteralPath $script:nmapLastXmlPath -Force -ErrorAction SilentlyContinue } catch {}
        }
        $script:nmapLastXmlPath = $null
    }

    $window.Add_Closed({ Remove-LastNmapTempXml })

    function Format-NmapConsoleTable {
        param(
            [Parameter(Mandatory = $false)]$Items,
            [string]$Title = "RAPORT SKANOWANIA SIECI",
            [string]$Summary = ""
        )

        $sb = [System.Text.StringBuilder]::new()
        $rows = @($Items)
        if ($rows.Count -eq 0) {
            [void]$sb.AppendLine("=== $Title ===")
            [void]$sb.AppendLine("(Brak aktywnych hostow spelniajacych kryteria)")
            if ($Summary) { [void]$sb.AppendLine($Summary) }
            return $sb.ToString()
        }

        $cols = @(
            @{ Key = 'IP';       Header = 'HOST (IP)';              Min = 11; Max = 18 }
            @{ Key = 'Hostname'; Header = 'NAZWA DNS';              Min = 11; Max = 26 }
            @{ Key = 'MAC';      Header = 'MAC / PRODUCENT';        Min = 15; Max = 28 }
            @{ Key = 'Status';   Header = 'STATUS';                 Min = 6;  Max = 8  }
            @{ Key = 'Latency';  Header = 'PING';                   Min = 5;  Max = 9  }
            @{ Key = 'Ports';    Header = 'OTWARTE PORTY / USLUGI'; Min = 22; Max = 64 }
        )

        $widths = @{}
        foreach ($c in $cols) {
            $w = [Math]::Max($c.Min, $c.Header.Length)
            foreach ($r in $rows) {
                $val = [string]($r.($c.Key))
                if ($val.Length -gt $w) { $w = $val.Length }
            }
            if ($w -gt $c.Max) { $w = $c.Max }
            $widths[$c.Key] = $w
        }

        $sepParts = foreach ($c in $cols) { '-' * ($widths[$c.Key] + 2) }
        $sepLine = '+' + ($sepParts -join '+') + '+'

        [void]$sb.AppendLine("=== $Title ===")
        [void]$sb.AppendLine($sepLine)
        $hdrCells = foreach ($c in $cols) { ' ' + $c.Header.PadRight($widths[$c.Key]) + ' ' }
        [void]$sb.AppendLine('|' + ($hdrCells -join '|') + '|')
        [void]$sb.AppendLine($sepLine)

        foreach ($r in $rows) {
            $cellLines = @{}
            $maxLines = 1
            foreach ($c in $cols) {
                $raw = [string]($r.($c.Key))
                if ([string]::IsNullOrEmpty($raw)) { $raw = '-' }
                $cw = $widths[$c.Key]
                $wrapped = [System.Collections.Generic.List[string]]::new()
                if ($c.Key -eq 'Ports' -and $raw.Length -gt $cw) {
                    $cur = ''
                    foreach ($tok in ($raw -split ',\s*')) {
                        $piece = if ($cur) { "$cur, $tok" } else { $tok }
                        if ($piece.Length -le $cw) {
                            $cur = $piece
                        } else {
                            if ($cur) { [void]$wrapped.Add($cur) }
                            while ($tok.Length -gt $cw) {
                                [void]$wrapped.Add($tok.Substring(0, $cw))
                                $tok = $tok.Substring($cw)
                            }
                            $cur = $tok
                        }
                    }
                    if ($cur) { [void]$wrapped.Add($cur) }
                } else {
                    if ($raw.Length -gt $cw) { $raw = $raw.Substring(0, $cw - 3) + '...' }
                    [void]$wrapped.Add($raw)
                }
                $cellLines[$c.Key] = $wrapped
                if ($wrapped.Count -gt $maxLines) { $maxLines = $wrapped.Count }
            }

            for ($li = 0; $li -lt $maxLines; $li++) {
                $rowCells = foreach ($c in $cols) {
                    $list = $cellLines[$c.Key]
                    $txt = if ($li -lt $list.Count) { $list[$li] } else { '' }
                    ' ' + $txt.PadRight($widths[$c.Key]) + ' '
                }
                [void]$sb.AppendLine('|' + ($rowCells -join '|') + '|')
            }
        }

        [void]$sb.AppendLine($sepLine)
        if ($Summary) {
            [void]$sb.AppendLine($Summary)
        }
        return $sb.ToString()
    }

    function Get-LocalSubnetCidr {
        try {
            $cfg = Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4DefaultGateway -and $_.IPv4Address } | Select-Object -First 1
            if ($cfg -and $cfg.IPv4Address) {
                $ipStr = $cfg.IPv4Address.IPAddress
                $prefix = [int]$cfg.IPv4Address.PrefixLength
                $ipBytes = [System.Net.IPAddress]::Parse($ipStr).GetAddressBytes()
                $maskInt = if ($prefix -eq 0) { [uint32]0 } else { [uint32]::MaxValue -shl (32 - $prefix) }
                $ipInt = ([uint32]$ipBytes[0] -shl 24) -bor ([uint32]$ipBytes[1] -shl 16) -bor ([uint32]$ipBytes[2] -shl 8) -bor [uint32]$ipBytes[3]
                $netInt = $ipInt -band $maskInt
                $netIp = "{0}.{1}.{2}.{3}/{4}" -f (($netInt -shr 24) -band 0xFF), (($netInt -shr 16) -band 0xFF), (($netInt -shr 8) -band 0xFF), ($netInt -band 0xFF), $prefix
                return $netIp
            }
        } catch {}
        return "192.168.1.0/24"
    }

    function Build-NmapArguments {
        param(
            [string]$XmlOutPath = "",
            [switch]$ForPreview
        )

        $nmapArgs = [System.Collections.Generic.List[string]]::new()
        $profileIdx = $cmbNmapProfile.SelectedIndex
        $portsText = $txtNmapPorts.Text.Trim()
        $hasCustomPorts = -not [string]::IsNullOrWhiteSpace($portsText)

        switch ($profileIdx) {
            2 { [void]$nmapArgs.Add("-sn") }
            3 { [void]$nmapArgs.Add("-F") }
            4 { [void]$nmapArgs.Add("-sT") }
            5 { [void]$nmapArgs.Add("-sS") }
            6 { [void]$nmapArgs.Add("-sV"); [void]$nmapArgs.Add("--version-intensity"); [void]$nmapArgs.Add("5") }
            7 { [void]$nmapArgs.Add("-O"); [void]$nmapArgs.Add("--traceroute") }
            8 { [void]$nmapArgs.Add("-p-") }
            9 { [void]$nmapArgs.Add("--script"); [void]$nmapArgs.Add("vuln,safe"); [void]$nmapArgs.Add("-sV") }
            10 {
                [void]$nmapArgs.Add("-sU")
                if (-not $hasCustomPorts) {
                    [void]$nmapArgs.Add("--top-ports")
                    [void]$nmapArgs.Add("50")
                }
            }
        }

        if ($cmbNmapTiming.Text -match '^(T[1-5])') {
            [void]$nmapArgs.Add("-$($matches[1])")
        }

        if ($chkNmapServiceVersion.IsChecked -and -not $nmapArgs.Contains("-sV")) { [void]$nmapArgs.Add("-sV") }
        if ($chkNmapOsDetect.IsChecked -and -not $nmapArgs.Contains("-O")) { [void]$nmapArgs.Add("-O") }
        if ($chkNmapSkipPing.IsChecked) { [void]$nmapArgs.Add("-Pn") }
        if ($chkNmapDefaultScripts.IsChecked -and -not $nmapArgs.Contains("-sC")) { [void]$nmapArgs.Add("-sC") }
        if ($chkNmapNoDns.IsChecked) { [void]$nmapArgs.Add("-n") }
        if ($chkNmapOpenOnly.IsChecked) { [void]$nmapArgs.Add("--open") }

        if ($hasCustomPorts -and -not $nmapArgs.Contains("-sn") -and -not $nmapArgs.Contains("-p-")) {
            [void]$nmapArgs.Add("-p")
            [void]$nmapArgs.Add($portsText)
        }

        $exclText = $txtNmapExclude.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($exclText)) {
            [void]$nmapArgs.Add("--exclude")
            [void]$nmapArgs.Add($exclText)
        }

        $extraText = $txtNmapExtraArgs.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($extraText)) {
            foreach ($tok in ($extraText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($tok)) { [void]$nmapArgs.Add($tok) }
            }
        }

        if (-not $ForPreview) {
            [void]$nmapArgs.Add("--stats-every")
            [void]$nmapArgs.Add("2s")
        }

        if (-not [string]::IsNullOrWhiteSpace($XmlOutPath)) {
            [void]$nmapArgs.Add("-oX")
            [void]$nmapArgs.Add($XmlOutPath)
        }

        $targetText = $txtNmapTarget.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($targetText)) {
            foreach ($t in ($targetText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($t)) { [void]$nmapArgs.Add($t) }
            }
        }

        return $nmapArgs
    }

    function Update-NmapModeUi {
        $isNative = ($cmbNmapProfile.SelectedIndex -in @(0, 1))
        if ($pnlNmapTimingArgs) {
            $pnlNmapTimingArgs.IsEnabled = -not $isNative
            $pnlNmapTimingArgs.Opacity = if ($isNative) { 0.5 } else { 1.0 }
        }
        if ($grpNmapOnlyOptions) {
            $grpNmapOnlyOptions.IsEnabled = -not $isNative
            $grpNmapOnlyOptions.Opacity = if ($isNative) { 0.5 } else { 1.0 }
        }
        if ($lblNmapOnlyNote) {
            $lblNmapOnlyNote.Visibility = if ($isNative) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        }
        if ($lblNmapProgressTitle) {
            $lblNmapProgressTitle.Text = if ($isNative) { "Postep skanowania (PowerShell Native):" } else { "Postep skanowania (Nmap):" }
        }
    }

    function Update-NmapPreview {
        Update-NmapModeUi
        if ($cmbNmapProfile.SelectedIndex -in @(0, 1)) {
            $modeLabel = if ($cmbNmapProfile.SelectedIndex -eq 0) { "PingSweep" } else { "TcpScan" }
            $flags = [System.Collections.Generic.List[string]]::new()
            if ($chkNmapSkipPing.IsChecked) { [void]$flags.Add("-SkipPing") }
            if ($chkNmapNoDns.IsChecked) { [void]$flags.Add("-NoDns") }
            if ($chkNmapOpenOnly.IsChecked) { [void]$flags.Add("-OpenOnly") }
            $pInfo = if ($txtNmapPorts.Text.Trim()) { " -Ports $($txtNmapPorts.Text.Trim())" } else { "" }
            $fInfo = if ($flags.Count -gt 0) { " " + ($flags -join " ") } else { "" }
            $txtNmapCmdPreview.Text = "[PowerShell Native $modeLabel] Target: $($txtNmapTarget.Text.Trim())$pInfo$fInfo"
            return
        }
        $previewArgs = Build-NmapArguments -ForPreview
        $txtNmapCmdPreview.Text = "nmap " + ($previewArgs -join " ")
    }

    function Expand-NativeTargets {
        param([string]$TargetExpr, [string]$ExcludeExpr)
        $exclSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        if (-not [string]::IsNullOrWhiteSpace($ExcludeExpr)) {
            foreach ($e in ($ExcludeExpr -split '[,\s]+')) {
                if (-not [string]::IsNullOrWhiteSpace($e)) { [void]$exclSet.Add($e.Trim()) }
            }
        }
        $hosts = [System.Collections.Generic.List[string]]::new()
        foreach ($tok in ($TargetExpr -split '[,\s]+')) {
            $t = $tok.Trim()
            if ([string]::IsNullOrWhiteSpace($t)) { continue }
            if ($t -match '^(\d+\.\d+\.\d+\.\d+)/(\d+)$') {
                $baseIp = $matches[1]
                $prefix = [int]$matches[2]
                $parsedIp = $null
                if (-not [System.Net.IPAddress]::TryParse($baseIp, [ref]$parsedIp)) {
                    Write-Log "Pominieto nieprawidlowy adres CIDR: $t" "WARN"
                    continue
                }
                if ($prefix -gt 32) {
                    Write-Log "Pominieto nieprawidlowa maske CIDR: $t" "WARN"
                    continue
                }
                if ($prefix -lt 22) {
                    Write-Log "Maska /$prefix dla $t zostala ograniczona do /22 (max 1022 hostow w trybie PowerShell Native)." "WARN"
                    $prefix = 22
                }
                $bytes = $parsedIp.GetAddressBytes()
                $ipInt = ([uint32]$bytes[0] -shl 24) -bor ([uint32]$bytes[1] -shl 16) -bor ([uint32]$bytes[2] -shl 8) -bor [uint32]$bytes[3]
                $mask = if ($prefix -eq 0) { [uint32]0 } else { [uint32]::MaxValue -shl (32 - $prefix) }
                $net = $ipInt -band $mask
                $bcast = $net -bor (-bnot $mask)
                if ($prefix -eq 32) {
                    $ipOut = "{0}.{1}.{2}.{3}" -f (($net -shr 24) -band 0xFF), (($net -shr 16) -band 0xFF), (($net -shr 8) -band 0xFF), ($net -band 0xFF)
                    if (-not $exclSet.Contains($ipOut)) { [void]$hosts.Add($ipOut) }
                } elseif ($prefix -eq 31) {
                    for ($cur = $net; $cur -le $bcast; $cur++) {
                        $ipOut = "{0}.{1}.{2}.{3}" -f (($cur -shr 24) -band 0xFF), (($cur -shr 16) -band 0xFF), (($cur -shr 8) -band 0xFF), ($cur -band 0xFF)
                        if (-not $exclSet.Contains($ipOut)) { [void]$hosts.Add($ipOut) }
                    }
                } else {
                    for ($cur = $net + 1; $cur -lt $bcast; $cur++) {
                        $ipOut = "{0}.{1}.{2}.{3}" -f (($cur -shr 24) -band 0xFF), (($cur -shr 16) -band 0xFF), (($cur -shr 8) -band 0xFF), ($cur -band 0xFF)
                        if (-not $exclSet.Contains($ipOut)) { [void]$hosts.Add($ipOut) }
                    }
                }
            } elseif ($t -match '^(\d+\.\d+\.\d+\.)(\d+)-(\d+)$') {
                $pfx = $matches[1]; $s = [int]$matches[2]; $e = [int]$matches[3]
                $baseCheck = $null
                if (-not [System.Net.IPAddress]::TryParse("${pfx}1", [ref]$baseCheck) -or $s -lt 0 -or $e -gt 255 -or $s -gt $e) {
                    Write-Log "Pominieto nieprawidlowy zakres IP: $t (dozwolone 0-255, start <= koniec)." "WARN"
                    continue
                }
                for ($i = $s; $i -le $e; $i++) {
                    $ipOut = "$pfx$i"
                    if (-not $exclSet.Contains($ipOut)) { [void]$hosts.Add($ipOut) }
                }
            } else {
                if (-not $exclSet.Contains($t)) { [void]$hosts.Add($t) }
            }
        }
        return $hosts
    }

    function Expand-NativePorts {
        param([string]$PortExpr)
        if ([string]::IsNullOrWhiteSpace($PortExpr)) {
            return @(21,22,23,25,53,80,110,135,139,143,443,445,587,993,995,1433,1521,3306,3389,5432,5900,5985,5986,6379,8000,8080,8443,9000,9090,27017)
        }
        $ports = [System.Collections.Generic.List[int]]::new()
        foreach ($part in ($PortExpr -split ',')) {
            $p = $part.Trim()
            if ($p -match '^(\d+)-(\d+)$') {
                $a = [int]$matches[1]; $b = [int]$matches[2]
                if ($b -gt 65535) { $b = 65535 }
                for ($x = $a; $x -le $b; $x++) { [void]$ports.Add($x) }
            } elseif ($p -match '^\d+$') {
                $v = [int]$p
                if ($v -ge 1 -and $v -le 65535) { [void]$ports.Add($v) }
            }
        }
        return $ports
    }

    function Invoke-NativeNetworkScan {
        param([string]$TargetExpr, [string]$ExcludeExpr, [string]$PortExpr, [bool]$ScanPorts, [bool]$SkipPing, [bool]$ResolveDns)

        $hosts = Expand-NativeTargets -TargetExpr $TargetExpr -ExcludeExpr $ExcludeExpr
        if ($hosts.Count -eq 0) {
            Write-Log "Brak poprawnych celow do skanowania." "WARN"
            return
        }
        $ports = if ($ScanPorts) { Expand-NativePorts -PortExpr $PortExpr } else { @() }
        $svcMap = @{
            21='ftp'; 22='ssh'; 23='telnet'; 25='smtp'; 53='dns'; 80='http'; 110='pop3'; 135='msrpc';
            139='netbios-ssn'; 143='imap'; 443='https'; 445='microsoft-ds'; 587='smtp'; 993='imaps';
            995='pop3s'; 1433='mssql'; 1521='oracle'; 3306='mysql'; 3389='rdp'; 5432='postgresql';
            5900='vnc'; 5985='winrm-http'; 5986='winrm-https'; 6379='redis'; 8000='http-alt';
            8080='http-proxy'; 8443='https-alt'; 9000='http-alt'; 9090='http-alt'; 27017='mongodb'
        }

        $txtNmapOutput.AppendText("=== PowerShell Native Scanner (bez instalacji Nmap) ===`r`n")
        $txtNmapOutput.AppendText("Cel: $TargetExpr ($($hosts.Count) hostow) | Tryb: $(if ($ScanPorts) {"TCP ($($ports.Count) portow)"} else {'Ping Sweep'})`r`n`r`n")

        $arpTable = @{}
        try {
            Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue | ForEach-Object {
                if ($_.LinkLayerAddress -and $_.LinkLayerAddress -ne '00-00-00-00-00-00') {
                    $arpTable[$_.IPAddress] = $_.LinkLayerAddress
                }
            }
        } catch {}

        $pool = [RunspaceFactory]::CreateRunspacePool(1, 64)
        $pool.Open()
        $pingScript = {
            param($ip, $skipPing)
            if ($skipPing) { return [PSCustomObject]@{ IP = $ip; Up = $true; Latency = "-" } }
            $p = New-Object System.Net.NetworkInformation.Ping
            try {
                $r = $p.Send($ip, 450)
                return [PSCustomObject]@{ IP = $ip; Up = ($r.Status -eq 'Success'); Latency = "$($r.RoundtripTime)ms" }
            } catch {
                return [PSCustomObject]@{ IP = $ip; Up = $false; Latency = "" }
            } finally { $p.Dispose() }
        }

        $jobs = [System.Collections.Generic.List[object]]::new()
        foreach ($h in $hosts) {
            $ps = [PowerShell]::Create()
            $ps.RunspacePool = $pool
            [void]$ps.AddScript($pingScript).AddArgument($h).AddArgument($SkipPing)
            [void]$jobs.Add([PSCustomObject]@{ PS = $ps; Handle = $ps.BeginInvoke() })
        }

        $upHosts = [System.Collections.Generic.List[object]]::new()
        $done = 0
        foreach ($j in $jobs) {
            if ($script:nmapStopRequested) { break }
            $res = $j.PS.EndInvoke($j.Handle) | Select-Object -First 1
            $j.PS.Dispose()
            $done++
            if ($res -and $res.Up) { [void]$upHosts.Add($res) }
            $pct = if ($ScanPorts) { [Math]::Round(($done / $hosts.Count) * 40, 1) } else { [Math]::Round(($done / $hosts.Count) * 100, 1) }
            $pbNmapProgress.Value = $pct
            $lblNmapStatus.Text = "Hosty: $done/$($hosts.Count) ($pct%)"
            if ($done % 16 -eq 0) {
                $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
            }
        }

        if ($script:nmapStopRequested) {
            $pool.Close(); $pool.Dispose()
            $lblNmapStatus.Text = "Zatrzymano"
            Write-Log "Skanowanie zatrzymane przez uzytkownika." "WARN"
            return
        }

        $totalOpen = 0
        $portScript = {
            param($ip, $port)
            $tc = New-Object System.Net.Sockets.TcpClient
            $ar = $null
            try {
                $ar = $tc.BeginConnect($ip, $port, $null, $null)
                $ok = $ar.AsyncWaitHandle.WaitOne(300, $false)
                if ($ok -and $tc.Connected) {
                    $tc.EndConnect($ar)
                    return $port
                }
            } catch {} finally {
                if ($ar -and $ar.AsyncWaitHandle) { try { $ar.AsyncWaitHandle.Close() } catch {} }
                $tc.Close()
            }
            return $null
        }

        $hostIdx = 0
        foreach ($uh in $upHosts) {
            if ($script:nmapStopRequested) { break }
            $hostIdx++
            $macStr = if ($arpTable.ContainsKey($uh.IP)) { " | MAC: $($arpTable[$uh.IP])" } else { "" }
            $dnsStr = ""
            if ($ResolveDns) {
                try {
                    $dnsName = ([System.Net.Dns]::GetHostEntry($uh.IP)).HostName
                    if ($dnsName -and $dnsName -ne $uh.IP) { $dnsStr = " ($dnsName)" }
                } catch {}
            }
            $txtNmapOutput.AppendText("[+] Host aktywny: $($uh.IP)$dnsStr | Ping: $($uh.Latency)$macStr`r`n")

            $portBadges = [System.Collections.Generic.List[string]]::new()
            if ($ScanPorts -and $ports.Count -gt 0) {
                $pJobs = [System.Collections.Generic.List[object]]::new()
                foreach ($pt in $ports) {
                    if ($script:nmapStopRequested) { break }
                    $ps2 = [PowerShell]::Create()
                    $ps2.RunspacePool = $pool
                    [void]$ps2.AddScript($portScript).AddArgument($uh.IP).AddArgument($pt)
                    [void]$pJobs.Add([PSCustomObject]@{ PS = $ps2; Handle = $ps2.BeginInvoke() })
                }
                $openList = [System.Collections.Generic.List[int]]::new()
                foreach ($pj in $pJobs) {
                    if ($script:nmapStopRequested) {
                        try { $pj.PS.Stop() } catch {}
                        $pj.PS.Dispose()
                        continue
                    }
                    $rPort = $pj.PS.EndInvoke($pj.Handle)
                    $pj.PS.Dispose()
                    foreach ($item in $rPort) {
                        if ($null -ne $item) { [void]$openList.Add([int]$item) }
                    }
                }
                if ($script:nmapStopRequested) { break }
                $openSorted = $openList | Sort-Object
                if ($openSorted.Count -gt 0) {
                    foreach ($op in $openSorted) {
                        $svc = if ($svcMap.ContainsKey($op)) { $svcMap[$op] } else { "unknown" }
                        $txtNmapOutput.AppendText("    $op/tcp   open   $svc`r`n")
                        [void]$portBadges.Add("$op/tcp ($svc)")
                        $totalOpen++
                    }
                } else {
                    $txtNmapOutput.AppendText("    (brak otwartych portow z wybranej puli)`r`n")
                }
                $pct = 40 + [Math]::Round(($hostIdx / [Math]::Max(1, $upHosts.Count)) * 60, 1)
                $pbNmapProgress.Value = $pct
                $lblNmapStatus.Text = "Porty: $hostIdx/$($upHosts.Count) ($pct%)"
            }
            $macVal = if ($arpTable.ContainsKey($uh.IP)) { $arpTable[$uh.IP] } else { "-" }
            $dnsVal = if ($dnsStr) { $dnsStr.Trim(' ', '(', ')') } else { "-" }
            $portsSummary = if (-not $ScanPorts) { "(Ping Sweep)" } elseif ($portBadges.Count -gt 0) { $portBadges -join ", " } else { "brak otwartych" }
            $script:nmapTableItems.Add([PSCustomObject]@{
                IP       = $uh.IP
                Hostname = $dnsVal
                MAC      = $macVal
                Status   = "UP"
                Latency  = $uh.Latency
                Ports    = $portsSummary
            })
            $txtNmapOutput.ScrollToEnd()
            $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        }

        $pool.Close(); $pool.Dispose()
        $summaryLine = "Podsumowanie: aktywnych hostow $($upHosts.Count) / $($hosts.Count), otwartych portow TCP: $totalOpen"
        $tableText = Format-NmapConsoleTable -Items $script:nmapTableItems -Title "TABELA WYNIKOW (PowerShell Native)" -Summary $summaryLine
        if ($script:nmapStopRequested) {
            $lblNmapStatus.Text = "Zatrzymano"
            $txtNmapOutput.Text = "$tableText`r`n--- LOG PRZEBIEGU (PRZERWANO) ---`r`n$($txtNmapOutput.Text)"
            $txtNmapOutput.ScrollToHome()
            Write-Log "Skanowanie zatrzymane przez uzytkownika." "WARN"
            return
        }
        $pbNmapProgress.Value = 100
        $lblNmapStatus.Text = "Zakonczono (100%)"
        $txtNmapOutput.Text = "$tableText`r`n--- LOG PRZEBIEGU ---`r`n$($txtNmapOutput.Text)"
        $txtNmapOutput.ScrollToHome()
        if ($tcNmapResults -and $script:nmapTableItems.Count -gt 0) { $tcNmapResults.SelectedIndex = 0 }
        Write-Log "PowerShell Native Scan zakonczony. Aktywnych hostow: $($upHosts.Count), otwartych portow: $totalOpen." "OK"
    }

    $txtNmapTarget.Text = ""
    Update-NmapPreview

    $btnNmapDetectSubnet.Add_Click({
        $cidr = Get-LocalSubnetCidr
        $txtNmapTarget.Text = $cidr
        Update-NmapPreview
        Write-Log "Wykryto lokalna podsiec Nmap: $cidr" "INFO"
    })

    foreach ($ctrl in @($txtNmapTarget, $txtNmapPorts, $txtNmapExclude, $txtNmapExtraArgs)) {
        $ctrl.Add_TextChanged({ Update-NmapPreview })
    }
    foreach ($cmb in @($cmbNmapProfile, $cmbNmapTiming)) {
        $cmb.Add_SelectionChanged({ Update-NmapPreview })
    }
    foreach ($chk in @($chkNmapServiceVersion, $chkNmapOsDetect, $chkNmapSkipPing, $chkNmapDefaultScripts, $chkNmapNoDns, $chkNmapOpenOnly)) {
        $chk.Add_Checked({ Update-NmapPreview })
        $chk.Add_Unchecked({ Update-NmapPreview })
    }

    $btnNmapEnsure.Add_Click({
        $nmapExe = Ensure-Nmap -LogCallback ${function:Write-Log}
        if ($nmapExe) {
            $verLine = (& $nmapExe --version 2>$null | Select-Object -First 1)
            Write-Log "Nmap gotowy: $nmapExe ($verLine)" "OK"
            $lblNmapStatus.Text = "Nmap dostepny"
        }
    })

    $btnNmapExport.Add_Click({
        if ($script:nmapTableItems.Count -eq 0 -and [string]::IsNullOrWhiteSpace($txtNmapOutput.Text)) {
            Write-Log "Brak wynikow skanowania do eksportu." "WARN"
            return
        }
        $dlg = New-Object System.Windows.Forms.SaveFileDialog
        $dlg.Title = "Zapisz raport skanowania Nmap"
        $dlg.Filter = "Tabela CSV (*.csv)|*.csv|Raport tekstowy (*.txt)|*.txt|Raport XML Nmap (*.xml)|*.xml"
        $dlg.FileName = "nmap_scan_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            if ($dlg.FileName.EndsWith(".csv")) {
                $script:nmapTableItems | Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8 -Delimiter ";"
                Write-Log "Wyeksportowano tabele CSV: $($dlg.FileName)" "OK"
            } elseif ($dlg.FileName.EndsWith(".xml") -and $script:nmapLastXmlPath -and (Test-Path $script:nmapLastXmlPath)) {
                Copy-Item -LiteralPath $script:nmapLastXmlPath -Destination $dlg.FileName -Force
                Write-Log "Wyeksportowano raport XML Nmap: $($dlg.FileName)" "OK"
            } else {
                [System.IO.File]::WriteAllText($dlg.FileName, $txtNmapOutput.Text, (New-Object System.Text.UTF8Encoding($false)))
                Write-Log "Wyeksportowano raport tekstowy Nmap: $($dlg.FileName)" "OK"
            }
        }
    })

    $btnNmapStop.Add_Click({
        $script:nmapStopRequested = $true
        if ($script:nmapProcess -and -not $script:nmapProcess.HasExited) {
            try {
                $script:nmapProcess.Kill()
                Write-Log "Zatrzymano aktywny proces Nmap." "WARN"
            } catch {}
        }
    })

    $btnNmapStart.Add_Click({
        $targetRaw = $txtNmapTarget.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($targetRaw)) {
            Write-Log "Podaj cel skanowania Nmap (IP, CIDR lub host)." "WARN"
            return
        }

        foreach ($fieldVal in @($targetRaw, $txtNmapPorts.Text, $txtNmapExclude.Text, $txtNmapExtraArgs.Text)) {
            if ($fieldVal -match '[;&|><`$]') {
                Write-Log "Wykryto niedozwolone znaki powloki w parametrach skanu." "ERROR"
                return
            }
        }

        $script:nmapStopRequested = $false
        $txtNmapOutput.Clear()
        $script:nmapTableItems.Clear()
        $pbNmapProgress.Value = 0

        if ($cmbNmapProfile.SelectedIndex -in @(0, 1)) {
            $btnNmapStart.IsEnabled = $false
            $btnNmapStop.IsEnabled = $true
            $lblNmapStatus.Text = "Skanowanie PowerShell..."
            try {
                Invoke-NativeNetworkScan -TargetExpr $targetRaw `
                                         -ExcludeExpr $txtNmapExclude.Text.Trim() `
                                         -PortExpr $txtNmapPorts.Text.Trim() `
                                         -ScanPorts ($cmbNmapProfile.SelectedIndex -eq 1) `
                                         -SkipPing ([bool]$chkNmapSkipPing.IsChecked) `
                                         -ResolveDns (-not [bool]$chkNmapNoDns.IsChecked)
            } catch {
                Write-Log "Blad skanera PowerShell: $($_.Exception.Message)" "ERROR"
                $lblNmapStatus.Text = "Blad"
            } finally {
                $btnNmapStart.IsEnabled = $true
                $btnNmapStop.IsEnabled = $false
            }
            return
        }

        $nmapExe = Ensure-Nmap -LogCallback ${function:Write-Log}
        if (-not $nmapExe) { return }

        Remove-LastNmapTempXml

        if (($cmbNmapProfile.SelectedIndex -in @(2, 8)) -and -not [string]::IsNullOrWhiteSpace($txtNmapPorts.Text)) {
            Write-Log "Wybrany profil (-sn lub -p-) ignoruje recznie wpisane porty w polu -p." "WARN"
        }

        if (($cmbNmapProfile.SelectedIndex -in @(5, 7, 10)) -and -not (Test-IsAdmin)) {
            Write-Log "Wybrany tryb Nmap (-sS / -O / -sU) wymaga uprawnien Administratora oraz sterownika Npcap." "WARN"
        }

        $xmlPath = Join-Path $env:TEMP "toolbox_nmap_$([Guid]::NewGuid().ToString('N')).xml"
        $script:nmapLastXmlPath = $xmlPath
        $nmapArgs = Build-NmapArguments -XmlOutPath $xmlPath

        $lblNmapStatus.Text = "Skanowanie w toku..."
        $btnNmapStart.IsEnabled = $false
        $btnNmapStop.IsEnabled = $true

        Write-Log "Uruchamianie Nmap: nmap $($nmapArgs -join ' ')" "INFO"

        $quoted = foreach ($a in $nmapArgs) {
            if ($a -match '\s') { "`"$a`"" } else { $a }
        }

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $nmapExe
        $psi.Arguments = ($quoted -join ' ')
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        try {
            $script:nmapProcess = [System.Diagnostics.Process]::Start($psi)
            $outTask = $script:nmapProcess.StandardOutput.ReadLineAsync()
            $errTask = $script:nmapProcess.StandardError.ReadLineAsync()

            while ($true) {
                if ($outTask -and $outTask.IsCompleted) {
                    $line = $outTask.Result
                    if ($null -ne $line) {
                        if ($line -match 'About\s+([0-9\.]+)%\s+done') {
                            $pct = [double]$matches[1]
                            $pbNmapProgress.Value = $pct
                            $lblNmapStatus.Text = "$pct %"
                        } else {
                            $txtNmapOutput.AppendText("$line`r`n")
                            $txtNmapOutput.ScrollToEnd()
                        }
                        $outTask = $script:nmapProcess.StandardOutput.ReadLineAsync()
                    } else {
                        $outTask = $null
                    }
                }

                if ($errTask -and $errTask.IsCompleted) {
                    $errLine = $errTask.Result
                    if ($null -ne $errLine) {
                        $txtNmapOutput.AppendText("[STDERR] $errLine`r`n")
                        $txtNmapOutput.ScrollToEnd()
                        $errTask = $script:nmapProcess.StandardError.ReadLineAsync()
                    } else {
                        $errTask = $null
                    }
                }

                $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

                if ($script:nmapStopRequested) { break }
                if (-not $outTask -and -not $errTask -and $script:nmapProcess.HasExited) { break }

                Start-Sleep -Milliseconds 40
            }

            if (-not $script:nmapProcess.HasExited -and $script:nmapStopRequested) {
                try { $script:nmapProcess.Kill() } catch {}
            }
            $script:nmapProcess.WaitForExit()

            if ($script:nmapStopRequested) {
                $lblNmapStatus.Text = "Zatrzymano"
                Write-Log "Skanowanie Nmap przerwane przez uzytkownika." "WARN"
            } elseif ($script:nmapProcess.ExitCode -eq 0) {
                $pbNmapProgress.Value = 100
                $lblNmapStatus.Text = "Zakonczono (100%)"
                if (Test-Path -LiteralPath $xmlPath) {
                    try {
                        [xml]$xDoc = Get-Content -LiteralPath $xmlPath -Raw -Encoding UTF8
                        $hostsUp = @($xDoc.nmaprun.host | Where-Object { $_ -and $_.status -and $_.status.state -eq 'up' })
                        $openPortsCount = 0
                        foreach ($h in $hostsUp) {
                            $ipAddr = ($h.address | Where-Object { $_.addrtype -in @('ipv4', 'ipv6') } | Select-Object -First 1).addr
                            $macNode = $h.address | Where-Object { $_.addrtype -eq 'mac' } | Select-Object -First 1
                            $macText = if ($macNode) { if ($macNode.vendor) { "$($macNode.addr) ($($macNode.vendor))" } else { $macNode.addr } } else { "-" }
                            $dnsNode = if ($h.hostnames -and $h.hostnames.hostname) { $h.hostnames.hostname | Select-Object -First 1 } else { $null }
                            $dnsText = if ($dnsNode -and $dnsNode.name) { $dnsNode.name } else { "-" }
                            $latencyText = "-"
                            if ($h.times -and $h.times.srtt) {
                                $srttUs = 0
                                if ([double]::TryParse([string]$h.times.srtt, [ref]$srttUs)) {
                                    $ms = [Math]::Round($srttUs / 1000.0, 1)
                                    $latencyText = if ($ms -lt 1) { "<1ms" } else { "${ms}ms" }
                                }
                            }
                            $openPorts = @()
                            if ($h.ports -and $h.ports.port) {
                                $openPorts = @($h.ports.port | Where-Object { $_.state -and $_.state.state -eq 'open' })
                            }
                            $openPortsCount += $openPorts.Count
                            $pLabels = foreach ($op in $openPorts) {
                                $svcName = if ($op.service -and $op.service.name) { $op.service.name } else { "unknown" }
                                "$($op.portid)/$($op.protocol) ($svcName)"
                            }
                            $script:nmapTableItems.Add([PSCustomObject]@{
                                IP       = $ipAddr
                                Hostname = $dnsText
                                MAC      = $macText
                                Status   = "UP"
                                Latency  = $latencyText
                                Ports    = if ($pLabels) { $pLabels -join ", " } else { "brak otwartych" }
                            })
                        }
                        $summaryLine = "Podsumowanie: aktywnych hostow $($hostsUp.Count), otwartych portow: $openPortsCount"
                        $tableText = Format-NmapConsoleTable -Items $script:nmapTableItems -Title "TABELA WYNIKOW NMAP" -Summary $summaryLine
                        $txtNmapOutput.Text = "$tableText`r`n--- SUROWY LOG NMAP ---`r`n$($txtNmapOutput.Text)"
                        $txtNmapOutput.ScrollToHome()
                        if ($tcNmapResults -and $hostsUp.Count -gt 0) { $tcNmapResults.SelectedIndex = 0 }
                        Write-Log "Nmap zakonczony pomyslnie. Aktywnych hostow: $($hostsUp.Count), otwartych portow: $openPortsCount." "OK"
                    } catch {
                        Write-Log "Nmap zakonczony, ale nie udalo sie sparsowac XML: $($_.Exception.Message)" "WARN"
                    }
                } else {
                    Write-Log "Nmap zakonczony pomyslnie." "OK"
                }
            } else {
                $lblNmapStatus.Text = "Blad ($($script:nmapProcess.ExitCode))"
                Write-Log "Nmap zakonczyl prace z kodem: $($script:nmapProcess.ExitCode)" "ERROR"
            }
        } catch {
            Write-Log "Blad uruchamiania Nmap: $($_.Exception.Message)" "ERROR"
            $lblNmapStatus.Text = "Blad"
        } finally {
            $btnNmapStart.IsEnabled = $true
            $btnNmapStop.IsEnabled = $false
            $script:nmapProcess = $null
        }
    })
}
