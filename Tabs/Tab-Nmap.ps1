function Get-TabNmapXaml {
    return @'
            <TabItem Name="tabNmap" Header="Skaner Sieci (Nmap)">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" Background="#FFFFFF">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>

                        <!-- Sekcja celow skanowania -->
                        <GroupBox Grid.Row="0" Header="Cele skanowania i zakres portow" Margin="0,0,0,8">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="Auto"/>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="2*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <StackPanel Grid.Row="0" Grid.Column="0">
                                    <TextBlock Text="Cel (IP, CIDR, zakres, host lub domena):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="6"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBox Grid.Column="0" Name="txtNmapTarget" Text=""/>
                                        <Button Grid.Column="2" Name="btnNmapDetectSubnet" Content="Wykryj podsiec" Style="{StaticResource SecondaryButton}" Height="32"/>
                                    </Grid>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="2">
                                    <TextBlock Text="Porty (-p, opcjonalnie):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <TextBox Name="txtNmapPorts" ToolTip="Np. 22,80,443,3389 lub 1-1024"/>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="4">
                                    <TextBlock Text="Wyklucz hosty (--exclude):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <TextBox Name="txtNmapExclude" ToolTip="Np. 192.168.1.1"/>
                                </StackPanel>
                            </Grid>
                        </GroupBox>

                        <!-- Profil i opcje skanowania -->
                        <Grid Grid.Row="1" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <GroupBox Grid.Column="0" Header="Profil i wydajnosc" Margin="0">
                                <StackPanel>
                                    <TextBlock Text="Profil skanowania:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <ComboBox Name="cmbNmapProfile" SelectedIndex="1" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8" Margin="0,0,0,8">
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

                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="10"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0">
                                            <TextBlock Text="Agresywnosc / Timing:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                            <ComboBox Name="cmbNmapTiming" SelectedIndex="1" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8">
                                                <ComboBoxItem Content="T3 - Normalny (domyslny)"/>
                                                <ComboBoxItem Content="T4 - Agresywny (szybki LAN)"/>
                                                <ComboBoxItem Content="T2 - Uprzejmy (niski ruch)"/>
                                                <ComboBoxItem Content="T1 - Skryty (wolny)"/>
                                                <ComboBoxItem Content="T5 - Maksymalna predkosc"/>
                                            </ComboBox>
                                        </StackPanel>
                                        <StackPanel Grid.Column="2">
                                            <TextBlock Text="Dodatkowe flagi CLI:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                            <TextBox Name="txtNmapExtraArgs" Height="30" ToolTip="Np. --reason --packet-trace"/>
                                        </StackPanel>
                                    </Grid>
                                </StackPanel>
                            </GroupBox>

                            <GroupBox Grid.Column="2" Header="Opcje zaawansowane (NSE i detekcja)" Margin="0">
                                <UniformGrid Columns="2" VerticalAlignment="Top">
                                    <CheckBox Name="chkNmapServiceVersion" Content="Wersje uslug (-sV)" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapOsDetect" Content="System OS (-O)" Margin="0,4,0,4"/>
                                    <CheckBox Name="chkNmapSkipPing" Content="Pomin ping (-Pn)" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapDefaultScripts" Content="Skrypty NSE (-sC)" Margin="0,4,0,4"/>
                                    <CheckBox Name="chkNmapNoDns" Content="Bez DNS (-n)" IsChecked="True" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapOpenOnly" Content="Tylko otwarte (--open)" IsChecked="True" Margin="0,4,0,4"/>
                                </UniformGrid>
                            </GroupBox>
                        </Grid>

                        <!-- Podglad komendy -->
                        <Grid Grid.Row="2" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="8"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Grid.Column="0" Text="Podglad polecenia:" FontWeight="SemiBold" VerticalAlignment="Center"/>
                            <TextBox Grid.Column="2" Name="txtNmapCmdPreview" IsReadOnly="True" Background="#F8FAFC" FontFamily="Consolas" FontSize="12" Height="28"/>
                        </Grid>

                        <!-- Pasek postepu i przyciski akcji -->
                        <Grid Grid.Row="3" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                <DockPanel Margin="0,0,0,3">
                                    <TextBlock Text="Postep skanowania Nmap:" FontSize="12" FontWeight="SemiBold" DockPanel.Dock="Left"/>
                                    <TextBlock Name="lblNmapStatus" Text="Gotowy" FontSize="12" Foreground="#64748B" HorizontalAlignment="Right"/>
                                </DockPanel>
                                <ProgressBar Name="pbNmapProgress" Height="14" Minimum="0" Maximum="100" Value="0" Background="#E2E8F0" Foreground="#2563EB" BorderThickness="0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                                <Button Name="btnNmapEnsure" Content="Sprawdz / Instaluj Nmap" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapExport" Content="Eksportuj raport..." Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStop" Content="Zatrzymaj" Style="{StaticResource SecondaryButton}" Background="#FEE2E2" BorderBrush="#EF4444" Foreground="#991B1B" IsEnabled="False" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStart" Content="Uruchom skan Nmap" Style="{StaticResource PrimaryButton}"/>
                            </StackPanel>
                        </Grid>

                        <!-- Wynik skanowania Nmap: Tabela + Log surowy -->
                        <TabControl Grid.Row="5" Name="tcNmapResults" Background="#FFFFFF" BorderBrush="#CBD5E1" MinHeight="220">
                            <TabItem Header="Tabela wynikow">
                                <DataGrid Name="dgNmapResults" AutoGenerateColumns="False" IsReadOnly="True"
                                          CanUserAddRows="False" CanUserDeleteRows="False" CanUserSortColumns="True"
                                          HeadersVisibility="Column" GridLinesVisibility="Horizontal"
                                          HorizontalGridLinesBrush="#E2E8F0" AlternatingRowBackground="#F8FAFC"
                                          Background="#FFFFFF" Foreground="#0F172A" FontSize="12" RowHeight="28"
                                          BorderThickness="0" SelectionUnit="FullRow">
                                    <DataGrid.Columns>
                                        <DataGridTextColumn Header="Host (IP)" Binding="{Binding IP}" Width="135" FontWeight="SemiBold"/>
                                        <DataGridTextColumn Header="Nazwa DNS" Binding="{Binding Hostname}" Width="180"/>
                                        <DataGridTextColumn Header="MAC / Adres" Binding="{Binding MAC}" Width="150"/>
                                        <DataGridTextColumn Header="Status" Binding="{Binding Status}" Width="75"/>
                                        <DataGridTextColumn Header="Ping" Binding="{Binding Latency}" Width="65"/>
                                        <DataGridTextColumn Header="Otwarte porty / Uslugi" Binding="{Binding Ports}" Width="*"/>
                                    </DataGrid.Columns>
                                </DataGrid>
                            </TabItem>
                            <TabItem Header="Log surowy">
                                <TextBox Name="txtNmapOutput" Background="#0F172A" Foreground="#E2E8F0"
                                         FontFamily="Consolas" FontSize="12" IsReadOnly="True"
                                         AcceptsReturn="True" TextWrapping="NoWrap"
                                         VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                                         MinHeight="190" Height="Auto" BorderThickness="0" Padding="8"/>
                            </TabItem>
                        </TabControl>
                    </Grid>
                </ScrollViewer>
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

    $script:nmapTableItems = New-Object System.Collections.ObjectModel.ObservableCollection[object]
    if ($dgNmapResults) { $dgNmapResults.ItemsSource = $script:nmapTableItems }

    $script:nmapProcess = $null
    $script:nmapStopRequested = $false
    $script:nmapLastXmlPath = $null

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
        param([string]$XmlOutPath = "")

        $args = [System.Collections.Generic.List[string]]::new()
        $profileIdx = $cmbNmapProfile.SelectedIndex
        switch ($profileIdx) {
            2 { [void]$args.Add("-sn") }
            3 { [void]$args.Add("-F") }
            4 { [void]$args.Add("-sT") }
            5 { [void]$args.Add("-sS") }
            6 { [void]$args.Add("-sV"); [void]$args.Add("--version-intensity"); [void]$args.Add("5") }
            7 { [void]$args.Add("-O"); [void]$args.Add("--traceroute") }
            8 { [void]$args.Add("-p-") }
            9 { [void]$args.Add("--script"); [void]$args.Add("vuln,safe"); [void]$args.Add("-sV") }
            10 { [void]$args.Add("-sU"); [void]$args.Add("--top-ports"); [void]$args.Add("50") }
        }

        if ($cmbNmapTiming.Text -match '^(T[1-5])') {
            [void]$args.Add("-$($matches[1])")
        }

        if ($chkNmapServiceVersion.IsChecked -and -not $args.Contains("-sV")) { [void]$args.Add("-sV") }
        if ($chkNmapOsDetect.IsChecked -and -not $args.Contains("-O")) { [void]$args.Add("-O") }
        if ($chkNmapSkipPing.IsChecked) { [void]$args.Add("-Pn") }
        if ($chkNmapDefaultScripts.IsChecked -and -not $args.Contains("-sC")) { [void]$args.Add("-sC") }
        if ($chkNmapNoDns.IsChecked) { [void]$args.Add("-n") }
        if ($chkNmapOpenOnly.IsChecked) { [void]$args.Add("--open") }

        $portsText = $txtNmapPorts.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($portsText) -and -not $args.Contains("-sn")) {
            [void]$args.Add("-p")
            [void]$args.Add($portsText)
        }

        $exclText = $txtNmapExclude.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($exclText)) {
            [void]$args.Add("--exclude")
            [void]$args.Add($exclText)
        }

        $extraText = $txtNmapExtraArgs.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($extraText)) {
            foreach ($tok in ($extraText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($tok)) { [void]$args.Add($tok) }
            }
        }

        [void]$args.Add("--stats-every")
        [void]$args.Add("2s")

        if (-not [string]::IsNullOrWhiteSpace($XmlOutPath)) {
            [void]$args.Add("-oX")
            [void]$args.Add($XmlOutPath)
        }

        $targetText = $txtNmapTarget.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($targetText)) {
            foreach ($t in ($targetText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($t)) { [void]$args.Add($t) }
            }
        }

        return $args
    }

    function Update-NmapPreview {
        if ($cmbNmapProfile.SelectedIndex -in @(0, 1)) {
            $modeLabel = if ($cmbNmapProfile.SelectedIndex -eq 0) { "PingSweep" } else { "TcpScan" }
            $pInfo = if ($txtNmapPorts.Text.Trim()) { " -Ports $($txtNmapPorts.Text.Trim())" } else { "" }
            $txtNmapCmdPreview.Text = "[PowerShell Native $modeLabel] Target: $($txtNmapTarget.Text.Trim())$pInfo"
            return
        }
        $previewArgs = Build-NmapArguments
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
                if ($prefix -lt 22) { $prefix = 22 }
                $bytes = [System.Net.IPAddress]::Parse($baseIp).GetAddressBytes()
                $ipInt = ([uint32]$bytes[0] -shl 24) -bor ([uint32]$bytes[1] -shl 16) -bor ([uint32]$bytes[2] -shl 8) -bor [uint32]$bytes[3]
                $mask = if ($prefix -eq 0) { [uint32]0 } else { [uint32]::MaxValue -shl (32 - $prefix) }
                $net = $ipInt -band $mask
                $bcast = $net -bor (-bnot $mask)
                for ($cur = $net + 1; $cur -lt $bcast; $cur++) {
                    $ipOut = "{0}.{1}.{2}.{3}" -f (($cur -shr 24) -band 0xFF), (($cur -shr 16) -band 0xFF), (($cur -shr 8) -band 0xFF), ($cur -band 0xFF)
                    if (-not $exclSet.Contains($ipOut)) { [void]$hosts.Add($ipOut) }
                }
            } elseif ($t -match '^(\d+\.\d+\.\d+\.)(\d+)-(\d+)$') {
                $pfx = $matches[1]; $s = [int]$matches[2]; $e = [int]$matches[3]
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
            try {
                $ar = $tc.BeginConnect($ip, $port, $null, $null)
                $ok = $ar.AsyncWaitHandle.WaitOne(300, $false)
                if ($ok -and $tc.Connected) {
                    $tc.EndConnect($ar)
                    return $port
                }
            } catch {} finally { $tc.Close() }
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
                    $ps2 = [PowerShell]::Create()
                    $ps2.RunspacePool = $pool
                    [void]$ps2.AddScript($portScript).AddArgument($uh.IP).AddArgument($pt)
                    [void]$pJobs.Add([PSCustomObject]@{ PS = $ps2; Handle = $ps2.BeginInvoke() })
                }
                $openList = [System.Collections.Generic.List[int]]::new()
                foreach ($pj in $pJobs) {
                    $rPort = $pj.PS.EndInvoke($pj.Handle)
                    $pj.PS.Dispose()
                    foreach ($item in $rPort) {
                        if ($null -ne $item) { [void]$openList.Add([int]$item) }
                    }
                }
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
        $pbNmapProgress.Value = 100
        $lblNmapStatus.Text = "Zakonczono (100%)"
        $txtNmapOutput.AppendText("`r`n=== Podsumowanie: aktywnych hostow $($upHosts.Count) / $($hosts.Count), otwartych portow TCP: $totalOpen ===`r`n")
        $txtNmapOutput.ScrollToEnd()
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
        $psi.FileName = "cmd.exe"
        $psi.Arguments = "/c ""`"$nmapExe`" $($quoted -join ' ') 2>&1"""
        $psi.RedirectStandardOutput = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        try {
            $script:nmapProcess = [System.Diagnostics.Process]::Start($psi)
            while (-not $script:nmapProcess.StandardOutput.EndOfStream) {
                $line = $script:nmapProcess.StandardOutput.ReadLine()
                if ($null -ne $line) {
                    if ($line -match 'About\s+([0-9\.]+)%\s+done') {
                        $pct = [double]$matches[1]
                        $pbNmapProgress.Value = $pct
                        $lblNmapStatus.Text = "$pct %"
                    } else {
                        $txtNmapOutput.AppendText("$line`r`n")
                        $txtNmapOutput.ScrollToEnd()
                    }
                }
                $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                if ($script:nmapStopRequested) { break }
            }
            $script:nmapProcess.WaitForExit()

            if ($script:nmapStopRequested) {
                $lblNmapStatus.Text = "Zatrzymano"
                Write-Log "Skanowanie Nmap przerwane przez uzytkownika." "WARN"
            } elseif ($script:nmapProcess.ExitCode -eq 0) {
                $pbNmapProgress.Value = 100
                $lblNmapStatus.Text = "Zakonczono (100%)"
                if (Test-Path $xmlPath) {
                    try {
                        [xml]$xDoc = Get-Content -LiteralPath $xmlPath -Raw -Encoding UTF8
                        $hostsUp = @($xDoc.nmaprun.host | Where-Object { $_.status.state -eq 'up' })
                        $openPortsCount = 0
                        foreach ($h in $hostsUp) {
                            $ipAddr = ($h.address | Where-Object { $_.addrtype -in @('ipv4', 'ipv6') } | Select-Object -First 1).addr
                            $macNode = $h.address | Where-Object { $_.addrtype -eq 'mac' } | Select-Object -First 1
                            $macText = if ($macNode) { if ($macNode.vendor) { "$($macNode.addr) ($($macNode.vendor))" } else { $macNode.addr } } else { "-" }
                            $dnsNode = $h.hostnames.hostname | Select-Object -First 1
                            $dnsText = if ($dnsNode -and $dnsNode.name) { $dnsNode.name } else { "-" }
                            $openPorts = @($h.ports.port | Where-Object { $_.state.state -eq 'open' })
                            $openPortsCount += $openPorts.Count
                            $pLabels = foreach ($op in $openPorts) {
                                $svcName = if ($op.service.name) { $op.service.name } else { "unknown" }
                                "$($op.portid)/$($op.protocol) ($svcName)"
                            }
                            $script:nmapTableItems.Add([PSCustomObject]@{
                                IP       = $ipAddr
                                Hostname = $dnsText
                                MAC      = $macText
                                Status   = "UP"
                                Latency  = "-"
                                Ports    = if ($pLabels) { $pLabels -join ", " } else { "brak otwartych" }
                            })
                        }
                        Write-Log "Nmap zakonczony pomyslnie. Aktywnych hostow: $($hostsUp.Count), otwartych portow: $openPortsCount." "OK"
                    } catch {
                        Write-Log "Nmap zakonczony pomyslnie." "OK"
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
